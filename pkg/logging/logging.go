// Package logging sets up structured logging.
package logging

import (
	"log/slog"
	"os"
)

// New returns a JSON logger that tags every line with the service name.
func New(service string) *slog.Logger {
	return slog.New(slog.NewJSONHandler(os.Stdout, nil)).With("service", service)
}
