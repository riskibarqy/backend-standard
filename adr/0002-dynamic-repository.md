# 0002 · Repository adapters and typed criteria

**Status** · Proposed

## Context

Implementations need configurable repository adapters and some use cases need runtime filter or sort selection. Both choices must preserve ownership, tenant scope, and predictable queries.

## Decision

Select the repository implementation during composition. Give use cases narrow ports and typed criteria. Build queries inside the selected adapter with bound values and allowlisted sort and filter fields. Keep a transaction's participants on one underlying transaction.

## Alternatives and consequences

A generic repository or caller-supplied query vocabulary reduces method count and makes permissions and query cost harder to reason about. Separate methods for every filter combination make simple list operations cumbersome. Typed criteria let a use case combine supported filters while the adapter retains control over SQL. Each adapter must preserve the documented semantics and availability guarantees. See [persistence](../standards/persistence.md).
