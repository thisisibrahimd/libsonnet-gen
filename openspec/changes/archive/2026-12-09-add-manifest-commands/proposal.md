# Proposal: add-manifest-commands

## Why

`add-library-manifest` gives a repository one manifest and one `install` command, but every change to the manifest is a hand edit: write a JSON entry with the right type, source fields and prefix, then run `install`. Removing a library means deleting the entry and trusting `install` to prune. Nothing says which libraries are behind upstream, and moving to a newer upstream release means finding the version and editing it by hand.

Package managers close this gap with a few commands on top of the manifest: `npm install <pkg>`, `npm uninstall`, `npm update`, `npm outdated`. libsonnet-gen should offer the same, so the manifest rarely needs a hand edit and automation can keep libraries current.

**Depends on `add-library-manifest`**, which is not implemented yet. This change can only be implemented, and archived, after it.

## What Changes

- **`libsonnet-gen add <name> <source>`** adds a library to the manifest.
  - It infers the library type from the source: an `oci://` chart (the full reference goes in `chart`) or `--repo` gives `helm`; a local chart directory or `.tgz` gives `helm`; a `github.com/<owner>/<repo>` URL gives `kubernetes` with a `github` spec generator; any other URL or file is fetched once and probed (OpenAPI document gives `openapi`, CRD gives `kubernetes` with `crds`, anything else `jsonschema`).
  - `--type` overrides inference. `-o/--output` sets the entry's `output` (default `lib/<name>`). The other flags are the `generate <type>` flags, with the same names, which equal the entry keys (`--prefix`, `--include`, `--repo`, `--version`, `--schema-mode`, `--description`, `--patch-dir`, `--extension-dir`), plus `--crd-path` and `--username-env`/`--password-env`.
  - The entry is validated with the manifest rules before anything is written, then installed unless `--no-install`. `--dry-run` prints the entry and writes nothing.
- **`libsonnet-gen remove <name>...`** removes entries, prunes their generated files and lock entries, and keeps user files. `--keep-files` removes only the manifest and lock entries.
- **`libsonnet-gen update [name...]`** rewrites the versions pinned in the manifest for the selected libraries to the newest matching release and regenerates them. Re-resolving floating versions (discovered versions, charts without a version) stays `install --refresh`, so each command has one meaning.
- **`libsonnet-gen outdated [name...]`** lists, read-only, each library's current and newest available version, as a table or `--json`. `--exit-code` returns 1 when anything is outdated.
- Every manifest edit preserves the file: only the affected entry changes, and key order, indentation and other entries stay byte-for-byte the same.

Not in this change: workspaces, editing `<name>.libsonnet-gen.json` library files, interactive prompts.

## Capabilities

### New Capabilities

- `manifest-add`: the `add` command, source inference, entry flags, validation and the follow-up install.
- `manifest-remove`: the `remove` command and pruning.
- `manifest-update`: the `update` command (bumping pinned versions).
- `manifest-outdated`: the `outdated` command, its output formats and exit codes.
- `manifest-editing`: format-preserving, atomic manifest edits shared by `add`, `remove` and `update`.

### Modified Capabilities

None. The manifest, install and lock capabilities come from `add-library-manifest` and are not archived yet, so this change only adds capabilities.

## Impact

- **CLI**: `cmd/libsonnet-gen/add.go`, `remove.go`, `update.go`, `outdated.go`; `add` reuses `typeflags.go` from `generate <type>`.
- **pkg/manifest**: a format-preserving editor; source inference in `pkg/manifest/infer`.
- **pkg/discovery**: a list-only mode that returns candidate versions without fetching CRD trees.
- **pkg/install**: `Plan`/`Run` accept a restricted library set, reused by `remove` and `update`.
- **Docs**: README "Manifest" section, AGENTS.md CLI list; changie notes.
- No new external dependencies.
