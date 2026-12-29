# pwner-mcp

Container packaging for the [PWNER](https://pwner.io) MCP server, so an MCP
client can run it without installing the desktop app.

The MCP server is part of the PWNER binary: `pwner mcp` speaks the Model
Context Protocol over stdio. This repo exists because listing directories and
sandboxes want a Dockerfile they can build, and the PWNER hub repo is a release
page rather than a source tree.

## Run it

```sh
docker build -t pwner-mcp .
docker run -i --rm pwner-mcp
```

The transport is stdio, so `-i` matters and there are no ports to publish. Your
MCP client owns the pipes:

```json
{
  "mcpServers": {
    "pwner": {
      "command": "docker",
      "args": ["run", "-i", "--rm", "pwner-mcp"]
    }
  }
}
```

## Licence

The proxy, capture, scanner and CLI work without one. **MCP tools require a
PWNER Pro licence.** Without it the server starts and answers `initialize`
normally, and `tools/list` comes back empty with a note saying so — that is the
documented behaviour, not a broken container.

With a licence, pass it at run time. It is never baked into the image:

```sh
docker run -i --rm -e PWNER_LICENSE=HGN-XXXXXXXX-XXXXXXXX-XXXXXXXX pwner-mcp
```

See [pwner.io/pricing](https://pwner.io/pricing).

## What is inside

The image downloads the signed Linux release of a pinned version, verifies it
against the published SHA256 before unpacking, and runs it as an unprivileged
user. No source is bundled and nothing is rebuilt from source.

PWNER itself is proprietary software, licensed under
[pwner.io/terms](https://pwner.io/terms). This repo contains only the packaging;
the Dockerfile here is offered under the same terms as the software it installs.

The binary links against WebKitGTK and GTK3 because it also carries the desktop
UI, so those libraries are installed even though this container only serves
stdio. That is why the image is a few hundred MB.

Override the pinned version at build time:

```sh
docker build --build-arg PWNER_VERSION=0.1.0 -t pwner-mcp .
```

## Verify

```sh
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"probe","version":"1"}}}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
  | docker run -i --rm pwner-mcp
```

PWNER itself: [pwnerio/PWNER](https://github.com/pwnerio/PWNER) ·
[docs](https://docs.pwner.io/)
