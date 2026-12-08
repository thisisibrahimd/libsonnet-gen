// Package swagger loads Kubernetes OpenAPI documents (Swagger 2.0 and the
// OpenAPI 3.x documents served at /openapi/v3) into resolved schema
// definitions, the input of the Kubernetes compiler.
package swagger

import (
	"encoding/json"
	"log/slog"

	"github.com/mdobak/go-xerrors"

	"sigs.k8s.io/yaml"
)

// skipRefs contains definition references that should not be resolved.
// JSONSchemaProps entries are excluded because they are deeply recursive.
// ListMeta is excluded because list resources filter it out anyway.
var skipRefs = map[string]bool{
	// recursive
	"io.k8s.apiextensions-apiserver.pkg.apis.apiextensions.v1.JSONSchemaProps":      true,
	"io.k8s.apiextensions-apiserver.pkg.apis.apiextensions.v1beta1.JSONSchemaProps": true,

	// list will be filtered anyways
	"io.k8s.apimachinery.pkg.apis.meta.v1.ListMeta": true,
}

// OpenAPILoader parses OpenAPI documents into Definitions. It accepts
//
//   - Swagger / OpenAPI 2.0 documents (schemas under "definitions")
//   - OpenAPI 3.0 and 3.1 documents (schemas under "components.schemas"),
//     such as the per-group documents served by a Kubernetes API server at
//     /openapi/v3
//
// in either JSON or YAML encoding.
type OpenAPILoader struct {
	// Quiet suppresses warnings about unresolvable references.
	Quiet bool
}

// document is the part of an OpenAPI document holding schemas.
type document struct {
	Definitions Definitions `json:"definitions"`
	Components  struct {
		Schemas Definitions `json:"schemas"`
	} `json:"components"`
}

// Load unmarshals a Swagger/OpenAPI JSON or YAML blob and resolves all $ref
// references within its schemas, transitively (including inside nested
// inline schemas and array items). Known recursive refs (JSONSchemaProps,
// ListMeta) are left unresolved. References to missing definitions resolve
// to an untyped schema (and a warning is logged once per reference) so that
// the referring field still gets a generic modifier.
func (l *OpenAPILoader) Load(data []byte) (Definitions, error) {
	jsonData, err := toJSON(data)
	if err != nil {
		return nil, err
	}
	var doc document
	if err := json.Unmarshal(jsonData, &doc); err != nil {
		return nil, xerrors.Newf("failed to parse OpenAPI document: %w", err)
	}

	defs := doc.Definitions
	if defs == nil {
		defs = make(Definitions, len(doc.Components.Schemas))
	}
	// OpenAPI 3.x keeps its schemas under components.schemas
	for k, v := range doc.Components.Schemas {
		defs[k] = v
	}

	r := &resolver{
		defs:     defs,
		quiet:    l.Quiet,
		byRef:    map[string]*Schema{},
		resolved: map[*Schema]bool{},
		warned:   map[string]bool{},
	}
	for k, def := range defs {
		if def == nil {
			delete(defs, k)
			continue
		}
		defs[k] = r.resolve(def)
	}
	return defs, nil
}

// toJSON converts a JSON or YAML document into JSON.
func toJSON(data []byte) ([]byte, error) {
	if json.Valid(data) {
		return data, nil
	}
	out, err := yaml.YAMLToJSON(data)
	if err != nil {
		return nil, xerrors.Newf("document is neither valid JSON nor YAML: %w", err)
	}
	return out, nil
}

// resolver resolves the references of one document's definitions.
type resolver struct {
	defs     Definitions
	quiet    bool
	byRef    map[string]*Schema // resolved definitions by reference, to support recursive references
	resolved map[*Schema]bool
	warned   map[string]bool
}

// resolve returns d with all references (transitively) resolved.
func (r *resolver) resolve(d *Schema) *Schema {
	if d == nil {
		return nil
	}
	if d.DollarRef != nil {
		return r.get(d)
	}

	d = r.flattenAllOf(d)

	if r.resolved[d] {
		return d
	}
	r.resolved[d] = true

	for key, prop := range d.Props {
		d.Props[key] = r.resolve(prop)
		if d.Props[key] == nil {
			d.Props[key] = &Schema{}
		}
	}
	d.Items = r.resolve(d.Items)
	return d
}

// flattenAllOf merges `allOf` members into the schema. OpenAPI v3 documents
// (including Kubernetes' /openapi/v3) wrap references that carry a sibling
// description or default as `{"allOf": [{"$ref": ...}], "description": ...}`.
func (r *resolver) flattenAllOf(d *Schema) *Schema {
	if len(d.AllOf) == 0 {
		return d
	}
	members := d.AllOf
	d.AllOf = nil

	// a lone reference without own structure: use the referenced schema
	if len(members) == 1 && members[0] != nil && members[0].DollarRef != nil &&
		len(d.Props) == 0 && d.Items == nil && (d.Type == "" || d.Type == TypeObject) {
		return r.get(members[0])
	}

	for _, m := range members {
		if m = r.resolve(m); m != nil {
			d.mergeMissing(m)
		}
	}
	return d
}

// mergeMissing copies what d does not define yet from m.
func (d *Schema) mergeMissing(m *Schema) {
	if d.Type == "" {
		d.Type = m.Type
	}
	if d.Desc == "" {
		d.Desc = m.Desc
	}
	if d.Items == nil {
		d.Items = m.Items
	}
	if len(d.XGvk) == 0 {
		d.XGvk = m.XGvk
	}
	for k, v := range m.Props {
		if d.Props == nil {
			d.Props = make(map[string]*Schema)
		}
		if _, ok := d.Props[k]; !ok {
			d.Props[k] = v
		}
	}
}

func (r *resolver) get(prop *Schema) *Schema {
	if prop == nil || prop.DollarRef == nil {
		return prop
	}

	ref := prop.Ref()
	if skipRefs[ref] {
		return prop
	}
	if rs, ok := r.byRef[ref]; ok {
		return rs
	}

	rs := r.defs[ref]
	if rs == nil {
		// unresolvable reference: degrade to an untyped field
		if !r.warned[ref] && !r.quiet {
			slog.Warn("unable to resolve $ref, treating field as untyped", slog.String("ref", *prop.DollarRef))
		}
		r.warned[ref] = true
		rs = &Schema{Desc: prop.Desc}
		r.byRef[ref] = rs
		return rs
	}

	rs.ResolvedRef = ref
	r.byRef[ref] = rs
	return r.resolve(rs)
}
