package manifest

import (
	"bytes"
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"strings"

	"github.com/mdobak/go-xerrors"
)

// The editor changes a manifest in place, by byte offsets, so that key
// order, indentation and every other entry stay byte-for-byte the same.

// member is one "key": value pair of a JSON object.
type member struct {
	key                string
	keyStart, valStart int
	valEnd             int // exclusive
}

// object is a scanned JSON object: the offsets of its braces and members.
type object struct {
	open, close int // offsets of '{' and '}'
	members     []member
}

func (o object) find(key string) (int, bool) {
	for i, m := range o.members {
		if m.key == key {
			return i, true
		}
	}
	return 0, false
}

func skipSpace(data []byte, i int) int {
	for i < len(data) && (data[i] == ' ' || data[i] == '\t' || data[i] == '\n' || data[i] == '\r') {
		i++
	}
	return i
}

// scanValue returns the end offset (exclusive) of the JSON value at i.
func scanValue(data []byte, i int) (int, error) {
	i = skipSpace(data, i)
	if i >= len(data) {
		return 0, xerrors.Message("unexpected end of JSON")
	}
	switch data[i] {
	case '{':
		o, err := scanObject(data, i)
		return o.close + 1, err
	case '[':
		i = skipSpace(data, i+1)
		if i < len(data) && data[i] == ']' {
			return i + 1, nil
		}
		for {
			end, err := scanValue(data, i)
			if err != nil {
				return 0, err
			}
			i = skipSpace(data, end)
			if i >= len(data) {
				return 0, xerrors.Message("unterminated array")
			}
			if data[i] == ']' {
				return i + 1, nil
			}
			if data[i] != ',' {
				return 0, xerrors.Messagef("expected ',' or ']' at offset %d", i)
			}
			i++
		}
	case '"':
		return scanString(data, i)
	default:
		j := i
		for j < len(data) && !strings.ContainsRune(" \t\r\n,]}", rune(data[j])) {
			j++
		}
		if j == i {
			return 0, xerrors.Messagef("unexpected %q at offset %d", data[i], i)
		}
		return j, nil
	}
}

func scanString(data []byte, i int) (int, error) {
	for j := i + 1; j < len(data); j++ {
		switch data[j] {
		case '\\':
			j++
		case '"':
			return j + 1, nil
		}
	}
	return 0, xerrors.Message("unterminated string")
}

// scanObject scans the object starting at i.
func scanObject(data []byte, i int) (object, error) {
	i = skipSpace(data, i)
	if i >= len(data) || data[i] != '{' {
		return object{}, xerrors.Messagef("expected an object at offset %d", i)
	}
	o := object{open: i}
	i = skipSpace(data, i+1)
	if i < len(data) && data[i] == '}' {
		o.close = i
		return o, nil
	}
	for {
		i = skipSpace(data, i)
		if i >= len(data) || data[i] != '"' {
			return o, xerrors.Messagef("expected a key at offset %d", i)
		}
		keyEnd, err := scanString(data, i)
		if err != nil {
			return o, err
		}
		var key string
		if err := json.Unmarshal(data[i:keyEnd], &key); err != nil {
			return o, err
		}
		j := skipSpace(data, keyEnd)
		if j >= len(data) || data[j] != ':' {
			return o, xerrors.Messagef("expected ':' at offset %d", j)
		}
		valStart := skipSpace(data, j+1)
		valEnd, err := scanValue(data, valStart)
		if err != nil {
			return o, err
		}
		o.members = append(o.members, member{key: key, keyStart: i, valStart: valStart, valEnd: valEnd})
		i = skipSpace(data, valEnd)
		if i >= len(data) {
			return o, xerrors.Message("unterminated object")
		}
		if data[i] == '}' {
			o.close = i
			return o, nil
		}
		if data[i] != ',' {
			return o, xerrors.Messagef("expected ',' or '}' at offset %d", i)
		}
		i++
	}
}

// libraries returns the scanned "libraries" object of a manifest and the
// offset of its key.
func libraries(data []byte) (object, int, error) {
	top, err := scanObject(data, 0)
	if err != nil {
		return object{}, 0, err
	}
	k, ok := top.find("libraries")
	if !ok {
		return object{}, 0, xerrors.Message("the manifest has no libraries object")
	}
	o, err := scanObject(data, top.members[k].valStart)
	return o, top.members[k].keyStart, err
}

// lineIndent returns the whitespace before offset i on its line.
func lineIndent(data []byte, i int) string {
	start := bytes.LastIndexByte(data[:i], '\n') + 1
	end := start
	for end < i && (data[end] == ' ' || data[end] == '\t') {
		end++
	}
	if end != i {
		return "" // something else precedes i on its line
	}
	return string(data[start:end])
}

// indentUnit is the file's first indentation, or two spaces.
func indentUnit(data []byte) string {
	for _, line := range bytes.Split(data, []byte("\n")) {
		n := 0
		for n < len(line) && (line[n] == ' ' || line[n] == '\t') {
			n++
		}
		if n > 0 && n < len(line) {
			return string(line[:n])
		}
	}
	return "  "
}

func newline(data []byte) string {
	if bytes.Contains(data, []byte("\r\n")) {
		return "\r\n"
	}
	return "\n"
}

// marshal formats value with the file's indentation, nested below indent.
func marshal(data []byte, value any, indent string) ([]byte, error) {
	out, err := json.MarshalIndent(value, indent, indentUnit(data))
	if err != nil {
		return nil, err
	}
	if nl := newline(data); nl != "\n" {
		out = bytes.ReplaceAll(out, []byte("\n"), []byte(nl))
	}
	return out, nil
}

func splice(data []byte, start, end int, text []byte) []byte {
	out := make([]byte, 0, len(data)-(end-start)+len(text))
	out = append(out, data[:start]...)
	out = append(out, text...)
	return append(out, data[end:]...)
}

// AddEntry appends the library name with entry (any JSON-marshalable value)
// at the end of "libraries".
func AddEntry(data []byte, name string, entry any) ([]byte, error) {
	libs, libsKey, err := libraries(data)
	if err != nil {
		return nil, err
	}
	if _, ok := libs.find(name); ok {
		return nil, xerrors.Messagef("library %s already exists", name)
	}
	key, err := json.Marshal(name)
	if err != nil {
		return nil, err
	}
	nl, unit := newline(data), indentUnit(data)

	if n := len(libs.members); n > 0 {
		last := libs.members[n-1]
		indent := lineIndent(data, last.keyStart)
		value, err := marshal(data, entry, indent)
		if err != nil {
			return nil, err
		}
		sep := ", "
		if indent != "" || bytes.Contains(data[libs.open:last.keyStart], []byte("\n")) {
			sep = "," + nl + indent
		}
		text := append([]byte(sep), key...)
		text = append(append(text, ": "...), value...)
		return splice(data, last.valEnd, last.valEnd, text), nil
	}

	outer := lineIndent(data, libsKey)
	indent := outer + unit
	value, err := marshal(data, entry, indent)
	if err != nil {
		return nil, err
	}
	text := append([]byte(nl+indent), key...)
	text = append(append(text, ": "...), value...)
	text = append(text, (nl + outer)...)
	return splice(data, libs.open+1, libs.close, text), nil
}

// RemoveEntry deletes the library name from "libraries".
func RemoveEntry(data []byte, name string) ([]byte, error) {
	libs, _, err := libraries(data)
	if err != nil {
		return nil, err
	}
	k, ok := libs.find(name)
	if !ok {
		return nil, xerrors.Messagef("unknown library %s", name)
	}
	m := libs.members[k]
	switch {
	case len(libs.members) == 1:
		return splice(data, libs.open+1, libs.close, nil), nil
	case k > 0:
		return splice(data, libs.members[k-1].valEnd, m.valEnd, nil), nil
	default:
		return splice(data, m.keyStart, libs.members[1].keyStart, nil), nil
	}
}

// arrayElems returns the [start, end) spans of the elements of the array at i.
func arrayElems(data []byte, i int) ([][2]int, error) {
	i = skipSpace(data, i)
	if i >= len(data) || data[i] != '[' {
		return nil, xerrors.Messagef("expected an array at offset %d", i)
	}
	var elems [][2]int
	i = skipSpace(data, i+1)
	if i < len(data) && data[i] == ']' {
		return nil, nil
	}
	for {
		start := skipSpace(data, i)
		end, err := scanValue(data, start)
		if err != nil {
			return nil, err
		}
		elems = append(elems, [2]int{start, end})
		i = skipSpace(data, end)
		if i >= len(data) || data[i] == ']' {
			return elems, nil
		}
		i++ // ','
	}
}

// SetValue replaces the value at path below "libraries" with value. A path
// element "[n]" selects an array element.
func SetValue(data []byte, path []string, value any) ([]byte, error) {
	top, _, err := libraries(data)
	if err != nil {
		return nil, err
	}
	start, end, indentAt := top.open, top.close+1, top.open
	for i, key := range path {
		where := strings.Join(path[:i+1], ".")
		if n, ok := strings.CutPrefix(key, "["); ok {
			var idx int
			if _, err := fmt.Sscanf(n, "%d]", &idx); err != nil {
				return nil, xerrors.Messagef("bad index in %s", where)
			}
			elems, err := arrayElems(data, start)
			if err != nil {
				return nil, err
			}
			if idx < 0 || idx >= len(elems) {
				return nil, xerrors.Messagef("%s not found", where)
			}
			start, end, indentAt = elems[idx][0], elems[idx][1], elems[idx][0]
			continue
		}
		o, err := scanObject(data, start)
		if err != nil {
			return nil, err
		}
		k, ok := o.find(key)
		if !ok {
			return nil, xerrors.Messagef("%s not found", where)
		}
		m := o.members[k]
		start, end, indentAt = m.valStart, m.valEnd, m.keyStart
	}
	if len(path) == 0 {
		return nil, xerrors.Message("empty path")
	}
	text, err := marshal(data, value, lineIndent(data, indentAt))
	if err != nil {
		return nil, err
	}
	return splice(data, start, end, text), nil
}

// Save validates data as the manifest at file and replaces the file
// atomically. Nothing is written when data has problems.
func Save(file string, data []byte) (*Manifest, error) {
	m, problems := Parse(data, filepath.Dir(file))
	if len(problems) > 0 {
		return nil, xerrors.Newf("the edited manifest is invalid (not written): %w", Error(problems))
	}
	m.File = file
	st, err := os.Stat(file)
	if err != nil {
		return nil, err
	}
	tmp, err := os.CreateTemp(filepath.Dir(file), "."+FileName+".tmp-*")
	if err != nil {
		return nil, xerrors.Newf("write manifest: %w", err)
	}
	defer os.Remove(tmp.Name())
	if _, err := tmp.Write(data); err != nil {
		_ = tmp.Close()
		return nil, xerrors.Newf("write manifest: %w", err)
	}
	if err := tmp.Close(); err != nil {
		return nil, xerrors.Newf("write manifest: %w", err)
	}
	if err := os.Chmod(tmp.Name(), st.Mode().Perm()); err != nil {
		return nil, err
	}
	if err := os.Rename(tmp.Name(), file); err != nil {
		return nil, xerrors.Newf("write manifest: %w", err)
	}
	return m, nil
}
