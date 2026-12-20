# Chạy AquaTrade AI trên một máy Windows

Mở PowerShell tại thư mục gốc dự án. Các dịch vụ vẫn chạy riêng nhưng kết nối qua localhost, không cần IP Wi-Fi.

## Chuẩn bị

- Java 21, Maven, Node.js, Python và các thư viện trong `ai-service/requirements.txt`.
- PostgreSQL chạy tại localhost:5432; tạo database `aquatrade_db`. Cấu hình mặc định: user `postgres`, password `root`. Nếu khác, đặt `SPRING_DATASOURCE_USERNAME` và `SPRING_DATASOURCE_PASSWORD` trong cửa sổ chạy core.
- Redis chạy tại localhost:6379 (có thể dùng Redis trong Laragon). Không cần Docker nếu đã có PostgreSQL và Redis cục bộ.
- Model `ai-service/models/best.pt`.
- Lần đầu chạy web: vào `AquaFront` và chạy `npm install`.
- AI: dùng môi trường Python đã cài đủ thư viện; script ưu tiên `ai-service/.venv/Scripts/python.exe` nếu có, nếu không dùng `python`.

## Khởi động

Bật PostgreSQL và Redis trước. Sau đó mở bốn cửa sổ PowerShell tại thư mục gốc, mỗi cửa sổ chạy một lệnh:

```powershell
.\scripts\start-local.ps1 core
```
```powershell
.\scripts\start-local.ps1 realtime
```
```powershell
.\scripts\start-local.ps1 ai
```
```powershell
.\scripts\start-local.ps1 web
```

Mở http://localhost:3000. Dùng cửa sổ thường và ẩn danh để đăng nhập Buyer/Seller riêng.

| Dịch vụ | Địa chỉ |
|---|---|
| Web | http://localhost:3000 |
| Core API | http://localhost:8080/api/v1 |
| AI | http://localhost:8000 |
| Realtime health | http://localhost:8090/actuator/health |
| WebSocket | ws://localhost:8090/ws |

Dừng mỗi dịch vụ bằng Ctrl+C trong cửa sổ tương ứng. Script không khởi động Celery worker; AI có nhánh chạy nền khi không có worker.

## Flutter (tùy chọn)

Flutter trên Windows/web mặc định dùng localhost. Android Emulator dùng địa chỉ máy chủ `10.0.2.2`:

```powershell
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1 --dart-define=REALTIME_WS_URL=ws://10.0.2.2:8090/ws
```

## Ghi chú

- Chạy trên một máy vẫn cần Internet cho Cloudinary tải video/ảnh; đây chưa phải chế độ offline hoàn toàn.
- Dữ liệu ở máy demo cũ không tự chuyển sang database cục bộ. Muốn giữ dữ liệu phải xuất và nhập PostgreSQL riêng.
- Cấu hình LAN vẫn có thể ghi đè bằng `APP_BASEURL`, `AI_SERVICE_URL`, `REDIS_HOST`, `CORE_BACKEND_URL` khi chạy dịch vụ trực tiếp.
