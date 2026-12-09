package manifest

import (
	"fmt"
	"os"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// kind of a local reference.
type kind int

const (
	file kind = iota
	dir
	fileOrDir
)

// checkReferences reports local paths of cfg that do not exist or have the
// wrong kind. URLs and oci:// references are skipped; nothing is fetched.
// Paths are relative to the entry; shorthand entries have no specs[0].
func checkReferences(cfg *config.Config, shorthand bool) []config.Problem {
	var ps []config.Problem
	check := func(path, p string, want kind) {
		if p == "" || fetch.IsURL(p) {
			return
		}
		resolved := fetch.ResolvePath(cfg.Dir, p)
		st, err := os.Stat(resolved)
		switch {
		case err != nil:
			ps = append(ps, config.Problem{Path: path, Msg: resolved + " does not exist"})
		case want == file && st.IsDir():
			ps = append(ps, config.Problem{Path: path, Msg: resolved + " is a directory, not a file"})
		case want == dir && !st.IsDir():
			ps = append(ps, config.Problem{Path: path, Msg: resolved + " is not a directory"})
		}
	}
	checkAuth := func(base string, a *config.HelmAuth) {
		if a == nil {
			return
		}
		check(base+".auth.caFile", a.CAFile, file)
		check(base+".auth.certFile", a.CertFile, file)
		check(base+".auth.keyFile", a.KeyFile, file)
	}

	check("patchDir", cfg.PatchDir, dir)
	check("extensionDir", cfg.ExtensionDir, dir)
	for i, t := range cfg.Specs {
		base := fmt.Sprintf("specs[%d].", i)
		if shorthand {
			base = ""
		}
		for j, c := range t.Crds {
			check(fmt.Sprintf("%scrds[%d]", base, j), c, file)
		}
		for j, o := range t.Openapi {
			path := base + "openapi"
			if len(t.Openapi) > 1 {
				path = fmt.Sprintf("%s[%d]", path, j)
			}
			check(path, o, file)
		}
		check(base+"schema", t.Schema, file)
		if h := t.Helm; h != nil {
			if h.Repo == "" {
				check(base+"helm.chart", h.Chart, fileOrDir)
			}
			checkAuth(base+"helm", h.Auth)
		}
	}
	if g := cfg.SpecGenerator; g != nil {
		checkAuth("specGenerator", g.Auth)
	}
	return ps
}
