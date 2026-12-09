# libsonnet-gen — Agent Notes

## What this repo does
Code generator for Jsonnet libraries. Consumes Kubernetes OpenAPI v2/v3, CRDs, JSON Schema, generic OpenAPI (Swagger 2.0, OAS 3.0/3.1) and Helm chart values → produces `.libsonnet` files.

## Key commands
```bash
make                                   # list targets (Cloud Posse style, targets live in tasks/Makefile.*)
make build                             # ./libsonnet-gen
make all                               # lint + race tests (what CI runs)
make test                              # go test ./...
make libs/<name>                       # build, then generate libs/<name>/<name>.libsonnet-gen.json
make libs/<name> VERSIONS="1.27.0"     # regenerate specific versions only
make libs/all                          # regenerate every library (LIBS_PARALLEL=4)
make test/golden                       # regenerate golden fixtures (jsonschema + kubernetes compilers)
make changelog/preview                 # release notes of the next version
make release/notes PRERELEASE=alpha.1  # write .changes/<version>.md, then commit and tag
```

## CLI
- `libsonnet-gen generate --config <file> [versions...]` — any config `type` (kubernetes, jsonschema, openapi, helm)
- `libsonnet-gen generate <type> -o DIR [--name] [--description] [--patch-dir] [--extension-dir]` — one library from flags, written directly into DIR; same files as `--config` with a single target and no output. Flag names equal config keys.
  - `kubernetes (--crds F... | --openapi F...) [--prefix re]`, `jsonschema --schema S`, `openapi --openapi S... [--include re]`
  - `helm --chart <name|oci://...|.tgz|dir> [--repo url|name] [--version v] [--schema-mode auto|schema|infer|merge]` (+ helm auth flags)
- `libsonnet-gen init` writes an empty `libsonnet-gen.json` (never overwrites); `libsonnet-gen validate [--manifest F]` checks it offline and read-only.
- `libsonnet-gen install [name...] [--manifest F] [--jobs N] [--refresh] [--check | --frozen] [--force]` generates every manifest library and keeps `libsonnet-gen.lock` in sync.
- `libsonnet-gen add <name> <source> [--type T] [-o DIR] [generate <type> flags] [--crd-path] [--no-install] [--dry-run]`, `remove <name>... [--keep-files]`, `update [name...]` (bump pinned versions), `outdated [name...] [--json] [--exit-code]`. Manifest edits go through `pkg/manifest` `AddEntry`/`RemoveEntry`/`SetValue` + `Save` (byte-offset, format-preserving, validated, atomic).
- Nothing is written to stdout.
- `--debug`, `--log-format json`; logs go to stderr.
- `generate --config` is required and must name `<name>.libsonnet-gen.json`; the file name is the library name. `output` and relative paths are relative to the config file's directory, not cwd.

## Code generation pipeline
Packages are organized by stage; dependencies only point forward.
```
<name>.libsonnet-gen.json → discovery (optional) → targets → source → schema → compiler → library layout → writer
```
| Stage | Package | Role |
|---|---|---|
| CLI | `cmd/libsonnet-gen/` | flags and I/O only; one file per subcommand |
| config | `pkg/config/` | library file types, naming, defaults, validation (`Problems` carries JSON paths) |
| config | `pkg/manifest/` | `libsonnet-gen.json`: find, parse entries into `config.Config` (inputs from the root, `OutDir` = root/output), cross-library rules, local-reference checks; schema in `schema/libsonnet-gen.schema.json` |
| orchestration | `pkg/pipeline/` | runs the steps of each library type (`steps` table); `Build` generates without writing |
| orchestration | `pkg/install/` | `Plan` (manifest vs lock vs disk, no network) and `Run` (worker pool, pinning, prune, lock merge) |
| config | `pkg/lock/` | `libsonnet-gen.lock`: format, deterministic atomic writes, tree digests |
| discovery | `pkg/discovery/` | versions from GitHub tags (CRDs) or Helm chart versions |
| source | `pkg/source/fetch/` | HTTP/file client: timeouts, retries, size limit, GITHUB_TOKEN only to GitHub hosts, `Redact` |
| source | `pkg/source/helm/` | picks the chart source (repo, OCI, archive, dir); subpackages `chart` (model, archives, subcharts, version selection), `repo` (index.yaml), `registry` (OCI client), `credentials` (Helm CLI logins, credential helpers, TLS), `helmtest` (test helpers) |
| schema | `pkg/schema/` | load/compile JSON Schema (JSON/YAML, lenient regexes), `Sanitize` |
| schema | `pkg/schema/openapi/` | OpenAPI 2.0/3.0/3.1 → JSON Schema |
| schema | `pkg/schema/helmvalues/` | chart → values JSON Schema (values.schema.json, values.yaml inference, merge) |
| schema | `pkg/schema/swagger/`, `pkg/schema/crd/` | Kubernetes OpenAPI / CRDs → resolved definitions |
| compiler | `pkg/compiler/jsonschema/` | JSON Schema → single-file helper library (jsonschema, openapi, helm) |
| compiler | `pkg/compiler/kubernetes/` (+ `model/`, `render/`) | definitions → multi-file group/version/kind library |
| output | `pkg/builder/` (+ `docsonnet/`) | Jsonnet AST, identifiers, `SortFields` |
| output | `pkg/library/` | library directory layout, patches/extensions, main.libsonnet |
| output | `pkg/writer/` | `Format`, all-or-nothing `WriteDir`, atomic `WriteFile` |

## Modifiers model
For each field, the generator creates:
- `withXyz(value)` — replaces the value (for arrays: accepts single or list, wraps if needed)
- `withXyzMixin(value)` — appends to existing value (`+:`)
- For array-of-object fields: nested helpers like `containers: { withName(), withImage() }` that build a single item
- `mapXyz(f)` — maps `std.map(f, super.field)` over each element (all arrays)
- `mapXyzByName(name, transformFunc)` — transforms only the element where `item.name == name` (arrays whose items have a `"name"` property)
- Helper names are sanitized identifiers; the generated object always uses the original key. Name clashes are renamed with a warning.

## Custom patches vs extensions
- **`custom/`** — auto-merged into `main.libsonnet` during generation. Declare at the library level via `"patchDir": "custom/core"` (the leaf dir: patches import `../gen.libsonnet`).
- **`extensions/`** — NOT auto-applied. User must import manually. Declare at the library level via `"extensionDir": "extensions/core"`.

## Toolchain
- Go 1.26.6 (exact, see `go.mod`)
- `go-jsonnet` (go.mod) for formatting and evaluating generated libsonnet in tests
- Managed via `mise.toml` — run `mise install` if tools are missing
- CI: `make all` (go vet, golangci-lint, gofmt check, race tests)
- Lint: golangci-lint v2, config in `.golangci.yml`; `make go/lint`, `make go/lint-fmt` (gofumpt + goimports). `//nolint` needs a specific linter and an explanation.
- Release: `make release/notes`, commit `.changes/<tag>.md`, push the `v*` tag → GoReleaser → GitHub release (notes = `.changes/<tag>.md`) + GHCR Docker images (`.github/workflows/release.yml`); version injected into `pkg/version.Version`. The release fails if the tag has no notes file.
- Change notes: every user-facing change adds one with changie, which CI enforces (`.github/workflows/changelog.yml`). Non-interactive: `CHANGIE_LEGACY_PROMPTS=off changie new -i=false -k Added -b "..." [-m PR=123]`. Kinds: Added, Changed, Removed, Fixed, Security. There is no CHANGELOG.md; each release has only its own notes. Before v1.0.0 nothing bumps the major version (breaking changes bump the minor version). `.changes/v0.4.2.md` is the baseline for the version count.

## Gotchas
- `make libs/*` builds `./libsonnet-gen` first; override with `BINARY=...`.
- The Go task file is `tasks/Makefile.golang`, not `Makefile.go` — `go vet ./...` would try to parse a `.go` file.
- `specGenerator` and manual `specs` are mutually exclusive; unknown fields are rejected. `prefix` (kubernetes) / `include` (openapi) live at the library level, a target may override. OCI charts only as `chart: oci://...`.
- `pkg/config/config_test.go` loads every `libs/*/*.libsonnet-gen.json` — a broken library config fails the tests.
- The writer formats all files before writing anything and deletes generator-owned entries (`gen.libsonnet`, `main.libsonnet`, `_gen/`, `_custom/`, `extensions/`) before writing.
- GitHub auto-discovery needs `GITHUB_TOKEN` for rate limits (60/hr unauth, 5000/hr with token).
- Helm credentials: never put secrets in library files (only `usernameEnv`/`passwordEnv`); don't read Docker config directly — only the Helm CLI's registry config and the credential helpers it names.
- When adding new builder types, update both `String()` output and `Name()` — the Object builder uses child `Name()` as the object key.
- A package has one stage/job; schema packages return compiled schemas and never call a compiler, compilers never fetch.
- Field names that aren't identifiers need bracket notation: use `builder.FieldAccess`/`QuoteString`, never string concatenation.
- No test may need the network; use `httptest` servers.
- Every place that reads a source document (CRD, schema, OpenAPI document, chart archive, OCI chart layer) calls `fetch.Record(ctx, location, body)`; `install` records the digests in the lock and `--frozen` rejects changes through it. Index, tag and token requests are not recorded.
- Errors: create and wrap with `github.com/mdobak/go-xerrors` (`xerrors.New`, `xerrors.Newf("...: %w", err)`), which records a stack trace; use `xerrors.Message(f)` for errors that need none (validation messages, sentinels) and `xerrors.Append` for multi-errors. `errors.Is`/`errors.As` stay stdlib. Don't use `fmt.Errorf`/`errors.New`/`errors.Join`.
- Logging: `log/slog` only, always to stderr. `cmd.SetupLogging` installs a charmbracelet/log handler (text) or slog JSON. Log errors as `slog.Any("error", err)`: multi-errors are listed one per line, and stack traces (this module's frames) are printed with `--debug` in text and always in JSON.
- Collections: `samber/lo` for slice transforms (`lo.Map`, `lo.Filter`, `lo.Without`, `lo.Keys`); `slices.Sorted(maps.Keys(m))` for sorted map keys.
