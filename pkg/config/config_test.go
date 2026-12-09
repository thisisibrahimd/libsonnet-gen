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
		"kubernetes crds":         `{"prefix": "^io\\.x\\..*", "specs": [{"output": "1", "crds": ["a.yaml"]}]}`,
		"kubernetes openapi":      `{"specs": [{"output": "1", "openapi": "a.json"}]}`,
		"kubernetes openapi list": `{"specs": [{"output": "1", "openapi": ["a.json", "b.json"]}]}`,
		"target prefix override":  `{"prefix": "^a", "specs": [{"output": "1", "crds": ["a"]}, {"output": "2", "crds": ["b"], "prefix": "^b"}]}`,
		"single target no output": `{"specs": [{"crds": ["a.yaml"]}]}`,
		"patches":                 `{"patchDir": "custom", "extensionDir": "ext", "specs": [{"output": "1", "crds": ["a"]}]}`,
		"jsonschema":              `{"type": "jsonschema", "specs": [{"output": "1", "schema": "s.json"}]}`,
		"openapi":                 `{"type": "openapi", "include": "^Pet", "specs": [{"output": "1", "openapi": "a.yaml"}]}`,
		"openapi target include":  `{"type": "openapi", "specs": [{"output": "1", "openapi": "a.yaml", "include": "^Pet"}]}`,
		"helm":                    `{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "app", "repo": "https://c.example.com", "version": "1.0.0"}}]}`,
		"helm repo name":          `{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "app", "repo": "mycompany"}}]}`,
		"helm oci chart":          `{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "oci://r/app"}}]}`,
		"helm auth":               `{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "oci://r/app", "auth": {"usernameEnv": "U", "passwordEnv": "P"}}}]}`,
		"github generator":        `{"prefix": "^x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "config/crd"}}`,
		"helm generator":          `{"type": "helm", "specGenerator": {"type": "helm", "repo": "https://c.example.com", "chart": "app", "versionLimit": 3}}`,
		"helm generator oci":      `{"type": "helm", "specGenerator": {"type": "helm", "chart": "oci://ghcr.io/o/app"}}`,
	}
	for name, cfg := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := Parse([]byte(cfg))
			require.NoError(t, err)
		})
	}
}

func TestParse_Defaults(t *testing.T) {
	c, err := Parse([]byte(`{"prefix": "x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c"}}`))
	require.NoError(t, err)
	assert.Equal(t, TypeKubernetes, c.Type)
	assert.Equal(t, DefaultIncludeVersions, c.SpecGenerator.IncludeVersions)
	assert.True(t, *c.SpecGenerator.DedupeCrds)
	assert.Equal(t, "v", *c.SpecGenerator.VersionPrefix)

	c, err = Parse([]byte(`{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "./c"}}]}`))
	require.NoError(t, err)
	assert.Equal(t, SchemaModeAuto, c.Specs[0].Helm.SchemaMode)
}

func TestParse_Invalid(t *testing.T) {
	tests := map[string]struct{ cfg, err string }{
		"unknown field":            {`{"specs": [{"output": "1", "crdz": []}]}`, "unknown field"},
		"libName removed":          {`{"libName": "x", "specs": [{"output": "1", "crds": ["a"]}]}`, `unknown field "libName"`},
		"outputDir removed":        {`{"outputDir": ".", "specs": [{"output": "1", "crds": ["a"]}]}`, `unknown field "outputDir"`},
		"target patchDir removed":  {`{"specs": [{"output": "1", "crds": ["a"], "patchDir": "c"}]}`, `unknown field "patchDir"`},
		"generator prefix removed": {`{"specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "prefix": "x"}}`, `unknown field "prefix"`},
		"no specs":                 {`{}`, "either specs or specGenerator"},
		"bad type":                 {`{"type": "nope", "specs": [{"output": "1"}]}`, "type \"nope\" is invalid"},
		"crds and openapi":         {`{"specs": [{"output": "1", "crds": ["a"], "openapi": "b"}]}`, "mutually exclusive"},
		"no source":                {`{"specs": [{"output": "1"}]}`, "one of crds, openapi is required"},
		"wrong source for type":    {`{"type": "jsonschema", "specs": [{"output": "1", "crds": ["a"]}]}`, "not supported for type"},
		"bad prefix":               {`{"specs": [{"output": "1", "crds": ["a"], "prefix": "("}]}`, "not a valid regular expression"},
		"bad library prefix":       {`{"prefix": "(", "specs": [{"output": "1", "crds": ["a"]}]}`, "prefix is not a valid regular expression"},
		"prefix for openapi":       {`{"type": "openapi", "prefix": "^P", "specs": [{"output": "1", "openapi": "a"}]}`, "prefix is only supported for kubernetes"},
		"include for kubernetes":   {`{"specs": [{"output": "1", "crds": ["a"], "include": "x"}]}`, "include is only supported for openapi"},
		"bad include":              {`{"type": "openapi", "include": "(", "specs": [{"output": "1", "openapi": "a"}]}`, "include is not a valid regular expression"},
		"empty output with two":    {`{"specs": [{"crds": ["a"]}, {"output": "2", "crds": ["b"]}]}`, "output may be empty only when there is a single target"},
		"duplicate output":         {`{"specs": [{"output": "1", "crds": ["a"]}, {"output": "1", "crds": ["b"]}]}`, "already used"},
		"escaping output":          {`{"specs": [{"output": "../x", "crds": ["a"]}]}`, "relative path inside the config file's directory"},
		"absolute output":          {`{"specs": [{"output": "/x", "crds": ["a"]}]}`, "relative path inside the config file's directory"},
		"bad schema mode":          {`{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "c", "schemaMode": "x"}}]}`, "schemaMode"},
		"bad repo scheme":          {`{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "c", "repo": "ftp://x"}}]}`, "http(s)://"},
		"oci repo":                 {`{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "c", "repo": "oci://ghcr.io/o"}}]}`, "set chart to oci://"},
		"oci generator repo":       {`{"type": "helm", "specGenerator": {"type": "helm", "repo": "oci://ghcr.io/o", "chart": "app"}}`, "set chart to oci://"},
		"half auth":                {`{"type": "helm", "specs": [{"output": "1", "helm": {"chart": "c", "auth": {"usernameEnv": "U"}}}]}`, "set together"},
		"specs and generator":      {`{"prefix": "x", "specs": [{"output": "1", "crds": ["a"]}], "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c"}}`, "mutually exclusive"},
		"limit and versions":       {`{"prefix": "x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "versionLimit": 2, "versions": ["1"]}}`, "mutually exclusive"},
		"bad github repo":          {`{"prefix": "x", "specGenerator": {"type": "github", "repo": "https://gitlab.com/o/r", "crdPath": "c"}}`, "not a GitHub repository"},
		"github without prefix":    {`{"specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c"}}`, "prefix is required with a github spec generator"},
		"generator type mismatch":  {`{"specGenerator": {"type": "helm", "repo": "https://c", "chart": "a"}}`, "library type to be helm"},
		"helm generator no repo":   {`{"type": "helm", "specGenerator": {"type": "helm", "chart": "a"}}`, "repo is required"},
	}
	for name, tt := range tests {
		t.Run(name, func(t *testing.T) {
			_, err := Parse([]byte(tt.cfg))
			require.Error(t, err)
			assert.Contains(t, err.Error(), tt.err)
		})
	}
}

func TestLoad_NameAndDir(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, "cert-manager.libsonnet-gen.json")
	require.NoError(t, os.WriteFile(p, []byte(`{"specs": [{"output": "1", "crds": ["a"]}]}`), 0o644))
	c, err := Load(p)
	require.NoError(t, err)
	assert.Equal(t, "cert-manager", c.LibName)
	assert.Equal(t, dir, c.Dir)
	assert.Equal(t, filepath.Join(dir, "1"), c.OutputDir(&c.Specs[0]))

	_, err = Load(filepath.Join(dir, "missing.libsonnet-gen.json"))
	require.Error(t, err)
}

func TestLoad_SingleTargetWritesIntoConfigDir(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, "x.libsonnet-gen.json")
	require.NoError(t, os.WriteFile(p, []byte(`{"specs": [{"crds": ["a"]}]}`), 0o644))
	c, err := Load(p)
	require.NoError(t, err)
	assert.Equal(t, dir, c.OutputDir(&c.Specs[0]))
}

func TestNameFromFile(t *testing.T) {
	for in, want := range map[string]string{
		"k8s.libsonnet-gen.json":              "k8s",
		"dir/cert-manager.libsonnet-gen.json": "cert-manager",
		"a.b_c.libsonnet-gen.json":            "a.b_c",
	} {
		got, err := NameFromFile(in)
		require.NoError(t, err, in)
		assert.Equal(t, want, got)
	}
	for in, msg := range map[string]string{
		"config.json":               "must be named <name>.libsonnet-gen.json",
		"libsonnet-gen.json":        "must be named <name>.libsonnet-gen.json",
		".libsonnet-gen.json":       "must be named <name>.libsonnet-gen.json",
		"-x.libsonnet-gen.json":     "must start with a letter or digit",
		"my lib.libsonnet-gen.json": "must start with a letter or digit",
	} {
		_, err := NameFromFile(in)
		require.Error(t, err, in)
		assert.Contains(t, err.Error(), msg, in)
	}
}

func TestTargetFilters(t *testing.T) {
	c := &Config{Prefix: "^lib", Include: "^Lib"}
	assert.Equal(t, "^lib", c.TargetPrefix(&Target{}))
	assert.Equal(t, "^own", c.TargetPrefix(&Target{Prefix: "^own"}))
	assert.Equal(t, "^Lib", c.TargetInclude(&Target{}))
	assert.Equal(t, "^Own", c.TargetInclude(&Target{Include: "^Own"}))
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

// TestRepositoryConfigs ensures every library file in the repository is
// valid under the strict parser and named after its directory.
func TestRepositoryConfigs(t *testing.T) {
	files, err := filepath.Glob(filepath.Join("..", "..", "libs", "*", "*"+FileSuffix))
	require.NoError(t, err)
	require.NotEmpty(t, files)
	for _, f := range files {
		c, err := Load(f)
		if assert.NoError(t, err, f) {
			assert.Equal(t, filepath.Base(filepath.Dir(f)), c.LibName, f)
		}
	}
}
