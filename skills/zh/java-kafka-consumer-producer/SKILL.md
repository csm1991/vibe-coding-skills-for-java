---
name: java-kafka-consumer-producer
description: Java Kafka 生产/消费开发规范。使用场景：用户提到“Kafka/消息队列/新增 topic/producer/consumer/@KafkaListener/重试/死信/延迟/消息堆积”。包含 Topic/Group/常量收敛、序列化、上下文/traceId 透传、消费者异常处理与代码结构约束。
---

# Java Kafka 规范：Producer / Consumer

## 项目关键机制（必须理解并遵守）

> 说明：Kafka 的具体配置（序列化器、拦截器、错误处理器、重试策略）以项目现状为准；但目标必须一致：**序列化一致、上下文可追踪、异常不吞、可重试可观测**。

1. **序列化统一**
   - Producer/Consumer 必须使用项目统一的序列化方案（JSON/Avro/Protobuf 之一，按项目现状）。
   - 消息体（建议 `*Msg`）必须是稳定结构，字段变更遵循“向后兼容”（优先新增可选字段，避免删除/重命名）。
2. **UserContext + traceId 透传**
   - 若项目有上下文透传机制（例如 Producer 写入 Kafka headers：用户信息与 `x-trace-id`；Consumer 还原到 `UserContextHolder` 与 `MDC.traceId`）：
     - **禁止**在业务代码里自行清理上下文（交给框架/Advice/Interceptor）。
3. **消费异常处理与告警**
   - **禁止**“吞异常且不记录日志”。
   - 若项目配置了全局错误处理器/告警：Consumer 不要绕开它（例如 catch 后什么都不做）。
   - 需要捕获异常时，至少 `log.error` 并明确：是否需要重试、是否投递到 DLT（死信 Topic）、是否跳过。

## 常量与拓扑定义（Topic / Group / Key）

- Topic 名称、Consumer Group、Header key、业务 key 等 **必须收敛到常量类**（避免硬编码字符串散落各处）。
- 建议常量划分：
  - `KafkaTopics`：topic 名
  - `KafkaGroups`：group id
  - `KafkaHeaders`：header key（如 `x-trace-id`）

新增 topic/订阅关系时建议顺序：
- 先新增常量
- 再新增配置（如 topic 创建/ACL/分区副本策略，按项目现状）
- 再新增/修改 Producer/Consumer

## Consumer（消费端）规范

1. 类结构
   - `@Component`
   - `@KafkaListener(topics = KafkaTopics.XXX, groupId = KafkaGroups.XXX)`（或按项目配置统一由 `containerFactory`/配置中心注入）
   - 方法签名建议只接收“反序列化后的消息体”与必要的 metadata（不要把大量业务逻辑塞在 Listener 中）
2. 业务结构
   - Consumer **只做**：关键日志 + 调用 Service（不在 Consumer 写复杂业务、事务、数据库操作细节）。
   - 重要日志建议包含：消息唯一标识（bizId/taskNo 等）、关键业务参数（可脱敏）、topic/partition/offset（便于排障）、traceId（若项目已注入）。
3. 可靠性（建议但强烈推荐）
   - 尽量幂等：同一消息重复投递不应导致重复副作用（以业务唯一键做幂等）。
   - 明确 ack/commit 策略（手动 ack/自动提交）与重试语义（按项目现状，不要“猜”）。

## Producer（生产端）规范

- 统一使用项目封装的 Producer（如 `KafkaTemplate` 或二次封装的发送组件）。
- 若项目已有 user/trace header 自动注入：不要手工重复设置；否则在统一封装层处理（不要分散在业务代码里）。
- 发送消息时建议：
  - 设置合理的 key（确保同 key 有序，按业务需要）
  - 记录必要日志（topic、key、bizId、traceId）

## DTO（消息体）规范

- 消息体类名建议以 `Msg` 结尾，放在 `...vo.msg`。
- 字段演进遵循“向后兼容”：
  - 优先新增可选字段
  - 避免删除/重命名字段

