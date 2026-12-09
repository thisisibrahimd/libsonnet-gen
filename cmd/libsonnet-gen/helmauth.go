package cmd

import (
	"bufio"
	"io"
	"os"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

// helmAuthFlags returns the Helm repository/registry authentication flags.
// local keeps them off subcommands.
func helmAuthFlags(local bool) []cli.Flag {
	const cat = "Helm repository / registry authentication"
	return []cli.Flag{
		&cli.StringFlag{Name: "username", Local: local, Category: cat, Usage: "chart repository / registry username", Sources: cli.EnvVars("LIBSONNET_GEN_HELM_USERNAME")},
		&cli.BoolFlag{Name: "password-stdin", Local: local, Category: cat, Usage: "read the password from stdin (or set LIBSONNET_GEN_HELM_PASSWORD)"},
		&cli.StringFlag{Name: "ca-file", Local: local, Category: cat, Usage: "verify certificates using this CA bundle"},
		&cli.StringFlag{Name: "cert-file", Local: local, Category: cat, Usage: "client certificate (mTLS)"},
		&cli.StringFlag{Name: "key-file", Local: local, Category: cat, Usage: "client certificate key (mTLS)"},
		&cli.BoolFlag{Name: "insecure-skip-tls-verify", Local: local, Category: cat, Usage: "skip TLS certificate verification"},
		&cli.BoolFlag{Name: "plain-http", Local: local, Category: cat, Usage: "use plain http for OCI registries and allow credentials over http"},
		&cli.BoolFlag{Name: "pass-credentials", Local: local, Category: cat, Usage: "send repository credentials to all domains"},
		&cli.StringFlag{Name: "repository-config", Local: local, Category: cat, Usage: "Helm repositories file", Sources: cli.EnvVars("HELM_REPOSITORY_CONFIG")},
		&cli.StringFlag{Name: "registry-config", Local: local, Category: cat, Usage: "Helm registry config file", Sources: cli.EnvVars("HELM_REGISTRY_CONFIG")},
		&cli.BoolFlag{Name: "no-helm-credentials", Local: local, Category: cat, Usage: "do not use credentials stored by the Helm CLI"},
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
