---
verified_at: <YYYY-MM-DD>
verified_sha: <full sha of HEAD when the map was verified>
stack: <languages · runtimes · storage, detected from manifests>
modules:
  - <module path>
---

<!-- Written by dev-codemap. Pointers only: every path below existed at verified_sha. -->
<!-- ≤ 120 lines. Sections and caps: dev-codemap/references/project-map.md. -->

# <project> — project map

## Orientation

<What the project does, ≤ 3 lines.> Business logic lives in `<path>`.

## Modules & entry points

| Module | Manifest | Ships | Entry point |
| --- | --- | --- | --- |
| `<path>/` | `<package.json \| pyproject.toml \| pom.xml \| go.mod \| …>` | <library \| service \| CLI \| web app> | `<path>` |

## Server map

| Endpoint / handler | Route | Service | Storage | Entity / model | Table | Migration |
| --- | --- | --- | --- | --- | --- | --- |
| `<Handler>` | `<METHOD /path>` | `<path>` | `<path>` | `<path>` | `<table>` | `<path>` |
| `<authorization>` | — | <capability enforced> | — | — | — | — |

Migrations: `<dir>` — <n> files, tool `<detected>`.

## Client map

| Screen | File | Route / mount | Service | API call | i18n namespace |
| --- | --- | --- | --- | --- | --- |
| `<Name>` | `<path>` | `<how it is reached>` | `<path>` | `<METHOD /path>` | `<namespace \| —>` |

Shared UI components: `<path>`. Locale files: `<path>`. Design notes: <present at `<path>` | absent>.

## Runtime & wiring

| Concern | File | Note |
| --- | --- | --- |
| Config / env | `<path>` | <keys that matter, never secret values> |
| Registration / DI | `<path>:<line>` | <what is wired> |
| Jobs / queues | `<path>` | <schedule or trigger> |
| Deploy / CI | `<path>` | <pipeline or target> |

## Run & verify caveats

- <Non-obvious invocation and why the obvious one fails.>

## Conventions that differ from the ecosystem default

- <Departure> — proof: `<path>`.

## Known pitfalls

- `<lesson-id>` — <one-line rule>. See `.howl/pm/study/`.
- <or: none yet>

## Open questions

- <Question> — answered by reading `<path>`.
