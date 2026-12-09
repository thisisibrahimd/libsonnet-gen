# library-writer Specification

## Purpose

How generated files reach the disk: validated and formatted first, stale generated files removed, user files kept.

## Requirements

### Requirement: Validate before writing
Every file of a version SHALL be formatted with the go-jsonnet formatter before anything is written or deleted. If any file is invalid Jsonnet, the write MUST fail with `generated invalid jsonnet in <path>: <err>` and the directory MUST be left unchanged.

#### Scenario: One invalid file
- **WHEN** one of a version's generated files is not valid Jsonnet
- **THEN** no file in that version directory is written or removed

### Requirement: Remove stale generated files
After validation, the generator-owned entries in the version directory SHALL be removed before the new files are written, so files from an older generation do not survive. Other files SHALL be kept.

#### Scenario: Kind removed upstream
- **WHEN** a CRD kind disappears in a new upstream version and the library is regenerated
- **THEN** its old file under `_gen/` is gone

#### Scenario: User file kept
- **WHEN** a version directory contains a user's `README.md`
- **THEN** it is still there after regeneration

### Requirement: Write order and permissions
The version directory SHALL be created if missing. Files SHALL be written in sorted path order with mode 0644 and directories created with 0755. On success the writer SHALL log `wrote library` with the directory and file count.

#### Scenario: Fresh directory
- **WHEN** the output directory does not exist
- **THEN** it is created and every file is written
