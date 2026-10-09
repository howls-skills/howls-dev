---
name: dev-implement
description: 'Dev role: implements one assigned task — writes the task plan `.howl/dev/plans/<task>.md` for the PM to approve, then codes it test-first (`red` → minimal `green` → refactor) with unit tests, and closes it only when branch coverage (C1) of the changed source files is ≥ 90%. Owns every rule for writing unit tests (name the break, hand-derived expectations, mock only at process boundaries, table-driven matrices, mutation check) and the per-ecosystem coverage commands. Modes: `deferred` (tests written first, run once at the task-end gate) and `strict` (each test seen failing, then passing). Use for any feature task, behaviour refactor or logic change, or when asked "implement task", "TDD", "viết test trước", "red green", "coverage". Commands: `plan <task>` · `red <behaviour>` · `green` · `coverage`. Not for: SRS or design (ba-srs, ba-design), blackbox test cases or runs (tester-testcase, tester-run), cross-review and the lint/typecheck/build check (dev-review), fixing a bug batch (dev-bugfix), CI or deploy (devops-pipeline, devops-deploy).'
argument-hint: "plan <task> | red <behaviour> | green | coverage"
---

# Implement a task

One assigned task, end to end: plan → tests first → minimal code → refactor → coverage gate. Never widens the
task, never edits the SRS or the design, never relaxes a rule to make a suite green.

Project overrides: if `.claude/skills/dev-implement-x-*/SKILL.md` exists in the project, read it first; its
rules win over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

## When to use

- A task assigned by `pm-orchestrate` (or the user): feature slice, behaviour refactor, any logic change.
- A bug fix outside a tester batch (a batch goes to `dev-bugfix`, which uses this skill's `strict` cycle).
- Not for: configuration, markup, styles, generated or vendored code, or a copied template left unmodified —
  those carry no unit test and are graded by `dev-review`.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `plan <task>` | The task from the PM, `.howl/ba/srs/<slug>.md`, `.howl/ba/design/<slug>.md`, `.howl/ba/DESIGN.md` (UI tasks), `.howl/dev/project.md` | `.howl/dev/plans/<task>.md` per [templates/task-plan.template.md](templates/task-plan.template.md), status `draft` → PM approves → `approved` |
| `red <behaviour>` | One behaviour row of the approved plan | Test file(s), one behaviour per test, plus the evidence line |
| `green` | The test(s) from the last `red`, after the minimal implementation | Evidence line; output pristine (no warnings, no stack traces) |
| `coverage` | The changed source files of the task | `COVERAGE:` line; gate pass or the uncovered branches |

- `<task>`: kebab-case task id given by the PM (`<slug>-t<n>`), or a short name standalone.
- No code is written before the plan is `approved` (standalone: the user says yes).
- Evidence lines, one each (≤ ~100 chars), appended to the plan's `## Evidence`:
  - `TEST-FIRST: <names> before <files>` (`deferred`)
  - `RED: <cmd> exit <code> · <n> failed: <names>` (`strict`)
  - `GREEN: <cmd> exit 0 · <n> passed` (`strict`)
  - `COVERAGE: <cmd> exit 0 · branches <hit>/<total> = <n>% on <k> changed files` (always)

## Modes

| Mode | `red` | `green` | Evidence |
| --- | --- | --- | --- |
| `deferred` (default inside a `pm-orchestrate` run) | Write the test. Do not run it. | Minimal code; the task-end `coverage` run executes everything | `TEST-FIRST:` + `COVERAGE:` |
| `strict` (default standalone; always for bug fixes) | Write and run: must fail for the stated reason | Run the same command: must pass | `RED:` → `GREEN:` + `COVERAGE:` |

Details and outcomes: [references/tdd.md](references/tdd.md#modes).

## Finding the commands

`.howl/config.yaml` `commands.test` / `commands.coverage` first (schema: howls-dev README), then
`.howl/dev/project.md` caveats, then `CLAUDE.md` / `AGENTS.md`, then the manifest
([references/coverage.md](references/coverage.md)). For `strict`, narrow to one file or one test with the runner's
own filter. Follow the repo's existing test layout, naming and helpers; read one neighbouring test first.

## References to load

| Situation | File |
| --- | --- |
| The cycle, modes, rationalizations, red flags, when stuck, bug-fix example | [references/tdd.md](references/tdd.md) |
| Writing or changing any test, adding a mock or a helper | [references/writing-good-tests.md](references/writing-good-tests.md) |
| The coverage gate: command per ecosystem, changed-file scope, statement-only tools | [references/coverage.md](references/coverage.md) |
| Writing the task plan | [templates/task-plan.template.md](templates/task-plan.template.md) |

## Rules

1. Plan first: files, behaviours → test names, coverage scope. The plan cites the SRS rows and design sections it
   implements; a behaviour with no source is a question to the PM, not a guess.
2. SRS and design are read-only. A gap or contradiction → stop that behaviour, report `design gap: <what>` to the
   PM; never patch the document, never code around it.
3. Iron Law: **no production logic without its test written first**. `strict` adds "seen failing first". No
   exception without an explicit user decision.
4. Cycle: RED → GREEN (minimal code) → REFACTOR while green. Never batch several behaviours into one RED.
5. Code written before its test is **deleted**, not adapted, not kept "as reference". Implement again from the
   test.
6. A new test that passes without the code it was written for tests existing behaviour: fix the test.
7. Never edit a test, loosen an assertion, add a skip or widen a matcher to make a suite green. Fix the code.
8. Never assert on a mock's own behaviour; assert what the real component does. Mock only at process
   boundaries: network, database, clock, filesystem, randomness. The authorization component is never mocked in
   its own rules' tests.
9. Query and migration behaviour need the real database engine; an in-memory substitute or mocked driver is
   `pending`, naming the command the owner must run.
10. Coverage gate: branch coverage (C1) of the task's changed source files ≥ 90%, measured by the command in
    [references/coverage.md](references/coverage.md). Below → add tests for the uncovered branches (test-first
    rules still apply) or delete the dead branch. Never add an exclusion, pragma or ignore to pass. A
    statement-only tool → gate on statements ≥ 90% and write `C1: statement-only (<tool>)`.
11. Runner or coverage tool unavailable → `pending: <what is missing>`, never `passed`; the task is not done.
12. A subagent saying "tests pass" is a claim, not evidence: require command, exit code, test names, percentage.
13. Test runs: `strict` red/green and the task-end gate only. No dev server, no browser, no deploy, no
    migration against a shared database, no commit or push unless the PM's brief says so. Leave unrelated
    changes untouched.
14. A task touching UI reads `.howl/ba/DESIGN.md` first and uses only its tokens, components and screens. A
    needed token, component or screen is missing → do not invent it; report `design gap: <what>` to the PM to
    route to `ba-ui` (howls-ba; not installed → the user decides). Never edit `DESIGN.md`. No `.howl/ba/DESIGN.md`
    (a legacy root `DESIGN.md` is read but reported for `ba-ui` to move) → note it and ask the PM for `ba-ui`
    `design init`; non-UI tasks are not blocked.

## Done report (< 30 lines)

### Done — implement `<task>`

- Plan `.howl/dev/plans/<task>.md` · mode · files changed.
- `TEST-FIRST:` or `RED:` → `GREEN:` lines; one sub-bullet per behaviour/test name.
- `COVERAGE:` line · gate ✓ | ✗ uncovered branches (`file:line`).
- Refactor done while green, or `none`; `design gap:` and `pending:` items, or none.
- Next: `dev-review` by another dev.

## Previous / next phase

- Before: `pm-orchestrate` assigns the task after Gate 1 (SRS + design from `ba-srs`, `ba-design`); `dev-codemap`
  for the map; `dev-bugfix` hands over a regression test name.
- After: `dev-review` (another dev) → merge → `devops-deploy` to test (howls-devops) → `tester-run` (howls-tester).
