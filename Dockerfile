# SillyTavern's own image, pinned, with a patched Node. The stock 1.20.2 image went back to
# Alpine 3.23 (3.24 can't save files on kernels older than 6.9), and that base still carries
# Node 26.14.0. CVE-2026-143945 lets anyone who can send JSON corrupt the memory of a Node 26
# server older than 26.15.1, and SillyTavern parses JSON bodies before it checks the password.
# The Alpine builds of Node are the same nodejs.org musl binary on every Alpine version, so
# only the binary is replaced. Drop this wrapper once the stock image has Node 26.15.1 or newer.

FROM node:26.15.1-alpine3.24 AS node

FROM ghcr.io/sillytavern/sillytavern:1.20.2
COPY --from=node /usr/local/bin/node /usr/local/bin/node
ENV NODE_VERSION=26.15.1
RUN test "$(node --version)" = "v$NODE_VERSION"

# Since 1.20.0 the visitor's address is only read from trusted proxies, and Railway's edge
# connects from 100.64.0.0/10. Without this a stranger's wrong passwords can lock everyone out.
ENV SILLYTAVERN_FORWARDEDHEADERS_TRUSTEDPROXIES='["127.0.0.1","::1","100.64.0.0/10"]'
