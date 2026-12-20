# Bộ bốn báo cáo AquaTrade AI

Nhóm **Đom đóm**, hướng dẫn bởi **TS. Nguyễn Thanh Tuấn**.

| Thành viên | Mã sinh viên |
|---|---|
| Nguyễn Thái Sơn | 23IT.EB086 |
| Lê Văn Cảm | 23IT.B016 |
| Phạm Mai Gia Huy | 23IT.B081 |

Biên soạn tiếng Việt theo bốn mẫu được cung cấp, đối chiếu mã nguồn ngày **11/11/2026**. Các bản gốc trong Downloads được giữ nguyên.

| Báo cáo | Nội dung | Số trang PDF |
|---|---|---:|
| 1. Proposal | Bài toán, persona, yêu cầu, tiêu chí nghiệm thu, nguyên mẫu và phạm vi | 13 |
| 2. Architecture | Kiến trúc, phân lớp Flutter, ERD, API, quyền và nghiệp vụ | 11 |
| 3. AI & Testing | Pipeline AI, nhiều mẻ, cache, số liệu lịch sử, kết quả kiểm thử mới | 10 |
| 4. Final Defense | Tổng kết sáu chương, sơ đồ, đánh giá, triển khai một máy và hồ sơ bảo vệ | 32 |

## Thành phần

- Bốn tệp Markdown: bản chỉnh sửa nội dung; ảnh dùng đường dẫn tương đối trong `assets/`.
- Bốn PDF nằm tại `output/pdf/` của dự án; trong gói ZIP nằm ở thư mục `PDF/`.
- `assets/`: sáu sơ đồ/wireframe dựng từ mã nguồn; không phải ảnh chụp thiết bị hoặc ảnh xuất Figma.
- `evidence/`: kết quả kiểm tra và XML Surefire đã bỏ thông tin môi trường; script kiểm tra số học riêng cho báo cáo.

## Các kết quả được xác nhận trong đợt biên soạn

Core: 30 test đạt. Realtime: 1 smoke test đạt. React: 2 suite, 3 test đạt; production build thành công với cảnh báo. Sáu kiểm tra số học Python riêng đạt, không phải benchmark model. Flutter test chưa trả kết quả trong lần thử; không công bố pass/fail. Xem `evidence/validation-summary.json`.

Không công bố accuracy số đếm, latency, RAM, FPS hoặc coverage khi chưa đo. Các metric mAP được ghi rõ là log huấn luyện lịch sử; health score cố định không được trình bày như chẩn đoán AI. Cache cục bộ không được gọi là tự đồng bộ offline hoàn chỉnh.

## Liên kết và phần bổ sung

- [Figma AquaTrade](https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade): nhóm cung cấp, chưa kiểm chứng từng frame thiết kế.
- [GitHub AquaTrade](https://github.com/CamLeVan/AquaTrade): URL do nhóm cung cấp. Snapshot mã đối chiếu nằm trong workspace AQUATRADE_AI với remote khác; chưa kiểm chứng hai kho đồng nhất.
- [Video demo AquaTrade AI trên Google Drive](https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link).
- Lớp học phần: Phát triển ứng dụng di động đa nền tảng (9). Phân công: Huy - Frontend; Sơn - AI Service; Cảm - Backend. Ngày nộp chính thức sẽ được nhóm chốt.

Nội dung bốn báo cáo đã hoàn thiện theo bằng chứng hiện có. Slide, video, APK ký phát hành là các sản phẩm riêng; kịch bản và checklist trong Báo cáo 4 không thay thế các tệp đó.
