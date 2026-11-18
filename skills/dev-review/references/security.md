# Interface security checklist

Owner of the security rules and the safe write sequence for any interface (HTTP API, RPC, CLI, job/consumer, UI
calling a backend), graded against the roles, capabilities and audit events `ba-srs` declares. Every item is `block`.

## 1. Identity and authorization

- The actor comes from the server-side session/token context only. Never accept user id, role, tenant/unit,
  scope or `allowedActions` from a client-controlled header, query or body.
- `allow = authenticated && hasCapability && withinScope && satisfiesResourcePolicy`, evaluated in the
  application service. Route guards, menu permissions and hidden buttons are display only.
- Role/group → capability mapping lives in **one** authorization component, not scattered across handlers or UI.
- Unknown role, group or membership type → deny (default deny).
- Object-level authorization on **every** endpoint that takes an id, including export, batch, attachment, download.
- Scope fails closed: a resolver returning `null`/empty for "unrestricted" read as `if (scope) where.x = scope`
  silently drops the filter (`if (x) where.<scope_field> = x` with no `else`). Fix: an explicit
  `ALL | <unit>` result the caller must branch on, or deny when scope is missing.
- Scope is applied inside the list/count/detail/export query, not by loading broadly and filtering in memory.
- A record outside the caller's scope answers `404`, not `403`, so existence does not leak (`ba-design` error codes).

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

A step missing or reordered is a finding.

## 3. Input and output

- Write DTOs allowlist fields; no mass assignment of server-managed fields.
- Page size, string length, array length and upload size are bounded.
- Sort and filter fields come from an allowlist; client strings are never concatenated into a query, command,
  path or template.
- Responses never contain persistence models, stack traces, SQL, internal URLs or other users' data; errors
  carry `code`, a safe `message` and a correlation id.

## 4. Session and transport

- Same-origin or an explicit CORS allowlist; never `*` with credentials. Never loosen CORS, CSP or cookie flags
  to make something work.
- Cookie-authenticated write requests carry CSRF protection compatible with the framework's existing pattern.

## 5. Concurrency and idempotency

- Concurrent edits carry a version (`If-Match` or `version`); a stale version answers `409` (`ba-design`).
- Retryable operations (payments, submissions, imports, consumers) have an idempotency key or a unique
  business key.

## 6. Data, files, logs, integrations

- Never log tokens, cookies, passwords, secrets or personal data. Secrets come from the environment or a secret
  store, never committed.
- Uploads check size, real content type, file name/path traversal and permission **before** opening the stream;
  downloads authorize before streaming.
- Per-request context in thread-local/async-local storage is cleared in `finally`.
- Outbound calls have a finite timeout and retry only transient errors of idempotent operations; no network call
  while holding a database transaction.
- Audit is append-only: actor, action, record + id, from/to state, reason, timestamp, correlation id. History is
  never inferred from an overwritable `updatedBy` (audit events: `ba-srs`).

## 7. Tests that must exist

Role × action, out-of-scope access, invalid transition, stale version, duplicate key, and a direct API call that
bypasses the UI — each has a test (rules for writing them: `dev-implement`).
