// Package registry is a minimal OCI distribution client for Helm charts:
// it lists chart versions (tags) and pulls chart archives, authenticating
// with basic auth or bearer tokens.
package registry

import (
	"context"
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"net/url"
	"regexp"
	"strings"
	"sync"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/chart"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

// Media types of Helm charts stored in OCI registries.
const (
	ManifestMediaType   = "application/vnd.oci.image.manifest.v1+json"
	ChartLayerMediaType = "application/vnd.cncf.helm.chart.content.v1.tar+gzip"
)

// Ref is a chart reference in an OCI registry.
type Ref struct {
	Host string // registry host[:port]
	Repo string // repository path, e.g. org/charts/name
	Tag  string
}

func (r Ref) String() string {
	s := "oci://" + r.Host + "/" + r.Repo
	if r.Tag != "" {
		s += ":" + r.Tag
	}
	return s
}

// ParseRef parses oci://host/path/name[:tag]. version, when set, overrides
// the tag. Helm stores "+" in versions as "_" in tags.
func ParseRef(ref, version string) (Ref, error) {
	rest, ok := strings.CutPrefix(ref, "oci://")
	if !ok {
		return Ref{}, xerrors.Newf("invalid OCI reference %q", ref)
	}
	host, repo, ok := strings.Cut(rest, "/")
	if !ok || host == "" || repo == "" {
		return Ref{}, xerrors.Newf("invalid OCI reference %q: expected oci://<registry>/<repository>", ref)
	}
	if strings.Contains(repo, "@") {
		return Ref{}, xerrors.Newf("OCI digest references are not supported, use a version tag: %q", ref)
	}
	tag := ""
	if i := strings.LastIndex(repo, ":"); i > strings.LastIndex(repo, "/") {
		repo, tag = repo[:i], repo[i+1:]
	}
	if version != "" {
		tag = version
	}
	return Ref{Host: host, Repo: strings.Trim(repo, "/"), Tag: toTag(tag)}, nil
}

func toTag(version string) string { return strings.ReplaceAll(version, "+", "_") }
func fromTag(tag string) string   { return strings.ReplaceAll(tag, "_", "+") }
func repoKey(ref Ref) string      { return ref.Host + "/" + ref.Repo }

func isAuthError(status int) bool {
	return status == http.StatusUnauthorized || status == http.StatusForbidden
}

// allowedScheme reports whether u may be used to send credentials: https,
// or http when plain http was explicitly allowed.
func allowedScheme(u *url.URL, plainHTTP bool) bool {
	return u.Scheme == "https" || (u.Scheme == "http" && plainHTTP)
}

// Client talks to OCI registries.
type Client struct {
	opts   credentials.Options
	http   *fetch.Client
	scheme string

	mu     sync.Mutex
	tokens map[string]string // "host/repo" -> Authorization header value
}

// New returns a client using the credentials and TLS settings of opts.
func New(opts credentials.Options) (*Client, error) {
	httpClient, err := opts.Client()
	if err != nil {
		return nil, err
	}
	scheme := "https"
	if opts.PlainHTTP {
		scheme = "http"
	}
	return &Client{opts: opts, http: httpClient, scheme: scheme, tokens: map[string]string{}}, nil
}

// Pull downloads the chart archive of ref (the newest stable version when
// ref has no tag) and verifies its digest.
func (c *Client) Pull(ctx context.Context, ref Ref) ([]byte, error) {
	if ref.Tag == "" {
		versions, err := c.Tags(ctx, ref)
		if err != nil {
			return nil, err
		}
		v, err := chart.SelectVersion(versions, "")
		if err != nil {
			return nil, xerrors.Newf("%s: %w", ref, err)
		}
		ref.Tag = toTag(v)
	}

	slog.Info("pulling chart", slog.String("ref", ref.String()))
	digest, err := c.chartDigest(ctx, ref)
	if err != nil {
		return nil, err
	}
	algo, want, ok := strings.Cut(digest, ":")
	if !ok || algo != "sha256" {
		return nil, xerrors.Newf("%s: unsupported layer digest %q", ref, digest)
	}
	blob, _, err := c.get(ctx, ref, c.url(ref, "blobs/"+digest), "")
	if err != nil {
		return nil, err
	}
	if sum := sha256.Sum256(blob); hex.EncodeToString(sum[:]) != want {
		return nil, xerrors.Newf("%s: chart digest mismatch (expected %s)", ref, digest)
	}
	if err := fetch.Record(ctx, ref.String(), blob); err != nil {
		return nil, err
	}
	return blob, nil
}

// chartDigest returns the digest of the chart layer of ref's manifest.
func (c *Client) chartDigest(ctx context.Context, ref Ref) (string, error) {
	data, _, err := c.get(ctx, ref, c.url(ref, "manifests/"+ref.Tag), ManifestMediaType)
	if err != nil {
		if fetch.IsNotFound(err) {
			return "", xerrors.Newf("chart %s not found", ref)
		}
		return "", err
	}
	var manifest struct {
		Layers []struct {
			MediaType string `json:"mediaType"`
			Digest    string `json:"digest"`
		} `json:"layers"`
	}
	if err := json.Unmarshal(data, &manifest); err != nil {
		return "", xerrors.Newf("%s: invalid manifest: %w", ref, err)
	}
	for _, l := range manifest.Layers {
		if l.MediaType == ChartLayerMediaType {
			return l.Digest, nil
		}
	}
	return "", xerrors.Newf("%s is not a Helm chart (no %s layer)", ref, ChartLayerMediaType)
}

var nextLinkRe = regexp.MustCompile(`<([^>]+)>;\s*rel="?next"?`)

// Tags lists the chart versions in the repository of ref, newest first.
func (c *Client) Tags(ctx context.Context, ref Ref) ([]string, error) {
	var all []string
	next := c.url(ref, "tags/list?n=1000")
	for pages := 0; next != "" && pages < 100; pages++ {
		data, hdr, err := c.get(ctx, ref, next, "application/json")
		if err != nil {
			return nil, xerrors.Newf("listing tags of %s: %w", ref, err)
		}
		var res struct {
			Tags []string `json:"tags"`
		}
		if err := json.Unmarshal(data, &res); err != nil {
			return nil, xerrors.Newf("listing tags of %s: %w", ref, err)
		}
		for _, t := range res.Tags {
			all = append(all, fromTag(t))
		}
		next = c.nextPage(ref, hdr.Get("Link"))
	}
	chart.SortVersions(all)
	return all, nil
}

// nextPage returns the URL of the next page announced in a Link header.
func (c *Client) nextPage(ref Ref, link string) string {
	m := nextLinkRe.FindStringSubmatch(link)
	if m == nil {
		return ""
	}
	u, err := url.Parse(m[1])
	if err != nil {
		return ""
	}
	base := &url.URL{Scheme: c.scheme, Host: ref.Host}
	return base.ResolveReference(u).String()
}

func (c *Client) url(ref Ref, path string) string {
	return fmt.Sprintf("%s://%s/v2/%s/%s", c.scheme, ref.Host, ref.Repo, path)
}

// get performs an authenticated GET against the registry, answering a 401
// challenge once.
func (c *Client) get(ctx context.Context, ref Ref, u, accept string) ([]byte, http.Header, error) {
	hdr := http.Header{}
	if accept != "" {
		hdr.Set("Accept", accept)
	}
	authz := c.token(ref)
	if authz != "" {
		hdr.Set("Authorization", authz)
	}

	data, respHdr, err := c.http.GetWithHeader(ctx, u, hdr)
	var he *fetch.HTTPError
	if !errors.As(err, &he) || he.StatusCode != http.StatusUnauthorized || authz != "" {
		return data, respHdr, explain(ref, err)
	}

	authz, err = c.authorize(ctx, ref, he.Header.Get("WWW-Authenticate"))
	if err != nil {
		return nil, nil, err
	}
	c.setToken(ref, authz)
	hdr.Set("Authorization", authz)
	data, respHdr, err = c.http.GetWithHeader(ctx, u, hdr)
	return data, respHdr, explain(ref, err)
}

func (c *Client) token(ref Ref) string {
	c.mu.Lock()
	defer c.mu.Unlock()
	return c.tokens[repoKey(ref)]
}

func (c *Client) setToken(ref Ref, authz string) {
	c.mu.Lock()
	defer c.mu.Unlock()
	c.tokens[repoKey(ref)] = authz
}

// explain adds a hint on how to log in to authentication errors.
func explain(ref Ref, err error) error {
	var he *fetch.HTTPError
	if errors.As(err, &he) && isAuthError(he.StatusCode) {
		return xerrors.Newf("%w: access to %s denied; log in with `helm registry login %s` or pass --username/--password-stdin", err, ref.String(), ref.Host)
	}
	return err
}
