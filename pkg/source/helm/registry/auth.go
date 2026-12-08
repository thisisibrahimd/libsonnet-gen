package registry

import (
	"context"
	"encoding/json"
	"net/http"
	"net/url"
	"regexp"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

var challengeParamRe = regexp.MustCompile(`(\w+)="([^"]*)"`)

// challenge is a parsed WWW-Authenticate header.
type challenge struct {
	scheme string            // lower case: basic or bearer
	params map[string]string // realm, service, scope
}

func parseChallenge(header string) challenge {
	scheme, params, _ := strings.Cut(header, " ")
	c := challenge{scheme: strings.ToLower(scheme), params: map[string]string{}}
	for _, m := range challengeParamRe.FindAllStringSubmatch(params, -1) {
		c.params[strings.ToLower(m[1])] = m[2]
	}
	return c
}

// authorize answers a WWW-Authenticate challenge and returns the
// Authorization header value to use.
func (c *Client) authorize(ctx context.Context, ref Ref, header string) (string, error) {
	if !c.opts.PlainHTTP && c.scheme == "http" {
		return "", xerrors.New("refusing to authenticate over plain http")
	}
	creds, err := c.opts.Registry(ctx, ref.Host)
	if err != nil {
		return "", err
	}

	ch := parseChallenge(header)
	switch ch.scheme {
	case "basic":
		if creds.Username == "" && creds.Password == "" {
			return "", xerrors.Newf("registry %s requires credentials: log in with `helm registry login %s`", ref.Host, ref.Host)
		}
		return creds.BasicAuth(), nil
	case "bearer":
		return c.bearerToken(ctx, ref, ch, creds)
	default:
		return "", xerrors.Newf("registry %s: unsupported authentication challenge %q", ref.Host, ch.scheme)
	}
}

// bearerToken obtains a token from the challenge's realm: with an OAuth2
// refresh token (identity token) when there is one, otherwise with basic
// auth (or anonymously).
func (c *Client) bearerToken(ctx context.Context, ref Ref, ch challenge, creds credentials.Credentials) (string, error) {
	realm := ch.params["realm"]
	if realm == "" {
		return "", xerrors.Newf("registry %s: bearer challenge without realm", ref.Host)
	}
	realmURL, err := url.Parse(realm)
	if err != nil || !allowedScheme(realmURL, c.opts.PlainHTTP) {
		return "", xerrors.Newf("registry %s: refusing token realm %q", ref.Host, realm)
	}
	scope := ch.params["scope"]
	if scope == "" {
		scope = "repository:" + ref.Repo + ":pull"
	}

	var body []byte
	if creds.IdentityToken != "" {
		body, err = c.http.PostForm(ctx, realm, url.Values{
			"grant_type":    {"refresh_token"},
			"refresh_token": {creds.IdentityToken},
			"service":       {ch.params["service"]},
			"scope":         {scope},
			"client_id":     {"libsonnet-gen"},
		}, nil)
	} else {
		body, err = c.tokenWithBasicAuth(ctx, realmURL, ch.params["service"], scope, creds)
	}
	if err != nil {
		return "", explain(ref, xerrors.Newf("fetching registry token: %w", err))
	}
	return parseToken(ref, body)
}

func (c *Client) tokenWithBasicAuth(ctx context.Context, realm *url.URL, service, scope string, creds credentials.Credentials) ([]byte, error) {
	q := realm.Query()
	if service != "" {
		q.Set("service", service)
	}
	q.Set("scope", scope)
	realm.RawQuery = q.Encode()
	hdr := http.Header{}
	if creds.Username != "" || creds.Password != "" {
		hdr.Set("Authorization", creds.BasicAuth())
	}
	body, _, err := c.http.GetWithHeader(ctx, realm.String(), hdr)
	return body, err
}

func parseToken(ref Ref, body []byte) (string, error) {
	var tok struct {
		Token       string `json:"token"`
		AccessToken string `json:"access_token"`
	}
	if err := json.Unmarshal(body, &tok); err != nil {
		return "", xerrors.Newf("registry %s: invalid token response", ref.Host)
	}
	t := tok.Token
	if t == "" {
		t = tok.AccessToken
	}
	if t == "" {
		return "", xerrors.Newf("registry %s: empty token", ref.Host)
	}
	return "Bearer " + t, nil
}
