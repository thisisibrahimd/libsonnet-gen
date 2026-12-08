package schema_test

import (
	"context"
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
)

func TestCompile_YAMLAndUnsupportedRegex(t *testing.T) {
	path := filepath.Join(t.TempDir(), "schema.yaml")
	require.NoError(t, os.WriteFile(path, []byte(`
type: object
properties:
  name:
    type: string
    pattern: "^(?!-)[a-z-]+$" # lookahead: not supported by Go's regexp
`), 0o644))

	sch, err := schema.Compile(context.Background(), path)
	require.NoError(t, err)
	assert.Contains(t, sch.Properties, "name")
}

func TestUnmarshal(t *testing.T) {
	doc, err := schema.Unmarshal([]byte("a: 1\n"))
	require.NoError(t, err)
	assert.Contains(t, doc, "a")

	_, err = schema.Unmarshal([]byte("a: [\n"))
	require.Error(t, err)
}

func TestSanitize(t *testing.T) {
	got := schema.Sanitize(map[string]any{
		"type":              []any{"string", "bogus", "string"},
		"x-vendor":          true,
		"required":          []any{"a"},
		"patternProperties": map[string]any{"(?!x)": map[string]any{"type": "integer"}},
		"prefixItems":       []any{map[string]any{"type": "file"}},
		"$id":               "https://example.com/s.json",
	}, schema.SanitizeOptions{DropIDs: true}).(map[string]any)

	assert.Equal(t, []any{"string"}, got["type"])
	assert.Equal(t, map[string]any{"^0$": map[string]any{"type": "integer"}}, got["patternProperties"])
	assert.Equal(t, map[string]any{"type": "string"}, got["items"])
	assert.NotContains(t, got, "x-vendor")
	assert.NotContains(t, got, "required")
	assert.NotContains(t, got, "$id")
	assert.Equal(t, true, schema.Sanitize(true, schema.SanitizeOptions{}))
}
