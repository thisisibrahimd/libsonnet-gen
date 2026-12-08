package library

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

func TestAssemble_PatchesAndExtensions(t *testing.T) {
	src := t.TempDir()
	patches := filepath.Join(src, "custom")
	require.NoError(t, os.MkdirAll(filepath.Join(patches, "nested"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(patches, "a.libsonnet"), []byte("{a:1}"), 0o644))
	require.NoError(t, os.WriteFile(filepath.Join(patches, "nested", "a.libsonnet"), []byte("{b:2}"), 0o644))
	require.NoError(t, os.WriteFile(filepath.Join(patches, "ignored.txt"), []byte("x"), 0o644))
	ext := filepath.Join(src, "ext")
	require.NoError(t, os.MkdirAll(ext, 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(ext, "e.libsonnet"), []byte("{e:1}"), 0o644))

	files, err := Assemble(Files{IndexFile: "{}"}, patches, ext)
	require.NoError(t, err)

	main, err := writer.Format(MainFile, files[MainFile])
	require.NoError(t, err)
	assert.Equal(t, "(import 'gen.libsonnet') + (import '_custom/a.libsonnet') + (import '_custom/nested/a.libsonnet')\n", main,
		"same-named patches in sub directories do not collide")
	assert.Equal(t, "{e:1}", files["extensions/e.libsonnet"])
	assert.Equal(t, "{b:2}", files["_custom/nested/a.libsonnet"])
	assert.NotContains(t, files, "_custom/ignored.txt")

	_, err = Assemble(Files{IndexFile: "{}"}, filepath.Join(src, "missing"), "")
	require.Error(t, err)
}

func TestAssemble_WithoutPatches(t *testing.T) {
	files, err := Assemble(Files{IndexFile: "{}"}, "", "")
	require.NoError(t, err)
	assert.Equal(t, "(import 'gen.libsonnet')", files[MainFile])
}
