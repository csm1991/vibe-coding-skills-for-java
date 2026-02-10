---
name: java-utils-reuse-first
description: "Reuse first, then add" standard before writing class-internal utility methods/helper methods. Requires full project search for reusable implementations to avoid duplicate development; Common utility methods must be pushed down to utility classes (or suitable tool/service), if relevant domain utility class does not exist, it must be created.
---

# Java Utility Methods: Reuse First, Then Add (Project-wide De-duplication)

## Hard Rules (Must Follow)

1. **Before writing any "class-internal utility/private helper method", must perform full project search for reusable implementation**
   - Goal: Avoid duplicate development, avoid inconsistent behavior caused by multi-version implementations.
2. **If method has universality, forbidden to stay in business class**
   - "Universality" means: Can be reused by multiple classes/modules, and does not depend on the state of a specific business object.
   - Common methods must be written into **Utility Class** or suitable `tool/service`.
3. **If related domain utility class (or tool/service) does not exist, must create new one**
   - Cannot stuff common logic into current business class just because "no place to put it".
4. **After migrating/encapsulating to utility class, do not retain "pushed down to/migrated to" placeholder comments in original location**
   - Directly delete original method and change call site to call utility class.
   - Avoid leaving noise comments like `// xxx has been pushed down to XxxUtil` (git blame and reading experience are both worse).
5. **Default ban on adding private helper methods for "convenience"**
   - As long as this private method is "essentially a reusable capability", it must be pushed down to suitable `tool`/`util`/`service` (see judgment and placement rules below).
   - Cannot duplicate a private method just because "input/output parameters differ slightly"; should prioritize reusing existing implementation (adapter parameters/lightweight encapsulation if necessary, but encapsulation should also be placed in suitable class).

## Concrete Execution Steps (Must Complete Before Writing Code)

### Step 1: Clarify "Method Semantics" and Extract Keywords

- Describe what the method does in 1 sentence (input/output/key boundary conditions).
- Extract 3~5 keywords (e.g., `date`, `format`, `percent`, `round`, `mask`, `md5`, `copyProperties`, `expression`, etc.).

### Step 2: Full Project Search (Mandatory)

Search in order from "Exact to Broad":

1. **Search by Keyword/Method Name**
   - Search `methodName`, core keywords, exception text (e.g., `"xxx cannot be empty"`).
2. **Search by Domain Package Path**
   - Prioritize finding similar implementations in your project's `*.common`, `*.utils`, `common-*` modules.
   - Example: `com.yourorg.common`, `com.yourorg.*.utils` (replace per your project reality).
3. **Search by Similar Code Pattern**
   - If it is collection processing/date processing/amount processing/expression parsing/permission judgment/desensitization/import/export etc., search related key classes and call sites.

> Only when "no reusable implementation exists in project" is confirmed, allow adding new.

### Step 2.5: Strong Constraints on Adding Private Methods (Mandatory)

Adding private methods is **only allowed when all conditions are met**:
- **Only applicable to current class**: Logic strongly depends on internal state/context of current class, invalid if left current class.
- **No encapsulation value**: Even if extracted to `tool/util/service`, it would not be reused elsewhere, and semantics are too tailored to current class's single flow.
- **Full project search completed**: Confirmed no existing method can be directly reused/lightly adapted.

If above conditions not met, then:
- **Forbidden** to generate private method in current class
- Must attach capability to suitable `tool`/`util`/`service` (create if not exists), then call by current class

### Step 3: Determine "Stay in Class" or "Must Push Down"

Use this judgment:

- **Must Push Down to Utility Class/tool/service** (Meet any one):
  - Does not depend on member variables/state of current class
  - Will be used by at least 2 callers in future (or naturally common: string/date/collection/validation/desensitization/conversion etc.)
  - No strong binding with a business flow (not "exclusive step of an interface/task")
- **Can Stay in Class (private)**:
  - Only serves one business flow of current class
  - Strongly depends on internal state or specific context of that class
  - Extraction is only to reduce duplicate code, but business semantics still belong only to that class

### Step 4: Choose Placement Location and Naming (Mandatory for Common Methods)

Priority (High to Low):

1. **Extend Existing Domain Utility Class Nearby**
   - E.g., logic belongs to a domain: Prioritize placing in existing `*Util/*Utils` or `*Tool` class under that domain package.
2. **Cross-domain Common Capability in Common Module**
   - Place in your `common-*` module (or `com.yourorg.common.utils` public package path, per project status).
3. **Create New Domain Utility Class if Not Exists**
   - Create `XxxUtil`/`XxxUtils`/`XxxTool` (keep project naming style consistent), and place under most semantic package.

Utility Class Basic Requirements:

- Utility class should be **Stateless** (`static` methods mainly).
- No business layer dependencies (avoid util reverse depending on service/mapper).
- Method names and input/output naming clear, boundary conditions explicit (null, empty collection, illegal value).

## Self-Check List (Before Commit)

- [ ] Did I perform full project search and confirm no reusable implementation exists?
- [ ] Did I avoid "copy paste change a few lines" duplicate implementation?
- [ ] Does this method have universality? If yes, has it been pushed down to utility class/tool/service?
- [ ] If no corresponding domain utility class/tool/service exists, has it been created and placed in correct location?
- [ ] Is utility class stateless, no business dependency, reusable?
- [ ] Did I avoid adding "reusable" private methods? If added, met strong condition of "only applicable to current class and no encapsulation value"?

