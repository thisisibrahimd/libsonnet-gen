# library-install Specification

## Purpose

`libsonnet-gen install` generates every library declared in the manifest into its declared `output`. It keeps the generated files, the manifest and the lock file in sync, both locally and in automation.

## Requirements

### Requirement: Install all libraries
`libsonnet-gen install` SHALL generate every version of every library in the manifest into the library's `output`. It creates missing directories, and it SHALL NOT need or read any per-library `<name>.libsonnet-gen.json`.

#### Scenario: Fresh checkout
- **WHEN** a manifest declares libraries `k8s` (path `lib/k8s`) and `redis` (path `lib/redis`), neither directory exists, and `install` runs
- **THEN** both directories are created with their generated files, and `libsonnet-gen.lock` is written next to the manifest

#### Scenario: Generated files match generate
- **WHEN** a library is installed from the manifest
- **THEN** its files are byte-identical to what `libsonnet-gen generate --config` produces from the equivalent `<name>.libsonnet-gen.json`

### Requirement: Skip up-to-date libraries
`install` SHALL skip a library, without network access, when three things match the lock: the library's inputs (its manifest entry, the contents of its patch and extension directories, and the generator version), its pinned versions, and the digest of its generated files on disk.

#### Scenario: Nothing changed
- **WHEN** `install` runs twice in a row
- **THEN** the second run makes no network requests, writes no files, and reports every library as up to date

#### Scenario: Entry changed
- **WHEN** only the `redis` entry changes between runs
- **THEN** only `redis` is regenerated

#### Scenario: Generated file edited by hand
- **WHEN** a generated file under `lib/k8s` is modified and `install` runs
- **THEN** `k8s` is regenerated and the edit is overwritten, with a warning naming the library

#### Scenario: Generator upgraded
- **WHEN** the libsonnet-gen version differs from the one recorded in the lock
- **THEN** every library is regenerated

### Requirement: Prune removed libraries and versions
`install` SHALL delete the generator-owned files of libraries and versions that are in the lock but no longer in the manifest. Generator-owned files are `main.libsonnet`, `gen.libsonnet`, `_gen/`, `_custom/` and `extensions/`. Directories left empty are removed. Other files MUST be left in place.

#### Scenario: Library removed
- **WHEN** `redis` is deleted from the manifest and `install` runs
- **THEN** the generated files under `lib/redis` are deleted, `lib/redis` is removed if it is now empty, and `redis` is removed from the lock

#### Scenario: User files kept
- **WHEN** a pruned library's directory also contains `README.md`
- **THEN** `README.md` and its directory remain, and a warning says the directory was not removed

#### Scenario: Version removed
- **WHEN** a library's spec for output `1.27` is removed from the manifest
- **THEN** the generated files of `<path>/1.27` are deleted, and the other versions are untouched

### Requirement: Protect existing directories
`install` MUST NOT overwrite generator-owned files in a library path that the lock does not record, unless `--force` is given.

#### Scenario: Adopting an existing directory
- **WHEN** a new manifest entry points to `lib/k8s`, which already contains a `main.libsonnet`, and `lib/k8s` is not in the lock
- **THEN** `install` fails for that library and suggests `--force`; other libraries still install

#### Scenario: Forced adoption
- **WHEN** the same `install` runs with `--force`
- **THEN** the library is generated into `lib/k8s` and recorded in the lock

### Requirement: Select libraries
`install <name>...` SHALL install only the named libraries, and SHALL NOT prune anything. An unknown name MUST fail before any work starts.

#### Scenario: One library
- **WHEN** `libsonnet-gen install k8s` runs
- **THEN** only `k8s` is checked and generated, and the lock entries of other libraries are unchanged

#### Scenario: Unknown name
- **WHEN** `libsonnet-gen install nope` runs
- **THEN** the command fails, listing the library names in the manifest

### Requirement: Use pinned versions
`install` SHALL use the versions pinned in the lock for libraries whose inputs have not changed: versions discovered by a spec generator, and chart versions resolved from an empty `version`. `--refresh` SHALL re-resolve them and update the lock.

#### Scenario: New upstream release
- **WHEN** a library uses a GitHub spec generator, a new tag is published upstream, and `install` runs
- **THEN** the pinned versions are used and the new tag is not generated

#### Scenario: Refresh
- **WHEN** `install --refresh` runs after the new tag is published
- **THEN** versions are discovered again, the new version is generated, versions that fall out of `versionLimit` are pruned, and the lock is updated

### Requirement: Check mode
`install --check` SHALL write nothing and make no network requests. It reports every library whose manifest entry, inputs, generator version or files on disk do not match the lock, and every locked library missing from the manifest. It exits non-zero when any are found.

#### Scenario: In sync
- **WHEN** `install --check` runs right after a successful `install`
- **THEN** it exits 0

#### Scenario: Out of sync
- **WHEN** an entry was edited without running `install`, and a generated file was changed by hand
- **THEN** `install --check` exits non-zero, listing both libraries with the reason for each

### Requirement: Frozen mode
`install --frozen` SHALL generate exactly what the lock records, and MUST NOT modify the lock. It fails when the manifest and lock disagree, or when a fetched source's digest differs from the digest in the lock.

#### Scenario: Reproducible CI build
- **WHEN** `install --frozen` runs in a fresh clone with a manifest and lock that agree
- **THEN** the generated files are identical to the committed ones

#### Scenario: Upstream content changed
- **WHEN** a CRD URL now returns different content than the digest recorded in the lock
- **THEN** that library fails with an error naming the URL and both digests, and its files are left unchanged

#### Scenario: Manifest ahead of lock
- **WHEN** an entry was edited without updating the lock
- **THEN** `install --frozen` fails before fetching anything, naming the library

### Requirement: Failures are isolated
A library that fails SHALL NOT stop the others. Its files on disk and its lock entry SHALL stay as they were. `install` exits non-zero and lists every failure at the end.

#### Scenario: One chart unreachable
- **WHEN** `redis` fails to download and `k8s` succeeds
- **THEN** `k8s` is installed and locked, `redis` keeps its previous files and lock entry, and the command exits non-zero, reporting the `redis` error

#### Scenario: Interrupted run
- **WHEN** `install` is interrupted with Ctrl-C while generating
- **THEN** no library directory is left half-written, and the lock records only the libraries that completed

### Requirement: Parallel installation
`install` SHALL install libraries concurrently, limited by `--jobs` (default 4). The resulting files and lock MUST be the same for any `--jobs` value.

#### Scenario: Serial and parallel runs
- **WHEN** `install --jobs 1` and `install --jobs 8` run from the same clean state
- **THEN** the generated files and lock files are byte-identical

### Requirement: Install summary
`install` SHALL log, on stderr, one line per library with its outcome (generated, up to date, pruned or failed), and a final summary with the count of each outcome. Stdout SHALL stay empty.

#### Scenario: Mixed outcomes
- **WHEN** an install generates one library, skips two and prunes one
- **THEN** the summary reports 1 generated, 2 up to date, 1 pruned and 0 failed
