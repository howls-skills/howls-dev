# The project map

Owner of the shape of `.howl/dev/project.md`, the staleness rule other skills read, the consumers that depend
on it, and the five subagent briefs. Load before writing or refreshing the map.

## Section order (fixed)

`.howl/dev/project.md` has exactly these sections, in this order, ≤ 120 lines including frontmatter. A section
that does not apply says `none found` in one line.

| # | Section | Content | Cap |
| --- | --- | --- | --- |
| 1 | Orientation | What the project does, ≤ 3 lines, plus where the business logic lives | 4 lines |
| 2 | Modules & entry points | One row per module/package/workspace: path, manifest, what it ships, entry file | 8 rows |
| 3 | Server map | `Endpoint / handler \| Route \| Service \| Storage \| Entity / model \| Table \| Migration` | 20 rows |
| 4 | Client map | `Screen \| File \| Route / mount \| Service \| API call \| i18n namespace` | 20 rows |
| 5 | Runtime & wiring | Config/env, registration/DI, jobs, deploy/CI — one row each that matters | 12 rows |
| 6 | Run & verify caveats | Non-obvious invocations only; each line is a command plus why the obvious one fails | 8 lines |
| 7 | Conventions that differ from the ecosystem default | Departures, each with the path that proves it | 8 lines |
| 8 | Known pitfalls | Lesson ids from `.howl/pm/study/index.md`; `none yet` otherwise | 6 lines |
| 9 | Open questions | What the fan-out could not resolve, each with the path that would answer it | 3 lines |

- Server map: one row per endpoint group or handler. A cell nobody could verify is `—`, never a guess.
  Authorization rows get `Route` = `—` and the capability they enforce in `Service`.
- Client map: one row per screen or dialog. Shared components are listed once, under the table.
- A CLI, library or worker without HTTP: the Server map rows are commands / public functions / consumers
  instead of routes; keep the columns, rename nothing.

## Staleness rule

The map is stale when **any** of these holds; `pm-orchestrate` (or the user) then runs `dev-codemap learn --refresh`:

1. `.howl/dev/project.md` is missing.
2. `verified_sha` is more than 30 commits behind `HEAD`.
3. A path named in the map no longer exists.

Check: `<lib>/git-stale.sh stale .howl/dev/project.md` → `FRESH: …` (exit 0) or `STALE: <reasons>` plus one
`UNRESOLVED`/`BADLINE` line per dead path (exit 1). `verified_sha … unknown to git` (rebased away) → full `learn`.

`--refresh` procedure:

- `<lib>/git-stale.sh changed <verified_sha>` → `D` / `R old -> new` lines: drop dead rows, rewrite renamed ones;
  `A` / `M` lines: decide which of the five scopes own the changed files.
- Re-run **only** those scopes → bump `verified_at` and `verified_sha`.

## Consumers

| Consumer | What it reads | Why it breaks without it |
| --- | --- | --- |
| `pm-orchestrate` | Module count, known screens/endpoints | Sizing degenerates to guessing blast radius |
| `ba-srs` | Existing entities, screens, endpoints | Re-specifies what already exists |
| `ba-design` | The module layout actually in use | Writes an ADR against the wrong layout |
| `dev-implement` | Modules, conventions, test layout | Plans a task against the wrong module |
| `dev-bugfix` | The chain the symptom sits on | Re-explores the repo for every bug |
| `dev-review` | Run & verify caveats | Runs the obvious command that is known to fail |
| `dev-docs` | Rows for the feature, modules, caveats | README and flow docs re-explore or invent |

## The five subagent briefs

Copy verbatim into an `Explore` agent (fast read-only model), replacing `<dir>` only. Launch all in one message.
Never add a sixth.

### 1 · Build & modules

```text
Goal: map how <dir> builds, and nothing else.
Scope: root and nested manifests (package.json, pnpm-workspace.yaml, pyproject.toml, setup.cfg, pom.xml,
    build.gradle*, go.mod, Cargo.toml, *.csproj, Gemfile, composer.json), Makefile, Dockerfile,
    .nvmrc/.tool-versions/.python-version, CI workflow files, CLAUDE.md, AGENTS.md.
Do: list modules/packages/workspaces (path, name, what it ships), pinned toolchain versions and where they
    are declared, build/test/lint scripts.
Also: note any invocation that is NOT obvious from the scripts — a broken hoisted binary, a profile or env
    var that must be set, a module that must be built before another.
Do not: run any build, install anything, read source files, or describe a module beyond one clause.
Return ≤40 lines, each `path:line — role`. No file dumps.
```

### 2 · Server map

```text
Goal: map the server/back-end side of <dir> as pointers.
Scope: server source directories, route/controller/handler files, service layer, repositories/DAOs/ORM
    models, migration directory, authorization code.
Do: (a) the entry/bootstrap file and where routes or handlers are registered;
    (b) each endpoint group or handler: file, route (method + path), the service it calls, that service's
        storage access, the entity/model, the table or collection;
    (c) the migration tool, its directory, and the migration count;
    (d) the authorization layer and the capability each guarded handler enforces.
Do not: read a function body beyond its signature and first call, or describe business rules.
Return ≤40 lines, each `path:line — role`. Unresolved link → write `—`, never a guess.
```

### 3 · Client map

```text
Goal: map the client/front-end side of <dir> as pointers.
Scope: client source directories, router config, API client, state stores, locale/i18n files, any
    design-system or style-token document.
Do: (a) the entry file and how the app mounts;
    (b) one line per screen or dialog: file, how it is reached (route), the service it calls;
    (c) the API client file and the base URL/path it builds;
    (d) i18n namespaces and the locale files that define them;
    (e) shared UI components, once each;
    (f) any design-token or style-guide document: path only.
Do not: read templates in full, quote CSS, or list every file.
Return ≤40 lines, each `path:line — role`.
```

### 4 · Runtime & wiring

```text
Goal: map how <dir> is configured and wired at runtime, as pointers.
Scope: config and env example files, dependency-injection/registration code, scheduled jobs, queue
    consumers, docker/compose files, deploy manifests, CI/CD pipelines.
Do: (a) each config file and the keys that change behaviour (names only, never secret values);
    (b) where components/plugins/routes are registered, with line;
    (c) jobs and consumers with their trigger;
    (d) deploy targets and the pipeline file that ships them.
Flag any name that must match in several places (a route, a queue, an env var) and does not — report the
    mismatch, do not fix it.
Do not: edit anything, print secrets, or validate syntax.
Return ≤40 lines, each `path:line — role`.
```

### 5 · Docs & history

```text
Goal: map the documentation and recent history of <dir> as pointers.
Scope: README*, docs/**, any ADR directory, .howl/**/*.md, CLAUDE.md, AGENTS.md,
    .howl/pm/study/index.md.
Do: (a) one line per document: path — what it is authoritative about;
    (b) existing SRS documents: path and title only;
    (c) ADRs: number, title, status;
    (d) lesson ids already in .howl/pm/study/index.md;
    (e) any caveat CLAUDE.md/AGENTS.md states that is NOT derivable from the repo.
Do not: copy document content or summarise an SRS.
Return ≤40 lines, each `path:line — role`.
```

## Merge and verification, in the main session

1. Concatenate the returns; drop duplicate paths, keeping the more specific line. Add the churn list for scope 5:
   `<lib>/git-stale.sh churn` (top 10 over 6 months, `path — n commits`).
2. Write the draft, then `<lib>/git-stale.sh verify-paths <draft>` from the target repo: every backticked path is
   `test -e`'d from the repo root and every `:line` checked against the file length; commands (tokens with
   spaces), routes, globs, URLs and `@scope` names are skipped. Each `UNRESOLVED` / `BADLINE` → drop the line and
   count it for the done report. Still yours: paths relative to a base declared in the same section (re-check with
   the base prefixed), dotted names that are not files, and `sed -n '<line>p'` where a line number carries meaning.
3. Fill the nine sections in order, respecting every cap; nothing verified → `none found`, never invent.
4. Frontmatter: `verified_at` (ISO date), `verified_sha` (`git rev-parse HEAD`), `stack`, `modules[]`.5. Show the whole document, then write it. Never commit.
