## MODIFIED Requirements

### Requirement: One directory per target
Each target SHALL be written to `<config dir>/<output>/`, or to the config's directory when a single target has no `output`. The directory contains `gen.libsonnet` (the generated code, or its index), `main.libsonnet` (the entry point), `_gen/` for Kubernetes libraries, `_custom/` for patches and `extensions/` for extensions.

#### Scenario: Versioned directories
- **WHEN** a config has targets `1.35` and `1.34`
- **THEN** `1.35/main.libsonnet` and `1.34/main.libsonnet` exist side by side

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
