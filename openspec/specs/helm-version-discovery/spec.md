# helm-version-discovery Specification

## Purpose

A `helm` spec generator turns a chart's published versions into Helm library targets, one per version.

## Requirements

### Requirement: Explicit versions
When `versions` is set, those versions SHALL be used as given and no listing SHALL happen.

#### Scenario: Pinned chart versions
- **WHEN** `versions` is `["20.1.0"]`
- **THEN** one target is created for `20.1.0` without contacting the repository

### Requirement: Listing versions
Without `versions`, versions SHALL be listed from the registry's tags for an OCI chart, or from the repository's `index.yaml` otherwise (a named repository is resolved through the Helm CLI's repositories file). Credentials SHALL come from the CLI flags plus the generator's `auth`.

#### Scenario: OCI chart
- **WHEN** `chart` is `oci://ghcr.io/x/charts/app`
- **THEN** versions come from the registry's tag list

### Requirement: Version order
Listed versions SHALL be sorted newest first: valid semver versions (compared with or without a leading `v`) before invalid ones, and invalid ones in reverse lexical order.

#### Scenario: Mixed tags
- **WHEN** a registry has tags `1.2.0`, `v1.10.0` and `latest`
- **THEN** the order is `v1.10.0`, `1.2.0`, `latest`

### Requirement: Filter and limit
The first `versionLimit` (default 10) versions matching `includeVersions` SHALL become targets. Pre-releases SHALL be excluded only by the default `includeVersions`. If none match, discovery MUST fail with `no versions of chart <chart> match "<regex>"`.

#### Scenario: Custom filter keeps pre-releases
- **WHEN** `includeVersions` is `.*`
- **THEN** pre-release versions can become targets

### Requirement: Target fields
Each target SHALL have output equal to the version without a leading `v`, and a `helm` object with the generator's `chart`, `repo`, `schemaMode` and `auth` plus `version` set to the listed version. The library-level `patchDir` and `extensionDir` SHALL apply to it.

#### Scenario: v-prefixed chart version
- **WHEN** listed version `v1.19.1` is kept
- **THEN** the target output is `1.19.1` and its `helm.version` is `v1.19.1`
