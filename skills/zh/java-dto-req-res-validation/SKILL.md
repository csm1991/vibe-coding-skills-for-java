---
name: java-dto-req-res-validation
description: Java 后端 DTO 规范（Req/Res/Msg）与参数校验规范。使用场景：用户提到“新增/修改 Req、Res、DTO、VO、入参、出参、参数校验、@Valid、@NotNull/@NotBlank、分页入参”。包含包路径、命名后缀、文档注解与 Bean Validation 约定。
---

# Java DTO 规范：Req / Res / Msg + 参数校验

## 包路径与命名（硬性）

- **入参 DTO**：`...vo.req.*Req`
- **出参 DTO**：`...vo.res.*Res`
- **消息 DTO**（MQ 等）：`...vo.msg.*Msg`
- 类名必须以 `Req/Res/Msg` 结尾（例如：`ConfigUpdateReq`、`PermissionInfoRes`、`ImportTaskMsg`）。

> 包路径以你项目实际为准；关键是保持“同类归位 + 后缀一致”，便于搜索与协作。

## Lombok/文档注解约定（推荐但强烈建议）

- 使用 Lombok：
  - 简单 DTO：`@Data`
  - 需要链式/构建：`@Builder`（按模块现状）
- 文档注解（与现有接口文档一致）：
  - Swagger 2：`@ApiModel/@ApiModelProperty`
  - OpenAPI 3：`@Schema`

## Bean Validation 约定（硬性）

1. **Req 字段必须按业务约束声明校验注解**
   - 字符串：`@NotBlank(message = "xxx不能为空")`
   - 数值/ID：`@NotNull(message = "xxx不能为空")`
   - 集合：`@NotEmpty` / `@Size`
2. **Controller 入参必须触发校验**
   - JSON body：`(@Valid @RequestBody XxxReq req)`
   - 这样全局异常处理才能统一返回参数错误。

## 分页入参（按项目现状）

- 如接口需要分页：Req 继承项目统一分页入参基类（例如 `PageReq` / `PageRequest`），并沿用项目默认值约定。

## 字段演进规则（用于“修改 DTO”场景）

- 优先 **新增字段**（向后兼容）。
- 避免 **删除/重命名字段**（会破坏前端与历史调用）。
- 若必须破坏性变更：仅在用户明确同意后，采用新接口/新 DTO（例如加版本后缀或新增接口路径）。

