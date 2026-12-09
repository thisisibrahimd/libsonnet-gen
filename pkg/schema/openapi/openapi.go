// Package openapi converts the schemas of OpenAPI documents (Swagger 2.0,
// OpenAPI 3.0 and 3.1, JSON or YAML) into JSON Schema (draft 2020-12).
package openapi

import (
	"context"
	"fmt"
	"log/slog"
	"maps"
	"net/url"
	"path/filepath"
	"regexp"
	"slices"
	"strings"

	"github.com/samber/lo"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// Document is a parsed OpenAPI document.
type Document struct {
	// Version is the value of the "swagger" or "openapi" field.
	Version string
	// Schemas are the named schemas (definitions / components.schemas).
	Schemas map[string]any
	// Location is the document URL, used to resolve external references.
	Location string
}

// Parse decodes an OpenAPI document (JSON or YAML).
func Parse(data []byte, location string) (*Document, error) {
	raw, err := schema.Unmarshal(data)
	if err != nil {
		return nil, err
	}
	root, ok := raw.(map[string]any)
	if !ok {
		return nil, xerrors.New("OpenAPI document must be an object")
	}

	doc := &Document{Location: location}
	switch {
	case root["swagger"] != nil:
		doc.Version = fmt.Sprint(root["swagger"])
		doc.Schemas, _ = root["definitions"].(map[string]any)
	case root["openapi"] != nil:
		doc.Version = fmt.Sprint(root["openapi"])
		if comps, ok := root["components"].(map[string]any); ok {
			doc.Schemas, _ = comps["schemas"].(map[string]any)
		}
	default:
		return nil, xerrors.New("not an OpenAPI document: missing \"swagger\" or \"openapi\" field")
	}
	if !strings.HasPrefix(doc.Version, "2.") && !strings.HasPrefix(doc.Version, "3.") {
		return nil, xerrors.Newf("unsupported OpenAPI version %q (supported: 2.0, 3.0, 3.1)", doc.Version)
	}
	if doc.Schemas == nil {
		doc.Schemas = map[string]any{}
	}
	return doc, nil
}

// Load fetches and parses OpenAPI documents. Schemas of later documents
// override earlier ones with the same name.
func Load(ctx context.Context, locations ...string) (*Document, error) {
	merged := &Document{Schemas: map[string]any{}}
	for _, loc := range locations {
		data, err := fetch.Get(ctx, loc)
		if err != nil {
			return nil, err
		}
		if err := fetch.Record(ctx, loc, data); err != nil {
			return nil, err
		}
		doc, err := Parse(data, loc)
		if err != nil {
			return nil, xerrors.Newf("%s: %w", loc, err)
		}
		slog.Debug("loaded OpenAPI document", slog.String("location", loc), slog.String("version", doc.Version), slog.Int("schemas", len(doc.Schemas)))
		merged.Version = doc.Version
		if merged.Location == "" {
			merged.Location = loc
		}
		for k, v := range doc.Schemas {
			merged.Schemas[k] = v
		}
	}
	return merged, nil
}

// JSONSchema converts the document's schemas into a single JSON Schema
// (draft 2020-12) document with the schemas under $defs. Only keywords
// relevant for code generation are kept, which makes the conversion robust
// against the differences between OpenAPI versions and JSON Schema drafts.
func (d *Document) JSONSchema() map[string]any {
	defs := make(map[string]any, len(d.Schemas))
	for name, s := range d.Schemas {
		defs[name] = Sanitize(s)
	}
	return map[string]any{
		"$schema": "https://json-schema.org/draft/2020-12/schema",
		"$defs":   defs,
	}
}

// Compile compiles the document's schemas whose name matches include (all
// schemas when include is nil), sorted by name.
func Compile(ctx context.Context, d *Document, include *regexp.Regexp) ([]schema.Named, error) {
	base := documentURL(d.Location)
	c := schema.NewCompiler(ctx, nil)
	if err := c.AddResource(base, d.JSONSchema()); err != nil {
		return nil, err
	}

	names := lo.Filter(slices.Sorted(maps.Keys(d.Schemas)), func(name string, _ int) bool {
		return include == nil || include.MatchString(name)
	})
	if len(names) == 0 {
		return nil, xerrors.Newf("no schemas found (%d schemas in document, filter %v)", len(d.Schemas), include)
	}

	out := make([]schema.Named, 0, len(names))
	for _, name := range names {
		compiled, err := c.Compile(base + "#/$defs/" + escapePointer(name))
		if err != nil {
			return nil, xerrors.Newf("schema %s: %w", name, err)
		}
		out = append(out, schema.Named{Name: name, Description: description(d.Schemas[name]), Schema: compiled})
	}
	slog.Info("compiled OpenAPI schemas", slog.Int("schemas", len(out)))
	return out, nil
}

func description(s any) string {
	m, _ := s.(map[string]any)
	d, _ := m["description"].(string)
	return strings.TrimSpace(d)
}

func documentURL(loc string) string {
	if loc == "" {
		return "mem://openapi.json"
	}
	if fetch.IsURL(loc) {
		return loc
	}
	abs, err := filepath.Abs(loc)
	if err != nil {
		return "mem://openapi.json"
	}
	return (&url.URL{Scheme: "file", Path: filepath.ToSlash(abs)}).String()
}

func escapePointer(s string) string {
	s = strings.ReplaceAll(s, "~", "~0")
	s = strings.ReplaceAll(s, "/", "~1")
	return url.PathEscape(s)
}

// Sanitize reduces an OpenAPI schema to the keywords used for code
// generation (see schema.Sanitize) and rewrites local references
// (#/definitions/X, #/components/schemas/X) to #/$defs/X.
func Sanitize(v any) any {
	return schema.Sanitize(v, schema.SanitizeOptions{RewriteRef: rewriteRef, DropIDs: true})
}

func rewriteRef(ref string) string {
	for _, p := range []string{"#/definitions/", "#/components/schemas/"} {
		if rest, ok := strings.CutPrefix(ref, p); ok {
			return "#/$defs/" + rest
		}
	}
	// external references (other.yaml#/components/schemas/X) are left
	// untouched and resolved relative to the document location
	return ref
}
