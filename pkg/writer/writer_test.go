package writer

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestWriteDir_RemovesStaleFilesAndKeepsOthers(t *testing.T) {
	dir := t.TempDir()
	require.NoError(t, os.MkdirAll(filepath.Join(dir, "_gen", "old"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(dir, "_gen", "old", "stale.libsonnet"), []byte("{}"), 0o644))
	require.NoError(t, os.WriteFile(filepath.Join(dir, "README.md"), []byte("keep"), 0o644))

	err := WriteDir(dir, map[string]string{
		"gen.libsonnet":        "{ a: import '_gen/new/x.libsonnet' }",
		"_gen/new/x.libsonnet": "{x:1}",
	}, []string{"gen.libsonnet", "_gen"})
	require.NoError(t, err)

	assert.NoFileExists(t, filepath.Join(dir, "_gen", "old", "stale.libsonnet"))
	assert.FileExists(t, filepath.Join(dir, "README.md"))
	x, err := os.ReadFile(filepath.Join(dir, "_gen", "new", "x.libsonnet"))
	require.NoError(t, err)
	assert.Equal(t, "{ x: 1 }\n", string(x), "files are formatted")
}

func TestWriteDir_InvalidJsonnetWritesNothing(t *testing.T) {
	dir := filepath.Join(t.TempDir(), "lib")
	require.NoError(t, os.MkdirAll(filepath.Join(dir, "_gen"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(dir, "gen.libsonnet"), []byte("{ previous: true }\n"), 0o644))

	err := WriteDir(dir, map[string]string{"gen.libsonnet": "{ a: }", "_gen/b.libsonnet": "{}"}, []string{"gen.libsonnet", "_gen"})
	require.Error(t, err)

	prev, err := os.ReadFile(filepath.Join(dir, "gen.libsonnet"))
	require.NoError(t, err)
	assert.Equal(t, "{ previous: true }\n", string(prev), "previous library is untouched")
	assert.NoFileExists(t, filepath.Join(dir, "_gen", "b.libsonnet"))
}

func TestWriteFile(t *testing.T) {
	path := filepath.Join(t.TempDir(), "sub", "lib.libsonnet")
	require.NoError(t, WriteFile(path, "{}\n"))
	require.NoError(t, WriteFile(path, "{ a: 1 }\n"))
	got, err := os.ReadFile(path)
	require.NoError(t, err)
	assert.Equal(t, "{ a: 1 }\n", string(got))
	entries, err := os.ReadDir(filepath.Dir(path))
	require.NoError(t, err)
	assert.Len(t, entries, 1, "no temporary files are left behind")
}
