# BÁO CÁO 4: TỔNG KẾT ĐỒ ÁN VÀ HỒ SƠ BẢO VỆ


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

<!-- pagebreak -->

## TÓM TẮT ĐỒ ÁN VÀ QUY ƯỚC BẰNG CHỨNG

AquaTrade AI giải quyết một điểm khó trong giao dịch cá giống: người mua và người bán cần thống nhất số lượng giao nhận, nhưng phương thức kiểm đếm thủ công tốn thời gian và khó lưu dấu vết. Sản phẩm kết hợp chợ giao dịch, ví nội bộ, quy trình giữ tiền, xử lý video bằng AI và ảnh bằng chứng theo từng đơn. AI đóng vai trò hỗ trợ kiểm đếm; quyết định giao nhận và duyệt chi trả vẫn có các bước nghiệp vụ của người dùng và quản trị viên.

Ứng dụng Flutter là trọng tâm đa nền tảng của học phần. Web React hỗ trợ thao tác mua bán và quản trị. Spring Boot giữ vai trò trung tâm nghiệp vụ; FastAPI và YOLO/OpenCV phụ trách phân tích video; gateway WebSocket/STOMP nhận sự kiện từ Redis. PostgreSQL lưu dữ liệu giao dịch, còn Cloudinary lưu và phân phối media. Các dịch vụ có thể chạy trên cùng một máy bằng localhost, dù về mặt phần mềm vẫn là nhiều tiến trình.

Hồ sơ sử dụng bốn mức bằng chứng: **đã triển khai** khi có đường thực thi trong mã; **đã kiểm thử** khi có kết quả chạy được ghi nhận; **có log lịch sử** khi chỉ tồn tại tệp huấn luyện/kết quả cũ; **chưa xác nhận** khi chưa có phép đo hoặc sản phẩm bàn giao tương ứng. Một ảnh giao diện, một hàm đã viết và một kịch bản end-to-end thành công là ba loại bằng chứng khác nhau.

Kết quả chạy mới ngày 11/11/2026 xác nhận 30 kiểm thử core backend, 1 kiểm thử realtime và 3 kiểm thử web đạt. Các chỉ số độ chính xác đếm cá thực địa, độ trễ suy luận trên máy demo, RAM và FPS giao diện chưa có benchmark được xác nhận. Báo cáo không dùng các con số minh họa 94,2%, 85 ms, 80% coverage hoặc 60 FPS của biểu mẫu làm kết quả dự án.

<!-- pagebreak -->

## MỤC LỤC

Số trang tham chiếu theo bản PDF đi kèm bộ hồ sơ.

1. Chương 1. Giới thiệu và không gian bài toán - trang 4.
2. Chương 2. Yêu cầu và trải nghiệm di động - trang 6.
3. Chương 3. Thiết kế hệ thống và mã nguồn - trang 9.
4. Chương 4. AI, bằng chứng số và dữ liệu cục bộ - trang 14.
5. Chương 5. Kiểm thử và đánh giá - trang 18.
6. Chương 6. Kết luận và hướng phát triển - trang 22.
7. Phụ lục A. Triển khai demo một máy - trang 24.
8. Phụ lục B. Kịch bản bảo vệ - trang 26.
9. Phụ lục C. Nghiệm thu và bàn giao - trang 29.
10. Phụ lục D. Bằng chứng và tài liệu tham khảo - trang 31.

**Thuật ngữ sử dụng**

| Thuật ngữ | Ý nghĩa trong đồ án |
|---|---|
| Listing | Tin đăng/lô cá giống được chào bán |
| Order | Đơn giao dịch của một listing và một người mua |
| Escrow | Cơ chế giữ tiền trong sổ cái/ví nội bộ của hệ thống demo |
| Digital proof | Bản ghi kiểm đếm của một mẻ, gắn với đơn và vai trò |
| Batch | Một lần kiểm đếm video, có tên và số thứ tự |
| Callback | Yêu cầu AI gửi kết quả về endpoint nội bộ của core |
| Realtime | Truyền sự kiện để giao diện cập nhật khi có thay đổi |
| Cache | Bản sao cục bộ phục vụ đọc dữ liệu; không tự đồng nghĩa với đồng bộ ngoại tuyến |

<!-- pagebreak -->

## CHƯƠNG 1. GIỚI THIỆU VÀ KHÔNG GIAN BÀI TOÁN

### 1.1. Bối cảnh và vấn đề thực tiễn

Trong mua bán cá giống, giá trị đơn hàng phụ thuộc đáng kể vào số lượng. Cá có kích thước nhỏ, bơi liên tục và có thể che khuất nhau khi quay video. Việc đếm bằng mắt hoặc ước lượng theo thể tích dễ dẫn tới khác biệt giữa số lượng chào bán và số lượng nhận được. Khi phát sinh tranh chấp, tin nhắn và lời xác nhận rời rạc khó tạo thành một hồ sơ có thể đối chiếu.

Một ứng dụng giao dịch chỉ có chức năng đăng tin và đặt hàng chưa giải quyết được vấn đề này. Nhóm lựa chọn bổ sung bước kiểm đếm bằng AI và lưu ảnh bằng chứng trong cùng ngữ cảnh đơn hàng. Người mua có thể theo dõi số lượng đã đếm, người bán gửi nhiều mẻ nếu một video chưa đủ, quản trị viên xem thông tin trước khi duyệt chi trả hoặc xử lý tranh chấp.

Đối tượng thụ hưởng gồm người nuôi cần mua cá giống, cơ sở cung cấp và người quản trị sàn. Đồ án không đưa ra kết luận rằng công nghệ có thể thay thế chuyên gia thủy sản hoặc bảo đảm sức khỏe đàn cá. Một số chỉ số sức khỏe trong payload hiện là dữ liệu cố định để minh họa, nên không sử dụng làm bằng chứng chuyên môn.

### 1.2. Câu hỏi và mục tiêu nghiên cứu ứng dụng

- Có thể liên kết kết quả thị giác máy tính với một đơn giao dịch và từng mẻ kiểm đếm hay không?
- Có thể tổ chức một quy trình giữ tiền, xác nhận và duyệt chi trả có lịch sử giao dịch hay không?
- Flutter có thể sử dụng chung backend với web để hỗ trợ các luồng chính hay không?
- Làm thế nào để thông báo trạng thái AI và đơn hàng mà không phụ thuộc hoàn toàn vào thao tác tải lại trang?

Mục tiêu của sản phẩm là tạo một nguyên mẫu tích hợp có thể giải thích, tái lập và kiểm thử ở cấp đồ án. Hiệu quả thương mại và mức cải thiện so với kiểm đếm thủ công cần một nghiên cứu thực địa riêng.

<!-- pagebreak -->

### 1.3. Đối tượng sử dụng và tình huống điển hình

**Người mua:** cần tìm đúng loài, vùng cung cấp, mức giá và số lượng; mong biết tiền đang ở trạng thái nào và số lượng được xác nhận bằng cách nào. Một người mua có thể duyệt chợ khi chưa đăng nhập, sau đó đăng nhập để thêm giỏ, thanh toán và theo dõi đơn. Rào cản chính là niềm tin vào thông tin người bán và sự khác biệt giữa số lượng thỏa thuận với số lượng thực nhận.

**Người bán:** cần đăng tin kèm ảnh, quản lý tồn kho, theo dõi đơn và gửi video làm bằng chứng. Khi một đơn lớn phải chia nhiều mẻ, hệ thống cần cộng các lần đếm thành công thay vì ghi đè một kết quả duy nhất. Người bán cũng cần thấy các mẻ lỗi để không nhầm kết quả chưa hoàn thành với kết quả đã được xác nhận.

**Quản trị viên:** xử lý tin đăng chờ duyệt, yêu cầu nạp tiền, tài khoản và các bước tài chính. Vai trò này có giao diện tổng hợp nhưng quyền của từng API vẫn phải được kiểm tra ở server. Có một màn hình quản trị không có nghĩa mọi endpoint chi tiết đơn đều tự cho phép admin truy cập.

| Tình huống | Kết quả mong muốn |
|---|---|
| Khách xem một sản phẩm | Xem được thông tin công khai, chưa phát sinh giao dịch |
| Người mua thanh toán nhiều sản phẩm | Nhận danh sách nhiều đơn, một listing cho mỗi Order |
| Người bán gửi mẻ thứ hai | Có proof mới và số lượng cộng dồn từ các mẻ thành công |
| AI lỗi xử lý | Hiển thị thất bại của proof và không cộng vào tổng |
| Người mua nhận hàng | Xác nhận theo quyền và trạng thái cho phép |
| Admin duyệt chi | Ghi nhận tiền hàng cho người bán và phí AI theo logic hiện hành |

### 1.4. Phạm vi và đóng góp

Đóng góp chính là kết nối nghiệp vụ mua bán với AI và realtime trong một hệ thống thống nhất. Phạm vi không bao gồm cổng thanh toán ngân hàng thực, chứng nhận chất lượng cá, đồng bộ chỉnh sửa ngoại tuyến hay cam kết bất biến bằng blockchain. Nhóm gồm Nguyễn Thái Sơn, Lê Văn Cảm và Phạm Mai Gia Huy. Theo phân công nhóm xác nhận: Phạm Mai Gia Huy phụ trách Frontend; Nguyễn Thái Sơn phụ trách AI Service; Lê Văn Cảm phụ trách Backend.

<!-- pagebreak -->

## CHƯƠNG 2. PHÂN TÍCH YÊU CẦU VÀ THIẾT KẾ TRẢI NGHIỆM

### 2.1. Yêu cầu chức năng và mức hoàn thành

| Mã | Yêu cầu | Hiện trạng theo mã nguồn |
|---|---|---|
| FR01 | Đăng ký, đăng nhập, khôi phục phiên | Có JWT, refresh token và quản lý trạng thái phiên |
| FR02 | Duyệt/lọc tin đăng | Có listing API và giao diện Flutter/React |
| FR03 | Đăng tin, duyệt tin | Có; listing mới ở PENDING_REVIEW |
| FR04 | Giỏ hàng và checkout | Có giỏ cục bộ, checkout tạo một đơn cho mỗi item/listing |
| FR05 | Ví và nạp tiền | Có yêu cầu nạp PENDING, admin duyệt; chưa phải ngân hàng thực |
| FR06 | Giữ tiền và duyệt chi trả | Có service và lịch sử Transaction |
| FR07 | Gửi video, đếm nhiều mẻ | Có proof theo batch và cộng tổng mẻ thành công |
| FR08 | Tin nhắn theo đơn | Có REST, repository/provider và tích hợp realtime |
| FR09 | Khiếu nại và phản hồi | Có, nhưng đang tồn tại hai đường xử lý cần hợp nhất |
| FR10 | Đọc cache cục bộ | Có SQLite ở nền tảng hỗ trợ; web không dùng SQLite này |
| FR11 | Rút tiền thực | Chưa hoàn thành; repository Flutter chặn thao tác chưa hỗ trợ |

Mức hoàn thành ở bảng là đánh giá triển khai, không phải biên bản nghiệm thu end-to-end. Chẳng hạn có API chat và kết nối STOMP chưa chứng minh mọi tình huống mất mạng hoặc hết hạn token đã được xử lý xuyên suốt.

### 2.2. Yêu cầu phi chức năng

Hệ thống cần kiểm tra quyền ở backend, biểu diễn số tiền bằng BigDecimal, lưu giá mua tại thời điểm chốt đơn và không phát sự kiện thành công trước khi transaction commit. Giao diện cần hiển thị trạng thái đang tải/lỗi/rỗng, giải thích một giỏ có thể tạo nhiều đơn và không trình bày dữ liệu mock như số liệu vận hành thật. Các mục tiêu hiệu năng phải được đo trên cấu hình cụ thể thay vì lấy số từ biểu mẫu học phần.

<!-- pagebreak -->

### 2.3. Tổ chức màn hình và điều hướng di động

Flutter tổ chức các màn theo tính năng và dùng GoRouter. Các tab chính là Home, Chợ, Tin nhắn và Tài khoản; các luồng toàn màn hình gồm giỏ hàng, checkout, ví, đơn hàng, đăng tin, đăng ký người bán và quét AI. Hub AI dẫn người dùng tới các đơn có liên quan thay vì tạo kết quả kiểm đếm không gắn ngữ cảnh.

![Bản đồ điều hướng Flutter theo mã nguồn](assets/mobile-flow.png)

**Hình 2.1.** Sơ đồ khái quát các nhóm màn đã có trong mã; không phải ảnh chụp thiết bị hay prototype Figma.

Route `/splash` giữ vai trò chờ khôi phục phiên. Người dùng đã đăng nhập được trả về trang phù hợp, trong khi guest có thể xem nội dung công khai. Các đường dẫn như `/market`, `/product/:id`, `/orders/detail`, `/wallet` và `/ai-scan/orders/...` thể hiện rõ ngữ cảnh, giúp tránh lưu trạng thái điều hướng chỉ trong biến của một màn hình.

Khi sản phẩm có nhiều vai trò, giao diện phải phản ánh vai trò để giảm thao tác sai; tuy nhiên việc ẩn nút không thay thế kiểm tra ở server. Đây là nguyên tắc được dùng xuyên suốt thiết kế checkout, khởi chạy AI và quản trị tài chính.

<!-- pagebreak -->

### 2.4. Thiết kế trải nghiệm phiên và trạng thái ngoại lệ

Guest được xem Home, Chợ và chi tiết sản phẩm. Khi mở các màn cần phiên như ví hoặc đơn hàng, ứng dụng hiển thị `AuthGateView`. Khi bấm hành động ngay trên sản phẩm, ứng dụng dùng sheet mời đăng nhập, lưu URL quay lại trong tham số điều hướng. Hành động chưa được tự chạy lại sau đăng nhập; người dùng bấm lại để xác nhận ý định.

Thiết kế này giữ được cơ hội khám phá trước khi yêu cầu đăng nhập, đồng thời không gửi thừa các API nhạy cảm khi chưa có phiên. `ApiService` dùng Dio để đính kèm token và xử lý refresh; `AuthProvider` nhận tín hiệu khi phiên không thể phục hồi. Secure storage được dùng cho thông tin phiên ở Flutter, khác với web React dùng localStorage.

| Trạng thái | Phản hồi UI nên thể hiện |
|---|---|
| Đang khôi phục phiên | Splash, chưa kết luận người dùng đã đăng xuất |
| Chưa đăng nhập | Nội dung công khai hoặc lời mời đăng nhập đúng ngữ cảnh |
| API đang tải | Loading, tránh gửi lặp thao tác tài chính |
| Danh sách trống | Empty state giải thích chưa có dữ liệu |
| AI proof PENDING | Chưa có số đếm cuối cùng; không cộng vào tổng thành công |
| AI proof FAILED | Nêu lỗi và cho phép kiểm tra/gửi lại theo điều kiện nghiệp vụ |
| Phiên hết hạn | Yêu cầu đăng nhập, không chuyển thành dữ liệu đơn giả |

Giao diện checkout đã có hướng biểu diễn nhiều orderId, nhưng phần ước tính phí của Flutter cần đồng bộ với backend. Một số dashboard/market vẫn có fallback minh họa. Vì vậy sản phẩm cần rà soát nhãn dữ liệu và tổng tiền trước khi dùng làm bằng chứng nghiệm thu.

### 2.5. Nguyên tắc thiết kế và prototype

Các nhóm theme, typography, spacing và widget dùng chung trong Flutter giúp duy trì bố cục nhất quán. Nhóm đã cung cấp link Figma AquaTrade trên bìa. Báo cáo chưa truy xuất được các frame để kiểm chứng chi tiết; sơ đồ trong tài liệu được dựng từ mã route, không phải ảnh xuất Figma. Video demo sẽ được nhóm bổ sung sau.

<!-- pagebreak -->

## CHƯƠNG 3. THIẾT KẾ HỆ THỐNG VÀ TỔ CHỨC MÃ NGUỒN

### 3.1. Kiến trúc tổng thể

AquaTrade AI là hệ thống hướng dịch vụ với nghiệp vụ tập trung trong core backend. Tách AI giúp cô lập thư viện Python và tải xử lý video. Tách realtime giúp nhận sự kiện từ Redis và đẩy thông báo tới các client. Sự phân tách này không tự tạo ra mức độc lập dữ liệu hay khả năng vận hành của một nền tảng microservices hoàn chỉnh.

![Kiến trúc triển khai AquaTrade AI](assets/system-architecture.png)

**Hình 3.1.** Quan hệ giữa các thành phần chính. Các khối dịch vụ có thể cùng chạy trên một máy; Cloudinary là dịch vụ ngoài máy.

Flutter và React gọi REST API tới core. Core truy cập PostgreSQL và gửi công việc sang AI. AI trả callback về core với thông tin đơn/proof. Core cập nhật dữ liệu rồi công bố sự kiện qua Redis; gateway chuyển sự kiện sang các topic đơn hàng, thông báo người dùng và quản trị. Cloudinary phục vụ tải lên và truy cập ảnh/video trong các bước media.

Lựa chọn một máy cho demo giảm phụ thuộc IP LAN, nhưng không loại bỏ nhu cầu cấu hình đúng cổng, database và thư viện. Mất Internet vẫn ảnh hưởng media Cloudinary dù mọi tiến trình nội bộ đang chạy.

<!-- pagebreak -->

### 3.2. Tổ chức Flutter và backend

Flutter có luồng phụ thuộc thực tế: Screen/Widget gọi Provider, Provider dùng Repository, Repository gọi ApiService hoặc LocalService. `main.dart` tạo các service, repository và provider bằng dependency injection thủ công kết hợp MultiProvider. `ChangeNotifier` thông báo giao diện khi trạng thái thay đổi. Có model dữ liệu trong `data/models`, nhưng chưa có tầng domain với use-case và repository interface độc lập cho mọi tính năng.

Vì vậy báo cáo dùng thuật ngữ **kiến trúc phân lớp**, có tách UI và data, thay vì tuyên bố Clean Architecture đã được áp dụng đầy đủ. Hướng dẫn Flutter chính thức cũng phân biệt UI/data và coi domain là lớp bổ sung tùy nhu cầu; đồ án tham khảo nguyên tắc tách trách nhiệm này, không suy ra mọi khuyến nghị đã được triển khai [TK1].

| Lớp | Trách nhiệm | Ví dụ |
|---|---|---|
| Presentation | Hiển thị và nhận thao tác | `features/orders`, `features/ai_scan`, widgets |
| State | Trạng thái phiên/danh sách/hành động | `AuthProvider`, `OrderProvider`, `ChatProvider` |
| Repository | Ánh xạ dữ liệu, phối hợp nguồn | `OrderRepository`, `ListingRepository` |
| Remote | HTTP và xác thực phiên | Dio `ApiService` |
| Local | Cache và dữ liệu trên thiết bị | SQLite `LocalService`, `CartRepository` |
| Backend controller | Nhận request, validation và quyền API | `OrderController`, `WalletController` |
| Backend service | Quy tắc nghiệp vụ/transaction | `OrderServiceImpl`, `WalletServiceImpl` |
| Persistence | Entity và truy vấn | JPA domain/repository, PostgreSQL |

Core dùng Java 21, Spring Boot 3.1.5; realtime dùng Spring Boot 3.3.6 theo hai tệp pom. React dùng React 19, Axios và STOMP client. Python requirements chứa nhiều khoảng phiên bản mở nên chưa bảo đảm một môi trường suy luận tái lập tuyệt đối.

<!-- pagebreak -->

### 3.3. Mô hình dữ liệu

![Mô hình quan hệ nghiệp vụ cốt lõi](assets/domain-erd.png)

**Hình 3.2.** ERD rút gọn từ entity JPA; không thay thế toàn bộ schema vật lý.

User có thể sở hữu nhiều listing và mua nhiều order. Listing có ảnh và có thể được đặt trong nhiều order; mỗi order trỏ tới một listing và giữ `unitPriceAtPurchase` để giá lịch sử không phụ thuộc thay đổi giá đăng bán. DigitalProof lưu vai trò người kiểm đếm, thông tin mẻ, video, ảnh AI, số đếm, hash và trạng thái. Transaction gắn với user, có thể gắn order, lưu loại, số tiền và số dư sau giao dịch. RefreshToken phục vụ phiên; CMSPost, ChatMessage, Review, Dispute và SystemTreasury phục vụ các nhóm nghiệp vụ khác.

| Entity | Trường/quan hệ có ý nghĩa |
|---|---|
| Listing | seller, species, province, availableQuantity, pricePerFish, status |
| Order | buyer, listing, finalQuantity, totalPrice, status, version |
| DigitalProof | order, proofRole, batchIndex, batchName, aiFishCount, proofHash |
| Transaction | user, order, type, status, amount, postBalance |
| SystemTreasury | Tổng doanh thu nền tảng trong mô hình hiện tại |

Order và User có version để hỗ trợ phát hiện cập nhật đồng thời. Listing hiện chưa có `@Version`, dù một comment checkout nói tới optimistic locking theo listing. Đây là khác biệt cần sửa ở triển khai trước khi kết luận tồn kho được bảo vệ đầy đủ dưới tải đồng thời. SQLite trên thiết bị là mô hình cache rút gọn, không phải bản sao đầy đủ của PostgreSQL.

<!-- pagebreak -->

### 3.4. Quy trình đơn hàng và dòng tiền

Checkout tạo N order cho N item/listing; giao diện có thể nhóm theo người bán để trình bày nhưng không làm thay đổi nguyên tắc lưu đơn. Với đơn trả tiền ngay, service kiểm tra quyền mua, không cho tự mua hàng của mình, kiểm tra lượng còn lại và số dư. Tiền bị trừ khỏi ví và có transaction ESCROW_LOCK. Nhánh kiểm tra trước có thể tạo PENDING và chưa trừ tiền ngay.

**Công thức theo checkout hiện tại:**

```text
Tiền hàng = giá mua một con × số lượng
Tổng một đơn = tiền hàng + 50.000đ vận chuyển + 25.000đ AI
Tổng giỏ trả ngay = tổng các đơn không thuộc nhánh precheck-only
```

Ví dụ minh họa tính toán, không phải giao dịch thật: 1.000 con ở mức 1.000đ/con tạo tổng 1.075.000đ. Theo `approvePayout`, người bán nhận 1.000.000đ; nền tảng ghi nhận phí AI 25.000đ; 50.000đ vận chuyển được xem là khoản dành cho đơn vị giao hàng ngoài hệ thống, chưa có sổ chi trả shipper tương ứng. Không dùng biến cấu hình commission 5% để mô tả đường chi trả này vì mã hiện tại không áp dụng nó tại đây.

Các trạng thái enum gồm PENDING, IN_VIDEO_CALL, COUNTING_AI, ESCROW_LOCKED, PENDING_ADMIN_REVIEW, PREPARING, SHIPPING, DELIVERED, AI_VERIFIED, READY_TO_PAYOUT, COMPLETED, DISPUTED và CANCELLED. Có enum không đồng nghĩa mọi chuyển trạng thái đã được giới hạn bằng state machine.

`completeOrder` cho người mua xác nhận ở một số trạng thái và đưa đơn về READY_TO_PAYOUT. `approvePayout` kiểm tra admin và trạng thái trước khi cộng ví người bán, ghi transaction và chốt COMPLETED. Một số chuyển COUNTING_AI/AI_VERIFIED trong nhánh AI hiện bị comment; không mô tả callback luôn tự chuyển đơn sang AI_VERIFIED.

<!-- pagebreak -->

### 3.5. Xác thực, phân quyền và ranh giới tin cậy

Core xác thực người dùng bằng JWT và dùng BCrypt cho mật khẩu. Spring Security cấu hình đường công khai cho auth, nội dung listing/post đọc và một số tài nguyên; API admin được giới hạn theo role. `@EnableMethodSecurity` và `@PreAuthorize` bổ sung quyền cấp phương thức. Kiểm tra chủ sở hữu được thực hiện trong service như truy cập đơn và khởi chạy AI. Đây là phân quyền tầng ứng dụng, không phải RLS của PostgreSQL [TK2].

Endpoint nội bộ nằm dưới `/api/v1/internal/` được `InternalApiKeyFilter` kiểm tra header `X-Internal-Secret`. Dù URL này được permitAll ở SecurityFilterChain, request vẫn cần đi qua filter riêng. Báo cáo không đưa giá trị secret, mật khẩu hoặc khóa Cloudinary vào tài liệu nộp.

Realtime có khả năng xác thực CONNECT và kiểm tra SUBSCRIBE theo user/topic. Tuy nhiên `auth-enabled` và `subscription-guard-enabled` mặc định false; script local mới bật Redis và core access check, chưa bật hai cờ bảo vệ đó. Do đó chỉ mô tả đây là cơ chế có sẵn, chưa khẳng định demo hiện đang bảo vệ mọi subscription.

| Ranh giới | Kiểm tra hiện có | Phần cần tăng cường |
|---|---|---|
| Client → core | JWT, role và ownership ở các đường nghiệp vụ | Rà soát đầy đủ chuyển trạng thái |
| AI → core | Secret header nội bộ | Chữ ký nội dung, chống replay, idempotency |
| Client → realtime | Có interceptor và guard tùy cấu hình | Bật cờ, đồng bộ JWT và kiểm thử người ngoài đơn |
| Core → PostgreSQL | Transaction và version trên một số entity | Migration schema và khóa tồn kho |
| API AI → URL media | Nhận URL/file để xử lý | Hạn chế nguồn tải, kích thước và số job đồng thời |

<!-- pagebreak -->

## CHƯƠNG 4. AI, BẰNG CHỨNG SỐ VÀ DỮ LIỆU CỤC BỘ

### 4.1. Pipeline xử lý video và kiểm đếm

AI dùng FastAPI nhận công việc, tải video HTTP về máy rồi xử lý bằng `FishCounter`. Model được nạp từ `models/best.pt`. API kiểm tra worker Celery; có worker thì đưa vào task, không có thì chạy `headless_runner` trong thread nền. Các tệp PyQt5 vẫn tồn tại cho giao diện desktop, nhưng không dùng mô tả PyQt5 làm đường thực thi duy nhất của API hiện tại.

![Luồng công việc AI và callback](assets/ai-pipeline.png)

**Hình 4.1.** Sơ đồ xử lý ở mức nghiệp vụ. Kết quả chỉ được coi là bằng chứng thành công sau khi core tiếp nhận và lưu.

Các bước gồm tiền xử lý khung hình, suy luận, lọc detection, thu thập lịch sử số đếm và tổng hợp khi kết thúc. Nhánh statistical dùng percentile 95 của các giá trị dương để ước lượng số lượng ổn định. Các thành phần tracker, Kalman và re-identification tồn tại trong mã, nhưng không suy ra rằng số ID tích lũy luôn là kết quả được dùng trong headless: runner chủ động chọn statistical.

Percentile 95 giúp giảm ảnh hưởng của khung hình bị che khuất khi số đếm thấp tạm thời. Ngược lại, nếu có false positive kéo dài, percentile cao có thể giữ sai số dư. Vì vậy thuật toán cần đánh giá trên video có ground truth và điều kiện quay xác định, không chỉ dựa vào một lần chạy trông hợp lý.

<!-- pagebreak -->

### 4.2. Kiểm đếm nhiều mẻ và đối soát

Một DigitalProof có thể thuộc SELLER hoặc BUYER. Backend lưu batchIndex, batchName và batchExpectedQuantity; kết quả thành công của từng vai trò được cộng riêng. Những proof PENDING/FAILED không được tính vào tổng số đếm thành công. Cách làm này hỗ trợ một đơn chia nhiều video, đồng thời tránh ghi đè lịch sử bằng một trường số đếm duy nhất.

Với số lượng dự kiến Q và tổng đếm thành công S, backend tính tiến độ, phần trăm sai lệch và nhãn kiểm định. Tiến độ bị chặn tối đa 100%, nên cần đọc thêm S và sai lệch để phát hiện đếm vượt. Ngưỡng sai lệch trong mã là 10%; đây là quy tắc ứng dụng, không phải độ chính xác mô hình được đo.

| Điều kiện theo logic hiện tại | Nhãn kiểm định |
|---|---|
| Tổng đếm không dương | NO_PROOF |
| Sai lệch sau làm tròn bằng 0 | MATCHED |
| Sai lệch sau làm tròn không quá 10% | ACCEPTABLE |
| Thiếu và vượt ngưỡng | NEEDS_MORE |
| Dư và vượt ngưỡng | NEEDS_REVIEW |

Ví dụ minh họa: đơn 1.000 con có hai mẻ thành công 420 và 480 thì tổng là 900, tiến độ 90%, sai lệch 10% và được xếp ACCEPTABLE. Nếu tổng 850 thì nhãn NEEDS_MORE. Phép làm tròn trong backend ảnh hưởng các trường hợp biên, cần ca kiểm thử riêng khi dùng để quyết định tài chính.

Callback không đủ để khẳng định mọi giao dịch đã sẵn sàng giải ngân. Việc xác nhận của người mua, trạng thái đơn và quyền admin vẫn phải được kiểm tra bằng các hàm nghiệp vụ liên quan. Không dùng một badge AI xanh thay thế các điều kiện này.

<!-- pagebreak -->

### 4.3. Bằng chứng số và giới hạn diễn giải AI

Proof lưu URL video/ảnh, số lượng, vai trò, mẻ và chuỗi SHA-256. Hash được tạo từ các giá trị nghiệp vụ như order, proof và số đếm; nó hỗ trợ định danh kết quả nhưng không chứng minh ảnh/video gốc chưa bị thay đổi theo nghĩa một chữ ký số độc lập. Hệ thống hiện không phải blockchain và chưa có chuỗi lưu ký bằng chứng hoàn chỉnh.

Trường `healthScore=98`, `qualityStatus=NORMAL` trong callback và chuỗi sức khỏe 98,5% ở một đường status là giá trị cố định. Không được gọi đó là kết quả chẩn đoán sức khỏe từ mô hình. Mã có phân tích hoạt động, sinh khối và tăng trưởng, nhưng việc các chỉ số này có được hiệu chuẩn sinh học và đi qua đầy đủ API tới màn hình hay không cần nghiên cứu riêng.

| Kết quả | Có thể khẳng định | Chưa thể khẳng định |
|---|---|---|
| Số đếm | Thuật toán tạo được giá trị từ video | Sai số thực địa ổn định dưới mọi điều kiện |
| Sinh khối | Có công thức theo diện tích và hệ số | Khối lượng cân thực chính xác khi chưa hiệu chuẩn |
| Hash | Có SHA-256 của chuỗi kết quả | Bằng chứng bất biến hoặc chữ ký của bên thứ ba |
| Ảnh AI | Có ảnh minh họa detection/bằng chứng | Ảnh tự chứng minh toàn bộ số lượng đã giao |
| Sức khỏe | Có trường dữ liệu cho UI | Chẩn đoán sức khỏe/vệ sinh thủy sản đã được kiểm định |

Các khác biệt file job theo order và theo order+proof, đường Celery thiếu proofId ở một số chỗ và file kết quả dùng chung cần được chuẩn hóa trước khi chạy nhiều mẻ đồng thời. Đoạn tự remap callback localhost sang IP LAN cũ đã được loại bỏ trong thay đổi chạy một máy; không suy ra các vấn đề concurrency khác cũng đã được giải quyết.

<!-- pagebreak -->

### 4.4. Realtime và khả năng phục hồi

Core tạo sự kiện cho AI bắt đầu/xong/lỗi, thay đổi trạng thái, khiếu nại, chat và chi trả. `RealtimeEventPublisher` đăng ký gửi sau commit nếu có transaction synchronization. Điều này tránh thông báo một thay đổi mà database cuối cùng rollback. Gateway kiểm tra envelope rồi định tuyến tới `/topic/orders/{orderId}`, topic quản trị hoặc topic thông báo cá nhân.

React client có cơ chế kết nối lại, đăng ký lại và loại sự kiện trùng theo định danh. Tuy nhiên Redis Pub/Sub dùng mô hình giao nhận at-most-once; subscriber ngắt kết nối có thể bỏ lỡ sự kiện [TK3]. Publisher hiện ghi log khi gửi lỗi, chưa có outbox bền vững. Vì vậy REST/database là nguồn đối chiếu trạng thái, còn realtime giúp giảm thời gian chờ cập nhật.

Thiết kế phát triển tiếp là khi client kết nối lại, tải trạng thái đơn hiện tại từ REST; dùng eventId để loại trùng và version/timestamp để tránh ghi đè dữ liệu mới bằng event cũ. Những nội dung này là định hướng tăng cường, không mô tả như đã triển khai toàn bộ.

### 4.5. Cache, giỏ hàng và giới hạn offline

Flutter có LocalService tạo bảng listings, orders và posts. Trên web, getter database trả null; không có SQLite persistence qua lớp này. Giỏ hàng lưu cục bộ riêng. Một số repository ưu tiên gọi mạng theo `forceRefresh`, nên cache hiện chưa phải bộ máy offline-first đầy đủ.

Không có bằng chứng về hàng đợi mutation bền vững, tự retry nền, giải quyết xung đột Last-Write-Wins hoặc đồng bộ tiền khi offline. Với đơn hàng và ví, hệ thống nên yêu cầu server xác nhận để giữ tính nhất quán. Cache chỉ nên hỗ trợ xem lại dữ liệu và phải cho người dùng biết khi dữ liệu đã cũ.

<!-- pagebreak -->

## CHƯƠNG 5. KIỂM THỬ, ĐÁNH GIÁ VÀ GIỚI HẠN

### 5.1. Chiến lược kiểm thử

Kiểm thử được chia theo ranh giới: unit cho tính toán và mapping; service/controller cho quyền và nghiệp vụ; integration cho wiring Spring/database test; smoke realtime cho endpoint và định tuyến; UI/widget cho giao diện; end-to-end cho giao dịch chạy qua các dịch vụ thật. Mỗi mức trả lời một câu hỏi khác nhau. Mockito trả kết quả AI giả lập không xác nhận model YOLO đã chạy đúng trên video.

| Nhóm | Nội dung được bao phủ trong mã kiểm thử |
|---|---|
| Core service | Tạo đơn, quyền truy cập đơn, callback và sự kiện |
| Core security | Internal API key hợp lệ/không hợp lệ |
| Core realtime | Factory, publisher, chat event và sau commit |
| Core controller | Order, chat và internal realtime API |
| Realtime smoke | Context, health và phát sự kiện thử |
| React | Smoke App và client realtime |
| Flutter | Router, account/admin, cart, checkout, chat, market, order, wallet |
| Python riêng khi lập hồ sơ | Sáu phép kiểm tra thuật toán trích từ mã, không nạp model |

Core test dùng H2 theo profile test. H2 giúp kiểm thử độc lập với PostgreSQL, nhưng không thay thế xác nhận các câu SQL PostgreSQL và migration khi triển khai thật. Realtime smoke cũng không có nghĩa hệ thống đã kiểm thử Redis bị ngắt hoặc tất cả subscription trái quyền.

Số lượng test đạt thể hiện các ca đã được thực thi, không phải tỷ lệ coverage. Hồ sơ chưa có báo cáo JaCoCo/LCOV/Flutter coverage xác nhận bao phủ >=80%.

<!-- pagebreak -->

### 5.2. Kết quả kiểm tra mới và khả năng tái lập

Kết quả được thực hiện trên workspace ngày 11/11/2026, với Java 21.0.4 và cache thư viện Maven có sẵn. Core và realtime chạy `mvn -o test`; web chạy Jest không watch. Trạng thái checkout có thay đổi cấu hình localhost chưa commit, vì vậy kết quả mô tả workspace hiện tại, không chỉ commit gốc.

| Kiểm tra | Kết quả ghi nhận | Phạm vi |
|---|---|---|
| Core backend | 30 tests, 0 failure, 0 error, 0 skipped | JUnit/Spring test, khoảng 33,4 giây cho Maven |
| Realtime service | 1 test, 0 failure, 0 error, 0 skipped | Smoke test, khoảng 20,7 giây cho Maven |
| Web React | 2 suites, 3 tests đều đạt | Jest, khoảng 17,3 giây |
| Python thuật toán riêng | 6 checks đạt | Không tải best.pt, không kiểm thử video/callback thật |
| Flutter | Chưa xác nhận; lệnh không trả kết quả, đã dừng | Không suy diễn từ test source thành kết quả chạy |
| Web production build | Thành công, có cảnh báo ESLint/Browserslist | Không thay thế kiểm thử nghiệp vụ end-to-end |

Sáu check Python được tạo để đối chiếu percentile và sinh khối trên dữ liệu nhỏ. Chúng không nằm trong số 30 kiểm thử Java và không chứng minh chất lượng mô hình. Các tệp XML Surefire và evidence JSON của bộ báo cáo lưu tên test, số lượng và trạng thái để đối chiếu.

Các thời gian ở bảng là thời lượng chạy bộ công cụ trong phiên, không phải latency API hay inference. Không lấy tổng thời gian Maven/Jest làm chỉ số trải nghiệm người dùng.

<!-- pagebreak -->

### 5.3. Kết quả huấn luyện lịch sử và kế hoạch benchmark

**Kết quả mô hình do nhóm xác nhận:** mAP >95%. Đây là chỉ số đánh giá phát hiện đối tượng của mô hình, không phải độ chính xác đếm cá theo video. Nhóm chưa nêu riêng ngưỡng IoU của chỉ số xác nhận này; các giá trị mAP@0.50 và mAP@0.50:0.95 có log được trình bày riêng để tránh đánh đồng.

Trong thư mục AI có kết quả các lần huấn luyện segmentation trước đây. Ở epoch 50 của train2, box mAP@0.50 là 0,95506 và mAP@0.50:0.95 là 0,75677. Ở dòng cuối train4, epoch 5, các giá trị box tương ứng là 0,97154 và 0,63886; mask mAP tương ứng 0,93638 và 0,49617. Đây là số từ CSV lịch sử, không phải phép đánh giá mới của model đang chạy.

Phân biệt ba đại lượng là cần thiết: mAP đo chất lượng detection/segmentation; sai số đếm đo chênh lệch số lượng theo clip; ngưỡng 10% là chính sách đối soát của ứng dụng. Không chuyển mAP 0,97 thành tuyên bố đếm cá chính xác 97%. Chưa có manifest nối một cách chắc chắn log train với `models/best.pt` hiện tại.

| Phép đo cần làm | Cách thực hiện đề xuất |
|---|---|
| MAE theo video | Trung bình trị tuyệt đối số đếm AI trừ ground truth |
| MAPE theo video | Chỉ tính clip ground truth dương, báo cáo rõ công thức |
| Sai số theo điều kiện | Chia nhóm mật độ, ánh sáng, góc quay và che khuất |
| Latency end-to-end | Từ gửi job đến proof được core xác nhận |
| Tốc độ suy luận | Ghi CPU/GPU, resolution, warm-up và p50/p95 |
| Bộ nhớ | Đo peak RAM/VRAM cho một job và nhiều job |
| Độ mượt Flutter | Profile mode trên thiết bị cụ thể, đo frame build/raster |

Tập đánh giá phải tách biệt khỏi tập train và tránh chia ngẫu nhiên các frame gần nhau của cùng video vào cả train lẫn test. Người gán nhãn và cách xác định ground truth phải được lưu cùng kết quả để có thể kiểm tra lại.

<!-- pagebreak -->

### 5.4. Rủi ro và các hạng mục cần hoàn thiện

| Mã | Phát hiện từ mã nguồn | Ảnh hưởng | Hành động đề xuất |
|---|---|---|---|
| R01 | Chuyển trạng thái đơn còn rộng | Có thể bỏ qua bước nghiệp vụ | Ma trận transition và guard tập trung |
| R02 | Listing chưa có version | Tồn kho có thể xung đột đồng thời | Khóa/version hoặc update có điều kiện |
| R03 | Có đoạn drop CHECK khi khởi động/hoàn tất đơn | Suy yếu ràng buộc DB | Migration có phiên bản thay cho sửa schema lúc chạy |
| R04 | Realtime auth/guard mặc định tắt | Nguy cơ xem topic không đúng quyền | Bật cờ và bổ sung negative tests |
| R05 | Phí Flutter và backend chưa thống nhất | Hiển thị tổng thanh toán lệch | Endpoint quote và một nguồn tính phí |
| R06 | File job/result AI chưa đồng nhất | Nhầm proof hoặc kết quả cũ | Chuẩn hóa định danh order+proof |
| R07 | Health score là giá trị cố định | Người dùng hiểu sai kết quả | Ghi rõ minh họa hoặc bỏ trường |
| R08 | Redis Pub/Sub chưa có replay | Mất cập nhật khi ngắt kết nối | REST reconcile và outbox nếu cần |
| R09 | Secrets/config demo nằm trong source | Khó quản lý cấu hình chia sẻ | Chuyển secret sang cấu hình riêng, không đưa vào báo cáo |
| R10 | Hai luồng khiếu nại | Trạng thái/hồ sơ có thể lệch | Hợp nhất service và hợp đồng dữ liệu |

Các phát hiện là kết quả đọc mã để mô tả trung thực sản phẩm, không phải các lỗi đã được sửa trong nhiệm vụ viết báo cáo. Ưu tiên trước bảo vệ là dữ liệu demo đúng, phí nhất quán, callback localhost hoạt động và câu chuyện trình bày không vượt quá bằng chứng thực tế. Ưu tiên trước triển khai ngoài demo là bảo vệ dữ liệu và tính nhất quán tài chính.

<!-- pagebreak -->

## CHƯƠNG 6. KẾT LUẬN, BÀI HỌC VÀ HƯỚNG PHÁT TRIỂN

### 6.1. Kết quả đạt được

Đồ án hình thành được một hệ thống tích hợp nhiều thành phần: Flutter đa nền tảng, web React, core Spring Boot, AI Python và gateway realtime. Các model và API đã hỗ trợ từ tài khoản, listing, đơn hàng đến proof nhiều mẻ, ví và chi trả. Việc gắn kết quả AI với order/proof cụ thể là điểm nối giữa xử lý thị giác máy tính và bài toán giao dịch thực tế.

Backend đã có các kiểm tra quyền, transaction và bộ kiểm thử chạy lại được. Sự kiện sau commit thể hiện sự chú ý tới tính nhất quán khi kết hợp database và thông báo. Flutter có tổ chức Provider/Repository, khôi phục phiên và cách cho guest khám phá trước khi đăng nhập. Cấu hình localhost giảm số máy cần chuẩn bị cho buổi demo.

### 6.2. Bài học kỹ thuật

Thứ nhất, hợp đồng dữ liệu quan trọng hơn việc từng màn hình trông hoàn thiện. Một màn checkout tốt vẫn có thể hiển thị sai nếu công thức phí khác backend. Thứ hai, phân chia service không tự giải quyết lỗi concurrency hay mất sự kiện; mỗi ranh giới cần định danh, quyền, timeout và cách phục hồi riêng. Thứ ba, tích hợp model vào sản phẩm cần dữ liệu đánh giá và quản lý version model, không chỉ một tệp weights chạy được.

Bài học về báo cáo là phải phân biệt kế hoạch, hiện thực và phép đo. README và backlog có thể chậm hơn mã; ví dụ tài liệu shortcut nói nạp tiền cộng ngay nhưng code hiện tạo PENDING. Vì vậy mọi kết luận quan trọng trong hồ sơ được đối chiếu service/repository thay vì sao chép tài liệu cũ.

### 6.3. Giới hạn của đồ án

Chưa có bằng chứng triển khai thương mại, bản phát hành ký số trên thiết bị, benchmark thực địa, đồng bộ offline hoàn chỉnh hoặc kiểm định sức khỏe cá. Không dùng các thiếu hụt đó để phủ nhận giá trị nguyên mẫu, nhưng phải giới hạn rõ phạm vi kết luận trong buổi bảo vệ.

<!-- pagebreak -->

### 6.4. Lộ trình phát triển và tiêu chí đóng việc

| Ưu tiên | Hạng mục | Tiêu chí hoàn thành đề xuất |
|---|---|---|
| P0 | Chuẩn hóa phí và dòng tiền | UI khớp quote server, các khoản được hạch toán rõ |
| P0 | Transition và idempotency | Không chi trả/hoàn tiền lặp; chặn chuyển sai trạng thái |
| P0 | Bảo vệ realtime và callback | Người ngoài đơn không subscribe được; callback trùng không cộng lặp |
| P1 | Định danh job và batch | Mọi config/result/log dùng orderId+proofId nhất quán |
| P1 | Database migration | Không drop CHECK trong luồng nghiệp vụ |
| P1 | Đánh giá model | Có tập test, ground truth, hash model và MAE/MAPE theo điều kiện |
| P1 | Kiểm thử toàn tuyến một máy | Buyer/Seller/Admin thao tác qua REST, AI và Redis thật |
| P2 | Cache và phục hồi | Hiện thời điểm cache; đọc lại REST sau reconnect |
| P2 | Đóng gói phát hành | Có APK ký phù hợp, hướng dẫn cài, version và checksum |
| P2 | Quan sát vận hành | Log theo correlationId, metric lỗi/timeouts và quản lý disk media |

Không gắn mốc thời gian giả cho các công việc chưa được nhóm cam kết. Trước khi chuyển từ nguyên mẫu sang vận hành thật, cần chốt đối tượng dùng, quy trình xử lý tranh chấp, tính bảo mật và trách nhiệm đối với dữ liệu giao dịch. Hiệu quả AI chỉ nên được công bố trong phạm vi tập dữ liệu và điều kiện đã đánh giá.

### 6.5. Kết luận chung

AquaTrade AI chứng minh hướng kết hợp ứng dụng đa nền tảng và kiểm đếm video vào giao dịch cá giống ở mức nguyên mẫu tích hợp. Phiên bản hiện tại tạo nền tảng cho đối soát có bằng chứng và mở rộng quy trình giao dịch. Giá trị của hồ sơ là mô tả được hệ thống đang có, kết quả kiểm thử có thể đối chiếu và các điều kiện cần hoàn thiện để phát triển tiếp.

<!-- pagebreak -->

## PHỤ LỤC A. TRIỂN KHAI VÀ VẬN HÀNH DEMO MỘT MÁY

### A.1. Thành phần và cấu hình

| Thành phần | Điểm truy cập cục bộ |
|---|---|
| React | http://localhost:3000 |
| Core | http://localhost:8080/api/v1 |
| AI | http://localhost:8000 |
| Realtime | ws://localhost:8090/ws |
| Health realtime | http://localhost:8090/actuator/health |
| PostgreSQL | localhost:5432, database aquatrade_db |
| Redis | localhost:6379 |

Đầu tiên cài Java 21, Maven, Node, Python và các thư viện AI. Bật PostgreSQL/Redis, chuẩn bị database và model. Thông tin đăng nhập database cần khớp môi trường riêng, không đưa vào bản báo cáo chia sẻ. Docker là lựa chọn đóng gói bổ sung, không bắt buộc nếu các dịch vụ dữ liệu đã cài trực tiếp.

Mở bốn terminal tại thư mục gốc dự án, mỗi terminal chạy một lệnh:

```powershell
.\scripts\start-local.ps1 core
.\scripts\start-local.ps1 realtime
.\scripts\start-local.ps1 ai
.\scripts\start-local.ps1 web
```

Script ưu tiên Python trong `ai-service/.venv` nếu có. Frontend được đặt API/WS về localhost. Core nhận `APP_BASEURL`, `AI_SERVICE_URL`; Redis/core URL của gateway được cấu hình tương ứng. Không cần giữ IP của máy demo cũ.

<!-- pagebreak -->

### A.2. Chuẩn bị dữ liệu và xử lý sự cố

Trước demo cần ít nhất ba tài khoản vai trò Buyer, Seller, Admin; một listing được duyệt AVAILABLE; một ví người mua đủ số dư sau khi yêu cầu nạp được admin duyệt; video có quyền sử dụng và model đúng đường dẫn. Những tài khoản này là dữ liệu chuẩn bị, không đưa thông tin đăng nhập thật vào báo cáo.

| Triệu chứng | Cách khoanh vùng |
|---|---|
| Web lên nhưng chợ không tải | Kiểm tra core 8080, API base URL, CORS và dữ liệu AVAILABLE |
| Không thấy listing mới | Xem trạng thái PENDING_REVIEW và thao tác duyệt admin |
| Nạp xong chưa tăng ví | Kiểm tra request PENDING, cần admin duyệt |
| AI không khởi chạy | Kiểm tra model, Python environment, URL video và port 8000 |
| AI có kết quả nhưng order chưa cập nhật | Xem callback URL, secret header và cặp order/proof |
| Realtime không hiện | Kiểm tra Redis, publisher flag, gateway, WS URL và subscription |
| Flutter Emulator không gọi được localhost | Dùng địa chỉ host 10.0.2.2 qua dart-define |
| Dữ liệu trên máy cũ không có | Cần xuất/nhập PostgreSQL; thay IP không di chuyển dữ liệu |

Đối với Flutter chạy Windows/web, mặc định API và websocket dùng localhost. Android Emulator cần ánh xạ host:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1 --dart-define=REALTIME_WS_URL=ws://10.0.2.2:8090/ws
```

Mỗi dịch vụ được dừng bằng Ctrl+C tại terminal tương ứng. Sau demo nên kiểm tra các file video/ảnh sinh ra để tránh tăng dung lượng không kiểm soát. Chạy một máy vẫn phụ thuộc Internet cho Cloudinary; không quảng bá đây là bản offline hoàn toàn.

<!-- pagebreak -->

## PHỤ LỤC B. KỊCH BẢN BẢO VỆ VÀ NỘI DUNG TRÌNH BÀY

### B.1. Kịch bản demo mục tiêu 3-5 phút

| Thời gian dự kiến | Thao tác | Thông điệp và bằng chứng |
|---|---|---|
| 0:00-0:35 | Mở Flutter, xem Chợ và sản phẩm | Guest được khám phá, dữ liệu listing từ backend |
| 0:35-1:15 | Đăng nhập Buyer, thêm giỏ và checkout | N sản phẩm tạo N đơn; ví và phí theo server |
| 1:15-1:50 | Chuyển Seller, mở đơn và gửi video | Proof gắn đơn và mẻ, không là kết quả rời |
| 1:50-2:50 | Theo dõi job, xem ảnh/số lượng | Chỉ cộng proof thành công; giải thích ngưỡng 10% |
| 2:50-3:35 | Xem Buyer và bước xác nhận | Realtime hỗ trợ cập nhật, REST đối chiếu trạng thái |
| 3:35-4:20 | Admin duyệt chi ở trạng thái phù hợp | Người bán nhận tiền hàng, lịch sử transaction |
| 4:20-5:00 | Trình bày kết quả test và hạn chế | Không gọi health cố định là kết quả model |

Thời lượng là kế hoạch trình diễn, không phải latency đã đo. Nếu video xử lý dài, chuẩn bị trước một proof đã hoàn tất và trình bày rõ đó là kết quả từ phiên chạy trước; không giả lập một job hoàn thành tức thì. Nếu không đủ điều kiện đi qua luồng chi trả, trình bày trạng thái đang có và giải thích điều kiện, không sửa tay database để tạo ấn tượng hệ thống tự hoàn thành.

Khi quay video bàn giao, cần thấy thiết bị hoặc môi trường chạy, vai trò tài khoản, thao tác và kết quả trước/sau. Không để token hoặc khóa dịch vụ xuất hiện trong màn hình log quay lại.

<!-- pagebreak -->

### B.2. Đề cương thuyết trình 12 slide

| Slide | Nội dung trọng tâm | Hình/bằng chứng nên dùng |
|---|---|---|
| 1 | Tên đề tài và nhóm | Bìa với thông tin học phần đã xác nhận |
| 2 | Vấn đề số lượng và niềm tin | Tình huống Buyer/Seller |
| 3 | Mục tiêu, phạm vi | FR01-FR11, phần chưa hoàn thành |
| 4 | Trải nghiệm Flutter | Ảnh thật Home/Chợ/Đơn từ thiết bị |
| 5 | Kiến trúc tổng thể | Hình 3.1 |
| 6 | Dữ liệu và giao dịch | ERD, một listing cho mỗi order |
| 7 | Pipeline AI | Hình 4.1 và ảnh proof thật |
| 8 | Kiểm đếm nhiều mẻ | Hai batch và tổng thành công |
| 9 | Realtime và quyền | Event sau commit, các cờ bảo vệ |
| 10 | Kiểm thử | 30 core + 1 realtime + 3 web, giới hạn |
| 11 | Demo và kết quả quan sát | Video 3-5 phút hoặc thao tác trực tiếp |
| 12 | Kết luận và hướng phát triển | Transition, benchmark, release |

Đây là đề cương nội dung, không phải tệp slide đã xuất. Bộ bốn báo cáo không tự thay thế APK, video hoặc slide yêu cầu trong checklist học phần.

### B.3. Trả lời các câu hỏi thường gặp

**Vì sao không dùng ML Kit?** Bài toán và code hiện có dùng model YOLO chuyên biệt trên server; Flutter gửi dữ liệu và nhận kết quả, không chạy suy luận on-device.

**Vì sao có cả React và Flutter?** Flutter phục vụ ứng dụng đa nền tảng; React hỗ trợ web và quản trị, cùng dùng nghiệp vụ core. Việc hai client cùng tồn tại đòi hỏi giữ hợp đồng API và phí nhất quán.

**Chạy một máy có còn là nhiều dịch vụ?** Có. Mỗi tiến trình vẫn có trách nhiệm và cổng riêng, chỉ thay đổi topology triển khai từ LAN sang localhost.

<!-- pagebreak -->

### B.4. Các câu trả lời bảo vệ về chất lượng và giới hạn

**AI chính xác bao nhiêu?** Hiện có log mAP detection/segmentation lịch sử và thuật toán tổng hợp số đếm; chưa có phép đánh giá độc lập sai số đếm của model đang chạy trên bộ video ground truth. Vì vậy không công bố một phần trăm accuracy tổng quát.

**98% khỏe mạnh có ý nghĩa gì?** Trường này hiện là giá trị minh họa trong payload. Nó không phải chẩn đoán từ model được đánh giá. Kết quả có thể bảo vệ ở mức sản phẩm là quy trình gửi video, nhận số đếm và lưu proof, không phải chứng nhận sức khỏe.

**Dữ liệu có đồng bộ offline không?** Có cache SQLite ở nền tảng hỗ trợ và giỏ cục bộ. Chưa có engine đồng bộ mutation nền hoặc chiến lược giải quyết xung đột hoàn chỉnh. Thao tác tiền/đơn cần server xác nhận.

**Hash có chống gian lận tuyệt đối không?** Không. SHA-256 của chuỗi kết quả giúp định danh/đối chiếu, nhưng chưa phải chữ ký số của video gốc, không ngăn được mọi sửa đổi từ phía server và không chứng minh chất lượng hàng hóa.

**30 test backend có chứng minh mọi chức năng đúng không?** Không. Đây là số ca JUnit chạy đạt, có cả mock và integration theo cấu hình test. Cần thêm end-to-end PostgreSQL, Redis, AI thật và kiểm thử đồng thời.

**Giải ngân có trừ 5% hoa hồng không?** Đường approvePayout hiện trả tiền hàng cho seller và ghi phí AI 25.000đ. Biến commissionRate tồn tại nhưng không nên dùng để mô tả hành vi thực tế của đường này.

**Điểm còn yếu nhất là gì?** Tính chặt chẽ của state transition, đồng bộ phí, quản lý job theo proof và benchmark AI. Nhóm có thể giải thích đúng các ranh giới này và đưa ra tiêu chí đóng việc thay vì ghi tất cả đã hoàn thành.

<!-- pagebreak -->

## PHỤ LỤC C. NGHIỆM THU VÀ DANH MỤC BÀN GIAO

### C.1. Kịch bản nghiệm thu toàn tuyến đề xuất

| Mã | Chuẩn bị và thao tác | Điều kiện đạt | Bằng chứng cần lưu |
|---|---|---|---|
| AT01 | Guest mở chợ, bấm thêm giỏ | Được mời login, không tự giao dịch | Video/UI và API trace |
| AT02 | Seller đăng tin mới | PENDING_REVIEW; duyệt mới lên chợ | ID listing và ảnh trước/sau |
| AT03 | Buyer yêu cầu nạp tiền | PENDING, chưa cộng ví; duyệt mới cộng | Transaction và số dư |
| AT04 | Checkout 2 listing | 2 order, đúng giá/phí và số dư | Order IDs, số tiền server |
| AT05 | Gọi detail đơn bằng người ngoài | Bị từ chối | HTTP status và test account |
| AT06 | Gửi 2 batch thành công | Tổng bằng tổng proof hợp lệ | Proof IDs và kết quả |
| AT07 | Một batch thất bại | Không cộng vào tổng thành công | Lỗi và tổng trước/sau |
| AT08 | AI callback localhost | Core nhận và lưu đúng proof | Correlation order/proof |
| AT09 | Buyer xác nhận, admin chi trả | Đúng quyền/trạng thái, không chi lặp | Transaction và ví |
| AT10 | Ngắt rồi nối realtime | Có cách đối chiếu REST | Video và trạng thái DB |

Các ca trên là bộ nghiệm thu phải thực hiện với dịch vụ thật; không gắn PASS khi chỉ có mã test hoặc kế hoạch. Báo cáo 3 trình bày chi tiết hơn sự phân biệt giữa kiểm thử thuật toán, service, UI và toàn tuyến.

### C.2. Điều kiện chốt phiên bản

Phiên bản dùng bảo vệ cần có commit/tag xác định, cấu hình môi trường mẫu không chứa secret và dữ liệu demo đã chuẩn bị. Những thay đổi localhost đang có phải được kiểm tra và chốt phiên bản trước khi lấy checksum/build release. Không tự tạo milestone tag hoặc link release trong hồ sơ khi chưa tồn tại.

<!-- pagebreak -->

### C.3. Danh mục bàn giao theo biểu mẫu học phần

| Hạng mục | Tình trạng hồ sơ tại thời điểm lập báo cáo |
|---|---|
| Báo cáo đề xuất | Hoàn thiện nội dung trong Báo cáo 1, kèm bản PDF |
| Báo cáo kiến trúc | Hoàn thiện nội dung trong Báo cáo 2, kèm bản PDF |
| Báo cáo AI/kiểm thử | Hoàn thiện nội dung trong Báo cáo 3, kèm evidence kiểm tra |
| Báo cáo tổng kết | Tài liệu này và bản PDF |
| Slide 10-12 trang | Có đề cương trong phụ lục B; tệp slide nằm ngoài phạm vi bốn báo cáo |
| APK/AAB/IPA ký phát hành | Chưa có artifact ký phát hành được xác nhận |
| Repository GitHub | Nhóm cung cấp: github.com/CamLeVan/AquaTrade; remote workspace: AQUATRADE_AI |
| Figma/prototype tương tác | Đã có link Figma trên bìa; chưa kiểm chứng quyền xem/frame thiết kế |
| Video demo thiết bị 3-5 phút | [Thư mục video demo do nhóm cung cấp](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link) |
| Thông tin bìa học phần | Đã cập nhật nhóm, thành viên/MSSV, phân công, giảng viên và lớp học phần (9) |

<!-- pagebreak -->

## PHỤ LỤC D. BẰNG CHỨNG VÀ TÀI LIỆU THAM KHẢO

### D.1. Danh mục mã nguồn được đối chiếu

| Mã | Đường dẫn tương đối từ repository | Nội dung đối chiếu |
|---|---|---|
| S01 | `README.md` | Bối cảnh sản phẩm, tác giả, thành phần |
| S02 | `flutter/aquatrade_app/lib/main.dart` | Khởi tạo service/repository/provider |
| S03 | `flutter/aquatrade_app/lib/core/router/app_router.dart` | Route và quản lý phiên |
| S04 | `flutter/aquatrade_app/lib/data/services/remote/api_service.dart` | Dio, token, API base |
| S05 | `flutter/aquatrade_app/lib/data/services/local/local_service.dart` | SQLite/cache và giới hạn web |
| S06 | `core-backend/src/main/java/com/aquatrade/core/service/impl/OrderServiceImpl.java` | Đơn, phí, proof, callback, payout |
| S07 | `core-backend/src/main/java/com/aquatrade/core/service/impl/WalletServiceImpl.java` | Yêu cầu nạp và duyệt |
| S08 | `core-backend/src/main/java/com/aquatrade/core/config/SecurityConfig.java` | Quyền HTTP và method security |
| S09 | `core-backend/src/main/java/com/aquatrade/core/security/InternalApiKeyFilter.java` | Header nội bộ |
| S10 | `core-backend/src/main/java/com/aquatrade/core/domain/` | Entity và enum |
| S11 | `core-backend/src/main/java/com/aquatrade/core/realtime/RealtimeEventPublisher.java` | Phát sau commit |
| S12 | `realtime-service/src/main/resources/application.yml` | Flags và kết nối gateway |
| S13 | `ai-service/api_server.py`, `headless_runner.py`, `tasks.py` | Điều phối job và kết quả |
| S14 | `ai-service/src/core/fish_counter.py` | Tổng hợp đếm, sinh khối, callback |
| S15 | `scripts/start-local.ps1`, `docs/run-local.md` | Topology localhost |

<!-- pagebreak -->

### D.2. Tệp kết quả và truy xuất phiên bản

| Bằng chứng | Giá trị sử dụng và giới hạn |
|---|---|
| Core Surefire XML | Kết quả chạy lại JUnit; không phải benchmark PostgreSQL thực |
| Realtime Surefire XML | Kết quả smoke test; không chứng minh mất mạng/replay |
| `evidence/validation-summary.json` | Tổng hợp lệnh và kết quả kiểm tra khi lập hồ sơ |
| `evidence/ai-algorithm-checks.json` | Sáu check thuật toán riêng, không suy luận YOLO |
| `ai-service/data/runs/segment/train2/results.csv` | Log train lịch sử, dòng cuối epoch 50 |
| `ai-service/data/runs/segment/train4/results.csv` | Log train lịch sử, có 5 epoch ghi nhận |
| Git HEAD gốc `91ce112` | Workspace còn thay đổi local; không coi HEAD là hash toàn bộ bản đang chạy |

Các bảng số liệu trong báo cáo 3 có đường dẫn nguồn để kiểm tra lại. Không gộp các test ở nhiều ngôn ngữ thành một chỉ số coverage. Không lấy metric của checkpoint lịch sử để đại diện cho mọi video hoặc model chưa xác định nguồn gốc.

### D.3. Tài liệu tham khảo chính thức

- **[TK1] Flutter.** Guide to app architecture. https://docs.flutter.dev/app-architecture/guide. Tra cứu ngày 11/11/2026; tham khảo nguyên tắc tách UI, repository và service, không phải bằng chứng app đã tuân thủ mọi khuyến nghị.
- **[TK2] Spring Security.** Method Security. https://docs.spring.io/spring-security/reference/servlet/authorization/method-security.html. Tra cứu ngày 11/11/2026; dùng cho khái niệm phân quyền ở method. Phiên bản thư viện dự án lấy từ pom, không lấy từ phiên bản hiện hành trên trang tài liệu.
- **[TK3] Redis.** Redis Pub/Sub. https://redis.io/docs/latest/develop/pubsub/. Tra cứu ngày 11/11/2026; dùng để giải thích giới hạn giao nhận Pub/Sub.
- **[TK4] Ultralytics.** Instance Segmentation. https://docs.ultralytics.com/tasks/segment/. Tra cứu ngày 11/11/2026; tham khảo khái niệm mask và detection. Không sử dụng benchmark model mới trên trang này làm kết quả model YOLOv8 của đồ án.

**Kết thúc báo cáo.** Các nội dung chưa được kiểm chứng đã được ghi rõ trạng thái để nhóm có thể bổ sung bằng chứng trước khi nộp và bảo vệ.
