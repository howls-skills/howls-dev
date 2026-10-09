---
name: dev-review
description: 'Dev role: cross-reviews another developer''s change before merge, in any stack — `review` grades the diff or a path against a checklist (basic by default, `--deep` for the full pass) with block/should/nit findings, including the interface security checklist this skill owns; `check` runs lint → typecheck → build → unit tests → C1 coverage of the changed files ≥ 90% → production-parity grep, commands from `.howl/config.yaml` or detected from the repo. Use when a dev task is done and needs a second dev, before merging, when the PM asks for review, or "review", "kiểm tra trước khi merge", "chạy lint/test". Commands: `review <task|slug|path> [--deep]` · `check [<dir>]`. Not for: writing code or unit tests (dev-implement), fixing bugs (dev-bugfix), blackbox or acceptance testing (tester-run, tester-report), CI pipelines or deploys (devops-pipeline, devops-deploy), SRS/design changes (ba-srs, ba-design).'
argument-hint: "review <task|slug|path> [--deep] | check [<dir>]"
---

# Review

The gate between a dev task and the merge. Reads the SRS, the design, the task plan, the diff and the source;
never changes the design and never widens its own scope. Blackbox, acceptance and runtime testing belong to the
tester, not here.

Project overrides: if `.claude/skills/dev-review-x-*/SKILL.md` exists in the project, read it first; its rules
win over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

## When to use

- A `dev-implement` task is done and needs a second developer before merge.
- A `dev-bugfix` batch touched more than one module.
- No tester in the run → `pm-orchestrate` uses `review --deep` + `check` as its Gate 2 evidence.
- Not for: designing, generating code, writing tests, finding a root cause, or building/deploying an artifact.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `review <task\|slug\|path> [--deep]` | The diff since the task's base (or the given path), `.howl/dev/plans/<task>.md`, `.howl/ba/srs/<slug>.md`, `.howl/ba/design/<slug>.md`, `.howl/ba/DESIGN.md` when present | `### Findings — <scope>` block |
| `check [<dir>]` | Repo or sub-project directory (default: repo root) | `### Check — <scope>` block |

- Both blocks are also written to `.howl/dev/reviews/<task|slug>.md` (review first, check appended). Shown before
  writing.
- Findings go to the PM, who hands them to the implementer; the reviewer never edits.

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
2. Severity has three levels: `block` (must not be merged), `should` (fix before merge), `nit` (optional).
   One finding per item, with `file:line`.
3. `review` never produces ready-made fixes; each finding carries one short `fix` sentence.
4. `review` is run by a developer other than the implementer, at a capability at least equal to the
   implementer's. A reviewer never edits.
5. The `check` loop is capped: **1 combined inspect pass → 1 confirmation pass after the implementer's fix**, then
   stop and report what is left.
6. Commands come from `.howl/config.yaml` `commands.{lint,typecheck,build,test,coverage}`; a missing key is
   detected from the repo ([references/check.md](references/check.md#1-resolve-commands)). Nothing found →
   `pending: no <step> command`; never invent a command, never add a script to the repo.
7. Runner unavailable (no dependencies installed, no database, offline) → `pending: <what is missing>`, never
   `passed`.
8. A subagent saying "tests pass" is a claim, not evidence: require the command, exit code and counts, or re-run.
9. A logic change with no test written first, or C1 of the changed files < 90% (statement-only tools: statements),
   is a `block`.
10. Business status values, roles, tables and endpoints are checked against the SRS and the design, never guessed.
11. Allowed without asking: lint, typecheck, build, the unit tests and coverage the repo defines. Not allowed: a
    dev server, a browser, packaging a release, migrations against a shared database, deploying, committing,
    pushing.
12. Never loosen CORS/CSP, disable a lint rule, add a skip or a coverage exclusion, or edit a test to make a
    result green.
13. Leave unrelated working-tree changes untouched.

## Done report (< 30 lines)

The `### Findings` and/or `### Check` block, then: file written, `block N · should N · nit N`, `remaining:` and
the next phase.

## Previous / next phase

- Previous: `dev-implement` (each task) or `dev-bugfix`; `pm-orchestrate` dispatches the reviewer.
- Next: no `block` → merge → `devops-deploy` to test (howls-devops); findings → PM → implementer; user-visible
  change → `dev-docs changelog`.
