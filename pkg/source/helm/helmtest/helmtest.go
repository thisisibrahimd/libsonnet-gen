// Package helmtest provides helpers for tests of Helm chart handling.
package helmtest

import (
	"archive/tar"
	"bytes"
	"compress/gzip"
	"testing"
)

// Archive returns a gzipped tar archive containing files.
func Archive(t testing.TB, files map[string]string) []byte {
	t.Helper()
	var buf bytes.Buffer
	gz := gzip.NewWriter(&buf)
	tw := tar.NewWriter(gz)
	for name, content := range files {
		if err := tw.WriteHeader(&tar.Header{Name: name, Mode: 0o644, Size: int64(len(content)), Typeflag: tar.TypeReg}); err != nil {
			t.Fatal(err)
		}
		if _, err := tw.Write([]byte(content)); err != nil {
			t.Fatal(err)
		}
	}
	if err := tw.Close(); err != nil {
		t.Fatal(err)
	}
	if err := gz.Close(); err != nil {
		t.Fatal(err)
	}
	return buf.Bytes()
}

// Chart returns a packaged chart with a Chart.yaml and a small values.yaml.
func Chart(t testing.TB, name, version string) []byte {
	t.Helper()
	return Archive(t, map[string]string{
		name + "/Chart.yaml":  "apiVersion: v2\nname: " + name + "\nversion: " + version + "\n",
		name + "/values.yaml": "replicaCount: 1\n",
	})
}

// Isolate points Helm's configuration at an empty temporary directory, so
// tests never read the developer's real credentials, and returns it.
func Isolate(t *testing.T) string {
	t.Helper()
	dir := t.TempDir()
	t.Setenv("HELM_CONFIG_HOME", dir)
	t.Setenv("HELM_REGISTRY_CONFIG", "")
	t.Setenv("HELM_REPOSITORY_CONFIG", "")
	return dir
}
