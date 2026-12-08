package jsonschema_test

import (
	"context"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/sebdah/goldie/v2"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/jsonschema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

func TestLibrary(t *testing.T) {
	tests := []struct {
		name string
		file string
	}{
		{
			name: "golangci-schema",
			file: "testdata/golangci-schema.json",
		},
		{
			name: "kind-schema",
			file: "testdata/kind-schema.json",
		},
		{
			name: "identity-schema",
			file: "testdata/identity-schema.json",
		},
		{
			name: "kratos-schema",
			file: "testdata/kratos-schema.json",
		},
		{
			name: "simple-schema",
			file: "testdata/simple-schema.json",
		},
		{
			name: "tslint-schema",
			file: "testdata/tslint-schema.json",
		},
		{
			name: "map-test-schema",
			file: "testdata/map-test-schema.json",
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			sch, err := schema.Compile(context.Background(), tt.file)
			require.NoError(t, err)
			got := jsonschema.Library("schema", sch)

			// format the generated libsonnet file
			formattedLibsonnet := formatDebug(t, tt.name, got.String())

			// compare
			verifyLibsonnetFileMatch(t, tt.name, []byte(formattedLibsonnet))
		})
	}
}

// verifyLibsonnetFileMatch verify that the generated libsonnet file matches the golden libsonnet file in our golden directory
func verifyLibsonnetFileMatch(t *testing.T, name string, v []byte) {
	g := goldie.New(
		t,
		goldie.WithFixtureDir("./testdata"),
		goldie.WithNameSuffix(".golden.libsonnet"),
		goldie.WithTestNameForDir(false),
		goldie.WithSubTestNameForDir(false),
	)

	g.Assert(t, strings.ReplaceAll(name, " ", "_"), v)
}

// formatDebug formats content and, on failure, writes the raw output to a temp
// file for inspection. Test helper only — not exposed to end users.
func formatDebug(t *testing.T, path, content string) string {
	t.Helper()
	formatted, err := writer.Format(path, content)
	if err != nil {
		debugPath := filepath.Join(t.TempDir(), filepath.Base(path)+".libsonnet")
		os.WriteFile(debugPath, []byte(content), 0o644)
		t.Fatalf("%s: %v\nraw content dumped to: %s", path, err, debugPath)
	}
	return formatted
}
