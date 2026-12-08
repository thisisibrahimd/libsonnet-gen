# Spec Delta

## Purpose

`libsonnet-gen init` starts a project. It writes a default manifest so that a repository can declare its libraries and run `libsonnet-gen install`.

## ADDED Requirements

### Requirement: Create a default manifest
`libsonnet-gen init` SHALL write `libsonnet-gen.json` in the current directory. The file is a minimal valid manifest, formatted the same way every time: a `$schema` key pointing to the published JSON Schema, and an empty `libraries` object. The command SHALL then print a next step showing how to declare a library and run `install`.

#### Scenario: New project
- **WHEN** `libsonnet-gen init` runs in a directory without a manifest
- **THEN** `libsonnet-gen.json` is created containing `$schema` (the published schema URL) and an empty `libraries` object, pretty-printed and ending with a newline, and validating it reports no errors

#### Scenario: Output is stable
- **WHEN** `init` runs in two different empty directories
- **THEN** the two manifests are byte-identical

### Requirement: Hidden manifest option
`libsonnet-gen init --hidden` SHALL write `.libsonnet-gen.json` instead.

#### Scenario: Hidden file
- **WHEN** `libsonnet-gen init --hidden` runs in a directory without a manifest
- **THEN** `.libsonnet-gen.json` is created, and `libsonnet-gen.json` is not

### Requirement: Never overwrite a manifest
`init` MUST NOT modify or replace an existing manifest under either name. It fails instead, and exits non-zero.

#### Scenario: Manifest exists
- **WHEN** `libsonnet-gen init` runs in a directory that already contains `libsonnet-gen.json` or `.libsonnet-gen.json`
- **THEN** the command fails with an error naming the existing file, and the file is unchanged

#### Scenario: Manifest in a parent directory
- **WHEN** `libsonnet-gen init` runs in a subdirectory of a project that has a manifest
- **THEN** a new manifest is created in the current directory, and a warning names the parent manifest, because `install` run here will now use the new one
