## Cursor installation (optional)

This directory provides scripts to install this template’s `rules/` and `skills/` into a target project’s `.cursor/` directory:

- `rules/<lang>/` → `<target>/.cursor/rules/`
- `skills/<lang>/` → `<target>/.cursor/skills/`

By design, this repository **does not include** a `.cursor/` directory. Your target project only gets `.cursor/` when you explicitly run the install scripts.

> 中文版请看：[`../README.zh-CN.md`](../README.zh-CN.md)

## Windows (PowerShell)

Run from any directory (recommended: run from your target project root).

> If `pwsh` is not found, you likely don’t have PowerShell 7 installed. You can use the built-in `powershell` (PowerShell 5.1) and add `-ExecutionPolicy Bypass` to avoid execution policy blocks.

```powershell
# Interactive mode (Select language when prompted)
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1"

# Specify target project path (Interactive language selection)
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -TargetRoot "D:\path\to\your-project"

# Explicitly install Chinese version
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Lang "zh"

# Explicitly install English version
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Lang "en"

# Optional: backup existing .cursor/ before installing (recommended)
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Backup

# Optional: overwrite existing files
powershell -NoProfile -ExecutionPolicy Bypass -File "<path-to-this-repo>\cursor-install\install-to-cursor.ps1" -Force
```

## macOS / Linux (bash)

```bash
# Interactive mode (Select language when prompted)
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh"

# Specify target project path (Interactive language selection)
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh" "/path/to/your-project"

# Explicitly install Chinese version
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh" . zh

# Explicitly install English version
bash "<path-to-this-repo>/cursor-install/install-to-cursor.sh" /path/to/your-project en
```

## Post-install recommendations

1. Check whether your target project’s `.gitignore` ignores `.cursor/`
   - If you want to share rules/skills across the team, you may choose to commit `.cursor/` (team policy).
2. Customize for your project:
   - Triggers in `.cursor/rules/skill-rule.mdc`
   - Placeholders in skills (e.g., `com.yourorg.*`, unified response type, module layout)
