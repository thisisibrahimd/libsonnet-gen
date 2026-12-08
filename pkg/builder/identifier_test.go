package builder

import (
	"testing"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/writer"
)

func TestIsIdentifier(t *testing.T) {
	tests := []struct {
		in   string
		want bool
	}{
		{"foo", true},
		{"_foo", true},
		{"foo1", true},
		{"FooBar", true},
		{"", false},
		{"1foo", false},
		{"foo-bar", false},
		{"foo bar", false},
		{"$schema", false},
		{"@type", false},
		{"foo:bar", false},
		{"ünïcode", false},
		{"local", false},
		{"importbin", false},
	}
	for _, tt := range tests {
		t.Run(tt.in, func(t *testing.T) {
			if got := IsIdentifier(tt.in); got != tt.want {
				t.Errorf("IsIdentifier(%q) = %v, want %v", tt.in, got, tt.want)
			}
		})
	}
}

func TestIdentifier(t *testing.T) {
	tests := []struct {
		in   string
		want string
	}{
		{"foo", "foo"},
		{"fooBar", "fooBar"},
		{"foo-bar", "fooBar"},
		{"foo_bar", "fooBar"},
		{"foo.bar", "fooBar"},
		{"foo bar", "fooBar"},
		{"$schema", "schema"},
		{"@type", "type"},
		{"1st", "_1st"},
		{"URL", "url"},
		{"URLPath", "urlPath"},
		{"myURL", "myURL"},
		{"Kind", "kind"},
		{"local", "local_"},
		{"$", "value"},
		{"", "value"},
		{"x-kubernetes-int-or-string", "xKubernetesIntOrString"},
	}
	for _, tt := range tests {
		t.Run(tt.in, func(t *testing.T) {
			got := Identifier(tt.in)
			if got != tt.want {
				t.Errorf("Identifier(%q) = %q, want %q", tt.in, got, tt.want)
			}
			if !IsIdentifier(got) {
				t.Errorf("Identifier(%q) = %q is not a valid identifier", tt.in, got)
			}
		})
	}
}

func TestTitleIdentifier(t *testing.T) {
	tests := map[string]string{
		"foo":     "Foo",
		"foo-bar": "FooBar",
		"local":   "Local",
		"1st":     "1st",
		"$":       "Value",
		"URL":     "Url",
	}
	for in, want := range tests {
		if got := TitleIdentifier(in); got != want {
			t.Errorf("TitleIdentifier(%q) = %q, want %q", in, got, want)
		}
	}
}

// TestEscapeKey_ProducesValidJsonnet renders objects whose keys are arbitrary
// strings and checks the result parses as Jsonnet.
func TestEscapeKey_ProducesValidJsonnet(t *testing.T) {
	keys := []string{
		"foo", "foo-bar", "$schema", "@type", "foo bar", "1st", "foo:bar",
		"it's", `back\slash`, "tab\there", "new\nline", "ünïcode", "local",
		"#hash", "a/b", "a.b",
	}
	for _, k := range keys {
		t.Run(k, func(t *testing.T) {
			obj := Object("", String(k, "v"))
			if _, err := writer.Format("test", obj.String()); err != nil {
				t.Fatalf("key %q produced invalid jsonnet %q: %v", k, obj.String(), err)
			}
			ref := SuperRef(k)
			if _, err := writer.Format("test", "{ a: "+ref.String()+" }"); err != nil {
				t.Fatalf("SuperRef(%q) produced invalid jsonnet %q: %v", k, ref.String(), err)
			}
		})
	}
}
