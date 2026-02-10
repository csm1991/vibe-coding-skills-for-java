---
name: mysql-mcp-db-check
description: Enforce MySQL schema/data precheck via the MCP server `user-mysql-mcp-server` before writing any SQL, Mapper/Repository, migration, DDL/DML, or giving DB execution instructions. Use when tasks involve tables/fields/indexes/constraints, data validation, SQL optimization, data migration, reporting definitions, or confirming permission/field meaning.
---

# MySQL MCP 数据库前置校验

## 适用范围（何时自动启用）

只要用户请求或改动涉及数据库（包含但不限于）：
- 表结构/字段/索引/约束/外键/默认值/可空性
- SQL 编写、优化、执行指令、数据修复
- Mapper/Repository/MyBatis 相关实现
- 迁移脚本（DDL/DML）、初始化数据
- 报表口径（字段含义、聚合口径、过滤条件）
- 权限/字段含义确认（需要确认字段真实存在及含义）

## 核心硬规则（必须遵守）

- **先查再写**：在写任何 SQL、Mapper、Repository、Migration、DDL/DML 或给出“可执行指令”之前，必须先用 MySQL MCP 查到**真实结构**与**关键样例数据/受影响范围**。
- **以查询结果为准**：不允许凭猜测、旧文档、历史 SQL 推断字段名/类型/是否可空/默认值/索引/约束。
- **必须用指定 MCP**：必须使用 MCP 服务器 **`user-mysql-mcp-server`** 查询结构/数据。
- **每次调用前先读 schema**：调用 `user-mysql-mcp-server` 的任意工具前，必须先读取其 tool schema/descriptor（避免参数不匹配）。
- **MCP 不可用就停止猜结构**：若无法连接/无权限/未配置，必须停止继续推断；改为向用户索要必要信息（见“不可用兜底”）。

## 标准工作流（照做）

### 1) 明确对象与环境

在开始前，先在脑中/输出里明确：
- 目标库/环境（dev/test/prod 等）
- 涉及的表名（必要时包含 schema）
- 可能涉及的关键字段/索引/约束（先列“待确认”即可）

### 2) 读取 MCP 工具 schema（强制）

每次准备调用 `user-mysql-mcp-server` 前：
- 先在本地读取该 MCP 的 tool descriptor（JSON），位置通常在 **Cursor 项目目录**下，例如（Windows）：
  - `%USERPROFILE%\.cursor\projects\<cursor-project-id>\mcps\user-mysql-mcp-server\tools\`
- **先读后用**：根据 descriptor 里的参数名/必填项组织调用参数，禁止凭记忆调用。

> 注：`<cursor-project-id>` 与实际路径会随机器/项目变化；原则是找到 `mcps/user-mysql-mcp-server/tools/` 下的工具描述文件即可。

### 3) 最小查询集（按需，优先顺序）

至少完成以下之一来确认结构（优先 `SHOW CREATE TABLE`）：
- `SHOW CREATE TABLE <table>;` 或 `DESCRIBE <table>;`

建议补充（按需）：
- **样例数据**：`SELECT * FROM <table> LIMIT 5;`
- **影响范围**：对可能修改/迁移的数据，先 `SELECT COUNT(*) ...`，必要时再抽样 `LIMIT 20`
- **索引**：`SHOW INDEX FROM <table>;`
- **外键/约束**：优先从 `SHOW CREATE TABLE` 获取；必要时查询 `information_schema`

> 注意：若数据敏感，样例查询应只取必要列，且避免把敏感值原样输出（脱敏/省略）。

### 4) 产出实现/指令时的“引用要求”

在最终回答或实现中，必须显式引用已查询到的信息：
- 表名
- 关键字段名 + 类型（必要时可空性/默认值）
- 关键索引/唯一约束（如与查询/更新性能或唯一性相关）

允许用简短摘录（不要粘贴过长的 `SHOW CREATE TABLE` 全量输出），但必须能支撑你给出的 SQL/代码结论。

## MCP 不可用兜底（必须执行）

当 `user-mysql-mcp-server` 无法访问（连接失败/无权限/未配置）时：
- **立即停止**编写/给出任何依赖表结构的 SQL、Mapper、Migration 或执行指令
- 改为向用户索要以下之一（任选其一即可开始）：
  - 目标表的 `SHOW CREATE TABLE <table>` 输出
  - 或 `DESCRIBE <table>` 输出 + `SHOW INDEX FROM <table>` 输出
  - 并补充：环境信息、涉及表名、关键样例数据（可脱敏）

## 输出模板（建议）

回答数据库相关问题时，按以下结构组织：
- **已验证的表结构**：`<table>`（字段：`a` <type>，`b` <type>…；索引：…）
- **已验证的样例/范围**：`COUNT(*)=...` / 抽样条件与结果摘要
- **结论/实现**：SQL / 代码 / 迁移方案（明确依赖哪些已验证字段/索引）
- **风险与回滚**（如涉及数据变更）：影响范围、回滚思路

## 示例（简短）

当用户要求“给某表加字段并回填数据”时：
1. 先用 `user-mysql-mcp-server` 查 `SHOW CREATE TABLE` + `SHOW INDEX`
2. 再 `SELECT COUNT(*)` 确认待回填范围
3. 在输出中引用字段类型/可空性/默认值后，才给出 DDL/DML 与执行顺序

