# Proposal: unify-generate-commands

## Why

Issue #15: single-file and multi-file generation are split unevenly.
- `generate --config` writes a library directory for every type.
- `jsonschema`, `openapi` and `helm` write a single file or print to stdout.
- kubernetes has no command that takes flags at all.

The same library therefore has two output shapes depending on how it was asked for, and the flag names differ from the config keys (`--spec` vs `openapi`, `--chart-version` vs `version`).

## What Changes

- **`generate <type>`** for every type: `generate kubernetes|jsonschema|openapi|helm`.
  - It builds one library from flags and writes it directly into `-o/--output DIR`.
  - Its output is byte-identical to `generate --config` with a single target and no `output`.
- **Shared flags:**
  - every type takes `--name` (default: the base name of `-o`), `--description`, `--patch-dir` and `--extension-dir`;
  - flag names equal config keys: `--crds`, `--openapi`, `--prefix`, `--schema`, `--include`, `--chart`, `--repo`, `--version`, `--schema-mode`;
  - `generate helm` takes the Helm authentication flags.
- **BREAKING** The top-level `jsonschema`, `openapi` and `helm` commands are removed, along with stdout output, `--spec` (use `--openapi`) and `--chart-version` (use `--version`).
- `generate` without `--config` and without a type fails, pointing to both forms.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `generate-command`: adds `generate <type>`.
- `single-file-commands`: removed.
- `cli`: the subcommand list; stdout is never written.
- `library-writer`: atomic single files removed (nothing writes one).
- `helm-credentials`: the auth flags belong to `generate` and `generate helm`.

## Impact

- `cmd/libsonnet-gen`: new `typeflags.go`; `generate.go` gains the type subcommands; `helm.go` becomes `helmauth.go`; `jsonschema.go`, `openapi.go` and `output.go` are deleted.
- `pkg/pipeline`: the single-file helpers become unexported steps. `pkg/config`: `ValidateName` and `ForTarget`. `pkg/writer`: `WriteFile` removed.
- README and AGENTS.md command examples.
- Closes #15.
