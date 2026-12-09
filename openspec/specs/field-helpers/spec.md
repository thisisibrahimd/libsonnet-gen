# field-helpers Specification

## Purpose

The helper model shared by the Kubernetes and helper libraries: setters, mixins, array helpers, naming of helpers, quoting of keys and field order.

## Requirements

### Requirement: Setters rebuild the full path
`withX(v)` SHALL return an object that sets the field at its full path from the root of the kind or library, merging intermediate objects with `+:` and replacing the leaf with `:`.

#### Scenario: Nested setter
- **WHEN** `deployment.spec.withReplicas(3)` is evaluated
- **THEN** it yields `{ spec+: { replicas: 3 } }`

### Requirement: Mixins merge
For objects without properties, maps and arrays, `withXMixin(v)` SHALL merge into the existing value with `+:` instead of replacing it. In Kubernetes libraries an object with properties gets a nested helper object instead of setters.

#### Scenario: Labels
- **WHEN** `withLabels({a: '1'}) + withLabelsMixin({b: '2'})` is evaluated
- **THEN** the labels are `{a: '1', b: '2'}`

### Requirement: Arrays accept one value or a list
`withX` and `withXMixin` on an array SHALL wrap a non-array argument in a list.

#### Scenario: Single finalizer
- **WHEN** `metadata.withFinalizers('x')` is evaluated
- **THEN** `finalizers` is `['x']`

### Requirement: Map helpers
Every array SHALL get `mapX(f)`, which replaces the array with `std.map(f, super.x)`. When the item schema has a `name` property, it SHALL also get `mapXByName(name, transformFunc)`, which transforms only the elements whose `name` equals `name`.

#### Scenario: Update one container
- **WHEN** `mapContainersByName('nginx', function(c) c { image: 'new' })` is applied
- **THEN** only the `nginx` container's image changes

### Requirement: Item helpers
When an array's item schema is inline with properties, a nested helper object named after the field SHALL build a single item, with paths relative to the item.

#### Scenario: CRD list item
- **WHEN** a CRD field `additionalOutputFormats` has inline items with property `type`
- **THEN** `additionalOutputFormats.withType('DER')` yields `{ type: 'DER' }`

### Requirement: Helper names
Helper names SHALL be Jsonnet identifiers derived from the key: separators removed with camel case (`foo-bar` gives `withFooBar`), a leading capital run lowercased (`URL` gives `url`), a leading digit prefixed, reserved words handled, and an empty result named `value`. The generated object SHALL always use the original key.

#### Scenario: Dashed key
- **WHEN** a property is named `rewrite-rules`
- **THEN** the helper is `withRewriteRules` and it sets `'rewrite-rules'`

### Requirement: Name clashes
Keys already in canonical form SHALL claim their helper names first, then the others in sorted order. A clashing key SHALL be renamed (original casing first, then a numeric suffix), never dropped, and a warning `generated name clash, renaming` SHALL be logged.

#### Scenario: Three similar keys
- **WHEN** an object has keys `fooBar`, `foo bar` and `foo-bar`
- **THEN** the helpers are `withFooBar`, `withFooBar2` and `withFooBar3`

### Requirement: Key quoting
Keys that are not identifiers or are reserved words SHALL use bracket and string notation in fields and `super` access (`'if': If`, `super['api-version']`). Strings SHALL be single-quoted unless they contain `'`, `\` or non-printable characters, then JSON double-quoted.

#### Scenario: Reserved word
- **WHEN** a property is named `local`
- **THEN** the generated field is `'local'`

### Requirement: Field order
Fields SHALL be sorted with `local` declarations first, then by name ignoring a leading `#` (byte order, case-sensitive), so each `#x` documentation field comes directly before `x` and the package doc `#` comes first.

#### Scenario: Doc before field
- **WHEN** a kind file has fields `ccc`, `#ccc` and `aaa`
- **THEN** the order is `aaa`, `#ccc`, `ccc`
