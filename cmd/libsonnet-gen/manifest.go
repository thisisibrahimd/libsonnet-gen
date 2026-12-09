package cmd

import (
	"context"
	"log/slog"
	"os"
	"path/filepath"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest"
)

func manifestFlag() cli.Flag {
	return &cli.StringFlag{Name: "manifest", Usage: "manifest file (default: " + manifest.FileName + " in the current or a parent directory)"}
}

// findManifest returns --manifest, or the manifest found from the current
// directory upward.
func findManifest(c *cli.Command) (string, error) {
	if m := c.String("manifest"); m != "" {
		return m, nil
	}
	cwd, err := os.Getwd()
	if err != nil {
		return "", err
	}
	return manifest.Find(cwd)
}

func initCommand() *cli.Command {
	return &cli.Command{
		Name:  "init",
		Usage: "create " + manifest.FileName + " in the current directory",
		Action: func(_ context.Context, c *cli.Command) error {
			if c.Args().Present() {
				return xerrors.Messagef("unexpected arguments %q", c.Args().Slice())
			}
			cwd, err := os.Getwd()
			if err != nil {
				return err
			}
			if parent, err := manifest.Find(filepath.Dir(cwd)); err == nil {
				slog.Warn("a parent directory has a manifest; commands run here will use the new one instead", slog.String("parent", parent))
			}
			p, err := manifest.Create(cwd)
			if err != nil {
				return err
			}
			slog.Info("created manifest", slog.String("file", p))
			slog.Info(`next: add a library to "libraries", e.g. "podinfo": {"output": "lib/podinfo", "type": "helm", "helm": {"chart": "oci://ghcr.io/stefanprodan/charts/podinfo"}}, then run libsonnet-gen install`)
			return nil
		},
	}
}

func validateCommand() *cli.Command {
	return &cli.Command{
		Name:  "validate",
		Usage: "check " + manifest.FileName + " without fetching, generating or writing anything",
		Flags: []cli.Flag{manifestFlag()},
		Action: func(_ context.Context, c *cli.Command) error {
			if c.Args().Present() {
				return xerrors.Messagef("unexpected arguments %q", c.Args().Slice())
			}
			file, err := findManifest(c)
			if err != nil {
				return err
			}
			m, problems, err := manifest.Load(file)
			if err != nil {
				return err
			}
			if len(problems) > 0 {
				for _, p := range problems {
					slog.Error(p.Msg, slog.String("path", p.Path), slog.String("library", p.Library))
				}
				return xerrors.Messagef("%s: %d problem(s)", m.File, len(problems))
			}
			slog.Info("manifest is valid", slog.String("file", m.File), slog.Int("libraries", len(m.Libraries)))
			return nil
		},
	}
}
