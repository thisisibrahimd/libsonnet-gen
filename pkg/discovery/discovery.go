// Package discovery finds the versions of a library to generate, and their
// spec files, automatically: from the tags of a GitHub repository (CRDs) or
// the versions of a Helm chart.
package discovery

import (
	"context"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
)

// Discoverer produces the targets to generate.
type Discoverer interface {
	Targets(ctx context.Context) ([]config.Target, error)
}

// VersionLister lists the versions of a Helm chart, newest first (see
// helm.ListVersions).
type VersionLister func(ctx context.Context, repo, chart string) ([]string, error)

// New returns the discoverer for the given spec generator config.
func New(cfg config.TargetGenerator, helmLister VersionLister) (Discoverer, error) {
	switch cfg.Type {
	case config.GeneratorGitHub:
		return NewGitHub(cfg)
	case config.GeneratorHelm:
		return NewHelm(cfg, helmLister)
	default:
		return nil, xerrors.Newf("unknown spec generator type: %s", cfg.Type)
	}
}
