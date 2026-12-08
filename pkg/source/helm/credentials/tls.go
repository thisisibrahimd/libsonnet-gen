package credentials

import (
	"crypto/tls"
	"crypto/x509"
	"os"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// tlsFiles are the TLS settings of a connection.
type tlsFiles struct {
	ca, cert, key string
	insecure      bool
}

func (o Options) tls() tlsFiles {
	return tlsFiles{ca: o.CAFile, cert: o.CertFile, key: o.KeyFile, insecure: o.InsecureSkipTLSVerify}
}

// withDefaults fills unset settings from a repositories.yaml entry.
func (t tlsFiles) withDefaults(e *repoEntry) tlsFiles {
	if t.ca == "" {
		t.ca = e.CAFile
	}
	if t.cert == "" {
		t.cert, t.key = e.CertFile, e.KeyFile
	}
	t.insecure = t.insecure || e.InsecureSkipTLSVerify
	return t
}

// Client returns an HTTP client using the TLS settings of o.
func (o Options) Client() (*fetch.Client, error) {
	return o.tls().client()
}

func (t tlsFiles) client() (*fetch.Client, error) {
	if t.ca == "" && t.cert == "" && !t.insecure {
		return fetch.Default(), nil
	}
	cfg := &tls.Config{InsecureSkipVerify: t.insecure} //nolint:gosec // explicit opt-in
	if t.ca != "" {
		pem, err := os.ReadFile(t.ca)
		if err != nil {
			return nil, xerrors.Newf("reading CA file: %w", err)
		}
		pool := x509.NewCertPool()
		if !pool.AppendCertsFromPEM(pem) {
			return nil, xerrors.Newf("no certificates found in CA file %s", t.ca)
		}
		cfg.RootCAs = pool
	}
	if t.cert != "" || t.key != "" {
		cert, err := tls.LoadX509KeyPair(t.cert, t.key)
		if err != nil {
			return nil, xerrors.Newf("loading client certificate: %w", err)
		}
		cfg.Certificates = []tls.Certificate{cert}
	}
	return fetch.New(fetch.WithTLSConfig(cfg)), nil
}
