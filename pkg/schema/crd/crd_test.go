package crd_test

import (
	"os"
	"path/filepath"
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/crd"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema/swagger"
)

func TestLoader_SingleCRD(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("testdata", "single-crd.yaml"))
	require.NoError(t, err)

	loader := &crd.Loader{}
	defs, err := loader.Load(data)
	require.NoError(t, err)

	// Key is reversed group + version + kind
	key := "io.cert-manager.v1.Certificate"
	cert := defs[key]
	require.NotNil(t, cert, "expected definition for %s", key)
	assert.Equal(t, swagger.TypeObject, cert.Type)
	assert.Contains(t, cert.Desc, "Certificate is a cert-manager resource")

	// Scope should be Namespaced
	require.NotNil(t, cert.Scope)
	assert.Equal(t, "Namespaced", *cert.Scope)

	// GVK should be populated
	require.Len(t, cert.XGvk, 1)
	assert.Equal(t, "cert-manager.io", cert.XGvk[0].Group)
	assert.Equal(t, "Certificate", cert.XGvk[0].Kind)
	assert.Equal(t, "v1", cert.XGvk[0].Version)
}

func TestLoader_MultiCRD(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("testdata", "multi-crd.yaml"))
	require.NoError(t, err)

	loader := &crd.Loader{}
	defs, err := loader.Load(data)
	require.NoError(t, err)

	// Should have 2 definitions (Certificate + Issuer)
	assert.Len(t, defs, 2)
	assert.Contains(t, defs, "io.cert-manager.v1.Certificate")
	assert.Contains(t, defs, "io.cert-manager.v1.Issuer")
}

func TestLoader_NestedProperties(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("testdata", "single-crd.yaml"))
	require.NoError(t, err)

	loader := &crd.Loader{}
	defs, err := loader.Load(data)
	require.NoError(t, err)

	cert := defs["io.cert-manager.v1.Certificate"]
	require.NotNil(t, cert)

	// spec should be an object with nested properties
	spec := cert.Props["spec"]
	require.NotNil(t, spec)
	assert.Equal(t, swagger.TypeObject, spec.Type)

	// issuerRef should have name and kind properties
	issuerRef := spec.Props["issuerRef"]
	require.NotNil(t, issuerRef)
	assert.Equal(t, swagger.TypeObject, issuerRef.Type)
	assert.Contains(t, issuerRef.Props, "name")
	assert.Contains(t, issuerRef.Props, "kind")
}

func TestLoader_ArrayItems(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("testdata", "single-crd.yaml"))
	require.NoError(t, err)

	loader := &crd.Loader{}
	defs, err := loader.Load(data)
	require.NoError(t, err)

	cert := defs["io.cert-manager.v1.Certificate"]
	require.NotNil(t, cert)

	spec := cert.Props["spec"]
	require.NotNil(t, spec)

	dnsNames := spec.Props["dnsNames"]
	require.NotNil(t, dnsNames)
	assert.Equal(t, swagger.TypeArray, dnsNames.Type)
	require.NotNil(t, dnsNames.Items)
	assert.Equal(t, swagger.TypeString, dnsNames.Items.Type)
}

func TestLoader_MetadataInjected(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("testdata", "single-crd.yaml"))
	require.NoError(t, err)

	loader := &crd.Loader{}
	defs, err := loader.Load(data)
	require.NoError(t, err)

	cert := defs["io.cert-manager.v1.Certificate"]
	require.NotNil(t, cert)

	// Top-level should have metadata
	assert.Contains(t, cert.Props, "metadata", "top-level props should have metadata")

	// Nested objects should NOT have metadata injected
	spec := cert.Props["spec"]
	require.NotNil(t, spec)
	assert.NotContains(t, spec.Props, "metadata", "nested props should not have metadata")
}

func TestLoader_InvalidYAML(t *testing.T) {
	loader := &crd.Loader{}
	_, err := loader.Load([]byte(": : : invalid"))
	require.Error(t, err)
}

func TestLoader_EmptyYAML(t *testing.T) {
	loader := &crd.Loader{}
	defs, err := loader.Load([]byte(""))
	require.NoError(t, err)
	assert.Empty(t, defs)
}

func TestLoader_MinimalCRD(t *testing.T) {
	data, err := os.ReadFile(filepath.Join("testdata", "minimal-crd.yaml"))
	require.NoError(t, err)

	loader := &crd.Loader{}
	defs, err := loader.Load(data)
	require.NoError(t, err)

	key := "com.example.v1.Minimal"
	minimal := defs[key]
	require.NotNil(t, minimal, "expected definition for %s", key)
	assert.Equal(t, swagger.TypeObject, minimal.Type)

	// Scope should be Cluster
	require.NotNil(t, minimal.Scope)
	assert.Equal(t, "Cluster", *minimal.Scope)

	// No properties means empty Props map (except metadata injected at top level)
	assert.Contains(t, minimal.Props, "metadata")
}

func TestLoader_Variants(t *testing.T) {
	data := []byte(`
# leading comment document
---
apiVersion: v1
kind: List
items:
  - apiVersion: apiextensions.k8s.io/v1
    kind: CustomResourceDefinition
    metadata: {name: as.example.com}
    spec:
      group: example.com
      scope: Cluster
      names: {kind: A, plural: as}
      versions:
        - name: v1
          schema:
            openAPIV3Schema:
              type: object
              properties:
                spec:
                  type: object
                  properties:
                    port: {x-kubernetes-int-or-string: true}
                    list: {type: array}
        - name: v2
---
apiVersion: apps/v1
kind: Deployment
metadata: {name: not-a-crd}
---
apiVersion: apiextensions.k8s.io/v1beta1
kind: CustomResourceDefinition
metadata: {name: bs.example.com}
spec:
  group: example.com
  version: v1beta1
  scope: Namespaced
  names: {kind: B, plural: bs}
  validation:
    openAPIV3Schema:
      type: object
      properties:
        spec: {type: object, properties: {name: {type: string}}}
---
`)
	defs, err := (&crd.Loader{}).Load(data)
	require.NoError(t, err)

	a := defs["com.example.v1.A"]
	require.NotNil(t, a, "CRDs inside a List are loaded")
	assert.Equal(t, "Cluster", *a.Scope)
	assert.Equal(t, swagger.Type(""), a.Props["spec"].Props["port"].Type, "int-or-string is untyped")
	assert.Contains(t, a.Props, "metadata")
	assert.NotContains(t, defs, "com.example.v2.A", "versions without schema are skipped")

	b := defs["com.example.v1beta1.B"]
	require.NotNil(t, b, "v1beta1 CRDs with top-level validation are converted")
	assert.Contains(t, b.Props["spec"].Props, "name")
	assert.Len(t, defs, 2)
}
