package builder

import (
	"sort"
	"strings"
)

// SortFields sorts object fields in place: locals first, then by name, with
// hidden "#name" docsonnet fields directly before the field they document.
func SortFields(fields []Type) {
	sort.SliceStable(fields, func(i, j int) bool {
		a := fields[i].Name()
		b := fields[j].Name()

		if local(fields[i], fields[j]) {
			return true
		}
		if local(fields[j], fields[i]) {
			return false
		}

		if a == trim(b) {
			return false
		}
		if b == trim(a) {
			return true
		}

		return trim(a) < trim(b)
	})
}

func trim(s string) string {
	return strings.TrimPrefix(s, "#")
}

func local(a, b Type) bool {
	_, aOk := a.(LocalType)
	_, bOk := b.(LocalType)
	return aOk && !bOk
}
