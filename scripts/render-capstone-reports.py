"""Render the four editable capstone reports using the bundled PDF dependencies."""
from pathlib import Path
import re, html, json, hashlib
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image
from reportlab.pdfgen import canvas
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak, Image as RLImage
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib import colors
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.pagesizes import A4
from pypdf import PdfReader

ROOT=Path(__file__).resolve().parents[1]
BASE=ROOT/'docs/capstone-reports'; OUT=ROOT/'output/pdf'; ASSETS=BASE/'assets'
NAVY='#143544'; TEAL='#087F83'; GRAY='#536872'
W,H=A4; WIDTH=W-106
for n,f in [('Arial','arial.ttf'),('Arial-Bold','arialbd.ttf'),('Arial-Italic','ariali.ttf'),('Arial-BoldItalic','arialbi.ttf')]:
    pdfmetrics.registerFont(TTFont(n,'C:/Windows/Fonts/'+f))
pdfmetrics.registerFontFamily('Arial',normal='Arial',bold='Arial-Bold',italic='Arial-Italic',boldItalic='Arial-BoldItalic')
body=ParagraphStyle('body',fontName='Arial',fontSize=11,leading=16.4,textColor=colors.HexColor(NAVY),spaceAfter=8,splitLongWords=True,allowWidows=0,allowOrphans=0)
h1=ParagraphStyle('h1',parent=body,fontName='Arial-Bold',fontSize=19,leading=24,textColor=colors.HexColor(TEAL),spaceBefore=16,spaceAfter=12,keepWithNext=True)
h2=ParagraphStyle('h2',parent=body,fontName='Arial-Bold',fontSize=13,leading=18,spaceBefore=12,spaceAfter=7,keepWithNext=True)
cell=ParagraphStyle('cell',parent=body,fontSize=9,leading=12.6,spaceAfter=0)
head=ParagraphStyle('head',parent=cell,fontName='Arial-Bold',textColor=colors.white)
small=ParagraphStyle('small',parent=body,fontSize=9,leading=13,textColor=colors.HexColor(GRAY))
code=ParagraphStyle('code',parent=body,fontSize=9,leading=13,backColor=colors.HexColor('#F0F5F5'),borderPadding=8)
TITLES=['ĐỀ XUẤT ĐỀ TÀI VÀ NGUYÊN MẪU','KIẾN TRÚC VÀ CHỨC NĂNG CỐT LÕI','TÍCH HỢP AI VÀ KIỂM THỬ','TỔNG KẾT ĐỒ ÁN VÀ HỒ SƠ BẢO VỆ']
FIGS={1:['system-architecture.png','mobile-flow.png'],2:['system-architecture.png','flutter-layers.png','domain-erd.png','ai-pipeline.png'],3:['ai-pipeline.png']}
def inline(s):
    s=html.escape(s.strip())
    s=re.sub(r'\[([^\]]+)\]\((https?://[^)]+)\)',r'<a href="\2" color="#087F83">\1</a>',s)
    s=re.sub(r'\*\*(.+?)\*\*',r'<b>\1</b>',s)
    s=re.sub(r'`([^`]+)`',r'<font color="#087F83">\1</font>',s)
    return s.replace('→',' &gt; ').replace('↔',' / ').replace('•',' | ')
def fig(name):
    p=ASSETS/name; im=Image.open(p); w,h=im.size
    return RLImage(str(p),width=WIDTH,height=WIDTH*h/w)
def table(lines):
    rows=[[v.strip() for v in l.strip().strip('|').split('|')] for l in lines]
    rows=[r for r in rows if not all(re.fullmatch(r':?-{2,}:?',v) for v in r)]
    n=max(map(len,rows));rows=[r+['']*(n-len(r)) for r in rows];weights=[]
    for j in range(n):
        lens=sorted(len(re.sub(r'[`*]','',r[j])) for r in rows)
        weights.append(min(65,max(14,lens[int((len(lens)-1)*.65)]))**.68)
    t=Table([[Paragraph(inline(v),head if i==0 else cell) for v in r] for i,r in enumerate(rows)],colWidths=[WIDTH*w/sum(weights) for w in weights],repeatRows=1,hAlign='LEFT')
    t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,0),colors.HexColor(NAVY)),('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),7),('RIGHTPADDING',(0,0),(-1,-1),7),('TOPPADDING',(0,0),(-1,-1),7),('BOTTOMPADDING',(0,0),(-1,-1),7),('ROWBACKGROUNDS',(0,1),(-1,-1),[colors.white,colors.HexColor('#F0F6F5')]),('LINEBELOW',(0,0),(-1,0),1,colors.HexColor(TEAL)),('LINEBELOW',(0,1),(-1,-1),.3,colors.HexColor('#D6E4E2'))]))
    return t
def footer(c,d):
    c.saveState();c.setStrokeColor(colors.HexColor('#CADBD9'));c.line(53,42,W-53,42);c.setFont('Arial',8);c.setFillColor(colors.HexColor(GRAY));c.drawString(53,29,f'AQUATRADE AI  |  Nhóm Đom đóm  |  Báo cáo {d.num}');c.drawRightString(W-53,29,str(d.page));c.restoreState()
def cover(c,d):
    c.saveState();c.setFillColor(colors.HexColor(NAVY));c.rect(0,H-135,W,135,fill=1,stroke=0)
    c.setFillColor(colors.HexColor('#BDE3DE'));c.setFont('Arial-Bold',11);c.drawString(55,H-47,'ĐỒ ÁN PHÁT TRIỂN ỨNG DỤNG ĐA NỀN TẢNG')
    c.setFillColor(colors.white);c.setFont('Arial-Bold',29);c.drawString(55,H-95,'AQUATRADE AI')
    c.setFillColor(colors.HexColor(TEAL));c.roundRect(55,H-197,110,31,7,fill=1,stroke=0);c.setFillColor(colors.white);c.setFont('Arial-Bold',12);c.drawString(67,H-186,f'BÁO CÁO {d.num:02}')
    y=H-235;p=Paragraph(TITLES[d.num-1],ParagraphStyle('ct',fontName='Arial-Bold',fontSize=22,leading=29,textColor=colors.HexColor(NAVY)));_,hh=p.wrap(WIDTH,150);p.drawOn(c,55,y-hh);y-=hh+24
    p=Paragraph('Nền tảng giao dịch cá giống tích hợp kiểm đếm bằng trí tuệ nhân tạo',body);_,hh=p.wrap(WIDTH,80);p.drawOn(c,55,y-hh);y-=hh+23
    for j,line in enumerate(['NHÓM ĐOM ĐÓM','Nguyễn Thái Sơn | 23IT.EB086 | AI Service','Lê Văn Cảm | 23IT.B016 | Backend','Phạm Mai Gia Huy | 23IT.B081 | Frontend','','Giảng viên hướng dẫn: TS. Nguyễn Thanh Tuấn','Học kỳ 1, năm học 2026-2027','Lớp: Phát triển ứng dụng di động đa nền tảng (9)']):
        c.setFont('Arial-Bold' if j==0 else 'Arial',11);c.setFillColor(colors.HexColor(TEAL if j==0 else NAVY));c.drawString(55,y,line);y-=23
    p=Paragraph('<b>Figma:</b> <a href="https://www.figma.com/design/FAlBg19DnuDZLTANrdAg3g/AquaTrade" color="#087F83">AquaTrade - thiết kế giao diện</a><br/><b>GitHub:</b> <a href="https://github.com/CamLeVan/AquaTrade" color="#087F83">github.com/CamLeVan/AquaTrade</a>',small);_,hh=p.wrap(WIDTH,100);p.drawOn(c,55,y-hh-6)
    c.setFillColor(colors.HexColor('#E8F4F3'));c.roundRect(55,72,WIDTH,66,9,fill=1,stroke=0);c.setFillColor(colors.HexColor(GRAY));c.setFont('Arial',9);c.drawString(70,111,'Hồ sơ theo sản phẩm hiện tại | Mốc học phần: '+['Tuần 4','Tuần 8','Tuần 11','Tuần 13'][d.num-1]);c.drawString(70,91,'Video demo: xem thư mục Google Drive do nhóm cung cấp.');c.linkURL('https://drive.google.com/drive/folders/1zGv4sV7UeTrcyq4axKWVP3rwSaEE1LoQ?usp=drive_link',(70,86,480,103),relative=0);c.restoreState()

stats=[]
for num,p in enumerate(sorted(BASE.glob('Capstone-Report-*.md')),1):
    s=p.read_text(encoding='utf-8');start=s.index('## Tóm tắt' if num<4 else '## TÓM TẮT ĐỒ ÁN');lines=s[start:].splitlines();story=[Spacer(1,1),PageBreak()];i=0;mi=0
    while i<len(lines):
        l=lines[i].strip()
        if not l or l=='---':i+=1;continue
        if l=='<!-- pagebreak -->':
            if not isinstance(story[-1],PageBreak):story.append(PageBreak())
            i+=1;continue
        if l.startswith('```'):
            lang=l[3:];block=[];i+=1
            while i<len(lines) and not lines[i].strip().startswith('```'):block.append(lines[i]);i+=1
            i+=1
            if lang=='mermaid':
                names=FIGS.get(num,['ai-pipeline.png']);story.extend([fig(names[min(mi,len(names)-1)]),Spacer(1,10)]);mi+=1
            else:
                for line in block:story.append(Paragraph(html.escape(line).replace(' ','&#160;'),code))
            continue
        m=re.match(r'!\[[^\]]*\]\(assets/([^)]+)\)',l)
        if m:story.extend([fig(m.group(1)),Spacer(1,8)]);i+=1;continue
        if l.startswith('|'):
            block=[]
            while i<len(lines) and lines[i].strip().startswith('|'):block.append(lines[i]);i+=1
            story.extend([table(block),Spacer(1,11)]);continue
        if l.startswith('## '):story.append(Paragraph(inline(l[3:]),h1));i+=1;continue
        if l.startswith('#'):story.append(Paragraph(inline(l.lstrip('# ')),h2));i+=1;continue
        if l.startswith('- ') or re.match(r'^\d+\. ',l):story.append(Paragraph(inline(re.sub(r'^- ','• ',l)),body));i+=1;continue
        para=[l.lstrip('> ')];i+=1
        while i<len(lines) and lines[i].strip() and not re.match(r'^(#|\||```|<!--|!\[|- |\d+\. )',lines[i].strip()):para.append(lines[i].strip().lstrip('> '));i+=1
        story.append(Paragraph(inline(' '.join(para)),body))
    dest=OUT/(p.stem+'.pdf');doc=SimpleDocTemplate(str(dest),pagesize=A4,rightMargin=53,leftMargin=53,topMargin=49,bottomMargin=58,title='AquaTrade AI - Báo cáo '+str(num),author='Nhóm Đom đóm');doc.num=num;doc.build(story,onFirstPage=cover,onLaterPages=footer)
    r=PdfReader(dest);assert all('Ngày đối chiếu sản phẩm' not in (x.extract_text() or '') for x in r.pages)
    stats.append({'file':dest.name,'pages':len(r.pages),'size_bytes':dest.stat().st_size});print(stats[-1])
(BASE/'evidence/pdf-validation.json').write_text(json.dumps(stats,ensure_ascii=False,indent=2),encoding='utf-8')
files=list(BASE.glob('Capstone-Report-*.md'))+list(OUT.glob('Capstone-Report-*.pdf'))
(BASE/'evidence/deliverable-manifest.json').write_text(json.dumps([{'file':p.name,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size} for p in files],ensure_ascii=False,indent=2),encoding='utf-8')
with ZipFile(ROOT/'output/AquaTrade-Capstone-Reports.zip','w',ZIP_DEFLATED) as z:
    for p in BASE.rglob('*'):
        if p.is_file() and '__pycache__' not in p.parts:z.write(p,p.relative_to(BASE))
    for p in OUT.glob('Capstone-Report-*.pdf'):z.write(p,'PDF/'+p.name)
