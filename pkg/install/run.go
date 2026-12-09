package install

import (
	"bytes"
	"context"
	"encoding/json"
	"log/slog"
	"maps"
	"net/url"
	"os"
	"path/filepath"
	"slices"
	"sync"

	"github.com/mdobak/go-xerrors"
	"github.com/samber/lo"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/library"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/lock"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

// Options of an install.
type Options struct {
	// Names restricts the install to these libraries; nothing is pruned.
	Names []string
	// Jobs is the number of libraries installed at once (default 4).
	Jobs int
	// Refresh re-resolves discovered and floating versions.
	Refresh bool
	// Force adopts output directories the lock does not know.
	Force bool
	// Check only reports what is out of sync; nothing is fetched or written.
	Check bool
	// Frozen installs exactly what the lock records and never writes it.
	Frozen bool
	// Generator is this libsonnet-gen's version, recorded in the lock.
	Generator string
	HelmAuth  credentials.Options
}

// Outcome of one library.
type Outcome string

// Outcomes.
const (
	Generated Outcome = "generated"
	UpToDate  Outcome = "up to date"
	Pruned    Outcome = "pruned"
	Failed    Outcome = "failed"
	// OutOfSync is reported by Check.
	OutOfSync Outcome = "out of sync"
)

// Result of one library.
type Result struct {
	Name    string
	Outcome Outcome
	Reason  string
	Err     error
	// Locked is the new lock entry (Generated), nil otherwise.
	Locked *lock.Library
}

// Run installs the manifest m. It returns one result per planned library and
// an error only for problems that stop the whole run (an unreadable lock,
// unknown names, or a lock that cannot be written). The lock is updated with
// the libraries that succeeded.
func Run(ctx context.Context, m *manifest.Manifest, opts Options) ([]Result, error) {
	lk, err := lock.Read(m.Root)
	if err != nil {
		return nil, err
	}
	actions, err := Plan(m, lk, opts.Names, opts.Generator, opts.Refresh)
	if err != nil {
		return nil, err
	}

	if opts.Check {
		return check(actions), nil
	}
	if opts.Frozen {
		if res := frozenMismatches(actions); res != nil {
			return res, nil
		}
	}

	jobs := opts.Jobs
	if jobs < 1 {
		jobs = 4
	}
	results := make([]Result, len(actions))
	sem := make(chan struct{}, jobs)
	var wg sync.WaitGroup
	for i, a := range actions {
		wg.Go(func() {
			sem <- struct{}{}
			defer func() { <-sem }()
			results[i] = runAction(ctx, m.Root, a, opts)
		})
	}
	wg.Wait()

	if opts.Frozen {
		return results, nil
	}
	return results, updateLock(m.Root, lk, results, opts.Generator)
}

func check(actions []Action) []Result {
	return lo.Map(actions, func(a Action, _ int) Result {
		if a.Kind == Skip {
			return Result{Name: a.Name, Outcome: UpToDate}
		}
		return Result{Name: a.Name, Outcome: OutOfSync, Reason: a.Reason}
	})
}

// frozenMismatches fails every library whose entry disagrees with the lock,
// before anything is fetched.
func frozenMismatches(actions []Action) []Result {
	var bad bool
	res := lo.Map(actions, func(a Action, _ int) Result {
		switch {
		case a.Kind == Prune:
			bad = true
			return Result{Name: a.Name, Outcome: Failed, Err: xerrors.Messagef("%s is locked but not in the manifest; run install without --frozen", a.Name)}
		case a.Kind == Generate && !a.Agrees:
			bad = true
			return Result{Name: a.Name, Outcome: Failed, Err: xerrors.Messagef("%s: manifest and lock disagree (%s); run install without --frozen", a.Name, a.Reason)}
		}
		return Result{Name: a.Name, Outcome: UpToDate}
	})
	if !bad {
		return nil
	}
	return res
}

func runAction(ctx context.Context, root string, a Action, opts Options) Result {
	switch a.Kind {
	case Skip:
		return Result{Name: a.Name, Outcome: UpToDate}
	case Prune:
		if err := prune(root, a.Locked, nil); err != nil {
			return Result{Name: a.Name, Outcome: Failed, Err: err}
		}
		return Result{Name: a.Name, Outcome: Pruned, Reason: a.Reason}
	}
	locked, err := generate(ctx, root, a, opts)
	if err != nil {
		return Result{Name: a.Name, Outcome: Failed, Reason: a.Reason, Err: err}
	}
	return Result{Name: a.Name, Outcome: Generated, Reason: a.Reason, Locked: locked}
}

// generate builds every version of a library, then writes them all. The
// write phase ignores cancellation so no directory is left half-written.
func generate(ctx context.Context, root string, a Action, opts Options) (*lock.Library, error) {
	cfg, err := copyConfig(a.Library.Config)
	if err != nil {
		return nil, err
	}
	pinned := a.Agrees && !opts.Refresh
	if pinned {
		pin(cfg, a.Locked)
	}
	if err := adoptable(cfg, a, opts.Force); err != nil {
		return nil, err
	}

	popts := pipeline.Options{HelmAuth: opts.HelmAuth}
	targets, err := pipeline.Targets(ctx, cfg, popts)
	if err != nil {
		return nil, err
	}
	type built struct {
		target  config.Target
		files   library.Files
		fetched map[string]string
	}
	var builds []built
	for i := range targets {
		t := &targets[i]
		rec := &recorder{root: root, fetched: map[string]string{}}
		if opts.Frozen {
			v := a.Locked.Versions[t.Output]
			if v == nil {
				return nil, xerrors.Messagef("version %q is not in the lock; run install without --frozen", t.Output)
			}
			rec.expect = v.Fetched
		}
		files, err := pipeline.Build(fetch.WithRecorder(ctx, rec), cfg, t, popts)
		if err != nil {
			return nil, xerrors.Newf("%s: %w", displayVersion(t.Output), err)
		}
		builds = append(builds, built{*t, files, rec.fetched})
	}
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	entry := &lock.Library{Output: a.Library.Output, Inputs: a.Inputs, Versions: map[string]*lock.Entry{}}
	for _, b := range builds {
		dir := cfg.OutputDir(&b.target)
		if err := writer.WriteDir(dir, b.files, library.Entries()); err != nil {
			return nil, err
		}
		digest, err := FilesDigest(dir)
		if err != nil {
			return nil, err
		}
		entry.Versions[b.target.Output] = &lock.Entry{
			Source: b.target.Pin.Version, Ref: b.target.Pin.Ref, Fetched: b.fetched, Files: digest,
		}
	}
	if a.Locked != nil {
		if err := prune(root, a.Locked, entry); err != nil {
			return nil, err
		}
	}
	return entry, nil
}

func displayVersion(output string) string {
	if output == "" {
		return "library"
	}
	return "version " + output
}

// copyConfig deep-copies a library config so pinning never changes the
// manifest's.
func copyConfig(c *config.Config) (*config.Config, error) {
	data, err := json.Marshal(c)
	if err != nil {
		return nil, err
	}
	var out config.Config
	if err := json.Unmarshal(data, &out); err != nil {
		return nil, err
	}
	out.LibName, out.Dir, out.OutDir = c.LibName, c.Dir, c.OutDir
	return &out, nil
}

// pin makes cfg generate the versions the lock records: discovered versions
// at their refs, and charts without a version at the version resolved.
func pin(cfg *config.Config, locked *lock.Library) {
	if g := cfg.SpecGenerator; g != nil {
		for _, out := range slices.Sorted(maps.Keys(locked.Versions)) {
			v := locked.Versions[out]
			g.Pinned = append(g.Pinned, config.Pin{Version: v.Source, Ref: v.Ref})
		}
		return
	}
	for i := range cfg.Specs {
		t := &cfg.Specs[i]
		if v := locked.Versions[t.Output]; v != nil && t.Helm != nil && t.Helm.Version == "" {
			t.Helm.Version = v.Source
		}
	}
}

// adoptable refuses to write generator-owned files into directories the lock
// does not record, unless forced.
func adoptable(cfg *config.Config, a Action, force bool) error {
	if force || (a.Locked != nil && a.Locked.Output == a.Library.Output) {
		return nil
	}
	dirs := []string{cfg.OutputDir(&config.Target{})}
	for i := range cfg.Specs {
		dirs = append(dirs, cfg.OutputDir(&cfg.Specs[i]))
	}
	for _, d := range dirs {
		digest, err := FilesDigest(d)
		if err != nil {
			return err
		}
		if digest != lock.Digest(nil) {
			return xerrors.Messagef("%s already holds generated files that libsonnet-gen.lock does not record; use --force to overwrite them", d)
		}
	}
	return nil
}

// prune deletes the versions of locked that keep does not have (all of them
// when keep is nil, or when the output moved).
func prune(root string, locked, keep *lock.Library) error {
	for _, out := range slices.Sorted(maps.Keys(locked.Versions)) {
		if keep != nil && keep.Output == locked.Output && keep.Versions[out] != nil {
			continue
		}
		dir := versionDir(root, locked.Output, out)
		removed, err := writer.Remove(dir, root, library.Entries())
		if err != nil {
			return err
		}
		if !removed {
			slog.Warn("kept directory: it holds files libsonnet-gen did not generate", slog.String("dir", dir))
		}
	}
	return nil
}

// recorder records the digest of every source read, and with expect set
// (install --frozen) rejects sources whose digest changed.
type recorder struct {
	root    string
	expect  map[string]string
	mu      sync.Mutex
	fetched map[string]string
}

func (r *recorder) Record(location string, body []byte) error {
	key := fetch.Redact(location)
	local := location
	if u, err := url.Parse(location); err == nil && u.Scheme == "file" {
		local = filepath.FromSlash(u.Path)
	}
	if !fetch.IsURL(local) {
		if rel, err := filepath.Rel(r.root, fetch.ResolvePath(r.root, local)); err == nil {
			key = filepath.ToSlash(rel)
		}
	}
	digest := lock.Digest(body)
	if r.expect != nil {
		want, ok := r.expect[key]
		if !ok {
			return xerrors.Messagef("%s is not recorded in libsonnet-gen.lock; run install without --frozen", key)
		}
		if want != digest {
			return xerrors.Messagef("%s changed upstream: libsonnet-gen.lock has %s, got %s; run install --refresh to accept it", key, want, digest)
		}
	}
	r.mu.Lock()
	defer r.mu.Unlock()
	r.fetched[key] = digest
	return nil
}

func lockExists(root string) bool {
	_, err := os.Stat(filepath.Join(root, lock.FileName))
	return err == nil
}

// updateLock merges the successful results into the lock and writes it when
// it changed.
func updateLock(root string, lk *lock.Lock, results []Result, generator string) error {
	before, err := lk.Marshal()
	if err != nil {
		return err
	}
	changed := false
	for _, r := range results {
		switch r.Outcome {
		case Generated:
			lk.Libraries[r.Name] = r.Locked
			changed = true
		case Pruned:
			delete(lk.Libraries, r.Name)
			changed = true
		}
	}
	if changed || lk.Generator == "" {
		lk.Generator = generator
	}
	after, err := lk.Marshal()
	if err != nil {
		return err
	}
	if bytes.Equal(before, after) && lockExists(root) {
		return nil
	}
	if err := lk.Write(root); err != nil {
		return err
	}
	slog.Debug("wrote lock", slog.String("file", filepath.Join(root, lock.FileName)), slog.Bool("changed", changed))
	return nil
}
