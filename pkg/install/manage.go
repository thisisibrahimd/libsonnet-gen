package install

import (
	"context"
	"fmt"
	"regexp"
	"slices"
	"strings"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/discovery"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/lock"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

// Forget removes libraries from the lock and, unless keepFiles, deletes their
// generated files with the prune rules of install.
func Forget(root string, names []string, keepFiles bool) error {
	lk, err := lock.Read(root)
	if err != nil {
		return err
	}
	changed := false
	for _, n := range names {
		locked := lk.Libraries[n]
		if locked == nil {
			continue
		}
		if !keepFiles {
			if err := prune(root, locked, nil); err != nil {
				return err
			}
		}
		delete(lk.Libraries, n)
		changed = true
	}
	if !changed {
		return nil
	}
	return lk.Write(root)
}

// Status of a library's version.
const (
	StatusUpToDate     = "up-to-date"
	StatusOutdated     = "outdated"
	StatusMissing      = "missing"
	StatusNotUpdatable = "not-updatable"
	StatusError        = "error"
)

// Row is one line of `outdated`.
type Row struct {
	Name    string `json:"name"`
	Current string `json:"current"`
	Latest  string `json:"latest"`
	Status  string `json:"status"`
	Error   string `json:"error,omitempty"`
}

// Candidates lists a library's upstream versions, newest first, filtered by
// includeVersions (stable releases by default). ok is false for libraries
// whose versions cannot be listed (static URLs, local files).
func Candidates(ctx context.Context, root string, lib *manifest.Library, auth credentials.Options) (versions []string, ok bool, err error) {
	c := lib.Config
	if g := c.SpecGenerator; g != nil {
		lister := func(ctx context.Context, repo, chart string) ([]string, error) {
			a, err := credentials.FromConfig(auth, g.Auth, root)
			if err != nil {
				return nil, err
			}
			return helm.ListVersions(ctx, repo, chart, a)
		}
		vs, err := discovery.List(ctx, *g, lister)
		return vs, true, err
	}
	h := chartOf(c)
	if h == nil {
		return nil, false, nil
	}
	a, err := credentials.FromConfig(auth, h.Auth, root)
	if err != nil {
		return nil, true, err
	}
	all, err := helm.ListVersions(ctx, h.Repo, h.Chart, a)
	if err != nil {
		return nil, true, err
	}
	include := regexp.MustCompile(config.DefaultIncludeVersions)
	for _, v := range all {
		if include.MatchString(v) {
			versions = append(versions, v)
		}
	}
	return versions, true, nil
}

// Listable reports whether a library's upstream versions can be listed: a
// spec generator, or a chart from a repository or an OCI registry.
func Listable(lib *manifest.Library) bool {
	return lib.Config.SpecGenerator != nil || chartOf(lib.Config) != nil
}

// chartOf returns the chart of a library's first Helm target whose versions
// can be listed: from a repository or an OCI registry.
func chartOf(c *config.Config) *config.HelmChart {
	for _, t := range c.Specs {
		if h := t.Helm; h != nil && (h.Repo != "" || strings.HasPrefix(h.Chart, "oci://")) {
			return h
		}
	}
	return nil
}

func sameVersion(a, b string) bool {
	return strings.TrimPrefix(a, "v") == strings.TrimPrefix(b, "v")
}

// Outdated reports each library's current and newest version. Listing errors
// mark only that library's row.
func Outdated(ctx context.Context, m *manifest.Manifest, lk *lock.Lock, lib *manifest.Library, auth credentials.Options) Row {
	row := Row{Name: lib.Name}
	versions, ok, err := Candidates(ctx, m.Root, lib, auth)
	switch {
	case !ok:
		row.Status = StatusNotUpdatable
		return row
	case err != nil:
		row.Status, row.Error = StatusError, err.Error()
		return row
	case len(versions) == 0:
		row.Status, row.Error = StatusError, "no versions match"
		return row
	}
	row.Latest = versions[0]

	var current []string
	if locked := lk.Libraries[lib.Name]; locked != nil {
		for _, v := range locked.Versions {
			if v.Source != "" {
				current = append(current, v.Source)
			}
		}
	}
	if len(current) == 0 {
		if g := lib.Config.SpecGenerator; g != nil {
			current = g.Versions
		} else if h := chartOf(lib.Config); h != nil && h.Version != "" {
			current = []string{h.Version}
		}
	}
	// the newest current version, in upstream order
	for _, v := range versions {
		if slices.ContainsFunc(current, func(c string) bool { return sameVersion(c, v) }) {
			row.Current = v
			break
		}
	}
	if row.Current == "" && len(current) > 0 {
		row.Current = slices.Max(current)
	}

	switch {
	case lib.Config.SpecGenerator != nil && !slices.ContainsFunc(current, func(c string) bool { return sameVersion(c, row.Latest) }):
		row.Status = StatusMissing
	case lib.Config.SpecGenerator == nil && !sameVersion(row.Current, row.Latest):
		row.Status = StatusOutdated
	default:
		row.Status = StatusUpToDate
	}
	return row
}

// Pin is a version written in the manifest, at Path below "libraries".
type Pin struct {
	Path  []string
	Value any // string, or []string for specGenerator.versions
}

// Pins returns the versions pinned in a library's entry: helm.version of
// its targets and specGenerator.versions.
func Pins(lib *manifest.Library) []Pin {
	c := lib.Config
	if g := c.SpecGenerator; g != nil {
		if len(g.Versions) > 0 {
			return []Pin{{Path: []string{lib.Name, "specGenerator", "versions"}, Value: g.Versions}}
		}
		return nil
	}
	var pins []Pin
	for i, t := range c.Specs {
		if t.Helm == nil || t.Helm.Version == "" {
			continue
		}
		path := []string{lib.Name, "helm", "version"}
		if !lib.Shorthand {
			path = []string{lib.Name, "specs", fmt.Sprintf("[%d]", i), "helm", "version"}
		}
		pins = append(pins, Pin{Path: path, Value: t.Helm.Version})
	}
	return pins
}

// Bumped returns the new value of a pin for the newest version, and whether
// it changes.
func Bumped(p Pin, newest string) (any, bool) {
	switch v := p.Value.(type) {
	case []string:
		if slices.ContainsFunc(v, func(c string) bool { return sameVersion(c, newest) }) {
			return v, false
		}
		return []string{newest}, true
	case string:
		return newest, !sameVersion(v, newest)
	}
	return p.Value, false
}
