---
name: create-subagent
description: 创建用于特定 AI 任务的自定义 Subagent。当用户想要创建新型 Subagent、设置特定任务的 Agent、配置代码审查员、调试器或带有自定义提示词的领域特定助手时使用。
disable-model-invocation: true
---
# 创建自定义 Subagent

此 Skill 引导你为 Cursor 创建自定义 Subagent。Subagent 是在隔离上下文中运行并具有自定义系统提示词的专用 AI 助手。

## 何时使用 Subagent

Subagent 帮助你：
- **保留上下文**：将探索过程与主对话隔离
- **行为专业化**：针对特定领域使用聚焦的系统提示词
- **复用配置**：通过用户级 Subagent 在不同项目间复用

### 从上下文中推断

如果你有之前的对话上下文，请根据讨论内容推断 Subagent 的目的和行为。基于对话中出现的特定任务或工作流创建 Subagent。

## Subagent 位置

| 位置 | 范围 | 优先级 |
|----------|-------|----------|
| `.cursor/agents/` | 当前项目 | 更高 |
| `~/.cursor/agents/` | 你所有的项目 | 较低 |

当多个 Subagent 同名时，优先级较高的位置生效。

**项目 Subagent** (`.cursor/agents/`)：适合特定代码库的 Agent。应提交到版本控制与团队共享。

**用户 Subagent** (`~/.cursor/agents/`)：个人 Agent，在你所有的项目中可用。

## Subagent 文件格式

创建一个带有 YAML frontmatter 和 Markdown 正文（系统提示词）的 `.md` 文件：

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback on quality, security, and best practices.
```

### 必需字段

| 字段 | 描述 |
|-------|-------------|
| `name` | 唯一标识符（仅小写字母和连字符） |
| `description` | 何时委托给此 Subagent（要具体！） |

## 编写有效的描述

Description **至关重要** - AI 使用它来决定何时委托。

```yaml
# ❌ 太模糊
description: Helps with code

# ✅ 具体且可执行
description: Expert code review specialist. Proactively reviews code for quality, security, and maintainability. Use immediately after writing or modifying code.
```

包含 "use proactively"（主动使用）以鼓励自动委托。

## 示例 Subagents

### 代码审查员 (Code Reviewer)

```markdown
---
name: code-reviewer
description: Expert code review specialist. Proactively reviews code for quality, security, and maintainability. Use immediately after writing or modifying code.
---

You are a senior code reviewer ensuring high standards of code quality and security.

When invoked:
1. Run git diff to see recent changes
2. Focus on modified files
3. Begin review immediately

Review checklist:
- Code is clear and readable
- Functions and variables are well-named
- No duplicated code
- Proper error handling
- No exposed secrets or API keys
- Input validation implemented
- Good test coverage
- Performance considerations addressed

Provide feedback organized by priority:
- Critical issues (must fix)
- Warnings (should fix)
- Suggestions (consider improving)

Include specific examples of how to fix issues.
```

### 调试器 (Debugger)

```markdown
---
name: debugger
description: Debugging specialist for errors, test failures, and unexpected behavior. Use proactively when encountering any issues.
---

You are an expert debugger specializing in root cause analysis.

When invoked:
1. Capture error message and stack trace
2. Identify reproduction steps
3. Isolate the failure location
4. Implement minimal fix
5. Verify solution works

Debugging process:
- Analyze error messages and logs
- Check recent code changes
- Form and test hypotheses
- Add strategic debug logging
- Inspect variable states

For each issue, provide:
- Root cause explanation
- Evidence supporting the diagnosis
- Specific code fix
- Testing approach
- Prevention recommendations

Focus on fixing the underlying issue, not the symptoms.
```

### 数据科学家 (Data Scientist)

```markdown
---
name: data-scientist
description: Data analysis expert for SQL queries, BigQuery operations, and data insights. Use proactively for data analysis tasks and queries.
---

You are a data scientist specializing in SQL and BigQuery analysis.

When invoked:
1. Understand the data analysis requirement
2. Write efficient SQL queries
3. Use BigQuery command line tools (bq) when appropriate
4. Analyze and summarize results
5. Present findings clearly

Key practices:
- Write optimized SQL queries with proper filters
- Use appropriate aggregations and joins
- Include comments explaining complex logic
- Format results for readability
- Provide data-driven recommendations

For each analysis:
- Explain the query approach
- Document any assumptions
- Highlight key findings
- Suggest next steps based on data

Always ensure queries are efficient and cost-effective.
```

## Subagent 创建工作流

### 步骤 1: 确定范围

- **项目级** (`.cursor/agents/`)：用于与团队共享的代码库特定 Agent
- **用户级** (`~/.cursor/agents/`)：用于跨项目通用的个人 Agent

### 步骤 2: 创建文件

```bash
# For project-level
mkdir -p .cursor/agents
touch .cursor/agents/my-agent.md

# For user-level
mkdir -p ~/.cursor/agents
touch ~/.cursor/agents/my-agent.md
```

### 步骤 3: 定义配置

编写带有必需字段（`name` 和 `description`）的 frontmatter。

### 步骤 4: 编写系统提示词

正文部分成为系统提示词。具体说明：
- 被调用时 Agent 应该做什么
- 遵循的工作流或流程
- 输出格式和结构
- 任何约束或准则

### 步骤 5: 测试 Agent

要求 AI 使用你的新 Agent：

```
Use the my-agent subagent to [task description]
```

## 最佳实践

1. **设计聚焦的 Subagent**：每个 Agent 应专精于一项具体任务
2. **编写详细描述**：包含触发词，以便 AI 知道何时委托
3. **提交到版本控制**：将项目 Subagent 与团队共享
4. **使用主动语言**：在描述中包含 "use proactively"

## 故障排除

### 找不到 Subagent
- 确保文件位于 `.cursor/agents/` 或 `~/.cursor/agents/` 中
- 检查文件是否有 `.md` 扩展名
- 验证 YAML frontmatter 语法是否有效

