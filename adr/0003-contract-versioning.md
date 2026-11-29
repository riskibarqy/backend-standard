# 0003 · Versioned HTTP, event, and SDK contracts

**Status** · Proposed

## Context

Clients, event consumers, and service deployments can upgrade at different times. Some broker messages remain in retention after producer upgrades.

## Decision

Use URI majors and OpenAPI for HTTP, versioned cloud event types with AsyncAPI for Kafka, and Semantic Versioning for published SDKs. Keep both majors available during a breaking migration. Preserve event identity across retries and preserve operation identity across versions that drive the same effect.

## Alternatives and consequences

Media-type versioning retains one HTTP route and asks each client and gateway to select the correct representation. URI versioning makes overlapping routes and their metrics directly visible. A single Kafka topic across all majors permits consumer-side filtering and requires care around mixed retained records. Separate topics make cutover explicit and add dual-publication and retention work. Use a shared event topic when a documented ordering contract needs it. See [HTTP API](../specifications/http-api.md) and [events](../specifications/events.md).
