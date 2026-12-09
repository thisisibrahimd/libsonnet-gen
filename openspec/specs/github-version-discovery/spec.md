# github-version-discovery Specification

## Purpose

A `github` spec generator turns a GitHub repository's tags into Kubernetes library targets, one per version, each built from the CRD files under `crdPath` at that version.

## Requirements

### Requirement: Explicit versions
When `versions` is set, tags SHALL NOT be listed. Each version SHALL use the git ref `versionPrefix + version` and the output `version` without a leading `v`. A version with no CRD files MUST fail with `no CRD files found for version <v> in <crdPath>`.

#### Scenario: Pinned versions
- **WHEN** `versions` is `["1.15.0"]` and `versionPrefix` is `v`
- **THEN** CRDs are read at ref `v1.15.0` and written to output `1.15.0`

### Requirement: Tag discovery
Without `versions`, tags SHALL be listed through the GitHub API, 100 per page, in API order (newest first), following `Link rel="next"`. Only tags matching `includeVersions` SHALL be kept, and no semver sorting SHALL be applied. Listing SHALL stop once `versionLimit` versions (default 10) are kept.

#### Scenario: Pre-releases skipped
- **WHEN** the repository has tags `v1.16.0-rc.1` and `v1.15.0` and `includeVersions` is the default
- **THEN** only `v1.15.0` is kept

#### Scenario: Limit
- **WHEN** `versionLimit` is 3 and 20 tags match
- **THEN** the 3 newest tags in API order are kept

### Requirement: Discovered output names
A discovered version SHALL use the tag's commit SHA as its git ref and the tag name without a leading `v` as its output. If no tag matches, discovery MUST fail with `no versions of <owner>/<repo> match "<regex>"`.

#### Scenario: Output name
- **WHEN** tag `v1.15.0` is discovered
- **THEN** its target output is `1.15.0`

### Requirement: Skip unchanged CRDs
With `dedupeCrds` (default true), a tag whose `crdPath` tree SHA equals the previously kept version's SHALL be skipped. A tag without `crdPath` SHALL be skipped with a warning. Skipped tags SHALL NOT count toward `versionLimit`.

#### Scenario: Patch release with identical CRDs
- **WHEN** `v1.15.1` and `v1.15.0` have the same `crdPath` tree
- **THEN** only `v1.15.1` becomes a target

### Requirement: CRD files
The CRD files of a version SHALL be the blobs under `crdPath`, recursively, ending in `.yaml`, `.yml` or `.json`, fetched from `raw.githubusercontent.com` at the version's ref. A discovered tag with no CRD files SHALL be skipped with a warning. A truncated tree listing SHALL log a warning.

#### Scenario: Nested CRD directory
- **WHEN** `crdPath` is `deploy/crds` and a CRD is at `deploy/crds/v1/a.yaml`
- **THEN** `a.yaml` is included

### Requirement: Prefix from the generator
Discovered targets SHALL have no `prefix` of their own; the library-level `prefix` SHALL be used. The library-level `patchDir` and `extensionDir` SHALL apply to every discovered target.

#### Scenario: Generator prefix
- **WHEN** a library with a `github` generator sets `"prefix": "^io\\.cert-manager\\..*"`
- **THEN** every discovered version is filtered with that prefix

### Requirement: GitHub token
GitHub API and raw requests SHALL use `GITHUB_TOKEN` when set. Without it, discovery SHALL warn `no GitHub token found (GITHUB_TOKEN), using unauthenticated requests (60 req/hr limit)`. A 403 or 429 from GitHub SHALL add the hint `(GitHub rate limit? set GITHUB_TOKEN)`.

#### Scenario: Rate limited
- **WHEN** the GitHub API answers 403 and no token is set
- **THEN** the error includes `(GitHub rate limit? set GITHUB_TOKEN)`
