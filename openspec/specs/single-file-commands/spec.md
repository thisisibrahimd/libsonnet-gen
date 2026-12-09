# single-file-commands Specification

## Purpose

The `jsonschema`, `openapi` and `helm` commands generate one helper library file directly from a source, without a `config.json`.

## Requirements

### Requirement: jsonschema command
`libsonnet-gen jsonschema` SHALL require `--schema` (`-s`), a file path or URL, and generate a helper library from that JSON Schema.

#### Scenario: Schema from a URL
- **WHEN** `libsonnet-gen jsonschema --schema https://json.schemastore.org/golangci-lint.json -o golangci.libsonnet` runs
- **THEN** `golangci.libsonnet` holds the helper library

### Requirement: openapi command
`libsonnet-gen openapi` SHALL require at least one `--spec` (repeatable, path or URL) and generate one library with an entry per schema. `--include` SHALL filter schema names by an unanchored regex. An invalid regex MUST fail with `invalid schema filter: <err>`.

#### Scenario: Filtered schemas
- **WHEN** `libsonnet-gen openapi --spec petstore.yaml --include '^(Pet|Order)$'` runs
- **THEN** the library has entries `Pet` and `Order` only

#### Scenario: Bad regex
- **WHEN** `--include '('` is given
- **THEN** the command fails with `invalid schema filter: …`

### Requirement: helm command
`libsonnet-gen helm` SHALL require `--chart` and accept `--repo`, `--chart-version` (empty means newest stable) and `--schema-mode` (`auto` default, `schema`, `infer`, `merge`), plus the Helm authentication flags. It SHALL generate a values helper library for the chart.

#### Scenario: OCI chart
- **WHEN** `libsonnet-gen helm --chart oci://ghcr.io/stefanprodan/charts/podinfo` runs
- **THEN** a values library for the newest stable podinfo chart is printed

#### Scenario: Invalid schema mode
- **WHEN** `--schema-mode guess` is given
- **THEN** the command fails naming the allowed values

### Requirement: Output destination
`-o` (`--output`) SHALL name the output file. When it is empty or `-`, the library SHALL be printed to stdout. Otherwise the file SHALL be written atomically, creating parent directories.

#### Scenario: Nested output path
- **WHEN** `-o sub/lib.libsonnet` is given and `sub/` does not exist
- **THEN** `sub/` is created and `sub/lib.libsonnet` holds the library

#### Scenario: Stdout
- **WHEN** `-o -` is given
- **THEN** the library is printed to stdout and no file is written

### Requirement: Output is formatted Jsonnet
The generated library SHALL be formatted with the go-jsonnet formatter. If the generated code is not valid Jsonnet, the command MUST fail with `generated invalid jsonnet (please report this as a bug): <err>`.

#### Scenario: Valid output
- **WHEN** any single-file command succeeds
- **THEN** running the go-jsonnet formatter on the output changes nothing
