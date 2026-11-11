# -*- coding: utf-8 -*-
"""把 Markdown 进度报告转成 docx 交作业用。"""
import re, os
import docx
from docx.shared import Pt, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn

BASE = r'C:\Users\姚文婷\Trae-CN\default\app_skeleton'
MD = os.path.join(BASE, 'PROGRESS_REPORT.md')
OUT = r'C:\Users\姚文婷\Trae-CN\default\姚文婷 20251060066 课堂作业七 进度报告.docx'

with open(MD, encoding='utf-8') as f:
    lines = f.read().splitlines()

d = docx.Document()

# 页面边距（默认足够）
sec = d.sections[0]
sec.left_margin = Cm(2.5)
sec.right_margin = Cm(2.5)
sec.top_margin = Cm(2.5)
sec.bottom_margin = Cm(2.5)

def run_code_block(p, text, size=8):
    pPr = p._p.get_or_add_pPr()
    shd = docx.oxml.OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), 'F5F5F5')
    pPr.append(shd)
    pf = p.paragraph_format
    pf.left_indent = Cm(0.3)
    pf.right_indent = Cm(0.3)
    pf.space_before = Pt(4)
    pf.space_after = Pt(4)
    pf.line_spacing_rule = docx.enum.text.WD_LINE_SPACING.SINGLE
    for i, line in enumerate(text.split('\n')):
        if i == 0:
            run = p.add_run(line)
        else:
            new_p = docx.oxml.OxmlElement('w:p')
            p._p.addnext(new_p)
            p = docx.text.paragraph.Paragraph(new_p, p._parent)
            run = p.add_run(line)
            pPr = p._p.get_or_add_pPr()
            shd2 = docx.oxml.OxmlElement('w:shd')
            shd2.set(qn('w:val'), 'clear'); shd2.set(qn('w:color'), 'auto'); shd2.set(qn('w:fill'), 'F5F5F5')
            pPr.append(shd2)
            pf2 = p.paragraph_format
            pf2.left_indent = Cm(0.3); pf2.right_indent = Cm(0.3)
            pf2.space_before = Pt(0); pf2.space_after = Pt(0)
            pf2.line_spacing_rule = docx.enum.text.WD_LINE_SPACING.SINGLE
        run.font.name = 'Consolas'
        run.font.size = Pt(size)
        run.font.color.rgb = None

# 状态
in_code = False
code_buf = []
in_table = False
table_rows = []

def flush_code():
    global code_buf, in_code
    if code_buf:
        p = d.add_paragraph()
        run_code_block(p, '\n'.join(code_buf))
        code_buf = []
        in_code = False

def flush_table():
    global table_rows, in_table
    if not table_rows: return
    # 简单 markdown 表格 → docx 表格
    rows = [r for r in table_rows if r and not all(c in '| -: ' for c in r)]
    if not rows:
        table_rows = []; in_table = False; return
    ncol = rows[0].count('|') - 1
    tbl = d.add_table(rows=len(rows), cols=ncol)
    tbl.style = 'Light Grid Accent 1'
    for ri, r in enumerate(rows):
        cells = [c.strip() for c in r.strip().strip('|').split('|')]
        for ci, c in enumerate(cells[:ncol]):
            tbl.rows[ri].cells[ci].text = c
    d.add_paragraph()  # 空行
    table_rows = []; in_table = False

for raw in lines:
    line = raw.rstrip()

    if line.startswith('```'):
        if not in_code:
            flush_table()
            in_code = True
            code_buf = []
        else:
            flush_code()
        continue

    if in_code:
        code_buf.append(line)
        continue

    # 表格
    if line.startswith('|') and line.endswith('|'):
        if not in_table:
            flush_table()
            in_table = True
        table_rows.append(line)
        continue
    else:
        if in_table: flush_table()

    if not line.strip():
        continue

    if line.startswith('# '):
        flush_code(); flush_table()
        p = d.add_heading(line[2:].strip(), level=1)
    elif line.startswith('## '):
        flush_code(); flush_table()
        p = d.add_heading(line[3:].strip(), level=2)
    elif line.startswith('### '):
        flush_code(); flush_table()
        p = d.add_heading(line[4:].strip(), level=3)
    elif line.startswith('> '):
        flush_code(); flush_table()
        p = d.add_paragraph(line[2:].strip())
        p.runs[0].font.italic = True
    elif line.startswith('---'):
        # 水平线：加一个段落带下划线
        p = d.add_paragraph()
        run = p.add_run('─' * 40)
        run.font.size = Pt(8)
        run.font.color.rgb = docx.shared.RGBColor(0xBB, 0xBB, 0xBB)
    elif line.startswith('- '):
        flush_code(); flush_table()
        p = d.add_paragraph(line[2:].strip(), style='List Bullet')
    elif re.match(r'^\d+\.\s', line):
        flush_code(); flush_table()
        p = d.add_paragraph(re.sub(r'^\d+\.\s+', '', line), style='List Number')
    elif re.match(r'^\|\s*[-:| ]+\|$', line):
        # 表格分隔行，忽略
        continue
    else:
        # 段落
        flush_code(); flush_table()
        # 处理行内 `` 代码高亮
        parts = re.split(r'(`[^`]+`)', line)
        p = d.add_paragraph()
        for part in parts:
            if part.startswith('`') and part.endswith('`'):
                run = p.add_run(part[1:-1])
                run.font.name = 'Consolas'
                run.font.size = Pt(9)
                run.font.color.rgb = docx.shared.RGBColor(0xC7, 0x25, 0x4E)
            else:
                p.add_run(part)

flush_code()
flush_table()

# 封面标题样式：对齐 + 加粗（doc 开头那段会被 Heading 1 覆盖，不需要额外处理）

d.save(OUT)
print('saved:', OUT)
