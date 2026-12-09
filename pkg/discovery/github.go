package discovery

import (
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"net/url"
	"regexp"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// GitHub discovers CRD files in a GitHub repository for a set
// of tagged versions.
type GitHub struct {
	Owner           string
	Repo            string
	CrdPath         string
	VersionLimit    int
	IncludeVersions *regexp.Regexp
	DedupeCrds      bool
	Versions        []string
	VersionPrefix   string
	// Pinned replaces listing with versions found earlier.
	Pinned []config.Pin

	// APIBaseURL and RawBaseURL default to api.github.com and
	// raw.githubusercontent.com; overridable for tests / GitHub Enterprise.
	APIBaseURL string
	RawBaseURL string
	Client     *fetch.Client
}

// NewGitHub creates a generator from a validated config.
func NewGitHub(cfg config.TargetGenerator) (*GitHub, error) {
	owner, repo, err := config.ParseGitHubRepo(cfg.Repo)
	if err != nil {
		return nil, err
	}
	include, err := regexp.Compile(cfg.IncludeVersions)
	if err != nil {
		return nil, xerrors.Newf("invalid includeVersions: %w", err)
	}

	tg := &GitHub{
		Owner:           owner,
		Repo:            repo,
		CrdPath:         cfg.CrdPath,
		VersionLimit:    config.DefaultVersionLimit,
		IncludeVersions: include,
		DedupeCrds:      true,
		Versions:        cfg.Versions,
		VersionPrefix:   "v",
		Pinned:          cfg.Pinned,
		APIBaseURL:      "https://api.github.com",
		RawBaseURL:      "https://raw.githubusercontent.com",
		Client:          fetch.Default(),
	}
	if cfg.VersionLimit != nil {
		tg.VersionLimit = *cfg.VersionLimit
	}
	if cfg.DedupeCrds != nil {
		tg.DedupeCrds = *cfg.DedupeCrds
	}
	if cfg.VersionPrefix != nil {
		tg.VersionPrefix = *cfg.VersionPrefix
	}
	return tg, nil
}

var linkRegex = regexp.MustCompile(`<(?P<link>.+)>; rel="(?P<rel>.+)"`)

// Commit is a commit reference in the GitHub API.
type Commit struct {
	Sha string `json:"sha"`
}

// GitTag is an entry of the GitHub tags API.
type GitTag struct {
	Name   string `json:"name"`
	Commit Commit `json:"commit"`
}

// TreeEntry is a file or directory of a GitHub tree.
type TreeEntry struct {
	Path string `json:"path"`
	Type string `json:"type"`
	SHA  string `json:"sha"`
}

// FileTree is the response of the GitHub trees API.
type FileTree struct {
	SHA       string      `json:"sha"`
	Truncated bool        `json:"truncated"`
	Tree      []TreeEntry `json:"tree"`
}

type versionInfo struct {
	name    string
	ref     string
	output  string
	treeSHA string
}

func (tg *GitHub) crdDir() string {
	return strings.Trim(tg.CrdPath, "/")
}

// crdTreeSHA returns the git tree SHA for the CRD directory at the given commit.
// A true notFound value indicates the directory does not exist in that commit.
func (tg *GitHub) crdTreeSHA(ctx context.Context, commitSHA string) (string, bool, error) {
	ref := fmt.Sprintf("%s:%s", commitSHA, url.PathEscape(tg.crdDir()))
	u := fmt.Sprintf("%s/repos/%s/%s/git/trees/%s", tg.APIBaseURL, tg.Owner, tg.Repo, ref)

	body, err := tg.Client.Get(ctx, u)
	if fetch.IsNotFound(err) {
		return "", true, nil
	}
	if err != nil {
		return "", false, xerrors.Newf("failed to get CRD tree for %s: %w", tg.CrdPath, err)
	}

	var tree FileTree
	if err := json.Unmarshal(body, &tree); err != nil {
		return "", false, xerrors.Newf("failed to parse CRD tree response: %w", err)
	}
	if tree.SHA == "" {
		return "", false, xerrors.Newf("CRD tree for %s returned empty SHA", tg.CrdPath)
	}
	return tree.SHA, false, nil
}

// Targets lists versions and their CRD files.
func (tg *GitHub) Targets(ctx context.Context) ([]config.Target, error) {
	if tg.Client.GitHubToken == "" {
		slog.Warn("no GitHub token found (GITHUB_TOKEN), using unauthenticated requests (60 req/hr limit)")
	}
	slog.Debug("discovering versions", slog.String("owner", tg.Owner), slog.String("repo", tg.Repo))

	var versions []versionInfo
	var err error
	switch {
	case len(tg.Pinned) > 0:
		for _, p := range tg.Pinned {
			versions = append(versions, versionInfo{name: p.Version, ref: p.Ref, output: strings.TrimPrefix(p.Version, "v")})
		}
	case len(tg.Versions) > 0:
		for _, v := range tg.Versions {
			versions = append(versions, versionInfo{
				name:   v,
				ref:    tg.VersionPrefix + v,
				output: strings.TrimPrefix(v, "v"),
			})
		}
	default:
		versions, err = tg.collectVersions(ctx)
		if err != nil {
			return nil, err
		}
	}

	if len(versions) == 0 {
		return nil, xerrors.Newf("no versions of %s/%s match %q", tg.Owner, tg.Repo, tg.IncludeVersions)
	}

	slog.Info("discovered versions",
		slog.Int("count", len(versions)),
		slog.String("newest", versions[0].name),
		slog.String("oldest", versions[len(versions)-1].name),
	)

	specs := []config.Target{}
	for _, v := range versions {
		spec, err := tg.buildSpecForVersion(ctx, v)
		if err != nil {
			return nil, err
		}
		if len(spec.Crds) == 0 {
			if len(tg.Versions) > 0 || len(tg.Pinned) > 0 {
				return nil, xerrors.Newf("no CRD files found for version %s in %s", v.name, tg.CrdPath)
			}
			slog.Warn("no CRD files found, skipping version", slog.String("version", v.name), slog.String("crdPath", tg.CrdPath))
			continue
		}
		specs = append(specs, spec)
	}

	return specs, nil
}

// buildSpecForVersion fetches the full recursive tree for a single version
// and returns a target listing the CRD files below crdPath.
func (tg *GitHub) buildSpecForVersion(ctx context.Context, v versionInfo) (config.Target, error) {
	treeURL := fmt.Sprintf("%s/repos/%s/%s/git/trees/%s?recursive=1", tg.APIBaseURL, tg.Owner, tg.Repo, url.PathEscape(v.ref))

	body, err := tg.Client.Get(ctx, treeURL)
	if err != nil {
		return config.Target{}, xerrors.Newf("failed to get file tree for %s: %w", v.name, err)
	}

	var fileTree FileTree
	if err := json.Unmarshal(body, &fileTree); err != nil {
		return config.Target{}, xerrors.Newf("failed to parse file tree for %s: %w", v.name, err)
	}
	if fileTree.Truncated {
		slog.Warn("file tree truncated by GitHub, some CRDs may be missing", slog.String("version", v.name))
	}

	prefix := tg.crdDir() + "/"
	var crdURLs []string
	for _, entry := range fileTree.Tree {
		if entry.Type != "blob" || !strings.HasPrefix(entry.Path, prefix) {
			continue
		}
		if !strings.HasSuffix(entry.Path, ".yaml") && !strings.HasSuffix(entry.Path, ".yml") && !strings.HasSuffix(entry.Path, ".json") {
			continue
		}
		crdURLs = append(crdURLs, fmt.Sprintf("%s/%s/%s/%s/%s", tg.RawBaseURL, tg.Owner, tg.Repo, v.ref, entry.Path))
	}
	slog.Debug("found CRD files", slog.String("version", v.name), slog.Int("count", len(crdURLs)))

	return config.Target{
		Output: v.output,
		Crds:   crdURLs,
		Pin:    config.Pin{Version: v.name, Ref: v.ref},
	}, nil
}

// collectVersions pages through the repository tags (newest first) and
// returns up to VersionLimit matching versions. With DedupeCrds, versions
// whose CRD directory is identical to the previously kept version (or that
// lack the CRD directory) are skipped.
func (tg *GitHub) collectVersions(ctx context.Context) ([]versionInfo, error) {
	var versions []versionInfo

	next := fmt.Sprintf("%s/repos/%s/%s/tags?per_page=100", tg.APIBaseURL, tg.Owner, tg.Repo)
	for next != "" && len(versions) < tg.VersionLimit {
		body, hdr, err := tg.Client.GetWithHeader(ctx, next, nil)
		if err != nil {
			return nil, xerrors.Newf("failed to list tags: %w", err)
		}

		var tags []GitTag
		if err := json.Unmarshal(body, &tags); err != nil {
			return nil, xerrors.Newf("failed to parse tags response: %w", err)
		}

		for _, gt := range tags {
			if len(versions) >= tg.VersionLimit {
				break
			}
			if !tg.IncludeVersions.MatchString(gt.Name) {
				continue
			}

			v := versionInfo{
				name:   gt.Name,
				ref:    gt.Commit.Sha,
				output: strings.TrimPrefix(gt.Name, "v"),
			}

			if tg.DedupeCrds {
				treeSHA, notFound, err := tg.crdTreeSHA(ctx, gt.Commit.Sha)
				if err != nil {
					return nil, err
				}
				if notFound {
					slog.Warn("CRD path not found in version, skipping",
						slog.String("version", gt.Name), slog.String("crdPath", tg.CrdPath))
					continue
				}
				if len(versions) > 0 && treeSHA == versions[len(versions)-1].treeSHA {
					slog.Debug("skipping version with identical CRDs", slog.String("version", gt.Name))
					continue
				}
				v.treeSHA = treeSHA
			}

			versions = append(versions, v)
		}

		next = nextPageURL(hdr.Get("Link"))
	}

	return versions, nil
}

// nextPageURL extracts the "next" URL from a GitHub Link header.
func nextPageURL(linkHeader string) string {
	for link := range strings.SplitSeq(linkHeader, ",") {
		match := linkRegex.FindStringSubmatch(strings.TrimSpace(link))
		if match == nil {
			continue
		}
		if match[2] == "next" {
			return match[1]
		}
	}
	return ""
}
