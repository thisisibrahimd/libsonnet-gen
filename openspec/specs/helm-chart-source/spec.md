# helm-chart-source Specification

## Purpose

How a Helm chart is located, version-selected and read: local directories, archives, classic repositories and OCI registries, including subcharts.

## Requirements

### Requirement: Source selection
A `repo` starting with `oci://` MUST fail with `repo %q is an OCI reference: set chart to oci://<registry>/<path>/<name> and leave repo empty`. Otherwise a chart SHALL be resolved in this order:
1. a local directory, when `repo` is empty and `chart` is neither `oci://` nor a URL;
2. OCI, when `chart` starts with `oci://`;
3. a classic repository, when `repo` is set;
4. an archive URL, when `chart` is a URL;
5. otherwise a local `.tgz` file.

#### Scenario: Chart directory
- **WHEN** `--chart ./charts/app` is given and it is a directory
- **THEN** the chart is loaded from that directory

#### Scenario: Missing local archive
- **WHEN** `--chart app` is given with no repo and no file `app` exists
- **THEN** loading fails with `chart "app": … (to use a chart repository set the repo)`

#### Scenario: OCI repo
- **WHEN** `--chart app --repo oci://ghcr.io/o/charts` is given
- **THEN** loading fails with `repo "oci://ghcr.io/o/charts" is an OCI reference: set chart to oci://<registry>/<path>/<name> and leave repo empty`

### Requirement: Repository index pointing at OCI
When a repository's `index.yaml` gives an `oci://` URL for the chart, the chart SHALL be pulled from that OCI reference.

#### Scenario: Repository that redirects to OCI
- **WHEN** the index entry for `redis` has URL `oci://registry-1.docker.io/bitnamicharts/redis`
- **THEN** the chart is pulled from the registry

### Requirement: Repository index
A classic repository's index SHALL be read from `<repo>/index.yaml`. The first download URL of the chosen version SHALL be used, resolved against the repository URL when relative. A chart missing from the index MUST fail with `chart "<name>" not found in repository <redacted-url>`; an entry without URLs MUST fail with `has no download URLs`.

#### Scenario: Relative archive URL
- **WHEN** the index gives `app-1.0.0.tgz` for repository `https://charts.example.com/stable`
- **THEN** `https://charts.example.com/stable/app-1.0.0.tgz` is downloaded

### Requirement: Version selection
An explicit version SHALL match exactly, ignoring a leading `v` on either side; otherwise loading MUST fail with `version <v> not found`. Version ranges are not supported. Without a version, the newest stable version SHALL be chosen, or the newest pre-release when no stable version exists.

#### Scenario: v prefix
- **WHEN** `--chart-version 1.19.1` is given and the repository lists `v1.19.1`
- **THEN** `v1.19.1` is used

#### Scenario: Only pre-releases
- **WHEN** no version is given and every version is a pre-release
- **THEN** the newest pre-release is used

### Requirement: Archive contents
Archives SHALL be read in memory and never extracted to disk. Only regular files `Chart.yaml`, `values.yaml`, `values.schema.json` and `charts/*.tgz` (at any depth) SHALL be kept; entries that are absolute or escape the root are skipped. The chart root SHALL be the first top-level directory containing `Chart.yaml`.

#### Scenario: Path traversal entry
- **WHEN** an archive contains `../evil/values.yaml`
- **THEN** the entry is ignored

#### Scenario: No Chart.yaml
- **WHEN** an archive has no `Chart.yaml`
- **THEN** loading fails with `chart archive does not contain a Chart.yaml`

### Requirement: Archive limits
An archive SHALL be rejected when it is not gzip-compressed (`chart archive is not gzip compressed`), keeps more than 20000 files, or keeps more than 256 MiB uncompressed.

#### Scenario: Archive bomb
- **WHEN** an archive's kept files expand past 256 MiB
- **THEN** loading fails with an `exceeds N bytes` error

### Requirement: Optional chart files
`Chart.yaml` MUST exist. `values.yaml` and `values.schema.json` are optional and their absence is not an error.

#### Scenario: Chart without values
- **WHEN** a chart has no `values.yaml`
- **THEN** it loads with no values

### Requirement: Subcharts
Subcharts SHALL be loaded from the chart's `charts/` directory, recursively: `*.tgz` archives, and subdirectories containing `Chart.yaml`. Each SHALL be keyed by the matching dependency's `alias`, or by its chart name. Dependency `condition` and `tags` are ignored, and dependencies not present in `charts/` are not fetched.

#### Scenario: Aliased subchart
- **WHEN** `Chart.yaml` declares dependency `postgresql` with alias `db` and `charts/postgresql-12.0.0.tgz` exists
- **THEN** the subchart is keyed `db`

### Requirement: OCI references
An OCI reference SHALL have the form `oci://host/repo[:tag]`; a `:` before the last `/` is a host port, not a tag. An explicit version SHALL override the tag. `+` in a version SHALL become `_` in the tag, and `_` in listed tags SHALL become `+`. Digest references (`@sha256:…`) MUST fail with `OCI digest references are not supported`.

#### Scenario: Registry with port
- **WHEN** the chart is `oci://localhost:5000/charts/app`
- **THEN** the host is `localhost:5000` and no tag is set

### Requirement: OCI pull
An OCI pull SHALL fetch the manifest for the tag, use the layer with media type `application/vnd.cncf.helm.chart.content.v1.tar+gzip`, and verify its sha256 digest. A missing manifest MUST fail with `chart <ref> not found`, a manifest without that layer with `is not a Helm chart`, and a digest mismatch with `chart digest mismatch`.

#### Scenario: Tampered blob
- **WHEN** the downloaded layer's sha256 differs from the manifest digest
- **THEN** the pull fails with `chart digest mismatch`

### Requirement: OCI tag listing
Tags SHALL be listed from `/v2/<repo>/tags/list?n=1000`, following `Link rel="next"` for at most 100 pages, and sorted newest first.

#### Scenario: Paginated tags
- **WHEN** the registry returns two pages of tags
- **THEN** tags from both pages are considered
