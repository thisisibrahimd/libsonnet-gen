## MODIFIED Requirements

### Requirement: Target fields
Each target SHALL have output equal to the version without a leading `v`, and a `helm` object with the generator's `chart`, `repo`, `schemaMode` and `auth` plus `version` set to the listed version. The library-level `patchDir` and `extensionDir` SHALL apply to it.

#### Scenario: v-prefixed chart version
- **WHEN** listed version `v1.19.1` is kept
- **THEN** the target output is `1.19.1` and its `helm.version` is `v1.19.1`
