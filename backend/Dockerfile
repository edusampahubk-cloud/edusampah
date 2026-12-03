# Cross-compiles on the build machine (no QEMU for Go); the Pi only runs the result.
FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS build
ARG TARGETOS TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags="-s -w" -o /out/edusampah .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/edusampah /edusampah
USER 65532:65532
ENTRYPOINT ["/edusampah"]
CMD ["serve", "--http=0.0.0.0:8090", "--dir=/pb_data"]
