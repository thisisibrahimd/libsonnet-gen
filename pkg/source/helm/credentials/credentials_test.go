package credentials_test

import (
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/credentials"
)

func TestConfigHome(t *testing.T) {
	t.Setenv("HELM_CONFIG_HOME", "/x/helm")
	assert.Equal(t, "/x/helm", credentials.ConfigHome())
	t.Setenv("HELM_CONFIG_HOME", "")
	t.Setenv("XDG_CONFIG_HOME", "/xdg")
	assert.Equal(t, filepath.FromSlash("/xdg/helm"), credentials.ConfigHome())
}

func TestFromConfig(t *testing.T) {
	t.Setenv("REG_USER", "u")
	t.Setenv("REG_PASS", "p")
	got, err := credentials.FromConfig(credentials.Options{PlainHTTP: true},
		&config.HelmAuth{UsernameEnv: "REG_USER", PasswordEnv: "REG_PASS", CAFile: "ca.pem", PassCredentials: true}, "/cfg")
	require.NoError(t, err)
	assert.Equal(t, "u", got.Username)
	assert.Equal(t, "p", got.Password)
	assert.Equal(t, filepath.FromSlash("/cfg/ca.pem"), got.CAFile)
	assert.True(t, got.PlainHTTP)
	assert.True(t, got.PassCredentialsAll)

	// explicit credentials win over the config
	got, err = credentials.FromConfig(credentials.Options{Username: "cli", Password: "x"},
		&config.HelmAuth{UsernameEnv: "REG_USER", PasswordEnv: "REG_PASS"}, "/cfg")
	require.NoError(t, err)
	assert.Equal(t, "cli", got.Username)

	_, err = credentials.FromConfig(credentials.Options{}, &config.HelmAuth{UsernameEnv: "NOPE_U", PasswordEnv: "NOPE_P"}, "/cfg")
	require.ErrorContains(t, err, "NOPE_U")
}
