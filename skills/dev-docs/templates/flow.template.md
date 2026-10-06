---
feature: <feature>
spec: .howl/ba/specs/<slug>.md
verified_at: <YYYY-MM-DD>
verified_sha: <full sha of HEAD when the trace was verified>
---

<!-- Written by `dev-docs flow`. Every path:line below existed at verified_sha. ≤ 120 lines. -->

# <Feature> — flow

## Context

<What the feature does, for whom, ≤ 3 lines.> Spec: `.howl/ba/specs/<slug>.md` (or `none`).

## Entry points

| Screen / trigger | File | Call | Handler |
| --- | --- | --- | --- |
| `<Screen>` `<action>` | `<path>:<line>` | `POST /v1/<resources>/{id}/submit` | `<handler>` `<path>:<line>` |

## Sequence

```mermaid
sequenceDiagram
  participant UI as <Screen>
  participant API as <Handler>
  participant SVC as <Service>
  participant AUTHZ as <Authorization>
  participant REPO as <Repository>
  participant DB as <table>
  UI->>API: POST /v1/<resources>/{id}/submit
  API->>SVC: submit(id, version)        %% <path>:<line>
  SVC->>AUTHZ: can(SUBMIT, record)      %% <path>:<line>
  SVC->>REPO: update(status, version+1) %% <path>:<line>
  REPO->>DB: UPDATE <table>
  SVC-->>API: dto + allowedActions · audit <EVENT>  %% <path>:<line>
```

## Lifecycle & states

| Transition | From → to | Enforced at | Audit written at |
| --- | --- | --- | --- |
| `submit` | `DRAFT` → `PENDING_APPROVAL` | `<path>:<line>` (guard), `<path>:<line>` (role) | `<path>:<line>` |

<!-- Spec ≠ code → the row records what the code does; the discrepancy goes to Known pitfalls. -->

## Key files

| Layer | File | Role |
| --- | --- | --- |
| Transport | `<path>:<line>` | route, error mapping |
| Service | `<path>:<line>` | transitions, version check |
| Storage | `<path>:<line>` | repository / model / table |
| Migration | `<path>:<line>` | schema change |
| Client | `<path>:<line>` | screen / service / API client |

## Extension points

- <Where a new transition / field / screen plugs in> — `<path>:<line>`.

## Known pitfalls

- <One line, imperative> — `<path>:<line>`.
- spec says <X> · code does <Y> — `<path>:<line>`.

## Related

- Spec `.howl/ba/specs/<slug>.md` · ADR `.howl/dev/adr/NNNN-<slug>.md` · `CHANGELOG.md` `[Unreleased]`.
