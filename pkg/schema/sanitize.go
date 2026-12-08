package schema

import (
	"fmt"

	"github.com/samber/lo"
)

// SanitizeOptions adapts Sanitize to the kind of document being reduced.
type SanitizeOptions struct {
	// RewriteRef, when set, rewrites every $ref value (e.g. OpenAPI's
	// #/components/schemas/X to #/$defs/X).
	RewriteRef func(ref string) string
	// DropIDs removes $id, id and $anchor. Use it when schemas are moved
	// into another document, where their identifiers would change the base
	// URI of references.
	DropIDs bool
}

// Sanitize reduces a JSON Schema (or an OpenAPI schema) to the keywords used
// for code generation, so that schemas a strict JSON Schema compiler would
// reject (unknown or misspelled keywords, vendor extensions, invalid
// patterns, OpenAPI dialects) still compile:
//
//   - structure (properties, items, additionalProperties, $defs,
//     allOf/anyOf/oneOf, $ref) and annotations (title, description, default,
//     const, enum, deprecated) are kept; everything else is dropped
//   - `nullable: true` (OpenAPI 3.0) adds "null" to the type
//   - Swagger's `type: file` becomes a string; unknown types are dropped
//   - patternProperties keep their schemas under placeholder patterns
//   - tuple items (an items list or prefixItems) use their first schema
func Sanitize(v any, opts SanitizeOptions) any {
	return sanitizer{opts}.value(v)
}

type sanitizer struct{ SanitizeOptions }

func (s sanitizer) value(v any) any {
	switch t := v.(type) {
	case bool:
		return t
	case map[string]any:
		return s.object(t)
	default:
		return map[string]any{}
	}
}

func (s sanitizer) object(m map[string]any) map[string]any {
	out := map[string]any{}
	for k, v := range m {
		if kept, ok := s.keyword(k, v); ok {
			out[k] = kept
		}
	}
	if items, ok := s.items(m); ok {
		out["items"] = items
	}
	if nullable, _ := m["nullable"].(bool); nullable {
		addNull(out)
	}
	return out
}

// keyword returns the sanitized value of keyword k, and whether to keep it.
func (s sanitizer) keyword(k string, v any) (any, bool) {
	switch k {
	case "$ref":
		return s.ref(v)
	case "$id", "id", "$anchor":
		if s.DropIDs {
			return nil, false
		}
		return stringValue(v)
	case "type":
		t := sanitizeType(v)
		return t, t != nil
	case "title", "description":
		return stringValue(v)
	case "default", "const":
		return v, true
	case "deprecated":
		b, ok := v.(bool)
		return b, ok
	case "enum":
		arr, ok := v.([]any)
		return arr, ok && len(arr) > 0
	case "properties", "$defs", "definitions":
		return s.schemaMap(v, false)
	case "patternProperties":
		return s.schemaMap(v, true)
	case "additionalProperties":
		return s.value(v), true
	case "allOf", "anyOf", "oneOf":
		return s.schemaList(v)
	}
	return nil, false
}

func (s sanitizer) ref(v any) (any, bool) {
	ref, ok := v.(string)
	if !ok {
		return nil, false
	}
	if s.RewriteRef != nil {
		ref = s.RewriteRef(ref)
	}
	return ref, true
}

// schemaMap sanitizes a map of schemas. With placeholderKeys, the keys (regular
// expressions the generator never evaluates) are replaced by valid ones.
func (s sanitizer) schemaMap(v any, placeholderKeys bool) (any, bool) {
	m, ok := v.(map[string]any)
	if !ok {
		return nil, false
	}
	out := make(map[string]any, len(m))
	for k, sub := range m {
		if placeholderKeys {
			k = fmt.Sprintf("^%d$", len(out))
		}
		out[k] = s.value(sub)
	}
	return out, true
}

func (s sanitizer) schemaList(v any) (any, bool) {
	arr, ok := v.([]any)
	if !ok || len(arr) == 0 {
		return nil, false
	}
	return lo.Map(arr, func(a any, _ int) any { return s.value(a) }), true
}

// items returns the item schema: items itself, or the first schema of tuple
// validation (an items list before 2020-12, prefixItems since).
func (s sanitizer) items(m map[string]any) (any, bool) {
	switch it := m["items"].(type) {
	case nil:
	case []any:
		if len(it) > 0 {
			return s.value(it[0]), true
		}
		return nil, false
	default:
		return s.value(it), true
	}
	if arr, ok := m["prefixItems"].([]any); ok && len(arr) > 0 {
		return s.value(arr[0]), true
	}
	return nil, false
}

func stringValue(v any) (any, bool) {
	str, ok := v.(string)
	return str, ok
}

func addNull(out map[string]any) {
	switch t := out["type"].(type) {
	case string:
		out["type"] = []any{t, "null"}
	case []any:
		out["type"] = append(t, "null")
	}
}

var validTypes = map[string]bool{
	"object": true, "array": true, "string": true, "integer": true,
	"number": true, "boolean": true, "null": true,
}

// sanitizeType keeps valid JSON Schema types, maps Swagger's "file" to
// "string" and returns nil when nothing valid remains.
func sanitizeType(v any) any {
	switch t := v.(type) {
	case string:
		if c := convertType(t); c != "" {
			return c
		}
	case []any:
		var out []any
		seen := map[string]bool{}
		for _, x := range t {
			if str, ok := x.(string); ok {
				if c := convertType(str); c != "" && !seen[c] {
					seen[c] = true
					out = append(out, c)
				}
			}
		}
		if len(out) > 0 {
			return out
		}
	}
	return nil
}

func convertType(t string) string {
	if t == "file" {
		return "string"
	}
	if validTypes[t] {
		return t
	}
	return ""
}
