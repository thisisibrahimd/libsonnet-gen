package jsonschema

import (
	"encoding/json"
	"math/big"
	"strings"

	jsv "github.com/santhosh-tekuri/jsonschema/v6"
)

// view is the flattened, generator-relevant information of a schema after
// following $ref and merging allOf/anyOf/oneOf members.
type view struct {
	types      map[string]bool // without "null"
	props      map[string]*jsv.Schema
	items      *jsv.Schema
	isMap      bool
	desc       string
	enum       []any
	def        *any
	deprecated bool
	// identity is the schema used to detect recursion
	identity *jsv.Schema
}

func (v *view) is(t string) bool { return v.types[t] }

// kind classifies how a property is rendered.
type kind int

const (
	kindScalar kind = iota // withX only
	kindObject             // object with known properties: namespace + withX + withXMixin
	kindMap                // object without known properties: withX + withXMixin
	kindArray              // withX, withXMixin, mapX[, mapXByName][, item namespace]
)

func (v *view) kind() kind {
	switch {
	case v.is("array") && !v.is("object"):
		return kindArray
	case len(v.props) > 0:
		return kindObject
	case v.is("object") || v.isMap:
		return kindMap
	case v.items != nil && len(v.types) == 0:
		return kindArray
	default:
		return kindScalar
	}
}

// flatten resolves references and merges composition keywords.
func flatten(s *jsv.Schema) view {
	v := view{types: map[string]bool{}, props: map[string]*jsv.Schema{}}
	v.identity = deref(s)
	v.merge(s, map[*jsv.Schema]bool{}, true)
	v.inferTypes()
	return v
}

// inferTypes derives the types of a schema that declares none from its
// structure or enum values.
func (v *view) inferTypes() {
	if len(v.types) > 0 {
		return
	}
	switch {
	case len(v.props) > 0 || v.isMap:
		v.types["object"] = true
	case v.items != nil:
		v.types["array"] = true
	default:
		for _, e := range v.enum {
			if t := jsonType(e); t != "" && t != "null" {
				v.types[t] = true
			}
		}
	}
}

// deref follows $ref, $dynamicRef and $recursiveRef chains.
func deref(s *jsv.Schema) *jsv.Schema {
	for i := 0; s != nil && i < 32; i++ {
		switch {
		case s.Ref != nil && isRefOnly(s):
			s = s.Ref
		case s.DynamicRef != nil && s.DynamicRef.Ref != nil && isRefOnly(s):
			s = s.DynamicRef.Ref
		case s.RecursiveRef != nil && isRefOnly(s):
			s = s.RecursiveRef
		default:
			return s
		}
	}
	return s
}

// isRefOnly reports whether s carries no structure besides its reference
// (annotations such as description are allowed).
func isRefOnly(s *jsv.Schema) bool {
	return s.Types == nil && len(s.Properties) == 0 && s.Items == nil && s.Items2020 == nil &&
		len(s.AllOf) == 0 && len(s.AnyOf) == 0 && len(s.OneOf) == 0 && s.AdditionalProperties == nil
}

// merge adds what s contributes to v, then follows references and
// composition keywords. Values already set win, so the schema itself takes
// precedence over what it references. Only primary schemas (not anyOf/oneOf
// alternatives) contribute a default.
func (v *view) merge(s *jsv.Schema, seen map[*jsv.Schema]bool, primary bool) {
	if s == nil || seen[s] {
		return
	}
	seen[s] = true

	v.mergeAnnotations(s, primary)
	v.mergeTypes(s)
	v.mergeProperties(s)
	v.mergeItems(s)

	for _, r := range references(s) {
		v.merge(r, seen, primary)
	}
	for _, m := range s.AllOf {
		v.merge(m, seen, primary)
	}
	// anyOf/oneOf/then/else: offer helpers for the union of all alternatives
	for _, m := range alternatives(s) {
		v.merge(m, seen, false)
	}
}

func (v *view) mergeAnnotations(s *jsv.Schema, primary bool) {
	if v.desc == "" {
		v.desc = describe(s)
	}
	if primary && s.Default != nil && v.def == nil {
		v.def = s.Default
	}
	if s.Deprecated {
		v.deprecated = true
	}
	if s.Enum != nil && v.enum == nil {
		v.enum = s.Enum.Values
	}
	if s.Const != nil && v.enum == nil {
		v.enum = []any{*s.Const}
	}
}

func (v *view) mergeTypes(s *jsv.Schema) {
	if s.Types == nil {
		return
	}
	for _, t := range s.Types.ToStrings() {
		if t == "null" || (t == "integer" && v.types["number"]) {
			continue
		}
		v.types[t] = true
	}
}

func (v *view) mergeProperties(s *jsv.Schema) {
	for k, p := range s.Properties {
		if _, ok := v.props[k]; !ok {
			v.props[k] = p
		}
	}
	if s.AdditionalProperties != nil {
		if b, ok := s.AdditionalProperties.(bool); !ok || b {
			v.isMap = true
		}
	}
	if len(s.PatternProperties) > 0 {
		v.isMap = true
	}
}

// mergeItems takes the item schema from items (a schema, or the first of a
// tuple before 2020-12), items (2020-12) or the first prefixItems schema.
func (v *view) mergeItems(s *jsv.Schema) {
	if v.items != nil {
		return
	}
	switch it := s.Items.(type) {
	case *jsv.Schema:
		v.items = it
	case []*jsv.Schema:
		if len(it) > 0 {
			v.items = it[0]
		}
	}
	if v.items == nil && s.Items2020 != nil {
		v.items = s.Items2020
	}
	if v.items == nil && len(s.PrefixItems) > 0 {
		v.items = s.PrefixItems[0]
	}
}

// references returns the schemas s refers to through $ref, $recursiveRef and
// $dynamicRef, in that order.
func references(s *jsv.Schema) []*jsv.Schema {
	refs := []*jsv.Schema{s.Ref, s.RecursiveRef}
	if s.DynamicRef != nil {
		refs = append(refs, s.DynamicRef.Ref)
	}
	return refs
}

// alternatives returns the anyOf, oneOf, then and else schemas of s.
func alternatives(s *jsv.Schema) []*jsv.Schema {
	out := make([]*jsv.Schema, 0, len(s.AnyOf)+len(s.OneOf)+2)
	out = append(out, s.AnyOf...)
	out = append(out, s.OneOf...)
	return append(out, s.Then, s.Else)
}

func describe(s *jsv.Schema) string {
	switch {
	case s.Title != "" && s.Description != "" && !strings.Contains(s.Description, s.Title):
		return s.Title + ": " + s.Description
	case s.Description != "":
		return s.Description
	default:
		return s.Title
	}
}

func jsonType(v any) string {
	switch v.(type) {
	case nil:
		return "null"
	case bool:
		return "boolean"
	case string:
		return "string"
	case json.Number, float64, float32, int, int64, *big.Rat, *big.Int:
		return "number"
	case []any:
		return "array"
	case map[string]any:
		return "object"
	}
	return ""
}
