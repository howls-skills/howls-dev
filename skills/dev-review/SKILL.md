---
name: dev-review
description: 'Dev role: two-axis cross-review (Spec, Standards + Fowler smells, block/nit, security) and check (lint, typecheck, build, unit, C1 ≥ 90%, parity). Triggers: "review", "kiểm tra trước khi merge", "chạy lint/test". Not for: coding (dev-implement).'
argument-hint: "review <task|slug|range> [--axis spec|standards] [--deep] | check [<dir>]"
---

# Review

The gate between a dev task and the merge. Reads the SRS, the design, the task plan, the diff and the source;
never changes the design and never widens its own scope. Blackbox, acceptance and runtime testing belong to the
tester, not here.

Project overrides: if `.claude/skills/dev-review-x-*/SKILL.md` exists in the project, read it first; its rules
win over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

Scripts: `scripts/` of this skill; `<lib>` = `../howls-lib/scripts/` beside it (`HOWLS_LIB` overrides). Requires
the howls-lib skill installed next to the howls-dev skills.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `review <task\|slug\|range> [--axis spec\|standards] [--deep]` | `git diff <base>...HEAD`, `.howl/ba/srs/<slug>.html`, optional `.howl/ba/design/<slug>.html` (legacy `.md` too), `.howl/ba/DESIGN.md`, optional `.howl/dev/plans/<task>.md` | `### Findings — <scope>` block (≤400 words per axis) |
| `check [<dir>]` | Repo or sub-project directory (default: repo root), the task base | `### Check — <scope>` block from `scripts/check.sh` |

- Both blocks are also written to `.howl/dev/reviews/<task|slug>.html` per
  [templates/review.template.html](templates/review.template.html) (`<lib>/html-doc.mjs new`, rules in
  `../howls-lib/references/html-doc.md`): `review` fills the findings tables, `check` the check table (creating the
  file when absent, editing it in place on a later pass). Chat blocks stay as they are. Shown before writing.
- Findings go to the PM, who hands them to the implementer; the reviewer never edits.
- No tester in the run → `pm-orchestrate` uses `review --deep` + `check` as its Gate 2 evidence.

## References to load

| Situation | File |
| --- | --- |
| `review`: output format, basic vs deep, sections A–G | [references/review.md](references/review.md) |
| Section B of `review`, or any question about interface security | [references/security.md](references/security.md) |
| `check`: command resolution, static, unit + coverage, parity, report | [references/check.md](references/check.md) |
| The TDD trail and the coverage gate being graded | `dev-implement` |

## Rules

1. Report only what was verified. Never "probably passes" or "should work"; record the exact command and its exit
   code.
2. Severities and finding format: [references/review.md](references/review.md). One finding per item, with
   `file:line`.
3. `review` never produces ready-made fixes; each finding carries one short `fix` sentence.
4. `review` is run by a developer other than the implementer, at a capability at least equal to the
   implementer's. A reviewer never edits.
5. The `check` loop is capped: **1 combined inspect pass → 1 confirmation pass after the implementer's fix**, then
   stop and report what is left.
6. Commands: [references/check.md](references/check.md#1-resolve-commands) — `scripts/check.sh` resolves and runs
   them (needs howls-lib beside this skill). Never invent a command, never add a script to the repo.
7. Runner unavailable (no dependencies installed, no database, offline) → `pending: <what is missing>`, never
   `passed`.
8. A subagent's "tests pass" is a claim (`pm-orchestrate` rule 4): require command, exit code and counts, or re-run.
9. A logic change with no test written first, or a failed C1 gate, is a `block`.
10. Business status values, roles, tables and endpoints are checked against the SRS and the design, never guessed.
11. Allowed without asking: lint, typecheck, build, the unit tests and coverage the repo defines. Not allowed: a
    dev server, a browser, packaging a release, migrations against a shared database, deploying, committing,
    pushing.
12. Never loosen CORS/CSP, disable a lint rule, add a skip or a coverage exclusion, or edit a test
    (`dev-implement` Iron Law) to make a result green.
13. Leave unrelated working-tree changes untouched.

## Done report (< 30 lines)

The `### Findings` and/or `### Check` block, then: file written, `block N · nit N`, `remaining:` and the next
phase: no `block` → merge; findings → PM → implementer; user-visible change → `dev-docs changelog`.
