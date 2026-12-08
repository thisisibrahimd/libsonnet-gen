package jsonschema

import (
	"encoding/json"
	"fmt"
	"math/big"
	"strings"

	"github.com/samber/lo"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/builder"
)

const maxDocValueLen = 120

// docComment documents a helper: description, deprecation, allowed values
// and default.
func docComment(v *view) string {
	var lines []string
	if d := strings.TrimSpace(v.desc); d != "" {
		lines = append(lines, d)
	}
	if v.deprecated {
		lines = append(lines, "**Deprecated**")
	}
	if len(v.enum) > 0 {
		vals := lo.Map(v.enum, func(e any, _ int) string { return shortJSON(e) })
		lines = append(lines, "Allowed values: "+strings.Join(vals, ", "))
	}
	if v.def != nil {
		if s := shortJSON(*v.def); s != "" {
			lines = append(lines, "Default: "+s)
		}
	}
	return strings.Join(lines, "\n\n")
}

func withComment(t builder.Type, comment string) builder.Type {
	if comment == "" {
		return t
	}
	return builder.Comment(t, comment)
}

func joinDoc(parts ...string) string {
	var out []string
	for _, p := range parts {
		if p = strings.TrimSpace(p); p != "" {
			out = append(out, p)
		}
	}
	return strings.Join(out, "\n\n")
}

func shortJSON(v any) string {
	b, err := json.Marshal(normalizeJSON(v))
	if err != nil {
		return fmt.Sprint(v)
	}
	s := string(b)
	if len(s) > maxDocValueLen {
		s = s[:maxDocValueLen] + "..."
	}
	return "`" + s + "`"
}

// normalizeJSON converts numbers decoded by the jsonschema library into
// values encoding/json can marshal.
func normalizeJSON(v any) any {
	switch t := v.(type) {
	case *big.Rat:
		if t.IsInt() {
			return json.Number(t.Num().String())
		}
		f, _ := t.Float64()
		return f
	case *big.Int:
		return json.Number(t.String())
	case []any:
		out := make([]any, len(t))
		for i := range t {
			out[i] = normalizeJSON(t[i])
		}
		return out
	case map[string]any:
		out := make(map[string]any, len(t))
		for k, x := range t {
			out[k] = normalizeJSON(x)
		}
		return out
	}
	return v
}
