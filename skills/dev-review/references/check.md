# Check — static, unit, coverage, parity

Load for `check`. Runs once per review, in order (loop cap: rule 5). §1 is the single owner of the command lookup
order for every howls skill.

One call does §1–§3 and prints the §5 block: `scripts/check.sh [<dir>] --base <task base> [--set <step>=<cmd>]…
[--build-out <dir>] [--plan]` (exit 0 all green · 1 red, pending or below the gate; command output in the `--log` file
it names). Run `--plan` first to read the resolved commands and hints.

## 1. Resolve commands

Owner of the lookup: `<lib>/resolve-cmds.mjs [<dir>] [--json]` (`<lib>` = `../howls-lib/scripts` beside this skill;
`HOWLS_LIB` overrides). Per step `lint`, `typecheck`, `build`, `test`, `coverage` it takes `.howl/config.yaml`
`commands.<step>` (run from the repo root), else the manifest of `<dir>` (`package.json` with the lockfile's runner
and local binaries, `pyproject.toml`/`setup.cfg`, Maven, Gradle, `go.mod`, `Cargo.toml`, `Makefile`; coverage per
`dev-implement` `references/coverage.md` §1). Values: a command · `pending` · `n/a (compile)`.

Judgment the script leaves to you:

- `hint` lines are the Run & verify caveats of `.howl/dev/project.md` and commands named in `CLAUDE.md` /
  `AGENTS.md`. A caveat that applies wins over the resolved command: pass it with `check.sh --set <step>=<cmd>`.
- Monorepo: run per affected package (from the diff) — one `check.sh <package dir>` each — not the whole workspace,
  unless the config says otherwise.
- `pending` is reported as `pending: no <step> command`. Never add a script or install a tool; the one
  exception is the out-of-tree coverage measurement (`dev-implement` `references/coverage.md` §1b).

## 2. Static and unit tests

`check.sh` runs lint → typecheck → build → test → coverage and records each command with its exit code.

- Lint or typecheck fails → collect the findings, continue to the next step only if it can still run. Never
  disable a rule.
- Dependencies not installed, offline, database missing → `pending: <what is missing>` and the exact command the
  owner must run.
- Output must be pristine: a passing suite that prints stack traces or new warnings is a `block`.
- The test count vs the `TEST-FIRST:` / `RED:` lines in the task plan's Evidence is the TDD trail (`dev-implement`).
- Coverage: the C1 gate (`dev-implement` `references/coverage.md`); below → `block` listing the uncovered branches.
  No tool in the repo, or `statement-only` reported: its §1b and §4.

## 3. Production parity

`check.sh` greps the build output (`dist`/`build`/`out` of the build step, or `--build-out`) for dev hosts, the Vite/webpack
dev client, `ws://` and `debugger;`, and counts shipped source maps. Any match → `block`. Still yours: no sensitive
source map shipped; asset base path is relative or matches the deploy origin; no secret or `.env` value inlined
(`grep -rIn` for the env var names from `.howl/dev/project.md`).

## 4. Evidence by change type

A touched row without its unit evidence → `block`, one finding per row. A seam test with real dependencies is
evidence for every row it exercises.

| Change type | Minimum unit evidence |
| --- | --- |
| Domain / service logic | Invariants, authorization, transitions, conflict/idempotency |
| Query / storage | Real-engine tests (`dev-implement` `references/writing-good-tests.md` §4): scope, pagination/sort, unique constraints |
| API handler | Status/body/error mapping, validation, authn/authz (service stubbed) |
| UI component | States (`loading/empty/error/saving`), `allowedActions` gating, error mapping |

A `pending` query row is graded `block` until the owner runs the named command. Running the app, browser checks
and acceptance belong to `tester-run`; pipelines and deploys to howls-devops.

## 5. Report

`check.sh` prints the block; fill the two lines it cannot know, then copy it into the Check table of the review file:

- `unit: … · trail: reviewer` → `trail ✓` or the missing `TEST-FIRST:` / `RED:` lines (§2).
- `evidence: <reviewer — check.md §4>` → `<change type> ✓ …` or `pending: <row — command for the owner>`.
- An `output not pristine` sub-bullet is a `block` once the log confirms a stack trace or a new warning.

Each bullet under 100 characters. A failed step is said plainly — never "basically works".
