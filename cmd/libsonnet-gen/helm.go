package cmd

import (
	"bufio"
	"context"
	"io"
	"os"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/pipeline"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

func helmCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:  "helm",
		Usage: "generate a values library for a Helm chart",
		Description: `The chart is one of:
  --chart <name> --repo https://charts.example.com     classic chart repository
  --chart <name> --repo <name>                          repository added with 'helm repo add'
  --chart <name> --repo oci://registry/namespace        OCI registry
  --chart oci://registry/namespace/name                 OCI registry
  --chart ./chart-1.0.0.tgz | https://.../chart.tgz     packaged chart
  --chart ./path/to/chart                               unpacked chart

Credentials of 'helm repo add' and 'helm registry login' are used
automatically; see the auth flags to override them.`,
		Flags: append([]cli.Flag{
			&cli.StringFlag{Name: "chart", Required: true, Usage: "chart name, oci:// reference, archive or directory"},
			&cli.StringFlag{Name: "repo", Usage: "chart repository URL or name, or oci:// namespace"},
			&cli.StringFlag{Name: "chart-version", Usage: "chart version (default: latest stable)"},
			&cli.StringFlag{
				Name: "schema-mode", Value: config.SchemaModeAuto,
				Usage:     "values schema source: auto (values.schema.json, else inferred), schema, infer, merge",
				Validator: oneOf(config.SchemaModeAuto, config.SchemaModeSchema, config.SchemaModeInfer, config.SchemaModeMerge),
			},
			outputFlag(),
		}, helmAuthFlags()...),
		Action: func(ctx context.Context, c *cli.Command) error {
			auth, err := helmAuth(c, st)
			if err != nil {
				return err
			}
			lib, err := pipeline.Helm(ctx, config.HelmChart{
				Chart:      c.String("chart"),
				Repo:       c.String("repo"),
				Version:    c.String("chart-version"),
				SchemaMode: c.String("schema-mode"),
			}, auth)
			if err != nil {
				return err
			}
			return st.writeOutput(c.String("output"), lib)
		},
	}
}

func helmAuthFlags() []cli.Flag {
	const cat = "Helm repository / registry authentication"
	return []cli.Flag{
		&cli.StringFlag{Name: "username", Category: cat, Usage: "chart repository / registry username", Sources: cli.EnvVars("LIBSONNET_GEN_HELM_USERNAME")},
		&cli.BoolFlag{Name: "password-stdin", Category: cat, Usage: "read the password from stdin (or set LIBSONNET_GEN_HELM_PASSWORD)"},
		&cli.StringFlag{Name: "ca-file", Category: cat, Usage: "verify certificates using this CA bundle"},
		&cli.StringFlag{Name: "cert-file", Category: cat, Usage: "client certificate (mTLS)"},
		&cli.StringFlag{Name: "key-file", Category: cat, Usage: "client certificate key (mTLS)"},
		&cli.BoolFlag{Name: "insecure-skip-tls-verify", Category: cat, Usage: "skip TLS certificate verification"},
		&cli.BoolFlag{Name: "plain-http", Category: cat, Usage: "use plain http for OCI registries and allow credentials over http"},
		&cli.BoolFlag{Name: "pass-credentials", Category: cat, Usage: "send repository credentials to all domains"},
		&cli.StringFlag{Name: "repository-config", Category: cat, Usage: "Helm repositories file", Sources: cli.EnvVars("HELM_REPOSITORY_CONFIG")},
		&cli.StringFlag{Name: "registry-config", Category: cat, Usage: "Helm registry config file", Sources: cli.EnvVars("HELM_REGISTRY_CONFIG")},
		&cli.BoolFlag{Name: "no-helm-credentials", Category: cat, Usage: "do not use credentials stored by the Helm CLI"},
	}
}

func helmAuth(c *cli.Command, st streams) (credentials.Options, error) {
	a := credentials.Options{
		Username:              c.String("username"),
		Password:              os.Getenv("LIBSONNET_GEN_HELM_PASSWORD"),
		CAFile:                c.String("ca-file"),
		CertFile:              c.String("cert-file"),
		KeyFile:               c.String("key-file"),
		InsecureSkipTLSVerify: c.Bool("insecure-skip-tls-verify"),
		PlainHTTP:             c.Bool("plain-http"),
		PassCredentialsAll:    c.Bool("pass-credentials"),
		RepositoryConfig:      c.String("repository-config"),
		RegistryConfig:        c.String("registry-config"),
		NoHelmCredentials:     c.Bool("no-helm-credentials"),
	}
	if c.Bool("password-stdin") {
		line, err := bufio.NewReader(st.in).ReadString('\n')
		if err != nil && err != io.EOF {
			return a, xerrors.Newf("reading password from stdin: %w", err)
		}
		a.Password = strings.TrimRight(line, "\r\n")
	}
	if (a.CertFile == "") != (a.KeyFile == "") {
		return a, xerrors.New("--cert-file and --key-file must be used together")
	}
	if a.Password != "" && a.Username == "" {
		return a, xerrors.New("a password requires --username")
	}
	return a, nil
}
