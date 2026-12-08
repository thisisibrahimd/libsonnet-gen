package builder

import (
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestSortFields(t *testing.T) {
	sorted := []Type{
		Local(String("abc", "")),
		Local(String("def", "")),

		String("#", ""),

		String("#aaa", ""),
		String("aaa", ""),

		String("bbb", ""),

		String("#ccc", ""),
		String("ccc", ""),

		String("ddd", ""),
	}

	unsorted := []Type{
		Local(String("def", "")),
		String("aaa", ""),
		String("bbb", ""),
		String("#aaa", ""),
		Local(String("abc", "")),
		String("#ccc", ""),
		String("ddd", ""),
		String("ccc", ""),
		String("#", ""),
	}

	SortFields(unsorted)

	assert.Equal(t, sorted, unsorted)
}

func TestLocal(t *testing.T) {
	cases := []struct {
		name string
		a, b Type
		is   bool
	}{
		{
			name: "a",
			a:    Local(String("a", "")),
			b:    String("b", ""),
			is:   true,
		},
		{
			name: "b",
			a:    String("b", ""),
			b:    Local(String("a", "")),
			is:   false,
		},
		{
			name: "both",
			a:    Local(String("a", "")),
			b:    Local(String("b", "")),
			is:   false,
		},
		{
			name: "none",
			a:    String("a", ""),
			b:    String("b", ""),
			is:   false,
		},
	}

	for _, c := range cases {
		t.Run(c.name, func(t *testing.T) {
			b := local(c.a, c.b)
			assert.Equal(t, c.is, b)
		})
	}
}
