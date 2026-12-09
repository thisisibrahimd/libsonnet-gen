## MODIFIED Requirements

### Requirement: Generate from a config file
`generate` SHALL require `--config` (`-c`), naming a `<name>.libsonnet-gen.json` file, and generate every target into `<config dir>/<output>/`, or into the config's directory for a single target without `output`. There is no default file name. It SHALL write nothing to stdout.

#### Scenario: Default config
- **WHEN** `libsonnet-gen generate --config libs/k8s/k8s.libsonnet-gen.json` runs and the file has targets `1.35` and `1.34`
- **THEN** `libs/k8s/1.35/` and `libs/k8s/1.34/` are generated

#### Scenario: No config
- **WHEN** `libsonnet-gen generate` runs without `--config`
- **THEN** it fails because `--config` is required

### Requirement: Restrict to versions
Positional arguments SHALL restrict generation to the targets whose `output` equals one of them. If any argument matches no target, the run MUST fail before generating anything with `unknown version(s) <list>; available: <sorted outputs>`.

#### Scenario: One version
- **WHEN** `libsonnet-gen generate --config libs/k8s/k8s.libsonnet-gen.json 1.35` runs
- **THEN** only `1.35` is generated

#### Scenario: Unknown version
- **WHEN** the argument `9.9` matches no target
- **THEN** the run fails with `unknown version(s) 9.9; available: …` and nothing is generated
