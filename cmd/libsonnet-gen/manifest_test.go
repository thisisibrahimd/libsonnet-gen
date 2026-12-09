package cmd

import (
	"bufio"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestInit(t *testing.T) {
	root := t.TempDir()
	t.Chdir(root)
	stdout, stderr, err := run(t, "init")
	require.NoError(t, err, stderr)
	assert.Empty(t, stdout)
	assert.Contains(t, stderr, "libsonnet-gen install")
	data, err := os.ReadFile(filepath.Join(root, "libsonnet-gen.json"))
	require.NoError(t, err)
	assert.Contains(t, string(data), `"$schema": "https://raw.githubusercontent.com/thisisibrahimd/libsonnet-gen/main/schema/libsonnet-gen.schema.json"`)

	_, stderr, err = run(t, "validate")
	require.NoError(t, err, stderr)
	assert.Contains(t, stderr, "manifest is valid")

	_, _, err = run(t, "init")
	require.ErrorContains(t, err, "already exists")

	sub := filepath.Join(root, "env")
	require.NoError(t, os.Mkdir(sub, 0o755))
	t.Chdir(sub)
	_, stderr, err = run(t, "init")
	require.NoError(t, err)
	assert.Contains(t, stderr, "a parent directory has a manifest")
	assert.FileExists(t, filepath.Join(sub, "libsonnet-gen.json"))
}

func writeManifest(t *testing.T, dir, content string) string {
	t.Helper()
	p := filepath.Join(dir, "libsonnet-gen.json")
	require.NoError(t, os.WriteFile(p, []byte(content), 0o644))
	return p
}

// TestValidate runs validate from a subdirectory of a read-only project whose
// remote sources fail the test if they are ever requested.
func TestValidate(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(_ http.ResponseWriter, r *http.Request) {
		t.Errorf("validate made a network request: %s", r.URL)
	}))
	t.Cleanup(srv.Close)

	root := t.TempDir()
	writeManifest(t, root, `{"libraries": {
		"widgets": {"output": "lib/widgets", "prefix": "^com\\.example\\..*", "crds": ["`+testdata(t, "widgets.crd.yaml")+`", "`+srv.URL+`/crd.yaml"]},
		"podinfo": {"output": "lib/podinfo", "type": "helm", "helm": {"chart": "oci://ghcr.io/stefanprodan/charts/podinfo"}},
		"pet": {"output": "lib/pet", "type": "openapi", "openapi": "`+srv.URL+`/openapi.json"}
	}}`)
	sub := filepath.Join(root, "environments", "prod")
	require.NoError(t, os.MkdirAll(sub, 0o755))
	for _, d := range []string{sub, filepath.Dir(sub), root} {
		require.NoError(t, os.Chmod(d, 0o555))
		t.Cleanup(func() { _ = os.Chmod(d, 0o755) })
	}
	t.Chdir(sub)

	_, stderr, err := run(t, "validate")
	require.NoError(t, err, stderr)
	assert.Contains(t, stderr, "libraries=3")

	entries, err := os.ReadDir(root)
	require.NoError(t, err)
	assert.Len(t, entries, 2, "validate writes nothing (no lock, no outputs)")
}

func TestValidate_Problems(t *testing.T) {
	root := t.TempDir()
	other := filepath.Join(root, "other")
	require.NoError(t, os.Mkdir(other, 0o755))
	p := writeManifest(t, other, `{"libraries": {
		"a": {"output": "../x", "crds": ["crd.yaml"]},
		"b": {"output": "lib/b", "crdz": []}
	}}`)
	t.Chdir(root)

	_, stderr, err := run(t, "--log-format", "json", "validate", "--manifest", p)
	require.ErrorContains(t, err, "3 problem(s)")

	var records []map[string]any
	sc := bufio.NewScanner(strings.NewReader(stderr))
	for sc.Scan() {
		var r map[string]any
		require.NoError(t, json.Unmarshal(sc.Bytes(), &r))
		if r["path"] != nil {
			records = append(records, r)
		}
	}
	paths := map[string]string{}
	for _, r := range records {
		paths[r["path"].(string)] = r["msg"].(string)
		assert.NotEmpty(t, r["library"])
	}
	assert.Contains(t, paths["libraries.a.output"], "inside the project root")
	assert.Contains(t, paths["libraries.a.crds[0]"], filepath.Join(other, "crd.yaml")+" does not exist", "relative to the manifest's directory")
	assert.Contains(t, paths["libraries.b"], `unknown field "crdz"`)
}

func TestValidate_SyntaxAndMissing(t *testing.T) {
	root := t.TempDir()
	t.Chdir(root)
	_, _, err := run(t, "validate")
	require.ErrorContains(t, err, "libsonnet-gen init")

	writeManifest(t, root, "{\n  \"libraries\": {},\n}\n")
	_, stderr, err := run(t, "validate")
	require.Error(t, err)
	assert.Contains(t, stderr, "line 3, column 1")
}
