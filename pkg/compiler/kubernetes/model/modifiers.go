package model

import (
	"fmt"
	"log/slog"
	"sort"
	"strings"
	"unicode"

	"github.com/samber/lo"

	"github.com/fatih/camelcase"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/builder"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
)

type excludeType string

const (
	notExcluded       = ""
	excludeEverywhere = "everywhere"
	excludeInRootOnly = "root"
)

var propertiesWithoutModifiers = map[string]excludeType{
	"apiVersion": excludeInRootOnly,
	"status":     excludeEverywhere,
}

// Modifier is a function that returns a patch to modify the value at `Path`
type Modifier struct {
	Help string `json:"help"`

	// Arg is the name of the functions argument
	Arg Parameter `json:"arg"`
	// Path is the list of (unescaped) object keys leading to the modified
	// field, e.g. ["spec", "template", "metadata", "labels"].
	Path []string `json:"path"`

	// Type is the type of the modified value
	Type swagger.Type `json:"type"`

	// ItemHasName indicates array items have a "name" field, enabling mapXyzByName
	ItemHasName bool `json:"itemHasName,omitempty"`
}

// Constructor creates new objects
type Constructor struct {
	Help string `json:"help"`
	// Args are the arguments this constructor takes.
	// Generated constructors only have one argument, `name`
	Args []Parameter `json:"args"`
}

// Parameter is a function argument, with an optional default value
type Parameter struct {
	Key     string      `json:"key"`
	Default interface{} `json:"default"`
}

func (p Parameter) String() string {
	if p.Default == nil {
		return p.Key
	}
	return fmt.Sprintf("%s=%v", p.Key, p.Default)
}

// Object is the logical group for Modifiers that target fields of a nested
// object
type Object struct {
	Help   string    `json:"help"`
	Fields modifiers `json:"fields"`
}

// modsForProps generates Modifiers for a (nested) map of swagger properties
// (object fields). ctx is the path of keys leading to props. seen holds the
// schemas currently being expanded, so recursive schemas terminate.
func modsForProps(props map[string]*swagger.Schema, ctx []string, root bool,
	inArray bool, seen map[*swagger.Schema]bool,
) map[string]interface{} {
	mods := make(map[string]interface{})

	keys := lo.Keys(props)
	// Keys that are already in canonical lowerCamelCase claim their generated
	// names first, so that e.g. "url" keeps withUrl even when "URL" also exists.
	sort.Slice(keys, func(i, j int) bool {
		ci, cj := isCanonical(keys[i]), isCanonical(keys[j])
		if ci != cj {
			return ci
		}
		return keys[i] < keys[j]
	})

	add := func(name string, mod interface{}, key string) {
		if _, clash := mods[name]; clash {
			alt := disambiguate(name, key, mods)
			slog.Warn("generated name clash, renaming",
				slog.String("field", strings.Join(append(append([]string{}, ctx...), key), ".")),
				slog.String("name", name), slog.String("renamed", alt))
			name = alt
		}
		mods[name] = mod
	}

	for _, k := range keys {
		p := props[k]
		if p == nil {
			p = &swagger.Schema{}
		}
		if excluded := propertiesWithoutModifiers[k]; excluded == excludeEverywhere || (root && excluded == excludeInRootOnly) {
			continue
		}

		// for array fields we define the withField first (also when the
		// schema does not describe the items)
		if p.Type == swagger.TypeArray || (p.Type == "" && p.Items != nil) {
			name, mod := newModifier(k, p, ctx, inArray, true, seen)
			add(name, mod, k)
		}

		// for an array field with object type, here defines the
		// arrayWithSubField helper methods
		name, mod := newModifier(k, p, ctx, inArray, false, seen)
		if name != "" {
			add(name, mod, k)
		}
	}
	return mods
}

// newModifier returns a modifier for the given swagger Property.
// calls modsForProps in case of a nested object.
func newModifier(key string, p *swagger.Schema, ctx []string, inArray bool,
	defArray bool, seen map[*swagger.Schema]bool,
) (string, interface{}) {
	name := FieldName(key)
	path := append(append([]string{}, ctx...), key)

	switch p.Type {
	case swagger.TypeArray:
		// when defArray is true, create modifier directly
		if !defArray {
			if p.Items != nil && p.Items.ResolvedRef == "" && len(p.Items.Props) != 0 && !seen[p.Items] {
				// arrayWith is for sub elements and thus removes all
				// context
				seen[p.Items] = true
				defer delete(seen, p.Items)
				o := Object{
					Help:   safeStr(p.Desc),
					Fields: modsForProps(p.Items.Props, nil, false, true, seen),
				}
				return name, o
			}
			return "", nil
		}

		// no children? create modifier
		fallthrough
	case swagger.TypeObject, "":
		// if it has children, return modifier group instead (unless the
		// schema is recursive, in which case a plain modifier is emitted)
		if len(p.Props) != 0 && !seen[p] {
			seen[p] = true
			defer delete(seen, p)
			o := Object{
				Help:   safeStr(p.Desc),
				Fields: modsForProps(p.Props, path, false, inArray, seen),
			}
			return name, o
		}

		fallthrough
	default:
		typ := p.Type
		if typ == "" && len(p.Props) != 0 {
			typ = swagger.TypeObject
		}
		fn := Modifier{
			Help: safeStr(p.Desc),
			Arg:  Parameter{Key: fnArg(name)},
			Path: path,
			Type: typ,
		}

		// check if array items have a "name" field
		if p.Type == swagger.TypeArray && p.Items != nil {
			_, fn.ItemHasName = p.Items.Props["name"]
		}

		return "with" + normalizedTitle(name), fn
	}
}

// FieldName returns the identifier used for the generated helpers of the
// object key `key`. Keys that are valid Jsonnet identifiers keep the
// historical behavior (first word lowercased, e.g. "URL" -> "url",
// "hostIPC" -> "hostIPC"); any other key is sanitized into a valid
// identifier (e.g. "foo-bar" -> "fooBar", "$ref" -> "ref").
func FieldName(key string) string {
	if builder.IsIdentifier(key) || builder.IsReservedKeyword(key) {
		return CamelLower(key)
	}
	return builder.Identifier(key)
}

func isCanonical(key string) bool {
	return FieldName(key) == key
}

// disambiguate returns a name that is not yet used in mods, derived from
// name and the original key.
func disambiguate(name, key string, mods map[string]interface{}) string {
	// first try preserving the original casing of the key
	alt := key
	if !builder.IsIdentifier(key) {
		alt = builder.Identifier(key)
	}
	if strings.HasPrefix(name, "with") {
		alt = "with" + strings.ToUpper(alt[:1]) + alt[1:]
	}
	if _, clash := mods[alt]; !clash && alt != name {
		return alt
	}
	for i := 2; ; i++ {
		alt := fmt.Sprintf("%s%d", name, i)
		if _, clash := mods[alt]; !clash {
			return alt
		}
	}
}

// fnArg normalizes an arguments name so it does not use any reserved words
func fnArg(name string) string {
	name = strings.ReplaceAll(name, "-", "_")
	name = strings.ReplaceAll(name, ".", "_")
	switch name {
	case "error": // for backward compatibility
		return "err"
	case "assert", "else", "false", "for", "function", "if",
		"import", "importstr", "in", "local", "null", "tailstrict",
		"then", "self", "super", "true":
		return normalizedTitle(name)
	default:
		return name
	}
}

// normalizedTitle normalizes a name and upper-cases the first letter of
// each word.
func normalizedTitle(name string) string {
	name = strings.TrimPrefix(name, "-")
	name = strings.ReplaceAll(name, ".", "_")
	return title(name)
}

// title upper-cases the first letter of each word, exactly like the
// deprecated strings.Title, whose output the generated names depend on.
func title(s string) string {
	prev := ' '
	return strings.Map(func(r rune) rune {
		if isWordSeparator(prev) {
			prev = r
			return unicode.ToTitle(r)
		}
		prev = r
		return r
	}, s)
}

func isWordSeparator(r rune) bool {
	if r <= unicode.MaxASCII {
		switch {
		case '0' <= r && r <= '9', 'a' <= r && r <= 'z', 'A' <= r && r <= 'Z', r == '_':
			return false
		}
		return true
	}
	if unicode.IsLetter(r) || unicode.IsDigit(r) {
		return false
	}
	return unicode.IsSpace(r)
}

// CamelLower returns the string with the word lowercased.
func CamelLower(s string) string {
	elems := camelcase.Split(s)
	elems[0] = strings.ToLower(elems[0])
	return strings.Join(elems, "")
}
