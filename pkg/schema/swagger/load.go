package swagger

import (
	"context"

	"github.com/mdobak/go-xerrors"

	"github.com/thisisibrahimd/libsonnet-gen/pkg/source/fetch"
)

// Loader parses raw spec data into Definitions. It is implemented by
// OpenAPILoader and by the crd package.
type Loader interface {
	Load(data []byte) (Definitions, error)
}

// Load reads a spec from a file path or URL (with timeouts and retries, see
// package fetch) and parses it using loader.
func Load(ctx context.Context, loader Loader, uri string) (Definitions, error) {
	data, err := fetch.Get(ctx, uri)
	if err != nil {
		return nil, err
	}
	if err := fetch.Record(ctx, uri, data); err != nil {
		return nil, err
	}
	defs, err := loader.Load(data)
	if err != nil {
		return nil, xerrors.Newf("%s: %w", fetch.Redact(uri), err)
	}
	return defs, nil
}
