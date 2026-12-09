# cli Specification

## Purpose

The `libsonnet-gen` root command: global flags, version reporting, logging, exit codes and signal handling shared by every subcommand.

## Requirements

### Requirement: Subcommands
The CLI SHALL provide the subcommand `generate`, with the type subcommands `kubernetes`, `jsonschema`, `openapi` and `helm`. The top-level `jsonschema`, `openapi` and `helm` commands are removed. The root command MUST NOT accept the removed legacy flags `--target`, `--config`, `--schema` or `--output`.

#### Scenario: Legacy flag
- **WHEN** `libsonnet-gen --target kubernetes` runs
- **THEN** it fails with `flag provided but not defined` and exits with code 1

#### Scenario: Removed command
- **WHEN** `libsonnet-gen helm --chart app` runs
- **THEN** it fails and exits with code 1

### Requirement: Version
`libsonnet-gen --version` SHALL print the version injected at build time. Without one it SHALL print the Go module version (for `go install` builds), and otherwise `dev`.

#### Scenario: Release build
- **WHEN** a release binary built with version `v0.5.0` runs `--version`
- **THEN** it prints `v0.5.0`

#### Scenario: Local build
- **WHEN** a binary built with `go build` from a checkout runs `--version`
- **THEN** it prints `dev`

### Requirement: Logs go to stderr
All log output SHALL be written to stderr. No command SHALL write generated output to stdout; libraries are always written to directories.

#### Scenario: Library on stdout
- **WHEN** `libsonnet-gen --debug generate jsonschema --schema s.json -o lib/s` runs
- **THEN** stdout is empty and every log line is on stderr

### Requirement: Log level
The log level SHALL be Info, or Debug when `--debug` is given or the environment variable `LIBSONNET_GEN_DEBUG` is true.

#### Scenario: Debug from environment
- **WHEN** `LIBSONNET_GEN_DEBUG=true` is set
- **THEN** debug records are logged

### Requirement: Log format
`--log-format` SHALL accept `text` (default) or `json`. Any other value MUST fail with `invalid value "<v>", must be one of text, json`.

#### Scenario: Invalid format
- **WHEN** `--log-format yaml` is given
- **THEN** the command fails with `invalid value "yaml", must be one of text, json`

### Requirement: Text logs
Text logs SHALL be human-readable records with a `15:04:05` timestamp and a level prefix. A multi-error attribute SHALL be printed as a numbered list, nested and indented. Stack traces, limited to this module's frames, SHALL be printed only with `--debug`.

#### Scenario: Multi-error in text
- **WHEN** two versions fail and the log format is `text`
- **THEN** the error is printed as a message followed by a numbered list, one failure per line

#### Scenario: Trace without debug
- **WHEN** an error with a stack trace is logged in `text` format without `--debug`
- **THEN** no stack frames are printed

### Requirement: JSON logs
JSON logs SHALL be one slog JSON record per line. An error attribute SHALL become an object with `msg`, plus `errors` for a multi-error and `trace` for an error that carries a stack trace, at every log level.

#### Scenario: Error record
- **WHEN** a run fails with `--log-format json`
- **THEN** stderr has a JSON record whose `error` attribute has `msg` and, for a stack-carrying error, `trace`

### Requirement: Exit codes
A successful run SHALL exit with code 0. Any error, including flag errors, SHALL be logged once as `libsonnet-gen failed` with the error, and the process SHALL exit with code 1.

#### Scenario: Failure
- **WHEN** a command returns an error
- **THEN** stderr has one `libsonnet-gen failed` record and the exit code is 1

### Requirement: Cancellation
SIGINT and SIGTERM SHALL cancel the run's context so that in-flight work stops at its next cancellation point.

#### Scenario: Ctrl-C during generate
- **WHEN** the user presses Ctrl-C while `generate` is fetching sources
- **THEN** the run stops with a cancellation error and exits with code 1
