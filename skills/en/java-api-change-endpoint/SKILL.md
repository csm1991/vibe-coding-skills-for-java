---
name: java-api-change-endpoint
description: Compatibility standards for modifying/refactoring existing backend APIs. Use when user mentions "modify interface/change interface/adjust interface/refactor Controller/interface integration change". Key constraints: Do not change URL and HTTP method (unless explicitly requested), keep unified response, Req/Res compatible evolution, Controller only does parameter assembly.
---

# Java API Change Endpoint Standards (Compatibility First)

## Core Principles

- **Default to not breaking frontend/callers**: Prioritize "adding capabilities without breaking existing contracts".
- **Default to not changing URL**: Unless the user explicitly requests "need to change URL/need to change route", strictly forbid complying with modifying `@RequestMapping` / `@*Mapping` paths and HTTP methods.

## Hard Rules (Must Follow)

1. **Forbid Changing URL (Default)**
   - Do not change class-level `@RequestMapping`.
   - Do not change method-level `@PostMapping/@GetMapping/...` paths.
   - Do not change `@PostMapping` to `@GetMapping` (or vice versa).
2. **Response Body Remains Unchanged**
   - Keep the project's unified return type unchanged (e.g., `UnifiedResult<T>` / `Result<T>` / `ApiResponse<T>`).
   - Export/Download interfaces keep original pattern (e.g., `void + HttpServletResponse`).
3. **Parameter Validation Not Missing**
   - If it was `@Valid @RequestBody XxxReq`, it must be retained after modification (unless user explicitly requests removing validation).
4. **Controller Does Not Carry Business Logic**
   - If extensive business logic is found in Controller during modification: Prioritize pushing logic down to Service (refactor without changing URL).
5. **DTO Compatibility Evolution**
   - **Prefer adding fields**, avoid renaming/deleting fields.
   - If field semantics or structure must be changed:
     - **Prefer adding new fields and keeping old ones**, compatible reading on server side.
     - Or add a "v2" interface (new URL), keep old interface for a period (only when user explicitly allows adding/changing routes).

## Common Scenario Handling

### Only Modifying Internal Logic (Recommended)

- Keep original Controller mapping and signature unchanged.
- Move complex logic to Service/Strategy/Domain layer, Controller only answers for parameter assembly and calling.

### Need to Adjust Input/Output Structure

- **Recommended Approach**: Add fields (Req/Res), and handle default values/compatible parsing in Service.
- **Not Recommended Approach**: Directly delete/rename fields (will break frontend/callers).

### Really Need to Change URL (Only When User Explicitly Requests)

- Implement new interface (new URL) first, then keep old interface (old URL) for compatibility/forwarding or mark as deprecated.
- Synchronously update interface documentation (mark migration suggestions in annotation description).

## Checklist (Self-check Before/After Modification)

- [ ] URL/HTTP method kept unchanged (unless user explicitly requested change)?
- [ ] Still using unified response and errors go through unified exception handling?
- [ ] `@Valid` retained and constraints on DTO still exist?
- [ ] Controller only does parameter assembly, no new business branches/DB operations introduced?
- [ ] DTO did compatible evolution (prefer adding fields)?

