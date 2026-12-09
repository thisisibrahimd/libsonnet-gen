// Package cmd implements the libsonnet-gen command line interface.
package cmd

import (
	"context"
	"io"
	"os"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/version"
)

// NewRootCommand returns the libsonnet-gen CLI.
//
// Subcommands:
//
//	generate             all versions of a library from <name>.libsonnet-gen.json
//	generate <type>      one library from flags (kubernetes, jsonschema, openapi, helm)
//	init                 create libsonnet-gen.json
//	validate             check libsonnet-gen.json offline
//	install              generate every library of libsonnet-gen.json
//	add, remove          edit libsonnet-gen.json and install or prune
//	update, outdated     move pinned versions to the newest release, or report them
func NewRootCommand() *cli.Command {
	return NewRootCommandWithIO(os.Stdin, os.Stdout, os.Stderr)
}

// NewRootCommandWithIO is NewRootCommand with explicit streams (for tests).
func NewRootCommandWithIO(stdin io.Reader, stdout, stderr io.Writer) *cli.Command {
	st := streams{in: stdin, out: stdout, err: stderr}

	return &cli.Command{
		Name:                  "libsonnet-gen",
		Usage:                 "generate Jsonnet libraries from Kubernetes OpenAPI/CRDs, JSON Schema, OpenAPI and Helm charts",
		Version:               version.Get(),
		Writer:                stdout,
		ErrWriter:             stderr,
		EnableShellCompletion: true,
		Flags: []cli.Flag{
			&cli.BoolFlag{Name: "debug", Usage: "enable debug logging", Sources: cli.EnvVars("LIBSONNET_GEN_DEBUG")},
			&cli.StringFlag{
				Name: "log-format", Value: "text", Usage: "log format: text or json",
				Validator: oneOf("text", "json"),
			},
		},
		Before: func(ctx context.Context, c *cli.Command) (context.Context, error) {
			SetupLogging(st.err, c.Bool("debug"), c.String("log-format"))
			return ctx, nil
		},
		Commands: []*cli.Command{
			generateCommand(st),
			initCommand(),
			validateCommand(),
			installCommand(st),
			addCommand(st),
			removeCommand(),
			updateCommand(st),
			outdatedCommand(st),
		},
	}
}

type streams struct {
	in       io.Reader
	out, err io.Writer
}

func oneOf(values ...string) func(string) error {
	return func(s string) error {
		if slices.Contains(values, s) {
			return nil
		}
		return xerrors.Newf("invalid value %q, must be one of %s", s, strings.Join(values, ", "))
	}
}
