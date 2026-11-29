# Persistence and migrations

## Data access

Use PostgreSQL as the reference transactional store. A service MUST define the store, ownership, constraints, and tenant scope of the business records it manages. Keep queries in repository adapters. Use typed, bounded filters, bind data parameters, and allow only explicitly supported fields for sort order and dynamic predicates. Prefer keyset pagination for large or frequently changing result sets. Add indexes for known access patterns and verify high-impact queries against representative data.

Database operations MUST honor the operation deadline. Configure connection pools per process. Budget the sum of connections across replicas and roles. Use explicit statement and lock timeouts for work that can contend. Transactions SHOULD stay short and acquire locks in a consistent order. Use constraints, conditional writes, or row locks to enforce invariants under concurrency. Retry the whole transaction for a retryable abort within the limit of the request or job. Handle an ambiguous commit through a durable operation identifier.

Keep network work outside transactions. Make required remote delivery durable with [an outbox](../patterns/reliable-messaging.md) or a recorded workflow that uses the remote service's idempotency guarantees. Use `timestamptz` for PostgreSQL instants and exact numeric types for money. For reads from replicas, document the lag tolerance and route read-after-write traffic to the primary when required.

## SQL migration files

Version schema changes as plain SQL with filenames of the form `<unix_seconds>_<lower_snake_case>.up.sql`. Include the matching `.down.sql` where the change can be safely reversed. The Go profile uses `golang-migrate`.

```bash
migrate create -ext sql -dir migrations -format unix create_orders
migrate -path migrations -database "$DATABASE_URL" up
```

Run the example with a disposable database or execute the production command through the dedicated release job. Supply the connection string through the platform's secret store and keep it out of command logs. The Unix format uses seconds since the UTC epoch. [golang-migrate CLI](https://github.com/golang-migrate/migrate/blob/master/internal/cli/main.go), [migration files](https://github.com/golang-migrate/migrate/blob/master/MIGRATIONS.md).

CI MUST reject duplicate version stems, gaps in required direction pairs, and changes to released migration files. For an irreversible migration, record the version, reason, and recovery method explicitly and enforce an up-only production rollout. A new version MUST sort numerically after the latest migration already on the target branch. Recheck on the merge result. Regenerate an unpublished version when Unix-second filenames collide across branches.

## Rollout and recovery

1. Expand the schema with compatible tables or columns. Assess locks, table rewrites, and index creation before applying the change at production scale.
2. Deploy code compatible with both forms. Backfill with a bounded and resumable job and verify it finishes.
3. Switch readers and writers. Retain the expanded schema through the application rollback window.
4. Contract after confirming that deployed processes, rollback candidates, and backfills have stopped using the old shape.

Run one dedicated migrator per database and release sequence. Its database role owns schema changes. Service roles use only their required data permissions. Set a bounded migration timeout, check the recorded version, and stop the rollout if migration fails. Resolve a dirty version by inspecting the applied SQL and schema, restoring or completing the intended state, and only then reconciling the version through an operator runbook.

Roll back the application by deploying the previously verified digest against the compatible schema. For irreversible database changes use the release's forward repair or tested restore procedure. Practice restore where the database is authoritative.

See [sample migrations](../examples/migrations) for an order schema and optional reliability tables.
