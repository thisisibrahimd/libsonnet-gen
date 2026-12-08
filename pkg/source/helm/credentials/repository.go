package credentials

import (
	"errors"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strings"

	"github.com/mdobak/go-xerrors"

	"sigs.k8s.io/yaml"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// Repository is what is needed to talk to one classic chart repository.
type Repository struct {
	URL         string // base URL of the repository, without credentials
	Host        string
	Credentials Credentials
	Client      *fetch.Client

	passAll   bool
	plainHTTP bool
}

// Header returns the Authorization header for a request to target.
// Credentials are only sent to the repository host unless
// PassCredentialsAll is set, and never over plain http unless PlainHTTP is.
func (r *Repository) Header(target string) http.Header {
	if r.Credentials.Empty() {
		return nil
	}
	u, err := url.Parse(target)
	if err != nil {
		return nil
	}
	if !r.passAll && !strings.EqualFold(u.Host, r.Host) {
		return nil
	}
	if u.Scheme == "http" && !r.plainHTTP {
		return nil
	}
	return http.Header{"Authorization": {r.Credentials.BasicAuth()}}
}

// Repository resolves the URL (repo may also be the name of a repository
// added with `helm repo add`), credentials and TLS settings for a classic
// chart repository.
func (o Options) Repository(repo string) (*Repository, error) {
	entry, err := o.lookupRepo(repo)
	if err != nil {
		return nil, err
	}
	r := &Repository{URL: repo, passAll: o.PassCredentialsAll, plainHTTP: o.PlainHTTP}
	tlsOpts := o.tls()

	switch {
	case entry != nil:
		r.URL = entry.URL
		r.Credentials = Credentials{Username: entry.Username, Password: entry.Password}
		r.passAll = r.passAll || entry.PassCredentialsAll
		tlsOpts = tlsOpts.withDefaults(entry)
	case !fetch.IsURL(repo):
		return nil, xerrors.Newf("chart repository %q is neither a URL nor a repository added with `helm repo add` (looked in %s)", repo, o.repositoryConfigPath())
	}
	if c, ok := o.explicit(); ok {
		r.Credentials = c
	}

	if err := r.parseURL(o.PlainHTTP); err != nil {
		return nil, err
	}
	if r.Client, err = tlsOpts.client(); err != nil {
		return nil, err
	}
	return r, nil
}

// ForURL returns access settings for a chart archive URL: explicit
// credentials are sent to that host only.
func (o Options) ForURL(chartURL string) (*Repository, error) {
	u, err := url.Parse(chartURL)
	if err != nil {
		return nil, err
	}
	base := *u
	base.Path, base.RawQuery = "", ""
	return o.Repository(base.String())
}

// parseURL validates the repository URL, takes credentials embedded in it
// (https://user:pass@host/...) and strips them from URL.
func (r *Repository) parseURL(plainHTTP bool) error {
	u, err := url.Parse(r.URL)
	if err != nil || (u.Scheme != "http" && u.Scheme != "https") {
		return xerrors.Newf("chart repository URL %q must be http(s)", fetch.Redact(r.URL))
	}
	r.Host = u.Host
	if u.User != nil {
		if r.Credentials.Empty() {
			pw, _ := u.User.Password()
			r.Credentials = Credentials{Username: u.User.Username(), Password: pw}
		}
		u.User = nil
		r.URL = u.String()
	}
	if !r.Credentials.Empty() && u.Scheme == "http" && !plainHTTP {
		return xerrors.Newf("refusing to send credentials over plain http to %s (use https or --plain-http)", u.Host)
	}
	return nil
}

// repoEntry is an entry of Helm's repositories.yaml.
type repoEntry struct {
	Name                  string `json:"name"`
	URL                   string `json:"url"`
	Username              string `json:"username"`
	Password              string `json:"password"`
	CertFile              string `json:"certFile"`
	KeyFile               string `json:"keyFile"`
	CAFile                string `json:"caFile"`
	InsecureSkipTLSVerify bool   `json:"insecure_skip_tls_verify"`
	PassCredentialsAll    bool   `json:"pass_credentials_all"`
}

func (o Options) repositoryConfigPath() string {
	if o.RepositoryConfig != "" {
		return o.RepositoryConfig
	}
	if p := os.Getenv("HELM_REPOSITORY_CONFIG"); p != "" {
		return p
	}
	return filepath.Join(ConfigHome(), "repositories.yaml")
}

// lookupRepo finds a repositories.yaml entry by name or URL. It returns nil
// when there is none or Helm's credentials are disabled.
func (o Options) lookupRepo(nameOrURL string) (*repoEntry, error) {
	if o.NoHelmCredentials {
		return nil, nil
	}
	path := o.repositoryConfigPath()
	data, err := os.ReadFile(path)
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, xerrors.Newf("reading Helm repositories file: %w", err)
	}
	var f struct {
		Repositories []repoEntry `json:"repositories"`
	}
	if err := yaml.Unmarshal(data, &f); err != nil {
		return nil, xerrors.Newf("parsing Helm repositories file %s: %w", path, err)
	}
	want := normalizeRepoURL(nameOrURL)
	for i, r := range f.Repositories {
		if r.Name == nameOrURL || normalizeRepoURL(r.URL) == want {
			return &f.Repositories[i], nil
		}
	}
	return nil, nil
}

func normalizeRepoURL(u string) string {
	return strings.TrimSuffix(strings.TrimSpace(u), "/")
}
