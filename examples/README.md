# Reference examples

The ordering example shows the same create-order operation in the Go use case, an HTTP contract, a CloudEvent, and PostgreSQL schemas. The examples are small components for the standard. The integrated application and SDK follow the [roadmap](../ROADMAP.md).

| Example | Use |
| --- | --- |
| [Go module](go/go.mod) and [linter](go/.golangci.yml) | Run the service unit tests and copy the lint configuration after updating the module paths. |
| [OpenAPI](contracts/openapi.yaml) | Open in Swagger UI or validate it as OpenAPI 3.1. |
| [AsyncAPI](contracts/asyncapi.yaml) and [event JSON](contracts/order-created.json) | Inspect the Kafka topic, key, envelope, and order data. |
| [SQL migrations](migrations) | Apply in order to a fresh PostgreSQL database. Tables are grouped by feature so a real service can adopt the ones it uses. |
| [Application config](operations/application.yaml) and [resource values](operations/kubernetes-values.yaml) | Use as a reference for the Go template's configuration and Kubernetes chart. |
| [GitHub Actions workflow](../.github/workflows/check-go-example.yml) | Run the Go reference checks whenever the repository changes. |

From the repository root, run these checks with Go and `golangci-lint` v2.6.2 installed.

```bash
cd examples/go
go test ./...
go test -race ./...
golangci-lint config verify
golangci-lint run
```

From the repository root, apply or roll back the sample schema with a disposable PostgreSQL database selected by `DATABASE_URL`. In production, follow the [rollout and recovery procedure](../standards/persistence.md#rollout-and-recovery).

```bash
migrate -path examples/migrations -database "$DATABASE_URL" up
migrate -path examples/migrations -database "$DATABASE_URL" down 3
```

The simulated Go transaction commits its pending writes together. Its service tests exercise validation and dependency failure behavior. The SQL constraints and messaging failure guarantees belong to the PostgreSQL and broker adapters when they are implemented.

The application configuration's database and tracing settings read `DATABASE_URL` and `OTEL_EXPORTER_OTLP_ENDPOINT` from the environment. The Kubernetes values are inputs for the future chart. They define the starting CPU and memory budgets, probes, and termination grace.
