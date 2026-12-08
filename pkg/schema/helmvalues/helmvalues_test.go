package helmvalues

import (
	"context"
	"encoding/json"
	"testing"

	"github.com/google/go-jsonnet"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/jsonschema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/chart"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/helmtest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

// compileChart compiles the values schema of c into a formatted library.
func compileChart(t *testing.T, c *chart.Chart) string {
	t.Helper()
	sch, err := Schema(context.Background(), c, config.SchemaModeAuto)
	require.NoError(t, err)
	lib := jsonschema.Library("", sch)
	out, err := writer.Format("values.libsonnet", lib.String())
	require.NoError(t, err, lib.String())
	return out
}

func evalJSON(t *testing.T, lib, expr string) any {
	t.Helper()
	vm := jsonnet.MakeVM()
	vm.Importer(&jsonnet.MemoryImporter{Data: map[string]jsonnet.Contents{"lib.libsonnet": jsonnet.MakeContents(lib)}})
	out, err := vm.EvaluateAnonymousSnippet("t.jsonnet", "local lib = import 'lib.libsonnet';\n"+expr)
	require.NoError(t, err, lib)
	var v any
	require.NoError(t, json.Unmarshal([]byte(out), &v))
	return v
}

func assertEval(t *testing.T, lib, expr, want string) {
	t.Helper()
	var w any
	require.NoError(t, json.Unmarshal([]byte(want), &w))
	assert.Equal(t, w, evalJSON(t, lib, expr), "expr: %s\nlib:\n%s", expr, lib)
}

func prop(t *testing.T, s map[string]any, path ...string) map[string]any {
	t.Helper()
	cur := s
	for _, p := range path {
		props, ok := cur["properties"].(map[string]any)
		require.True(t, ok, "no properties at %s", p)
		cur, ok = props[p].(map[string]any)
		require.True(t, ok, "no property %s", p)
	}
	return cur
}

func TestInfer_Types(t *testing.T) {
	s, err := Infer([]byte(`
replicaCount: 1
ratio: 0.5
enabled: true
name: app
quotedNumber: "1"
quotedBool: "true"
nothing: null
tilde: ~
nodeSelector: {}
tolerations: []
image:
  repository: nginx
  tag: ""
ports:
  - name: http
    port: 80
  - name: metrics
    port: 9090
    path: /metrics
mixed: [1, "a"]
nums: [1, 2.5]
`))
	require.NoError(t, err)

	assert.Equal(t, "integer", prop(t, s, "replicaCount")["type"])
	assert.Equal(t, "number", prop(t, s, "ratio")["type"])
	assert.Equal(t, "boolean", prop(t, s, "enabled")["type"])
	assert.Equal(t, "string", prop(t, s, "name")["type"])
	assert.Equal(t, "string", prop(t, s, "quotedNumber")["type"])
	assert.Equal(t, "string", prop(t, s, "quotedBool")["type"])
	assert.NotContains(t, prop(t, s, "nothing"), "type")
	assert.NotContains(t, prop(t, s, "tilde"), "type")
	assert.Equal(t, true, prop(t, s, "nodeSelector")["additionalProperties"])
	assert.Equal(t, "array", prop(t, s, "tolerations")["type"])
	assert.Equal(t, "string", prop(t, s, "image", "tag")["type"])
	assert.EqualValues(t, 1, prop(t, s, "replicaCount")["default"])

	items := prop(t, s, "ports")["items"].(map[string]any)
	assert.Contains(t, items["properties"], "path", "list item schema is the union of all elements")
	assert.Contains(t, items["properties"], "port")
	assert.Equal(t, []any{"integer", "string"}, prop(t, s, "mixed")["items"].(map[string]any)["type"])
	assert.Equal(t, "number", prop(t, s, "nums")["items"].(map[string]any)["type"])
}

func TestInfer_AnchorsAndMergeKeys(t *testing.T) {
	s, err := Infer([]byte(`
defaults: &defaults
  cpu: 100m
  memory: 128Mi
web:
  <<: *defaults
  replicas: 2
worker: *defaults
`))
	require.NoError(t, err)
	assert.Equal(t, "string", prop(t, s, "web", "cpu")["type"])
	assert.Equal(t, "integer", prop(t, s, "web", "replicas")["type"])
	assert.Equal(t, "string", prop(t, s, "worker", "memory")["type"])
}

func TestInfer_HelmDocsComments(t *testing.T) {
	s, err := Infer([]byte(`
# -- Number of replicas
# spanning two lines
replicaCount: 1
image:
  # -- Image repository
  # @default -- chart appVersion
  tag: ""
# not documented with helm-docs
other: 1
inline: 2 # -- Inline description
`))
	require.NoError(t, err)
	assert.Equal(t, "Number of replicas spanning two lines", prop(t, s, "replicaCount")["description"])
	assert.Equal(t, "Image repository (default: chart appVersion)", prop(t, s, "image", "tag")["description"])
	assert.NotContains(t, prop(t, s, "other"), "description")
	assert.Equal(t, "Inline description", prop(t, s, "inline")["description"])
}

func TestInfer_PlainComments(t *testing.T) {
	s, err := Infer([]byte(`
# Number of replicas to run
replicaCount: 1

# Resource requests and limits
# limits:
#   cpu: 100m
resources: {}

port: 80 # The service port
`))
	require.NoError(t, err)
	assert.Equal(t, "Number of replicas to run", prop(t, s, "replicaCount")["description"])
	assert.Equal(t, "Resource requests and limits", prop(t, s, "resources")["description"], "commented-out YAML is ignored")
	assert.Equal(t, "The service port", prop(t, s, "port")["description"])
}

func TestInfer_BitnamiParams(t *testing.T) {
	s, err := Infer([]byte(`
## @param global.imageRegistry Global Docker image registry
## @param global.storageClass Global StorageClass
##
global:
  imageRegistry: ""
  storageClass: ""

## @section Common parameters
##

## @param fullnameOverride String to fully override the name
##
fullnameOverride: ""
# a plain comment is not used in annotated files
other: 1
args:
#   -- not a helm-docs comment
  - x
`))
	require.NoError(t, err)
	assert.Equal(t, "Global Docker image registry", prop(t, s, "global", "imageRegistry")["description"])
	assert.Equal(t, "Global StorageClass", prop(t, s, "global", "storageClass")["description"])
	assert.Equal(t, "String to fully override the name", prop(t, s, "fullnameOverride")["description"])
	assert.NotContains(t, prop(t, s, "other"), "description")
}

func TestInfer_Invalid(t *testing.T) {
	_, err := Infer([]byte("- a\n- b\n"))
	require.Error(t, err)
	_, err = Infer([]byte("a: [\n"))
	require.Error(t, err)

	s, err := Infer(nil)
	require.NoError(t, err)
	assert.Equal(t, "object", s["type"])
}

func TestSchema_InferredLibraryEvaluates(t *testing.T) {
	c := &chart.Chart{Metadata: chart.Metadata{Name: "app"}, Values: []byte(`
replicaCount: 1
image:
  repository: nginx
  tag: ""
podAnnotations: {}
service.beta/weird-key: x
env:
  - name: A
    value: "1"
`)}
	lib := compileChart(t, c)

	assertEval(t, lib, `lib.withReplicaCount(3) + lib.image.withTag('1.27') + lib.withPodAnnotationsMixin({a: 'b'}) + lib.withServiceBetaWeirdKey('y')`,
		`{"replicaCount": 3, "image": {"tag": "1.27"}, "podAnnotations": {"a": "b"}, "service.beta/weird-key": "y"}`)
	assertEval(t, lib, `lib.withEnv([lib.env.withName('A') + lib.env.withValue('1'), {name: 'B', value: '2'}]) + lib.mapEnvByName('B', function(e) e + {value: '3'})`,
		`{"env": [{"name": "A", "value": "1"}, {"name": "B", "value": "3"}]}`)
	assertEval(t, lib, `lib.withImage({repository: 'r'}) + lib.withImageMixin({tag: 't'})`,
		`{"image": {"repository": "r", "tag": "t"}}`)
}

const explicitSchema = `{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "properties": {
    "replicaCount": {"type": "integer", "description": "From schema"},
    "name": {"type": "string", "pattern": "^(?!-)[a-z-]+$"},
    "image": {"$ref": "#/definitions/image"}
  },
  "definitions": {
    "image": {"type": "object", "properties": {"repository": {"type": "string"}}}
  }
}`

func TestDocument_Modes(t *testing.T) {
	c := &chart.Chart{
		Metadata: chart.Metadata{Name: "app"},
		Values:   []byte("# -- From values\nreplicaCount: 1\nonlyInValues: true\n"),
		Schema:   []byte(explicitSchema),
	}

	auto, err := Document(c, config.SchemaModeAuto)
	require.NoError(t, err)
	assert.NotContains(t, auto["properties"], "onlyInValues")

	inferred, err := Document(c, config.SchemaModeInfer)
	require.NoError(t, err)
	assert.Contains(t, inferred["properties"], "onlyInValues")
	assert.NotContains(t, inferred["properties"], "name")

	merged, err := Document(c, config.SchemaModeMerge)
	require.NoError(t, err)
	assert.Contains(t, merged["properties"], "onlyInValues")
	assert.Contains(t, merged["properties"], "name")
	assert.Equal(t, "From schema", prop(t, merged, "replicaCount")["description"], "schema wins")

	_, err = Document(&chart.Chart{Values: []byte("a: 1")}, config.SchemaModeSchema)
	require.Error(t, err)
}

func TestSchema_ExplicitSchemaWithLookaheadAndRefs(t *testing.T) {
	c := &chart.Chart{Metadata: chart.Metadata{Name: "app"}, Values: []byte("replicaCount: 1\n"), Schema: []byte(explicitSchema)}
	lib := compileChart(t, c)
	assertEval(t, lib, `lib.withName('a') + lib.image.withRepository('r') + lib.withReplicaCount(2)`,
		`{"name": "a", "image": {"repository": "r"}, "replicaCount": 2}`)
	assert.Contains(t, lib, "From schema")
}

func TestSchema_BrokenSchemaFallsBack(t *testing.T) {
	// "required: true" and a bogus type make the schema invalid under
	// draft-07; the reduced schema still compiles.
	c := &chart.Chart{
		Metadata: chart.Metadata{Name: "app"},
		Values:   []byte("fromValues: 1\n"),
		Schema:   []byte(`{"$schema": "http://json-schema.org/draft-07/schema#", "type": "object", "properties": {"a": {"type": "strin", "required": true}, "b": {"type": "string"}}}`),
	}
	lib := compileChart(t, c)
	assertEval(t, lib, `lib.withA(1) + lib.withB('x')`, `{"a": 1, "b": "x"}`)

	// unparseable schema in auto mode: infer from values instead
	c.Schema = []byte(`{"type": "object", "properties": {"a": {"$ref": "#/does/not/exist"}}}`)
	lib = compileChart(t, c)
	assertEval(t, lib, `lib.withFromValues(2)`, `{"fromValues": 2}`)

	_, err := Schema(context.Background(), c, config.SchemaModeSchema)
	require.Error(t, err)
}

func TestSchema_Subcharts(t *testing.T) {
	redis := helmtest.Archive(t, map[string]string{
		"redis/Chart.yaml":  "apiVersion: v2\nname: redis\nversion: 1.0.0\n",
		"redis/values.yaml": "port: 6379\n",
	})
	c, err := chart.LoadArchive(helmtest.Archive(t, map[string]string{
		"app/Chart.yaml":                       "apiVersion: v2\nname: app\nversion: 0.1.0\ndependencies:\n  - name: redis\n    alias: cache\n    version: 1.0.0\n",
		"app/values.yaml":                      "replicaCount: 1\n",
		"app/charts/redis-1.0.0.tgz":           string(redis),
		"app/charts/common/Chart.yaml":         "apiVersion: v2\nname: common\nversion: 2.0.0\n",
		"app/charts/common/values.yaml":        "global: {}\nlabels: {}\n",
		"app/charts/common/values.schema.json": `{"type": "object", "properties": {"labels": {"type": "object"}}}`,
	}))
	require.NoError(t, err)

	lib := compileChart(t, c)
	assertEval(t, lib, `lib.withReplicaCount(2) + lib.cache.withPort(1) + lib.common.withLabels({a: 'b'})`,
		`{"replicaCount": 2, "cache": {"port": 1}, "common": {"labels": {"a": "b"}}}`)
}
