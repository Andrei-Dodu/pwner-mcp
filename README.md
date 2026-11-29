# hugin-mcp

Container packaging for the [Hugin](https://hugin.nu) MCP server, so an MCP
client can run it without installing the desktop app.

The MCP server is part of the Hugin binary: `hugin mcp` speaks the Model
Context Protocol over stdio. This repo exists because listing directories and
sandboxes want a Dockerfile they can build, and the Hugin hub repo is a release
page rather than a source tree.

## Run it

```sh
docker build -t hugin-mcp .
docker run -i --rm hugin-mcp
```

The transport is stdio, so `-i` matters and there are no ports to publish. Your
MCP client owns the pipes:

```json
{
  "mcpServers": {
    "hugin": {
      "command": "docker",
      "args": ["run", "-i", "--rm", "hugin-mcp"]
    }
  }
}
```

## Licence

The proxy, capture, scanner and CLI work without one. **MCP tools require a
Hugin Pro licence.** Without it the server starts and answers `initialize`
normally, and `tools/list` comes back empty with a note saying so — that is the
documented behaviour, not a broken container.

With a licence, pass it at run time. It is never baked into the image:

```sh
docker run -i --rm -e HUGIN_LICENSE=HGN-XXXXXXXX-XXXXXXXX-XXXXXXXX hugin-mcp
```

See [hugin.nu/pricing](https://hugin.nu/pricing).

## What is inside

The image downloads the signed Linux release of a pinned version, verifies it
against the published SHA256 before unpacking, and runs it as an unprivileged
user. No source is bundled and nothing is rebuilt from source.

Hugin itself is proprietary software, licensed under
[hugin.nu/terms](https://hugin.nu/terms). This repo contains only the packaging;
the Dockerfile here is offered under the same terms as the software it installs.

The binary links against WebKitGTK and GTK3 because it also carries the desktop
UI, so those libraries are installed even though this container only serves
stdio. That is why the image is a few hundred MB.

Override the pinned version at build time:

```sh
docker build --build-arg HUGIN_VERSION=0.6.1 -t hugin-mcp .
```

## Verify

```sh
printf '%s\n' \
  '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2024-11-05","capabilities":{},"clientInfo":{"name":"probe","version":"1"}}}' \
  '{"jsonrpc":"2.0","id":2,"method":"tools/list"}' \
  | docker run -i --rm hugin-mcp
```

Hugin itself: [HuginCyber/Hugin](https://github.com/HuginCyber/Hugin) ·
[docs](https://docs.hugin.nu/docs/)
