# Backend Architecture Standard v1.0

Specification draft for backend services and the templates that generate them. The core rules apply across languages. Go is the first reference profile, with PostgreSQL, Redis, Kafka, and OpenTelemetry available where the service needs them.

## Start here

| Topic | Document |
| --- | --- |
| Design principles and adoption | [Principles](PRINCIPLES.md) |
| Application layout, ports, and adapters | [Architecture](ARCHITECTURE.md) |
| Unit tests, naming, and linters | [Engineering](standards/engineering.md) |
| Database access and Unix-second migrations | [Persistence](standards/persistence.md) |
| Authentication, tenant isolation, secrets, and auditing | [Security](standards/security.md) |
| CI, release, deployment, and rollback | [Delivery](standards/delivery.md) |
| Health, telemetry, and RAM troubleshooting | [Operations](standards/operations.md) |
| HTTP contracts and Swagger UI | [HTTP API](specifications/http-api.md) |
| Kafka events and schema evolution | [Events](specifications/events.md) |
| Configuration and SDK interfaces | [Configuration and SDK](specifications/configuration-and-sdk.md) |
| Startup and graceful shutdown | [Lifecycle](specifications/lifecycle.md) |
| Transactional outbox, inbox, retries, and replay | [Reliable messaging](patterns/reliable-messaging.md) |
| Duplicate requests and concurrent submissions | [Idempotency](patterns/idempotency.md) |
| Workers, scheduled jobs, and distributed leases | [Workers and leases](patterns/workers-and-leases.md) |
| Cache behavior and failure handling | [Caching and resilience](patterns/caching-and-resilience.md) |
| Rationale behind architecture choices | [Architecture decisions](adr/README.md) |
| Go code, lint, contracts, SQL, and configuration | [Reference examples](examples/README.md) |
| Instructions for coding agents | [AGENTS.md](AGENTS.md) |
| Implementation order and exit criteria | [Roadmap](ROADMAP.md) |

## Requirement levels

| Term | Meaning |
| --- | --- |
| **MUST** | Required for conformance when the rule applies. |
| **MUST NOT** | Prohibited for conformance when the rule applies. |
| **SHOULD** | Expected unless the service records why an exception works in its context. |
| **MAY** | Optional. |

The documents name feature-specific conditions. For example, a service that changes local data and emits an event follows the outbox rules. A service without messaging has no Kafka or outbox dependency.

## Decision status

| Origin | Decisions |
| --- | --- |
| Confirmed in the source discussion | Simple application unit tests at the service or use-case layer only, plain SQL migrations with Unix epoch filenames, Swagger for HTTP documentation, straightforward Go RAM diagnostics, and graceful shutdown. |
| Design delegated in the source discussion | Naming, lint configuration, API and event versioning, CI/CD, and operational configuration. The draft specifies concrete defaults. |
| Proposed runtime defaults | The exact package layout, repository and SDK interfaces, HTTP error schema, cloud event metadata, infrastructure schemas, and reliability policies. The [ADRs](adr/README.md) record the main trade-offs. Earlier discussion details that could not be verified are represented by these proposals. |

## Service conformance

- Document the enabled features, the external contracts, and any exceptions that apply to the service.
- Enforce the inward dependency rules and run formatting, lint, and the service-level unit tests in CI.
- Validate applicable contracts, migration ordering, and configuration as build checks. Publish migration and rollout instructions with the release.
- At deployment, verify health and graceful drain for each process role. Operators must be able to see memory use and release identity for a running instance.

The [roadmap](ROADMAP.md) defines the SDK, template, and reference-application work.
