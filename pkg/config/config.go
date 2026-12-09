// Package config loads and validates single-library files,
// <name>.libsonnet-gen.json.
package config

import (
	"bytes"
	"encoding/json"
	"fmt"
	"net/url"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"
)

// Library types
const (
	TypeKubernetes = "kubernetes"
	TypeJSONSchema = "jsonschema"
	TypeOpenAPI    = "openapi"
	TypeHelm       = "helm"
)

// Spec generator types
const (
	GeneratorGitHub = "github"
	GeneratorHelm   = "helm"
)

// Helm schema modes
const (
	SchemaModeAuto   = "auto"
	SchemaModeSchema = "schema"
	SchemaModeInfer  = "infer"
	SchemaModeMerge  = "merge"
)

// FileSuffix ends the name of every single-library file: the library is
// named after the rest of the file name (<name>.libsonnet-gen.json).
const FileSuffix = ".libsonnet-gen.json"

// nameRe matches valid library names.
var nameRe = regexp.MustCompile(`^[A-Za-z0-9][A-Za-z0-9._-]*$`)

// DefaultIncludeVersions matches plain semantic version tags (optionally
// prefixed with "v").
const DefaultIncludeVersions = `^v?\d+\.\d+\.\d+$`

// DefaultVersionLimit is the number of versions discovered by spec generators
// when neither versionLimit nor versions are set.
const DefaultVersionLimit = 10

// StringList is a list of strings that may also be written as a single
// string in JSON.
type StringList []string

// UnmarshalJSON accepts "a" as well as ["a", "b"].
func (s *StringList) UnmarshalJSON(data []byte) error {
	var one string
	if err := json.Unmarshal(data, &one); err == nil {
		if one == "" {
			*s = nil
		} else {
			*s = StringList{one}
		}
		return nil
	}
	var many []string
	if err := json.Unmarshal(data, &many); err != nil {
		return xerrors.New("must be a string or a list of strings")
	}
	*s = many
	return nil
}

// HelmChart identifies a Helm chart.
//
// Chart is either
//   - a chart name, resolved through Repo (an HTTP(S) chart repository or
//     the name of a repository added with `helm repo add`),
//   - a full oci:// reference (oci://ghcr.io/org/charts/name),
//   - a URL or path to a packaged chart (.tgz), or
//   - a path to an unpacked chart directory.
type HelmChart struct {
	Chart   string `json:"chart"`
	Repo    string `json:"repo,omitempty"`
	Version string `json:"version,omitempty"`
	// SchemaMode controls where the values schema comes from: "auto"
	// (values.schema.json if present, else inferred from values.yaml),
	// "schema", "infer" or "merge" (schema plus inferred keys).
	SchemaMode string `json:"schemaMode,omitempty"`
	// Auth configures access to private repositories and registries.
	Auth *HelmAuth `json:"auth,omitempty"`
}

// HelmAuth configures access to a private chart repository or OCI
// registry. Secrets are never stored in the config: UsernameEnv and
// PasswordEnv name environment variables holding them. Without explicit
// credentials, the Helm CLI's logins (`helm repo add`, `helm registry
// login`) are used.
type HelmAuth struct {
	UsernameEnv           string `json:"usernameEnv,omitempty"`
	PasswordEnv           string `json:"passwordEnv,omitempty"`
	CAFile                string `json:"caFile,omitempty"`
	CertFile              string `json:"certFile,omitempty"`
	KeyFile               string `json:"keyFile,omitempty"`
	InsecureSkipTLSVerify bool   `json:"insecureSkipTLSVerify,omitempty"`
	PlainHTTP             bool   `json:"plainHttp,omitempty"`
	PassCredentials       bool   `json:"passCredentials,omitempty"`
}

// Target defines one library version to generate.
type Target struct {
	// Output is the directory, relative to the config file's directory, to
	// write to; typically the version. It may be empty for a config with a
	// single target: the library is then written to the config's directory.
	Output string `json:"output,omitempty"`

	// kubernetes: CRD manifests (URLs or paths)
	Crds []string `json:"crds,omitempty"`
	// kubernetes / openapi: one or more OpenAPI v2/v3 documents (JSON or YAML)
	Openapi StringList `json:"openapi,omitempty"`
	// kubernetes: regex selecting definitions; overrides the library prefix.
	Prefix string `json:"prefix,omitempty"`
	// openapi: regex selecting schema names; overrides the library include.
	Include string `json:"include,omitempty"`

	// jsonschema: path or URL of the JSON Schema
	Schema string `json:"schema,omitempty"`

	// helm: chart to generate values helpers for
	Helm *HelmChart `json:"helm,omitempty"`

	// Pin is the upstream version a spec generator discovered this target
	// at; empty for listed specs.
	Pin Pin `json:"-"`
}

// Pin identifies a discovered version: Version is the tag or chart version,
// Ref the git ref its files were read at (GitHub; empty for Helm).
type Pin struct {
	Version string `json:"version,omitempty"`
	Ref     string `json:"ref,omitempty"`
}

// TargetGenerator discovers targets automatically.
type TargetGenerator struct {
	// Type is "github" (CRDs from a GitHub repository) or "helm" (chart
	// versions from a Helm repository or OCI registry).
	Type string `json:"type"`

	// github: repository URL; helm: chart repository URL or the name of a
	// repository added with `helm repo add` (unset for oci:// charts)
	Repo string `json:"repo,omitempty"`

	// github
	CrdPath    string `json:"crdPath,omitempty"`
	DedupeCrds *bool  `json:"dedupeCrds,omitempty"`

	// helm
	Chart      string    `json:"chart,omitempty"`
	SchemaMode string    `json:"schemaMode,omitempty"`
	Auth       *HelmAuth `json:"auth,omitempty"`

	VersionLimit    *int     `json:"versionLimit,omitempty"`
	IncludeVersions string   `json:"includeVersions,omitempty"`
	Versions        []string `json:"versions,omitempty"`
	VersionPrefix   *string  `json:"versionPrefix,omitempty"`

	// Pinned replaces discovery with versions found earlier (see
	// libsonnet-gen.lock): no listing, no deduplication, same refs.
	Pinned []Pin `json:"-"`
}

// Config describes one library, read from <name>.libsonnet-gen.json.
type Config struct {
	// Type of library: kubernetes (default), jsonschema, openapi or helm.
	Type        string `json:"type,omitempty"`
	Description string `json:"description,omitempty"`

	// Prefix selects definitions (kubernetes) for every target.
	Prefix string `json:"prefix,omitempty"`
	// Include selects schema names (openapi) for every target.
	Include string `json:"include,omitempty"`
	// PatchDir holds .libsonnet patches merged into every target's
	// main.libsonnet; ExtensionDir holds extensions copied to every target.
	PatchDir     string `json:"patchDir,omitempty"`
	ExtensionDir string `json:"extensionDir,omitempty"`

	Specs         []Target         `json:"specs,omitempty"`
	SpecGenerator *TargetGenerator `json:"specGenerator,omitempty"`

	// LibName is the library name, taken from the file name.
	LibName string `json:"-"`
	// Dir is the directory containing the config file. Relative input paths
	// in the config are resolved against it.
	Dir string `json:"-"`
	// OutDir is the library directory that target outputs are written
	// under. Empty means Dir (a library file); a manifest entry sets it to
	// its output.
	OutDir string `json:"-"`
}

// TargetPrefix returns the definition prefix of t: its own, or the library's.
func (c *Config) TargetPrefix(t *Target) string {
	if t.Prefix != "" {
		return t.Prefix
	}
	return c.Prefix
}

// TargetInclude returns the schema filter of t: its own, or the library's.
func (c *Config) TargetInclude(t *Target) string {
	if t.Include != "" {
		return t.Include
	}
	return c.Include
}

// OutputDir returns the directory a target is written to.
func (c *Config) OutputDir(t *Target) string {
	base := c.OutDir
	if base == "" {
		base = c.Dir
	}
	return filepath.Join(base, t.Output)
}

// NameFromFile returns the library name of a single-library file, which must
// be named <name>.libsonnet-gen.json.
func NameFromFile(file string) (string, error) {
	base := filepath.Base(file)
	name, ok := strings.CutSuffix(base, FileSuffix)
	if !ok || name == "" {
		return "", xerrors.Messagef("config file %q must be named <name>%s", base, FileSuffix)
	}
	if err := ValidateName(name); err != nil {
		return "", xerrors.Messagef("%s (from %s)", err, base)
	}
	return name, nil
}

// ValidateName checks a library name: letters, digits, '.', '_' and '-',
// starting with a letter or digit.
func ValidateName(name string) error {
	if !nameRe.MatchString(name) {
		return xerrors.Messagef("library name %q must start with a letter or digit and contain only letters, digits, '.', '_' and '-'", name)
	}
	return nil
}

// ForTarget returns a single-target library of type typ named name, written
// directly into dir. SetDefaults and Validate are applied.
func ForTarget(typ, name, dir string, lib Config, t Target) (*Config, error) {
	if err := ValidateName(name); err != nil {
		return nil, err
	}
	lib.Type, lib.LibName, lib.Dir = typ, name, dir
	t.Output = ""
	lib.Specs = []Target{t}
	SetDefaults(&lib)
	if err := Validate(&lib); err != nil {
		return nil, err
	}
	return &lib, nil
}

// Load reads, defaults and validates a single-library file. Unknown fields
// are rejected to catch typos.
func Load(file string) (*Config, error) {
	name, err := NameFromFile(file)
	if err != nil {
		return nil, err
	}
	data, err := os.ReadFile(file)
	if err != nil {
		return nil, xerrors.Newf("failed to read config file: %w", err)
	}

	cfg, err := Parse(data)
	if err != nil {
		return nil, xerrors.Newf("%s: %w", file, err)
	}
	cfg.LibName = name

	abs, err := filepath.Abs(file)
	if err != nil {
		return nil, err
	}
	cfg.Dir = filepath.Dir(abs)
	return cfg, nil
}

// Parse decodes, defaults and validates config JSON.
func Parse(data []byte) (*Config, error) {
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.DisallowUnknownFields()

	var cfg Config
	if err := dec.Decode(&cfg); err != nil {
		return nil, xerrors.Newf("invalid config: %w", err)
	}

	SetDefaults(&cfg)
	if err := Validate(&cfg); err != nil {
		return nil, xerrors.Newf("invalid config: %w", err)
	}
	return &cfg, nil
}

// SetDefaults fills in default values.
func SetDefaults(c *Config) {
	if c.Type == "" {
		c.Type = TypeKubernetes
	}
	if c.SpecGenerator != nil {
		setGeneratorDefaults(c.SpecGenerator)
	}
	for i := range c.Specs {
		if h := c.Specs[i].Helm; h != nil && h.SchemaMode == "" {
			h.SchemaMode = SchemaModeAuto
		}
	}
}

func setGeneratorDefaults(g *TargetGenerator) {
	if g.IncludeVersions == "" {
		g.IncludeVersions = DefaultIncludeVersions
	}
	switch g.Type {
	case GeneratorGitHub:
		if g.DedupeCrds == nil {
			g.DedupeCrds = new(true)
		}
		if g.VersionPrefix == nil {
			g.VersionPrefix = new("v")
		}
	case GeneratorHelm:
		if g.SchemaMode == "" {
			g.SchemaMode = SchemaModeAuto
		}
	}
}

// Problem is one validation problem: the JSON path of the field it concerns
// (for example specs[0].helm.repo; empty for the whole config) and the
// message, which names the field as libsonnet-gen has always reported it.
type Problem struct {
	Path string
	Msg  string
}

// Validate checks the config for consistency and returns all problems found.
func Validate(c *Config) error {
	var errs error
	for _, p := range Problems(c) {
		errs = xerrors.Append(errs, xerrors.Message(p.Msg))
	}
	return errs
}

// Problems checks the config for consistency and returns every problem with
// the JSON path of its field.
func Problems(c *Config) []Problem {
	var ps []Problem
	add := func(path, format string, args ...any) {
		ps = append(ps, Problem{Path: path, Msg: fmt.Sprintf(format, args...)})
	}

	switch c.Type {
	case TypeKubernetes, TypeJSONSchema, TypeOpenAPI, TypeHelm:
	default:
		add("type", "type %q is invalid, must be one of kubernetes, jsonschema, openapi, helm", c.Type)
	}
	validateFilters("", "", c.Type, c.Prefix, c.Include, add)

	if c.SpecGenerator != nil {
		validateGenerator(c, add)
	} else if len(c.Specs) == 0 {
		add("", "either specs or specGenerator must be set")
	}

	outputs := map[string]int{}
	for i, t := range c.Specs {
		validateTarget(c.Type, i, t, add)
		if t.Output == "" && len(c.Specs) > 1 {
			add(fmt.Sprintf("specs[%d].output", i), "specs[%d]: output may be empty only when there is a single target", i)
		}
		if prev, ok := outputs[t.Output]; ok && t.Output != "" {
			add(fmt.Sprintf("specs[%d].output", i), "specs[%d]: output %q is already used by specs[%d]", i, t.Output, prev)
		}
		outputs[t.Output] = i
	}

	return ps
}

type addFunc func(path, format string, args ...any)

// join returns the JSON path of field below base.
func join(base, field string) string {
	if base == "" {
		return field
	}
	return base + "." + field
}

// validateFilters checks prefix (kubernetes only) and include (openapi only).
// base is the JSON path of the object, msg the prefix of its messages.
func validateFilters(base, msg, typ, prefix, include string, add addFunc) {
	if prefix != "" {
		if typ != TypeKubernetes {
			add(join(base, "prefix"), "%sprefix is only supported for kubernetes libraries (use include for openapi)", msg)
		} else if _, err := regexp.Compile(prefix); err != nil {
			add(join(base, "prefix"), "%sprefix is not a valid regular expression: %v", msg, err)
		}
	}
	if include != "" {
		if typ != TypeOpenAPI {
			add(join(base, "include"), "%sinclude is only supported for openapi libraries", msg)
		} else if _, err := regexp.Compile(include); err != nil {
			add(join(base, "include"), "%sinclude is not a valid regular expression: %v", msg, err)
		}
	}
}

func validateTarget(typ string, i int, t Target, add addFunc) {
	p := fmt.Sprintf("specs[%d]", i)
	if t.Output != "" && (filepath.IsAbs(t.Output) || strings.Contains(filepath.ToSlash(filepath.Clean(t.Output)), "..")) {
		add(p+".output", "%s: output %q must be a relative path inside the config file's directory", p, t.Output)
	}
	validateFilters(p, p+": ", typ, t.Prefix, t.Include, add)

	set := map[string]bool{
		"crds":    len(t.Crds) > 0,
		"openapi": len(t.Openapi) > 0,
		"schema":  t.Schema != "",
		"helm":    t.Helm != nil,
	}
	allowed := map[string][]string{
		TypeKubernetes: {"crds", "openapi"},
		TypeOpenAPI:    {"openapi"},
		TypeJSONSchema: {"schema"},
		TypeHelm:       {"helm"},
	}[typ]
	var present []string
	for _, k := range []string{"crds", "openapi", "schema", "helm"} {
		if !set[k] {
			continue
		}
		present = append(present, k)
		if !slices.Contains(allowed, k) {
			add(p+"."+k, "%s: %q is not supported for type %q (expected one of %s)", p, k, typ, strings.Join(allowed, ", "))
		}
	}
	if len(present) == 0 && len(allowed) > 0 {
		add(p, "%s: one of %s is required for type %q", p, strings.Join(allowed, ", "), typ)
	}
	if len(present) > 1 {
		add(p, "%s: %s are mutually exclusive", p, strings.Join(present, " and "))
	}
	if t.Helm != nil {
		validateHelm(p+".helm", t.Helm.Chart, t.Helm.Repo, t.Helm.SchemaMode, t.Helm.Auth, add)
	}
}

func validateHelm(p, chart, repo, schemaMode string, auth *HelmAuth, add addFunc) {
	if chart == "" {
		add(p+".chart", "%s: chart is required", p)
	}
	if !validSchemaMode(schemaMode) {
		add(p+".schemaMode", "%s: schemaMode %q is invalid, must be one of auto, schema, infer, merge", p, schemaMode)
	}
	if repo != "" && strings.Contains(repo, "://") {
		if u, err := url.Parse(repo); err != nil || (u.Scheme != "http" && u.Scheme != "https") {
			add(p+".repo", "%s: repo %q must be an http(s):// URL or the name of a repository added with `helm repo add` (for OCI, set chart to oci://<registry>/<path>/<name>)", p, repo)
		}
	}
	if a := auth; a != nil {
		if (a.UsernameEnv == "") != (a.PasswordEnv == "") {
			add(p+".auth", "%s.auth: usernameEnv and passwordEnv must be set together", p)
		}
		if (a.CertFile == "") != (a.KeyFile == "") {
			add(p+".auth", "%s.auth: certFile and keyFile must be set together", p)
		}
	}
}

func validateGenerator(c *Config, add addFunc) {
	g := c.SpecGenerator
	p := "specGenerator"
	if len(c.Specs) > 0 {
		add("specs", "specs and specGenerator are mutually exclusive")
	}
	if g.VersionLimit != nil && len(g.Versions) > 0 {
		add(p+".versionLimit", "%s: versionLimit and versions are mutually exclusive", p)
	}
	if g.VersionLimit != nil && *g.VersionLimit < 1 {
		add(p+".versionLimit", "%s: versionLimit must be at least 1", p)
	}
	if _, err := regexp.Compile(g.IncludeVersions); err != nil {
		add(p+".includeVersions", "%s: includeVersions is not a valid regular expression: %v", p, err)
	}

	switch g.Type {
	case GeneratorGitHub:
		if c.Type != TypeKubernetes {
			add(p+".type", "%s: type github is only supported for kubernetes libraries", p)
		}
		if g.Repo == "" {
			add(p+".repo", "%s: repo is required", p)
		} else if _, _, err := ParseGitHubRepo(g.Repo); err != nil {
			add(p+".repo", "%s: %v", p, err)
		}
		if strings.Trim(g.CrdPath, "/") == "" {
			add(p+".crdPath", "%s: crdPath is required", p)
		}
		if c.Prefix == "" {
			add("prefix", "prefix is required with a github spec generator")
		}
	case GeneratorHelm:
		if c.Type != TypeHelm {
			add(p+".type", "%s: type helm requires the library type to be helm", p)
		}
		if g.Chart == "" {
			add(p+".chart", "%s: chart is required", p)
		}
		if g.Repo == "" && !strings.HasPrefix(g.Chart, "oci://") {
			add(p+".repo", "%s: repo is required unless chart is an oci:// reference", p)
		}
		validateHelm(p, g.Chart, g.Repo, g.SchemaMode, g.Auth, add)
	default:
		add(p+".type", "%s: type %q is invalid, must be github or helm", p, g.Type)
	}
}

var githubRepoRe = regexp.MustCompile(`^(?:https?://)?(?:www\.)?github\.com/([^/\s]+)/([^/\s]+?)(?:\.git)?/?$`)

// ParseGitHubRepo extracts owner and repository name from a GitHub URL such
// as https://github.com/owner/repo(.git).
func ParseGitHubRepo(repo string) (owner, name string, err error) {
	m := githubRepoRe.FindStringSubmatch(strings.TrimSpace(repo))
	if m == nil {
		return "", "", xerrors.Newf("repo %q is not a GitHub repository URL (https://github.com/<owner>/<repo>)", repo)
	}
	return m[1], m[2], nil
}

func validSchemaMode(m string) bool {
	switch m {
	case "", SchemaModeAuto, SchemaModeSchema, SchemaModeInfer, SchemaModeMerge:
		return true
	}
	return false
}
