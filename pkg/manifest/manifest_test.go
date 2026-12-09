package manifest

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	jsv "github.com/santhosh-tekuri/jsonschema/v6"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// project creates a project root with local inputs referenced by the cases.
func project(t *testing.T) string {
	t.Helper()
	root := t.TempDir()
	for _, d := range []string{"patches", "ext", "charts/app"} {
		require.NoError(t, os.MkdirAll(filepath.Join(root, d), 0o755))
	}
	for _, f := range []string{"crd.yaml", "schema.json", "petstore.yaml", "ca.pem", "charts/app/Chart.yaml"} {
		require.NoError(t, os.WriteFile(filepath.Join(root, f), []byte("x"), 0o644))
	}
	return root
}

func manifestOf(entries string) string { return `{"libraries": {` + entries + `}}` }

// cases shared by the Go tests and the schema agreement test. Cross-library
// and local-reference rules are not in the schema and are tested separately.
var validCases = map[string]string{
	"empty":                      `{"libraries": {}}`,
	"schema key":                 `{"$schema": "` + SchemaURL + `", "libraries": {}}`,
	"specs":                      manifestOf(`"k8s": {"output": "lib/k8s", "prefix": "^io\\.k8s\\..*", "specs": [{"output": "1.35", "openapi": "https://x/swagger.json"}]}`),
	"single spec without output": manifestOf(`"x": {"output": "lib/x", "specs": [{"crds": ["crd.yaml"]}]}`),
	"target prefix override":     manifestOf(`"x": {"output": "lib/x", "prefix": "^a", "specs": [{"output": "1", "crds": ["crd.yaml"]}, {"output": "2", "crds": ["crd.yaml"], "prefix": "^b"}]}`),
	"github generator":           manifestOf(`"cm": {"output": "lib/cm", "prefix": "^io\\.cert-manager\\..*", "specGenerator": {"type": "github", "repo": "https://github.com/cert-manager/cert-manager", "crdPath": "deploy/crds"}}`),
	"helm generator oci":         manifestOf(`"p": {"output": "lib/p", "type": "helm", "specGenerator": {"type": "helm", "chart": "oci://ghcr.io/o/p"}}`),
	"helm shorthand oci":         manifestOf(`"redis": {"output": "lib/redis", "type": "helm", "helm": {"chart": "oci://registry-1.docker.io/bitnamicharts/redis", "version": "20.1.0"}}`),
	"helm named repo":            manifestOf(`"x": {"output": "lib/x", "type": "helm", "helm": {"chart": "c", "repo": "bitnami"}}`),
	"helm local chart":           manifestOf(`"x": {"output": "lib/x", "type": "helm", "helm": {"chart": "charts/app", "auth": {"caFile": "ca.pem"}}}`),
	"openapi include":            manifestOf(`"pet": {"output": "lib/pet", "type": "openapi", "include": "^Pet", "openapi": "petstore.yaml"}`),
	"openapi target include":     manifestOf(`"pet": {"output": "lib/pet", "type": "openapi", "specs": [{"output": "1", "openapi": ["petstore.yaml", "https://x/b.json"], "include": "^P"}]}`),
	"jsonschema shorthand":       manifestOf(`"s": {"output": "lib/s", "type": "jsonschema", "schema": "schema.json", "description": "d"}`),
	"patches":                    manifestOf(`"x": {"output": "lib/x", "patchDir": "patches", "extensionDir": "ext", "crds": ["crd.yaml"]}`),
	"nested output":              manifestOf(`"x": {"output": "deploy/jsonnet/lib/k8s", "crds": ["crd.yaml"]}`),
}

var invalidCases = map[string]struct{ manifest, path, msg string }{
	"syntax":                  {"{\n  \"libraries\": {},\n}", "", "line 3, column 1"},
	"no libraries":            {`{}`, "libraries", "libraries is required"},
	"unknown top-level":       {`{"libraries": {}, "x": 1}`, "", `unknown field "x"`},
	"bad name":                {manifestOf(`"-x": {"output": "l", "crds": ["crd.yaml"]}`), "libraries.-x", "must start with a letter or digit"},
	"no output":               {manifestOf(`"x": {"crds": ["crd.yaml"]}`), "libraries.x.output", "output is required"},
	"libName":                 {manifestOf(`"x": {"output": "l", "libName": "x", "crds": ["crd.yaml"]}`), "libraries.x", `unknown field "libName"`},
	"path key":                {manifestOf(`"x": {"path": "l", "crds": ["crd.yaml"]}`), "libraries.x", `unknown field "path"`},
	"output escapes":          {manifestOf(`"x": {"output": "../l", "crds": ["crd.yaml"]}`), "libraries.x.output", "inside the project root"},
	"absolute output":         {manifestOf(`"x": {"output": "/l", "crds": ["crd.yaml"]}`), "libraries.x.output", "inside the project root"},
	"output root":             {manifestOf(`"x": {"output": ".", "crds": ["crd.yaml"]}`), "libraries.x.output", "must not be the project root"},
	"oci repo":                {manifestOf(`"x": {"output": "l", "type": "helm", "helm": {"chart": "c", "repo": "oci://r/o"}}`), "libraries.x.helm.repo", "set chart to oci://"},
	"oci generator repo":      {manifestOf(`"x": {"output": "l", "type": "helm", "specGenerator": {"type": "helm", "chart": "c", "repo": "oci://r/o"}}`), "libraries.x.specGenerator.repo", "set chart to oci://"},
	"prefix on openapi":       {manifestOf(`"x": {"output": "l", "type": "openapi", "prefix": "x", "openapi": "petstore.yaml"}`), "libraries.x.prefix", "prefix is only supported for kubernetes"},
	"include on kubernetes":   {manifestOf(`"x": {"output": "l", "include": "x", "crds": ["crd.yaml"]}`), "libraries.x.include", "include is only supported for openapi"},
	"bad regex":               {manifestOf(`"x": {"output": "l", "prefix": "((", "crds": ["crd.yaml"]}`), "libraries.x.prefix", "not a valid regular expression"},
	"spec patchDir":           {manifestOf(`"x": {"output": "l", "specs": [{"output": "1", "crds": ["crd.yaml"], "patchDir": "c"}]}`), "libraries.x", `unknown field "patchDir"`},
	"generator prefix":        {manifestOf(`"x": {"output": "l", "prefix": "x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "prefix": "x"}}`), "libraries.x", `unknown field "prefix"`},
	"github without prefix":   {manifestOf(`"x": {"output": "l", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c"}}`), "libraries.x.prefix", "prefix is required with a github spec generator"},
	"two specs no output":     {manifestOf(`"x": {"output": "l", "specs": [{"crds": ["crd.yaml"]}, {"output": "2", "crds": ["crd.yaml"]}]}`), "libraries.x.specs[0].output", "output may be empty only when there is a single target"},
	"shorthand with specs":    {manifestOf(`"x": {"output": "l", "type": "helm", "helm": {"chart": "c"}, "specs": [{"output": "1", "helm": {"chart": "c"}}]}`), "libraries.x", "helm cannot be combined with specs or specGenerator"},
	"password":                {manifestOf(`"x": {"output": "l", "type": "helm", "helm": {"chart": "oci://r/c", "auth": {"password": "hunter2"}}}`), "libraries.x", `unknown field "password"`},
	"wrong source for type":   {manifestOf(`"x": {"output": "l", "type": "jsonschema", "crds": ["crd.yaml"]}`), "libraries.x.crds", `"crds" is not supported for type "jsonschema"`},
	"crds and openapi":        {manifestOf(`"x": {"output": "l", "specs": [{"output": "1", "crds": ["crd.yaml"], "openapi": "petstore.yaml"}]}`), "libraries.x.specs[0]", "mutually exclusive"},
	"no source":               {manifestOf(`"x": {"output": "l"}`), "libraries.x", "either specs or specGenerator must be set"},
	"half auth":               {manifestOf(`"x": {"output": "l", "type": "helm", "helm": {"chart": "oci://r/c", "auth": {"usernameEnv": "U"}}}`), "libraries.x.helm.auth", "must be set together"},
	"bad schema mode":         {manifestOf(`"x": {"output": "l", "type": "helm", "helm": {"chart": "oci://r/c", "schemaMode": "guess"}}`), "libraries.x.helm.schemaMode", "schemaMode"},
	"limit and versions":      {manifestOf(`"x": {"output": "l", "prefix": "x", "specGenerator": {"type": "github", "repo": "https://github.com/o/r", "crdPath": "c", "versionLimit": 2, "versions": ["1"]}}`), "libraries.x.specGenerator.versionLimit", "mutually exclusive"},
	"generator type mismatch": {manifestOf(`"x": {"output": "l", "specGenerator": {"type": "helm", "repo": "https://c", "chart": "a"}}`), "libraries.x.specGenerator.type", "library type to be helm"},
}

func TestParse_Valid(t *testing.T) {
	root := project(t)
	for name, m := range validCases {
		t.Run(name, func(t *testing.T) {
			_, problems := Parse([]byte(m), root)
			assert.Empty(t, problems)
		})
	}
}

func TestParse_Invalid(t *testing.T) {
	root := project(t)
	for name, tt := range invalidCases {
		t.Run(name, func(t *testing.T) {
			_, problems := Parse([]byte(tt.manifest), root)
			require.NotEmpty(t, problems)
			var found bool
			for _, p := range problems {
				if p.Path == tt.path && strings.Contains(p.Msg, tt.msg) {
					found = true
				}
			}
			assert.True(t, found, "want %s: %s, got %v", tt.path, tt.msg, problems)
		})
	}
}

func TestParse_ReportsEveryProblem(t *testing.T) {
	m, problems := Parse([]byte(manifestOf(`"a": {"output": "../x", "crds": ["crd.yaml"]}, "b": {"output": "lib/b", "crdz": []}`)), project(t))
	require.Len(t, problems, 2)
	assert.Equal(t, "libraries.a.output", problems[0].Path)
	assert.Equal(t, "a", problems[0].Library)
	assert.Equal(t, "libraries.b", problems[1].Path)
	assert.Contains(t, problems[1].Msg, `unknown field "crdz"`)
	assert.Empty(t, m.Libraries)
}

func TestParse_Overlap(t *testing.T) {
	root := project(t)
	for _, outputs := range [][2]string{{"lib/k8s", "lib/k8s/extra"}, {"lib/k8s", "lib/k8s/"}, {"lib/k8s", "./lib//k8s"}} {
		_, problems := Parse([]byte(manifestOf(`"a": {"output": "`+outputs[0]+`", "crds": ["crd.yaml"]}, "b": {"output": "`+outputs[1]+`", "crds": ["crd.yaml"]}`)), root)
		require.Len(t, problems, 1, outputs)
		assert.Contains(t, problems[0].Msg, "overlaps")
		assert.Contains(t, problems[0].Msg, "library a")
	}
	_, problems := Parse([]byte(manifestOf(`"a": {"output": "lib/k8s", "crds": ["crd.yaml"]}, "b": {"output": "lib/k8s2", "crds": ["crd.yaml"]}`)), root)
	assert.Empty(t, problems, "a common name prefix is not nesting")
}

func TestParse_LocalReferences(t *testing.T) {
	root := project(t)
	_, problems := Parse([]byte(manifestOf(`
		"a": {"output": "lib/a", "patchDir": "missing", "specs": [{"output": "1", "crds": ["crd.yaml", "nope.yaml"]}]},
		"b": {"output": "lib/b", "extensionDir": "crd.yaml", "type": "helm", "helm": {"chart": "nochart", "auth": {"certFile": "c.pem", "keyFile": "k.pem"}}},
		"c": {"output": "lib/c", "type": "jsonschema", "schema": "patches"},
		"remote": {"output": "lib/r", "type": "helm", "helm": {"chart": "oci://ghcr.io/o/c"}}`)), root)
	got := map[string]string{}
	for _, p := range problems {
		got[p.Path] = p.Msg
	}
	assert.Equal(t, filepath.Join(root, "missing")+" does not exist", got["libraries.a.patchDir"])
	assert.Contains(t, got["libraries.a.specs[0].crds[1]"], "nope.yaml does not exist")
	assert.Contains(t, got["libraries.b.extensionDir"], "is not a directory")
	assert.Contains(t, got["libraries.b.helm.chart"], "nochart does not exist")
	assert.Contains(t, got["libraries.b.helm.auth.certFile"], "c.pem does not exist")
	assert.Contains(t, got["libraries.c.schema"], "is a directory, not a file")
	assert.Len(t, problems, 7, "remote sources are never reported")
}

func TestParse_LibraryConfig(t *testing.T) {
	root := project(t)
	m, problems := Parse([]byte(manifestOf(`"redis": {"output": "lib/redis", "type": "helm", "helm": {"chart": "oci://r/redis", "version": "1"}}`)), root)
	require.Empty(t, problems)
	require.Len(t, m.Libraries, 1)
	l := m.Libraries[0]
	assert.Equal(t, "redis", l.Name)
	assert.Equal(t, "lib/redis", l.Output)
	assert.Equal(t, "redis", l.Config.LibName)
	assert.Equal(t, root, l.Config.Dir, "inputs resolve against the project root")
	require.Len(t, l.Config.Specs, 1)
	assert.Equal(t, filepath.Join(root, "lib", "redis"), l.Config.OutputDir(&l.Config.Specs[0]), "the shorthand writes straight into output")
	assert.Equal(t, config.SchemaModeAuto, l.Config.Specs[0].Helm.SchemaMode, "defaults are applied")
}

// TestParse_SameAsLibraryFile checks that an entry and the same library file
// give the same config, apart from where it lives.
func TestParse_SameAsLibraryFile(t *testing.T) {
	root := project(t)
	body := `{"description": "d", "prefix": "^a", "patchDir": "patches", "specs": [{"output": "1", "crds": ["crd.yaml"]}]}`
	file := filepath.Join(root, "x.libsonnet-gen.json")
	require.NoError(t, os.WriteFile(file, []byte(body), 0o644))
	want, err := config.Load(file)
	require.NoError(t, err)

	var entry map[string]any
	require.NoError(t, json.Unmarshal([]byte(body), &entry))
	entry["output"] = "lib/x"
	data, err := json.Marshal(map[string]any{"libraries": map[string]any{"x": entry}})
	require.NoError(t, err)
	m, problems := Parse(data, root)
	require.Empty(t, problems)
	got := m.Libraries[0].Config
	assert.Equal(t, filepath.Join(root, "lib", "x"), got.OutDir)
	got.OutDir = ""
	assert.Equal(t, want, got)
}

func TestFind(t *testing.T) {
	root := t.TempDir()
	sub := filepath.Join(root, "environments", "prod")
	require.NoError(t, os.MkdirAll(sub, 0o755))
	_, err := Find(sub)
	require.ErrorIs(t, err, ErrNotFound)
	assert.Contains(t, err.Error(), "libsonnet-gen init")

	require.NoError(t, os.WriteFile(filepath.Join(sub, "k8s.libsonnet-gen.json"), []byte("{}"), 0o644))
	_, err = Find(sub)
	require.ErrorIs(t, err, ErrNotFound, "a library file is not a manifest")

	p, err := Create(root)
	require.NoError(t, err)
	got, err := Find(sub)
	require.NoError(t, err)
	assert.Equal(t, p, got)
}

func TestCreate(t *testing.T) {
	a, b := t.TempDir(), t.TempDir()
	pa, err := Create(a)
	require.NoError(t, err)
	pb, err := Create(b)
	require.NoError(t, err)
	da, _ := os.ReadFile(pa)
	db, _ := os.ReadFile(pb)
	assert.Equal(t, da, db, "output is stable")
	assert.True(t, strings.HasSuffix(string(da), "}\n"))
	m, problems, err := Load(pa)
	require.NoError(t, err)
	assert.Empty(t, problems)
	assert.Empty(t, m.Libraries)

	require.NoError(t, os.WriteFile(pa, []byte("keep"), 0o644))
	_, err = Create(a)
	require.ErrorContains(t, err, "already exists")
	got, _ := os.ReadFile(pa)
	assert.Equal(t, "keep", string(got), "never overwritten")
}

// repositoryManifest converts every libs/<name>/<name>.libsonnet-gen.json to
// the manifest entry <name> with output libs/<name>, rebasing patchDir.
func repositoryManifest(t *testing.T) ([]byte, string) {
	t.Helper()
	root, err := filepath.Abs(filepath.Join("..", ".."))
	require.NoError(t, err)
	files, err := filepath.Glob(filepath.Join(root, "libs", "*", "*"+config.FileSuffix))
	require.NoError(t, err)
	require.Len(t, files, 98)
	libs := map[string]any{}
	for _, f := range files {
		name := filepath.Base(filepath.Dir(f))
		data, err := os.ReadFile(f)
		require.NoError(t, err)
		var e map[string]any
		require.NoError(t, json.Unmarshal(data, &e))
		e["output"] = "libs/" + name
		rebase := func(p string) string {
			if fetch.IsURL(p) || filepath.IsAbs(p) {
				return p
			}
			return "libs/" + name + "/" + p
		}
		if p, ok := e["patchDir"].(string); ok {
			e["patchDir"] = rebase(p)
		}
		specs, _ := e["specs"].([]any)
		for _, s := range specs {
			spec := s.(map[string]any)
			if crds, ok := spec["crds"].([]any); ok {
				for i, c := range crds {
					crds[i] = rebase(c.(string))
				}
			}
		}
		libs[name] = e
	}
	data, err := json.Marshal(map[string]any{"libraries": libs})
	require.NoError(t, err)
	return data, root
}

func TestParse_RepositoryLibraries(t *testing.T) {
	data, root := repositoryManifest(t)
	m, problems := Parse(data, root)
	require.Empty(t, problems)
	require.Len(t, m.Libraries, 98)
	for _, l := range m.Libraries {
		file := filepath.Join(root, "libs", l.Name, l.Name+config.FileSuffix)
		want, err := config.Load(file)
		require.NoError(t, err)
		got := *l.Config
		assert.Equal(t, filepath.Join(root, "libs", l.Name), got.OutDir)
		require.Len(t, got.Specs, len(want.Specs))
		for i := range got.Specs {
			assert.Equal(t, want.OutputDir(&want.Specs[i]), got.OutputDir(&got.Specs[i]), l.Name)
			for j := range got.Specs[i].Crds {
				assert.Equal(t, fetch.ResolvePath(want.Dir, want.Specs[i].Crds[j]), fetch.ResolvePath(got.Dir, got.Specs[i].Crds[j]), l.Name)
			}
		}
		assert.Equal(t, fetch.ResolvePath(want.Dir, want.PatchDir), fetch.ResolvePath(got.Dir, got.PatchDir), l.Name)
	}
}

// TestSchemaAgrees checks that the published JSON Schema accepts a manifest
// exactly when Parse does (cross-library and local-reference rules aside).
func TestSchemaAgrees(t *testing.T) {
	c := jsv.NewCompiler()
	c.AssertFormat()
	sch, err := c.Compile(filepath.Join("..", "..", "schema", "libsonnet-gen.schema.json"))
	require.NoError(t, err)
	root := project(t)

	check := func(name string, data []byte, wantValid bool) {
		t.Helper()
		_, problems := Parse(data, root)
		assert.Equal(t, wantValid, len(problems) == 0, "libsonnet-gen on %s: %v", name, problems)
		v, err := jsv.UnmarshalJSON(strings.NewReader(string(data)))
		if err != nil {
			assert.False(t, wantValid, "schema on %s: not JSON", name)
			return
		}
		assert.Equal(t, wantValid, sch.Validate(v) == nil, "schema on %s", name)
	}
	for name, m := range validCases {
		check(name, []byte(m), true)
	}
	for name, tt := range invalidCases {
		check(name, []byte(tt.manifest), false)
	}

	data, err := os.ReadFile(filepath.Join("..", "..", "schema", "libsonnet-gen.schema.json"))
	require.NoError(t, err)
	var s struct{ Examples []json.RawMessage }
	require.NoError(t, json.Unmarshal(data, &s))
	for i, ex := range s.Examples {
		_, problems := Parse(ex, root)
		for _, p := range problems {
			assert.Contains(t, p.Msg, "does not exist", "example %d: only its local files are missing here", i)
		}
		v, err := jsv.UnmarshalJSON(strings.NewReader(string(ex)))
		require.NoError(t, err)
		assert.NoError(t, sch.Validate(v), "schema on example %d", i)
	}

	readme, err := os.ReadFile(filepath.Join("..", "..", "README.md"))
	require.NoError(t, err)
	_, section, ok := strings.Cut(string(readme), "\n## Manifest\n")
	require.True(t, ok, "README has a Manifest section")
	_, block, ok := strings.Cut(section, "```json\n")
	require.True(t, ok)
	block, _, _ = strings.Cut(block, "```")
	check("README example", []byte(block), true)

	libs, _ := repositoryManifest(t)
	v, err := jsv.UnmarshalJSON(strings.NewReader(string(libs)))
	require.NoError(t, err)
	assert.NoError(t, sch.Validate(v), "the schema accepts every library in libs/")
}
