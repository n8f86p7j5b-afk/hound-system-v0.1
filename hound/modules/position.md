# 岗位管理模块 / Position Module

管理招聘岗位：创建、读取、更新、列表、切换。

## 岗位目录结构 / Position Directory Structure

每个岗位在 `~/.hound/positions/` 下有独立目录：

```
positions/
└── [NNN]-[岗位名称]/
    ├── jd.md              # 岗位描述 (Job Description)
    ├── criteria.yaml      # 评估标准 (Evaluation Criteria)
    ├── history.md         # 候选人索引 (Candidate Index - 缓存层)
    └── candidates/        # 完整评估报告 (Full Reports - 存储层)
```

命名规则：`[NNN]-[kebab-case-name]`
- NNN：3位数字ID，从 001 开始递增
- 示例：`001-senior-backend`（高级后端工程师）、`002-product-manager`（产品经理）

## 创建新岗位 / Creating a New Position

### 第一步：收集信息 / Step 1: Gather Information

询问用户：
- 岗位名称
- 是否有现成 JD？

### 路径A：有 JD / Path A: Has JD

**必须严格按照以下步骤从 JD 生成评估标准：**

1. 读取 JD 文本
2. **从 JD 中提取关键任务（成果层）**：
   - 找出 JD 中"必须交付什么"而非"需要做什么"
   - 将"负责XXX"转换为"交付过XXX成果"
   - 提取 3-5 项可验证的成果
   - 每项任务必须定义：成果名称 + 命中标准 + 部分命中标准

3. **从 JD 中提取关键能力（能力层）**：
   - 找出 JD 中"需要什么能力"
   - 能力是任务的支撑，不是任务本身
   - 提取 3-5 项核心能力
   - 明确每项能力支撑哪些任务

4. **为每项能力生成能力事件（行为层）**：
   - 为每项能力生成 5-8 个可观察的具体行为
   - 每个事件必须：具体可验证、行为导向、有区分度
   - 每个事件必须定义验证标准（什么算证据）

5. **识别硬性排除项**

6. 生成 `criteria.yaml` 初稿

7. 呈现给用户校准

8. 用户确认或修改

9. 写入文件

**生成时必须参照：**
1. `references/criteria-examples.md` — 格式范例（参照"范例：招聘专员岗位"的格式和事件粒度）
2. `references/position-templates.md` — 生成流程和评估标准模板

**输出给用户校准时，必须使用以下格式（来自 criteria-examples.md）：**
```
【初版配置——请校准】

【关键任务】
1. 任务名称：______
   具体标准：______
...

【关键能力】
1. 能力名称：______
   - 事件A：______
   - 事件B：______
   ...
...

【硬性排除项】
- ______

请直接修改以上内容后发回，或回复"确认无误"开始评估。
```

### 路径B：无 JD / Path B: No JD

**通过对话式引导自动生成评估标准。用户不需要理解"任务/能力/事件"的概念。**

**详细引导方法参见 `references/position-templates.md` 的"无 JD 时的引导流程"部分。**

核心步骤：

1. **问岗位名称和基本描述**（1-2个问题）
2. **问痛点**（"这个岗位最头疼的问题是什么？"）→ 从中提取关键任务
3. **问"好员工"画像**（"做得最好的人强在哪？"）→ 从中提取关键能力
4. **Agent 主动生成初稿**（Agent 自己提取任务/能力/事件，不强迫用户填表）
5. **用户校准**（确认或修改）

**如果用户表达模糊**：
- 用选择题引导（A.完成量 B.质量 C.速度 D.体系）
- 用示例引导（"比如之前招的这个人，他解决了什么问题？"）
- 使用类别默认模板（技术/产品/运营/销售/职能/设计）

**如果用户抗拒**：
- 提供极简版：只问岗位名称 → 使用类别默认模板 → 1分钟搞定

然后基于对话内容生成 JD 文本 + criteria.yaml，呈现给用户确认。

### 第三步：写入文件 / Step 3: Write Files

创建岗位目录并写入以下文件：

**jd.md（岗位描述）**：
```markdown
# [岗位名称]

> 岗位ID: [NNN]
> 状态: 🔵 招聘中 (Hiring)
> 创建日期: YYYY-MM-DD

## 基本信息

| 项目 | 内容 |
|------|------|
| 岗位名称 | |
| 部门 | |
| 汇报对象 | |
| 下属人数 | |
| 工作地点 | |
| 薪资范围 | |

## 岗位职责

1.
2.
3.

## 任职要求

### 硬性要求 (Hard Requirements)
- 

### 优先条件 (Nice to Have)
-

## 岗位标准简述

- 关键任务: N项
- 关键能力: N项
- 硬性排除项: N项

---

*[岗位名称] - 最后更新: YYYY-MM-DD*
```

**criteria.yaml（评估标准）**：

必须包含完整的三层结构。参见 `references/position-templates.md` 的"评估标准模板"。

核心结构：
```yaml
key_tasks:
  - id: "T01"
    name: "成果名称（动宾结构）"
    description: "成果定义"
    hit_criteria: "什么证据算命中"
    partial_criteria: "什么证据算部分命中"
    supports_competencies: ["C01", "C02"]  # 完成此任务需要的能力

key_competencies:
  - id: "C01"
    name: "能力名称"
    description: "能力定义"
    supports_tasks: ["T01", "T02"]  # 此能力支撑的任务
    events:
      - id: "C01-E01"
        description: "具体行为描述"
        evidence_type: "direct"
        verify: "验证标准（什么算证据）"

hard_exclusions:
  - id: "H01"
    description: "硬性排除条件"

scoring_notes: |
  评估时严格按三层结构：任务 → 能力 → 事件
  任务命中 ≠ 自动推导能力命中
  能力命中 ≠ 自动推导任务命中
```

**history.md（初始索引表）**：
```markdown
# [岗位名称] - 候选人评估历史索引

> 岗位ID: [NNN]
> 创建日期: YYYY-MM-DD
> 总评估数: 0

## 搜索标签 (Search Tags)
<!-- 评估后自动填充 -->

## 统计基线 (Statistics Baseline)

| 指标 | 值 |
|------|-----|
| 总评估数 | 0 |
| 任务命中率中位数 | - |
| 能力命中数中位数 | - |
| 任务命中率最高 | - |
| 能力命中数最高 | - |

## 评估记录 (Evaluation Records)

| 日期 | 姓名 | 任务 | 能力 | 任务百分位 | 能力百分位 | 标签 | 结论 | 报告路径 | 备注 |
|------|------|------|------|-----------|-----------|------|------|----------|------|

## 再联系提醒 (Re-contact Reminders)
<!-- 自动填充 -->
```

### 第四步：更新配置 / Step 4: Update config.yaml

将岗位加入列表，设为活跃：

```yaml
positions:
  list:
    - id: "001"
      name: "高级后端工程师"
      status: active
      created_at: "2026-05-09"
  active: "001"
```

### 第五步：确认 / Step 5: Confirm

告知用户岗位已创建，可以进行简历评估。

---

## 岗位列表 / Listing Positions

读取 `config.yaml` 的岗位列表，展示：

```
当前岗位列表:

[🔵 招聘中] 001 - 高级后端工程师 (创建于 2026-05-09, 已评估 12 人)
[🟡 暂停]   002 - 产品经理 (创建于 2026-05-01, 已评估 5 人)
[🟢 已关闭] 003 - 前端工程师 (创建于 2026-04-15, 已评估 8 人)

当前活跃岗位: 001 - 高级后端工程师
```

状态图例：
- 🔵 招聘中 (Active)
- 🟡 暂停 (Paused)
- 🟢 已关闭 (Closed)
- 🔴 紧急 (Urgent)

## 切换活跃岗位 / Switching Active Position

用户说 "切换到[岗位名]" 时：
1. 按名称或ID查找岗位
2. 更新 `config.yaml` 的 active 字段
3. 读取该岗位的 `jd.md` 和 `criteria.yaml`
4. 报告："已切换到 [岗位名]。当前评估标准：..."

## 更新评估标准 / Updating Position Criteria

用户要求修改评估标准时：
1. 读取当前 `criteria.yaml`
2. 展示当前标准
3. 询问需要修改的内容
4. 更新 `criteria.yaml`
5. **注意**：修改标准不追溯重新评估历史候选人

## 关闭岗位 / Closing a Position

用户说 "关闭[岗位]" 时：
1. 更新 `jd.md` 状态为 🟢 已关闭
2. 更新 `config.yaml` 岗位状态
3. 如该岗位为活跃岗位，清空 active 字段
4. 历史记录和候选人报告保留备查
