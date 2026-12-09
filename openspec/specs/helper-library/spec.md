# helper-library Specification

## Purpose

The shape of the single-file library generated for the `jsonschema`, `openapi` and `helm` types: helper functions for building values that match a JSON Schema.

## Requirements

### Requirement: Single file
These types SHALL generate one `gen.libsonnet` with no `_gen/` tree, no docsonnet import, no constructors and no `apiVersion`/`kind`.

#### Scenario: jsonschema target
- **WHEN** a `jsonschema` target is generated
- **THEN** its directory has `gen.libsonnet` and `main.libsonnet` only (plus patches and extensions)

### Requirement: Root helpers
For `jsonschema` and `helm`, the library root SHALL hold helpers for the root schema's properties. Definitions (`$defs`, `definitions`) SHALL appear only where referenced.

#### Scenario: Helm values
- **WHEN** a chart has `replicaCount` in its values
- **THEN** the library has `withReplicaCount(replicaCount)`

### Requirement: OpenAPI collection
For `openapi`, the library SHALL have one field per selected schema, keyed by its original name, with the schema's helpers inside and its description as a comment. Schemas without properties SHALL be skipped.

#### Scenario: Petstore
- **WHEN** the petstore document is generated
- **THEN** `lib.Pet.withName('x')` yields `{ name: 'x' }`

### Requirement: Helpers by kind of property
Scalars SHALL get `withX`. Objects with properties SHALL get `withX`, `withXMixin` and a nested namespace `x` with full-path helpers. Free-form maps (no properties, `additionalProperties` not false, or `patternProperties`) SHALL get `withX` and `withXMixin`. Arrays SHALL get the array helpers of the `field-helpers` capability.

#### Scenario: Nested object
- **WHEN** a schema has `server.tls.enabled`
- **THEN** `lib.server.tls.withEnabled(true)` yields `{ server+: { tls+: { enabled: true } } }`

### Requirement: Schema composition
`$ref`, `$dynamicRef` and `$recursiveRef` SHALL be followed. `allOf` SHALL be merged. `anyOf`, `oneOf`, `then` and `else` SHALL be merged as a union of their alternatives. A schema's own values SHALL win over referenced ones.

#### Scenario: oneOf
- **WHEN** a property is `oneOf` a string or an object with property `c`
- **THEN** both `withOne('plain')` and `one.withC('c')` exist

### Requirement: Type inference
`null` SHALL be ignored in type lists, and `integer` dropped when `number` is present. An untyped schema SHALL be an object when it has properties or a map, an array when it has items, and otherwise typed by its enum values.

#### Scenario: Nullable object
- **WHEN** a property has `type: ["null", "object"]` and properties
- **THEN** it gets object helpers

### Requirement: Documentation comments
Each helper SHALL be preceded by `//` comments: the description (`Title: Description` when the title is not already in it), `**Deprecated**` when deprecated, ``Allowed values: …`` for enum or const, and ``Default: …``, separated by blank comment lines; values truncated to 120 characters. `required` SHALL have no effect and no default SHALL ever be applied.

#### Scenario: Enum
- **WHEN** a property has `enum: ["debug", "info"]` and `default: "info"`
- **THEN** its comment includes ``Allowed values: `"debug"`, `"info"` `` and ``Default: `"info"` ``

### Requirement: Recursion
A schema already being expanded SHALL get plain setters without a nested namespace, and nesting SHALL stop at depth 64.

#### Scenario: Recursive tree
- **WHEN** a node schema has `children` items that refer to the node itself
- **THEN** generation terminates and `withChildren` exists
