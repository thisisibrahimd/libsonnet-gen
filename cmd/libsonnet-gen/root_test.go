package cmd

import (
	"bytes"
	"context"
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/google/go-jsonnet"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func run(t *testing.T, args ...string) (stdout, stderr string, err error) {
	t.Helper()
	t.Setenv("HELM_CONFIG_HOME", t.TempDir())
	var out, errb bytes.Buffer
	cmd := NewRootCommandWithIO(strings.NewReader(""), &out, &errb)
	err = cmd.Run(context.Background(), append([]string{"libsonnet-gen"}, args...))
	return out.String(), errb.String(), err
}

func testdata(t *testing.T, name string) string {
	t.Helper()
	p, err := filepath.Abs(filepath.Join("testdata", name))
	require.NoError(t, err)
	return p
}

// docUtilStub stands in for github.com/jsonnet-libs/docsonnet/doc-util.
const docUtilStub = `{
  pkg(name, url, help): {}, fn(help, args): {}, obj(help): {}, arg(name, type): {},
  T: { any: 'any', string: 'string', number: 'number', integer: 'integer', boolean: 'bool',
       object: 'object', array: 'array', 'function': 'function', 'null': 'null' },
}`

func evalFile(t *testing.T, dir, expr string) any {
	t.Helper()
	vm := jsonnet.MakeVM()
	vm.Importer(&multiImporter{
		mem:  &jsonnet.MemoryImporter{Data: map[string]jsonnet.Contents{"doc-util/main.libsonnet": jsonnet.MakeContents(docUtilStub)}},
		file: &jsonnet.FileImporter{JPaths: []string{dir}},
	})
	out, err := vm.EvaluateAnonymousSnippet(filepath.Join(dir, "t.jsonnet"), expr)
	require.NoError(t, err)
	var v any
	require.NoError(t, json.Unmarshal([]byte(out), &v))
	return v
}

type multiImporter struct {
	mem  *jsonnet.MemoryImporter
	file *jsonnet.FileImporter
}

func (m *multiImporter) Import(from, path string) (jsonnet.Contents, string, error) {
	if c, p, err := m.mem.Import(from, path); err == nil {
		return c, p, nil
	}
	return m.file.Import(from, path)
}

func writeConfig(t *testing.T, name string, cfg map[string]any) string {
	t.Helper()
	dir := t.TempDir()
	data, err := json.Marshal(cfg)
	require.NoError(t, err)
	p := filepath.Join(dir, name+".libsonnet-gen.json")
	require.NoError(t, os.WriteFile(p, data, 0o644))
	return p
}

func TestGenerate_KubernetesCRDsWithPatches(t *testing.T) {
	cfgPath := writeConfig(t, "widgets", map[string]any{
		"prefix":   `^com\.example\..*`,
		"patchDir": testdata(t, "custom"),
		"specs": []any{map[string]any{
			"output": "1.0",
			"crds":   []string{testdata(t, "widgets.crd.yaml")},
		}},
	})
	_, stderr, err := run(t, "generate", "--config", cfgPath)
	require.NoError(t, err, stderr)

	lib := filepath.Join(filepath.Dir(cfgPath), "1.0")
	got := evalFile(t, lib, `
local w = (import 'main.libsonnet').example.v1.widget;
w.small('a') + w.spec.withUrl('u') + w.spec.withContainers([w.spec.containers.withName('c')])`)
	assert.Equal(t, map[string]any{
		"apiVersion": "example.com/v1", "kind": "Widget",
		"metadata": map[string]any{"name": "a"},
		"spec":     map[string]any{"size": float64(1), "URL": "u", "containers": []any{map[string]any{"name": "c"}}},
	}, got)

	// unknown version
	_, _, err = run(t, "generate", "--config", cfgPath, "9.9")
	require.ErrorContains(t, err, "unknown version")
}

// readTree returns the files under dir by relative path, without library
// files.
func readTree(t *testing.T, dir string) map[string]string {
	t.Helper()
	files := map[string]string{}
	require.NoError(t, filepath.WalkDir(dir, func(p string, d os.DirEntry, err error) error {
		if err != nil || d.IsDir() || strings.HasSuffix(p, ".libsonnet-gen.json") {
			return err
		}
		data, err := os.ReadFile(p)
		if err != nil {
			return err
		}
		rel, err := filepath.Rel(dir, p)
		files[rel] = string(data)
		return err
	}))
	return files
}

// TestGenerateType_SameOutputAsConfig checks that generate <type> writes
// exactly the files of generate --config with one target and no output.
func TestGenerateType_SameOutputAsConfig(t *testing.T) {
	tests := map[string]struct {
		cfg   map[string]any
		flags []string
	}{
		"kubernetes": {
			cfg: map[string]any{
				"prefix": `^com\.example\..*`, "patchDir": testdata(t, "custom"),
				"specs": []any{map[string]any{"crds": []string{testdata(t, "widgets.crd.yaml")}}},
			},
			flags: []string{"kubernetes", "--crds", testdata(t, "widgets.crd.yaml"), "--prefix", `^com\.example\..*`, "--patch-dir", testdata(t, "custom")},
		},
		"jsonschema": {
			cfg:   map[string]any{"type": "jsonschema", "description": "d", "specs": []any{map[string]any{"schema": testdata(t, "schema.json")}}},
			flags: []string{"jsonschema", "--schema", "testdata/schema.json", "--description", "d"},
		},
		"openapi": {
			cfg:   map[string]any{"type": "openapi", "include": "^Pet", "specs": []any{map[string]any{"openapi": testdata(t, "petstore.yaml")}}},
			flags: []string{"openapi", "--openapi", testdata(t, "petstore.yaml"), "--include", "^Pet"},
		},
		"helm": {
			cfg:   map[string]any{"type": "helm", "extensionDir": testdata(t, "custom"), "specs": []any{map[string]any{"helm": map[string]any{"chart": testdata(t, "chart"), "schemaMode": "infer"}}}},
			flags: []string{"helm", "--chart", "testdata/chart", "--schema-mode", "infer", "--extension-dir", "testdata/custom"},
		},
	}
	for typ, tt := range tests {
		t.Run(typ, func(t *testing.T) {
			cfgPath := writeConfig(t, "lib", tt.cfg)
			_, stderr, err := run(t, "generate", "--config", cfgPath)
			require.NoError(t, err, stderr)

			out := filepath.Join(t.TempDir(), "lib")
			stdout, stderr, err := run(t, append([]string{"generate"}, append(tt.flags, "-o", out)...)...)
			require.NoError(t, err, stderr)
			assert.Empty(t, stdout, "nothing is written to stdout")

			want := readTree(t, filepath.Dir(cfgPath))
			assert.Contains(t, want, "main.libsonnet")
			assert.Equal(t, want, readTree(t, out))
		})
	}
}

func TestGenerateType(t *testing.T) {
	out := filepath.Join(t.TempDir(), "values")
	stdout, stderr, err := run(t, "--debug", "generate", "helm", "--chart", testdata(t, "chart"), "-o", out)
	require.NoError(t, err)
	assert.Empty(t, stdout, "logs never go to stdout")
	assert.Contains(t, stderr, "DEBU loaded chart")
	got := evalFile(t, out, `(import 'main.libsonnet').withReplicaCount(2)`)
	assert.Equal(t, map[string]any{"replicaCount": float64(2)}, got)

	for _, tt := range []struct {
		args []string
		err  string
	}{
		{[]string{"generate", "helm", "--chart", testdata(t, "chart"), "-o", out, "--schema-mode", "schema"}, "no values.schema.json"},
		{[]string{"generate", "helm", "--chart", testdata(t, "chart"), "-o", out, "--cert-file", "x"}, "together"},
		{[]string{"generate", "helm", "--chart", "app", "--repo", "oci://r/charts", "-o", out}, "set chart to oci://"},
		{[]string{"generate", "jsonschema", "--schema", testdata(t, "schema.json")}, `"output" not set`},
		{[]string{"generate", "jsonschema", "--schema", testdata(t, "missing.json"), "-o", out}, "missing.json"},
		{[]string{"generate", "jsonschema", "--schema", testdata(t, "schema.json"), "-o", out, "--name", "bad name"}, "library name"},
		{[]string{"generate", "kubernetes", "-o", out}, "exactly one of --crds and --openapi"},
		{[]string{"generate", "openapi", "--openapi", testdata(t, "petstore.yaml"), "--prefix", "x", "-o", out}, "flag provided but not defined"},
		{[]string{"jsonschema", "--schema", testdata(t, "schema.json")}, "flag provided but not defined"},
		{[]string{"helm", "--chart", testdata(t, "chart")}, "flag provided but not defined"},
		{[]string{"--target", "jsonschema"}, "flag provided but not defined"},
	} {
		_, _, err := run(t, tt.args...)
		require.ErrorContains(t, err, tt.err, tt.args)
	}
}

func TestGenerate_AllLibraryTypes(t *testing.T) {
	cfgPath := writeConfig(t, "demo", map[string]any{
		"type":  "helm",
		"specs": []any{map[string]any{"output": "0.1.0", "helm": map[string]any{"chart": testdata(t, "chart")}}},
	})
	_, stderr, err := run(t, "generate", "--config", cfgPath)
	require.NoError(t, err, stderr)
	got := evalFile(t, filepath.Join(filepath.Dir(cfgPath), "0.1.0"), `
local v = import 'main.libsonnet';
v.withReplicaCount(2) + v.image.withTag('1.0')`)
	assert.Equal(t, map[string]any{"replicaCount": float64(2), "image": map[string]any{"tag": "1.0"}}, got)

	cfgPath = writeConfig(t, "s", map[string]any{
		"type":  "jsonschema",
		"specs": []any{map[string]any{"output": "v1", "schema": testdata(t, "schema.json")}},
	})
	_, stderr, err = run(t, "generate", "--config", cfgPath)
	require.NoError(t, err, stderr)
	got = evalFile(t, filepath.Join(filepath.Dir(cfgPath), "v1"), `(import 'main.libsonnet').server.withPort(1)`)
	assert.Equal(t, map[string]any{"server": map[string]any{"port": float64(1)}}, got)
}

func TestGenerate_InvalidConfig(t *testing.T) {
	cfgPath := writeConfig(t, "x", map[string]any{"specs": []any{map[string]any{"output": "1", "crdz": []string{}}}})
	_, _, err := run(t, "generate", "--config", cfgPath)
	require.ErrorContains(t, err, "unknown field")

	cfgPath = filepath.Join(t.TempDir(), "config.json")
	require.NoError(t, os.WriteFile(cfgPath, []byte(`{"specs": [{"output": "1", "crds": ["a"]}]}`), 0o644))
	_, _, err = run(t, "generate", "--config", cfgPath)
	require.ErrorContains(t, err, "must be named <name>.libsonnet-gen.json")

	_, _, err = run(t, "generate")
	require.ErrorContains(t, err, "config")
}

func TestPasswordStdin(t *testing.T) {
	var out, errb bytes.Buffer
	cmd := NewRootCommandWithIO(strings.NewReader("s3cret\n"), &out, &errb)
	t.Setenv("HELM_CONFIG_HOME", t.TempDir())
	err := cmd.Run(context.Background(), []string{"libsonnet-gen", "generate", "helm", "--chart", testdata(t, "chart"), "-o", t.TempDir(), "--password-stdin"})
	require.ErrorContains(t, err, "requires --username")
}
