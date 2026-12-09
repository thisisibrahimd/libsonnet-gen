// Package crd converts Kubernetes CustomResourceDefinitions into the schema
// definitions consumed by the Kubernetes compiler.
package crd

import (
	"bytes"
	_ "embed"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"maps"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	goyaml "gopkg.in/yaml.v3"
	apiextensionsv1 "k8s.io/apiextensions-apiserver/pkg/apis/apiextensions/v1"
	apiextensionsv1beta1 "k8s.io/apiextensions-apiserver/pkg/apis/apiextensions/v1beta1"
	"sigs.k8s.io/yaml"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
)

//go:embed objectmeta.json
var objectmeta []byte

// Loader parses Kubernetes CustomResourceDefinition YAML manifests into
// Definitions. It injects the ObjectMeta definition as the metadata of every
// custom resource.
type Loader struct {
	objectMeta *swagger.Schema
}

// typeMeta is used to sniff the kind of each YAML document.
type typeMeta struct {
	APIVersion string            `json:"apiVersion"`
	Kind       string            `json:"kind"`
	Items      []json.RawMessage `json:"items"`
}

// Load parses one or more CRD YAML/JSON documents and returns a swagger.Definitions
// map keyed by reversed-group.version.Kind (e.g. "io.cert-manager.v1.Certificate").
//
// Supported inputs:
//   - multi-document YAML (separated by ---); documents that are not CRDs
//     (e.g. Deployments in an install bundle) and empty documents are skipped
//   - apiextensions.k8s.io/v1 and apiextensions.k8s.io/v1beta1 CRDs
//   - `kind: List` documents containing CRDs (e.g. `kubectl get crd -o yaml`)
//
// For each CRD version, the OpenAPI v3 schema is converted to a swagger.Schema tree
// with nested properties and array items recursively processed. Versions
// without a schema are skipped with a warning.
func (c *Loader) Load(manifest []byte) (swagger.Definitions, error) {
	docs, err := c.splitYAML(manifest)
	if err != nil {
		return nil, xerrors.Newf("failed to split YAML documents: %w", err)
	}

	if err := c.loadObjectMeta(); err != nil {
		return nil, err
	}

	defs := make(swagger.Definitions)
	for _, doc := range docs {
		if err := c.loadDocument(doc, defs); err != nil {
			return nil, err
		}
	}
	return defs, nil
}

func (c *Loader) loadDocument(doc []byte, defs swagger.Definitions) error {
	var tm typeMeta
	if err := json.Unmarshal(doc, &tm); err != nil {
		return xerrors.Newf("failed to parse document: %w", err)
	}

	switch {
	case tm.Kind == "List" || strings.HasSuffix(tm.Kind, "List") && len(tm.Items) > 0:
		for _, item := range tm.Items {
			if err := c.loadDocument(item, defs); err != nil {
				return err
			}
		}
		return nil
	case tm.Kind != "CustomResourceDefinition":
		if tm.Kind != "" {
			slog.Debug("skipping non-CRD document", slog.String("kind", tm.Kind))
		}
		return nil
	}

	var crd apiextensionsv1.CustomResourceDefinition
	switch tm.APIVersion {
	case "apiextensions.k8s.io/v1beta1":
		converted, err := convertV1beta1(doc)
		if err != nil {
			return err
		}
		crd = *converted
	default:
		if err := json.Unmarshal(doc, &crd); err != nil {
			return xerrors.Newf("failed to parse CustomResourceDefinition: %w", err)
		}
	}

	c.addCRD(crd, defs)
	return nil
}

func (c *Loader) addCRD(d apiextensionsv1.CustomResourceDefinition, defs swagger.Definitions) {
	toReverse := strings.Split(d.Spec.Group, ".")
	reversed := make([]string, 0, len(toReverse)+2)
	for i := range toReverse {
		reversed = append(reversed, toReverse[len(toReverse)-1-i])
	}

	for _, version := range d.Spec.Versions {
		if version.Schema == nil || version.Schema.OpenAPIV3Schema == nil {
			slog.Warn("CRD version has no openAPIV3Schema, skipping",
				slog.String("crd", d.Name), slog.String("version", version.Name))
			continue
		}
		schema := version.Schema.OpenAPIV3Schema

		nameArray := append(append([]string{}, reversed...), version.Name, d.Spec.Names.Kind)
		name := strings.Join(nameArray, ".")

		scope := fmt.Sprint(d.Spec.Scope)

		defs[name] = &swagger.Schema{
			Type:  swagger.Type(schema.Type),
			Desc:  schema.Description,
			Props: c.propToSchema(schema.Properties, true),
			Items: c.itemsToSchema(schema.Items),
			Scope: &scope,
			XGvk: []swagger.XGvk{
				{
					Group:   d.Spec.Group,
					Kind:    d.Spec.Names.Kind,
					Version: version.Name,
				},
			},
		}
	}
}

// convertV1beta1 converts an apiextensions.k8s.io/v1beta1 CRD into the v1
// representation, moving the top-level validation schema into each version.
func convertV1beta1(doc []byte) (*apiextensionsv1.CustomResourceDefinition, error) {
	var old apiextensionsv1beta1.CustomResourceDefinition
	if err := json.Unmarshal(doc, &old); err != nil {
		return nil, xerrors.Newf("failed to parse v1beta1 CustomResourceDefinition: %w", err)
	}

	crd := &apiextensionsv1.CustomResourceDefinition{}
	crd.Name = old.Name
	crd.Spec.Group = old.Spec.Group
	crd.Spec.Names.Kind = old.Spec.Names.Kind
	crd.Spec.Scope = apiextensionsv1.ResourceScope(old.Spec.Scope)

	versions := old.Spec.Versions
	if len(versions) == 0 && old.Spec.Version != "" {
		versions = []apiextensionsv1beta1.CustomResourceDefinitionVersion{{Name: old.Spec.Version}}
	}

	for _, v := range versions {
		validation := v.Schema
		if validation == nil {
			validation = old.Spec.Validation
		}
		nv := apiextensionsv1.CustomResourceDefinitionVersion{Name: v.Name}
		if validation != nil && validation.OpenAPIV3Schema != nil {
			// the JSON representation of both schema types is identical
			raw, err := json.Marshal(validation.OpenAPIV3Schema)
			if err != nil {
				return nil, xerrors.Newf("failed to convert v1beta1 schema: %w", err)
			}
			props := &apiextensionsv1.JSONSchemaProps{}
			if err := json.Unmarshal(raw, props); err != nil {
				return nil, xerrors.Newf("failed to convert v1beta1 schema: %w", err)
			}
			nv.Schema = &apiextensionsv1.CustomResourceValidation{OpenAPIV3Schema: props}
		}
		crd.Spec.Versions = append(crd.Spec.Versions, nv)
	}
	return crd, nil
}

func (c *Loader) loadObjectMeta() error {
	if c.objectMeta != nil {
		return nil
	}
	// the embedded ObjectMeta intentionally omits ManagedFieldsEntry
	loader := &swagger.OpenAPILoader{Quiet: true}
	definitions, err := loader.Load(objectmeta)
	if err != nil {
		return err
	}

	c.objectMeta = definitions["io.k8s.apimachinery.pkg.apis.meta.v1.ObjectMeta"]
	return nil
}

func (c *Loader) propToSchema(prop map[string]apiextensionsv1.JSONSchemaProps, addObjectMeta bool) swagger.Definitions {
	s := make(swagger.Definitions, len(prop))

	for key, value := range prop {
		s[key] = c.toSchema(value)
	}
	if addObjectMeta {
		s["metadata"] = c.objectMeta
	}

	return s
}

func (c *Loader) toSchema(value apiextensionsv1.JSONSchemaProps) *swagger.Schema {
	typ := swagger.Type(value.Type)
	// int-or-string fields carry no type; leave them untyped ("any")
	if value.XIntOrString {
		typ = ""
	}
	return &swagger.Schema{
		Type:  typ,
		Desc:  value.Description,
		Props: c.propToSchema(value.Properties, false),
		Items: c.itemsToSchema(value.Items),
	}
}

func (c *Loader) itemsToSchema(item *apiextensionsv1.JSONSchemaPropsOrArray) *swagger.Schema {
	if item == nil {
		return nil
	}
	if item.Schema != nil {
		return c.toSchema(*item.Schema)
	}
	if len(item.JSONSchemas) > 0 {
		// tuple validation: use the first item schema
		return c.toSchema(item.JSONSchemas[0])
	}
	return nil
}

// Groups returns the sorted, distinct API groups of the CRDs in a manifest
// (multi-document YAML or JSON, including `kind: List`). A document that is
// not a CRD is ignored; data that is not YAML is an error.
func Groups(data []byte) ([]string, error) {
	docs, err := (&Loader{}).splitYAML(data)
	if err != nil {
		return nil, err
	}
	type object struct {
		Kind string `json:"kind"`
		Spec struct {
			Group string `json:"group"`
		} `json:"spec"`
		Items []json.RawMessage `json:"items"`
	}
	seen := map[string]bool{}
	var visit func(raw []byte)
	visit = func(raw []byte) {
		var o object
		if json.Unmarshal(raw, &o) != nil {
			return
		}
		switch o.Kind {
		case "CustomResourceDefinition":
			if o.Spec.Group != "" {
				seen[o.Spec.Group] = true
			}
		case "List":
			for _, item := range o.Items {
				visit(item)
			}
		}
	}
	for _, d := range docs {
		visit(d)
	}
	return slices.Sorted(maps.Keys(seen)), nil
}

// splitYAML splits a multi-document YAML stream into JSON documents,
// dropping empty documents.
func (c *Loader) splitYAML(resources []byte) ([][]byte, error) {
	dec := goyaml.NewDecoder(bytes.NewReader(resources))

	var res [][]byte
	for {
		var value goyaml.Node
		err := dec.Decode(&value)
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, err
		}
		if value.Kind == 0 || (value.Kind == goyaml.DocumentNode && len(value.Content) == 0) {
			continue
		}
		valueBytes, err := goyaml.Marshal(&value)
		if err != nil {
			return nil, err
		}
		jsonBytes, err := yaml.YAMLToJSON(valueBytes)
		if err != nil {
			return nil, err
		}
		if string(bytes.TrimSpace(jsonBytes)) == "null" {
			continue
		}
		res = append(res, jsonBytes)
	}
	return res, nil
}
