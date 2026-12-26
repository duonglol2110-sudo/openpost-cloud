# OpenPost Cloud — 1-Click Deploy 24/7 Miễn Phí (Không Cần Thẻ)

Triển khai **100% nguyên bản [`getopenpost/openpost`](https://github.com/getopenpost/openpost) (`v9.36.0`)** kèm tùy chọn **[`nexu-io/open-design`](https://github.com/nexu-io/open-design)** và **MCP Server cho AI Agent** lên hạ tầng Cloud miễn phí **Render Free + Supabase Free** (Singapore — độ trễ thấp tại Việt Nam, **0đ, không cần thẻ tín dụng**).

- **100% giao diện & tính năng gốc OpenPost:** Đa Workspace (tách riêng nhiều công việc/dự án), Social Sets, 16 nền tảng mạng xã hội (Facebook, Instagram, Threads, LinkedIn, TikTok, YouTube, X, Bluesky, Mastodon, Pinterest, Discord, Telegram… + Zernio), Unified Inbox (Comment + DM), Automations & Auto-Reposts.
- **Tích hợp sẵn bộ Design trong tab `Studio`:** Image Editor đa trang/carousel (tối đa 35 trang), xóa nền miễn phí chạy trên trình duyệt, Brand Kit & Templates, AI Image & AI Assistant, Video Editor và Meme Maker — cộng thêm tùy chọn deploy **OpenDesign** riêng.
- **Tích hợp sẵn MCP Server (`/mcp`, `/mcp/code`, `openpost-mcp`):** AI Agent (Antigravity, Claude Code, Cursor, ChatGPT, Codex…) có thể quản lý nhiều workspace, soạn/lên lịch bài, đọc/trả lời Inbox và **điều khiển trực tiếp Image Editor để thiết kế ảnh**.

---

## Triển khai trong 5 phút (0đ — Không cần thẻ)

### Bước 1 — Tạo Database PostgreSQL 17 & Kho ảnh S3 miễn phí trên Supabase (2 phút)

1. Đăng ký / đăng nhập **[Supabase](https://supabase.com)** (dùng GitHub hoặc Google, **không cần thẻ**).
2. Bấm **New project** → Chọn Region **Southeast Asia (Singapore)** → đặt mật khẩu Database (lưu lại mật khẩu này, nên dùng chỉ chữ & số để tránh lỗi ký tự đặc biệt trong URL).
3. Chờ ~1 phút cho project khởi tạo xong, làm nhanh 2 việc sau:
   - **Lấy chuỗi kết nối Session Pooler (bắt buộc cổng `5432`):**
     - Bấm nút **Connect** ở thanh trên cùng → tab **Connection String** → chọn mục **Session pooler** (có dạng `postgresql://postgres.<PROJECT_REF>:<PASSWORD>@aws-0-ap-southeast-1.pooler.supabase.com:5432/postgres`).
     - *(Quan trọng: Chọn **Session pooler cổng `5432`**, không dùng Direct Connection IPv6 và không dùng Transaction pooler cổng `6543`.)*
   - **Tăng Pool Size lên 25 (khuyên dùng để tránh quá tải kết nối):**
     - Vào **Project Settings → Database → Connection pooling** → đổi **Pool Size** từ `15` lên `25` → bấm **Save**.
4. *(Khuyên dùng để ảnh/video không bị mất khi Render khởi động lại)* **Tạo kho lưu Media S3 miễn phí (1 GB) ngay trong Supabase:**
   - Vào **Storage → New bucket** → đặt tên `openpost-media` → bật **Public bucket = ON** → để trống mục *Allowed MIME types* → bấm **Save**.
   - Vào **Project Settings → Storage → S3 Access Keys → New access key** → lưu lại `Access Key ID`, `Secret Access Key`, và `S3 Endpoint` (`https://<PROJECT_REF>.storage.supabase.co/storage/v1/s3`).

---

### Bước 2 — Bấm nút Deploy 1 chạm OpenPost lên Render (1 phút)

[![Deploy OpenPost to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/duonglol2110-sudo/openpost-cloud)

1. Đăng nhập **[Render](https://render.com)** bằng GitHub (**không cần thẻ**).
2. Render sẽ tự đọc file [`render.yaml`](./render.yaml) (Region **Singapore**, gói **Free**, tự sinh sẵn `OPENPOST_JWT_SECRET` và `OPENPOST_ENCRYPTION_KEY`).
3. Dán chuỗi **Session Pooler URI (`:5432`)** từ Bước 1 vào ô **`OPENPOST_DATABASE_URL`**, thêm `?sslmode=require` ở cuối nếu chưa có → bấm **Deploy Blueprint**.
4. Chờ ~2–3 phút build container và chạy migration lần đầu → bấm vào URL `https://openpost-xxxx.onrender.com` để đăng ký tài khoản Admin đầu tiên!
5. *(Gắn kho ảnh Supabase S3)* Sau khi deploy xong, vào Render Service → **Environment** → điền 3 biến sau (giữ nguyên `OPENPOST_S3_BUCKET=openpost-media` và `OPENPOST_S3_REGION=ap-southeast-1`):
   - `OPENPOST_S3_ENDPOINT` = `https://<PROJECT_REF>.storage.supabase.co/storage/v1/s3`
   - `OPENPOST_S3_ACCESS_KEY_ID` = Access Key ID vừa tạo
   - `OPENPOST_S3_SECRET_ACCESS_KEY` = Secret Access Key vừa tạo
   - *(Script khởi động sẽ tự động bật `OPENPOST_STORAGE_DRIVER=s3` và tự ghép luôn link public `https://<PROJECT_REF>.supabase.co/storage/v1/object/public/openpost-media` cho bạn!)*

> **Quan trọng — Sao lưu 2 khóa bảo mật:** Vào **Render → Environment** và sao lưu giá trị `OPENPOST_JWT_SECRET` và `OPENPOST_ENCRYPTION_KEY` vào trình quản lý mật khẩu của bạn. Nếu mất `OPENPOST_ENCRYPTION_KEY`, bạn sẽ cần kết nối lại các tài khoản mạng xã hội.

---

### Bước 3 — Bật Keep-Alive chạy 24/7 không bị ngủ (1 phút)

Render Free có **750 giờ miễn phí/tháng** (đủ chạy 1 dịch vụ liên tục 24/7 = 744 giờ/tháng) nhưng sẽ tự ngủ sau 15 phút không có truy cập; Supabase Free cũng tạm dừng nếu 7 ngày không có truy vấn. Chọn **1 trong 2 cách (hoặc bật cả hai)** để giữ OpenPost thức 24/7 cho bộ lịch đăng bài & Inbox hoạt động liên tục:

- **Cách A — `cron-job.org` (Khuyên dùng — chính xác từng phút, 0đ):**
  1. Tạo tài khoản miễn phí tại **[cron-job.org](https://cron-job.org)** → **Create Cronjob**.
  2. URL: `https://YOUR-OPENPOST.onrender.com/api/v1/ready`
  3. Lịch chạy: **Every 10 minutes** → Lưu.
- **Cách B — GitHub Actions có sẵn ngay trong repo này:**
  1. Vào tab **Settings → Secrets and variables → Actions → Variables** trên repo GitHub này.
  2. Bấm **New repository variable** → Name: `OPENPOST_URL`, Value: `https://YOUR-OPENPOST.onrender.com`.
  3. Vào tab **Actions → Keep OpenPost Awake (24/7 Free)** → bấm **Enable workflow**.

---

### Bước 4 (Tuỳ chọn) — Deploy thêm OpenDesign Studio

[![Deploy OpenDesign to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/duonglol2110-sudo/openpost-cloud&branch=opendesign)

- Khi mở URL OpenDesign trên Render, trình duyệt sẽ hiện hộp thoại đăng nhập bảo mật:
  - **Username:** `open-design`
  - **Password:** copy giá trị **`OD_API_TOKEN`** (do Render tự tạo) trong tab **Render → Environment**.

> **Lưu ý hạn mức 750 giờ/tháng của Render Free:** Mỗi Workspace miễn phí trên Render dùng chung **750 giờ/tháng** cho tất cả các service. Vì OpenPost chạy 24/7 đã dùng ~720–744 giờ/tháng, bạn nên:
> - **Không** đặt cron ping cho OpenDesign (để OpenDesign ngủ khi không dùng), **HOẶC**
> - Deploy OpenDesign vào một **tài khoản/workspace Render miễn phí thứ 2** để có riêng 750 giờ/tháng.
> - OpenPost nguyên bản cũng đã tích hợp sẵn **Image Editor + Video Editor + Meme Maker** tại `/image-editor` và `/video-editor`, đủ dùng cho hầu hết thiết kế mạng xã hội hằng ngày.

---

### Bước 5 — Kết nối AI Agent (MCP) & Đa nền tảng

- **Kết nối MCP cho Antigravity / Claude / Cursor / ChatGPT / Codex:** Xem hướng dẫn chi tiết & prompt mẫu trong [`mcp/README.md`](./mcp/README.md).
- **Kết nối nhiều tài khoản & nhiều công việc:**
  - Tạo mỗi công việc/thương hiệu một **Workspace** riêng trên góc trái OpenPost.
  - Vào **Settings → Instance → Configuration** để gắn ứng dụng OAuth (Facebook, Instagram, Threads, LinkedIn, TikTok, YouTube, X…) hoặc gắn 1 API key **Zernio** (`OPENPOST_ZERNIO_INSTANCE_API_KEY`) để kết nối nhanh hàng loạt tài khoản.
  - Muốn dùng **AI viết bài & AI Design Assistant** trong Image Editor, điền `OPENPOST_AI_API_KEY` (OpenRouter hoặc gateway OpenAI-compatible) và `FAL_KEY` (tạo/sửa ảnh AI) trong tab **Render → Environment**.

---

## Nâng cấp phiên bản OpenPost mới nhất về sau

Vì repo giữ **100% image gốc chính chủ**, khi `getopenpost/openpost` ra bản mới, bạn chỉ cần sửa duy nhất số phiên bản trong [`openpost/Dockerfile`](./openpost/Dockerfile) (ví dụ `v9.36.0` → phiên bản mới) rồi commit — Render sẽ tự động cập nhật mà **không mất dữ liệu** (toàn bộ dữ liệu nằm an toàn trên Supabase).

## Chạy tự host trên VPS / PC (Dự phòng)

Nếu sau này bạn chuyển sang VPS 24/7 (Oracle Cloud Always Free / Google Cloud `e2-micro` / Mini-PC), chỉ cần copy `.env.example` thành `.env` rồi chạy:

```bash
cp .env.example .env
docker compose up -d
```
