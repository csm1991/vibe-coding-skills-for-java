---
name: java-kafka-consumer-producer
description: Java Kafka Producer/Consumer development standards. Use when user mentions "Kafka/message queue/add topic/producer/consumer/@KafkaListener/retry/dead letter/delay/message lag". Includes Topic/Group/Constant convergence, serialization, context/traceId propagation, consumer exception handling, and code structure constraints.
---

# Java Kafka Standards: Producer / Consumer

## Project Key Mechanisms (Must Understand and Follow)

> Note: Kafka specific configurations (serializers, interceptors, error handlers, retry strategies) subject to project status; but goals must be consistent: **Unified serialization, Traceable context, No swallowed exceptions, Retryable and Observable**.

1. **Unified Serialization**
   - Producer/Consumer must use project unified serialization scheme (One of JSON/Avro/Protobuf, per project status).
   - Message body (suggest `*Msg`) must be stable structure, field changes follow "backward compatibility" (prefer adding optional fields, avoid deleting/renaming).
2. **UserContext + traceId Propagation**
   - If project has context propagation mechanism (e.g., Producer writes Kafka headers: user info and `x-trace-id`; Consumer restores to `UserContextHolder` and `MDC.traceId`):
     - **Forbidden** to manually clear context in business code (leave it to framework/Advice/Interceptor).
3. **Consumption Exception Handling and Alerting**
   - **Forbidden** to "swallow exception without logging".
   - If project configured global error handler/alerting: Consumer should not bypass it (e.g., catch and do nothing).
   - When catching exception, at least `log.error` and clarify: whether to retry, whether to send to DLT (Dead Letter Topic), whether to skip.

## Constants and Topology Definition (Topic / Group / Key)

- Topic Name, Consumer Group, Header key, Business key etc. **Must converge to Constant Class** (Avoid hardcoded strings scattered everywhere).
- Suggested constant division:
  - `KafkaTopics`: topic names
  - `KafkaGroups`: group ids
  - `KafkaHeaders`: header keys (e.g., `x-trace-id`)

Suggested order when adding topic/subscription:
- Add constant first
- Then add configuration (e.g., topic creation/ACL/partition replica strategy, per project status)
- Then add/modify Producer/Consumer

## Consumer Standards

1. Class Structure
   - `@Component`
   - `@KafkaListener(topics = KafkaTopics.XXX, groupId = KafkaGroups.XXX)` (or injected by `containerFactory`/config center per project config)
   - Method signature recommended to only receive "deserialized message body" and necessary metadata (do not stuff massive business logic in Listener)
2. Business Structure
   - Consumer **Only Does**: Key logging + Calling Service (Do not write complex business, transaction, DB operation details in Consumer).
   - Important logs recommended to include: Message unique ID (bizId/taskNo etc.), key business parameters (desensitized), topic/partition/offset (for troubleshooting), traceId (if project injected).
3. Reliability (Recommended but Highly Suggested)
   - Idempotent as possible: Repeated delivery of same message should not cause duplicate side effects (use business unique key for idempotency).
   - Clarify ack/commit strategy (manual ack/auto commit) and retry semantics (per project status, do not "guess").

## Producer Standards

- Uniformly use project encapsulated Producer (e.g., `KafkaTemplate` or secondary encapsulated sender component).
- If project has user/trace header auto-injection: Do not manually duplicate setting; otherwise handle in unified encapsulation layer (do not scatter in business code).
- When sending message, recommended:
  - Set reasonable key (ensure same key ordered, per business need)
  - Record necessary logs (topic, key, bizId, traceId)

## DTO (Message Body) Standards

- Message body class name recommended to end with `Msg`, placed in `...vo.msg`.
- Field evolution follows "backward compatibility":
  - Prefer adding optional fields
  - Avoid deleting/renaming fields

