## REMOVED Requirements

### Requirement: jsonschema command
**Reason**: Every type generates a library directory now; the single-file commands are replaced by `generate <type>`.
**Migration**: `libsonnet-gen jsonschema --schema S -o lib.libsonnet` becomes `libsonnet-gen generate jsonschema --schema S -o lib/` and the library is imported as `lib/main.libsonnet`.

### Requirement: openapi command
**Reason**: Replaced by `generate openapi`.
**Migration**: Use `generate openapi --openapi DOC [--include RE] -o DIR`; `--spec` is now `--openapi`.

### Requirement: helm command
**Reason**: Replaced by `generate helm`.
**Migration**: Use `generate helm --chart C [--repo R] [--version V] -o DIR`; `--chart-version` is now `--version`.

### Requirement: Output destination
**Reason**: Libraries are always directories; nothing is printed to stdout.
**Migration**: Pass `-o DIR` and import `DIR/main.libsonnet`.

### Requirement: Output is formatted Jsonnet
**Reason**: Covered by the `library-writer` requirement "Validate before writing", which formats every file of a library.
**Migration**: None.
