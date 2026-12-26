#!/bin/sh
# Render Free Tier runtime wrapper for official OpenPost container image.
# Pure POSIX sh (compatible with Alpine's oils-for-unix /bin/sh).
set -eu

# 1. Bind Render's injected $PORT (defaults to 8080 locally)
export OPENPOST_PORT="${PORT:-${OPENPOST_PORT:-8080}}"

# 2. Auto-derive OPENPOST_APP_URL from Render's public HTTPS URL if unset
if [ -z "${OPENPOST_APP_URL:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
    export OPENPOST_APP_URL="${RENDER_EXTERNAL_URL%/}"
    echo "[openpost-render] Auto-set OPENPOST_APP_URL=${OPENPOST_APP_URL}" >&2
elif [ -n "${OPENPOST_APP_URL:-}" ]; then
    export OPENPOST_APP_URL="${OPENPOST_APP_URL%/}"
fi

# 3. Trust Render's internal reverse proxy CIDRs so HTTPS X-Forwarded-Proto works
if [ -z "${OPENPOST_TRUSTED_PROXY_CIDRS:-}" ]; then
    export OPENPOST_TRUSTED_PROXY_CIDRS="10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,100.64.0.0/10,127.0.0.1/32,::1/128"
fi

# 4. Validate PostgreSQL 17 connection URL (required on stateless Render containers)
if [ -n "${OPENPOST_DATABASE_URL:-}" ]; then
    # Trim accidental surrounding whitespace or quotes from copy-paste
    cleaned_db="$(printf '%s' "$OPENPOST_DATABASE_URL" | sed -e 's/^[[:space:]"'\'']*//' -e 's/[[:space:]"'\'']*$//')"
    export OPENPOST_DATABASE_URL="$cleaned_db"
    case "$OPENPOST_DATABASE_URL" in
        *:6543/*|*:6543\?*)
            echo "[openpost-render] WARNING: Detected port 6543 (Supabase Transaction Pooler). OpenPost requires Session Pooler on port 5432 for migrations and LISTEN/NOTIFY!" >&2
            ;;
    esac
else
    echo "[openpost-render] WARNING: OPENPOST_DATABASE_URL is empty. Falling back to ephemeral bundled Postgres (DATA WILL BE LOST ON RESTART). Set OPENPOST_DATABASE_URL to your Supabase PostgreSQL 17 Session Pooler URI!" >&2
fi

# 5. Auto-configure S3-compatible media storage (Supabase Storage / R2 / S3)
if [ -n "${OPENPOST_S3_ENDPOINT:-}" ] && [ -n "${OPENPOST_S3_BUCKET:-}" ] && [ -n "${OPENPOST_S3_ACCESS_KEY_ID:-}" ] && [ -n "${OPENPOST_S3_SECRET_ACCESS_KEY:-}" ]; then
    export OPENPOST_STORAGE_DRIVER="s3"
    export OPENPOST_S3_FORCE_PATH_STYLE="${OPENPOST_S3_FORCE_PATH_STYLE:-true}"
    export OPENPOST_S3_REGION="${OPENPOST_S3_REGION:-ap-southeast-1}"

    # Auto-derive Supabase public bucket URL when OPENPOST_S3_PUBLIC_BASE_URL is omitted
    if [ -z "${OPENPOST_S3_PUBLIC_BASE_URL:-}" ]; then
        case "$OPENPOST_S3_ENDPOINT" in
            https://*.storage.supabase.co/storage/v1/s3|https://*.storage.supabase.co/storage/v1/s3/)
                project_ref="$(printf '%s' "$OPENPOST_S3_ENDPOINT" | sed -n 's|^https://\([^.]*\)\.storage\.supabase\.co/.*$|\1|p')"
                if [ -n "$project_ref" ]; then
                    export OPENPOST_S3_PUBLIC_BASE_URL="https://${project_ref}.supabase.co/storage/v1/object/public/${OPENPOST_S3_BUCKET}"
                    echo "[openpost-render] Auto-derived Supabase public media URL: ${OPENPOST_S3_PUBLIC_BASE_URL}" >&2
                fi
                ;;
        esac
    fi
    echo "[openpost-render] Media storage driver: s3 (bucket=${OPENPOST_S3_BUCKET})" >&2
else
    export OPENPOST_STORAGE_DRIVER="local"
    export OPENPOST_MEDIA_PATH="/tmp/openpost-media"
    mkdir -p "$OPENPOST_MEDIA_PATH"
    if [ "$(id -u)" = "0" ]; then
        chown -R openpost:openpost "$OPENPOST_MEDIA_PATH"
    fi
    echo "[openpost-render] Media storage driver: local (/tmp/openpost-media — temporary). Add OPENPOST_S3_* vars for persistent Supabase Storage." >&2
fi

# 6. Hand off to official OpenPost entrypoint (handles non-root drop & execution)
exec /usr/local/bin/openpost-entrypoint "$@"
