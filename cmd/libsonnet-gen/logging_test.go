package cmd

import (
	"bytes"
	"encoding/json"
	"log/slog"
	"testing"

	"github.com/mdobak/go-xerrors"
	"github.com/stretchr/testify/assert"
	"github.com/stretchr/testify/require"
)

func versionsFailed() error {
	var errs error
	errs = xerrors.Append(errs, xerrors.Join("1.0.0", xerrors.New("boom")))
	errs = xerrors.Append(errs, xerrors.Join("2.0.0", xerrors.Message("bang")))
	return xerrors.Newf("2 of 3 versions failed: %w", errs)
}

func logError(t *testing.T, debug bool, format string, err error) string {
	t.Helper()
	prev := slog.Default()
	t.Cleanup(func() { slog.SetDefault(prev) })
	var buf bytes.Buffer
	SetupLogging(&buf, debug, format)
	slog.Error("failed", slog.Any("error", err))
	return buf.String()
}

func TestLogging_TextListsErrors(t *testing.T) {
	out := logError(t, false, "text", versionsFailed())
	assert.Contains(t, out, "2 of 3 versions failed:\n")
	assert.Contains(t, out, "1. 1.0.0: boom\n")
	assert.Contains(t, out, "2. 2.0.0: bang")
	assert.NotContains(t, out, " at ", "stack traces only with --debug")
}

func TestLogging_TextDebugPrintsStackTrace(t *testing.T) {
	out := logError(t, true, "text", versionsFailed())
	assert.Contains(t, out, "1. 1.0.0: boom\n")
	assert.Regexp(t, `at libsonnet-gen\.versionsFailed \(cmd/libsonnet-gen/logging_test\.go:\d+\)`, out)
}

func TestLogging_JSON(t *testing.T) {
	out := logError(t, false, "json", versionsFailed())
	var rec struct {
		Error jsonError `json:"error"`
	}
	require.NoError(t, json.Unmarshal([]byte(out), &rec))
	assert.Equal(t, "2 of 3 versions failed", rec.Error.Msg)
	require.Len(t, rec.Error.Errors, 2)
	assert.Equal(t, "1.0.0: boom", rec.Error.Errors[0].Msg)
	require.NotEmpty(t, rec.Error.Errors[0].Trace)
	assert.Equal(t, "libsonnet-gen.versionsFailed", rec.Error.Errors[0].Trace[0].Func)
	assert.Empty(t, rec.Error.Errors[1].Trace, "messages have no stack trace")
}
