import asyncio
import sys
import os
from pathlib import Path
from playwright.async_api import async_playwright


async def md_to_pdf(md_file: str, output_dir: str = None):
    """
    将 Markdown 评估报告转换为 PDF

    参数:
        md_file: Markdown 文件路径
        output_dir: 输出目录（默认与 md 文件同目录）
    """
    md_path = Path(md_file).resolve()
    if not md_path.exists():
        print(f"错误: 文件不存在 {md_file}")
        sys.exit(1)

    # 确定输出路径
    if output_dir:
        out_dir = Path(output_dir).resolve()
        out_dir.mkdir(parents=True, exist_ok=True)
    else:
        out_dir = md_path.parent

    pdf_file = out_dir / f"{md_path.stem}.pdf"

    # 读取 Markdown 内容
    md_content = md_path.read_text(encoding='utf-8')

    # 提取候选人姓名（从文件名或标题）
    candidate_name = md_path.stem
    if candidate_name.startswith("评估报告_"):
        candidate_name = candidate_name.replace("评估报告_", "").rsplit("_", 1)[0]

    # 构建 HTML（使用 marked.js 渲染 Markdown + Paged.js 分页）
    css_path = Path(__file__).parent.parent / "assets" / "report-style.css"
    css_link = f"file:///{css_path.as_posix()}" if css_path.exists() else ""

    css_block = f'<link rel="stylesheet" href="{css_link}">' if css_link else ""

    html_template = f'''<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>{candidate_name} - 评估报告</title>
    <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
    <script src="https://unpkg.com/pagedjs/dist/paged.polyfill.js"></script>
    {css_block}
    <style>
        @page {{
            size: A4;
            margin: 2.5cm 2cm;
            @top-center {{
                content: "猎犬系统 · 候选人评估报告";
                font-family: "SimHei", "Noto Sans SC", sans-serif;
                font-size: 10pt;
                color: #333;
                border-bottom: 0.5pt solid #ccc;
                padding-bottom: 5mm;
            }}
            @bottom-center {{
                content: "第 " counter(page) " 页 / 共 " counter(pages) " 页";
                font-family: "SimSun", "Noto Serif SC", serif;
                font-size: 9pt;
                color: #666;
            }}
            @bottom-right {{
                content: "{candidate_name}";
                font-family: "SimSun", "Noto Serif SC", serif;
                font-size: 9pt;
                color: #666;
            }}
        }}
        body {{
            font-family: "SimSun", "Noto Serif SC", "Source Han Serif SC", serif;
            font-size: 11pt;
            line-height: 1.6;
            color: #222;
            text-align: justify;
        }}
        h1 {{
            font-family: "SimHei", "Noto Sans SC", sans-serif;
            font-size: 18pt;
            color: #1a1a1a;
            text-align: center;
            margin-top: 0;
            margin-bottom: 1.5em;
            page-break-after: avoid;
        }}
        h2 {{
            font-family: "SimHei", "Noto Sans SC", sans-serif;
            font-size: 14pt;
            color: #2c3e50;
            border-bottom: 1.5pt solid #3498db;
            padding-bottom: 0.3em;
            margin-top: 1.5em;
            margin-bottom: 0.8em;
            page-break-after: avoid;
        }}
        h3 {{
            font-family: "SimHei", "Noto Sans SC", sans-serif;
            font-size: 12pt;
            color: #34495e;
            margin-top: 1.2em;
            margin-bottom: 0.6em;
            page-break-after: avoid;
        }}
        table {{
            width: 100%;
            border-collapse: collapse;
            margin: 1em 0;
            font-size: 10pt;
            page-break-inside: auto;
        }}
        thead {{
            display: table-header-group;
            page-break-inside: avoid;
        }}
        thead tr {{
            background-color: #f8f9fa !important;
            page-break-inside: avoid;
        }}
        th {{
            font-family: "SimHei", "Noto Sans SC", sans-serif;
            font-weight: bold;
            background-color: #f8f9fa;
            border: 1pt solid #bdc3c7;
            padding: 8pt 6pt;
            text-align: left;
            font-size: 10pt;
            page-break-inside: avoid;
        }}
        td {{
            border: 0.5pt solid #ddd;
            padding: 6pt;
            vertical-align: top;
            page-break-inside: avoid;
        }}
        tr {{
            page-break-inside: avoid;
        }}
        tr:nth-child(even) {{
            background-color: #fafafa;
        }}
        code {{
            font-family: "Consolas", "Monaco", "Courier New", monospace;
            font-size: 9.5pt;
            background-color: #f4f4f4;
            padding: 2pt 4pt;
            border-radius: 3pt;
            color: #c7254e;
        }}
        blockquote {{
            margin: 0.8em 0;
            padding: 0.8em 1em;
            border-left: 3pt solid #3498db;
            background-color: #f8f9fa;
            font-style: italic;
            color: #555;
        }}
        ul, ol {{
            margin: 0.5em 0;
            padding-left: 1.5em;
        }}
        li {{
            margin: 0.3em 0;
        }}
        hr {{
            border: none;
            border-top: 1pt solid #ddd;
            margin: 1.5em 0;
            page-break-after: avoid;
        }}
        .page-break {{
            page-break-before: always;
        }}
        p {{
            orphans: 2;
            widows: 2;
            margin: 0.5em 0;
        }}
        /* Status indicators */
        .status-hit {{ color: #27ae60; font-weight: bold; }}
        .status-partial {{ color: #f39c12; font-weight: bold; }}
        .status-miss {{ color: #e74c3c; font-weight: bold; }}
    </style>
</head>
<body>
    <div id="content">{md_content}</div>
    <script>
        document.getElementById('content').innerHTML = marked.parse(document.getElementById('content').innerText);
    </script>
</body>
</html>'''

    # 创建临时 HTML 文件
    temp_html = out_dir / f"{md_path.stem}_temp.html"
    temp_html.write_text(html_template, encoding='utf-8')

    try:
        async with async_playwright() as p:
            browser = await p.chromium.launch()
            page = await browser.new_page()

            # 加载 HTML 文件
            await page.goto(f'file://{temp_html}', wait_until='networkidle')

            # 等待 Paged.js 渲染完成
            await page.wait_for_timeout(3000)

            # 生成 PDF
            await page.pdf(
                path=str(pdf_file),
                format='A4',
                print_background=True,
                margin={
                    'top': '2.5cm',
                    'right': '2cm',
                    'bottom': '2.5cm',
                    'left': '2cm'
                }
            )

            await browser.close()

        print(f"PDF 生成成功: {pdf_file}")
        return str(pdf_file)

    except Exception as e:
        print(f"PDF 生成失败: {e}")
        print("提示: 请确保已安装 Playwright 和 Chromium")
        print("  pip install playwright")
        print("  playwright install chromium")
        return None

    finally:
        # 清理临时文件
        if temp_html.exists():
            temp_html.unlink()


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("用法: python md-to-pdf.py <markdown文件路径> [输出目录]")
        print("示例: python md-to-pdf.py 评估报告_张三_20260509.md")
        sys.exit(1)

    md_file = sys.argv[1]
    output_dir = sys.argv[2] if len(sys.argv) > 2 else None

    asyncio.run(md_to_pdf(md_file, output_dir))
