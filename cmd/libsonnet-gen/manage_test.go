package cmd

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/lock"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/helmtest"
)

// chartRepo serves chart "app" in a classic repository and an OpenAPI
// document.
type chartRepo struct {
	*httptest.Server
	mu       sync.Mutex
	versions []string
}

func newChartRepo(t *testing.T, versions ...string) *chartRepo {
	t.Helper()
	r := &chartRepo{versions: versions}
	r.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, req *http.Request) {
		r.mu.Lock()
		defer r.mu.Unlock()
		switch {
		case req.URL.Path == "/index.yaml":
			var b strings.Builder
			b.WriteString("entries:\n  app:\n")
			for _, v := range r.versions {
				b.WriteString("    - version: " + v + "\n      urls: [app-" + v + ".tgz]\n")
			}
			_, _ = w.Write([]byte(b.String()))
		case strings.HasPrefix(req.URL.Path, "/app-"):
			v := strings.TrimSuffix(strings.TrimPrefix(req.URL.Path, "/app-"), ".tgz")
			_, _ = w.Write(helmtest.Chart(t, "app", v))
		case req.URL.Path == "/openapi.json":
			_, _ = w.Write([]byte(`{"openapi": "3.0.3", "components": {"schemas": {"Pet": {"type": "object", "properties": {"name": {"type": "string"}}}}}}`))
		default:
			http.NotFound(w, req)
		}
	}))
	t.Cleanup(r.Close)
	return r
}

func (r *chartRepo) publish(v string) {
	r.mu.Lock()
	defer r.mu.Unlock()
	r.versions = append(r.versions, v)
}

func newProject(t *testing.T) string {
	t.Helper()
	helmtest.Isolate(t)
	root := t.TempDir()
	require.NoError(t, os.CopyFS(filepath.Join(root, "charts", "app"), os.DirFS(testdata(t, "chart"))))
	require.NoError(t, os.CopyFS(filepath.Join(root, "schemas"), os.DirFS(filepath.Dir(testdata(t, "schema.json")))))
	t.Chdir(root)
	_, stderr, err := run(t, "init")
	require.NoError(t, err, stderr)
	return root
}

func readFile(t *testing.T, p string) string {
	t.Helper()
	data, err := os.ReadFile(p)
	require.NoError(t, err)
	return string(data)
}

func TestAddAndRemove(t *testing.T) {
	repo := newChartRepo(t, "1.0.0")
	root := newProject(t)
	mf := filepath.Join(root, "libsonnet-gen.json")

	_, stderr, err := run(t, "add", "values", "charts/app")
	require.NoError(t, err, stderr)
	assert.FileExists(t, filepath.Join(root, "lib", "values", "main.libsonnet"))
	content := readFile(t, mf)
	assert.True(t, strings.HasPrefix(content, "{\n  \"$schema\""), "other keys are kept in place")
	assert.Contains(t, content, "\"values\": {\n      \"output\": \"lib/values\",\n      \"type\": \"helm\",\n      \"helm\": {\n        \"chart\": \"charts/app\"\n      }\n    }")

	before := readFile(t, mf)
	_, _, err = run(t, "add", "values", "charts/app")
	require.ErrorContains(t, err, "already exists")
	_, _, err = run(t, "add", "pet", repo.URL+"/openapi.json", "--schema-mode", "infer")
	require.ErrorContains(t, err, "--schema-mode does not apply to type openapi")
	_, _, err = run(t, "add", "x", "charts/app", "-o", "lib/values/nested")
	require.ErrorContains(t, err, "overlaps")
	assert.Equal(t, before, readFile(t, mf), "failed adds leave the manifest unchanged")

	stdout, _, err := run(t, "add", "pet", repo.URL+"/openapi.json", "--include", "^Pet", "--dry-run")
	require.NoError(t, err)
	var preview map[string]map[string]any
	require.NoError(t, json.Unmarshal([]byte(stdout), &preview))
	assert.Equal(t, "openapi", preview["pet"]["type"])
	assert.Equal(t, before, readFile(t, mf), "dry run writes nothing")

	lockBefore := readFile(t, filepath.Join(root, lock.FileName))
	_, stderr, err = run(t, "add", "s", "schemas/schema.json", "--no-install")
	require.NoError(t, err, stderr)
	assert.Contains(t, readFile(t, mf), `"schema": "schemas/schema.json"`)
	assert.NoDirExists(t, filepath.Join(root, "lib", "s"))
	assert.Equal(t, lockBefore, readFile(t, filepath.Join(root, lock.FileName)))

	_, stderr, err = run(t, "add", "pet", repo.URL+"/openapi.json", "--include", "^Pet")
	require.NoError(t, err, stderr)
	assert.FileExists(t, filepath.Join(root, "lib", "pet", "main.libsonnet"))

	// remove
	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "values", "README.md"), []byte("notes"), 0o644))
	before = readFile(t, mf)
	_, _, err = run(t, "remove", "values", "k9s")
	require.ErrorContains(t, err, "unknown library k9s")
	assert.Equal(t, before, readFile(t, mf))

	_, stderr, err = run(t, "remove", "values")
	require.NoError(t, err, stderr)
	assert.NotContains(t, readFile(t, mf), `"values"`)
	assert.FileExists(t, filepath.Join(root, "lib", "values", "README.md"), "user files are kept")
	assert.NoFileExists(t, filepath.Join(root, "lib", "values", "main.libsonnet"))
	lk, err := lock.Read(root)
	require.NoError(t, err)
	assert.NotContains(t, lk.Libraries, "values")

	_, stderr, err = run(t, "remove", "pet", "--keep-files")
	require.NoError(t, err, stderr)
	assert.FileExists(t, filepath.Join(root, "lib", "pet", "main.libsonnet"), "--keep-files keeps generated files")
	_, stderr, err = run(t, "install")
	require.NoError(t, err, stderr)
	assert.FileExists(t, filepath.Join(root, "lib", "pet", "main.libsonnet"), "and install no longer touches them")
}

func TestOutdatedAndUpdate(t *testing.T) {
	repo := newChartRepo(t, "1.0.0")
	root := newProject(t)
	down := httptest.NewServer(http.NotFoundHandler())
	down.Close()
	writeManifest(t, root, `{
  "libraries": {
    "pinned": {"output": "lib/pinned", "type": "helm", "helm": {"chart": "app", "repo": "`+repo.URL+`", "version": "1.0.0", "schemaMode": "infer"}},
    "floating": {"output": "lib/floating", "type": "helm", "helm": {"chart": "app", "repo": "`+repo.URL+`", "schemaMode": "infer"}},
    "static": {"output": "lib/static", "type": "jsonschema", "schema": "schemas/schema.json"}
  }
}
`)
	_, stderr, err := run(t, "install")
	require.NoError(t, err, stderr)
	repo.publish("1.1.0")

	files := map[string]string{}
	for _, f := range []string{"libsonnet-gen.json", lock.FileName} {
		files[f] = readFile(t, filepath.Join(root, f))
	}
	stdout, _, err := run(t, "outdated", "--json")
	require.NoError(t, err)
	var rows []map[string]string
	require.NoError(t, json.Unmarshal([]byte(stdout), &rows))
	assert.Equal(t, []map[string]string{
		{"name": "floating", "current": "1.0.0", "latest": "1.1.0", "status": "outdated"},
		{"name": "pinned", "current": "1.0.0", "latest": "1.1.0", "status": "outdated"},
		{"name": "static", "current": "", "latest": "", "status": "not-updatable"},
	}, rows)
	stdout, _, err = run(t, "outdated", "--exit-code")
	require.ErrorContains(t, err, "outdated")
	assert.Contains(t, stdout, "NAME      CURRENT  LATEST  STATUS")
	for f, want := range files {
		assert.Equal(t, want, readFile(t, filepath.Join(root, f)), "outdated writes nothing")
	}

	_, _, err = run(t, "update", "k9s")
	require.ErrorContains(t, err, "unknown library k9s")

	_, stderr, err = run(t, "update")
	require.NoError(t, err, stderr)
	assert.Contains(t, stderr, "pinned: 1.0.0 -> 1.1.0")
	assert.Contains(t, stderr, "install --refresh floating")
	assert.Contains(t, stderr, "not updatable")
	assert.Equal(t, strings.Replace(files["libsonnet-gen.json"], `"version": "1.0.0"`, `"version": "1.1.0"`, 1), readFile(t, filepath.Join(root, "libsonnet-gen.json")))
	lk, err := lock.Read(root)
	require.NoError(t, err)
	assert.Equal(t, "1.1.0", lk.Libraries["pinned"].Versions[""].Source)
	assert.Equal(t, "1.0.0", lk.Libraries["floating"].Versions[""].Source, "floating versions stay pinned in the lock")

	// one repository down: the other library is still updated
	repo.publish("1.2.0")
	m := readFile(t, filepath.Join(root, "libsonnet-gen.json"))
	m = strings.Replace(m, `"static": {`, `"broken": {"output": "lib/broken", "type": "helm", "helm": {"chart": "app", "repo": "`+down.URL+`", "version": "1.0.0"}},
    "static": {`, 1)
	writeManifest(t, root, m)
	_, stderr, err = run(t, "update")
	require.ErrorContains(t, err, "broken")
	assert.Contains(t, stderr, "pinned: 1.1.0 -> 1.2.0")
	assert.Contains(t, readFile(t, filepath.Join(root, "libsonnet-gen.json")), `"version": "1.2.0"`)
}
