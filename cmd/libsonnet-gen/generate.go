package cmd

import (
	"context"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
)

func generateCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "generate",
		Usage:     "generate a library (all versions) from a config.json",
		ArgsUsage: "[version...]",
		Description: `Generates every target of the config file into <outputDir>/<output>.
Pass versions as arguments to regenerate only those.

The config's "type" selects the input: kubernetes (default; CRDs or
Kubernetes OpenAPI v2/v3), jsonschema, openapi or helm.`,
		Flags: append([]cli.Flag{
			&cli.StringFlag{Name: "config", Aliases: []string{"c"}, Value: "config.json", Usage: "config file"},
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
