---
name: dev-docs
description: 'Dev role: evidence-based docs: project wiki under .howl/ (init, update, page), README sections, CHANGELOG bullets, flow docs. Triggers: "viết tài liệu", "cập nhật tài liệu", "cập nhật wiki", "ghi changelog". Not for: SRS, design, ADR (ba-srs, ba-design).'
argument-hint: "wiki init | wiki update [<base>] | wiki page <page> | flow <feature|slug|paths> | changelog [<slug>|<from>..<to>] | sync [<slug>]"
---

# Docs

Project overrides: if `.claude/skills/dev-docs-x-*/SKILL.md` exists in the project, read it first; its rules win
over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

Scripts: `scripts/` of this skill; `<lib>` = `../howls-lib/scripts/` beside it (`HOWLS_LIB` overrides). Requires
the howls-lib skill installed next to the howls-dev skills.

Documentation from evidence: the wiki, README and CHANGELOG derive from the repo, the map, the SRS, the diff and the
user's answers, never from memory.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `wiki init` | [templates/wiki/](templates/wiki/wiki.json), the repo, `.howl/` documents, the user's answers to one batch of questions | `.howl/wiki/**` pages filled, `.howl/index.html` built, `wiki.mjs check` green |
| `wiki update [<base>]` | `wiki.mjs check --base <base>`, `git diff --name-only <base>...HEAD` | Pages whose sources or truth changed re-written, stamped, built, checked |
| `wiki page <page>` | One page id (`architecture/database`) and its evidence | That page filled, stamped, built, checked |
| `flow <feature\|slug\|paths>` | `.howl/dev/project.md` (required), `.howl/ba/srs/<slug>.html` when present (legacy `.md` too), ≤ 2 Explore returns | `.howl/dev/flows/<feature>.html`, body ≤ 120 lines, per [templates/flow.template.html](templates/flow.template.html), shown before written, then stamped |
| `changelog [<slug>\|<from>..<to>]` | SRS meta (`<lib>/html-doc.mjs meta get`) or run ledger, `git diff --stat`, `git log --oneline` for the range | Bullets under `## [Unreleased]` of `CHANGELOG.md` via `<lib>/changelog.mjs` (`init` when absent); bullets shown first |
| `sync [<slug>]` | All of the above plus `README.md` and existing flow docs | Changelog, owned README sections, stale flow docs and `wiki update` done; `wiki.mjs check` green when `.howl/index.html` exists |

- `pm-orchestrate` calls `sync <slug>` once per run, after the review and before Gate 2; an SRS reaching `done` outside a run → `sync <slug>` too.

## References to load

| Situation | File |
| --- | --- |
| `flow`, `changelog`, `sync`: sources per document, README owned sections, CHANGELOG mapping, flow procedure and briefs, staleness, red flags | [references/write-docs.md](references/write-docs.md) |
| `wiki *`, `sync`: evidence and figure per page, procedures, parallel writing, questions | [references/wiki.md](references/wiki.md) |
| Writing any HTML page (flow doc, wiki page) | [templates/flow.template.html](templates/flow.template.html) · [templates/wiki/](templates/wiki/wiki.json) · HTML, figure and Vietnamese rules: `../howls-lib/references/html-doc.md` |
| Path verification, staleness | `<lib>/git-stale.sh verify-paths <doc>` · `<lib>/git-stale.sh changed <flow doc>` · `<lib>/wiki.mjs check` |

Wiki templates are written in Vietnamese (the `DOC_LANG=vi` skeleton); for another `DOC_LANG`, translate headings,
table headers and page titles while filling, keep ids and paths.

## Rules

1. Evidence or nothing: every sequence arrow, key-file row, transition, pitfall and wiki fact taken from the repo
   cites a `path` or `path:line` that resolves at `HEAD`. Facts only a person knows (team, partners, dates,
   targets) come from the user's answers. Unverifiable → dropped or marked `warn missing`, never softened into
   "probably".
2. Read `.howl/dev/project.md` first and jump to the lines it names. Missing or stale (rule owned by `dev-codemap`)
   → stop and ask for `dev-codemap`; this skill never re-explores the repo. `changelog` alone needs no map.
3. SRS is the source of intent, code is the source of behaviour. Where they disagree, Known pitfalls records
   `SRS says X · code does Y — path:line`. Never reconcile silently; never edit SRS or code from here.
4. Writes only `README.md`, `CHANGELOG.md`, `.howl/dev/flows/*.html`, `.howl/wiki/**` and what `wiki.mjs build`
   generates (`.howl/index.html`, the wiki block of collected documents). Link ADRs, SRS and designs, never write them.
5. README: only the owned sections change, through `scripts/readme-section.mjs`
   ([references/write-docs.md](references/write-docs.md) §1).
6. CHANGELOG follows Keep a Changelog: every change gets one bullet, one line. A change users do not see (refactor,
   tests, CI, build, docs, chore) goes to the `Internal` group through `--type internal`. This skill only ever adds
   bullets under `[Unreleased]` — never a version heading, a date, a version bump or a tag; the repo's own release
   process owns those (a repo with no unreleased section: write-docs.md §2).
7. Flow doc caps: write-docs.md §3. Pointers, not prose: no pasted code beyond a signature line.
8. Explore agents: at most 2, fast read-only model, briefs verbatim from the reference, each returning ≤ 40 lines
   of `path:line — role`. Wiki writing agents: at most 4, one section each ([references/wiki.md](references/wiki.md) §4).
9. Prose in the project's `DOC_LANG` (the wiki manifest's `lang`), else the language the repo's existing docs use;
   paths, commands, constants, routes and CHANGELOG section names stay as they are.
10. Show the whole document (or the diff, for README and CHANGELOG; the list of pages and sections, for the wiki)
    before writing. Every written flow doc and wiki page is stamped (`<lib>/wiki.mjs stamp`); the wiki is built only
    through `wiki.mjs build`. Never commit, unless the brief that dispatched this skill names the branch to commit
    the docs to.

## Done report (< 30 lines)

One block headed `### Done — docs`:

- Command · files written · lines each.
- Sources: map `verified_sha <short>` · SRS `<slug>` sections used · diff range.
- Flow: agents run (0–2) · claims kept / dropped as unverifiable · SRS ≠ code discrepancies.
- Wiki: pages written / removed as not applicable · `warn missing` left (questions still open) · `wiki.mjs check`
  last line · `.mermaid-error` count from the browser check.
- CHANGELOG bullets added per section (or none) · README sections changed (or none).
- Flow docs re-traced by `sync` and why, or `all fresh`. Next: `devops-release` versions the `[Unreleased]` bullets.
