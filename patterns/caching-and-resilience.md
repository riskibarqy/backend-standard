# Caching and resilience

## Redis cache

Use the authoritative store for business state. Cache-aside is the default where bounded staleness is acceptable. Namespace keys by environment, resource, schema version, tenant, and relevant lookup dimensions. Set a TTL and size bounds. Spread expirations where a burst of misses would strain the store.

After a write commits, invalidate or version related keys. Use a durable invalidation intent if failed invalidation could violate the data contract. Account for a concurrent reader repopulating stale data. Use version checks or read from the authoritative store for paths that require freshness. Bound reads, writes, and fallback load. A cache outage can degrade to storage only within its resource budget.

## Timeouts, retries, and circuit breaking

| Control | Default behavior |
| --- | --- |
| Timeout | Set a deadline per entry point. Within it, give each dependency a bounded budget and propagate cancellation. |
| Retry | Choose one responsible layer. Retry transient, safe operations with capped exponential backoff and jitter. Keep attempts and total time bounded. |
| Circuit breaker | Apply to a dependency and operation where fast failure protects capacity. Bound half-open probes and record transitions and outcomes. |
| Concurrency limit | Bound in-flight work per dependency. Favor backpressure or fast admission failure to protect latency and memory. |
| Fallback | Allow when the service contract permits the resulting consistency and failure behavior. Record the fallback outcome. |

Classify errors before retries. A timeout or lost response can follow a successful remote operation. Retry a side effect only when its idempotency or durable recovery rules cover that ambiguity. Keep breaker state and health reporting tied to the dependency and operation so unrelated traffic is isolated.
