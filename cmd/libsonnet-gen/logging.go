package cmd

import (
	"context"
	"errors"
	"io"
	"log/slog"
	"path/filepath"
	"runtime"
	"strconv"
	"strings"

	"github.com/charmbracelet/log"
	"github.com/mdobak/go-xerrors"
)

// modulePath prefixes the function names of this module's stack frames.
const modulePath = "github.com/thisisibrahimd/libsonnet-gen/"

// moduleRoot is the directory of this module in the file names of stack
// frames: the source checkout, or modulePath when built with -trimpath.
var moduleRoot = func() string {
	_, file, _, _ := runtime.Caller(0)
	return filepath.Dir(filepath.Dir(filepath.Dir(file))) + "/"
}()

// SetupLogging installs the default slog logger: pretty, colored text on
// terminals (charmbracelet/log) or JSON. Errors logged as attribute values
// are expanded: multi-errors become one line per error and, with debug or
// JSON, each error carries its stack trace.
func SetupLogging(w io.Writer, debug bool, format string) {
	level := slog.LevelInfo
	if debug {
		level = slog.LevelDebug
	}
	var h slog.Handler
	if format == "json" {
		h = slog.NewJSONHandler(w, &slog.HandlerOptions{
			Level: level,
			ReplaceAttr: func(_ []string, a slog.Attr) slog.Attr {
				if err, ok := a.Value.Any().(error); ok {
					return slog.Any(a.Key, errorJSON(err))
				}
				return a
			},
		})
	} else {
		h = &errorHandler{
			Handler: log.NewWithOptions(w, log.Options{
				Level:           log.Level(level),
				ReportTimestamp: true,
				TimeFormat:      "15:04:05",
			}),
			trace: debug,
		}
	}
	slog.SetDefault(slog.New(h))
}

// errorHandler renders error attributes for the text logger, which prints
// multi-line values as an indented block.
type errorHandler struct {
	slog.Handler
	trace bool
}

func (h *errorHandler) Handle(ctx context.Context, r slog.Record) error {
	out := slog.NewRecord(r.Time, r.Level, r.Message, r.PC)
	r.Attrs(func(a slog.Attr) bool {
		out.AddAttrs(h.attr(a))
		return true
	})
	return h.Handler.Handle(ctx, out)
}

func (h *errorHandler) WithAttrs(attrs []slog.Attr) slog.Handler {
	for i, a := range attrs {
		attrs[i] = h.attr(a)
	}
	return &errorHandler{Handler: h.Handler.WithAttrs(attrs), trace: h.trace}
}

func (h *errorHandler) WithGroup(name string) slog.Handler {
	return &errorHandler{Handler: h.Handler.WithGroup(name), trace: h.trace}
}

func (h *errorHandler) attr(a slog.Attr) slog.Attr {
	err, ok := a.Value.Any().(error)
	if !ok {
		return a
	}
	var b strings.Builder
	writeError(&b, err, "", h.trace)
	return slog.String(a.Key, strings.TrimSuffix(b.String(), "\n"))
}

// writeError writes err's message, the errors of a multi-error as a
// numbered list and, with trace, the stack trace of each error.
func writeError(b *strings.Builder, err error, indent string, trace bool) {
	msg, errs := split(err)
	if len(errs) == 0 {
		b.WriteString(msg + "\n")
		if trace {
			for _, f := range frames(err) {
				b.WriteString(indent + "  at " + f.Func + " (" + f.Source + ":" + strconv.Itoa(f.Line) + ")\n")
			}
		}
		return
	}
	b.WriteString(msg + ":\n")
	for i, e := range errs {
		n := strconv.Itoa(i+1) + ". "
		b.WriteString(indent + n)
		writeError(b, e, indent+strings.Repeat(" ", len(n)), trace)
	}
}

// split returns the errors of the first multi-error in err's chain and the
// message that precedes them, or err's message when it has none.
func split(err error) (string, []error) {
	for e := err; e != nil; e = errors.Unwrap(e) {
		multi, ok := e.(interface{ Unwrap() []error })
		if !ok {
			continue
		}
		prefix, found := strings.CutSuffix(err.Error(), e.Error())
		if !found {
			break
		}
		prefix = strings.TrimSuffix(strings.TrimSpace(prefix), ":")
		if prefix == "" {
			prefix = strconv.Itoa(len(multi.Unwrap())) + " errors"
		}
		return prefix, multi.Unwrap()
	}
	return err.Error(), nil
}

type frame struct {
	Func   string `json:"func"`
	Source string `json:"source"`
	Line   int    `json:"line"`
}

// frames returns the stack trace recorded where err was created, limited
// to this module's frames when there are any.
func frames(err error) []frame {
	var all, own []frame
	for _, f := range xerrors.StackTrace(err).Frames() {
		if strings.HasPrefix(f.Function, "runtime.") {
			continue
		}
		fr := frame{
			Func:   f.Function[strings.LastIndex(f.Function, "/")+1:],
			Source: strings.TrimPrefix(f.File, moduleRoot),
			Line:   f.Line,
		}
		all = append(all, fr)
		if strings.HasPrefix(f.Function, modulePath) || strings.HasPrefix(f.Function, "main.") {
			own = append(own, fr)
		}
	}
	if len(own) > 0 {
		return own
	}
	return all
}

type jsonError struct {
	Msg    string      `json:"msg"`
	Trace  []frame     `json:"trace,omitempty"`
	Errors []jsonError `json:"errors,omitempty"`
}

func errorJSON(err error) jsonError {
	msg, errs := split(err)
	if len(errs) == 0 {
		return jsonError{Msg: msg, Trace: frames(err)}
	}
	out := jsonError{Msg: msg, Errors: make([]jsonError, 0, len(errs))}
	for _, e := range errs {
		out.Errors = append(out.Errors, errorJSON(e))
	}
	return out
}
