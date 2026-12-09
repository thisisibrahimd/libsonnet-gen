# Design

## Context

`add-library-manifest` defines `libsonnet-gen.json`, `libsonnet-gen.lock`, `init`, `validate` and `install`, with these building blocks (see its design.md):

- `manifest.Find` and `manifest.Load`, returning `[]Problem{Path, Library, Msg}`;
- `pkg/lock` with deterministic, atomic writes;
- `pkg/install.Plan` (no network) and `Run` (worker pool, prune, lock merge);
- pinning through `SpecGenerator.Versions` and `Helm.Version`, and `--refresh` to re-resolve.

This change adds commands that edit the manifest and report on it. It reuses those blocks and adds no new state.

## Goals / Non-Goals

**Goals:**
- Add, remove and update libraries without hand-editing JSON.
- Manifest edits that a reviewer can read: one entry changes, nothing else moves.
- A read-only `outdated` report that automation can consume.

**Non-Goals:**
- Interactive prompts or wizards.
- Version ranges (`^1.2`): the generator only supports exact versions or newest stable.
- Editing `config.json` files.

## Decisions

### 1. Format-preserving editor

`encoding/json` decodes objects into maps and loses key order, so re-marshalling the manifest would reorder every entry and rewrite the file. Instead, `pkg/manifest` gets a small editor that works on byte offsets:

- It scans the document with `json.Decoder.Token` and `InputOffset` to find the span of the `libraries` object, of each member, and of nested values.
- Operations: insert a member at the end of `libraries`, delete a member (including its separator comma), and replace a value at a JSON path (for `update --bump`).
- New text is marshalled with `json.MarshalIndent` using the indentation detected from the existing file (the first indented line; two spaces if none), and re-indented to the nesting depth.
- After every edit the result is parsed with `manifest.Load`. If it fails to parse or validate, nothing is written.
- The file is replaced with `writer.WriteFile` (atomic).

*Alternative:* re-marshal the whole manifest. Rejected: reorders keys and turns a one-line change into a whole-file diff. *Alternative:* a third-party JSON patch library (for example tidwall/sjson). Rejected: AGENTS.md prefers no new dependency, and the needed operations are small.

### 2. Source inference

`pkg/manifest/infer.Entry(ctx, name, source, flags, client)` returns a manifest entry. It is a config-stage package: it may fetch one probe document but never calls a compiler or writes files. Order:

1. `source` starts with `oci://`, or `--repo` is set: `helm`, `chart = source`.
2. `source` is a local directory containing `Chart.yaml`, or a file ending in `.tgz`: `helm` with a local chart.
3. `source` matches `config.ParseGitHubRepo`: `kubernetes` with a `github` spec generator. `--crd-path` is required. Without `--prefix`, inference lists the newest matching tag, reads its CRD files, and derives the prefix from their groups: one group `a.b.c` gives `^c\.b\.a\..*`; several give an alternation. With no CRDs found it fails and asks for `--crd-path`.
4. Any other URL or file: fetch it once through `fetch.Client` and probe:
   - a `swagger` or `openapi` field: `openapi`;
   - a YAML document with `kind: CustomResourceDefinition`: `kubernetes` with `crds: [source]`, prefix derived as above;
   - anything else that parses as JSON or YAML: `jsonschema`.

An unparseable probe fails with a message suggesting `--type`. `--type` skips inference and uses the flags only.

### 3. Listing versions without generating

`outdated`, `update --bump` and prefix inference need candidate versions but not CRD trees. `pkg/discovery` gets a list-only function per generator:

- GitHub: the existing tag walk filtered by `includeVersions`, without tree lookups or dedupe; returns tag names newest first in API order.
- Helm: `helm.ListVersions` sorted by `chart.SortVersions` and filtered.

The newest candidate is the first element. For a Helm entry without a spec generator, `includeVersions` is the generator default (`^v?\d+\.\d+\.\d+$`).

### 4. remove and update reuse install

- `remove` edits the manifest, then calls `install.Run` restricted to the removed names. Because they are absent from the manifest but present in the lock, `Plan` produces prune actions only. `--keep-files` skips `Run` and only deletes the lock entries.
- `update` calls `install.Run` restricted to the selected names with refresh enabled for them, so floating versions are re-resolved and the lock entries rewritten. Other libraries keep their pins.
- `update --bump` first rewrites pinned versions with the editor (decision 1), using the list-only discovery (decision 3), then runs the same install.

So pruning, lock merging and failure isolation have one implementation.

### 5. outdated output

- Table on stdout: `NAME  CURRENT  LATEST  STATUS`, one row per library (or per version for spec generators, with `missing` rows for newer versions not generated yet). Logs stay on stderr.
- `--json`: an array of `{name, current, latest, status, error?}` objects, sorted by name.
- Status values: `up-to-date`, `outdated`, `missing`, `not-updatable` (static URLs, local files), `error`.
- Current version comes from the lock; without a lock, from the manifest pin; otherwise empty.
- Exit 0 by default; `--exit-code` returns 1 when any row is `outdated`, `missing` or `error`. A listing error marks that row `error` and is logged, but does not stop other rows.

### 6. CLI layout

`cmd/libsonnet-gen/add.go`, `remove.go`, `update.go`, `outdated.go`. All take `--manifest` and use `manifest.Find` like `install`. `add` and `update` accept the Helm authentication flags.

## Risks / Trade-offs

- **[Risk]** The byte-offset editor mis-handles unusual formatting (single-line manifests, CRLF). → Golden tests over compact, indented, tab-indented and CRLF manifests; the post-edit `Load` check refuses to write a broken file.
- **[Risk]** Prefix inference for GitHub sources costs API calls. → Only when `--prefix` is omitted; uses `GITHUB_TOKEN` like discovery.
- **[Trade-off]** `outdated` uses API order for GitHub tags, like discovery, so a repository that tags old branches late can report a non-semver "latest". → Documented; matches what `install --refresh` would pick.
- **[Trade-off]** `add` installs by default, which needs the network. → `--no-install` for offline edits.

## Open Questions

- Should `add` refuse sources whose probe needs credentials it does not have, or write the entry anyway with `--no-install`? Proposed: fail, and suggest `--type` plus `--no-install`.
