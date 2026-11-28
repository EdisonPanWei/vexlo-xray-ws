#!/bin/sh
# Minimal single-process Xray node for PaaS containers (proxy terminates TLS).
# All secrets come from the platform environment; nothing is committed here.
set -eu

PORT="${PORT:-8080}"
UUID="${UUID:-}"
WSPATH="${WSPATH:-/xws}"
TRANSPORT="${TRANSPORT:-ws}"
MODE="${MODE:-packet-up}"

if [ -z "${UUID}" ]; then
  echo "[xray] UUID not set in environment; refusing to start" >&2
  exit 1
fi

case "${WSPATH}" in
  /*) ;;
  *) WSPATH="/${WSPATH}" ;;
esac

mkdir -p /etc/xray

if [ "${TRANSPORT}" = "xhttp" ]; then
  TRANSPORT_SETTINGS="\"xhttpSettings\": { \"path\": \"${WSPATH}\", \"mode\": \"${MODE}\" }"
else
  TRANSPORT_SETTINGS="\"wsSettings\": { \"path\": \"${WSPATH}\", \"maxEarlyData\": 2048, \"earlyDataHeaderName\": \"Sec-WebSocket-Protocol\" }"
fi

cat > /etc/xray/config.json <<EOF
{
  "log": { "loglevel": "error", "access": "none", "dnsLog": false },
  "inbounds": [
    {
      "tag": "in",
      "listen": "0.0.0.0",
      "port": ${PORT},
      "protocol": "vless",
      "settings": {
        "clients": [ { "id": "${UUID}", "email": "vexlo-in" } ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "${TRANSPORT}",
        ${TRANSPORT_SETTINGS}
      },
      "sniffing": { "enabled": true, "destOverride": [ "http", "tls", "quic" ], "routeOnly": false }
    }
  ],
  "outbounds": [
    { "tag": "direct", "protocol": "freedom", "settings": { "domainStrategy": "UseIPv4v6" } },
    { "tag": "blocked", "protocol": "blackhole" }
  ],
  "routing": {
    "domainStrategy": "AsIs",
    "rules": [
      {
        "type": "field",
        "ip": [ "10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "127.0.0.0/8", "169.254.0.0/16", "::1/128", "fc00::/7" ],
        "outboundTag": "blocked"
      }
    ]
  }
}
EOF

echo "[xray] listening on 0.0.0.0:${PORT} transport=${TRANSPORT} path=${WSPATH}"

exec /usr/local/bin/xray -c /etc/xray/config.json
