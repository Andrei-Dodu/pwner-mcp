# syntax=docker/dockerfile:1

# Hugin MCP server, packaged as a container.
#
# The MCP server ships inside the Hugin binary: `hugin mcp` speaks MCP over
# stdio. This image downloads the signed Linux release, verifies its SHA256,
# and runs the server. It is the image the Glama listing builds.
#
# MCP tools require a Pro licence. Without one the server still starts and
# answers `initialize`, but `tools/list` is empty by design. Pass a licence ID
# to populate it:
#
#   docker run -i -e HUGIN_LICENSE=HGN-XXXXXXXX-XXXXXXXX-XXXXXXXX hugin-mcp
#
# The Linux binary links against WebKitGTK and GTK3 because the same binary
# also carries the desktop UI. Those libraries are installed here even though
# this container only serves stdio, or the process will not start.

FROM ubuntu:24.04

ARG HUGIN_VERSION=0.6.1

ENV DEBIAN_FRONTEND=noninteractive \
    HUGIN_HOME=/home/hugin/.hugin

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      liblzma5 \
      libxdo3 \
      libstdc++6 \
      libdbus-1-3 \
      libwebkit2gtk-4.1-0 \
      libgtk-3-0 \
      libsoup-3.0-0 \
      libjavascriptcoregtk-4.1-0 \
      libgdk-pixbuf-2.0-0 \
      libxkbcommon0 \
 && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    base="https://github.com/HuginCyber/Hugin/releases/download/v${HUGIN_VERSION}"; \
    curl -fsSL -o /tmp/hugin.tar.gz "${base}/hugin-cli-linux-x86_64.tar.gz"; \
    curl -fsSL -o /tmp/hugin.tar.gz.sha256 "${base}/hugin-cli-linux-x86_64.tar.gz.sha256"; \
    expected="$(awk '{print $1}' /tmp/hugin.tar.gz.sha256)"; \
    actual="$(sha256sum /tmp/hugin.tar.gz | awk '{print $1}')"; \
    [ "$expected" = "$actual" ] || { echo "sha256 mismatch: $expected != $actual" >&2; exit 1; }; \
    tar xzf /tmp/hugin.tar.gz -C /usr/local/bin; \
    rm -f /tmp/hugin.tar.gz /tmp/hugin.tar.gz.sha256; \
    chmod +x /usr/local/bin/hugin /usr/local/bin/hugin-tls-relay; \
    hugin --version

RUN useradd --create-home --uid 10001 --shell /usr/sbin/nologin hugin \
 && install -d -o hugin -g hugin /home/hugin/.hugin

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh

USER hugin
WORKDIR /home/hugin

# stdio transport: no ports are published, the MCP client owns the pipes.
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["mcp"]
