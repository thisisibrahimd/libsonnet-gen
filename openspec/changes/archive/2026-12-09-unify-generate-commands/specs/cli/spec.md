## MODIFIED Requirements

### Requirement: Subcommands
The CLI SHALL provide the subcommand `generate`, with the type subcommands `kubernetes`, `jsonschema`, `openapi` and `helm`. The top-level `jsonschema`, `openapi` and `helm` commands are removed. The root command MUST NOT accept the removed legacy flags `--target`, `--config`, `--schema` or `--output`.

#### Scenario: Legacy flag
- **WHEN** `libsonnet-gen --target kubernetes` runs
- **THEN** it fails with `flag provided but not defined` and exits with code 1

#### Scenario: Removed command
- **WHEN** `libsonnet-gen helm --chart app` runs
- **THEN** it fails and exits with code 1

### Requirement: Logs go to stderr
All log output SHALL be written to stderr. No command SHALL write generated output to stdout; libraries are always written to directories.

#### Scenario: Library on stdout
- **WHEN** `libsonnet-gen --debug generate jsonschema --schema s.json -o lib/s` runs
- **THEN** stdout is empty and every log line is on stderr
