---
name: java-api-new-endpoint
description: Development standards and steps for adding new REST endpoints (Controller/Service/DTO) for Spring Boot / Java backend. Use when user mentions "add endpoint/create interface/add Controller/new API endpoint/add backend interface". Includes unified response, Req/Res naming, @Valid parameter validation, layering constraints, and Swagger annotation conventions.
---

# Java API New Endpoint Standards (Controller + Service + DTO)

## Scope

- Adding REST interfaces for Spring Boot (or similar stack): Adding `Controller`, adding `Req/Res` DTOs, connecting to `Service`.

## Core Hard Rules (Must Follow)

1. **Unified Response**
   - If the project has a unified response wrapper (e.g., `UnifiedResult<T>` / `Result<T>` / `ApiResponse<T>`), the Controller must use it consistently.
   - Export/Download interfaces can return `void` and write directly to `HttpServletResponse` (follow project convention).
2. **DTO Naming**
   - **Input**: Must end with `Req`, placed in `...vo.req` (or the project's agreed req package);
   - **Output**: Must end with `Res`, placed in `...vo.res`;
   - **Message Body** (e.g., MQ): Must end with `Msg`, placed in `...vo.msg`.
3. **Parameter Validation**
   - For all `@RequestBody` input DTOs, Controller parameters must include `@Valid @RequestBody` (to ensure global parameter validation is effective).
4. **Layering Boundaries**
   - **Controller layer**: Only does **parameter receiving/assembly/calling Service/returning results**.
   - **Forbidden**: Writing database queries/updates, complex loop processing, transactions, strategy selection, etc., in the Controller.
   - Business validation/permission checks/transaction boundaries belong in Service (or domain/service/component).
5. **Exception Handling**
   - Parameter validation failures are returned uniformly by global exception handling (e.g., `MethodArgumentNotValidException`).
   - Business exceptions should be thrown using the project's agreed business exception (e.g., `BusinessException`), and converted to unified response by global exception handling.
6. **URL Design and Style**
   - Prefer continuing the project's existing style and REST conventions (do not "invent your own wheel").
   - Use `@RequestMapping("/api/<module>")` on the class level (or follow project convention).

## Controller Coding Conventions (Recommended)

- Recommended to include Swagger/OpenAPI annotations (subject to project status):
  - Class: `@Tag` / `@Api`
  - Method: `@Operation` / `@ApiOperation`
- Common Parameter Forms:
  - JSON body: `public Result<XxxRes> foo(@Valid @RequestBody XxxReq req)`
  - File upload/Mixed parameters: Use `@RequestPart` / `@RequestParam` according to project status, and declare `consumes = MULTIPART_FORM_DATA`

## Recommended Steps for Adding Endpoints

1. **Determine Location (Adjust according to your project structure)**
   - Controller: `<service-module>/src/main/java/<basePackage>/<domain>/controller/*Controller.java`
   - DTO:
     - Input: `<service-module>/src/main/java/<basePackage>/<domain>/vo/req/*Req.java`
     - Output: `<service-module>/src/main/java/<basePackage>/<domain>/vo/res/*Res.java`
2. **Write DTO First (Req/Res)**
   - Req: Add Bean Validation according to business constraints (e.g., `@NotNull/@NotBlank`), and add documentation annotations (Swagger/OpenAPI) according to project requirements.
   - If pagination is needed: Inherit project's unified pagination input base class (e.g., `PageReq` / `PageRequest`), subject to project status.
3. **Write Service Next**
   - Controller should prefer injecting Service interface (avoid depending on implementation class), and push business logic down to Service.
4. **Write Controller Last**
   - Implement according to "Core Hard Rules": `@Valid`, unified response, no business logic.

