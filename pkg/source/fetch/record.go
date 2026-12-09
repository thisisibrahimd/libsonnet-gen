package fetch

import "context"

// Recorder is told about every source document a generation reads: CRDs,
// schemas, OpenAPI documents, chart archives and OCI chart layers. Index,
// tag and token requests are discovery traffic and are not recorded.
// Returning an error aborts the read (install --frozen uses this to reject
// content that changed upstream).
type Recorder interface {
	Record(location string, body []byte) error
}

type recorderKey struct{}

// WithRecorder returns a context whose source reads are reported to r.
func WithRecorder(ctx context.Context, r Recorder) context.Context {
	return context.WithValue(ctx, recorderKey{}, r)
}

// Record reports a source read to the context's recorder, if any. location
// is a URL (credentials are redacted by the recorder's caller through
// Redact) or a local path.
func Record(ctx context.Context, location string, body []byte) error {
	r, ok := ctx.Value(recorderKey{}).(Recorder)
	if !ok {
		return nil
	}
	return r.Record(location, body)
}
