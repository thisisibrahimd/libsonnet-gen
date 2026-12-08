// Package chart is the model of a Helm chart as far as values generation is
// concerned (Chart.yaml, values.yaml, values.schema.json and subcharts),
// loaded from a directory or an in-memory archive, plus chart version
// ordering and selection.
package chart

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"errors"
	"io"
	"io/fs"
	"maps"
	"os"
	"path"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	"sigs.k8s.io/yaml"
)

// Limits applied when reading chart archives.
const (
	maxArchiveBytes = 256 << 20 // total uncompressed size
	maxArchiveFiles = 20000
)

// Chart is the subset of a Helm chart relevant for values generation.
type Chart struct {
	Metadata Metadata
	// Values is the raw values.yaml (may be nil).
	Values []byte
	// Schema is the raw values.schema.json (may be nil).
	Schema []byte
	// Dependencies are the subcharts found in the charts/ directory, keyed
	// by the name (or alias) under which their values live.
	Dependencies map[string]*Chart
}

// Metadata is the subset of Chart.yaml used by the generator.
type Metadata struct {
	APIVersion   string       `json:"apiVersion"`
	Name         string       `json:"name"`
	Version      string       `json:"version"`
	AppVersion   string       `json:"appVersion"`
	Description  string       `json:"description"`
	Home         string       `json:"home"`
	Dependencies []Dependency `json:"dependencies"`
}

// Dependency is an entry of Chart.yaml's dependencies.
type Dependency struct {
	Name       string `json:"name"`
	Alias      string `json:"alias"`
	Version    string `json:"version"`
	Repository string `json:"repository"`
}

// LoadDir loads an unpacked chart directory.
func LoadDir(dir string) (*Chart, error) {
	st, err := os.Stat(dir)
	if err != nil {
		return nil, err
	}
	if !st.IsDir() {
		return nil, xerrors.Newf("%s is not a directory", dir)
	}
	return loadFS(os.DirFS(dir), ".")
}

// LoadArchive loads a packaged chart (.tgz). The archive is read entirely in
// memory; nothing is extracted to disk.
func LoadArchive(data []byte) (*Chart, error) {
	fsys, root, err := archiveFS(data)
	if err != nil {
		return nil, err
	}
	return loadFS(fsys, root)
}

// memFS is a minimal in-memory fs.FS (only ReadFile/ReadDir semantics are
// needed by loadFS).
type memFS map[string][]byte

func (m memFS) Open(name string) (fs.File, error) {
	return nil, &fs.PathError{Op: "open", Path: name, Err: fs.ErrInvalid}
}

func (m memFS) ReadFile(name string) ([]byte, error) {
	if d, ok := m[name]; ok {
		return d, nil
	}
	return nil, &fs.PathError{Op: "read", Path: name, Err: fs.ErrNotExist}
}

// entries returns the direct children (files and directories) of dir.
func (m memFS) entries(dir string) []string {
	seen := map[string]bool{}
	prefix := dir + "/"
	if dir == "." {
		prefix = ""
	}
	for p := range m {
		if !strings.HasPrefix(p, prefix) {
			continue
		}
		rest := strings.TrimPrefix(p, prefix)
		child, _, _ := strings.Cut(rest, "/")
		seen[child] = true
	}
	return slices.Sorted(maps.Keys(seen))
}

func archiveFS(data []byte) (memFS, string, error) {
	gz, err := gzip.NewReader(bytes.NewReader(data))
	if err != nil {
		return nil, "", xerrors.Newf("chart archive is not gzip compressed: %w", err)
	}
	defer gz.Close()

	tr := tar.NewReader(gz)
	files := memFS{}
	var total int64
	roots := map[string]bool{}
	for {
		hdr, err := tr.Next()
		if errors.Is(err, io.EOF) {
			break
		}
		if err != nil {
			return nil, "", xerrors.Newf("reading chart archive: %w", err)
		}
		if hdr.Typeflag != tar.TypeReg {
			continue
		}
		name := path.Clean(strings.TrimPrefix(hdr.Name, "./"))
		if name == "." || strings.HasPrefix(name, "../") || path.IsAbs(name) {
			continue
		}
		if !relevant(name) {
			continue
		}
		if len(files) >= maxArchiveFiles {
			return nil, "", xerrors.New("chart archive contains too many files")
		}
		total += hdr.Size
		if total > maxArchiveBytes {
			return nil, "", xerrors.Newf("chart archive exceeds %d bytes", maxArchiveBytes)
		}
		content, err := io.ReadAll(io.LimitReader(tr, hdr.Size+1))
		if err != nil {
			return nil, "", xerrors.Newf("reading %s from chart archive: %w", name, err)
		}
		files[name] = content
		root, _, _ := strings.Cut(name, "/")
		roots[root] = true
	}

	for root := range roots {
		if _, ok := files[root+"/Chart.yaml"]; ok {
			return files, root, nil
		}
	}
	return nil, "", xerrors.New("chart archive does not contain a Chart.yaml")
}

// relevant reports whether an archive entry is needed for values generation.
func relevant(name string) bool {
	switch path.Base(name) {
	case "Chart.yaml", "values.yaml", "values.schema.json":
		return true
	}
	return strings.Contains(name, "/charts/") && strings.HasSuffix(name, ".tgz")
}

type readFS interface {
	ReadFile(name string) ([]byte, error)
}

func loadFS(fsys fs.FS, root string) (*Chart, error) {
	read := func(name string) ([]byte, error) {
		p := path.Join(root, name)
		if r, ok := fsys.(readFS); ok {
			return r.ReadFile(p)
		}
		return fs.ReadFile(fsys, p)
	}

	meta, err := read("Chart.yaml")
	if err != nil {
		return nil, xerrors.Newf("reading Chart.yaml: %w", err)
	}
	c := &Chart{Dependencies: map[string]*Chart{}}
	if err := yaml.Unmarshal(meta, &c.Metadata); err != nil {
		return nil, xerrors.Newf("parsing Chart.yaml: %w", err)
	}

	if c.Values, err = read("values.yaml"); err != nil && !errors.Is(err, fs.ErrNotExist) {
		return nil, xerrors.Newf("reading values.yaml: %w", err)
	}
	if c.Schema, err = read("values.schema.json"); err != nil && !errors.Is(err, fs.ErrNotExist) {
		return nil, xerrors.Newf("reading values.schema.json: %w", err)
	}

	subs, err := loadSubcharts(fsys, root, read)
	if err != nil {
		return nil, err
	}

	// map subcharts to the key their values live under (alias or name)
	for _, sub := range subs {
		key := sub.Metadata.Name
		for _, d := range c.Metadata.Dependencies {
			if d.Name == sub.Metadata.Name && d.Alias != "" {
				key = d.Alias
				break
			}
		}
		c.Dependencies[key] = sub
	}
	return c, nil
}

func loadSubcharts(fsys fs.FS, root string, read func(string) ([]byte, error)) ([]*Chart, error) {
	var names []string
	chartsDir := path.Join(root, "charts")
	switch f := fsys.(type) {
	case memFS:
		names = f.entries(chartsDir)
	default:
		entries, err := fs.ReadDir(fsys, chartsDir)
		if err != nil {
			if errors.Is(err, fs.ErrNotExist) {
				return nil, nil
			}
			return nil, err
		}
		for _, e := range entries {
			names = append(names, e.Name())
		}
	}

	var subs []*Chart
	for _, name := range names {
		var sub *Chart
		var err error
		if strings.HasSuffix(name, ".tgz") {
			data, rerr := read(path.Join("charts", name))
			if rerr != nil {
				return nil, rerr
			}
			sub, err = LoadArchive(data)
		} else {
			if _, statErr := read(path.Join("charts", name, "Chart.yaml")); statErr != nil {
				continue
			}
			sub, err = loadFS(fsys, path.Join(chartsDir, name))
		}
		if err != nil {
			return nil, xerrors.Newf("loading subchart %s: %w", name, err)
		}
		subs = append(subs, sub)
	}
	return subs, nil
}
