package cmd

import (
	"github.com/mdobak/go-xerrors"
	"github.com/samber/lo"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// libraryType describes the flags of one library type. Flag names equal the
// config keys they set.
type libraryType struct {
	name, usage, description string
	flags                    func() []cli.Flag
	// build turns the flags into library-level settings and a target. Local
	// paths are resolved against cwd.
	build func(c *cli.Command, cwd string) (config.Config, config.Target, error)
	// helm types also take the Helm authentication flags.
	helm bool
}

func resolveAll(cwd string, ps []string) []string {
	return lo.Map(ps, func(p string, _ int) string { return fetch.ResolvePath(cwd, p) })
}

var libraryTypes = []libraryType{
	{
		name:  config.TypeKubernetes,
		usage: "generate a group/version/kind library from CRDs or Kubernetes OpenAPI (v2/v3)",
		flags: func() []cli.Flag {
			return []cli.Flag{
				&cli.StringSliceFlag{Name: "crds", Usage: "CRD file path or URL (repeatable)"},
				&cli.StringSliceFlag{Name: "openapi", Usage: "Kubernetes OpenAPI document path or URL (repeatable)"},
				prefixFlag(),
			}
		},
		build: func(c *cli.Command, cwd string) (config.Config, config.Target, error) {
			crds, docs := c.StringSlice("crds"), c.StringSlice("openapi")
			if (len(crds) == 0) == (len(docs) == 0) {
				return config.Config{}, config.Target{}, xerrors.Message("exactly one of --crds and --openapi is required")
			}
			return config.Config{Prefix: c.String("prefix")},
				config.Target{Crds: resolveAll(cwd, crds), Openapi: resolveAll(cwd, docs)}, nil
		},
	},
	{
		name:  config.TypeJSONSchema,
		usage: "generate a library from a JSON Schema (draft 4, 6, 7, 2019-09, 2020-12; JSON or YAML)",
		flags: func() []cli.Flag {
			return []cli.Flag{
				&cli.StringFlag{Name: "schema", Required: true, Usage: "schema file path or URL"},
			}
		},
		build: func(c *cli.Command, cwd string) (config.Config, config.Target, error) {
			return config.Config{}, config.Target{Schema: fetch.ResolvePath(cwd, c.String("schema"))}, nil
		},
	},
	{
		name:  config.TypeOpenAPI,
		usage: "generate a library from the schemas of OpenAPI 2.0 (Swagger), 3.0 or 3.1 documents (JSON or YAML)",
		description: `Generates one entry per schema (definitions / components.schemas).
For Kubernetes API specs use "generate kubernetes", which generates the
group/version/kind layout with constructors.`,
		flags: func() []cli.Flag {
			return []cli.Flag{
				&cli.StringSliceFlag{Name: "openapi", Required: true, Usage: "OpenAPI document path or URL (repeatable)"},
				includeFlag(),
			}
		},
		build: func(c *cli.Command, cwd string) (config.Config, config.Target, error) {
			return config.Config{Include: c.String("include")},
				config.Target{Openapi: resolveAll(cwd, c.StringSlice("openapi"))}, nil
		},
	},
	{
		name:  config.TypeHelm,
		usage: "generate a values library for a Helm chart",
		description: `The chart is one of:
  --chart <name> --repo https://charts.example.com     classic chart repository
  --chart <name> --repo <name>                          repository added with 'helm repo add'
  --chart oci://registry/namespace/name                 OCI registry
  --chart ./chart-1.0.0.tgz | https://.../chart.tgz     packaged chart
  --chart ./path/to/chart                               unpacked chart

Credentials of 'helm repo add' and 'helm registry login' are used
automatically; see the auth flags to override them.`,
		helm: true,
		flags: func() []cli.Flag {
			return []cli.Flag{
				&cli.StringFlag{Name: "chart", Required: true, Usage: "chart name, oci:// reference, archive or directory"},
				repoFlag(), versionFlag(), schemaModeFlag(config.SchemaModeAuto),
			}
		},
		build: func(c *cli.Command, cwd string) (config.Config, config.Target, error) {
			h := config.HelmChart{
				Chart:      c.String("chart"),
				Repo:       c.String("repo"),
				Version:    c.String("version"),
				SchemaMode: c.String("schema-mode"),
			}
			if h.Repo == "" {
				h.Chart = fetch.ResolvePath(cwd, h.Chart)
			}
			return config.Config{}, config.Target{Helm: &h}, nil
		},
	},
}

// libraryFlags are the library-level flags shared by every type.
func libraryFlags() []cli.Flag {
	return []cli.Flag{
		&cli.StringFlag{Name: "output", Aliases: []string{"o"}, Required: true, Usage: "library directory"},
		&cli.StringFlag{Name: "name", Usage: "library name (default: the base name of --output)"},
		descriptionFlag(), patchDirFlag(), extensionDirFlag(),
	}
}

// Flags shared by generate <type> and add; their names equal the keys they
// set.
func prefixFlag() cli.Flag {
	return &cli.StringFlag{Name: "prefix", Usage: "kubernetes: regular expression selecting definition names"}
}

func includeFlag() cli.Flag {
	return &cli.StringFlag{Name: "include", Usage: "openapi: regular expression selecting schema names"}
}

func repoFlag() cli.Flag {
	return &cli.StringFlag{Name: "repo", Usage: "helm: chart repository URL or name added with 'helm repo add'"}
}

func versionFlag() cli.Flag {
	return &cli.StringFlag{Name: "version", Usage: "helm: chart version (default: latest stable)"}
}

func schemaModeFlag(def string) cli.Flag {
	return &cli.StringFlag{
		Name: "schema-mode", Value: def,
		Usage:     "helm: values schema source: auto (values.schema.json, else inferred), schema, infer, merge",
		Validator: oneOf(config.SchemaModeAuto, config.SchemaModeSchema, config.SchemaModeInfer, config.SchemaModeMerge),
	}
}

func descriptionFlag() cli.Flag {
	return &cli.StringFlag{Name: "description", Usage: "library description"}
}

func patchDirFlag() cli.Flag {
	return &cli.StringFlag{Name: "patch-dir", Usage: "directory of .libsonnet patches merged into main.libsonnet"}
}

func extensionDirFlag() cli.Flag {
	return &cli.StringFlag{Name: "extension-dir", Usage: "directory of .libsonnet extensions copied to extensions/"}
}
