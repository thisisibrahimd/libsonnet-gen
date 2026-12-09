# manifest-remove Specification

## Purpose

`libsonnet-gen remove` removes libraries from the manifest, their lock entries and their generated files.

## Requirements

### Requirement: Remove libraries
`libsonnet-gen remove <name>...` SHALL remove the named entries from the manifest and the lock, and delete their generated files with the same prune rules as `install`: generator-owned entries only, then directories left empty. User files MUST be kept.

#### Scenario: Remove one library
- **WHEN** `libsonnet-gen remove redis` runs
- **THEN** the `redis` entry is gone from the manifest and lock, and `lib/redis` no longer has generated files

#### Scenario: User file kept
- **WHEN** `lib/redis/README.md` was written by the user
- **THEN** it and its directory remain after `remove redis`

### Requirement: Unknown names
If any name is not in the manifest, `remove` MUST fail before changing anything, naming the unknown libraries.

#### Scenario: Typo
- **WHEN** `libsonnet-gen remove redis k9s` runs and there is no `k9s`
- **THEN** the command fails naming `k9s`, and `redis` is not removed

### Requirement: Keep files
With `--keep-files`, `remove` SHALL remove only the manifest and lock entries and leave every file on disk.

#### Scenario: Stop managing a library
- **WHEN** `libsonnet-gen remove redis --keep-files` runs
- **THEN** `lib/redis` is unchanged and `install` no longer touches it
