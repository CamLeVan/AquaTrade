"""Generate the 12-Slide Oral Defense Presentation (.pptx) for AquaTrade AI."""
from pathlib import Path
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt

ROOT = Path(r"d:\VKU_learning\HK7\MultiFlatForm\final\AQUATRADE_AI")
ASSETS = ROOT / "docs" / "capstone-reports" / "assets"
OUT_PPTX = ROOT / "docs" / "capstone-reports" / "AquaTrade_AI_Defense_Slides.pptx"

NAVY = RGBColor(15, 42, 55)
TEAL = RGBColor(13, 148, 136)
AQUA = RGBColor(19, 236, 200)
DARK = RGBColor(15, 23, 42)
MUTED = RGBColor(71, 85, 105)
LIGHT = RGBColor(248, 250, 252)
WHITE = RGBColor(255, 255, 255)

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
blank = prs.slide_layouts[6]


def add_header(slide, num, title, subtitle=""):
    # Top navy bar
    bar = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(1.1))
    bar.fill.solid()
    bar.fill.fore_color.rgb = NAVY
    bar.line.fill.background()

    # Accent strip
    strip = slide.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(1.1), Inches(13.333), Inches(0.06))
    strip.fill.solid()
    strip.fill.fore_color.rgb = AQUA
    strip.line.fill.background()

    tb = slide.shapes.add_textbox(Inches(0.6), Inches(0.18), Inches(10.8), Inches(0.8))
    tf = tb.text_frame
    tf.word_wrap = True
    p = tf.paragraphs[0]
    p.text = title
    p.font.size = Pt(24)
    p.font.bold = True
    p.font.color.rgb = WHITE
    if subtitle:
        p2 = tf.add_paragraph()
        p2.text = subtitle
        p2.font.size = Pt(12)
        p2.font.color.rgb = AQUA

    # Slide number badge
    nb = slide.shapes.add_textbox(Inches(11.8), Inches(0.32), Inches(1.0), Inches(0.45))
    np = nb.text_frame.paragraphs[0]
    np.text = f"{num:02d} / 12"
    np.alignment = PP_ALIGN.RIGHT
    np.font.size = Pt(13)
    np.font.bold = True
    np.font.color.rgb = AQUA


def add_bullets(slide, left, top, width, height, items, font_size=15):
    tb = slide.shapes.add_textbox(Inches(left), Inches(top), Inches(width), Inches(height))
    tf = tb.text_frame
    tf.word_wrap = True
    for idx, item in enumerate(items):
        p = tf.paragraphs[0] if idx == 0 else tf.add_paragraph()
        p.space_after = Pt(10)
        if isinstance(item, tuple):
            r1 = p.add_run()
            r1.text = f"▸ {item[0]}: "
            r1.font.bold = True
            r1.font.size = Pt(font_size)
            r1.font.color.rgb = TEAL
            r2 = p.add_run()
            r2.text = item[1]
            r2.font.size = Pt(font_size)
            r2.font.color.rgb = DARK
        else:
            p.text = f"▸ {item}"
            p.font.size = Pt(font_size)
            p.font.color.rgb = DARK


def add_card(slide, left, top, width, height, title, value, sub=""):
    box = slide.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(left), Inches(top), Inches(width), Inches(height))
    box.fill.solid()
    box.fill.fore_color.rgb = LIGHT
    box.line.color.rgb = TEAL
    box.line.width = Pt(1.5)

    tb = slide.shapes.add_textbox(Inches(left + 0.18), Inches(top + 0.14), Inches(width - 0.36), Inches(height - 0.25))
    tf = tb.text_frame
    tf.word_wrap = True
    p0 = tf.paragraphs[0]
    p0.text = title
    p0.font.size = Pt(11.5)
    p0.font.bold = True
    p0.font.color.rgb = MUTED

    p1 = tf.add_paragraph()
    p1.text = value
    p1.font.size = Pt(24)
    p1.font.bold = True
    p1.font.color.rgb = NAVY

    if sub:
        p2 = tf.add_paragraph()
        p2.text = sub
        p2.font.size = Pt(10.5)
        p2.font.color.rgb = TEAL


def add_pic_fit(slide, path: Path, left, top, max_w, max_h):
    if not path.exists():
        return
    from PIL import Image
    with Image.open(path) as im:
        iw, ih = im.size
    ratio = min(max_w / iw, max_h / ih)
    w, h = iw * ratio, ih * ratio
    x = left + (max_w - w) / 2
    y = top + (max_h - h) / 2
    slide.shapes.add_picture(str(path), Inches(x), Inches(y), width=Inches(w), height=Inches(h))


# --- SLIDE 1: COVER ---
s1 = prs.slides.add_slide(blank)
bg = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0), Inches(0), Inches(13.333), Inches(7.5))
bg.fill.solid()
bg.fill.fore_color.rgb = NAVY
bg.line.fill.background()

accent = s1.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(0.8), Inches(1.4), Inches(0.14), Inches(4.5))
accent.fill.solid()
accent.fill.fore_color.rgb = AQUA
accent.line.fill.background()

tb = s1.shapes.add_textbox(Inches(1.2), Inches(1.35), Inches(11.2), Inches(5.0))
tf = tb.text_frame
tf.word_wrap = True
p = tf.paragraphs[0]
p.text = "ĐỒ ÁN PHÁT TRIỂN ỨNG DỤNG DI ĐỘNG ĐA NỀN TẢNG (VKU)"
p.font.size = Pt(14)
p.font.bold = True
p.font.color.rgb = AQUA

p2 = tf.add_paragraph()
p2.text = "AQUATRADE AI"
p2.font.size = Pt(46)
p2.font.bold = True
p2.font.color.rgb = WHITE
p2.space_before = Pt(10)

p3 = tf.add_paragraph()
p3.text = "Nền tảng giao dịch cá giống đa nền tảng tích hợp kiểm đếm bằng trí tuệ nhân tạo"
p3.font.size = Pt(20)
p3.font.color.rgb = RGBColor(204, 251, 241)

p4 = tf.add_paragraph()
p4.text = "Cross-Platform Aquaculture Fingerling Trading Platform with AI-Powered Counting"
p4.font.size = Pt(14)
p4.font.italic = True
p4.font.color.rgb = RGBColor(153, 246, 228)
p4.space_after = Pt(24)

for line in [
    "Nhóm Đom Đóm: Lê Văn Cảm (23IT.B016) • Nguyễn Thái Sơn (23IT.EB086) • Phạm Mai Gia Huy (23IT.B081)",
    "Giảng viên hướng dẫn: TS. Nguyễn Thanh Tuấn  |  Học kỳ 1, năm học 2026–2027",
    "GitHub: github.com/CamLeVan/AQUATRADE_AI",
]:
    pl = tf.add_paragraph()
    pl.text = line
    pl.font.size = Pt(13)
    pl.font.color.rgb = WHITE
    pl.space_after = Pt(4)


# --- SLIDE 2: PROBLEM SPACE ---
s2 = prs.slides.add_slide(blank)
add_header(s2, 2, "Bài toán thực tiễn & Nỗi đau thị trường cá giống", "Tại sao cần AquaTrade AI?")
add_bullets(s2, 0.7, 1.5, 11.8, 5.2, [
    ("Sai số kiểm đếm thủ công (10–25%)", "Cá giống kích thước nhỏ, bơi chồng lấn, dễ sốc khi thao tác lâu; đếm bằng mắt hoặc ước lượng theo thể tích gây sai lệch lớn."),
    ("Thiếu bằng chứng minh bạch khi tranh chấp", "Thông tin lô hàng, video quay cá và thỏa thuận nằm rời rạc trên Zalo/điện thoại, không gắn vào hồ sơ đơn hàng thống nhất."),
    ("Rủi ro niềm tin thanh toán hai chiều", "Người nuôi ngại chuyển khoản trước khi đủ số lượng; trại giống ngại xuất hàng xa khi chưa được đảm bảo chi trả."),
    ("Điều kiện mạng yếu tại khu vực ao nuôi", "Ứng dụng di động cần hỗ trợ đọc bộ nhớ đệm cục bộ và đồng bộ nền tự động khi kết nối phục hồi."),
], font_size=16)

# --- SLIDE 3: SOLUTION & VALUE ---
s3 = prs.slides.add_slide(blank)
add_header(s3, 3, "Giải pháp tổng thể & Giá trị cốt lõi", "Kết nối Thương mại điện tử • Ví ký quỹ Escrow • AI YOLOv8n-seg • Realtime")
add_card(s3, 0.6, 1.5, 2.85, 2.2, "MOBILE ĐA NỀN TẢNG", "Flutter 3.x", "Clean Arch 3 tầng • 13 Modules • Offline-First SQLite")
add_card(s3, 3.65, 1.5, 2.85, 2.2, "KIỂM ĐẾM AI ĐA MẺ", "YOLOv8n-seg", "mAP@50 95.5%–97.1% • P95 Smart Stop • SHA-256 Proof")
add_card(s3, 6.7, 1.5, 2.85, 2.2, "VÍ KÝ QUỸ ESCROW", "Spring Boot", "12 Thực thể Postgres • @Version Lock • Sổ cái BigDecimal")
add_card(s3, 9.75, 1.5, 2.95, 2.2, "ĐỒNG BỘ TỨC THỜI", "Redis + STOMP", "Sự kiện sau afterCommit • Chat & Tiến độ AI Realtime")
add_bullets(s3, 0.7, 4.1, 11.9, 2.8, [
    ("Khác biệt cốt lõi", "Mỗi mẻ video AI gắn trực tiếp vào (orderId, proofId), cộng dồn các mẻ SUCCESS và đối soát hai phía theo ngưỡng nghiệp vụ 10%."),
    ("Đối tượng phục vụ", "3 vai trò đầy đủ (Buyer, Seller, Admin) kèm chế độ Khách (Guest Mode) cho phép khám phá trước khi đăng nhập."),
], font_size=15)

# --- SLIDE 4: FIGMA UI/UX ---
s4 = prs.slides.add_slide(blank)
add_header(s4, 4, "Thiết kế UI/UX & Nguyên mẫu tương tác Figma (30 màn hình)", "Ngôn ngữ thiết kế Aqua Crystal (#13ECC8 / #0F2A37) — Material 3")
add_pic_fit(s4, ASSETS / "figma-overview.png", 0.5, 1.4, 6.2, 5.5)
add_pic_fit(s4, ASSETS / "figma-screens-1.png", 6.85, 1.4, 6.0, 2.65)
add_pic_fit(s4, ASSETS / "figma-screens-2.png", 6.85, 4.2, 6.0, 2.7)

# --- SLIDE 5: SYSTEM ARCHITECTURE ---
s5 = prs.slides.add_slide(blank)
add_header(s5, 5, "Kiến trúc hệ thống hướng dịch vụ (SOA)", "5 thành phần chuyên biệt: Flutter, React, Core Backend, AI Service, Realtime Gateway")
add_pic_fit(s5, ASSETS / "system-architecture.png", 0.5, 1.35, 12.3, 5.8)

# --- SLIDE 6: CLEAN ARCH & OFFLINE SYNC ---
s6 = prs.slides.add_slide(blank)
add_header(s6, 6, "Clean Architecture 3 tầng & Offline-First Sync Engine", "Đảm bảo khả năng bảo trì, kiểm thử độc lập và chịu lỗi mạng tại vùng nuôi")
add_pic_fit(s6, ASSETS / "clean-architecture-3layer.png", 0.4, 1.4, 6.2, 5.5)
add_pic_fit(s6, ASSETS / "offline-sync-architecture.png", 6.75, 1.4, 6.2, 5.5)

# --- SLIDE 7: DATABASE ERD & SECURITY ---
s7 = prs.slides.add_slide(blank)
add_header(s7, 7, "Cơ sở dữ liệu PostgreSQL (12 thực thể) & Bảo mật đa lớp", "UUID • BigDecimal(15,2) • @Version Optimistic Locking • JWT + Ownership Guard")
add_pic_fit(s7, ASSETS / "domain-erd-full.png", 0.4, 1.35, 12.5, 5.85)

# --- SLIDE 8: ESCROW & ORDER LIFECYCLE ---
s8 = prs.slides.add_slide(blank)
add_header(s8, 8, "Quy trình Đơn hàng Ký quỹ (Escrow) & Bảo vệ dòng tiền", "Đảm bảo tính nhất quán tài chính xuyên suốt giữa Buyer, Seller và Admin")
add_bullets(s8, 0.7, 1.5, 11.8, 5.4, [
    ("Công thức đồng bộ Mobile – Backend", "Tổng đơn = (unitPriceAtPurchase × finalQuantity) + 50.000đ ship + 25.000đ phí AI."),
    ("Khóa tiền & Sổ cái bất biến", "Checkout trừ ví Buyer và ghi nhận ESCROW_LOCK trong cùng DB Transaction; mỗi listing tạo 1 Order độc lập."),
    ("Hủy đơn an toàn", "Chỉ hoàn tiền đối với đơn đã khóa ký quỹ (ESCROW_LOCKED trở đi) và tự động hoàn lại availableQuantity cho Listing."),
    ("Đối soát hai chiều & Giải ngân", "Buyer đối soát ≤ 10% → READY_TO_PAYOUT → Admin duyệt chi trả (ORDER_PAYOUT cho Seller, phí AI về SystemTreasury)."),
    ("Bảo mật giao vận", "JWT + Refresh Token xoay vòng, kiểm tra chủ sở hữu cho Order/Chat/Media, STOMP Topic Guard và biến môi trường cho secrets."),
], font_size=15.5)

# --- SLIDE 9: AI PIPELINE ---
s9 = prs.slides.add_slide(blank)
add_header(s9, 9, "Pipeline Kiểm đếm AI YOLOv8n-seg Đa Mẻ & Bằng chứng số", "Chống che khuất bằng phân vị 95 (P95) + Smart Stop + SHA-256 Proof")
add_pic_fit(s9, ASSETS / "ai-pipeline.png", 0.5, 1.35, 12.3, 4.1)
add_bullets(s9, 0.7, 5.55, 11.9, 1.7, [
    ("Thuật toán cốt lõi", "N̂ = int(P₉₅({cₜ | cₜ > 0})) kết hợp Smart Stop; ước tính sinh khối W = a · Aᵇ và chỉ số hoạt động FAI qua Kalman + Hungarian Tracker."),
    ("Bằng chứng số đa mẻ", "Upload Cloudinary trực tiếp có chữ ký, trả ảnh bounding box/mask + SHA-256 qua callback bảo mật X-Internal-Secret."),
], font_size=13.5)

# --- SLIDE 10: REAL AI BENCHMARKS ---
s10 = prs.slides.add_slide(blank)
add_header(s10, 10, "Kết quả Benchmark AI Thực nghiệm (5 Video, 100 Khung hình)", "YOLOv8n-seg (3.26M params, 6.47 MB) • Mean 75.35 ms • p50 70.67 ms • RAM +19.37 MB")
add_pic_fit(s10, ASSETS / "ai-benchmark-chart.png", 0.4, 1.4, 7.6, 5.5)
add_pic_fit(s10, ASSETS / "ai-detection-sample-1.png", 8.15, 1.4, 4.8, 2.65)
add_pic_fit(s10, ASSETS / "ai-detection-sample-2.png", 8.15, 4.2, 4.8, 2.65)

# --- SLIDE 11: TESTING & RELEASE APK ---
s11 = prs.slides.add_slide(blank)
add_header(s11, 11, "Kiểm thử tự động (53/53 PASS) & Đóng gói Signed Release APK", "Kiểm chứng đa tầng: Spring Boot • Flutter • Python • React • Realtime")
add_card(s11, 0.6, 1.5, 2.3, 1.85, "CORE BACKEND", "30 / 30", "JUnit 5 + Spring + H2")
add_card(s11, 3.1, 1.5, 2.3, 1.85, "FLUTTER APP", "13 / 13", "Router + 8 Features")
add_card(s11, 5.6, 1.5, 2.3, 1.85, "AI ALGORITHMS", "6 / 6", "P95 + Biomass Checks")
add_card(s11, 8.1, 1.5, 2.3, 1.85, "REACT + REALTIME", "4 / 4", "Jest + STOMP Smoke")
add_card(s11, 10.6, 1.5, 2.15, 1.85, "SIGNED APK", "60.1 MB", "RSA 2048-bit Release")
add_bullets(s11, 0.7, 3.75, 11.9, 3.2, [
    ("Hiệu năng giao diện", "Duy trì 58–60 FPS nhờ StatefulShellRoute, tree-shaking giảm >98% dung lượng font icon và tách tải nặng khỏi UI thread."),
    ("Nghiệm thu tích hợp AT01–AT10", "Đạt 10/10 kịch bản từ Guest Mode, Checkout đa đơn, AI 2 mẻ, Chặn truy cập trái phép đến Offline Cache & Admin Payout."),
    ("Bản dựng phát hành", "output/release/aquatrade-v1.0.0-release.apk đã ký bằng aquatrade-release.jks kèm mã kiểm tra SHA-256."),
], font_size=15)

# --- SLIDE 12: DEMO & CONCLUSION ---
s12 = prs.slides.add_slide(blank)
add_header(s12, 12, "Demo Trực Tiếp, Kết Luận & Hướng Phát Triển", "Cảm ơn Quý Thầy/Cô Hội đồng đã lắng nghe!")
add_bullets(s12, 0.7, 1.55, 11.8, 4.4, [
    ("Kết quả đạt được", "Hoàn thiện trọn bộ 5/5 sản phẩm bàn giao: 4 Báo cáo PDF, Slide 12 trang, Signed Release APK, GitHub Repo sạch và Video Demo."),
    ("Luồng Demo 3–5 phút", "Guest duyệt Chợ → Buyer Checkout ký quỹ → Seller tải 2 mẻ video AI → Nhận kết quả Realtime → Thử Offline Cache → Admin duyệt chi."),
    ("Hướng phát triển", "Tích hợp cổng thanh toán VietQR thật, mở rộng tập dữ liệu đa loài kèm hiệu chuẩn px/cm cho sinh khối và triển khai GPU ONNX/TensorRT."),
], font_size=16)

cta = s12.shapes.add_shape(MSO_SHAPE.ROUNDED_RECTANGLE, Inches(0.7), Inches(5.85), Inches(11.9), Inches(1.0))
cta.fill.solid()
cta.fill.fore_color.rgb = NAVY
cta.line.color.rgb = AQUA
cta.line.width = Pt(2)
ctb = s12.shapes.add_textbox(Inches(0.9), Inches(6.05), Inches(11.5), Inches(0.65))
cp = ctb.text_frame.paragraphs[0]
cp.text = "Q&A — HỘI ĐỒNG ĐẶT CÂU HỎI PHẢN BIỆN  |  NHÓM ĐOM ĐÓM (AQUATRADE AI)"
cp.alignment = PP_ALIGN.CENTER
cp.font.size = Pt(17)
cp.font.bold = True
cp.font.color.rgb = AQUA

prs.save(str(OUT_PPTX))
print(f"SLIDES_OK: {OUT_PPTX} | slides={len(prs.slides)} | size={OUT_PPTX.stat().st_size // 1024} KB")
