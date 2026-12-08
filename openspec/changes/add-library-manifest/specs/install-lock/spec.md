# Spec Delta

## Purpose

`libsonnet-gen.lock` records what `install` resolved and produced. It makes installs reproducible and lets libsonnet-gen tell when the generated files, the manifest and upstream sources have drifted apart.

## ADDED Requirements

### Requirement: Lock file location
The lock SHALL be written as `libsonnet-gen.lock` in the project root, whether the manifest is named `libsonnet-gen.json` or `.libsonnet-gen.json`. It is meant to be committed.

#### Scenario: First install
- **WHEN** `install` succeeds in a project without a lock
- **THEN** `<root>/libsonnet-gen.lock` is created

### Requirement: Lock contents
For each library, the lock SHALL record:
- its `path`;
- a digest of its inputs;
- each generated version, with its output directory, its pinned source version (discovered tag, or resolved chart version) where there is one, the sha256 digest of every source it fetched, keyed by redacted URL, and a digest of its generated files.

The lock SHALL also record its format version and the libsonnet-gen version.

#### Scenario: Helm chart without a version
- **WHEN** a Helm entry omits `version` and the newest stable chart is `20.1.0`
- **THEN** the lock records `20.1.0` and the digest of the downloaded chart archive

#### Scenario: Discovered versions
- **WHEN** a GitHub spec generator discovers tags `v1.14.0` and `v1.15.0`
- **THEN** the lock records both versions and the digest of every CRD file fetched for each one

#### Scenario: Local sources
- **WHEN** a library reads a local schema file
- **THEN** the lock records its digest, keyed by its path relative to the project root

### Requirement: Deterministic lock
The lock SHALL be JSON with sorted keys, two-space indentation and a trailing newline. It MUST NOT contain timestamps, absolute paths or anything else that varies between machines or runs with the same result.

#### Scenario: Two machines
- **WHEN** `install --frozen` runs on two different machines with the same manifest and lock
- **THEN** the lock is unchanged on both

#### Scenario: Readable diffs
- **WHEN** one library is added to the manifest and installed
- **THEN** the lock diff only adds that library's entry and changes no other entry

### Requirement: Lock never holds secrets
The lock MUST NOT contain credentials, tokens or authorization headers. Credentials embedded in source URLs (`https://user:pass@host/...`) MUST be removed before a URL is recorded.

#### Scenario: Chart repository URL with credentials
- **WHEN** a library's repository URL contains a username and password
- **THEN** the lock records the URL without them

### Requirement: Atomic and partial updates
The lock SHALL be replaced atomically. A run SHALL update only the entries of libraries it installed or pruned successfully.

#### Scenario: Crash while writing
- **WHEN** the process is killed while the lock is being written
- **THEN** the lock on disk is either the previous version or the new one, and is never truncated

#### Scenario: Partial failure
- **WHEN** one of three libraries fails
- **THEN** the lock updates the two that succeeded, and keeps the failed library's previous entry

### Requirement: Lock compatibility
A lock with an unknown format version, or one that is not valid JSON, MUST be rejected with an error. `install` MUST NOT silently replace it. A lock written by an older libsonnet-gen with the same format version SHALL be read, and its libraries regenerated because the generator version differs.

#### Scenario: Newer lock format
- **WHEN** the lock's format version is newer than this libsonnet-gen supports
- **THEN** `install` fails and tells the user to upgrade libsonnet-gen, and nothing is written

#### Scenario: Merge conflict markers
- **WHEN** the lock contains git conflict markers
- **THEN** `install` fails with a parse error naming the lock file, and suggests resolving the conflict or deleting the lock and running `install --refresh`
