---
name: backend-design
description: Use when implementing or reviewing server-side code (services, repositories, handlers, DTOs, queries, persistence) or designing and changing an HTTP, RPC, or other public API contract.
---

# Backend design

## API contracts

- Prefer explicit, predictable contracts. Name consistently: plural nouns for
  collections, verbs only for actions that are not resource changes.
- Return structured errors with stable codes and readable messages, in the
  shape the existing API already uses.
- Paginate collections (cursor-based preferred). Keep payloads minimal; never
  expose internal fields or persistence models.
- Use idempotency keys for mutating calls that clients may retry.
- Additive changes are safe; removals, renames, and changed semantics are
  breaking. Deprecate first, document the migration, keep backward-compatible
  defaults.
- Rate-limit public endpoints. Avoid sequential IDs where they leak counts.

## Responsibilities

- Handlers: parse, validate, authorize, delegate, map the response. No business
  logic.
- Services: business rules. Split a service when it owns unrelated concerns,
  not preemptively.
- Repositories: data access only, no business decisions.
- DTOs at the boundaries.
- No interfaces, factories, or extra layers before a second real
  implementation or need exists.

## Boundaries and errors

- Validate all input on the server; client validation is a convenience.
- Authenticate every path and authorize per resource.
- Never leak internal errors or stack traces to clients.
- Do not catch generic exceptions to hide failures.

## Data access

- Count the queries a request makes. Look for N+1 patterns and queries inside
  loops; prefer joins, batching, or bulk operations.
- Load only the fields and rows needed.
- Use a transaction when several writes must succeed or fail together; keep it
  short.

## Performance

Do not ship obvious problems: repeated queries, oversized responses, expensive
synchronous work on request paths, unbounded memory. To measure or optimize,
use the `performance` skill. For schema changes, use `database-migrations`.

## Tests

Cover behavior at the service level, validation failures, authorization
denials, transaction rollback paths, contract compatibility for changed
endpoints, and the regression that motivated the change. Use integration tests
for real persistence behavior.
