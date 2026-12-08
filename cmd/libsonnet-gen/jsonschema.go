package cmd

import (
	"context"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
)

func jsonschemaCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:  "jsonschema",
		Usage: "generate a library from a JSON Schema (draft 4, 6, 7, 2019-09, 2020-12; JSON or YAML)",
		Flags: []cli.Flag{
			&cli.StringFlag{Name: "schema", Aliases: []string{"s"}, Required: true, Usage: "schema file path or URL"},
			outputFlag(),
		},
		Action: func(ctx context.Context, c *cli.Command) error {
			lib, err := pipeline.JSONSchema(ctx, c.String("schema"))
			if err != nil {
				return err
			}
			return st.writeOutput(c.String("output"), lib)
		},
	}
}
