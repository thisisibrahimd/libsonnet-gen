# kubernetes-input Specification

## Purpose

How Kubernetes API definitions are loaded for the `kubernetes` library type: from the cluster OpenAPI document (Swagger 2.0 or OpenAPI 3) or from CustomResourceDefinitions, then selected by prefix.

## Requirements

### Requirement: Kubernetes OpenAPI documents
An OpenAPI document SHALL be JSON or YAML. Definitions SHALL be the union of `definitions` and `components.schemas`, the latter winning on a name collision. A load failure SHALL be reported as `unable to load OpenAPI document: <err>`.

#### Scenario: Swagger from the Kubernetes repository
- **WHEN** `openapi` is `https://raw.githubusercontent.com/kubernetes/kubernetes/release-1.35/api/openapi-spec/swagger.json`
- **THEN** every core definition is loaded

### Requirement: Reference resolution
`$ref`s SHALL be resolved transitively through properties and items, safely for recursive types. `JSONSchemaProps` (v1 and v1beta1) and `ListMeta` refs SHALL be left unresolved. A missing ref SHALL become an untyped field and log `unable to resolve $ref, treating field as untyped` once per ref.

#### Scenario: Missing definition
- **WHEN** a property references a definition not in the document
- **THEN** the property is untyped and one warning is logged

### Requirement: allOf flattening
A schema that is only `allOf: [{$ref}]` SHALL be replaced by the referenced schema. Otherwise `allOf` members SHALL fill the type, description, items, group-version-kind and properties the schema does not set itself.

#### Scenario: Wrapped ref
- **WHEN** a property is `allOf: [{$ref: '#/definitions/io.k8s.api.core.v1.PodSpec'}]`
- **THEN** it is treated as a `PodSpec`

### Requirement: Keywords used
Only `type`, `description`, `properties`, `items`, `allOf`, `$ref` and the `x-kubernetes-group-version-kind` extension SHALL be read; `enum`, `oneOf`, `anyOf`, `additionalProperties`, `default` and `required` are ignored. For a type list, the first non-`null` type SHALL be used.

#### Scenario: Map field
- **WHEN** a field has `type: object` and only `additionalProperties`
- **THEN** it is treated as an object without properties

### Requirement: CRD documents
CRD sources SHALL be split into YAML documents. Empty documents and kinds other than `CustomResourceDefinition` SHALL be skipped, and `List` documents SHALL be expanded. Invalid YAML MUST fail; empty input yields no definitions. A load failure SHALL be reported as `unable to load CRDs: <err>`.

#### Scenario: Release bundle
- **WHEN** a CRD file also contains a Namespace and a Deployment
- **THEN** only the CRDs are loaded

### Requirement: CRD versions
`apiextensions.k8s.io/v1beta1` CRDs SHALL be converted to v1. Every version with an `openAPIV3Schema` SHALL produce a definition, whatever its `served` and `storage` flags. A version without a schema SHALL be skipped with a warning.

#### Scenario: Two versions
- **WHEN** a CRD serves `v1alpha1` and `v1`, both with schemas
- **THEN** definitions for both versions are produced

### Requirement: CRD definition names
A CRD version's definition SHALL be named reversed group, version, kind: group `cert-manager.io`, version `v1`, kind `Certificate` gives `io.cert-manager.v1.Certificate`. A later CRD with the same name SHALL replace an earlier one.

#### Scenario: Name
- **WHEN** CRD `certificates.cert-manager.io` version `v1` is loaded
- **THEN** its definition is `io.cert-manager.v1.Certificate`

### Requirement: CRD schema conversion
Only `type`, `description`, `properties` and `items` SHALL be kept; tuple items use the first schema; `x-kubernetes-int-or-string` fields SHALL be untyped. The root SHALL record the CRD's scope and group-version-kind, and its `metadata` SHALL be replaced by the standard ObjectMeta schema.

#### Scenario: int-or-string
- **WHEN** a CRD field has `x-kubernetes-int-or-string: true`
- **THEN** it is untyped

### Requirement: Combining sources
A target's CRDs SHALL be loaded first, then its OpenAPI documents; a later definition SHALL replace an earlier one of the same name.

#### Scenario: Override
- **WHEN** two sources define the same definition name
- **THEN** the later source wins

### Requirement: Prefix selection
Definitions SHALL be selected by the target's `prefix` regex. Definitions whose `metadata` refers to `ListMeta` (list kinds) SHALL always be excluded, and definitions whose `metadata` refers to another type SHALL be kept even when they do not match. An invalid prefix MUST fail with `invalid prefix`; no match MUST fail with `no definitions match prefix %q (%d definitions loaded)`.

#### Scenario: Resource with a metadata ref outside the prefix
- **WHEN** a Kubernetes OpenAPI resource whose `metadata` is `$ref` to `ObjectMeta` does not match the prefix
- **THEN** it is still included

#### Scenario: Wrong prefix
- **WHEN** CRDs in group `cert-manager.io` are loaded with prefix `^io\.example\..*`
- **THEN** generation fails with `no definitions match prefix`
