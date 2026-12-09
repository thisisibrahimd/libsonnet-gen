package discovery

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/samber/lo"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// fakeGitHub serves tags (two pages), CRD directory trees and recursive trees.
func fakeGitHub(t *testing.T) *httptest.Server {
	t.Helper()
	// tag -> crd dir tree sha ("" = directory missing)
	tags := []struct{ name, sha, tree string }{
		{"v1.3.0", "c130", "t2"},
		{"v1.2.0", "c120", "t2"}, // identical CRDs to 1.3.0 -> deduped
		{"v1.1.0-rc.1", "c11rc", "t1"},
		{"v1.1.0", "c110", "t1"},
		{"v1.0.0", "c100", ""}, // no CRD dir
		{"v0.9.0", "c090", "t0"},
	}
	var srv *httptest.Server
	srv = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch {
		case r.URL.Path == "/repos/o/r/tags":
			page := tags[:3]
			if r.URL.Query().Get("page") == "2" {
				page = tags[3:]
			} else {
				w.Header().Set("Link", fmt.Sprintf(`<%s/repos/o/r/tags?per_page=100&page=2>; rel="next"`, srv.URL))
			}
			var out []map[string]any
			for _, tg := range page {
				out = append(out, map[string]any{"name": tg.name, "commit": map[string]string{"sha": tg.sha}})
			}
			_ = json.NewEncoder(w).Encode(out)
		case strings.HasPrefix(r.URL.Path, "/repos/o/r/git/trees/"):
			ref := strings.TrimPrefix(r.URL.Path, "/repos/o/r/git/trees/")
			if sha, dir, ok := strings.Cut(ref, ":"); ok {
				assert.Equal(t, "config/crd", dir)
				for _, tg := range tags {
					if tg.sha == sha && tg.tree != "" {
						fmt.Fprintf(w, `{"sha": %q}`, tg.tree)
						return
					}
				}
				http.NotFound(w, r)
				return
			}
			fmt.Fprint(w, `{"sha": "x", "tree": [
				{"path": "config/crd/a.yaml", "type": "blob"},
				{"path": "config/crd/sub/b.yml", "type": "blob"},
				{"path": "config/crd/README.md", "type": "blob"},
				{"path": "config/crdx/c.yaml", "type": "blob"},
				{"path": "config/crd/dir", "type": "tree"}
			]}`)
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(srv.Close)
	return srv
}

func newGen(t *testing.T, srv *httptest.Server, cfg config.TargetGenerator) *GitHub {
	t.Helper()
	cfg.Type = config.GeneratorGitHub
	cfg.Repo = "https://github.com/o/r"
	cfg.CrdPath = "/config/crd/"
	c := &config.Config{LibName: "x", Prefix: "x", SpecGenerator: &cfg}
	config.SetDefaults(c)
	g, err := NewGitHub(*c.SpecGenerator)
	require.NoError(t, err)
	g.APIBaseURL, g.RawBaseURL = srv.URL, "https://raw.example"
	g.Client = fetch.New()
	g.Client.GitHubToken = "t"
	return g
}

func outputs(ts []config.Target) []string {
	var out []string
	for _, t := range ts {
		out = append(out, t.Output)
	}
	return out
}

func TestGithub_DedupeAcrossPages(t *testing.T) {
	srv := fakeGitHub(t)
	g := newGen(t, srv, config.TargetGenerator{})
	targets, err := g.Targets(context.Background())
	require.NoError(t, err)
	assert.Equal(t, []string{"1.3.0", "1.1.0", "0.9.0"}, outputs(targets))
	assert.Equal(t, []string{
		"https://raw.example/o/r/c130/config/crd/a.yaml",
		"https://raw.example/o/r/c130/config/crd/sub/b.yml",
	}, targets[0].Crds)
}

func TestGithub_NoDedupeWithLimit(t *testing.T) {
	srv := fakeGitHub(t)
	f, limit := false, 2
	g := newGen(t, srv, config.TargetGenerator{DedupeCrds: &f, VersionLimit: &limit})
	targets, err := g.Targets(context.Background())
	require.NoError(t, err)
	assert.Equal(t, []string{"1.3.0", "1.2.0"}, outputs(targets))
}

func TestGithub_ExplicitVersions(t *testing.T) {
	srv := fakeGitHub(t)
	g := newGen(t, srv, config.TargetGenerator{Versions: []string{"1.3.0"}})
	targets, err := g.Targets(context.Background())
	require.NoError(t, err)
	require.Len(t, targets, 1)
	assert.Equal(t, "https://raw.example/o/r/v1.3.0/config/crd/a.yaml", targets[0].Crds[0])
}

// TestGithub_Pinned replays versions found earlier: same refs and outputs,
// and no tag listing.
func TestGithub_Pinned(t *testing.T) {
	srv := fakeGitHub(t)
	g := newGen(t, srv, config.TargetGenerator{})
	discovered, err := g.Targets(context.Background())
	require.NoError(t, err)
	assert.Equal(t, config.Pin{Version: "v1.3.0", Ref: "c130"}, discovered[0].Pin)

	pins := lo.Map(discovered, func(t config.Target, _ int) config.Pin { return t.Pin })
	g = newGen(t, srv, config.TargetGenerator{Pinned: pins})
	g.Client.HTTP = &http.Client{Transport: noTags{t}}
	pinned, err := g.Targets(context.Background())
	require.NoError(t, err)
	assert.Equal(t, discovered, pinned)
}

// TestGithub_ListTags lists without tree or raw-file requests.
func TestGithub_ListTags(t *testing.T) {
	srv := fakeGitHub(t)
	g := newGen(t, srv, config.TargetGenerator{})
	g.Client.HTTP = &http.Client{Transport: onlyTags{t}}
	names, err := g.ListTags(context.Background())
	require.NoError(t, err)
	assert.Equal(t, []string{"v1.3.0", "v1.2.0", "v1.1.0", "v1.0.0", "v0.9.0"}, names, "pre-releases are filtered, no dedupe")

	limit := 2
	g = newGen(t, srv, config.TargetGenerator{VersionLimit: &limit})
	names, err = g.ListTags(context.Background())
	require.NoError(t, err)
	assert.Equal(t, []string{"v1.3.0", "v1.2.0"}, names)
}

// onlyTags fails the test on anything but a tag listing request.
type onlyTags struct{ t *testing.T }

func (o onlyTags) RoundTrip(r *http.Request) (*http.Response, error) {
	if !strings.HasSuffix(r.URL.Path, "/tags") {
		o.t.Errorf("listing made a non-tag request: %s", r.URL)
	}
	return http.DefaultTransport.RoundTrip(r)
}

// noTags fails the test on any tag listing request.
type noTags struct{ t *testing.T }

func (n noTags) RoundTrip(r *http.Request) (*http.Response, error) {
	if strings.HasSuffix(r.URL.Path, "/tags") {
		n.t.Errorf("pinned discovery listed tags: %s", r.URL)
	}
	return http.DefaultTransport.RoundTrip(r)
}

func TestHelm_PinnedAndPins(t *testing.T) {
	g, err := NewHelm(config.TargetGenerator{
		Type: "helm", Chart: "c", IncludeVersions: config.DefaultIncludeVersions,
		Pinned: []config.Pin{{Version: "v1.0.0"}},
	}, nil)
	require.NoError(t, err)
	targets, err := g.Targets(context.Background())
	require.NoError(t, err, "pinned versions need no listing")
	require.Len(t, targets, 1)
	assert.Equal(t, "1.0.0", targets[0].Output)
	assert.Equal(t, "v1.0.0", targets[0].Helm.Version)
	assert.Equal(t, config.Pin{Version: "v1.0.0"}, targets[0].Pin)
}

func TestGithub_NoMatchingVersions(t *testing.T) {
	srv := fakeGitHub(t)
	g := newGen(t, srv, config.TargetGenerator{IncludeVersions: `^release-`})
	_, err := g.Targets(context.Background())
	require.ErrorContains(t, err, "no versions")
}

func TestHelmGenerator(t *testing.T) {
	cfg := config.TargetGenerator{Type: config.GeneratorHelm, Repo: "https://c", Chart: "app", IncludeVersions: config.DefaultIncludeVersions}
	limit := 2
	cfg.VersionLimit = &limit
	g, err := NewHelm(cfg, func(context.Context, string, string) ([]string, error) {
		return []string{"2.0.0-rc.1", "1.2.0", "v1.1.0", "1.0.0"}, nil
	})
	require.NoError(t, err)
	targets, err := g.Targets(context.Background())
	require.NoError(t, err)
	assert.Equal(t, []string{"1.2.0", "1.1.0"}, outputs(targets))
	assert.Equal(t, "v1.1.0", targets[1].Helm.Version)
	assert.Equal(t, "app", targets[0].Helm.Chart)
}

func TestNextPageURL(t *testing.T) {
	assert.Equal(t, "https://x/2", nextPageURL(`<https://x/2>; rel="next", <https://x/9>; rel="last"`))
	assert.Equal(t, "", nextPageURL(`<https://x/9>; rel="last"`))
	assert.Equal(t, "", nextPageURL(""))
}
