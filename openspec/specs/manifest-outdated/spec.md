# manifest-outdated Specification

## Purpose

`libsonnet-gen outdated` reports, read-only, which libraries are behind their upstream sources.

## Requirements

### Requirement: Read-only report
`libsonnet-gen outdated [name...]` SHALL list each selected library (every library when no name is given) with its current version, the newest available version and a status. It MUST NOT write the manifest, the lock or any library file.

#### Scenario: Nothing written
- **WHEN** `outdated` runs
- **THEN** no file in the project changes

### Requirement: Current and latest versions
The current version SHALL come from the lock, else from the manifest pin. The latest version SHALL be the newest version listed upstream (GitHub tags in API order, or chart versions sorted newest first) that matches `includeVersions`, default stable releases. For spec generators, newer versions not generated yet SHALL be listed as `missing`.

#### Scenario: Behind upstream
- **WHEN** the lock pins `redis` at `20.1.0` and `20.2.0` is the newest stable release
- **THEN** the row shows `redis  20.1.0  20.2.0  outdated`

### Requirement: Statuses
Each row SHALL have status `up-to-date`, `outdated`, `missing`, `not-updatable` (static URLs, local files) or `error`. A listing failure SHALL mark only that library's row `error` and be logged on stderr.

#### Scenario: Registry down
- **WHEN** one library's registry is unreachable
- **THEN** its row has status `error` and the other rows are still reported

### Requirement: Output formats
The report SHALL be a table on stdout by default, and with `--json` an array of `{name, current, latest, status, error}` objects sorted by name. Logs SHALL stay on stderr.

#### Scenario: Machine-readable
- **WHEN** `outdated --json` runs
- **THEN** stdout is a single JSON array

### Requirement: Exit code
`outdated` SHALL exit 0 by default. With `--exit-code` it SHALL exit 1 when any row is `outdated`, `missing` or `error`.

#### Scenario: CI check
- **WHEN** `outdated --exit-code` runs and one library is outdated
- **THEN** the exit code is 1
