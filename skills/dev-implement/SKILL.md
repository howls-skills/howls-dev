---
name: dev-implement
description: 'Dev role: implements one assigned task test-first — writes the task plan for the PM to approve, then red → minimal green → refactor with unit tests, closed by the C1 coverage gate on the changed files. Owns the unit-test rules and coverage commands. Use for a feature task or logic change, or "implement task", "TDD", "viết test trước", "red green", "coverage". Not for: cross-review and lint/build checks (dev-review), a bug batch (dev-bugfix).'
argument-hint: "plan <task> | red <behaviour> | green | coverage"
---

# Implement a task

One assigned task, end to end: plan → tests first → minimal code → refactor → coverage gate. Never widens the
task, never edits the SRS or the design, never relaxes a rule to make a suite green.

Project overrides: if `.claude/skills/dev-implement-x-*/SKILL.md` exists in the project, read it first; its
rules win over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `plan <task>` | The task from the PM, `.howl/ba/srs/<slug>.md`, `.howl/ba/design/<slug>.md`, `.howl/ba/DESIGN.md` (UI tasks), `.howl/dev/project.md` | `.howl/dev/plans/<task>.md` per [templates/task-plan.template.md](templates/task-plan.template.md), status `draft` → PM approves → `approved` |
| `red <behaviour>` | One behaviour row of the approved plan | Test file(s), one behaviour per test, plus the evidence line |
| `green` | The test(s) from the last `red`, after the minimal implementation | Evidence line; output pristine (no warnings, no stack traces) |
| `coverage` | The changed source files of the task | `COVERAGE:` line; gate pass or the uncovered branches |

- `<task>`: kebab-case task id given by the PM (`<slug>-t<n>`), or a short name standalone.
- No code is written before the plan is `approved` (standalone: the user says yes).
- Configuration, markup, styles, generated or vendored code, or a copied template left unmodified carry no unit
  test; `dev-review` grades them.
- Evidence lines, one each (≤ ~100 chars), appended to the plan's `## Evidence`:
  - `TEST-FIRST: <names> before <files>` (`deferred`)
  - `RED: <cmd> exit <code> · <n> failed: <names>` (`strict`)
  - `GREEN: <cmd> exit 0 · <n> passed` (`strict`)
  - `COVERAGE: <cmd> exit 0 · branches <hit>/<total> = <n>% on <k> changed files` (always)

## Modes and commands

`deferred` (default inside a `pm-orchestrate` run) or `strict` (standalone, and always for bug fixes):
[references/tdd.md](references/tdd.md#modes). Commands: the lookup order of `dev-review` `references/check.md`;
for `strict`, narrow to one file or one test with the runner's own filter. Follow the repo's existing test layout,
naming and helpers; read one neighbouring test first.

## References to load

| Situation | File |
| --- | --- |
| The cycle, modes, rationalizations, red flags, when stuck, bug-fix example | [references/tdd.md](references/tdd.md) |
| Writing or changing any test, adding a mock or a helper | [references/writing-good-tests.md](references/writing-good-tests.md) |
| The coverage gate: command per ecosystem, out-of-tree measurement, changed-file scope, statement-only tools | [references/coverage.md](references/coverage.md) |
| Writing the task plan | [templates/task-plan.template.md](templates/task-plan.template.md) |

## Rules

1. Plan first: files, behaviours → test names, coverage scope. The plan cites the SRS rows and design sections it
   implements; a behaviour with no source is a question to the PM, not a guess.
2. SRS and design are read-only. A gap or contradiction → stop that behaviour, report `design gap: <what>` to the
   PM; never patch the document, never code around it.
3. Iron Law, test first: [references/tdd.md](references/tdd.md#the-iron-law).
4. Cycle: RED → GREEN (minimal code) → REFACTOR while green. Never batch several behaviours into one RED.
5. Code written before its test is **deleted**, not adapted, not kept "as reference". Implement again from the
   test.
6. A new test that passes without the code it was written for tests existing behaviour: fix the test.
7. Never edit a test to make a suite green: [references/tdd.md](references/tdd.md#the-iron-law).
8. Mocks and what to assert: [references/writing-good-tests.md](references/writing-good-tests.md) §3–4.
9. Real database for query and migration behaviour:
   [references/writing-good-tests.md](references/writing-good-tests.md) §4.
10. The C1 gate on the task's changed source files: [references/coverage.md](references/coverage.md).
11. Runner unavailable → `pending: <what is missing>`, never `passed`; the task is not done. No coverage tool in
    the repo → `references/coverage.md` §1b.
12. A subagent's "tests pass" is a claim (`pm-orchestrate` rule 4): require command, exit code, test names,
    percentage.
13. Test runs: `strict` red/green and the task-end gate only. No dev server, no browser, no deploy, no
    migration against a shared database, no commit or push unless the PM's brief says so. Leave unrelated
    changes untouched.
14. A task touching UI reads `.howl/ba/DESIGN.md` first and uses only its tokens, components and screens. A
    needed token, component or screen is missing, or the file is absent (legacy root `DESIGN.md`: `ba-ui`) →
    `design gap: <what>` to the PM for `ba-ui` (not installed → the user decides); never invent or edit it.
    Non-UI tasks are not blocked.
15. Each behaviour's seam test drives the seam in the plan's `Seam` column: one of the design's
    `## Test seams` (missing → `design gap:` to the PM, never invented); no design → the dev names it in the
    plan by the same rule and the PM approves it with the plan.

## Done report (< 30 lines)

### Done — implement `<task>`

- Plan `.howl/dev/plans/<task>.md` · mode · files changed.
- `TEST-FIRST:` or `RED:` → `GREEN:` lines; one sub-bullet per behaviour/test name.
- `COVERAGE:` line · gate ✓ | ✗ uncovered branches (`file:line`).
- Refactor done while green, or `none`; `design gap:` and `pending:` items, or none.
- Next: `dev-review` by another dev.
