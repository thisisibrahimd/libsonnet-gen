## MODIFIED Requirements

### Requirement: Authentication flags
`generate` and `generate helm` SHALL accept `--username` (env `LIBSONNET_GEN_HELM_USERNAME`), `--password-stdin` (first line of stdin; otherwise env `LIBSONNET_GEN_HELM_PASSWORD`), `--ca-file`, `--cert-file`, `--key-file`, `--insecure-skip-tls-verify`, `--plain-http`, `--pass-credentials`, `--repository-config`, `--registry-config` and `--no-helm-credentials`.

#### Scenario: Password from stdin
- **WHEN** `echo "$TOKEN" | libsonnet-gen generate helm --chart app --repo https://charts.example.com -o lib/app --username u --password-stdin` runs
- **THEN** `u` and the token are used for that repository
