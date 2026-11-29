# Principles

## Business behavior belongs in the service

Use cases define business rules, authorization decisions, and the boundaries of a state change. Transport adapters translate protocols. Repository adapters carry out persistence through interfaces owned by the use case. The composition root connects the pieces.

## Enable infrastructure when it has a job

Begin with the smallest deployable application that meets the service contract. Record the reason for introducing a broker, cache, distributed lease, or additional storage engine. Keep every optional integration independently configurable at startup.

## Make durability and ownership explicit

Each business record has an authoritative owner. Define the commit point, acknowledgment point, and retry identity for state-changing workflows. Treat duplicate delivery and ambiguous outcomes as ordinary operating conditions. Bound concurrency, queues, retries, resource use, and shutdown.

## Evolve contracts without coordinating every deploy

Publish API and event schemas. Preserve compatible contracts until their retirement criteria are met. Plan schema changes so the application version being rolled out and the current rollback version can run against the same expanded schema.

## Make services diagnosable from the first release

Expose safe health signals, release identity, structured logs, and service and memory metrics. Propagate correlation through relevant boundaries. Provide a private way to capture Go profiles and a configurable way to collect them continuously.
