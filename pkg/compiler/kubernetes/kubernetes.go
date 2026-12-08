// Package kubernetes compiles Kubernetes schema definitions (from OpenAPI
// documents or CRDs) into a multi-file Jsonnet library with one entry per
// group, version and kind, constructors and docsonnet documentation.
package kubernetes

import (
	"path"
	"path/filepath"
	"regexp"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/kubernetes/model"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/kubernetes/render"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/library"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
)

// Options describe the generated library.
type Options struct {
	// Prefix is a regular expression selecting the definitions to include.
	Prefix      string
	LibName     string
	Version     string
	Description string
}

// Library compiles the definitions matching opts.Prefix into the files of a
// library: gen.libsonnet and _gen/<group>/<version>/<kind>.libsonnet.
func Library(defs swagger.Definitions, opts Options) (library.Files, error) {
	if _, err := regexp.Compile(opts.Prefix); err != nil {
		return nil, xerrors.Newf("invalid prefix: %w", err)
	}
	groups := model.Load(&defs, opts.Prefix)
	if len(groups) == 0 {
		return nil, xerrors.Newf("no definitions match prefix %q (%d definitions loaded)", opts.Prefix, len(defs))
	}

	files := library.Files{
		library.IndexFile: render.Index(groups, opts.LibName, "", opts.Version, opts.Description).String(),
	}
	for name, group := range groups {
		for fn, o := range render.Group(name, group) {
			files[path.Join(library.GenDir, name, filepath.ToSlash(fn))] = o.String()
		}
	}
	return files, nil
}
