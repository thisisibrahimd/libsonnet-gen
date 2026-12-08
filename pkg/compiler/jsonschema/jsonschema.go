// Package jsonschema compiles a JSON Schema into a single-file Jsonnet
// library of helper functions (withXyz, withXyzMixin, mapXyz, ...).
//
// It is the compiler behind the jsonschema, openapi and helm library types;
// those inputs are first converted into JSON Schema (see package schema and
// its subpackages).
package jsonschema

import (
	"fmt"
	"log/slog"
	"sort"
	"strconv"
	"strings"

	jsv "github.com/santhosh-tekuri/jsonschema/v6"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/builder"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
)

// MaxDepth bounds how deeply nested property helpers are generated. Deeper
// objects (and recursive schemas) get plain withXyz/withXyzMixin setters.
const MaxDepth = 64

// Library compiles the schema s into a Jsonnet object named name (empty for
// the root of a file) with helpers for the properties of s.
func Library(name string, s *jsv.Schema) builder.ObjectType {
	c := &compiler{expanding: map[*jsv.Schema]bool{}, items: map[*jsv.Schema]bool{}}
	return builder.Object(name, c.fields(s, nil, 0)...)
}

// Collection compiles named schemas (e.g. the components of an OpenAPI
// document) into one object with a field per schema. Schemas without
// properties (e.g. plain string aliases) are skipped.
func Collection(entries []schema.Named) builder.ObjectType {
	fields := make([]builder.Type, 0, len(entries))
	for _, e := range entries {
		lib := Library(e.Name, e.Schema)
		if lib.String() == "{}" {
			slog.Debug("skipping schema without properties", slog.String("schema", e.Name))
			continue
		}
		fields = append(fields, withComment(lib, e.Description))
	}
	return builder.Object("", fields...)
}

type compiler struct {
	// expanding holds the schemas whose properties are currently being
	// expanded, to stop at recursive references.
	expanding map[*jsv.Schema]bool
	// items holds the array item schemas whose item helpers are currently
	// being generated.
	items map[*jsv.Schema]bool
}

// property is a schema property with its generated names.
type property struct {
	key  string // original key
	name string // identifier used for helpers
	v    view
}

// fields generates the helper fields for the properties of schema s, which
// live at path in the target document.
func (c *compiler) fields(s *jsv.Schema, path []string, depth int) []builder.Type {
	if s == nil {
		return nil
	}
	v := flatten(s)
	if v.identity != nil {
		c.expanding[v.identity] = true
		defer delete(c.expanding, v.identity)
	}
	return c.propFields(v.props, path, depth)
}

func (c *compiler) propFields(props map[string]*jsv.Schema, path []string, depth int) []builder.Type {
	used := map[string]bool{}
	var out []builder.Type
	for _, p := range orderedProps(props) {
		out = append(out, c.propertyFields(p, path, depth, used)...)
	}
	builder.SortFields(out)
	return out
}

// orderedProps returns the properties sorted so that keys whose identifier
// equals the key claim names first, then alphabetically.
func orderedProps(props map[string]*jsv.Schema) []property {
	list := make([]property, 0, len(props))
	for k, s := range props {
		list = append(list, property{key: k, name: builder.Identifier(k), v: flatten(s)})
	}
	sort.Slice(list, func(i, j int) bool {
		ci, cj := list[i].name == list[i].key, list[j].name == list[j].key
		if ci != cj {
			return ci
		}
		return list[i].key < list[j].key
	})
	return list
}

// helperNames are the names generated for one property.
type helperNames struct {
	title string // capitalized name, e.g. "Image" for withImage
	ns    string // nested namespace (object properties, array item helpers)
	with  string
	mixin string
}

// reserveNames claims the names of all helpers of p together, so related
// helpers of a clashing property get the same numeric suffix.
func reserveNames(p *property, used map[string]bool) helperNames {
	title := helperTitle(p)
	suffix := freeSuffix(used, "with"+title, p.name)
	title += suffix
	return helperNames{
		title: title,
		ns:    claim(used, p.name+suffix),
		with:  claim(used, "with"+title),
		mixin: claim(used, "with"+title+"Mixin"),
	}
}

// helperTitle is the property name used after "with"; the original casing
// of alphanumeric keys is preserved (e.g. "URL" -> withURL).
func helperTitle(p *property) string {
	if p.name != p.key && builder.IsIdentifier(p.key) && !strings.Contains(p.key, "_") {
		return strings.ToUpper(p.key[:1]) + p.key[1:]
	}
	return builder.TitleIdentifier(p.key)
}

// freeSuffix returns "" when the helper names base, base+"Mixin" and ns are
// free, or else the smallest numeric suffix that makes them all free.
func freeSuffix(used map[string]bool, base, ns string) string {
	free := func(s string) bool { return !used[base+s] && !used[base+s+"Mixin"] && !used[ns+s] }
	if free("") {
		return ""
	}
	for i := 2; ; i++ {
		if s := strconv.Itoa(i); free(s) {
			return s
		}
	}
}

// claim reserves name in used, appending a numeric suffix when necessary.
func claim(used map[string]bool, name string) string {
	if !used[name] {
		used[name] = true
		return name
	}
	for i := 2; ; i++ {
		alt := fmt.Sprintf("%s%d", name, i)
		if !used[alt] {
			used[alt] = true
			return alt
		}
	}
}

// helpers accumulates the generated fields of one property.
type helpers struct {
	p     *property
	path  []string // path of the object holding the property
	names helperNames
	doc   string
	arg   string // parameter name of the setters
	out   []builder.Type
}

func (h *helpers) fn(name string, args []builder.Type, body builder.Type, comment string) {
	h.out = append(h.out, withComment(builder.Func(name, args, body), comment))
}

func (h *helpers) argList() []builder.Type {
	return builder.Args(builder.Required(builder.String(h.arg, "")))
}

// setters adds withXyz and withXyzMixin setting the property to value.
func (h *helpers) setters(value builder.Type, mixinNote string) {
	h.fn(h.names.with, h.argList(), setter(h.path, value, false), h.doc)
	h.fn(h.names.mixin, h.argList(), setter(h.path, value, true),
		joinDoc(h.doc, "**Note:** This function "+mixinNote))
}

func (c *compiler) propertyFields(p property, path []string, depth int, used map[string]bool) []builder.Type {
	h := &helpers{
		p:     &p,
		path:  path,
		names: reserveNames(&p, used),
		doc:   docComment(&p.v),
		arg:   argName(p.name),
	}
	ref := builder.Ref(p.key, h.arg)

	switch p.v.kind() {
	case kindArray:
		c.arrayHelpers(h, depth, used)
	case kindObject:
		h.setters(ref, "merges passed data with existing values")
		c.objectHelpers(h, depth)
	case kindMap:
		h.setters(ref, "merges passed data with existing values")
	default:
		h.fn(h.names.with, h.argList(), setter(path, ref, false), h.doc)
	}

	// release names that were reserved but not used
	for _, n := range []string{h.names.ns, h.names.mixin} {
		if !containsName(h.out, n) {
			delete(used, n)
		}
	}
	return h.out
}

// argName is the setter parameter: the property name when it is a valid
// identifier, otherwise "value".
func argName(name string) string {
	arg := builder.SafeIdentifier(strings.TrimPrefix(name, "_"))
	if !builder.IsIdentifier(arg) {
		return "value"
	}
	return arg
}

// arrayHelpers adds withXyz/withXyzMixin (accepting one element or a list),
// mapXyz, mapXyzByName for items with a name and context-free helpers to
// build a single item.
func (c *compiler) arrayHelpers(h *helpers, depth int, used map[string]bool) {
	key, arg, title := h.p.key, h.arg, h.names.title
	wrapped := builder.IfThenElse(key,
		builder.Call("", "std.isArray", builder.Args(builder.Ref("v", arg))),
		builder.Ref("", arg),
		builder.List("", builder.Ref("", arg)),
	)
	h.setters(wrapped, "appends passed data to existing values")

	mapFn := "map" + title
	used[mapFn] = true
	mapped := builder.Call(key, "std.map", builder.Args(
		builder.CallArgFrom(builder.Ref("", "f")),
		builder.CallArgFrom(builder.SuperRef(key)),
	))
	h.fn(mapFn, builder.Args(builder.Required(builder.Ref("f", ""))), setter(h.path, mapped, false),
		"Transforms each element using the function f.")

	items := h.p.v.items
	if items == nil {
		return
	}
	iv := flatten(items)
	if _, hasName := iv.props["name"]; hasName {
		byName := "map" + title + "ByName"
		used[byName] = true
		comp := builder.ArrayComprehension(key, "c", "name",
			builder.SuperRef(key),
			builder.Ref("", "name"),
			builder.Call("", "transformFunc", builder.Args(builder.CallArgFrom(builder.Ref("", "c")))),
		)
		h.fn(byName, builder.Args(
			builder.Required(builder.String("name", "")),
			builder.Required(builder.Ref("transformFunc", "")),
		), setter(h.path, comp, false),
			"Transforms the element whose `name` matches using transformFunc.")
	}
	c.itemHelpers(h, items, &iv, depth)
}

// itemHelpers adds helpers to build a single array item. They are context
// free so the result can be passed to withXyz / withXyzMixin.
func (c *compiler) itemHelpers(h *helpers, items *jsv.Schema, iv *view, depth int) {
	if len(iv.props) == 0 || depth >= MaxDepth || c.items[iv.identity] {
		return
	}
	c.items[iv.identity] = true
	itemFields := c.fields(items, nil, depth+1)
	delete(c.items, iv.identity)
	if len(itemFields) > 0 {
		h.out = append(h.out, withComment(builder.Object(h.names.ns, itemFields...),
			joinDoc("Helpers to construct a single item of `"+h.p.key+"`.", h.p.v.desc)))
	}
}

// objectHelpers adds the namespace with helpers for the nested properties,
// unless the schema is already being expanded (recursion).
func (c *compiler) objectHelpers(h *helpers, depth int) {
	v := &h.p.v
	if depth >= MaxDepth || c.expanding[v.identity] {
		return
	}
	if v.identity != nil {
		c.expanding[v.identity] = true
		defer delete(c.expanding, v.identity)
	}
	fieldPath := append(append([]string{}, h.path...), h.p.key)
	if nested := c.propFields(v.props, fieldPath, depth+1); len(nested) > 0 {
		h.out = append(h.out, withComment(builder.Object(h.names.ns, nested...), v.desc))
	}
}

func containsName(ts []builder.Type, name string) bool {
	for _, t := range ts {
		if t.Name() == name {
			return true
		}
	}
	return false
}

// setter wraps value (whose Name() is the target key) in nested objects
// along path. Intermediate objects are always merged (+:). The innermost
// field is merged when mixin is set.
func setter(path []string, value builder.Type, mixin bool) builder.Type {
	inner := value
	if mixin {
		inner = builder.Merge(value)
	}
	for i := len(path) - 1; i >= 0; i-- {
		inner = builder.Merge(builder.ConciseObject(path[i], inner))
	}
	return builder.ConciseObject("", inner)
}
