# Reliable messaging

The reference design provides at-least-once delivery. Each publisher and consumer documents its durable state, retry identity, acknowledgment point, and replay window.

## Write state and the outbox together

1. In the same local database transaction, apply the business mutation and insert each event intent with its stable envelope and data, topic or routing policy, aggregate key, and initial delivery state. Commit before returning success.
2. A relay claims a bounded batch of eligible rows with a lease and a new claim token. PostgreSQL adapters MAY use `FOR UPDATE SKIP LOCKED` in a short claim transaction. Commit the claim, then perform network I/O. Recovery examines expired leases and terminal attempt limits. [PostgreSQL lock behavior](https://www.postgresql.org/docs/current/sql-select.html#SQL-FOR-UPDATE-SHARE).
3. Publish with broker acknowledgment. The reference Kafka producer uses acknowledgments from all in-sync replicas and idempotent production with matching broker durability settings. On confirmed delivery, mark the row published with an update conditional on its live claim token. [Kafka producer configuration](https://kafka.apache.org/documentation/#producerconfigs).
4. On failure, schedule retry with bounded backoff and jitter if policy allows it. Mark exhausted or permanent failures for intervention, retain the event identity, and alert. A timed-out relay may have published successfully, so redrive uses the original envelope and key.

Claim tokens are unique for each acquisition and protect completion updates from stale relays. Treat success followed by a failed database update as an ambiguous outcome. It can cause a second broker delivery even if the producer uses idempotence.

### Ordering and backlog

Partition using the documented aggregate key when order matters. Kafka orders records within a topic partition. When strict business ordering spans events, assign a sequence in the source transaction and choose a relay or consumer strategy for gaps and stale sequences. An ordered topic can group related types where necessary. Parallel claims and retry delays require deliberate handling of predecessors.

Report pending row count and oldest eligible or unpublished age. Bound batches and concurrency. Retain successful rows long enough for the operating and replay policy, then clean them up in bounded batches. Keep failed rows visible until the operator dispositions them.

## Consume with a durable inbox

1. Validate the envelope, major version, and payload. Choose the logical subscription and the stable pair `(source, id)` as the inbox identity.
2. Begin a transaction in the authoritative store. Insert the inbox identity with a unique constraint. If it already committed, treat the delivery as handled. Otherwise apply the effect and write any required outbox or audit records in the same transaction.
3. Commit. Only then may the record become eligible for broker acknowledgment. When work runs concurrently within a Kafka partition, commit only through the highest contiguous handled offset. A lost commit or rebalance can cause redelivery after a successful transaction.
4. For effects shared across event versions, also persist an operation-level uniqueness key in the same transaction. Scope it by subscription and business operation, including tenant or producer when required to keep distinct effects separate. For external effects, persist a delivery intent or use an explicit remote idempotency contract with the same stable key.

Retain inbox markers through the maximum broker, redrive, and restore replay windows. A replay that outlives those markers requires a separate proof of idempotency, an isolated destination, or a controlled rebuild.

## Retry, quarantine, and replay

- Retry only transient failures and only where replay is safe. Use a bounded elapsed time, a maximum attempt count, and jitter. Keep retry and processing limits inside the polling and rebalance budgets specified by the chosen Kafka client.
- Choose blocking retry to preserve strict partition order when required. A retry topic can improve throughput when downstream ordering is explicitly handled. For invalid input or exhausted retries, publish or persist a durable dead-letter record before marking the original delivery handled.
- Identify dead-letter records by subscription and original event identity, or by original topic, partition, and offset for malformed records. Include the failure classification and original replay reference. Restrict access to sensitive payloads and error details.
- For redrive, confirm the consumer supports the version and the business effect can safely run. Preserve the event ID and key, record origin and operator metadata, and apply a rate limit. Retain previous failure information for diagnosis.

## Failure scenarios for SDK verification

| Failure | Expected state |
| --- | --- |
| Business transaction rolls back | The business state and outbox intent roll back. |
| Broker accepts an event and relay dies before updating the row | The expired claim can redeliver the same event identity. |
| Consumer transaction commits and offset commit fails | Redelivery finds the inbox marker and skips repeating the effect. |
| Consumer loses ownership while a record is in flight | The new owner can resume from the committed offset. Any repeated database effect is deduplicated. |
| Dead-letter delivery fails | The original offset stays unacknowledged until a durable outcome is possible. |
| Older event arrives after a newer sequence | The strict-order consumer applies its documented duplicate or gap policy. |
