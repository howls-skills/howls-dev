---
name: dev-review
description: 'Dev role: cross-reviews another developer''s change before merge, any stack — `review` grades the diff on two axes (Spec, Standards) with block/nit findings and owns the security checklist; `check` runs lint, typecheck, build, unit tests, the C1 gate and a parity grep. Use when a dev task is done, before merge, or "review", "kiểm tra trước khi merge", "chạy lint/test". Not for: writing code or tests (dev-implement), blackbox testing (tester-run).'
argument-hint: "review <task|slug|path> [--deep] | check [<dir>]"
---

# Review

The gate between a dev task and the merge. Reads the SRS, the design, the task plan, the diff and the source;
never changes the design and never widens its own scope. Blackbox, acceptance and runtime testing belong to the
tester, not here.

Project overrides: if `.claude/skills/dev-review-x-*/SKILL.md` exists in the project, read it first; its rules
win over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `review <task\|slug\|path> [--deep]` | The diff since the task's base (or the given path), `.howl/dev/plans/<task>.md`, `.howl/ba/srs/<slug>.md`, `.howl/ba/design/<slug>.md`, `.howl/ba/DESIGN.md` when present | `### Findings — <scope>` block |
| `check [<dir>]` | Repo or sub-project directory (default: repo root) | `### Check — <scope>` block |

- Both blocks are also written to `.howl/dev/reviews/<task|slug>.md` (review first, check appended). Shown before
  writing.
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
6. Commands: [references/check.md](references/check.md#1-resolve-commands). Never invent a command, never add a
   script to the repo.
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
