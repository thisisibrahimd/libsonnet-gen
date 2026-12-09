# libsonnet-gen

Code generator for Jsonnet libraries.

`libsonnet-gen` turns schemas into Jsonnet helper libraries (`withXyz()`,
`withXyzMixin()`, `mapXyz()`, ...):

| Input | Formats | Command / config `type` | Output |
|---|---|---|---|
| Kubernetes API (core + aggregated) | OpenAPI v2 (Swagger) and v3 (`/openapi/v3`), JSON or YAML | `generate kubernetes`, `"type": "kubernetes"` | `_gen/<group>/<version>/<kind>` with `new()` constructors and docsonnet |
| CustomResourceDefinitions | `apiextensions.k8s.io/v1` and `v1beta1`, multi-document YAML, `kind: List` | `generate kubernetes`, `"type": "kubernetes"` | as above |
| JSON Schema | draft 4, 6, 7, 2019-09, 2020-12, JSON or YAML, local and remote `$ref` | `generate jsonschema`, `"type": "jsonschema"` | helpers in `gen.libsonnet` |
| OpenAPI (any API) | Swagger 2.0, OpenAPI 3.0 and 3.1, JSON or YAML | `generate openapi`, `"type": "openapi"` | one entry per schema in `gen.libsonnet` |
| Helm chart values | `values.schema.json` and/or `values.yaml`; charts from repositories, OCI registries, archives and directories | `generate helm`, `"type": "helm"` | helpers in `gen.libsonnet` |

Every library is a directory with `main.libsonnet` as its entry point, whether
it comes from flags (`generate <type> -o DIR`) or from a library file
(`generate --config <name>.libsonnet-gen.json`); both write the same files.

## Installation

### Docker

```bash
docker pull ghcr.io/thisisibrahimd/libsonnet-gen:<version>
```

### Binary release

Download pre-built binaries from [GitHub Releases](https://github.com/thisisibrahimd/libsonnet-gen/releases):

```bash
curl -sL https://github.com/thisisibrahimd/libsonnet-gen/releases/latest/download/libsonnet-gen_linux_x86_64.tar.gz | tar xz
sudo mv libsonnet-gen /usr/local/bin/
```

### From source

```bash
go install github.com/thisisibrahimd/libsonnet-gen@latest
```

## Quick start

```bash
# a JSON Schema (file or URL)
libsonnet-gen generate jsonschema --schema https://json.schemastore.org/golangci-lint.json -o lib/golangci

# the schemas of any OpenAPI document
libsonnet-gen generate openapi --openapi petstore.yaml --include '^(Pet|Order)$' -o lib/petstore

# Helm chart values
libsonnet-gen generate helm --chart cert-manager --repo https://charts.jetstack.io --version v1.19.1 -o lib/cert-manager-values
libsonnet-gen generate helm --chart oci://ghcr.io/stefanprodan/charts/podinfo -o lib/podinfo-values

# Kubernetes CRDs or OpenAPI
libsonnet-gen generate kubernetes --crds https://.../certificates.yaml --prefix '^io\.cert-manager\..*' -o lib/cert-manager

# a whole versioned library from a library file (any type)
libsonnet-gen generate --config libs/cert-manager/cert-manager.libsonnet-gen.json
libsonnet-gen generate --config libs/cert-manager/cert-manager.libsonnet-gen.json 1.19.1   # only some versions
```

`generate <type>` also takes `--name` (default: the base name of `-o`),
`--description`, `--patch-dir` and `--extension-dir`. Flag names equal the
library file keys.

Global flags: `--debug` (or `LIBSONNET_GEN_DEBUG=true`), `--log-format text|json`,
`--version`. Logs go to stderr; nothing is written to stdout.
The process stops cleanly on Ctrl-C / SIGTERM.

## Using a generated library

```jsonnet
local values = import 'lib/cert-manager-values/main.libsonnet';

values.withReplicaCount(2)
+ values.withCrds({ enabled: true })
+ values.prometheus.servicemonitor.withEnabled(true)
```

```jsonnet
local k = import 'k8s/1.35/main.libsonnet';
local deploy = k.apps.v1.deployment;
local container = k.core.v1.container;

deploy.new('web')
+ deploy.spec.withReplicas(3)
+ deploy.spec.template.spec.withContainers([
  container.withName('web') + container.withImage('nginx:1.27'),
])
```

### Generated helpers

For each field:

| Helper | Generated for | Effect |
|---|---|---|
| `withXyz(value)` | every field | sets the field (arrays also accept a single value) |
| `withXyzMixin(value)` | objects, maps, arrays | merges into / appends to the existing value |
| `xyz.withAbc(...)` | objects with known properties | helpers for nested fields |
| `mapXyz(f)` | arrays | `std.map(f, super.xyz)` |
| `mapXyzByName(name, f)` | arrays whose items have a `name` | transforms only the matching element |
| `xyz.withAbc(...)` | arrays of objects | builds a *single item*, to be passed to `withXyz` / `withXyzMixin` |

```jsonnet
local lib = import 'lib/config/main.libsonnet';

lib.withContainers([
  lib.containers.withName('app') + lib.containers.withImage('myapp:v1'),
  { name: 'sidecar', image: 'busybox' },
])
+ lib.mapContainersByName('app', function(c) c { image: 'myapp:v2' })
+ lib.mapTags(function(t) 'release-' + t)
```

For `jsonschema`, `openapi` and `helm` libraries the description, allowed
values (`enum`) and default of a field are emitted as comments above its
helpers, and objects with known properties additionally get
`withXyz`/`withXyzMixin` to set them as a whole.

### Field names

Helpers are named after the field, converted to a Jsonnet identifier, while the
generated object always uses the **exact** field name:

| Field | Helper | Sets |
|---|---|---|
| `replicas` | `withReplicas` | `replicas` |
| `foo-bar`, `foo_bar`, `foo bar` | `withFooBar` | the original key |
| `$schema`, `@type` | `withSchema`, `withType` | `$schema`, `@type` |
| `1st` | `with1st` | `1st` |
| `my.dotted` | `withMyDotted` | the single key `my.dotted` |

When two fields map to the same name (e.g. `url` and `URL`), the field that is
already in lowerCamelCase keeps the plain name and the other is renamed
(`withURL`, or with a numeric suffix); a warning is logged.

## Config files

A library file describes one library and is named `<name>.libsonnet-gen.json`;
the file name gives the library name (letters, digits, `.`, `_`, `-`).
`generate --config <name>.libsonnet-gen.json` writes every target to
`<config dir>/<output>/`; all relative paths are relative to the config
file. A single target may leave `output` empty and is then written into the
config file's directory. Unknown fields are rejected and all problems are
reported at once.

```json
{
  "type": "kubernetes",
  "description": "Generated Jsonnet library for CloudNativePG",
  "prefix": "^io\\.cnpg\\.postgresql\\..*",
  "patchDir": "custom",
  "extensionDir": "extensions",
  "specs": [
    {
      "output": "1.27.0",
      "crds": ["https://raw.githubusercontent.com/cloudnative-pg/cloudnative-pg/v1.27.0/config/crd/bases/postgresql.cnpg.io_clusters.yaml"]
    }
  ]
}
```

`prefix`, `include`, `patchDir` and `extensionDir` apply to every target; a
target may override `prefix` or `include`.

| `type` | Spec source fields | Filter |
|---|---|---|
| `kubernetes` (default) | `crds` (list) **or** `openapi` (one document or a list, e.g. the per-group `/openapi/v3` documents) | `prefix` regex selects definitions |
| `jsonschema` | `schema` | |
| `openapi` | `openapi` (one or a list) | `include` regex selects schema names |
| `helm` | `helm`: `{ "chart", "repo", "version", "schemaMode", "auth" }` | |

Several libraries in one file belong in the manifest, `libsonnet-gen.json`
(planned).

A failing version does not stop the others; the run reports every failed
version and exits non-zero. Generating a Kubernetes target whose `prefix`
matches nothing is an error rather than an empty library.

### Discovering versions automatically

Instead of `specs`, a `specGenerator` discovers versions.

**CRDs from a GitHub repository** (`type: kubernetes`):

```json
{
  "prefix": "^io\\.cnpg\\.postgresql\\..*",
  "specGenerator": {
    "type": "github",
    "repo": "https://github.com/cloudnative-pg/cloudnative-pg",
    "crdPath": "config/crd/bases"
  }
}
```

| Field | Default | |
|---|---|---|
| `versionLimit` | `10` | newest N matching tags (mutually exclusive with `versions`) |
| `versions` | | exact versions (without prefix); tag discovery is skipped |
| `versionPrefix` | `"v"` | prepended to `versions` to form the git ref |
| `includeVersions` | `^v?\d+\.\d+\.\d+$` | regex filter on tag names |
| `dedupeCrds` | `true` | skip versions whose CRD directory is identical to the previous one |

The library's `prefix` (required), `patchDir` and `extensionDir` apply to every
discovered version.

Set `GITHUB_TOKEN` to raise the GitHub API rate limit from 60 to 5,000
requests per hour (`GITHUB_TOKEN=$(gh auth token) libsonnet-gen generate ...`).
The token is only sent to GitHub hosts.

**Helm chart versions** (`type: helm`), from a chart repository's `index.yaml`
or an OCI registry's tags:

```json
{
  "type": "helm",
  "specGenerator": {
    "type": "helm",
    "chart": "oci://ghcr.io/stefanprodan/charts/podinfo",
    "versionLimit": 5
  }
}
```

`repo` + `chart` (name) works the same way for classic repositories.
`includeVersions`, `versions`, `versionLimit`, `schemaMode` and `auth` are
supported.

## Manifest

A project that uses several libraries declares them all in one manifest,
`libsonnet-gen.json`, at its root. Each entry is the body of a
`<name>.libsonnet-gen.json` file plus `output`, the directory the library is
written to, so a library moves between the two by copy and paste. A source
field (`crds`, `openapi`, `schema` or `helm`) directly in the entry declares a
single version written straight into `output`.

```json
{
  "$schema": "https://raw.githubusercontent.com/thisisibrahimd/libsonnet-gen/main/schema/libsonnet-gen.schema.json",
  "libraries": {
    "cert-manager": {
      "output": "lib/cert-manager",
      "prefix": "^io\\.cert-manager\\..*",
      "specGenerator": {
        "type": "github",
        "repo": "https://github.com/cert-manager/cert-manager",
        "crdPath": "deploy/crds",
        "versionLimit": 3
      }
    },
    "podinfo": {
      "output": "lib/podinfo",
      "type": "helm",
      "helm": { "chart": "oci://ghcr.io/stefanprodan/charts/podinfo", "version": "6.7.1" }
    }
  }
}
```

- The library name is the entry's key (letters, digits, `.`, `_`, `-`).
- `output` is relative to the project root and must stay inside it; outputs
  of different libraries must not be equal or nested.
- Relative input paths (CRDs, schemas, local charts, `patchDir`,
  `extensionDir`, TLS files) are relative to the project root.
- `$schema` gives editors completion and documentation
  ([schema/libsonnet-gen.schema.json](schema/libsonnet-gen.schema.json)).

```bash
libsonnet-gen init        # write an empty libsonnet-gen.json here; never overwrites
libsonnet-gen validate    # check it: offline, read-only, every problem with its JSON path
```

Commands find the manifest in the current directory or the nearest parent, or
take `--manifest <file>`. `validate` checks syntax, unknown fields, every
library rule, overlapping outputs and that local files exist; it never
fetches or writes anything, so it suits editors, pre-commit hooks and CI.
With `--log-format json` each problem is one record with `path`, `library`
and `msg`:

```yaml
# .pre-commit-config.yaml
- repo: local
  hooks:
    - id: libsonnet-gen-validate
      name: libsonnet-gen validate
      entry: libsonnet-gen validate
      language: system
      files: ^libsonnet-gen\.json$
      pass_filenames: false
```

```yaml
# GitHub Actions
- run: libsonnet-gen --log-format json validate
```

### install and libsonnet-gen.lock

```bash
libsonnet-gen install                 # generate every library; skip the ones in sync
libsonnet-gen install podinfo         # only some libraries (nothing is pruned)
libsonnet-gen install --refresh       # re-resolve discovered versions and charts without a version
libsonnet-gen install --check         # CI: fail if anything is out of sync; fetches and writes nothing
libsonnet-gen install --frozen        # CI: install exactly what the lock records
```

`install` writes each library into its `output` (directories are created)
and records it in `libsonnet-gen.lock`, next to the manifest; commit both.
For each library the lock holds a digest of its entry and local inputs and,
per version, the discovered tag (and git ref) or resolved chart version, the
sha256 of every source read, and a digest of the generated files. It is
sorted and machine independent, and never holds credentials.

- A library is **skipped**, without network access, when its entry, local
  inputs (CRD and schema files, local charts, patch and extension
  directories), the libsonnet-gen version and its generated files on disk
  all match the lock. Files you add next to generated ones never count.
- Discovered versions and charts without a `version` stay **pinned** to what
  the lock records until `--refresh`.
- Libraries and versions removed from the manifest are **pruned**: their
  generated entries (`main.libsonnet`, `gen.libsonnet`, `_gen/`, `_custom/`,
  `extensions/`) are deleted and empty directories removed; other files stay.
- `install` refuses to overwrite generated files in a directory the lock does
  not record; `--force` adopts it.
- `--frozen` fails when the manifest and lock disagree, or when a source's
  content changed upstream, and never writes the lock.
- Libraries are installed in parallel (`--jobs`, default 4) with the same
  result for any value. A failing library keeps its files and lock entry;
  the others still install. Ctrl-C never leaves a library half-written.

### add, remove, update, outdated

```bash
libsonnet-gen add podinfo oci://ghcr.io/stefanprodan/charts/podinfo
libsonnet-gen add cert-manager https://github.com/cert-manager/cert-manager --crd-path deploy/crds
libsonnet-gen add petstore https://petstore3.swagger.io/api/v3/openapi.json --include '^Pet$' -o lib/pets
libsonnet-gen add golangci https://golangci-lint.run/jsonschema/golangci.jsonschema.json --dry-run
libsonnet-gen remove podinfo                 # entry, lock entry and generated files (user files stay)
libsonnet-gen outdated [--json] [--exit-code]
libsonnet-gen update [name...]               # bump versions pinned in the manifest, then install
```

`add <name> <source>` infers the type from the source: an `oci://` chart, a
chart name with `--repo`, a local chart directory or `.tgz` (helm); a GitHub
repository with `--crd-path` (kubernetes, versions discovered from tags); or
a URL or file read once: an OpenAPI document (openapi), CRDs (kubernetes) or
anything else JSON/YAML (jsonschema). `--type` skips inference. Without
`--prefix` the Kubernetes prefix is derived from the CRD groups. The other
flags are those of `generate <type>` (`--prefix`, `--include`, `--repo`,
`--version`, `--schema-mode`, `--description`, `--patch-dir`,
`--extension-dir`) plus `--crd-path` and `--username-env`/`--password-env`;
`-o` sets `output` (default `lib/<name>`). The entry is validated with the
whole manifest, appended without touching the rest of the file, and installed
unless `--no-install`.

`update` rewrites `helm.version` and `specGenerator.versions` to the newest
stable release and installs the changed libraries; a library that fails keeps
its previous values. Discovered versions and charts without a `version` are
pinned in the lock instead: refresh them with `install --refresh`.
`outdated` reports each library's current and newest version without writing
anything; `--exit-code` fails when something is outdated.

## Helm charts

### Chart sources

| | |
|---|---|
| `--chart app --repo https://charts.example.com` | classic chart repository (`index.yaml`) |
| `--chart app --repo mycompany` | a repository added with `helm repo add mycompany ...` |
| `--chart oci://ghcr.io/org/charts/app[:1.2.3]` | OCI registry (the only OCI spelling; `--repo oci://...` is rejected) |
| `--chart ./app-1.2.3.tgz`, `--chart https://.../app-1.2.3.tgz` | packaged chart |
| `--chart ./app` | unpacked chart directory |

`--version` selects the chart version (`1.2.3` and `v1.2.3` both match);
without it the newest stable (non-prerelease) version is used. OCI chart
layers are verified against their sha256 digest. Archives are read in memory
with size limits; nothing is extracted to disk.

### Values schema

`--schema-mode` (`schemaMode` in config) selects where the schema comes from:

| Mode | |
|---|---|
| `auto` (default) | `values.schema.json` if the chart has one, otherwise inferred from `values.yaml` |
| `schema` | `values.schema.json`; fails if the chart has none |
| `infer` | always inferred from `values.yaml` |
| `merge` | `values.schema.json`, plus keys (and descriptions/defaults) that only appear in `values.yaml` |

Inference from `values.yaml` follows the YAML types (`replicas: 1` is an
integer, `tag: "1.0"` a string), leaves `null` values untyped, treats `{}` as a
free-form map, uses the union of all list elements for list items, and
resolves anchors, aliases and `<<` merge keys. Descriptions come from
[helm-docs](https://github.com/norwoodj/helm-docs) `# -- text` comments,
bitnami `## @param path text` annotations, or otherwise the comment block
directly above a key (lines that look like commented-out YAML are ignored).

A schema that does not compile (e.g. invalid keywords, regexes Go cannot
parse) is retried in a reduced form; in `auto` mode generation falls back to
inference as a last resort.

**Subcharts** bundled in `charts/` (archives or directories, at any depth) are
included under their alias or name, each with its own schema or inference.
Dependencies that are only declared in `Chart.yaml` and not vendored (run
`helm dependency build` first) are not included, nor are `import-values`.

### Private repositories and registries

Credentials are resolved in this order:

1. explicit: `--username` with `--password-stdin` (or
   `LIBSONNET_GEN_HELM_USERNAME` / `LIBSONNET_GEN_HELM_PASSWORD`), or in a
   config `"auth": {"usernameEnv": "REG_USER", "passwordEnv": "REG_PASS"}`
   naming environment variables (secrets are never stored in config files);
2. the **Helm CLI's** stored logins: `repositories.yaml` (written by
   `helm repo add --username ...`, including `caFile`/`certFile`/`keyFile`,
   `insecure_skip_tls_verify` and `pass_credentials_all`) and the registry
   config written by `helm registry login`, including the system credential
   store it references (macOS keychain, Windows credential manager, ...);
3. anonymous access.

Helm's files are found like Helm does (`$HELM_REPOSITORY_CONFIG`,
`$HELM_REGISTRY_CONFIG`, `$HELM_CONFIG_HOME`, `$XDG_CONFIG_HOME/helm`, then the
platform default) and can be overridden with `--repository-config` /
`--registry-config` or ignored with `--no-helm-credentials`.

TLS: `--ca-file`, `--cert-file`/`--key-file` (mTLS),
`--insecure-skip-tls-verify` (`caFile`, `certFile`, `keyFile`,
`insecureSkipTLSVerify` under `auth` in config).

Safety rules: repository credentials are only sent to the repository's host
(chart archives hosted elsewhere get them only with `--pass-credentials`),
credentials are never sent over plain `http://` unless `--plain-http` is set,
and secrets are redacted from logs and errors.

```bash
helm registry login registry.example.com          # once
libsonnet-gen generate helm --chart oci://registry.example.com/charts/app --version 1.2.3 -o lib/app

echo "$TOKEN" | libsonnet-gen generate helm --chart app --repo https://charts.example.com -o lib/app \
  --username ci --password-stdin
```

## Customizing

Because the generator only creates minimal yet functional code, more
sophisticated utilities like constructors (`deployment.new(name, replicas,
containers)`) are added by hand. There are two methods for extending.

### `custom` patches

`.libsonnet` files in the library's `patchDir` are copied to `_custom/` of
every version (keeping their paths relative to `patchDir`) and *automatically
merged* with the generated result in `main.libsonnet`, so they become part of
the exported API. For example the patches in `libs/k8s`:

```
libs/k8s/
├── k8s.libsonnet-gen.json
└── custom
    └── core
        ├── apps.libsonnet           # Constructors for apps/v1 (daemonSet, deployment, statefulSet)
        ├── autoscaling.libsonnet    # Extends autoscaling/v1 and autoscaling/v2
        ├── batch.libsonnet          # Constructors for batch/v1 (cronJob)
        ├── core.libsonnet           # Constructors for core/v1
        ├── list.libsonnet           # Adds core.v1.List
        ├── rbac.libsonnet           # Adds helper functions to rbac objects
        └── volumeMounts.libsonnet   # Adds helper functions to mount volumes
```

```json
{ "patchDir": "custom/core", "specs": [{ "output": "<version>", "openapi": "..." }] }
```

### Extensions

Files in the library's `extensionDir` are copied to `extensions/` but are **not applied
automatically**; users import them explicitly:

```jsonnet
(import "github.com/jsonnet-libs/k8s-libsonnet/1.21/main.libsonnet")
+ (import "github.com/jsonnet-libs/k8s-libsonnet/extensions/<name>.libsonnet")
```

## Output and reliability

- Every file is rendered and validated in memory first; if any file is invalid
  Jsonnet, nothing is written and the previous library stays intact.
- Regenerating removes the generator-owned entries (`gen.libsonnet`,
  `main.libsonnet`, `_gen/`, `_custom/`, `extensions/`) first, so kinds that
  disappeared upstream do not linger. Other files in the directory are kept.
- Single-file output (`-o`) is written atomically.
- HTTP requests time out after 60s and are retried with exponential backoff on
  network errors, HTTP 429 and 5xx (honouring `Retry-After`); responses are
  limited to 512 MiB.

## Development

```bash
make            # list targets
make build      # ./libsonnet-gen
make all        # go vet, golangci-lint, gofmt check, race tests (what CI runs)
make go/lint    # golangci-lint only (version pinned in mise.toml)
make libs/k8s VERSIONS="1.35"
make test/golden
```

See [TESTING.md](TESTING.md) for the test layout.

### Release notes and releases

Every pull request with a user-facing change adds a change note with
[changie](https://changie.dev) (installed by `mise install`). CI fails a pull
request without one, unless it only touches docs, tests, CI or `libs/`, or is
labeled `skip-changelog`.

```bash
make changelog/new                         # add a note: Added, Changed, Removed, Fixed or Security
make changelog/preview                     # release notes of the next version
make release/notes                         # write .changes/<version>.md (VERSION=auto|patch|minor|vX.Y.Z, PRERELEASE=alpha.1)
git add .changes && git commit -m 'release: v0.5.0'
git tag v0.5.0 && git push origin HEAD v0.5.0
```

Pushing the tag runs GoReleaser, which publishes `.changes/<tag>.md` as the
GitHub release notes. Until v1.0.0, breaking changes bump the minor version.

## Limitations

- `openapi`, `jsonschema` and `helm` libraries keep all helpers in one
  `gen.libsonnet`. Referenced schemas are expanded inline, so very large specs
  produce very large files (GitHub's REST API description yields ~330k lines).
- `anyOf`/`oneOf` alternatives are offered as the union of their properties;
  `not`, `if`/`then`/`else` conditions and `patternProperties` names are not
  modelled.
- Nested map helpers (`mapXyz` inside a `mapXyz` transform) are not supported,
  as they rely on `super`. For nested arrays use `std.map` directly:
  ```jsonnet
  lib.mapContainers(function(c) c {
    ports: std.map(function(p) p { containerPort: 8080 }, super.ports),
  })
  ```
