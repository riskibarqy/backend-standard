# Operations, telemetry, and RAM

## Health and release identity

| Endpoint | Contract |
| --- | --- |
| `/health/live` | Returns success while the local process can serve the probe. Keep it independent of third-party availability. |
| `/health/ready` | Returns success after startup readiness, with the required role dependencies usable. Returns `503` when that role cannot safely accept work or is draining. |
| `/version` | Returns the running version and commit so an operator can correlate a change with a release. |

Expose probes on the network used by the orchestrator. Set readiness according to each role and its guarantees. For example, Kafka can be unavailable while an API safely accepts writes into a durable outbox. A worker may instead need a broker connection before it starts polling. Health probes SHOULD be cheap and bounded. [Kubernetes pod lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/).

## Telemetry

Each process MUST emit structured logs and expose or export service and resource metrics. Use OpenTelemetry for distributed context propagation and trace and metric export in the reference profile. Include service name, environment, version, and trace or correlation IDs where available. Limit metric labels to bounded values such as HTTP route template, outcome, role, and dependency. Put per-user and per-request identifiers in appropriately controlled logs or traces.

Report request rate, duration and errors, dependency latency, connection pool pressure, process uptime and restarts, CPU, and the memory signals below. Where used, report consumer lag, queue age, retry and dead-letter rate, and active workers. A separately configured error reporter such as Sentry MAY capture unexpected failures with the same redaction rules.

## RAM dashboard

Put these measures on one service dashboard with filters for environment, role, replica, and release.

| Panel | What it answers | Source |
| --- | --- | --- |
| Container working set and limit | How close is this instance to its memory budget? | Container or orchestrator metrics. Plot bytes and working-set-to-limit ratio when the limit exists. |
| Process RSS | How much memory is resident for the application process? | Process telemetry, for example OpenTelemetry `process.memory.usage` where the host integration provides comparable RSS. |
| Go heap objects and runtime memory | Are live Go allocations or other Go memory growing? | `runtime/metrics` for heap object bytes and Go-managed bytes. The runtime metric excludes released heap memory when computed as total minus released. |
| Allocation rate, goroutines, and GC | Is the heap churning, is concurrency growing, or is GC under pressure? | Go runtime counters and histograms. |
| Restarts and OOM terminations | Did the instance run out of memory or restart for another reason? | Container status, events, and deployment metrics. |

Configure dashboard queries using the actual exporter metric names and units. Overlap between container working set, process RSS, and Go memory means they are separate curves. [OpenTelemetry process metrics](https://opentelemetry.io/docs/specs/semconv/system/process-metrics/), [Go runtime metrics](https://opentelemetry.io/docs/specs/semconv/runtime/go-metrics/).

## Investigate memory

1. Open the RAM dashboard or check the running container. In Kubernetes, `kubectl top pod <pod> -n <namespace> --containers` works when the metrics API is available. For a Docker host, use `docker stats --no-stream <container>`.
2. Compare the container curve, process RSS, and Go heap over the same period. Inspect restarts, workload changes, and deployment markers. A rising heap points to Go object retention or load. RSS growth with a stable heap calls for checking other runtime memory, native allocations, and memory maps.
3. Capture a current heap profile from the private administration listener.

   ```bash
   kubectl -n <namespace> port-forward pod/<pod> 6060:6060
   ```

   ```bash
   go tool pprof -top -inuse_space http://127.0.0.1:6060/debug/pprof/heap
   go tool pprof -top -alloc_space http://127.0.0.1:6060/debug/pprof/heap
   ```

4. For a historical trend, use Pyroscope when configured and select the same service, environment, and release. Compare in-use heap and allocation profiles across representative time windows. Inspect profiles through authorized tooling.

## Go profiling and memory budget

Go applications MUST provide built-in pprof on a dedicated private listener when profiling is enabled. Bind to loopback in the reference configuration. Use explicit routers for public and private listeners. Keep pprof outside the public ingress and use an authorized local session, port forward, or equivalent. Profiles may contain sensitive operational details. [Go net/http/pprof](https://pkg.go.dev/net/http/pprof).

Pyroscope is an optional continuous profiler. Enable CPU, in-use heap, allocation, and goroutine collection according to operating needs. Keep mutex and block sampling off by default. Coordinate in-process CPU profiling so that a manual pprof session and continuous CPU profiling have one owner at a time. [Grafana Pyroscope Go SDK](https://grafana.com/docs/pyroscope/latest/configure-client/language-sdks/go_push/).

Start the Go deployment example with a `512Mi` container memory limit and `GOMEMLIMIT=400MiB`. Tune the request, limit, and headroom against workload data. `GOMEMLIMIT` is a soft Go runtime memory target. Budget separately for native allocations, mapped memory, page cache attributed to the container, and GC headroom. [Go garbage collector guide](https://go.dev/doc/gc-guide), [Kubernetes resource management](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/).
