# Design

## Context

See proposal.md, "Why". Current state:

- **Configuration and orchestration.**
  - `pkg/config` loads one `config.json` per library, with `outputDir` resolved against the config's directory.
  - `pkg/pipeline.FromConfig` discovers targets (`pkg/discovery`), runs one step per target, and writes each version with `writer.WriteDir`.
  - `WriteDir` formats every file before deleting the generator-owned entries (`library.Entries()`) and writing.
- **Fetching.** Remote inputs are fetched through `pkg/source/fetch.Client`. This includes OCI and Helm repositories, whose clients are built from `credentials.Options.Client()`.
- **Discovery.** It already accepts an explicit version list (`TargetGenerator.Versions`), which skips listing tags.
- **Driving use case.** This repository has 98 `libs/*/config.json` files. Each is regenerated with `make libs/<name>`, and nothing detects drift. One manifest, `install --check` in CI, and a scheduled `install --refresh` that opens a pull request should replace that workflow. The migration itself is not part of this change, but the design must not block it.

## Goals / Non-Goals

**Goals:**
- One file drives every library. Paths are declared and directories are created.
- No-op installs make no network requests.
- Builds are reproducible from the lock, and upstream changes are detected.
- Install reuses the existing pipeline unchanged in behavior. Output must be byte-identical to `generate`.

**Non-Goals:**
- Commands that edit the manifest (`add`, `remove`, `update`, `outdated`).
- Workspaces, or including other manifests.
- Remote caches, and sharing generated output between projects.
- Migrating `libs/` (follow-up; covered here only by a parity test).

## Decisions

### 1. The manifest reuses config.json entries

The manifest is `{"$schema"?: string, "libraries": {name: Entry}}`. `Entry` is the library part of `config.Config` (`libName`, `type`, `description`, `specs`, `specGenerator`), plus `path` and the single-version target fields. `pkg/manifest` turns each entry into a `config.Config` with `Dir = root`, `OutputDir = root/path` and `LibName = name` (default), then runs the existing `config.SetDefaults` and `config.Validate`. Errors are prefixed with `libraries.<name>`. On top of that it adds manifest-level checks for paths, overlap and both file names, and collects every error with `xerrors.Append`.

The shorthand becomes a single `config.Target` with `Output: ""`. The pipeline already joins `outputDir/output`, so an empty output writes straight into `path`. `Validate` gets a flag that allows an empty `output` only when the manifest creates the target.

*Alternatives:*
- *A list of entries with a `name` field.* Rejected: map keys make duplicate names impossible and give stable lock keys.
- *Keying by path.* Rejected: names are what users type in `install <name>` and read in logs.
- *Referencing existing `config.json` files from the manifest.* Rejected: that keeps the per-folder files this feature removes.

**Map key order.** Go's `encoding/json` does not keep map key order. The manifest is decoded into a map and every iteration sorts names. Order never affects the output.

### 2. The JSON Schema documents the format; Go validation enforces it

`libsonnet-gen.schema.json` in this change is the draft of `schema/libsonnet-gen.schema.json`. It accepts the examples and all 98 converted `libs/*/config.json` entries, and rejects 22 invalid manifests that cover every per-library rule.

`pkg/manifest` keeps validating in Go: its errors name the library and the field, and only Go can check cross-library rules and compile regexes as RE2. The schema is not used at runtime.

To keep the two in sync, a test in `pkg/manifest` runs a corpus of valid and invalid manifests through both, using the project's JSON Schema compiler, and requires the same verdict from each.

*Alternative:* generating the schema from Go struct tags (for example with invopop/jsonschema). Rejected: it adds a dependency and cannot express the conditional rules (per-type sources, mutual exclusions), which are most of the schema's value.

### 3. One validation path, used by validate and install

`manifest.Load(path)` parses the manifest and returns it together with `[]manifest.Problem{Path, Library, Msg}`. `Path` is a JSON path such as `libraries.redis.helm.auth.usernameEnv`. `Load` runs, in order:

1. **JSON decoding.** Unknown fields are rejected. A `*json.SyntaxError` offset is converted to a line and column.
2. **Per-library rules.** Today `config.Validate` reports problems as plain strings. Its internal `add` callback changes to take a field path, so the problems become structured and the manifest can put `libraries.<name>.` in front of each path. `config.json` users still get the same message text.
3. **Cross-library rules**: names and path overlap.
4. **Local references.** Resolved against the project root, checked with `os.Stat` for existence and kind. Anything with `://` or `oci://` is skipped.

The `validate` command reports the problems. `install`, `--check` and `--frozen` call the same `Load` and stop if it returns any problem. That makes the spec's rule that both commands accept the same manifests true by construction, so it doesn't need a second implementation to stay in sync.

**Reporting.** Each problem is logged at error level with `path`, `library` and `msg` attributes. The charm text handler shows them as `path=… msg=…`. `--log-format json` emits one record per problem, which a GitHub Actions step can turn into annotations. The final error is a multi-error (`xerrors.Append`), so the existing numbered-list rendering applies.

*Alternative:* validating against the JSON Schema at runtime. Rejected: schema error messages (`'allOf' failed`) are much worse than the Go messages, and the schema cannot check cross-library rules or local files (see decision 2).

### 4. Finding the manifest and the project root

`manifest.Find(cwd)` walks up from `cwd`. In each directory it looks for `libsonnet-gen.json` and `.libsonnet-gen.json`. It stops at the first directory that has either name, and fails if that directory has both. The search ends at the filesystem root; it does not stop at the git root, which matches mise and npm. `--manifest` skips the search.

### 5. Lock format

```json
{
  "lockVersion": 1,
  "generator": "v0.6.0",
  "libraries": {
    "cert-manager": {
      "path": "lib/cert-manager",
      "inputs": "sha256:…",
      "versions": {
        "1.15.0": {
          "source": "v1.15.0",
          "fetched": {
            "https://raw.githubusercontent.com/cert-manager/cert-manager/v1.15.0/deploy/crds/crd-certificates.yaml": "sha256:…"
          },
          "files": "sha256:…"
        }
      }
    }
  }
}
```

Each version is keyed by its `output`; the shorthand uses `""`. `pkg/lock` encodes it with a struct and maps, so `encoding/json` sorts the keys, and writes it with `writer.WriteFile`, which is atomic.

**Inputs digest.** sha256 over the canonical JSON of the entry after defaults are applied, followed by a tree digest of the `patchDir` and `extensionDir` contents. The generator version is checked separately against `generator`, so one upgrade marks everything stale with a clear reason.

**Files digest.** sha256 over the sorted list of `(path relative to the version dir, NUL, sha256(content))` for the generator-owned entries in that version's directory. Other files in the directory don't count, so user-owned files never mark a library stale.

*Alternative:* storing one digest per file. Rejected: it makes the lock much larger and diffs noisy. One digest per version is enough to detect drift, and `--check` reports drift per version.

### 6. Observing fetches and pinning versions

`fetch.Client` gets an optional `Observer` interface: `Fetched(url string, body []byte) error`. Every successful `Get`, `GetWithHeader` and OCI blob pull calls it. That covers chart archives, CRDs, schemas and OpenAPI documents, but not token endpoints or `index.yaml`/tag listings. Those are discovery traffic, and their results are already pinned by version.

- **Normal installs** record a redacted URL (`fetch.Redact`) and its digest.
- **Frozen installs** compare against the lock and return an error on a mismatch. That aborts the library before anything is written.

The observer is set through `pipeline.Options.Observer` and passed down to `credentials.Options`, which builds every client. No context values are used, so the dependency is visible in signatures.

Local files are recorded by the steps that read them, keyed by their path relative to the project root.

**Pinning** reuses existing configuration fields, so discovery and the source code need no new modes:
- For a spec generator, `install` sets `SpecGenerator.Versions` to the pinned list, which skips tag listing and makes no API calls.
- For a Helm target with an empty `version`, it sets `Helm.Version` to the pinned resolved version.
- `--refresh` skips both.

The resolved versions are reported back through `pipeline.Result`. `FromConfig` returns it alongside the error: for each output, the source version and the fetched digests.

### 7. Package layout and stages

```
cmd/libsonnet-gen/init.go, validate.go, install.go   flags and I/O
pkg/manifest     Find, Load → Manifest{Root, []Library{Name, Path, Config}}, []Problem
pkg/lock         Lock types, Read (version check), Write (atomic, deterministic)
pkg/install      Plan (compare manifest + lock + disk; no network) → actions;
                 Run (worker pool, pipeline per library, prune) → new lock
```

`pkg/install` is an orchestration stage alongside `pkg/pipeline`, which it calls. `pkg/manifest` and `pkg/lock` are config-stage packages, and neither imports pipeline. The new packages follow the AGENTS.md rule that each package has one stage.

**Plan/Run split.** `--check` is `Plan` plus a report, and `--frozen` is `Plan` that fails when it would need a lock change. Both are testable without a network.

### 8. Writing, pruning, adoption and interrupts

- **Writing a version** uses the existing `writer.WriteDir`.
- **Pruning** reuses its cleanup: a new `writer.Remove(dir)` deletes `library.Entries()` and then removes the directories left empty, bottom-up, stopping at the project root.
- **Adoption check.** Before the first write to a path the lock doesn't record, `install` fails unless `--force` when any `library.Entries()` name already exists there.
- **Interrupts.** The fetch and compile phase honors `ctx`. Once a library's write phase starts, it does not check `ctx`, so a Ctrl-C finishes the directory it is writing, while the remaining libraries stop at their next fetch. After the worker pool drains, the lock is written with every library that completed. `signal.NotifyContext` in `main.go` already turns the first Ctrl-C into a cancellation.
- **Concurrency.** A buffered-channel semaphore and a `sync.WaitGroup`, with no new dependency. Results are collected in a slice and merged into the lock sorted by name, so `--jobs` cannot affect output.

### 9. init

`init` writes `{"$schema": <published schema URL>, "libraries": {}}`, pretty-printed with a trailing newline, using `os.OpenFile(O_CREATE|O_EXCL)`, so it can never overwrite even when it races another process. It first checks for the other name, and uses `manifest.Find` from the parent directory to warn about an enclosing project.

## Risks / Trade-offs

- **[Risk]** Upstream URLs that point at moving refs (`refs/heads/main`) break `--frozen` whenever upstream changes. → This is intended: it is the drift signal. The error names the URL and points to `install --refresh`.
- **[Risk]** A 98-library manifest is a large file, and merge conflicts in the lock are likely when automation and humans edit at once. → The lock is sorted and has one block per library, so conflicts stay local. The lock spec says what to do on a conflict (fail with a clear message, then resolve or `--refresh`).
- **[Risk]** A SIGKILL during a library's write phase can leave that directory partially written. → `install` then sees a files-digest mismatch and regenerates it. `--check` reports it.
- **[Trade-off]** `--check` does not re-fetch sources, so it cannot detect upstream drift; only `--frozen` does. → This keeps `--check` fast and offline for pre-commit and CI. Scheduled automation runs `--frozen` or `--refresh`.
- **[Trade-off]** The skip check trusts the generator version string, and every dev build reports `dev`. → For dev builds, the generator version never counts as matching, so they always regenerate. They still use the pinned versions.
- **[Risk]** The schema URL points at `main`, so a breaking change to the manifest format would show up in editors for users of older binaries. → A breaking change publishes a new file (`libsonnet-gen.v2.schema.json`) instead of editing the existing one.

## Migration Plan

This change is purely additive: `generate` and `config.json` are untouched.

Follow-up (separate change): convert `libs/*/config.json` into a root `libsonnet-gen.json` with `path: libs/<name>`. Then replace `make libs/*` and `scripts/generate-all-libs.sh` with `libsonnet-gen install`, add `install --check` to CI, and add a scheduled `install --refresh` job that opens a pull request. The parity tests in tasks.md prove the conversion is lossless before that change starts.

## Open Questions

- Should `install` stop searching at the git root (like `git` itself) instead of the filesystem root? This doesn't change the specs' behavior inside a repository and can be decided during implementation.
