"""
从 报告草稿.md 生成符合课程设计模板格式的 Word 文档。
格式要求：
  正文：宋体小四(12pt)，西文数字 Times New Roman，行距 1.25 倍，两端对齐，段首缩进两汉字
  一级标题：黑体三号(16pt)，中文序号（一、二...）
  二级标题：黑体四号(14pt)，数字序号（1.1、3.1...）
  表格题注在上方居中，图片题注在下方居中
  代码：Consolas 五号(10.5pt)，灰色底纹
"""
import re
from docx import Document
from docx.shared import Pt, Cm, Inches, RGBColor, Emu
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.style import WD_STYLE_TYPE
from docx.oxml.ns import qn, nsdecls
from docx.oxml import parse_xml
import os

INPUT = os.path.join(os.path.dirname(__file__), "报告草稿.md")
OUTPUT = os.path.join(os.path.dirname(__file__), "课程设计报告_v2.docx")

doc = Document()

# ──── 页面设置 ────
section = doc.sections[0]
section.page_width = Cm(21.0)
section.page_height = Cm(29.7)
section.top_margin = Cm(2.54)
section.bottom_margin = Cm(2.54)
section.left_margin = Cm(3.17)
section.right_margin = Cm(3.17)

# ──── 自定义样式 ────
style = doc.styles['Normal']
style.font.name = 'Times New Roman'
style.font.size = Pt(12)
style.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
style.paragraph_format.line_spacing = 1.25
style.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
style.paragraph_format.first_line_indent = Pt(24)  # 约两个汉字

# 一级标题样式
h1_style = doc.styles.add_style('H1_CUSTOM', WD_STYLE_TYPE.PARAGRAPH)
h1_style.font.name = 'Times New Roman'
h1_style.font.size = Pt(16)
h1_style.font.bold = True
h1_style.font.color.rgb = RGBColor(0, 0, 0)
h1_style.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
h1_style.paragraph_format.line_spacing = 1.5
h1_style.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
h1_style.paragraph_format.first_line_indent = Pt(0)
h1_style.paragraph_format.space_before = Pt(12)
h1_style.paragraph_format.space_after = Pt(6)

# 二级标题样式
h2_style = doc.styles.add_style('H2_CUSTOM', WD_STYLE_TYPE.PARAGRAPH)
h2_style.font.name = 'Times New Roman'
h2_style.font.size = Pt(14)
h2_style.font.bold = True
h2_style.font.color.rgb = RGBColor(0, 0, 0)
h2_style.element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
h2_style.paragraph_format.line_spacing = 1.5
h2_style.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
h2_style.paragraph_format.first_line_indent = Pt(0)
h2_style.paragraph_format.space_before = Pt(10)
h2_style.paragraph_format.space_after = Pt(4)

# 代码样式
code_style = doc.styles.add_style('CODE_CUSTOM', WD_STYLE_TYPE.PARAGRAPH)
code_style.font.name = 'Consolas'
code_style.font.size = Pt(10)
code_style.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
code_style.paragraph_format.line_spacing = 1.0
code_style.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
code_style.paragraph_format.first_line_indent = Pt(0)
code_style.paragraph_format.space_before = Pt(0)
code_style.paragraph_format.space_after = Pt(0)

# 题注样式
caption_style = doc.styles.add_style('CAPTION_CUSTOM', WD_STYLE_TYPE.PARAGRAPH)
caption_style.font.name = 'Times New Roman'
caption_style.font.size = Pt(10.5)
caption_style.font.bold = True
caption_style.element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
caption_style.paragraph_format.line_spacing = 1.25
caption_style.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
caption_style.paragraph_format.first_line_indent = Pt(0)


def remove_markdown_formatting(text):
    """去掉 ** 和 ` 等 markdown 标记，返回纯文本和是否粗体/代码的标记列表"""
    # 简化处理：直接返回干净的文本
    text = text.replace('**', '')
    text = text.replace('`', '')
    return text


def add_formatted_paragraph(doc, text, style_name='Normal'):
    """添加段落，自动处理行内粗体和代码"""
    p = doc.add_paragraph(style=style_name)
    # 处理 text 中的 **粗体** 和 `代码`
    parts = re.split(r'(\*\*.*?\*\*|`.*?`)', text)
    for part in parts:
        if part.startswith('**') and part.endswith('**'):
            run = p.add_run(part[2:-2])
            run.bold = True
            run.font.name = 'Times New Roman'
            run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
        elif part.startswith('`') and part.endswith('`'):
            run = p.add_run(part[1:-1])
            run.font.name = 'Consolas'
            run.font.size = Pt(10)
        else:
            run = p.add_run(part)
            run.font.name = 'Times New Roman'
            run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    return p


def add_code_block(doc, code_lines):
    """添加代码块，灰底+Consolas字体"""
    for line in code_lines:
        p = doc.add_paragraph(style='CODE_CUSTOM')
        # 灰底
        pPr = p._element.get_or_add_pPr()
        shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="F0F0F0" w:val="clear"/>')
        pPr.append(shading)
        run = p.add_run(line if line else ' ')
        run.font.name = 'Consolas'
        run.font.size = Pt(10)


def parse_markdown_table(lines, start_idx):
    """解析markdown表格，返回(表头, 数据行列表, 结束索引)"""
    header_line = lines[start_idx]
    sep_line = lines[start_idx + 1]
    headers = [h.strip() for h in header_line.split('|')[1:-1]]

    data = []
    i = start_idx + 2
    while i < len(lines) and lines[i].strip().startswith('|'):
        row = [c.strip() for c in lines[i].split('|')[1:-1]]
        data.append(row)
        i += 1
    return headers, data, i - 1


def add_table(doc, headers, data):
    """添加带格式的表格"""
    table = doc.add_table(rows=1 + len(data), cols=len(headers))
    table.style = 'Table Grid'
    table.alignment = WD_ALIGN_PARAGRAPH.CENTER

    # 表头
    for j, h in enumerate(headers):
        cell = table.rows[0].cells[j]
        cell.text = ''
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(remove_markdown_formatting(h))
        run.bold = True
        run.font.name = 'Times New Roman'
        run.font.size = Pt(10.5)
        run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

    # 数据行
    for i, row in enumerate(data):
        for j, cell_text in enumerate(row):
            cell = table.rows[i + 1].cells[j]
            cell.text = ''
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            run = p.add_run(remove_markdown_formatting(cell_text))
            run.font.name = 'Times New Roman'
            run.font.size = Pt(10.5)
            run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')

    # 表格后加空行
    doc.add_paragraph(style='Normal').paragraph_format.first_line_indent = Pt(0)
    return table


# ──── 读取 Markdown 并逐行解析 ────
with open(INPUT, 'r', encoding='utf-8') as f:
    lines = f.readlines()

i = 0
in_code_block = False
code_buffer = []

while i < len(lines):
    line = lines[i].rstrip()

    # 代码块处理
    if line.startswith('```'):
        if in_code_block:
            # 代码块结束
            if code_buffer:
                add_code_block(doc, code_buffer)
                code_buffer = []
            in_code_block = False
        else:
            in_code_block = True
        i += 1
        continue

    if in_code_block:
        code_buffer.append(line)
        i += 1
        continue

    # 空行
    if not line.strip():
        i += 1
        continue

    # Markdown 表格
    if line.strip().startswith('|') and i + 1 < len(lines) and '---' in lines[i + 1]:
        # 检查上一行是否是表格题注
        if i > 0 and ('表' in lines[i - 1] and ('**' in lines[i - 1] or '表' in lines[i - 1])):
            caption_text = remove_markdown_formatting(lines[i - 1].strip())
            add_formatted_paragraph(doc, caption_text, 'CAPTION_CUSTOM')

        headers, data, end_i = parse_markdown_table(lines, i)
        add_table(doc, headers, data)
        i = end_i + 1
        continue

    # 图片占位符
    if '（此处插入' in line:
        add_formatted_paragraph(doc, line.strip(), 'CAPTION_CUSTOM')
        i += 1
        continue

    # 一级标题：## 一、xxxx
    if line.startswith('## 一、') or line.startswith('## 二、') or line.startswith('## 三、') or \
       line.startswith('## 四、') or line.startswith('## 五、') or line.startswith('## 六、') or \
       line.startswith('## 七、') or line.startswith('## 八、'):
        title = line[3:].strip()
        add_formatted_paragraph(doc, title, 'H1_CUSTOM')
        i += 1
        continue

    # 标题行（# 开头，上面有 --- 分隔符的不算）
    if line.startswith('# ') and '智能温度' in line:
        p = doc.add_paragraph(style='Normal')
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.first_line_indent = Pt(0)
        p.paragraph_format.space_after = Pt(20)
        run = p.add_run('智能温度监测与风扇调速系统设计')
        run.bold = True
        run.font.size = Pt(16)
        run.font.name = 'Times New Roman'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
        i += 1
        continue

    if line.startswith('**课程设计报告**'):
        p = doc.add_paragraph(style='Normal')
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.first_line_indent = Pt(0)
        run = p.add_run('课程设计报告')
        run.bold = True
        run.font.size = Pt(14)
        run.font.name = 'Times New Roman'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
        i += 1
        continue

    # 二级标题：### x.x xxxx
    if line.startswith('### '):
        title = line[4:].strip()
        add_formatted_paragraph(doc, title, 'H2_CUSTOM')
        i += 1
        continue

    # --- 分割线跳过
    if line.strip() == '---':
        i += 1
        continue

    # 带编号的列表项 (1) xxx 或 - xxx
    if re.match(r'^（\d）', line.strip()) or re.match(r'^- [a-z]\.', line.strip()):
        text = line.strip()
        add_formatted_paragraph(doc, text, 'Normal')
        i += 1
        continue

    # 粗体标题行（**xxx**）
    if line.strip().startswith('**') and line.strip().endswith('**'):
        p = doc.add_paragraph(style='Normal')
        p.paragraph_format.first_line_indent = Pt(0)
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = p.add_run(remove_markdown_formatting(line.strip()))
        run.bold = True
        run.font.name = 'Times New Roman'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
        i += 1
        continue

    # 普通段落
    if line.strip():
        add_formatted_paragraph(doc, line.strip(), 'Normal')
    i += 1

# ──── 保存 ────
doc.save(OUTPUT)
print(f"已生成: {OUTPUT}")
