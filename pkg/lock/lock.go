// Package lock reads and writes libsonnet-gen.lock: for each installed
// library, the digest of its inputs and, per version, the upstream version it
// was pinned to, the digests of the sources it read and of its files.
package lock

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"io/fs"
	"os"
	"path/filepath"

	"github.com/mdobak/go-xerrors"
)

// FileName is the lock's name; it lives next to the manifest.
const FileName = "libsonnet-gen.lock"

// Version is the lock format this libsonnet-gen reads and writes.
const Version = 1

// Lock is the content of libsonnet-gen.lock.
type Lock struct {
	LockVersion int `json:"lockVersion"`
	// Generator is the libsonnet-gen version that wrote the lock.
	Generator string              `json:"generator"`
	Libraries map[string]*Library `json:"libraries"`
}

// Library is the locked state of one manifest entry.
type Library struct {
	Output string `json:"output"`
	// Inputs digests the entry and its local inputs (see install).
	Inputs   string            `json:"inputs"`
	Versions map[string]*Entry `json:"versions"`
}

// Entry is one generated version, keyed by its output ("" for a single
// target written straight into the library's output).
type Entry struct {
	// Source is the discovered tag or resolved chart version, Ref the git
	// ref files were read at.
	Source string `json:"source,omitempty"`
	Ref    string `json:"ref,omitempty"`
	// Fetched maps each source read (redacted URL, or local path relative
	// to the project root) to its sha256 digest.
	Fetched map[string]string `json:"fetched,omitempty"`
	// Files digests the generator-owned files of the version's directory.
	Files string `json:"files"`
}

// New returns an empty lock.
func New(generator string) *Lock {
	return &Lock{LockVersion: Version, Generator: generator, Libraries: map[string]*Library{}}
}

// Read reads the lock in dir; a missing lock is an empty one.
func Read(dir string) (*Lock, error) {
	p := filepath.Join(dir, FileName)
	data, err := os.ReadFile(p)
	if errors.Is(err, fs.ErrNotExist) {
		return New(""), nil
	}
	if err != nil {
		return nil, xerrors.Newf("read lock: %w", err)
	}
	if bytes.Contains(data, []byte("\n<<<<<<< ")) || bytes.HasPrefix(data, []byte("<<<<<<< ")) {
		return nil, xerrors.Messagef("%s has merge conflict markers: resolve the conflict, or delete the lock and run `libsonnet-gen install --refresh`", p)
	}
	var probe struct {
		LockVersion int `json:"lockVersion"`
	}
	if err := json.Unmarshal(data, &probe); err != nil {
		return nil, xerrors.Messagef("%s: %v: resolve the conflict, or delete the lock and run `libsonnet-gen install --refresh`", p, err)
	}
	if probe.LockVersion != Version {
		return nil, xerrors.Messagef("%s has lock format %d, but this libsonnet-gen reads format %d: upgrade libsonnet-gen", p, probe.LockVersion, Version)
	}
	l := New("")
	dec := json.NewDecoder(bytes.NewReader(data))
	dec.DisallowUnknownFields()
	if err := dec.Decode(l); err != nil {
		return nil, xerrors.Messagef("%s: %v", p, err)
	}
	if l.Libraries == nil {
		l.Libraries = map[string]*Library{}
	}
	return l, nil
}

// Marshal encodes the lock deterministically: sorted keys, two-space
// indentation and a trailing newline.
func (l *Lock) Marshal() ([]byte, error) {
	data, err := json.MarshalIndent(l, "", "  ")
	if err != nil {
		return nil, err
	}
	return append(data, '\n'), nil
}

// Write replaces the lock in dir atomically.
func (l *Lock) Write(dir string) error {
	data, err := l.Marshal()
	if err != nil {
		return err
	}
	tmp, err := os.CreateTemp(dir, "."+FileName+".tmp-*")
	if err != nil {
		return xerrors.Newf("write lock: %w", err)
	}
	defer os.Remove(tmp.Name())
	if _, err := tmp.Write(data); err != nil {
		_ = tmp.Close()
		return xerrors.Newf("write lock: %w", err)
	}
	if err := tmp.Close(); err != nil {
		return xerrors.Newf("write lock: %w", err)
	}
	if err := os.Chmod(tmp.Name(), 0o644); err != nil {
		return err
	}
	if err := os.Rename(tmp.Name(), filepath.Join(dir, FileName)); err != nil {
		return xerrors.Newf("write lock: %w", err)
	}
	return nil
}

// Digest returns "sha256:<hex>" of data.
func Digest(data []byte) string {
	sum := sha256.Sum256(data)
	return "sha256:" + hex.EncodeToString(sum[:])
}
