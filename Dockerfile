# Builder: static Go binary
FROM golang:1.27.5-alpine@sha256:8a75a689dd0c842764e6df05ff6d8a06fd2c2824f3668352f747bef28e6b39fa AS service
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY *.go ./
COPY internal ./internal
ARG GIT_SHA=dev
ARG BUILD_DATE=unknown
RUN CGO_ENABLED=0 go build -trimpath \
    -ldflags="-s -w -X github.com/ilodezis/aptekamos-mcp/internal/mcp.gitCommit=${GIT_SHA} -X github.com/ilodezis/aptekamos-mcp/internal/mcp.buildDate=${BUILD_DATE}" \
    -o /out/aptekamos-mcp .

# Runtime: CA certificates and static binary
FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5
WORKDIR /app
COPY --from=service /out/aptekamos-mcp /app/aptekamos-mcp
ENV ADDR=:8130
USER 1000:1000
EXPOSE 8130
ENTRYPOINT ["/app/aptekamos-mcp"]
