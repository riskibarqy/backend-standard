# Startup, graceful shutdown, and panic recovery

## Startup

1. Load and validate configuration. Initialize logging and the lifecycle supervisor.
2. Start dependency clients and durable storage before their callers. Start listeners, workers, and scheduled producers in dependency order. Keep readiness false until the active role can meet its operating guarantees.
3. If a required component fails to start, stop the components that started successfully in reverse dependency order within the cleanup budget. Record the originating error and exit unsuccessfully.

Each background component MUST have an owner, a health signal if its failure affects the role, and a bounded stop method. A required background task that stops unexpectedly changes readiness and signals the supervisor. The supervisor decides whether the documented recovery policy retries or terminates the role.

## Graceful stop

Graceful shutdown MUST run on `SIGTERM`, `SIGINT`, and an equivalent application stop request.

| Order | Required behavior |
| --- | --- |
| 1. Withdraw readiness | Mark the role unready and start the overall shutdown deadline. Allow for routing withdrawal in the deployment budget. |
| 2. Stop intake | Stop admitting new requests and shut down polling, job claims, and scheduled dispatches. |
| 3. Drain active work | Give in-flight requests and jobs a bounded time to finish. Continue honoring their own contexts. On drain timeout, cancel remaining work so open transactions roll back and unfinished durable tasks remain recoverable. |
| 4. Finalize delivery | Commit or acknowledge only successfully completed work. Flush publisher results while clients remain usable. Record unfinished deliveries or let their leases expire. Release owned locks only when protected work has stopped. |
| 5. Close dependencies | Stop workers and then close the clients they used. Close dependent components before their dependencies. |
| 6. Flush and exit | Flush logs, metrics, traces, and enabled error reporting within the remaining budget. Record timeout or incomplete cleanup and return an appropriate exit status. |

Start drain with a deadline independent of the canceled signal-listener context. Reserve time for cleanup and exporter flush within the shared shutdown deadline. Kubernetes termination grace must include the application deadline, any `preStop` hook, and operating margin. The example budgets 60 seconds for the application and 75 seconds for the pod. [Kubernetes termination flow](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/#pod-termination-flow).

For a Kafka partition that has been revoked, coordinate with the client before committing offsets. If the worker loses ownership or times out, leave unfinished records available for delivery by the new owner. The [inbox contract](../patterns/reliable-messaging.md) handles duplicates after a completed database commit.

## Panic recovery

Contain recoverable panics at execution boundaries the application owns. Record a redacted stack and correlation information once and follow the boundary's failure policy. For an HTTP handler, return a generic server error when the response has yet to commit. For a consumer or worker, roll back active work and keep acknowledgment tied to the normal success or durable quarantine path. Critical corruption or a failed supervisor triggers controlled termination. Durable state and leases support recovery after abrupt process loss.
