# Check — static, unit, coverage, parity

Load for `check`. Runs once per review, in order (loop cap: rule 5). Record every command and exit code. §1 is the
single owner of the command lookup order for every howls skill.

## 1. Resolve commands

For each step `lint`, `typecheck`, `build`, `test`, `coverage`, take the first that exists (`coverage` manifest
table: `dev-implement` `references/coverage.md`):

1. `.howl/config.yaml` → `commands.<step>` (run from the repo root).
2. A run/verify caveat in `.howl/dev/project.md` (the non-obvious invocation wins over the obvious one).
3. `CLAUDE.md` / `AGENTS.md` instructions naming the command.
4. Manifest scripts and build files:

| Signal | lint | typecheck | build | test |
| --- | --- | --- | --- | --- |
| `package.json` scripts | `lint` | `typecheck` / `type-check`, else `tsc --noEmit` via the local binary when `tsconfig.json` exists | `build` | `test` |
| `pyproject.toml` / `setup.cfg` | configured `ruff` / `flake8` | configured `mypy` / `pyright` | — | `pytest` |
| `pom.xml` / `build.gradle*` | configured checkstyle/spotless task | (compile) | `mvn -q compile` / `./gradlew build -x test` | `mvn -q test` / `./gradlew test` |
| `go.mod` | `go vet ./...` | (compile) | `go build ./...` | `go test ./...` |
| `Cargo.toml` | `cargo clippy` | (compile) | `cargo build` | `cargo test` |
| `Makefile` | target `lint` | target `typecheck` | target `build` | target `test` |

- Package-manager lockfile decides the runner (`pnpm`, `yarn`, `npm`, `bun`, `uv`, `poetry`); prefer local
  binaries (`./node_modules/.bin/…`) over `npx`, which can pick a wrong hoisted binary.
- Monorepo: run per affected package (from the diff), not the whole workspace, unless the config says otherwise.
- Nothing found for a step → `pending: no <step> command`. Never add a script or install a tool; the one
  exception is the out-of-tree coverage measurement (`dev-implement` `references/coverage.md` §1b).

## 2. Static and unit tests

Run in order: lint → typecheck → build → test → coverage.

- Lint or typecheck fails → collect the findings, continue to the next step only if it can still run. Never
  disable a rule.
- Dependencies not installed, offline, database missing → `pending: <what is missing>` and the exact command the
  owner must run.
- Output must be pristine: a passing suite that prints stack traces or new warnings is a `block`.
- The test count vs the `TEST-FIRST:` / `RED:` lines in the task plan's Evidence is the TDD trail (`dev-implement`).
- Coverage: the C1 gate (`dev-implement` `references/coverage.md`); below → `block` listing the uncovered branches.
  No tool in the repo, or `statement-only` reported: its §1b and §4.

## 3. Production parity

When a build produced client assets or a bundle, grep the output directory:

```sh
grep -rInE 'localhost|127\.0\.0\.1|0\.0\.0\.0|@vite/client|webpack-dev-server|ws://|__vite_ping|debugger;' <build-output-dir>
```

Any match in a production asset → `block`. Also: no sensitive source map shipped; asset base path is relative
or matches the deploy origin; no secret or `.env` value inlined (`grep -rIn` for the env var names from
`.howl/dev/project.md`).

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

```md
### Check — <scope>

- static: lint · typecheck · build
  - `<cmd>` → exit 0
- unit: <n> passed · trail ✓ | pending: <missing>
  - `<cmd>` → exit 0
- coverage: C1 <hit>/<total> = <n>% on <k> changed files ✓ | ✗ [(out-of-tree <tool>)] | statement-only (<tool>)
- parity: grep dev hosts → 0 match | n/a (no build output)
- evidence: <change type> ✓ … | pending: <row — command for the owner>
- remaining: none | <list>
```

Each bullet under 100 characters. A failed step is said plainly — never "basically works".
