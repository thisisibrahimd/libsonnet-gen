## MODIFIED Requirements

### Requirement: Schema filter
The include filter (`--include`, or the config's `include`, where a target's value overrides the library's) SHALL be matched unanchored against schema names, which are processed in sorted order. If no schema matches it MUST fail with `no schemas found (N schemas in document, filter <re>)`.

#### Scenario: No match
- **WHEN** the filter is `^Nope$`
- **THEN** generation fails with `no schemas found`

#### Scenario: Library include
- **WHEN** an `openapi` library sets `"include": "^Pet"` and a target sets none
- **THEN** that target keeps only schemas whose names match `^Pet`
