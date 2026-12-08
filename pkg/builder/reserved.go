package builder

import (
	"encoding/json"
	"strings"
	"unicode"
)

// reservedIdentifiers are Jsonnet keywords that cannot be used as identifiers
// (e.g., function parameters). Object keys are escaped separately by escapeKey.
var reservedIdentifiers = map[string]struct{}{
	"assert":     {},
	"else":       {},
	"error":      {},
	"false":      {},
	"for":        {},
	"function":   {},
	"if":         {},
	"import":     {},
	"importstr":  {},
	"importbin":  {},
	"in":         {},
	"local":      {},
	"null":       {},
	"self":       {},
	"super":      {},
	"tailstrict": {},
	"then":       {},
	"true":       {},
}

// IsReservedKeyword reports whether name is a Jsonnet reserved keyword that
// cannot be used as an unquoted identifier.
func IsReservedKeyword(name string) bool {
	_, ok := reservedIdentifiers[name]
	return ok
}

// IsIdentifier reports whether s can be used verbatim as a Jsonnet identifier
// (and therefore as an unquoted object key or after a `.` in a field access):
// it must match [_a-zA-Z][_a-zA-Z0-9]* and must not be a reserved keyword.
func IsIdentifier(s string) bool {
	if s == "" || IsReservedKeyword(s) {
		return false
	}
	for i, c := range s {
		switch {
		case c == '_', c >= 'a' && c <= 'z', c >= 'A' && c <= 'Z':
		case i > 0 && c >= '0' && c <= '9':
		default:
			return false
		}
	}
	return true
}

// QuoteString renders s as a Jsonnet string literal. Single quotes are used
// when no escaping is required; otherwise a JSON (double-quoted) string is
// emitted, which is always a valid Jsonnet string literal.
func QuoteString(s string) string {
	simple := true
	for _, c := range s {
		if c == '\'' || c == '\\' || !unicode.IsPrint(c) {
			simple = false
			break
		}
	}
	if simple {
		return "'" + s + "'"
	}
	b, _ := json.Marshal(s) // marshaling a string cannot fail
	return string(b)
}

// FieldAccess returns the Jsonnet expression accessing field on expr, using
// dot notation for identifiers and bracket notation otherwise
// (e.g. `super.foo`, `super['foo-bar']`).
func FieldAccess(expr, field string) string {
	if IsIdentifier(field) {
		return expr + "." + field
	}
	return expr + "[" + QuoteString(field) + "]"
}

// SafeIdentifier returns a safe version of the given identifier. If it is a
// Jsonnet reserved keyword, it appends an underscore. Otherwise, the name is
// returned unchanged.
func SafeIdentifier(name string) string {
	if IsReservedKeyword(name) {
		return name + "_"
	}
	return name
}

// Identifier converts an arbitrary string (e.g. a JSON property name such as
// "foo-bar", "$schema", "@type" or "1st") into a valid lowerCamelCase Jsonnet
// identifier. Characters that are not ASCII letters or digits act as word
// separators. A leading digit is prefixed with an underscore, reserved
// keywords get a trailing underscore, and an input without any usable
// characters becomes "value".
//
// The casing of later words is preserved; a leading run of capitals is
// lowercased: Identifier("URL") == "url", Identifier("myURL") == "myURL".
func Identifier(s string) string {
	words := splitWords(s)
	if len(words) == 0 {
		return "value"
	}

	var b strings.Builder
	for i, w := range words {
		if i == 0 {
			b.WriteString(lowerFirstWord(w))
			continue
		}
		b.WriteString(strings.ToUpper(w[:1]) + w[1:])
	}

	out := b.String()
	if out[0] >= '0' && out[0] <= '9' {
		out = "_" + out
	}
	return SafeIdentifier(out)
}

// TitleIdentifier is like Identifier but upper-cases the first letter, for
// use after a prefix such as "with": TitleIdentifier("foo-bar") == "FooBar".
func TitleIdentifier(s string) string {
	id := strings.TrimSuffix(Identifier(s), "_")
	id = strings.TrimPrefix(id, "_")
	if id == "" {
		return "Value"
	}
	return strings.ToUpper(id[:1]) + id[1:]
}

func splitWords(s string) []string {
	var words []string
	var cur strings.Builder
	flush := func() {
		if cur.Len() > 0 {
			words = append(words, cur.String())
			cur.Reset()
		}
	}
	for _, c := range s {
		if c < unicode.MaxASCII && (unicode.IsLetter(c) || unicode.IsDigit(c)) {
			cur.WriteRune(c)
			continue
		}
		flush()
	}
	flush()
	return words
}

// lowerFirstWord lowercases a leading run of capitals sensibly:
// "URL" -> "url", "URLPath" -> "urlPath", "Foo" -> "foo", "foo" -> "foo".
func lowerFirstWord(w string) string {
	r := []rune(w)
	n := 0
	for n < len(r) && unicode.IsUpper(r[n]) {
		n++
	}
	switch {
	case n == 0:
		return w
	case n == 1 || n == len(r):
		return strings.ToLower(string(r[:n])) + string(r[n:])
	default:
		// "URLPath": keep the last capital as start of the next word
		return strings.ToLower(string(r[:n-1])) + string(r[n-1:])
	}
}
