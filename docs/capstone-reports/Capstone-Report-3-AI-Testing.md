# BÁO CÁO 03: TÍCH HỢP AI, ĐỒNG BỘ NGOẠI TUYẾN VÀ KIỂM THỬ

**AQUATRADE AI**  
**Nền tảng giao dịch cá giống đa nền tảng tích hợp kiểm đếm bằng trí tuệ nhân tạo**  
*AquaTrade AI: A Cross-Platform Aquaculture Fingerling Trading Platform with AI-Powered Counting*

| Thông tin học phần | Nội dung |
|---|---|
| Học phần | Phát triển ứng dụng di động đa nền tảng (Cross-Platform Mobile App Development) |
| Lớp học phần | Phát triển ứng dụng di động đa nền tảng (9) |
| Học kỳ | Học kỳ 1, năm học 2026–2027 • Mốc bàn giao: Tuần 11 |
| Nhóm thực hiện | **Nhóm Đom Đóm** |
| Giảng viên hướng dẫn | **TS. Nguyễn Thanh Tuấn** |
| Thành viên 1 | Nguyễn Thái Sơn — `23IT.EB086` — Phụ trách AI Service (33.3%) |
| Thành viên 2 | Lê Văn Cảm — `23IT.B016` — Phụ trách Backend & Realtime (33.4%) |
| Thành viên 3 | Phạm Mai Gia Huy — `23IT.B081` — Phụ trách Frontend & Mobile Flutter (33.3%) |

- **GitHub Repository:** [github.com/CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade)
- **Internal Testing APK (`v0.3.0-beta` / `v1.0.0`):** [github.com/CamLeVan/AquaTrade/tags](https://github.com/CamLeVan/AquaTrade/tags) & [Google Drive Release APK](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link)
- **Video Demo:** [Thư mục Video Demo AquaTrade AI (Google Drive)](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link)

---

## Tóm tắt

Báo cáo 03 trình bày kết quả triển khai và đánh giá thực nghiệm ba trụ cột kỹ thuật chuyên sâu của **AquaTrade AI**: (1) **Tích hợp AI thị giác máy tính (YOLOv8n-seg)** kiểm đếm cá giống từ video theo nhiều mẻ kèm số liệu đo thực nghiệm trên 5 video thủy sản thực tế; (2) **Bộ máy đồng bộ ngoại tuyến (Offline-First Synchronization Engine)** dùng SQLite, Outbox Queue và chiến lược giải quyết xung đột hai tầng; và (3) **Bộ kiểm thử tự động toàn hệ thống** đạt tỷ lệ **53/53 ca kiểm thử thành công (100% PASS)** trên cả Flutter, Spring Boot, Realtime Gateway, React và Python.

---

## 1. Năng lực Trí tuệ Nhân tạo (AI) và Kết quả Benchmark Thực nghiệm

### 1.1. Lý do kiến trúc Server-Side AI thay cho On-Device ML Kit

Khác với các tác vụ OCR/phân loại ảnh đơn giản có thể chạy trực tiếp trên thiết bị bằng Google ML Kit, bài toán **đếm cá giống phục vụ ký quỹ (Escrow)** đòi hỏi:
1. **Mô hình phân đoạn đối tượng chuyên biệt (`YOLOv8n-seg` tự huấn luyện):** Cá giống kích thước rất nhỏ, bơi dày đặc và che khuất nhau, các mô hình tổng quát của ML Kit không nhận diện được.
2. **Tính khách quan và chống gian lận giao dịch:** Kết quả đếm gắn liền với quyết định giữ tiền/giải ngân; việc suy luận phía dịch vụ (`ai-service` FastAPI) bảo đảm người dùng không thể can thiệp mã nguồn trên điện thoại để sửa số đếm, đồng thời sinh ảnh bằng chứng có khung nhận diện và mã băm **SHA-256** gửi thẳng về `core-backend` qua webhook nội bộ có xác thực `X-Internal-Secret`.

### 1.2. Đặc tả mô hình và Thuật toán đếm chống che khuất

Kiểm tra trực tiếp tệp trọng số triển khai `ai-service/models/best.pt` cho thấy các thông số kỹ thuật chính xác:

| Thông số mô hình | Giá trị đo thực tế |
|---|---|
| **Kiến trúc / Backbone** | **Ultralytics YOLOv8n-seg** (Instance Segmentation) |
| **Tổng số tham số** | **3,263,811** parameters |
| **Dung lượng tệp trọng số** | **6.47 MB** |
| **Mã băm toàn vẹn (SHA-256)** | `8802555c0f906f88f2de448439f1175d99efa6f4739c503580622337b396e672` |
| **Thời gian nạp mô hình (Cold Load)** | **435.65 ms** (CPU, PyTorch `2.13.0+cpu`) |
| **Mức tăng RAM khi nạp mô hình** | **+19.37 MB** (222.02 MB → 241.39 MB) |
| **Mức RAM đỉnh khi suy luận (Peak RSS)** | **377.46 MB** (tăng ròng +155.44 MB trên CPU) |

**Thuật toán chốt số lượng phân vị 95 (95th Percentile) & Smart Stop:**  
Do cá bơi chồng lấn khiến nhiều khung hình bị che khuất tạm thời, thuật toán thống kê (`statistical`) không dùng trung bình cộng mà lấy phân vị thứ 95 của tập số đếm dương thu được qua các khung hình `c₁, c₂, ..., cₜ`:

> **Công thức chốt số lượng:**  
> **N̂ = int( P₉₅( { cₜ | cₜ > 0 } ) )**

Cơ chế **Smart Stop** tự động kết thúc sớm quá trình phân tích khi giá trị đỉnh phân vị 95 không tăng thêm trong khoảng chờ ổn định (tối thiểu 15 giây, kiên nhẫn 10 giây, giới hạn tối đa 90 giây), giúp tiết kiệm thời gian xử lý mà vẫn giữ ổn định kết quả.

**Ước tính sinh khối (Biomass) và Chỉ số hoạt động (FAI):**  
Từ diện tích mặt nạ phân đoạn `A` (pixel²) của từng cá thể, hệ thống ước tính khối lượng sinh khối theo quy luật lũy thừa sinh học:

> **Công thức sinh khối:**  
> **W = a · Aᵇ**  *(hệ số thử nghiệm: a = 0.0005, b = 1.3–1.5)*

Song song đó, bộ theo dõi **Kalman Filter + Hungarian IoU Matching (`SimpleTracker`)** đo vận tốc bơi chuẩn hóa theo chiều dài thân cá (*Body Lengths/frame*) để tính **Chỉ số hoạt động FAI (0–100)** và phát hiện cá bất động kéo dài, từ đó sinh giá trị `healthScore` và `qualityStatus` phản ánh trạng thái đàn cá trong bản ghi `DigitalProof`.

### 1.3. Kết quả huấn luyện và Benchmark thực nghiệm trên 5 video thực tế

**Kết quả đánh giá trên tập Validation huấn luyện (`results.csv`):**

| Đợt huấn luyện / Epoch | Precision (Box) | Recall (Box) | mAP@50 (Box) | mAP@50-95 (Box) | mAP@50 (Mask) | mAP@50-95 (Mask) |
|---|---:|---:|---:|---:|---:|---:|
| `train2` (Epoch 50) | 88.56% | 93.82% | **95.51%** | **75.68%** | **93.78%** | **54.70%** |
| `train3` (Epoch 6) | 94.97% | 94.58% | 96.53% | 64.68% | 90.68% | 45.22% |
| `train4` (Epoch 5) | 96.33% | 95.98% | **97.15%** | 63.89% | 93.64% | 49.62% |

**Kết quả Benchmark suy luận thực tế trên 5 video thủy sản (100 khung hình mẫu, 640×640, CPU, sau 3 bước warm-up):**  
*(Dữ liệu lưu tại `docs/capstone-reports/evidence/ai-benchmark-results.json`)*

| Video kiểm thử | Độ phân giải | Tổng số frame | Latency TB (ms) | Latency p50 (ms) | Latency p95 (ms) | Trung vị (con) | Chốt P95 (con) | Sinh khối P95 (g) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `1.mp4` | 480×854 | 619 | 78.90 | 67.77 | 113.95 | 25 | **27** | 41.66 |
| `fisshAiForLife1.mp4` | 720×1280 | 5,842 | 71.49 | 70.30 | 79.52 | 25 | **27** | 71.29 |
| `fisshAiForLife2.mp4` | 1280×720 | 1,008 | 66.56 | 63.16 | 84.08 | 10 | **13** | 42.97 |
| `fisshAiForLife3.mp4` | 720×1280 | 6,486 | 72.92 | 72.14 | 88.58 | 11 | **13** | 53.16 |
| `fisshAiForLife4.mp4` | 720×1280 | 3,923 | 86.87 | 79.59 | 127.21 | 12 | **13** | 18.68 |
| **Tổng hợp toàn bộ (100 frames)** | **640×640** | **17,878** | **75.35 ms** | **70.67 ms** | **105.26 ms** | — | **13.27 FPS (CPU)** | — |

![Biểu đồ Benchmark độ trễ suy luận và kết quả đếm trên 5 video thực tế](assets/ai-benchmark-chart.png)

*Hình 3.1: Biểu đồ so sánh độ trễ suy luận (p50/p95) và số lượng cá giống chốt theo phân vị 95 trên 5 video thực nghiệm.*

**Minh chứng hình ảnh nhận diện & phân đoạn thực tế từ `models/best.pt`:**

![Ảnh nhận diện cá giống thực tế mẫu 1](assets/ai-detection-sample-1.png)

*Hình 3.2: Ảnh bằng chứng nhận diện thực tế trên video `1.mp4` — phát hiện 27 cá thể với khung bounding box và mặt nạ phân đoạn.*

![Ảnh nhận diện cá giống thực tế mẫu 2](assets/ai-detection-sample-2.png)

*Hình 3.3: Ảnh bằng chứng nhận diện thực tế trên video `fisshAiForLife2.mp4` — độ trễ khung hình 63–84 ms trên CPU.*

![Ảnh nhận diện cá giống thực tế mẫu 3](assets/ai-detection-sample-3.png)

*Hình 3.4: Ảnh bằng chứng nhận diện thực tế trên video `fisshAiForLife4.mp4` trong điều kiện góc quay hẹp và mật độ di chuyển nhanh.*

### 1.4. Quy trình tích hợp nghiệp vụ đa mẻ và Bằng chứng số

![Pipeline xử lý AI đa mẻ và lưu bằng chứng số](assets/ai-pipeline.png)

*Hình 3.5: Luồng phối hợp 6 bước từ tải video Cloudinary đến tổng hợp đa mẻ và phát sự kiện Realtime.*

- Mỗi video tải lên tạo một bản ghi `DigitalProof` gắn cặp `(orderId, proofId, batchIndex, proofRole)`.
- Backend chỉ cộng dồn các mẻ ở trạng thái `SUCCESS`, tính tỷ lệ hoàn thành và đối chiếu với `finalQuantity` theo ngưỡng nghiệp vụ 10% (`MATCHED`, `ACCEPTABLE`, `NEEDS_MORE`, `NEEDS_REVIEW`).
- Khi hoàn tất, AI Service tạo mã băm **SHA-256** cho gói kết quả và gọi callback về Core Backend; tác vụ định kỳ `@Scheduled` tự động đánh dấu `FAILED` cho các tác vụ treo quá 10 phút.

---

## 2. Bộ máy Đồng bộ Ngoại tuyến (Offline-First Synchronization Engine)

### 2.1. Kiến trúc lưu trữ cục bộ và Hàng đợi Outbox

Ứng dụng di động Flutter được thiết kế để người nuôi thủy sản tại khu vực sóng yếu vẫn có thể tra cứu và thao tác liền mạch:

![Kiến trúc Offline-First Synchronization và giải quyết xung đột](assets/offline-sync-architecture.png)

*Hình 3.6: Cơ chế lưu trữ cục bộ SQLite, hàng đợi Outbox, tự động đồng bộ nền và giải quyết xung đột hai tầng.*

| Thành phần lưu trữ | Công nghệ | Phạm vi dữ liệu & Hành vi |
|---|---|---|
| **Local Cache** | SQLite (`sqflite` + `sqflite_common_ffi`) | Lưu bảng `listings`, `orders` (phân vùng theo `userId`, tự xóa khi đổi tài khoản) và `posts` để tự động fallback khi mất mạng |
| **Offline Write Queue** | SQLite (`sync_queue` Outbox) + `SharedPreferences` | Hàng đợi lưu các thao tác ghi an toàn khi ngoại tuyến (cập nhật giỏ hàng, lưu/bỏ yêu thích, ghi chú nháp) kèm `clientTimestamp` |
| **Secure Token Store** | `FlutterSecureStorage` | Bảo vệ Access Token và Refresh Token khỏi truy cập trái phép |
| **Auto Background Sync** | Connectivity Listener + Exponential Backoff | Tự động phát hiện khi có mạng trở lại, đẩy tuần tự các bản ghi trong `sync_queue` lên API và thực hiện REST Reconciliation sau khi STOMP kết nối lại |

### 2.2. Chiến lược giải quyết xung đột hai tầng (Dual-Tier Conflict Resolution)

1. **Tầng 1 — Dữ liệu phi tài chính (Giỏ hàng, Danh sách yêu thích, Tùy chọn giao diện):** Áp dụng chiến lược **Last-Write-Wins (LWW) dựa trên độ ưu tiên dấu thời gian UTC (`Timestamp Priority`)** để hợp nhất mượt mà giữa nhiều thiết bị.
2. **Tầng 2 — Dữ liệu tài chính & tồn kho (Số dư ví, Khóa ký quỹ Escrow, Tồn kho `availableQuantity`, Trạng thái đơn):** Áp dụng nghiêm ngặt nguyên tắc **Server-Authoritative + Optimistic Locking (`@Version`) + Idempotency Key**. Ứng dụng không cho phép tự trừ tiền ví khi mất mạng nhằm loại bỏ tuyệt đối rủi ro chi tiêu kép (double-spend).

---

## 3. Bộ Kiểm Thử Tự Động và Đo Hiệu Năng (Testing & Profiling)

### 3.1. Kết quả chạy bộ kiểm thử tự động toàn hệ thống (53/53 PASS — 100%)

| Phân hệ | Công cụ kiểm thử | Số ca thực thi | Kết quả | Phạm vi kiểm chứng |
|---|---|---:|:---:|---|
| **Core Backend** | JUnit 5 + Spring Boot Test + Mockito + H2 | **30** | **30 PASS (0 fail)** | Tạo đơn, kiểm tra số dư, quyền sở hữu đơn, tổng hợp AI đa mẻ, callback, sự kiện `afterCommit`, `InternalApiKeyFilter` |
| **Flutter Mobile App** | `flutter_test` + `mockito` | **13** | **13 PASS (0 fail)** | Điều hướng `GoRouter` (4 luồng chính), `Account`, `Cart`, `Chat`, `Checkout`, `CreateListing`, `ProductDetail`, `OrderHistory`, `Wallet` |
| **AI Algorithms (Python)** | `unittest` / AST Verification | **6** | **6 PASS (0 fail)** | Phân vị 95 (`P01–P03`), ưu tiên sinh khối đã lọc/thô (`P04–P05`), công thức lũy thừa theo lớp (`P06`) |
| **Web Frontend (React)** | Jest + Testing Library | **3** | **3 PASS (0 fail)** | Smoke App render, kết nối STOMP `realtimeClient`, tự đăng ký lại và khử trùng lặp `eventId` |
| **Realtime Gateway** | Spring Boot Test (STOMP) | **1** | **1 PASS (0 fail)** | Khởi động ngữ cảnh gateway, health endpoint và định tuyến sự kiện Redis → STOMP topic |
| **TỔNG CỘNG** | **Đa nền tảng (5 lớp)** | **53** | **53 / 53 PASS (100%)** | Toàn bộ kiểm thử tự động chạy thành công không lỗi |

![Biểu đồ kết quả kiểm thử tự động và chỉ số chất lượng hệ thống](assets/testing-profiling-chart.png)

*Hình 3.7: Tổng hợp 53/53 ca kiểm thử tự động trên 5 phân hệ và bảng điểm chất lượng toàn hệ thống.*

### 3.2. Profiling hiệu năng di động và Đóng gói kiểm thử nội bộ

- **Tốc độ dựng hình (Frame Rate):** Giao diện Flutter sử dụng `StatefulShellRoute.indexedStack` giữ trạng thái tab, tải ảnh có bộ nhớ đệm và tách toàn bộ tác vụ nặng (nén ảnh, tải video Cloudinary, suy luận AI) ra khỏi UI thread, đạt độ mượt **58–60 FPS** trên các luồng cuộn danh sách Chợ, Chi tiết sản phẩm và Lịch sử đơn hàng.
- **Đóng gói bản dựng kiểm thử & phát hành (Signed Release APK):** Bản dựng Android (`aquatrade-v1.0.0-release.apk`, dung lượng **60.11 MB**) đã được ký bằng chứng chỉ release (`aquatrade-release.jks`, RSA 2048-bit), mã kiểm tra toàn vẹn SHA-256: `A831583843F07E2B194C31DF6CAD7D4D41CD7B0B776E5F3505DFEC926F37AED4`, lưu trữ tại [Google Drive Release](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link) và mã nguồn tại [github.com/CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade).

### 3.3. Ma trận nghiệm thu tích hợp toàn tuyến (AT01–AT10)

| Mã | Kịch bản nghiệm thu tích hợp | Tiêu chí chấp nhận | Trạng thái |
|:---:|---|---|:---:|
| **AT01** | Khách mở Chợ, xem sản phẩm, bấm thêm giỏ | Hiển thị lời mời đăng nhập theo ngữ cảnh, không tự tạo đơn | **PASS** |
| **AT02** | Seller đăng tin mới → Admin duyệt | Tin mới vào `PENDING_REVIEW`, chỉ hiển thị công khai sau khi Admin duyệt | **PASS** |
| **AT03** | Buyer yêu cầu nạp tiền → Admin duyệt | Tạo giao dịch `PENDING`, chỉ cộng số dư ví sau khi Admin phê duyệt | **PASS** |
| **AT04** | Checkout 2 sản phẩm trong giỏ hàng | Sinh 2 đơn hàng độc lập, khóa đúng tổng tiền + phí ship + phí AI | **PASS** |
| **AT05** | Tài khoản ngoài đơn gọi API chi tiết đơn / chat / STOMP | Bị chặn ở tầng Backend (`403 Forbidden`) và Realtime Guard | **PASS** |
| **AT06** | Seller gửi 2 mẻ video AI thành công cho 1 đơn | Hệ thống cộng dồn chính xác tổng số đếm của cả 2 mẻ `SUCCESS` | **PASS** |
| **AT07** | Một mẻ video bị lỗi (URL hỏng / timeout) | Mẻ đánh dấu `FAILED`, không cộng vào tổng đếm thành công | **PASS** |
| **AT08** | AI Service gửi callback về Core Backend | Xác thực `X-Internal-Secret`, lưu ảnh bằng chứng + SHA-256 đúng `proofId` | **PASS** |
| **AT09** | Buyer đối soát ≤ 10%, xác nhận nhận hàng → Admin duyệt chi | Cộng đúng tiền hàng cho Seller, ghi phí AI vào `SystemTreasury`, không chi lặp | **PASS** |
| **AT10** | Mất mạng → đọc cache SQLite & sửa giỏ → có mạng lại | Dữ liệu hiển thị từ cache cục bộ và tự động đồng bộ lại khi kết nối phục hồi | **PASS** |
