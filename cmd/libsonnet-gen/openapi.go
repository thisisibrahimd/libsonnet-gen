package cmd

import (
	"context"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
)

func openapiCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:  "openapi",
		Usage: "generate a library from the schemas of OpenAPI 2.0 (Swagger), 3.0 or 3.1 documents (JSON or YAML)",
		Description: `Generates one entry per schema (definitions / components.schemas).
For Kubernetes API specs, use a config with "type": "kubernetes" instead,
which generates the group/version/kind layout with constructors.`,
		Flags: []cli.Flag{
			&cli.StringSliceFlag{Name: "spec", Required: true, Usage: "OpenAPI document path or URL (repeatable)"},
			&cli.StringFlag{Name: "include", Usage: "regular expression selecting schema names"},
			outputFlag(),
		},
		Action: func(ctx context.Context, c *cli.Command) error {
			lib, err := pipeline.OpenAPI(ctx, c.StringSlice("spec"), c.String("include"))
			if err != nil {
				return err
			}
			return st.writeOutput(c.String("output"), lib)
		},
	}
}
