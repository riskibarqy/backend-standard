# Request idempotency

Apply the profile to state-changing endpoints where a client may retry after a timeout or failed connection. Require an `Idempotency-Key` within the documented length and format. Authenticate and authorize each attempt before attempting to use its durable result.

## Store identity and result together

The reference key scope is tenant, verified principal, versioned operation, and client key. Store a SHA-256 digest of a deterministic, normalized request representation. Omit the idempotency key and transient request metadata. The normalization policy MUST include affected resource identifiers, defaulted fields, and every input that changes the effect. Keep it stable across compatible versions of the same operation.

For a mutation owned by one transactional database, use this sequence.

1. Insert the key row in the business transaction under a unique constraint. Give concurrent callers a bounded wait.
2. If a committed row already exists, verify the request hash. Return the saved result for a match and return `409 IDEMPOTENCY_KEY_CONFLICT` for a mismatch. A temporarily blocked caller can retry the same key after a retryable response.
3. If this transaction owns the new row, apply the effect and record the sanitized response status, body, and allowed headers. Commit the key, effect, and any outbox records together before responding.
4. A rollback releases the uncommitted claim. If the server cannot determine the commit outcome, return a retryable result and let the next attempt with the same key resolve it from durable state.

For PostgreSQL at `READ COMMITTED`, a conflicting `INSERT ... ON CONFLICT DO NOTHING` can be followed by a separate statement that reads the committed row. Reacquire through a bounded retry if it legitimately disappears between statements. Use a cleanup rule that retains completed results for the documented retry interval and switches expired keys only when the contract permits their reuse. [PostgreSQL transaction isolation](https://www.postgresql.org/docs/current/transaction-iso.html).

Example behavior for an order creation request.

| Attempt | Result |
| --- | --- |
| First request | Create the order and store its `201` response. |
| Same key and normalized input | Return the saved `201` and the same order ID. |
| Same key and different input | Return `409` with `IDEMPOTENCY_KEY_CONFLICT`. |
| Lock or commit outcome temporarily uncertain | Return a retryable response and document when to try the same key again. |

Define key retention per operation. Minimize response data and choose encryption and access based on the data stored. For a workflow with external effects, persist the workflow state and use a remote idempotency key or durable delivery intent. The recovery policy covers interrupted work and uncertain remote outcomes.
