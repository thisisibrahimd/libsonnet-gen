// Command libsonnet-gen generates Jsonnet libraries from schemas.
package main

import (
	"context"
	"log/slog"
	"os"
	"os/signal"
	"syscall"

	cmd "github.com/thisisibrahimd/libsonnet-gen/cmd/libsonnet-gen"
)

func main() {
	if err := run(); err != nil {
		slog.Error("libsonnet-gen failed", slog.Any("error", err))
		os.Exit(1)
	}
}

func run() error {
	cmd.SetupLogging(os.Stderr, false, "text")
	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()
	return cmd.NewRootCommand().Run(ctx, os.Args)
}
