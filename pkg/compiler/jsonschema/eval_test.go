package jsonschema_test

import (
	"encoding/json"
	"strings"
	"testing"

	"github.com/google/go-jsonnet"
	jsv "github.com/santhosh-tekuri/jsonschema/v6"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/jsonschema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

// compileString compiles a JSON schema given as a string into a formatted
// libsonnet library.
func compileString(t *testing.T, schema string) string {
	t.Helper()
	doc, err := jsv.UnmarshalJSON(strings.NewReader(schema))
	require.NoError(t, err)

	c := jsv.NewCompiler()
	require.NoError(t, c.AddResource("mem://schema.json", doc))
	sch, err := c.Compile("mem://schema.json")
	require.NoError(t, err)

	lib := jsonschema.Library("", sch).String()
	formatted, err := writer.Format("lib.libsonnet", lib)
	require.NoError(t, err, "generated invalid jsonnet:\n%s", lib)
	return formatted
}

// eval evaluates expr with `lib` bound to the generated library.
func eval(t *testing.T, lib, expr string) string {
	t.Helper()
	vm := jsonnet.MakeVM()
	vm.Importer(&jsonnet.MemoryImporter{Data: map[string]jsonnet.Contents{
		"lib.libsonnet": jsonnet.MakeContents(lib),
	}})
	out, err := vm.EvaluateAnonymousSnippet("test.jsonnet", "local lib = import 'lib.libsonnet';\n"+expr)
	require.NoError(t, err, "library:\n%s", lib)
	return out
}

func assertEval(t *testing.T, lib, expr, want string) {
	t.Helper()
	got := eval(t, lib, expr)
	var g, w any
	require.NoError(t, json.Unmarshal([]byte(got), &g))
	require.NoError(t, json.Unmarshal([]byte(want), &w), "bad expectation")
	require.Equal(t, w, g, "expression: %s\nlibrary:\n%s", expr, lib)
}

func TestEval_ArbitraryPropertyNames(t *testing.T) {
	lib := compileString(t, `{
		"type": "object",
		"properties": {
			"$schema": {"type": "string"},
			"foo bar": {"type": "string"},
			"1st": {"type": "integer"},
			"@type": {"type": "string"},
			"snake_case": {"type": "string"},
			"self": {"type": "string"},
			"it's": {"type": "string"},
			"foo-bar": {"type": "string"},
			"fooBar": {"type": "string"},
			"URL": {"type": "string"}
		}
	}`)

	assertEval(t, lib, `lib.withSchema('s') + lib.withFooBar('canonical') + lib.withFooBar2('space') + lib.withFooBar3('dash')`,
		`{"$schema": "s", "fooBar": "canonical", "foo-bar": "dash", "foo bar": "space"}`)
	assertEval(t, lib, `lib.with1st(1) + lib.withType('t') + lib.withSnakeCase('x') + lib.withSelf('y') + lib.withItS('q') + lib.withURL('u')`,
		`{"1st": 1, "@type": "t", "snake_case": "x", "self": "y", "it's": "q", "URL": "u"}`)
}

func TestEval_NestedObjects(t *testing.T) {
	lib := compileString(t, `{
		"type": "object",
		"properties": {
			"server": {
				"type": "object",
				"properties": {
					"port": {"type": "integer"},
					"tls": {"type": "object", "properties": {"enabled": {"type": "boolean"}}}
				}
			}
		}
	}`)

	assertEval(t, lib, `lib.server.withPort(80) + lib.server.tls.withEnabled(true)`,
		`{"server": {"port": 80, "tls": {"enabled": true}}}`)
	assertEval(t, lib, `lib.server.withPort(80) + lib.withServerMixin({tls: {enabled: false}})`,
		`{"server": {"port": 80, "tls": {"enabled": false}}}`)
	assertEval(t, lib, `lib.server.withPort(80) + lib.withServer({tls: {}})`,
		`{"server": {"tls": {}}}`)
}

func TestEval_Maps(t *testing.T) {
	lib := compileString(t, `{
		"type": "object",
		"properties": {
			"labels": {"type": "object", "additionalProperties": {"type": "string"}},
			"annotations": {"additionalProperties": {"type": "string"}},
			"free": {"type": "object"}
		}
	}`)

	assertEval(t, lib, `lib.withLabels({a: '1'}) + lib.withLabelsMixin({b: '2'}) + lib.withAnnotations({x: 'y'}) + lib.withFree({})`,
		`{"labels": {"a": "1", "b": "2"}, "annotations": {"x": "y"}, "free": {}}`)
}

func TestEval_Arrays(t *testing.T) {
	for _, draft := range []string{
		"https://json-schema.org/draft/2020-12/schema",
		"http://json-schema.org/draft-07/schema#",
		"http://json-schema.org/draft-04/schema#",
	} {
		t.Run(draft, func(t *testing.T) {
			lib := compileString(t, `{
				"$schema": "`+draft+`",
				"type": "object",
				"properties": {
					"spec": {
						"type": "object",
						"properties": {
							"containers": {
								"type": "array",
								"items": {
									"type": "object",
									"properties": {"name": {"type": "string"}, "image": {"type": "string"}}
								}
							},
							"tags": {"type": "array", "items": {"type": "string"}}
						}
					}
				}
			}`)

			base := `lib.spec.withContainers([lib.spec.containers.withName('app') + lib.spec.containers.withImage('app:1'), {name: 'side', image: 'busybox'}])`
			assertEval(t, lib, base,
				`{"spec": {"containers": [{"name": "app", "image": "app:1"}, {"name": "side", "image": "busybox"}]}}`)
			assertEval(t, lib, base+` + lib.spec.mapContainersByName('app', function(c) c + {image: 'app:2'})`,
				`{"spec": {"containers": [{"name": "app", "image": "app:2"}, {"name": "side", "image": "busybox"}]}}`)
			assertEval(t, lib, `lib.spec.withTags('a') + lib.spec.withTagsMixin(['b']) + lib.spec.mapTags(function(t) 'x-' + t)`,
				`{"spec": {"tags": ["x-a", "x-b"]}}`)
		})
	}
}

func TestEval_RecursiveSchema(t *testing.T) {
	lib := compileString(t, `{
		"type": "object",
		"properties": {"root": {"$ref": "#/$defs/node"}},
		"$defs": {
			"node": {
				"type": "object",
				"properties": {
					"value": {"type": "string"},
					"child": {"$ref": "#/$defs/node"},
					"children": {"type": "array", "items": {"$ref": "#/$defs/node"}}
				}
			}
		}
	}`)

	assertEval(t, lib, `lib.root.withValue('a') + lib.root.withChild({value: 'b'})`,
		`{"root": {"value": "a", "child": {"value": "b"}}}`)
	assertEval(t, lib, `lib.root.withChildren([lib.root.children.withValue('c')])`,
		`{"root": {"children": [{"value": "c"}]}}`)
}

func TestEval_Composition(t *testing.T) {
	lib := compileString(t, `{
		"type": "object",
		"properties": {
			"all": {"allOf": [
				{"type": "object", "properties": {"a": {"type": "string"}}},
				{"properties": {"b": {"type": "integer"}}}
			]},
			"one": {"oneOf": [
				{"type": "object", "properties": {"c": {"type": "string"}}},
				{"type": "string"}
			]},
			"nullable": {"type": ["null", "object"], "properties": {"d": {"type": "string"}}},
			"ref": {"$ref": "#/$defs/thing", "description": "a thing"}
		},
		"$defs": {"thing": {"type": "object", "properties": {"e": {"type": "string"}}}}
	}`)

	assertEval(t, lib, `lib.all.withA('a') + lib.all.withB(1) + lib.one.withC('c') + lib.nullable.withD('d') + lib.ref.withE('e')`,
		`{"all": {"a": "a", "b": 1}, "one": {"c": "c"}, "nullable": {"d": "d"}, "ref": {"e": "e"}}`)
	assertEval(t, lib, `lib.withOne('plain')`, `{"one": "plain"}`)
}

func TestEval_DocComments(t *testing.T) {
	lib := compileString(t, `{
		"type": "object",
		"properties": {
			"level": {"type": "string", "description": "Log level.", "enum": ["debug", "info"], "default": "info"}
		}
	}`)
	require.Contains(t, lib, "// Log level.")
	require.Contains(t, lib, "// Allowed values: `\"debug\"`, `\"info\"`")
	require.Contains(t, lib, "// Default: `\"info\"`")
}
