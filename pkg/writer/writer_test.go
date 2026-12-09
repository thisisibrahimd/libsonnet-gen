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

func TestRemove(t *testing.T) {
	root := t.TempDir()
	lib := filepath.Join(root, "lib", "redis")
	require.NoError(t, WriteDir(filepath.Join(lib, "1.0"), map[string]string{"main.libsonnet": "{}", "_gen/a.libsonnet": "{}"}, nil))

	removed, err := Remove(filepath.Join(lib, "1.0"), root, []string{"main.libsonnet", "_gen"})
	require.NoError(t, err)
	assert.True(t, removed)
	assert.NoDirExists(t, filepath.Join(root, "lib"), "empty parents are removed up to the root")
	assert.DirExists(t, root)

	require.NoError(t, WriteDir(lib, map[string]string{"main.libsonnet": "{}"}, nil))
	require.NoError(t, os.WriteFile(filepath.Join(lib, "README.md"), []byte("keep"), 0o644))
	removed, err = Remove(lib, root, []string{"main.libsonnet"})
	require.NoError(t, err)
	assert.False(t, removed)
	assert.FileExists(t, filepath.Join(lib, "README.md"), "user files and their directory are kept")
	assert.NoFileExists(t, filepath.Join(lib, "main.libsonnet"))

	_, err = Remove(root, root, nil)
	require.ErrorContains(t, err, "not inside")
}
