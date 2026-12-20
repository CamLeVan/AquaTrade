# BÁO CÁO 2: KIẾN TRÚC VÀ CHỨC NĂNG CỐT LÕI


**AQUATRADE AI**  
**Nền tảng giao dịch cá giống đa nền tảng tích hợp kiểm đếm bằng trí tuệ nhân tạo**  
**Cross-platform Fingerling Trading Platform with AI-assisted Counting**

| Thông tin học phần | Nội dung |
|---|---|
| Học phần | Phát triển ứng dụng di động đa nền tảng |
| Học kỳ | Học kỳ 1, năm học 2026-2027, theo biểu mẫu |
| Nhóm | Đom đóm |
| Giảng viên hướng dẫn | TS. Nguyễn Thanh Tuấn |
| Thành viên - AI Service | Nguyễn Thái Sơn - 23IT.EB086 |
| Thành viên - Backend | Lê Văn Cảm - 23IT.B016 |
| Thành viên - Frontend | Phạm Mai Gia Huy - 23IT.B081 |
| Lớp học phần | Phát triển ứng dụng di động đa nền tảng (9) |

**Thiết kế Figma:** [AquaTrade](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade).  
**GitHub do nhóm cung cấp:** [CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade).  
**Video demo:** [Thư mục video AquaTrade AI trên Google Drive](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link).

**Phạm vi:** Hoàn thiện theo sản phẩm và mã nguồn đang có, bao gồm cấu hình localhost chưa commit. Mốc học phần là khuôn nội dung, không phải biên bản xác nhận đã nộp ở tuần tương ứng. Figma/GitHub do nhóm cung cấp; nội dung Figma chưa được truy xuất để kiểm chứng độ khớp từng màn. Snapshot mã dùng đối chiếu nằm trong workspace AQUATRADE_AI, remote hiện tại khác URL GitHub chính thức nhóm vừa cung cấp.

## Tóm tắt

AquaTrade AI tổ chức nghiệp vụ giao dịch cá giống quanh ba đối tượng chính: người mua, người bán và quản trị viên. Ứng dụng Flutter cung cấp trải nghiệm di động; React bổ sung kênh web và giao diện quản trị. Nghiệp vụ chính được tập trung trong Spring Boot Core Backend; FastAPI thực hiện xử lý thị giác máy tính, còn một dịch vụ Spring Boot riêng chuyển sự kiện Redis sang WebSocket/STOMP. PostgreSQL là nơi lưu dữ liệu giao dịch chính thức. Cloudinary được sử dụng cho ảnh và video phục vụ kiểm định.

Thiết kế hiện tại là hệ thống hướng dịch vụ, không phải tập hợp microservice độc lập hoàn toàn: đơn hàng, ví và quyền truy cập vẫn do Core quyết định. Báo cáo phân biệt kiến trúc dự kiến với mã đã có, đặc biệt ở ba nội dung dễ bị hiểu sai: ứng dụng chưa triển khai đầy đủ Clean Architecture theo mô hình domain/use case độc lập; cơ sở dữ liệu chưa có bằng chứng sử dụng Row-Level Security; bộ nhớ cục bộ là cache có chọn lọc, không phải bộ máy đồng bộ ngoại tuyến hoàn chỉnh.

## 1. Kiến trúc tổng thể

### 1.1. Các thành phần và trách nhiệm

| Thành phần | Công nghệ trong mã nguồn | Trách nhiệm |
|---|---|---|
| Mobile | Flutter, Dart, Provider, GoRouter, Dio | Màn hình giao dịch, trạng thái phiên, giỏ hàng, đơn hàng, AI và chat |
| Web | React 19, React Router, Axios, STOMP | Kênh mua bán và quản trị trên trình duyệt |
| Core | Java 21, Spring Boot 3.1.5, JPA, Spring Security | Quy tắc giao dịch, kiểm tra quyền, lưu trữ và tích hợp |
| AI | Python, FastAPI, YOLO, OpenCV | Chuẩn bị video, đếm cá, xuất kết quả và callback |
| Realtime | Java 21, Spring Boot 3.3.6, Redis, STOMP | Định tuyến sự kiện và phát thông báo tới client |
| Dữ liệu | PostgreSQL; SQLite tại client native | Dữ liệu nghiệp vụ chính thức và bản cache cục bộ |
| Media | Cloudinary | Lưu trữ và truy xuất ảnh/video qua Internet |

```mermaid
flowchart LR
    M[Flutter Mobile / Desktop] -->|REST + JWT| C[Core Backend :8080]
    W[React Web :3000] -->|REST + JWT| C
    C --> P[(PostgreSQL :5432)]
    M -->|Upload media| S[Cloudinary]
    W -->|Upload media| S
    C -->|Job HTTP| A[FastAPI AI :8000]
    A -->|Download video / Upload evidence| S
    A -->|Internal callback| C
    C -->|Publish after commit| R[(Redis :6379)]
    R --> G[Realtime Gateway :8090]
    G -->|WebSocket / STOMP| M
    G -->|WebSocket / STOMP| W
    G -->|Optional access check| C
```

Client không kết nối trực tiếp PostgreSQL. Redis không thay thế database; nó phục vụ truyền sự kiện có độ trễ thấp. AI xử lý phía máy chủ, do đó ứng dụng không đóng gói mô hình YOLO để suy luận trực tiếp trên điện thoại. Nếu mất kết nối tới backend hoặc Internet, không thể suy diễn rằng toàn bộ quy trình kiểm định vẫn thực hiện được.

### 1.2. Triển khai một máy

Bản demo cũ phân tán các dịch vụ qua Wi-Fi. Cấu hình hiện tại đưa các kết nối mặc định về `localhost`: Core 8080, AI 8000, Realtime 8090, React 3000, PostgreSQL 5432 và Redis 6379. Script `scripts/start-local.ps1` nhận một trong bốn lựa chọn `core`, `realtime`, `ai`, `web`; PostgreSQL và Redis phải được bật trước. Mỗi tiến trình có thể dừng riêng bằng Ctrl+C.

Việc gom về một máy thay đổi vị trí triển khai, không thay đổi ranh giới nghiệp vụ. Callback AI sử dụng địa chỉ Core cung cấp thay vì tự đổi sang IP LAN cũ. Flutter cho phép ghi đè API và WebSocket bằng `--dart-define`; trên Android Emulator phải dùng địa chỉ host `10.0.2.2` thay cho `localhost`. Cloudinary vẫn ở bên ngoài máy, nên cấu hình này không tương đương chế độ offline hoàn toàn.

## 2. Tổ chức các lớp và luồng dữ liệu Flutter

### 2.1. Presentation layer

Mã trong `lib/features/` chia theo miền chức năng: xác thực, chợ, giỏ hàng, checkout, đơn hàng, ví, chat, AI scan, onboarding người bán và tài khoản. Widget đảm nhiệm hiển thị, lấy dữ liệu từ Provider và phát hành động người dùng. `AppShell` sử dụng các nhánh điều hướng chính; `GoRouter` quản lý route tập trung và phản ứng theo trạng thái phiên.

`AuthProvider` có trạng thái phiên chưa xác định, đã đăng nhập hoặc chưa đăng nhập. Khi khởi động, ứng dụng khôi phục phiên trước khi đưa người dùng tới màn hình chính. Khách có thể xem các vùng công khai; những hành động cần tài khoản được chặn bằng AuthGate hoặc lời nhắc đăng nhập trong giao diện. Cơ chế này cải thiện trải nghiệm nhưng không thay thế kiểm tra quyền ở server.

### 2.2. State và repository

`lib/providers/` chứa các lớp `ChangeNotifier` như `AuthProvider`, `ListingProvider`, `OrderProvider`, `CartProvider`, `WalletProvider` và `ChatProvider`. Provider phối hợp gọi repository, quản lý trạng thái tải/lỗi và cập nhật widget qua `notifyListeners`.

`lib/data/repositories/` chứa repository cụ thể, sử dụng `ApiService` và khi cần `LocalService`. Ví dụ, `ListingRepository.getListings` gọi API theo tỉnh, loài cá hoặc seller, chuyển JSON thành model và cập nhật cache. `OrderRepository` tải đơn mua, đơn bán, chi tiết, gọi thanh toán, upload video và gửi yêu cầu AI. `ChatRepository` quản lý REST lịch sử và kết nối STOMP.

```mermaid
flowchart TD
    UI[Screen / Widget] --> PR[ChangeNotifier Provider]
    PR --> RE[Concrete Repository]
    RE --> API[Dio ApiService]
    RE --> DB[SQLite LocalService]
    API --> CORE[Core REST API]
    CORE --> API
    API --> RE
    RE --> PR
    PR --> UI
```

### 2.3. Mức độ áp dụng Clean Architecture

Ứng dụng có phân tách presentation và data tương đối rõ, nhưng chưa có một domain layer độc lập gồm use case và repository interface cho toàn bộ nghiệp vụ. Provider có thể phụ thuộc trực tiếp repository cụ thể; model API cũng tham gia các luồng hiển thị. Vì vậy, tên phù hợp là kiến trúc phân lớp theo tính năng, có định hướng Clean Architecture.

Ưu điểm là cấu trúc dễ theo dõi và phù hợp quy mô đồ án. Hạn chế là thay API hoặc viết unit test độc lập có thể cần mock lớp cụ thể. Lộ trình cải tiến là đưa những thao tác quan trọng như CheckoutCart, StartAiVerification và ConfirmReconciliation thành use case, sau đó đặt interface repository tại domain. Đây là hướng phát triển, không được trình bày như phần đã hoàn tất.

### 2.4. Cache và phiên đăng nhập

`LocalService` tạo SQLite gồm `listings`, `orders`, `posts`; trên web, getter database trả `null`. Các repository danh sách và đơn hàng mặc định `forceRefresh = true`, ưu tiên dữ liệu server để tránh tồn kho hoặc trạng thái cũ. Cache chỉ được đọc trong nhánh được yêu cầu tương ứng; chưa có hàng đợi thao tác ghi offline, lịch đồng bộ nền hay thuật toán giải quyết xung đột.

Token được lớp API phối hợp với `flutter_secure_storage`; xử lý hết phiên thông báo cho AuthProvider. Giỏ hàng cục bộ là dữ liệu hỗ trợ thao tác, còn số dư, số lượng có thể mua và kết quả thanh toán phải lấy quyết định cuối cùng từ Core. Không sử dụng giá hoặc tồn kho cache làm căn cứ tự động ghi nhận giao dịch thành công.

## 3. Mô hình dữ liệu

### 3.1. Các thực thể chính

| Thực thể | Các trường quan trọng | Ý nghĩa |
|---|---|---|
| User | email, passwordHash, role, verificationStatus, walletBalance, version | Danh tính, quyền và số dư nội bộ |
| Listing | seller, species, pricePerFish, estimatedQuantity, availableQuantity, status | Lô cá giống được chào bán |
| ListingImage | listing, thông tin ảnh | Nhiều ảnh cho một tin |
| Order | buyer, listing, unitPriceAtPurchase, finalQuantity, totalPrice, status, version | Giao dịch gắn với một tin đăng |
| DigitalProof | order, proofRole, batchIndex, videoUrl, aiFishCount, proofHash, status | Bằng chứng AI theo từng mẻ |
| Transaction | user, order, amount, postBalance, type, status | Lịch sử biến động và trạng thái xử lý |
| ChatMessage | order, sender, content, messageType, offerPrice | Hội thoại gắn với đơn hàng |
| Dispute | order, complainer, resolvedBy, status, resolutionNote, version | Hồ sơ tranh chấp trong mô hình dữ liệu |
| SystemTreasury | id, totalRevenue | Tổng doanh thu nền tảng nội bộ |

Các thực thể kế thừa `BaseObject` thường có UUID, `createdAt` và `updatedAt`. Giá trị tiền trên server dùng `BigDecimal`; đây là lựa chọn phù hợp hơn số thực nhị phân cho phép tính số dư. Giá mua được chụp tại thời điểm đặt hàng qua `unitPriceAtPurchase`, giúp tránh việc thay đổi giá tin đăng làm thay đổi hồi tố đơn cũ.

### 3.2. ERD rút gọn từ quan hệ JPA

```mermaid
erDiagram
    USERS ||--o{ LISTINGS : sells
    USERS ||--o{ ORDERS : buys
    LISTINGS ||--o{ LISTING_IMAGES : has
    LISTINGS ||--o{ ORDERS : referenced_by
    ORDERS ||--o{ DIGITAL_PROOFS : verified_by
    USERS ||--o{ TRANSACTIONS : owns
    ORDERS o|--o{ TRANSACTIONS : relates_to
    ORDERS ||--o{ CHAT_MESSAGES : contains
    USERS ||--o{ CHAT_MESSAGES : sends
    ORDERS ||--o| DISPUTES : has
    USERS ||--o{ DISPUTES : complains_or_resolves
    USERS {
        uuid id PK
        string email UK
        string role
        decimal wallet_balance
        int version
    }
    LISTINGS {
        uuid id PK
        uuid seller_id FK
        decimal price_per_fish
        int available_quantity
        string status
    }
    ORDERS {
        uuid id PK
        uuid buyer_id FK
        uuid listing_id FK
        decimal unit_price_at_purchase
        int final_quantity
        decimal total_price
        string status
        int version
    }
    DIGITAL_PROOFS {
        uuid id PK
        uuid order_id FK
        string proof_role
        int batch_index
        int ai_fish_count
        string proof_hash
        string status
    }
```

Sơ đồ rút gọn bỏ qua các bảng phụ như refresh token, bài viết và đánh giá để làm rõ giao dịch. Quan hệ Dispute phản ánh entity hiện có; không có nghĩa mọi endpoint khiếu nại đều tạo hồ sơ này. Mã hiện có cả đường cập nhật trạng thái/lý do trực tiếp trên Order và đường xử lý Dispute riêng; cần hợp nhất hợp đồng để giao diện và báo cáo quản trị luôn dùng cùng nguồn dữ liệu.

### 3.3. Toàn vẹn và đồng thời

`User`, `Order` và `Dispute` có `@Version` để phát hiện cập nhật đồng thời bằng optimistic locking. Tuy nhiên, `Listing` hiện chưa có trường `@Version`, dù một số chú thích checkout nói đến optimistic locking tồn kho. Vì vậy, báo cáo không khẳng định đã giải quyết hoàn toàn trường hợp hai người mua đặt cùng lô đồng thời. Cần kiểm thử và bổ sung khóa hoặc cập nhật tồn kho có điều kiện trước khi sử dụng thực tế.

Schema hiện do JPA cập nhật với `ddl-auto=update`, đồng thời có lớp sửa schema khi khởi động. `DatabaseSchemaFixer` xóa ràng buộc trạng thái đơn cũ để tránh enum không khớp. Giải pháp này thuận tiện cho demo nhưng khó quản lý lịch sử; hướng cải tiến là migration có phiên bản và tập ràng buộc rõ ràng.

## 4. API và chính sách truy cập

### 4.1. Hợp đồng API cốt lõi

Các đường dẫn trong bảng thuộc Core, trừ khi ghi rõ AI hoặc Realtime. Nhóm API thường bọc kết quả trong `ApiResponse`; UUID là định danh giao dịch xuyên dịch vụ.

| Phương thức và đường dẫn | Vai trò / mục đích |
|---|---|
| `POST /api/v1/auth/register`, `/login`, `/refresh` | Tạo tài khoản, đăng nhập, làm mới token |
| `GET /api/v1/listings` | Công khai: tìm tin đăng |
| `GET /api/v1/listings/{id}` | Công khai: chi tiết tin |
| `POST /api/v1/orders` | Buyer/Seller tạo đơn; không tự mua tin của mình |
| `POST /api/v1/orders/checkout-cart` | Tạo nhiều đơn từ giỏ; mỗi item là một Order |
| `GET /api/v1/orders/my`, `/seller` | Danh sách đơn theo người tham gia |
| `GET /api/v1/orders/{id}` | Chi tiết; service kiểm tra buyer/seller của đơn |
| `POST /api/v1/orders/{id}/lock-escrow` | Buyer xác nhận mua và giữ tiền |
| `POST /api/v1/orders/{id}/start-ai` | Buyer/Seller thuộc đơn yêu cầu kiểm đếm |
| `POST /api/v1/orders/{id}/confirm` | Buyer đối soát AI hai phía |
| `POST /api/v1/orders/{id}/complete` | Buyer xác nhận nhận hàng |
| `POST /api/v1/orders/{id}/approve-payout` | Admin duyệt chi trả |
| `PUT /api/v1/orders/{id}/status` | Seller sở hữu hoặc Admin cập nhật trạng thái |
| `GET /api/v1/media/upload-signature` | Client đã xác thực lấy thông tin ký upload |
| `POST /api/v1/internal/orders/{orderId}/proofs/{proofId}/ai-result` | Callback AI dùng khóa nội bộ |
| `GET /api/v1/internal/realtime/orders/{orderId}/access?userId=...` | Gateway hỏi quyền truy cập |
| `POST /ai/v1/jobs` tại AI | Nhận job phân tích video |
| `/ws`, `/ws-sockjs` tại Realtime | Điểm kết nối STOMP |

### 4.2. Xác thực và quyền sở hữu

Core sử dụng Spring Security stateless, JWT và BCrypt. API công khai gồm xác thực, một số GET tin đăng/bài viết và tài nguyên được cấu hình. Các đường `/api/v1/admin/**` yêu cầu ADMIN; annotation tại controller bổ sung quyền theo chức năng. Với đơn hàng, service còn kiểm tra người gọi có thực sự là buyer hoặc seller liên quan, tránh chỉ dựa vào vai trò tổng quát.

`/api/v1/internal/**` được bỏ qua yêu cầu JWT nhưng đi qua `InternalApiKeyFilter`. Bộ lọc yêu cầu `X-Internal-Secret` khớp cấu hình, nếu thiếu/sai trả 403 trước khi vào controller. Khi nhận kết quả AI, service kiểm tra proof thuộc đúng order. Báo cáo không chép giá trị bí mật vào nội dung nộp.

Đây là phân quyền tầng ứng dụng, không phải PostgreSQL Row-Level Security. Không có bằng chứng tạo policy RLS trong mã đã đối chiếu. Đối với GET chi tiết đơn, mã hiện chỉ cho buyer/seller; dù chú thích nhắc admin, triển khai chưa có nhánh ngoại lệ admin tại phương thức đó. Admin có các API summary riêng. Cần kiểm thử quyền theo từng endpoint thay vì suy ra mọi admin đều có mọi quyền.

### 4.3. Realtime và điều kiện bật bảo vệ

Gateway có `StompAuthChannelInterceptor`, `JwtService` và `TopicAuthorizationService`. Khi bật, CONNECT kiểm JWT; SUBSCRIBE kiểm topic người dùng, topic đơn hàng hoặc topic admin. Gateway gọi Core xác nhận buyer/seller của đơn; lỗi gọi Core khiến kiểm tra thất bại thay vì tự cấp quyền.

Tuy nhiên, cấu hình mặc định `auth-enabled` và `subscription-guard-enabled` là `false`. Script chạy local hiện bật Redis và Core access check nhưng không tự bật hai cờ này. Vì thế, cần phân biệt khả năng bảo vệ đã viết trong mã với bảo vệ thực sự đang được kích hoạt ở môi trường demo. Muốn đánh giá an toàn phải ghi nhận giá trị cấu hình hiệu lực và kiểm thử tài khoản không liên quan.

## 5. Triển khai quy trình giao dịch

### 5.1. Tạo đơn và giữ tiền

Checkout kiểm tra tin đã bán, số lượng khả dụng, quyền tự mua và số dư. Đơn thanh toán ngay bắt đầu ở `ESCROW_LOCKED`; nhánh xem/kiểm tra trước có thể bắt đầu `PENDING`. Backend trừ số dư trong cùng transaction với ghi đơn và giao dịch giữ tiền. Mỗi item tạo một Order; nhóm theo seller ở UI không thay đổi quy tắc này.

Công thức đang áp dụng là:

`Tổng thanh toán = đơn giá đã chốt × số lượng + 50.000đ vận chuyển + 25.000đ AI`.

Ví dụ minh họa, không phải số liệu giao dịch thật: 1.000 con, 2.000đ/con tạo tổng 2.075.000đ. Checkout ba sản phẩm tạo ba đơn và tính phí theo từng sản phẩm. UI phải thể hiện đúng số đơn và mức phí trước khi xác nhận.

### 5.2. Kiểm định AI theo nhiều mẻ

Core tạo `DigitalProof` ở trạng thái `PENDING`, gắn vai trò BUYER/SELLER, batch index, video và callback URL. Chỉ sau commit, tác vụ bất đồng bộ mới gửi job sang FastAPI, giúp callback không đến trước khi proof được ghi nhận. AI trả số cá, ảnh và hash; proof chuyển SUCCESS hoặc FAILED. Các mẻ thành công được cộng theo vai trò để hiển thị tiến độ.

Điểm cần lưu ý: đoạn tự chuyển đơn sang `COUNTING_AI` khi bắt đầu và `AI_VERIFIED` khi callback đã bị comment trong mã hiện tại. Người bán cần thực hiện hành động gửi/cập nhật trạng thái tương ứng. Vì vậy, sơ đồ dưới mô tả trình tự nghiệp vụ mong muốn và các điểm kiểm soát; không khẳng định mọi mũi tên đều tự động.

```mermaid
sequenceDiagram
    participant U as Buyer / Seller
    participant C as Core
    participant D as PostgreSQL
    participant A as AI
    participant R as Redis / Gateway
    U->>C: start-ai(orderId, video, batch)
    C->>D: Save proof PENDING
    D-->>C: Commit
    C->>A: Async job + callback URL
    A->>A: Count video, save evidence
    A->>C: Callback(orderId, proofId, result)
    C->>D: Check relation, update proof
    C->>R: Publish after commit
    R-->>U: AI_COUNT_DONE / FAILED
    U->>C: Explicit business confirmation
```

### 5.3. Đối soát và chi trả

Buyer đối soát khi đơn ở `AI_VERIFIED`. Service yêu cầu có số đếm hai phía, tính tỷ lệ chênh lệch giữa tổng buyer và tổng seller. Vượt 10% thì chuyển DISPUTED; trong ngưỡng thì đặt READY_TO_PAYOUT và chốt số lượng theo buyer. Đây là đối soát nghiệp vụ, khác với phép đo độ chính xác YOLO trên dữ liệu nhãn.

Admin duyệt chi trong các trạng thái được mã cho phép. Seller nhận tiền hàng theo đơn giá nhân số lượng; nền tảng nhận phí AI 25.000đ; phí vận chuyển 50.000đ được coi là khoản ngoài phần chi cho seller/platform trong mô hình demo. Không mô tả đây là cổng thanh toán ngân hàng thực hoặc áp dụng hoa hồng 5%, vì phương thức chi trả hiện không dùng biến commission rate đó.

Luồng hoàn tiền tranh chấp trong OrderService trả 90% tổng tiền cho buyer và giữ 10% phí xử lý. Quy tắc này phải được giải thích trước khi giao dịch; mức phần trăm là chính sách demo trong mã, chưa phải kết quả đánh giá pháp lý hay thỏa thuận thương mại thực tế.

## 6. Sự kiện, tính nhất quán và giới hạn

`RealtimeEventPublisher` đăng ký gửi Redis ở `afterCommit` khi có transaction. Điều này tránh phát trạng thái đã rollback. Gateway định tuyến sự kiện đơn hàng tới `/topic/orders/{id}` và các topic quản trị; thông báo người dùng có topic riêng. REST/database vẫn là nguồn dữ liệu chuẩn khi client mất kết nối rồi tải lại.

Cơ chế Pub/Sub hiện không có outbox bền vững hoặc bảo đảm phát lại khi Redis lỗi. Publisher ghi log khi không gửi được. Do đó, không thể khẳng định giao diện luôn nhận đủ mọi sự kiện hoặc có ngữ nghĩa exactly-once. Cần thiết kế tải lại trạng thái sau reconnect và cân nhắc outbox nếu nâng cấp sử dụng thực tế.

Các giới hạn kiến trúc cần ưu tiên gồm: hợp nhất chuyển trạng thái với state machine rõ ràng; bảo vệ cập nhật tồn kho đồng thời; chuẩn hóa hai đường tranh chấp; quản lý secret bằng môi trường; migration schema; bật và kiểm thử bảo vệ STOMP; xác thực/tách job AI theo proof; và đối chiếu số dư sau mọi nhánh giảm số lượng, hoàn tiền, duyệt chi. Các nội dung này là việc cần hoàn thiện, không phải thay đổi được thực hiện trong lần viết báo cáo.

## 7. Tiến độ mốc 2 và bằng chứng bàn giao

| Hạng mục | Bằng chứng hiện có | Kết luận phù hợp |
|---|---|---|
| Cấu trúc Flutter | Screens, Provider, repository, models và router | Có triển khai mã nguồn |
| Core APIs / JPA / Security | Controller, service, domain và test | Có triển khai mã nguồn |
| PostgreSQL và quan hệ | Entity JPA, cấu hình datasource | Có thiết kế và tích hợp |
| Cache SQLite | LocalService và repository | Có cache; chưa phải offline-first đầy đủ |
| AI callback / batch | DigitalProof, OrderService, FastAPI | Có luồng tích hợp; cần xác nhận E2E |
| Redis / STOMP | Publisher, gateway, client | Có triển khai và tùy chọn bảo vệ |
| Demo một máy | start-local.ps1, run-local.md | Có cấu hình và hướng dẫn |
| GitHub mốc M2 | Repository đã xác định | Chưa xác nhận tag/branch nộp mốc riêng |
| Video M2 dài 2-3 phút | [Thư mục video demo](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link) | Nhóm cung cấp liên kết; chưa đánh giá thời lượng từng tệp |

Repository chính thức do nhóm cung cấp: https://github.com/CamLeVan/AquaTrade. Mã dùng đối chiếu là workspace hiện tại; remote cục bộ vẫn trỏ `CamLeVan/AQUATRADE_AI`. Chưa kiểm chứng hai repository đồng nhất nội dung. Báo cáo không tạo hoặc suy đoán một tag M2. Video nên thể hiện đăng nhập, xem chợ, checkout nhiều item, thông tin đơn được tải từ API và đổi vai trò để minh họa phân quyền. Các khẳng định pass/fail cụ thể thuộc Báo cáo 3 và phải gắn với log kiểm thử.

## 8. Kết luận

Thiết kế hiện tại đáp ứng nền tảng kỹ thuật cho giao dịch cá giống có bằng chứng AI: dữ liệu tập trung ở Core, mô hình ảnh xử lý ở AI và cập nhật giao diện qua gateway. Việc phân lớp Flutter và tách hai dịch vụ hỗ trợ giúp dự án dễ phân công và quan sát luồng. Chất lượng báo cáo phụ thuộc vào việc mô tả đúng mức độ hoàn thiện: có cache không đồng nghĩa đồng bộ offline; có class bảo vệ không đồng nghĩa đã bật bảo vệ; có chú thích optimistic locking không đồng nghĩa mọi bảng đều đã có khóa phiên bản.

## Phụ lục - nguồn đối chiếu trong repository

1. `flutter/aquatrade_app/lib/main.dart`; `lib/core/router/app_router.dart` - khởi tạo và điều hướng.
2. `flutter/aquatrade_app/lib/providers/`; `lib/data/repositories/` - trạng thái và truy cập dữ liệu.
3. `flutter/aquatrade_app/lib/data/services/remote/api_service.dart`; `local/local_service.dart` - API, token và cache.
4. `core-backend/src/main/java/com/aquatrade/core/domain/` - ERD và trường dữ liệu.
5. `core-backend/src/main/java/com/aquatrade/core/controller/OrderController.java`, `InternalOrderController.java`, `InternalRealtimeController.java` - hợp đồng API.
6. `core-backend/src/main/java/com/aquatrade/core/service/impl/OrderServiceImpl.java`, `OrderAccessServiceImpl.java` - giao dịch, proof, quyền sở hữu.
7. `core-backend/src/main/java/com/aquatrade/core/config/SecurityConfig.java`, `DatabaseSchemaFixer.java`; `security/InternalApiKeyFilter.java` - bảo vệ và schema.
8. `core-backend/src/main/java/com/aquatrade/core/realtime/RealtimeEventPublisher.java` - phát sự kiện sau commit.
9. `realtime-service/src/main/java/com/aquatrade/realtime/security/`; `service/EventRouter.java`; `src/main/resources/application.yml` - JWT, topic và cờ cấu hình.
10. `ai-service/api_server.py`; `scripts/start-local.ps1`; `docs/run-local.md` - tích hợp AI và triển khai một máy.
