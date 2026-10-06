---
name: dev-verify
description: 'Review and verify a change before handover, in any stack — `review` grades the diff or a path against a checklist (basic by default, `--deep` for the full pass) with block/should/nit findings; `test` runs lint → typecheck → build → tests → production-parity grep once at the end of the run, commands from `.howl/config.yaml` or detected from the repo, browser runtime checks only with `--runtime`. Owns the interface security checklist. Use when asked to "review", "verify before handover", "kiểm tra trước khi bàn giao", "chạy lint/test", or when pm-hub reaches its verify step. Commands: `review <slug|path> [--deep]` · `test [<dir>] [--runtime]`. Not for: designing, writing new code, writing tests (dev-tdd), diagnosing a failure (dev-debug), deploying.'
argument-hint: "review <slug|path> [--deep] | test [<dir>] [--runtime]"
---

# Verify

The last phase before handover. Reads the spec, the diff and the source; never changes the design and never
widens its own scope.

## When to use

- Before handing over a feature, a pull request or a bug fix.
- When a change needs evidence: commands run, exit codes, test counts, screenshots.
- Not for: designing, generating code, writing tests (`dev-tdd`), finding a root cause (`dev-debug`), or
  building/deploying an artifact the user has not asked for.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `review <slug\|path> [--deep]` | The diff since the run's baseline (or the given path), the spec `.howl/ba/specs/<slug>.md` when present | `### Findings — <scope>` block |
| `test [<dir>] [--runtime]` | Repo or sub-project directory (default: repo root) | `### Verify — <scope>` block |

- Both blocks are also written to `.howl/dev/reviews/<slug>.md` (review first, verify appended); `<slug>` is the
  run slug, or the path's basename when no run is open. Shown before writing.
- `test` is the **single compile + test pass of a run**: once at the end, never per task (except `dev-tdd`
  `strict` mode, which runs its own targeted test).

## References to load

| Situation | File |
| --- | --- |
| `review`: output format, basic vs deep, sections A–G | [references/review.md](references/review.md) |
| Section B of `review`, or any question about interface security | [references/security.md](references/security.md) |
| `test`: command resolution, static, parity, runtime, evidence by change type, report | [references/test.md](references/test.md) |
| The TDD trail being graded | `dev-tdd` |

## Rules

1. Report only what was verified. Never "probably passes" or "should work"; record the exact command and its exit
   code.
2. Severity has three levels: `block` (must not be handed over), `should` (fix before merge), `nit` (optional).
   One finding per item, with `file:line`.
3. `review` never produces ready-made fixes; each finding carries one short `fix` sentence.
4. `review` is run by an agent other than the implementer, at a capability at least equal to the implementer's.
   A reviewer never edits.
5. The `test` loop is capped: **1 combined inspect pass → 1 combined fix pass → 1 confirmation pass**, then stop
   and report what is left.
6. Commands come from `.howl/config.yaml` `commands.{lint,typecheck,build,test}`; a missing key is detected from
   the repo ([references/test.md](references/test.md#1-resolve-commands)). Nothing found → `pending: no <step>
   command`; never invent a command, never add a script to the repo.
7. Runner unavailable (no dependencies installed, no database, offline) → `pending: <what is missing>`, never
   `passed`.
8. A subagent saying "tests pass" is a claim, not evidence: require the command, exit code and counts, or re-run.
9. The `tests:` bullet states the TDD trail graded per `dev-tdd`: a logic change with no test written first is a
   `block`.
10. Business status values and roles are checked against the spec from `ba-spec`, never guessed.
11. Allowed without asking: lint, typecheck, build of the bundle/binary, unit and integration tests the repo
    defines. Starting a dev server or driving a browser needs `--runtime`, given only after the user says yes.
    Not allowed unless the user asks: packaging a release artifact, running migrations against a shared
    database, deploying, committing, pushing — name the exact command and mark `pending`.
12. Never loosen CORS/CSP, disable a lint rule, add a skip, or edit a test to make a result green.
13. Leave unrelated working-tree changes untouched.

## Done report (< 30 lines)

The `### Findings` and/or `### Verify` block, then: file written, `block N · should N · nit N`, `remaining:` and
the next phase.

## Previous / next phase

- Previous: implementation tasks (each driven by `dev-tdd`); `pm-hub` dispatches `review` and `test` at its verify
  step.
- Next: `dev-docs changelog` for user-visible changes; a runtime error whose mechanism is unclear → `dev-debug`.
