// Package writer validates and formats generated Jsonnet and writes it to
// disk without leaving partial results behind.
package writer

import (
	"log/slog"
	"maps"
	"os"
	"path/filepath"
	"slices"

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

// WriteFile writes content to path atomically: readers see either the old
// or the new file, never a partial one.
func WriteFile(path, content string) error {
	dir := filepath.Dir(path)
	if err := os.MkdirAll(dir, 0o755); err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, "."+filepath.Base(path)+".tmp-*")
	if err != nil {
		return err
	}
	defer os.Remove(tmp.Name())
	if _, err := tmp.WriteString(content); err != nil {
		_ = tmp.Close()
		return err
	}
	if err := tmp.Close(); err != nil {
		return err
	}
	if err := os.Chmod(tmp.Name(), 0o644); err != nil {
		return err
	}
	if err := os.Rename(tmp.Name(), path); err != nil {
		return err
	}
	slog.Info("wrote library", slog.String("file", path))
	return nil
}
