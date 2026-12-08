package cmd

import (
	"io"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

func outputFlag() cli.Flag {
	return &cli.StringFlag{Name: "output", Aliases: []string{"o"}, Usage: "output file (default: stdout)"}
}

// writeOutput writes content to path atomically, or to stdout when path is
// empty or "-".
func (s streams) writeOutput(path, content string) error {
	if path == "" || path == "-" {
		_, err := io.WriteString(s.out, content)
		return err
	}
	return writer.WriteFile(path, content)
}
