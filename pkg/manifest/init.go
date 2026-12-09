package manifest

import (
	"errors"
	"io/fs"
	"os"
	"path/filepath"

	"github.com/mdobak/go-xerrors"
)

// Default is the manifest written by `libsonnet-gen init`.
func Default() []byte {
	return []byte("{\n  \"$schema\": \"" + SchemaURL + "\",\n  \"libraries\": {}\n}\n")
}

// Create writes the default manifest into dir. It never replaces an
// existing file, even when racing another process.
func Create(dir string) (string, error) {
	p := filepath.Join(dir, FileName)
	f, err := os.OpenFile(p, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o644)
	if errors.Is(err, fs.ErrExist) {
		return "", xerrors.Messagef("%s already exists; it was not changed", p)
	}
	if err != nil {
		return "", xerrors.Newf("create manifest: %w", err)
	}
	if _, err := f.Write(Default()); err != nil {
		_ = f.Close()
		return "", xerrors.Newf("write manifest: %w", err)
	}
	if err := f.Close(); err != nil {
		return "", xerrors.Newf("write manifest: %w", err)
	}
	return p, nil
}
