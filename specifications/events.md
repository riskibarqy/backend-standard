# Event contract and versioning

## Names, keys, and envelope

Use `<domain>.<entity>.<past_tense_fact>.v<major>` for event types, for example `ordering.order.created.v1`. The Kafka reference profile uses the event type as the topic name by default. Document any topic shared by multiple types, along with its key, expected volume, and retention. Key messages by a stable aggregate identity when related messages require partition ordering. The event envelope identifies the fact and its required data.

The reference profile uses CloudEvents 1.0 with structured JSON and the Kafka `content-type` header `application/cloudevents+json`. Publishers preserve `source` and `id` for every retry of the same event. Use `source` as a stable URI reference for the producer identity. Use `id` as an opaque string unique within that source. [CloudEvents core specification](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/spec.md), [Kafka protocol binding](https://github.com/cloudevents/spec/blob/v1.0.2/cloudevents/bindings/kafka-protocol-binding.md).

| Field | Contract |
| --- | --- |
| `specversion`, `id`, `source`, `type` | Required CloudEvents metadata. Set `specversion` to `1.0`. |
| `subject`, `time`, `datacontenttype`, `data` | Required by this durable-event profile. Use a stable aggregate identifier, an RFC 3339 UTC occurrence time, and `application/json` for the data. |
| `correlationid` | Stable business correlation identifier. Generate one at the entry boundary if the workflow has none. |
| `causationid` | Optional upstream event ID when the event directly caused this one. |
| `operationid` | Required when different published event versions can drive the same business effect. Keep it stable across the versions. |

Propagate W3C trace context separately in Kafka headers when available. Use consumer spans and the correlation ID to connect processing across retries. Document message schemas, bindings, examples, ownership, filtering and key requirements, and replay behavior in AsyncAPI for services that publish or consume events. [W3C Trace Context](https://www.w3.org/TR/trace-context/), [AsyncAPI 3.0](https://www.asyncapi.com/docs/reference/specification/v3.0.0).

## Evolution

1. Add optional fields within a major version only when existing producers and retained messages remain valid for upgraded consumers. Readers MUST tolerate unknown data fields and handle their absence for optional fields.
2. Introduce a new event major for removed or renamed fields, new required fields, changed types or semantics, and changes that break the documented key or ordering contract. Preserve the old contract during migration.
3. For dual publication, create a separate stable event ID per emitted version and share the operation ID and aggregate key. Consumers using both versions deduplicate effects by the operation ID in the same logical subscription, in addition to inbox deduplication by event ID.
4. Retire the old topic or route after consumers switch, tolerated lag clears, and the retention and replay plan covers historical events. Document any version translator needed for replay.

The CloudEvents envelope version, application event major, and SDK version evolve independently. See the [AsyncAPI example](../examples/contracts/asyncapi.yaml), the [matching event](../examples/contracts/order-created.json), and the [delivery and replay rules](../patterns/reliable-messaging.md).
