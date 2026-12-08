package builder

import (
	"fmt"
	"strings"
)

// SeparatorLong is the separator for multi-line object fields.
const SeparatorLong = ",\n"

// SeparatorConcise is the separator for single-line object fields.
const SeparatorConcise = ", "

// ObjectType represents a Jsonnet object (dictionary).
//
// Children are keyed by [Type.Name]; duplicate keys cause a panic.
// Keys that are not valid Jsonnet identifiers are auto-quoted.
type ObjectType struct {
	named
	order    []string
	children map[string]Type
	concise  bool
}

// Object creates a Jsonnet object with the given children.
//
// Panics if two children have the same [Type.Name].
func Object(name string, children ...Type) ObjectType {
	c := make(map[string]Type)
	order := make([]string, len(children))
	i := 0
	for _, child := range children {
		if v, ok := c[child.Name()]; ok {
			panic(fmt.Sprintf("key clash: trying to add `%v` as %#q, but `%v` already uses this key", child, child.Name(), v))
		}

		key := escapeKey(child.Name())
		c[key] = child
		order[i] = key
		i++
	}

	return ObjectType{
		named:    named(name),
		children: c,
		order:    order,
	}
}

// escapeKey returns a Jsonnet-safe identifier for s.
//
// Valid identifiers are returned unchanged. Everything else (reserved
// keywords, keys containing characters other than [_a-zA-Z0-9] or starting
// with a digit) is rendered as a quoted string literal.
func escapeKey(s string) string {
	if IsIdentifier(s) {
		return s
	}
	return QuoteString(s)
}

// ConciseObject creates a Jsonnet object rendered on a single line.
//
// Fields are separated by ", " instead of newlines.
func ConciseObject(name string, children ...Type) ObjectType {
	o := Object(name, children...)
	o.concise = true
	return o
}

// String renders the object with each field on its own line.
//
// Returns "{}" for empty objects.
func (o ObjectType) String() string {
	if len(o.children) == 0 {
		return "{}"
	}
	if o.concise {
		return o.ConciseString()
	}

	s := printChildren(o.children, o.order, SeparatorLong)
	return fmt.Sprintf("{\n%s\n}", indent(s))
}

// ConciseString renders the object on a single line.
func (o ObjectType) ConciseString() string {
	s := printChildren(o.children, o.order, SeparatorConcise)
	return fmt.Sprintf("{ %s }", strings.TrimSuffix(s, ","))
}

// printChildren renders object children with the given separator.
func printChildren(children map[string]Type, order []string, s string) string {
	var b strings.Builder
	for _, name := range order {
		c := children[name]
		colon := ":"
		value := c.String()

		if cmt, ok := c.(CommentType); ok {
			c = cmt.value
			if s == SeparatorLong {
				b.WriteString(cmt.Comment() + "\n")
			}
		}

		switch t := c.(type) {
		case FuncType:
			name = fmt.Sprintf("%s(%s)", name, t.Args())
		case HiddenType:
			colon = "::"
			switch h := t.value.(type) {
			case MergeType:
				colon = "+::"
			case FuncType:
				name = fmt.Sprintf("%s(%s)", name, h.Args())
			}
		case LocalType:
			colon = " ="
			// using t.Name() here (unescaped), cause we define an identifier
			name = "local " + t.Name()
		case MergeType:
			colon = "+:"
		}

		fmt.Fprintf(&b, "%s%s %s%s", name, colon, value, s)
	}
	return strings.TrimSuffix(b.String(), s)
}
