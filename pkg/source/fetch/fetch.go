// Package fetch reads specs, schemas and charts from local files or over
// HTTP(S) with timeouts, retries and a response size limit.
package fetch

import (
	"bytes"
	"context"
	"crypto/tls"
	"crypto/x509"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"math/rand/v2"
	"net/http"
	"net/url"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"time"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/version"
)

// DefaultMaxBytes is the largest response body accepted by default (512 MiB).
const DefaultMaxBytes int64 = 512 << 20

// Client fetches documents from files or URLs.
type Client struct {
	// HTTP is the underlying HTTP client. Its Timeout bounds each attempt.
	HTTP *http.Client
	// Retries is the number of additional attempts made for transient
	// failures (network errors, HTTP 429 and 5xx).
	Retries int
	// MaxBytes limits the size of a response body.
	MaxBytes int64
	// Headers are added to every request.
	Headers http.Header
	// GitHubToken, if set, is sent as a bearer token to GitHub hosts only.
	GitHubToken string

	// sleep is replaceable for tests
	sleep func(context.Context, time.Duration) error
}

// Option configures a Client.
type Option func(*Client)

// WithInsecureSkipVerify disables TLS verification.
func WithInsecureSkipVerify() Option {
	return func(c *Client) {
		c.HTTP.Transport = &http.Transport{
			Proxy:           http.ProxyFromEnvironment,
			TLSClientConfig: &tls.Config{InsecureSkipVerify: true}, //nolint:gosec // explicit opt-in
		}
	}
}

// WithTLSConfig sets a custom TLS configuration (e.g. custom root CAs).
func WithTLSConfig(cfg *tls.Config) Option {
	return func(c *Client) {
		c.HTTP.Transport = &http.Transport{Proxy: http.ProxyFromEnvironment, TLSClientConfig: cfg}
	}
}

// New returns a Client with sensible production defaults: a 60s timeout per
// attempt, 3 retries with exponential backoff and a 512 MiB body limit. The
// GITHUB_TOKEN environment variable is used for GitHub hosts.
func New(opts ...Option) *Client {
	c := &Client{
		HTTP:        &http.Client{Timeout: 60 * time.Second},
		Retries:     3,
		MaxBytes:    DefaultMaxBytes,
		Headers:     http.Header{},
		GitHubToken: os.Getenv("GITHUB_TOKEN"),
		sleep:       sleepCtx,
	}
	c.Headers.Set("User-Agent", "libsonnet-gen/"+version.Get())
	for _, o := range opts {
		o(c)
	}
	return c
}

var defaultClient = New()

// Default returns the shared default client.
func Default() *Client { return defaultClient }

// IsURL reports whether s looks like a URL with a scheme (http://, https://,
// file://, oci://, ...), as opposed to a local file path. Windows drive
// letters (C:\...) are not treated as schemes.
func IsURL(s string) bool {
	u, err := url.Parse(s)
	if err != nil {
		return false
	}
	return len(u.Scheme) > 1
}

// ResolvePath makes a relative local path absolute with respect to base.
// URLs and absolute paths are returned unchanged.
func ResolvePath(base, p string) string {
	if p == "" || IsURL(p) || filepath.IsAbs(p) {
		return p
	}
	return filepath.Join(base, p)
}

// Get reads uri, which is either a local file path, a file:// URL or an
// http(s) URL.
func Get(ctx context.Context, uri string) ([]byte, error) {
	return defaultClient.Get(ctx, uri)
}

// Get reads uri, which is either a local file path, a file:// URL or an
// http(s) URL.
func (c *Client) Get(ctx context.Context, uri string) ([]byte, error) {
	data, _, err := c.GetWithHeader(ctx, uri, nil)
	return data, err
}

// HTTPError is returned for non-2xx HTTP responses.
type HTTPError struct {
	URL        string
	StatusCode int
	Header     http.Header
	Body       string
}

func (e *HTTPError) Error() string {
	msg := fmt.Sprintf("%s: unexpected status %d %s", e.URL, e.StatusCode, http.StatusText(e.StatusCode))
	if e.StatusCode == http.StatusForbidden || e.StatusCode == http.StatusTooManyRequests {
		if isGitHub(e.URL) {
			msg += " (GitHub rate limit? set GITHUB_TOKEN)"
		}
	}
	return msg
}

// IsNotFound reports whether err is an HTTP 404 or a missing local file.
func IsNotFound(err error) bool {
	var he *HTTPError
	if errors.As(err, &he) {
		return he.StatusCode == http.StatusNotFound
	}
	return errors.Is(err, os.ErrNotExist)
}

// GetWithHeader is like Get but sends additional request headers and also
// returns the response headers (nil for local files).
func (c *Client) GetWithHeader(ctx context.Context, uri string, hdr http.Header) ([]byte, http.Header, error) {
	if !IsURL(uri) {
		data, err := os.ReadFile(uri)
		if err != nil {
			return nil, nil, xerrors.Newf("read %s: %w", uri, err)
		}
		return data, nil, nil
	}

	u, err := url.Parse(uri)
	if err != nil {
		return nil, nil, xerrors.Newf("parse url %s: %w", uri, err)
	}
	switch u.Scheme {
	case "file":
		p := u.Path
		if u.Host != "" && u.Host != "localhost" {
			p = "//" + u.Host + p
		}
		data, err := os.ReadFile(filepath.FromSlash(p))
		if err != nil {
			return nil, nil, xerrors.Newf("read %s: %w", uri, err)
		}
		return data, nil, nil
	case "http", "https":
	default:
		return nil, nil, xerrors.Newf("unsupported URL scheme %q in %s", u.Scheme, uri)
	}

	var lastErr error
	for attempt := 0; attempt <= c.Retries; attempt++ {
		if attempt > 0 {
			delay := backoff(attempt, lastErr)
			slog.Debug("retrying request", slog.String("url", uri), slog.Int("attempt", attempt), slog.Duration("delay", delay), slog.Any("error", lastErr))
			if err := c.sleep(ctx, delay); err != nil {
				return nil, nil, err
			}
		}

		data, respHdr, err := c.do(ctx, http.MethodGet, uri, nil, hdr)
		if err == nil {
			return data, respHdr, nil
		}
		lastErr = err
		if !retryable(ctx, err) {
			break
		}
	}
	return nil, nil, lastErr
}

// PostForm sends a form-encoded POST request (used for OAuth2 token
// exchanges). It is retried like Get.
func (c *Client) PostForm(ctx context.Context, uri string, form url.Values, hdr http.Header) ([]byte, error) {
	h := http.Header{"Content-Type": {"application/x-www-form-urlencoded"}}
	for k, v := range hdr {
		h[k] = v
	}
	var lastErr error
	for attempt := 0; attempt <= c.Retries; attempt++ {
		if attempt > 0 {
			if err := c.sleep(ctx, backoff(attempt, lastErr)); err != nil {
				return nil, err
			}
		}
		data, _, err := c.do(ctx, http.MethodPost, uri, []byte(form.Encode()), h)
		if err == nil {
			return data, nil
		}
		lastErr = err
		if !retryable(ctx, err) {
			break
		}
	}
	return nil, lastErr
}

func (c *Client) do(ctx context.Context, method, uri string, body []byte, hdr http.Header) ([]byte, http.Header, error) {
	var rd io.Reader
	if body != nil {
		rd = bytes.NewReader(body)
	}
	req, err := http.NewRequestWithContext(ctx, method, uri, rd)
	if err != nil {
		return nil, nil, xerrors.Newf("%s %s: %w", method, Redact(uri), err)
	}
	for k, vs := range c.Headers {
		for _, v := range vs {
			req.Header.Add(k, v)
		}
	}
	for k, vs := range hdr {
		req.Header.Del(k)
		for _, v := range vs {
			req.Header.Add(k, v)
		}
	}
	if c.GitHubToken != "" && isGitHub(uri) && req.Header.Get("Authorization") == "" {
		req.Header.Set("Authorization", "Bearer "+c.GitHubToken)
	}

	slog.Debug("http request", slog.String("method", method), slog.String("url", Redact(uri)))
	resp, err := c.HTTP.Do(req)
	if err != nil {
		// url.Error embeds the URL; redact it
		var ue *url.Error
		if errors.As(err, &ue) {
			err = ue.Err
		}
		return nil, nil, xerrors.Newf("%s %s: %w", method, Redact(uri), err)
	}
	defer resp.Body.Close()

	limit := c.MaxBytes
	if limit <= 0 {
		limit = DefaultMaxBytes
	}
	respBody, err := io.ReadAll(io.LimitReader(resp.Body, limit+1))
	if err != nil {
		return nil, nil, xerrors.Newf("%s %s: reading body: %w", method, Redact(uri), err)
	}
	if int64(len(respBody)) > limit {
		return nil, nil, xerrors.Newf("%s %s: response exceeds %d bytes", method, Redact(uri), limit)
	}

	if resp.StatusCode < 200 || resp.StatusCode > 299 {
		snippet := string(respBody)
		if len(snippet) > 512 {
			snippet = snippet[:512]
		}
		return nil, resp.Header, &HTTPError{URL: Redact(uri), StatusCode: resp.StatusCode, Header: resp.Header, Body: snippet}
	}
	return respBody, resp.Header, nil
}

// Redact removes credentials (user info) and sensitive query parameters
// from a URL so it can be logged.
func Redact(uri string) string {
	u, err := url.Parse(uri)
	if err != nil {
		return "<invalid url>"
	}
	if u.User != nil {
		u.User = url.User("REDACTED")
	}
	q := u.Query()
	changed := false
	for k := range q {
		switch strings.ToLower(k) {
		case "token", "access_token", "refresh_token", "password", "sig", "signature", "x-amz-signature", "x-goog-signature":
			q.Set(k, "REDACTED")
			changed = true
		}
	}
	if changed {
		u.RawQuery = q.Encode()
	}
	return u.String()
}

func isGitHub(uri string) bool {
	u, err := url.Parse(uri)
	if err != nil {
		return false
	}
	switch strings.ToLower(u.Hostname()) {
	case "api.github.com", "raw.githubusercontent.com", "github.com", "objects.githubusercontent.com":
		return true
	}
	return false
}

func retryable(ctx context.Context, err error) bool {
	if ctx.Err() != nil {
		return false
	}
	var he *HTTPError
	if errors.As(err, &he) {
		return he.StatusCode == http.StatusTooManyRequests || he.StatusCode >= 500
	}
	// TLS / certificate problems are not transient
	var recErr tls.RecordHeaderError
	var certErr *tls.CertificateVerificationError
	var unknownCA x509.UnknownAuthorityError
	var hostErr x509.HostnameError
	if errors.As(err, &recErr) || errors.As(err, &certErr) || errors.As(err, &unknownCA) || errors.As(err, &hostErr) ||
		strings.Contains(err.Error(), "server gave HTTP response to HTTPS client") {
		return false
	}
	// network errors, timeouts, connection resets
	return true
}

func backoff(attempt int, lastErr error) time.Duration {
	var he *HTTPError
	if errors.As(lastErr, &he) && he.Header != nil {
		if ra := he.Header.Get("Retry-After"); ra != "" {
			if secs, err := strconv.Atoi(ra); err == nil && secs >= 0 {
				return min(time.Duration(secs)*time.Second, 60*time.Second)
			}
		}
	}
	base := time.Duration(1<<(attempt-1)) * 500 * time.Millisecond
	jitter := time.Duration(rand.Int64N(int64(base / 2)))
	return min(base+jitter, 30*time.Second)
}

func sleepCtx(ctx context.Context, d time.Duration) error {
	t := time.NewTimer(d)
	defer t.Stop()
	select {
	case <-ctx.Done():
		return ctx.Err()
	case <-t.C:
		return nil
	}
}
