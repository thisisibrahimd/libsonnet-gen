# kubernetes-library Specification

## Purpose

The shape of a generated `kubernetes` library: a group/version/kind tree of files with constructors and docsonnet documentation.

## Requirements

### Requirement: Index file
`gen.libsonnet` SHALL import `doc-util/main.libsonnet` as `d`, declare `'#':: d.pkg(name=<library name>, url='<output>/main.libsonnet', help=<description>)`, and have one hidden field per API group, sorted, importing `_gen/<group>/main.libsonnet`.

#### Scenario: Core library index
- **WHEN** the k8s 1.35 library is generated
- **THEN** `gen.libsonnet` has `apps:: (import '_gen/apps/main.libsonnet')`

### Requirement: Group and version files
`_gen/<group>/main.libsonnet` SHALL have one visible field per version importing `<version>/main.libsonnet`, and `_gen/<group>/<version>/main.libsonnet` one visible field per kind importing `<kind>.libsonnet`. Each file SHALL carry a docsonnet package entry.

#### Scenario: Navigating to a kind
- **WHEN** a user imports the library as `k`
- **THEN** `k.apps.v1.deployment` is the Deployment helpers

### Requirement: Group and kind names
The group SHALL come from the definition name (`io.k8s.api.apps.v1.Deployment` is group `apps`). A name without a group segment that is a plain word SHALL go under `nogroup` (`io.cert-manager.v1.Certificate`). Kind files and fields SHALL use lower camel case (`CSIDriver` gives `csiDriver`).

#### Scenario: Hyphenated CRD group
- **WHEN** definition `io.cert-manager.v1.Certificate` is generated
- **THEN** it is written to `_gen/nogroup/v1/certificate.libsonnet`

### Requirement: One file per definition
Every selected definition SHALL get a kind file, including non-resource types such as `container`. Each kind file SHALL end with `'#mixin': 'ignore'` and `mixin: self`.

#### Scenario: Non-resource type
- **WHEN** the core library is generated
- **THEN** `_gen/core/v1/container.libsonnet` exists and has no `new`

### Requirement: Constructors
A definition with `x-kubernetes-group-version-kind` SHALL get `new(name)`, which sets `apiVersion` (`<group>/<version>`, or `<version>` for the core group) and `kind`, and calls `self.metadata.withName(name=name)`. With several GVK entries, the most specific one SHALL be used.

#### Scenario: Deployment
- **WHEN** `k.apps.v1.deployment.new('web')` is evaluated
- **THEN** it yields `apiVersion: 'apps/v1'`, `kind: 'Deployment'` and `metadata.name: 'web'`

### Requirement: Cluster-scoped CRDs
For a CRD with scope `Cluster`, `new` SHALL also add the annotation `tanka.dev/namespaced: 'false'`. Core Kubernetes kinds get no such annotation.

#### Scenario: ClusterIssuer
- **WHEN** cert-manager's `clusterIssuer.new('x')` is evaluated
- **THEN** its metadata has annotation `tanka.dev/namespaced: 'false'`

### Requirement: Fields without helpers
`status` SHALL get no helpers at any depth. A resource's root `apiVersion` and `kind` SHALL get no setters; nested `apiVersion`/`kind` fields and those of non-resource types SHALL.

#### Scenario: roleRef
- **WHEN** the core library is generated
- **THEN** `rbac.v1.roleRef` has `withKind`, and `apps.v1.deployment` has none at the root

### Requirement: Inline references
Fields that reference other definitions SHALL be expanded inline with full-path helpers, so `deployment.spec.template.spec` helpers exist under `deployment`. Array items that are references SHALL NOT get item helpers; the referenced kind's own file is used instead.

#### Scenario: Containers
- **WHEN** the core library is generated
- **THEN** `deployment.spec.template.spec` has `withContainers` but no `containers` item helpers

### Requirement: Docsonnet documentation
Every helper SHALL be preceded by a docsonnet entry: `d.fn` with typed `d.arg`s for functions, `d.obj` for nested objects. Help text SHALL be the field description quoted with Go `%q`. Untyped fields SHALL be documented as `d.T.any` and function arguments as `d.T['function']`.

#### Scenario: Help string
- **WHEN** a field description is `Number of replicas.`
- **THEN** its help is `'"Number of replicas."'`
