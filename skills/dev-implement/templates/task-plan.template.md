---
task: <slug>-t<n>       # task T-0<n> of the PM plan .howl/pm/plans/<slug>.md
srs: .howl/ba/srs/<slug>.html
design: .howl/ba/design/<slug>.html
mode: deferred         # deferred | strict
status: draft          # draft | approved | done
---

# Task plan: `<task>`

> Written by `dev-implement plan`. ≤ 40 lines before Evidence. Delete the `>` lines when done.

## Goal

One sentence: what the task delivers, in the SRS's words.

## Source

- SRS §<n> <row> · design §<n> <section> — one bullet per row this task implements.

## Files

| Path | Change |
| --- | --- |
| `<path>` | new \| edit — <one clause> |

## Behaviours → tests

| # | Behaviour (from the source row) | Seam (design `## Test seams`) | Test (`file › name`) |
| --- | --- | --- | --- |
| 1 | <observable result> | <seam> | `<test file> › <name stating the break>` |

## Verify and coverage

- Verify: `<the task's Verify command from the PM's plan>`
- Coverage: `<coverage cmd>` · scope: the source files in Files · the C1 gate.

## Out of scope / questions

- <what this task deliberately leaves out; `design gap:` items for the PM>

## Evidence

- TEST-FIRST: … | RED: … → GREEN: …
- COVERAGE: …
