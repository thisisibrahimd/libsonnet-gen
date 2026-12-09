## MODIFIED Requirements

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
