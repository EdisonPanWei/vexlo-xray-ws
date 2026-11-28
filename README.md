# vexlo-xray-ws

Minimal single-process Xray-core (VLESS) node for container PaaS platforms that
terminate TLS at their edge proxy (Vexlo, Dokploy-based hosts, etc.).

Nothing secret lives in this repository. The UUID, the WebSocket / XHTTP path
and the listen port are injected at runtime through the platform's environment
variables.

## Environment variables

| Name | Required | Default | Meaning |
| --- | --- | --- | --- |
| `UUID` | yes | - | VLESS client id (a fresh UUIDv4 per deployment) |
| `WSPATH` | no | `/xws` | HTTP path of the transport (keep it random) |
| `PORT` | no | `8080` | Port the container listens on |
| `TRANSPORT` | no | `ws` | `ws` or `xhttp` |
| `MODE` | no | `packet-up` | XHTTP mode, used when `TRANSPORT=xhttp` |

## Build

Dockerfile build pack, single stage, `alpine:3.20` plus the official Xray
release binary fetched at build time.

## Client

The platform edge serves the app over HTTPS, so the client uses TLS towards the
assigned domain with `alpn=http/1.1` and carries VLESS inside WebSocket (or
XHTTP). No access logs, `loglevel: error`.
