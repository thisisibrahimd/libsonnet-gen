# Proposal: simplify-library-config

## Why

A single-library config carries keys that every library in the repository sets the same way or never sets:
- all 98 `libs/*/config.json` set `"outputDir": "."`;
- `libName` repeats the directory name;
- `prefix` is copied, identical, onto every target;
- `patchDir` is per target and no config sets it, so the committed `custom/` patches (k8s, crossplane, istio, knative-serving, kube-prometheus, …) were never applied.

Some keys also mean two things. `prefix` is a definition-name filter for kubernetes and a schema-name filter for openapi. OCI charts can be written as `chart: oci://…` or as `repo: oci://…`.

The planned manifest (`libsonnet-gen.json`) holds many libraries. A file holding one library should be easy to tell apart from it, and should be shaped like a manifest entry.

## What Changes

- **BREAKING** A single-library file is named `<name>.libsonnet-gen.json`. The library name comes from the file name, and `libName` is removed. Other names are rejected. `generate --config` is required; `config.json` is no longer the default.
- **BREAKING** `outputDir` is removed. Each target's `output` is relative to the config file's directory. A single target may leave `output` empty, and is then written into that directory.
- **BREAKING** `prefix`, `patchDir` and `extensionDir` move to the library level. A target may still override `prefix`. The `specs[].patchDir`/`extensionDir` and `specGenerator.prefix`/`patchDir`/`extensionDir` keys are removed.
- **BREAKING** The openapi schema filter is `include`, at the library or target level. `prefix` is kubernetes-only.
- **BREAKING** OCI charts are written only as `chart: oci://<registry>/<path>/<name>`. `repo: oci://…` is rejected.
- `libs/<name>/config.json` becomes `libs/<name>/<name>.libsonnet-gen.json`, and the libraries with a `custom/` directory set `patchDir`. Their patches are now applied.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `library-config`: file naming, library name from the file name, removed `outputDir` and `libName`, library-level prefix and patches, `include`, OCI only in `chart`.
- `generate-command`: `--config` is required and must name a `<name>.libsonnet-gen.json`.
- `github-version-discovery`: discovered targets use the library-level prefix and patches.
- `helm-version-discovery`: discovered targets use the library-level patches.
- `library-layout`: patches and extensions come from the library.
- `openapi-input`: the config filter is `include`.
- `helm-chart-source`: no `repo: oci://`.

## Impact

- `pkg/config`, `pkg/pipeline`, `pkg/discovery`, `pkg/source/helm`, `cmd/libsonnet-gen/generate.go`.
- All 98 `libs/*` configs; `tasks/Makefile.libs`, `scripts/generate-all-libs.sh`, `scripts/docs.sh`, `.gitignore`.
- README, AGENTS.md, TESTING.md.
- Existing configs must be renamed and rewritten; there is no compatibility mode.
