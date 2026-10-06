---
task: <slug>-t<n>
srs: .howl/ba/srs/<slug>.md
design: .howl/ba/design/<slug>.md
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

| # | Behaviour (from the source row) | Test (`file › name`) |
| --- | --- | --- |
| 1 | <observable result> | `<test file> › <name stating the break>` |

## Coverage

Command `<coverage cmd>` · scope: the source files in Files · target C1 ≥ 90%.

## Out of scope / questions

- <what this task deliberately leaves out; `design gap:` items for the PM>

## Evidence

- TEST-FIRST: … | RED: … → GREEN: …
- COVERAGE: …
