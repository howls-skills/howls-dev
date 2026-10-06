---
name: dev-docs
description: 'Write and refresh developer documentation from evidence, in any stack — the README sections this skill owns, CHANGELOG.md bullets under `## [Unreleased]` (Keep a Changelog), and flow docs at `.howl/dev/flows/<feature>.md` (entry points, sequence diagram, lifecycle, key files as path:line, extension points, pitfalls). Everything derives from `.howl/dev/project.md`, the spec and the git diff; never invents behaviour. Use when asked to "update the README", "add a changelog entry", "cập nhật README", "thêm changelog", "document how <feature> works", "viết flow của tính năng X", or when pm-hub ends a run with a user-visible change. Commands: `flow <feature|slug|paths>` · `changelog [<slug>|<from>..<to>]` · `sync [<slug>]`. Not for: ADRs (dev-architecture), the project map (dev-learn), specs (ba-spec), lessons (pm-study), code comments, version bumps or releases, editing code.'
argument-hint: "flow <feature|slug|paths> | changelog [<slug>|<from>..<to>] | sync [<slug>]"
---

# Docs

Documentation from evidence. Every claim in a flow doc points at a `path:line` that exists at `HEAD`; README and
CHANGELOG derive from the map, the spec and the diff, not from memory. The failure mode this skill removes: a
README describing what someone meant to build, and a flow doc nobody can check against the code.

## When to use

- The user asks for docs: README, CHANGELOG, "how does <feature> work end to end", onboarding notes.
- `pm-hub` ends a run that changed user-visible behaviour → `changelog <slug>`, diff shown before the write.
- A spec reached `done` and the repo docs should follow it → `sync <slug>`.
- Not for: the map, a spec, an ADR, a lesson, a code comment, a version heading or release, or a question one
  grep answers.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `flow <feature\|slug\|paths>` | `.howl/dev/project.md` (required), `.howl/ba/specs/<slug>.md` when present, ≤ 2 Explore returns | `.howl/dev/flows/<feature>.md` ≤ 120 lines per [templates/flow.template.md](templates/flow.template.md), shown before written |
| `changelog [<slug>\|<from>..<to>]` | Spec frontmatter or run ledger, `git diff --stat`, `git log --oneline` for the range | Bullets under `## [Unreleased]` of `CHANGELOG.md` (created from [templates/CHANGELOG.template.md](templates/CHANGELOG.template.md) when absent); diff shown first |
| `sync [<slug>]` | The two above plus `README.md` and existing flow docs | Changelog, owned README sections and stale flow docs refreshed |

## References to load

| Situation | File |
| --- | --- |
| Any command: sources per document, README owned sections, CHANGELOG mapping, flow procedure and briefs, staleness, red flags | [references/write-docs.md](references/write-docs.md) |
| Writing a flow doc | [templates/flow.template.md](templates/flow.template.md) |
| Target repo has no `CHANGELOG.md` | [templates/CHANGELOG.template.md](templates/CHANGELOG.template.md) |
| Path-verification recipe (reused, not restated) | `dev-learn` → `references/project-map.md` "Merge and verification" |

## Rules

1. Evidence or nothing: every sequence arrow, key-file row, transition and pitfall cites a `path:line` that
   resolves at `HEAD`. Unverifiable → dropped, never softened into "probably".
2. Read `.howl/dev/project.md` first and jump to the lines it names. Missing or stale (rule owned by `dev-learn`)
   → stop and ask for `dev-learn`; this skill never re-explores the repo. `changelog` alone needs no map.
3. Spec is the source of intent, code is the source of behaviour. Where they disagree, Known pitfalls records
   `spec says X · code does Y — path:line`. Never reconcile silently; never edit spec or code from here.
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
- Sources: map `verified_sha <short>` · spec `<slug>` sections used · diff range.
- Flow: agents run (0–2) · claims kept / dropped as unverifiable · spec ≠ code discrepancies.
- CHANGELOG bullets added per section (or none) · README sections changed (or none).
- Flow docs re-traced by `sync` and why, or `all fresh`.

## Previous / next phase

- Previous: `pm-hub` at the end of a run (`changelog`); `flow` and `sync` are standalone, typically after a spec
  reaches `done` or after `dev-learn`.
- Next: nothing automatic; `dev-learn --refresh` reads the docs on its next pass.
