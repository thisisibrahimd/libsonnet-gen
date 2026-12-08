// Package helmvalues derives the JSON Schema of a Helm chart's values: the
// chart's values.schema.json, a schema inferred from values.yaml, or both
// merged, including the values of subcharts.
package helmvalues

import (
	"bytes"
	"context"
	"encoding/json"
	"log/slog"
	"maps"
	"slices"
	"strings"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/config"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/schema"
	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/helm/chart"
)

// resourceBase is the URL prefix for the in-memory schema resources.
const resourceBase = "mem://helm/"

// schemaSet is a values schema split into one resource per (sub)chart, so
// that each chart's local $refs keep resolving against its own document.
type schemaSet struct {
	root      string
	resources map[string]any
}

// Schema returns the compiled values schema of the chart.
//
// mode selects the schema source:
//   - auto (default): values.schema.json when present, otherwise inferred
//     from values.yaml
//   - schema: values.schema.json, failing when the chart has none
//   - infer: always infer from values.yaml
//   - merge: values.schema.json, extended with keys (and descriptions and
//     defaults) only present in values.yaml
//
// Subcharts are included under their name (or alias), each using the same
// mode. Schemas that fail to compile are retried in a reduced form, and in
// auto mode generation falls back to inference.
func Schema(ctx context.Context, c *chart.Chart, mode string) (*schema.Schema, error) {
	if mode == "" {
		mode = config.SchemaModeAuto
	}
	set := schemaSet{resources: map[string]any{}}
	root, err := set.add(c, mode, "")
	if err != nil {
		return nil, err
	}
	set.root = root

	sch, err := set.compile(ctx)
	if err != nil {
		slog.Warn("values schema failed to compile, retrying with a reduced schema", slog.Any("error", err))
		for u, doc := range set.resources {
			set.resources[u] = schema.Sanitize(doc, schema.SanitizeOptions{})
		}
		sch, err = set.compile(ctx)
	}
	if err != nil && mode == config.SchemaModeAuto {
		slog.Warn("values schema is unusable, inferring from values.yaml instead", slog.Any("error", err))
		return Schema(ctx, c, config.SchemaModeInfer)
	}
	if err != nil {
		return nil, xerrors.Newf("compiling values schema: %w", err)
	}
	return sch, nil
}

func (s *schemaSet) compile(ctx context.Context) (*schema.Schema, error) {
	c := schema.NewCompiler(ctx, nil)
	for u, doc := range s.resources {
		normalized, err := normalize(doc)
		if err != nil {
			return nil, err
		}
		if err := c.AddResource(u, normalized); err != nil {
			return nil, xerrors.Newf("%s: %w", strings.TrimPrefix(u, resourceBase), err)
		}
	}
	return c.Compile(s.root)
}

// normalize round-trips a document through JSON so that numbers have the
// representation expected by the jsonschema library.
func normalize(doc any) (any, error) {
	data, err := json.Marshal(doc)
	if err != nil {
		return nil, err
	}
	return schema.Unmarshal(data)
}

// add registers the schema of chart c (and its subcharts) and returns the
// resource URL of its root schema.
func (s *schemaSet) add(c *chart.Chart, mode, path string) (string, error) {
	doc, err := Document(c, mode)
	if err != nil {
		return "", xerrors.Newf("chart %s: %w", c.Metadata.Name, err)
	}

	for _, key := range slices.Sorted(maps.Keys(c.Dependencies)) {
		subURL, err := s.add(c.Dependencies[key], mode, path+"charts/"+key+"/")
		if err != nil {
			return "", err
		}
		attachSubchart(doc, key, subURL)
	}

	u := resourceBase + path + "values.schema.json"
	s.resources[u] = doc
	return u, nil
}

// attachSubchart adds the subchart schema under key unless the parent schema
// already describes that key.
func attachSubchart(doc map[string]any, key, subURL string) {
	props, _ := doc["properties"].(map[string]any)
	if props == nil {
		props = map[string]any{}
		doc["properties"] = props
	}
	if _, exists := props[key]; exists {
		return
	}
	props[key] = map[string]any{
		"$ref":        subURL,
		"description": "Values of the `" + key + "` subchart.",
	}
}

// Document returns the JSON Schema document for the chart's own values
// (without subcharts) according to mode.
func Document(c *chart.Chart, mode string) (map[string]any, error) {
	var explicit map[string]any
	if len(bytes.TrimSpace(c.Schema)) > 0 {
		doc, err := schema.Unmarshal(c.Schema)
		if err != nil {
			return nil, xerrors.Newf("parsing values.schema.json: %w", err)
		}
		m, ok := doc.(map[string]any)
		if !ok {
			return nil, xerrors.New("values.schema.json must be a JSON object")
		}
		explicit = m
	}

	switch mode {
	case config.SchemaModeSchema:
		if explicit == nil {
			return nil, xerrors.New("chart has no values.schema.json (use schemaMode auto, infer or merge)")
		}
		return explicit, nil
	case config.SchemaModeAuto:
		if explicit != nil {
			slog.Debug("using values.schema.json", slog.String("chart", c.Metadata.Name))
			return explicit, nil
		}
	}

	inferred, err := Infer(c.Values)
	if err != nil {
		return nil, xerrors.Newf("parsing values.yaml: %w", err)
	}
	if mode == config.SchemaModeMerge && explicit != nil {
		mergeSchema(explicit, inferred)
		return explicit, nil
	}
	slog.Debug("inferred values schema from values.yaml", slog.String("chart", c.Metadata.Name))
	return inferred, nil
}

// mergeSchema adds to dst whatever src (an inferred schema) knows that dst
// does not: missing properties, descriptions and defaults. dst's types and
// structure always win.
func mergeSchema(dst, src map[string]any) {
	for _, k := range []string{"description", "default"} {
		if _, ok := dst[k]; !ok {
			if v, ok := src[k]; ok {
				dst[k] = v
			}
		}
	}
	if _, isRef := dst["$ref"]; isRef {
		return
	}

	if srcProps, ok := src["properties"].(map[string]any); ok && len(srcProps) > 0 && allowsObject(dst) {
		dstProps, _ := dst["properties"].(map[string]any)
		if dstProps == nil {
			dstProps = map[string]any{}
			dst["properties"] = dstProps
		}
		for k, sv := range srcProps {
			dv, exists := dstProps[k]
			if !exists {
				dstProps[k] = sv
				continue
			}
			dm, ok1 := dv.(map[string]any)
			sm, ok2 := sv.(map[string]any)
			if ok1 && ok2 {
				mergeSchema(dm, sm)
			}
		}
	}

	if si, ok := src["items"].(map[string]any); ok {
		if di, ok := dst["items"].(map[string]any); ok {
			mergeSchema(di, si)
		}
	}
}

func allowsObject(s map[string]any) bool {
	switch t := s["type"].(type) {
	case nil:
		return true
	case string:
		return t == "object"
	case []any:
		for _, x := range t {
			if x == "object" {
				return true
			}
		}
	}
	return false
}
