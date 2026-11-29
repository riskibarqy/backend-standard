# Configuration and common SDK

## Configuration contract

Load configuration in the composition root in ascending priority from verified defaults, one environment-specific file, and explicit environment overrides. If a process supports operational flags, document which fields they override. Bind only documented environment variables. Validate names, types, durations, bounds, and feature dependencies before startup. A missing secret or an invalid configuration for a required component MUST fail startup with a safe error.

Use a typed snapshot for the running process. Treat configuration changes as a new deployment by default. A reloadable feature needs an explicit reload contract with validation and atomic replacement of its configuration. Credentials come from the deployment environment or a secret provider. Report the active feature set and configuration version without emitting secrets or full connection strings.

| Section | Settings |
| --- | --- |
| `application` | Service name, environment, process role, release version, and commit. |
| `http` | Public and probe listener address, timeouts, and limits. |
| `database` | Enablement, connection secret name, timeouts, and pool budgets. |
| `messaging` | Enablement, broker endpoints, producer and consumer options, and bounded retry policy. |
| `observability` | Logs, traces, runtime and process metrics, private pprof, and optional Pyroscope. |
| `lifecycle` | Startup, shutdown, drain, dependency cleanup, and telemetry flush budgets. |
| `documentation` | Swagger on or off, path, and authentication policy. |

See the [reference configuration](../examples/operations/application.yaml) for durations and private profiling defaults.

## SDK responsibility

The SDK supplies infrastructure that apps reuse. Services still own their business policies, ports, input and output types, transaction scope, events, and authorization decisions.

| Capability | Expected integration |
| --- | --- |
| Configuration, lifecycle, health | Typed configuration and registered components with startup, readiness, stop intake, drain, cleanup, and flush hooks where applicable. |
| Observability | Structured logger, trace propagation, service and runtime metrics, redaction, private pprof, and optional continuous profiling and error-reporting adapters. |
| PostgreSQL | Pool and timeout configuration, transaction orchestration and driver-level error translation for repository adapters. |
| Kafka | Producer delivery results, consumer flow control and acknowledgment hooks, and standard envelope and header handling. |
| Reliability | Opt-in outbox relay, inbox and request idempotency primitives, retry and timeout helpers, and job and lease primitives under their defined failure contracts. |
| Redis and external clients | Opt-in connections, cache facilities, and bounded client calls. |

Enabling a component MUST make its configuration, dependencies, health policy, and shutdown behavior explicit. The SDK MAY offer convenience constructors for standard combinations. Constructor side effects and goroutine ownership belong to an explicit start or run operation. Keep language-specific types inside adapters so the service-level contracts can be implemented consistently in Go, Rust, Java, and PHP.

Release SDKs using Semantic Versioning and publish changes and upgrade instructions. Use documented stable interfaces with compatible releases. For Go modules, adopt the appropriate import-path suffix for module major versions starting at `v2`. [Semantic Versioning](https://semver.org/spec/v2.0.0.html), [Go module major versions](https://go.dev/doc/modules/major-version).
