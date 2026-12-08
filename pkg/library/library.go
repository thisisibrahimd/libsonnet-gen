// Package library defines the on-disk layout of a generated library and
// assembles its files:
//
//	gen.libsonnet        generated index (or the whole single-file library)
//	_gen/                further generated files (Kubernetes libraries)
//	main.libsonnet       entry point: gen.libsonnet plus the custom patches
//	_custom/             hand-written patches, merged by main.libsonnet
//	extensions/          hand-written extensions, imported explicitly by users
package library

import (
	"io/fs"
	"log/slog"
	"os"
	"path"
	"path/filepath"
	"sort"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/builder"
)

// Names of the entries of a library directory.
const (
	IndexFile     = "gen.libsonnet"
	MainFile      = "main.libsonnet"
	GenDir        = "_gen"
	CustomDir     = "_custom"
	ExtensionsDir = "extensions"
)

// Entries returns the top-level entries of a library directory owned by the
// generator. Regenerating a library replaces them, so that files for kinds
// that no longer exist do not linger; other files are kept.
func Entries() []string {
	return []string{IndexFile, MainFile, GenDir, CustomDir, ExtensionsDir}
}

// Files maps paths (relative to the library directory, slash separated) to
// their contents.
type Files map[string]string

// Assemble returns the complete library: the generated files, the patches
// of patchDir under _custom/ and the extensions of extensionDir under
// extensions/ (both optional), and main.libsonnet merging the patches into
// gen.libsonnet.
func Assemble(generated Files, patchDir, extensionDir string) (Files, error) {
	files := make(Files, len(generated))
	for p, c := range generated {
		files[p] = c
	}

	var patches []string
	if patchDir != "" {
		copied, err := collect(patchDir, CustomDir)
		if err != nil {
			return nil, xerrors.Newf("custom patches: %w", err)
		}
		for p, c := range copied {
			files[p] = c
			patches = append(patches, p)
		}
		sort.Strings(patches)
	}
	if extensionDir != "" {
		copied, err := collect(extensionDir, ExtensionsDir)
		if err != nil {
			return nil, xerrors.Newf("extensions: %w", err)
		}
		for p, c := range copied {
			files[p] = c
		}
	}

	if _, ok := files[MainFile]; !ok {
		files[MainFile] = Main(patches).String()
	}
	return files, nil
}

// Main creates main.libsonnet: the generated index (gen.libsonnet) with all
// hand-written patches added on top.
//
// patches are paths of the patch files; files outside the _custom directory
// are referenced by their base name inside it (historical behavior).
func Main(patches []string) builder.Type {
	index := builder.Import("", IndexFile)
	if len(patches) == 0 {
		return index
	}

	elems := []builder.Type{index}
	for _, a := range patches {
		a = filepath.ToSlash(a)
		if !strings.HasPrefix(a, CustomDir+"/") {
			a = path.Join(CustomDir, path.Base(a))
		}
		elems = append(elems, builder.Import("", a))
	}
	return builder.Add("", elems...)
}

// collect reads all .libsonnet files below dir and returns them keyed by
// prefix/<path relative to dir>.
func collect(dir, prefix string) (Files, error) {
	st, err := os.Stat(dir)
	if err != nil {
		return nil, err
	}
	if !st.IsDir() {
		return nil, xerrors.Newf("%s is not a directory", dir)
	}

	out := Files{}
	err = filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil {
			return err
		}
		if d.IsDir() || filepath.Ext(p) != ".libsonnet" {
			return nil
		}
		rel, err := filepath.Rel(dir, p)
		if err != nil {
			return err
		}
		content, err := os.ReadFile(p)
		if err != nil {
			return err
		}
		out[prefix+"/"+filepath.ToSlash(rel)] = string(content)
		return nil
	})
	if err != nil {
		return nil, err
	}
	if len(out) == 0 {
		slog.Warn("no .libsonnet files found", slog.String("dir", dir))
	}
	return out, nil
}
