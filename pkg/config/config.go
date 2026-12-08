// Package config loads and validates libsonnet-gen config.json files.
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
//   - a chart name, resolved through Repo (an HTTP(S) chart repository or an
//     oci:// registry namespace),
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
	// Output is the sub directory (relative to outputDir) to write to,
	// typically the version.
	Output string `json:"output"`

	// kubernetes: CRD manifests (URLs or paths)
	Crds []string `json:"crds,omitempty"`
	// kubernetes / openapi: one or more OpenAPI v2/v3 documents (JSON or YAML)
	Openapi StringList `json:"openapi,omitempty"`
	// kubernetes: regex selecting definitions; openapi: regex selecting
	// schema names
	Prefix string `json:"prefix,omitempty"`

	// jsonschema: path or URL of the JSON Schema
	Schema string `json:"schema,omitempty"`

	// helm: chart to generate values helpers for
	Helm *HelmChart `json:"helm,omitempty"`

	PatchDir     string `json:"patchDir,omitempty"`
	ExtensionDir string `json:"extensionDir,omitempty"`
}

// TargetGenerator discovers targets automatically.
type TargetGenerator struct {
	// Type is "github" (CRDs from a GitHub repository) or "helm" (chart
	// versions from a Helm repository or OCI registry).
	Type string `json:"type"`

	// github: repository URL; helm: chart repository URL or oci:// namespace
	Repo string `json:"repo"`

	// github
	CrdPath    string `json:"crdPath,omitempty"`
	Prefix     string `json:"prefix,omitempty"`
	DedupeCrds *bool  `json:"dedupeCrds,omitempty"`

	// helm
	Chart      string    `json:"chart,omitempty"`
	SchemaMode string    `json:"schemaMode,omitempty"`
	Auth       *HelmAuth `json:"auth,omitempty"`

	VersionLimit    *int     `json:"versionLimit,omitempty"`
	IncludeVersions string   `json:"includeVersions,omitempty"`
	Versions        []string `json:"versions,omitempty"`
	VersionPrefix   *string  `json:"versionPrefix,omitempty"`

	// PatchDir and ExtensionDir are applied to every generated target.
	PatchDir     string `json:"patchDir,omitempty"`
	ExtensionDir string `json:"extensionDir,omitempty"`
}

// Config holds settings for this generator
type Config struct {
	// Type of library: kubernetes (default), jsonschema, openapi or helm.
	Type          string           `json:"type,omitempty"`
	LibName       string           `json:"libName"`
	Description   string           `json:"description,omitempty"`
	OutputDir     string           `json:"outputDir,omitempty"`
	Specs         []Target         `json:"specs"`
	SpecGenerator *TargetGenerator `json:"specGenerator,omitempty"`

	// Dir is the directory containing the config file. Relative paths in
	// the config are resolved against it.
	Dir string `json:"-"`
}

// Load reads, defaults and validates a config file. Unknown fields are
// rejected to catch typos.
func Load(file string) (*Config, error) {
	data, err := os.ReadFile(file)
	if err != nil {
		return nil, xerrors.Newf("failed to read config file: %w", err)
	}

	cfg, err := Parse(data)
	if err != nil {
		return nil, xerrors.Newf("%s: %w", file, err)
	}

	abs, err := filepath.Abs(file)
	if err != nil {
		return nil, err
	}
	cfg.Dir = filepath.Dir(abs)
	// resolve output dir relative to config file's directory
	if !filepath.IsAbs(cfg.OutputDir) {
		cfg.OutputDir = filepath.Join(cfg.Dir, cfg.OutputDir)
	}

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
	if c.OutputDir == "" {
		c.OutputDir = "."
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

// Validate checks the config for consistency and returns all problems found.
func Validate(c *Config) error {
	var errs error
	add := func(format string, args ...any) {
		errs = xerrors.Append(errs, xerrors.Messagef(format, args...))
	}

	if c.LibName == "" {
		add("libName is required")
	}
	switch c.Type {
	case TypeKubernetes, TypeJSONSchema, TypeOpenAPI, TypeHelm:
	default:
		add("type %q is invalid, must be one of kubernetes, jsonschema, openapi, helm", c.Type)
	}

	if c.SpecGenerator != nil {
		validateGenerator(c, add)
	} else if len(c.Specs) == 0 {
		add("either specs or specGenerator must be set")
	}

	outputs := map[string]int{}
	for i, t := range c.Specs {
		validateTarget(c.Type, i, t, add)
		if prev, ok := outputs[t.Output]; ok && t.Output != "" {
			add("specs[%d]: output %q is already used by specs[%d]", i, t.Output, prev)
		}
		outputs[t.Output] = i
	}

	return errs
}

func validateTarget(typ string, i int, t Target, add func(string, ...any)) {
	p := fmt.Sprintf("specs[%d]", i)
	if t.Output == "" {
		add("%s: output is required", p)
	} else if filepath.IsAbs(t.Output) || strings.Contains(filepath.ToSlash(filepath.Clean(t.Output)), "..") {
		add("%s: output %q must be a relative path inside outputDir", p, t.Output)
	}
	if t.Prefix != "" {
		if _, err := regexp.Compile(t.Prefix); err != nil {
			add("%s: prefix is not a valid regular expression: %v", p, err)
		}
	}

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
			add("%s: %q is not supported for type %q (expected one of %s)", p, k, typ, strings.Join(allowed, ", "))
		}
	}
	if len(present) == 0 && len(allowed) > 0 {
		add("%s: one of %s is required for type %q", p, strings.Join(allowed, ", "), typ)
	}
	if len(present) > 1 {
		add("%s: %s are mutually exclusive", p, strings.Join(present, " and "))
	}
	if t.Helm != nil {
		validateHelm(p+".helm", *t.Helm, add)
	}
}

func validateHelm(p string, h HelmChart, add func(string, ...any)) {
	if h.Chart == "" {
		add("%s: chart is required", p)
	}
	if !validSchemaMode(h.SchemaMode) {
		add("%s: schemaMode %q is invalid, must be one of auto, schema, infer, merge", p, h.SchemaMode)
	}
	if h.Repo != "" && strings.Contains(h.Repo, "://") {
		if u, err := url.Parse(h.Repo); err != nil || (u.Scheme != "http" && u.Scheme != "https" && u.Scheme != "oci") {
			add("%s: repo %q must be an http(s):// or oci:// URL, or the name of a repository added with `helm repo add`", p, h.Repo)
		}
	}
	if a := h.Auth; a != nil {
		if (a.UsernameEnv == "") != (a.PasswordEnv == "") {
			add("%s.auth: usernameEnv and passwordEnv must be set together", p)
		}
		if (a.CertFile == "") != (a.KeyFile == "") {
			add("%s.auth: certFile and keyFile must be set together", p)
		}
	}
}

func validateGenerator(c *Config, add func(string, ...any)) {
	g := c.SpecGenerator
	p := "specGenerator"
	if len(c.Specs) > 0 {
		add("specs and specGenerator are mutually exclusive")
	}
	if g.VersionLimit != nil && len(g.Versions) > 0 {
		add("%s: versionLimit and versions are mutually exclusive", p)
	}
	if g.VersionLimit != nil && *g.VersionLimit < 1 {
		add("%s: versionLimit must be at least 1", p)
	}
	if _, err := regexp.Compile(g.IncludeVersions); err != nil {
		add("%s: includeVersions is not a valid regular expression: %v", p, err)
	}

	switch g.Type {
	case GeneratorGitHub:
		if c.Type != TypeKubernetes {
			add("%s: type github is only supported for kubernetes libraries", p)
		}
		if g.Repo == "" {
			add("%s: repo is required", p)
		} else if _, _, err := ParseGitHubRepo(g.Repo); err != nil {
			add("%s: %v", p, err)
		}
		if strings.Trim(g.CrdPath, "/") == "" {
			add("%s: crdPath is required", p)
		}
		if g.Prefix == "" {
			add("%s: prefix is required", p)
		} else if _, err := regexp.Compile(g.Prefix); err != nil {
			add("%s: prefix is not a valid regular expression: %v", p, err)
		}
	case GeneratorHelm:
		if c.Type != TypeHelm {
			add("%s: type helm requires the library type to be helm", p)
		}
		if g.Chart == "" {
			add("%s: chart is required", p)
		}
		if g.Repo == "" && !strings.HasPrefix(g.Chart, "oci://") {
			add("%s: repo is required unless chart is an oci:// reference", p)
		}
		validateHelm(p, HelmChart{Chart: g.Chart, Repo: g.Repo, SchemaMode: g.SchemaMode, Auth: g.Auth}, add)
	default:
		add("%s: type %q is invalid, must be github or helm", p, g.Type)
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
