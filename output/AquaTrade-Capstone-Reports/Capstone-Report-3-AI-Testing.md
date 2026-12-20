# BÁO CÁO 3: TÍCH HỢP AI, LƯU TRỮ CỤC BỘ VÀ KIỂM THỬ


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

AquaTrade AI sử dụng ứng dụng Flutter làm giao diện di động, Spring Boot làm nơi quản lý nghiệp vụ và một dịch vụ Python riêng để đếm cá từ ảnh/video. Khác với phương án AI trên thiết bị nêu ví dụ trong mẫu báo cáo, sản phẩm hiện tại thực hiện suy luận ở phía dịch vụ FastAPI bằng Ultralytics YOLO và OpenCV. Kết quả được gắn với đơn hàng, bằng chứng và từng mẻ đếm; backend tổng hợp các mẻ thành công trước khi hiển thị tiến độ đối soát.

Ứng dụng có SQLite cho dữ liệu đọc, SharedPreferences cho giỏ hàng và secure storage cho token. Cơ chế hiện tại là truy cập API kết hợp bộ nhớ đệm; chưa phải hệ thống offline-first với hàng đợi ghi và tự đồng bộ. Báo cáo phân biệt rõ ba loại thông tin: hành vi xác định từ mã nguồn, kết quả lịch sử có tệp minh chứng và kết quả kiểm tra thực hiện trong đợt lập báo cáo. Các chỉ số latency, FPS, RAM, độ chính xác đếm theo video và coverage chưa có phép đo đầy đủ nên không được thay bằng các con số minh họa trong mẫu.

## 1. Phạm vi tích hợp trí tuệ nhân tạo

### 1.1. Bài toán và đầu vào

Trong giao dịch cá giống, người mua cần đối chiếu số lượng cá giao nhận với số lượng đặt hàng. Việc đếm thủ công có thể chậm và dễ sai khi cá di chuyển, che khuất hoặc tập trung trong vùng hẹp. Hệ thống tiếp nhận video của một mẻ cá, phân tích các khung hình và trả về số lượng ước tính cùng ảnh bằng chứng. Một đơn có thể gồm nhiều mẻ thay vì yêu cầu toàn bộ số cá xuất hiện trong một video.

Đầu vào giao dịch gồm `orderId`, `proofId`, `videoUrl`, tùy chọn `videoPublicId` và `callbackUrl`. Video HTTP/HTTPS được tải về thư mục đầu vào cục bộ trước khi OpenCV đọc. API cũng hỗ trợ đường dẫn tệp tồn tại trên máy dịch vụ; đây là khả năng phục vụ demo, cần giới hạn nếu triển khai công khai. Endpoint snapshot nhận ảnh tải lên, trả số phát hiện, sinh khối ước lượng và chi tiết đối tượng.

Đếm theo thống kê khung hình phù hợp với cảnh một mẻ cá nằm trong vùng quan sát tương đối ổn định. Nó không tự giải quyết trường hợp cá liên tục đi qua camera hoặc cùng một mẻ bị quay lại nhiều lần. Việc chia mẻ phải bảo đảm không trùng cá giữa các mẻ được cộng vào đơn hàng.

### 1.2. Thành phần mô hình và xử lý ảnh

`FishCounter` nạp model tại `models/best.pt`; nếu không tìm thấy, lớp có nhánh dự phòng sang model YOLO mặc định. Script chạy một máy kiểm tra model trước khi khởi động để tránh vô tình trình diễn bằng model không phù hợp. Vì tên `best.pt` không đủ xác định backbone, báo cáo chỉ kết luận hệ thống dùng giao diện Ultralytics YOLO với trọng số tùy chỉnh; không khẳng định chính xác biến thể nano/small khi chưa kiểm tra metadata của trọng số đang triển khai.

Các tệp cấu hình dataset ghi hai lớp `ca_nho` và `ca_to`. Cấu hình lịch sử cho thấy tác vụ segmentation, kích thước ảnh 640, batch 16 và thiết bị huấn luyện CPU. Đây là tham số của lần chạy được lưu, không phải cấu hình phần cứng của mọi lần demo. Đường dẫn tuyệt đối trong YAML còn trỏ đến thư mục dự án AI trước đây; cần đổi đường dẫn khi tái huấn luyện.

Pipeline gồm tăng cường ảnh khi cần, gọi model, chuẩn hóa phát hiện, lấy diện tích mask hoặc diện tích hộp khi không có mask, xử lý trùng lặp và cập nhật tracker. Mã còn có nhánh dự phòng thị giác truyền thống dựa trên contour/background subtraction. Điểm confidence trong nhánh contour được tạo bằng công thức của chương trình, vì vậy không được diễn giải như xác suất đã hiệu chuẩn của mạng học sâu.

### 1.3. Cách chốt số lượng và dừng tự động

Nhánh headless chọn `statistical`. Với các số phát hiện dương trong phiên là \(c_1,\ldots,c_T\), số chốt được tính như sau:

\[
\hat N = \operatorname{int}\big(P_{95}(\{c_t\mid c_t>0\})\big).
\]

Nếu không có số dương, kết quả là 0. Nếu phép tính percentile lỗi, mã dự phòng bằng giá trị lớn nhất của dãy hợp lệ. Lấy phân vị cao giúp giảm tác động của nhiều khung hình bị che khuất so với dùng trung bình. Tuy nhiên, nó vẫn nhạy với phát hiện dương giả kéo dài và việc bỏ các khung hình bằng 0; đây là heuristic cần đánh giá trên video có ground truth, không phải bảo đảm thống kê rằng sai số luôn dưới 5%.

Smart Stop được kích hoạt trong chế độ đếm sau thời gian tối thiểu 15 giây và khoảng chờ ổn định 10 giây khi giá trị tốt nhất không tăng. Thời lượng tối đa mặc định là 90 giây; hết video cũng có thể kết thúc phiên. Các giá trị này là cấu hình mã nguồn, không phải thời gian xử lý trung bình đã đo. Chạy video nhanh hay chậm phụ thuộc phần cứng, độ phân giải và chi phí xử lý từng khung hình.

### 1.4. Sinh khối và chỉ số hoạt động

Sinh khối được ước lượng theo công thức \(w=aA^b\), trong đó `A` là diện tích ảnh, còn hệ số hiện tại của hai lớp đều là `a=0.0005`, `b=1.5`. Tổng theo khung hình được lưu; kết quả phiên ưu tiên phân vị 95 của dữ liệu đã lọc, nếu không có thì dùng dữ liệu thô. Việc tính từ pixel chưa có phép hiệu chuẩn khoảng cách camera, thước chuẩn và khối lượng cân thực nghiệm trong báo cáo này. Vì vậy sinh khối chỉ được xem là ước lượng thử nghiệm.

Chỉ số FAI được suy ra từ vận tốc track, chuẩn hóa theo profile hoạt động rồi làm mượt. Các profile còn quy định ngưỡng đứng yên để cảnh báo. Cảnh báo này phản ánh dấu hiệu bất động trong ảnh; không đủ bằng chứng để chẩn đoán cá chết hoặc bệnh. Đặc biệt, callback hiện gán `healthScore=98` và `qualityStatus=NORMAL`; endpoint trạng thái cũng có chuỗi sức khỏe cố định. Những giá trị đó là dữ liệu trình diễn, không phải độ tin cậy đo được từ mô hình y sinh.

## 2. Tích hợp AI với nghiệp vụ và bằng chứng

### 2.1. Trình tự xử lý

```mermaid
sequenceDiagram
    participant M as Flutter hoặc React
    participant C as Core Backend
    participant A as FastAPI và Headless Runner
    participant S as Cloudinary
    participant R as Redis và Realtime
    M->>S: Tải video lên
    M->>C: start-ai với URL video và thông tin mẻ
    C->>C: Tạo DigitalProof PENDING
    C->>A: POST /ai/v1/jobs
    A->>A: Tải video và đếm cá
    A->>S: Tải ảnh bằng chứng
    A->>C: Callback cho proofId
    C->>C: Lưu số đếm và tổng hợp các mẻ
    C->>R: Sự kiện sau commit
    R-->>M: Thông báo kết quả
    M->>C: Lấy lại chi tiết đơn khi cần
```

API có nhánh dùng Celery khi phát hiện worker hoạt động; nếu không có worker, chạy thread nền với `run_counting(video, orderId, proofId)`. Bởi vậy mô tả chỉ có giao diện PyQt5 trong README cũ chưa phản ánh đầy đủ triển khai hiện tại. PyQt5 vẫn tồn tại cho giao diện AI độc lập, còn nhánh tích hợp giao dịch có thể chạy headless.

Ảnh và kết quả có liên kết `order_id`, `proof_id`; cấu hình job của nhánh API được đặt theo cả đơn và bằng chứng. Khi lưu kết quả, lớp AI ưu tiên cấu hình đúng proof, sau đó mới có nhánh tìm tệp theo đơn. Mã Celery chưa truyền `proofId` trong chữ ký task; xử lý lỗi của task còn đọc tên cấu hình chỉ theo đơn. Khi nhiều mẻ chạy gần nhau, nhánh này cần kiểm thử riêng trước khi tuyên bố an toàn đồng thời.

### 2.2. Tổng hợp và xác minh số lượng

Backend chỉ cộng bằng chứng có vai trò phù hợp, trạng thái `SUCCESS` và số đếm khác null. Số đếm seller được cộng để tính tiến độ, số mẻ thành công và sai lệch so với `finalQuantity`. Sai lệch được làm tròn thành phần trăm; ngưỡng nghiệp vụ là 10%. Các nhãn gồm `NO_PROOF`, `MATCHED`, `ACCEPTABLE`, `NEEDS_MORE` và `NEEDS_REVIEW`. Ngưỡng 10% là chính sách xử lý giao dịch, không phải kết quả đánh giá mô hình.

Payload lưu số cá, ảnh và hash SHA-256 tính từ chuỗi gồm mã đơn, proof và số đếm. Hash giúp có một dấu vết dữ liệu có thể đối chiếu, nhưng cách hiện tại chưa phải chữ ký số của bên thứ ba và không chứng minh nội dung video không bị chỉnh sửa. Không nên trình bày nó như bằng chứng chống gian lận tuyệt đối. Cần bổ sung hash tệp gốc, version model, cấu hình inference và dấu thời gian nếu muốn phục vụ kiểm toán tốt hơn.

### 2.3. Độ tin cậy và giới hạn vận hành

Callback thành công đang được gửi bằng thread với timeout và ghi log lỗi; chưa có hàng đợi callback bền vững được chứng minh. Trường hợp mạng gián đoạn sau khi đếm xong có thể cần cơ chế đối soát. Polling trạng thái còn có đường đọc tệp theo đơn và `latest_result.json`; do đó không được coi polling là bằng chứng mọi mẻ đồng thời đã tách biệt hoàn toàn. Kịch bản bảo vệ nên chạy tuần tự từng mẻ và đối chiếu proof trong backend.

Các URL local đã được chuyển sang `localhost`, đồng thời bỏ đoạn sửa callback sang IP Wi-Fi cũ. Đây là thay đổi cấu hình phục vụ chạy một máy. Luồng Cloudinary vẫn đi qua Internet nên việc gom dịch vụ trên một máy không đồng nghĩa xử lý hoàn toàn offline.

## 3. Dữ liệu huấn luyện và benchmark có thể xác nhận

**Kết quả mô hình do nhóm xác nhận:** mAP >95%. Đây là chỉ số đánh giá phát hiện đối tượng của mô hình, không phải độ chính xác đếm cá theo video. Nhóm chưa nêu riêng ngưỡng IoU của chỉ số xác nhận này; các giá trị mAP@0.50 và mAP@0.50:0.95 có log được trình bày riêng để tránh đánh đồng.

### 3.1. Kết quả lịch sử lưu trong repository

Bảng dưới được đọc trực tiếp từ hàng epoch cuối của từng `results.csv`. `B` là bounding box, `M` là mask. Chỉ số được quy đổi sang phần trăm và làm tròn hai chữ số; chúng mô tả validation lịch sử do công cụ ghi lại.

| Run / epoch cuối có log | Precision B | Recall B | mAP50 B | mAP50-95 B | mAP50 M | mAP50-95 M |
|---|---:|---:|---:|---:|---:|---:|
| train2 / 50 | 88,56% | 93,82% | 95,51% | 75,68% | 93,78% | 54,70% |
| train3 / 6 | 94,97% | 94,58% | 96,53% | 64,68% | 90,68% | 45,22% |
| train4 / 5 | 96,33% | 95,98% | 97,15% | 63,89% | 93,64% | 49,62% |

`train4/args.yaml` đặt 50 epoch nhưng CSV chỉ có 5 hàng; vì thế không ghi “train4 đã huấn luyện đủ 50 epoch”. Các run cũng không tự chứng minh rằng `models/best.pt` hiện tại tương ứng đúng trọng số của run đó. Chưa có manifest/hash liên kết model triển khai với experiment. Việc lấy điểm cao nhất trong nhiều run rồi gọi là độ chính xác sản phẩm sẽ gây hiểu nhầm.

mAP đo chất lượng định vị/phân loại đối tượng tại các ngưỡng IoU; không bằng tỷ lệ đếm đúng toàn bộ mẻ cá. Video có thể có mAP cao nhưng số chốt vẫn sai do che khuất, chồng mẻ hoặc cách lấy phân vị. Tương tự, precision/recall không được thay cho độ chính xác sinh khối hay đánh giá sức khỏe.

### 3.2. Những chỉ số chưa được đo

| Chỉ số | Tình trạng hiện tại | Cách báo cáo hợp lệ |
|---|---|---|
| MAE/MAPE số đếm trên video độc lập | Chưa có bộ nhãn và bảng đo đầy đủ | Không gán một tỷ lệ accuracy chung |
| Latency inference p50/p95 | Chưa đo trên máy demo theo protocol | Không dùng con số 85 ms của mẫu |
| RAM/VRAM đỉnh | Chưa có profiling | Không ghi mức tăng 45 MB |
| FPS Flutter trên thiết bị thật | Chưa có trace DevTools | Không ghi 58-60 FPS |
| Coverage unit/widget/integration | Chưa có báo cáo coverage | Không ghi đạt 80% |
| Health score so với chuyên gia | Chưa đánh giá | Gắn nhãn dữ liệu demo |

### 3.3. Quy trình đánh giá đề xuất có thể lặp lại

Tập đánh giá cần chứa video độc lập, mã video, số đếm thủ công được hai người kiểm tra, ánh sáng, mật độ, camera, độ phân giải và thời lượng. Phải tách theo lần quay/mẻ để hạn chế rò rỉ giữa các frame gần nhau. Giữ nguyên hash model và cấu hình suy luận cho mọi mẫu trong một đợt đo.

Với `n` video, tính `MAE = mean(|N_pred − N_true|)`, RMSE và sai số tương đối cho mẫu có `N_true > 0`. Mẫu không có cá đánh giá riêng bằng số dương giả; không chia cho 0. Báo thêm tỷ lệ mẻ có sai lệch trong ngưỡng nghiệp vụ 10%, phân tách theo mật độ và điều kiện sáng. Đếm sai phải được đối chiếu ảnh/video, không chỉ xem số tổng.

Thời gian tải video, thời gian suy luận và thời gian callback cần đo riêng. Sau warm-up, thu nhiều lần chạy để báo median/p95; ghi CPU/GPU, RAM, hệ điều hành, phiên bản thư viện và độ phân giải. Bộ đếm ổn định trong 25 giây không có nghĩa inference mỗi frame đạt 25 giây hay tốc độ giao diện đạt một FPS cố định.

## 4. Lưu trữ cục bộ và khả năng chịu mất mạng

### 4.1. Thành phần đang có

| Dữ liệu | Nơi lưu | Hành vi được xác định từ mã |
|---|---|---|
| Listings, orders, posts | SQLite qua `LocalService` | Lưu bản sao phục vụ đọc trên nền tảng hỗ trợ |
| Giỏ hàng | SharedPreferences, khóa `local_cart` | JSON được giữ qua lần mở ứng dụng |
| Access/refresh token | Flutter secure storage | Dùng cho request và khôi phục phiên |
| Trạng thái đang xem | Provider trong RAM | Được cập nhật khi tải API hoặc thao tác |

Trên web, `LocalService.database` trả null nên các hàm SQLite trở thành no-op hoặc trả danh sách rỗng. Windows/Linux có khởi tạo FFI ở `main.dart`. Vì vậy không mô tả SQLite là cơ chế lưu offline đồng nhất cho mọi nền tảng.

### 4.2. Chiến lược đọc và refresh

`ListingRepository` và `OrderRepository` mặc định `forceRefresh=true`, tức ưu tiên API để tránh dữ liệu cũ làm mất tin hoặc thiếu đơn. Chỉ khi caller yêu cầu không refresh và cache có dữ liệu thì có thể đọc cache trước. Sau khi lấy API thành công, repository cố thay cache; lỗi cache không làm thất bại lần tải mạng. Điều này chưa phải tự fallback cache trong mọi lỗi kết nối.

Giỏ hàng vẫn có thể sửa cục bộ, nhưng giá, tồn kho và số dư phải được backend xác nhận khi checkout. Khôi phục phiên gọi hồ sơ từ API; nếu không khôi phục được, provider có thể xóa phiên cục bộ và trở thành chưa đăng nhập. Do đó không hứa người dùng luôn giữ được phiên đăng nhập và giao dịch trong tình trạng mất mạng.

### 4.3. Phần chưa triển khai và xử lý xung đột

Chưa thấy outbox thao tác ghi, đồng bộ nền tự động, cột version/tombstone cho bản ghi offline hay một thuật toán Last-Write-Wins hoàn chỉnh. Server vẫn là nguồn xác nhận cho đơn, số dư và chi trả. Không cho phép “đặt hàng offline rồi tự trừ tiền sau” là giới hạn phù hợp ở giai đoạn này, vì các giao dịch đó cần kiểm tra tồn kho và số dư tại thời điểm xử lý.

Hướng phát triển là cache theo tài khoản, hiển thị thời điểm cập nhật, chỉ đọc khi offline và tạo outbox riêng cho thao tác ít rủi ro như lưu nháp. Cache đơn hiện chưa có khóa người dùng trong schema, nên cần kiểm tra xóa/tách dữ liệu khi chuyển tài khoản trước khi bật chế độ đọc cache rộng rãi. Mọi thao tác tiền phải có idempotency và phản hồi server; không dùng quy tắc “bản mới nhất thắng” cho số dư ví.

## 5. Kiểm thử và bằng chứng kiểm chứng

### 5.1. Phạm vi bộ kiểm thử trong mã nguồn

| Nhóm | Tệp/ca tiêu biểu | Điều được kiểm tra |
|---|---|---|
| Đơn hàng | `OrderServiceImplTest`, `OrderControllerTest` | Tạo đơn, thiếu số dư, validation request |
| Quyền truy cập | `OrderAccessServiceImplTest` | Buyer/seller/admin và người không liên quan |
| AI nhiều mẻ | `OrderServiceImplRealtimeTest` | Cộng mẻ seller, tạo mẻ tiếp theo, callback DONE/FAILED |
| Sự kiện | `RealtimeEventPublisherTest` | Tắt publisher, serialize, chỉ gửi sau commit |
| Nội bộ/chat | `InternalApiKeyFilterTest`, `ChatControllerRealtimeTest` | Secret header và sự kiện chat |
| Gateway | `RealtimeSmokeTest` | Phát sự kiện đến topic order qua STOMP |
| React | `realtimeClient.test.js` | Kết nối, subscribe và loại sự kiện trùng |
| Flutter | Các test router và feature | Dựng màn hình, điều hướng, trạng thái rỗng |

Kết quả chạy mới ngày 11/11/2026: core backend 30 test đạt (0 failure/error/skipped), realtime 1 smoke test đạt, web React 2 suite/3 test đạt. Production build React thành công với cảnh báo ESLint/Browserslist. Lệnh Flutter test đã được thử nhưng không trả kết quả và phải dừng, nên chưa xác nhận pass/fail; không lấy số test source làm kết quả. Các XML Surefire đã lược bỏ system properties và bản tổng hợp `evidence/validation-summary.json` đi kèm là bằng chứng của đợt này. README ghi core 29 test là kết quả lịch sử và đã được thay bằng lần chạy 30 test mới khi đánh giá hiện trạng.

### 5.2. Kiểm tra thuật toán thực hiện ngày 11/11/2026

Để kiểm tra logic số học mà không tải model hoặc gửi callback, hai hàm `stop_counting` và `calculate_biomass` được trích trực tiếp từ AST của mã hiện tại, chạy với NumPy và đối tượng dữ liệu tối thiểu. Không thay đổi source ứng dụng. Sáu ca sau đều đạt; thời gian unittest lần chạy script tái lập ghi nhận khoảng 0,002 giây chỉ là thời gian các phép thử nhỏ, không phải benchmark AI. Script và bản ghi JSON nằm trong thư mục `evidence` đi kèm báo cáo; JSON lưu hash source, phiên bản NumPy và kết quả từng ca.

| Ca | Đầu vào/điều kiện | Kỳ vọng | Kết quả |
|---|---|---|---|
| P01 | Số đếm `[0,10,10,20]` | Bỏ 0, phân vị 95 và ép int thành 19 | Đạt |
| P02 | Không có khung hình đếm | Số cuối 0 | Đạt |
| P03 | Các khung hình đều bằng 0 | Số cuối 0 | Đạt |
| P04 | Sinh khối sạch `[10,20]`, thô `[100,200]` | Ưu tiên sạch, kết quả 19,5 | Đạt |
| P05 | Không có sạch, thô `[10,20]` | Dự phòng thô, kết quả 19,5 | Đạt |
| P06 | Diện tích 100, lớp 0 và lớp lạ 99 | Công thức/lớp dự phòng đều 0,5 | Đạt |

Các ca này không kiểm tra quá trình nạp model, phát hiện cá, tải video, Cloudinary, callback thực hay khả năng phân biệt các mẻ đồng thời. Hai tệp Python `test_api.py` và `test_biomass.py` có tính chất script thử thủ công: một tệp in HTTP response, một tệp chứa đường dẫn môi trường cũ và in kết quả, chưa phải suite assertion bao phủ đầy đủ. Không cộng chúng vào số lượng ca pass khi chưa có lần chạy hợp lệ.

### 5.3. Ma trận nghiệm thu tích hợp

| Tình huống cần chạy với hệ thống thật | Tiêu chí chấp nhận | Bằng chứng cần lưu |
|---|---|---|
| Một video hợp lệ, một proof | Callback cập nhật đúng proof; ảnh truy cập được | Log, JSON và ảnh |
| Hai mẻ cùng đơn | Tổng bằng tổng các proof SUCCESS, không ghi đè mẻ cũ | Chi tiết đơn trước/sau |
| Hai đơn xử lý gần nhau | Kết quả không lẫn order/proof | ID, timestamp, kết quả từng đơn |
| URL video lỗi | Proof kết thúc FAILED hoặc có cơ chế timeout rõ | Log lỗi và trạng thái cuối |
| Mất Redis | Dữ liệu đơn vẫn lưu; có cách tải lại | Log commit và GET chi tiết |
| Mất Internet Cloudinary | Giao diện báo lỗi; không báo đã xác minh giả | Video thao tác và log |
| Refresh token hết hạn | Chuyển đăng nhập, không lặp request vô hạn | Trace request đã ẩn token |
| Đổi tài khoản, đọc cache | Không hiện đơn riêng của tài khoản trước | Video kiểm tra hai tài khoản |

Các hàng trên là kế hoạch nghiệm thu, chưa được gán “đạt” nếu thiếu log thực. Đặc biệt cần kiểm thử tải đồng thời trước khi bật Celery nhiều worker và kiểm thử lặp callback trước khi dùng với thanh toán ngoài phạm vi demo.

## 6. Đánh giá và công việc tiếp theo

Kết quả chính của mốc này là đã xây dựng được đường tích hợp AI vào đối tượng nghiệp vụ cụ thể thay vì chỉ chạy model độc lập: job có proof, có video, có ảnh và có sự kiện cập nhật đến giao diện. Các phép thử backend trong source nhắm đúng phần tổng hợp nhiều mẻ và phát sự kiện. Tuy vậy, chất lượng mô hình trên giao dịch thực, độ bền callback, cache theo người dùng và profiling thiết bị vẫn cần bằng chứng bổ sung.

Ưu tiên tiếp theo là thống nhất định danh proof qua mọi nhánh worker/polling, loại hoặc gắn nhãn rõ các chỉ số sức khỏe cố định, thêm manifest model, xây tập video ground truth và thực hiện benchmark trên máy demo. Sau đó mới mở rộng đồng bộ offline cho dữ liệu phù hợp. Bản APK thử nghiệm, link phát hành và trace DevTools chưa được cung cấp nên được ghi nhận là hạng mục bàn giao còn thiếu, thay vì tạo link giả.

## Phụ lục - Nguồn minh chứng nội bộ

1. `ai-service/api_server.py`: endpoint snapshot/job/status, tải video và chọn Celery/thread.
2. `ai-service/headless_runner.py`: chạy thống kê, vòng xử lý và lưu kết quả proof.
3. `ai-service/src/core/fish_counter.py`: percentile, Smart Stop, sinh khối, FAI, ảnh/hash/callback.
4. `ai-service/tasks.py`: chữ ký task và xử lý thất bại Celery.
5. `ai-service/datasets/data.yaml`: nhãn và thông tin dataset được lưu trong source; chưa phải xác nhận đánh giá lại dataset.
6. `ai-service/data/runs/segment/train2/results.csv`, `train3/results.csv`, `train4/results.csv` và `train4/args.yaml`: log validation lịch sử.
7. `flutter/aquatrade_app/lib/data/services/local/local_service.dart`: schema và thao tác SQLite.
8. `flutter/aquatrade_app/lib/data/repositories/{listing_repository,order_repository,cart_repository}.dart`: refresh, cache và giỏ cục bộ.
9. `flutter/aquatrade_app/lib/data/services/remote/api_service.dart`, `lib/providers/auth_provider.dart`: token, retry và phiên.
10. `core-backend/src/test`, `realtime-service/src/test`, `AquaFront/src/services/realtimeClient.test.js`, `flutter/aquatrade_app/test`: các ca kiểm thử đã phân tích.
11. `scripts/start-local.ps1`, `docs/run-local.md`: vận hành một máy; vẫn phụ thuộc Internet cho Cloudinary.
12. `docs/capstone-reports/evidence/check_ai_algorithms.py`, `evidence/ai-algorithm-checks.json`: script tái lập và kết quả sáu kiểm tra số học. Chạy từ thư mục gốc bằng `python docs/capstone-reports/evidence/check_ai_algorithms.py`.
