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

func TestJSONSchemaCommand(t *testing.T) {
	stdout, stderr, err := run(t, "--debug", "jsonschema", "--schema", testdata(t, "schema.json"))
	require.NoError(t, err)
	assert.Contains(t, stdout, "withName(name)")
	assert.NotContains(t, stdout, "compiling JSON Schema", "logs never go to stdout")
	assert.Contains(t, stderr, "DEBU compiling JSON Schema")

	out := filepath.Join(t.TempDir(), "sub", "lib.libsonnet")
	_, _, err = run(t, "jsonschema", "--schema", testdata(t, "schema.json"), "-o", out)
	require.NoError(t, err)
	assert.FileExists(t, out)

	_, _, err = run(t, "--target", "jsonschema")
	require.ErrorContains(t, err, "flag provided but not defined", "the legacy --target flag is gone")

	_, _, err = run(t, "jsonschema", "--schema", testdata(t, "missing.json"))
	require.Error(t, err)
}

func TestHelmCommand_LocalChart(t *testing.T) {
	stdout, _, err := run(t, "helm", "--chart", testdata(t, "chart"))
	require.NoError(t, err)
	assert.Contains(t, stdout, "// Number of replicas")
	assert.Contains(t, stdout, "withReplicaCount(replicaCount)")
	assert.Contains(t, stdout, "withTag(tag)")

	_, _, err = run(t, "helm", "--chart", testdata(t, "chart"), "--schema-mode", "schema")
	require.ErrorContains(t, err, "no values.schema.json")
	_, _, err = run(t, "helm", "--chart", testdata(t, "chart"), "--cert-file", "x")
	require.ErrorContains(t, err, "together")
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
	err := cmd.Run(context.Background(), []string{"libsonnet-gen", "helm", "--chart", testdata(t, "chart"), "--password-stdin"})
	require.ErrorContains(t, err, "requires --username")
}
