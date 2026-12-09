// Package httpserver is the HTTP edge of the API.
// Routes validate input. This scaffold only exposes the health check.
package httpserver

import (
	"context"
	"encoding/json"
	"log/slog"
	"net/http"
	"time"

	"github.com/go-chi/chi/v5"
	"github.com/go-chi/chi/v5/middleware"
)

// Pinger is the database check used by /healthz.
type Pinger interface {
	Ping(ctx context.Context) error
}

// New returns the public HTTP handler.
func New(log *slog.Logger, db Pinger) http.Handler {
	if log == nil {
		log = slog.Default()
	}
	r := chi.NewRouter()
	r.Use(middleware.RequestID)
	// RealIP is intentionally not used. chi 5.5 deprecates it because it
	// copies X-Forwarded-For, True-Client-IP, or X-Real-IP onto RemoteAddr
	// whether or not the edge proxy set them, so a client can spoof the
	// address. A future rate limiter must use the peer address the edge
	// proxy records, not this middleware.
	r.Use(middleware.Recoverer)
	r.Use(requestLog(log))
	r.Get("/healthz", healthz(db))
	return r
}

type healthResponse struct {
	Status   string `json:"status"`
	Database string `json:"database"`
}

func healthz(db Pinger) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		ctx, cancel := context.WithTimeout(r.Context(), 2*time.Second)
		defer cancel()

		response := healthResponse{Status: "ok", Database: "ok"}
		status := http.StatusOK
		if db == nil {
			response = healthResponse{Status: "unavailable", Database: "error"}
			status = http.StatusServiceUnavailable
		} else if err := db.Ping(ctx); err != nil {
			response = healthResponse{Status: "unavailable", Database: "error"}
			status = http.StatusServiceUnavailable
		}
		writeJSON(w, status, response)
	}
}

func writeJSON(w http.ResponseWriter, status int, body any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(body)
}

func requestLog(log *slog.Logger) func(http.Handler) http.Handler {
	return func(next http.Handler) http.Handler {
		return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
			start := time.Now()
			sw := &statusWriter{ResponseWriter: w, status: http.StatusOK}
			next.ServeHTTP(sw, r)
			log.Info("request",
				"method", r.Method,
				"path", r.URL.Path,
				"status", sw.status,
				"duration_ms", time.Since(start).Milliseconds(),
			)
		})
	}
}

type statusWriter struct {
	http.ResponseWriter
	status int
}

func (w *statusWriter) WriteHeader(status int) {
	w.status = status
	w.ResponseWriter.WriteHeader(status)
}
