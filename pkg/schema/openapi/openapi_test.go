package openapi_test

import (
	"context"
	"encoding/json"
	"regexp"
	"testing"

	"github.com/google/go-jsonnet"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/jsonschema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/openapi"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

func compile(t *testing.T, include *regexp.Regexp, files ...string) string {
	t.Helper()
	doc, err := openapi.Load(context.Background(), files...)
	require.NoError(t, err)
	schemas, err := openapi.Compile(context.Background(), doc, include)
	require.NoError(t, err)
	obj := jsonschema.Collection(schemas)
	out, err := writer.Format("lib.libsonnet", obj.String())
	require.NoError(t, err, obj.String())
	return out
}

func assertEval(t *testing.T, lib, expr, want string) {
	t.Helper()
	vm := jsonnet.MakeVM()
	vm.Importer(&jsonnet.MemoryImporter{Data: map[string]jsonnet.Contents{"lib.libsonnet": jsonnet.MakeContents(lib)}})
	got, err := vm.EvaluateAnonymousSnippet("t.jsonnet", "local lib = import 'lib.libsonnet';\n"+expr)
	require.NoError(t, err, lib)
	var g, w any
	require.NoError(t, json.Unmarshal([]byte(got), &g))
	require.NoError(t, json.Unmarshal([]byte(want), &w))
	assert.Equal(t, w, g, "expr: %s\nlib:\n%s", expr, lib)
}

func TestSwagger2(t *testing.T) {
	lib := compile(t, nil, "testdata/petstore-v2.json")
	assertEval(t, lib, `lib.Pet.withName('rex') + lib.Pet.category.withName('dogs') + lib.Pet.withTags([lib.Pet.tags.withName('a')]) + lib.Pet.withStatus('sold') + lib.Pet.withUpload('f')`,
		`{"name": "rex", "category": {"name": "dogs"}, "tags": [{"name": "a"}], "status": "sold", "upload": "f"}`)
	assert.Contains(t, lib, "pet status in the store")
	assert.NotContains(t, lib, "Status:", "schemas without properties are skipped")
}

func TestOpenAPI30YAML(t *testing.T) {
	lib := compile(t, nil, "testdata/petstore-v3.0.yaml")
	assertEval(t, lib, `lib.Pet.withName('rex') + lib.Pet.withId(1) + lib.Pet.withNickname(null) + lib.Pet.owner.withEmail('a@b') + lib.Pet.withXY('z')`,
		`{"name": "rex", "id": 1, "nickname": null, "owner": {"email": "a@b"}, "x/y": "z"}`)
	assertEval(t, lib, `lib.Owner.withPets([lib.Owner.pets.withName('p')])`, `{"pets": [{"name": "p"}]}`)
}

func TestOpenAPI31(t *testing.T) {
	lib := compile(t, nil, "testdata/v3.1.yaml")
	assertEval(t, lib, `lib.Node.withValue('v') + lib.Node.withMetaMixin({a: 'b'}) + lib.Node.withChildren([lib.Node.children.withValue('c')])`,
		`{"value": "v", "meta": {"a": "b"}, "children": [{"value": "c"}]}`)
}

func TestIncludeFilterAndMultipleDocuments(t *testing.T) {
	lib := compile(t, regexp.MustCompile(`^(Pet|Node)$`), "testdata/petstore-v2.json", "testdata/v3.1.yaml")
	assert.Contains(t, lib, "Pet:")
	assert.Contains(t, lib, "Node:")
	assert.NotContains(t, lib, "Category:")

	doc, err := openapi.Load(context.Background(), "testdata/petstore-v2.json")
	require.NoError(t, err)
	_, err = openapi.Compile(context.Background(), doc, regexp.MustCompile(`^Nope$`))
	require.Error(t, err)
}

func TestParseErrors(t *testing.T) {
	_, err := openapi.Parse([]byte(`{"info": {}}`), "x")
	require.ErrorContains(t, err, "not an OpenAPI document")
	_, err = openapi.Parse([]byte(`{"openapi": "4.0.0"}`), "x")
	require.ErrorContains(t, err, "unsupported OpenAPI version")
	_, err = openapi.Parse([]byte(`[1]`), "x")
	require.Error(t, err)
	_, err = openapi.Parse([]byte("a: [\n"), "x")
	require.Error(t, err)
}

func TestSanitize(t *testing.T) {
	got := openapi.Sanitize(map[string]any{
		"type":     "string",
		"nullable": true,
		"pattern":  "(?!x)",
		"format":   "email",
		"$ref":     "#/components/schemas/X",
		"items":    []any{map[string]any{"type": "file"}},
		"enum":     []any{},
	}).(map[string]any)
	assert.Equal(t, []any{"string", "null"}, got["type"])
	assert.Equal(t, "#/$defs/X", got["$ref"])
	assert.Equal(t, map[string]any{"type": "string"}, got["items"])
	assert.NotContains(t, got, "pattern")
	assert.NotContains(t, got, "enum")

	kept := schema.Sanitize(map[string]any{"$ref": "#/definitions/X", "$id": "x"}, schema.SanitizeOptions{}).(map[string]any)
	assert.Equal(t, "#/definitions/X", kept["$ref"])
	assert.Equal(t, "x", kept["$id"])
}
