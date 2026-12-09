# Tasks: simplify-library-config

## 1. Config

- [x] 1.1 Name single-library files `<name>.libsonnet-gen.json`, derive the name, remove `libName`
- [x] 1.2 Remove `outputDir`; resolve `output` against the config's directory; allow an empty output for a single target
- [x] 1.3 Move `prefix`, `patchDir` and `extensionDir` to the library level, keeping a target `prefix` override
- [x] 1.4 Add `include` for openapi; reject `prefix` for non-kubernetes and `include` for non-openapi
- [x] 1.5 Reject `repo: oci://` in targets, the helm generator and the chart source

## 2. Pipeline and CLI

- [x] 2.1 Use the library-level filters and patches in the pipeline and discovery
- [x] 2.2 Make `generate --config` required

## 3. Libraries

- [x] 3.1 Rewrite `libs/*/config.json` as `libs/<name>/<name>.libsonnet-gen.json`
- [x] 3.2 Set `patchDir` for every library with a `custom/` directory
- [x] 3.3 Update `tasks/Makefile.libs`, the scripts and `.gitignore`
- [x] 3.4 Regenerate the libraries with patches and check that they evaluate

## 4. Docs and checks

- [x] 4.1 Tests for naming, filters, outputs and OCI
- [x] 4.2 Update README, AGENTS.md and TESTING.md
- [x] 4.3 Changie notes
- [x] 4.4 `make all` and `openspec validate --all --strict`
- [ ] 4.5 On archive, update the Purpose of `library-config` and `generate-command` to name `<name>.libsonnet-gen.json`
