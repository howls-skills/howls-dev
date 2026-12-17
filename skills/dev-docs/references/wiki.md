# Project wiki

Load for `wiki init`, `wiki update`, `wiki page` and for `sync`. The engine is `<lib>/wiki.mjs` (`--help` lists
every option); this file says what to write and in which order. HTML, figure and Vietnamese rules:
`../howls-lib/references/html-doc.md`.

## 1. Pages, evidence and who answers

Page ids are `<section>/<page>`; templates live in [../templates/wiki/](../templates/wiki/wiki.json). "Figure" is the
Mermaid kind `check` requires on an `ok` page (`a|b` = either; on a `draft` page it is only listed as `todo:`). "Ask" names who answers what the repo
cannot tell; everything else comes from the repo and is cited.

| Page | Read | Figure | Never write | Ask |
| --- | --- | --- | --- | --- |
| `overview/index` | README, SRS summaries, the map, API clients and config of external systems | `flowchart` (C4 context) | Internal module names, ambitions as facts | User: goals, scope |
| `overview/status` | Deploy logs (`.howl/devops/`), release notes, CHANGELOG, SRS `status` meta, test reports, flow-doc pitfalls | — | A version no log shows, "stable" without a report | DevOps or user: running version when no log exists |
| `overview/glossary` | SRS term tables, enums, i18n files | — | Translations the code does not use | — |
| `overview/team` | Nothing in the repo is proof; `git shortlog -sne` gives candidate names only | — | Personal phone or address, emails harvested from git, anyone the user did not confirm | User: every row |
| `overview/partners` | Integration clients, `.env.example` names, ADRs | — | Credentials, contract amounts | User: organisation, contact, contract, SLA, escalation |
| `requirements/index` | `.howl/ba/srs/*` (meta and use-case sections) | `flowchart` (use cases) | A use case with neither SRS nor code | User or `ba-srs`: non-functional targets |
| `requirements/roles` | Authorization layer, role enum, seed data, SRS role sections | — | Rules seen only in the UI | — |
| `architecture/index` | Compose and deploy files, manifests, ADRs, the map | `flowchart` (C4 container) | A container no config declares | User: reasons behind constraints with no ADR |
| `architecture/modules` | The map's modules table, real imports | `flowchart` | Dependencies guessed from folder names | — |
| `architecture/database` | Migrations, ORM models, `.howl/ba/design/*` | `erDiagram` | Row values, connection strings | — |
| `architecture/api` | Routes, OpenAPI file, auth middleware, API clients, flow docs | `sequenceDiagram` | Tokens, keys, real request bodies with personal data | — |
| `architecture/security` | Auth code, `.env.example` (names), ADRs, review reports | — | Any secret value; a working exploit for an open hole | User: data retention |
| `code/index` | The map, manifests, `.howl/config.yaml` | — | Versions not read from a manifest | — |
| `code/conventions` | CLAUDE.md, AGENTS.md, lint and format configs, `git log` | — | Rules the code does not follow | — |
| `operations/index` | Compose files, deploy scripts, CI config, `.env.example`, `.howl/config.yaml`, deploy logs | `flowchart` (deployment) | A value from any `.env*`, private keys, passwords | User or DevOps: hosts and URLs absent from the repo, access process |
| `operations/deploy` | CI workflows, deploy scripts, `devops-pipeline` / `devops-deploy` output | `flowchart` | A command never run, presented as tested | — |
| `operations/runbook` | Incident and deploy logs, backup scripts, cron, fix batches | `flowchart` (incident) | "Restore works" with no restore date | User: backup schedule, retention, severity scale, on-call |
| `operations/monitoring` | Monitoring config, `devops-monitor` output, health endpoints | — | Dashboards or alerts that do not exist | User: alert recipients |
| `quality/index` | Test folders, CI, coverage reports, tester checklists and reports | — | A coverage figure without its report | — |
| `quality/load` | Load scripts and their result files; limits set in code or config (pool size, rate limits, upload size) | — (`xychart-beta` as soon as one dated run exists) | Any number without a dated run | User: targets; whoever ran the test: results |
| `guides/index` | README, manifests, `.env.example`, `.howl/config.yaml` | — | A step shown as tested when nobody ran it on a clean checkout (say "chưa chạy lại") | — |
| `guides/user` | SRS screens, the UI, tester evidence screenshots | — (real screenshots) | Mock-ups, real personal data | User: frequent questions |
| `guides/admin` | Admin screens, roles, SRS | — | Settings the UI does not have | — |
| `planning/index` | `.howl/pm/plans/*`, run ledgers, open SRS | `gantt\|flowchart` | Owners or dates nobody gave | User: owners, deadlines |
| `planning/roadmap` | Plans, deferred lists under `.howl/pm/`, CHANGELOG | `timeline\|gantt` (no future dates yet → the releases already shipped) | An order or date the user did not set | User: milestones and dates |
| `planning/debt` | Review reports, flow-doc pitfalls, `TODO`/`FIXME`, load-test bottlenecks, deferred lists | — | Names of who wrote the code | User: priority when impact ties |

`planning/changelog` and the collected groups (SRS, design, ADR, flows, reports, plans, releases, runs) are built by
`build`; never edit them by hand.

## 2. Writing a page

- Work section by section: read the evidence for one `<h2>`, replace its `class="todo"` guidance and sample rows
  (`<tr class="todo">`) with facts, move on. Remove every `‹…›` placeholder, including inside diagrams:
  `grep -n '‹' <page>` prints nothing on a finished page.
- Cite repo files as `<code>path</code>` or `<code>path:line</code>`; `stamp` hashes exactly those, and `check`
  reports the page as stale when one changes. Cite the file that defines the fact, not every file opened (a matrix
  like `requirements/roles` may need one per row). A document the wiki collects (SRS, design, ADR, report) is cited
  with a link to its wiki page (a legacy `.md` is rendered under `.howl/wiki/md/`), not with `<code>`.
  `<code>` holding anything else (an image name, a branch, a command) is ignored by `stamp`.
- A test report proves only the code it ran against: when the module was rewritten since, say so next to the result.
- Drop a table column or an optional section that would stay empty in every row, and ask the question once instead.
- Dates: `dd/mm/yyyy` in sentences, ISO in tables.
- A fact nobody has given yet: `<div class="warn missing">Chưa có thông tin: <what is missing>.</div>`, never a guess.
- Secrets: variable names and where the value lives (`DB_PASSWORD` in `.env` on the production host), never a value.
  `check` fails on a leaked `.env` value; it cannot see a value typed from memory, so do not type one.
- Status: `stamp` sets it, `draft` while a `warn missing` is left on the page, `ok` otherwise. `stamp` refuses a page that
  still holds `class="todo"` or a `‹`.
- `DOC_LANG` other than `vi`: translate headings, table headers and manifest titles as you fill; keep ids and paths.

## 3. Procedures

`<lib>` = `../howls-lib/scripts`; every command runs from the target repo.

### `wiki init`

1. `node <lib>/wiki.mjs init --templates <skill>/templates/wiki --project <name> --lang <DOC_LANG>`, read the list,
   then the same call with `--apply`. It creates only missing files.
2. Decide which pages apply. A page with nothing to say for this project (no partners, no load test planned) is
   removed: delete its entry from `.howl/wiki/wiki.json` and its file (`build` lists stray files as extra pages).
3. Collect the questions (§5) and ask them once.
4. Fill the pages (§2), in parallel when there are many (§4).
5. Finish (§3 "Finish").

### `wiki update [<base>]`

`<base>`: the run's `baseline_commit` when a ledger exists, else the given sha, else the merge base with the
default branch.

1. `node <lib>/wiki.mjs check --base <base>`: `stale:` lines name pages whose cited sources changed; `pages:` lines
   name missing pages, figures or builds.
2. `git diff --name-only <base>...HEAD` plus the working tree: map each changed file to pages through the Read column
   of §1 (a migration → `architecture/database`, a CI file → `operations/deploy`, `.env.example` →
   `operations/index` and `architecture/security`, a route → `architecture/api`). A page no longer true is updated
   even when it cites nothing that changed.
3. For each page: re-read the cited lines, edit only the sections that changed, keep the rest byte-identical.
4. Finish.

### `wiki page <page>`

One page id (`architecture/database`): §1 row, §2 rules, questions for that page only, then Finish.

### Finish (every procedure)

1. `node <lib>/wiki.mjs stamp <pages written>`.
2. `node <lib>/wiki.mjs build`.
3. `node <lib>/wiki.mjs check` → `wiki: ok`; fix every finding, re-run.
4. Open each written page in a browser (Orca browser through `orca-cli`, else headless Chrome with `--dump-dom`) as
   `<page>?print=1`, wait for `data-ready="1"` on `<html>`, count `.mermaid-error` (must be 0), and look at the figures:
   labels readable, main path obvious.

## 4. Parallel writing

- At most 4 agents, split by section: each agent owns whole `wiki/<section>/` folders, never a file another agent
  touches. The main session owns `wiki.json`, `stamp`, `build` and `check` (one writer of `data.js`).
- Brief: "Fill `.howl/wiki/<section>/*.html` per `dev-docs` `references/wiki.md` §1–2 and
  `../howls-lib/references/html-doc.md`. Evidence only from the Read column; every repo fact cited in `<code>`.
  Unknown facts → `warn missing`, never a guess. Do not run `stamp`, `build` or `check`. Return the pages written and
  every `warn missing` as one question each."
- The main session merges the returned questions into the single batch of §5.

## 5. Questions

- Collect every question before asking: team, partners, roadmap and dates, load targets, on-call, backup retention,
  hosts absent from the repo. Ask once, grouped by page, each question answerable in one line.
- Offer `git shortlog -sne` names as suggestions to confirm; never publish a name, role or contact the user did not
  confirm. Answers go straight into the pages.
- No answer → the `warn missing` stays and the page is stamped `draft`.
- `check` warns when `team` or `partners` is tracked in a public repository: tell the user before they commit it.
