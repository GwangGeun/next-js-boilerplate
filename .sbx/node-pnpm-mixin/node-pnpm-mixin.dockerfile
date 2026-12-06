FROM debian:trixie-slim AS build
ARG NODE_VERSION
ARG PNPM_VERSION
ARG TARGETARCH
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates xz-utils
RUN case "$TARGETARCH" in \
      amd64) arch=x64 ;; \
      arm64) arch=arm64 ;; \
      *) echo "unsupported TARGETARCH: $TARGETARCH" >&2; exit 1 ;; \
    esac \
    && mkdir -p /out/usr/local \
    && curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${arch}.tar.xz" \
       | tar -xJ -C /out/usr/local --strip-components=1 \
    && PATH="/out/usr/local/bin:$PATH" npm install -g --prefix /out/usr/local "pnpm@${PNPM_VERSION}"

FROM scratch
COPY --from=build /out/ /
