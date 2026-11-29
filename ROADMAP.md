# Implementation roadmap

| Phase | Deliverable | Status and exit criterion |
| --- | --- | --- |
| 1. Architecture design | Service boundaries and operating requirements | Working design captured and mapped to the decisions in the standard. |
| 2. Architecture standard | `backend-standard` | Draft available with normative rules, ADRs, and examples. Resolve any discrepancies with earlier decisions before treating the draft as the published v1.0 policy. |
| 3. Go SDK | `backend-sdk-go` | Pending. Implement the core configuration, lifecycle, telemetry, and PostgreSQL transaction interfaces, then add separately enabled reliability adapters. Verify each adapter against its declared failure guarantees. |
| 4. Go template | `backend-template-go` | Pending. Generate a service with the layout, verified lint configuration, service-level tests, migrations, Swagger, CI, container, and RAM dashboard wiring. |
| 5. Reference application | End-to-end validation | Pending. Exercise a state change, outbox delivery and duplicate consumption, rolling deploy and rollback, graceful drain, and memory diagnosis. |
| 6. Rust | SDK and template | Pending. Port the core interfaces and run the shared contract and failure scenarios. |
| 7. Java | SDK and template | Pending. Port the core interfaces and run the shared contract and failure scenarios. |
| 8. PHP | SDK and template | Pending. Port the core interfaces and run the shared contract and failure scenarios. |

## First Go SDK milestone

1. Load and validate service configuration. Expose role-aware health and bounded lifecycle with shutdown on signals.
2. Add structured logging, tracing, service and process metrics, private pprof, and optional Pyroscope. Verify the memory signals and divide the shutdown budget among work, dependencies, and exporters.
3. Implement PostgreSQL transaction-scoped adapters. Demonstrate an order mutation with its outbox record and idempotency result in one transaction.
4. Add Kafka publishing and consumption, outbox and inbox recovery, and optional cache, worker, and scheduler integrations. Verify the failure cases listed in [reliable messaging](patterns/reliable-messaging.md) and [workers and leases](patterns/workers-and-leases.md).
