package cmd

import (
	"context"
	"encoding/json"
	"fmt"
	"log/slog"
	"os"
	"slices"
	"strings"
	"text/tabwriter"

	"github.com/mdobak/go-xerrors"

	"github.com/urfave/cli/v3"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/install"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/lock"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/manifest/infer"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/version"
)

// loadManifest finds and loads a valid manifest and returns its bytes.
func loadManifest(c *cli.Command) (*manifest.Manifest, []byte, error) {
	file, err := findManifest(c)
	if err != nil {
		return nil, nil, err
	}
	m, problems, err := manifest.Load(file)
	if err != nil {
		return nil, nil, err
	}
	if len(problems) > 0 {
		return nil, nil, xerrors.Newf("%s is invalid; fix it first (see libsonnet-gen validate): %w", m.File, manifest.Error(problems))
	}
	data, err := os.ReadFile(m.File)
	return m, data, err
}

// selectNames returns names, or every library; unknown names are an error.
func selectNames(m *manifest.Manifest, names []string) ([]*manifest.Library, error) {
	var libs []*manifest.Library
	var unknown, all []string
	for i := range m.Libraries {
		all = append(all, m.Libraries[i].Name)
	}
	for _, n := range names {
		if !slices.Contains(all, n) {
			unknown = append(unknown, n)
		}
	}
	if len(unknown) > 0 {
		return nil, xerrors.Messagef("unknown library %s; the manifest has: %s", strings.Join(unknown, ", "), strings.Join(all, ", "))
	}
	for i := range m.Libraries {
		if len(names) == 0 || slices.Contains(names, m.Libraries[i].Name) {
			libs = append(libs, &m.Libraries[i])
		}
	}
	return libs, nil
}

func installNames(ctx context.Context, m *manifest.Manifest, names []string, auth credentials.Options) ([]install.Result, error) {
	return install.Run(ctx, m, install.Options{Names: names, Generator: version.Get(), HelmAuth: auth})
}

func addCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "add",
		Usage:     "add a library to " + manifest.FileName + " from a source, inferring its type, and install it",
		ArgsUsage: "<name> <source>",
		Description: `The source is an oci:// chart, a chart name with --repo, a local chart
directory or .tgz (helm); a GitHub repository URL with --crd-path
(kubernetes, versions discovered from tags); or a URL or file that is read
once: an OpenAPI document (openapi), CRDs (kubernetes) or a JSON Schema
(jsonschema). --type skips inference. Without --prefix, a Kubernetes
prefix is derived from the CRD groups.`,
		Flags: append([]cli.Flag{
			manifestFlag(),
			&cli.StringFlag{Name: "type", Usage: "kubernetes, jsonschema, openapi or helm (default: inferred)", Validator: oneOf("kubernetes", "jsonschema", "openapi", "helm")},
			&cli.StringFlag{Name: "output", Aliases: []string{"o"}, Usage: "library directory, relative to the project root (default: lib/<name>)"},
			descriptionFlag(), patchDirFlag(), extensionDirFlag(),
			prefixFlag(), includeFlag(), repoFlag(), versionFlag(), schemaModeFlag(""),
			&cli.StringFlag{Name: "crd-path", Usage: "kubernetes: directory of the CRD manifests in a GitHub repository"},
			&cli.StringFlag{Name: "username-env", Usage: "helm: environment variable holding the registry/repository username"},
			&cli.StringFlag{Name: "password-env", Usage: "helm: environment variable holding the password"},
			&cli.BoolFlag{Name: "no-install", Usage: "only edit the manifest"},
			&cli.BoolFlag{Name: "dry-run", Usage: "print the entry and write nothing"},
		}, helmAuthFlags(false)...),
		Action: func(ctx context.Context, c *cli.Command) error { return runAdd(ctx, c, st) },
	}
}

func runAdd(ctx context.Context, c *cli.Command, st streams) error {
	if c.NArg() != 2 {
		return xerrors.Message("usage: libsonnet-gen add <name> <source>")
	}
	name := c.Args().Get(0)
	auth, err := helmAuth(c, st)
	if err != nil {
		return err
	}
	m, data, err := loadManifest(c)
	if err != nil {
		return err
	}
	if slices.ContainsFunc(m.Libraries, func(l manifest.Library) bool { return l.Name == name }) {
		return xerrors.Messagef("library %s already exists", name)
	}
	entry, err := inferEntry(ctx, c, m.Root, name)
	if err != nil {
		return err
	}
	edited, err := manifest.AddEntry(data, name, entry)
	if err != nil {
		return err
	}
	if c.Bool("dry-run") {
		if _, problems := manifest.Parse(edited, m.Root); len(problems) > 0 {
			return xerrors.Newf("the entry is invalid: %w", manifest.Error(problems))
		}
		out, err := json.MarshalIndent(map[string]any{name: entry}, "", "  ")
		if err != nil {
			return err
		}
		_, err = fmt.Fprintln(st.out, string(out))
		return err
	}
	if m, err = manifest.Save(m.File, edited); err != nil {
		return err
	}
	slog.Info("added library", slog.String("library", name), slog.String("type", entry.Type), slog.String("output", entry.Output))
	if c.Bool("no-install") {
		return nil
	}
	results, err := installNames(ctx, m, []string{name}, auth)
	if err == nil {
		err = report(results)
	}
	if err != nil {
		return xerrors.Newf("%s was added to the manifest but not installed (retry with libsonnet-gen install %s): %w", name, name, err)
	}
	return nil
}

func inferEntry(ctx context.Context, c *cli.Command, root, name string) (*infer.Entry, error) {
	cwd, err := os.Getwd()
	if err != nil {
		return nil, err
	}
	output := c.String("output")
	if output == "" {
		output = "lib/" + name
	}
	return infer.Infer(ctx, c.Args().Get(1), infer.Flags{
		Type: c.String("type"), Output: output, Description: c.String("description"),
		PatchDir: c.String("patch-dir"), ExtensionDir: c.String("extension-dir"),
		Prefix: c.String("prefix"), CrdPath: c.String("crd-path"), Include: c.String("include"),
		Repo: c.String("repo"), Version: c.String("version"), SchemaMode: c.String("schema-mode"),
		UsernameEnv: c.String("username-env"), PasswordEnv: c.String("password-env"),
	}, infer.Options{Root: root, Cwd: cwd})
}

func removeCommand() *cli.Command {
	return &cli.Command{
		Name:      "remove",
		Usage:     "remove libraries from " + manifest.FileName + ", the lock and the disk",
		ArgsUsage: "<name>...",
		Flags: []cli.Flag{
			manifestFlag(),
			&cli.BoolFlag{Name: "keep-files", Usage: "keep the generated files; only stop managing the libraries"},
		},
		Action: func(_ context.Context, c *cli.Command) error {
			names := c.Args().Slice()
			if len(names) == 0 {
				return xerrors.Message("usage: libsonnet-gen remove <name>...")
			}
			m, data, err := loadManifest(c)
			if err != nil {
				return err
			}
			if _, err := selectNames(m, names); err != nil {
				return err
			}
			for _, n := range names {
				if data, err = manifest.RemoveEntry(data, n); err != nil {
					return err
				}
			}
			if _, err := manifest.Save(m.File, data); err != nil {
				return err
			}
			if err := install.Forget(m.Root, names, c.Bool("keep-files")); err != nil {
				return err
			}
			slog.Info("removed libraries", slog.Any("libraries", names), slog.Bool("keptFiles", c.Bool("keep-files")))
			return nil
		},
	}
}

func outdatedCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "outdated",
		Usage:     "list libraries behind their upstream versions (read-only)",
		ArgsUsage: "[name...]",
		Flags: append([]cli.Flag{
			manifestFlag(),
			&cli.BoolFlag{Name: "json", Usage: "print a JSON array instead of a table"},
			&cli.BoolFlag{Name: "exit-code", Usage: "exit 1 when a library is outdated, missing versions or failed"},
		}, helmAuthFlags(false)...),
		Action: func(ctx context.Context, c *cli.Command) error { return runOutdated(ctx, c, st) },
	}
}

func runOutdated(ctx context.Context, c *cli.Command, st streams) error {
	auth, err := helmAuth(c, st)
	if err != nil {
		return err
	}
	m, _, err := loadManifest(c)
	if err != nil {
		return err
	}
	libs, err := selectNames(m, c.Args().Slice())
	if err != nil {
		return err
	}
	lk, err := lock.Read(m.Root)
	if err != nil {
		return err
	}
	rows := make([]install.Row, 0, len(libs))
	for _, l := range libs {
		row := install.Outdated(ctx, m, lk, l, auth)
		if row.Error != "" {
			slog.Error("cannot list versions", slog.String("library", l.Name), slog.String("error", row.Error))
		}
		rows = append(rows, row)
	}
	if err := printRows(st, rows, c.Bool("json")); err != nil {
		return err
	}
	if c.Bool("exit-code") && slices.ContainsFunc(rows, func(r install.Row) bool {
		return r.Status == install.StatusOutdated || r.Status == install.StatusMissing || r.Status == install.StatusError
	}) {
		return xerrors.Message("some libraries are outdated")
	}
	return nil
}

func printRows(st streams, rows []install.Row, asJSON bool) error {
	if asJSON {
		out, err := json.MarshalIndent(rows, "", "  ")
		if err != nil {
			return err
		}
		_, err = fmt.Fprintln(st.out, string(out))
		return err
	}
	tw := tabwriter.NewWriter(st.out, 0, 4, 2, ' ', 0)
	fmt.Fprintln(tw, "NAME\tCURRENT\tLATEST\tSTATUS")
	for _, r := range rows {
		fmt.Fprintf(tw, "%s\t%s\t%s\t%s\n", r.Name, dash(r.Current), dash(r.Latest), r.Status)
	}
	return tw.Flush()
}

func dash(s string) string {
	if s == "" {
		return "-"
	}
	return s
}

func updateCommand(st streams) *cli.Command {
	return &cli.Command{
		Name:      "update",
		Usage:     "move versions pinned in " + manifest.FileName + " to the newest release and install them",
		ArgsUsage: "[name...]",
		Description: `Rewrites helm.version and specGenerator.versions to the newest version
matching includeVersions (stable releases by default), then installs the
changed libraries. Floating versions (discovered versions, charts without a
version) are pinned in the lock instead: use install --refresh for those.`,
		Flags:  append([]cli.Flag{manifestFlag()}, helmAuthFlags(false)...),
		Action: func(ctx context.Context, c *cli.Command) error { return runUpdate(ctx, c, st) },
	}
}

// bump is the change update makes to one library's pins.
type bump struct {
	name     string
	pins     []install.Pin
	old, new []string
}

func runUpdate(ctx context.Context, c *cli.Command, st streams) error {
	auth, err := helmAuth(c, st)
	if err != nil {
		return err
	}
	m, data, err := loadManifest(c)
	if err != nil {
		return err
	}
	libs, err := selectNames(m, c.Args().Slice())
	if err != nil {
		return err
	}

	var bumps []bump
	var errs error
	edited := data
	for _, l := range libs {
		b, next, err := planBump(ctx, m.Root, l, edited, auth)
		if err != nil {
			slog.Error("cannot list versions", slog.String("library", l.Name), slog.Any("error", err))
			errs = xerrors.Append(errs, xerrors.Join(l.Name, err))
			continue
		}
		if b != nil {
			edited = next
			bumps = append(bumps, *b)
		}
	}
	if len(bumps) == 0 {
		return errs
	}
	if m, err = manifest.Save(m.File, edited); err != nil {
		return err
	}
	failed, err := installBumps(ctx, m, bumps, auth)
	if err != nil {
		return err
	}
	return xerrors.Append(errs, restoreFailed(m.File, edited, bumps, failed))
}

// planBump rewrites the pins of l in data to the newest upstream version. It
// returns a nil bump when nothing changes.
func planBump(ctx context.Context, root string, l *manifest.Library, data []byte, auth credentials.Options) (*bump, []byte, error) {
	pins := install.Pins(l)
	if len(pins) == 0 {
		if install.Listable(l) {
			slog.Info("nothing pinned; use libsonnet-gen install --refresh "+l.Name, slog.String("library", l.Name))
		} else {
			slog.Info("not updatable", slog.String("library", l.Name))
		}
		return nil, data, nil
	}
	versions, _, err := install.Candidates(ctx, root, l, auth)
	if err == nil && len(versions) == 0 {
		err = xerrors.Message("no versions match")
	}
	if err != nil {
		return nil, data, err
	}
	b := &bump{name: l.Name}
	for _, p := range pins {
		v, changed := install.Bumped(p, versions[0])
		if !changed {
			continue
		}
		if data, err = manifest.SetValue(data, p.Path, v); err != nil {
			return nil, data, err
		}
		b.pins = append(b.pins, p)
		b.old = append(b.old, fmt.Sprint(p.Value))
		b.new = append(b.new, fmt.Sprint(v))
	}
	if len(b.pins) == 0 {
		slog.Info("up to date", slog.String("library", l.Name), slog.String("version", versions[0]))
		return nil, data, nil
	}
	return b, data, nil
}

// installBumps installs the bumped libraries and returns the failures.
func installBumps(ctx context.Context, m *manifest.Manifest, bumps []bump, auth credentials.Options) (map[string]error, error) {
	names := make([]string, len(bumps))
	for i, b := range bumps {
		names[i] = b.name
	}
	results, err := installNames(ctx, m, names, auth)
	if err != nil {
		return nil, err
	}
	failed := map[string]error{}
	for _, r := range results {
		if r.Outcome == install.Failed {
			failed[r.Name] = r.Err
		}
	}
	return failed, nil
}

// restoreFailed puts back the previous values of libraries that failed to
// install, and reports the others.
func restoreFailed(file string, edited []byte, bumps []bump, failed map[string]error) error {
	var errs error
	restored := edited
	for _, b := range bumps {
		ferr, ok := failed[b.name]
		if !ok {
			slog.Info(fmt.Sprintf("%s: %s -> %s", b.name, strings.Join(b.old, ", "), strings.Join(b.new, ", ")))
			continue
		}
		for _, p := range b.pins {
			var err error
			if restored, err = manifest.SetValue(restored, p.Path, p.Value); err != nil {
				return err
			}
		}
		slog.Error("update failed; manifest entry restored", slog.String("library", b.name), slog.Any("error", ferr))
		errs = xerrors.Append(errs, xerrors.Join(b.name, ferr))
	}
	if len(failed) > 0 {
		if _, err := manifest.Save(file, restored); err != nil {
			return err
		}
	}
	return errs
}
