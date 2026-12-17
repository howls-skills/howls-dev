# Write docs

Load for `flow`, `changelog` and `sync` (the wiki commands load [wiki.md](wiki.md)). Read-only until the final
write, done by the main session after showing the result.

## 0. Sources per document

| Document | Read | Never read |
| --- | --- | --- |
| `README.md` | The map (modules, caveats), manifests for toolchain versions, SRS meta (`title`, `status`), flow-doc names | Source files |
| `CHANGELOG.md` | SRS meta (`type`, `title`) or the run ledger, `git diff --stat <range>`, `git log --oneline <range>` | File bodies beyond the stat, unless one bullet cannot be phrased without it |
| `.howl/dev/flows/<feature>.html` | Map rows for the feature, the SRS's entity/lifecycle/role/audit/screen/endpoint sections, the Explore returns | Whole modules; files the map does not name |

SRS meta: `<lib>/html-doc.mjs meta get <srs> <key>` (`.html`; a legacy `.md` SRS answers from its frontmatter).

Range for `changelog <slug>`: the run's `baseline_commit` from `pm-orchestrate`'s ledger `.howl/pm/runs/<slug>.md` (or
`done/`) when present, else the given `<from>..<to>`, else ask.

## 1. README

Owned sections, in this order: `Tree`, `Build and run`, `Features`, `Remaining work`. Match the heading language
and level the README already uses.

- `Tree`: top-level layout from the map's Modules table, ≤ 15 lines.
- `Build and run`: the commands from `.howl/config.yaml` / manifests plus the map's Run & verify caveats.
- `Features`:

```markdown
## Features

| Feature | SRS | Flow doc | Status |
| --- | --- | --- | --- |
| <title> | `.howl/ba/srs/<slug>.html` | `.howl/dev/flows/<feature>.html` | done |
```

- `Remaining work`: drop items whose SRS is `done`; never add items — plans own future work.
- Refresh an owned section from its sources, one section per call:
  `<skill>/scripts/readme-section.mjs README.md "<heading>" <body-file|-> [--level N]` prints the diff (preview);
  the same call with `--apply` writes it. It replaces only that section's body (sub-headings included, fenced code
  ignored), appends an absent section at the end, and keeps every other byte identical. Pass the heading text
  and `--level` the README already uses.

## 2. CHANGELOG

Keep a Changelog, through `<lib>/changelog.mjs` (cwd = the target repo): `init` when `CHANGELOG.md` is absent,
then one `add --type <type> --bullet "<bullet>"` per bullet — it owns the type → `###` section mapping and writes
only under `## [Unreleased]`. `read-unreleased` shows what is already there; never `cut` (versioning belongs to
`devops-release`). Show the bullets before adding them.

Yours to judge:

- Every change gets a bullet. Type: `feature` · `bugfix` · `change` (a command, path, config key or behaviour the
  user sees changed) · `removed` (endpoint, screen, field, command) · `security` · `internal` for what users do not
  see (refactor, tests, CI, build, docs, chore), which lands in the `Internal` group.
- A breaking change is written as a bullet starting with `**BREAKING:**` (`devops-release` looks for that marker to
  pick a major bump).
- Bullet: `- <area>: <what changed, in the reader's words> — SRS \`<slug>\`` (drop the suffix when no SRS exists). One line, one
  change; every bullet has a diff hunk or commit behind it.
- Repo uses another changelog convention → follow it by hand, still only under the unreleased section. The
  convention has no unreleased section (every change is versioned in its own commit) → return the bullets to the PM
  as a `changelog:` block; the version heading belongs to `devops-release` or the user.
- An `Internal` bullet says what changed for maintainers (`- tests: cover the refund guard`), still one line.

## 3. Flow doc

1. Read the map rows for the feature.
2. Read the SRS sections listed in §0.
3. Fan out the briefs below (SKILL rule 8; `<feature>`/`<dir>` replaced).
4. Verify every returned `path:line`: `<lib>/git-stale.sh verify-paths <draft>` (`dev-codemap`
   `references/project-map.md` "Merge and verification" step 2), `sed -n '<line>p'` each line that carries meaning.
5. Create the doc: `<lib>/html-doc.mjs new <skill>/templates/flow.template.html .howl/dev/flows/<feature>.html
   FEATURE=<feature> SRS=<srs path|none> DATE=<YYYY-MM-DD> SHA=$(git rev-parse HEAD) --lang <DOC_LANG>` (preview,
   then `--apply`; it never overwrites — a re-trace edits the doc in place and sets `verified_sha`/`verified_at`
   with `<lib>/html-doc.mjs meta set`). Fill [../templates/flow.template.html](../templates/flow.template.html) per
   `../howls-lib/references/html-doc.md`: plain-language summary, a screenshot of the screen for a UI feature.
6. Show the whole document, then write it and stamp it: `<lib>/wiki.mjs stamp <flow doc>`.

Server brief:

> Goal: trace `<feature>` from the entry handler to storage in `<dir>`. Scope: only the handler, service,
> authorization, repository, model and migration files named in `.howl/dev/project.md` for `<feature>`. Do: for
> each operation — the route line, the authorization call, the service method and its guards (state check,
> version check), the storage call, the table, the audit write line. Do not: describe a business rule in more than
> one clause, read unrelated files, quote code beyond a signature. Return ≤40 lines of `path:line — role`, nothing
> else.

Client brief:

> Goal: trace `<feature>` from screen to API call in `<dir>`. Scope: only the screen, client service/state and API
> client files named in `.howl/dev/project.md` for `<feature>`. Do: for each user action — the handler line, the
> service method, the API call (method + path), the i18n keys used, the states implemented (loading / empty /
> error / saving). Do not: quote templates or CSS, read components outside the feature. Return ≤40 lines of
> `path:line — role`, nothing else.

Skip the client brief for an API-only feature; skip the server brief for a pure UI change.

Caps: body ≤ 120 lines; `sequenceDiagram` only, ≤ 20 lines, one `%% path:line` comment per arrow that carries logic;
Key files ≤ 15 rows; Known pitfalls ≤ 6; Extension points ≤ 5.

## 4. Staleness (`sync`)

For each `.howl/dev/flows/*.html` (and a legacy `*.md`): `<lib>/git-stale.sh changed <flow doc>` (its `verified_sha`..HEAD, only the paths
the doc names). Exit 1 with file lines → re-run `flow` for that feature; `changed: none` → the file stays
byte-identical; `verified_sha … unknown to git` (rebased away) → re-trace. A re-traced legacy `.md` is rewritten as `.html` and the
`.md` removed.

Then, when `.howl/index.html` exists, `wiki update` ([wiki.md](wiki.md) §3) and `<lib>/wiki.mjs check` until green.

## 5. Red flags

- A sequence arrow, key-file row, transition or pitfall without `path:line`.
- "should", "probably", "likely", "chắc là", "có lẽ" — a guess written as a fact.
- A CHANGELOG bullet with no hunk or commit behind it; a change with no bullet; a version heading nobody asked for.
- A README section rewritten that this skill does not own, or a `Remaining work` item invented.
- A flow doc for a feature the map does not know — run `dev-codemap` first.
- An ADR-shaped paragraph ("we decided … because …") — belongs to `ba-design`; link the ADR instead.
