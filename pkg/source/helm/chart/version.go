package chart

import (
	"sort"
	"strings"

	"github.com/mdobak/go-xerrors"

	"golang.org/x/mod/semver"
)

// SelectVersion returns the version matching want ("1.2.3" also matches
// "v1.2.3" and vice versa) or, if want is empty, the newest stable version
// (the newest prerelease when there is no stable one).
func SelectVersion(versions []string, want string) (string, error) {
	if want != "" {
		for _, v := range versions {
			if v == want || strings.TrimPrefix(v, "v") == strings.TrimPrefix(want, "v") {
				return v, nil
			}
		}
		return "", xerrors.Newf("version %s not found", want)
	}
	sorted := append([]string{}, versions...)
	SortVersions(sorted)
	for _, v := range sorted {
		if semver.Prerelease(canonical(v)) == "" {
			return v, nil
		}
	}
	if len(sorted) > 0 {
		return sorted[0], nil
	}
	return "", xerrors.New("no versions available")
}

// SortVersions sorts versions newest first. Valid semantic versions sort
// before anything else; invalid ones keep a stable lexical order.
func SortVersions(versions []string) {
	sort.SliceStable(versions, func(i, j int) bool {
		a, b := canonical(versions[i]), canonical(versions[j])
		va, vb := semver.IsValid(a), semver.IsValid(b)
		switch {
		case va && vb:
			if c := semver.Compare(a, b); c != 0 {
				return c > 0
			}
			return versions[i] > versions[j]
		case va != vb:
			return va
		default:
			return versions[i] > versions[j]
		}
	})
}

func canonical(v string) string {
	if !strings.HasPrefix(v, "v") {
		v = "v" + v
	}
	return v
}
