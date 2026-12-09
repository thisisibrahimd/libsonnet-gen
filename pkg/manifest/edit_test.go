package manifest

import (
	"encoding/json"
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

type orderedEntry struct {
	Output string `json:"output"`
	Type   string `json:"type"`
	Schema string `json:"schema"`
}

var newEntry = orderedEntry{Output: "lib/c", Type: "jsonschema", Schema: "https://x/c.json"}

func TestAddEntry(t *testing.T) {
	tests := map[string]struct{ in, want string }{
		"two spaces": {
			"{\n  \"$schema\": \"s\",\n  \"libraries\": {\n    \"b\": {\"output\": \"lib/b\", \"crds\": [\"https://x\"]},\n    \"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]}\n  }\n}\n",
			"{\n  \"$schema\": \"s\",\n  \"libraries\": {\n    \"b\": {\"output\": \"lib/b\", \"crds\": [\"https://x\"]},\n    \"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]},\n    \"c\": {\n      \"output\": \"lib/c\",\n      \"type\": \"jsonschema\",\n      \"schema\": \"https://x/c.json\"\n    }\n  }\n}\n",
		},
		"tabs": {
			"{\n\t\"libraries\": {\n\t\t\"b\": {\"output\": \"lib/b\", \"crds\": [\"https://x\"]},\n\t\t\"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]}\n\t}\n}\n",
			"{\n\t\"libraries\": {\n\t\t\"b\": {\"output\": \"lib/b\", \"crds\": [\"https://x\"]},\n\t\t\"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]},\n\t\t\"c\": {\n\t\t\t\"output\": \"lib/c\",\n\t\t\t\"type\": \"jsonschema\",\n\t\t\t\"schema\": \"https://x/c.json\"\n\t\t}\n\t}\n}\n",
		},
		"empty libraries": {
			"{\n  \"$schema\": \"s\",\n  \"libraries\": {}\n}\n",
			"{\n  \"$schema\": \"s\",\n  \"libraries\": {\n    \"c\": {\n      \"output\": \"lib/c\",\n      \"type\": \"jsonschema\",\n      \"schema\": \"https://x/c.json\"\n    }\n  }\n}\n",
		},
		"compact": {
			`{"libraries": {"a": {"output": "lib/a", "crds": ["https://x"]}}}`,
			"{\"libraries\": {\"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]}, \"c\": {\n  \"output\": \"lib/c\",\n  \"type\": \"jsonschema\",\n  \"schema\": \"https://x/c.json\"\n}}}",
		},
		"crlf": {
			"{\r\n  \"libraries\": {\r\n    \"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]}\r\n  }\r\n}\r\n",
			"{\r\n  \"libraries\": {\r\n    \"a\": {\"output\": \"lib/a\", \"crds\": [\"https://x\"]},\r\n    \"c\": {\r\n      \"output\": \"lib/c\",\r\n      \"type\": \"jsonschema\",\r\n      \"schema\": \"https://x/c.json\"\r\n    }\r\n  }\r\n}\r\n",
		},
	}
	for name, tt := range tests {
		t.Run(name, func(t *testing.T) {
			got, err := AddEntry([]byte(tt.in), "c", newEntry)
			require.NoError(t, err)
			assert.Equal(t, tt.want, string(got))
			assert.True(t, json.Valid(got))
			_, problems := Parse(got, t.TempDir())
			assert.Empty(t, problems)
		})
	}
	_, err := AddEntry([]byte(tests["tabs"].in), "a", newEntry)
	require.ErrorContains(t, err, "already exists")
}

func TestRemoveEntry(t *testing.T) {
	in := "{\n  \"libraries\": {\n    \"a\": {\"output\": \"lib/a\"},\n    \"b\": {\"output\": \"lib/b\"},\n    \"c\": {\"output\": \"lib/c\"}\n  }\n}\n"
	for name, want := range map[string]string{
		"a": "{\n  \"libraries\": {\n    \"b\": {\"output\": \"lib/b\"},\n    \"c\": {\"output\": \"lib/c\"}\n  }\n}\n",
		"b": "{\n  \"libraries\": {\n    \"a\": {\"output\": \"lib/a\"},\n    \"c\": {\"output\": \"lib/c\"}\n  }\n}\n",
		"c": "{\n  \"libraries\": {\n    \"a\": {\"output\": \"lib/a\"},\n    \"b\": {\"output\": \"lib/b\"}\n  }\n}\n",
	} {
		got, err := RemoveEntry([]byte(in), name)
		require.NoError(t, err)
		assert.Equal(t, want, string(got), name)
	}
	got, err := RemoveEntry([]byte(`{"libraries": {"a": {"output": "lib/a"}}}`), "a")
	require.NoError(t, err)
	assert.Equal(t, `{"libraries": {}}`, string(got))
	_, err = RemoveEntry([]byte(in), "zz")
	require.ErrorContains(t, err, "unknown library zz")
}

func TestSetValue(t *testing.T) {
	in := "{\n  \"libraries\": {\n    \"redis\": {\n      \"output\": \"lib/redis\",\n      \"helm\": {\"chart\": \"oci://r/redis\", \"version\": \"20.1.0\"}\n    }\n  }\n}\n"
	got, err := SetValue([]byte(in), []string{"redis", "helm", "version"}, "20.2.0")
	require.NoError(t, err)
	assert.Equal(t, strings.Replace(in, "20.1.0", "20.2.0", 1), string(got))
	_, err = SetValue([]byte(in), []string{"redis", "nope", "version"}, "x")
	require.ErrorContains(t, err, "redis.nope not found")

	specs := "{\"libraries\": {\"x\": {\"output\": \"l\", \"type\": \"helm\", \"specs\": [\n  {\"output\": \"1\", \"helm\": {\"chart\": \"c\", \"version\": \"1.0.0\"}},\n  {\"output\": \"2\", \"helm\": {\"chart\": \"c\", \"version\": \"2.0.0\"}}\n]}}}"
	got, err = SetValue([]byte(specs), []string{"x", "specs", "[1]", "helm", "version"}, "2.1.0")
	require.NoError(t, err)
	assert.Equal(t, strings.Replace(specs, "2.0.0", "2.1.0", 1), string(got))
	_, err = SetValue([]byte(specs), []string{"x", "specs", "[2]", "helm"}, "x")
	require.ErrorContains(t, err, "x.specs.[2] not found")
}

func TestSave(t *testing.T) {
	dir := t.TempDir()
	p := filepath.Join(dir, FileName)
	require.NoError(t, os.WriteFile(p, []byte(`{"libraries": {}}`), 0o644))
	_, err := Save(p, []byte(`{"libraries": {"x": {"crds": ["https://x"]}}}`))
	require.ErrorContains(t, err, "not written")
	data, _ := os.ReadFile(p)
	assert.Equal(t, `{"libraries": {}}`, string(data), "invalid edits leave the file unchanged")

	m, err := Save(p, []byte(`{"libraries": {"x": {"output": "lib/x", "crds": ["https://x"]}}}`))
	require.NoError(t, err)
	assert.Len(t, m.Libraries, 1)
	entries, _ := os.ReadDir(dir)
	assert.Len(t, entries, 1, "no temporary file is left behind")
}
