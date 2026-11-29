# CI, release, and deployment

| Stage | Required outcome |
| --- | --- |
| Pull request | Run formatting, lint and dependency-boundary checks, service unit tests, and applicable OpenAPI, event schema, migration, and configuration validations. Scan changes for committed credentials and examine dependency results. Build the application. |
| Release from main | Build the immutable image once, tag it with commit and release version, scan it, produce an SBOM, and record its digest and provenance. |
| Staging | Apply the release's migrations through a dedicated job. Deploy the image by digest. Verify startup, readiness, the key service path, and basic telemetry. |
| Production | Use the approved staging digest and the production protection rule. Run compatible migrations, roll out with bounded concurrency, and verify the release identity, readiness, request and error metrics, and worker health where applicable. |
| Rollback | Promote the last verified digest and check readiness, probes, and primary metrics. Follow the separate schema recovery plan when database intervention is required. |

## GitHub Actions defaults

Use a protected `main` branch with required checks. Run untrusted pull requests with read-only access and without deployment credentials. Pin external Actions to their full commit SHAs. Give each job the permissions it requires and prefer short-lived federation for registry or deployment access when available. Serialize deployments per service and environment and database migrations per target database. Retain the release digest, migration version, SBOM, and rollout outcome with the release record. [GitHub Actions secure use](https://docs.github.com/en/actions/reference/security/secure-use), [deployment environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments).

The Go template SHOULD provide a container build, Docker Compose for local dependencies, and a Kubernetes deployment option with app, worker, migration, and telemetry wiring as applicable. When using Argo CD, GitHub Actions builds and publishes the image and promotes the digest through the deployment repository. Argo CD reconciles the approved manifest and reports the rollout. Environments share the image and supply their own runtime configuration.

## Release verification

- Verify compatible contracts and backward-compatible database changes before rollout. Keep the last verified image digest and its expected schema version available for rollback.
- Use startup, readiness, and liveness probes with the behavior in [operations](operations.md). Keep startup and shutdown budgets compatible with their deployment settings.
- Inspect the release's error rate, latency, restarts, and memory after rollout. For durable messaging also inspect consumer lag, oldest unpublished outbox age, retry rates, and dead-letter growth.
- Record the result and freeze promotion when acceptance criteria fail. Use the approved rollback or forward recovery for the release.

The [Go reference workflow](../.github/workflows/check-go-example.yml) is runnable CI for the small example shipped with the standard. It supplies the formatting, lint, and unit-test steps for the future template.
