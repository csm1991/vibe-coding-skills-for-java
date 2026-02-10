---
name: create-skill
description: 引导用户在 Cursor 中创建有效的 Agent Skills。当用户想要创建、编写或新增一个 Skill，或者询问关于 Skill 结构、最佳实践或 SKILL.md 格式时使用。
---
# 在 Cursor 中创建 Skills

此 Skill 引导你为 Cursor 创建有效的 Agent Skills。Skills 是 Markdown 文件，用于教 Agent 如何执行特定任务：使用团队标准审查 PR、生成特定格式的提交信息、查询数据库 Schema 或任何专门的工作流。

## 开始之前：收集需求

在创建 Skill 之前，从用户那里收集以下关键信息：

1. **目的和范围**：这个 Skill 应该帮助完成什么具体任务或工作流？
2. **目标位置**：应该是个人 Skill (`~/.cursor/skills/`) 还是项目 Skill (`.cursor/skills/`)？
3. **触发场景**：Agent 应该在何时自动应用此 Skill？
4. **关键领域知识**：Agent 需要哪些它尚未知晓的专业信息？
5. **输出格式偏好**：是否有特定的模板、格式或风格要求？
6. **现有模式**：是否有现有的示例或惯例需要遵循？

### 从上下文中推断

如果你有之前的对话上下文，请根据讨论内容推断 Skill。你可以基于对话中出现的工作流、模式或领域知识来创建 Skill。

### 收集额外信息

如果需要澄清，且 AskQuestion 工具可用，请使用它：

```
AskQuestion 使用示例:
- "这个 Skill 应该存储在哪里？" 选项如 ["Personal (~/.cursor/skills/)", "Project (.cursor/skills/)"]
- "这个 Skill 是否包含可执行脚本？" 选项如 ["Yes", "No"]
```

如果 AskQuestion 工具不可用，请通过对话提问。

---

## Skill 文件结构

### 目录布局

Skills 存储在包含 `SKILL.md` 文件的目录中：

```
skill-name/
├── SKILL.md              # 必需 - 主要指令
├── reference.md          # 可选 - 详细文档
├── examples.md           # 可选 - 使用示例
└── scripts/              # 可选 - 工具脚本
    ├── validate.py
    └── helper.sh
```

### 存储位置

| 类型 | 路径 | 范围 |
|------|------|-------|
| 个人 (Personal) | `~/.cursor/skills/skill-name/` | 在你所有项目中可用 |
| 项目 (Project) | `.cursor/skills/skill-name/` | 与任何使用该仓库的人共享 |

**重要**：切勿在 `~/.cursor/skills-cursor/` 中创建 Skills。该目录保留给 Cursor 的内部内置 Skills，由系统自动管理。

### SKILL.md 结构

每个 Skill 都需要一个带有 YAML frontmatter 和 Markdown 正文的 `SKILL.md` 文件：

```markdown
---
name: your-skill-name
description: 简要描述此 Skill 的作用以及何时使用它
---

# Your Skill Name

## Instructions
清晰、分步骤的 Agent 指导。

## Examples
使用此 Skill 的具体示例。
```

### 必需的元数据字段

| 字段 | 要求 | 目的 |
|-------|--------------|---------|
| `name` | 最多 64 字符，仅小写字母/数字/连字符 | Skill 的唯一标识符 |
| `description` | 最多 1024 字符，非空 | 帮助 Agent 决定何时应用 Skill |

---

## 编写有效的描述 (Description)

Description 对于 Skill 的发现至关重要。Agent 使用它来决定何时应用你的 Skill。

### 描述最佳实践

1. **使用第三人称**（描述会被注入到系统提示词中）：
   - ✅ Good: "Processes Excel files and generates reports"（处理 Excel 文件并生成报告）
   - ❌ Avoid: "I can help you process Excel files"
   - ❌ Avoid: "You can use this to process Excel files"

2. **具体并包含触发词**：
   - ✅ Good: "Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF files or when the user mentions PDFs, forms, or document extraction."（从 PDF 提取文本/表格，填充表单... 当处理 PDF 或用户提到 PDF 时使用）
   - ❌ Vague: "Helps with documents"

3. **包含做了什么 (WHAT) 和 何时使用 (WHEN)**：
   - WHAT: Skill 做什么（具体能力）
   - WHEN: Agent 何时应该使用它（触发场景）

### 描述示例

```yaml
# PDF Processing
description: Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF files or when the user mentions PDFs, forms, or document extraction.

# Excel Analysis
description: Analyze Excel spreadsheets, create pivot tables, generate charts. Use when analyzing Excel files, spreadsheets, tabular data, or .xlsx files.

# Git Commit Helper
description: Generate descriptive commit messages by analyzing git diffs. Use when the user asks for help writing commit messages or reviewing staged changes.

# Code Review
description: Review code for quality, security, and best practices following team standards. Use when reviewing pull requests, code changes, or when the user asks for a code review.
```

---

## 核心创作原则

### 1. 简洁即关键

上下文窗口是与对话历史、其他 Skills 和请求共享的。每个 Token 都在争夺空间。

**默认假设**：Agent 已经很聪明了。只添加它尚未拥有的上下文。

质疑每一条信息：
- “Agent 真的需要这个解释吗？”
- “我可以假设 Agent 知道这个吗？”
- “这一段值得它的 Token 成本吗？”

**Good (简洁)**:
```markdown
## Extract PDF text

Use pdfplumber for text extraction:

\`\`\`python
import pdfplumber

with pdfplumber.open("file.pdf") as pdf:
    text = pdf.pages[0].extract_text()
\`\`\`
```

**Bad (冗长)**:
```markdown
## Extract PDF text

PDF (Portable Document Format) files are a common file format that contains
text, images, and other content. To extract text from a PDF, you'll need to
use a library. There are many libraries available for PDF processing, but we
recommend pdfplumber because it's easy to use and handles most cases well...
```

### 2. 保持 SKILL.md 在 500 行以内

为了获得最佳性能，主 `SKILL.md` 文件应保持简洁。使用渐进式披露来展示详细内容。

### 3. 渐进式披露 (Progressive Disclosure)

将基本信息放在 `SKILL.md` 中；详细的参考资料放在单独的文件中，Agent 仅在需要时读取。

```markdown
# PDF Processing

## Quick start
[Essential instructions here]

## Additional resources
- For complete API details, see [reference.md](reference.md)
- For usage examples, see [examples.md](examples.md)
```

**保持引用一层深度** - 直接从 `SKILL.md` 链接到参考文件。深度嵌套的引用可能导致读取不全。

### 4. 设定适当的自由度

将具体性与任务的脆弱性相匹配：

| 自由度级别 | 何时使用 | 示例 |
|---------------|-------------|---------|
| **高** (文本指令) | 多种有效方法，依赖上下文 | 代码审查指南 |
| **中** (伪代码/模板) | 首选模式，允许变通 | 报告生成 |
| **低** (具体脚本) | 脆弱操作，一致性至关重要 | 数据库迁移 |

---

## 常见模式

### 模板模式 (Template Pattern)

提供输出格式模板：

```markdown
## Report structure

Use this template:

\`\`\`markdown
# [Analysis Title]

## Executive summary
[One-paragraph overview of key findings]

## Key findings
- Finding 1 with supporting data
- Finding 2 with supporting data

## Recommendations
1. Specific actionable recommendation
2. Specific actionable recommendation
\`\`\`
```

### 示例模式 (Examples Pattern)

对于输出质量依赖于示例的 Skill：

```markdown
## Commit message format

**Example 1:**
Input: Added user authentication with JWT tokens
Output:
\`\`\`
feat(auth): implement JWT-based authentication

Add login endpoint and token validation middleware
\`\`\`

**Example 2:**
Input: Fixed bug where dates displayed incorrectly
Output:
\`\`\`
fix(reports): correct date formatting in timezone conversion

Use UTC timestamps consistently across report generation
\`\`\`
```

### 工作流模式 (Workflow Pattern)

将复杂操作分解为清晰的步骤，并附带检查清单：

```markdown
## Form filling workflow

Copy this checklist and track progress:

\`\`\`
Task Progress:
- [ ] Step 1: Analyze the form
- [ ] Step 2: Create field mapping
- [ ] Step 3: Validate mapping
- [ ] Step 4: Fill the form
- [ ] Step 5: Verify output
\`\`\`

**Step 1: Analyze the form**
Run: \`python scripts/analyze_form.py input.pdf\`
...
```

### 条件工作流模式 (Conditional Workflow Pattern)

引导通过决策点：

```markdown
## Document modification workflow

1. Determine the modification type:

   **Creating new content?** → Follow "Creation workflow" below
   **Editing existing content?** → Follow "Editing workflow" below

2. Creation workflow:
   - Use docx-js library
   - Build document from scratch
   ...
```

### 反馈循环模式 (Feedback Loop Pattern)

对于质量至关重要的任务，实施验证循环：

```markdown
## Document editing process

1. Make your edits
2. **Validate immediately**: \`python scripts/validate.py output/\`
3. If validation fails:
   - Review the error message
   - Fix the issues
   - Run validation again
4. **Only proceed when validation passes**
```

---

## 工具脚本 (Utility Scripts)

预制脚本相比生成的代码有以下优势：
- 比生成的代码更可靠
- 节省 Token（上下文中无代码）
- 节省时间（无代码生成）
- 确保每次使用的一致性

```markdown
## Utility scripts

**analyze_form.py**: Extract all form fields from PDF
\`\`\`bash
python scripts/analyze_form.py input.pdf > fields.json
\`\`\`

**validate.py**: Check for errors
\`\`\`bash
python scripts/validate.py fields.json
# Returns: "OK" or lists conflicts
\`\`\`
```

明确 Agent 应该 **执行 (execute)** 脚本（最常见）还是 **阅读 (read)** 脚本作为参考。

---

## 应避免的反模式

### 1. Windows 风格路径
- ✅ Use: `scripts/helper.py`
- ❌ Avoid: `scripts\helper.py`

### 2. 太多选项
```markdown
# Bad - confusing
"You can use pypdf, or pdfplumber, or PyMuPDF, or..."

# Good - provide a default with escape hatch
"Use pdfplumber for text extraction.
For scanned PDFs requiring OCR, use pdf2image with pytesseract instead."
```

### 3. 时效性信息
```markdown
# Bad - will become outdated
"If you're doing this before August 2025, use the old API."

# Good - use an "old patterns" section
## Current method
Use the v2 API endpoint.

## Old patterns (deprecated)
<details>
<summary>Legacy v1 API</summary>
...
</details>
```

### 4. 术语不一致
选择一个术语并贯穿始终：
- ✅ Always "API endpoint" (not mixing "URL", "route", "path")
- ✅ Always "field" (not mixing "box", "element", "control")

### 5. 模糊的 Skill 名称
- ✅ Good: `processing-pdfs`, `analyzing-spreadsheets`
- ❌ Avoid: `helper`, `utils`, `tools`

---

## Skill 创建工作流

当帮助用户创建 Skill 时，遵循此流程：

### 阶段 1: 发现 (Discovery)

收集关于以下方面的信息：
1. Skill 的目的和主要用例
2. 存储位置（个人 vs 项目）
3. 触发场景
4. 任何特定要求或约束
5. 现有的示例或模式

如果您可以使用 AskQuestion 工具，请使用它进行高效的结构化收集。否则，通过对话提问。

### 阶段 2: 设计 (Design)

1. 起草 Skill 名称（小写，连字符，最多 64 字符）
2. 编写具体的第三人称描述
3. 列出所需的主要章节
4. 确定是否需要支持文件或脚本

### 阶段 3: 实现 (Implementation)

1. 创建目录结构
2. 编写带有 frontmatter 的 `SKILL.md` 文件
3. 创建任何支持参考文件
4. 如果需要，创建任何工具脚本

### 阶段 4: 验证 (Verification)

1. 验证 `SKILL.md` 在 500 行以内
2. 检查描述是否具体并包含触发词
3. 确保术语前后一致
4. 验证所有文件引用都是一层深度
5. 测试 Skill 是否可以被发现和应用

---

## 完整示例

这是一个结构良好的 Skill 的完整示例：

**目录结构:**
```
code-review/
├── SKILL.md
├── STANDARDS.md
└── examples.md
```

**SKILL.md:**
```markdown
---
name: code-review
description: Review code for quality, security, and maintainability following team standards. Use when reviewing pull requests, examining code changes, or when the user asks for a code review.
---

# Code Review

## Quick Start

When reviewing code:

1. Check for correctness and potential bugs
2. Verify security best practices
3. Assess code readability and maintainability
4. Ensure tests are adequate

## Review Checklist

- [ ] Logic is correct and handles edge cases
- [ ] No security vulnerabilities (SQL injection, XSS, etc.)
- [ ] Code follows project style conventions
- [ ] Functions are appropriately sized and focused
- [ ] Error handling is comprehensive
- [ ] Tests cover the changes

## Providing Feedback

Format feedback as:
- 🔴 **Critical**: Must fix before merge
- 🟡 **Suggestion**: Consider improving
- 🟢 **Nice to have**: Optional enhancement

## Additional Resources

- For detailed coding standards, see [STANDARDS.md](STANDARDS.md)
- For example reviews, see [examples.md](examples.md)
```

---

- [ ] Description includes both WHAT and WHEN
- [ ] Written in third person
- [ ] SKILL.md body is under 500 lines
- [ ] Consistent terminology throughout
- [ ] Examples are concrete, not abstract

### Structure
- [ ] File references are one level deep
- [ ] Progressive disclosure used appropriately
- [ ] Workflows have clear steps
- [ ] No time-sensitive information

### If Including Scripts
- [ ] Scripts solve problems rather than punt
- [ ] Required packages are documented
- [ ] Error handling is explicit and helpful
- [ ] No Windows-style paths
- [ ] No too many options

