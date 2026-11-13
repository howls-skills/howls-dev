# Coverage gate (C1 ≥ 90%)

Load for `coverage`. C1 = branch coverage: every outcome of every decision (`if`/`else`, `case`, `&&`/`||`
short-circuit, `?:`, loop entered / skipped) executed by at least one test. Gate: ≥ 90% over the task's changed
source files. Record `COVERAGE: <cmd> exit <code> · branches <hit>/<total> = <n>% on <k> changed files`.

## 1. Resolve the command

Take the first that exists:

1. `.howl/config.yaml` → `commands.coverage` (run from the repo root; must produce a machine-readable report).
2. A coverage caveat in `.howl/dev/project.md`, or `CLAUDE.md` / `AGENTS.md`.
3. The table below, using the runner already configured in the repo. Coverage plugin not installed →
   `pending: install <plugin>` with the exact command; never install it silently.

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

- Package-manager lockfile decides the launcher (`pnpm`, `yarn`, `npm`, `bun`, `uv`, `poetry`); prefer local
  binaries over `npx`.
- Monorepo: run in the affected package only.

## 2. Scope: changed source files

1. Changed files: `git diff --name-only <task base>` plus untracked new files of the task. `<task base>` = the commit of `feat/<slug>` when the PM handed out the
   task brief (pm-orchestrate flow step 3).
2. Keep source files only: drop tests, fixtures, generated, vendored, config, markup, styles.
3. Sum hit / total branches over those files from the report; files with 0 branches count toward nothing.
4. The whole-repo percentage may be reported, but the gate is the changed-file number.

## 3. Below 90%

- List each uncovered branch as `file:line — condition outcome never taken`.
- For each: write the missing test first (`red` → `green`), or delete the branch if no requirement needs it.
- Never: add `/* istanbul ignore */`, `# pragma: no cover`, `@Generated`, exclusions in the coverage config, or
  tests that execute a branch without asserting its outcome.
- Re-run once; still below → report the remaining branches, task stays open.

## 4. Statement-only tools

Go, Rust stable and line-only PHP drivers cannot measure branches. Gate on statements ≥ 90% over the same scope
and write `C1: statement-only (<tool>)` in the evidence; `dev-review` treats it as accepted, not as C1 proven.
