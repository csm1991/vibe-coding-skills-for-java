---
name: codegen-standards
description: Enforce code generation conventions. Use when generating or editing code, especially Java. Prevent fully-qualified class/method references in code and require imports (including static imports) instead. Also enforces no inner classes and no unnecessary private helper methods.
---

# Code Generation Standards

## Applicable Scenarios (When to Use)

Enable when you need me to **generate/modify code**, especially Java code (this also applies to other languages with a "import first, then reference" habit).

## Core Rules

### 1) Ban Fully Qualified Class Names (FQCN)

#### Scope (Prevention of Misunderstanding)

The restriction on "Fully Qualified Class Names (FQCN)" here applies **not only to `java.*`**, but to **any package name**, for example:
- JDK/Javax/Jakarta: `java.*` / `javax.*` / `jakarta.*`
- Common Third-party: `org.*` (Spring, Apache, MyBatis...)
- Business Code: `com.*` (e.g., `com.yourorg.*`)

When generating/modifying Java code, it is **forbidden** to write:
- `java.util.Arrays.asList(...)`
- `java.util.Collections.emptyList()`
- And any direct call in the form of `FullPackageName.ClassName/MethodName` (including `org.*`, `com.*`, etc.)

Must be changed to:
- **Normal import** followed by `ClassName.Method(...)`
- Or **static import** followed by `Method(...)` directly (only when it improves readability and introduces no ambiguity)

### 2) Total Ban on Inner Classes/Anonymous Classes/Local Classes (Mandatory)

#### Scope

When generating/modifying any business code (especially Controller, Service, Manager, Strategy, Job, Consumer/Producer):
- **No Member Inner Classes** (including `static`/non-`static` nested classes)
- **No Local Classes** (`class Xxx {}` inside a method)
- **No Anonymous Classes** (`new Interface() { ... }`)

#### Unified Alternatives (Mandatory)

- When a "helper implementation/callback/argument holder class" is needed: **Extract to a top-level class**, create a new file (in the same package or a reasonable sub-package), and use it via dependency injection/composition.
- When a simple callback is needed: Prefer **lambda** (if language/scenario permits and no complex state is introduced), otherwise extract to a top-level class as well.

> Goal: Prevent AI from stuffing implementations into inner classes to "save files", leading to poor readability, difficulty in testing, difficulty in reuse, and potential serialization/proxy issues.

### 3) Default Ban on New Private Helper Methods; Prefer Reuse/Push Down (Mandatory)

#### Key Points

- When generating/modifying code, **do not** write a bunch of `private` methods just to organize code.
- Before adding any `private` helper method, **perform a full project search** to confirm if similar functionality already exists (even if input/output parameters differ slightly, prefer reuse and adaptation).
- If similar capability exists in the project: **Must reuse** (adapt parameters/complete boundaries if necessary, but do not duplicate logic).
- If similar capability does not exist in the project: **Forbidden** to write it as a `private` method of the current class first; must be attached to a suitable `tool/util/service` (create if not exists) and called by the current class.

#### Only Conditions Allowing New Private Methods (Must Meet All)

- **Only applicable to current class**: Strongly depends on current class members/state/context; invalid if left current class.
- **No encapsulation value**: Extracting to `tool/util/service` would not be reused elsewhere, and semantics only belong to the current class's single flow.
- **Confirmed non-reusable by search**: No directly reusable or lightly adaptable method/class validation in the project.

> This rule is to avoid massive "similar private versions" in the project, leading to behavior divergence, difficulty in maintenance, and formatted repair.

## Implementation Steps (Follow These)

1. **Write imports first**: Identify types/static methods/constants to be used, put them in the import area
2. **Write business code**: Only class names/method names appear in the code, no full package names
3. **Avoid ambiguity**: If static import causes name conflict/readability drop, revert to normal import (or keep `ClassName.Method`)
4. **Check inner classes**: Confirm no inner class/anonymous class/local class is introduced in this addition/modification; if needed, create a top-level class file instead
5. **Check private methods**: Confirm no "reusable/push down-able" private methods are added; if added, must meet the strong condition of "only applicable to current class and no encapsulation value"

## Examples

```java
// ❌ BAD: Fully Qualified Class Name (FQCN)
List<String> xs = java.util.Arrays.asList("a", "b");
List<String> ys = java.util.Collections.emptyList();
Object mapper = com.fasterxml.jackson.databind.json.JsonMapper.builder().build();

// ✅ GOOD: Normal import
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.json.JsonMapper;

List<String> xs2 = Arrays.asList("a", "b");
List<String> ys2 = Collections.emptyList();
ObjectMapper mapper2 = JsonMapper.builder().build();

// ✅ GOOD: static import (static methods/constants)
import static java.util.Arrays.asList;
import static java.util.Collections.emptyList;

List<String> xs3 = asList("a", "b");
List<String> ys3 = emptyList();
```

## Output Self-Check List

- [ ] No full package name prefix calls like `com.xxx.` / `org.xxx.` / `jakarta.xxx.` / `java.util.` appear in the code
- [ ] Required types/static methods are introduced via `import` / `import static`
- [ ] static import does not cause ambiguity or reduce readability (otherwise revert to normal import)
- [ ] No inner classes/anonymous classes/local classes in the code (especially in business classes like Controller/Service)
- [ ] No "reusable/push down-able" private methods added; if added, meet the strong condition of "only applicable to current class and no encapsulation value"

