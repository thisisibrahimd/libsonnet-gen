// Package repo reads classic Helm chart repositories: the index.yaml
// listing chart versions and the chart archives it points to.
package repo

import (
	"context"
	"log/slog"
	"net/url"
	"strings"

	"github.com/samber/lo"

	"github.com/mdobak/go-xerrors"

	"sigs.k8s.io/yaml"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/chart"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

type entry struct {
	Version string   `json:"version"`
	URLs    []string `json:"urls"`
}

// Versions lists the versions of chart in the repository, newest first.
func Versions(ctx context.Context, r *credentials.Repository, name string) ([]string, error) {
	entries, err := chartEntries(ctx, r, name)
	if err != nil {
		return nil, err
	}
	versions := lo.Map(entries, func(e entry, _ int) string { return e.Version })
	chart.SortVersions(versions)
	return versions, nil
}

// ArchiveURL returns the version (the newest stable one when version is
// empty) and absolute download URL of a chart. The URL may be an oci://
// reference: repositories can point to charts stored in OCI registries.
func ArchiveURL(ctx context.Context, r *credentials.Repository, name, version string) (archiveURL, resolved string, err error) {
	entries, err := chartEntries(ctx, r, name)
	if err != nil {
		return "", "", err
	}
	versions := lo.Map(entries, func(e entry, _ int) string { return e.Version })
	want, err := chart.SelectVersion(versions, version)
	if err != nil {
		return "", "", xerrors.Newf("chart %s: %w", name, err)
	}
	for _, e := range entries {
		if e.Version != want {
			continue
		}
		if len(e.URLs) == 0 {
			return "", "", xerrors.Newf("chart %s %s has no download URLs", name, want)
		}
		u, err := resolveURL(r.URL, e.URLs[0])
		return u, want, err
	}
	return "", "", xerrors.Newf("chart %s version %s not found", name, want)
}

// Download fetches a chart archive. Repository credentials are sent only
// where Repository.Header allows.
func Download(ctx context.Context, r *credentials.Repository, archiveURL string) ([]byte, error) {
	hdr := r.Header(archiveURL)
	if hdr == nil && !r.Credentials.Empty() {
		slog.Debug("not sending repository credentials to other host (set passCredentials to change)", slog.String("url", fetch.Redact(archiveURL)))
	}
	data, _, err := r.Client.GetWithHeader(ctx, archiveURL, hdr)
	if err != nil {
		return nil, err
	}
	if err := fetch.Record(ctx, archiveURL, data); err != nil {
		return nil, err
	}
	return data, nil
}

func chartEntries(ctx context.Context, r *credentials.Repository, name string) ([]entry, error) {
	indexURL := strings.TrimSuffix(r.URL, "/") + "/index.yaml"
	data, _, err := r.Client.GetWithHeader(ctx, indexURL, r.Header(indexURL))
	if err != nil {
		return nil, xerrors.Newf("fetching chart repository index: %w", err)
	}
	var idx struct {
		Entries map[string][]entry `json:"entries"`
	}
	if err := yaml.Unmarshal(data, &idx); err != nil {
		return nil, xerrors.Newf("parsing chart repository index %s: %w", fetch.Redact(indexURL), err)
	}
	entries := idx.Entries[name]
	if len(entries) == 0 {
		return nil, xerrors.Newf("chart %q not found in repository %s", name, fetch.Redact(r.URL))
	}
	return entries, nil
}

// resolveURL resolves a (possibly relative) chart URL from index.yaml
// against the repository URL.
func resolveURL(repo, ref string) (string, error) {
	base, err := url.Parse(strings.TrimSuffix(repo, "/") + "/")
	if err != nil {
		return "", err
	}
	r, err := url.Parse(ref)
	if err != nil {
		return "", xerrors.Newf("invalid chart URL %q in index", ref)
	}
	return base.ResolveReference(r).String(), nil
}
