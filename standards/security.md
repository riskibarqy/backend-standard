# Security and audit

## Identity and authorization

- Authenticate clients at the transport boundary wherever the contract requires identity. Carry the verified principal and tenant into service operations. Enforce business authorization in the use case even when a gateway has made a coarse authorization decision.
- Derive tenant scope from verified identity and authorized resource selection. Apply it to data access, cache keys, idempotency scopes, and permission checks. Treat record identifiers supplied by clients as lookup input.
- For bearer tokens, validate the signature and expected algorithm, issuer, audience, and expiration. Bound clock skew and key refresh. Give machine identities access only to their routes, topics, and resources.
- Encrypt network traffic across trust boundaries, limit inbound payloads, and set request and dependency deadlines. Document public endpoints and operational listener access.

## Secrets and sensitive data

Resolve secrets through environment injection or an approved secret provider. Keep secret values outside source code and sample configuration. Filter authorization headers, credentials, and sensitive request or event content from logs, traces, error reporting, profiles, and build outputs. Prefer structured fields and allowlisted attribute keys. Set retention and access on the telemetry and profiling backends.

Use distinct identities for the service, database migrations, message workers, and deployment automation when their privileges differ. Restrict production deploy and profile access to the operators and roles assigned to those tasks.

## Audit records

For each audited business mutation, record the verified actor, tenant, action, target, outcome, occurrence time, and correlation identifier. Keep centrally selected metadata free of secrets. Define retention, visibility, and tamper protection for the service's audit use case.

Where the mutation must have a durable audit trail, write the audit record or a durable export intent in the same transaction. For denied attempts or failed transactions, record the outcome separately where the audit policy requires it. An exporter MUST preserve the audit record ID across retries. The [PostgreSQL example](../examples/migrations/1795910401_create_reliability_tables.up.sql) includes an audit table intended for append-only application grants.
