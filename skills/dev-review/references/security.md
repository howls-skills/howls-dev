# Interface security checklist

Owner of the security rules for any interface (HTTP API, RPC, CLI, job/consumer, UI calling a backend).
`ba-srs` declares roles, capabilities, lifecycles and audit events; this file says how an implementation is
graded against them. `review` section B cites it; `ba-design` owns layering and error codes.

## 1. Identity and authorization

- The actor comes from the server-side session/token context only. Never accept user id, role, tenant/unit,
  scope or `allowedActions` from a client-controlled header, query or body → `block`.
- `allow = authenticated && hasCapability && withinScope && satisfiesResourcePolicy`, evaluated in the
  application service. Route guards, menu permissions and hidden buttons are display only → missing service
  check is `block`.
- Role/group → capability mapping lives in **one** authorization component; checks scattered across handlers or
  UI components → `should`.
- Unknown role, group or membership type → deny (default deny) → `block` if it grants.
- Object-level authorization on **every** endpoint that takes an id, including export, batch, attachment and
  download → `block`.
- Scope fails closed: a resolver returning `null`/empty for "unrestricted" read as `if (scope) where.x = scope`
  silently drops the filter (`if (x) where.<scope_field> = x` with no `else`) → `block`. Fix: an explicit
  `ALL | <unit>` result the caller must branch on, or deny when scope is missing.
- Scope is applied inside the list/count/detail/export query, not by loading broadly and filtering in memory →
  `block`.
- A record outside the caller's scope answers `404`, not `403`, so existence does not leak → `should`.

## 2. Write sequence (server side)

Every state-changing call, in order:

1. Resolve the authenticated identity.
2. Load the record within the caller's permitted scope.
3. Check the capability for this specific action.
4. Check the current state (transition allowed) and the optimistic-lock version.
5. Validate user-entered data; set server-managed fields (id, status, version, owner, actor, audit timestamps,
   scope) on the server only.
6. Persist the change and its audit entry in **the same transaction**.
7. Return the updated record with its current `version` and `allowedActions`.

A step missing or reordered → `block`.

## 3. Input and output

- Write DTOs allowlist fields; no mass assignment of server-managed fields → `block`.
- Page size, string length, array length and upload size are bounded → `should`.
- Sort and filter fields come from an allowlist; client strings are never concatenated into a query, command,
  path or template → `block`.
- Responses never contain persistence models, stack traces, SQL, internal URLs or other users' data; errors
  carry `code`, a safe `message` and a correlation id → `block`.

## 4. Session and transport

- Same-origin or an explicit CORS allowlist; never `*` with credentials → `block`.
- Cookie-authenticated write requests carry CSRF protection compatible with the framework's existing pattern →
  `block`.
- Never loosen CORS, CSP or cookie flags to make something work → `block`.

## 5. Concurrency and idempotency

- Concurrent edits carry a version (`If-Match` or `version`); a stale version answers `409` → `block`.
- Retryable operations (payments, submissions, imports, consumers) have an idempotency key or a unique
  business key → `block`.

## 6. Data, files, logs, integrations

- Never log tokens, cookies, passwords, secrets or personal data → `block`.
- Uploads check size, real content type, file name/path traversal and permission **before** opening the stream;
  downloads authorize before streaming → `block`.
- Per-request context in thread-local/async-local storage is cleared in `finally` → `block`.
- Outbound calls have a finite timeout and retry only transient errors of idempotent operations; no network call
  while holding a database transaction → `should`.
- Audit is append-only: actor, action, record + id, from/to state, reason, timestamp, correlation id. History is
  never inferred from an overwritable `updatedBy` → `should`.
- Secrets come from the environment or a secret store, never committed → `block`.

## 7. Tests that must exist

Role × action, out-of-scope access, invalid transition, stale version, duplicate key, and a direct API call that
bypasses the UI — each has a test (rules for writing them: `dev-implement`) → missing row is `should`.
