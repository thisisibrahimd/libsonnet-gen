// Package credentials resolves how to authenticate to Helm chart
// repositories and OCI registries: explicit credentials, the logins stored by
// the Helm CLI (repositories.yaml, `helm registry login` and the credential
// stores it references) and TLS settings.
package credentials

import (
	"context"
	"encoding/base64"
	"os"
	"path/filepath"
	"runtime"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// Options configures how charts are fetched from private chart
// repositories and OCI registries.
//
// Credentials are resolved in this order:
//
//  1. Username/Password set here (CLI flags or environment variables
//     referenced from config.json)
//  2. the Helm CLI's own state: repositories.yaml (`helm repo add
//     --username ...`) for chart repositories and the registry config
//     (`helm registry login`) for OCI registries, including credential
//     stores referenced from it (e.g. osxkeychain)
//  3. anonymous access
type Options struct {
	Username string
	Password string

	// TLS settings; when empty, the matching repositories.yaml entry's
	// settings are used.
	CAFile                string
	CertFile              string
	KeyFile               string
	InsecureSkipTLSVerify bool

	// PlainHTTP allows talking to OCI registries over http:// and sending
	// credentials over unencrypted connections.
	PlainHTTP bool
	// PassCredentialsAll sends chart repository credentials to all hosts
	// (e.g. when index.yaml points to chart archives on another domain).
	PassCredentialsAll bool

	// RepositoryConfig and RegistryConfig override the location of Helm's
	// repositories.yaml and registry config.json.
	RepositoryConfig string
	RegistryConfig   string
	// NoHelmCredentials disables reading the Helm CLI's credentials.
	NoHelmCredentials bool

	// CredentialHelper runs a credential store helper referenced from the
	// Helm registry config. Nil runs `docker-credential-<helper> get`.
	CredentialHelper HelperFunc
}

// HelperFunc returns the output of `docker-credential-<helper> get` for
// host, or nil when the store has no credentials for it.
type HelperFunc func(ctx context.Context, helper, host string) ([]byte, error)

// Credentials for a single host.
type Credentials struct {
	Username      string
	Password      string
	IdentityToken string // OAuth2 refresh token (registry logins)
}

// Empty reports whether no credential is set.
func (c Credentials) Empty() bool {
	return c.Username == "" && c.Password == "" && c.IdentityToken == ""
}

// BasicAuth returns the value of a basic Authorization header.
func (c Credentials) BasicAuth() string {
	return "Basic " + base64.StdEncoding.EncodeToString([]byte(c.Username+":"+c.Password))
}

func (o Options) explicit() (Credentials, bool) {
	if o.Username == "" && o.Password == "" {
		return Credentials{}, false
	}
	return Credentials{Username: o.Username, Password: o.Password}, true
}

// ConfigHome returns the Helm CLI's configuration directory, following
// Helm's own lookup: $HELM_CONFIG_HOME, $XDG_CONFIG_HOME/helm, then the
// platform default (~/.config/helm, ~/Library/Preferences/helm,
// %APPDATA%\helm).
func ConfigHome() string {
	if d := os.Getenv("HELM_CONFIG_HOME"); d != "" {
		return d
	}
	if d := os.Getenv("XDG_CONFIG_HOME"); d != "" {
		return filepath.Join(d, "helm")
	}
	home, _ := os.UserHomeDir()
	switch runtime.GOOS {
	case "darwin":
		return filepath.Join(home, "Library", "Preferences", "helm")
	case "windows":
		if d := os.Getenv("APPDATA"); d != "" {
			return filepath.Join(d, "helm")
		}
	}
	return filepath.Join(home, ".config", "helm")
}

// FromConfig combines base (usually from CLI flags) with the auth settings
// of a config file. Values in base take precedence. Credentials are read
// from the environment variables the config names; relative file paths are
// resolved against dir.
func FromConfig(base Options, a *config.HelmAuth, dir string) (Options, error) {
	out := base
	if a == nil {
		return out, nil
	}
	if a.UsernameEnv != "" && out.Username == "" && out.Password == "" {
		user, okU := os.LookupEnv(a.UsernameEnv)
		pass, okP := os.LookupEnv(a.PasswordEnv)
		if !okU || !okP {
			return out, xerrors.Newf("auth: environment variables %s and %s must be set", a.UsernameEnv, a.PasswordEnv)
		}
		out.Username, out.Password = user, pass
	}
	if out.CAFile == "" {
		out.CAFile = fetch.ResolvePath(dir, a.CAFile)
	}
	if out.CertFile == "" {
		out.CertFile = fetch.ResolvePath(dir, a.CertFile)
		out.KeyFile = fetch.ResolvePath(dir, a.KeyFile)
	}
	out.InsecureSkipTLSVerify = out.InsecureSkipTLSVerify || a.InsecureSkipTLSVerify
	out.PlainHTTP = out.PlainHTTP || a.PlainHTTP
	out.PassCredentialsAll = out.PassCredentialsAll || a.PassCredentials
	return out, nil
}
