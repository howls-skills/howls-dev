# Test — static, parity, runtime

Load for `test`. §1–§3 run once, at the end of the run. §4 runs only with `--runtime`. The loop is capped:
1 inspect pass → 1 fix pass → 1 confirmation pass. Record every command and exit code.

## 1. Resolve commands

For each step `lint`, `typecheck`, `build`, `test`, in this order, take the first that exists:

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
- Nothing found for a step → `pending: no <step> command`. Never add a script or install a tool.

## 2. Static and tests

Run in order: lint → typecheck → build → test.

- Lint or typecheck fails → collect the findings, continue to the next step only if it can still run, then go to
  §5. Never disable a rule.
- Dependencies not installed, offline, database missing → `pending: <what is missing>` and the exact command the
  owner must run.
- Output must be pristine: a passing suite that prints stack traces or new warnings is a `should`.
- The test count of this run vs the `TEST-FIRST:` / `RED:` lines in the run ledger is the TDD trail (`dev-tdd`).

## 3. Production parity

When a build produced client assets or a bundle, grep the output directory:

```sh
grep -rInE 'localhost|127\.0\.0\.1|0\.0\.0\.0|@vite/client|webpack-dev-server|ws://|__vite_ping|debugger;' <build-output-dir>
```

Any match in a production asset → `block`. Also: no sensitive source map shipped; asset base path is relative
or matches the deploy origin; no secret or `.env` value inlined (`grep -rIn` for the env var names from
`.howl/dev/project.md`).

## 4. Runtime (`--runtime` only)

Needs a running app (dev server or deployed URL) and a browser automation tool (chrome-devtools or Playwright
MCP). Ask for the URL if unknown. Nothing available → `runtime: pending — needs <what>`.

One combined pass per changed screen:

1. Navigate, wait for the screen root.
2. Console: every uncaught error, framework warning or failed chunk/locale load is a finding; record counts.
   An error whose mechanism is unclear goes to `dev-debug` with the console line and the failing request — never
   guessed at here.
3. Network: failing requests, requests to a dev host, missing credentials.
4. Snapshot: labels translated (no raw keys), accessible names on icon buttons.
5. Screenshots at 1440 / 900 / 560 widths; save the paths.
6. Smoke: open/close the main dialog (`Esc` closes, focus returns); empty-filter state; a `403` path with an
   under-privileged account or a direct API call; a `409` path with a stale version.

## 5. Fix batch

Gather all findings from §2–§4, fix in one pass (only what the run owns), re-run the failed steps once. Leave the
rest under `remaining:`.

## 6. Evidence by change type

A touched row without its evidence → `block`, one finding per row.

| Change type | Minimum evidence |
| --- | --- |
| Domain / service logic | Unit tests for invariants, authorization, transitions, conflict/idempotency |
| Query / storage | Tests against the real database engine (not an in-memory substitute): scope, pagination/sort, unique constraints, no N+1 |
| API endpoint | Status/body/error mapping, validation, authn/authz, backward compatibility |
| Migration | Clean run and upgrade from the latest release on the target engine; never edited after release |
| Job / integration | Timeout, retry, duplicate delivery, partial failure, resume |
| UI | States (`loading/empty/error/saving`), `allowedActions` gating, error mapping |
| Packaging / deploy | The artifact contains what the runtime loads; health check; post-deploy chain from `dev-architecture` |

An in-memory database or mocked driver for the query/migration rows is `pending`, and `pending` on those rows is
graded `block` until the owner runs the named command.

## 7. Report

```md
### Verify — <scope>

- static: lint · typecheck · build
  - `<cmd>` → exit 0
- tests: <n> passed · trail ✓ | pending: <missing>
  - `<cmd>` → exit 0
- parity: grep dev hosts → 0 match | n/a (no build output)
- runtime: <url> · console errors 0 · screenshots <paths> | skipped (no --runtime) | pending: <missing>
- evidence: <change type> ✓ … | pending: <row — command for the owner>
- remaining: none | <list>
```

Each bullet under 100 characters. A failed step is said plainly — never "basically works".
