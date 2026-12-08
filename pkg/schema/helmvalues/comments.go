package helmvalues

import (
	"regexp"
	"strings"

	"gopkg.in/yaml.v3"
)

var (
	helmDocsRe = regexp.MustCompile(`(?m)^\s*#\s?--\s+\S`)
	paramRe    = regexp.MustCompile(`(?m)^\s*#+\s*@param\s+(\S+)\s+(.+?)\s*$`)
)

// bitnamiParams collects `## @param <path> <description>` annotations
// (bitnami readme-generator). They are keyed by the dotted path of the
// value and may appear anywhere in the file, often grouped above a parent.
func bitnamiParams(values []byte) map[string]string {
	out := map[string]string{}
	for _, m := range paramRe.FindAllSubmatch(values, -1) {
		out[string(m[1])] = string(m[2])
	}
	return out
}

// yamlLikeRe matches comment lines that look like commented-out YAML
// (`key: value`, `key:`, `- item`) rather than prose.
var yamlLikeRe = regexp.MustCompile(`^\s*(-\s|-$|[\w.\-/"'\[\]]+:(\s|$))`)

// describe extracts the description of a key from its comments, trying in
// order: helm-docs `# -- text`, bitnami `## @param path text` and, for files
// following neither convention, the plain comment block above the key.
func (inf inferrer) describe(k, v *yaml.Node, path []string) string {
	for _, c := range []string{k.HeadComment, k.LineComment, v.LineComment} {
		if d := helmDocsComment(c); d != "" {
			return d
		}
	}
	if d, ok := inf.params[strings.Join(path, ".")]; ok {
		return d
	}
	if inf.helmDocs || len(inf.params) > 0 {
		return ""
	}

	var lines []string
	for _, l := range commentLines(k.HeadComment) {
		switch {
		case strings.HasPrefix(l, "@"):
			// annotations of other tools (@section, @skip, ...)
		case l == "":
			// a blank comment line separates unrelated blocks
			lines = nil
		case yamlLikeRe.MatchString(l):
			// commented-out YAML
		default:
			lines = append(lines, l)
		}
	}
	if len(lines) == 0 {
		for _, lc := range []string{k.LineComment, v.LineComment} {
			if l := strings.Join(commentLines(lc), " "); l != "" && !yamlLikeRe.MatchString(l) {
				return l
			}
		}
	}
	return strings.Join(lines, " ")
}

// helmDocsComment extracts a helm-docs description: the text after
// "# -- " plus continuation lines, ignoring @annotations except
// "@default -- text", which is appended.
func helmDocsComment(c string) string {
	var desc []string
	var def string
	in := false
	for _, l := range commentLines(c) {
		switch {
		case strings.HasPrefix(l, "-- "), l == "--":
			in = true
			desc = []string{strings.TrimSpace(strings.TrimPrefix(l, "--"))}
		case strings.HasPrefix(l, "@default --"):
			def = strings.TrimSpace(strings.TrimPrefix(l, "@default --"))
			in = false
		case strings.HasPrefix(l, "@"):
			in = false
		case in:
			desc = append(desc, l)
		}
	}
	out := strings.TrimSpace(strings.Join(desc, " "))
	if def != "" {
		out = strings.TrimSpace(out + " (default: " + def + ")")
	}
	return out
}

func commentLines(c string) []string {
	if c == "" {
		return nil
	}
	var out []string
	for _, l := range strings.Split(c, "\n") {
		l = strings.TrimSpace(l)
		l = strings.TrimLeft(l, "#")
		out = append(out, strings.TrimSpace(l))
	}
	return out
}
