# helm-credentials Specification

## Purpose

How libsonnet-gen authenticates to private Helm repositories and OCI registries, reusing the Helm CLI's logins, while keeping credentials scoped and out of logs.

## Requirements

### Requirement: Authentication flags
`generate` and `generate helm` SHALL accept `--username` (env `LIBSONNET_GEN_HELM_USERNAME`), `--password-stdin` (first line of stdin; otherwise env `LIBSONNET_GEN_HELM_PASSWORD`), `--ca-file`, `--cert-file`, `--key-file`, `--insecure-skip-tls-verify`, `--plain-http`, `--pass-credentials`, `--repository-config`, `--registry-config` and `--no-helm-credentials`.

#### Scenario: Password from stdin
- **WHEN** `echo "$TOKEN" | libsonnet-gen generate helm --chart app --repo https://charts.example.com -o lib/app --username u --password-stdin` runs
- **THEN** `u` and the token are used for that repository

### Requirement: Flag validation
`--cert-file` and `--key-file` MUST be used together, and a password MUST come with `--username`.

#### Scenario: Password without username
- **WHEN** `LIBSONNET_GEN_HELM_PASSWORD` is set without a username
- **THEN** the command fails with `a password requires --username`

### Requirement: Credential precedence
Credentials SHALL come from, in order: explicit credentials (flags, or the environment variables named in config `auth`), then the Helm CLI's own registry and repository configuration, then anonymous access. `--no-helm-credentials` SHALL skip the Helm CLI's configuration.

#### Scenario: helm registry login reused
- **WHEN** the user ran `helm registry login ghcr.io` and gives no flags
- **THEN** the stored ghcr.io credentials are used

### Requirement: Config auth
Config `auth.usernameEnv`/`passwordEnv` SHALL be used only when no explicit credentials were given. Both variables MUST be set (empty is allowed), else `auth: environment variables X and Y must be set`. CLI values SHALL win over config values, and the boolean settings SHALL be combined with OR.

#### Scenario: Unset variable
- **WHEN** `auth.passwordEnv` names an unset variable
- **THEN** the run fails with `auth: environment variables … must be set`

### Requirement: Helm configuration home
The Helm configuration directory SHALL be `$HELM_CONFIG_HOME`, else `$XDG_CONFIG_HOME/helm`, else the platform default (`~/Library/Preferences/helm` on macOS, `%APPDATA%\helm` on Windows, `~/.config/helm` elsewhere).

#### Scenario: XDG
- **WHEN** only `XDG_CONFIG_HOME=/x` is set
- **THEN** Helm configuration is read from `/x/helm`

### Requirement: Registry credentials
Registry credentials SHALL be read from `--registry-config`, else `$HELM_REGISTRY_CONFIG`, else `<helm home>/registry/config.json`; a missing file means anonymous. For a host, a `credHelpers` entry SHALL win, then `auths`, then `credsStore`. Docker's own `~/.docker/config.json` MUST NOT be read.

#### Scenario: Credential helper
- **WHEN** the registry config names helper `osxkeychain` for `ghcr.io`
- **THEN** `docker-credential-osxkeychain get` is run with `ghcr.io` on stdin

### Requirement: Credential helpers
A credential helper SHALL run with a 30s timeout. Output containing `credentials not found` SHALL mean no credentials. A username of `<token>` SHALL mark the secret as an identity token.

#### Scenario: Identity token
- **WHEN** a helper returns username `<token>`
- **THEN** the secret is used as a refresh token for the registry's token endpoint

### Requirement: Repository configuration
Repository entries SHALL be read from `--repository-config`, else `$HELM_REPOSITORY_CONFIG`, else `<helm home>/repositories.yaml`, and matched by name or by URL (trailing slashes ignored). A matched entry SHALL supply URL, credentials, `pass_credentials_all` and TLS settings not given explicitly. A non-URL repo with no match MUST fail naming the file searched.

#### Scenario: Unknown repository name
- **WHEN** `--repo mycharts` is given and no entry is named `mycharts`
- **THEN** the run fails with `chart repository "mycharts" is neither a URL nor a repository added with helm repo add (looked in …)`

### Requirement: Credentials stay on their host
Repository credentials SHALL be sent only to the repository's host (case-insensitive), unless `passCredentials` is set. Credentials embedded in a repository URL SHALL be used only when no others exist, and SHALL be stripped from the URL.

#### Scenario: Archive on another host
- **WHEN** a repository's index points the archive at a CDN host
- **THEN** the archive is downloaded without credentials

### Requirement: No credentials over plain HTTP
Credentials MUST NOT be sent over `http` unless `--plain-http` (or `plainHttp`) is set, and the run MUST fail with `refusing to send credentials over plain http to <host> (use https or --plain-http)`. Registry authentication over `http` without it MUST fail with `refusing to authenticate over plain http`.

#### Scenario: http repository with password
- **WHEN** `--repo http://charts.local --username u` is given without `--plain-http`
- **THEN** the run fails and no request carries credentials

### Requirement: Registry token exchange
On a 401 the registry client SHALL answer the challenge once. Basic challenges need credentials, else the error `registry X requires credentials` suggests `helm registry login X`. Bearer realms MUST be https (or http with plain HTTP); the default scope SHALL be `repository:<repo>:pull`. Tokens SHALL be cached per host and repository.

#### Scenario: Anonymous pull
- **WHEN** a public registry answers 401 with a Bearer challenge
- **THEN** an anonymous token is fetched from the realm and the pull succeeds

### Requirement: Access denied hint
A 401 or 403 from a registry SHALL add the hint `access to <ref> denied`, suggesting `helm registry login <host>` or `--username`/`--password-stdin`.

#### Scenario: Wrong credentials
- **WHEN** the registry answers 403
- **THEN** the error suggests `helm registry login <host>`

### Requirement: TLS options
A CA file MUST contain PEM certificates, else `no certificates found in CA file`. A client certificate and key SHALL be loaded together. `--insecure-skip-tls-verify` SHALL disable certificate verification.

#### Scenario: Private CA
- **WHEN** `--ca-file ca.pem` is given
- **THEN** servers signed by that CA are trusted
