package credentials

import (
	"bytes"
	"context"
	"encoding/base64"
	"encoding/json"
	"errors"
	"net/url"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"

	"github.com/mdobak/go-xerrors"
)

// registryConfig is Helm's registry config.json (written by
// `helm registry login`).
type registryConfig struct {
	Auths map[string]struct {
		Auth          string `json:"auth"`
		Username      string `json:"username"`
		Password      string `json:"password"`
		IdentityToken string `json:"identitytoken"`
	} `json:"auths"`
	CredsStore  string            `json:"credsStore"`
	CredHelpers map[string]string `json:"credHelpers"`
}

func (o Options) registryConfigPath() string {
	if o.RegistryConfig != "" {
		return o.RegistryConfig
	}
	if p := os.Getenv("HELM_REGISTRY_CONFIG"); p != "" {
		return p
	}
	return filepath.Join(ConfigHome(), "registry", "config.json")
}

// Registry returns the credentials for an OCI registry host: explicit ones,
// else the Helm registry login for host (a per-host credential helper, an
// auths entry, then the default credential store), else none.
func (o Options) Registry(ctx context.Context, host string) (Credentials, error) {
	if c, ok := o.explicit(); ok {
		return c, nil
	}
	if o.NoHelmCredentials {
		return Credentials{}, nil
	}
	cfg, err := o.readRegistryConfig()
	if err != nil || cfg == nil {
		return Credentials{}, err
	}

	if helper := lookupHost(cfg.CredHelpers, host); helper != "" {
		return o.runHelper(ctx, helper, host)
	}
	if c, err := cfg.auth(host); err != nil || !c.Empty() {
		return c, err
	}
	if cfg.CredsStore != "" {
		return o.runHelper(ctx, cfg.CredsStore, host)
	}
	return Credentials{}, nil
}

func (o Options) readRegistryConfig() (*registryConfig, error) {
	path := o.registryConfigPath()
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, xerrors.Newf("reading Helm registry config: %w", err)
	}
	var cfg registryConfig
	if err := json.Unmarshal(data, &cfg); err != nil {
		return nil, xerrors.Newf("parsing Helm registry config %s: %w", path, err)
	}
	return &cfg, nil
}

// auth returns the credentials stored inline for host.
func (cfg *registryConfig) auth(host string) (Credentials, error) {
	for key, a := range cfg.Auths {
		if registryHost(key) != host {
			continue
		}
		c := Credentials{Username: a.Username, Password: a.Password, IdentityToken: a.IdentityToken}
		if a.Auth != "" {
			dec, err := base64.StdEncoding.DecodeString(a.Auth)
			if err != nil {
				return Credentials{}, xerrors.Newf("invalid auth entry for %s in the Helm registry config", host)
			}
			c.Username, c.Password, _ = strings.Cut(string(dec), ":")
		}
		if !c.Empty() {
			return c, nil
		}
	}
	return Credentials{}, nil
}

func (o Options) runHelper(ctx context.Context, helper, host string) (Credentials, error) {
	run := o.CredentialHelper
	if run == nil {
		run = execHelper
	}
	out, err := run(ctx, helper, host)
	if err != nil || len(out) == 0 {
		return Credentials{}, err
	}
	var res struct {
		Username string `json:"Username"`
		Secret   string `json:"Secret"`
	}
	if err := json.Unmarshal(out, &res); err != nil {
		return Credentials{}, xerrors.Newf("credential store %q returned invalid output", helper)
	}
	if res.Username == "<token>" {
		return Credentials{IdentityToken: res.Secret}, nil
	}
	return Credentials{Username: res.Username, Password: res.Secret}, nil
}

// execHelper runs `docker-credential-<helper> get`, the protocol of the
// credential stores `helm registry login` uses.
func execHelper(ctx context.Context, helper, host string) ([]byte, error) {
	ctx, cancel := context.WithTimeout(ctx, 30*time.Second)
	defer cancel()
	cmd := exec.CommandContext(ctx, "docker-credential-"+helper, "get") //nolint:gosec // helper name comes from the user's own Helm registry config
	cmd.Stdin = strings.NewReader(host)
	var stderr bytes.Buffer
	cmd.Stderr = &stderr
	out, err := cmd.Output()
	if err != nil {
		msg := strings.TrimSpace(string(out) + stderr.String())
		if strings.Contains(strings.ToLower(msg), "credentials not found") {
			return nil, nil
		}
		return nil, xerrors.Newf("credential store %q: %w %s", helper, err, msg)
	}
	return out, nil
}

func lookupHost(m map[string]string, host string) string {
	for k, v := range m {
		if registryHost(k) == host {
			return v
		}
	}
	return ""
}

// registryHost normalizes a registry config key ("host", "https://host",
// "https://host/v1/") to its host.
func registryHost(key string) string {
	if strings.Contains(key, "://") {
		if u, err := url.Parse(key); err == nil {
			return u.Host
		}
	}
	host, _, _ := strings.Cut(key, "/")
	return host
}
