## MODIFIED Requirements

### Requirement: Prefix from the generator
Discovered targets SHALL have no `prefix` of their own; the library-level `prefix` SHALL be used. The library-level `patchDir` and `extensionDir` SHALL apply to every discovered target.

#### Scenario: Generator prefix
- **WHEN** a library with a `github` generator sets `"prefix": "^io\\.cert-manager\\..*"`
- **THEN** every discovered version is filtered with that prefix
