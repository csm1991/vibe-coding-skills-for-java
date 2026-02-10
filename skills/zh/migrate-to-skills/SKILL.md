---
name: migrate-to-skills
description: 将 'Applied intelligently' 的 Cursor rules (.cursor/rules/*.mdc) 和 Slash Commands (.cursor/commands/*.md) 转换为 Agent Skills 格式 (.cursor/skills/)。当用户想要将 Rules 或 Commands 迁移到 Skills，将 .mdc 规则转换为 SKILL.md 格式，或将 Commands 合并到 Skills 目录时使用。
disable-model-invocation: true
---
# 将 Rules 和 Slash Commands 迁移到 Skills

将 Cursor rules ("Applied intelligently") 和 Slash Commands 转换为 Agent Skills 格式。

**关键：保留完全准确的正文内容。不要修改、重新格式化或“改进”它——请逐字复制。**

## 位置

| 级别 | 来源 | 目标 |
|-------|--------|-------------|
| 项目 | `{workspaceFolder}/**/.cursor/rules/*.mdc`, `{workspaceFolder}/.cursor/commands/*.md` | `.cursor/skills/` |
| 用户 | `~/.cursor/commands/*.md` | `~/.cursor/skills/` |

注意：
- 项目内的 Cursor rules 可能位于嵌套目录中。请仔细搜索并使用 glob 模式查找它们。
- 忽略 `~/.cursor/worktrees` 中的任何内容。
- 忽略 `~/.cursor/skills-cursor` 中的任何内容。这是保留给 Cursor 内部内置 Skills 的，由系统自动管理。

## 查找要迁移的文件

**Rules**：如果 Rule 有 `description` 但 **没有** `globs` 且 **没有** `alwaysApply: true`，则迁移。

**Commands**：全部迁移——它们是没有 frontmatter 的普通 Markdown。

## 转换格式

### Rules: .mdc → SKILL.md

```markdown
# 之前: .cursor/rules/my-rule.mdc
---
description: What this rule does
globs:
alwaysApply: false
---
# Title
Body content...
```

```markdown
# 之后: .cursor/skills/my-rule/SKILL.md
---
name: my-rule
description: What this rule does
---
# Title
Body content...
```

变更：添加 `name` 字段，移除 `globs`/`alwaysApply`，完全保留正文。

### Commands: .md → SKILL.md

```markdown
# 之前: .cursor/commands/commit.md
# Commit current work
Instructions here...
```

```markdown
# 之后: .cursor/skills/commit/SKILL.md
---
name: commit
description: Commit current work with standardized message format
disable-model-invocation: true
---
# Commit current work
Instructions here...
```

变更：添加包含 `name`（来自文件名）、`description`（从内容推断）和 `disable-model-invocation: true` 的 frontmatter，完全保留正文。

**注意：** `disable-model-invocation: true` 字段防止模型自动调用此 Skill。Slash Commands 旨在由用户通过 `/` 菜单显式触发，而不是由模型自动建议。

## 注意事项

- `name` 必须是小写，仅包含连字符
- `description` 对于 Skill 发现至关重要
- 验证迁移成功后，可选择删除原始文件

### 迁移 Rule (.mdc → SKILL.md)

1. 读取 Rule 文件
2. 从 frontmatter 中提取 `description`
3. 提取正文内容（frontmatter 关闭 `---` 之后的所有内容）
4. 创建 Skill 目录：`.cursor/skills/{skill-name}/` (skill name = 文件名不含 .mdc)
5. 编写 `SKILL.md`：包含新 frontmatter (`name` 和 `description`) + **完全准确的原始正文内容**（保留所有空白、格式、代码块）
6. 删除原始 Rule 文件

### 迁移 Command (.md → SKILL.md)

1. 读取 Command 文件
2. 从第一个标题提取 description（移除 `#` 前缀）
3. 创建 Skill 目录：`.cursor/skills/{skill-name}/` (skill name = 文件名不含 .md)
4. 编写 `SKILL.md`：包含新 frontmatter (`name`, `description`, 和 `disable-model-invocation: true`) + 空行 + **完全准确的原始文件内容**（保留所有空白、格式、代码块）
5. 删除原始 Command 文件

**关键：逐字符复制正文内容。不要重新格式化、修复拼写错误或“改进”任何内容。**

## 工作流

如果你有 Task 工具可用：
不要自己开始阅读所有文件。该功能应委托给 Subagent。你的工作是为每类文件分派 Subagent 并等待结果。

1. [ ] 如果 Skills 目录不存在，请创建 (`.cursor/skills/` 用于项目，`~/.cursor/skills/` 用于用户)
2. [ ] 并行分派三个快速通用 Subagent (非 explore) 分别对项目 rules (模式: `{workspaceFolder}/**/.cursor/rules/*.mdc`)、用户 commands (模式: `~/.cursor/commands/*.md`) 和项目 commands (模式: `{workspaceFolder}/**/.cursor/commands/*.md`) 执行以下步骤：
  I. [ ] 在给定模式中查找要迁移的文件
  II. [ ] 对于 rules，检查它是否为“智能应用” rule (有 `description`，无 `globs`，无 `alwaysApply: true`)。Commands 总是迁移。不要使用 terminal 读取文件。使用 read tool。
  III. [ ] 列出要迁移的文件。如果为空，则完成。
  IV. [ ] 对于每个文件，读取它，然后编写新的 skill 文件，**完全保留**正文内容。不要使用 terminal 编写这些文件。使用 edit tool。
  V. [ ] 删除原始文件。不要使用 terminal 删除这些文件。使用 delete tool。
  VI. [ ] 返回已迁移的所有 skill 文件列表以及原始文件路径。
3. [ ] 等待所有 Subagent 完成并向用户汇总结果。**重要**：务必告知用户，如果他们想撤销迁移，请让你知道。
4. [ ] 如果用户要求你撤销迁移，请执行与上述步骤相反的操作以恢复原始文件。

如果你没有 Task 工具可用：
1. [ ] 如果 Skills 目录不存在，请创建 (`.cursor/skills/` 用于项目，`~/.cursor/skills/` 用于用户)
2. [ ] 在项目 (`.cursor/`) 和用户 (`~/.cursor/`) 目录中查找要迁移的文件
3. [ ] 对于 rules，检查它是否为“智能应用” rule (有 `description`，无 `globs`，无 `alwaysApply: true`)。Commands 总是迁移。不要使用 terminal 读取文件。使用 read tool。
4. [ ] 列出要迁移的文件。如果为空，则完成。
5. [ ] 对于每个文件，读取它，然后编写新的 skill 文件，**完全保留**正文内容。不要使用 terminal 编写这些文件。使用 edit tool。
6. [ ] 删除原始文件。不要使用 terminal 删除这些文件。使用 delete tool。
7. [ ] 向用户汇总结果。**重要**：务必告知用户，如果他们想撤销迁移，请让你知道。
8. [ ] 如果用户要求你撤销迁移，请执行与上述步骤相反的操作以恢复原始文件。

