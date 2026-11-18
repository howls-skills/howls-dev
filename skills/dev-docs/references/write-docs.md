# Write docs

Load for every `dev-docs` command. Read-only until the final write, done by the main session after showing the
result.

## 0. Sources per document

| Document | Read | Never read |
| --- | --- | --- |
| `README.md` | The map (modules, caveats), manifests for toolchain versions, SRS frontmatter (`title`, `status`), flow-doc names | Source files |
| `CHANGELOG.md` | SRS frontmatter (`type`, `title`) or the run ledger, `git diff --stat <range>`, `git log --oneline <range>` | File bodies beyond the stat, unless one bullet cannot be phrased without it |
| `.howl/dev/flows/<feature>.md` | Map rows for the feature, the SRS's entity/lifecycle/role/audit/screen/endpoint sections, the Explore returns | Whole modules; files the map does not name |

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
| <title> | `.howl/ba/srs/<slug>.md` | `.howl/dev/flows/<feature>.md` | done |
```

- `Remaining work`: drop items whose SRS is `done`; never add items — plans own future work.
- Refresh an owned section from its sources; every other byte of the file stays identical. An owned section absent
  from the file is appended at the end, never inserted between the user's own text.

## 2. CHANGELOG

Keep a Changelog. `CHANGELOG.md` absent → create it from
[../templates/CHANGELOG.template.md](../templates/CHANGELOG.template.md).

| Change type | Section |
| --- | --- |
| feature | `### Added` |
| bug / bugfix | `### Fixed` |
| refactor / chore | `### Changed` — only when a command, path, config key or behaviour the user sees changed; otherwise no bullet |
| anything removed (endpoint, screen, field, command) | `### Removed` |
| security fix | `### Security` |

- A breaking change is written as a bullet starting with `**BREAKING:**` (`devops-release` looks for that marker to
  pick a major bump).
- Bullet: `- <area>: <user-visible change> — SRS \`<slug>\`` (drop the suffix when no SRS exists). One line, one
  change; every bullet has a diff hunk or commit behind it.
- Bullets go under `## [Unreleased]`, in the matching `###` (created when absent), keeping the file's existing
  order and style. Repo uses another changelog convention → follow it, still only under the unreleased section. The convention has
  no unreleased section (every change is versioned in its own commit) → return the bullets to the PM as a
  `changelog:` block; the version heading belongs to `devops-release` or the user.
- A diff invisible to the user (tests, comments, formatting) → `changelog: none`, no bullet.

## 3. Flow doc

1. Read the map rows for the feature.
2. Read the SRS sections listed in §0.
3. Fan out the briefs below (SKILL rule 8; `<feature>`/`<dir>` replaced).
4. Verify every returned `path:line` with the recipe in `dev-codemap` `references/project-map.md` "Merge and
   verification" step 2 — `test -e` each path, `sed -n '<line>p'` each line that carries meaning.
5. Fill [../templates/flow.template.md](../templates/flow.template.md).
6. Show the whole document → write `.howl/dev/flows/<feature>.md` with `verified_sha = git rev-parse HEAD`.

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

Caps: ≤ 120 lines; `sequenceDiagram` only, ≤ 20 lines, one `%% path:line` comment per arrow that carries logic;
Key files ≤ 15 rows; Known pitfalls ≤ 6; Extension points ≤ 5.

## 4. Staleness (`sync`)

For each `.howl/dev/flows/*.md`: `git diff --name-only <verified_sha>..HEAD` intersected with the paths in its Key
files table. Non-empty → re-run `flow` for that feature; empty → the file stays byte-identical. A `verified_sha`
unknown to git (rebased away) → re-trace.

## 5. Red flags

- A sequence arrow, key-file row, transition or pitfall without `path:line`.
- "should", "probably", "likely", "chắc là", "có lẽ" — a guess written as a fact.
- A CHANGELOG bullet with no hunk or commit behind it; a version heading nobody asked for.
- A README section rewritten that this skill does not own, or a `Remaining work` item invented.
- A flow doc for a feature the map does not know — run `dev-codemap` first.
- An ADR-shaped paragraph ("we decided … because …") — belongs to `ba-design`; link the ADR instead.
