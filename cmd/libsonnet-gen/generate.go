package cmd

import (
	"context"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
)

func generateCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "generate",
		Usage:     "generate a library (all versions) from a <name>.libsonnet-gen.json file",
		ArgsUsage: "[version...]",
		Description: `Generates every target of the file into <dir>/<output>, where <dir> is
the file's directory (or into <dir> itself for a single target without an
output). The library is named after the file: <name>.libsonnet-gen.json.
Pass versions as arguments to regenerate only those.

The file's "type" selects the input: kubernetes (default; CRDs or
Kubernetes OpenAPI v2/v3), jsonschema, openapi or helm.`,
		Flags: append([]cli.Flag{
			&cli.StringFlag{Name: "config", Aliases: []string{"c"}, Required: true, Usage: "library file, named <name>.libsonnet-gen.json"},
		}, helmAuthFlags()...),
		Action: func(ctx context.Context, c *cli.Command) error {
			auth, err := helmAuth(c, st)
			if err != nil {
				return err
			}
			return pipeline.FromConfigFile(ctx, c.String("config"), pipeline.Options{
				Versions: c.Args().Slice(),
				HelmAuth: auth,
			})
		},
	}
}
