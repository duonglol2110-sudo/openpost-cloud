# Kết nối AI Agent với OpenPost qua MCP (Model Context Protocol)

OpenPost nguyên bản tích hợp sẵn **Remote HTTP MCP Server** ngay trên URL Cloud của bạn — không cần cài thêm plugin bên thứ ba.

## Các Endpoint MCP sẵn có

Thay `https://YOUR-OPENPOST.onrender.com` bằng URL thực tế trên Render của bạn:

| Endpoint | Mục đích |
| :--- | :--- |
| `https://YOUR-OPENPOST.onrender.com/mcp` | **Khuyên dùng (Mặc định):** Đầy đủ công cụ hằng ngày (workspaces, accounts, posts, media, inbox, open editors) + công cụ tìm/chạy mọi thao tác khác |
| `https://YOUR-OPENPOST.onrender.com/mcp?tools=all` | Liệt kê toàn bộ công cụ trực tiếp (dành cho Agent không giới hạn số tool) |
| `https://YOUR-OPENPOST.onrender.com/mcp?tools=image,video,publishing,inbox` | Chỉ liệt kê các nhóm công cụ bạn cần |
| `https://YOUR-OPENPOST.onrender.com/mcp/code` | Chế độ gọn nhẹ (compact routing) cho client giới hạn context |

---

## Cách 1 — Kết nối trực tiếp qua Remote HTTPS MCP (Nhanh nhất)

1. Mở OpenPost → **Settings → You → Developer access → Create token**.
2. Chọn:
   - **Access level:** `MCP read and change` (`mcp:full`) nếu muốn Agent tạo bản nháp, thiết kế ảnh, lên lịch và trả lời Inbox; hoặc `MCP read-only` (`mcp:read`) nếu chỉ cho xem.
   - **Workspaces:** `All workspaces` (quản lý tất cả các mảng công việc của bạn) hoặc chọn 1 workspace cụ thể.
3. Copy token vừa tạo (chỉ hiển thị 1 lần).

### Claude Code (1 lệnh)
```bash
claude mcp add --transport http openpost "https://YOUR-OPENPOST.onrender.com/mcp" \
  --header "Authorization: Bearer YOUR_OPENPOST_MCP_TOKEN"
```

### Cursor / Claude Desktop / Codex / VS Code
Dán file [`cursor-claude-desktop.json`](./cursor-claude-desktop.json) vào file cấu hình MCP của client và thay URL + Token.

### ChatGPT / Claude Web / Grok / Perplexity
Thêm **Custom MCP Connector** với URL `https://YOUR-OPENPOST.onrender.com/mcp` (OpenPost hỗ trợ sẵn OAuth consent trực tiếp trên trình duyệt).

---

## Cách 2 — Kết nối Antigravity qua `openpost-mcp` Bridge (Khuyên dùng cho Antigravity)

OpenPost khuyến nghị dùng bridge chính chủ `openpost-mcp` cho Antigravity để đồng bộ đăng nhập ổn định nhất:

1. Chạy 1 lệnh trên máy của bạn:
   ```bash
   bash mcp/connect-agent.sh https://YOUR-OPENPOST.onrender.com
   ```
2. Trong Antigravity, mở **Settings → Customizations → Open MCP Config** (hoặc **MCP Servers → Manage → View raw config**).
3. Dán nội dung từ [`antigravity.mcp.json`](./antigravity.mcp.json) rồi lưu & làm mới MCP servers.

---

## Prompt mẫu để AI Agent làm việc ngay với nhiều công việc & Design

### 1. Kiểm tra kết nối & danh sách Workspace
> *"Liệt kê tất cả workspace và các tài khoản mạng xã hội đang kết nối trong OpenPost của tôi, cùng lịch đăng tuần này (chưa thay đổi gì)."*

### 2. Soạn bài đa nền tảng cho một dự án bất kỳ (chỉ lưu nháp để duyệt)
> *"Trong workspace [Tên Workspace], hãy tạo bản nháp bài đăng cho Facebook Page, LinkedIn và Threads về chủ đề [Chủ đề]. Viết riêng giọng văn phù hợp cho từng nền tảng. Chỉ lưu Draft, không tự đăng."*

### 3. Điều khiển Image Editor thiết kế hàng loạt Carousel / Poster (tính năng cực mạnh có sẵn trong OpenPost!)
> *(Mở sẵn 1 tab **Studio → Image Editor** trên trình duyệt đã đăng nhập)*  
> *"Hãy tạo một bộ carousel Instagram 5 trang từ ghi chú sau bằng `design.compose`, tự căn chỉnh cỡ chữ và độ tương phản theo Brand Kit của workspace, kiểm tra lỗi hiển thị bằng `design.check`, xuất ảnh bằng `export_start` vào thư viện Media rồi đính kèm vào 1 bản nháp mới."*

### 4. Quét & gợi ý trả lời Inbox (Comment + DM)
> *"Kiểm tra tất cả comment và tin nhắn chưa trả lời trong Inbox của workspace [Tên Workspace], phân loại theo mức độ ưu tiên và đề xuất câu trả lời để tôi duyệt trước khi gửi."*
