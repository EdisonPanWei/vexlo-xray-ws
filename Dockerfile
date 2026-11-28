FROM alpine:3.20

ARG TARGETARCH

RUN apk add --no-cache ca-certificates curl unzip \
 && case "${TARGETARCH}" in \
      arm64) A=arm64-v8a ;; \
      arm) A=arm32-v7a ;; \
      *) A=64 ;; \
    esac \
 && curl -fsSL -o /tmp/x.zip "https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-${A}.zip" \
 && unzip -q /tmp/x.zip -d /usr/local/bin xray \
 && chmod +x /usr/local/bin/xray \
 && rm -f /tmp/x.zip \
 && /usr/local/bin/xray version

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
ENV TRANSPORT=ws
EXPOSE 8080

CMD ["/entrypoint.sh"]
