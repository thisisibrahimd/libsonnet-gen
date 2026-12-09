package cmd

import (
	"context"
	"log/slog"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/install"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/version"
)

func installCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "install",
		Usage:     "generate every library of " + manifest.FileName + " and keep libsonnet-gen.lock in sync",
		ArgsUsage: "[name...]",
		Description: `Generates each library into its output, skipping libraries whose entry,
local inputs and files match libsonnet-gen.lock, and pruning libraries and
versions removed from the manifest. Discovered versions and charts without
a version stay pinned in the lock until --refresh. Names restrict the run
to those libraries (nothing is pruned).`,
		Flags: append([]cli.Flag{
			manifestFlag(),
			&cli.IntFlag{Name: "jobs", Aliases: []string{"j"}, Value: 4, Usage: "libraries installed at once"},
			&cli.BoolFlag{Name: "refresh", Usage: "re-resolve discovered versions and charts without a version"},
			&cli.BoolFlag{Name: "check", Usage: "only report libraries out of sync with the lock; fetch and write nothing"},
			&cli.BoolFlag{Name: "frozen", Usage: "install exactly what the lock records; fail on any difference; never write the lock"},
			&cli.BoolFlag{Name: "force", Usage: "overwrite generated files in directories the lock does not record"},
		}, helmAuthFlags(false)...),
		Action: func(ctx context.Context, c *cli.Command) error {
			if c.Bool("check") && (c.Bool("frozen") || c.Bool("refresh") || c.Bool("force")) {
				return xerrors.Message("--check cannot be combined with --frozen, --refresh or --force")
			}
			if c.Bool("frozen") && c.Bool("refresh") {
				return xerrors.Message("--frozen and --refresh are mutually exclusive")
			}
			auth, err := helmAuth(c, st)
			if err != nil {
				return err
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
				return xerrors.Newf("%s is invalid: %w", m.File, manifest.Error(problems))
			}

			results, err := install.Run(ctx, m, install.Options{
				Names:     c.Args().Slice(),
				Jobs:      c.Int("jobs"),
				Refresh:   c.Bool("refresh"),
				Force:     c.Bool("force"),
				Check:     c.Bool("check"),
				Frozen:    c.Bool("frozen"),
				Generator: version.Get(),
				HelmAuth:  auth,
			})
			if err != nil {
				return err
			}
			return report(results)
		},
	}
}

// report logs one line per library and a summary, and fails when anything
// failed or is out of sync.
func report(results []install.Result) error {
	counts := map[install.Outcome]int{}
	var errs error
	for _, r := range results {
		counts[r.Outcome]++
		attrs := []any{slog.String("library", r.Name)}
		if r.Reason != "" {
			attrs = append(attrs, slog.String("reason", r.Reason))
		}
		switch r.Outcome {
		case install.Failed:
			slog.Error("failed", append(attrs, slog.Any("error", r.Err))...)
			errs = xerrors.Append(errs, xerrors.Join(r.Name, r.Err))
		case install.OutOfSync:
			slog.Warn("out of sync", attrs...)
			errs = xerrors.Append(errs, xerrors.Messagef("%s: %s", r.Name, r.Reason))
		default:
			slog.Info(string(r.Outcome), attrs...)
		}
	}
	slog.Info("install finished",
		slog.Int("generated", counts[install.Generated]),
		slog.Int("upToDate", counts[install.UpToDate]),
		slog.Int("pruned", counts[install.Pruned]),
		slog.Int("failed", counts[install.Failed]),
		slog.Int("outOfSync", counts[install.OutOfSync]),
	)
	if errs != nil {
		return xerrors.Newf("%d of %d libraries need attention: %w", counts[install.Failed]+counts[install.OutOfSync], len(results), errs)
	}
	return nil
}
