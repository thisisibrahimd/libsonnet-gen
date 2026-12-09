// Package manifest finds, parses and validates libsonnet-gen.json, the
// manifest that declares every library of a project and where each one is
// written. An entry is a <name>.libsonnet-gen.json body plus "output".
package manifest

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
)

// FileName is the name of the manifest. Its directory is the project root.
const FileName = "libsonnet-gen.json"

// SchemaURL is the published JSON Schema of the manifest.
const SchemaURL = "https://raw.githubusercontent.com/thisisibrahimd/libsonnet-gen/main/schema/libsonnet-gen.schema.json"

// ErrNotFound is returned by Find when no manifest exists.
var ErrNotFound = xerrors.Message("no " + FileName + " found")

// Manifest is a parsed manifest.
type Manifest struct {
	// File is the absolute path of the manifest; Root its directory.
	File, Root string
	// Libraries sorted by name.
	Libraries []Library
}

// Library is one manifest entry, converted to a library config.
type Library struct {
	Name string
	// Output is the entry's output, relative to Root with '/' separators.
	Output string
	// Shorthand reports that the entry gives one source field directly
	// instead of specs (its single target is Config.Specs[0]).
	Shorthand bool
	// Config resolves inputs against Root and writes into Root/Output.
	Config *config.Config
}

// Problem is one problem in a manifest. Path is a JSON path into the
// manifest, Library the entry it concerns (empty for the whole manifest).
type Problem struct {
	Path, Library, Msg string
}

func (p Problem) String() string {
	if p.Path == "" {
		return p.Msg
	}
	return p.Path + ": " + p.Msg
}

// Error turns problems into one multi-error, or nil.
func Error(problems []Problem) error {
	var errs error
	for _, p := range problems {
		errs = xerrors.Append(errs, xerrors.Message(p.String()))
	}
	return errs
}

// entry is a manifest entry as written: a library file body, its output, and
// the single-version shorthand source fields.
type entry struct {
	config.Config
	Output  string            `json:"output"`
	Crds    []string          `json:"crds,omitempty"`
	Openapi config.StringList `json:"openapi,omitempty"`
	Schema  string            `json:"schema,omitempty"`
	Helm    *config.HelmChart `json:"helm,omitempty"`
}

type document struct {
	Schema    string                     `json:"$schema,omitempty"`
	Libraries map[string]json.RawMessage `json:"libraries"`
}

// Find returns the manifest in dir or the nearest parent directory.
func Find(dir string) (string, error) {
	dir, err := filepath.Abs(dir)
	if err != nil {
		return "", err
	}
	for d := dir; ; {
		p := filepath.Join(d, FileName)
		if st, err := os.Stat(p); err == nil && st.Mode().IsRegular() {
			return p, nil
		}
		parent := filepath.Dir(d)
		if parent == d {
			return "", xerrors.Newf("%w in %s or any parent directory; run `libsonnet-gen init` to create one", ErrNotFound, dir)
		}
		d = parent
	}
}

// Load reads and validates the manifest file. The error is for files that
// cannot be read; everything wrong with the content is a Problem.
func Load(file string) (*Manifest, []Problem, error) {
	abs, err := filepath.Abs(file)
	if err != nil {
		return nil, nil, err
	}
	data, err := os.ReadFile(abs)
	if err != nil {
		return nil, nil, xerrors.Newf("read manifest: %w", err)
	}
	m, problems := Parse(data, filepath.Dir(abs))
	m.File = abs
	return m, problems, nil
}

// Parse validates manifest JSON whose project root is root: syntax, unknown
// fields, every library rule, cross-library rules and local references.
func Parse(data []byte, root string) (*Manifest, []Problem) {
	m := &Manifest{Root: root}
	var doc document
	if err := strictDecode(data, &doc); err != nil {
		return m, []Problem{{Msg: decodeMessage(data, err)}}
	}
	if doc.Libraries == nil {
		return m, []Problem{{Path: "libraries", Msg: "libraries is required"}}
	}

	var problems []Problem
	for _, name := range slices.Sorted(maps.Keys(doc.Libraries)) {
		lib, ps := parseEntry(name, doc.Libraries[name], root)
		problems = append(problems, ps...)
		if lib != nil {
			m.Libraries = append(m.Libraries, *lib)
		}
	}
	problems = append(problems, checkOverlap(m.Libraries)...)
	return m, problems
}

func strictDecode(data []byte, v any) error {
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.DisallowUnknownFields()
	if err := dec.Decode(v); err != nil {
		return err
	}
	if dec.More() {
		return xerrors.Message("unexpected data after the JSON object")
	}
	return nil
}

// decodeMessage gives JSON syntax errors a line and column.
func decodeMessage(data []byte, err error) string {
	var syn *json.SyntaxError
	if errors.As(err, &syn) {
		line, col := position(data, syn.Offset)
		return fmt.Sprintf("line %d, column %d: %v", line, col, err)
	}
	return strings.TrimPrefix(err.Error(), "json: ")
}

func position(data []byte, offset int64) (line, col int) {
	if offset > int64(len(data)) {
		offset = int64(len(data))
	}
	before := data[:offset]
	line = bytes.Count(before, []byte("\n")) + 1
	col = int(offset) - bytes.LastIndexByte(before, '\n') - 1
	if col < 1 {
		col = 1
	}
	return line, col
}

func parseEntry(name string, raw json.RawMessage, root string) (*Library, []Problem) {
	base := "libraries." + name
	var ps []Problem
	add := func(path, format string, args ...any) {
		ps = append(ps, Problem{Path: joinPath(base, path), Library: name, Msg: fmt.Sprintf(format, args...)})
	}

	if err := config.ValidateName(name); err != nil {
		add("", "%v", err)
	}
	var e entry
	if err := strictDecode(raw, &e); err != nil {
		add("", "%s", decodeMessage(raw, err))
		return nil, ps
	}

	output, ok := checkOutput(e.Output, add)

	cfg := e.Config
	shorthand := shorthandFields(e)
	if len(shorthand) > 0 {
		if cfg.Specs != nil || cfg.SpecGenerator != nil {
			add("", "%s cannot be combined with specs or specGenerator", strings.Join(shorthand, ", "))
			return nil, ps
		}
		cfg.Specs = []config.Target{{Crds: e.Crds, Openapi: e.Openapi, Schema: e.Schema, Helm: e.Helm}}
	}
	cfg.LibName = name
	cfg.Dir = root
	cfg.OutDir = filepath.Join(root, filepath.FromSlash(output))
	config.SetDefaults(&cfg)

	for _, p := range config.Problems(&cfg) {
		path, msg := p.Path, p.Msg
		if len(shorthand) > 0 {
			// the single target is the entry itself
			path = strings.TrimPrefix(strings.TrimPrefix(path, "specs[0]"), ".")
			msg = strings.TrimPrefix(msg, "specs[0]: ")
		}
		add(path, "%s", msg)
	}
	for _, p := range checkReferences(&cfg, len(shorthand) > 0) {
		add(p.Path, "%s", p.Msg)
	}

	if !ok {
		return nil, ps
	}
	return &Library{Name: name, Output: output, Shorthand: len(shorthand) > 0, Config: &cfg}, ps
}

func joinPath(base, path string) string {
	if path == "" {
		return base
	}
	return base + "." + path
}

func shorthandFields(e entry) []string {
	var fields []string
	if len(e.Crds) > 0 {
		fields = append(fields, "crds")
	}
	if len(e.Openapi) > 0 {
		fields = append(fields, "openapi")
	}
	if e.Schema != "" {
		fields = append(fields, "schema")
	}
	if e.Helm != nil {
		fields = append(fields, "helm")
	}
	return fields
}

// checkOutput validates an entry's output and returns it cleaned.
func checkOutput(output string, add func(path, format string, args ...any)) (string, bool) {
	if output == "" {
		add("output", "output is required")
		return "", false
	}
	slash := strings.ReplaceAll(output, `\`, "/")
	clean := filepath.ToSlash(filepath.Clean(filepath.FromSlash(slash)))
	switch {
	case filepath.IsAbs(output) || strings.HasPrefix(slash, "/") || filepath.VolumeName(output) != "":
		add("output", "output %q must be a relative path inside the project root", output)
	case slices.Contains(strings.Split(slash, "/"), ".."):
		add("output", "output %q must be a relative path inside the project root", output)
	case clean == ".":
		add("output", "output %q must not be the project root", output)
	default:
		return clean, true
	}
	return "", false
}

// checkOverlap rejects libraries whose outputs are equal or nested.
func checkOverlap(libs []Library) []Problem {
	var ps []Problem
	for i, a := range libs {
		for _, b := range libs[i+1:] {
			if a.Output == b.Output || strings.HasPrefix(b.Output+"/", a.Output+"/") || strings.HasPrefix(a.Output+"/", b.Output+"/") {
				ps = append(ps, Problem{
					Path:    "libraries." + b.Name + ".output",
					Library: b.Name,
					Msg:     fmt.Sprintf("output %q overlaps output %q of library %s", b.Output, a.Output, a.Name),
				})
			}
		}
	}
	return ps
}
