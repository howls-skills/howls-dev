---
name: dev-docs
description: 'Write evidence-based README sections, CHANGELOG [Unreleased] bullets and .howl/dev/flows/ docs.'
disable-model-invocation: true
argument-hint: "flow <feature|slug|paths> | changelog [<slug>|<from>..<to>] | sync [<slug>]"
---

# Docs

Project overrides: if `.claude/skills/dev-docs-x-*/SKILL.md` exists in the project, read it first; its rules win
over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

Scripts: `scripts/` of this skill; `<lib>` = `../howls-lib/scripts/` beside it (`HOWLS_LIB` overrides). Requires
the howls-lib skill installed next to the howls-dev skills.

Documentation from evidence: README and CHANGELOG derive from the map, the SRS and the diff, never from memory.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `flow <feature\|slug\|paths>` | `.howl/dev/project.md` (required), `.howl/ba/srs/<slug>.html` when present (legacy `.md` too), ≤ 2 Explore returns | `.howl/dev/flows/<feature>.html`, body ≤ 120 lines, per [templates/flow.template.html](templates/flow.template.html), shown before written |
| `changelog [<slug>\|<from>..<to>]` | SRS meta (`<lib>/html-doc.mjs meta get`) or run ledger, `git diff --stat`, `git log --oneline` for the range | Bullets under `## [Unreleased]` of `CHANGELOG.md` via `<lib>/changelog.mjs` (`init` when absent); bullets shown first |
| `sync [<slug>]` | The two above plus `README.md` and existing flow docs | Changelog, owned README sections and stale flow docs refreshed |

- `pm-orchestrate` ending a run with a user-visible change calls `changelog <slug>`; an SRS reaching `done` →
  `sync <slug>`.

## References to load

| Situation | File |
| --- | --- |
| Any command: sources per document, README owned sections, CHANGELOG mapping, flow procedure and briefs, staleness, red flags | [references/write-docs.md](references/write-docs.md) |
| Writing a flow doc | [templates/flow.template.html](templates/flow.template.html) · HTML rules: `../howls-lib/references/html-doc.md` |
| Path verification, staleness | `<lib>/git-stale.sh verify-paths <doc>` · `<lib>/git-stale.sh changed <flow doc>` |

## Rules

1. Evidence or nothing: every sequence arrow, key-file row, transition and pitfall cites a `path:line` that
   resolves at `HEAD`. Unverifiable → dropped, never softened into "probably".
2. Read `.howl/dev/project.md` first and jump to the lines it names. Missing or stale (rule owned by `dev-codemap`)
   → stop and ask for `dev-codemap`; this skill never re-explores the repo. `changelog` alone needs no map.
3. SRS is the source of intent, code is the source of behaviour. Where they disagree, Known pitfalls records
   `SRS says X · code does Y — path:line`. Never reconcile silently; never edit SRS or code from here.
4. Writes only `README.md`, `CHANGELOG.md` and `.howl/dev/flows/*.html`. Link ADRs, never write them.
5. README: only the owned sections change, through `scripts/readme-section.mjs`
   ([references/write-docs.md](references/write-docs.md) §1).
6. CHANGELOG follows Keep a Changelog: one bullet per user-visible change, one line; internal refactors without
   user effect get no bullet. This skill only ever adds bullets under `[Unreleased]` — never a version heading,
   a date, a version bump or a tag; the repo's own release process owns those (a repo with no unreleased section:
   write-docs.md §2).
7. Flow doc caps: write-docs.md §3. Pointers, not prose: no pasted code beyond a signature line.
8. Explore agents: at most 2, fast read-only model, briefs verbatim from the reference, each returning ≤ 40 lines
   of `path:line — role`. The main session reads only the cited lines.
9. Prose in the language the repo's existing docs use; paths, commands, constants, routes and CHANGELOG section
   names stay as they are.
10. Show the whole document (or the diff, for README and CHANGELOG) before writing. Never commit, never build.

## Done report (< 30 lines)

One block headed `### Done — docs`:

- Command · files written · lines each.
- Sources: map `verified_sha <short>` · SRS `<slug>` sections used · diff range.
- Flow: agents run (0–2) · claims kept / dropped as unverifiable · SRS ≠ code discrepancies.
- CHANGELOG bullets added per section (or none) · README sections changed (or none).
- Flow docs re-traced by `sync` and why, or `all fresh`. Next: `devops-release` versions the `[Unreleased]` bullets.
