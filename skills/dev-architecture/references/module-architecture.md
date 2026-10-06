# Module architecture

Generic defaults. When the repo already has its own conventions, the repo wins; record only the departures.

## Choosing a layout

| Layout | Recognition signal | When to use |
| --- | --- | --- |
| **Single deployable, layered by folder (DEFAULT)** | One manifest, folders per layer or per feature | Every new project and every feature that fits an existing module. No ADR |
| Feature folders inside one deployable | One manifest, `features/<name>/` each holding its own layers | Many features with little shared logic. No ADR when the repo already does it |
| Multi-package / workspace | Several manifests sharing one repo | A package with consumers outside the app, or a separate release cadence. **ADR** |
| Separate service | Own process, own storage or own release lifecycle | Only when the requirement or an ADR demands it. **ADR** |

Detect before choosing: the manifests, the existing top-level folders and `.howl/dev/project.md` decide what
"existing layout" means. Never restructure an existing repo as a side effect of a feature.

## Directory tree (default, illustrative — map names to the ecosystem's idiom)

```text
<project>/
├── <manifest>                 # package.json | pyproject.toml | pom.xml | go.mod | …
├── src/
│   ├── api/                   # transport: routes/controllers/handlers, request/response DTOs, error mapping
│   ├── application/           # use cases: authorization, validation, transitions, transactions, audit
│   ├── domain/                # models, enums, invariants — no framework or storage imports
│   └── infrastructure/        # storage (repositories/DAOs), external clients, adapters
├── migrations/                # schema changes, additive and ordered
├── web/ or client/            # UI, when the project has one
└── tests/                     # or co-located, following the ecosystem convention
```

## Layering and dependency direction

```text
transport (HTTP / CLI / UI) -> application service -> domain -> storage / external adapters
```

- The transport layer translates protocol concerns and the authenticated identity; it holds no business rule
  and no query.
- The application service enforces authorization, validation, state transitions, transactions and audit
  logging.
- The domain holds models and invariants with no framework dependency.
- Storage handles queries and mapping; inner layers depend on interfaces only where a second implementation or
  a test seam actually exists.
- A DTO exposes only the fields and capabilities the client needs; never serialize a persistence model.
- Migrations manage schema and indexes; prefer additive, backward-compatible changes.
- A minimal health/readiness check reports dependency and migration status.

## API conventions

For HTTP APIs without an existing convention:

```text
GET    /v1/<resources>?q=&status=&offset=&limit=&sort=
POST   /v1/<resources>
GET    /v1/<resources>/{id}
PUT    /v1/<resources>/{id}          # or PATCH, pick one per project
DELETE /v1/<resources>/{id}
POST   /v1/<resources>/{id}/<transition>    # submit, approve, return, revoke …
```

- Versioned path prefix; the public base path is decided by the proxy/router, not hard-coded in handlers.
- Lists are paginated server-side with a max `limit`, an allowlisted filter/sort, stable ordering, and return
  `total`.
- State changes use explicit transition endpoints, not a writable `status` field.
- List rows and details return the actions the caller may take (`allowedActions` or equivalent), so the UI hides
  what the server would refuse — the server still refuses.
- Concurrent edits carry a version (`If-Match` / `version` field); retryable writes carry an idempotency key or a
  unique business key.

### Error codes

| Code | Used for |
| --- | --- |
| `400` | Malformed input, missing required field, invalid pagination/sort parameter |
| `401` | Not authenticated / session expired |
| `403` | Authenticated but missing capability or out of scope |
| `404` | Record does not exist **or** the caller may not know it exists |
| `409` | Duplicate key, concurrent transition, stale version |
| `422` | Well-formed data that violates a business rule (e.g. a transition not in the lifecycle) |
| `503` | Dependency or migration not ready — health/readiness only |

Error body: a stable machine `code`, a human `message`, a correlation id. Never a stack trace, SQL, internal URL
or another user's data; diagnostics go to the server log with the correlation id.

## When an ADR is mandatory

Record it with [../templates/ADR.template.md](../templates/ADR.template.md) before implementing:

1. Splitting into more modules/packages than the repo has, or restructuring the existing layout.
2. A standalone service, gateway, queue or cache that adds a process or a release lifecycle.
3. Changing database, migration tool, auth model, framework, runtime major version or production topology.
4. Adding a dependency that overlaps one already installed, or a framework-level library.
5. A breaking change to a released API contract, or a destructive data migration.
6. Deliberately departing from a convention `.howl/dev/project.md` records.

## Scalability and operations

- Paginate, filter and sort in the database, not in application memory.
- Index the columns used by filters, scopes, status and sort.
- Batch-load children and permissions; no query per row (N+1).
- Optimistic locking for records being edited or transitioning state.
- One transaction per state transition; idempotent where retries are possible.
- Audit: actor, timestamp, from/to status, reason, correlation id.
- Verify DDL against the exact target database version, charset and collation.

## Post-deploy verification chain

Adapt to the stack; run in order, stop at the first failure:

1. The artifact is the one built from the expected commit and is deployed where the runtime loads it.
2. The process starts with no startup error, missing class/module, or configuration parse error in the log.
3. Migrations have run; tables and indexes exist.
4. The health/readiness endpoint returns success.
5. The new endpoints answer with the documented status codes for one happy path and one refusal (401/403).
6. The UI loads its assets from the production origin; no request goes to a dev server or localhost.
