"""
Convert the 4 Capstone Report Markdown files into publication-grade PDFs
using Microsoft Edge Headless with Aqua Crystal styling.
"""
import html
import re
import subprocess
from pathlib import Path

ROOT = Path(r"d:\VKU_learning\HK7\MultiFlatForm\final\AQUATRADE_AI")
DOCS = ROOT / "docs" / "capstone-reports"
OUT_PDF = ROOT / "output" / "pdf"
TMP_HTML = DOCS / "evidence" / "_tmp_html"
OUT_PDF.mkdir(parents=True, exist_ok=True)
TMP_HTML.mkdir(parents=True, exist_ok=True)

EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
if not Path(EDGE).exists():
    EDGE = r"C:\Program Files\Google\Chrome\Application\chrome.exe"

CSS = """
@page {
  size: A4;
  margin: 18mm 16mm 18mm 16mm;
}
* { box-sizing: border-box; }
body {
  font-family: 'Segoe UI', 'Roboto', Arial, sans-serif;
  color: #0F172A;
  font-size: 10.5pt;
  line-height: 1.55;
  margin: 0;
  padding: 0;
}
.cover {
  background: linear-gradient(135deg, #0F2A37 0%, #0D4A56 100%);
  color: #FFFFFF;
  padding: 28px 30px;
  border-radius: 12px;
  margin-bottom: 18px;
}
.cover .badge {
  display: inline-block;
  background: #0D9488;
  color: #FFFFFF;
  font-weight: 700;
  font-size: 9pt;
  letter-spacing: 0.8px;
  padding: 4px 12px;
  border-radius: 999px;
  margin-bottom: 10px;
}
.cover h1 {
  color: #FFFFFF;
  font-size: 20pt;
  margin: 4px 0 8px 0;
  border: none;
  padding: 0;
}
.cover .sub-vi { font-size: 11.5pt; color: #CCFBF1; font-weight: 600; margin: 2px 0; }
.cover .sub-en { font-size: 9.8pt; color: #99F6E4; font-style: italic; margin: 2px 0 0 0; }
h1 {
  color: #0F2A37;
  font-size: 16pt;
  border-bottom: 2.5px solid #0D9488;
  padding-bottom: 5px;
  margin-top: 20px;
  page-break-after: avoid;
}
h2 {
  color: #0F2A37;
  font-size: 13.5pt;
  border-left: 4px solid #13ECC8;
  padding-left: 10px;
  margin-top: 18px;
  page-break-after: avoid;
}
h2.chapter-break {
  page-break-before: always;
  margin-top: 4px;
}
h3 {
  color: #0D9488;
  font-size: 11.2pt;
  margin-top: 13px;
  page-break-after: avoid;
}
p { margin: 7px 0; text-align: justify; }
a { color: #0F766E; text-decoration: none; }
code {
  font-family: Consolas, 'Courier New', monospace;
  background: #F1F5F9;
  color: #0F766E;
  padding: 1px 5px;
  border-radius: 4px;
  font-size: 9.2pt;
}
blockquote {
  background: #F0FDFA;
  border-left: 4px solid #0D9488;
  margin: 10px 0;
  padding: 10px 14px;
  border-radius: 0 8px 8px 0;
  color: #0F2A37;
}
table {
  width: 100%;
  border-collapse: collapse;
  margin: 10px 0 14px 0;
  font-size: 9.3pt;
  page-break-inside: auto;
}
tr { page-break-inside: avoid; }
th {
  background: #0F2A37;
  color: #FFFFFF;
  text-align: left;
  padding: 7px 8px;
  font-weight: 600;
}
td {
  border-bottom: 1px solid #CBD5E1;
  padding: 6px 8px;
  vertical-align: top;
}
tbody tr:nth-child(even) { background: #F8FAFC; }
ul, ol { margin: 6px 0 10px 0; padding-left: 22px; }
li { margin: 3px 0; }
hr { border: none; border-top: 1px solid #CBD5E1; margin: 14px 0; }
.figure {
  text-align: center;
  margin: 12px 0 14px 0;
  page-break-inside: avoid;
}
.figure img {
  max-width: 100%;
  max-height: 410px;
  object-fit: contain;
  border: 1px solid #CBD5E1;
  border-radius: 8px;
  padding: 4px;
  background: #FFFFFF;
}
.caption {
  font-size: 9pt;
  color: #475569;
  font-style: italic;
  margin-top: 4px;
  text-align: center;
}
.footer-note {
  margin-top: 22px;
  padding-top: 8px;
  border-top: 1px solid #CBD5E1;
  font-size: 8.5pt;
  color: #64748B;
  text-align: center;
}
"""


def inline_md(text: str, base_dir: Path) -> str:
    text = html.escape(text)
    # Links [label](url)
    text = re.sub(r'\[([^\]]+)\]\(([^)]+)\)', r'<a href="\2">\1</a>', text)
    # Inline code
    text = re.sub(r'`([^`]+)`', r'<code>\1</code>', text)
    # Bold + Italic
    text = re.sub(r'\*\*\*([^*]+)\*\*\*', r'<strong><em>\1</em></strong>', text)
    text = re.sub(r'\*\*([^*]+)\*\*', r'<strong>\1</strong>', text)
    text = re.sub(r'\*([^*]+)\*', r'<em>\1</em>', text)
    return text


def md_to_html(md_text: str, base_dir: Path, badge_text: str) -> str:
    lines = md_text.splitlines()
    out = []
    i = 0
    in_ul = False
    in_ol = False
    in_bq = False

    def close_lists():
        nonlocal in_ul, in_ol, in_bq
        if in_ul:
            out.append("</ul>")
            in_ul = False
        if in_ol:
            out.append("</ol>")
            in_ol = False
        if in_bq:
            out.append("</blockquote>")
            in_bq = False

    # Extract cover from first 6 lines
    title = ""
    sub_vi = ""
    sub_en = ""
    if lines and lines[0].startswith("# "):
        title = lines[0][2:].strip()
        i = 1
        while i < len(lines) and i < 8:
            s = lines[i].strip()
            if s.startswith("**AQUATRADE AI**"):
                i += 1
                continue
            if s.startswith("**") and s.endswith("**") and not sub_vi:
                sub_vi = s.strip("* ")
                i += 1
                continue
            if s.startswith("*") and s.endswith("*") and not sub_en:
                sub_en = s.strip("* ")
                i += 1
                continue
            if s == "":
                i += 1
                continue
            break

    out.append(f"""
    <div class="cover">
      <div class="badge">{html.escape(badge_text)} • NHÓM ĐOM ĐÓM • VKU 2026–2027</div>
      <h1>{html.escape(title)}</h1>
      <div class="sub-vi">{html.escape(sub_vi)}</div>
      <div class="sub-en">{html.escape(sub_en)}</div>
    </div>
    """)

    while i < len(lines):
        raw = lines[i]
        s = raw.strip()

        if not s:
            close_lists()
            i += 1
            continue

        if s == "---":
            close_lists()
            out.append("<hr/>")
            i += 1
            continue

        # Table
        if s.startswith("|") and i + 1 < len(lines) and re.match(r'^\|[\s:|\-]+\|$', lines[i + 1].strip()):
            close_lists()
            headers = [c.strip() for c in s.strip("|").split("|")]
            i += 2
            rows = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append([c.strip() for c in lines[i].strip().strip("|").split("|")])
                i += 1
            out.append("<table><thead><tr>")
            for h in headers:
                out.append(f"<th>{inline_md(h, base_dir)}</th>")
            out.append("</tr></thead><tbody>")
            for r in rows:
                out.append("<tr>")
                for c in r:
                    out.append(f"<td>{inline_md(c, base_dir)}</td>")
                out.append("</tr>")
            out.append("</tbody></table>")
            continue

        # Image ![alt](path)
        m_img = re.match(r'^!\[([^\]]*)\]\(([^)]+)\)$', s)
        if m_img:
            close_lists()
            alt, rel = m_img.group(1), m_img.group(2)
            img_abs = (base_dir / rel).resolve().as_uri()
            caption = ""
            if i + 2 < len(lines) and lines[i + 1].strip() == "" and lines[i + 2].strip().startswith("*Hình "):
                caption = lines[i + 2].strip().strip("*")
                i += 3
            else:
                i += 1
            out.append(f'<div class="figure"><img src="{img_abs}" alt="{html.escape(alt)}"/>')
            if caption:
                out.append(f'<div class="caption">{html.escape(caption)}</div>')
            out.append("</div>")
            continue

        # Headings
        if s.startswith("### "):
            close_lists()
            out.append(f"<h3>{inline_md(s[4:], base_dir)}</h3>")
            i += 1
            continue
        if s.startswith("## "):
            close_lists()
            heading_txt = s[3:]
            cls = ' class="chapter-break"' if (heading_txt.startswith("CHƯƠNG ") or heading_txt.startswith("PHỤ LỤC ") or heading_txt == "Mục lục") else ""
            out.append(f"<h2{cls}>{inline_md(heading_txt, base_dir)}</h2>")
            i += 1
            continue
        if s.startswith("# "):
            close_lists()
            out.append(f"<h1>{inline_md(s[2:], base_dir)}</h1>")
            i += 1
            continue

        # Blockquote
        if s.startswith("> "):
            if not in_bq:
                close_lists()
                out.append("<blockquote>")
                in_bq = True
            out.append(f"<p>{inline_md(s[2:], base_dir)}</p>")
            i += 1
            continue

        # Unordered list
        if s.startswith("- ") or s.startswith("* "):
            if in_ol or in_bq:
                close_lists()
            if not in_ul:
                out.append("<ul>")
                in_ul = True
            out.append(f"<li>{inline_md(s[2:], base_dir)}</li>")
            i += 1
            continue

        # Ordered list
        m_ol = re.match(r'^(\d+)\.\s+(.*)$', s)
        if m_ol:
            if in_ul or in_bq:
                close_lists()
            if not in_ol:
                out.append("<ol>")
                in_ol = True
            out.append(f"<li>{inline_md(m_ol.group(2), base_dir)}</li>")
            i += 1
            continue

        close_lists()
        out.append(f"<p>{inline_md(s, base_dir)}</p>")
        i += 1

    close_lists()
    out.append('<div class="footer-note">AQUATRADE AI • Nhóm Đom Đóm • Đại học CNTT & Truyền thông Việt - Hàn (VKU) • 2026–2027</div>')

    return f"""<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="utf-8"/>
<title>{html.escape(title)}</title>
<style>{CSS}</style>
</head>
<body>
{''.join(out)}
</body>
</html>"""


REPORTS = [
    ("Capstone-Report-1-Proposal.md", "Capstone-Report-1-Proposal.pdf", "BÁO CÁO 01 • TUẦN 4"),
    ("Capstone-Report-2-Architecture.md", "Capstone-Report-2-Architecture.pdf", "BÁO CÁO 02 • TUẦN 8"),
    ("Capstone-Report-3-AI-Testing.md", "Capstone-Report-3-AI-Testing.pdf", "BÁO CÁO 03 • TUẦN 11"),
    ("Capstone-Report-4-Final-Defense.md", "Capstone-Report-4-Final-Defense.pdf", "BÁO CÁO 04 • BẢO VỆ CUỐI KỲ"),
]


def main():
    import pymupdf
    for md_name, pdf_name, badge in REPORTS:
        md_path = DOCS / md_name
        html_path = TMP_HTML / (md_path.stem + ".html")
        pdf_path = OUT_PDF / pdf_name
        html_doc = md_to_html(md_path.read_text(encoding="utf-8"), DOCS, badge)
        html_path.write_text(html_doc, encoding="utf-8")

        cmd = [
            EDGE,
            "--headless=new",
            "--disable-gpu",
            "--no-pdf-header-footer",
            f"--print-to-pdf={pdf_path}",
            html_path.resolve().as_uri(),
        ]
        subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        doc = pymupdf.open(str(pdf_path))
        print(f"PDF_OK: {pdf_name} | pages={len(doc)} | size={pdf_path.stat().st_size // 1024} KB")
        doc.close()


if __name__ == "__main__":
    main()
