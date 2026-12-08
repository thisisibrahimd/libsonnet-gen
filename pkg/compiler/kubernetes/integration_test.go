package kubernetes_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/sebdah/goldie/v2"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/compiler/kubernetes"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/library"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

type k8sTestCase struct {
	version string
	swagger string
	prefix  string
}

var k8sTestCases = []k8sTestCase{
	{
		version: "1.35",
		swagger: "k8s-swagger-1.35.json",
		prefix:  "^io\\.k8s\\.(api|(kube-aggregator|apimachinery)\\.pkg\\.apis)\\..*",
	},
	// Add more versions here:
	// {
	// 	version: "1.34",
	// 	swagger: "k8s-swagger-1.34.json",
	// 	prefix:  "^io\\.k8s\\.(api|(kube-aggregator|apimachinery)\\.pkg\\.apis)\\..*",
	// },
}

func TestK8sSwagger_FullPipeline(t *testing.T) {
	if testing.Short() {
		t.Skip("skipping integration test: requires k8s swagger spec (~4MB)")
	}

	swaggerDir := "testdata"

	for _, tc := range k8sTestCases {
		t.Run(tc.version, func(t *testing.T) {
			data, err := os.ReadFile(filepath.Join(swaggerDir, tc.swagger))
			if err != nil {
				t.Fatalf("failed to read swagger spec %s: %v", tc.swagger, err)
			}

			loader := &swagger.OpenAPILoader{}
			defs, err := loader.Load(data)
			if err != nil {
				t.Fatalf("failed to load swagger definitions: %v", err)
			}

			files, err := kubernetes.Library(defs, kubernetes.Options{
				Prefix: tc.prefix, LibName: "k8s", Version: tc.version, Description: "k8s jsonnet library",
			})
			if err != nil {
				t.Fatal(err)
			}

			goldenDir := filepath.Join("testdata", "golden-k8s-"+tc.version)
			g := goldie.New(t,
				goldie.WithFixtureDir(goldenDir),
				goldie.WithNameSuffix(""),
				goldie.WithTestNameForDir(false),
				goldie.WithSubTestNameForDir(false),
			)

			main := library.Main(nil)
			g.Assert(t, library.MainFile, []byte(formatDebug(t, library.MainFile, main.String())))

			for name, content := range files {
				g.Assert(t, filepath.FromSlash(name), []byte(formatDebug(t, name, content)))
			}
		})
	}
}

// formatDebug formats content and, on failure, writes the raw output to a temp
// file for inspection. Test helper only — not exposed to end users.
func formatDebug(t *testing.T, path, content string) string {
	t.Helper()
	formatted, err := writer.Format(path, content)
	if err != nil {
		debugDir := t.TempDir()
		debugPath := filepath.Join(debugDir, filepath.Base(path))
		os.WriteFile(debugPath, []byte(content), 0o644)
		t.Fatalf("%s: %v\nraw content dumped to: %s", path, err, debugPath)
	}
	return formatted
}
