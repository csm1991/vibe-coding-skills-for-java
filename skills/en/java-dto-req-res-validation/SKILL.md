---
name: java-dto-req-res-validation
description: Java backend DTO standards (Req/Res/Msg) and parameter validation standards. Use when user mentions "add/modify Req, Res, DTO, VO, input parameter, output parameter, parameter validation, @Valid, @NotNull/@NotBlank, pagination input". Includes package path, naming suffixes, documentation annotations, and Bean Validation conventions.
---

# Java DTO Standards: Req / Res / Msg + Parameter Validation

## Package Path and Naming (Hard Rules)

- **Input DTO**: `...vo.req.*Req`
- **Output DTO**: `...vo.res.*Res`
- **Message DTO** (MQ, etc.): `...vo.msg.*Msg`
- Class names must end with `Req/Res/Msg` (e.g., `ConfigUpdateReq`, `PermissionInfoRes`, `ImportTaskMsg`).

> Package path subject to your project reality; key is to keep "same type grouped + consistent suffixes" for search and collaboration.

## Lombok/Documentation Annotations (Recommended but Strongly Suggested)

- Use Lombok:
  - Simple DTO: `@Data`
  - Need chaining/builder: `@Builder` (according to module status)
- Documentation Annotations (consistent with existing API docs):
  - Swagger 2: `@ApiModel/@ApiModelProperty`
  - OpenAPI 3: `@Schema`

## Bean Validation Conventions (Hard Rules)

1. **Req Fields Must Declare Validation Annotations per Business Constraints**
   - String: `@NotBlank(message = "xxx cannot be empty")`
   - Number/ID: `@NotNull(message = "xxx cannot be null")`
   - Collection: `@NotEmpty` / `@Size`
2. **Controller Input Must Trigger Validation**
   - JSON body: `(@Valid @RequestBody XxxReq req)`
   - This ensures global exception handling can uniformly return parameter errors.

## Pagination Input (Follow Project Status)

- If interface API needs pagination: Req inherits project's unified pagination input base class (e.g., `PageReq` / `PageRequest`), and follows project default value conventions.

## Field Evolution Rules (For "Modify DTO" Scenarios)

- Prefer **adding fields** (backward compatible).
- Avoid **deleting/renaming fields** (will break frontend and historical calls).
- If destructive change is necessary: Use new interface/new DTO (e.g., add version suffix or new interface path) only after user explicitly agrees.

