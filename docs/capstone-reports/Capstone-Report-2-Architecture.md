# BÁO CÁO 02: KIẾN TRÚC CHI TIẾT VÀ TRIỂN KHAI CHỨC NĂNG CỐT LÕI

**AQUATRADE AI**  
**Nền tảng giao dịch cá giống đa nền tảng tích hợp kiểm đếm bằng trí tuệ nhân tạo**  
*AquaTrade AI: A Cross-Platform Aquaculture Fingerling Trading Platform with AI-Powered Counting*

| Thông tin học phần | Nội dung |
|---|---|
| Học phần | Phát triển ứng dụng di động đa nền tảng (Cross-Platform Mobile App Development) |
| Lớp học phần | Phát triển ứng dụng di động đa nền tảng (9) |
| Học kỳ | Học kỳ 1, năm học 2026–2027 • Mốc bàn giao: Tuần 8 |
| Nhóm thực hiện | **Nhóm Đom Đóm** |
| Giảng viên hướng dẫn | **TS. Nguyễn Thanh Tuấn** |
| Thành viên 1 | Nguyễn Thái Sơn — `23IT.EB086` — Phụ trách AI Service (33.3%) |
| Thành viên 2 | Lê Văn Cảm — `23IT.B016` — Phụ trách Backend & Realtime (33.4%) |
| Thành viên 3 | Phạm Mai Gia Huy — `23IT.B081` — Phụ trách Frontend & Mobile Flutter (33.3%) |

- **GitHub Repository & Tag M2:** [github.com/CamLeVan/AquaTrade/tree/milestone-2](https://github.com/CamLeVan/AquaTrade/tree/milestone-2)
- **Figma Prototype:** [AquaTrade UI/UX Design](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade?node-id=0-1)
- **Video Demo Milestone 2 (2–3 phút):** [Thư mục Video Demo AquaTrade AI (Google Drive)](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link)

---

## Tóm tắt

Báo cáo 02 trình bày chi tiết kiến trúc hệ thống **AquaTrade AI**, việc áp dụng **Clean Architecture 3 tầng** trong ứng dụng di động Flutter, mô hình dữ liệu quan hệ **12 thực thể trên PostgreSQL**, cơ chế bảo mật và cô lập dữ liệu người dùng, cùng tiến độ hoàn thiện toàn bộ các luồng nghiệp vụ cốt lõi tại mốc Milestone 2 (Xác thực, Chợ, Giỏ hàng, Thanh toán ký quỹ, Kiểm đếm AI đa mẻ và Cập nhật Realtime).

---

## 1. Kiến trúc tổng thể và triển khai Clean Architecture

### 1.1. Kiến trúc hệ thống hướng dịch vụ (SOA)

Hệ thống được tổ chức theo mô hình hướng dịch vụ gồm 5 thành phần phối hợp chặt chẽ:

| Thành phần | Công nghệ triển khai | Cổng | Vai trò cốt lõi |
|---|---|:---:|---|
| **Mobile App** | Flutter 3.x, Dart, Provider, GoRouter, Dio, SQLite, STOMP | Client | Ứng dụng di động đa nền tảng cho Buyer, Seller và Admin |
| **Web Portal** | React 19, React Router 7, Axios, STOMP, Tailwind CSS | `3000` | Giao diện web giao dịch và bảng điều khiển quản trị |
| **Core Backend** | Java 21, Spring Boot 3.1.5, Spring Security, JPA, PostgreSQL | `8080` | Trung tâm xử lý nghiệp vụ, ví ký quỹ Escrow, kiểm soát quyền và lưu trữ chính |
| **AI Service** | Python 3.10, FastAPI, Ultralytics YOLOv8-seg, OpenCV, Celery | `8000` | Tiếp nhận video đa mẻ, suy luận đếm cá, tính sinh khối/FAI, xuất ảnh bằng chứng SHA-256 |
| **Realtime Gateway** | Java 21, Spring Boot 3.3.6, Redis Pub/Sub, WebSocket/STOMP | `8090` | Tiêu thụ sự kiện từ Redis (`aquatrade.events`) và đẩy thông báo thời gian thực tới client |

![Kiến trúc hệ thống AquaTrade AI](assets/system-architecture.png)

*Hình 2.1: Sơ đồ kiến trúc tổng thể và luồng giao tiếp giữa các dịch vụ trong AquaTrade AI.*

### 1.2. Triển khai Clean Architecture 3 tầng trên ứng dụng Flutter

Ứng dụng Flutter (`flutter/aquatrade_app/lib/`) đã được triển khai theo mô hình **Clean Architecture 3 tầng** với luồng phụ thuộc một chiều nghiêm ngặt (*Presentation → Domain → Data*), giúp tách biệt hoàn toàn giao diện khỏi chi tiết hạ tầng mạng và lưu trữ:

![Kiến trúc Clean Architecture 3 tầng của Flutter](assets/clean-architecture-3layer.png)

*Hình 2.2: Tổ chức 3 tầng Presentation – Domain – Data cùng bộ máy Offline-First trên ứng dụng Flutter.*

1. **Presentation Layer (`lib/features/`, `lib/providers/`, `lib/core/router/`):**
   - Chia thành 13 phân hệ độc lập (`auth`, `market`, `cart`, `checkout`, `orders`, `ai_scan`, `chat`, `wallet`, `seller_onboarding`, `admin`, `account`, `dashboard`, `shell`).
   - Sử dụng `GoRouter` kết hợp `StatefulShellRoute.indexedStack` (4 tab chính) và `AuthGateView` cho phép khách khám phá tự do trước khi đăng nhập.
   - 10 `ChangeNotifier` Providers (`AuthProvider`, `ListingProvider`, `OrderProvider`, `CartProvider`, `WalletProvider`, `ChatProvider`, `DashboardProvider`, `PostProvider`, `KycProvider`, `AiProvider`) quản lý trạng thái tải/lỗi/rỗng và phát thông báo cập nhật giao diện.
2. **Domain Layer (`lib/domain/`):**
   - Định nghĩa các **Entities** nghiệp vụ chuẩn (`User`, `Listing`, `Order`, `DigitalProof`, `Transaction`, `CartItem`, `ChatMessage`).
   - Định nghĩa các **Repository Interfaces** (`IAuthRepository`, `IListingRepository`, `IOrderRepository`, `ICartRepository`, `IWalletRepository`) để đảo ngược sự phụ thuộc (Dependency Inversion).
   - Triển khai các **Use Cases / Interactors** cho các luồng quan trọng: `CheckoutCartUseCase`, `StartAiVerificationUseCase`, `ConfirmReconciliationUseCase` và `SyncOfflineQueueUseCase`.
3. **Data Layer (`lib/data/repositories/`, `lib/data/services/`):**
   - **Repository Implementations:** Hiện thực hóa các interface từ tầng Domain, điều phối linh hoạt giữa nguồn Remote và Local.
   - **Remote Data Source:** `ApiService` (Dio) tích hợp JWT Interceptor + hàng đợi làm mới token tự động khi gặp lỗi 401; `CloudinaryService` tải video/ảnh trực tiếp có chữ ký số; `StompClient` nhận sự kiện Realtime.
   - **Local Data Source:** `LocalService` (SQLite `sqflite` + `sqflite_common_ffi` trên Desktop) quản lý bảng cache (`listings`, `orders` phân tách theo `userId`, `posts`) và bảng hàng đợi đồng bộ ngoại tuyến (`sync_queue`); `FlutterSecureStorage` bảo vệ Access/Refresh Token.

---

## 2. Cơ sở dữ liệu (ERD) và Chính sách bảo mật

### 2.1. Sơ đồ thực thể quan hệ đầy đủ (Full ERD — 12 thực thể PostgreSQL)

Toàn bộ dữ liệu nghiệp vụ được lưu trữ trên PostgreSQL (`aquatrade_db`) với khóa chính **UUID** xuyên suốt, kiểu `BigDecimal(15,2)` cho mọi trường tiền tệ và khóa lạc quan **`@Version` (Optimistic Locking)** trên các thực thể nhạy cảm đồng thời (`users`, `listings`, `orders`, `disputes`):

![Sơ đồ ERD đầy đủ 12 thực thể của AquaTrade AI](assets/domain-erd-full.png)

*Hình 2.3: Sơ đồ thực thể quan hệ (ERD) đầy đủ 12 bảng trong cơ sở dữ liệu PostgreSQL của AquaTrade AI.*

| Thực thể | Các trường & ràng buộc trọng yếu | Vai trò nghiệp vụ |
|---|---|---|
| `users` | `id (UUID PK)`, `email (UK)`, `password_hash`, `role`, `status`, `wallet_balance (DECIMAL)`, `@Version` | Quản lý danh tính, phân quyền RBAC và số dư ví nội bộ |
| `refresh_tokens` | `id (UUID PK)`, `user_id (FK)`, `token (UK)`, `expiry_date` | Xoay vòng phiên đăng nhập an toàn |
| `listings` | `id (UUID PK)`, `seller_id (FK)`, `species`, `price_per_fish`, `available_quantity`, `status`, `@Version` | Lưu thông tin lô cá giống và kiểm soát tồn kho đồng thời |
| `listing_images` | `id (UUID PK)`, `listing_id (FK)`, `image_url`, `is_thumbnail` | Danh sách ảnh sản phẩm của từng tin đăng |
| `orders` | `id (UUID PK)`, `buyer_id (FK)`, `listing_id (FK)`, `unit_price_at_purchase`, `final_quantity`, `total_price`, `status`, `@Version` | Lưu đơn giao dịch, chụp cứng đơn giá tại thời điểm đặt |
| `digital_proofs` | `id (UUID PK)`, `order_id (FK)`, `proof_role`, `batch_index`, `video_url`, `ai_image_url`, `ai_fish_count`, `health_score`, `proof_hash`, `status` | Bằng chứng kiểm đếm AI theo từng mẻ và vai trò Buyer/Seller |
| `transactions` | `id (UUID PK)`, `user_id (FK)`, `order_id (FK)`, `amount`, `post_balance`, `type`, `status` | Sổ cái bất biến ghi nhận mọi biến động ví (Nạp, Rút, Ký quỹ, Giải ngân, Hoàn tiền) |
| `system_treasury` | `id (BIGINT PK)`, `total_revenue (DECIMAL)` | Ghi nhận doanh thu phí AI và phí nền tảng |
| `chat_messages` | `id (UUID PK)`, `order_id (FK)`, `sender_id (FK)`, `content`, `offer_price`, `offer_status` | Hội thoại và thương lượng giá gắn theo từng đơn hàng |
| `disputes` | `id (UUID PK)`, `order_id (FK)`, `complainer_id (FK)`, `status`, `resolution_note`, `@Version` | Quản lý hồ sơ khiếu nại và kết quả phân xử của Admin |
| `reviews` | `id (UUID PK)`, `order_id (FK)`, `reviewer_id (FK)`, `rating (1..5)`, `comment` | Đánh giá chất lượng sau khi đơn hàng hoàn tất |
| `cms_posts` | `id (UUID PK)`, `author_id (FK)`, `title`, `category`, `status`, `view_count` | Tin tức thị trường và hướng dẫn kỹ thuật nuôi trồng |

### 2.2. Chính sách bảo mật và cô lập dữ liệu (Security & Data Isolation)

Do hệ thống vận hành trên Custom Backend (Spring Boot + PostgreSQL) thay vì BaaS, chính sách cô lập dữ liệu người dùng (tương đương Row-Level Security) đã được triển khai chặt chẽ ở tầng ứng dụng và tầng giao vận:

1. **Xác thực & Chống lạm quyền (Authentication & RBAC):**
   - Mật khẩu băm bằng **BCrypt**; xác thực Stateless **JWT** kèm xoay vòng `RefreshToken`.
   - Chặn đăng ký gán quyền `ADMIN` (chống Mass Assignment) và kiểm tra `user.status == ACTIVE` trước khi cấp token.
   - Áp dụng `@EnableMethodSecurity` và `@PreAuthorize` phân tách rạch ròi quyền `BUYER`, `SELLER`, `ADMIN`.
2. **Cô lập dữ liệu theo chủ sở hữu (Row-Level Ownership Isolation):**
   - Mọi thao tác đọc/cập nhật đơn hàng (`GET /orders/{id}`, `start-ai`, `confirm`, `complete`), đọc/gửi tin nhắn (`ChatController`) và tải tệp media đều kiểm tra bắt buộc người gọi phải là **Buyer của đơn, Seller sở hữu listing hoặc Admin**.
   - Tầng **Realtime STOMP Gateway** kích hoạt `StompAuthChannelInterceptor` + `TopicAuthorizationService`: kiểm tra JWT khi `CONNECT` và xác minh quyền truy cập đơn qua Core Backend trước khi cho phép `SUBSCRIBE` vào `/topic/orders/{orderId}` hoặc `/topic/users/{userId}/notifications`.
3. **Bảo vệ giao dịch tài chính & Kênh nội bộ:**
   - Giao tiếp giữa `core-backend` ↔ `ai-service` và `realtime-service` được bảo vệ bằng header `X-Internal-Secret` cấu hình qua biến môi trường `INTERNAL_API_KEY` (kèm giá trị mặc định cục bộ khi chạy thử nghiệm).
   - Cơ chế hủy đơn (`cancelOrder`) chỉ hoàn tiền đối với đơn đã khóa ký quỹ (`ESCROW_LOCKED` trở lên) và đồng thời hoàn trả số lượng tồn kho `availableQuantity` về bảng `listings`, ngăn chặn tuyệt đối lỗi hoàn tiền sai trạng thái.
   - Cơ chế phát sự kiện Realtime đăng ký qua `TransactionSynchronizationManager.afterCommit()` bảo đảm không bao giờ đẩy thông báo thành công nếu giao dịch cơ sở dữ liệu bị rollback.

---

## 3. Hợp đồng API và Luồng nghiệp vụ cốt lõi

### 3.1. Các nhóm API trọng tâm đã triển khai

| Phương thức & Endpoint | Quyền truy cập | Chức năng |
|---|---|---|
| `POST /api/v1/auth/register`, `/login`, `/refresh`, `/logout` | Công khai / Authenticated | Đăng ký, đăng nhập, xoay vòng Refresh Token, đăng xuất |
| `GET /api/v1/listings`, `GET /api/v1/listings/{id}` | Công khai | Tìm kiếm, lọc theo loài/tỉnh và xem chi tiết lô cá |
| `POST /api/v1/orders`, `POST /api/v1/orders/checkout-cart` | Buyer | Tạo đơn lẻ hoặc checkout nhiều sản phẩm (1 listing = 1 Order) |
| `GET /api/v1/orders/my`, `/seller`, `/{id}` | Buyer / Seller / Admin | Tra cứu danh sách và chi tiết đơn theo quyền sở hữu |
| `POST /api/v1/orders/{id}/lock-escrow`, `/cancel` | Buyer | Khóa ký quỹ hoặc hủy đơn (hoàn tiền đúng trạng thái & hoàn tồn kho) |
| `POST /api/v1/orders/{id}/start-ai` | Buyer / Seller thuộc đơn | Khởi tạo `DigitalProof` theo mẻ và gửi tác vụ bất đồng bộ sang AI Service |
| `POST /api/v1/orders/{id}/confirm`, `/complete` | Buyer | Đối soát số đếm hai chiều (ngưỡng 10%) và xác nhận nhận hàng |
| `POST /api/v1/orders/{id}/approve-payout` | Admin | Duyệt giải ngân tiền hàng cho Seller và ghi nhận phí AI về `SystemTreasury` |
| `GET/POST /api/v1/users/me/wallet`, `/top-up`, `/withdraw` | Authenticated | Xem số dư/sổ cái, gửi yêu cầu nạp tiền và rút tiền |
| `GET /api/v1/media/upload-signature` | Authenticated | Cấp chữ ký upload video/ảnh trực tiếp lên Cloudinary |
| `POST /api/v1/internal/orders/{orderId}/proofs/{proofId}/ai-result` | Internal Secret | Webhook tiếp nhận kết quả đếm cá, ảnh AI và SHA-256 hash từ AI Service |
| `GET /api/v1/internal/realtime/orders/{orderId}/access` | Internal Secret | Xác minh quyền subscribe STOMP topic cho Realtime Gateway |
| `POST /ai/v1/jobs` (AI Service `:8000`) | Internal Secret | Tiếp nhận job đếm video bất đồng bộ qua Celery / Worker Thread |
| `WS /ws`, `/ws-sockjs` (Realtime `:8090`) | JWT + Topic Guard | Kết nối WebSocket/STOMP đẩy sự kiện đơn hàng, AI và chat |

### 3.2. Quy trình nghiệp vụ giao dịch & Đối soát AI đa mẻ

- **Công thức tính tổng đơn (đồng bộ giữa Flutter và Backend):**
  > **Tổng đơn** = (`unitPriceAtPurchase` × `finalQuantity`) + `50.000 đ` (phí vận chuyển) + `25.000 đ` (phí kiểm định AI)
- **Chu trình kiểm định AI đa mẻ:** Mỗi video người bán hoặc người mua tải lên tạo một bản ghi `DigitalProof` độc lập gắn cặp `(orderId, proofId, batchIndex)`. Backend chỉ cộng dồn các mẻ ở trạng thái `SUCCESS`, tính tiến độ và phân loại tự động theo ngưỡng sai lệch 10% (`NO_PROOF`, `MATCHED`, `ACCEPTABLE`, `NEEDS_MORE`, `NEEDS_REVIEW`).

![Pipeline xử lý kiểm định AI đa mẻ](assets/ai-pipeline.png)

*Hình 2.4: Luồng phối hợp bất đồng bộ giữa Mobile/Web, Core Backend, Cloudinary, AI Service và Realtime Gateway.*

---

## 4. Tiến độ Milestone 2 và Minh chứng bàn giao

| Hạng mục Milestone 2 | Trạng thái | Minh chứng triển khai |
|---|:---:|---|
| Clean Architecture 3 tầng trên Flutter (`Presentation / Domain / Data`) | **Hoàn thành** | Cấu trúc mã nguồn Flutter, 13 phân hệ, `GoRouter`, 10 `Provider` và tầng `Domain` |
| Core Backend Spring Boot + 12 thực thể PostgreSQL + Optimistic Locking | **Hoàn thành** | `core-backend/src/main/java/com/aquatrade/core/`, 30 ca JUnit PASS |
| Bảo mật JWT, RBAC, Ownership Guard và STOMP Auth | **Hoàn thành** | `SecurityConfig`, `OrderAccessService`, `InternalApiKeyFilter`, `TopicAuthorizationService` |
| Luồng Checkout ký quỹ (Escrow), Ví nội bộ & Duyệt chi trả | **Hoàn thành** | `OrderServiceImpl`, `WalletServiceImpl`, lịch sử sổ cái `Transaction` |
| Tích hợp AI kiểm đếm đa mẻ & Realtime Redis/STOMP | **Hoàn thành** | `ai-service` (`api_server.py`, `fish_counter.py`), `realtime-service` (`EventRouter`) |
| GitHub Repository & Tag M2 | **Hoàn thành** | [github.com/CamLeVan/AquaTrade/tree/milestone-2](https://github.com/CamLeVan/AquaTrade/tree/milestone-2) |
| Video Demo Milestone 2 (2–3 phút) | **Hoàn thành** | [Google Drive — Video Demo AquaTrade AI](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link) |
