// Package infer builds a manifest entry from a source and flags, for
// `libsonnet-gen add`: it works out the library type (Helm chart, GitHub CRDs,
// OpenAPI document, CRD file or JSON Schema), fetching at most one probe
// document, and derives a Kubernetes prefix from CRD groups.
package infer

import (
	"context"
	"os"
	"path/filepath"
	"regexp"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/discovery"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/crd"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// Flags are the entry settings given on the command line. Flag names equal
// the entry keys they set.
type Flags struct {
	Type, Output, Description, PatchDir, ExtensionDir string
	// kubernetes
	Prefix, CrdPath string
	// openapi
	Include string
	// helm
	Repo, Version, SchemaMode, UsernameEnv, PasswordEnv string
}

// Entry is a manifest entry, in the key order it is written.
type Entry struct {
	Output        string                  `json:"output"`
	Type          string                  `json:"type"`
	Description   string                  `json:"description,omitempty"`
	Prefix        string                  `json:"prefix,omitempty"`
	Include       string                  `json:"include,omitempty"`
	PatchDir      string                  `json:"patchDir,omitempty"`
	ExtensionDir  string                  `json:"extensionDir,omitempty"`
	Crds          []string                `json:"crds,omitempty"`
	Openapi       string                  `json:"openapi,omitempty"`
	Schema        string                  `json:"schema,omitempty"`
	Helm          *config.HelmChart       `json:"helm,omitempty"`
	SpecGenerator *config.TargetGenerator `json:"specGenerator,omitempty"`
}

// Options of Infer.
type Options struct {
	// Root is the project root; Cwd resolves relative sources and paths.
	Root, Cwd string
	// GitHubAPI and GitHubRaw override api.github.com and
	// raw.githubusercontent.com (tests).
	GitHubAPI, GitHubRaw string
}

// Infer returns the entry for source.
func Infer(ctx context.Context, source string, f Flags, o Options) (*Entry, error) {
	typ := f.Type
	var probe []byte
	if typ == "" {
		var err error
		if typ, probe, err = detect(ctx, source, f, o); err != nil {
			return nil, err
		}
	}
	if err := checkFlags(typ, source, f); err != nil {
		return nil, err
	}

	e := &Entry{
		Output: f.Output, Type: typ, Description: f.Description,
		PatchDir: rel(f.PatchDir, o), ExtensionDir: rel(f.ExtensionDir, o),
	}
	switch typ {
	case config.TypeHelm:
		h := &config.HelmChart{Chart: source, Repo: f.Repo, Version: f.Version, SchemaMode: f.SchemaMode}
		if h.Repo == "" && !fetch.IsURL(source) {
			h.Chart = rel(source, o)
		}
		if f.UsernameEnv != "" || f.PasswordEnv != "" {
			h.Auth = &config.HelmAuth{UsernameEnv: f.UsernameEnv, PasswordEnv: f.PasswordEnv}
		}
		e.Helm = h
	case config.TypeKubernetes:
		if err := kubernetes(ctx, e, source, f, o, probe); err != nil {
			return nil, err
		}
	case config.TypeOpenAPI:
		e.Openapi, e.Include = location(source, o), f.Include
	case config.TypeJSONSchema:
		e.Schema = location(source, o)
	default:
		return nil, xerrors.Messagef("type %q is invalid, must be one of kubernetes, jsonschema, openapi, helm", typ)
	}
	return e, nil
}

// kubernetes fills a kubernetes entry: a GitHub spec generator or a CRD
// file, with a prefix derived from the CRD groups unless given.
func kubernetes(ctx context.Context, e *Entry, source string, f Flags, o Options, probe []byte) error {
	e.Prefix = f.Prefix
	if isGitHub(source) {
		if f.CrdPath == "" {
			return xerrors.Message("a GitHub repository needs --crd-path, the directory of its CRD manifests")
		}
		e.SpecGenerator = &config.TargetGenerator{Type: config.GeneratorGitHub, Repo: source, CrdPath: f.CrdPath}
		if e.Prefix == "" {
			p, err := githubPrefix(ctx, source, f.CrdPath, o)
			if err != nil {
				return err
			}
			e.Prefix = p
		}
		return nil
	}
	e.Crds = []string{location(source, o)}
	if e.Prefix != "" {
		return nil
	}
	if probe == nil {
		var err error
		if probe, err = fetch.Get(ctx, resolve(source, o)); err != nil {
			return err
		}
	}
	p, err := prefixOf(probe)
	if err != nil {
		return xerrors.Newf("%s: %w", source, err)
	}
	e.Prefix = p
	return nil
}

// detect infers the type of source, returning the probe document it read.
func detect(ctx context.Context, source string, f Flags, o Options) (string, []byte, error) {
	switch {
	case strings.HasPrefix(source, "oci://"), f.Repo != "":
		return config.TypeHelm, nil, nil
	case strings.HasSuffix(source, ".tgz"), isChartDir(resolve(source, o)):
		return config.TypeHelm, nil, nil
	case isGitHub(source):
		return config.TypeKubernetes, nil, nil
	}
	data, err := fetch.Get(ctx, resolve(source, o))
	if err != nil {
		return "", nil, xerrors.Newf("cannot read %s to infer its type (pass --type): %w", source, err)
	}
	if groups, err := crd.Groups(data); err == nil && len(groups) > 0 {
		return config.TypeKubernetes, data, nil
	}
	v, err := schema.Unmarshal(data)
	doc, ok := v.(map[string]any)
	if err != nil || !ok {
		return "", nil, xerrors.Messagef("cannot infer the type of %s: it is not a JSON or YAML document (pass --type)", source)
	}
	if doc["swagger"] != nil || doc["openapi"] != nil {
		return config.TypeOpenAPI, data, nil
	}
	return config.TypeJSONSchema, data, nil
}

// checkFlags rejects flags that do not apply to typ.
func checkFlags(typ, source string, f Flags) error {
	for _, c := range []struct {
		flag, value string
		types       []string
	}{
		{"--prefix", f.Prefix, []string{config.TypeKubernetes}},
		{"--crd-path", f.CrdPath, []string{config.TypeKubernetes}},
		{"--include", f.Include, []string{config.TypeOpenAPI}},
		{"--repo", f.Repo, []string{config.TypeHelm}},
		{"--version", f.Version, []string{config.TypeHelm}},
		{"--schema-mode", f.SchemaMode, []string{config.TypeHelm}},
		{"--username-env", f.UsernameEnv, []string{config.TypeHelm}},
		{"--password-env", f.PasswordEnv, []string{config.TypeHelm}},
	} {
		if c.value != "" && !slices.Contains(c.types, typ) {
			return xerrors.Messagef("%s does not apply to type %s (from %s)", c.flag, typ, source)
		}
	}
	if f.CrdPath != "" && !isGitHub(source) {
		return xerrors.Message("--crd-path applies only to GitHub repositories")
	}
	return nil
}

func isGitHub(source string) bool {
	_, _, err := config.ParseGitHubRepo(source)
	return err == nil && strings.Contains(source, "github.com/")
}

func isChartDir(p string) bool {
	st, err := os.Stat(filepath.Join(p, "Chart.yaml"))
	return err == nil && !st.IsDir()
}

// resolve returns source as a URL or an absolute local path.
func resolve(source string, o Options) string {
	return fetch.ResolvePath(o.Cwd, source)
}

// rel returns a local path relative to the project root, with '/'.
func rel(p string, o Options) string {
	if p == "" || fetch.IsURL(p) {
		return p
	}
	r, err := filepath.Rel(o.Root, fetch.ResolvePath(o.Cwd, p))
	if err != nil {
		return p
	}
	return filepath.ToSlash(r)
}

// location is a URL as given, or a local path relative to the root.
func location(source string, o Options) string { return rel(source, o) }

// prefixOf derives a definition prefix from the CRD groups in data.
func prefixOf(data []byte) (string, error) {
	groups, err := crd.Groups(data)
	if err != nil {
		return "", err
	}
	return Prefix(groups)
}

// Prefix turns API groups into a definition prefix: cert-manager.io gives
// ^io\.cert-manager\..*, several groups an alternation.
func Prefix(groups []string) (string, error) {
	if len(groups) == 0 {
		return "", xerrors.Message("no CustomResourceDefinitions found to derive a prefix from (pass --prefix)")
	}
	var parts []string
	for _, g := range groups {
		labels := strings.Split(g, ".")
		slices.Reverse(labels)
		parts = append(parts, regexp.QuoteMeta(strings.Join(labels, ".")))
	}
	slices.Sort(parts)
	parts = slices.Compact(parts)
	if len(parts) == 1 {
		return "^" + parts[0] + `\..*`, nil
	}
	return "^(" + strings.Join(parts, "|") + `)\..*`, nil
}

// githubPrefix reads the CRDs of the newest matching tag.
func githubPrefix(ctx context.Context, repo, crdPath string, o Options) (string, error) {
	limit, dedupe := 1, false
	cfg := config.TargetGenerator{
		Type: config.GeneratorGitHub, Repo: repo, CrdPath: crdPath, VersionLimit: &limit, DedupeCrds: &dedupe,
		IncludeVersions: config.DefaultIncludeVersions,
	}
	tg, err := discovery.NewGitHub(cfg)
	if err != nil {
		return "", err
	}
	if o.GitHubAPI != "" {
		tg.APIBaseURL = o.GitHubAPI
	}
	if o.GitHubRaw != "" {
		tg.RawBaseURL = o.GitHubRaw
	}
	targets, err := tg.Targets(ctx)
	if err != nil {
		return "", xerrors.Newf("cannot find CRDs to derive a prefix (pass --prefix or check --crd-path): %w", err)
	}
	var groups []string
	for _, u := range targets[0].Crds {
		data, err := fetch.Get(ctx, u)
		if err != nil {
			return "", err
		}
		g, err := crd.Groups(data)
		if err != nil {
			return "", xerrors.Newf("%s: %w", u, err)
		}
		groups = append(groups, g...)
	}
	return Prefix(groups)
}
