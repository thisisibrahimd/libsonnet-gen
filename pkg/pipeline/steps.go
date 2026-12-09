package pipeline

import (
	"context"
	"log/slog"
	"maps"
	"regexp"

	"github.com/samber/lo"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/builder"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/jsonschema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/kubernetes"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/library"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/crd"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/helmvalues"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/openapi"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

func kubernetesStep(ctx context.Context, cfg *config.Config, t *config.Target, _ Options) (library.Files, error) {
	prefix := cfg.TargetPrefix(t)

	defs := make(swagger.Definitions)
	load := func(loader swagger.Loader, kind string, locations []string) error {
		for _, loc := range locations {
			slog.Info("loading "+kind, slog.String("version", t.Output), slog.String("spec", fetch.Redact(loc)))
			loaded, err := swagger.Load(ctx, loader, fetch.ResolvePath(cfg.Dir, loc))
			if err != nil {
				return xerrors.Newf("unable to load %s: %w", kind, err)
			}
			maps.Copy(defs, loaded)
		}
		return nil
	}
	if err := load(&crd.Loader{}, "CRDs", t.Crds); err != nil {
		return nil, err
	}
	if err := load(&swagger.OpenAPILoader{}, "OpenAPI document", t.Openapi); err != nil {
		return nil, err
	}

	return kubernetes.Library(defs, kubernetes.Options{
		Prefix: prefix, LibName: cfg.LibName, Version: t.Output, Description: cfg.Description,
	})
}

func jsonSchemaStep(ctx context.Context, cfg *config.Config, t *config.Target, _ Options) (library.Files, error) {
	slog.Info("generating library from JSON Schema", slog.String("version", t.Output), slog.String("schema", t.Schema))
	return singleFile(jsonSchemaLibrary(ctx, fetch.ResolvePath(cfg.Dir, t.Schema)))
}

func openAPIStep(ctx context.Context, cfg *config.Config, t *config.Target, _ Options) (library.Files, error) {
	locs := lo.Map(t.Openapi, func(o string, _ int) string { return fetch.ResolvePath(cfg.Dir, o) })
	slog.Info("generating library from OpenAPI", slog.String("version", t.Output), slog.Any("documents", t.Openapi))
	return singleFile(openAPILibrary(ctx, locs, cfg.TargetInclude(t)))
}

func helmStep(ctx context.Context, cfg *config.Config, t *config.Target, opts Options) (library.Files, error) {
	h := *t.Helm
	if !fetch.IsURL(h.Chart) && h.Repo == "" {
		h.Chart = fetch.ResolvePath(cfg.Dir, h.Chart)
	}
	slog.Info("generating library from Helm chart", slog.String("version", t.Output), slog.String("chart", h.Chart), slog.String("chartVersion", h.Version))
	auth, err := credentials.FromConfig(opts.HelmAuth, h.Auth, cfg.Dir)
	if err != nil {
		return nil, err
	}
	lib, version, err := helmLibrary(ctx, h, auth)
	if err != nil {
		return nil, err
	}
	if t.Pin.Version == "" {
		t.Pin = config.Pin{Version: version}
	}
	return singleFile(lib, nil)
}

// jsonSchemaLibrary generates a library from a JSON Schema file or URL and returns
// the formatted Jsonnet.
func jsonSchemaLibrary(ctx context.Context, location string) (string, error) {
	slog.Debug("compiling JSON Schema", slog.String("schema", fetch.Redact(location)))
	sch, err := schema.Compile(ctx, location)
	if err != nil {
		return "", err
	}
	return formatted(jsonschema.Library("", sch))
}

// openAPILibrary generates a library with one entry per schema of the given OpenAPI
// documents. include optionally filters schema names (regex).
func openAPILibrary(ctx context.Context, locations []string, include string) (string, error) {
	var re *regexp.Regexp
	if include != "" {
		var err error
		if re, err = regexp.Compile(include); err != nil {
			return "", xerrors.Newf("invalid schema filter: %w", err)
		}
	}
	doc, err := openapi.Load(ctx, locations...)
	if err != nil {
		return "", err
	}
	schemas, err := openapi.Compile(ctx, doc, re)
	if err != nil {
		return "", err
	}
	return formatted(jsonschema.Collection(schemas))
}

// helmLibrary generates a values library for a chart and returns it with the
// chart's version.
func helmLibrary(ctx context.Context, chart config.HelmChart, auth credentials.Options) (lib, version string, err error) {
	c, err := helm.Load(ctx, helm.Source{Chart: chart.Chart, Repo: chart.Repo, Version: chart.Version}, auth)
	if err != nil {
		return "", "", err
	}
	slog.Debug("loaded chart", slog.String("name", c.Metadata.Name), slog.String("version", c.Metadata.Version),
		slog.Bool("hasSchema", len(c.Schema) > 0), slog.Int("subcharts", len(c.Dependencies)))
	sch, err := helmvalues.Schema(ctx, c, chart.SchemaMode)
	if err != nil {
		return "", "", err
	}
	lib, err = formatted(jsonschema.Library("", sch))
	return lib, c.Metadata.Version, err
}

func formatted(t builder.Type) (string, error) {
	out, err := writer.Format("", t.String())
	if err != nil {
		return "", xerrors.Newf("generated invalid jsonnet (please report this as a bug): %w", err)
	}
	return out, nil
}
