# Tasks: unify-generate-commands

## 1. Commands

- [x] 1.1 Shared type flags (`typeflags.go`), named after the config keys
- [x] 1.2 `generate kubernetes|jsonschema|openapi|helm` building a single-target config written into `-o`
- [x] 1.3 Remove the top-level `jsonschema`, `openapi` and `helm` commands and stdout output
- [x] 1.4 Remove `writer.WriteFile`; unexport the pipeline single-file helpers

## 2. Tests and docs

- [x] 2.1 Parity test: `generate <type>` and `generate --config` write identical trees for every type
- [x] 2.2 Error cases, removed commands, empty stdout
- [x] 2.3 README and AGENTS.md
- [x] 2.4 Changie notes
- [x] 2.5 `make all` and `openspec validate --all --strict`
- [ ] 2.6 On archive, update the Purpose of `generate-command` and `cli`, and delete the emptied `single-file-commands` spec
