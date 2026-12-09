# Spec Delta

## Purpose

How `add`, `remove` and `update --bump` write the manifest: minimal, format-preserving and atomic edits.

## ADDED Requirements

### Requirement: Minimal edits
A manifest edit SHALL change only the affected entry or value. Key order, indentation, other entries and top-level keys such as `$schema` MUST stay byte-for-byte the same.

#### Scenario: Add to a hand-formatted manifest
- **WHEN** a manifest indented with tabs has entries `b` and `a`, in that order, and `add c …` runs
- **THEN** `b` and `a` are unchanged and in the same order, and `c` is appended, indented with tabs

#### Scenario: Remove the last entry
- **WHEN** `remove` deletes the last entry of `libraries`
- **THEN** the result is valid JSON with no trailing comma, and the other lines are unchanged

### Requirement: Indentation of new text
New entries SHALL use the indentation found in the existing file, or two spaces when none is found.

#### Scenario: Compact manifest
- **WHEN** the manifest is a single line
- **THEN** the new entry is inserted using two-space indentation and the file stays valid

### Requirement: Validated and atomic
The edited manifest SHALL be validated with the same rules as `validate` before it is written, and written atomically. If validation fails, the manifest on disk MUST be unchanged.

#### Scenario: Interrupted edit
- **WHEN** the process is killed while the manifest is written
- **THEN** the manifest is either the old file or the new one

### Requirement: Same manifest discovery
Editing commands SHALL find the manifest like `install`: either file name, the parent-directory search, and `--manifest`.

#### Scenario: Hidden manifest
- **WHEN** the project uses `.libsonnet-gen.json`
- **THEN** `add` edits `.libsonnet-gen.json`
