---
name: update-cursor-settings
description: 修改 settings.json 中的 Cursor/VSCode 用户设置。当用户想要更改编辑器设置、偏好、配置、主题、字体大小、缩进大小、保存时格式化、自动保存、快捷键或任何 settings.json 值时使用。
---
# 更新 Cursor 设置

此 Skill 引导你修改 Cursor/VSCode 用户设置。当用户想要更改编辑器设置、偏好、配置、主题、快捷键或任何 `settings.json` 值时使用此 Skill。

## 设置文件位置

| 操作系统 | 路径 |
|----|------|
| macOS | `~/Library/Application Support/Cursor/User/settings.json` |
| Linux | `~/.config/Cursor/User/settings.json` |
| Windows | `%APPDATA%\Cursor\User/settings.json` |

## 修改设置之前

1. **读取现有的设置文件**以了解当前的配置
2. **保留现有设置** - 仅添加/修改用户请求的内容
3. **验证 JSON 语法**，避免破坏编辑器配置

## 修改设置

### 步骤 1: 读取当前设置

```typescript
// Read the settings file first
const settingsPath = "~/Library/Application Support/Cursor/User/settings.json";
// Use the Read tool to get current contents
```

### 步骤 2: 确定要更改的设置

常见的设置类别：
- **Editor**: `editor.fontSize`, `editor.tabSize`, `editor.wordWrap`, `editor.formatOnSave`
- **Workbench**: `workbench.colorTheme`, `workbench.iconTheme`, `workbench.sideBar.location`
- **Files**: `files.autoSave`, `files.exclude`, `files.associations`
- **Terminal**: `terminal.integrated.fontSize`, `terminal.integrated.shell.*`
- **Cursor-specific**: 以 `cursor.` 或 `aipopup.` 开头的设置

### 步骤 3: 更新设置

修改 settings.json 时：
1. 解析现有的 JSON（处理注释 - VSCode 设置支持带有注释的 JSON）
2. 添加或更新请求的设置
3. 保留所有其他现有设置
4. 格式化并写回（2 空格缩进）

### 示例：更改字体大小

如果用户说“把字体调大”：

```json
{
  "editor.fontSize": 16
}
```

### 示例：启用保存时格式化

如果用户说“保存时格式化我的代码”：

```json
{
  "editor.formatOnSave": true
}
```

### 示例：更改主题

如果用户说“使用深色主题”或“更改我的主题”：

```json
{
  "workbench.colorTheme": "Default Dark Modern"
}
```

## 重要注意事项

1. **带有注释的 JSON**：VSCode/Cursor settings.json 支持注释（`//` 和 `/* */`）。读取时请注意可能存在注释。写入时如果可能，请保留注释。

2. **可能需要重启**：某些设置立即生效，而其他设置需要重新加载窗口或重启 Cursor。如果需要重启，请告知用户。

3. **备份**：对于重大更改，可以提醒用户可以通过配置文件中的 Ctrl/Cmd+Z 撤销，或者如果已跟踪，可以通过 git 还原更改。

4. **工作区 vs 用户设置**：
   - 用户设置（此 Skill 涵盖）：全局应用于所有项目
   - 工作区设置 (`.vscode/settings.json`)：仅应用于当前项目

## 常见用户请求 → 设置

| 用户请求 | 设置 |
|--------------|---------|
| "bigger/smaller font" | `editor.fontSize` |
| "change tab size" | `editor.tabSize` |
| "format on save" | `editor.formatOnSave` |
| "word wrap" | `editor.wordWrap` |
| "change theme" | `workbench.colorTheme` |
| "hide minimap" | `editor.minimap.enabled` |
| "auto save" | `files.autoSave` |
| "line numbers" | `editor.lineNumbers` |
| "bracket matching" | `editor.bracketPairColorization.enabled` |
| "cursor style" | `editor.cursorStyle` |
| "smooth scrolling" | `editor.smoothScrolling` |

## 工作流

1. 读取 `~/Library/Application Support/Cursor/User/settings.json` (或对应平台的路径)
2. 解析 JSON 内容
3. 添加/修改请求的设置
4. 将更新后的 JSON 写回文件
5. 告知用户设置已更改，以及是否需要重新加载

