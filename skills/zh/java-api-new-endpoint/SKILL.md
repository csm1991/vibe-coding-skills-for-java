---
name: java-api-new-endpoint
description: 为 Spring Boot / Java 后端新增 REST 接口(Controller/Service/DTO)的开发规范与步骤。使用场景：用户提到“新增接口/新建接口/新增 Controller/新增 API endpoint/新增后端接口”。包含统一返回、Req/Res 命名、@Valid 参数校验、分层约束与 Swagger 注解约定。
---

# Java API 新增接口规范（Controller + Service + DTO）

## 适用范围

- 新增 Spring Boot（或类似栈）的 REST 接口：新增 `Controller`、新增 `Req/Res` DTO、对接 `Service`。

## 核心硬性规范（必须遵守）

1. **统一返回**
   - 若项目有统一返回包装（例如 `UnifiedResult<T>` / `Result<T>` / `ApiResponse<T>`），Controller 必须统一使用。
   - 导出/下载类接口可返回 `void` 并直接写 `HttpServletResponse`（按项目惯例）。
2. **DTO 命名**
   - **入参**：统一以 `Req` 结尾，放在 `...vo.req`（或你们项目约定的 req 包）；
   - **出参**：统一以 `Res` 结尾，放在 `...vo.res`；
   - **消息体**（如 MQ）：统一以 `Msg` 结尾，放在 `...vo.msg`。
3. **参数校验**
   - 凡是 `@RequestBody` 入参 DTO，Controller 形参必须加 `@Valid @RequestBody`（以确保全局参数校验生效）。
4. **分层边界**
   - Controller 层只做 **参数接收/组装/调用 Service/返回结果**。
   - **禁止**在 Controller 里写数据库查询/更新、复杂循环处理、事务、策略选择等业务逻辑。
   - 业务校验/权限校验/事务边界放在 Service（或 domain/service/component）中。
5. **异常处理方式**
   - 参数校验失败由全局异常处理统一返回（如 `MethodArgumentNotValidException`）。
   - 业务异常使用项目约定的业务异常（例如 `BusinessException`）抛出，由全局异常处理转换成统一返回。
6. **URL 设计与风格**
   - 优先延续项目现有风格与 REST 约定（不要“另起炉灶”）。
   - 类级别用 `@RequestMapping("/api/<module>")`（或按项目惯例）。

## Controller 编写约定（建议）

- 建议包含 Swagger/OpenAPI 注解（以项目现状为准）：
  - 类上：`@Tag` / `@Api`
  - 方法上：`@Operation` / `@ApiOperation`
- 常见参数形态：
  - JSON body：`public Result<XxxRes> foo(@Valid @RequestBody XxxReq req)`
  - 文件上传/混合参数：按项目现状使用 `@RequestPart` / `@RequestParam`，并声明 `consumes = MULTIPART_FORM_DATA`

## 新增接口的推荐落地步骤

1. **确定放置位置（按你项目结构调整）**
   - Controller：`<service-module>/src/main/java/<basePackage>/<domain>/controller/*Controller.java`
   - DTO：
     - 入参：`<service-module>/src/main/java/<basePackage>/<domain>/vo/req/*Req.java`
     - 出参：`<service-module>/src/main/java/<basePackage>/<domain>/vo/res/*Res.java`
2. **先写 DTO（Req/Res）**
   - Req：按业务约束加 Bean Validation（如 `@NotNull/@NotBlank`），并按项目要求加文档注解（Swagger/OpenAPI）。
   - 若需要分页：继承项目统一分页入参基类（例如 `PageReq` / `PageRequest`），按项目现状为准。
3. **再写 Service**
   - Controller 优先注入 Service 接口（避免依赖实现类），并把业务逻辑下沉到 Service。
4. **最后写 Controller**
   - 按“核心硬性规范”落地：`@Valid`、统一返回、无业务逻辑。

