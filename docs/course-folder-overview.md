# Góc nhìn tổng thể AquaTrade AI theo học phần

Tài liệu này đối chiếu học liệu Phát triển ứng dụng di động đa nền tảng với các thư mục trong workspace AquaTrade AI. Mục tiêu là xác định mỗi phần chứng minh năng lực nào, phần nào đã có triển khai và phần nào còn thiếu bằng chứng. Đây là bản phân tích, không thay đổi mã nguồn, báo cáo đã nộp hoặc cấu hình đang demo.

Kết luận chính: Flutter là sản phẩm trung tâm để trình bày năng lực đa nền tảng; Core, AI và Realtime tạo chiều sâu nghiệp vụ và tích hợp. Dự án có nền tảng server khá đầy đủ, nhưng để bảo vệ theo học phần cần chứng minh thêm chất lượng UI di động, hành vi lưu trữ/phiên, kiểm thử Flutter và bản phát hành. Số lượng dịch vụ hoặc điểm mAP không thay thế những bằng chứng này.

## 1 Phạm vi và cách đọc tài liệu

Đã đọc nội dung trích xuất của 12 Module Flutter, các đề Lab 4, 5, 7, 8, 9, 10 dạng Word, bốn mẫu Capstone và mẫu Mini Project. Các tài liệu cloud, performance và AI được dùng bổ trợ theo chủ đề; chương Flutter tiếng Việt được đối chiếu phần tổ chức kiến trúc. Những trang chủ yếu là hình hoặc chỉ có ít text không được coi là đã kiểm chứng đầy đủ bằng trích xuất văn bản.

Cần phân biệt bốn nhóm nguồn:

| Nhóm | Dùng để làm gì | Không nên suy ra |
|---|---|---|
| Module 1-12 | Hiểu kiến thức, mục tiêu và ví dụ giảng dạy | Mọi ví dụ đều là chức năng bắt buộc của AquaTrade |
| Đề Lab | Xác định đúng đầu ra, cách tổ chức và tiêu chí nộp từng bài | Có chức năng tương tự trong capstone là đã nộp đủ project lab |
| Mẫu Capstone 1-4 | Định hướng hồ sơ theo mốc đề xuất, kiến trúc, AI/test và bảo vệ | Các số minh họa 85 ms, 94,2%, 80% coverage hay 60 FPS là kết quả đo của nhóm |
| Mã nguồn và kết quả thực hiện | Xác nhận hệ thống đang làm gì | README hoặc comment luôn phản ánh đúng code |

Thông báo 08SE về Đồ án chuyên ngành 1 thuộc học kỳ 2 năm học 2024-2025 và là học phần khác. Không dùng lịch, trọng số hoặc số trang của thông báo đó để tự áp dụng cho lớp Phát triển ứng dụng di động đa nền tảng (9).

## 2 Những điểm phải phân biệt trước khi đánh giá

### 2.1 Lab và đồ án tích hợp

Lab 7 yêu cầu form chạy một tệp, không dùng package ngoài và có thể chạy trên DartPad. Lab 8 yêu cầu `http`, `FutureBuilder`, model JSON và một ApiService riêng. AquaTrade dùng Dio, Provider và cấu trúc nhiều thư mục: đây là lựa chọn sản phẩm có thể giải thích, nhưng không tự chứng minh đã đáp ứng đúng quy cách nộp của hai lab đó.

Lab 9 tập trung đọc JSON từ assets, lưu JSON thành tệp trên thiết bị và CRUD/search có persistence. JSON được mã hóa vào SharedPreferences hoặc dữ liệu cache SQLite trong AquaTrade chứng minh kiến thức liên quan, nhưng không tự thay thế yêu cầu tệp JSON với `path_provider` của lab.

Lab 10 yêu cầu năm project thành phần cùng một project tích hợp. Đề Word ghi Google Sign-In và Local Notification trong đầu ra; riêng thông báo được ghi rõ bắt buộc cho LO7. Slide Module 10 lại mô tả local notification là tùy chọn. Đây là điểm không nhất quán giữa học liệu, cần phân biệt khi trao đổi với giảng viên. Với bài Lab 10, đề nộp cụ thể là căn cứ trực tiếp hơn phần giới thiệu trên slide. Chưa có thông tin về thư mục chứa các bài lab đã nộp, nên không kết luận nhóm chưa hoàn thành học phần chỉ từ workspace AquaTrade.

### 2.2 Công nghệ và năng lực cần chứng minh

- Provider xuất hiện trực tiếp trong Module 5; không cần đổi sang Riverpod chỉ vì Riverpod được liệt kê trong một mẫu.
- Backend JWT là một nội dung của Module 10. Tuy nhiên, nó không thay cho phần Firebase Google Sign-In nếu nộp đúng đề Lab 10.
- Mẫu Capstone 1 có OAuth và AI xử lý cục bộ trong bảng Must-Have; các module và tài liệu AI bổ trợ lại bàn cả backend/cloud. Không đủ căn cứ để tự kết luận YOLO server hoặc JWT đã được giảng viên chấp nhận thay thế mọi yêu cầu đó.
- Mẫu Capstone 2 nêu domain, use case và repository interface. Flutter hiện tổ chức phân lớp nhưng chưa có tầng domain/use case độc lập đầy đủ. Cần mô tả đúng và xác định yêu cầu áp dụng, thay vì đổi tên thư mục rồi gọi là Clean Architecture.
- STOMP cập nhật màn hình, SnackBar và thông báo hệ thống Android là các cơ chế khác nhau. Realtime không tự đáp ứng Local Notification của LO7.

## 3 Bản đồ học phần và sản phẩm hiện tại

| Kiến thức | Nơi thể hiện trong dự án | Nhận định |
|---|---|---|
| Module 1: môi trường, cấu trúc, emulator | Flutter `main.dart`, `pubspec.yaml`, `android/` | Đã build và cài bản debug trên Pixel 7; chưa đồng nghĩa đã xác nhận mọi nền tảng |
| Module 2-3: Dart, model, async, repository | `lib/data/models`, `repositories`, `providers` | Có ứng dụng rõ; nên giải thích một luồng thực từ JSON đến màn hình |
| Module 4: widget, layout, theme | `lib/features`, `widgets`, `core/theme` | Có hệ thống UI và thành phần dùng chung; `main.dart` hiện chỉ chọn theme sáng |
| Module 5: navigation và state | `core/router`, `providers`, `main.dart` | GoRouter phối hợp Provider và trạng thái phiên; không phải mọi route đều đã cấu hình deep link cấp hệ điều hành |
| Module 6: responsive/adaptive | Các màn Flutter, một số LayoutBuilder và widget linh hoạt | Có dấu hiệu triển khai; chưa có bảng kiểm phone/tablet/landscape để kết luận toàn app responsive |
| Module 7: form, validation, keyboard | `features/auth`, `seller_onboarding`, `checkout` | Có validation và loading; form đăng ký hiện dùng tối thiểu 6 ký tự, khác yêu cầu Lab 7 là 8 ký tự và có chữ số |
| Module 8: REST, JSON, trạng thái UI | Dio ApiService, models, repositories | Tích hợp backend thật là điểm mạnh; cần kiểm tra loading/error/empty/retry trên thiết bị |
| Module 9: persistence | LocalService SQLite, CartRepository SharedPreferences | Có persistence; chưa có engine tự đồng bộ ghi ngoại tuyến hoặc giải quyết xung đột |
| Module 10: phiên và thông báo | AuthProvider, secure storage, API interceptor, AuthGate | Có JWT/refresh và khôi phục phiên; chưa thấy Firebase Auth hoặc local notification trong dependency/mã ứng dụng |
| Module 11: kiểm thử | `flutter/aquatrade_app/test` | Có 9 tệp với 13 khai báo testWidgets; chủ yếu kiểm tra dựng màn/route, chưa có thư mục integration_test |
| Module 12: tối ưu và phát hành | Android build, assets, state, cấu hình signing | Có bản debug demo; chưa có bằng chứng profiling đầy đủ và release signing riêng |
| AI và cloud bổ trợ | `ai-service`, `core-backend`, `realtime-service` | Tạo bài toán thực và khả năng giải thích lựa chọn xử lý phía server |
| Hồ sơ Capstone | `docs/capstone-reports`, `output` | Đã có bộ báo cáo; đầu ra tài liệu cần khớp phiên bản code và bằng chứng demo |

## 4 Vai trò của từng thư mục cấp dự án

| Thư mục | Vai trò | Góc nhìn theo học phần |
|---|---|---|
| `flutter/` | Chứa ứng dụng Flutter | Trung tâm chứng minh phát triển ứng dụng di động đa nền tảng |
| `core-backend/` | API, dữ liệu và nghiệp vụ | Hỗ trợ các luồng thật, quyền truy cập, tính nhất quán đơn/ví và API integration |
| `realtime-service/` | Gateway Redis sang WebSocket/STOMP | Năng lực xử lý bất đồng bộ và cập nhật liên thiết bị; không phải Android push notification |
| `ai-service/` | Xử lý ảnh/video, model và job AI | Năng lực tích hợp AI vào sản phẩm; cần bằng chứng model/dataset/metric |
| `AquaFront/` | Web React cho giao dịch/quản trị | Kênh bổ trợ để vận hành và đối soát; không thay bản mobile khi chứng minh Flutter |
| `docs/` | Tài liệu vận hành, hướng dẫn, báo cáo | Giải thích thiết kế và lưu bằng chứng; có tài liệu cũ cần đối chiếu lại |
| `output/` | PDF và gói báo cáo đã xuất | Sản phẩm bàn giao; không phải nơi sửa nội dung gốc |
| `scripts/` | Khởi động local/LAN và xuất báo cáo | Tái lập demo, giảm lỗi cấu hình; cần hướng dẫn đúng script hiện dùng |
| `demo/` | JavaFX quản lý sinh viên/máy tính | Không thuộc nghiệp vụ AquaTrade, không phải các lab Flutter chỉ vì có tên demo |
| `demo1/` | JavaFX mẫu và calculator | Cùng nhóm mã thử nghiệm ngoài phạm vi ứng dụng mobile |
| `.runtime/` | Log, PID, bản sao lưu video, AVD và bản chuẩn bị publish | Dữ liệu vận hành cục bộ; không đưa nguyên thư mục lên Git |
| `.history/` | Lịch sử chỉnh sửa của công cụ | Không phải lịch sử commit, không là bằng chứng đóng góp đáng tin tương đương Git |
| `.github/` | Hook hỗ trợ modernize Java | Hiện chưa thấy workflow kiểm thử/phát hành CI trong thư mục này |
| `.idea/` | Thiết lập IDE | Hỗ trợ máy phát triển; không phải chức năng sản phẩm |
| `.git/` | Đối tượng, nhánh và cấu hình Git | Quản lý phiên bản; remote của workspace và kho AquaTrade đang có khác biệt |
| `tmp/` | Tệp tạm/ảnh kiểm tra tài liệu | Phục vụ quá trình tạo sản phẩm, không là đầu ra chính |

`demo.zip` là một tệp nén ở root, không phải module triển khai. Không đưa vào bộ mã nộp học phần nếu không có mục đích và nội dung được xác định rõ.

## 5 Đi sâu vào ứng dụng Flutter

### 5.1 Luồng kiến trúc cần giải thích được

```text
Thao tác người dùng
  -> Screen / Widget
  -> Provider / ChangeNotifier
  -> Repository
  -> ApiService hoặc nguồn lưu trữ cục bộ
  -> Backend / JSON / cache
  -> Model / state
  -> UI cập nhật
```

`main.dart` tạo ApiService, LocalService, các repository và MultiProvider. Đây là nơi lắp các thành phần; không nên chứa thêm quy tắc tính tiền hoặc xử lý video. Hiện có khoảng 117 tệp Dart dưới `lib` theo phạm vi đếm mã nguồn, nhưng số tệp không đại diện cho mức đáp ứng học phần.

| Thư mục Flutter | Trách nhiệm thực tế | Cách dùng làm bằng chứng |
|---|---|---|
| `lib/core/router` | Route, shell, redirect, catalog preview | Chọn một sản phẩm, đi tới chi tiết/giỏ/đơn, kiểm tra Back và quay lại sau login |
| `lib/core/theme` | Màu, chữ, khoảng cách, ThemeData | Chứng minh tính nhất quán; không gọi có dark mode khi chưa có cơ chế chuyển theme |
| `lib/core/constants`, `utils` | Hằng và định dạng chung | Tránh dữ liệu vùng miền/định dạng tiền lặp trong từng màn |
| `lib/features` | Các màn theo nghiệp vụ | Chứng minh trải nghiệm thật: Home, Chợ, Auth, Cart, Checkout, Orders, Wallet, Chat, AI |
| `lib/providers` | Trạng thái tải/lỗi/dữ liệu và điều phối UI | Chỉ rõ khi nào notifyListeners và phạm vi widget cần dựng lại |
| `lib/shared_providers` | Trạng thái vai trò dùng chung | Kiểm tra nhất quán với AuthProvider khi đăng nhập/đăng xuất/đổi tài khoản |
| `lib/data/models` | Dữ liệu Dart và mapping JSON | Đối chiếu field API, trạng thái enum, giá trị null và kiểu số |
| `lib/data/repositories` | Hợp đồng thao tác theo nghiệp vụ, API/cache | Giải thích vì sao UI không tự gửi HTTP hoặc tự quyết số dư |
| `lib/data/services/remote` | Dio, token/refresh, Cloudinary | Chứng minh base URL, timeout, xử lý 401 và upload |
| `lib/data/services/local` | SQLite và cache | Đóng/mở app, kiểm tra dữ liệu còn; phân biệt Android với web |
| `lib/widgets` | Thành phần UI dùng chung và AuthGate | Tái sử dụng, giảm lệch giao diện và thể hiện trạng thái guest |
| `assets` | Ảnh và tài nguyên của app | Quản lý theo chức năng, khai báo pubspec; không kèm ảnh tham khảo không dùng vào bản phát hành |
| `test` | Widget và route tests | Chuyển từ kiểm tra màn tồn tại sang kiểm tra hành vi, lỗi và state |
| `android` | Gradle, manifest, applicationId, ký APK | Quyền Internet/media, địa chỉ host emulator, debug/release, versioning |
| `ios`, `macos` | Runner, cấu hình và quyền Apple | Cần môi trường Apple để build/kiểm chứng; có folder chưa đủ chứng minh đã chạy |
| `web`, `windows`, `linux` | Runner/nền tảng khác | Chốt tính năng hỗ trợ ở từng nền tảng, đặc biệt file picker và SQLite |
| `docs` | Quyết định phiên, guest và backlog | Hữu ích nhưng cần sửa phần đã lỗi thời trước khi dùng làm căn cứ |
| `build`, `.dart_tool` | Kết quả sinh bởi công cụ | Không coi là source, không đẩy toàn bộ lên Git |

### 5.2 Những điểm dễ đánh giá nhầm

`AiProvider.analyzeMarketData` hiện tạo kết quả phân tích thị trường mô phỏng sau một khoảng chờ. Trong khi đó `features/ai_scan/ai_order_count_screen.dart` có luồng upload video, start-ai và đọc lại chi tiết đơn từ backend. Không kết luận toàn bộ AI của Flutter là mock chỉ từ một provider; cũng không dùng provider mock làm bằng chứng phân tích thị trường thật.

Giỏ hàng mã hóa JSON vào SharedPreferences dưới khóa `local_cart`. LocalService tạo các bảng SQLite listings, orders và posts; nhánh web trả null. Repository đơn hàng mặc định forceRefresh=true. Vì vậy app có lưu cục bộ nhưng chưa tự nhiên trở thành offline-first; cần chứng minh cụ thể chức năng nào dùng được khi mất mạng và chức năng nào phải chờ server.

### 5.3 Điểm cần ưu tiên kiểm chứng

1. **Phí checkout:** Flutter đang cộng ship 25.000đ mỗi nhóm seller; backend tính ship 50.000đ và AI 25.000đ mỗi item/đơn. Đây là khác biệt hành vi cần thống nhất trước khi demo thanh toán.
2. **Form:** Register hiện kiểm tra mật khẩu tối thiểu 6 ký tự. Nếu dùng màn này chứng minh đúng Lab 7, cần đối chiếu yêu cầu 8 ký tự và có chữ số, cùng focus/keyboard/validation feedback.
3. **Responsive:** nhiều widget test dựng viewport 1920×1080 với DPR 1 và bỏ qua lỗi có chữ `overflowed`. Các test đó không chứng minh giao diện không tràn trên điện thoại.
4. **Kiểm thử:** 13 khai báo testWidgets là số ca đọc được trong source, không phải kết quả chạy đạt. Chưa thấy các ca unit-style hoặc `integration_test` trong phạm vi thư mục đã khảo sát.
5. **Thông báo:** chưa thấy package/cài đặt local notification. Cần xác định bài Lab 10 nằm riêng hay sẽ tích hợp vào app; không thay bằng STOMP.
6. **Phát hành:** APK đã cài demo là debug. Gradle release hiện vẫn dùng signingConfig debug; chưa coi đây là bản production-signed theo mẫu Final Defense.

## 6 Góc nhìn về Core Backend

Core tập trung phần lớn quy tắc giao dịch: tài khoản, listing, đơn hàng, ví, bằng chứng AI, quản trị và tranh chấp. Đây là nền tảng để Flutter có dữ liệu và hành vi thực, thay vì chỉ là bộ màn hình tĩnh.

| Nhánh | Trách nhiệm | Điểm phải giải thích |
|---|---|---|
| `controller` | Endpoint, request/response, validation và quyền cấp API | Người dùng gọi thao tác gì, dữ liệu hợp lệ ra sao |
| `service`, `service/impl` | Quy tắc và transaction | Khi nào giữ tiền, xác nhận, hoàn tiền, chi trả |
| `domain`, `domain/enums` | Entity, quan hệ, trạng thái | Một listing có nhiều đơn; mỗi đơn có nhiều proof |
| `dto` | Hợp đồng API | Field nào cần cho Flutter, tránh ép UI dùng cấu trúc entity |
| `repository` | Truy vấn và lưu dữ liệu | Tồn kho, quyền sở hữu, tổng tiền và lịch sử |
| `security` | JWT, filter nội bộ, phân quyền | Authentication khác authorization; role khác ownership |
| `realtime` | Factory/publisher sự kiện | Vì sao gửi sau commit; khi gửi Redis thất bại thì dữ liệu vẫn ở database |
| `config` | CORS, executor, WebSocket, khởi tạo/sửa DB | Phân biệt cấu hình demo với cấu hình triển khai |
| `src/test` | Service/controller/integration tests | Test H2/mock không thay thế PostgreSQL + AI + Redis end-to-end |
| `src/main/resources` | Cấu hình và tài nguyên | Secret qua môi trường khi công khai; không đưa keystore riêng lên Git |
| `uploads`, `target` | Media và kết quả build | Không phải mã nguồn để đồng bộ toàn bộ |

Điểm mạnh là nghiệp vụ giữ tiền và proof theo mẻ đã có code/test. Điểm cần tăng cường gồm giới hạn chuyển trạng thái đơn, bảo vệ tồn kho khi mua đồng thời, hợp nhất các luồng tranh chấp và thay sửa schema lúc chạy bằng migration có kiểm soát. Không cần mở rộng thêm nghiệp vụ nếu các luồng cốt lõi chưa thống nhất với mobile.

Workspace hiện tại và bản đã đưa lên GitHub không hoàn toàn giống nhau về cấu hình. Bản công khai đã tách credentials, yêu cầu key nội bộ hợp lệ và chỉ seed demo khi bật cấu hình. Bản demo local được giữ nguyên để không gián đoạn. Kết quả core 32 test thuộc bản chuẩn bị publish; kết quả core 30 test trong evidence báo cáo cũ thuộc snapshot trước đó.

## 7 Góc nhìn về Realtime Service

Realtime là đường thông báo sự thay đổi, còn Core/database là nguồn dữ liệu đối chiếu. Gateway không nên tự quyết định chi trả hoặc số lượng giao dịch.

| Nhánh | Vai trò |
|---|---|
| `client` | Gọi Core để kiểm tra quyền truy cập đơn |
| `config` | Redis, endpoint WebSocket/SockJS, origins và security flags |
| `security` | Principal, JWT CONNECT và quyền SUBSCRIBE |
| `dto` | Envelope sự kiện và request debug |
| `service` | Nhận Redis, kiểm tra event, định tuyến và broadcast |
| `controller` | Endpoint thử nghiệm và phản hồi lỗi |
| `resources/static` | Trang kiểm tra realtime dành cho phát triển |
| `src/test` | Smoke test startup, health và đường phát sự kiện |

Phần này tạo chiều sâu cho kiến thức async/state: app đang mở có thể nhận thay đổi mà không tải lại toàn trang. Tuy nhiên auth/guard của gateway đang là tùy chọn mặc định tắt. Redis Pub/Sub chưa có cơ chế lưu để phát lại trong triển khai hiện tại; cần tải lại trạng thái từ Core khi kết nối lại. WebSocket trong app không đồng nghĩa có thông báo trên thanh thông báo Android khi app bị đóng.

## 8 Góc nhìn về AI Service

| Nhánh/tệp | Vai trò thực | Giá trị minh chứng |
|---|---|---|
| `api_server.py` | FastAPI, nhận job/snapshot/status | Hợp đồng giữa nghiệp vụ và tác vụ AI |
| `headless_runner.py` | Điều khiển xử lý không cần GUI | Đường tích hợp demo hiện tại |
| `celery_app.py`, `tasks.py` | Worker và điều phối khi có Celery | Khả năng tách tác vụ dài khỏi request |
| `src/core` | Counter, tracker, Kalman, re-id và growth | Thuật toán và các giới hạn của từng chỉ số |
| `src/ui` | PyQt desktop | Công cụ độc lập cho AI; không phải màn Flutter |
| `models` | Weights thực dùng | Cần hash, loại model, nhãn và nguồn training tương ứng |
| `datasets` | Cấu hình/tập dữ liệu | Nguồn, nhãn, split và cách tránh rò rỉ dữ liệu |
| `data` | Video/kết quả/ảnh và log training | Phân biệt dữ liệu đầu vào, đầu ra và log lịch sử |
| `.venv`, `__pycache__`, `.history` | Môi trường hoặc tệp sinh | Không đưa vào bộ source nộp/publish |

Mục tiêu học phần là chứng minh AI tạo giá trị cho thao tác mobile: chọn video, tạo job, theo dõi trạng thái, nhận kết quả và đối soát theo đơn. Không cần dùng GUI Python để thay toàn bộ phần trải nghiệm mobile.

Nhóm xác nhận **mAP >95%**. Để bảo vệ chặt chẽ, cần xác định đó là mAP@0.50 hay mAP@0.50:0.95, box hay mask và trên tập nào. Không diễn giải thành đếm đúng hơn 95% video. Percentile 95 để chốt số đếm và ngưỡng nghiệp vụ 10% là hai đại lượng khác với mAP.

Có một khoảng trống truy xuất cần chú ý: `datasets/data.yaml` khai báo hai lớp `ca_nho`, `ca_to`, trong khi log startup model demo ghi một lớp `{0: 'fish'}`. Điều này chưa chứng minh model sai, nhưng cho thấy không nên tự gắn một log train bất kỳ cho `best.pt` hiện tại. Cần một manifest nối đúng weights, dataset, cấu hình và metric. Health score cố định trong payload cũng không là kết quả kiểm định sức khỏe.

## 9 Góc nhìn về Web React

`AquaFront/src` chia components, features, pages, services và utils. Web chia sẻ backend nhưng quản lý phiên bằng Axios/localStorage, khác với Dio/secure storage của Flutter. Hai client không tự nhất quán chỉ vì gọi cùng server.

Web hữu ích cho quản trị, duyệt tin, duyệt yêu cầu nạp và đối chiếu trạng thái với người mua/người bán trên emulator. Trong bảo vệ học phần mobile, nên để Flutter thực hiện hành trình người dùng chính; React trình bày vai trò hỗ trợ hoặc quản trị. Không gọi React web là React Native hay xem web React như một nền tảng Flutter đã được kiểm chứng.

README của AquaFront vẫn là tài liệu Create React App mặc định. `BACKEND_INTEGRATION_GUIDE.md` còn chứa JSON bọc nội dung hướng dẫn và mô tả một số contract/phí đã cũ. Nên ưu tiên controller/DTO và code đang chạy khi có mâu thuẫn, sau đó cập nhật tài liệu.

## 10 Tài liệu vận hành và đầu ra báo cáo

`docs/capstone-reports` là bản nội dung chỉnh sửa; `assets` là sơ đồ dựng từ code, không phải screenshot thiết bị hoặc Figma; `evidence` ghi kiểm thử và nguồn số liệu. `output/pdf` và ZIP là các bản xuất. Thư mục `output/AquaTrade-Capstone-Reports` đã giải nén có thể trở thành bản cũ nếu không giải nén lại sau khi ZIP được cập nhật. Cần chọn một nguồn nội dung chuẩn để tránh sửa nhầm nhiều bản.

`flutter/aquatrade_app/docs` chứa các quyết định đáng giá nhưng có phần đã lỗi thời: audit-backlog còn ghi chat là placeholder dù đã có provider/repository chat; demo-shortcuts nói nạp cộng ngay và listing AVAILABLE ngay, trong khi mã hiện dùng PENDING và PENDING_REVIEW. README root cũng gọi Flutter là prototype cũ dù app đã được cài để demo. Các mô tả này cần được đối chiếu trước khi trình bày cho giảng viên.

`scripts/start-local.ps1` là cách khởi động các dịch vụ trên một máy. Các script Machine 1 là tài liệu của topology LAN cũ. Chạy localhost vẫn có nhiều tiến trình và vẫn cần Internet cho Cloudinary; không đồng nghĩa toàn bộ sản phẩm chạy offline.

Kho [CamLeVan/AquaTrade](https://github.com/CamLeVan/AquaTrade) được kiểm tra trong lượt phân tích này hiện có README, core-backend và realtime-service. Flutter, AI và web chưa nằm trong kho đó. Đây là kết quả đúng với phạm vi đẩy mã trước đó, nhưng chưa là kho đầy đủ để người chấm tái lập toàn bộ capstone. Workspace hiện vẫn trỏ remote khác là AQUATRADE_AI. Cần quản lý rõ phạm vi/phiên bản, không tự cho rằng hai kho đã đồng bộ.

## 11 Thứ tự ưu tiên và phân công theo phần việc

| Thứ tự | Việc nên chốt | Người phối hợp theo phân công hiện có | Bằng chứng hoàn thành |
|---|---|---|---|
| 1 | Xác định bộ bài lab riêng và phạm vi bắt buộc của capstone | Cả nhóm trao đổi giảng viên | Yêu cầu áp dụng rõ cho từng bài, tránh gán rubric lab sang capstone hoặc ngược lại |
| 2 | Chốt một luồng Flutter mua hàng tới AI và đối soát | Huy + Cảm + Sơn | Video thao tác, order/proof ID khớp dữ liệu backend |
| 3 | Đồng bộ phí và phản hồi lỗi trên mobile | Huy + Cảm | Tổng UI khớp tổng server; thiếu tiền/lỗi mạng không báo thành công |
| 4 | Bổ sung kiểm thử Flutter có hành vi và không nuốt overflow | Huy, Cảm hỗ trợ mock/contract | Các ca form, route, lỗi, phiên, giỏ và một luồng tích hợp chạy đạt |
| 5 | Kiểm tra phone nhỏ, phone lớn, tablet, bàn phím và xoay màn | Huy | Ảnh/kịch bản trước sau và log không tràn bố cục |
| 6 | Manifest model và bảng metric có nguồn | Sơn | Weights/hash, nhãn, dataset/split, mAP cụ thể và clip đối chiếu số đếm |
| 7 | Cache và hành vi mất mạng/đổi tài khoản | Huy + Cảm | Dữ liệu đọc cũ được phân biệt; không lộ cache của tài khoản trước |
| 8 | Google Sign-In/local notification nếu thuộc yêu cầu áp dụng | Huy + Cảm | Bài lab hoặc luồng tích hợp và thông báo Android thực |
| 9 | Profile và đóng gói release | Huy + Cảm | Trace DevTools, bảng cấu hình thiết bị, APK release và ký phù hợp |
| 10 | Mã nguồn và hồ sơ đồng nhất | Cả nhóm | Repository có đủ module cần thiết, README tái lập và commit tương ứng báo cáo/video |

Đây là thứ tự đề xuất theo rủi ro đối với chứng minh học phần, không phải điểm số hoặc kết luận chấm bài. Với hiện trạng này, bổ sung tính năng server mới có giá trị thấp hơn việc khép kín một hành trình mobile và làm chắc các bằng chứng UI, test, offline và release.

## 12 Nguồn đối chiếu chính

### Học liệu và mẫu

- Bộ `Module1_...` tới `Module12_...` trong `C:/Users/camle/Downloads`: kiến thức Flutter, Dart, UI, routing, responsive, form, REST, persistence, auth, test và deployment.
- [Lab 7 Forms và Validation](<C:/Users/camle/Downloads/Lab 7_Building a Signup Form with Validation & Good UX.docx>): yêu cầu form, mật khẩu, focus và quy cách bài nộp.
- [Lab 8 API](<C:/Users/camle/Downloads/LAB 8_Building an API-powered List Screen.docx>): http, FutureBuilder, Service Layer và các trạng thái UI.
- [Lab 9 JSON Storage](<C:/Users/camle/Downloads/LAB 9_Working With Local JSON Storage.docx>): tệp JSON, persistence và CRUD/search.
- [Lab 10 Auth và Notifications](<C:/Users/camle/Downloads/LAB 10_Authentication, Session Management & Notifications.docx>): năm project thành phần, Full project, Google Sign-In và Local Notification bắt buộc LO7.
- [Mẫu Proposal](C:/Users/camle/Downloads/Capstone-Report-1-Proposal.md), [mẫu Architecture](C:/Users/camle/Downloads/Capstone-Report-2-Architecture.md), [mẫu AI Testing](C:/Users/camle/Downloads/Capstone-Report-3-AI-Testing.md), [mẫu Final Defense](C:/Users/camle/Downloads/Capstone-Report-4-Final-Defense.md).
- [Mẫu Mini Project](C:/Users/camle/Downloads/Mini-Project-2-Report-Template.md): checklist, cấu trúc kỹ thuật, screenshot và phản ánh khó khăn thực hiện.
- Các Section 7 cloud, Section 8 performance, Section 9 advanced topics và bài AI `cross platform development w13.pdf`: nguồn bổ trợ về lựa chọn kiến trúc, xử lý ở cloud/device, hiệu năng và bảo vệ dữ liệu. Không dùng giá/benchmark minh họa trong slide làm số liệu hiện hành.

### Mã nguồn tiêu biểu

- [Khởi tạo Flutter](../flutter/aquatrade_app/lib/main.dart).
- [Checkout Flutter](../flutter/aquatrade_app/lib/features/checkout/checkout_confirm_screen.dart).
- [Form đăng ký](../flutter/aquatrade_app/lib/features/auth/register_screen.dart).
- [Widget test ví](../flutter/aquatrade_app/test/features/wallet/wallet_test.dart).
- [Repository đơn hàng](../flutter/aquatrade_app/lib/data/repositories/order_repository.dart).
- [AI theo đơn](../flutter/aquatrade_app/lib/features/ai_scan/ai_order_count_screen.dart).
- [Nghiệp vụ core](../core-backend/src/main/java/com/aquatrade/core/service/impl/OrderServiceImpl.java).
- [Gateway định tuyến](../realtime-service/src/main/java/com/aquatrade/realtime/service/EventRouter.java).
- [API AI](../ai-service/api_server.py), [counter](../ai-service/src/core/fish_counter.py), [dataset YAML](../ai-service/datasets/data.yaml).

Các nhận định về chưa có bài lab riêng, chưa có profiling hoặc chưa có release chỉ áp dụng với phạm vi tệp và bằng chứng đang thấy; có thể cập nhật nếu nhóm cung cấp thêm thư mục hoặc kết quả tương ứng.

### Danh mục Module đã đọc

- [Module1_Introduction_to_Flutter.pptx.pdf](<C:/Users/camle/Downloads/Module1_Introduction_to_Flutter.pptx.pdf>), 27 trang PDF.
- [Module2_Dart_Essentials.pptx.pdf](<C:/Users/camle/Downloads/Module2_Dart_Essentials.pptx.pdf>), 26 trang PDF.
- [Module3_Advanced_Dart.pptx.pdf](<C:/Users/camle/Downloads/Module3_Advanced_Dart.pptx.pdf>), 25 trang PDF.
- [Module4_Flutter UI Fundamentals.pptx.pdf](<C:/Users/camle/Downloads/Module4_Flutter UI Fundamentals.pptx.pdf>), 26 trang PDF.
- [Module5_Navigation & State Management in Flutter.pptx.pdf](<C:/Users/camle/Downloads/Module5_Navigation & State Management in Flutter.pptx.pdf>), 34 trang PDF.
- [Module6_Responsive Ui & Adaptive Layouts.pptx.pdf](<C:/Users/camle/Downloads/Module6_Responsive Ui & Adaptive Layouts.pptx.pdf>), 24 trang PDF.
- [Module7_Forms and Validation.pptx.pdf](<C:/Users/camle/Downloads/Module7_Forms and Validation.pptx.pdf>), 25 trang PDF.
- [Module8_Working with RESTful APIs & JSON in Flutter.pptx.pdf](<C:/Users/camle/Downloads/Module8_Working with RESTful APIs & JSON in Flutter.pptx.pdf>), 24 trang PDF.
- [Module9_Local Storage & Persistence in Flutter.pptx.pdf](<C:/Users/camle/Downloads/Module9_Local Storage & Persistence in Flutter.pptx.pdf>), 24 trang PDF.
- [Module10_Authentication, Session Management & Notifications.pptx.pdf](<C:/Users/camle/Downloads/Module10_Authentication, Session Management & Notifications.pptx.pdf>), 34 trang PDF.
- [Module11_Testing & Debugging in Flutter.pptx.pdf](<C:/Users/camle/Downloads/Module11_Testing & Debugging in Flutter.pptx.pdf>), 22 trang PDF.
- [Module12_Performance Optimization & App Deployment.pptx.pdf](<C:/Users/camle/Downloads/Module12_Performance Optimization & App Deployment.pptx.pdf>), 24 trang PDF.
