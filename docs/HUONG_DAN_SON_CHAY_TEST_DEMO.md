# HƯỚNG DẪN SƠN TỰ RUN SERVER & TEST DEMO TRÊN ĐIỆN THOẠI ANDROID

Tài liệu này hướng dẫn **Nguyễn Thái Sơn** chạy trọn bộ hệ thống **AquaTrade AI** ngay trên laptop Windows + điện thoại Android thật (y hệt môi trường Cảm đã test live thành công 8/8 Màn).

---

## 1. Phần mềm cần có trên Laptop Windows của Sơn
1. **Git** (`git --version`)
2. **PostgreSQL 17** (hoặc 15/16) — mật khẩu user `postgres` là **`root`**, cổng `5432`
3. **Redis for Windows** (`redis-server`, cổng `6379` — có sẵn trong Laragon hoặc tải Redis x64)
4. **Java 17 & Maven** (`java -version`, `mvn -version`)
5. **Node.js 20+** (`node -v`, `npm -v`)
6. **Python 3.10+** (`python --version`)
7. **Android Platform Tools (`adb`)** — để kết nối điện thoại Android qua cáp USB (`adb reverse`)

---

## 2. Bước 1 — Clone Code Mới Nhất & Khôi Phục Database Demo (Chỉ làm 1 lần)

```powershell
git clone https://github.com/CamLeVan/AquaTrade.git
cd AquaTrade
```

> **Lưu ý:** Trong repo đã kèm sẵn:
> - Model AI: `ai-service/models/best.pt` (`6.47 MB`)
> - 6 ảnh sản phẩm thật: `core-backend/uploads/listing_1..6.jpg`
> - File dữ liệu mẫu PostgreSQL: `scripts/aquatrade_db_demo_seed.sql`
> - Video test AI + Video mẫu 4p11s: thư mục `demo-videos/`

### Khôi phục Database `aquatrade_db` (1 lệnh duy nhất):
Mở PowerShell (thay đường dẫn `psql.exe` đúng bản Postgres trên máy Sơn nếu cần):
```powershell
$env:PGPASSWORD = "root"
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -c "DROP DATABASE IF EXISTS aquatrade_db;"
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -c "CREATE DATABASE aquatrade_db;"
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -U postgres -d aquatrade_db -f .\scripts\aquatrade_db_demo_seed.sql
```

### Cài thư viện Python cho AI Service & Node cho Web Admin (Chỉ làm 1 lần):
```powershell
# AI Service
cd ai-service
python -m venv .venv
.\.venv\Scripts\pip install -r requirements.txt
cd ..

# Web Admin (React)
cd AquaFront
npm install
cd ..
```

---

## 3. Bước 2 — Cài App & Chép Video Vào Điện Thoại Android Của Sơn

1. Tải file **`aquatrade-v1.0.0-release.apk`** (`60.11 MB`, từ thư mục Drive/Zalo Cảm gửi) cài trực tiếp lên điện thoại Android của Sơn.
2. Trên điện thoại Android: bật **Tùy chọn nhà phát triển (Developer Options)** → bật **Gỡ lỗi USB (USB Debugging)** → cắm cáp USB vào laptop Sơn → bấm **Cho phép (Allow)** trên điện thoại.
3. Mở PowerShell kiểm tra thiết bị, mở cổng `adb reverse` và đẩy thẳng các video test vào điện thoại:
```powershell
adb devices
adb reverse tcp:8080 tcp:8080
adb reverse tcp:8090 tcp:8090

# Đẩy video mẫu vào điện thoại (chọn đúng 2 file chính khi demo)
adb push .\demo-videos\1.mp4 /sdcard/Download/1.mp4
adb push .\demo-videos\fisshAiForLife2.mp4 /sdcard/Movies/fisshAiForLife2.mp4
adb push .\demo-videos\fisshAiForLife4.mp4 /sdcard/Movies/fisshAiForLife4.mp4
```
*(Nếu dùng gói file gửi qua Drive/Zalo có thêm `fisshAiForLife1.mp4`, Sơn chép thêm bằng `adb push` hoặc copy trực tiếp qua File Explorer vào thư mục `Download` / `Movies` trên máy).*

---

## 4. Bước 3 — Khởi Động 5 Dịch Vụ Nền (Mở 5 tab PowerShell)

Tại thư mục gốc `AquaTrade`, mở **5 tab PowerShell riêng biệt**:

- **Tab 1 — Redis (`6379`):**
  ```powershell
  redis-server
  ```
- **Tab 2 — Core Backend (`8080`):**
  ```powershell
  .\scripts\start-local.ps1 core
  ```
- **Tab 3 — Realtime STOMP (`8090`):**
  ```powershell
  .\scripts\start-local.ps1 realtime
  ```
- **Tab 4 — AI YOLOv8n-seg (`8000`):**
  ```powershell
  .\scripts\start-local.ps1 ai
  ```
- **Tab 5 — Web Admin (`3000`):**
  ```powershell
  .\scripts\start-local.ps1 web
  ```

Chờ đủ 5 cổng (`6379`, `8080`, `8090`, `8000`, `3000`) lên xong → mở trình duyệt vào **`http://localhost:3000/admin`** (đăng nhập `admin@gmail.com / admin@123`).

---

## 5. Bước 4 — Tập Demo 8 Màn Đúng Kịch Bản 40 Con (2 Mẻ AI)

**Tài khoản mẫu có sẵn trong DB:**
- **Seller:** `seller@gmail.com` / `seller@123`
- **Buyer:** `buyer@gmail.com` / `buyer@123` *(Ví có sẵn ~50.000.000đ)*
- **Admin:** `admin@gmail.com` / `admin@123`

**Trình tự test đúng như video mẫu `AquaTrade_AI_Master_Demo_40Fish_2Batch.mp4` (`4p11s`):**
1. **Màn 1 (Seller đăng bài → Admin duyệt):**
   - Android (`seller@gmail.com`): Chợ → Gian hàng của tôi → `+ ĐĂNG BÁN THỦY SẢN` → nhập `Ca Tra Giong VKU`, `1000 con`, `10–15 cm`, **`2000đ/con`** → Đăng (`PENDING_REVIEW`).
   - Web Admin (`:3000/admin/marketplace`): bấm **Duyệt (✓)** → `AVAILABLE`.
2. **Màn 2 (Guest & AuthGate):**
   - Đăng xuất về Khách → vào Chợ thấy `Ca Tra Giong VKU` đứng đầu → bấm `THÊM VÀO GIỎ` → hiện **AuthGate**.
3. **Màn 3 (Buyer đặt 40 con → Khóa 155.000đ Escrow):**
   - Đăng nhập `buyer@gmail.com` → nhập số lượng **`40`** → Thêm vào giỏ → Thanh toán bằng Ví AquaTrade → Đặt hàng → Đơn ở **`ĐÃ KHÓA ESCROW`** (`155.000đ` = `80k hàng + 50k ship + 25k AI`).
4. **Màn 4 (Seller đếm AI 2 mẻ bất đồng bộ):**
   - Đăng nhập lại `seller@gmail.com` → Gian hàng của tôi → mở đơn 40 con → `Kiểm định mẻ cá bằng AI`.
   - **Mẻ 1:** chọn **`1.mp4`** (`00:20`, `3.2 MB`) → `BẮT ĐẦU QUÉT MẺ CÁ` → chờ ~30s AI đếm ra **`27 / 40 con (67%)`** (còn thiếu `13 con` → `NEEDS_MORE`, có ảnh bounding box + `SHA-256`).
   - **Mẻ 2:** chọn **`fisshAiForLife2.mp4`** (`00:33`, `8.6 MB`) → `BẮT ĐẦU QUÉT MẺ CÁ` → chờ ~30s AI đếm thêm **`+9 con`** → cộng dồn **`36 / 40 con (90%)`** (sai số `10% ≤ 10%` → **`ACCEPTABLE`**, đủ để dừng & giao hàng!).
5. **Màn 5 (Giao hàng, Chat Realtime & Buyer xác nhận):**
   - Buyer (`buyer@gmail.com`) mở đơn → bấm **Chat** gửi tin nhắn thật → quay lại chi tiết đơn → bấm **`Xác nhận đã nhận đủ hàng`** → đơn chuyển **`CHỜ GIẢI NGÂN` (`READY_TO_PAYOUT`)**.
6. **Màn 6 (Web Admin giải ngân → Kiểm tra sổ cái Ví):**
   - Web Admin (`:3000/admin`): mục *Phê duyệt bằng chứng AI (Đơn hàng)* → bấm **`GIẢI NGÂN NGAY`** → đơn chuyển **`HOÀN THÀNH` (`COMPLETED`)**, doanh thu Admin tăng **`+29.000đ`**.
   - Android mở **Ví Buyer** (`±155.000đ`) và **Ví Seller** (`+80.000đ`, `-4.000đ phí sàn 5%`, ròng `+76.000đ`).
7. **Màn 7 (Offline Mode):**
   - Bật **Chế độ máy bay ✈️** trên điện thoại → vào tab **Chợ** vuốt mượt danh sách cá từ SQLite Cache không lỗi → tắt Chế độ máy bay.

---

## 6. Xử Lý Nhanh Khi Gặp Sự Cố
- **Điện thoại báo mất kết nối server / không tải được Chợ:** cáp USB vừa lỏng → gõ lại 2 lệnh `adb reverse tcp:8080 tcp:8080` và `adb reverse tcp:8090 tcp:8090` (2 giây là chạy lại ngay).
- **Quên không thấy nút `Bàn giao Shipper`:** Có thể dùng PowerShell đẩy nhanh trạng thái `DELIVERED` hoặc cho Buyer bấm thẳng `Xác nhận đã nhận đủ hàng` (App hỗ trợ xác nhận trực tiếp từ cả `ESCROW_LOCKED`, `SHIPPING` và `DELIVERED`).
- **Tuyệt đối không bấm nút "Rút tiền"** trong lúc demo live.
