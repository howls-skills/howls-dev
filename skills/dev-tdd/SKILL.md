---
name: dev-tdd
description: 'Test-first gate for any language — write the test before the production code (`red`), make it pass with the minimal change (`green`), refactor while green; owns every rule for writing tests (name the break, hand-derived expectations, mock only at process boundaries, table-driven matrices, mutation check). Modes: `deferred` (tests written first, run once at the end by dev-verify) and `strict` (each test seen failing, then passing). Use before any logic is written or changed — feature, bug fix, behaviour refactor — or when asked "TDD", "viết test trước", "red green". Commands: `red <task|behaviour>` · `green`. Not for: test-case documents from a spec (ba-test-cases), lint/build/runtime evidence (dev-verify), config/markup/style changes with no logic.'
argument-hint: "red <task|behaviour> | green"
---

# Test-driven development

Runs inside every implementation task before the production edit (`red`), and after the minimal code (`green`).
Owns tests only: never writes the feature beyond the minimal code, never relaxes a rule to make a suite green.

## When to use

- Before any **logic** is written or changed: feature, bug fix (after `dev-debug` names the regression test),
  behaviour refactor.
- Not for: configuration, markup, styles, generated or vendored code, or a copied template left unmodified —
  those are graded as evidence by `dev-verify`.
- Not for: writing the test-case document of a spec — that is `ba-test-cases` (when installed). When
  `.howl/ba/test-cases/<slug>.md` exists, `red` takes its behaviours from its rows.

## Modes

| Mode | `red` | `green` | Evidence |
| --- | --- | --- | --- |
| `deferred` (default inside a `pm-hub` run) | Write the test. Do not run it. | Minimal code; the run's single `dev-verify test` pass runs everything | `TEST-FIRST:` line + the end-of-run log |
| `strict` (default standalone; always for bug fixes) | Write and run: must fail for the stated reason | Run the same command: must pass | `RED:` → `GREEN:` lines |

The caller picks the mode (`pm-hub` records it in the run ledger); the user can always ask for `strict`. Details
and outcomes: [references/tdd.md](references/tdd.md#modes).

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `red <task\|behaviour>` | One behaviour from the plan task, a test-case row, or the diagnosis | Test file(s), one behaviour per test, plus the evidence line |
| `green` | The test(s) from the last `red`, after the minimal implementation | Evidence line; output pristine (no warnings, no stack traces) |

Evidence lines, one line each (≤ ~100 chars; more than 3 test names → sub-bullets):

- `TEST-FIRST: <names> before <files>` (`deferred`)
- `RED: <cmd> exit <code> · <n> failed: <names>` (`strict`)
- `GREEN: <cmd> exit 0 · <n> passed` (`strict`)

They go into the run ledger `.howl/pm/runs/<slug>.md` when `pm-hub` has a run open, otherwise into the done
report.

## Finding the test command

The test runner and file conventions are detected, never assumed: `.howl/config.yaml` `commands.test`, then
`.howl/dev/project.md` caveats, then `CLAUDE.md` / `AGENTS.md`, then the manifest (resolution table:
`dev-verify`). For `strict`, narrow to one file or one test with the runner's own filter. Follow the repo's
existing test layout, naming and helpers; read one neighbouring test before writing the first.

## References to load

| Situation | File |
| --- | --- |
| The cycle, modes, rationalizations, red flags, when stuck, bug-fix example | [references/tdd.md](references/tdd.md) |
| Writing or changing any test, adding a mock or a helper | [references/writing-good-tests.md](references/writing-good-tests.md) |

## Rules

1. Iron Law: **no production logic without its test written first**. `strict` adds "seen failing first". No
   exception without an explicit user decision.
2. Cycle: RED → GREEN (minimal code) → REFACTOR while green. Never batch several behaviours into one RED.
3. Code written before its test is **deleted**, not adapted, not kept "as reference". Implement again from the
   test.
4. A new test that passes without the code it was written for tests existing behaviour: fix the test.
5. Never edit a test, loosen an assertion, add a skip or widen a matcher to make a suite green. Fix the code.
6. Never assert on a mock's own behaviour; assert what the real component does.
7. One behaviour per test. The name states the break it catches; `and` in a name means split it.
8. Real code over mocks. Mock only at process boundaries: network, database, clock, filesystem, randomness.
   The authorization component is never mocked in its own rules' tests.
9. Query and migration behaviour need the real database engine; an in-memory substitute or mocked driver is
   `pending`, naming the command the owner must run.
10. Runner unavailable (dependencies missing, no database) → `pending: <what is missing>`, never `passed`.
11. A subagent saying "tests pass" is a claim, not evidence: require command, exit code and test names.
12. No build, test run or dev server between plan approval and the end-of-run verify, except `strict` runs of the
    test under work.
13. Do not commit, push, package, deploy or run migrations against a shared database. Leave unrelated changes
    untouched.

## Done report (< 30 lines)

### Done — tdd

- Mode · `TEST-FIRST:` or `RED:` → `GREEN:` lines.
- Behaviours covered, one sub-bullet per test name.
- Refactor done while green, or `none`.
- `pending:` items and what they need, or none.
- Next phase.

## Previous / next phase

- Before: `pm-hub` plan task, `ba-test-cases` rows, or `dev-debug` (regression test name).
- After: minimal implementation of the task; `dev-verify test` once at the end of the run.
