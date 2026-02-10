## Cursor 专用安装（可选）

本目录提供脚本把本仓库的 `rules/` 与 `skills/` **安装到目标项目的** `.cursor/` 目录下：

- `rules/` → `<target>/.cursor/rules/`
- `skills/` → `<target>/.cursor/skills/`

> 说明：本仓库本体不包含 `.cursor/`，因此不会让你的项目“必须使用 Cursor”。只有当你显式运行安装脚本时，才会在目标项目下生成 `.cursor/`。

> English: see [`README.md`](./README.md)

## Windows（PowerShell）

从任意目录执行（建议以目标项目根目录为当前目录）。

> 若你运行 `pwsh` 报 “CommandNotFoundException”，说明未安装 PowerShell 7。你可以直接使用 Windows 自带的 `powershell`（PowerShell 5.1）运行，并建议加上 `-ExecutionPolicy Bypass` 避免执行策略拦截。

```powershell
# 方式 1：在目标项目根目录执行（最常用，默认安装英文版）
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1"

# 方式 2：指定目标项目路径（默认安装英文版）
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -TargetRoot "D:\path\to\your-project"

# 安装中文镜像版（zh-CN）
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Lang "zh-CN"

# 可选：安装前备份已有 .cursor（推荐）
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Backup

# 可选：重复安装/覆盖同名文件
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Force
```

> 说明：如果你已安装 PowerShell 7，也可以使用 `pwsh -NoProfile -File ...` 运行。

## macOS / Linux（bash）

```bash
# 在目标项目根目录执行（最常用，默认安装英文版）
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh"

# 或指定目标项目路径（默认安装英文版）
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh" "/path/to/your-project"

# 安装中文镜像版（zh-CN）
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh" "/path/to/your-project" --lang zh-CN
```

## 安装后建议

1. 检查目标项目的 `.gitignore` 是否忽略了 `.cursor/`
   - 如果你希望团队共享规则/skills，需要允许提交 `.cursor/`（按团队策略决定）。
2. 按项目实际情况调整：
   - `.cursor/rules/skill-rule.mdc` 的触发词
   - skills 中的占位符（例如 `com.yourorg.*`、统一返回类型等）

