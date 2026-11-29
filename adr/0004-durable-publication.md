# 0004 · Durable publication and replay

**Status** · Proposed

## Context

Business data and a broker use separate failure domains. A producer or consumer can crash after committing to one system while the outcome in the other remains uncertain.

## Decision

For durable publication after a database mutation, store the event intent beside the mutation in a local transaction. Deliver through an at-least-once relay. Protect transactional consumer effects with a durable inbox identity and acknowledge only after commit.

## Alternatives and consequences

Direct broker publication after a commit is simple and can lose an event during a process crash. Publishing within an open database transaction still leaves a cross-system commit gap. An outbox adds writes, relay operations, cleanup, and potential delivery delay. It retains durable intent for recovery. Use synchronous operations when the caller needs a single local effect and there is no event consumer. See [reliable messaging](../patterns/reliable-messaging.md).
