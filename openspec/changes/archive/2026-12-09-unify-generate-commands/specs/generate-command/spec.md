## ADDED Requirements

### Requirement: Generate from flags
`generate kubernetes|jsonschema|openapi|helm` SHALL build one library from flags. Flag names SHALL equal the config keys they set: `--crds`, `--openapi`, `--prefix` (kubernetes, which needs exactly one of `--crds` and `--openapi`); `--schema` (jsonschema); `--openapi`, `--include` (openapi); `--chart`, `--repo`, `--version`, `--schema-mode` (helm). Relative paths SHALL be resolved against the current directory.

#### Scenario: Kubernetes from CRDs
- **WHEN** `libsonnet-gen generate kubernetes --crds widgets.crd.yaml --prefix '^com\.example\..*' -o lib/widgets` runs
- **THEN** `lib/widgets/main.libsonnet`, `gen.libsonnet` and `_gen/` are written

#### Scenario: Neither CRDs nor OpenAPI
- **WHEN** `generate kubernetes -o lib/x` runs without `--crds` or `--openapi`
- **THEN** it fails with `exactly one of --crds and --openapi is required`

### Requirement: Library flags
Every `generate <type>` SHALL require `-o/--output DIR` and accept `--name` (default: the base name of `DIR`), `--description`, `--patch-dir` and `--extension-dir`. The name MUST follow the library name rules. `generate helm` SHALL also accept the Helm authentication flags.

#### Scenario: Name from the output directory
- **WHEN** `generate jsonschema --schema s.json -o lib/golangci` runs without `--name`
- **THEN** the library is named `golangci`

### Requirement: Output directly into -o
`generate <type>` SHALL write the library directly into `DIR`, with no version subdirectory, and SHALL write nothing to stdout.

#### Scenario: Helm values library
- **WHEN** `libsonnet-gen generate helm --chart oci://ghcr.io/stefanprodan/charts/podinfo -o lib/podinfo` runs
- **THEN** `lib/podinfo/main.libsonnet` and `lib/podinfo/gen.libsonnet` are written and stdout is empty

### Requirement: Same output as a config
`generate <type>` SHALL write exactly the files, byte for byte, that `generate --config` writes for a `<name>.libsonnet-gen.json` with the same settings and a single target without `output`.

#### Scenario: Parity
- **WHEN** `generate openapi --openapi petstore.yaml --include '^Pet' -o a/lib` and `generate --config b/lib.libsonnet-gen.json` (same settings, one target, no output) run
- **THEN** `a/lib/` and `b/` hold identical library files

### Requirement: Generate needs a config or a type
`generate` without `--config` and without a type MUST fail with `--config is required (or use generate kubernetes|jsonschema|openapi|helm)`.

#### Scenario: Bare generate
- **WHEN** `libsonnet-gen generate` runs
- **THEN** it fails naming both forms
