// Package schema loads and compiles JSON Schema documents for code
// generation: JSON or YAML, from files or http(s), with regular expressions
// Go cannot compile accepted rather than rejected. It also reduces schemas
// to the keywords the generator uses (see Sanitize).
package schema

import (
	"bytes"
	"context"
	"path/filepath"
	"regexp"

	"github.com/mdobak/go-xerrors"

	jsv "github.com/santhosh-tekuri/jsonschema/v6"
	"sigs.k8s.io/yaml"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// Schema is a compiled JSON Schema.
type Schema = jsv.Schema

// Named is a compiled schema with a name, e.g. a component of an OpenAPI
// document.
type Named struct {
	Name        string
	Description string
	Schema      *Schema
}

// Unmarshal decodes a JSON or YAML document into the generic form used by
// the jsonschema library (numbers as json.Number).
func Unmarshal(data []byte) (any, error) {
	doc, err := jsv.UnmarshalJSON(bytes.NewReader(data))
	if err == nil {
		return doc, nil
	}
	jsonData, yerr := yaml.YAMLToJSON(data)
	if yerr != nil {
		return nil, xerrors.Newf("document is neither valid JSON (%w) nor YAML (%w)", err, yerr)
	}
	return jsv.UnmarshalJSON(bytes.NewReader(jsonData))
}

// NewCompiler returns a jsonschema compiler configured for code generation:
// JSON and YAML documents over file and http(s) (through client, or
// fetch.Default when nil) and lenient regular expressions.
func NewCompiler(ctx context.Context, client *fetch.Client) *jsv.Compiler {
	if client == nil {
		client = fetch.Default()
	}
	l := &urlLoader{ctx: ctx, client: client}
	c := jsv.NewCompiler()
	c.UseLoader(jsv.SchemeURLLoader{"file": l, "http": l, "https": l})
	c.UseRegexpEngine(lenientRegexpEngine)
	return c
}

// Compile loads and compiles the schema at location (a file path or URL).
func Compile(ctx context.Context, location string) (*Schema, error) {
	if !fetch.IsURL(location) {
		abs, err := filepath.Abs(location)
		if err != nil {
			return nil, err
		}
		location = abs
	}
	sch, err := NewCompiler(ctx, nil).Compile(location)
	if err != nil {
		return nil, xerrors.Newf("compile schema %s: %w", location, err)
	}
	return sch, nil
}

// urlLoader loads JSON or YAML documents through a fetch.Client. It keeps a
// context because jsv.URLLoader.Load has no context parameter.
type urlLoader struct {
	ctx    context.Context
	client *fetch.Client
}

// Load implements jsv.URLLoader.
func (l *urlLoader) Load(url string) (any, error) {
	data, err := l.client.Get(l.ctx, url)
	if err != nil {
		return nil, err
	}
	if err := fetch.Record(l.ctx, url, data); err != nil {
		return nil, err
	}
	return Unmarshal(data)
}

// lenientRegexp is used for patterns Go's RE2 engine cannot compile (e.g.
// lookaheads, common in schemas written for JavaScript). The generator never
// validates data, so patterns only need to be accepted, not evaluated.
type lenientRegexp string

func (r lenientRegexp) String() string          { return string(r) }
func (r lenientRegexp) MatchString(string) bool { return true }

// lenientRegexpEngine compiles patterns with Go's regexp package and falls
// back to an always-matching placeholder for unsupported syntax.
func lenientRegexpEngine(s string) (jsv.Regexp, error) {
	if re, err := regexp.Compile(s); err == nil {
		return re, nil
	}
	return lenientRegexp(s), nil
}
