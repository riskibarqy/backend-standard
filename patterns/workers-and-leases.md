# Workers, schedulers, and leases

## Durable jobs

- Record the job ID, type, immutable input and version, scheduled instant, attempt policy, availability, ownership, and terminal result. Queue state MUST survive a worker restart. Use a bounded worker pool and claim only work the process can handle.
- Claim each job atomically with a new claim token and a database-clock expiry. Renew in a bounded loop for long jobs. Completion, requeue, and failure updates MUST verify the current token and valid ownership.
- At expiry, unfinished work becomes reclaimable or moves to a terminal failure record when its attempts are exhausted. Define the effect's idempotency strategy separately from job ownership.
- On shutdown, stop claiming, drain active jobs, and leave unfinished work recoverable. Monitor queue age, active jobs, lease expiries, retries, and terminal failures.

The [PostgreSQL job example](../examples/migrations/1795910402_create_jobs.up.sql) is suitable for a durable worker pool with short, transactional claims.

## Scheduling

Define a time zone and a policy for missed runs. Store scheduled instants in UTC. Multiple scheduler replicas can safely target the same occurrence by using a unique key over job type and occurrence identity within its execution scope. Insert the run and its durable job in the same transaction, or use the job table's own unique schedule key. Keep the uniqueness record through the longest scheduler catch-up window. Document handling of overlapping runs and daylight-saving transitions where local wall time is used.

## Redis leases and fencing

An optional Redis lease MAY coordinate work that can tolerate loss of a lease. Acquire it with atomic create-if-absent and expiry, using a new random owner token for each acquisition. Renew and release through atomic compare-and-update against that token. Stop protected work when renewal or verified ownership fails. [Redis lease and lock primitives](https://redis.io/docs/latest/develop/clients/patterns/distributed-locks/).

For work that must reject stale owners, enforce a monotonic fencing value or equivalent ownership condition at the authoritative store for every protected write. Check the value atomically with the write. A Redis lease alone allows stale activity after pauses, expiration, or certain failovers. Prefer the database's conditional writes or transactional row locks for invariant enforcement in its own data.
