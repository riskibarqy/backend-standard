# Engineering

## Application unit tests

Applications MUST keep unit tests at the service or use-case layer. Tests SHOULD be small, deterministic, and organized around business outcomes. Use an in-memory fake where the service calls an external port. Cover the main success path, important validation and authorization failures, and recoverable dependency errors. Include concurrency cases at this layer when duplicate work or shared state affects the business outcome.

For Go, put `*_test.go` beside the use case, use the standard `testing` package, and use table-driven tests when cases share setup. Run `go test ./...` and `go test -race ./...`. Both commands run the same application unit tests. Coverage MAY be reported for review. The baseline has no coverage threshold. Contract validation, migration checks, and rollout smoke checks are delivery checks. Shared SDK adapters SHOULD separately verify their database, broker, and concurrency guarantees with real dependencies.

## Naming

| Item | Rule | Example |
| --- | --- | --- |
| Repository | kebab-case | `backend-sdk-go` |
| Go package | short, lowercase | `repository` |
| Go filename | lower snake case | `create_order.go` |
| Go identifiers | idiomatic capitalization and initialisms | `GetByID`, `orderID` |
| SQL table and column | plural snake case tables, snake case columns | `orders`, `created_at` |
| JSON fields | snake case, with the protocol's field names for envelopes | `order_id`, `specversion` |
| Environment variable | upper snake case | `DATABASE_URL` |
| HTTP resource | plural kebab case | `/api/v1/merchant-balances` |
| Event and default Kafka topic | dot-separated domain, entity, fact, and major version | `ordering.order.created.v1` |
| Machine error code | upper snake case | `ORDER_NOT_FOUND` |
| Permission | resource and action separated by a colon | `orders:create` |
| Job kind | lower snake case | `reconcile_orders` |

## Coding

- Use explicit dependency construction. Keep process-wide state limited to immutable data or process facilities with a documented owner.
- Pass context at the entry to context-aware operations and propagate deadlines through adapter calls. Account for every spawned goroutine and asynchronous task.
- Preserve error causes through wrapping. Map domain errors to stable boundary codes and log unexpected errors with context at the handling boundary.
- Parameterize SQL, bound work and allocation based on untrusted inputs, and keep framework types at the edges. Represent money with decimal arithmetic or integer minor units plus currency. Store instants in UTC.
- Keep comments focused on intent, invariants, or operational trade-offs.

## Go linting

Go applications MUST commit a `golangci-lint` v2 configuration and run it in CI. The [reference configuration](../examples/go/.golangci.yml) runs `gofmt` and `goimports` and checks error handling, static analysis, cleanup, context propagation, and inward dependency rules. When copying it, align the `depguard` allowlist with the new module path. Keep driver and transport packages out of the domain and use cases. Give any line-level suppression a specific linter name and a reason.

Run the same commands locally and in CI from the Go module root.

```bash
golangci-lint config verify
golangci-lint run
go test ./...
go test -race ./...
```

Pin a linter release compatible with the project's Go toolchain. The example pins the version used to validate this bundle. Release pipelines add dependency, secret, and container scanning where applicable. [golangci-lint v2 configuration](https://golangci-lint.run/docs/configuration/file/).
