package infer

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
)

const crdYAML = `apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: certificates.cert-manager.io}
spec: {group: cert-manager.io}
---
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata: {name: orders.acme.cert-manager.io}
spec: {group: acme.cert-manager.io}
`

func server(t *testing.T) *httptest.Server {
	t.Helper()

	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		switch r.URL.Path {
		case "/openapi.yaml":
			_, _ = w.Write([]byte("openapi: 3.0.3\ncomponents: {schemas: {Pet: {type: object}}}\n"))
		case "/swagger.json":
			_, _ = w.Write([]byte(`{"swagger": "2.0", "definitions": {}}`))
		case "/crds.yaml", "/raw/o/r/c1/deploy/crds/crds.yaml":
			_, _ = w.Write([]byte(crdYAML))
		case "/schema.json":
			_, _ = w.Write([]byte(`{"type": "object"}`))
		case "/page.html":
			_, _ = w.Write([]byte("<!doctype html><html><body>hi</body></html>"))
		case "/repos/o/r/tags":
			_, _ = w.Write([]byte(`[{"name": "v1.1.0-rc.1", "commit": {"sha": "crc"}}, {"name": "v1.0.0", "commit": {"sha": "c1"}}]`))
		case "/repos/o/r/git/trees/c1":
			_, _ = w.Write([]byte(`{"tree": [{"path": "deploy/crds/crds.yaml", "type": "blob"}, {"path": "README.md", "type": "blob"}]}`))
		default:
			http.NotFound(w, r)
		}
	}))
	t.Cleanup(srv.Close)
	return srv
}

func TestInfer(t *testing.T) {
	srv := server(t)
	root := t.TempDir()
	cwd := filepath.Join(root, "sub")
	require.NoError(t, os.MkdirAll(filepath.Join(cwd, "charts", "app"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(cwd, "charts", "app", "Chart.yaml"), []byte("name: app"), 0o644))
	o := Options{Root: root, Cwd: cwd, GitHubAPI: srv.URL, GitHubRaw: srv.URL + "/raw"}
	ctx := context.Background()

	tests := map[string]struct {
		source string
		flags  Flags
		want   Entry
	}{
		"oci chart": {
			"oci://ghcr.io/stefanprodan/charts/podinfo",
			Flags{Output: "lib/podinfo"},
			Entry{Output: "lib/podinfo", Type: "helm", Helm: &config.HelmChart{Chart: "oci://ghcr.io/stefanprodan/charts/podinfo"}},
		},
		"classic repo": {
			"cert-manager",
			Flags{Output: "l", Repo: "https://charts.jetstack.io", Version: "v1.19.1", SchemaMode: "infer", UsernameEnv: "U", PasswordEnv: "P"},
			Entry{Output: "l", Type: "helm", Helm: &config.HelmChart{Chart: "cert-manager", Repo: "https://charts.jetstack.io", Version: "v1.19.1", SchemaMode: "infer", Auth: &config.HelmAuth{UsernameEnv: "U", PasswordEnv: "P"}}},
		},
		"local chart dir": {
			"charts/app",
			Flags{Output: "l"},
			Entry{Output: "l", Type: "helm", Helm: &config.HelmChart{Chart: "sub/charts/app"}},
		},
		"github crds": {
			"https://github.com/o/r",
			Flags{Output: "l", CrdPath: "deploy/crds"},
			Entry{
				Output: "l", Type: "kubernetes", Prefix: `^(io\.cert-manager|io\.cert-manager\.acme)\..*`,
				SpecGenerator: &config.TargetGenerator{Type: "github", Repo: "https://github.com/o/r", CrdPath: "deploy/crds"},
			},
		},
		"openapi 3": {
			srv.URL + "/openapi.yaml",
			Flags{Output: "l", Include: "^Pet"},
			Entry{Output: "l", Type: "openapi", Include: "^Pet", Openapi: srv.URL + "/openapi.yaml"},
		},
		"swagger": {
			srv.URL + "/swagger.json",
			Flags{Output: "l"},
			Entry{Output: "l", Type: "openapi", Openapi: srv.URL + "/swagger.json"},
		},
		"crd file": {
			srv.URL + "/crds.yaml",
			Flags{Output: "l", Description: "d"},
			Entry{Output: "l", Type: "kubernetes", Description: "d", Prefix: `^(io\.cert-manager|io\.cert-manager\.acme)\..*`, Crds: []string{srv.URL + "/crds.yaml"}},
		},
		"json schema": {
			srv.URL + "/schema.json",
			Flags{Output: "l", PatchDir: "patches"},
			Entry{Output: "l", Type: "jsonschema", PatchDir: "sub/patches", Schema: srv.URL + "/schema.json"},
		},
		"explicit type": {
			srv.URL + "/crds.yaml",
			Flags{Output: "l", Type: "kubernetes", Prefix: "^x"},
			Entry{Output: "l", Type: "kubernetes", Prefix: "^x", Crds: []string{srv.URL + "/crds.yaml"}},
		},
	}
	for name, tt := range tests {
		t.Run(name, func(t *testing.T) {
			got, err := Infer(ctx, tt.source, tt.flags, o)
			require.NoError(t, err)
			assert.Equal(t, tt.want, *got)
		})
	}

	for name, tt := range map[string]struct {
		source string
		flags  Flags
		err    string
	}{
		"html":             {srv.URL + "/page.html", Flags{}, "pass --type"},
		"unreachable":      {srv.URL + "/missing.json", Flags{}, "pass --type"},
		"github no path":   {"https://github.com/o/r", Flags{}, "--crd-path"},
		"flag for type":    {srv.URL + "/openapi.yaml", Flags{SchemaMode: "infer"}, "--schema-mode does not apply to type openapi"},
		"crd-path non-git": {srv.URL + "/crds.yaml", Flags{CrdPath: "x"}, "--crd-path applies only to GitHub"},
	} {
		_, err := Infer(ctx, tt.source, tt.flags, o)
		require.ErrorContains(t, err, tt.err, name)
	}
}

func TestPrefix(t *testing.T) {
	p, err := Prefix([]string{"cert-manager.io"})
	require.NoError(t, err)
	assert.Equal(t, `^io\.cert-manager\..*`, p)
	_, err = Prefix(nil)
	require.ErrorContains(t, err, "--prefix")
}
