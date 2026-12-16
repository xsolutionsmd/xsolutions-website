FROM caddy:2-alpine@sha256:5f5c8640aae01df9654968d946d8f1a56c497f1dd5c5cda4cf95ab7c14d58648
ARG REVISION=local
ENV APP_REVISION=${REVISION} \
    XDG_DATA_HOME=/tmp/caddy-data \
    XDG_CONFIG_HOME=/tmp/caddy-config
LABEL org.opencontainers.image.source="https://github.com/xsolutionsmd/xsolutions-website" \
      org.opencontainers.image.revision="${REVISION}"
COPY Caddyfile /etc/caddy/Caddyfile
COPY Caddyfile.local /etc/caddy/Caddyfile.local
COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
COPY xsolutions-site/ /srv/
# Strip upstream CAP_NET_BIND_SERVICE file capability so non-root exec works under no-new-privileges.
RUN cp /usr/bin/caddy /tmp/caddy && mv /tmp/caddy /usr/bin/caddy
USER 10001:10001
EXPOSE 8080
HEALTHCHECK --interval=5s --timeout=3s --start-period=10s --retries=12 \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["caddy", "run", "--config", "/etc/caddy/Caddyfile", "--adapter", "caddyfile"]
