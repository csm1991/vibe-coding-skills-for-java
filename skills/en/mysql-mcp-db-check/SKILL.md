---
name: mysql-mcp-db-check
description: Enforce MySQL schema/data precheck via the MCP server `user-mysql-mcp-server` before writing any SQL, Mapper/Repository, migration, DDL/DML, or giving DB execution instructions. Use when tasks involve tables/fields/indexes/constraints, data validation, SQL optimization, data migration, reporting definitions, or confirming permission/field meaning.
---

# MySQL MCP Database Precheck

## Scope (When to Automatically Enable)

Whenever user request or modification involves database (including but not limited to):
- Table structure/Fields/Indexes/Constraints/Foreign keys/Default values/Nullability
- SQL writing, Optimization, Execution instructions, Data repair
- Mapper/Repository/MyBatis related implementation
- Migration scripts (DDL/DML), Data initialization
- Report logic (Field meaning, Aggregation logic, Filter conditions)
- Permission/Field meaning confirmation (Need to confirm field actually exists and its meaning)

## Core Hard Rules (Must Follow)

- **Query Before Write**: Before writing any SQL, Mapper, Repository, Migration, DDL/DML, or giving "executable instructions", must first use MySQL MCP to query **real structure** and **key sample data/impact scope**.
- **Result is Truth**: Do not infer field name/type/nullability/default value/index/constraint from guess, old docs, or historical SQL.
- **Must Use Specified MCP**: Must use MCP server **`user-mysql-mcp-server`** to query structure/data.
- **Read Schema Before Call**: Before using any tool of `user-mysql-mcp-server`, must read its tool schema/descriptor (avoid parameter mismatch).
- **Stop Guessing if MCP Unavailable**: If unable to connect/no permission/not configured, must stop inferring; instead ask user for necessary information (see "Fallback when Unavailable").

## Standard Workflow (Follow Exactly)

### 1) Clarify Object and Environment

Before starting, clarity in mind/output:
- Target DB/Environment (dev/test/prod etc.)
- Involved Table Names (contain schema if necessary)
- Possibly involved Key Fields/Indexes/Constraints (list as "to be confirmed" first)

### 2) Read MCP Tool Schema (Mandatory)

Before every call to `user-mysql-mcp-server`:
- Read the tool descriptor (JSON) of that MCP locally first, usually under **Cursor project directory**, for example (Windows):
  - `%USERPROFILE%\.cursor\projects\<cursor-project-id>\mcps\user-mysql-mcp-server\tools\`
- **Read First Use Later**: Organize call parameters according to parameter names/required fields in descriptor, forbidden to call from memory.

> Note: `<cursor-project-id>` and actual path vary by machine/project; principle is to find tool description file under `mcps/user-mysql-mcp-server/tools/`.

### 3) Minimal Query Set (On Demand, Priority Order)

At least complete one of the following to confirm structure (Prefer `SHOW CREATE TABLE`):
- `SHOW CREATE TABLE <table>;` or `DESCRIBE <table>;`

Supplement recommended (On Demand):
- **Sample Data**: `SELECT * FROM <table> LIMIT 5;`
- **Impact Scope**: For potential modification/migration data, `SELECT COUNT(*) ...` first, sample `LIMIT 20` if necessary.
- **Index**: `SHOW INDEX FROM <table>;`
- **Foreign Key/Constraint**: Prefer from `SHOW CREATE TABLE`; query `information_schema` if necessary.

> Note: If data is sensitive, sample query should only take necessary columns, and avoid outputting sensitive values raw (desensitize/omit).

### 4) "Reference Requirement" When Producing Implementation/Instruction

In final answer or implementation, must explicitly reference queried information:
- Table Name
- Key Field Name + Type (Nullability/Default Value if necessary)
- Key Index/Unique Constraint (e.g., related to query/update performance or uniqueness)

Allow using short excerpt (do not paste overly long `SHOW CREATE TABLE` full output), but must support the SQL/code conclusion you give.

## Fallback when MCP Unavailable (Must Execute)

When `user-mysql-mcp-server` is inaccessible (connection failed/no permission/not configured):
- **Immediately Stop** writing/giving any SQL, Mapper, Migration or execution instruction dependent on table structure.
- Instead ask user for one of the following (any one is fine to start):
  - Target table's `SHOW CREATE TABLE <table>` output
  - Or `DESCRIBE <table>` output + `SHOW INDEX FROM <table>` output
  - And supplement: Environment info, Involved table names, Key sample data (desensitized)

## Output Template (Recommended)

When answering database related questions, organize by:
- **Verified Table Structure**: `<table>` (Field: `a` <type>, `b` <type>...; Index: ...)
- **Verified Sample/Scope**: `COUNT(*)=...` / Sampling condition and result summary
- **Conclusion/Implementation**: SQL / Code / Migration Plan (Explicitly rely on verified fields/indexes)
- **Risk and Rollback** (If data change involved): Impact scope, Rollback idea

## Example (Short)

When user asks "add field to a table and backfill data":
1. First use `user-mysql-mcp-server` to query `SHOW CREATE TABLE` + `SHOW INDEX`
2. Then `SELECT COUNT(*)` to confirm backfill scope
3. Only after referencing field type/nullability/default value in output, give DDL/DML and execution order

