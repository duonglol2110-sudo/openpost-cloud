# =============================================================================
# OpenDesign 100% Original — Thin Render Free Wrapper
# Collaborative AI Design Workspace paired with OpenPost
# =============================================================================
FROM ghcr.io/nexu-io/od:latest

USER root
COPY --chmod=0755 entrypoint-render.sh /usr/local/bin/opendesign-render-entrypoint

RUN mkdir -p /tmp/opendesign-data && chown -R open-design:open-design /tmp/opendesign-data

USER open-design
ENV NODE_ENV=production
ENV NODE_OPTIONS=--max-old-space-size=192
ENV OD_BIND_HOST=0.0.0.0

ENTRYPOINT ["/sbin/tini", "--", "/usr/local/bin/opendesign-render-entrypoint"]
CMD ["node", "apps/daemon/dist/cli.js", "--no-open"]
