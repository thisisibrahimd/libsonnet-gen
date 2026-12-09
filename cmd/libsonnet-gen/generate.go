package cmd

import (
	"context"
	"os"
	"path/filepath"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

func generateCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "generate",
		Usage:     "generate a library from a <name>.libsonnet-gen.json file, or from flags with generate <type>",
		ArgsUsage: "[version...]",
		Description: `With --config, generates every target of the file into <dir>/<output>,
where <dir> is the file's directory (or into <dir> itself for a single
target without an output). The library is named after the file:
<name>.libsonnet-gen.json. Pass versions as arguments to regenerate only
those. The file's "type" selects the input: kubernetes (default; CRDs or
Kubernetes OpenAPI v2/v3), jsonschema, openapi or helm.

generate <type> builds one library from flags directly into -o DIR. It
writes the same files as --config with a single target and no output.`,
		Flags: append([]cli.Flag{
			&cli.StringFlag{Name: "config", Aliases: []string{"c"}, Local: true, Usage: "library file, named <name>.libsonnet-gen.json"},
		}, helmAuthFlags(true)...),
		Commands: generateTypeCommands(st),
		Action: func(ctx context.Context, c *cli.Command) error {
			if c.String("config") == "" {
				return xerrors.Message("--config is required (or use generate kubernetes|jsonschema|openapi|helm)")
			}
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

func generateTypeCommands(st streams) []*cli.Command {
	cmds := make([]*cli.Command, 0, len(libraryTypes))
	for _, lt := range libraryTypes {
		flags := append(lt.flags(), libraryFlags()...)
		if lt.helm {
			flags = append(flags, helmAuthFlags(false)...)
		}
		cmds = append(cmds, &cli.Command{
			Name:        lt.name,
			Usage:       lt.usage,
			Description: lt.description,
			Flags:       flags,
			Action: func(ctx context.Context, c *cli.Command) error {
				if c.Args().Present() {
					return xerrors.Messagef("unexpected arguments %q", c.Args().Slice())
				}
				cfg, err := typeConfig(lt, c)
				if err != nil {
					return err
				}
				var auth credentials.Options
				if lt.helm {
					if auth, err = helmAuth(c, st); err != nil {
						return err
					}
				}
				return pipeline.FromConfig(ctx, cfg, pipeline.Options{HelmAuth: auth})
			},
		})
	}
	return cmds
}

// typeConfig builds the single-target library described by the flags of a
// generate <type> command, written directly into --output.
func typeConfig(lt libraryType, c *cli.Command) (*config.Config, error) {
	cwd, err := os.Getwd()
	if err != nil {
		return nil, err
	}
	dir, err := filepath.Abs(c.String("output"))
	if err != nil {
		return nil, err
	}
	name := c.String("name")
	if name == "" {
		name = filepath.Base(dir)
	}
	lib, target, err := lt.build(c, cwd)
	if err != nil {
		return nil, err
	}
	lib.Description = c.String("description")
	lib.PatchDir = fetch.ResolvePath(cwd, c.String("patch-dir"))
	lib.ExtensionDir = fetch.ResolvePath(cwd, c.String("extension-dir"))
	cfg, err := config.ForTarget(lt.name, name, dir, lib, target)
	if err != nil {
		return nil, xerrors.Newf("invalid flags: %w", err)
	}
	return cfg, nil
}
