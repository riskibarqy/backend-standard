# 0005 · Engineering and operations baseline

**Status** · Requirements confirmed in the available discussion. Implementation defaults proposed.

## Context

The baseline needs simple application tests, SQL migrations that sort numerically, discoverable API documentation, graceful process shutdown, and direct access to RAM diagnostics.

## Decision

Use service-level application unit tests only. Version SQL migrations with Unix epoch seconds. Use Swagger UI and include a graceful shutdown lifecycle. Provide Go runtime and process memory metrics and private built-in pprof. Make Pyroscope optional for continuous profiles.

## Alternatives and consequences

Tests against every application layer increase suite setup and maintenance. Service-level unit tests cover application behavior while build and deployment checks cover contracts, migrations, and wiring. Unix seconds work across toolchains and require a collision check. Continuous profiles retain historical evidence and require a backend, so the basic RAM workflow uses runtime metrics and private pprof. See [engineering](../standards/engineering.md), [persistence](../standards/persistence.md), and [operations](../standards/operations.md).
