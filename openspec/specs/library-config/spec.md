# library-config Specification

## Purpose

`config.json` describes one library: its type, its name, where it is written, and the targets (versions) to generate, either listed or discovered.

## Requirements

### Requirement: Strict parsing
The config SHALL be JSON. Unknown fields MUST be rejected. A file that cannot be read MUST fail with `failed to read config file: <err>`. Parse and validation errors SHALL be prefixed `<file>: invalid config: `.

#### Scenario: Typo in a field
- **WHEN** a config contains `"crdz": []`
- **THEN** loading fails with `unknown field "crdz"`

### Requirement: All problems reported together
Validation SHALL collect every problem in the config and report them in one multi-error.

#### Scenario: Two problems
- **WHEN** a config has no `libName` and an invalid `type`
- **THEN** both problems are reported in one error

### Requirement: Library type
`type` SHALL default to `kubernetes` and MUST be one of `kubernetes`, `jsonschema`, `openapi`, `helm`, else `type %q is invalid, must be one of kubernetes, jsonschema, openapi, helm`.

#### Scenario: Default type
- **WHEN** a config omits `type`
- **THEN** it is a `kubernetes` library

### Requirement: Library name
`libName` MUST be set, else `libName is required`. `description` is optional.

#### Scenario: Missing name
- **WHEN** a config has no `libName`
- **THEN** validation fails with `libName is required`

### Requirement: Paths relative to the config file
`outputDir` SHALL default to `.`. Relative `outputDir`, `crds`, `openapi`, `schema`, `patchDir`, `extensionDir`, `helm.auth` file paths, and a local `helm.chart` without `repo`, SHALL be resolved against the config file's directory, not the current directory. URLs and absolute paths SHALL be used as given.

#### Scenario: Run from elsewhere
- **WHEN** `generate --config libs/k8s/config.json` runs from the repository root and `outputDir` is `.`
- **THEN** output goes to `libs/k8s/`

### Requirement: specs or specGenerator
Exactly one of `specs` and `specGenerator` MUST be set: `either specs or specGenerator must be set`, or `specs and specGenerator are mutually exclusive`.

#### Scenario: Both set
- **WHEN** a config sets `specs` and `specGenerator`
- **THEN** validation fails with `specs and specGenerator are mutually exclusive`

### Requirement: Target output
Each target's `output` MUST be set and MUST be a relative path inside `outputDir`, else `specs[i]: output %q must be a relative path inside outputDir`. Outputs MUST be unique, else `specs[i]: output %q is already used by specs[j]`.

#### Scenario: Escaping output
- **WHEN** a target has `"output": "../x"`
- **THEN** validation fails with `specs[0]: output "../x" must be a relative path inside outputDir`

#### Scenario: Duplicate output
- **WHEN** two targets use `"output": "1.35"`
- **THEN** validation fails naming both indexes

### Requirement: Target prefix
A target's `prefix` MUST compile as a Go regular expression.

#### Scenario: Bad prefix
- **WHEN** a target has `"prefix": "("`
- **THEN** validation fails for that target

### Requirement: Source fields per type
Each target SHALL set exactly the source field its type allows: `crds` or `openapi` for `kubernetes` (not both), `openapi` for `openapi`, `schema` for `jsonschema`, `helm` for `helm`. Other combinations MUST fail with `specs[i]: "x" is not supported for type "t" (expected one of …)` or `specs[i]: one of … is required for type "t"`.

#### Scenario: Wrong field
- **WHEN** a `jsonschema` target sets `crds`
- **THEN** validation fails with `"crds" is not supported for type "jsonschema"`

#### Scenario: CRDs and OpenAPI together
- **WHEN** a `kubernetes` target sets `crds` and `openapi`
- **THEN** validation fails with `crds and openapi are mutually exclusive`

### Requirement: openapi string or list
`openapi` SHALL accept one string or a list of strings. An empty string counts as unset. Any other JSON type MUST fail with `must be a string or a list of strings`.

#### Scenario: Several documents
- **WHEN** a target sets `"openapi": ["a.json", "b.json"]`
- **THEN** both documents are loaded for that target

### Requirement: Helm target
A `helm` object SHALL require `chart` and accept `repo`, `version`, `schemaMode` (default `auto`; `auto`, `schema`, `infer`, `merge`) and `auth`. A `repo` containing `://` MUST use `http`, `https` or `oci`; otherwise it is the name of a repository added with `helm repo add`.

#### Scenario: Named repository
- **WHEN** `"repo": "bitnami"` is set
- **THEN** it is looked up in the Helm CLI's repositories file

#### Scenario: Bad scheme
- **WHEN** `"repo": "ftp://charts.example.com"` is set
- **THEN** validation fails: the repo must be an http(s):// or oci:// URL, or the name of a repository added with `helm repo add`

### Requirement: Helm auth settings
`helm.auth` SHALL accept `usernameEnv`, `passwordEnv`, `caFile`, `certFile`, `keyFile`, `insecureSkipTLSVerify`, `plainHttp` and `passCredentials`. `usernameEnv` and `passwordEnv` MUST be set together, as MUST `certFile` and `keyFile`. Secrets MUST NOT be stored in the config, only the names of environment variables.

#### Scenario: Half a pair
- **WHEN** `auth` sets `certFile` without `keyFile`
- **THEN** validation fails

### Requirement: specGenerator settings
`specGenerator.type` MUST be `github` or `helm`. `includeVersions` SHALL default to `^v?\d+\.\d+\.\d+$` and MUST compile. `versionLimit` MUST be at least 1 and MUST NOT be combined with `versions`. `patchDir` and `extensionDir` SHALL apply to every discovered target.

#### Scenario: Limit with explicit versions
- **WHEN** `versionLimit` and `versions` are both set
- **THEN** validation fails with `versionLimit and versions are mutually exclusive`

### Requirement: GitHub generator settings
A `github` generator SHALL only be allowed for `kubernetes` libraries. `repo` MUST be a `github.com/<owner>/<repo>` URL; `crdPath` and `prefix` MUST be set and `prefix` MUST compile. `dedupeCrds` SHALL default to `true` and `versionPrefix` to `v`.

#### Scenario: Non-GitHub repo
- **WHEN** `repo` is `https://gitlab.com/a/b`
- **THEN** validation fails with `repo "https://gitlab.com/a/b" is not a GitHub repository URL (https://github.com/<owner>/<repo>)`

### Requirement: Helm generator settings
A `helm` generator SHALL only be allowed for `helm` libraries. `chart` MUST be set, and `repo` MUST be set unless `chart` starts with `oci://`. `repo`, `schemaMode` and `auth` follow the Helm target rules.

#### Scenario: OCI chart without repo
- **WHEN** a `helm` generator sets `"chart": "oci://ghcr.io/x/charts/app"` and no `repo`
- **THEN** validation passes
