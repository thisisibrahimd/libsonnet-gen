// Package version exposes the build version of libsonnet-gen.
package version

import "runtime/debug"

// Version is set at build time via
// -ldflags "-X github.com/thisisibrahimd/libsonnet-gen/pkg/version.Version=v1.2.3".
// When unset, the module version recorded by `go install` is used.
var Version = ""

// Get returns the version of the running binary.
func Get() string {
	if Version != "" {
		return Version
	}
	if info, ok := debug.ReadBuildInfo(); ok && info.Main.Version != "" && info.Main.Version != "(devel)" {
		return info.Main.Version
	}
	return "dev"
}
