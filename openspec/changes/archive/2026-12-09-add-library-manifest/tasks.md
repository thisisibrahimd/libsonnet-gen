# Tasks

## 1. Manifest

- [x] 1.1 Move `libsonnet-gen.schema.json` from this change to `schema/libsonnet-gen.schema.json`, and verify that it compiles with `pkg/schema` and that its `examples` validate.
- [x] 1.2 Decode an entry as a `<name>.libsonnet-gen.json` body plus `output`, and the shorthand as one target without `output` (which `config.Validate` already allows for a single target). Verify that an entry and the same library file produce equal `config.Config` values apart from `Dir`.
- [x] 1.3 Make `config.Validate` report structured problems: its `add` callback takes a field path. Verify that library file error messages are unchanged (config tests) and that each problem carries its path.
- [x] 1.4 Add `pkg/manifest`:
  - `Find`, covering parent search, `--manifest`, and `<name>.libsonnet-gen.json` files never being taken for a manifest;
  - `Load`, which returns `[]Problem{Path, Library, Msg}` from JSON decoding (line and column for syntax errors), per-library rules, cross-library rules (names, output overlap, outputs inside the project root) and local-reference checks (existence and kind, never fetching remote sources);
  - conversion to `config.Config` with `LibName` from the key and `Dir` = root/output, input paths resolved against the project root.

  Verify with table tests covering every scenario in `specs/library-manifest/spec.md`, and the "Report every problem" and "Local references exist" scenarios in `specs/manifest-validate/spec.md`.
- [x] 1.5 Add a schema-agreement test in `pkg/manifest`: a corpus of valid and invalid manifests (the examples, the 98 converted library files, and invalid cases for every per-library rule) must get the same verdict from the schema and from `manifest.Load`. Verify with `go test ./pkg/manifest`.
- [x] 1.6 Add a parity test that converts every `libs/<name>/<name>.libsonnet-gen.json` into the manifest entry `<name>` with `output: libs/<name>` (relative paths rebased onto the root) and validates it. Verify that all 98 pass.

## 2. init command

- [x] 2.1 Add `cmd/libsonnet-gen/init.go`:
  - writes `libsonnet-gen.json` containing `$schema` and an empty `libraries` object, opened with `O_EXCL`;
  - prints a next-step hint;
  - warns about an enclosing manifest.

  Verify with CLI tests for each scenario in `specs/manifest-init/spec.md`.
- [x] 2.2 Document `init` and the manifest format in the README's new "Manifest" section, and verify that the example manifest there validates against the schema.

## 3. validate command

- [x] 3.1 Add `cmd/libsonnet-gen/validate.go`:
  - takes `--manifest`;
  - logs each problem at error level with `path`, `library` and `msg`;
  - returns a multi-error, so the exit code is non-zero;
  - on success logs "manifest is valid" with the library count.

  Verify with CLI tests for each scenario in `specs/manifest-validate/spec.md`, including the `--log-format json` records.
- [x] 3.2 Add a read-only and offline test: run `validate` on a read-only copy of a test project, with a `fetch` client that fails every request. Verify that the result matches a normal run and that no file or lock changes.
- [x] 3.3 Document `validate` in the README's "Manifest" section, with a pre-commit and CI example. Verify that the documented commands run as written against the README example manifest.

## 4. Lock file

- [x] 4.1 Add `pkg/lock`:
  - types, with `lockVersion` 1;
  - deterministic `Write`, using `writer.WriteFile`;
  - `Read`, which rejects unknown versions and conflict markers;
  - the inputs digest (canonical entry JSON plus patch and extension tree digests) and the files digest (generator-owned entries only).

  Verify with golden tests for byte-stable output, and with tests for rejection and for digests that ignore user files.
- [x] 4.2 Make sure lock URLs pass through `fetch.Redact`, and verify with a test that a URL with credentials is recorded without them.

## 5. Pipeline hooks

- [x] 5.1 Record source reads with `fetch.Record(ctx, …)` and a context `fetch.Recorder` (design decision 6; replaces the planned client observer), called for content fetches (CRDs, schemas, OpenAPI documents, chart archives, OCI blobs) but not for index, tag or token requests. Verify with `httptest` tests that the observer sees exactly those URLs and that an error it returns aborts the fetch.
- [x] 5.2 Return a `pipeline.Result` from `FromConfig`, giving each output's resolved source version and fetched digests (local files keyed by their path relative to the project root). Accept `Options.Observer`. Verify with pipeline tests for the GitHub generator, a Helm chart without a version, and a local schema.
- [x] 5.3 Add `writer.Remove(dir, stopAt)`: it deletes `library.Entries()`, then removes directories that are now empty, up to `stopAt`. Verify with tests that user files and their directories are kept.
- [x] 5.4 Check that `generate` output is unchanged by rerunning the baseline snapshot diff, and verify that it is byte-identical.

## 6. install command

- [x] 6.1 Add `pkg/install.Plan`. It first calls `manifest.Load` and stops on any problem, like `validate`. Then it compares manifest, lock and disk with no network access, and produces generate, skip, prune and adopt-conflict actions, with reasons. Verify with table tests for every skip, prune and adoption scenario in `specs/library-install/spec.md`, plus a test that a manifest rejected by `validate` is rejected by `install` with the same problems.
- [x] 6.2 Add `pkg/install.Run`:
  - a worker pool limited by `--jobs`;
  - pinned versions passed through `SpecGenerator.Versions` and `Helm.Version`;
  - `--refresh`;
  - `--force`;
  - a write phase that ignores cancellation;
  - failures isolated per library;
  - a lock that merges only successful libraries, sorted.

  Verify with `httptest`-backed tests, including byte-identical files and lock for `--jobs 1` and `--jobs 8`, and an interrupt test.
- [x] 6.3 Add `--check` (a report from `Plan`, exit code 1 on drift) and `--frozen` (fails on a manifest/lock mismatch, uses the observer to verify digests, never writes the lock). Verify with tests for each scenario under "Check mode" and "Frozen mode".
- [x] 6.4 Add `cmd/libsonnet-gen/install.go`: the `[name...]` arguments and the `--manifest`, `--jobs`, `--refresh`, `--check`, `--frozen` and `--force` flags; per-library log lines and a summary on stderr; nothing on stdout. Verify with CLI end-to-end tests against a local chart and schema from `testdata/`.
- [x] 6.5 Document `install`, the lock file, and how to use `--check`, `--frozen` and `--refresh` in CI in the README. Update the CLI and stage tables in AGENTS.md and the package table in TESTING.md. Verify that `make all` passes.

## 7. Integration

- [x] 7.1 End-to-end parity: install a manifest built from a subset of `libs/*/*.libsonnet-gen.json` that has no network-only inputs, or uses `httptest` fixtures, and compare the result byte for byte with `libsonnet-gen generate --config` on the same library files. Verify that there are no differences.
- [x] 7.2 Run `openspec validate add-library-manifest --strict` and `make all`, and verify that both pass.

## Workflow follow-up

- Archive the change once it is implemented and reviewed, so its specs move to `openspec/specs/`.
- Separate change: migrate `libs/*/*.libsonnet-gen.json` to a root `libsonnet-gen.json`, replace `make libs/*` with `libsonnet-gen install`, add `install --check` to CI, and add a scheduled `install --refresh` pull-request job.
