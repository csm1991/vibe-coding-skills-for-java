---
name: java-rabbitmq-consumer-producer
description: Java RabbitMQ 生产/消费开发规范。使用场景：用户提到“RabbitMQ/消息队列/新增队列/新增 consumer/新增 producer/@RabbitListener/RabbitTemplate/交换机/路由键”。包含队列/交换机/常量定义、JSON 序列化、上下文/traceId 透传、消费者异常告警与代码结构约束。
---

# Java RabbitMQ 规范：Producer / Consumer

## 项目关键机制（必须理解并遵守）

> 下面用“例如”表示常见做法；以你项目现状为准，但目标不变：序列化一致、上下文可追踪、异常不吞。

1. **序列化统一**
   - 例如：给 `RabbitTemplate` 配置 `Jackson2JsonMessageConverter`（支持 JavaTime）。
   - 消息体（`*Msg`）需要是可 JSON 序列化的稳定结构（字段变更要兼容）。
2. **UserContext + traceId 透传**
   - 若项目有上下文透传机制（例如生产时写 header、消费时还原到 `UserContextHolder` 与 `MDC.traceId`）：
     - **禁止**在业务代码里自行清理上下文（交给框架/Advice）。
3. **消费者异常告警**
   - 若项目有 Listener 异常告警（例如企业微信/钉钉/邮件）：不要“吞异常且不记录日志”。
   - 如果捕获异常，至少要 `log.error` 并明确是否需要继续/中断。

## 常量与拓扑定义（队列/交换机/路由）

- 队列名/交换机名/路由键建议统一收敛到一个常量类（例如 `RabbitMqConstants`），避免硬编码字符串散落各处。
- 定义位置优先级（按你的工程拆分调整）：
  1. 通用能力：放在 `common-*` / 公共模块（例如公共 RabbitMQ auto-config / exchange/binding 定义）。
  2. 服务私有：放在服务模块内的 `...common.rabbitmq`（例如 `RabbitConfig` 里声明 Queue Bean）。
- 新增队列/交换机/绑定时建议顺序：
  - 先新增常量
  - 再新增 `Queue/Exchange/Binding` 定义
  - 再新增/修改 Consumer/Producer

## Consumer（消费端）规范

1. 类结构
   - `@Component`
   - `@RabbitListener(queues = RabbitMqConstants.XXX_QUEUE)`
   - 方法签名建议：`public void onMessage(@Payload XxxMsg msg)`
2. 业务结构
   - Consumer **只做**：日志 + 调用 Service（不在 Consumer 写复杂业务、事务、数据库操作细节）。
   - 重要日志建议包含：消息唯一标识（taskNo 等）、关键业务参数（可脱敏）、当前 traceId（若项目已注入）。
3. 可靠性（建议）
   - 尽量幂等：同一消息重复投递不应导致重复副作用。
   - 长耗时处理：优先下沉到 Service 并做好分段/超时控制。

## Producer（生产端）规范

- 统一用 `RabbitTemplate` 发送消息。
- 若项目已有 user/trace 相关 header 自动注入：不要手工重复设置。
- 发送消息前确保当前线程已有正确的上下文（例如来自 Web 请求或显式设置的上下文）。

## DTO（消息体）规范

- 消息体类名以 `Msg` 结尾，放在 `...vo.msg`。
- 修改消息体字段时遵循“向后兼容”：
  - 优先新增可选字段
  - 避免删除/重命名字段

