package config

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestParse_Valid(t *testing.T) {
	tests := map[string]string{
		"kubernetes crds":         `{"libName": "x", "specs": [{"output": "1", "crds": ["a.yaml"], "prefix": "^io\\.x\\..*"}]}`,
		"kubernetes openapi":      `{"libName": "x", "specs": [{"output": "1", "openapi": "a.json"}]}`,
		"kubernetes openapi list": `{"libName": "x", "specs": [{"output": "1", "openapi": ["a.json", "b.json"]}]}`,
		"jsonschema":              `{"type": "jsonschema", "libName": "x", "specs": [{"output": "1", "schema": "s.json"}]}`,
		"openapi":                 `{"type": "openapi", "libName": "x", "specs": [{"output": "1", "openapi": "a.yaml", "prefix": "^Pet"}]}`,
		"helm":                    `{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "app", "repo": "https://c.example.com", "version": "1.0.0"}}]}`,
		"helm repo name":          `{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "app", "repo": "mycompany"}}]}`,
		"helm auth":               `{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "oci://r/app", "auth": {"usernameEnv": "U", "passwordEnv": "P"}}}]}`,
		"github generator":        `{"libName": "x", "specs": [], "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "config/crd", "prefix": "^x"}}`,
		"helm generator":          `{"type": "helm", "libName": "x", "specGenerator": {"type": "helm", "repo": "oci://ghcr.io/o", "chart": "app", "versionLimit": 3}}`,
		"helm generator oci":      `{"type": "helm", "libName": "x", "specGenerator": {"type": "helm", "chart": "oci://ghcr.io/o/app"}}`,
	}
	for name, cfg := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := Parse([]byte(cfg))
			require.NoError(t, err)
		})
	}
}

func TestParse_Defaults(t *testing.T) {
	c, err := Parse([]byte(`{"libName": "x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "prefix": "x"}}`))
	require.NoError(t, err)
	assert.Equal(t, TypeKubernetes, c.Type)
	assert.Equal(t, ".", c.OutputDir)
	assert.Equal(t, DefaultIncludeVersions, c.SpecGenerator.IncludeVersions)
	assert.True(t, *c.SpecGenerator.DedupeCrds)
	assert.Equal(t, "v", *c.SpecGenerator.VersionPrefix)

	c, err = Parse([]byte(`{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "./c"}}]}`))
	require.NoError(t, err)
	assert.Equal(t, SchemaModeAuto, c.Specs[0].Helm.SchemaMode)
}

func TestParse_Invalid(t *testing.T) {
	tests := map[string]struct{ cfg, err string }{
		"unknown field":           {`{"libName": "x", "specs": [{"output": "1", "crdz": []}]}`, "unknown field"},
		"missing libName":         {`{"specs": [{"output": "1", "crds": ["a"]}]}`, "libName is required"},
		"no specs":                {`{"libName": "x"}`, "either specs or specGenerator"},
		"bad type":                {`{"type": "nope", "libName": "x", "specs": [{"output": "1"}]}`, "type \"nope\" is invalid"},
		"crds and openapi":        {`{"libName": "x", "specs": [{"output": "1", "crds": ["a"], "openapi": "b"}]}`, "mutually exclusive"},
		"no source":               {`{"libName": "x", "specs": [{"output": "1"}]}`, "one of crds, openapi is required"},
		"wrong source for type":   {`{"type": "jsonschema", "libName": "x", "specs": [{"output": "1", "crds": ["a"]}]}`, "not supported for type"},
		"bad prefix":              {`{"libName": "x", "specs": [{"output": "1", "crds": ["a"], "prefix": "("}]}`, "not a valid regular expression"},
		"duplicate output":        {`{"libName": "x", "specs": [{"output": "1", "crds": ["a"]}, {"output": "1", "crds": ["b"]}]}`, "already used"},
		"escaping output":         {`{"libName": "x", "specs": [{"output": "../x", "crds": ["a"]}]}`, "relative path inside outputDir"},
		"absolute output":         {`{"libName": "x", "specs": [{"output": "/x", "crds": ["a"]}]}`, "relative path inside outputDir"},
		"bad schema mode":         {`{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "c", "schemaMode": "x"}}]}`, "schemaMode"},
		"bad repo scheme":         {`{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "c", "repo": "ftp://x"}}]}`, "http(s)://"},
		"half auth":               {`{"type": "helm", "libName": "x", "specs": [{"output": "1", "helm": {"chart": "c", "auth": {"usernameEnv": "U"}}}]}`, "set together"},
		"specs and generator":     {`{"libName": "x", "specs": [{"output": "1", "crds": ["a"]}], "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "prefix": "x"}}`, "mutually exclusive"},
		"limit and versions":      {`{"libName": "x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "prefix": "x", "versionLimit": 2, "versions": ["1"]}}`, "mutually exclusive"},
		"bad github repo":         {`{"libName": "x", "specGenerator": {"type": "github", "repo": "https://gitlab.com/o/r", "crdPath": "c", "prefix": "x"}}`, "not a GitHub repository"},
		"generator type mismatch": {`{"libName": "x", "specGenerator": {"type": "helm", "repo": "https://c", "chart": "a"}}`, "library type to be helm"},
		"helm generator no repo":  {`{"type": "helm", "libName": "x", "specGenerator": {"type": "helm", "chart": "a"}}`, "repo is required"},
	}
	for name, tt := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := Parse([]byte(tt.cfg))
			require.Error(t, err)
			assert.Contains(t, err.Error(), tt.err)
		})
	}
}

func TestLoad_ResolvesOutputDir(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, "config.json")
	require.NoError(t, os.WriteFile(p, []byte(`{"libName": "x", "outputDir": "out", "specs": [{"output": "1", "crds": ["a"]}]}`), 0o644))
	c, err := Load(p)
	require.NoError(t, err)
	assert.Equal(t, filepath.Join(dir, "out"), c.OutputDir)
	assert.Equal(t, dir, c.Dir)

	_, err = Load(filepath.Join(dir, "missing.json"))
	require.Error(t, err)
}

func TestParseGitHubRepo(t *testing.T) {
	for _, in := range []string{"https://github.com/o/r", "https://github.com/o/r.git", "github.com/o/r/", "http://www.github.com/o/r"} {
		o, r, err := ParseGitHubRepo(in)
		require.NoError(t, err, in)
		assert.Equal(t, "o", o)
		assert.Equal(t, "r", r)
	}
	_, _, err := ParseGitHubRepo("https://github.com/o")
	require.Error(t, err)
}

// TestRepositoryConfigs ensures every library config in the repository is
// valid under the strict parser.
func TestRepositoryConfigs(t *testing.T) {
	files, err := filepath.Glob(filepath.Join("..", "..", "libs", "*", "config.json"))
	require.NoError(t, err)
	require.NotEmpty(t, files)
	for _, f := range files {
		_, err := Load(f)
		assert.NoError(t, err, f)
	}
}
