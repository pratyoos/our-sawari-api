# Build from the repository root: docker build -f services/identity/Dockerfile .
FROM golang:1.27-alpine AS build
WORKDIR /src
# go.sum appears once the first dependency is added.
COPY go.mod go.sum* ./
RUN go mod download
COPY pkg ./pkg
COPY services/identity ./services/identity
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/app ./services/identity/cmd

FROM alpine:3.23
RUN apk add --no-cache ca-certificates tzdata
COPY --from=build /out/app /app
USER nobody
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --start-period=5s CMD wget -qO /dev/null http://127.0.0.1:8080/healthz || exit 1
ENTRYPOINT ["/app"]
