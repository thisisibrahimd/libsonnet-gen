# helm-values-schema Specification

## Purpose

How a chart's values become the JSON Schema that the helper library is generated from: from `values.schema.json`, inferred from `values.yaml`, or both merged, including subcharts.

## Requirements

### Requirement: Schema modes
`schemaMode` SHALL select the schema source: `schema` uses `values.schema.json` and MUST fail without one (`chart has no values.schema.json (use schemaMode auto, infer or merge)`); `infer` always infers from `values.yaml`; `merge` merges both; `auto` (default) uses `values.schema.json` when present, else infers.

#### Scenario: auto without a schema
- **WHEN** a chart has only `values.yaml` and the mode is `auto`
- **THEN** the schema is inferred from `values.yaml`

#### Scenario: merge without a schema
- **WHEN** the mode is `merge` and the chart has no `values.schema.json`
- **THEN** the schema is inferred

### Requirement: Explicit schema parsing
A non-blank `values.schema.json` SHALL be parsed as JSON or YAML and MUST be an object (`values.schema.json must be a JSON object`).

#### Scenario: YAML schema
- **WHEN** `values.schema.json` contains YAML
- **THEN** it is accepted

### Requirement: Compile fallbacks
If the schema does not compile, a warning SHALL be logged and every chart schema retried after sanitizing. If it still fails, `auto` mode SHALL warn and regenerate the whole chart in `infer` mode; other modes MUST fail with `compiling values schema: <err>`.

#### Scenario: Broken explicit schema in auto
- **WHEN** `values.schema.json` has an unresolvable `$ref` that sanitizing cannot fix
- **THEN** a warning is logged and the library is generated from inferred values

### Requirement: Subcharts
Each subchart SHALL get its own schema, built with the parent's mode, and be attached as the parent property named by its key (alias or name), described as ``Values of the `<key>` subchart.``. A property the parent schema already defines SHALL NOT be replaced.

#### Scenario: Subchart values
- **WHEN** a chart has subchart `redis`
- **THEN** the library has helpers under `redis` built from the subchart's values

### Requirement: Merge semantics
In `merge` mode the explicit schema SHALL win: inferred `description` and `default` fill gaps, inferred properties are added where the explicit node allows objects, matching properties and `items` merge recursively, and merging stops at a node with `$ref`.

#### Scenario: Undocumented key
- **WHEN** `values.yaml` has `extraEnv` and `values.schema.json` does not
- **THEN** the merged schema has `extraEnv` from inference

### Requirement: Inferred scalar types
Inference SHALL type scalars by their YAML tag: strings (including quoted `"1"` and `"true"`, binary and timestamps) as `string`, `!!int` as `integer`, `!!float` as `number`, `!!bool` as `boolean`. Null values SHALL be untyped with no default. Every other scalar SHALL get its value as `default`.

#### Scenario: Quoted number
- **WHEN** `values.yaml` has `port: "8080"`
- **THEN** `port` is a string with default `"8080"`

### Requirement: Inferred objects
A mapping SHALL become an object with its keys as properties. An empty mapping SHALL become a free-form object (`additionalProperties: true`). Aliases SHALL be followed and merge keys (`<<`) SHALL add missing properties. Nesting deeper than 100 SHALL become untyped. A non-mapping root MUST fail with `values.yaml must be a mapping`.

#### Scenario: Empty map
- **WHEN** `values.yaml` has `podLabels: {}`
- **THEN** `podLabels` is a free-form object

### Requirement: Inferred arrays
A sequence SHALL become an array whose `items` is the union of all elements: combined types (integer and number widen to number), unioned properties, and free-form if any element is. Element defaults SHALL be dropped. An empty list SHALL have no `items`.

#### Scenario: List of objects
- **WHEN** `values.yaml` has `env: [{name: A, value: "1"}]`
- **THEN** `env` is an array of objects with properties `name` and `value`

### Requirement: Descriptions from comments
Descriptions SHALL come from comments. With at least two `# -- text` lines the file is helm-docs style, and only helm-docs comments (`@default -- X` adds ` (default: X)`) or Bitnami `## @param <path> <desc>` lines are used. Otherwise the plain comment block above the key is used, skipping `@` lines and commented-out YAML.

#### Scenario: helm-docs comment
- **WHEN** a key is preceded by `# -- Number of replicas`
- **THEN** its description is `Number of replicas`

#### Scenario: Commented-out YAML
- **WHEN** the comment above a key is `# foo: bar`
- **THEN** it is not used as the description
