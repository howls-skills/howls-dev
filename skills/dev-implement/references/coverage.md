# Coverage gate (C1 ≥ 90%)

Owner of the C1 gate. C1 = branch coverage: every outcome of every decision (`if`/`else`, `case`, `&&`/`||`
short-circuit, `?:`, loop entered / skipped) executed by at least one test. Gate: ≥ 90% over the task's changed
source files (§2). Record the `COVERAGE:` evidence line.

## 1. Resolve the command

Lookup order, launcher and monorepo rules: `dev-review` `references/check.md` §1 (key `commands.coverage`; it must
produce a machine-readable report). Manifest step: this table, with the runner already configured. No branch tool
in the repo → measure out of tree (§1b); `pending` only when §1b itself cannot run.

`resolve-cmds.mjs` (`dev-review` `references/check.md` §1) already emits the Jest, Vitest, c8, pytest-cov, JaCoCo and Go
rows when the tool is in the manifest; the other rows are yours to apply.

| Ecosystem / runner | Command (branch coverage, machine-readable report) | Branch numbers in |
| --- | --- | --- |
| Jest | `jest --coverage --coverageReporters=json-summary --coverageReporters=lcov` | `coverage/coverage-summary.json` → `branches`; lcov `BRF`/`BRH` per file |
| Vitest | `vitest run --coverage --coverage.reporter=json-summary --coverage.reporter=lcov` | same as Jest |
| Node test runner | `c8 --reporter=lcov --reporter=json-summary node --test` | same as Jest |
| pytest | `pytest --cov=<pkg> --cov-branch --cov-report=json` | `coverage.json` → `files[<f>].summary.covered_branches` / `num_branches` |
| Maven + JaCoCo | `mvn -q verify` with the `jacoco-maven-plugin` `report` goal | `target/site/jacoco/jacoco.xml` → `<counter type="BRANCH">` per `<sourcefile>` |
| Gradle + JaCoCo | `./gradlew test jacocoTestReport` (XML report enabled) | `build/reports/jacoco/test/jacocoTestReport.xml` → `BRANCH` counter |
| .NET (coverlet) | `dotnet test --collect:"XPlat Code Coverage"` | Cobertura XML → `branch-rate`, `condition-coverage` per line |
| PHPUnit | `XDEBUG_MODE=coverage phpunit --path-coverage --coverage-clover clover.xml` | Clover/Cobertura branch counts (Xdebug only; PCOV is line-only) |
| Ruby (SimpleCov) | `enable_coverage :branch` in the helper, then the suite | `coverage/.resultset.json` → `branches` |
| C / C++ (gcov) | `gcovr --branches --json-summary` | `files[].branch_covered` / `branch_total` |
| Go | `go test -coverprofile=cover.out ./...` | **statement-only** |
| Rust | `cargo llvm-cov --json` (`--branch` needs nightly) | **statement/region-only** on stable |

## 1b. No tool in the repo: measure out of tree

The measurement never changes what is committed.

- Maven: run the plugin by its coordinates, no `pom.xml` edit:
  `mvn -q org.jacoco:jacoco-maven-plugin:<latest release>:prepare-agent test org.jacoco:jacoco-maven-plugin:<same>:report`
  → `target/site/jacoco/jacoco.xml`.
- Jest / Vitest / Node: copy `<manifest>` and `<lockfile>` to a temp directory, install the runner's coverage
  provider at the runner's own version into the task worktree
  (`<package manager> add -D <provider>@<runner version>`), run the §1 command, then copy both files back.
- Any other ecosystem of §1: the same pattern — a one-off invocation that needs no manifest change when the tool has
  one, else copy aside, install, measure, copy back.
- After measuring, `git diff --stat` shows manifest and lockfile exactly as before the measurement and no report
  file is staged.
- The tool cannot be fetched (offline, registry refused) → `pending: <the install error>`; the task stays open.
- Evidence: `C1: <n>% (out-of-tree <tool>)`, and one open question in the return:
  `Recommended: add <tool> to the repo's coverage gate (devops-pipeline)`.

## 2. Scope: changed source files

After the §1 command, one call computes the gate:
`<lib>/c1-gate.mjs --base <task base> [--report <file>] [--dir <package>] [--cmd "<§1 command>"]`
(`<lib>` = `../howls-lib/scripts` beside this skill; `HOWLS_LIB` overrides). `<task base>` = the commit of
`feat/<slug>` when the PM handed out the task brief (pm-orchestrate flow step 3).

- Scope = `git diff --name-only <task base>` plus untracked files, source only (tests, fixtures, generated,
  vendored, config, markup, styles dropped); hit/total branches summed from lcov, `coverage-summary.json`,
  coverage.py JSON or JaCoCo XML (found under `coverage/`, `target/`, `build/` when `--report` is omitted).
- Output, exit 0 / 1: `COVERAGE: … = n% on k changed files ✓` (copy it as the evidence line) ·
  `✗` with `file:line` per uncovered branch (§3) · `C1: n/a (…)` passes · `C1: pending (…)` = no or unsupported
  report (Cobertura, Clover, SimpleCov, gcovr, Go) — read that report by hand with the same scope.
- `not in report: <file>` = a changed source file no test loaded; decide whether it is really source (a script
  with its own logic under `tests/` is) and, if so, test it.
- The whole-repo percentage may be reported, but the gate is the changed-file number.

## 3. Below the gate

- List each uncovered branch as `file:line — condition outcome never taken`.
- For each: write the missing test first (`red` → `green`), or delete the branch if no requirement needs it.
- Never: add `/* istanbul ignore */`, `# pragma: no cover`, `@Generated`, exclusions in the coverage config, or
  tests that execute a branch without asserting its outcome.
- Re-run once; still below → report the remaining branches, task stays open.

## 4. Statement-only tools

Go, Rust stable and line-only PHP drivers cannot measure branches. Gate on statements at the same threshold and
scope and write `C1: statement-only (<tool>)` in the evidence; `dev-review` treats it as accepted, not as C1 proven.
Only these tools: `statement-only` or an estimate for an ecosystem with a branch tool in §1 is a `block` in
`dev-review check`, which measures it per §1b.
