---
name: codegen-standards
description: 强制执行代码生成规范。在生成或编辑代码（尤其是 Java）时使用。防止在代码中使用完整的包名引用，要求使用 import（包括静态 import）。同时强制禁止使用内部类和不必要的 private 辅助方法。
---

# 代码生成规范

## 适用场景（何时使用）

当你要我**生成/修改代码**时启用，尤其是 Java 代码（也可类推到其他语言的“先 import 再引用”习惯）。

## 核心规则

### 1) 禁止完整包名点调用（FQCN）

#### 适用范围（防误解）

这里的“完整包名点调用（FQCN）”限制 **不只针对 `java.*`**，而是 **任何包名** 都禁止，例如：
- JDK/Javax/Jakarta：`java.*` / `javax.*` / `jakarta.*`
- 常见三方：`org.*`（Spring、Apache、MyBatis…）
- 业务代码：`com.*`（例如 `com.yourorg.*`）

生成/修改 Java 代码时，**禁止**写：
- `java.util.Arrays.asList(...)`
- `java.util.Collections.emptyList()`
- 以及任何 `完整包名.类名/方法名` 形式的直接调用（包含 `org.*`、`com.*` 等）

必须改为：
- **普通 import** 后再使用 `类名.方法(...)`
- 或 **static import** 后直接使用 `方法(...)`（仅当它能提升可读性且不引入歧义）

### 2) 全面禁止内部类/匿名类/局部类（强制）

#### 适用范围

当生成/修改任何业务代码（尤其是 Controller、Service、Manager、Strategy、Job、Consumer/Producer）时：
- **禁止成员内部类**（含 `static`/非 `static` 的 nested class）
- **禁止局部类**（方法内 `class Xxx {}`）
- **禁止匿名类**（`new Interface() { ... }`）

#### 统一替代方案（必须）

- 需要一个“辅助实现/回调/参数承载类”时：**抽成顶级类**，单独新建文件（同包或合理子包），并通过依赖注入/组合来使用。
- 需要简单回调时：优先 **lambda**（若语言/场景允许且不引入复杂状态），否则同样抽顶级类。

> 目标：避免 AI 为了“省文件”把实现塞进内部类，导致可读性差、难测试、难复用、以及潜在序列化/代理问题。

### 3) 默认禁止新增 private 辅助方法；优先复用/下沉（强制）

#### 规则要点

- 生成/修改代码时，**不要为了组织代码**就随手写一堆 `private` 方法。
- 在新增任何 `private` 辅助方法之前，必须先做**全项目检索**，确认是否已有类似功能（即便入参出参有轻微差异，也应优先复用并做适配）。
- 若项目中已存在类似能力：**必须复用**（必要时做参数适配/补齐边界，但不要复制一份逻辑）。
- 若项目中不存在类似能力：**禁止**把它先写成当前类的 `private` 方法；必须挂靠到合适的 `tool/util/service`（不存在就新建），由当前类调用。

#### 唯一允许新增 private 方法的条件（必须全部满足）

- **只适用于当前类**：强依赖当前类成员/状态/上下文；离开当前类就不成立。
- **没有任何封装价值**：抽到 `tool/util/service` 也不会在其它地方复用，且语义仅属于当前类单一流程。
- **已检索确认不可复用**：项目内没有可直接复用或轻量适配复用的方法/类。

> 这条规则是为了避免项目里出现大量“相似 private 版本实现”，导致行为分叉、难维护、难统一修复。

## 实施步骤（照做）

1. **先写 import**：识别出会用到的类型/静态方法/常量，放到 import 区域
2. **再写业务代码**：代码中只出现类名/方法名，不出现完整包名
3. **避免歧义**：若 static import 后出现重名/可读性下降，退回普通 import（或保留 `类名.方法`）
4. **检查内部类**：确认本次新增/修改没有引入任何内部类/匿名类/局部类；若需要，创建顶级类文件替代
5. **检查 private 方法**：确认没有新增“本可复用/可下沉”的 private 方法；如需新增，必须满足“仅适用于当前类且无封装价值”的强条件

## 示例

```java
// ❌ BAD：完整包名点调用（FQCN）
List<String> xs = java.util.Arrays.asList("a", "b");
List<String> ys = java.util.Collections.emptyList();
Object mapper = com.fasterxml.jackson.databind.json.JsonMapper.builder().build();

// ✅ GOOD：普通 import
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.json.JsonMapper;

List<String> xs2 = Arrays.asList("a", "b");
List<String> ys2 = Collections.emptyList();
ObjectMapper mapper2 = JsonMapper.builder().build();

// ✅ GOOD：static import（静态方法/常量）
import static java.util.Arrays.asList;
import static java.util.Collections.emptyList;

List<String> xs3 = asList("a", "b");
List<String> ys3 = emptyList();
```

## 输出自检清单

- [ ] 代码里没有出现 `com.xxx.` / `org.xxx.` / `jakarta.xxx.` / `java.util.` 这类完整包名前缀调用
- [ ] 需要的类型/静态方法已通过 `import` / `import static` 引入
- [ ] static import 未造成歧义或降低可读性（否则改回普通 import）
- [ ] 代码中没有任何内部类/匿名类/局部类（尤其是 Controller/Service 等业务类中）
- [ ] 未新增“本可复用/可下沉”的 private 方法；如新增，满足“仅适用于当前类且无封装价值”的强条件

