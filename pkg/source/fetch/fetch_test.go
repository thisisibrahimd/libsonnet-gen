package fetch

import (
	"context"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"sync/atomic"
	"testing"
	"time"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func noSleep(context.Context, time.Duration) error { return nil }

func testClient() *Client {
	c := New()
	c.sleep = noSleep
	c.GitHubToken = ""
	return c
}

func TestGet_LocalFile(t *testing.T) {
	p := filepath.Join(t.TempDir(), "a.json")
	require.NoError(t, os.WriteFile(p, []byte(`{}`), 0o644))

	c := testClient()
	data, err := c.Get(context.Background(), p)
	require.NoError(t, err)
	assert.Equal(t, `{}`, string(data))

	data, err = c.Get(context.Background(), "file://"+filepath.ToSlash(p))
	require.NoError(t, err)
	assert.Equal(t, `{}`, string(data))

	_, err = c.Get(context.Background(), filepath.Join(t.TempDir(), "missing"))
	require.Error(t, err)
	assert.True(t, IsNotFound(err))
}

func TestGet_RetriesTransientErrors(t *testing.T) {
	var calls atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if calls.Add(1) < 3 {
			w.WriteHeader(http.StatusBadGateway)
			return
		}
		_, _ = w.Write([]byte("ok"))
	}))
	defer srv.Close()

	data, err := testClient().Get(context.Background(), srv.URL)
	require.NoError(t, err)
	assert.Equal(t, "ok", string(data))
	assert.EqualValues(t, 3, calls.Load())
}

func TestGet_DoesNotRetry404(t *testing.T) {
	var calls atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		http.NotFound(w, r)
	}))
	defer srv.Close()

	_, err := testClient().Get(context.Background(), srv.URL)
	require.Error(t, err)
	assert.True(t, IsNotFound(err))
	assert.EqualValues(t, 1, calls.Load())
}

func TestGet_GivesUpAfterRetries(t *testing.T) {
	var calls atomic.Int32
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		calls.Add(1)
		w.WriteHeader(http.StatusServiceUnavailable)
	}))
	defer srv.Close()

	c := testClient()
	c.Retries = 2
	_, err := c.Get(context.Background(), srv.URL)
	require.Error(t, err)
	assert.Contains(t, err.Error(), "503")
	assert.EqualValues(t, 3, calls.Load())
}

func TestGet_MaxBytes(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte(strings.Repeat("x", 100)))
	}))
	defer srv.Close()

	c := testClient()
	c.MaxBytes = 10
	_, err := c.Get(context.Background(), srv.URL)
	require.Error(t, err)
	assert.Contains(t, err.Error(), "exceeds")
}

func TestGet_SendsUserAgentAndHeaders(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		assert.True(t, strings.HasPrefix(r.Header.Get("User-Agent"), "libsonnet-gen/"))
		assert.Equal(t, "application/x", r.Header.Get("Accept"))
		// token must never leak to non-GitHub hosts
		assert.Empty(t, r.Header.Get("Authorization"))
		w.Header().Set("X-Test", "1")
	}))
	defer srv.Close()

	c := testClient()
	c.GitHubToken = "secret"
	_, hdr, err := c.GetWithHeader(context.Background(), srv.URL, http.Header{"Accept": {"application/x"}})
	require.NoError(t, err)
	assert.Equal(t, "1", hdr.Get("X-Test"))
}

func TestGet_ContextCancelled(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusInternalServerError)
	}))
	defer srv.Close()

	ctx, cancel := context.WithCancel(context.Background())
	cancel()
	c := New() // real sleep honors ctx
	_, err := c.Get(ctx, srv.URL)
	require.Error(t, err)
}

func TestGet_UnsupportedScheme(t *testing.T) {
	_, err := testClient().Get(context.Background(), "ftp://example.com/x")
	require.Error(t, err)
	assert.Contains(t, err.Error(), "unsupported URL scheme")
}

func TestIsURL(t *testing.T) {
	assert.True(t, IsURL("https://example.com/a"))
	assert.True(t, IsURL("oci://ghcr.io/a/b"))
	assert.True(t, IsURL("file:///tmp/x"))
	assert.False(t, IsURL("/tmp/x"))
	assert.False(t, IsURL("relative/x.yaml"))
	assert.False(t, IsURL(`C:\foo\bar`))
}

func TestResolvePath(t *testing.T) {
	assert.Equal(t, filepath.FromSlash("/base/a.yaml"), ResolvePath("/base", "a.yaml"))
	assert.Equal(t, "/abs/a.yaml", ResolvePath("/base", "/abs/a.yaml"))
	assert.Equal(t, "https://x/a.yaml", ResolvePath("/base", "https://x/a.yaml"))
	assert.Equal(t, "", ResolvePath("/base", ""))
}

func TestRedact(t *testing.T) {
	assert.Equal(t, "https://REDACTED@example.com/x", Redact("https://user:secret@example.com/x"))
	assert.NotContains(t, Redact("https://example.com/x?token=abc&n=1"), "abc")
	assert.Equal(t, "https://example.com/x?n=1", Redact("https://example.com/x?n=1"))
}

func TestErrorsDoNotLeakCredentials(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusUnauthorized)
	}))
	defer srv.Close()

	u := strings.Replace(srv.URL, "http://", "http://user:hunter2@", 1)
	_, err := testClient().Get(context.Background(), u)
	require.Error(t, err)
	assert.NotContains(t, err.Error(), "hunter2")

	_, err = testClient().Get(context.Background(), "http://user:hunter2@127.0.0.1:1/x")
	require.Error(t, err)
	assert.NotContains(t, err.Error(), "hunter2")
}

func TestPostForm(t *testing.T) {
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		require.NoError(t, r.ParseForm())
		assert.Equal(t, http.MethodPost, r.Method)
		_, _ = w.Write([]byte(r.Form.Get("a")))
	}))
	defer srv.Close()

	data, err := testClient().PostForm(context.Background(), srv.URL, map[string][]string{"a": {"b"}}, nil)
	require.NoError(t, err)
	assert.Equal(t, "b", string(data))
}
