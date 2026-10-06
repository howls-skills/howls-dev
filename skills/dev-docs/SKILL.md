---
name: dev-docs
description: 'Dev role: writes and refreshes developer documentation from evidence, in any stack — the README sections this skill owns, CHANGELOG.md bullets under `## [Unreleased]` (Keep a Changelog), and flow docs at `.howl/dev/flows/<feature>.md` (entry points, sequence diagram, lifecycle, key files as path:line, extension points, pitfalls). Everything derives from `.howl/dev/project.md`, the SRS and the git diff; never invents behaviour. Use when asked to "update the README", "add a changelog entry", "cập nhật README", "thêm changelog", "document how <feature> works", "viết flow của tính năng X", or when pm-orchestrate ends a run with a user-visible change. Commands: `flow <feature|slug|paths>` · `changelog [<slug>|<from>..<to>]` · `sync [<slug>]`. Not for: SRS, design or ADRs (ba-srs, ba-design), the project map (dev-codemap), lessons (pm-case-study), test reports (tester-report), version bumps, tags or release notes (devops-release), code comments, editing code.'
argument-hint: "flow <feature|slug|paths> | changelog [<slug>|<from>..<to>] | sync [<slug>]"
---

# Docs

Project overrides: if `.claude/skills/dev-docs-x-*/SKILL.md` exists in the project, read it first; its rules win
over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

Documentation from evidence. Every claim in a flow doc points at a `path:line` that exists at `HEAD`; README and
CHANGELOG derive from the map, the SRS and the diff, not from memory. The failure mode this skill removes: a
README describing what someone meant to build, and a flow doc nobody can check against the code.

## When to use

- The user asks for docs: README, CHANGELOG, "how does <feature> work end to end", onboarding notes.
- `pm-orchestrate` ends a run that changed user-visible behaviour → `changelog <slug>`, diff shown before the write.
- An SRS reached `done` and the repo docs should follow it → `sync <slug>`.
- Not for: the map, an SRS, an ADR, a lesson, a code comment, a version heading or release, or a question one
  grep answers.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `flow <feature\|slug\|paths>` | `.howl/dev/project.md` (required), `.howl/ba/srs/<slug>.md` when present, ≤ 2 Explore returns | `.howl/dev/flows/<feature>.md` ≤ 120 lines per [templates/flow.template.md](templates/flow.template.md), shown before written |
| `changelog [<slug>\|<from>..<to>]` | SRS frontmatter or run ledger, `git diff --stat`, `git log --oneline` for the range | Bullets under `## [Unreleased]` of `CHANGELOG.md` (created from [templates/CHANGELOG.template.md](templates/CHANGELOG.template.md) when absent); diff shown first |
| `sync [<slug>]` | The two above plus `README.md` and existing flow docs | Changelog, owned README sections and stale flow docs refreshed |

## References to load

| Situation | File |
| --- | --- |
| Any command: sources per document, README owned sections, CHANGELOG mapping, flow procedure and briefs, staleness, red flags | [references/write-docs.md](references/write-docs.md) |
| Writing a flow doc | [templates/flow.template.md](templates/flow.template.md) |
| Target repo has no `CHANGELOG.md` | [templates/CHANGELOG.template.md](templates/CHANGELOG.template.md) |
| Path-verification recipe (reused, not restated) | `dev-codemap` → `references/project-map.md` "Merge and verification" |

## Rules

1. Evidence or nothing: every sequence arrow, key-file row, transition and pitfall cites a `path:line` that
   resolves at `HEAD`. Unverifiable → dropped, never softened into "probably".
2. Read `.howl/dev/project.md` first and jump to the lines it names. Missing or stale (rule owned by `dev-codemap`)
   → stop and ask for `dev-codemap`; this skill never re-explores the repo. `changelog` alone needs no map.
3. SRS is the source of intent, code is the source of behaviour. Where they disagree, Known pitfalls records
   `SRS says X · code does Y — path:line`. Never reconcile silently; never edit SRS or code from here.
4. Writes only `README.md`, `CHANGELOG.md` and `.howl/dev/flows/*.md`. Link ADRs, never write them.
5. README: only the owned sections change; every other byte stays identical. An owned section absent from the
   file is appended at the end.
6. CHANGELOG follows Keep a Changelog: one bullet per user-visible change, one line; internal refactors without
   user effect get no bullet. This skill only ever adds bullets under `[Unreleased]` — never a version heading,
   a date, a version bump or a tag; the repo's own release process owns those.
7. Caps: flow doc ≤ 120 lines, diagram ≤ 20 lines, Key files ≤ 15 rows, Known pitfalls ≤ 6, Extension points ≤ 5.
   Pointers, not prose: no pasted code beyond a signature line.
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
- Flow docs re-traced by `sync` and why, or `all fresh`.

## Previous / next phase

- Previous: `pm-orchestrate` at the end of a run (`changelog`); `flow` and `sync` are standalone, typically after an SRS
  reaches `done` or after `dev-codemap`.
- Next: `devops-release` (howls-devops) turns the `[Unreleased]` bullets into a version; `dev-codemap --refresh`
  reads the docs on its next pass.
