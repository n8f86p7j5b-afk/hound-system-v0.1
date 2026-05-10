# 初始化向导 / Installation Guide

猎犬系统首次使用的引导流程。

## 触发条件 / Trigger

当 `~/.hound/` 不存在时，或用户说 "初始化" / "setup hound" 时触发。

## 向导流程 / Wizard Flow

### 第零步：欢迎 / Step 0: Welcome

> 欢迎使用猎犬系统。
>
> 猎犬系统帮你结构化地管理招聘：创建岗位 → 评估简历 → 归档历史 → 模拟议事。
>
> 第一次使用需要 5-8 分钟完成初始化。之后你只需要说"评估简历"或"议一下[姓名]"即可。
>
> 准备好了吗？

如用户未准备好 → "没关系，随时说'初始化猎犬'即可继续。" → 结束。

### 第一步：依赖检查 / Step 1: Dependency Check

**这是硬性步骤，不可跳过。**

```
📦 依赖检查

猎犬系统需要以下依赖来完整运行：

[✅] Python 内置 zipfile — 已可用（无需安装）
[✅] Python 内置 pathlib — 已可用（无需安装）
[?]  Python 3.8+ — 检测中...
[?]  Playwright + Chromium — 检测中...
```

#### 场景 A：Python 和 Playwright 都已安装

```
✅ 所有依赖已就绪！
- PDF 报告生成：可用
- 批量简历解压：可用
- 评估功能：完整

继续初始化...
```

#### 场景 B：Python 未安装

```
⚠️ 检测到 Python 未安装。

【影响】
- 评估报告可正常生成 Markdown（内容完整）
- 无法生成 PDF 格式报告

【安装方式】
1. 访问 https://python.org/downloads 下载安装
2. 安装后运行：pip install playwright && playwright install chromium

【选择】
A. 我先以 Markdown 模式使用，稍后安装 Python
B. 帮我生成详细的安装指南
```

#### 场景 C：Python 已安装，Playwright 未安装

```
⚠️ 检测到 Playwright 未安装。

【影响】
- Markdown 报告正常生成（内容完整）
- PDF 报告不可用（排版精美的正式文档）

【安装方式】
打开终端/PowerShell，运行：
  pip install playwright
  playwright install chromium

【选择】
A. 先以 Markdown 模式使用，稍后安装
B. 记录状态，每次启动时提醒我
C. 永久使用 Markdown 模式（不再提醒）
```

依赖检测结果写入 `~/.hound/dependencies.yaml`。

### 第二步：语言与环境 / Step 2: Language & Environment

**默认中文**。如用户已用中文对话，跳过此步。

如用户以英文开始：
> I notice you're using English. I'll run Hound System in English mode.
> You can switch back to Chinese anytime by using Chinese continuously.

如用户主动询问语言设置：
> 猎犬系统默认使用中文。如果你连续使用英文对话，系统会自动检测并切换为英文模式。
> 同样，如果你从英文切回中文，系统也会自动检测并切换回来。

设置 `config.yaml`：`language: "zh"`（默认）或 `language: "en"`。

> 你的 Agent 是本地部署还是云端？（影响数据存储建议）
> - A. 本地
> - B. 云端
> - C. 不确定

注：此问题仅作建议，不改变功能。

### 第三步：访问控制 / Step 3: Access Control

> 这个系统是你个人用，还是团队共享？
> - A. 个人用
> - B. 团队用（需要密码保护）

如选 B：
> 请设置一个访问密码：
> [用户输入密码]
> 密码已设置。其他用户访问时需要输入此密码。

### 第四步：创建第一个岗位（自然演示）/ Step 4: Create First Position

> 初始化最后一步——创建你的第一个招聘岗位。
>
> 你要招聘什么岗位？

#### 路径A：有 JD / Path A: Has JD

> 请将 JD 粘贴给我，我帮你生成评估标准。

1. 解析 JD
2. 提取：岗位名称、职责、要求
3. 生成 criteria.yaml 初稿
4. 呈现给用户：

```
根据你的 JD，我生成了以下评估标准：

【关键任务】
1. [任务名称]
   命中标准：...
2. ...

【关键能力】
1. [能力名称]
   - 事件A：...
   - 事件B：...

【硬性排除】
- ...

请确认或修改。你可以直接编辑上面的内容后发回，或者回复"确认无误"。
```

5. 用户校准或确认
6. 写入所有文件

#### 路径B：无 JD / Path B: No JD

引导用户结构化创建：

> Q1: 岗位名称？
> Q2: 所属部门？
> Q3: 这个岗位必须完成的核心工作是什么？（说3-5项即可）
> Q4: 完成这些工作需要什么核心能力？（说3-5项）
> Q5: 硬性要求？（学历、经验、技术栈等）
> Q6: 薪酬范围？（可选，回车跳过）

然后基于回答生成 JD + 标准，呈现给用户确认。

### 第五步：写入文件并确认 / Step 5: Write Files & Confirm

写入：
- `~/.hound/config.yaml`
- `~/.hound/dependencies.yaml`
- `~/.hound/positions/[001]-[name]/jd.md`
- `~/.hound/positions/[001]-[name]/criteria.yaml`
- `~/.hound/positions/[001]-[name]/history.md`

然后：
> ✅ 猎犬系统已初始化完成。
>
> 工作区创建在：`C:\Users\[用户名]\.hound\`
> 第一个岗位：`[岗位名称]`（已设为活跃岗位）
>
> 依赖状态：[PDF 可用 / Markdown 模式]
>
> 日常使用：
> - "评估这份简历" → 自动按当前岗位标准评估
> - "看一下候选人" → 查看该岗位的历史评估
> - "议一下[姓名]" → 启动 HR+用人部门 双维议事（首次使用需配置视角）
> - "我要招[新岗位]" → 创建新岗位
>
> 试试看？上传一份简历，或者直接开始工作。

## 安装后演示（可选）/ Post-Installation Demo

用户要求演示时：

> 你可以现在上传一份简历，我演示完整评估流程。或者你也可以直接在实际使用中体验。

如演示：
1. 评估简历
2. 展示报告（Markdown / PDF 根据依赖状态）
3. 展示 history.md 更新
4. 可选：运行轻量议事（首次需配置视角）

## 时间预算 / Time Budget

| 步骤 | 时间 |
|------|------|
| 欢迎 | 30秒 |
| 依赖检查 | 1-2分钟 |
| 语言与访问 | 1分钟 |
| 创建岗位（有 JD） | 2-3分钟 |
| 创建岗位（无 JD） | 3-5分钟 |
| 演示（可选） | 2分钟 |
| **总计** | **5-10分钟** |

## 用户抗拒处理 / User Resistant to Setup

用户说 "太复杂了" / "不想弄" / "以后再说"：

> 理解。那这样——我先帮你建一个极简版本：
> - 一个默认岗位（你可以随时改名字）
> - 一套通用评估标准（你可以随时调整）
> - 大概 30 秒搞定
>
> 要试试这个极简版吗？

如同意 → 用默认值创建，用户后续可自行调整。

## 表达能力弱用户适配 / Adaptive for Inarticulate Users

用户难以描述岗位时：

> 没关系，我们一步一步来。先选一个最接近的：
> A. 技术岗（开发/工程）
> B. 产品岗
> C. 运营岗
> D. 设计岗
> E. 销售/商务
> F. 职能岗（HR/财务/行政）

然后提供对应类别的默认模板。
