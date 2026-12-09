# manifest-validate Specification

## Purpose

`libsonnet-gen validate` checks that a manifest is correct without generating, fetching or writing anything. It is fast enough for editors, pre-commit hooks and CI.

## Requirements

### Requirement: Validate the manifest
`libsonnet-gen validate` SHALL find the manifest the same way `install` does, or take `--manifest <file>`. It SHALL apply every rule of the manifest format and exit 0 when the manifest is valid. Otherwise it exits non-zero.

#### Scenario: Valid manifest
- **WHEN** `libsonnet-gen validate` runs in a project whose manifest is valid
- **THEN** it exits 0 and logs that the manifest is valid, with the number of libraries

#### Scenario: Invalid manifest
- **WHEN** the manifest has an entry without `output`
- **THEN** it exits non-zero and reports the problem

#### Scenario: Explicit file
- **WHEN** `libsonnet-gen validate --manifest other/libsonnet-gen.json` runs
- **THEN** that file is validated, and relative paths in it are resolved against its directory

#### Scenario: No manifest
- **WHEN** no manifest can be found
- **THEN** it exits non-zero with an error that suggests `libsonnet-gen init`

### Requirement: Same rules as install
`validate` SHALL accept a manifest exactly when `install` would accept it before doing any work. This covers JSON syntax, unknown fields, per-library rules, cross-library rules (output overlap, names) and regular expressions that must compile. No rule MAY exist in only one of the two commands.

#### Scenario: Cross-library rule
- **WHEN** two libraries have overlapping outputs
- **THEN** `validate` fails, naming both libraries, just as `install` would

#### Scenario: Invalid regular expression
- **WHEN** a `prefix` is `((`
- **THEN** `validate` fails, naming the library, the field and the regex error

### Requirement: Report every problem
`validate` SHALL report all problems in one run. Each problem SHALL give its location as a JSON path into the manifest (for example `libraries.redis.helm.auth.usernameEnv`). JSON syntax errors SHALL give the line and column.

#### Scenario: Several problems
- **WHEN** one library has an unknown field and another has `output` `../x`
- **THEN** both problems are reported, each with its JSON path, in one run

#### Scenario: Syntax error
- **WHEN** the manifest has a trailing comma on line 12
- **THEN** the error names the file and gives line 12 and the column

### Requirement: Local references exist
`validate` SHALL check that every local path the manifest references exists and has the expected kind: CRD and schema files, OpenAPI documents, local charts (file or directory), `patchDir` and `extensionDir` (directories), and TLS files. Remote URLs and `oci://` references SHALL NOT be fetched.

#### Scenario: Missing patch directory
- **WHEN** an entry sets `"patchDir": "jsonnet/patches/k8s"` and that directory does not exist
- **THEN** `validate` fails, naming the library, the field and the resolved path

#### Scenario: Remote sources
- **WHEN** a library only uses `https://` and `oci://` sources
- **THEN** `validate` makes no network requests, and those sources are not reported as problems

### Requirement: Read-only and offline
`validate` MUST NOT write, create or delete any file, including the lock file, and MUST NOT make network requests or read credentials.

#### Scenario: Validate in a read-only checkout
- **WHEN** `validate` runs in a directory the user cannot write to, with no network
- **THEN** it gives the same result as in a writable, online checkout

### Requirement: Machine-readable result
With `--log-format json`, `validate` SHALL log each problem as one structured record with fields `path` (the JSON path), `library` and `msg`, so editors and CI can annotate the manifest.

#### Scenario: CI annotations
- **WHEN** `libsonnet-gen --log-format json validate` runs on a manifest with two problems
- **THEN** stderr contains two JSON records with `path`, `library` and `msg`, and the command exits non-zero
