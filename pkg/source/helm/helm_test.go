package helm_test

import (
	"bytes"
	"context"
	"crypto/sha256"
	"encoding/base64"
	"encoding/hex"
	"fmt"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync/atomic"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/helmtest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/registry"
)

func TestRepo_FetchWithBasicAuth(t *testing.T) {
	helmtest.Isolate(t)
	chart := helmtest.Chart(t, "app", "1.2.0")
	var otherHostAuth atomic.Value
	other := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		otherHostAuth.Store(r.Header.Get("Authorization"))
		_, _ = w.Write(chart)
	}))
	defer other.Close()

	srv := httptest.NewTLSServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		user, pass, ok := r.BasicAuth()
		if !ok || user != "u" || pass != "p" {
			w.WriteHeader(http.StatusUnauthorized)
			return
		}
		switch r.URL.Path {
		case "/charts/index.yaml":
			fmt.Fprintf(w, `apiVersion: v1
entries:
  app:
    - version: 2.0.0-rc.1
      urls: [app-2.0.0-rc.1.tgz]
    - version: 1.2.0
      urls: [app-1.2.0.tgz]
    - version: 1.1.0
      urls: [%s/app-1.1.0.tgz]
`, other.URL)
		case "/charts/app-1.2.0.tgz":
			_, _ = w.Write(chart)
		default:
			http.NotFound(w, r)
		}
	}))
	defer srv.Close()

	caFile := filepath.Join(t.TempDir(), "ca.pem")
	writeCA(t, srv, caFile)

	auth := credentials.Options{Username: "u", Password: "p", CAFile: caFile}
	repo := srv.URL + "/charts"

	// latest stable is selected, relative URL resolved against the repo
	c, err := helm.Load(context.Background(), helm.Source{Chart: "app", Repo: repo}, auth)
	require.NoError(t, err)
	assert.Equal(t, "1.2.0", c.Metadata.Version)

	// credentials are not sent to another host...
	_, _ = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: repo, Version: "1.1.0"}, auth)
	assert.Equal(t, "", otherHostAuth.Load())

	// ...unless passCredentials is set (plain http needs an explicit opt-in)
	auth.PassCredentialsAll, auth.PlainHTTP = true, true
	_, _ = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: repo, Version: "v1.1.0"}, auth)
	assert.NotEqual(t, "", otherHostAuth.Load())

	versions, err := helm.ListVersions(context.Background(), repo, "app", credentials.Options{Username: "u", Password: "p", CAFile: caFile})
	require.NoError(t, err)
	assert.Equal(t, []string{"2.0.0-rc.1", "1.2.0", "1.1.0"}, versions)

	_, err = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: repo}, credentials.Options{CAFile: caFile})
	require.ErrorContains(t, err, "401")
	_, err = helm.Load(context.Background(), helm.Source{Chart: "missing", Repo: repo}, credentials.Options{Username: "u", Password: "p", CAFile: caFile})
	require.ErrorContains(t, err, "not found")
}

func writeCA(t *testing.T, srv *httptest.Server, path string) {
	t.Helper()
	var buf bytes.Buffer
	for _, c := range srv.TLS.Certificates {
		for _, der := range c.Certificate {
			buf.WriteString("-----BEGIN CERTIFICATE-----\n")
			buf.WriteString(base64.StdEncoding.EncodeToString(der))
			buf.WriteString("\n-----END CERTIFICATE-----\n")
		}
	}
	require.NoError(t, os.WriteFile(path, buf.Bytes(), 0o644))
}

func TestRepo_UsesHelmRepositoriesFile(t *testing.T) {
	home := helmtest.Isolate(t)
	chart := helmtest.Chart(t, "app", "1.0.0")
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if u, p, _ := r.BasicAuth(); u != "helmuser" || p != "helmpass" {
			w.WriteHeader(http.StatusUnauthorized)
			return
		}
		if r.URL.Path == "/index.yaml" {
			_, _ = w.Write([]byte("entries:\n  app:\n    - version: 1.0.0\n      urls: [app-1.0.0.tgz]\n"))
			return
		}
		_, _ = w.Write(chart)
	}))
	defer srv.Close()

	require.NoError(t, os.WriteFile(filepath.Join(home, "repositories.yaml"), []byte(fmt.Sprintf(`apiVersion: ""
repositories:
  - name: mycompany
    url: %s/
    username: helmuser
    password: helmpass
`, srv.URL)), 0o600))

	// plain http + stored credentials needs --plain-http
	_, err := helm.Load(context.Background(), helm.Source{Chart: "app", Repo: "mycompany"}, credentials.Options{})
	require.ErrorContains(t, err, "plain http")

	// by name
	c, err := helm.Load(context.Background(), helm.Source{Chart: "app", Repo: "mycompany"}, credentials.Options{PlainHTTP: true})
	require.NoError(t, err)
	assert.Equal(t, "app", c.Metadata.Name)

	// by URL
	_, err = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: srv.URL}, credentials.Options{PlainHTTP: true})
	require.NoError(t, err)

	// opting out of Helm's credentials
	_, err = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: srv.URL}, credentials.Options{PlainHTTP: true, NoHelmCredentials: true})
	require.ErrorContains(t, err, "401")

	_, err = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: "unknown"}, credentials.Options{})
	require.ErrorContains(t, err, "helm repo add")
}

type fakeRegistry struct {
	t        *testing.T
	srv      *httptest.Server
	user     string
	pass     string
	refresh  string
	chart    []byte
	corrupt  bool
	tokenReq atomic.Int32
}

func newFakeRegistry(t *testing.T, chart []byte) *fakeRegistry {
	f := &fakeRegistry{t: t, chart: chart}
	f.srv = httptest.NewServer(http.HandlerFunc(f.serve))
	t.Cleanup(f.srv.Close)
	return f
}

func (f *fakeRegistry) host() string { return strings.TrimPrefix(f.srv.URL, "http://") }

func (f *fakeRegistry) serve(w http.ResponseWriter, r *http.Request) {
	if r.URL.Path == "/token" {
		f.tokenReq.Add(1)
		assert.Equal(f.t, "repository:charts/app:pull", r.FormValue("scope"))
		if r.Method == http.MethodPost {
			if r.FormValue("refresh_token") != f.refresh || f.refresh == "" {
				w.WriteHeader(http.StatusUnauthorized)
				return
			}
		} else if f.user != "" {
			if u, p, _ := r.BasicAuth(); u != f.user || p != f.pass {
				w.WriteHeader(http.StatusUnauthorized)
				return
			}
		}
		_, _ = w.Write([]byte(`{"token": "tok"}`))
		return
	}

	if r.Header.Get("Authorization") != "Bearer tok" {
		w.Header().Set("WWW-Authenticate", fmt.Sprintf(`Bearer realm="%s/token",service="fake",scope="repository:charts/app:pull"`, f.srv.URL))
		w.WriteHeader(http.StatusUnauthorized)
		return
	}

	sum := sha256.Sum256(f.chart)
	digest := "sha256:" + hex.EncodeToString(sum[:])
	switch r.URL.Path {
	case "/v2/charts/app/tags/list":
		if r.URL.Query().Get("last") == "" {
			w.Header().Set("Link", `</v2/charts/app/tags/list?n=1000&last=1.0.0>; rel="next"`)
			_, _ = w.Write([]byte(`{"tags": ["1.0.0", "1.1.0+build.1"]}`))
			return
		}
		_, _ = w.Write([]byte(`{"tags": ["0.9.0", "2.0.0-beta.1"]}`))
	case "/v2/charts/app/manifests/1.1.0_build.1", "/v2/charts/app/manifests/1.0.0":
		assert.Equal(f.t, registry.ManifestMediaType, r.Header.Get("Accept"))
		fmt.Fprintf(w, `{"schemaVersion": 2, "layers": [{"mediaType": "application/vnd.cncf.helm.config.v1+json", "digest": "sha256:00"}, {"mediaType": %q, "digest": %q}]}`, registry.ChartLayerMediaType, digest)
	case "/v2/charts/app/blobs/" + digest:
		data := f.chart
		if f.corrupt {
			data = append([]byte{}, data...)
			data[len(data)-1] ^= 0xff
		}
		_, _ = w.Write(data)
	default:
		http.NotFound(w, r)
	}
}

func writeRegistryConfig(t *testing.T, home, content string) {
	t.Helper()
	require.NoError(t, os.MkdirAll(filepath.Join(home, "registry"), 0o700))
	require.NoError(t, os.WriteFile(filepath.Join(home, "registry", "config.json"), []byte(content), 0o600))
}

func TestOCI_AnonymousPullAndTags(t *testing.T) {
	helmtest.Isolate(t)
	reg := newFakeRegistry(t, helmtest.Chart(t, "app", "1.1.0+build.1"))
	auth := credentials.Options{PlainHTTP: true}

	versions, err := helm.ListVersions(context.Background(), "", "oci://"+reg.host()+"/charts/app", auth)
	require.NoError(t, err)
	assert.Equal(t, []string{"2.0.0-beta.1", "1.1.0+build.1", "1.0.0", "0.9.0"}, versions)

	// latest stable, "+" mapped to "_" in the tag
	c, err := helm.Load(context.Background(), helm.Source{Chart: "oci://" + reg.host() + "/charts/app"}, auth)
	require.NoError(t, err)
	assert.Equal(t, "app", c.Metadata.Name)

	// OCI is spelled only as the chart
	_, err = helm.Load(context.Background(), helm.Source{Chart: "app", Repo: "oci://" + reg.host() + "/charts"}, auth)
	require.ErrorContains(t, err, "set chart to oci://")
	_, err = helm.ListVersions(context.Background(), "oci://"+reg.host()+"/charts", "app", auth)
	require.ErrorContains(t, err, "set chart to oci://")

	_, err = helm.Load(context.Background(), helm.Source{Chart: "oci://" + reg.host() + "/charts/app:1.0.0"}, auth)
	require.NoError(t, err)

	reg.corrupt = true
	_, err = helm.Load(context.Background(), helm.Source{Chart: "oci://" + reg.host() + "/charts/app", Version: "1.0.0"}, auth)
	require.ErrorContains(t, err, "digest mismatch")
}

func TestOCI_CredentialsFromHelmRegistryLogin(t *testing.T) {
	home := helmtest.Isolate(t)
	reg := newFakeRegistry(t, helmtest.Chart(t, "app", "1.0.0"))
	reg.user, reg.pass = "robot", "s3cret"
	src := helm.Source{Chart: "oci://" + reg.host() + "/charts/app", Version: "1.0.0"}

	_, err := helm.Load(context.Background(), src, credentials.Options{PlainHTTP: true})
	require.ErrorContains(t, err, "helm registry login")

	// what `helm registry login` writes
	writeRegistryConfig(t, home, fmt.Sprintf(`{"auths": {%q: {"auth": %q}}}`,
		reg.host(), base64.StdEncoding.EncodeToString([]byte("robot:s3cret"))))
	_, err = helm.Load(context.Background(), src, credentials.Options{PlainHTTP: true})
	require.NoError(t, err)

	// explicit credentials override the Helm login
	_, err = helm.Load(context.Background(), src, credentials.Options{PlainHTTP: true, Username: "robot", Password: "wrong"})
	require.Error(t, err)

	// refresh tokens (identitytoken) use the OAuth2 token exchange
	reg.user, reg.refresh = "", "refresh-me"
	writeRegistryConfig(t, home, fmt.Sprintf(`{"auths": {"https://%s": {"identitytoken": "refresh-me"}}}`, reg.host()))
	_, err = helm.Load(context.Background(), src, credentials.Options{PlainHTTP: true})
	require.NoError(t, err)
}

func TestOCI_CredentialStoreFromHelmConfig(t *testing.T) {
	home := helmtest.Isolate(t)
	reg := newFakeRegistry(t, helmtest.Chart(t, "app", "1.0.0"))
	reg.user, reg.pass = "kc-user", "kc-pass"

	var calledWith []string
	helper := func(_ context.Context, helper, host string) ([]byte, error) {
		calledWith = append(calledWith, helper+"|"+host)
		return []byte(`{"ServerURL": "x", "Username": "kc-user", "Secret": "kc-pass"}`), nil
	}

	// helm registry login on macOS stores the secret in the keychain and
	// only records the store
	writeRegistryConfig(t, home, fmt.Sprintf(`{"auths": {%q: {}}, "credsStore": "osxkeychain"}`, reg.host()))
	_, err := helm.Load(context.Background(), helm.Source{Chart: "oci://" + reg.host() + "/charts/app", Version: "1.0.0"}, credentials.Options{PlainHTTP: true, CredentialHelper: helper})
	require.NoError(t, err)
	assert.Equal(t, []string{"osxkeychain|" + reg.host()}, calledWith)
}

func TestOCI_RefusesCredentialsOverPlainHTTP(t *testing.T) {
	helmtest.Isolate(t)
	reg := newFakeRegistry(t, helmtest.Chart(t, "app", "1.0.0"))
	// without PlainHTTP the client speaks https to the plain http server
	_, err := helm.Load(context.Background(), helm.Source{Chart: "oci://" + reg.host() + "/charts/app", Version: "1.0.0"}, credentials.Options{Username: "a", Password: "b"})
	require.Error(t, err)
	assert.Equal(t, int32(0), reg.tokenReq.Load())
}

func TestRepo_IndexPointingToOCI(t *testing.T) {
	helmtest.Isolate(t)
	reg := newFakeRegistry(t, helmtest.Chart(t, "app", "1.0.0"))
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		// like Bitnami's index.yaml since its charts moved to an OCI registry
		fmt.Fprintf(w, "entries:\n  app:\n    - version: 1.0.0\n      urls: [oci://%s/charts/app:1.0.0]\n", reg.host())
	}))
	defer srv.Close()

	c, err := helm.Load(context.Background(), helm.Source{Chart: "app", Repo: srv.URL}, credentials.Options{PlainHTTP: true})
	require.NoError(t, err)
	assert.Equal(t, "app", c.Metadata.Name)
}
