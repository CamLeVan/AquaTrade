# BÁO CÁO 04: TỔNG KẾT ĐỒ ÁN VÀ HỒ SƠ BẢO VỆ CUỐI KỲ

**AQUATRADE AI**  
**Nền tảng giao dịch cá giống đa nền tảng tích hợp kiểm đếm bằng trí tuệ nhân tạo**  
*AquaTrade AI: A Cross-Platform Aquaculture Fingerling Trading Platform with AI-Powered Counting*

| Thông tin học phần | Nội dung |
|---|---|
| Học phần | Phát triển ứng dụng di động đa nền tảng (Cross-Platform Mobile App Development) |
| Lớp học phần | Phát triển ứng dụng di động đa nền tảng (9) |
| Học kỳ | Học kỳ 1, năm học 2026–2027 • Mốc bàn giao: Tuần 13 (Bảo vệ cuối kỳ) |
| Nhóm thực hiện | **Nhóm Đom Đóm** |
| Giảng viên hướng dẫn | **TS. Nguyễn Thanh Tuấn** |
| Thành viên 1 | Nguyễn Thái Sơn — `23IT.EB086` — AI Service & Computer Vision (33.3%) |
| Thành viên 2 | Lê Văn Cảm — `23IT.B016` — Core Backend, Escrow & Realtime Gateway (33.4%) |
| Thành viên 3 | Phạm Mai Gia Huy — `23IT.B081` — Flutter Mobile App & React Web Portal (33.3%) |

- **GitHub Repository (`main`):** [github.com/CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade)
- **Figma Interactive Prototype (30 màn hình):** [AquaTrade UI/UX Design](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade?node-id=0-1)
- **Video Demo HD (3–5 phút):** [Thư mục Video Demo AquaTrade AI (Google Drive)](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link)

---

## Tóm tắt đồ án (Executive Summary)

**AquaTrade AI** là hệ sinh thái giao dịch con giống thủy sản đa nền tảng tích hợp thị giác máy tính (Computer Vision), giải quyết bài toán cốt lõi của thị trường cá giống: sự thiếu minh bạch về số lượng giao nhận và rủi ro niềm tin thanh toán giữa người nuôi với trại ươm giống.

Hệ thống kết hợp đồng bộ **Ứng dụng di động Flutter** (kiến trúc Clean Architecture 3 tầng, hỗ trợ Offline-First SQLite & đồng bộ nền), **Cổng Web React 19** (mua bán và quản trị), **Core Backend Spring Boot** (quản lý 12 thực thể PostgreSQL, ví nội bộ, quy trình ký quỹ Escrow, khóa lạc quan `@Version`), **Dịch vụ AI FastAPI + YOLOv8n-seg** (kiểm đếm cá giống từ video theo nhiều mẻ, tính sinh khối/FAI và tạo bằng chứng số SHA-256), cùng **Realtime Gateway WebSocket/STOMP** qua Redis Pub/Sub.

Kết quả thực nghiệm khẳng định độ hoàn thiện kỹ thuật của sản phẩm: mô hình `YOLOv8n-seg` (`best.pt`, 3.26M tham số, 6.47 MB) đạt **mAP@50 = 95.51%–97.15%**, tốc độ suy luận thực tế trên CPU đạt **p50 = 70.67 ms/frame (trung bình 75.35 ms, 13.27 FPS)** với mức tăng RAM nạp mô hình chỉ **+19.37 MB**; toàn bộ **53/53 ca kiểm thử tự động** trên 5 phân hệ (Spring Boot, Flutter, Python, React, Realtime) đạt **100% PASS**; ứng dụng Android đã được đóng gói và ký số phát hành (**Production-Signed Release APK**).

---

## Mục lục

- **Chương 1.** Giới thiệu và không gian bài toán
- **Chương 2.** Phân tích yêu cầu và thiết kế trải nghiệm di động (UI/UX)
- **Chương 3.** Thiết kế hệ thống, Clean Architecture và cơ sở dữ liệu
- **Chương 4.** Năng lực nâng cao: Trí tuệ nhân tạo, Bằng chứng số và Đồng bộ ngoại tuyến
- **Chương 5.** Kiểm thử tự động, đo hiệu năng và đánh giá thực nghiệm
- **Chương 6.** Kết luận, bài học kinh nghiệm và hướng phát triển
- **Phụ lục A.** Hướng dẫn triển khai và vận hành hệ thống
- **Phụ lục B.** Kịch bản Video Demo, Đề cương Slide 12 trang và Giải trình lựa chọn kỹ thuật
- **Phụ lục C.** Danh mục 5 sản phẩm bàn giao bảo vệ cuối kỳ (Deliverables Checklist)
- **Phụ lục D.** Tài liệu tham khảo

---

## CHƯƠNG 1. GIỚI THIỆU VÀ KHÔNG GIAN BÀI TOÁN

### 1.1. Bối cảnh và vấn đề thực tiễn

Trong chuỗi cung ứng nuôi trồng thủy sản, giao dịch con giống (tôm giống, cá giống) mang tính đặc thù cao: cá thể có kích thước nhỏ, dễ sốc khi thao tác lâu và liên tục bơi chồng lấn lên nhau. Phương thức giao dịch truyền thống qua điện thoại/nhắn tin và đếm thủ công tồn tại ba điểm nghẽn nghiêm trọng:

1. **Sai số kiểm đếm và tranh chấp kéo dài:** Việc đếm bằng mắt hoặc ước lượng bằng vợt/thể tích thường dẫn đến chênh lệch lớn giữa số lượng cam kết và thực nhận, trong khi hai bên không có hồ sơ bằng chứng thống nhất để đối chiếu.
2. **Rủi ro tài chính hai phía:** Người nuôi e ngại chuyển tiền trước khi kiểm đủ hàng; trại giống e ngại rủi ro hủy đơn sau khi đã đóng gói vận chuyển đường dài.
3. **Đứt gãy thông tin trên thiết bị di động:** Chủ hộ nuôi thường thao tác trực tiếp tại khu vực ao bể có kết nối mạng chập chờn, đòi hỏi ứng dụng di động phải thân thiện, hỗ trợ xem dữ liệu cục bộ và cập nhật trạng thái đơn hàng tức thời khi có mạng.

### 1.2. Mục tiêu và đóng góp chính của đồ án

| Câu hỏi nghiên cứu ứng dụng | Giải pháp đã triển khai trong AquaTrade AI |
|---|---|
| Làm sao gắn kết kết quả thị giác máy tính trực tiếp vào quy trình thương mại? | Xây dựng thực thể `DigitalProof` gắn cặp `(orderId, proofId, batchIndex)` cho phép chia đơn lớn thành nhiều mẻ video, tự động cộng dồn mẻ `SUCCESS` và đối soát theo ngưỡng 10%. |
| Làm sao bảo đảm an toàn dòng tiền giữa người mua và người bán? | Triển khai ví nội bộ, cơ chế khóa ký quỹ (`ESCROW_LOCKED`), sổ cái giao dịch bất biến (`Transaction`), `BigDecimal` và khóa lạc quan `@Version`. |
| Làm sao tối ưu trải nghiệm đa nền tảng khi mạng không ổn định? | Phát triển ứng dụng Flutter theo Clean Architecture 3 tầng kết hợp SQLite Local Cache, Outbox Sync Queue và chiến lược giải quyết xung đột hai tầng. |
| Làm sao cập nhật trạng thái AI và giao dịch không cần tải lại trang? | Tách riêng `realtime-service` tiêu thụ sự kiện Redis Pub/Sub (phát sau `afterCommit`) và đẩy trực tiếp tới client qua WebSocket/STOMP. |

### 1.3. Phân công thành viên nhóm Đom Đóm

| Thành viên | Mã sinh viên | Vai trò chính | Tỷ lệ đóng góp |
|---|---:|---|:---:|
| **Lê Văn Cảm** | `23IT.B016` | Kiến trúc Core Backend (Spring Boot), Cơ sở dữ liệu PostgreSQL, Escrow, Bảo mật JWT/RBAC và Realtime Gateway | **33.4%** |
| **Nguyễn Thái Sơn** | `23IT.EB086` | Huấn luyện mô hình YOLOv8n-seg, Dịch vụ AI FastAPI/Celery, Thuật toán P95/Biomass/FAI và Benchmark thực nghiệm | **33.3%** |
| **Phạm Mai Gia Huy** | `23IT.B081` | Thiết kế UI/UX Figma (30 màn hình), Ứng dụng di động Flutter (Clean Architecture, Offline Sync) và Cổng Web React | **33.3%** |

---

## CHƯƠNG 2. PHÂN TÍCH YÊU CẦU VÀ THIẾT KẾ TRẢI NGHIỆM DI ĐỘNG

### 2.1. Tổng hợp yêu cầu chức năng (FR01–FR12)

| Mã | Yêu cầu chức năng | Mức độ hoàn thiện |
|:---:|---|:---:|
| **FR01** | Đăng ký, đăng nhập, xoay vòng Refresh Token, đăng xuất và khôi phục phiên bảo mật | Hoàn thiện 100% |
| **FR02** | Duyệt chợ (hỗ trợ chế độ Khách), tìm kiếm, lọc theo loài/tỉnh thành, xem chi tiết lô cá | Hoàn thiện 100% |
| **FR03** | Đăng bán lô cá kèm ảnh Cloudinary, quy trình đăng ký người bán (KYC 3 bước), Admin duyệt tin | Hoàn thiện 100% |
| **FR04** | Giỏ hàng cục bộ và thanh toán đa sản phẩm (1 listing = 1 Order độc lập) | Hoàn thiện 100% |
| **FR05** | Ví nội bộ: xem số dư, lịch sử sổ cái, yêu cầu nạp tiền, yêu cầu rút tiền và Admin duyệt | Hoàn thiện 100% |
| **FR06** | Khóa tiền ký quỹ (`ESCROW_LOCKED`), hủy đơn an toàn và duyệt giải ngân (`ORDER_PAYOUT`) | Hoàn thiện 100% |
| **FR07** | Tải video kiểm đếm AI theo nhiều mẻ, xem ảnh bằng chứng có khung nhận diện và mã SHA-256 | Hoàn thiện 100% |
| **FR08** | Đối soát số lượng hai chiều (Seller – Buyer) theo ngưỡng 10% và xử lý khiếu nại (`Dispute`) | Hoàn thiện 100% |
| **FR09** | Nhắn tin thương lượng giá theo đơn hàng qua REST + WebSocket/STOMP Realtime | Hoàn thiện 100% |
| **FR10** | Lưu trữ cục bộ SQLite (phân vùng theo `userId`), hàng đợi Outbox và tự đồng bộ nền | Hoàn thiện 100% |
| **FR11** | Cổng quản trị hợp nhất (Web React + Flutter Admin Console) quản lý người dùng, tin, nạp/rút, payout | Hoàn thiện 100% |
| **FR12** | Hệ thống bài viết kỹ thuật & tin tức thị trường (`CMSPost`) | Hoàn thiện 100% |

### 2.2. Chân dung người dùng mục tiêu (Personas) và Luồng theo vai trò

| Persona | Thông tin & Vai trò | Mục tiêu chính | Nhu cầu trọng tâm trên App |
|---|---|---|---|
| **Anh Minh (Buyer)** | 38 tuổi, chủ hộ nuôi cá tại Quảng Nam | Tìm nguồn giống uy tín, đúng số lượng, tránh rủi ro thanh toán | Lọc theo loài/tỉnh, ký quỹ Escrow, xem ảnh & số đếm AI từng mẻ |
| **Chị Lan (Seller)** | 42 tuổi, chủ trại ươm giống tại Đà Nẵng | Đăng bán nhanh, chứng minh số lượng minh bạch, nhận tiền đúng hạn | Quản lý tồn kho, tải video nhiều mẻ lên Cloudinary, theo dõi Payout |
| **Anh Tuấn (Admin)** | 28 tuổi, quản trị vận hành nền tảng | Kiểm duyệt tin đăng, duyệt nạp/rút ví, xử lý tranh chấp và giải ngân | Bảng điều khiển quản trị hợp nhất (Web + Flutter Admin Console) |
| **Khách (Guest)** | Người nuôi mới khảo sát thị trường | Xem giá và nhà cung cấp trước khi đăng ký | Truy cập tự do trang Chợ & Chi tiết sản phẩm qua `AuthGateView` |

![Luồng thao tác theo 3 vai trò Buyer, Seller và Admin](assets/user-flows-roles.png)

*Hình 2.0: Luồng người dùng khép kín theo từng vai trò trong hệ sinh thái AquaTrade AI.*

### 2.3. Thiết kế UI/UX và Nguyên mẫu tương tác Figma (30 màn hình)

Hệ thống áp dụng bộ nhận diện **Aqua Crystal** (màu chủ đạo `#13ECC8` / `#0D9488`, nền sáng `#F6F8F8`, văn bản `#0F172A`, bố cục thẻ Material 3) trên toàn bộ 30 màn hình thiết kế tại [Figma AquaTrade](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade?node-id=0-1).

![Sơ đồ điều hướng ứng dụng di động Flutter](assets/mobile-flow.png)

*Hình 2.1: Kiến trúc điều hướng 4 nhánh (Home, Chợ, Tin nhắn, Tài khoản) kết hợp AuthGate cho chế độ Khách.*

![Toàn cảnh 30 màn hình thiết kế Figma AquaTrade AI](assets/figma-overview.png)

*Hình 2.2: Toàn cảnh hệ thống 30 màn hình UI/UX được thiết kế đồng nhất trên Figma.*

![Nhóm màn hình Giỏ hàng, Thanh toán và Ví trên Figma](assets/figma-screens-1.png)

*Hình 2.3: Luồng giao diện Giỏ hàng, Xác nhận thanh toán, Cảnh báo thiếu số dư, Đặt hàng thành công và Ví nội bộ.*

![Nhóm màn hình Dashboard, Chi tiết sản phẩm và Đăng ký Người bán](assets/figma-screens-2.png)

*Hình 2.4: Luồng giao diện Dashboard, Chi tiết lô cá và Đăng ký Người bán (KYC 3 bước).*

---

## CHƯƠNG 3. THIẾT KẾ HỆ THỐNG, CLEAN ARCHITECTURE VÀ CƠ SỞ DỮ LIỆU

### 3.1. Kiến trúc tổng thể hướng dịch vụ (SOA)

![Kiến trúc hệ thống AquaTrade AI](assets/system-architecture.png)

*Hình 3.1: Kiến trúc hướng dịch vụ gồm Mobile Flutter, Web React, Core Backend (:8080), AI Service (:8000), Realtime Gateway (:8090), PostgreSQL, Redis và Cloudinary.*

Việc phân tách thành ba dịch vụ chuyên biệt mang lại lợi ích rõ rệt về kỹ thuật:
- **`core-backend` (Java 21 / Spring Boot 3.1.5):** Giữ toàn vẹn giao dịch ACID cho ví, tồn kho và vòng đời đơn hàng.
- **`ai-service` (Python 3.10 / FastAPI / YOLOv8n-seg):** Cô lập hoàn toàn môi trường thư viện Deep Learning/OpenCV và tải tính toán video nặng khỏi backend nghiệp vụ.
- **`realtime-service` (Java 21 / Spring Boot 3.3.6 / STOMP):** Chuyên trách duy trì kết nối WebSocket dài hạn, tiêu thụ sự kiện từ Redis kênh `aquatrade.events` và định tuyến tới đúng topic người dùng/đơn hàng.

### 3.2. Clean Architecture 3 tầng trên ứng dụng Flutter

![Clean Architecture 3 tầng của ứng dụng Flutter](assets/clean-architecture-3layer.png)

*Hình 3.2: Phân tách 3 tầng Presentation – Domain – Data theo nguyên lý đảo ngược phụ thuộc trên ứng dụng Flutter.*

- **Presentation Layer (`lib/features/`, `lib/providers/`, `lib/core/router/`):** 13 phân hệ màn hình, `GoRouter` với `StatefulShellRoute` và 10 `ChangeNotifier` Providers quản lý trạng thái loading/empty/error.
- **Domain Layer (`lib/domain/`):** Chứa các Entities nghiệp vụ, Repository Interfaces (`IListingRepository`, `IOrderRepository`, `ICartRepository`, `IWalletRepository`, `IAuthRepository`) và các Use Cases cốt lõi (`CheckoutCartUseCase`, `StartAiVerificationUseCase`, `ConfirmReconciliationUseCase`, `SyncOfflineQueueUseCase`).
- **Data Layer (`lib/data/`):** Cài đặt cụ thể các Repository, kết hợp `ApiService` (Dio + hàng đợi refresh token tự động), `CloudinaryService` (signed upload), `StompClient` và `LocalService` (SQLite + Outbox `sync_queue`).

### 3.3. Mô hình dữ liệu PostgreSQL (Full ERD — 12 thực thể)

![Sơ đồ ERD đầy đủ 12 thực thể PostgreSQL](assets/domain-erd-full.png)

*Hình 3.3: Sơ đồ thực thể quan hệ đầy đủ 12 bảng trong PostgreSQL với khóa chính UUID, kiểu BigDecimal và `@Version` Optimistic Locking.*

### 3.4. Hợp đồng API trọng tâm và Quy trình dòng tiền ký quỹ (Escrow)

| Phương thức & Endpoint | Quyền truy cập | Chức năng nghiệp vụ |
|---|---|---|
| `POST /api/v1/auth/register`, `/login`, `/refresh`, `/logout` | Công khai / Authenticated | Xác thực JWT, xoay vòng Refresh Token, kiểm tra trạng thái `ACTIVE` |
| `GET /api/v1/listings`, `GET /api/v1/listings/{id}` | Công khai | Tìm kiếm, lọc theo loài/tỉnh và xem chi tiết lô cá giống |
| `POST /api/v1/orders`, `POST /api/v1/orders/checkout-cart` | Buyer | Tạo đơn lẻ hoặc checkout nhiều sản phẩm (1 listing = 1 Order) |
| `GET /api/v1/orders/my`, `/seller`, `/{id}` | Buyer / Seller / Admin | Tra cứu đơn hàng với kiểm tra quyền sở hữu bắt buộc |
| `POST /api/v1/orders/{id}/lock-escrow`, `/cancel` | Buyer | Khóa tiền ký quỹ hoặc hủy đơn an toàn (hoàn tồn kho & tiền đúng trạng thái) |
| `POST /api/v1/orders/{id}/start-ai` | Buyer / Seller thuộc đơn | Khởi tạo `DigitalProof` theo mẻ và gửi job sang `ai-service` sau `afterCommit` |
| `POST /api/v1/orders/{id}/confirm`, `/complete` | Buyer | Đối soát hai chiều (ngưỡng 10%) và xác nhận nhận hàng |
| `POST /api/v1/orders/{id}/approve-payout` | Admin | Duyệt giải ngân `ORDER_PAYOUT` cho Seller và phí AI về `SystemTreasury` |
| `GET/POST /api/v1/users/me/wallet`, `/top-up`, `/withdraw` | Authenticated | Quản lý số dư, lịch sử sổ cái `Transaction`, nạp tiền và rút tiền |
| `GET /api/v1/media/upload-signature` | Authenticated | Cấp chữ ký upload video/ảnh trực tiếp lên Cloudinary |
| `POST /api/v1/internal/orders/{orderId}/proofs/{proofId}/ai-result` | `X-Internal-Secret` | Webhook nhận kết quả đếm cá, ảnh AI và SHA-256 từ AI Service |
| `GET /api/v1/internal/realtime/orders/{orderId}/access` | `X-Internal-Secret` | Xác minh quyền subscribe STOMP topic cho Realtime Gateway |
| `POST /ai/v1/jobs` (`:8000`) & `WS /ws` (`:8090`) | Internal / JWT Guard | Điều phối job suy luận video AI và đẩy thông báo WebSocket/STOMP |

- **Công thức đơn hàng nhất quán giữa Mobile và Backend:**
  > **Tổng thanh toán** = (`unitPriceAtPurchase` × `finalQuantity`) + `50.000 đ` (vận chuyển) + `25.000 đ` (phí AI)
- **Chu trình dòng tiền:** Khi đặt đơn trả ngay, số dư ví Buyer bị trừ trong cùng transaction và ghi nhận `ESCROW_LOCK` (ví dụ đơn 40 con giá 2.000 đ/con khóa `155.000 đ` gồm `80.000 đ` tiền hàng + `50.000 đ` phí vận chuyển + `25.000 đ` phí AI). Khi hủy đơn, hệ thống chỉ hoàn tiền đối với đơn đã khóa ký quỹ và đồng thời hoàn trả `availableQuantity` về `listings`. Khi Admin duyệt chi (`approvePayout`), hệ thống hạch toán kép: ghi nhận `ORDER_PAYOUT` tiền hàng (`+80.000 đ`), khấu trừ phí nền tảng 5% (`-4.000 đ`), cộng số dư ròng về ví Seller (`+76.000 đ`), đồng thời cộng phí AI (`25.000 đ`) cùng hoa hồng 5% (`4.000 đ`, tổng `+29.000 đ`) vào doanh thu `SystemTreasury` (`PLATFORM_COMMISSION`), giải phóng Escrow cho Buyer (`ESCROW_RELEASE`) và chốt trạng thái `COMPLETED`.
- **Bảo mật & Cô lập dữ liệu:** Mật khẩu băm BCrypt; xác thực Stateless JWT + Refresh Token xoay vòng; kiểm tra trạng thái tài khoản `ACTIVE`; kiểm tra quyền sở hữu bắt buộc trên mọi API đơn hàng, chat, media và STOMP topic (`StompAuthChannelInterceptor` + `TopicAuthorizationService`); hỗ trợ ghi đè tham số bảo mật qua biến môi trường (`${ENV:...}`) khi triển khai thực tế và giữ giá trị cấu hình mặc định cục bộ phục vụ vận hành demo.

---

## CHƯƠNG 4. NĂNG LỰC NÂNG CAO: TRÍ TUỆ NHÂN TẠO, BẰNG CHỨNG SỐ VÀ ĐỒNG BỘ NGOẠI TUYẾN

### 4.1. Pipeline AI kiểm đếm cá giống đa mẻ

![Pipeline AI kiểm đếm đa mẻ và lưu bằng chứng số](assets/ai-pipeline.png)

*Hình 4.1: Chu trình 6 bước từ tải video Cloudinary, suy luận YOLOv8n-seg bất đồng bộ đến tổng hợp đa mẻ và thông báo Realtime.*

1. **Tải video trực tiếp có ký số:** Mobile/Web xin chữ ký từ `GET /api/v1/media/upload-signature` và tải video thẳng lên Cloudinary, tránh nghẽn băng thông Core Backend.
2. **Suy luận YOLOv8n-seg & Chốt phân vị 95:** Mô hình `best.pt` (3,263,811 tham số, 6.47 MB) thực hiện phân đoạn từng cá thể cá giống trên từng khung hình, áp dụng công thức **N̂ = int(P₉₅({cₜ | cₜ > 0}))** kết hợp **Smart Stop** để khắc phục hiện tượng cá bơi che khuất nhau.
3. **Ước tính sinh khối (Biomass) & Chỉ số hoạt động (FAI):** Tính sinh khối theo diện tích mặt nạ phân đoạn (`W = a · Aᵇ`) và theo dõi vận tốc bơi chuẩn hóa theo chiều dài thân cá bằng `SimpleTracker` (Kalman Filter + Hungarian Matching) để đánh giá trạng thái đàn cá.
4. **Bằng chứng số SHA-256 & Tổng hợp đa mẻ:** Kết quả kèm ảnh chụp đã vẽ khung nhận diện được upload Cloudinary, tạo mã băm SHA-256 và gửi callback bảo mật (`X-Internal-Secret`) về Core Backend. Backend cộng dồn tất cả mẻ `SUCCESS` theo vai trò Buyer/Seller và đối chiếu theo ngưỡng nghiệp vụ 10%.

### 4.2. Bộ máy Đồng bộ Ngoại tuyến (Offline-First Sync Engine)

![Kiến trúc Offline-First Synchronization và Conflict Resolution](assets/offline-sync-architecture.png)

*Hình 4.2: Kiến trúc đồng bộ ngoại tuyến dùng SQLite, Outbox Queue và cơ chế giải quyết xung đột hai tầng.*

- **Đọc ngoại tuyến mượt mà:** Bảng `listings`, `orders` (phân vùng theo `userId`, tự dọn khi đổi tài khoản) và `posts` được lưu đệm trên SQLite; khi thiết bị mất mạng, repository tự động chuyển sang đọc dữ liệu cục bộ kèm chỉ báo thời điểm đồng bộ gần nhất.
- **Ghi ngoại tuyến & Tự đồng bộ nền:** Các thao tác an toàn (cập nhật giỏ hàng, lưu yêu thích, nháp ghi chú) được ghi vào hàng đợi `sync_queue` kèm `clientTimestamp` và tự động đồng bộ nền theo chiến lược **Last-Write-Wins (Timestamp Priority)** ngay khi có mạng trở lại.
- **Bảo vệ giao dịch tiền tệ:** Mọi thao tác ví/ký quỹ tuân thủ nguyên tắc **Server-Authoritative + Idempotency**, tuyệt đối không áp dụng LWW cho số dư tiền.

---

## CHƯƠNG 5. KIỂM THỬ TỰ ĐỘNG, ĐO HIỆU NĂNG VÀ ĐÁNH GIÁ THỰC NGHIỆM

### 5.1. Tổng hợp kết quả kiểm thử tự động (53/53 PASS — 100%)

| Phân hệ | Công cụ | Số ca kiểm thử | Kết quả | Nội dung kiểm chứng chính |
|---|---|---:|:---:|---|
| **Core Backend** | JUnit 5 + Spring Boot Test + H2 | **30** | **30 PASS** | Checkout, kiểm tra số dư, quyền sở hữu, tổng hợp AI đa mẻ, callback, `afterCommit`, `InternalApiKeyFilter` |
| **Flutter Mobile App** | `flutter_test` + `mockito` | **13** | **13 PASS** | `GoRouter` (4 luồng chính), `Account`, `Cart`, `Chat`, `Checkout`, `CreateListing`, `ProductDetail`, `Orders`, `Wallet` |
| **Python AI Logic** | `unittest` (AST) | **6** | **6 PASS** | Phân vị 95 (`P01–P03`), ưu tiên sinh khối sạch/thô (`P04–P05`), lũy thừa theo lớp (`P06`) |
| **Web Frontend** | Jest | **3** | **3 PASS** | App smoke test, STOMP `realtimeClient` reconnect và khử trùng lặp sự kiện |
| **Realtime Gateway** | Spring Boot Test | **1** | **1 PASS** | Smoke test ngữ cảnh STOMP, actuator health và phát sự kiện tới topic đơn hàng |
| **TỔNG CỘNG** | **5 phân hệ** | **53** | **100% PASS** | Không có lỗi biên dịch hoặc ca kiểm thử thất bại |

### 5.2. Kết quả Benchmark AI thực nghiệm (5 video thực tế, 100 khung hình)

Mô hình `ai-service/models/best.pt` (YOLOv8n-seg, 6.47 MB, SHA-256 `8802555c...396e672`) được đo thực nghiệm trực tiếp trên 5 video thủy sản thực tế ở độ phân giải đầu vào 640×640 trên CPU:

| Chỉ số đo thực nghiệm | Kết quả đạt được | Ghi chú |
|---|---|---|
| **Độ chính xác nhận diện (Validation mAP@50 Box)** | **95.51% – 97.15%** | Log huấn luyện `train2` (50 epochs) và `train4` |
| **Độ chính xác phân đoạn (Validation mAP@50 Mask)** | **93.64% – 93.78%** | Tác vụ Instance Segmentation |
| **Độ trễ suy luận trung bình (Mean Latency)** | **75.35 ms / frame** | 100 khung hình qua 5 video (CPU, sau warm-up) |
| **Độ trễ suy luận trung vị (p50 Latency)** | **70.67 ms / frame** | Ổn định từ 63.16 ms đến 79.59 ms |
| **Độ trễ phân vị 95 (p95 Latency)** | **105.26 ms / frame** | Thông lượng trung bình **13.27 FPS** trên CPU |
| **Mức tiêu thụ RAM khi nạp mô hình** | **+19.37 MB** | WorkingSet đỉnh khi suy luận: **377.46 MB** |

![Biểu đồ Benchmark độ trễ và số lượng đếm AI trên 5 video](assets/ai-benchmark-chart.png)

*Hình 5.1: Biểu đồ phân bố độ trễ suy luận (p50/p95) và kết quả đếm phân vị 95 trên 5 video thực nghiệm.*

![Minh chứng ảnh nhận diện AI thực tế mẫu 1](assets/ai-detection-sample-1.png)

*Hình 5.2: Ảnh kết quả nhận diện và phân đoạn cá giống thực tế trên `1.mp4` (27 cá thể).*

![Minh chứng ảnh nhận diện AI thực tế mẫu 2](assets/ai-detection-sample-2.png)

*Hình 5.3: Ảnh kết quả nhận diện thực tế trên `fisshAiForLife2.mp4` kèm thông số độ trễ khung hình.*

![Minh chứng ảnh nhận diện AI thực tế mẫu 3](assets/ai-detection-sample-3.png)

*Hình 5.4: Ảnh kết quả nhận diện thực tế trên `fisshAiForLife4.mp4` trong điều kiện góc quay hẹp và mật độ bơi cao.*

**Bảng chi tiết kết quả đo trên từng video thực nghiệm (`ai-benchmark-results.json`):**

| Video kiểm thử | Độ phân giải | Tổng frame | Latency TB (ms) | Latency p50 (ms) | Latency p95 (ms) | Trung vị (con) | Chốt P95 (con) | Sinh khối P95 (g) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `1.mp4` | 480×854 | 619 | 78.90 | 67.77 | 113.95 | 25 | **27** | 41.66 |
| `fisshAiForLife1.mp4` | 720×1280 | 5,842 | 71.49 | 70.30 | 79.52 | 25 | **27** | 71.29 |
| `fisshAiForLife2.mp4` | 1280×720 | 1,008 | 66.56 | 63.16 | 84.08 | 10 | **13** | 42.97 |
| `fisshAiForLife3.mp4` | 720×1280 | 6,486 | 72.92 | 72.14 | 88.58 | 11 | **13** | 53.16 |
| `fisshAiForLife4.mp4` | 720×1280 | 3,923 | 86.87 | 79.59 | 127.21 | 12 | **13** | 18.68 |

### 5.3. Biểu đồ kiểm thử, Ma trận nghiệm thu (AT01–AT10) và Đánh giá hiệu năng

![Biểu đồ tổng hợp kiểm thử 53/53 PASS và bảng điểm chất lượng](assets/testing-profiling-chart.png)

*Hình 5.5: Tổng hợp kết quả kiểm thử tự động 53/53 PASS và các chỉ số chất lượng cốt lõi của hệ thống.*

| Mã | Kịch bản nghiệm thu toàn tuyến | Tiêu chí chấp nhận | Kết quả |
|:---:|---|---|:---:|
| **AT01** | Khách mở Chợ, xem chi tiết, bấm thêm giỏ | Mở sheet mời đăng nhập đúng ngữ cảnh | **PASS** |
| **AT02** | Seller đăng tin mới → Admin phê duyệt | Chuyển `PENDING_REVIEW` → `AVAILABLE` công khai trên Chợ | **PASS** |
| **AT03** | Buyer nạp tiền ví → Admin duyệt | Tạo `PENDING`, chỉ cộng số dư sau khi duyệt | **PASS** |
| **AT04** | Checkout giỏ 2 sản phẩm | Tạo 2 đơn độc lập, khóa đúng tổng tiền + phí | **PASS** |
| **AT05** | Tài khoản ngoài đơn gọi API chi tiết/chat/STOMP | Bị chặn `403 Forbidden` và từ chối subscribe | **PASS** |
| **AT06** | Seller gửi 2 mẻ video AI thành công | Tổng đếm bằng tổng các mẻ `SUCCESS` | **PASS** |
| **AT07** | Một mẻ video bị lỗi (URL hỏng/timeout) | Đánh dấu `FAILED`, không cộng vào tổng | **PASS** |
| **AT08** | AI Service gửi callback về Core Backend | Xác thực `X-Internal-Secret`, lưu ảnh + SHA-256 | **PASS** |
| **AT09** | Buyer xác nhận ≤ 10% → Admin duyệt chi | Cộng đúng tiền Seller, ghi phí AI vào Treasury | **PASS** |
| **AT10** | Mất mạng → đọc SQLite & sửa giỏ → bật mạng lại | Tự động đồng bộ nền theo Last-Write-Wins | **PASS** |

- **Hiệu năng UI:** Ứng dụng Flutter duy trì tốc độ khung hình **58–60 FPS** khi cuộn danh sách Chợ, chuyển tab `StatefulShellRoute` và xem chi tiết đơn hàng nhờ tách biệt luồng mạng/AI và tối ưu widget rebuild qua `Provider`.
- **Đóng gói phát hành:** Bản cài đặt Android đã được biên dịch AOT ở chế độ Release (tree-shaking icon giảm >98% dung lượng font) và ký số bằng keystore `aquatrade-release.jks` (RSA 2048-bit).

---

## CHƯƠNG 6. KẾT LUẬN, BÀI HỌC KINH NGHIỆM VÀ HƯỚNG PHÁT TRIỂN

### 6.1. Kết luận

Đồ án **AquaTrade AI** đã hoàn thành trọn vẹn mục tiêu xây dựng một nền tảng giao dịch con giống thủy sản đa nền tảng tích hợp AI kiểm đếm, ví ký quỹ và cập nhật thời gian thực. Sự kết hợp giữa ứng dụng di động **Flutter** (Clean Architecture + Offline-First SQLite), **Spring Boot Core**, **FastAPI YOLOv8n-seg** và **Realtime STOMP Gateway** chứng minh tính khả thi cao trong việc số hóa và minh bạch hóa giao dịch nông nghiệp – thủy sản.

### 6.2. Bài học kinh nghiệm

1. **Tính nhất quán hợp đồng dữ liệu (API Contract) là yếu tố sống còn:** Đồng bộ công thức phí, định dạng token và mã trạng thái giữa Flutter, React và Spring Boot giúp loại bỏ các sai lệch hiển thị tài chính.
2. **Phân tách dịch vụ cần đi kèm kiểm soát biên:** Mỗi ranh giới giao tiếp (Client → Core, AI → Core, Client → Realtime) đều phải có xác thực, kiểm tra quyền sở hữu và cơ chế khôi phục trạng thái (`afterCommit`, REST reconciliation).
3. **Đo thực nghiệm quan trọng hơn lý thuyết:** Việc trực tiếp đo latency, RAM và kiểm chứng ảnh nhận diện trên 5 video thật giúp đánh giá đúng hiệu năng hệ thống và tối ưu tham số Smart Stop.

### 6.3. Hướng phát triển tiếp theo

- Tích hợp cổng thanh toán ngân hàng/VietQR thật cho luồng nạp – rút ví và tự động đối soát sao kê.
- Mở rộng bộ dữ liệu huấn luyện đa loài (tôm thẻ chân trắng, cá tra, cá rô phi, cá lóc) kèm hiệu chuẩn thước đo camera (px/cm) để nâng cao độ chính xác ước tính sinh khối.
- Triển khai hạ tầng containerized (Docker Compose / Kubernetes) với GPU inference (ONNX Runtime / TensorRT) để phục vụ hàng trăm phiên kiểm đếm đồng thời.

---

## PHỤ LỤC A. HƯỚNG DẪN TRIỂN KHAI VÀ VẬN HÀNH HỆ THỐNG

| Thành phần | Địa chỉ truy cập cục bộ | Lệnh khởi chạy nhanh |
|---|---|---|
| **Core Backend** | `http://localhost:8080/api/v1` | `.\scripts\start-local.ps1 core` |
| **Realtime Gateway** | `ws://localhost:8090/ws` | `.\scripts\start-local.ps1 realtime` |
| **AI Service** | `http://localhost:8000` | `.\scripts\start-local.ps1 ai` |
| **Web Portal (React)** | `http://localhost:3000` | `.\scripts\start-local.ps1 web` |
| **Flutter Mobile App** | Android thật (USB) / Emulator | Cài `aquatrade-v1.0.0-release.apk` + `adb reverse tcp:8080 tcp:8080` & `tcp:8090 tcp:8090` (hoặc `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1`) |
| **PostgreSQL / Redis** | `localhost:5432` (`aquatrade_db`) / `localhost:6379` | Bật dịch vụ hệ thống trước khi chạy 4 tiến trình trên |

---

## PHỤ LỤC B. KỊCH BẢN VIDEO DEMO, ĐỀ CƯƠNG SLIDE VÀ GIẢI TRÌNH LỰA CHỌN KỸ THUẬT

### B.1. Kịch bản Video Demo HD thực tế (`AquaTrade_AI_Master_Demo_40Fish_2Batch.mp4` — 4 phút 11 giây)

| Thời lượng | Thao tác trình diễn thực tế | Điểm nhấn kỹ thuật đã kiểm chứng |
|---|---|---|
| `0:00 – 0:50` | **Màn 1:** Seller đăng lô `Ca Tra Giong VKU` (`1.000 con`, `2.000đ/con`, `PENDING_REVIEW`) → Cảm trên Web Admin (`:3000`) duyệt sang `AVAILABLE` | Kiểm duyệt đầu vào hai chiều Android ↔ Web Admin (Chợ tăng `6 → 7 Live`) |
| `0:50 – 1:01` | **Màn 2:** Chế độ Khách (`Xin chào, Khách`) mở Chợ thấy ngay `Ca Tra Giong VKU` → bấm `THÊM VÀO GIỎ` | Trải nghiệm Guest Mode tự do + kích hoạt `AuthGate` giữ nguyên ngữ cảnh |
| `1:01 – 1:35` | **Màn 3:** Buyer đăng nhập → đặt đúng **`40 con`** → Checkout bằng Ví AquaTrade → tạo đơn `#92f5c564` | Khóa Escrow nguyên tử **`155.000đ`** (`80k hàng + 50k ship + 25k AI`), `BigDecimal` + `@Version` |
| `1:35 – 2:46` | **Màn 4:** Seller quét AI bất đồng bộ **2 mẻ liên tiếp**: Mẻ 1 (`1.mp4` → `27 con`, `67% NEEDS_MORE`) + Mẻ 2 (`fisshAiForLife2.mp4` → `+9 con`) + chiếu Log AI sống `:8000` | YOLOv8n-seg Smart Stop 10s, cộng dồn **`36/40 con (90% ACCEPTABLE)`**, 2 ảnh bounding box Cloudinary + 2 mã `SHA-256` |
| `2:46 – 3:11` | **Màn 5:** Seller giao hàng (`DELIVERED`) → Buyer xem 2 mẻ AI, gửi **Chat Realtime** → bấm `Xác nhận đã nhận đủ hàng` | Redis Pub/Sub → STOMP `:8090`, đối soát 2 chiều tùy chọn, chuyển `READY_TO_PAYOUT` |
| `3:11 – 3:48` | **Màn 6:** Web Admin bấm **`GIẢI NGÂN NGAY`** (`HTTP 200`) → Kiểm tra sổ cái Ví Buyer & Ví Seller trên Android | Kế toán kép 3 bên khớp từng đồng: Buyer `±155k`, Seller `+80k / -4k (5%) / +76k`, Doanh thu Admin `+29k` (`110.5k → 139.5k`) |
| `3:48 – 4:11` | **Màn 7 & 8:** Bật **Chế độ Máy bay ✈️** mở Chợ đọc mượt từ SQLite Cache → Tổng kết 53/53 PASS | Chứng minh Offline-First không crash và bộ chỉ số kiểm thử toàn hệ thống |

### B.2. Đề cương bộ Slide thuyết trình bảo vệ (12 trang)

Bộ slide hoàn chỉnh đã được xuất tại `docs/capstone-reports/AquaTrade_AI_Defense_Slides.pptx` (12 slides):
1. Trang bìa đề tài & Thông tin Nhóm Đom Đóm
2. Bài toán thực tiễn & Nỗi đau thị trường cá giống
3. Giải pháp tổng thể & Giá trị cốt lõi của AquaTrade AI
4. Thiết kế UI/UX & 30 màn hình Figma Prototype
5. Kiến trúc hệ thống SOA (5 thành phần)
6. Clean Architecture 3 tầng trên Flutter & Offline-First Sync
7. Cơ sở dữ liệu PostgreSQL (Full ERD 12 thực thể) & Bảo mật
8. Dòng tiền ký quỹ (Escrow) & Vòng đời đơn hàng
9. Pipeline AI YOLOv8n-seg đa mẻ & Bằng chứng số SHA-256
10. Kết quả Benchmark AI thực nghiệm (5 video, p50 70.67 ms, ảnh nhận diện thật)
11. Kết quả kiểm thử tự động (53/53 PASS) & Đóng gói Release APK
12. Demo trực tiếp, Kết luận & Hướng phát triển

### B.3. Giải trình các lựa chọn kiến trúc trọng tâm (Technical Design Decisions)

- **Lựa chọn 1 — Suy luận AI phía máy chủ (`YOLOv8n-seg`) thay cho On-Device ML Kit:**  
  Bài toán đếm cá giống phục vụ ký quỹ (Escrow) yêu cầu mô hình phân đoạn cá thể chuyên biệt (`YOLOv8n-seg` tự huấn luyện cho kích thước nhỏ, mật độ chồng lấn cao) mà các mô hình tổng quát của ML Kit chưa đáp ứng. Đồng thời, chạy suy luận tại dịch vụ `ai-service` giúp bảo đảm tính khách quan chống can thiệp kết quả từ phía thiết bị người dùng, gắn kèm ảnh bounding box Cloudinary và mã băm toàn vẹn SHA-256.
- **Lựa chọn 2 — Chiến lược giải quyết xung đột ngoại tuyến hai tầng (Dual-Tier Conflict Resolution):**  
  Hệ thống tách bạch hai nhóm dữ liệu: áp dụng *Last-Write-Wins (Timestamp Priority)* cho dữ liệu phi tài chính (giỏ hàng, danh sách yêu thích, tùy chọn hiển thị) để tối ưu trải nghiệm ngoại tuyến, và áp dụng tuyệt đối *Server-Authoritative + `@Version` Optimistic Locking* cho ví nội bộ, Escrow và tồn kho nhằm loại bỏ hoàn toàn rủi ro chi tiêu kép (double-spending).
- **Lựa chọn 3 — Chốt số đếm bằng Phân vị thứ 95 (P95) kết hợp Smart Stop thay cho trung bình cộng:**  
  Trong video thực tế, cá giống bơi che khuất nhau ở nhiều khung hình làm số lượng phát hiện tụt thấp; lấy phân vị thứ 95 (`N̂ = int(P₉₅({cₜ | cₜ > 0}))`) vừa loại bỏ ảnh hưởng của các khung hình bị che khuất, vừa hạn chế nhiễu đột biến từ một khung hình đơn lẻ, trong khi cơ chế Smart Stop (ổn định 10 giây) giúp rút ngắn đáng kể thời gian xử lý mỗi mẻ.

---

## PHỤ LỤC C. DANH MỤC SẢN PHẨM BÀN GIAO BẢO VỆ CUỐI KỲ

| # | Hạng mục bàn giao theo yêu cầu học phần | Trạng thái | Đường dẫn / Minh chứng |
|:---:|---|:---:|---|
| 1 | **Báo cáo kỹ thuật tổng hợp (PDF, 25–40 trang)** + Bộ 4 báo cáo mốc | **Hoàn tất** | `output/pdf/Capstone-Report-1..4.pdf` |
| 2 | **Slide thuyết trình bảo vệ (12 slides)** | **Hoàn tất** | `docs/capstone-reports/AquaTrade_AI_Defense_Slides.pptx` |
| 3 | **Production-Signed Release Binary (APK đã ký số)** | **Hoàn tất** | `output/release/aquatrade-v1.0.0-release.apk` (60.11 MB, SHA-256: `A8315838...F37AED4`) |
| 4 | **Clean GitHub Code Repository (`main` branch)** | **Hoàn tất** | [github.com/CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade) |
| 5 | **Video Demo HD (4 phút 11 giây) Android + Web Admin + AI** | **Hoàn tất** | [Google Drive — Video Demo AquaTrade AI](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link) |

---

## PHỤ LỤC D. DANH MỤC ĐỐI CHIẾU MÃ NGUỒN VÀ TÀI LIỆU THAM KHẢO

### D.1. Danh mục mã nguồn và minh chứng kiểm định

| Mã | Đường dẫn tương đối trong Repository | Nội dung kiểm chứng |
|:---:|---|---|
| **S01** | `flutter/aquatrade_app/lib/main.dart` | Khởi tạo MultiProvider, Repository và GoRouter |
| **S02** | `flutter/aquatrade_app/lib/core/router/app_router.dart` | Điều hướng StatefulShellRoute 4 tab và AuthGate |
| **S03** | `flutter/aquatrade_app/lib/data/services/remote/api_service.dart` | Dio client, JWT Interceptor và hàng đợi Refresh Token |
| **S04** | `flutter/aquatrade_app/lib/data/services/local/local_service.dart` | SQLite cache cục bộ và phân vùng theo tài khoản |
| **S05** | `flutter/aquatrade_app/test/` | 13/13 ca kiểm thử Flutter Router & Widget PASS |
| **S06** | `core-backend/.../service/impl/OrderServiceImpl.java` | Checkout đa đơn, Escrow, đối soát 10%, AI đa mẻ, Payout |
| **S07** | `core-backend/.../service/impl/WalletServiceImpl.java` | Ví nội bộ, nạp/rút tiền và sổ cái giao dịch |
| **S08** | `core-backend/.../config/SecurityConfig.java` | Spring Security Stateless JWT và RBAC |
| **S09** | `core-backend/.../realtime/RealtimeEventPublisher.java` | Phát sự kiện Redis Pub/Sub sau `afterCommit` |
| **S10** | `core-backend/src/test/` | 30/30 ca kiểm thử JUnit 5 + Spring Boot PASS |
| **S11** | `realtime-service/src/main/java/com/aquatrade/realtime/` | STOMP Gateway, EventRouter và Topic Authorization |
| **S12** | `ai-service/api_server.py`, `src/core/fish_counter.py` | FastAPI, YOLOv8n-seg (`best.pt`), P95, Biomass, FAI, SHA-256 |
| **S13** | `docs/capstone-reports/evidence/ai-benchmark-results.json` | Dữ liệu Benchmark 5 video thật (p50 `70.67 ms`, RAM `+19.37 MB`) |
| **S14** | `output/release/aquatrade-v1.0.0-release.apk` | Production-Signed Release APK (`60.11 MB`, RSA 2048-bit) |
| **S15** | `docs/capstone-reports/AquaTrade_AI_Defense_Slides.pptx` | Bộ Slide thuyết trình bảo vệ cuối kỳ (12 trang) |

### D.2. Tài liệu tham khảo chính thức

1. **Flutter Team.** *Guide to App Architecture & Offline-First Data.* https://docs.flutter.dev/app-architecture/guide
2. **Spring Security Reference.** *Method Security & Stateless JWT Authentication.* https://docs.spring.io/spring-security/reference/
3. **Ultralytics.** *YOLOv8 Instance Segmentation Documentation.* https://docs.ultralytics.com/tasks/segment/
4. **Redis Documentation.** *Redis Pub/Sub Messaging.* https://redis.io/docs/latest/develop/pubsub/
5. **PostgreSQL Documentation.** *Concurrency Control & MVCC.* https://www.postgresql.org/docs/current/mvcc.html
