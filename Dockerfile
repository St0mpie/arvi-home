# syntax=docker/dockerfile:1

FROM golang:1.26.12 AS build
WORKDIR /src
COPY api/go.mod api/go.sum ./api/
WORKDIR /src/api
RUN go mod download
COPY api/ ./
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/arvi-home-api ./cmd/api

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/arvi-home-api /arvi-home-api
COPY db/migrations /db/migrations
ENV MIGRATIONS_DIR=/db/migrations
EXPOSE 8080
ENTRYPOINT ["/arvi-home-api"]
CMD ["boot"]
