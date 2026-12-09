# library-manifest Specification

## Purpose

Defines `libsonnet-gen.json`, the manifest at the root of a repository. It declares every Jsonnet library the repository generates and the exact directory each one is written to.

## Requirements

### Requirement: Manifest file name
The manifest SHALL be a JSON file named `libsonnet-gen.json`. The directory holding the manifest is the project root. A single-library file, `<name>.libsonnet-gen.json`, is not a manifest.

#### Scenario: Manifest at the root
- **WHEN** the project root contains `libsonnet-gen.json`
- **THEN** that file is used as the manifest

#### Scenario: Single-library file only
- **WHEN** a directory contains `k8s.libsonnet-gen.json` and no `libsonnet-gen.json`
- **THEN** that directory has no manifest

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
Library names SHALL follow the library name rules of `<name>.libsonnet-gen.json`: start with a letter or digit and contain only letters, digits, `.`, `_` and `-`. The name is the entry's key; an entry MUST NOT set `libName`.

#### Scenario: Invalid name
- **WHEN** the manifest declares a library named `-x` or `my lib`
- **THEN** validation fails, naming the library

#### Scenario: libName key
- **WHEN** an entry sets `"libName": "x"`
- **THEN** validation fails with an unknown-field error naming the library

### Requirement: Library entries
The manifest SHALL have a `libraries` object that maps a library name to its entry. An entry SHALL have exactly the shape of a `<name>.libsonnet-gen.json` file (`type`, `description`, `prefix`, `include`, `patchDir`, `extensionDir`, `specs` or `specGenerator`) plus a required `output`, so a library moves between the two by copy and paste.

#### Scenario: Library generated from the manifest
- **WHEN** the manifest declares `"cert-manager": {"output": "lib/cert-manager", "prefix": "^io\\.cert-manager\\..*", "specGenerator": {"type": "github", "repo": "https://github.com/cert-manager/cert-manager", "crdPath": "deploy/crds"}}`
- **THEN** the library is generated as if `lib/cert-manager/cert-manager.libsonnet-gen.json` held the same settings without `output`

#### Scenario: Optional top-level keys
- **WHEN** the manifest contains a `$schema` key
- **THEN** that key is accepted and ignored

### Requirement: Parity with library files
Every library that a `<name>.libsonnet-gen.json` can describe SHALL be expressible as a manifest entry and SHALL generate byte-identical files. This includes multiple versions, version subdirectories, spec generators, Helm auth, and patch and extension directories.

#### Scenario: Existing library files
- **WHEN** each `libs/<name>/<name>.libsonnet-gen.json` in this repository becomes the manifest entry `<name>`, with `output` `libs/<name>` and its relative paths rebased onto the project root
- **THEN** every entry validates, and installing it produces the same files as `libsonnet-gen generate --config` on the original file

### Requirement: Single-version shorthand
An entry SHALL accept one source field (`crds`, `openapi`, `schema` or `helm`) directly instead of a `specs` list. It then declares one target without an `output`, generated directly into the entry's `output`. Using the shorthand together with `specs` or `specGenerator` MUST be rejected.

#### Scenario: Helm chart shorthand
- **WHEN** an entry is `"redis": {"output": "lib/redis", "type": "helm", "helm": {"chart": "oci://registry-1.docker.io/bitnamicharts/redis", "version": "20.1.0"}}`
- **THEN** `lib/redis/main.libsonnet` is generated, with no version subdirectory

#### Scenario: Shorthand mixed with specs
- **WHEN** an entry sets both `helm` and `specs`
- **THEN** validation fails with an error naming the library and both fields

### Requirement: Library outputs
Each entry MUST set `output`, the library's directory. It SHALL be relative to the project root and use `/` as the separator. It MUST stay inside the project root (`..` segments and absolute paths are rejected), MUST NOT be the project root itself, and MUST NOT equal, contain, or be contained in another library's `output`. A target's `output` is a version subdirectory inside it.

#### Scenario: Nested folder
- **WHEN** a manifest at the repository root sets `"output": "deploy/jsonnet/lib/k8s"`
- **THEN** the library is written to `<root>/deploy/jsonnet/lib/k8s`

#### Scenario: Output escapes the project
- **WHEN** an entry has `"output": "../shared/k8s"` or an absolute path
- **THEN** validation fails, naming the library and saying the output must be inside the project root

#### Scenario: Nested library outputs
- **WHEN** one library has `output` `lib/k8s` and another has `lib/k8s/extra`
- **THEN** validation fails, naming both libraries

#### Scenario: Missing directories
- **WHEN** `output` points to directories that do not exist
- **THEN** they are created when the library is installed

### Requirement: Relative input paths
Relative file paths inside an entry SHALL be resolved against the project root, just as a library file resolves them against its own directory. This covers CRD and schema files, local charts, patch and extension directories, and TLS files.

#### Scenario: Patch directory
- **WHEN** an entry with `output` `lib/k8s` sets `"patchDir": "jsonnet/patches/k8s"`
- **THEN** patches are read from `<root>/jsonnet/patches/k8s`

### Requirement: Manifest validation
The whole manifest SHALL be validated before anything is fetched or written, with the same rules as a library file plus the manifest rules. Unknown fields MUST be rejected. All problems SHALL be reported together, each one naming its library.

#### Scenario: Several invalid entries
- **WHEN** entry `a` has no `output` and entry `b` has an unknown field `crdz`
- **THEN** the command fails before any network access, listing both problems, and no files change

#### Scenario: Library file rules apply
- **WHEN** an `openapi` entry sets `prefix`, or a `helm` entry sets `"repo": "oci://ghcr.io/o"`
- **THEN** validation fails with the same message a library file gets, naming the library

#### Scenario: Empty manifest
- **WHEN** `libraries` is empty
- **THEN** the manifest is valid and `install` does nothing, apart from pruning previously installed libraries

### Requirement: Published JSON Schema
The project SHALL publish a JSON Schema (draft 2020-12) for the manifest at `schema/libsonnet-gen.schema.json`, with `$id` `https://raw.githubusercontent.com/thisisibrahimd/libsonnet-gen/main/schema/libsonnet-gen.schema.json`. It documents every field with its defaults and per-library rules. Rules that span several libraries, such as output overlap, are enforced only by libsonnet-gen.

#### Scenario: Editor completion
- **WHEN** a manifest sets `"$schema"` to the published URL
- **THEN** editors that support JSON Schema offer completion and documentation for every field

#### Scenario: Schema agrees with libsonnet-gen
- **WHEN** a corpus of valid and invalid manifests is checked, including every `libs/*/*.libsonnet-gen.json` converted to an entry
- **THEN** each manifest is accepted by the schema exactly when libsonnet-gen accepts it, apart from cross-library rules

### Requirement: No secrets in the manifest
The manifest SHALL accept credentials only by reference, through `usernameEnv` and `passwordEnv`, or through the Helm CLI's logins, just as a library file does. Fields that would hold secret values MUST NOT exist.

#### Scenario: Password field
- **WHEN** a Helm `auth` block contains `"password": "hunter2"`
- **THEN** validation fails with an unknown-field error
