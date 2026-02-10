---
name: create-rule
description: 创建 Cursor 规则以提供持久化的 AI 指导。适用于用户想要创建规则、添加编码规范、设置项目约定、配置特定文件的模式、创建 RULE.md 文件，或者询问关于 .cursor/rules/ 或 AGENTS.md 的情况。
---
# 创建 Cursor 规则 (Rules)

在 `.cursor/rules/` 中创建项目规则，为 AI Agent 提供持久化的上下文。

## 收集需求

在创建规则之前，请确定：

1. **目的**：这条规则应该强制执行或教导什么？
2. **范围**：它应该始终适用，还是仅针对特定文件？
3. **文件模式**：如果是针对特定文件，glob 模式是什么？

### 从上下文中推断

如果你有之前的对话上下文，请根据讨论内容推断规则。如果对话涵盖了不同的主题或模式，你可以创建多条规则。如果上下文已经提供了答案，不要问多余的问题。

### 必要问题

如果用户没有指定范围，请问：
- “这条规则应该始终适用，还是仅在处理特定文件时适用？”

如果通过提到了特定文件但未提供具体模式，请问：
- “这条规则应该应用于哪些文件模式？”（例如 `**/*.ts`, `backend/**/*.py`）

明确文件模式非常重要。

使用 AskQuestion 工具（如果可用）来高效地收集这些信息。

---

## 规则文件格式

规则是位于 `.cursor/rules/` 中的 `.mdc` 文件，包含 YAML frontmatter：

```
.cursor/rules/
  typescript-standards.mdc
  react-patterns.mdc
  api-conventions.mdc
```

### 文件结构

```markdown
---
description: 简要描述此规则的作用
globs: **/*.ts  # 针对特定文件的文件模式
alwaysApply: false  # 如果规则应始终适用，则设置为 true
---

# 规则标题

你的规则内容在这里...
```

### Frontmatter 字段

| 字段 | 类型 | 描述 |
|-------|------|-------------|
| `description` | string | 规则的作用（显示在规则选择器中） |
| `globs` | string | 文件模式 - 当打开匹配的文件时应用规则 |
| `alwaysApply` | boolean | 如果为 true，则应用于每个会话 |

---

## 规则配置

### 始终应用 (Always Apply)

对于应适用于每个对话的通用标准：

```yaml
---
description: 项目的核心编码规范
alwaysApply: true
---
```

### 应用于特定文件

对于仅在处理特定文件类型时适用的规则：

```yaml
---
description: 此项目的 TypeScript 约定
globs: **/*.ts
alwaysApply: false
---
```

---

## 最佳实践

### 保持规则简洁

- **50 行以内**：规则应简洁明了
- **每个规则关注点单一**：将大规则拆分为通过聚焦的小规则
- **可执行**：像清晰的内部文档一样编写
- **具体示例**：最好提供如何修复问题的具体示例

---

## 示例规则

### TypeScript 标准

```markdown
---
description: TypeScript 编码规范
globs: **/*.ts
alwaysApply: false
---

# 错误处理

\`\`\`typescript
// ❌ BAD
try {
  await fetchData();
} catch (e) {}

// ✅ GOOD
try {
  await fetchData();
} catch (e) {
  logger.error('Failed to fetch', { error: e });
  throw new DataFetchError('Unable to retrieve data', { cause: e });
}
\`\`\`
```

### React 模式

```markdown
---
description: React 组件模式
globs: **/*.tsx
alwaysApply: false
---

# React 模式

- 使用函数式组件
- 提取自定义 Hook 以复用逻辑
- 将样式与组件放在一起
```

---

## 检查清单

- [ ] 文件是 `.cursor/rules/` 中的 `.mdc` 格式
- [ ] Frontmatter 配置正确
- [ ] 内容在 500 行以内
- [ ] 包含具体示例

