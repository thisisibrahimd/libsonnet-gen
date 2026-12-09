# openapi-input Specification

## Purpose

How generic OpenAPI documents (Swagger 2.0, OAS 3.0, OAS 3.1) are read and turned into JSON Schemas, one per named schema, for the `openapi` library type.

## Requirements

### Requirement: Supported documents
A document SHALL be JSON or YAML with an object root. Schemas SHALL come from `definitions` when it has a `swagger` field, or from `components.schemas` when it has an `openapi` field. Without either it MUST fail with `not an OpenAPI document: missing "swagger" or "openapi" field`.

#### Scenario: Swagger 2.0
- **WHEN** a document has `swagger: "2.0"` and `definitions.Pet`
- **THEN** schema `Pet` is available

### Requirement: Supported versions
The version MUST start with `2.` or `3.`, else `unsupported OpenAPI version "<v>" (supported: 2.0, 3.0, 3.1)`.

#### Scenario: Unknown version
- **WHEN** a document has `openapi: "4.0.0"`
- **THEN** parsing fails with `unsupported OpenAPI version "4.0.0" (supported: 2.0, 3.0, 3.1)`

### Requirement: Several documents
Several documents SHALL be merged by schema name, a later document replacing an earlier schema of the same name. Parse errors SHALL be prefixed with the document's location.

#### Scenario: Same name twice
- **WHEN** documents `a.yaml` and `b.yaml` both define `Pet`
- **THEN** `Pet` comes from `b.yaml`

### Requirement: Conversion to JSON Schema
Schemas SHALL be converted to draft 2020-12 under `$defs` and sanitized. Refs to `#/definitions/X` and `#/components/schemas/X` SHALL be rewritten to `#/$defs/X`; external refs SHALL resolve relative to the document. OAS 3.0 `nullable` SHALL add `null`, 3.1 type arrays SHALL be kept, and Swagger `type: file` SHALL become `string`. `discriminator` is dropped.

#### Scenario: Cross-schema ref
- **WHEN** `Order.pet` is `$ref: '#/components/schemas/Pet'`
- **THEN** `Order` helpers include `Pet`'s fields under `pet`

### Requirement: Schema filter
The include filter (`--include`, or the config's `include`, where a target's value overrides the library's) SHALL be matched unanchored against schema names, which are processed in sorted order. If no schema matches it MUST fail with `no schemas found (N schemas in document, filter <re>)`.

#### Scenario: No match
- **WHEN** the filter is `^Nope$`
- **THEN** generation fails with `no schemas found`

#### Scenario: Library include
- **WHEN** an `openapi` library sets `"include": "^Pet"` and a target sets none
- **THEN** that target keeps only schemas whose names match `^Pet`
