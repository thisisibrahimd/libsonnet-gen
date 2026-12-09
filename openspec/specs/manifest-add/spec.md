# manifest-add Specification

## Purpose

`libsonnet-gen add` adds a library to the manifest from a source, inferring its type, and installs it.

## Requirements

### Requirement: Add a library
`libsonnet-gen add <name> <source>` SHALL add an entry named `<name>` to the manifest, with `output` from `-o/--output` (default `lib/<name>`), and then install that library. The manifest SHALL be found like `install` finds it, including `--manifest`.

#### Scenario: Helm chart from OCI
- **WHEN** `libsonnet-gen add podinfo oci://ghcr.io/stefanprodan/charts/podinfo` runs
- **THEN** the manifest gains entry `podinfo` of type `helm` with chart `oci://ghcr.io/stefanprodan/charts/podinfo` and output `lib/podinfo`, and `lib/podinfo/main.libsonnet` is generated

### Requirement: Infer Helm sources
A source starting with `oci://` SHALL become a `helm` entry whose `chart` is that full reference. Any source given with `--repo` (an http(s) repository or a name added with `helm repo add`; never `oci://`) SHALL become a `helm` entry with that chart name and repo. A local directory containing `Chart.yaml`, or a file ending in `.tgz`, SHALL become a `helm` entry with a local chart.

#### Scenario: Classic repository
- **WHEN** `libsonnet-gen add cert-manager-values cert-manager --repo https://charts.jetstack.io` runs
- **THEN** the entry is `helm` with `chart` `cert-manager` and that `repo`

### Requirement: Infer GitHub CRD sources
A `github.com/<owner>/<repo>` URL SHALL become a `kubernetes` entry with a `github` spec generator, and `--crd-path` MUST be given. Without `--prefix`, the library-level `prefix` SHALL be derived from the API groups of the CRDs found at the newest matching tag.

#### Scenario: Derived prefix
- **WHEN** `libsonnet-gen add cert-manager https://github.com/cert-manager/cert-manager --crd-path deploy/crds` runs and the CRDs are in group `cert-manager.io`
- **THEN** the entry has `"prefix": "^io\\.cert-manager\\..*"` next to its spec generator

#### Scenario: Missing CRD path
- **WHEN** a GitHub URL is added without `--crd-path`
- **THEN** the command fails asking for `--crd-path` and the manifest is unchanged

### Requirement: Infer documents by probing
Any other URL or file SHALL be fetched once and probed: a document with a `swagger` or `openapi` field SHALL become `openapi`; YAML containing `kind: CustomResourceDefinition` SHALL become `kubernetes` with `crds`; any other JSON or YAML SHALL become `jsonschema`. A source that cannot be fetched or parsed MUST fail with a message suggesting `--type`.

#### Scenario: OpenAPI document
- **WHEN** the source is a URL to a document with `openapi: 3.0.3`
- **THEN** the entry is `openapi` with that document

#### Scenario: Unparseable source
- **WHEN** the source is an HTML page
- **THEN** the command fails suggesting `--type`, and the manifest is unchanged

### Requirement: Explicit type and fields
`--type` SHALL skip inference. `add` SHALL take the flags of `generate <type>` for the resulting type, with the same names, which equal the entry keys they set (`--prefix`, `--include`, `--repo`, `--version`, `--schema-mode`, `--description`, `--patch-dir`, `--extension-dir`), plus `--crd-path`, `--username-env` and `--password-env`. A flag that does not apply to the resulting type MUST fail.

#### Scenario: Flag for another type
- **WHEN** `--schema-mode infer` is given for a source inferred as `openapi`
- **THEN** the command fails naming the flag and the type

### Requirement: Validate before writing
The new entry SHALL be validated with the same rules as `validate`, together with the existing entries, before the manifest is written. A duplicate name or an overlapping output MUST be rejected, and on any error the manifest MUST be left unchanged.

#### Scenario: Duplicate name
- **WHEN** an entry named `k8s` already exists and `add k8s …` runs
- **THEN** the command fails and the manifest is unchanged

#### Scenario: Overlapping output
- **WHEN** `-o lib/k8s/extra` is given and `k8s` uses `lib/k8s`
- **THEN** the command fails naming both libraries

### Requirement: Install after adding
After the manifest is written, `add` SHALL install the new library, unless `--no-install` is given. If the install fails, the entry SHALL stay in the manifest and the error SHALL say so and suggest `libsonnet-gen install <name>`.

#### Scenario: Offline add
- **WHEN** `add … --no-install` runs
- **THEN** only the manifest changes; no library files or lock entries are written

#### Scenario: Install fails
- **WHEN** the entry is written but its chart cannot be downloaded
- **THEN** the command fails, the entry remains, and the error suggests `libsonnet-gen install <name>`

### Requirement: Dry run
`--dry-run` SHALL print the inferred entry as JSON to stdout and write nothing.

#### Scenario: Preview
- **WHEN** `add podinfo oci://ghcr.io/stefanprodan/charts/podinfo --dry-run` runs
- **THEN** the entry is printed and neither the manifest nor the lock changes
