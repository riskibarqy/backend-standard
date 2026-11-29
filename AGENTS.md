# Instructions for coding agents

Read [the architecture](ARCHITECTURE.md) and the standard for the feature you are implementing. Record which optional components are enabled in the service README.

1. Put business behavior in `internal/service` and invariants in `internal/domain`. Define external ports where the service uses them. Wire concrete dependencies in `cmd`.
2. Add simple unit tests at the service or use-case layer. Use small fakes and exercise business outcomes, relevant edge cases, and dependency errors.
3. Run the formatter, linter, and service tests. When copying the example `depguard` rules, align the allowed paths with the service module.
4. Update OpenAPI and Swagger documentation when the HTTP contract changes. Update event documentation and schema when the service publishes or consumes events. Apply the compatibility rules before changing a shipped contract.
5. Generate schema changes as Unix-second SQL migrations. Preserve applied files and keep a compatible rollout and rollback path.
6. Identify the transaction and acknowledgment points for durable work. Use the reliability patterns for any new publisher, consumer, retry, worker, or lease.
7. Verify startup, probes, and drain for new process roles. Keep Go profiling on the private listener and include the metrics and release metadata required to operate the role.

Use [the engineering standard](standards/engineering.md) for local checks and [the delivery standard](standards/delivery.md) for release requirements.
