package chart_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/chart"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/helmtest"
)

func TestLoadArchive_WithSubchartsAndAliases(t *testing.T) {
	sub := helmtest.Archive(t, map[string]string{
		"redis/Chart.yaml":  "apiVersion: v2\nname: redis\nversion: 1.0.0\n",
		"redis/values.yaml": "port: 6379\n",
	})
	data := helmtest.Archive(t, map[string]string{
		"app/Chart.yaml":                       "apiVersion: v2\nname: app\nversion: 0.1.0\ndependencies:\n  - name: redis\n    alias: cache\n    version: 1.0.0\n",
		"app/values.yaml":                      "replicaCount: 1\n",
		"app/templates/deployment.yaml":        "ignored",
		"app/charts/redis-1.0.0.tgz":           string(sub),
		"app/charts/common/Chart.yaml":         "apiVersion: v2\nname: common\nversion: 2.0.0\n",
		"app/charts/common/values.yaml":        "global: {}\nlabels: {}\n",
		"../evil/Chart.yaml":                   "apiVersion: v2\nname: evil\n",
		"app/charts/common/values.schema.json": `{"type": "object", "properties": {"labels": {"type": "object"}}}`,
	})

	c, err := chart.LoadArchive(data)
	require.NoError(t, err)
	assert.Equal(t, "app", c.Metadata.Name)
	require.Contains(t, c.Dependencies, "cache")
	require.Contains(t, c.Dependencies, "common")
	assert.Equal(t, "redis", c.Dependencies["cache"].Metadata.Name)
	assert.Equal(t, "port: 6379\n", string(c.Dependencies["cache"].Values))
	assert.NotEmpty(t, c.Dependencies["common"].Schema)
}

func TestLoadArchive_Invalid(t *testing.T) {
	_, err := chart.LoadArchive([]byte("not gzip"))
	require.Error(t, err)
	_, err = chart.LoadArchive(helmtest.Archive(t, map[string]string{"x/values.yaml": "a: 1"}))
	require.ErrorContains(t, err, "Chart.yaml")
}

func TestLoadDir(t *testing.T) {
	dir := t.TempDir()
	require.NoError(t, os.WriteFile(filepath.Join(dir, "Chart.yaml"), []byte("apiVersion: v2\nname: d\nversion: 1.0.0\n"), 0o644))
	require.NoError(t, os.WriteFile(filepath.Join(dir, "values.yaml"), []byte("a: 1\n"), 0o644))
	require.NoError(t, os.MkdirAll(filepath.Join(dir, "charts"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(dir, "charts", "sub-1.0.0.tgz"), helmtest.Chart(t, "sub", "1.0.0"), 0o644))

	c, err := chart.LoadDir(dir)
	require.NoError(t, err)
	assert.Equal(t, "d", c.Metadata.Name)
	assert.Contains(t, c.Dependencies, "sub")
}

func TestSelectVersion(t *testing.T) {
	v, err := chart.SelectVersion([]string{"1.0.0", "1.10.0", "1.9.0", "2.0.0-rc.1"}, "")
	require.NoError(t, err)
	assert.Equal(t, "1.10.0", v)
	v, err = chart.SelectVersion([]string{"v1.0.0"}, "1.0.0")
	require.NoError(t, err)
	assert.Equal(t, "v1.0.0", v)
	_, err = chart.SelectVersion([]string{"1.0.0"}, "3.0.0")
	require.Error(t, err)
}
