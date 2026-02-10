---
name: java-rocketmq-consumer-producer
description: Java RocketMQ 生产/消费开发规范。使用场景：用户提到“RocketMQ/消息队列/新增 topic/tag/producer/consumer/重试/死信/顺序消息/延迟消息”。包含 Topic/Tag/Group/常量收敛、序列化、上下文/traceId 透传、消费者异常处理与代码结构约束。
---

# Java RocketMQ 规范：Producer / Consumer

## 项目关键机制（必须理解并遵守）

> 说明：RocketMQ 的具体接入方式（Spring Cloud Stream / rocketmq-spring / 原生 client）以项目现状为准；但目标必须一致：**序列化一致、上下文可追踪、异常不吞、可重试可观测**。

1. **序列化统一**
   - Producer/Consumer 必须使用项目统一的序列化方案（JSON/自定义二进制等，按项目现状）。
   - 消息体（建议 `*Msg`）必须是稳定结构，字段变更遵循“向后兼容”（优先新增可选字段，避免删除/重命名）。
2. **UserContext + traceId 透传**
   - 若项目有上下文透传机制（例如 Producer 写入 message properties / headers：用户信息与 `x-trace-id`；Consumer 还原到 `UserContextHolder` 与 `MDC.traceId`）：
     - **禁止**在业务代码里自行清理上下文（交给框架/Advice/Interceptor）。
3. **消费异常处理与告警**
   - **禁止**“吞异常且不记录日志”。
   - 需要捕获异常时，至少 `log.error` 并明确：是否需要重试、是否需要投递 DLQ、是否跳过。

## 常量与拓扑定义（Topic / Tag / Group / Key）

- Topic、Tag、Consumer Group、业务 key、属性名（如 `x-trace-id`）等 **必须收敛到常量类**（避免硬编码字符串散落各处）。
- 建议常量划分：
  - `RocketMqTopics`：topic 名
  - `RocketMqTags`：tag
  - `RocketMqGroups`：consumer group
  - `RocketMqProps`：property/header key（如 `x-trace-id`）

新增 topic/tag/订阅关系时建议顺序：
- 先新增常量
- 再新增配置（topic 创建、ACL、顺序/延迟等策略，按项目现状）
- 再新增/修改 Producer/Consumer

## Consumer（消费端）规范

1. 类结构（按项目现状二选一）
   - `@Component` + `@RocketMQMessageListener(topic = ..., consumerGroup = ..., selectorExpression = tag)`（rocketmq-spring）
   - 或 Spring Cloud Stream 的 `@Bean Consumer<Msg>`（按项目约定）
2. 业务结构
   - Consumer **只做**：关键日志 + 调用 Service（不在 Consumer 写复杂业务、事务、数据库操作细节）。
   - 重要日志建议包含：消息唯一标识（bizId/taskNo 等）、topic/tag、消息 key、重试次数（如果可获取）、traceId（若项目已注入）。
3. 可靠性（建议但强烈推荐）
   - 尽量幂等：同一消息重复投递不应导致重复副作用（以业务唯一键做幂等）。
   - 顺序消息：明确使用一致的 sharding key（按业务需要），避免破坏同 key 顺序。
   - 延迟消息：不要在业务代码里手写魔法数字；延迟等级/策略应配置化或常量化。

## Producer（生产端）规范

- 统一使用项目封装的 Producer（如 `RocketMQTemplate` 或二次封装发送组件）。
- 若项目已有 user/trace 自动注入：不要手工重复设置；否则在统一封装层处理（不要分散在业务代码里）。
- 发送消息时建议：
  - 设置业务 key（便于排障与幂等）
  - 需要 tag/selector 的按常量引用
  - 记录必要日志（topic/tag/key/bizId/traceId）

## DTO（消息体）规范

- 消息体类名建议以 `Msg` 结尾，放在 `...vo.msg`。
- 字段演进遵循“向后兼容”：
  - 优先新增可选字段
  - 避免删除/重命名字段

