// Package writer validates and formats generated Jsonnet and writes it to
// disk without leaving partial results behind.
package writer

import (
	"log/slog"
	"maps"
	"os"
	"path/filepath"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/google/go-jsonnet/formatter"
)

// Format validates and formats Jsonnet source. path identifies the source
// in error messages.
func Format(path, src string) (string, error) {
	return formatter.Format(path, src, formatter.DefaultOptions())
}

// WriteDir formats every file and then writes them below dir (paths are
// slash separated and relative to dir), after removing the entries of dir
// listed in replace. Nothing is written when any file is invalid Jsonnet,
// so a failed run never leaves a half-written directory behind.
func WriteDir(dir string, files map[string]string, replace []string) error {
	formatted, err := formatAll(files)
	if err != nil {
		return err
	}
	if err := clean(dir, replace); err != nil {
		return err
	}
	for _, p := range slices.Sorted(maps.Keys(formatted)) {
		full := filepath.Join(dir, filepath.FromSlash(p))
		if err := os.MkdirAll(filepath.Dir(full), 0o755); err != nil {
			return xerrors.Newf("create dir for %s: %w", p, err)
		}
		if err := os.WriteFile(full, []byte(formatted[p]), 0o644); err != nil {
			return xerrors.Newf("write %s: %w", p, err)
		}
		slog.Debug("wrote file", slog.String("file", full))
	}
	slog.Info("wrote library", slog.String("dir", dir), slog.Int("files", len(formatted)))
	return nil
}

func formatAll(files map[string]string) (map[string]string, error) {
	out := make(map[string]string, len(files))
	for p, c := range files {
		s, err := Format(p, c)
		if err != nil {
			return nil, xerrors.Newf("generated invalid jsonnet in %s: %w", p, err)
		}
		out[p] = s
	}
	return out, nil
}

// Remove deletes the given entries of dir, then removes dir and its parents
// while they are empty, stopping at stopAt, which is never removed and must
// contain dir. It reports whether dir itself is gone; a directory that still
// holds other files is kept.
func Remove(dir, stopAt string, entries []string) (bool, error) {
	dir, stop := filepath.Clean(dir), filepath.Clean(stopAt)
	if !strings.HasPrefix(dir, stop+string(filepath.Separator)) {
		return false, xerrors.Newf("%s is not inside %s", dir, stop)
	}
	for _, e := range entries {
		if err := os.RemoveAll(filepath.Join(dir, e)); err != nil {
			return false, xerrors.Newf("remove %s: %w", e, err)
		}
	}
	for d := dir; d != stop; d = filepath.Dir(d) {
		left, err := os.ReadDir(d)
		switch {
		case os.IsNotExist(err):
			continue
		case err != nil:
			return false, err
		case len(left) > 0:
			return d != dir, nil
		}
		if err := os.Remove(d); err != nil {
			return false, xerrors.Newf("remove %s: %w", d, err)
		}
	}
	return true, nil
}

// clean creates dir and removes the given entries from it.
func clean(dir string, entries []string) error {
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return xerrors.Newf("create output dir: %w", err)
	}
	for _, e := range entries {
		if err := os.RemoveAll(filepath.Join(dir, e)); err != nil {
			return xerrors.Newf("remove stale %s: %w", e, err)
		}
	}
	return nil
}
