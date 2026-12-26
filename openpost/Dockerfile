# =============================================================================
# OpenPost 100% Original (v9.36.0) — Thin Render Free Wrapper
# Zero changes to OpenPost source, UI, Image/Video Editor, or MCP server.
# =============================================================================
FROM ghcr.io/getopenpost/openpost:v9.36.0

USER root
COPY --chmod=0755 entrypoint-render.sh /usr/local/bin/openpost-render-entrypoint

# Writable fallback media directory when S3 is not configured yet
RUN mkdir -p /tmp/openpost-media && chown -R openpost:openpost /tmp/openpost-media

# Keep Go RSS well below Render Free's 512 MiB container memory cap
ENV GOMEMLIMIT=360MiB
ENV GOGC=50
ENV OPENPOST_EDITION=selfhost
ENV OPENPOST_IMAGE_EDITOR_ENABLED=true
ENV OPENPOST_MEME_GENERATOR_ENABLED=true
ENV OPENPOST_PUBLIC_PROFILES_ENABLED=true
ENV OPENPOST_MCP_MODE=direct
ENV TZ=UTC

ENTRYPOINT ["/usr/local/bin/openpost-render-entrypoint"]
CMD ["./openpost", "all"]
