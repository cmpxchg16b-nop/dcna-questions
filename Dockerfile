# Multi-stage build for the exam-server.
#
# Both builder stages run on the build host's native platform ($BUILDPLATFORM).
# The frontend stage produces architecture-independent static assets, while Go's
# built-in cross-compilation — via the TARGETOS/TARGETARCH args that buildx
# injects — emits a static binary for each requested target. Multi-arch builds
# (linux/amd64 + linux/arm64) therefore need no QEMU emulation.
#
# The frontend output is embedded into the binary at compile time via
# //go:embed all:web/exam-lab/out; no pre-built assets are required on the host.
#
# Build a multi-arch image:
#   docker buildx build --platform linux/amd64,linux/arm64 -t exam-server .

# --- Frontend builder ----------------------------------------------------------
FROM --platform=$BUILDPLATFORM node:24-bookworm-slim AS frontend-builder

WORKDIR /src/web/exam-lab

# Install from the lockfile first so dependency layers stay cached across source
# changes, then create the static export used by the Go embed directive.
COPY web/exam-lab/package.json web/exam-lab/package-lock.json ./
RUN npm ci
COPY web/exam-lab/ ./
RUN npm run build

# --- Go builder ----------------------------------------------------------------
FROM --platform=$BUILDPLATFORM golang:1.25 AS builder

WORKDIR /src

# Module files first so go mod download is cached across source changes.
COPY go.mod go.sum ./
RUN go mod download

# Rest of the source and the freshly generated static export for the embed.
COPY . .
COPY --from=frontend-builder /src/web/exam-lab/out ./web/exam-lab/out

# Declared here (after go mod download) so preceding layers stay cached across
# target architectures.
ARG TARGETOS
ARG TARGETARCH
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath -ldflags="-s -w" -o /exam-server ./cmd/server

# --- Runtime -----------------------------------------------------------------
FROM scratch

LABEL org.opencontainers.image.title="exam-server" \
      org.opencontainers.image.source="https://github.com/cmpxchg16b-nop/dcna-questions"

WORKDIR /app

# Run as a non-root user (numeric UID; no /etc/passwd needed with scratch).
USER 65532:65532

COPY --from=builder /exam-server /usr/local/bin/exam-server

# Ship the static assets and exam documents referenced by the default command.
# Runtime configuration, signing keys, and dotenv secrets are mounted or injected
# separately and must not be copied into the image. Paths are relative to /app.
COPY assets/ ./assets/
COPY exams-dn42/ ./exams-dn42/
COPY exams-ncc-arl/ ./exams-ncc-arl/
COPY exams-carc/ ./exams-carc/

EXPOSE 18971
ENTRYPOINT ["/usr/local/bin/exam-server"]
CMD ["--addr=:18971", \
     "--assets-dir=assets", \
     "--load-exam-dir=exams-dn42", \
     "--load-exam-dir=exams-ncc-arl", \
     "--load-exam-dir=exams-carc", \
     "--config-xml=serverConfig.xml", \
     "--sysadmin-email=i@exploro.one"]
