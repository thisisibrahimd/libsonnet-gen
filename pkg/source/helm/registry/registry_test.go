package registry_test

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/registry"
)

func TestParseRef(t *testing.T) {
	r, err := registry.ParseRef("oci://registry:5000/a/b/chart:1.0.0+x", "")
	require.NoError(t, err)
	assert.Equal(t, registry.Ref{Host: "registry:5000", Repo: "a/b/chart", Tag: "1.0.0_x"}, r)

	r, err = registry.ParseRef("oci://ghcr.io/org/chart", "2.0.0")
	require.NoError(t, err)
	assert.Equal(t, "2.0.0", r.Tag)

	_, err = registry.ParseRef("oci://ghcr.io", "")
	require.Error(t, err)
	_, err = registry.ParseRef("oci://ghcr.io/org/chart@sha256:abc", "")
	require.Error(t, err)
}
