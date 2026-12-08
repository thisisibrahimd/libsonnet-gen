package swagger

import (
	"testing"

	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func TestOpenAPILoader_OpenAPIv3YAML(t *testing.T) {
	data := []byte(`
openapi: 3.0.0
components:
  schemas:
    io.k8s.api.apps.v1.Deployment:
      type: object
      x-kubernetes-group-version-kind:
        - {group: apps, kind: Deployment, version: v1}
      properties:
        spec:
          allOf: [{$ref: '#/components/schemas/io.k8s.api.apps.v1.DeploymentSpec'}]
          default: {}
          description: Spec
    io.k8s.api.apps.v1.DeploymentSpec:
      type: object
      properties:
        replicas: {type: integer}
        template:
          type: object
          properties:
            nested: {$ref: '#/components/schemas/io.k8s.api.apps.v1.Leaf'}
        mixed:
          allOf:
            - {$ref: '#/components/schemas/io.k8s.api.apps.v1.Leaf'}
            - {type: object, properties: {extra: {type: string}}}
    io.k8s.api.apps.v1.Leaf:
      type: object
      properties:
        value: {type: [string, "null"]}
`)
	defs, err := (&OpenAPILoader{}).Load(data)
	require.NoError(t, err)

	spec := defs["io.k8s.api.apps.v1.Deployment"].Props["spec"]
	require.NotNil(t, spec)
	assert.Equal(t, "io.k8s.api.apps.v1.DeploymentSpec", spec.ResolvedRef, "allOf-wrapped $ref is resolved")
	assert.Contains(t, spec.Props, "replicas")

	nested := spec.Props["template"].Props["nested"]
	require.NotNil(t, nested, "refs inside inline objects are resolved")
	assert.Equal(t, TypeString, nested.Props["value"].Type, "type lists use the first non-null type")

	mixed := spec.Props["mixed"]
	assert.Contains(t, mixed.Props, "value")
	assert.Contains(t, mixed.Props, "extra")
}

func TestOpenAPILoader_RejectsGarbage(t *testing.T) {
	_, err := (&OpenAPILoader{}).Load([]byte("a: [\n"))
	require.Error(t, err)
}

func TestSchemaRef_PointerEscapes(t *testing.T) {
	ref := "#/components/schemas/a~1b~0c"
	assert.Equal(t, "a/b~c", Schema{DollarRef: &ref}.Ref())
}
