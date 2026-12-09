# manifest-update Specification

## Purpose

`libsonnet-gen update` moves the versions pinned in the manifest to newer upstream releases. Re-resolving floating versions (discovered versions, charts without a `version`) is `install --refresh`.

## Requirements

### Requirement: Bump pinned versions
`libsonnet-gen update [name...]` SHALL rewrite the versions pinned in the manifest for the selected libraries, or every library when no name is given (`helm.version` in shorthand entries or targets, and `specGenerator.versions`), to the newest version that matches `includeVersions` (default: stable releases), then regenerate them. It SHALL report each change as `<name>: <old> -> <new>`.

#### Scenario: Pinned chart
- **WHEN** an entry pins `"version": "20.1.0"` and `20.2.0` is the newest stable release
- **THEN** `update redis` changes the manifest to `20.2.0`, regenerates, and reports `redis: 20.1.0 -> 20.2.0`

#### Scenario: Others untouched
- **WHEN** `update redis` runs and `k8s` also pins an older version
- **THEN** `k8s` keeps its manifest values, lock entry and files

### Requirement: Floating versions are install --refresh
`update` SHALL NOT re-resolve floating versions. A library with nothing pinned in the manifest SHALL be reported as `nothing pinned; use install --refresh` and MUST NOT make the command fail.

#### Scenario: Chart without a version
- **WHEN** `redis` has no `version` and `update redis` runs
- **THEN** the manifest and lock are unchanged and `redis` is reported with a hint to run `libsonnet-gen install --refresh redis`

### Requirement: Libraries that cannot be updated
Libraries whose versions cannot be listed (static URLs, local files) SHALL be reported as not updatable and MUST NOT make the command fail.

#### Scenario: Static schema URL
- **WHEN** a `jsonschema` entry points at a fixed URL
- **THEN** `update` reports it as not updatable and exits 0 if nothing else failed

### Requirement: Unknown names
If any selected name is not in the manifest, `update` MUST fail before changing anything, naming the unknown libraries.

#### Scenario: Typo
- **WHEN** `update k9s` runs and there is no `k9s`
- **THEN** the command fails naming `k9s`

### Requirement: Failures are isolated
A library that fails to update SHALL keep its previous manifest values, lock entry and files, and the other libraries SHALL still be updated. The command SHALL then fail listing every failed library.

#### Scenario: One repository down
- **WHEN** one of two libraries' repositories is unreachable
- **THEN** the other library is updated and the command fails naming the unreachable one
