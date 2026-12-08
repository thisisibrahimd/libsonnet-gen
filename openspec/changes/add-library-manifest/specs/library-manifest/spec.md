# Spec Delta

## Purpose

Defines `libsonnet-gen.json`, the manifest at the root of a repository. It declares every Jsonnet library the repository generates and the exact directory each one is written to.

## ADDED Requirements

### Requirement: Manifest file names
The manifest SHALL be a JSON file named `libsonnet-gen.json` or `.libsonnet-gen.json`. A directory MUST NOT contain both. The directory holding the manifest is the project root.

#### Scenario: Visible manifest
- **WHEN** the project root contains `libsonnet-gen.json`
- **THEN** that file is used as the manifest

#### Scenario: Hidden manifest
- **WHEN** the project root contains `.libsonnet-gen.json` and no `libsonnet-gen.json`
- **THEN** `.libsonnet-gen.json` is used as the manifest

#### Scenario: Both names present
- **WHEN** a directory contains both `libsonnet-gen.json` and `.libsonnet-gen.json`
- **THEN** the command fails with an error naming both files, and nothing is generated

### Requirement: Manifest discovery
Commands that read the manifest SHALL search for it in the current directory and then in each parent directory, using the first directory that has one. A `--manifest <file>` flag SHALL override the search.

#### Scenario: Run from a subdirectory
- **WHEN** `libsonnet-gen install` runs in `<root>/environments/prod` and only `<root>` contains a manifest
- **THEN** `<root>/libsonnet-gen.json` is used and `<root>` is the project root

#### Scenario: Explicit manifest
- **WHEN** `libsonnet-gen install --manifest ci/libsonnet-gen.json` runs
- **THEN** that file is used, its directory is the project root, and no search happens

#### Scenario: No manifest
- **WHEN** no manifest exists in the current directory or any parent directory
- **THEN** the command fails with an error that suggests `libsonnet-gen init`

### Requirement: Library names
Library names SHALL start with a letter or digit and contain only letters, digits, `.`, `_` and `-`, so that they can be used as command-line arguments and lock keys.

#### Scenario: Invalid name
- **WHEN** the manifest declares a library named `-x` or `my lib`
- **THEN** validation fails, naming the library

### Requirement: Library entries
The manifest SHALL have a `libraries` object that maps a library name to its entry. An entry accepts every library setting of `config.json`: `type`, `description`, `specs`, `specGenerator`, and the target fields. `path` replaces `outputDir`, and the library name is used as `libName` unless the entry sets `libName`.

#### Scenario: Library generated from the manifest
- **WHEN** the manifest declares `"cert-manager": {"path": "lib/cert-manager", "specGenerator": {"type": "github", "repo": "https://github.com/cert-manager/cert-manager", "crdPath": "deploy/crds"}}`
- **THEN** the library is generated as if a `config.json` with `libName` `cert-manager` and those settings were placed in `lib/cert-manager`

#### Scenario: Name used as libName
- **WHEN** an entry named `k8s` does not set `libName`
- **THEN** the generated library's `libName` is `k8s`

#### Scenario: Optional top-level keys
- **WHEN** the manifest contains a `$schema` key
- **THEN** that key is accepted and ignored

### Requirement: Parity with config.json
Every library that a `config.json` can describe SHALL be expressible as a manifest entry and SHALL generate byte-identical files. This includes multiple versions, version subdirectories, spec generators, Helm auth, and patch and extension directories.

#### Scenario: Existing library configs
- **WHEN** each `libs/*/config.json` in this repository is converted to a manifest entry, with `path` set to its library directory
- **THEN** every entry validates, and installing it produces the same files as `libsonnet-gen generate --config` on the original config

### Requirement: Single-version shorthand
An entry SHALL accept target fields (`helm`, `schema`, `openapi`, `crds`, `prefix`, `patchDir`, `extensionDir`) directly instead of a `specs` list. It then declares one version generated directly into `path`. Using the shorthand together with `specs` or `specGenerator` MUST be rejected.

#### Scenario: Helm chart shorthand
- **WHEN** an entry is `"redis": {"path": "lib/redis", "type": "helm", "helm": {"chart": "redis", "repo": "oci://registry-1.docker.io/bitnamicharts", "version": "20.1.0"}}`
- **THEN** `lib/redis/main.libsonnet` is generated, with no version subdirectory

#### Scenario: Shorthand mixed with specs
- **WHEN** an entry sets both `helm` and `specs`
- **THEN** validation fails with an error naming the library and both fields

### Requirement: Library paths
Each entry MUST set `path`. Paths SHALL be relative to the project root and use `/` as the separator. A path MUST stay inside the project root, MUST NOT be the project root itself, and MUST NOT equal, contain, or be contained in another library's path.

#### Scenario: Path escapes the project
- **WHEN** an entry has `"path": "../shared/k8s"` or an absolute path
- **THEN** validation fails, naming the library and saying the path must be inside the project root

#### Scenario: Nested library paths
- **WHEN** one library has `path` `lib/k8s` and another has `lib/k8s/extra`
- **THEN** validation fails, naming both libraries

#### Scenario: Missing directories
- **WHEN** `path` points to directories that do not exist
- **THEN** they are created when the library is installed

### Requirement: Relative input paths
Relative file paths inside an entry SHALL be resolved against the project root, not the library's `path` or the current directory. This covers CRD and schema files, local charts, patch and extension directories, and TLS files.

#### Scenario: Patch directory
- **WHEN** an entry at `path` `lib/k8s` sets `"patchDir": "jsonnet/patches/k8s"`
- **THEN** patches are read from `<root>/jsonnet/patches/k8s`

### Requirement: Manifest validation
The whole manifest SHALL be validated before anything is fetched or written. Unknown fields MUST be rejected. All problems SHALL be reported together, each one naming its library.

#### Scenario: Several invalid entries
- **WHEN** entry `a` has no `path` and entry `b` has an unknown field `crdz`
- **THEN** the command fails before any network access, listing both problems, and no files change

#### Scenario: Empty manifest
- **WHEN** `libraries` is empty
- **THEN** the manifest is valid and `install` does nothing, apart from pruning previously installed libraries

### Requirement: Published JSON Schema
The project SHALL publish a JSON Schema (draft 2020-12) for the manifest at `schema/libsonnet-gen.schema.json`, with `$id` `https://raw.githubusercontent.com/thisisibrahimd/libsonnet-gen/main/schema/libsonnet-gen.schema.json`. It documents every field with its defaults and per-library rules. Rules that span several libraries, such as path overlap, are enforced only by libsonnet-gen.

#### Scenario: Editor completion
- **WHEN** a manifest sets `"$schema"` to the published URL
- **THEN** editors that support JSON Schema offer completion and documentation for every field

#### Scenario: Schema agrees with libsonnet-gen
- **WHEN** a corpus of valid and invalid manifests is checked, including every `libs/*/config.json` converted to an entry
- **THEN** each manifest is accepted by the schema exactly when libsonnet-gen accepts it, apart from cross-library rules

### Requirement: No secrets in the manifest
The manifest SHALL accept credentials only by reference, through `usernameEnv` and `passwordEnv`, or through the Helm CLI's logins, just as `config.json` does. Fields that would hold secret values MUST NOT exist.

#### Scenario: Password field
- **WHEN** a Helm `auth` block contains `"password": "hunter2"`
- **THEN** validation fails with an unknown-field error
