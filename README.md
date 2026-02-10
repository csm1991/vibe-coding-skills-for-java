## What is this?

This repository is a reusable template of **AI coding standards (skills) + trigger gates (rules)**.

- **Skills**: scenario-specific guidance stored as `skills/**/SKILL.md`
- **Rules**: a small “must-read gate” in `rules/*.mdc` that forces the AI to load the right skill(s) before writing code / SQL / commands

The content is **not dependent on Cursor** to read or use. If you do use Cursor, you can map it into Cursor’s `.cursor/` structure.

> 中文版请看：[`README.zh-CN.md`](./README.zh-CN.md)

## Why this design (practical benefits)

The goal is not “write more rules”. The goal is to split standards into **on-demand skills**, and keep **rules minimal but enforceable**, so you get both better quality and lower context/token cost.

### 1) On-demand skills reduce token/context waste

- **Problem**: putting everything into always-on rules (or fixed context) causes:
  - Most conversations carry irrelevant standards → **wasted tokens**
  - Rules keep growing → **permanently occupies context budget**, squeezing out real code/requirements
- **Approach**: split standards into multiple `skills/**/SKILL.md` and load only what matches the scenario
- **Result**: the AI reads only the relevant standard at the right time, staying focused and more consistent

### 2) Rules as gates prevent “forgot to load the skill”

- **Problem**: relying on the AI to “remember” to load skills leads to **lazy loading / missed loading**, especially when requirements stack up.
- **Approach**: put **few but critical** triggers into `rules/skill-rule.mdc` (new API / change API / DTO validation / MQ / Job / SQL / codegen standards, etc.), and enforce:
  - **If a trigger matches, read the skill before writing any code/SQL/commands**
  - **If multiple triggers match, read all of them** (with a recommended order)
- **Result**: standards execution becomes a workflow constraint, which greatly reduces drift from missed loading.

### 3) Evolvable, reviewable, shareable

- **Evolvable**: add a new scenario by adding one skill + one trigger, instead of bloating a single mega rule.
- **Reviewable**: `SKILL.md` is plain text, easy to code review and iterate.
- **Shareable/portable**: the template avoids company-specific bindings; you only replace placeholders and triggers.

## Design principles (recommended)

- **Keep rules short**: rules should only decide “when to load which skill”
- **Keep skills concrete**: explain how-to, forbidden patterns, structure constraints, and a self-checklist
- **Split first, then codify**: if a scenario frequently goes wrong, add a new skill instead of expanding a monolith

## How to use (recommended)

1. Copy `rules/` and `skills/` into your project (they are just Markdown/config files).
2. Customize for your project:
   - Update triggers in `rules/skill-rule.mdc`
   - Replace placeholders in skills (e.g., `com.yourorg.*`, response types, module structure)
3. When a request hits a trigger, the AI should read the corresponding `SKILL.md` **before** writing code/SQL/commands (depends on your AI/IDE’s rule loading mechanism).

### If you use Cursor (optional)

You can map the directory structure to Cursor conventions:

- `rules/` → `.cursor/rules/`
- `skills/` → `.cursor/skills/`

Or use the one-click install scripts: see `cursor-install/README.md`.

## Repository structure

- `rules/`
  - `zh/skill-rule.mdc`: Gate rules (Chinese)
  - `en/skill-rule.mdc`: Gate rules (English)
- `skills/`
  - `zh/**/*.md`: Scenario skills (Chinese)
  - `en/**/*.md`: Scenario skills (English)

## Notes

- This template intentionally avoids machine-absolute paths and company-specific bindings; replace placeholders (e.g., `com.yourorg.*`) with your project conventions.

## Disclaimer and Customization Advice

- **Template Only**: The coding standards (skills) provided here are examples and may not match your project's specific requirements. You should ask AI to help you modify these skills to fit your actual project situation.
- **MySQL MCP Tool**: This project uses a custom `mysql-mcp` service for safe multi-datasource access to improve "Vibe Coding" efficiency. **If you do not have a similar tool, please DO NOT reference or use the `mysql-mcp-db-check` skill**, as it relies on specific infrastructure.
