# generate-command Specification

## Purpose

`libsonnet-gen generate` builds every target of a `config.json` (any library type) into its own directory, optionally limited to some versions.

## Requirements

### Requirement: Generate from a config file
`generate` SHALL load the config file named by `--config` (`-c`), default `config.json`, and generate every target into `<outputDir>/<output>/`. It SHALL write nothing to stdout.

#### Scenario: Default config
- **WHEN** `libsonnet-gen generate` runs in a directory containing `config.json` with targets `1.35` and `1.34`
- **THEN** `<outputDir>/1.35/` and `<outputDir>/1.34/` are generated

### Requirement: Targets come from specs or discovery
The targets SHALL be the config's `specs`, or the versions discovered by its `specGenerator`. A discovery error SHALL abort the run before anything is generated, wrapped as `spec generator: <err>`.

#### Scenario: Discovery fails
- **WHEN** the GitHub API is unreachable for a `specGenerator` config
- **THEN** the run fails with `spec generator: …` and no library directory is written

### Requirement: Restrict to versions
Positional arguments SHALL restrict generation to the targets whose `output` equals one of them. If any argument matches no target, the run MUST fail before generating anything with `unknown version(s) <list>; available: <sorted outputs>`.

#### Scenario: One version
- **WHEN** `libsonnet-gen generate --config libs/k8s/config.json 1.35` runs
- **THEN** only `1.35` is generated

#### Scenario: Unknown version
- **WHEN** the argument `9.9` matches no target
- **THEN** the run fails with `unknown version(s) 9.9; available: …` and nothing is generated

### Requirement: Failures are isolated per target
Targets SHALL be generated one at a time, in order. A failing target SHALL be logged as `failed to generate version` and the remaining targets SHALL still run. If any target failed, the run SHALL fail with `<failed> of <attempted> versions failed: ` followed by one `<output>: <error>` entry per failure.

#### Scenario: One of three fails
- **WHEN** the second of three targets cannot fetch its CRDs
- **THEN** the first and third are written, and the run fails with `1 of 3 versions failed` naming the second

### Requirement: Cancellation between targets
The run SHALL check for cancellation before each target and stop with the cancellation error.

#### Scenario: Interrupted
- **WHEN** the run is cancelled while the first of two targets is generating
- **THEN** the second target is not started

### Requirement: Helm authentication flags
`generate` SHALL accept the Helm authentication flags described in the `helm-credentials` capability and apply them to every Helm target and Helm version discovery.

#### Scenario: Registry login for a Helm config
- **WHEN** `generate --username u --password-stdin` runs for a `helm` config
- **THEN** those credentials are used for the chart's repository or registry
