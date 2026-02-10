---
name: java-job-xxl
description: Java Scheduled Job (XXL-Job) development standards. Use when user mentions "add/modify job/scheduled task/XXL-Job/@XxlJob/task scheduling/compensation task/scan task". Includes @XxlJob syntax, logging, idempotency and error handling, traceId propagation conventions.
---

# Java Job Standards: XXL-Job

## Core Goals

- Observable: Clear logs, traceable key metrics
- Retryable: Task idempotency, failures locatable, compensable
- Clear Layering: Job only schedules/orchestrates, business logic strictly down to Service/Domain

## Hard Standards for Adding/Modifying Jobs

1. **Use `@XxlJob` (Instead of exposing HTTP interface to run tasks)**
   - Job class uses `@Component`
   - Job method uses `@XxlJob("handlerName")`
2. **Must Output Key Execution Information**
   - Use `XxlJobHelper.log` (or project agreed logging method) to record: Start/End, processed count, key branches, exception summary.
3. **Idempotency and Retryability**
   - Tasks should be as idempotent as possible (repeated execution does not cause dirty data or duplicate side effects).
   - Single failure should not cause batch failure (unless task semantics require "all or nothing").
4. **Exception Handling**
   - For each record in loop processing: Catch exception, log it, continue to next record.
   - If XXL needs to determine failure: Throw exception or set failure log at end of method based on failure conditions (per business requirements).
5. **Dependency Injection**
   - Prefer injecting interfaces (`I*Service`), avoid forced casting to implementation classes inside Job.
   - If existing interface lacks capability and requires calling implementation class method: Prioritize moving capability up to interface or extracting to independent component before injecting.
6. **traceId/Context**
   - If project has aspect/interceptor to automatically fill `traceId` / MDC: **Do not manually clear/overwrite this mechanism**; pass through per project convention.

## Forbidden Items

- Forbidden to directly expose as `@RestController` in Job to provide "test run task interface" (if temporary debug is needed, must be in controlled environment/controlled permission/controlled profile, and cleaned up before merge).

## Self-Check List

- [ ] Used `@Component + @XxlJob("...")`?
- [ ] Output key logs (start/end/count/exception)?
- [ ] Has idempotency/repeat execution safety?
- [ ] Avoided casting implementation class to implementation (if helpless, has capability been extracted)?
- [ ] Followed project traceId/context mechanism (no breaking MDC)?
