---
name: java-rocketmq-consumer-producer
description: Java RocketMQ Producer/Consumer development standards. Use when user mentions "RocketMQ/message queue/add topic/tag/producer/consumer/retry/dead letter/ordered message/delayed message". Includes Topic/Tag/Group/Constant convergence, serialization, context/traceId propagation, consumer exception handling, and code structure constraints.
---

# Java RocketMQ Standards: Producer / Consumer

## Project Key Mechanisms (Must Understand and Follow)

> Note: RocketMQ specific integration (Spring Cloud Stream / rocketmq-spring / native client) subject to project status; but goals must be consistent: **Unified serialization, Traceable context, No swallowed exceptions, Retryable and Observable**.

1. **Unified Serialization**
   - Producer/Consumer must use project unified serialization scheme (JSON/Custom binary etc., per project status).
   - Message body (suggest `*Msg`) must be stable structure, field changes follow "backward compatibility" (prefer adding optional fields, avoid deleting/renaming).
2. **UserContext + traceId Propagation**
   - If project has context propagation mechanism (e.g., Producer writes message properties / headers: user info and `x-trace-id`; Consumer restores to `UserContextHolder` and `MDC.traceId`):
     - **Forbidden** to manually clear context in business code (leave it to framework/Advice/Interceptor).
3. **Consumption Exception Handling and Alerting**
   - **Forbidden** to "swallow exception without logging".
   - When catching exception, at least `log.error` and clarify: whether to retry, whether to send to DLQ, whether to skip.

## Constants and Topology Definition (Topic / Tag / Group / Key)

- Topic, Tag, Consumer Group, Business key, Property name (e.g., `x-trace-id`) etc. **Must converge to Constant Class** (Avoid hardcoded strings scattered everywhere).
- Suggested constant division:
  - `RocketMqTopics`: topic names
  - `RocketMqTags`: tags
  - `RocketMqGroups`: consumer groups
  - `RocketMqProps`: property/header keys (e.g., `x-trace-id`)

Suggested order when adding topic/tag/subscription:
- Add constant first
- Then add configuration (topic creation, ACL, order/delay strategies, per project status)
- Then add/modify Producer/Consumer

## Consumer Standards

1. Class Structure (Choose one per project status)
   - `@Component` + `@RocketMQMessageListener(topic = ..., consumerGroup = ..., selectorExpression = tag)` (rocketmq-spring)
   - Or Spring Cloud Stream's `@Bean Consumer<Msg>` (per project convention)
2. Business Structure
   - Consumer **Only Does**: Key logging + Calling Service (Do not write complex business, transaction, DB operation details in Consumer).
   - Important logs recommended to include: Message unique ID (bizId/taskNo etc.), topic/tag, message key, retry count (if available), traceId (if project injected).
3. Reliability (Recommended but Highly Suggested)
   - Idempotent as possible: Repeated delivery of same message should not cause duplicate side effects (use business unique key for idempotency).
   - Ordered Message: Explicitly use consistent sharding key (per business need), avoid breaking order of same key.
   - Delayed Message: Do not handwrite magic numbers in business code; delay level/strategy should be configurable or constant.

## Producer Standards

- Uniformly use project encapsulated Producer (e.g., `RocketMQTemplate` or secondary encapsulated sender component).
- If project has user/trace auto-jection: Do not manually duplicate setting; otherwise handle in unified encapsulation layer (do not scatter in business code).
- When sending message, recommended:
  - Set business key (for troubleshooting and idempotency)
  - Reference constants if tag/selector needed
  - Record necessary logs (topic/tag/key/bizId/traceId)

## DTO (Message Body) Standards

- Message body class name recommended to end with `Msg`, placed in `...vo.msg`.
- Field evolution follows "backward compatibility":
  - Prefer adding optional fields
  - Avoid deleting/renaming fields

