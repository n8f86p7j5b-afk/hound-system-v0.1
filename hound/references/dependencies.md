# 依赖管理 / Dependencies

猎犬系统需要以下依赖。Agent 必须在首次使用时检测并引导安装。

## 依赖清单

| 依赖 | 用途 | 必须/可选 | 检测方式 | 安装方式 |
|------|------|----------|----------|----------|
| **Python 3.8+** | PDF 生成、压缩包解压 | 推荐 | `python --version` 或 `python3 --version` | [python.org](https://python.org) |
| **Playwright + Chromium** | Markdown 转 PDF | 推荐 | `python -c "import playwright"` | `pip install playwright && playwright install chromium` |
| **Python zipfile** | 压缩包简历解压 | 内置 | 无需检测，Python 标准库自带 | 无需安装 |
| **Python pathlib** | 文件路径处理 | 内置 | 无需检测，Python 标准库自带 | 无需安装 |

## 检测流程

每次启动评估或安装时执行：

```
1. 检测 Python
   ├─ 存在 → 继续
   └─ 不存在 → 提示安装，提供降级方案

2. 检测 Playwright
   ├─ 存在 → PDF 功能可用
   └─ 不存在 → 提示安装，评估报告仅输出 Markdown

3. 记录检测结果到 ~/.hound/dependencies.yaml
```

## 依赖状态文件

`~/.hound/dependencies.yaml`:

```yaml
dependencies:
  python:
    available: true
    version: "3.11.0"
    path: "/usr/bin/python3"
  playwright:
    available: false
    reason: "未安装"
    install_command: "pip install playwright && playwright install chromium"
  pdf_generation:
    available: false
    fallback: "仅输出 Markdown 报告"
    last_checked: "2026-05-09"

notes: |
  PDF 生成依赖 Playwright + Chromium。
  如不安装，系统仍可正常使用，仅无法生成 PDF 格式报告。
  Markdown 报告包含完整评估内容，不影响核心功能。
```

## 安装引导话术

### Python 未安装

```
⚠️ 依赖检查

检测到系统中未安装 Python。

猎犬系统的 PDF 报告生成需要 Python 环境。

【解决方案】
1. 安装 Python（推荐）：https://python.org/downloads
2. 或使用降级模式：仅生成 Markdown 报告（功能完整，只是没有 PDF）

是否继续以降级模式使用？（是/否）
```

### Playwright 未安装

```
⚠️ 依赖检查

检测到 Python 已安装，但 Playwright 未安装。

【影响】
- 评估报告仍可正常生成 Markdown 格式（内容完整）
- 无法生成 PDF 格式报告（排版精美的正式文档）

【安装方式】
在终端中运行以下命令：
  pip install playwright
  playwright install chromium

安装完成后重启 Agent 即可支持 PDF。

现在怎么办？
A. 先以 Markdown 模式使用，稍后安装
B. 帮我生成安装命令（复制到终端执行）
C. 跳过 PDF，永久使用 Markdown 模式
```

### 压缩包处理

```
✅ 压缩包处理

Python 内置 zipfile 模块已可用。
批量简历压缩包可直接解压处理，无需额外安装。
```

## 降级策略

当依赖不可用时：

| 功能 | 依赖 | 降级方案 |
|------|------|----------|
| PDF 报告 | Playwright | 仅输出 Markdown，内容完整 |
| 批量解压 | zipfile | 内置，无需降级 |
| OCR | 无外部 OCR | 提示用户提供文字版简历 |

**核心原则**：依赖缺失不影响核心功能（评估、归档、议事）。仅影响输出格式。

## 自动检测脚本

Agent 首次触发时运行：

```powershell
# Windows
python --version 2>$null || python3 --version 2>$null
if ($?) {
    python -c "import playwright" 2>$null
    if ($?) { $playwright = $true } else { $playwright = $false }
}
```

```bash
# Linux/Mac
python3 --version 2>/dev/null || python --version 2>/dev/null
if [ $? -eq 0 ]; then
    python3 -c "import playwright" 2>/dev/null
    if [ $? -eq 0 ]; then PLAYWRIGHT=true; else PLAYWRIGHT=false; fi
fi
```
