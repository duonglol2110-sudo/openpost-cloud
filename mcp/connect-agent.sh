#!/usr/bin/env bash
# =============================================================================
# Install official OpenPost CLI + openpost-mcp bridge and sign in to your cloud
# Usage:
#   bash mcp/connect-agent.sh https://your-openpost.onrender.com
# =============================================================================
set -euo pipefail

OPENPOST_URL="${1:-}"
if [ -z "$OPENPOST_URL" ]; then
    echo "Cách dùng: bash mcp/connect-agent.sh https://your-openpost.onrender.com" >&2
    exit 1
fi
OPENPOST_URL="${OPENPOST_URL%/}"

echo "1/3. Đang cài đặt OpenPost CLI + openpost-mcp bridge..."
curl -fsSL https://raw.githubusercontent.com/getopenpost/openpost/main/scripts/install-cli.sh | sh -s -- --with-mcp

echo ""
echo "2/3. Đang đăng nhập profile 'cloud' tới ${OPENPOST_URL}..."
echo "     Trình duyệt sẽ mở trang xác thực của OpenPost — hãy duyệt quyền truy cập."
openpost --profile cloud auth login "${OPENPOST_URL}"

echo ""
echo "3/3. Hoàn tất! Đường dẫn openpost-mcp của bạn là:"
command -v openpost-mcp || true
echo ""
echo "Dán cấu hình trong mcp/antigravity.mcp.json vào MCP Config của Antigravity / Claude / Cursor:"
cat <<'EOF'
{
  "mcpServers": {
    "openpost": {
      "command": "openpost-mcp",
      "args": ["--profile", "cloud"]
    }
  }
}
EOF
