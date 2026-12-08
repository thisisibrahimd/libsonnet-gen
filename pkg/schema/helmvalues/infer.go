package helmvalues

import (
	"bytes"
	"maps"
	"slices"

	"github.com/mdobak/go-xerrors"

	"gopkg.in/yaml.v3"
)

// Infer derives a JSON Schema from a values.yaml document.
//
// Types follow the YAML tags of the values (quoted "1" is a string, 1 an
// integer); null values stay untyped, empty mappings become free-form maps
// and the item schema of a list is the union of its elements. Comments
// become descriptions: helm-docs style `# -- text` comments when the file
// uses them, otherwise the comment block directly above a key, ignoring
// lines that look like commented-out YAML.
func Infer(values []byte) (map[string]any, error) {
	root := map[string]any{
		"$schema": "https://json-schema.org/draft/2020-12/schema",
		"type":    "object",
	}
	if len(bytes.TrimSpace(values)) == 0 {
		return root, nil
	}

	var doc yaml.Node
	if err := yaml.Unmarshal(values, &doc); err != nil {
		return nil, err
	}
	inf := inferrer{
		helmDocs: len(helmDocsRe.FindAll(values, 3)) >= 2,
		params:   bitnamiParams(values),
	}
	s := inf.node(&doc, nil, 0)
	if s["type"] != "object" {
		return nil, xerrors.New("values.yaml must be a mapping")
	}
	for k, v := range s {
		root[k] = v
	}
	return root, nil
}

type inferrer struct {
	// helmDocs is set when the file uses helm-docs `# --` comments; plain
	// comments are then ignored as they are usually not documentation.
	helmDocs bool
	params   map[string]string
}

const maxInferDepth = 100

func (inf inferrer) node(n *yaml.Node, path []string, depth int) map[string]any {
	if n == nil || depth > maxInferDepth {
		return map[string]any{}
	}
	switch n.Kind {
	case yaml.DocumentNode:
		if len(n.Content) == 0 {
			return map[string]any{"type": "object"}
		}
		return inf.node(n.Content[0], path, depth+1)
	case yaml.AliasNode:
		return inf.node(n.Alias, path, depth+1)
	case yaml.MappingNode:
		return inf.mapping(n, path, depth)
	case yaml.SequenceNode:
		s := map[string]any{"type": "array"}
		var items map[string]any
		for _, el := range n.Content {
			es := inf.node(el, path, depth+1)
			delete(es, "default")
			if items == nil {
				items = es
			} else {
				items = union(items, es)
			}
		}
		if items != nil {
			s["items"] = items
		}
		return s
	case yaml.ScalarNode:
		return scalarSchema(n)
	}
	return map[string]any{}
}

func (inf inferrer) mapping(n *yaml.Node, path []string, depth int) map[string]any {
	props := map[string]any{}
	for i := 0; i+1 < len(n.Content); i += 2 {
		k, v := n.Content[i], n.Content[i+1]

		// merge keys (<<: *anchor)
		if k.Tag == "!!merge" || (k.Value == "<<" && k.Style == 0) {
			targets := []*yaml.Node{v}
			if v.Kind == yaml.SequenceNode {
				targets = v.Content
			}
			for _, t := range targets {
				merged := inf.node(t, path, depth+1)
				if mp, ok := merged["properties"].(map[string]any); ok {
					for pk, pv := range mp {
						if _, exists := props[pk]; !exists {
							props[pk] = pv
						}
					}
				}
			}
			continue
		}

		keyPath := append(append([]string{}, path...), k.Value)
		ps := inf.node(v, keyPath, depth+1)
		if d := inf.describe(k, v, keyPath); d != "" {
			ps["description"] = d
		}
		props[k.Value] = ps
	}

	if len(props) == 0 {
		return map[string]any{"type": "object", "additionalProperties": true}
	}
	return map[string]any{"type": "object", "properties": props}
}

func scalarSchema(n *yaml.Node) map[string]any {
	var v any
	_ = n.Decode(&v)
	var s map[string]any
	switch n.Tag {
	case "!!str", "!!binary", "!!timestamp":
		s = map[string]any{"type": "string"}
		if n.Tag != "!!str" {
			v = n.Value
		}
	case "!!int":
		s = map[string]any{"type": "integer"}
	case "!!float":
		s = map[string]any{"type": "number"}
	case "!!bool":
		s = map[string]any{"type": "boolean"}
	case "!!null":
		// unknown type: leave untyped so any value is accepted
		return map[string]any{}
	default:
		s = map[string]any{}
	}
	if v != nil {
		s["default"] = v
	}
	return s
}

// union merges two inferred schemas (used for list elements).
func union(a, b map[string]any) map[string]any {
	if len(a) == 0 {
		return b
	}
	if len(b) == 0 {
		return a
	}
	out := map[string]any{}
	if t := unionTypes(a, b); t != nil {
		out["type"] = t
	}
	unionProperties(out, a, b)
	if items := unionItems(a, b); items != nil {
		out["items"] = items
	}
	if v, ok := a["description"]; ok {
		out["description"] = v
	} else if v, ok := b["description"]; ok {
		out["description"] = v
	}
	return out
}

// unionTypes returns the combined type: nil, a single type or a sorted list.
// Integers widen to numbers.
func unionTypes(a, b map[string]any) any {
	types := typeSet(a)
	for t := range typeSet(b) {
		types[t] = true
	}
	if types["integer"] && types["number"] {
		delete(types, "integer")
	}
	list := slices.Sorted(maps.Keys(types))
	switch len(list) {
	case 0:
		return nil
	case 1:
		return list[0]
	}
	out := make([]any, len(list))
	for i, t := range list {
		out[i] = t
	}
	return out
}

// unionProperties merges the properties of a and b into out (recursively
// for properties both have), or marks out as a free-form map.
func unionProperties(out, a, b map[string]any) {
	pa, _ := a["properties"].(map[string]any)
	pb, _ := b["properties"].(map[string]any)
	if pa == nil && pb == nil {
		if a["additionalProperties"] != nil || b["additionalProperties"] != nil {
			out["additionalProperties"] = true
		}
		return
	}
	props := make(map[string]any, len(pa)+len(pb))
	for k, v := range pa {
		props[k] = v
	}
	for k, v := range pb {
		existing, ok := props[k].(map[string]any)
		if !ok {
			props[k] = v
			continue
		}
		if vm, ok := v.(map[string]any); ok {
			props[k] = union(existing, vm)
		}
	}
	out["properties"] = props
}

func unionItems(a, b map[string]any) map[string]any {
	ia, _ := a["items"].(map[string]any)
	ib, _ := b["items"].(map[string]any)
	switch {
	case ia != nil && ib != nil:
		return union(ia, ib)
	case ia != nil:
		return ia
	default:
		return ib
	}
}

func typeSet(s map[string]any) map[string]bool {
	out := map[string]bool{}
	switch t := s["type"].(type) {
	case string:
		out[t] = true
	case []any:
		for _, x := range t {
			if xs, ok := x.(string); ok {
				out[xs] = true
			}
		}
	}
	return out
}
