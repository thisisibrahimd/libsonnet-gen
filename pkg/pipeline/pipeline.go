// Package pipeline runs the generation steps for each library type:
//
//	source -> schema -> compiler -> library layout -> writer
//
// It is the programmatic counterpart of the CLI.
package pipeline

import (
	"context"
	"log/slog"
	"slices"
	"strings"

	"github.com/samber/lo"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/discovery"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/library"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

// Options for config-driven generation.
type Options struct {
	// Versions restricts generation to these target outputs.
	Versions []string
	// HelmAuth configures access to private chart repositories/registries.
	HelmAuth credentials.Options
}

// FromConfigFile generates all targets of a config file.
func FromConfigFile(ctx context.Context, path string, opts Options) error {
	cfg, err := config.Load(path)
	if err != nil {
		return err
	}
	slog.Debug("loaded config", slog.String("file", path), slog.String("type", cfg.Type))
	return FromConfig(ctx, cfg, opts)
}

// FromConfig generates all targets of a loaded config. A failing target does
// not stop the others; all failures are returned together.
func FromConfig(ctx context.Context, cfg *config.Config, opts Options) error {
	targets, err := Targets(ctx, cfg, opts)
	if err != nil {
		return err
	}
	if err := checkVersions(targets, opts.Versions); err != nil {
		return err
	}

	var errs error
	failed, generated := 0, 0
	for i := range targets {
		t := &targets[i]
		if len(opts.Versions) > 0 && !slices.Contains(opts.Versions, t.Output) {
			continue
		}
		if err := ctx.Err(); err != nil {
			return err
		}
		if err := Target(ctx, cfg, t, opts); err != nil {
			errs = xerrors.Append(errs, xerrors.Join(t.Output, err))
			failed++
			slog.Error("failed to generate version", slog.String("version", t.Output), slog.Any("error", err))
			continue
		}
		generated++
	}
	if errs != nil {
		return xerrors.Newf("%d of %d versions failed: %w", failed, failed+generated, errs)
	}
	return nil
}

// Targets returns the targets of cfg: its specs, or the targets found by its
// spec generator.
func Targets(ctx context.Context, cfg *config.Config, opts Options) ([]config.Target, error) {
	if cfg.SpecGenerator == nil {
		return cfg.Specs, nil
	}
	listHelmVersions := func(ctx context.Context, repo, chart string) ([]string, error) {
		auth, err := credentials.FromConfig(opts.HelmAuth, cfg.SpecGenerator.Auth, cfg.Dir)
		if err != nil {
			return nil, err
		}
		return helm.ListVersions(ctx, repo, chart, auth)
	}
	d, err := discovery.New(*cfg.SpecGenerator, listHelmVersions)
	if err != nil {
		return nil, xerrors.Newf("spec generator: %w", err)
	}
	targets, err := d.Targets(ctx)
	if err != nil {
		return nil, xerrors.Newf("spec generator: %w", err)
	}
	return targets, nil
}

// checkVersions fails when a requested version is not a target.
func checkVersions(targets []config.Target, versions []string) error {
	if len(versions) == 0 {
		return nil
	}
	available := lo.Map(targets, func(t config.Target, _ int) string { return t.Output })
	if missing := lo.Without(versions, available...); len(missing) > 0 {
		slices.Sort(available)
		return xerrors.Newf("unknown version(s) %s; available: %s", strings.Join(missing, ", "), strings.Join(available, ", "))
	}
	slog.Info("restricting generation to versions", slog.Any("versions", versions))
	return nil
}

// Target generates a single target of cfg into <config dir>/<output>.
func Target(ctx context.Context, cfg *config.Config, t *config.Target, opts Options) error {
	files, err := Build(ctx, cfg, t, opts)
	if err != nil {
		return err
	}
	return writer.WriteDir(cfg.OutputDir(t), files, library.Entries())
}

// Build generates every file of a target, patches and extensions included,
// without writing anything. A Helm target's Pin records the chart version
// it resolved.
func Build(ctx context.Context, cfg *config.Config, t *config.Target, opts Options) (library.Files, error) {
	generated, err := Files(ctx, cfg, t, opts)
	if err != nil {
		return nil, err
	}
	return library.Assemble(generated,
		fetch.ResolvePath(cfg.Dir, cfg.PatchDir), fetch.ResolvePath(cfg.Dir, cfg.ExtensionDir))
}

// step generates the files of one target of a library type.
type step func(ctx context.Context, cfg *config.Config, t *config.Target, opts Options) (library.Files, error)

var steps = map[string]step{
	config.TypeKubernetes: kubernetesStep,
	config.TypeJSONSchema: jsonSchemaStep,
	config.TypeOpenAPI:    openAPIStep,
	config.TypeHelm:       helmStep,
}

// Files generates the files of a target (without patches and extensions).
func Files(ctx context.Context, cfg *config.Config, t *config.Target, opts Options) (library.Files, error) {
	s, ok := steps[cfg.Type]
	if !ok {
		return nil, xerrors.Newf("unsupported library type %q", cfg.Type)
	}
	return s(ctx, cfg, t, opts)
}

// singleFile is a library consisting of gen.libsonnet only.
func singleFile(lib string, err error) (library.Files, error) {
	if err != nil {
		return nil, err
	}
	return library.Files{library.IndexFile: lib}, nil
}
