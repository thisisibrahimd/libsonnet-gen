package lock

import (
	"bytes"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"io/fs"
	"os"
	"path/filepath"
	"slices"
)

// TreeDigest digests the files below each of the given entries of dir (files
// or directories; missing ones are skipped): the sorted list of slash
// separated path, NUL, sha256 of the content. Only these entries count, so
// other files in dir never change the digest.
func TreeDigest(dir string, entries []string) (string, error) {
	var lines []string
	for _, e := range entries {
		root := filepath.Join(dir, e)
		err := filepath.WalkDir(root, func(p string, d fs.DirEntry, err error) error {
			if err != nil {
				return err
			}
			if d.IsDir() {
				return nil
			}
			data, err := os.ReadFile(p)
			if err != nil {
				return err
			}
			rel, err := filepath.Rel(dir, p)
			if err != nil {
				return err
			}
			sum := sha256.Sum256(data)
			lines = append(lines, filepath.ToSlash(rel)+"\x00"+hex.EncodeToString(sum[:]))
			return nil
		})
		if errors.Is(err, fs.ErrNotExist) {
			continue
		}
		if err != nil {
			return "", err
		}
	}
	slices.Sort(lines)
	var buf bytes.Buffer
	for _, l := range lines {
		buf.WriteString(l)
		buf.WriteByte('\n')
	}
	return Digest(buf.Bytes()), nil
}
