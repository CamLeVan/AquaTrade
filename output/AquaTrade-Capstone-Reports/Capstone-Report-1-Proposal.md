# BÁO CÁO 1: ĐỀ XUẤT ĐỀ TÀI VÀ NGUYÊN MẪU TƯƠNG TÁC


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

## Tóm tắt đề xuất

AquaTrade AI hướng đến số hóa quá trình tìm mua, giao dịch và đối soát số lượng cá giống giữa người nuôi và nhà cung cấp. Ứng dụng Flutter là sản phẩm trọng tâm của học phần đa nền tảng. Hệ thống còn có giao diện React phục vụ trình diễn và quản trị, backend Spring Boot xử lý nghiệp vụ, dịch vụ Python thực hiện kiểm đếm bằng mô hình thị giác máy tính và cổng realtime cập nhật sự kiện giao dịch.

Khác biệt của đề tài nằm ở việc gắn kết quả kiểm đếm với một đơn hàng cụ thể. Người bán có thể gửi nhiều video mẻ cá; hệ thống lưu bằng chứng theo mẻ, cộng số lượng các mẻ xử lý thành công, tính chênh lệch so với số lượng giao dịch và hỗ trợ người mua, quản trị viên đối soát. Ví nội bộ cùng luồng giữ tiền mô phỏng giúp trình diễn quan hệ giữa thanh toán, xác nhận và chi trả.

Mục tiêu của phiên bản học phần là chứng minh một luồng giao dịch nhất quán và khả năng phối hợp giữa ứng dụng đa nền tảng, API và AI. Đây chưa phải hệ thống ví điện tử, dịch vụ ký quỹ được cấp phép hoặc công cụ kiểm định chất lượng thủy sản. Việc đếm bằng AI được dùng làm thông tin hỗ trợ, cần đối chiếu thực nghiệm trước khi đưa ra tuyên bố về độ chính xác.

## 1. Động cơ và phát biểu bài toán

### 1.1. Bối cảnh thực tế

Giao dịch cá giống đòi hỏi người mua cân nhắc đồng thời loài cá, số lượng, kích cỡ, địa điểm và khả năng cung ứng. Trong một tình huống giao dịch qua điện thoại hoặc ứng dụng nhắn tin, thông tin sản phẩm, thỏa thuận và video thường nằm rải rác. Khi có tranh luận về số lượng, hai bên khó tập hợp bằng chứng thành một hồ sơ giao dịch thống nhất.

Đếm trực tiếp cá nhỏ trong video còn gặp khó khăn do cá di chuyển, che khuất nhau, phản xạ mặt nước và mật độ đàn. Một khung hình đơn lẻ không nhất thiết thể hiện đầy đủ số cá của cả lô. Đề tài sử dụng video theo mẻ và kết quả tổng hợp để nghiên cứu cách đưa thị giác máy tính vào quy trình giao dịch. Báo cáo không gán các vấn đề này cho một khảo sát định lượng cụ thể vì kho mã chưa cung cấp dữ liệu khảo sát người dùng.

### 1.2. Vấn đề cần giải quyết

| Vấn đề | Hệ quả trong giao dịch | Hướng xử lý của AquaTrade AI |
|---|---|---|
| Tin bán hàng thiếu cấu trúc | Khó so sánh và tìm lại thông tin | Tin đăng có loài, địa điểm, giá và số lượng |
| Số lượng giao dịch khó đối soát | Dễ phát sinh tranh luận | Kết quả đếm AI gắn đơn và mẻ bằng chứng |
| Theo dõi đơn qua trao đổi rời rạc | Không rõ ai cần thực hiện bước tiếp theo | Màn hình đơn hàng và trạng thái nghiệp vụ |
| Tiền và xác nhận giao hàng không liên kết | Khó minh họa trách nhiệm của từng bên | Ví nội bộ, giữ tiền và duyệt chi trả trong phạm vi demo |
| Người dùng chuyển giữa nhiều thiết bị | Trải nghiệm và dữ liệu thiếu nhất quán | Flutter dùng API tập trung; React dùng cùng backend |
| Mất kết nối tạm thời | Gián đoạn đọc nội dung đã tải | Bộ nhớ đệm cục bộ ở một số repository trên nền tảng có SQLite |

### 1.3. Mục tiêu và câu hỏi nghiên cứu

Mục tiêu tổng quát là xây dựng một ứng dụng đa nền tảng cho giao dịch cá giống có khả năng truy vết từ tin đăng đến đơn hàng và bằng chứng đếm. Ba câu hỏi định hướng là: tổ chức luồng người mua/người bán thế nào để dễ thao tác; kết nối tác vụ AI dài với đơn hàng ra sao; và ứng dụng thể hiện đúng dữ liệu, lỗi kết nối, trạng thái chờ như thế nào.

Các mục tiêu cụ thể gồm xây dựng đăng nhập và hồ sơ; triển khai chợ, giỏ hàng và đặt hàng; hỗ trợ ví và lịch sử giao dịch; tích hợp gửi video đếm theo đơn; thể hiện kết quả, bằng chứng, trạng thái; và tạo kịch bản trình diễn có thể lặp lại trên một máy. Sự thành công được đánh giá bằng kịch bản và bằng chứng kiểm thử, không bằng số lượng màn hình đơn thuần.

## 2. Người dùng mục tiêu và hành trình

### 2.1. Persona thiết kế

Các persona dưới đây là giả định phục vụ thiết kế, chưa phải kết quả phỏng vấn đã xác thực. Không gán độ tuổi hoặc quy mô kinh doanh cụ thể khi chưa có dữ liệu thực địa.

| Persona | Vai trò và mục tiêu | Khó khăn | Nhu cầu ưu tiên |
|---|---|---|---|
| Người mua cá giống | Người nuôi muốn tìm nguồn giống và theo dõi đơn | Khó kiểm tra số lượng, ngại giao dịch thiếu bằng chứng | Lọc sản phẩm, xem thông tin rõ, theo dõi đơn và kết quả đếm |
| Người cung cấp giống | Chủ cơ sở muốn đăng bán và xử lý đơn | Mất công trao đổi lặp lại, cần chứng minh số lượng | Quản lý tin đăng, xem đơn bán, gửi video theo mẻ |
| Quản trị viên | Người vận hành bản demo và xử lý nghiệp vụ quản trị | Cần phân biệt giao dịch bình thường và tranh chấp | Duyệt thông tin, nạp tiền, đơn hàng và quyết định chi trả |
| Khách tham quan | Người chưa có tài khoản muốn tìm hiểu | Bị chặn quá sớm dễ bỏ ứng dụng | Xem chợ trước, đăng nhập khi cần giao dịch |

### 2.2. Câu chuyện người dùng điển hình

Một khách mở chợ, chọn tin đăng và xem giá, lượng còn lại. Khi bấm thêm giỏ, ứng dụng mời đăng nhập; sau đăng nhập quay lại sản phẩm, người dùng bấm lại để thêm giỏ. Ở checkout, người mua cung cấp thông tin liên hệ và địa chỉ nhận hàng. Backend kiểm tra dữ liệu và số dư; nếu hợp lệ, hệ thống tạo đơn và ghi nhận tiền giữ trong ví nội bộ. Người bán mở đơn tương ứng, tải video các mẻ cá và gửi yêu cầu đếm. Sau khi dịch vụ AI xử lý, người mua xem kết quả tổng hợp và ảnh bằng chứng. Các bước xác nhận, giao hàng hoặc khiếu nại tiếp tục được thực hiện theo trạng thái của đơn.

Trong kịch bản thiếu số dư hoặc lỗi mạng, hệ thống phải thông báo để người dùng biết giao dịch chưa hoàn tất. Không được biến sản phẩm mô phỏng thành đơn thật hoặc hiển thị thành công chỉ vì người dùng đã nhấn nút. Đối với nhiều sản phẩm trong giỏ, backend hiện tạo nhiều đơn riêng; UI có thể nhóm theo người bán để đọc, nhưng không được diễn giải thành một đơn duy nhất cho cả nhóm.

### 2.3. User story và tiêu chí chấp nhận

| Mã | User story | Tiêu chí chấp nhận đề xuất |
|---|---|---|
| US-01 | Là khách, tôi muốn xem chợ trước khi đăng nhập | Mở được danh sách và chi tiết; thao tác cần tài khoản có lời nhắc đăng nhập |
| US-02 | Là người mua, tôi muốn lưu phiên đăng nhập | Khôi phục phiên qua kiểm tra hồ sơ; phiên không hợp lệ chuyển sang trạng thái chưa đăng nhập |
| US-03 | Là người mua, tôi muốn đặt nhiều sản phẩm | Chỉ sản phẩm được chọn vào yêu cầu; thành công nhận danh sách mã đơn |
| US-04 | Là người bán, tôi muốn gửi bằng chứng theo mẻ | Mỗi yêu cầu gắn đúng đơn, video và metadata mẻ; có trạng thái chờ/thành công/thất bại |
| US-05 | Là người mua, tôi muốn đối chiếu tổng AI | Hiện số đã đếm, số yêu cầu và kết quả chênh lệch theo dữ liệu backend |
| US-06 | Là người vận hành, tôi muốn duyệt nghiệp vụ có quyền | Backend xác thực vai trò và phạm vi truy cập; ẩn nút trên UI không thay thế kiểm tra quyền |

Đây là các tiêu chí nghiệm thu, không phải bảng kết quả kiểm thử. Kết quả thực thi và giới hạn hiện trạng được trình bày ở các báo cáo sau.

## 3. Phạm vi và yêu cầu chức năng

### 3.1. Phân loại ưu tiên

| Mã | Nhóm tính năng | Chức năng cụ thể | Ưu tiên | Phạm vi và hiện trạng đối chiếu |
|---|---|---|---|---|
| FR-01 | Xác thực | Đăng ký, đăng nhập, làm mới token, đăng xuất | Bắt buộc | Có API và Flutter Provider/repository; dùng JWT, không dùng Firebase hoặc OAuth |
| FR-02 | Hồ sơ | Thông tin cá nhân, liên hệ và địa chỉ | Bắt buộc | Có màn hình và gọi API cập nhật |
| FR-03 | Chợ | Danh sách, tìm kiếm/lọc, chi tiết tin đăng | Bắt buộc | Có màn hình và repository; cần phân biệt dữ liệu server, cache và demo |
| FR-04 | Bán hàng | Tạo/chỉnh sửa tin đăng, gian hàng, đăng ký người bán | Bắt buộc | Có luồng UI và backend liên quan; quyền phụ thuộc vai trò/trạng thái tài khoản |
| FR-05 | Giỏ và checkout | Chọn sản phẩm, địa chỉ, đặt nhiều đơn | Bắt buộc | Giỏ lưu cục bộ; một listing tạo một Order; có cảnh báo chặn mã sản phẩm demo |
| FR-06 | Đơn hàng | Lịch sử, chi tiết, xác nhận và trạng thái | Bắt buộc | Có repository và các màn hình; ma trận chuyển trạng thái cần đánh giá riêng |
| FR-07 | Ví nội bộ | Xem ví, gửi yêu cầu nạp, duyệt nạp | Bắt buộc | Là nghiệp vụ nội bộ trong demo; không có bằng chứng kết nối cổng thanh toán ngân hàng |
| FR-08 | AI theo đơn | Chọn video, tải lên, tạo tác vụ, xem kết quả | Bắt buộc | AI chạy trên dịch vụ Python; Flutter hiện poll chi tiết đơn để cập nhật |
| FR-09 | Nhiều mẻ AI | Bằng chứng và tổng số các mẻ | Bắt buộc | Có metadata proof/mẻ và logic tổng hợp phía backend |
| FR-10 | Trao đổi realtime | Lịch sử chat, STOMP và sự kiện đơn | Nên có | Có mã chat/realtime; cần kiểm tra trên cấu hình triển khai cụ thể |
| FR-11 | Đọc dữ liệu đã tải | Cache listing, đơn và bài viết | Nên có | SQLite ở nền tảng hỗ trợ; không phải đồng bộ ghi nền hoàn chỉnh |
| FR-12 | Quản trị | Duyệt tài khoản/tin/đơn và xử lý tranh chấp | Nên có | Có React quản trị và Flutter admin console |
| FR-13 | Rút tiền | Yêu cầu rút về tài khoản ngân hàng | Ngoài nghiệm thu hiện tại | Repository Flutter chủ động báo chưa hỗ trợ do thiếu API |
| FR-14 | Quét nhanh độc lập | Đếm từ điện thoại ngoài đơn hàng | Định hướng | Không coi AI hub hoặc TODO trong provider là bằng chứng đã hoàn thành |

### 3.2. Quy tắc nghiệp vụ cốt lõi

Backend là nguồn quyết định đối với số dư, tồn kho, tổng tiền, quyền và trạng thái đơn. Checkout hiện tạo một đơn cho mỗi mục sản phẩm; không gộp đơn theo người bán. Các khoản phí phía backend đang cố định ở 50.000đ vận chuyển và 25.000đ AI cho mỗi mục. Phần tổng tiền trên màn hình Flutter còn dùng cách tính ước tính theo nhóm người bán và chưa phản ánh đầy đủ phí AI; đây là điểm cần đồng bộ trước nghiệm thu thanh toán.

Trong phần AI, chỉ các proof thành công và đúng vai trò mới được cộng vào tổng tương ứng. Backend tính mức chênh lệch so với số lượng yêu cầu và sử dụng ngưỡng nghiệp vụ 10% để phân loại kết quả. Ngưỡng này là quy tắc đối soát, không phải tỷ lệ sai số đã đo của mô hình.

Ví là mô phỏng nghiệp vụ trong phạm vi đồ án. Người dùng không được hiểu số dư demo là tiền gửi được bảo đảm bởi một tổ chức thanh toán. Các quyết định chi trả và hoàn tiền cần có kiểm tra trạng thái, quyền và lịch sử giao dịch để tránh thực hiện lặp.

### 3.3. Yêu cầu phi chức năng

| Nhóm | Yêu cầu đặt ra | Cách xác nhận |
|---|---|---|
| Dễ sử dụng | Điều hướng ổn định, hành động chính rõ, có trạng thái chờ và lỗi | Đi qua các kịch bản Buyer/Seller/Admin |
| Bảo mật | Token được quản lý, backend kiểm tra vai trò và quyền trên tài nguyên | Kiểm thử API với token thiếu/sai vai trò/sai chủ sở hữu |
| Nhất quán | Số dư, tồn kho và đơn không được xác nhận theo dữ liệu cũ của UI | Kiểm tra giao dịch backend và làm mới sau thao tác |
| Khả năng bảo trì | Tách màn hình, trạng thái, repository và truy cập API | Rà soát cấu trúc thư mục và phụ thuộc |
| Chịu lỗi mạng | Thông báo lỗi; dữ liệu cache không được nhầm là dữ liệu mới | Tắt dịch vụ/mạng và đối chiếu màn hình |
| Tái lập demo | Chạy được các dịch vụ cùng máy qua localhost | Thực hiện hướng dẫn `docs/run-local.md` |
| Hiệu năng | Không khóa UI khi tải nội dung hoặc chờ AI | Đo bằng công cụ profiling trên thiết bị được ghi rõ |

Không đặt các con số FPS, RAM, độ trễ hoặc độ chính xác như thành tích khi chưa có phép đo. Các chỉ tiêu định lượng sẽ được chốt cùng cấu hình thiết bị và tập dữ liệu thử nghiệm.

## 4. Công nghệ và kiến trúc ban đầu

### 4.1. Lựa chọn công nghệ thực tế

| Tầng | Công nghệ | Vai trò và lý do lựa chọn |
|---|---|---|
| Ứng dụng | Flutter/Dart, Material | Dùng chung phần lớn mã giao diện và nghiệp vụ trình bày |
| Điều hướng/trạng thái | go_router, Provider/ChangeNotifier | Tập trung route và cập nhật UI theo phiên/dữ liệu |
| Gọi mạng | Dio | Interceptor, cấu hình timeout và xử lý API |
| Lưu cục bộ | SQLite/sqflite, SharedPreferences, Flutter Secure Storage | Cache dữ liệu, giỏ và token theo nhu cầu riêng |
| Backend | Java 21, Spring Boot, Spring Security, JPA | Nghiệp vụ tập trung, REST API, xác thực, giao dịch dữ liệu |
| Dữ liệu chính | PostgreSQL | Lưu tài khoản, tin đăng, đơn, proof và giao dịch |
| AI | Python, FastAPI, YOLOv8, OpenCV | Nhận tác vụ và thực hiện phân tích video phía dịch vụ |
| Cập nhật sự kiện | Redis Pub/Sub, WebSocket/STOMP | Tách phát sự kiện backend khỏi kết nối người dùng |
| Media | Cloudinary | Tải video và lưu ảnh bằng chứng trong luồng hiện tại |
| Giao diện web | React, Axios | Giao diện bổ trợ giao dịch và quản trị |

Ứng dụng hiện có các thư mục cấu hình cho nhiều nền tảng. Sự hiện diện của mã cấu hình không chứng minh tất cả nền tảng đã được build, ký và chạy trên thiết bị thật. Đặc biệt, đường xử lý video có dùng `dart:io`, còn SQLite hiện bị bỏ qua trên web; cần đánh giá riêng khả năng tương thích của từng luồng.

### 4.2. Sơ đồ thành phần

```mermaid
flowchart LR
    F[Ứng dụng Flutter] -->|REST và JWT| C[Core Backend]
    W[React Web] -->|REST và JWT| C
    C --> D[(PostgreSQL)]
    C -->|Tác vụ đếm| A[FastAPI và YOLO]
    A -->|Callback kết quả| C
    F -->|Tải video| M[Cloudinary]
    W -->|Tải video| M
    A -->|Đọc video và lưu ảnh| M
    C -->|Sự kiện sau commit| R[(Redis Pub/Sub)]
    R --> G[Realtime Gateway]
    G -->|WebSocket/STOMP| F
    G -->|WebSocket/STOMP| W
```

Sơ đồ thể hiện khả năng kết nối của hệ thống, không hàm ý mọi màn hình Flutter đều nhận kết quả AI qua WebSocket. Màn hình đếm theo đơn đang có bộ định thời đọc lại chi tiết đơn sau mỗi ba giây; chat có kết nối STOMP riêng.

### 4.3. Chuyển từ demo LAN sang một máy

Các thành phần vẫn là những tiến trình riêng nhưng có thể chạy chung máy. Cấu hình mới dùng Core tại `localhost:8080`, AI tại `localhost:8000`, Realtime tại `localhost:8090`, React tại `localhost:3000`, PostgreSQL tại cổng 5432 và Redis tại cổng 6379. Script `scripts/start-local.ps1` chọn dịch vụ cần chạy; hướng dẫn chuẩn bị được ghi ở `docs/run-local.md`.

Việc chuyển sang localhost giảm phụ thuộc IP Wi-Fi cho demo, không biến hệ thống thành ứng dụng offline. Cloudinary vẫn là dịch vụ bên ngoài. Dữ liệu cơ sở dữ liệu trên máy demo cũ cũng không tự xuất hiện ở PostgreSQL của máy hiện tại.

## 5. Thiết kế UI/UX và nguyên mẫu tương tác

### 5.1. Cấu trúc điều hướng

Ứng dụng dùng shell bốn nhánh: Trang chủ, Chợ, Chat và Tài khoản. Các tác vụ cần tập trung như chi tiết sản phẩm, giỏ, checkout, AI theo đơn và ví được mở thành màn hình riêng. Splash kiểm tra phiên trước khi đưa người dùng vào shell. Khách vẫn có thể khám phá; các màn hình/hành động nhạy cảm dùng lời nhắc hoặc AuthGate để dẫn đến đăng nhập.

```mermaid
flowchart TD
    S[Splash: kiểm tra phiên] --> H[Trang chủ]
    H <--> M[Chợ]
    H <--> T[Chat]
    H <--> U[Tài khoản]
    M --> P[Chi tiết sản phẩm]
    P --> L{Đã đăng nhập?}
    L -->|Chưa| I[Đăng nhập / Đăng ký]
    I -->|Quay lại và bấm thêm giỏ| P
    L -->|Có| K[Giỏ hàng]
    K --> C[Xác nhận thanh toán]
    C --> E[Thành công: danh sách mã đơn]
    C --> X[Thông báo lỗi / thiếu thông tin]
    U --> O[Lịch sử và chi tiết đơn]
    O --> A[AI theo đơn: video và bằng chứng]
    U --> V[Ví và yêu cầu nạp]
    M --> B[Gian hàng / tạo tin]
```

### 5.2. Đặc tả bố cục wireframe

| Màn hình | Từ trên xuống dưới | Hành động chính | Trạng thái cần thể hiện |
|---|---|---|---|
| Chợ | Thanh tiêu đề, tìm kiếm/bộ lọc, danh sách thẻ sản phẩm, điều hướng dưới | Mở chi tiết, đổi bộ lọc | Loading, trống, lỗi, dữ liệu demo được phân biệt |
| Chi tiết | Ảnh, tên/loài, người bán, giá, số lượng, thông tin lô | Thêm giỏ hoặc giao dịch | Hết hàng, quyền không phù hợp, dữ liệu chưa tải |
| Giỏ hàng | Sản phẩm theo nhóm xem, chọn mục, đổi số lượng, tổng tạm tính | Sang checkout | Giỏ trống, mục demo hoặc dữ liệu không hợp lệ |
| Checkout | Địa chỉ/liên hệ, sản phẩm, phương thức ví, tổng tiền, nút đặt | Gửi yêu cầu tạo đơn | Thiếu số điện thoại/địa chỉ, đang gửi, backend từ chối |
| Chi tiết đơn | Mã/trạng thái, sản phẩm và số tiền, các bước xử lý, bằng chứng | Xác nhận hoặc thao tác theo vai trò | Có/không có proof, đang chờ, tranh chấp |
| AI theo đơn | Thông tin đơn, tổng đã đếm, danh sách mẻ/video, ảnh kết quả | Chọn video, gửi đếm | Upload, khởi tạo job, PENDING, SUCCESS, FAILED |
| Ví | Số dư, lịch sử, hành động nạp/rút | Gửi yêu cầu nạp | Nạp chờ duyệt; rút chưa được hỗ trợ |

Ngôn ngữ hình ảnh của Flutter sử dụng bảng màu Aqua Crystal: teal chủ đạo `#13ECC8`, nền sáng `#F6F8F8`, chữ đậm `#0F172A` và card trắng. Các token màu, khoảng cách, kiểu chữ tập trung trong `core/theme` để hạn chế sai khác giữa màn hình. Trạng thái không nên được diễn đạt chỉ bằng màu; nhãn chữ cần cho biết người dùng đang chờ gì và bước tiếp theo là gì.

![Wireframe tham chiếu từ các chức năng hiện có](assets/mobile-wireframe.png)

Wireframe trên diễn giải từ mã nguồn, không phải ảnh chụp thiết bị hay ảnh xuất từ Figma.

### 5.3. Kịch bản thao tác nguyên mẫu

Kịch bản đầu tiên bắt đầu ở Chợ khi chưa đăng nhập: mở chi tiết, bấm thêm giỏ, xem lời nhắc đăng nhập, đăng nhập, quay lại sản phẩm và bấm thêm giỏ lần nữa, sau đó mở checkout và nhập thông tin nhận hàng. Kịch bản thứ hai dùng tài khoản người bán: mở Gian hàng, chọn đơn bán, mở AI theo đơn, chọn video, theo dõi kết quả theo mẻ. Kịch bản thứ ba dùng quản trị viên để kiểm tra duyệt nạp hoặc đơn và chứng minh tài khoản quản trị không thực hiện mua bán như người mua thông thường.

Kho mã có màn hình catalog tại route `/preview` để tham chiếu các màn hình. Đây là tài nguyên nội bộ của ứng dụng, không thay thế một liên kết Figma công khai. Nhóm đã cung cấp thiết kế Figma AquaTrade tại liên kết trên bìa. Báo cáo chưa kiểm chứng từng frame thiết kế trong Figma; video demo được nhóm cung cấp trong [thư mục Google Drive](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link). Cần bảo đảm quyền xem của các liên kết trước khi nộp.

## 6. Kế hoạch triển khai và nghiệm thu theo mốc học phần

| Mốc | Mục tiêu | Sản phẩm chứng minh |
|---|---|---|
| Tuần 4 | Chốt bài toán, persona, phạm vi và điều hướng | Báo cáo 1, luồng wireframe, thao tác nguyên mẫu |
| Tuần 8 | Hoàn thiện API và các luồng giao dịch cơ bản | Báo cáo 2, ERD, cấu trúc tầng, demo đặt đơn |
| Tuần 11 | Tích hợp AI, xác định giới hạn cache và kiểm thử | Báo cáo 3, bộ test, kết quả chạy có môi trường rõ |
| Tuần 13 | Tổng hợp, đánh giá và bảo vệ | Báo cáo 4, hướng dẫn chạy, minh chứng và bản phát hành nếu đã tạo |

Lịch trên là cấu trúc mốc của mẫu học phần, không tái tạo nhật ký phát triển thực tế. Hiện trạng đã có phần lớn thành phần cốt lõi; công việc trước nghiệm thu tập trung vào đối chiếu hợp đồng API, loại bỏ mô tả vượt quá khả năng, đồng bộ phí checkout, hoàn thiện kiểm tra chuyển trạng thái và kiểm chứng luồng AI trên cấu hình một máy.

## 7. Rủi ro và giới hạn phạm vi

| Rủi ro | Ảnh hưởng | Biện pháp trong phạm vi đề tài |
|---|---|---|
| Video mờ, ánh sáng/mật độ khác dữ liệu huấn luyện | Kết quả đếm sai | Chuẩn bị video có nhãn thật, ghi điều kiện quay, đánh giá theo từng nhóm |
| Mất kết nối khi upload hoặc callback | Job chờ lâu, kết quả chưa cập nhật | Hiển thị trạng thái rõ; kiểm tra lỗi và khả năng phục hồi |
| Khác nhau giữa phí UI và backend | Người dùng thấy tổng tiền không đúng | Lấy backend làm nguồn quyết định và đồng bộ cách hiển thị |
| Dữ liệu demo lẫn dữ liệu giao dịch | Đơn không hợp lệ hoặc minh chứng gây hiểu nhầm | Dùng UUID thật khi checkout, tách dữ liệu trình bày khỏi kết quả thử nghiệm |
| Cache cũ hoặc đổi tài khoản | Đọc thông tin không còn phù hợp | Không dùng cache làm căn cứ thanh toán; đánh giá phân vùng/xóa cache theo phiên |
| Nhầm cache với offline-first | Kỳ vọng giao dịch khi mất mạng | Ghi rõ hiện chưa có hàng đợi ghi và giải quyết xung đột đồng bộ |
| Khẳng định chạy mọi nền tảng quá sớm | Không tái lập được trên thiết bị | Ghi nền tảng/thiết bị thực nghiệm, chỉ công bố build đã xác nhận |

## 8. Kết quả kỳ vọng và kết luận đề xuất

Kết quả kỳ vọng là một ứng dụng Flutter có luồng mua bán xuyên suốt, dùng chung backend với web và tạo được bằng chứng AI gắn với giao dịch. Đóng góp của đề tài gồm tổ chức giao diện theo vai trò, tích hợp một tác vụ AI dài vào quy trình nghiệp vụ, và kết nối dữ liệu đơn hàng với cơ chế cập nhật trạng thái.

Phiên bản hiện tại tạo nền tảng phù hợp để tiếp tục đánh giá kiến trúc và thực nghiệm. Phạm vi nghiệm thu ưu tiên tính đúng của giao dịch và tính trung thực của bằng chứng; các mục OAuth, ML Kit on-device, đồng bộ ghi offline tự động, rút tiền thực và bản ký phát hành không được xem là đã có chỉ vì xuất hiện trong mẫu báo cáo.

## Phụ lục A. Nguồn đối chiếu trong kho mã

| Nội dung | Tệp/nhóm tệp nguồn |
|---|---|
| Giới thiệu sản phẩm và vai trò tác giả | `README.md` |
| Công nghệ Flutter | `flutter/aquatrade_app/pubspec.yaml` |
| Khởi tạo Provider và repository | `flutter/aquatrade_app/lib/main.dart` |
| Điều hướng, shell và route preview | `flutter/aquatrade_app/lib/core/router/app_router.dart`, `app_routes.dart` |
| Phiên đăng nhập | `flutter/aquatrade_app/lib/providers/auth_provider.dart` |
| Giao diện và gửi checkout | `flutter/aquatrade_app/lib/features/checkout/checkout_confirm_screen.dart` |
| Gọi API đơn hàng, AI và chi trả | `flutter/aquatrade_app/lib/data/repositories/order_repository.dart` |
| Upload/poll AI theo đơn | `flutter/aquatrade_app/lib/features/ai_scan/ai_order_count_screen.dart` |
| Giới hạn rút tiền | `flutter/aquatrade_app/lib/data/repositories/wallet_repository.dart` |
| Bộ nhớ đệm SQLite | `flutter/aquatrade_app/lib/data/services/local/local_service.dart` |
| Quy tắc phí, proof và đơn hàng | `core-backend/src/main/java/com/aquatrade/core/service/impl/OrderServiceImpl.java` |
| Chạy AI và tác vụ nền | `ai-service/api_server.py`, `ai-service/headless_runner.py` |
| Thiết kế màu | `flutter/aquatrade_app/lib/core/theme/app_colors.dart` |
| Cấu hình một máy | `scripts/start-local.ps1`, `docs/run-local.md` |

## Phụ lục B. Thông tin bàn giao

Nhóm Đom đóm gồm Nguyễn Thái Sơn (23IT.EB086), Lê Văn Cảm (23IT.B016) và Phạm Mai Gia Huy (23IT.B081), hướng dẫn bởi TS. Nguyễn Thanh Tuấn. Figma và GitHub đã được nhóm cung cấp trên bìa; video demo tại [Google Drive](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link). Lớp học phần: Phát triển ứng dụng di động đa nền tảng (9). Phân công: Phạm Mai Gia Huy phụ trách Frontend, Nguyễn Thái Sơn phụ trách AI Service, Lê Văn Cảm phụ trách Backend. Ngày nộp và commit/tag dùng bảo vệ sẽ được nhóm chốt.
