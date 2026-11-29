# HTTP API and Swagger

## Routing and published contract

Business routes MUST start with `/api/v<major>/`. Use plural resources and HTTP methods for resource operations. Use unversioned health, version, and documentation paths as specified in [operations](../standards/operations.md).

Every HTTP service MUST maintain an OpenAPI 3.1 contract for each supported major version and wire it into Swagger UI. Use stable operation IDs. Document authentication, permissions, media types, request fields, limits, pagination, success and failure responses, and examples as applicable. Serve Swagger UI at `/docs` by default and expose a versioned spec such as `/docs/openapi/v1.yaml`. The service MAY provide `/docs/openapi.yaml` as an alias for its documented default major version. Authentication and production exposure controls apply to both the UI and the raw spec. [OpenAPI 3.1](https://spec.openapis.org/oas/v3.1.1.html), [Swagger UI](https://swagger.io/open-source/swagger-ui/).

## Requests and responses

- Use JSON for ordinary request and response bodies. Apply request size, parsing, and pagination bounds before business work. Validate shape in the handler and business rules in the use case.
- Use HTTP statuses to represent results. Use `201` for a newly created resource and include `Location` when a retrieval route is published. Use `202` for an accepted asynchronous operation when the contract explains how to observe its result.
- For collections, document a bounded `limit`, an opaque `cursor` where needed, and a stable ordering. Tie-break on a unique field to make cursor pagination deterministic.
- For a retriable mutation covered by the idempotency contract, require `Idempotency-Key` and describe the key scope, retention, conflict behavior, and replayed result.

The reference error profile uses `application/problem+json`, with a stable `type` URI and machine-readable `code` in addition to `title` and `status`. Include safe `detail` and per-field errors where relevant, plus an optional `trace_id` or opaque `instance` for diagnosis. Keep status in the body consistent with the HTTP status. [RFC 9457](https://www.rfc-editor.org/rfc/rfc9457.html).

| Status | Typical meaning |
| --- | --- |
| `400` | Malformed input or missing required request metadata. |
| `401` | Missing or invalid credentials. |
| `403` | The authenticated caller lacks permission. |
| `404` | Resource absent or deliberately hidden by the access policy. |
| `409` | State conflict or idempotency key reused with different input. |
| `422` | Well-formed input fails a business invariant. |
| `429` | The caller reached a rate or concurrency limit. |
| `503` | Service temporarily unable to complete the operation. |

## Versioning

| Change | Compatibility policy |
| --- | --- |
| New route or optional response field | Compatible when the existing representation and behavior remain valid. Clients MUST tolerate unknown response fields. |
| New optional request field | Compatible when the default retains the previous behavior and old clients continue to work. Roll out server support before clients rely on it. |
| New response enum value | Compatible only for a contract that already permits unknown values. |
| Removing or renaming a field, tightening accepted inputs, changing a field type, or changing required semantics or statuses | Introduce a new major version. |

Keep contracts and DTO mapping per version. Reuse the same use case where the semantics fit. Publish an overlap window and retirement criteria, notify consumers, and monitor remaining traffic before removing an old route. OpenAPI `info.version` tracks document releases independently of `/api/v1/`.

See the [example OpenAPI contract](../examples/contracts/openapi.yaml) for an authenticated, idempotent order creation endpoint.
