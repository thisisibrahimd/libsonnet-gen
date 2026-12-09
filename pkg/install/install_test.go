package install

import (
	"context"
	"io/fs"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"sync/atomic"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/lock"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/helmtest"
)

// upstream serves a Helm repository (chart "app"), a JSON Schema and a CRD,
// and counts requests.
type upstream struct {
	*httptest.Server
	mu       sync.Mutex
	files    map[string][]byte
	versions []string
	requests atomic.Int64
}

func newUpstream(t *testing.T) *upstream {
	t.Helper()
	helmtest.Isolate(t)
	crd, err := os.ReadFile(filepath.Join("..", "..", "cmd", "libsonnet-gen", "testdata", "widgets.crd.yaml"))
	require.NoError(t, err)
	u := &upstream{files: map[string][]byte{
		"/schema.json": []byte(`{"type": "object", "properties": {"name": {"type": "string"}}}`),
		"/crd.yaml":    crd,
	}}
	u.publish(t, "1.0.0")
	u.Server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		u.requests.Add(1)
		u.mu.Lock()
		defer u.mu.Unlock()
		if r.URL.Path == "/index.yaml" {
			var b strings.Builder
			b.WriteString("entries:\n  app:\n")
			for i := len(u.versions) - 1; i >= 0; i-- {
				v := u.versions[i]
				b.WriteString("    - version: " + v + "\n      urls: [app-" + v + ".tgz]\n")
			}
			_, _ = w.Write([]byte(b.String()))
			return
		}
		data, ok := u.files[r.URL.Path]
		if !ok {
			http.NotFound(w, r)
			return
		}
		_, _ = w.Write(data)
	}))
	t.Cleanup(u.Close)
	return u
}

func (u *upstream) publish(t *testing.T, version string) {
	u.mu.Lock()
	defer u.mu.Unlock()
	u.versions = append(u.versions, version)
	u.files["/app-"+version+".tgz"] = helmtest.Chart(t, "app", version)
}

func (u *upstream) set(path string, data []byte) {
	u.mu.Lock()
	defer u.mu.Unlock()
	if data == nil {
		delete(u.files, path)
		return
	}
	u.files[path] = data
}

// project writes a manifest with entries (JSON members of "libraries") and
// a local schema, and returns its root.
func project(t *testing.T, entries string) string {
	t.Helper()
	root := t.TempDir()
	require.NoError(t, os.MkdirAll(filepath.Join(root, "schemas"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(root, "schemas", "local.json"), []byte(`{"type": "object", "properties": {"port": {"type": "integer"}}}`), 0o644))
	setManifest(t, root, entries)
	return root
}

func setManifest(t *testing.T, root, entries string) {
	t.Helper()
	require.NoError(t, os.WriteFile(filepath.Join(root, manifest.FileName), []byte(`{"libraries": {`+entries+`}}`), 0o644))
}

func entries(u *upstream) string {
	return `
		"app": {"output": "lib/app", "type": "helm", "helm": {"chart": "app", "repo": "` + u.URL + `", "schemaMode": "infer"}},
		"remote": {"output": "lib/remote", "type": "jsonschema", "schema": "` + u.URL + `/schema.json"},
		"local": {"output": "lib/local", "type": "jsonschema", "schema": "schemas/local.json"},
		"widgets": {"output": "lib/widgets", "prefix": "^com\\.example\\..*", "specs": [{"output": "1.0", "crds": ["` + u.URL + `/crd.yaml"]}, {"output": "2.0", "crds": ["` + u.URL + `/crd.yaml"]}]}`
}

func install(t *testing.T, root string, opts Options) map[string]Result {
	t.Helper()
	m, problems, err := manifest.Load(filepath.Join(root, manifest.FileName))
	require.NoError(t, err)
	require.Empty(t, problems)
	if opts.Generator == "" {
		opts.Generator = "v1"
	}
	results, err := Run(context.Background(), m, opts)
	require.NoError(t, err)
	out := map[string]Result{}
	for _, r := range results {
		out[r.Name] = r
	}
	return out
}

func outcomes(rs map[string]Result) map[string]Outcome {
	out := map[string]Outcome{}
	for n, r := range rs {
		out[n] = r.Outcome
		if r.Err != nil {
			out[n] += Outcome(": " + r.Err.Error())
		}
	}
	return out
}

func readLock(t *testing.T, root string) *lock.Lock {
	t.Helper()
	lk, err := lock.Read(root)
	require.NoError(t, err)
	return lk
}

func TestInstall_FreshThenUpToDate(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))

	rs := install(t, root, Options{})
	assert.Equal(t, map[string]Outcome{"app": Generated, "remote": Generated, "local": Generated, "widgets": Generated}, outcomes(rs))
	for _, f := range []string{"lib/app/main.libsonnet", "lib/remote/gen.libsonnet", "lib/local/main.libsonnet", "lib/widgets/1.0/_gen", "lib/widgets/2.0/main.libsonnet"} {
		_, err := os.Stat(filepath.Join(root, f))
		assert.NoError(t, err, f)
	}

	lk := readLock(t, root)
	assert.Equal(t, "v1", lk.Generator)
	app := lk.Libraries["app"].Versions[""]
	assert.Equal(t, "1.0.0", app.Source, "the chart version resolved for an empty version is locked")
	assert.Contains(t, app.Fetched, u.URL+"/app-1.0.0.tgz")
	assert.Contains(t, lk.Libraries["local"].Versions[""].Fetched, "schemas/local.json", "local sources are keyed relative to the root")
	assert.Len(t, lk.Libraries["widgets"].Versions, 2)
	data, err := os.ReadFile(filepath.Join(root, lock.FileName))
	require.NoError(t, err)
	assert.NotContains(t, string(data), root, "no absolute paths")

	before := u.requests.Load()
	st, _ := os.Stat(filepath.Join(root, lock.FileName))
	rs = install(t, root, Options{})
	assert.Equal(t, map[string]Outcome{"app": UpToDate, "remote": UpToDate, "local": UpToDate, "widgets": UpToDate}, outcomes(rs))
	assert.Equal(t, before, u.requests.Load(), "a no-op install makes no network requests")
	st2, _ := os.Stat(filepath.Join(root, lock.FileName))
	assert.Equal(t, st.ModTime(), st2.ModTime(), "and writes nothing")
}

func TestInstall_WhatIsRegenerated(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	install(t, root, Options{})

	// entry changed: only that library
	setManifest(t, root, strings.Replace(entries(u), `"schemaMode": "infer"`, `"schemaMode": "infer", "version": "1.0.0"`, 1))
	rs := install(t, root, Options{})
	assert.Equal(t, map[string]Outcome{"app": Generated, "remote": UpToDate, "local": UpToDate, "widgets": UpToDate}, outcomes(rs))

	// local input changed
	require.NoError(t, os.WriteFile(filepath.Join(root, "schemas", "local.json"), []byte(`{"type": "object", "properties": {"host": {"type": "string"}}}`), 0o644))
	rs = install(t, root, Options{})
	assert.Equal(t, Generated, rs["local"].Outcome)
	assert.Equal(t, UpToDate, rs["remote"].Outcome)

	// generated file edited by hand
	gen := filepath.Join(root, "lib", "widgets", "2.0", "gen.libsonnet")
	require.NoError(t, os.WriteFile(gen, []byte("{}"), 0o644))
	rs = install(t, root, Options{})
	assert.Equal(t, Generated, rs["widgets"].Outcome)
	assert.Contains(t, rs["widgets"].Reason, "lib/widgets/2.0 changed on disk")
	data, _ := os.ReadFile(gen)
	assert.NotEqual(t, "{}", string(data))

	// user files never count
	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "remote", "README.md"), []byte("notes"), 0o644))
	assert.Equal(t, UpToDate, install(t, root, Options{})["remote"].Outcome)

	// generator upgraded: everything
	rs = install(t, root, Options{Generator: "v2"})
	for n, r := range rs {
		assert.Equal(t, Generated, r.Outcome, n)
	}
}

func TestInstall_PinnedVersions(t *testing.T) {
	u := newUpstream(t)
	root := project(t, `"app": {"output": "lib/app", "type": "helm", "helm": {"chart": "app", "repo": "`+u.URL+`", "schemaMode": "infer"}}`)
	install(t, root, Options{})
	u.publish(t, "1.1.0")

	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "app", "gen.libsonnet"), []byte("{}"), 0o644))
	rs := install(t, root, Options{})
	assert.Equal(t, Generated, rs["app"].Outcome)
	assert.Equal(t, "1.0.0", readLock(t, root).Libraries["app"].Versions[""].Source, "the pinned version is kept")

	install(t, root, Options{Refresh: true})
	assert.Equal(t, "1.1.0", readLock(t, root).Libraries["app"].Versions[""].Source, "--refresh resolves again")
}

func TestInstall_Prune(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	install(t, root, Options{})
	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "local", "README.md"), []byte("keep"), 0o644))

	// remove "remote" and "local", and version 1.0 of "widgets"
	setManifest(t, root, `
		"app": {"output": "lib/app", "type": "helm", "helm": {"chart": "app", "repo": "`+u.URL+`", "schemaMode": "infer"}},
		"widgets": {"output": "lib/widgets", "prefix": "^com\\.example\\..*", "specs": [{"output": "2.0", "crds": ["`+u.URL+`/crd.yaml"]}]}`)
	rs := install(t, root, Options{})
	assert.Equal(t, map[string]Outcome{"app": UpToDate, "remote": Pruned, "local": Pruned, "widgets": Generated}, outcomes(rs))
	assert.NoDirExists(t, filepath.Join(root, "lib", "remote"))
	assert.FileExists(t, filepath.Join(root, "lib", "local", "README.md"), "user files are kept")
	assert.NoFileExists(t, filepath.Join(root, "lib", "local", "main.libsonnet"))
	assert.NoDirExists(t, filepath.Join(root, "lib", "widgets", "1.0"))
	assert.FileExists(t, filepath.Join(root, "lib", "widgets", "2.0", "main.libsonnet"))
	lk := readLock(t, root)
	assert.NotContains(t, lk.Libraries, "remote")
	assert.NotContains(t, lk.Libraries["widgets"].Versions, "1.0")
}

func TestInstall_SelectAndAdopt(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	require.NoError(t, os.MkdirAll(filepath.Join(root, "lib", "remote"), 0o755))
	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "remote", "main.libsonnet"), []byte("{}"), 0o644))

	m, _, err := manifest.Load(filepath.Join(root, manifest.FileName))
	require.NoError(t, err)
	_, err = Run(context.Background(), m, Options{Names: []string{"nope"}})
	require.ErrorContains(t, err, "unknown library nope; the manifest has: app, local, remote, widgets")

	rs := install(t, root, Options{Names: []string{"local", "remote"}})
	assert.Len(t, rs, 2)
	assert.Equal(t, Generated, rs["local"].Outcome)
	assert.Equal(t, Failed, rs["remote"].Outcome)
	assert.ErrorContains(t, rs["remote"].Err, "--force")
	assert.Equal(t, []string{"local"}, keys(readLock(t, root).Libraries))

	rs = install(t, root, Options{Names: []string{"remote"}, Force: true})
	assert.Equal(t, Generated, rs["remote"].Outcome)
}

func keys[V any](m map[string]V) []string {
	var ks []string
	for k := range m {
		ks = append(ks, k)
	}
	return ks
}

func TestInstall_Check(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	install(t, root, Options{})
	for _, r := range install(t, root, Options{Check: true}) {
		assert.Equal(t, UpToDate, r.Outcome, r.Name)
	}

	setManifest(t, root, strings.Replace(entries(u), `"schemaMode": "infer"`, `"schemaMode": "merge"`, 1))
	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "local", "gen.libsonnet"), []byte("{}"), 0o644))
	before := u.requests.Load()
	lockBefore, _ := os.ReadFile(filepath.Join(root, lock.FileName))
	rs := install(t, root, Options{Check: true})
	assert.Equal(t, OutOfSync, rs["app"].Outcome)
	assert.Equal(t, OutOfSync, rs["local"].Outcome)
	assert.Contains(t, rs["local"].Reason, "changed on disk")
	assert.Equal(t, UpToDate, rs["remote"].Outcome)
	assert.Equal(t, before, u.requests.Load())
	lockAfter, _ := os.ReadFile(filepath.Join(root, lock.FileName))
	assert.Equal(t, lockBefore, lockAfter)
}

func TestInstall_Frozen(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	install(t, root, Options{})
	lockBefore, _ := os.ReadFile(filepath.Join(root, lock.FileName))
	want := tree(t, filepath.Join(root, "lib"))

	// fresh clone: no generated files
	require.NoError(t, os.RemoveAll(filepath.Join(root, "lib")))
	u.publish(t, "1.1.0")
	rs := install(t, root, Options{Frozen: true})
	for n, r := range rs {
		assert.Equal(t, Generated, r.Outcome, "%s: %v", n, r.Err)
	}
	assert.Equal(t, want, tree(t, filepath.Join(root, "lib")), "frozen reproduces the locked files")
	lockAfter, _ := os.ReadFile(filepath.Join(root, lock.FileName))
	assert.Equal(t, lockBefore, lockAfter, "frozen never writes the lock")

	// upstream content changed
	u.set("/schema.json", []byte(`{"type": "object", "properties": {"other": {"type": "string"}}}`))
	require.NoError(t, os.WriteFile(filepath.Join(root, "lib", "remote", "gen.libsonnet"), []byte("{}"), 0o644))
	rs = install(t, root, Options{Frozen: true})
	assert.Equal(t, Failed, rs["remote"].Outcome)
	assert.ErrorContains(t, rs["remote"].Err, u.URL+"/schema.json changed upstream")
	data, _ := os.ReadFile(filepath.Join(root, "lib", "remote", "gen.libsonnet"))
	assert.Equal(t, "{}", string(data), "its files are left unchanged")

	// manifest ahead of the lock: fails before fetching
	setManifest(t, root, strings.Replace(entries(u), `"schemaMode": "infer"`, `"schemaMode": "merge"`, 1))
	before := u.requests.Load()
	rs = install(t, root, Options{Frozen: true})
	assert.Equal(t, Failed, rs["app"].Outcome)
	assert.ErrorContains(t, rs["app"].Err, "manifest and lock disagree")
	assert.Equal(t, before, u.requests.Load())
}

func TestInstall_FailuresIsolated(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	install(t, root, Options{})
	oldRemote := readLock(t, root).Libraries["remote"]

	u.set("/schema.json", nil)
	require.NoError(t, os.WriteFile(filepath.Join(root, "schemas", "local.json"), []byte(`{"type": "object"}`), 0o644))
	setManifest(t, root, strings.Replace(entries(u), `/schema.json"`, `/schema.json?v=2"`, 1))
	rs := install(t, root, Options{})
	assert.Equal(t, Failed, rs["remote"].Outcome)
	assert.Equal(t, Generated, rs["local"].Outcome)
	lk := readLock(t, root)
	assert.Equal(t, oldRemote, lk.Libraries["remote"], "the failed library keeps its lock entry")
	assert.FileExists(t, filepath.Join(root, "lib", "remote", "main.libsonnet"), "and its files")
}

func TestInstall_Canceled(t *testing.T) {
	u := newUpstream(t)
	root := project(t, entries(u))
	m, _, err := manifest.Load(filepath.Join(root, manifest.FileName))
	require.NoError(t, err)
	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	rs, err := Run(ctx, m, Options{Generator: "v1"})
	require.NoError(t, err)
	for _, r := range rs {
		assert.Equal(t, Failed, r.Outcome, r.Name)
	}
	assert.Empty(t, readLock(t, root).Libraries)
	assert.NoDirExists(t, filepath.Join(root, "lib"), "nothing half-written")
}

func TestInstall_JobsDoNotChangeOutput(t *testing.T) {
	u := newUpstream(t)
	a, b := project(t, entries(u)), project(t, entries(u))
	install(t, a, Options{Jobs: 1})
	install(t, b, Options{Jobs: 8})
	la, _ := os.ReadFile(filepath.Join(a, lock.FileName))
	lb, _ := os.ReadFile(filepath.Join(b, lock.FileName))
	assert.Equal(t, string(la), string(lb))
	assert.Equal(t, tree(t, filepath.Join(a, "lib")), tree(t, filepath.Join(b, "lib")))
}

func TestLock_Compatibility(t *testing.T) {
	root := t.TempDir()
	require.NoError(t, os.WriteFile(filepath.Join(root, lock.FileName), []byte(`{"lockVersion": 2}`), 0o644))
	_, err := lock.Read(root)
	require.ErrorContains(t, err, "upgrade libsonnet-gen")
	require.NoError(t, os.WriteFile(filepath.Join(root, lock.FileName), []byte("{\n<<<<<<< HEAD\n"), 0o644))
	_, err = lock.Read(root)
	require.ErrorContains(t, err, "merge conflict")
	require.NoError(t, os.WriteFile(filepath.Join(root, lock.FileName), []byte("{"), 0o644))
	_, err = lock.Read(root)
	require.ErrorContains(t, err, "install --refresh")
}

func TestRecorder_RedactsCredentials(t *testing.T) {
	r := &recorder{root: "/p", fetched: map[string]string{}}
	require.NoError(t, r.Record("https://user:secret@charts.example.com/app.tgz", []byte("x")))
	for k := range r.fetched {
		assert.NotContains(t, k, "secret")
		assert.NotContains(t, k, "user")
	}
}

func tree(t *testing.T, dir string) map[string]string {
	t.Helper()
	files := map[string]string{}
	require.NoError(t, filepath.WalkDir(dir, func(p string, d fs.DirEntry, err error) error {
		if err != nil || d.IsDir() {
			return err
		}
		data, err := os.ReadFile(p)
		rel, _ := filepath.Rel(dir, p)
		files[rel] = string(data)
		return err
	}))
	return files
}
