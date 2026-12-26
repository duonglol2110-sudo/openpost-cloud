#!/bin/sh
# Render Free Tier runtime wrapper for official OpenDesign container image.
set -eu

export OD_BIND_HOST="0.0.0.0"
export OD_PORT="${PORT:-${OD_PORT:-7456}}"
export OD_WEB_PORT="${OD_PORT}"

# Allow Render's public HTTPS origin automatically so browser /api calls pass CORS
if [ -z "${OD_ALLOWED_ORIGINS:-}" ] && [ -n "${RENDER_EXTERNAL_URL:-}" ]; then
    export OD_ALLOWED_ORIGINS="${RENDER_EXTERNAL_URL%/}"
    echo "[opendesign-render] Auto-set OD_ALLOWED_ORIGINS=${OD_ALLOWED_ORIGINS}" >&2
fi

exec "$@"
