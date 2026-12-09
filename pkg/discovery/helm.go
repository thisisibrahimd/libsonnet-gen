package discovery

import (
	"context"
	"log/slog"
	"regexp"
	"strings"

	"github.com/samber/lo"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
)

// Helm creates one target per chart version.
type Helm struct {
	cfg     config.TargetGenerator
	include *regexp.Regexp
	limit   int
	list    VersionLister
}

// NewHelm creates a generator listing chart versions with list.
func NewHelm(cfg config.TargetGenerator, list VersionLister) (*Helm, error) {
	include, err := regexp.Compile(cfg.IncludeVersions)
	if err != nil {
		return nil, xerrors.Newf("invalid includeVersions: %w", err)
	}
	limit := config.DefaultVersionLimit
	if cfg.VersionLimit != nil {
		limit = *cfg.VersionLimit
	}
	return &Helm{cfg: cfg, include: include, limit: limit, list: list}, nil
}

// Targets returns targets for the explicitly configured versions, or
// the newest VersionLimit versions matching IncludeVersions.
func (g *Helm) Targets(ctx context.Context) ([]config.Target, error) {
	versions := g.cfg.Versions
	if len(g.cfg.Pinned) > 0 {
		versions = lo.Map(g.cfg.Pinned, func(p config.Pin, _ int) string { return p.Version })
	}
	if len(versions) == 0 {
		var err error
		if versions, err = g.discover(ctx); err != nil {
			return nil, err
		}
	}

	targets := lo.Map(versions, func(v string, _ int) config.Target {
		return config.Target{
			Output: strings.TrimPrefix(v, "v"),
			Helm: &config.HelmChart{
				Chart:      g.cfg.Chart,
				Repo:       g.cfg.Repo,
				Version:    v,
				SchemaMode: g.cfg.SchemaMode,
				Auth:       g.cfg.Auth,
			},
			Pin: config.Pin{Version: v},
		}
	})
	return targets, nil
}

// discover lists the newest chart versions matching IncludeVersions.
func (g *Helm) discover(ctx context.Context) ([]string, error) {
	if g.list == nil {
		return nil, xerrors.New("helm version discovery is not available")
	}
	all, err := g.list(ctx, g.cfg.Repo, g.cfg.Chart)
	if err != nil {
		return nil, err
	}
	var versions []string
	for _, v := range all {
		if len(versions) >= g.limit {
			break
		}
		if g.include.MatchString(v) {
			versions = append(versions, v)
		}
	}
	if len(versions) == 0 {
		return nil, xerrors.Newf("no versions of chart %s match %q", g.cfg.Chart, g.cfg.IncludeVersions)
	}
	slog.Info("discovered chart versions", slog.Int("count", len(versions)),
		slog.String("newest", versions[0]), slog.String("oldest", versions[len(versions)-1]))
	return versions, nil
}
