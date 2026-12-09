# Spec Delta

## Purpose

`libsonnet-gen update` moves libraries to newer upstream versions: floating versions through the lock, and with `--bump` the versions pinned in the manifest.

## ADDED Requirements

### Requirement: Refresh floating versions
`libsonnet-gen update [name...]` SHALL re-resolve the floating versions of the selected libraries, or of every library when no name is given: discovered spec-generator versions and Helm charts without a `version`. It SHALL regenerate them and rewrite their lock entries. Libraries not selected SHALL keep their pinned versions.

#### Scenario: New chart release
- **WHEN** `redis` has no `version`, the lock pins `20.1.0`, and `20.2.0` is released
- **THEN** `libsonnet-gen update redis` generates `20.2.0` and the lock records it

#### Scenario: Others untouched
- **WHEN** `update redis` runs and `k8s` also has a newer discovered version
- **THEN** `k8s` keeps its pinned versions

### Requirement: Bump pinned versions
With `--bump`, `update` SHALL also rewrite versions pinned in the manifest (`helm.version` in shorthand entries or targets, and `specGenerator.versions`) to the newest version that matches `includeVersions` (default: stable releases), then regenerate. It SHALL report each change as `<name>: <old> -> <new>`.

#### Scenario: Pinned chart
- **WHEN** an entry pins `"version": "20.1.0"` and `20.2.0` is the newest stable release
- **THEN** `update --bump` changes the manifest to `20.2.0`, regenerates, and reports `redis: 20.1.0 -> 20.2.0`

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
