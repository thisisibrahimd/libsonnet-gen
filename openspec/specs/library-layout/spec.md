# library-layout Specification

## Purpose

The directory layout of a generated library version and how custom patches and extensions are added to it.

## Requirements

### Requirement: One directory per target
Each target SHALL be written to `<config dir>/<output>/`, or to the config's directory when a single target has no `output`. The directory contains `gen.libsonnet` (the generated code, or its index), `main.libsonnet` (the entry point), `_gen/` for Kubernetes libraries, `_custom/` for patches and `extensions/` for extensions.

#### Scenario: Versioned directories
- **WHEN** a config has targets `1.35` and `1.34`
- **THEN** `1.35/main.libsonnet` and `1.34/main.libsonnet` exist side by side

### Requirement: Generator-owned entries
The generator SHALL own exactly `gen.libsonnet`, `main.libsonnet`, `_gen`, `_custom` and `extensions` in a version directory. Anything else there belongs to the user.

#### Scenario: User README
- **WHEN** a version directory contains `README.md`
- **THEN** the generator never writes or deletes it

### Requirement: Entry point
`main.libsonnet` SHALL be `(import 'gen.libsonnet')`, followed by `+ (import '_custom/<path>')` for each patch, sorted by path.

#### Scenario: With patches
- **WHEN** patches `core/apps.libsonnet` and `core/batch.libsonnet` are configured
- **THEN** `main.libsonnet` imports `gen.libsonnet`, then `_custom/core/apps.libsonnet`, then `_custom/core/batch.libsonnet`

### Requirement: Custom patches
Every `*.libsonnet` file under the library's `patchDir`, recursively, SHALL be copied to `_custom/<relative path>` in every target and merged into `main.libsonnet`. Other files SHALL be ignored.

#### Scenario: Patch directory
- **WHEN** `patchDir` is `custom/core` and contains `apps.libsonnet` and `notes.md`
- **THEN** only `_custom/apps.libsonnet` is written

#### Scenario: Every version patched
- **WHEN** a library with targets `1.35` and `1.34` sets `patchDir`
- **THEN** both `1.35/main.libsonnet` and `1.34/main.libsonnet` import the patches

### Requirement: Extensions
Every `*.libsonnet` file under the library's `extensionDir`, recursively, SHALL be copied to `extensions/<relative path>` in every target and MUST NOT be imported by `main.libsonnet`; users import them explicitly.

#### Scenario: Opt-in extension
- **WHEN** `extensionDir` contains `helpers.libsonnet`
- **THEN** `extensions/helpers.libsonnet` exists and `main.libsonnet` does not import it

### Requirement: Patch and extension directory errors
A `patchDir` or `extensionDir` that is missing or unreadable MUST fail with `custom patches: …` or `extensions: …`, and one that is not a directory with `<dir> is not a directory`. A directory with no `.libsonnet` files SHALL log the warning `no .libsonnet files found` and continue.

#### Scenario: Missing patch directory
- **WHEN** `patchDir` names a directory that does not exist
- **THEN** that target fails with `custom patches: …`
