# remote-fetch Specification

## Purpose

How libsonnet-gen reads every input: local files, or HTTP(S) downloads with timeouts, retries, a size limit, scoped GitHub authentication and credential redaction.

## Requirements

### Requirement: Paths and URLs
A location with a URL scheme longer than one character SHALL be treated as a URL; anything else SHALL be read as a local file, so Windows paths like `C:\x` are files. `file://` URLs SHALL be read from disk. `http` and `https` SHALL be fetched. Any other scheme MUST fail with `unsupported URL scheme "<s>" in <uri>`.

#### Scenario: Unsupported scheme
- **WHEN** a schema location is `ftp://example.com/s.json`
- **THEN** reading fails with `unsupported URL scheme "ftp" in …`

### Requirement: Timeouts and retries
Each HTTP attempt SHALL time out after 60s. Network errors, timeouts, connection resets, 429 and 5xx responses SHALL be retried up to 3 times. Other 4xx responses, TLS verification errors and context cancellation MUST NOT be retried. Local reads are never retried.

#### Scenario: Flaky server
- **WHEN** a server answers 503 twice and then 200
- **THEN** the fetch succeeds

#### Scenario: Not found
- **WHEN** a server answers 404
- **THEN** the fetch fails at once, without retrying

### Requirement: Backoff
The retry delay SHALL be the `Retry-After` seconds when present (at most 60s), otherwise 500ms doubling per attempt plus up to 50% jitter, at most 30s. Cancellation SHALL interrupt the wait.

#### Scenario: Retry-After
- **WHEN** a 429 response carries `Retry-After: 2`
- **THEN** the next attempt starts after about 2 seconds

### Requirement: Size limit
A response body larger than 512 MiB MUST fail with `<METHOD> <redacted-url>: response exceeds N bytes`.

#### Scenario: Oversized download
- **WHEN** a server returns a body over 512 MiB
- **THEN** the fetch fails without buffering more than the limit plus one byte

### Requirement: HTTP errors
A non-2xx response SHALL fail with `<redacted-url>: unexpected status <code> <text>`, keeping the first 512 bytes of the body for diagnosis.

#### Scenario: Server error
- **WHEN** retries are exhausted on a 500
- **THEN** the error names the redacted URL and status 500

### Requirement: User agent
Every request SHALL send `User-Agent: libsonnet-gen/<version>`.

#### Scenario: Any request
- **WHEN** libsonnet-gen fetches a URL
- **THEN** the server sees `User-Agent: libsonnet-gen/<version>`

### Requirement: GitHub token scope
`GITHUB_TOKEN` SHALL be sent as `Authorization: Bearer <token>` only to `api.github.com`, `raw.githubusercontent.com`, `github.com` and `objects.githubusercontent.com` (case-insensitive), and only when the request has no `Authorization` header already.

#### Scenario: Other host
- **WHEN** `GITHUB_TOKEN` is set and a schema is fetched from `json.schemastore.org`
- **THEN** no `Authorization` header is sent

#### Scenario: GitHub Enterprise
- **WHEN** a URL points at `github.example.com`
- **THEN** the token is not sent

### Requirement: Redaction
URLs in errors and logs SHALL be redacted: user info becomes `REDACTED@`, and the query parameters `token`, `access_token`, `refresh_token`, `password`, `sig`, `signature`, `x-amz-signature` and `x-goog-signature` (case-insensitive) get the value `REDACTED`. Errors MUST NOT contain the raw URL.

#### Scenario: Credentials in a URL
- **WHEN** fetching `https://user:pass@host/x?token=abc` fails
- **THEN** the error shows `https://REDACTED@host/x?token=REDACTED`
