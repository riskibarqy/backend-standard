# 0001 · Onion architecture

**Status** · Proposed layout and enforcement

## Context

The same business behavior should be reachable through HTTP, Kafka, or a job. Go is the first implementation, and later language profiles need comparable boundaries.

## Decision

Keep business logic in the domain and service. Define outbound ports in the service and wire concrete adapters in the composition root. Enforce inward imports with a Go lint rule. Begin with one application module and extract deployment units when a role requires independent scaling or release behavior.

## Alternatives and consequences

Framework-granted database and request objects in the service simplify the first route and increase coupling to the transport and store. Ports introduce mapping and interface code while allowing service-level tests with small fakes and interchangeable adapters. Keep one port per relevant responsibility and let interfaces grow with actual use cases. See [application architecture](../ARCHITECTURE.md).
