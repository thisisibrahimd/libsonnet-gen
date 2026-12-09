# json-schema-input Specification

## Purpose

How JSON Schema documents are loaded and compiled for the `jsonschema`, `openapi` and `helm` library types, and how schemas are reduced to the keywords the generator uses.

## Requirements

### Requirement: JSON or YAML documents
Schema documents, including those reached through `$ref`, SHALL be accepted as JSON or YAML. A document that is neither MUST fail with `document is neither valid JSON (…) nor YAML (…)`.

#### Scenario: YAML schema
- **WHEN** `--schema schema.yaml` points at a YAML document
- **THEN** it compiles like the equivalent JSON

### Requirement: Reference resolution
Local and remote `$ref`s SHALL be resolved. A local schema path SHALL be made absolute first, so relative `$ref`s resolve against the schema file. Remote documents SHALL be fetched through the remote-fetch rules. Compile errors SHALL be prefixed `compile schema <location>: `.

#### Scenario: Relative ref
- **WHEN** `schemas/root.json` references `./defs.json#/$defs/Item`
- **THEN** `schemas/defs.json` is loaded, whatever the current directory

### Requirement: Draft selection
The draft SHALL follow the document's `$schema`, and default to 2020-12 when it is absent.

#### Scenario: Draft-07 schema
- **WHEN** a schema declares `"$schema": "http://json-schema.org/draft-07/schema#"`
- **THEN** it is compiled with draft-07 rules

### Requirement: Lenient patterns
A `pattern` or `patternProperties` regex that Go's RE2 cannot compile (for example a lookahead) MUST NOT fail compilation; it SHALL be treated as matching everything.

#### Scenario: Lookahead
- **WHEN** a schema has `"pattern": "^(?!x).*$"`
- **THEN** the schema compiles

### Requirement: Sanitized schemas
Where a schema must be sanitized (OpenAPI conversion, Helm fallback), only the generator's keywords SHALL be kept: `$ref`, ids, `type`, `title`, `description`, `default`, `const`, `deprecated`, `enum`, `properties`, `$defs`/`definitions`, `patternProperties`, `additionalProperties`, `allOf`/`anyOf`/`oneOf` and `items`. Every other keyword SHALL be dropped.

#### Scenario: Format dropped
- **WHEN** a property has `"format": "email"` and `"minLength": 3`
- **THEN** both keywords are dropped and the property stays a string

### Requirement: Sanitizing values
Sanitizing SHALL keep only well-formed values: a non-object schema becomes `{}` (booleans are kept), `type: file` becomes `string`, unknown types are dropped, `nullable: true` adds `null` to the type, tuple `items` and `prefixItems` use their first schema, and `patternProperties` keys become placeholder patterns.

#### Scenario: Nullable
- **WHEN** an OpenAPI 3.0 property has `type: string` and `nullable: true`
- **THEN** its type becomes `["string", "null"]`
