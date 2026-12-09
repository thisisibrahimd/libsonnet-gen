# Tasks

Prerequisite: `add-library-manifest` is implemented (`pkg/manifest`, `pkg/lock`, `pkg/install`, `install`).

## 1. Manifest editor

- [ ] 1.1 Add the format-preserving editor to `pkg/manifest` (insert member, delete member, replace value at a JSON path, indentation detection), with a post-edit `Load` check and an atomic write (temporary file and rename). Verify with golden tests over two-space, tab, compact single-line and CRLF manifests, covering every scenario in `specs/manifest-editing/spec.md`.

## 2. Source inference

- [ ] 2.1 Add `pkg/manifest/infer` with the inference order from design.md decision 2 and the flag-to-field mapping, rejecting flags that do not apply to the type. Verify with table tests against `httptest` servers (OpenAPI, CRD, JSON Schema, HTML) and local chart fixtures, covering the inference scenarios in `specs/manifest-add/spec.md`.
- [ ] 2.2 Add prefix derivation from CRD groups (one group, several groups, none). Verify with unit tests.

## 3. List-only discovery

- [ ] 3.1 Add list-only functions to `pkg/discovery` for GitHub tags and Helm versions, filtered by `includeVersions`, without tree lookups. Verify with `httptest` tests that no tree or raw-file requests are made.

## 4. add command

- [ ] 4.1 Add `cmd/libsonnet-gen/add.go`: `--manifest`, `--type`, `-o/--output`, the `generate <type>` flags from `typeflags.go`, `--crd-path`, `--username-env`/`--password-env`, Helm auth flags, `--no-install`, `--dry-run`; validate, edit, then `install` the new library. Verify with CLI tests for every scenario in `specs/manifest-add/spec.md`.

## 5. remove command

- [ ] 5.1 Allow `install.Run` to be restricted to named libraries for pruning, and add `cmd/libsonnet-gen/remove.go` with `--keep-files`. Verify with CLI tests for every scenario in `specs/manifest-remove/spec.md`, including a user file that survives.

## 6. outdated command

- [ ] 6.1 Add `cmd/libsonnet-gen/outdated.go`: table and `--json` output, statuses, `--exit-code`. Verify with CLI tests against `httptest` registries and GitHub APIs for every scenario in `specs/manifest-outdated/spec.md`, and that no file changes.

## 7. update command

- [ ] 7.1 Add `cmd/libsonnet-gen/update.go`: rewrite pinned versions with the editor and list-only discovery, report `<name>: <old> -> <new>`, then install the changed libraries. Verify with tests for the bump, nothing-pinned, not-updatable and failure-isolation scenarios in `specs/manifest-update/spec.md`.

## 8. Docs and release notes

- [ ] 8.1 Document `add`, `remove`, `update` and `outdated` in the README "Manifest" section and the AGENTS.md CLI list. Verify the documented commands run as written against a test project.
- [ ] 8.2 Add changie notes (`Added`) for each command. Verify with `scripts/check-changelog.sh`.

## 9. Integration

- [ ] 9.1 Run `openspec validate add-manifest-commands --strict` and `make all`, and verify both pass.
