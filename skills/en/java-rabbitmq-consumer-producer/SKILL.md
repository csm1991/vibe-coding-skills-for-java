---
name: java-rabbitmq-consumer-producer
description: Java RabbitMQ Producer/Consumer development standards. Use when user mentions "RabbitMQ/message queue/add queue/add consumer/add producer/@RabbitListener/RabbitTemplate/exchange/routing key". Includes Queue/Exchange/Constant definition, JSON serialization, context/traceId propagation, consumer exception alerting, and code structure constraints.
---

# Java RabbitMQ Standards: Producer / Consumer

## Project Key Mechanisms (Must Understand and Follow)

> "E.g." below indicates common practice; subject to your project status, but goals remain: Consistent serialization, Traceable context, No swallowed exceptions.

1. **Unified Serialization**
   - E.g.: Configure `RabbitTemplate` with `Jackson2JsonMessageConverter` (supports JavaTime).
   - Message body (`*Msg`) needs to be JSON serializable stable structure (field changes must be compatible).
2. **UserContext + traceId Propagation**
   - If project has context propagation mechanism (e.g., write header when producing, restore to `UserContextHolder` and `MDC.traceId` when consuming):
     - **Forbidden** to manually clear context in business code (leave it to framework/Advice).
3. **Consumer Exception Alerting**
   - If project has Listener exception alerting (e.g., WeChat Work/DingTalk/Email): Do not "swallow exception without logging".
   - If catching exception, at least `log.error` and clarify whether to continue/interrupt.

## Constants and Topology Definition (Queue / Exchange / Route)

- Queue Name/Exchange Name/Routing Key recommended to converge to one Constant Class (e.g., `RabbitMqConstants`), avoid hardcoded strings scattered everywhere.
- Definition Location Priority (Adjust per your engineering split):
  1. Common Capability: In `common-*` / Public module (e.g., public RabbitMQ auto-config / exchange/binding definition).
  2. Service Private: In service module's `...common.rabbitmq` (e.g., declaring Queue Bean in `RabbitConfig`).
- Suggested order when adding Queue/Exchange/Binding:
  - Add constant first
  - Then add `Queue/Exchange/Binding` definition
  - Then add/modify Consumer/Producer

## Consumer Standards

1. Class Structure
   - `@Component`
   - `@RabbitListener(queues = RabbitMqConstants.XXX_QUEUE)`
   - Method signature recommended: `public void onMessage(@Payload XxxMsg msg)`
2. Business Structure
   - Consumer **Only Does**: Logging + Calling Service (Do not write complex business, transaction, DB operation details in Consumer).
   - Important logs recommended to include: Message unique ID (taskNo etc.), key business parameters (desensitized), current traceId (if project injected).
3. Reliability (Recommended)
   - Idempotent as possible: Repeated delivery of same message should not cause duplicate side effects.
   - Long-running processing: Prioritize pushing down to Service and handle segmentation/timeout control.

## Producer Standards

- Uniformly use `RabbitTemplate` to send messages.
- If project has user/trace related header auto-injection: Do not manually duplicate setting.
- Ensure current thread has correct context (e.g., from Web request or explicitly set context) before sending message.

## DTO (Message Body) Standards

- Message body class name ends with `Msg`, placed in `...vo.msg`.
- Follow "backward compatibility" when modifying message body fields:
  - Prefer adding optional fields
  - Avoid deleting/renaming fields

