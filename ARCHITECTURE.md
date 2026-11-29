# Application architecture

The draft uses onion architecture with an explicit composition root. HTTP routes, event handlers, and scheduled or queued jobs enter through adapters. They call use cases, which operate on the domain and use ports for external work.

```mermaid
flowchart LR
  HTTP["HTTP / gRPC adapter"] --> Service["Service / use case"]
  Event["Kafka / job adapter"] --> Service
  Service --> Domain["Domain"]
  Service --> Port["Service-owned ports"]
  Repo["Repository / client adapter"] --> Port
  Repo --> Infra["PostgreSQL / Redis / Kafka / external service"]
  Root["Composition root"] -. wires .-> HTTP
  Root -. wires .-> Event
  Root -. wires .-> Service
  Root -. wires .-> Repo
```

Solid lines show calls or use of an interface. The repository or client adapter implements the port, and the composition root injects it before accepting work.

| Area | Owns | Allowed dependencies |
| --- | --- | --- |
| Domain | Entities, value objects, invariants, domain errors | Language standard library and its own domain packages. |
| Service or use case | Authorization decisions, orchestration, transaction scope, and business-facing ports | Domain, other explicitly composed use cases, and service-owned interfaces. |
| Handler and transport DTOs | Decode, validate transport shape, authenticate the caller, translate inputs and outputs | Use-case and domain types where needed for mapping, plus transport tooling. |
| Repository and other outbound adapters | SQL, broker clients, cache reads, external clients, and their data mappings | Ports and domain types, plus SDK, driver, and framework packages. |
| Composition root | Config, dependency construction, registration, lifecycle, and adapter selection | Every package it wires. |

The domain and service MUST remain free of driver clients, broker message types, transport DTOs, and framework objects. A handler MUST call a use case for business operations. Repositories MUST expose business-relevant methods or bounded, typed query criteria through service-owned ports. The service MUST keep the ability to change storage or transport adapters without changing the use-case contract.

## Go layout

```text
cmd/
  api/                       # API composition root
  worker/                    # Include when a separate worker process is useful
internal/
  domain/
  service/                   # Use cases and their ports, with colocated unit tests
  handler/
    http/v1/
    kafka/                   # Include when the service consumes events
  datatransfers/
    http/v1/
    events/v1/
  repository/
    postgres/
  integration/               # Outbound clients and cache adapters where needed
migrations/
docs/
  openapi/
  events/
```

Use the smallest layout that fits the service. The HTTP adapter and its DTOs can add another major version while sharing a use case when the business semantics still match. A worker and API may share domain, use-case, and outbound adapter packages. Each process wires only the dependencies it uses.

## Repository selection and query criteria

Define ports around use cases, for example `FindOpenOrders(ctx, tenantID, criteria)`. Criteria carry allowed filters, supported sort orders, and pagination bounds. The adapter validates resource limits, binds query values, and maps trusted sort fields to fixed SQL expressions. Concrete storage choice belongs in composition. Select a configured adapter or repository implementation once during startup and reject unsupported combinations before serving.

For a local state-changing transaction, the use case calls a transaction runner that provides transaction-scoped ports. The PostgreSQL adapter begins, commits, or rolls back on the same connection. The entity repository and its outbox and audit writers use that transaction. Set deadlines and translate driver errors at the adapter boundary. See [persistence](standards/persistence.md) and [reliable messaging](patterns/reliable-messaging.md).

## Process and module boundaries

Compose API, worker, and scheduler roles in one process when the same deployment and scaling policy fits them. Use separate entry points when a role needs different resources, permissions, or release behavior. Each role reports readiness and participates in the same [lifecycle](specifications/lifecycle.md). Prefer module interfaces within an application before establishing a network boundary.
