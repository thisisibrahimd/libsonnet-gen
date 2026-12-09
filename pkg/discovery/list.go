package discovery

import (
	"context"
	"encoding/json"
	"fmt"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
)

// List returns the versions a spec generator would consider, newest first
// and filtered by includeVersions, without reading CRD trees or files: GitHub
// tag names in API order, or chart versions. It lists at most versionLimit
// (default 10) versions.
func List(ctx context.Context, cfg config.TargetGenerator, helmLister VersionLister) ([]string, error) {
	switch cfg.Type {
	case config.GeneratorGitHub:
		tg, err := NewGitHub(cfg)
		if err != nil {
			return nil, err
		}
		return tg.ListTags(ctx)
	case config.GeneratorHelm:
		g, err := NewHelm(cfg, helmLister)
		if err != nil {
			return nil, err
		}
		return g.discover(ctx)
	default:
		return nil, xerrors.Newf("unknown spec generator type: %s", cfg.Type)
	}
}

// ListTags returns the names of the newest VersionLimit tags matching
// IncludeVersions, in API order (newest first).
func (tg *GitHub) ListTags(ctx context.Context) ([]string, error) {
	var names []string
	next := fmt.Sprintf("%s/repos/%s/%s/tags?per_page=100", tg.APIBaseURL, tg.Owner, tg.Repo)
	for next != "" && len(names) < tg.VersionLimit {
		body, hdr, err := tg.Client.GetWithHeader(ctx, next, nil)
		if err != nil {
			return nil, xerrors.Newf("failed to list tags: %w", err)
		}
		var tags []GitTag
		if err := json.Unmarshal(body, &tags); err != nil {
			return nil, xerrors.Newf("failed to parse tags response: %w", err)
		}
		for _, gt := range tags {
			if len(names) < tg.VersionLimit && tg.IncludeVersions.MatchString(gt.Name) {
				names = append(names, gt.Name)
			}
		}
		next = nextPageURL(hdr.Get("Link"))
	}
	return names, nil
}
