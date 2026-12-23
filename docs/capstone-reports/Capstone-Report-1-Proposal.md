# BÁO CÁO 01: ĐỀ XUẤT ĐỀ TÀI VÀ NGUYÊN MẪU TƯƠNG TÁC

**AQUATRADE AI**  
**Nền tảng giao dịch cá giống đa nền tảng tích hợp kiểm đếm bằng trí tuệ nhân tạo**  
*AquaTrade AI: A Cross-Platform Aquaculture Fingerling Trading Platform with AI-Powered Counting*

| Thông tin học phần | Nội dung |
|---|---|
| Học phần | Phát triển ứng dụng di động đa nền tảng (Cross-Platform Mobile App Development) |
| Lớp học phần | Phát triển ứng dụng di động đa nền tảng (9) |
| Học kỳ | Học kỳ 1, năm học 2026–2027 • Mốc bàn giao: Tuần 4 |
| Nhóm thực hiện | **Nhóm Đom Đóm** |
| Giảng viên hướng dẫn | **TS. Nguyễn Thanh Tuấn** |
| Thành viên 1 | Nguyễn Thái Sơn — `23IT.EB086` — Phụ trách AI Service (33.3%) |
| Thành viên 2 | Lê Văn Cảm — `23IT.B016` — Phụ trách Backend & Realtime (33.4%) |
| Thành viên 3 | Phạm Mai Gia Huy — `23IT.B081` — Phụ trách Frontend & Mobile Flutter (33.3%) |

- **Figma Interactive Prototype (30 màn hình):** [AquaTrade UI/UX Design](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade?node-id=0-1)
- **GitHub Repository:** [github.com/CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade)
- **Video Demo:** [Thư mục Video Demo AquaTrade AI (Google Drive)](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link)

---

## Tóm tắt đề xuất

**AquaTrade AI** là nền tảng thương mại điện tử đa nền tảng chuyên biệt cho giao dịch con giống thủy sản (tôm giống, cá giống), giải quyết tận gốc ba bài toán lớn của ngành nuôi trồng thủy sản: sai số kiểm đếm thủ công, thiếu bằng chứng minh bạch khi giao nhận và rủi ro thanh toán giữa người nuôi với trại giống.

Sản phẩm lấy ứng dụng di động **Flutter** làm trọng tâm đa nền tảng, kết hợp giao diện **Web React** cho quản trị/điều hành, **Spring Boot Core Backend** xử lý nghiệp vụ ví ký quỹ (Escrow), **FastAPI + YOLOv8-seg AI Service** kiểm đếm cá giống từ video theo nhiều mẻ kèm bằng chứng số SHA-256, và **Realtime WebSocket/STOMP Gateway** đồng bộ trạng thái tức thời. Điểm khác biệt cốt lõi của hệ thống là gắn trực tiếp kết quả thị giác máy tính với từng đơn hàng và từng mẻ kiểm đếm, đồng thời hỗ trợ lưu trữ cục bộ SQLite và cơ chế đồng bộ ngoại tuyến an toàn.

---

## 1. Động cơ và phát biểu bài toán

### 1.1. Bối cảnh thực tế

Trong ngành nuôi trồng thủy sản tại Việt Nam, giá trị mỗi đơn hàng con giống (từ vài nghìn đến hàng chục nghìn cá thể) phụ thuộc trực tiếp vào số lượng và sức sống thực tế tại thời điểm bàn giao. Hiện nay, phần lớn giao dịch vẫn diễn ra rời rạc qua điện thoại, Zalo hoặc thương lái trung gian:

- **Thiếu minh bạch số lượng:** Cá giống kích thước nhỏ, bơi liên tục và thường xuyên che khuất nhau khiến việc đếm bằng mắt hoặc ước lượng theo thể tích dễ sai lệch 10–25%.
- **Khó đối chiếu khi xảy ra tranh chấp:** Thông tin lô hàng, thỏa thuận giá, video quay cá và chứng từ thanh toán nằm phân tán, không gắn thành một hồ sơ giao dịch thống nhất.
- **Rủi ro thanh toán hai chiều:** Người nuôi ngại chuyển khoản trước khi kiểm hàng, còn trại giống ngại xuất cá đi xa khi chưa được bảo đảm thanh toán.
- **Điều kiện mạng tại vùng nuôi không ổn định:** Khu vực ao/bể nuôi thường có sóng di động yếu, đòi hỏi ứng dụng di động phải có khả năng lưu đệm cục bộ và đồng bộ lại mượt mà khi có mạng.

### 1.2. Vấn đề cần giải quyết và hướng tiếp cận

| Vấn đề thực tiễn | Hệ quả trong giao dịch | Giải pháp của AquaTrade AI |
|---|---|---|
| Tin chào bán thiếu cấu trúc chuẩn | Khó lọc theo loài, kích cỡ, tỉnh thành và số lượng tồn | Chuẩn hóa tin đăng (Listing) với loài, kích cỡ, giá/con, tồn kho, tỉnh thành và ảnh thực tế |
| Kiểm đếm thủ công sai số cao, dễ tranh chấp | Phát sinh mâu thuẫn số lượng giao nhận | Tích hợp AI YOLOv8-seg đếm cá từ video theo nhiều mẻ, lưu ảnh bằng chứng và mã băm SHA-256 |
| Thiếu niềm tin thanh toán giữa hai bên | Giao dịch đình trệ hoặc rủi ro bùng hàng | Triển khai ví nội bộ và quy trình ký quỹ (Escrow): khóa tiền khi đặt, giải ngân sau đối soát |
| Cập nhật trạng thái chậm, rời rạc | Người mua/bán không nắm được tiến độ kiểm đếm và giao hàng | Kiến trúc Realtime Redis Pub/Sub + WebSocket/STOMP đẩy thông báo tức thời |
| Mất mạng tạm thời tại khu vực ao nuôi | Gián đoạn tra cứu tin đăng, đơn hàng và giỏ hàng | Triển khai SQLite Local Cache + hàng đợi đồng bộ nền tự động khi có kết nối trở lại |

### 1.3. Mục tiêu đề tài

1. Xây dựng ứng dụng di động đa nền tảng **Flutter** với trải nghiệm mượt mà theo vai trò (Khách, Người mua, Người bán, Quản trị viên).
2. Triển khai quy trình thương mại điện tử khép kín gắn với ví ký quỹ (**Escrow**) và lịch sử sổ cái giao dịch nhất quán.
3. Tích hợp dịch vụ **AI Computer Vision (YOLOv8-seg)** kiểm đếm cá giống đa mẻ, đối soát hai chiều (người bán – người mua) với ngưỡng chênh lệch nghiệp vụ 10%.
4. Bảo đảm khả năng vận hành ổn định trong điều kiện mạng chập chờn thông qua cơ chế lưu trữ cục bộ SQLite và đồng bộ nền tự động.

---

## 2. Người dùng mục tiêu và hành trình trải nghiệm

### 2.1. Chân dung người dùng mục tiêu (Target User Personas)

| Persona | Thông tin nhân khẩu học | Mục tiêu chính | Nỗi đau (Pain Points) | Nhu cầu ưu tiên trên App |
|---|---|---|---|---|
| **Anh Minh — Chủ hộ nuôi cá giống (Primary Buyer)** | 38 tuổi, chủ trang trại nuôi cá tại Quảng Nam, sử dụng smartphone Android hàng ngày | Tìm nguồn cá giống khỏe, đúng kích cỡ, đủ số lượng và minh bạch giá cả | Hay bị giao thiếu số lượng nhưng không có bằng chứng đối chiếu; ngại chuyển tiền trước | Lọc lô cá theo tỉnh/loài, thanh toán ký quỹ an toàn, xem ảnh & số đếm AI từng mẻ |
| **Chị Lan — Chủ trại ươm giống (Primary Seller)** | 42 tuổi, quản lý trại giống thủy sản tại Đà Nẵng, xuất 15–30 đơn/tuần | Đăng bán lô giống nhanh, chứng minh uy tín số lượng giao và nhận tiền đúng hạn | Tốn nhiều giờ đếm thủ công và quay video gửi từng khách qua chat; dễ bị khiếu nại vô căn cứ | Đăng tin kèm ảnh, quay & tải video kiểm đếm nhiều mẻ, theo dõi giải ngân minh bạch |
| **Anh Tuấn — Quản trị viên sàn (Admin)** | 28 tuổi, nhân sự vận hành nền tảng | Kiểm duyệt chất lượng tin đăng, duyệt nạp/rút ví, giám sát tranh chấp và duyệt giải ngân | Dữ liệu giao dịch và bằng chứng phân tán, khó xác minh khi xảy ra khiếu nại | Bảng điều khiển duyệt tin, duyệt nạp tiền, xem toàn bộ bằng chứng AI và duyệt chi trả |
| **Khách tham quan (Guest)** | Người nuôi mới tìm hiểu thị trường | Tham khảo giá cá giống và nhà cung cấp uy tín trước khi tạo tài khoản | Bị ép đăng ký tài khoản ngay từ màn hình đầu tiên gây khó chịu | Xem tự do trang Chợ và Chi tiết sản phẩm; chỉ đăng nhập khi thêm giỏ/giao dịch |

### 2.2. Câu chuyện người dùng điển hình và Sơ đồ luồng theo vai trò

![Sơ đồ luồng người dùng theo 3 vai trò Buyer, Seller và Admin](assets/user-flows-roles.png)

*Hình 1.0: Luồng thao tác khép kín theo từng vai trò (Người mua / Khách, Trại giống Người bán, và Quản trị viên).*

Anh Minh mở ứng dụng AquaTrade AI ở chế độ Khách để duyệt trang Chợ, lọc theo loài cá và khu vực miền Trung, rồi mở màn hình Chi tiết sản phẩm xem giá mỗi con và số lượng tồn kho. Khi nhấn **Thêm vào giỏ hàng**, ứng dụng hiển thị hộp thoại mời đăng nhập theo ngữ cảnh; sau khi đăng nhập thành công, anh quay lại đúng sản phẩm đó để thêm vào giỏ và tiến hành Checkout.

Tại bước thanh toán, hệ thống kiểm tra tồn kho, số dư ví và tạo đơn hàng riêng cho từng lô cá, đồng thời khóa khoản tiền tương ứng vào ký quỹ (`ESCROW_LOCKED`). Phía trại giống (Chị Lan) nhận thông báo đơn mới theo thời gian thực, tiến hành chia cá thành các mẻ nhỏ, quay video và tải lên hệ thống. Dịch vụ AI YOLOv8-seg tự động phân tích video, trả về số đếm từng mẻ kèm ảnh bằng chứng có khung nhận diện và mã băm SHA-256. Anh Minh theo dõi tiến độ cộng dồn các mẻ trực tiếp trên điện thoại, xác nhận nhận hàng khi sai lệch nằm trong ngưỡng cho phép (≤ 10%), và Quản trị viên duyệt giải ngân tự động vào ví người bán.

### 2.3. Danh sách User Stories và tiêu chí chấp nhận

| Mã | User Story | Tiêu chí chấp nhận |
|---|---|---|
| **US-01** | Là khách, tôi muốn xem danh sách và chi tiết lô cá trước khi đăng nhập | Truy cập tự do trang Chủ, Chợ và Chi tiết sản phẩm; hành động giao dịch hiển thị lời mời đăng nhập |
| **US-02** | Là người mua, tôi muốn phiên đăng nhập được duy trì bảo mật và tự làm mới | Lưu JWT & Refresh Token trong `FlutterSecureStorage`; tự động làm mới token khi hết hạn |
| **US-03** | Là người mua, tôi muốn đặt nhiều lô cá trong một lần thanh toán | Tạo đơn độc lập cho từng lô, tính đúng giá + phí vận chuyển + phí AI, trừ ví và ghi sổ giao dịch |
| **US-04** | Là người bán, tôi muốn tải nhiều video mẻ cá cho một đơn hàng lớn | Mỗi mẻ gắn cặp `(orderId, proofId)`, theo dõi trạng thái `PENDING / SUCCESS / FAILED` và cộng dồn tự động |
| **US-05** | Là người mua, tôi muốn đối chiếu tổng số đếm AI và trao đổi trực tiếp với người bán | Hiển thị tỷ lệ hoàn thành, phần trăm chênh lệch, ảnh AI từng mẻ và chat Realtime theo đơn |
| **US-06** | Là người dùng ở vùng sóng yếu, tôi muốn xem lại danh sách/đơn hàng đã tải và lưu thao tác giỏ hàng | Dữ liệu đọc từ SQLite khi mất mạng; thao tác giỏ hàng/yêu thích tự động đồng bộ nền khi có mạng lại |
| **US-07** | Là quản trị viên, tôi muốn kiểm duyệt tin đăng, duyệt nạp/rút ví và giải ngân an toàn | Mọi thao tác quản trị được bảo vệ bởi phân quyền RBAC và kiểm tra sở hữu tại tầng Backend |

---

## 3. Phạm vi hệ thống và đặc tả chức năng

### 3.1. Bảng phân loại tính năng theo mức ưu tiên

| # | Nhóm tính năng | Chức năng cụ thể | Mức ưu tiên | Phạm vi nghiệp vụ & Giải pháp kỹ thuật |
|:---:|---|---|:---:|---|
| 1 | Xác thực & Hồ sơ | Đăng ký, Đăng nhập, Refresh Token, Quản lý hồ sơ & KYC người bán | **Must-Have** | Spring Security Stateless JWT + BCrypt, `FlutterSecureStorage`, quy trình đăng ký người bán 3 bước |
| 2 | Sàn giao dịch (Marketplace) | Duyệt chợ, tìm kiếm, lọc theo loài/tỉnh/giá, chi tiết lô cá, đăng tin kèm ảnh | **Must-Have** | REST API chuẩn hóa, kiểm duyệt tin đăng (`PENDING_REVIEW` → `AVAILABLE`), upload ảnh Cloudinary |
| 3 | Giỏ hàng & Thanh toán ký quỹ | Giỏ hàng cục bộ, Checkout đa đơn, khóa tiền Escrow, lịch sử giao dịch | **Must-Have** | Tính tiền chính xác bằng `BigDecimal`, chụp giá tại thời điểm mua, Optimistic Locking (`@Version`) |
| 4 | Kiểm đếm AI (Computer Vision) | Tải video theo nhiều mẻ, đếm cá bằng YOLOv8-seg, ước tính sinh khối, ảnh bằng chứng SHA-256 | **Must-Have** | Xử lý phía dịch vụ FastAPI + Ultralytics YOLOv8-seg để bảo đảm chống gian lận ký quỹ và tải video nặng |
| 5 | Đối soát & Tranh chấp | So sánh số đếm hai chiều (ngưỡng 10%), xác nhận nhận hàng, mở khiếu nại | **Must-Have** | Phân loại tự động `MATCHED / ACCEPTABLE / NEEDS_MORE / NEEDS_REVIEW`, luồng xử lý Dispute |
| 6 | Ví nội bộ & Quản trị | Nạp tiền, rút tiền, duyệt nạp/rút, duyệt giải ngân Payout, thống kê doanh thu | **Must-Have** | Sổ cái `Transaction` + `SystemTreasury`, giao diện quản trị đồng bộ trên cả Web React và Flutter Admin |
| 7 | Giao tiếp Realtime | Chat thương lượng giá theo đơn, đẩy trạng thái AI và đơn hàng tức thời | **Should-Have** | Redis Pub/Sub kết hợp WebSocket/STOMP Gateway, khử trùng lặp sự kiện theo `eventId` |
| 8 | Khả năng chịu lỗi mạng (Offline) | Lưu trữ cục bộ SQLite, hàng đợi ghi Outbox và tự đồng bộ nền khi có mạng lại | **Should-Have** | SQLite (`sqflite`) lưu danh sách/đơn hàng theo `userId`, đồng bộ nền với chiến lược Last-Write-Wins |

### 3.2. Yêu cầu phi chức năng

- **Hiệu năng & Trải nghiệm di động:** Giao diện Flutter duy trì độ mượt mục tiêu 58–60 FPS, không khóa luồng UI khi tải dữ liệu hoặc chờ dịch vụ AI phân tích video.
- **Bảo mật & Toàn vẹn tài chính:** Toàn bộ phép tính tiền sử dụng `BigDecimal`, kiểm tra quyền sở hữu ở tầng Backend cho mọi thao tác đơn hàng/chat/ví, truyền tải token qua kênh an toàn và hỗ trợ cấu hình tham số bảo mật qua biến môi trường.
- **Khả năng bảo trì & Mở rộng:** Ứng dụng Flutter tuân thủ kiến trúc Clean Architecture 3 tầng (Presentation – Domain – Data); hệ thống backend tách biệt rõ dịch vụ nghiệp vụ (Core), dịch vụ AI (Python) và cổng Realtime (WebSocket/STOMP).

---

## 4. Công nghệ và kiến trúc ban đầu

### 4.1. Lựa chọn Tech Stack

| Thành phần | Công nghệ lựa chọn | Lý do lựa chọn |
|---|---|---|
| **Mobile App** | **Flutter 3.x (Dart)** | Một mã nguồn đa nền tảng (Android/iOS/Desktop), hiệu năng dựng hình Skia/Impeller mượt mà |
| **State & Routing** | **Provider (`ChangeNotifier`) + `go_router`** | Quản lý trạng thái phản ứng rõ ràng, hỗ trợ `StatefulShellRoute` 4 tab và điều hướng bảo vệ phiên |
| **Local Storage & Sync** | **SQLite (`sqflite`), `SharedPreferences`, `FlutterSecureStorage`** | Tách biệt rõ cache dữ liệu có cấu trúc, hàng đợi đồng bộ offline, giỏ hàng và lưu trữ bảo mật token |
| **Core Backend** | **Java 21, Spring Boot 3.1.5, Spring Security, JPA, PostgreSQL** | Quản lý giao dịch ACID chặt chẽ cho ví ký quỹ (Escrow), hỗ trợ Optimistic Locking và bảo mật cao |
| **AI Engine** | **Python 3.10, FastAPI, Ultralytics YOLOv8-seg, OpenCV, Celery** | Chạy mô hình phân đoạn cá giống tự huấn luyện (`best.pt`) phía server để đảm bảo tính khách quan cho ký quỹ |
| **Realtime Gateway** | **Spring Boot 3.3.6, Redis Pub/Sub, WebSocket/STOMP** | Tách biệt tải kết nối WebSocket khỏi Core Backend, phát sự kiện tin cậy sau khi transaction commit |
| **Web & Media** | **React 19 + Tailwind CSS**, **Cloudinary** | Cổng quản trị và giao dịch trình duyệt; lưu trữ và tải lên video/ảnh có ký số trực tiếp |

### 4.2. Sơ đồ kiến trúc tổng thể ban đầu

![Kiến trúc tổng thể hệ thống AquaTrade AI](assets/system-architecture.png)

*Hình 1.1: Kiến trúc hướng dịch vụ (SOA) của AquaTrade AI kết nối ứng dụng Flutter, Web React, Core Backend, AI Service và Realtime Gateway.*

---

## 5. Thiết kế UI/UX và Nguyên mẫu tương tác (Figma Prototype)

### 5.1. Hệ thống thiết kế (Design System) & Cấu trúc điều hướng

Giao diện AquaTrade AI được thiết kế đồng nhất theo ngôn ngữ **Aqua Crystal**: màu chủ đạo xanh ngọc `#13ECC8` / `#0D9488`, nền sáng `#F6F8F8`, chữ chính `#0F172A` và thẻ bo góc chuẩn Material 3. Cấu trúc điều hướng gồm **4 tab chính** (*Trang chủ, Chợ, Tin nhắn, Tài khoản*) và các luồng chuyên sâu (*Chi tiết sản phẩm, Giỏ hàng, Checkout, Chi tiết đơn & Kiểm đếm AI, Ví, Đăng ký người bán 3 bước, Quản trị*).

![Sơ đồ luồng điều hướng ứng dụng Flutter](assets/mobile-flow.png)

*Hình 1.2: Luồng điều hướng tổng thể trên ứng dụng di động Flutter hỗ trợ chế độ Khách (Guest) và luồng giao dịch ký quỹ.*

### 5.2. Nguyên mẫu tương tác trên Figma (30 màn hình đã hoàn thiện)

Nhóm đã xây dựng hoàn chỉnh bộ nguyên mẫu tương tác gồm **30 màn hình** trên Figma tại liên kết công khai [Figma AquaTrade](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade?node-id=0-1), bao phủ đầy đủ 5 phân hệ:
1. **Xác thực & Khám phá:** `Login`, `Registration`, `Home`, `Chợ Thủy Sản (Mobile)`, `Dashboard`, `Chi Tiết Sản Phẩm`.
2. **Giỏ hàng, Checkout & Đơn hàng:** `Giỏ hàng`, `Xác nhận thanh toán`, `Lỗi thanh toán (Thiếu số dư)`, `Đặt hàng thành công`, `Lịch sử đơn mua`, `Chi Tiết Trạng Thái Đơn Hàng`.
3. **Ví & Tài chính:** `Ví`, `Nạp tiền`, `Nạp tiền thành công`, `Rút Tiền`, `Rút tiền thành công`.
4. **Hồ sơ & Đăng ký Người bán (KYC 3 bước):** `Tài Khoản`, `Đăng Ký Gian Hàng`, `Bước 1: Thông tin`, `Bước 2: Xác thực`, `Xác thực Doanh nghiệp`, `Bước 3: Cam kết`, `Trạng thái: Đang chờ duyệt`.
5. **Quản lý Gian hàng & Điều hướng dùng chung:** `Gian hàng của tôi - sản phẩm`, `Gian hàng của tôi - đơn hàng`, `Header - TopNavBar`, `BottomNavBar`.

![Tổng quan 30 màn hình nguyên mẫu tương tác trên Figma](assets/figma-overview.png)

*Hình 1.3: Toàn cảnh 30 màn hình thiết kế trên không gian làm việc Figma công khai của AquaTrade AI.*

![Chi tiết nhóm màn hình Giỏ hàng, Thanh toán và Ví trên Figma](assets/figma-screens-1.png)

*Hình 1.4: Chi tiết các màn hình luồng Giỏ hàng, Xác nhận thanh toán, Cảnh báo thiếu số dư, Đặt hàng thành công và Ví điện tử trên Figma.*

![Chi tiết nhóm màn hình Dashboard, Chi tiết sản phẩm và Đăng ký Người bán trên Figma](assets/figma-screens-2.png)

*Hình 1.5: Chi tiết các màn hình Dashboard, Chi tiết sản phẩm và luồng Đăng ký Người bán (KYC) trên Figma.*

---

## 6. Kế hoạch triển khai theo mốc học phần

| Mốc thời gian | Mục tiêu chính | Sản phẩm bàn giao |
|---|---|---|
| **Tuần 4 (M1)** | Chốt bài toán, Persona, đặc tả chức năng, Tech Stack và thiết kế UI/UX | Báo cáo 01 + Figma Interactive Prototype (30 màn hình) |
| **Tuần 8 (M2)** | Hoàn thiện Clean Architecture, Database ERD, bảo mật API và các luồng lõi | Báo cáo 02 + GitHub Tag `milestone-2` + Video Demo M2 |
| **Tuần 11 (M3)** | Tích hợp AI YOLOv8-seg, Benchmark thực nghiệm, Offline Sync và bộ Test tự động | Báo cáo 03 + Báo cáo Benchmark/Test + Internal Testing APK (`v0.3.0-beta`) |
| **Tuần 13 (M4)** | Hoàn thiện toàn tuyến, đóng gói Signed Release APK, hồ sơ & thuyết trình | Báo cáo 04 (PDF) + Slide 12 trang + Signed APK (`v1.0.0`) + Video thiết bị thật |
