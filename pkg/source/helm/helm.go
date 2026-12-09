// Package helm fetches Helm charts from wherever they live: classic chart
// repositories, OCI registries, chart archives (local or remote) and chart
// directories. The subpackages implement each source, credentials and the
// chart model.
package helm

import (
	"context"
	"log/slog"
	"os"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/chart"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/registry"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/repo"
)

// Source identifies a chart.
type Source struct {
	// Chart is a chart name (with Repo), an oci:// reference, a URL or path
	// of a .tgz archive, or a path to a chart directory.
	Chart string
	// Repo is a chart repository URL, the name of a repository added with
	// `helm repo add`; never an oci:// reference.
	Repo string
	// Version is the chart version; empty selects the latest stable one.
	Version string
}

// ociRef returns the OCI reference of src, if it lives in a registry. OCI
// charts are always written as chart: oci://<registry>/<path>/<name>.
func (src Source) ociRef() (string, bool) {
	return src.Chart, isOCI(src.Chart)
}

// checkRepo rejects an oci:// repo: OCI charts set the full reference as the
// chart instead.
func checkRepo(r string) error {
	if isOCI(r) {
		return xerrors.Messagef("repo %q is an OCI reference: set chart to oci://<registry>/<path>/<name> and leave repo empty", r)
	}
	return nil
}

func isOCI(s string) bool { return strings.HasPrefix(s, "oci://") }

// Load fetches and loads the chart described by src.
func Load(ctx context.Context, src Source, opts credentials.Options) (*chart.Chart, error) {
	if dir, ok := localDir(src); ok {
		return chart.LoadDir(dir)
	}
	data, err := Fetch(ctx, src, opts)
	if err != nil {
		return nil, err
	}
	return chart.LoadArchive(data)
}

func localDir(src Source) (string, bool) {
	if src.Repo != "" || isOCI(src.Chart) || fetch.IsURL(src.Chart) {
		return "", false
	}
	st, err := os.Stat(src.Chart)
	return src.Chart, err == nil && st.IsDir()
}

// Fetch returns the packaged chart archive for src. src must not be a chart
// directory.
func Fetch(ctx context.Context, src Source, opts credentials.Options) ([]byte, error) {
	if err := checkRepo(src.Repo); err != nil {
		return nil, err
	}
	if ref, ok := src.ociRef(); ok {
		return pullOCI(ctx, ref, src.Version, opts)
	}
	switch {
	case src.Repo != "":
		return fetchFromRepo(ctx, src, opts)
	case fetch.IsURL(src.Chart):
		r, err := opts.ForURL(src.Chart)
		if err != nil {
			return nil, err
		}
		return repo.Download(ctx, r, src.Chart)
	default:
		data, err := os.ReadFile(src.Chart)
		if err != nil {
			return nil, xerrors.Newf("chart %q: %w (to use a chart repository set the repo)", src.Chart, err)
		}
		if err := fetch.Record(ctx, src.Chart, data); err != nil {
			return nil, err
		}
		return data, nil
	}
}

func pullOCI(ctx context.Context, reference, version string, opts credentials.Options) ([]byte, error) {
	ref, err := registry.ParseRef(reference, version)
	if err != nil {
		return nil, err
	}
	c, err := registry.New(opts)
	if err != nil {
		return nil, err
	}
	return c.Pull(ctx, ref)
}

func fetchFromRepo(ctx context.Context, src Source, opts credentials.Options) ([]byte, error) {
	r, err := opts.Repository(src.Repo)
	if err != nil {
		return nil, err
	}
	archiveURL, version, err := repo.ArchiveURL(ctx, r, src.Chart, src.Version)
	if err != nil {
		return nil, err
	}
	slog.Info("downloading chart", slog.String("chart", src.Chart), slog.String("version", version), slog.String("url", fetch.Redact(archiveURL)))
	if isOCI(archiveURL) {
		// repositories such as Bitnami's list charts stored in OCI registries
		return pullOCI(ctx, archiveURL, "", opts)
	}
	return repo.Download(ctx, r, archiveURL)
}

// ListVersions lists the versions of a chart, newest first. repo is a chart
// repository URL or name (never oci://); chart may instead be a full
// oci:// reference (with an empty repo).
func ListVersions(ctx context.Context, repoName, name string, opts credentials.Options) ([]string, error) {
	if err := checkRepo(repoName); err != nil {
		return nil, err
	}
	if reference, ok := (Source{Chart: name, Repo: repoName}).ociRef(); ok {
		ref, err := registry.ParseRef(reference, "")
		if err != nil {
			return nil, err
		}
		c, err := registry.New(opts)
		if err != nil {
			return nil, err
		}
		return c.Tags(ctx, ref)
	}
	r, err := opts.Repository(repoName)
	if err != nil {
		return nil, err
	}
	return repo.Versions(ctx, r, name)
}
