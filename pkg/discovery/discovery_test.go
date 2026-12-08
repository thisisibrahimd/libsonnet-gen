package discovery

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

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
	cfg.Prefix = "x"
	c := &config.Config{LibName: "x", SpecGenerator: &cfg}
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
	g := newGen(t, srv, config.TargetGenerator{Versions: []string{"1.3.0"}, PatchDir: "custom"})
	targets, err := g.Targets(context.Background())
	require.NoError(t, err)
	require.Len(t, targets, 1)
	assert.Equal(t, "https://raw.example/o/r/v1.3.0/config/crd/a.yaml", targets[0].Crds[0])
	assert.Equal(t, "custom", targets[0].PatchDir)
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
