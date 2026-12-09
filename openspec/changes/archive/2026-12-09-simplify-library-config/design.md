# Design: simplify-library-config

## Decisions

1. **The name comes from the file name.** `<name>.libsonnet-gen.json` gives the library name; a manifest entry's key does the same job. One source of truth, no mismatch to validate. The name uses the manifest rules: letters, digits, `.`, `_`, `-`, starting with a letter or digit.
2. **One library per file.** Several libraries belong in the manifest, `libsonnet-gen.json`. The suffix keeps both visible in a directory listing.
3. **Outputs are relative to the config file.** `outputDir` was `.` everywhere. Dropping it removes one level of path joining. An empty `output` is allowed only for a single target; the library then lives beside its config, which suits a one-version library and the planned `generate <type> -o DIR`.
4. **Library-level filters and patches.** Every target in the repository used the same prefix, and patches apply to the library, not a version. A target keeps a `prefix` override because some libraries change API groups between versions.
5. **`include` vs `prefix`.** The two filters match different things (schema names vs definition names). Separate keys make the type that owns each one explicit, and validation rejects the wrong one.
6. **One OCI spelling.** `chart: oci://…` is a full reference, as `helm pull` takes it. `repo` is only an http(s) repository or the name of a repository added with `helm repo add`.

## Migration

A throwaway program rewrote `libs/*/config.json`. It hoisted the most common target prefix to the library, kept other prefixes as overrides, and set `patchDir` to the leaf directory under `custom/`, because the patches import `../gen.libsonnet` relative to `_custom/`.
