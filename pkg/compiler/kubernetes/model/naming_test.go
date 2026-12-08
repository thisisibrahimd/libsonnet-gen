package model

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
)

func TestModsForProps_PreservesOriginalKeys(t *testing.T) {
	props := map[string]*swagger.Schema{
		"URL":       {Type: swagger.TypeString},
		"url":       {Type: swagger.TypeString},
		"my.dotted": {Type: swagger.TypeString},
		"foo-bar":   {Type: swagger.TypeString},
		"$ref":      {Type: swagger.TypeString},
		"list":      {Type: swagger.TypeArray},
		"missing":   nil,
		// object schemas with a stray "items" keyword are not arrays
		"dnsConfig": {Type: swagger.TypeObject, Items: &swagger.Schema{}, Props: map[string]*swagger.Schema{"a": {Type: swagger.TypeString}}},
	}
	mods := modsForProps(props, []string{"spec"}, false, false, map[*swagger.Schema]bool{})

	get := func(name string) Modifier {
		t.Helper()
		m, ok := mods[name].(Modifier)
		require.True(t, ok, "missing %s in %v", name, keys(mods))
		return m
	}
	assert.Equal(t, []string{"spec", "url"}, get("withUrl").Path, "canonical key keeps the natural name")
	assert.Equal(t, []string{"spec", "URL"}, get("withURL").Path, "clashing key is renamed, not dropped")
	assert.Equal(t, []string{"spec", "my.dotted"}, get("withMyDotted").Path, "dotted key is one field, not a path")
	assert.Equal(t, []string{"spec", "foo-bar"}, get("withFooBar").Path)
	assert.Equal(t, []string{"spec", "$ref"}, get("withRef").Path)
	assert.Equal(t, swagger.TypeArray, get("withList").Type, "arrays without items get setters")
	assert.Equal(t, []string{"spec", "missing"}, get("withMissing").Path, "nil schemas do not crash")
	assert.Contains(t, mods, "dnsConfig")
	assert.NotContains(t, mods, "dnsConfig2", "a property is generated once")
}

func TestModsForProps_RecursiveSchemaTerminates(t *testing.T) {
	node := &swagger.Schema{Type: swagger.TypeObject}
	node.Props = map[string]*swagger.Schema{
		"value":    {Type: swagger.TypeString},
		"child":    node,
		"children": {Type: swagger.TypeArray, Items: node},
	}
	mods := modsForProps(map[string]*swagger.Schema{"root": node}, nil, true, false, map[*swagger.Schema]bool{})
	root, ok := mods["root"].(Object)
	require.True(t, ok)
	child, ok := root.Fields["withChild"].(Modifier)
	require.True(t, ok, "recursive reference becomes a plain setter")
	assert.Equal(t, []string{"root", "child"}, child.Path)
}

func keys(m map[string]interface{}) []string {
	out := make([]string, 0, len(m))
	for k := range m {
		out = append(out, k)
	}
	return out
}
