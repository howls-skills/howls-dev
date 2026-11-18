---
name: dev-codemap
description: 'Dev role: builds or refreshes `.howl/dev/project.md`, a verified map of pointers into an existing codebase (modules, request chains, screens, runtime wiring, run caveats), using at most five read-only Explore agents and path-checking every claim. Any stack. Use when asked to "learn the codebase", "map this project", "refresh project map", "làm quen codebase", or when the map is missing or stale. Not for: SRS or design (ba-srs, ba-design).'
argument-hint: "learn [<dir>] [--refresh]"
---

# Codebase map

Project overrides: if `.claude/skills/dev-codemap-x-*/SKILL.md` exists in the project, read it first; its rules win
over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

Produces a **map of pointers**, not a narrative: every line of `.howl/dev/project.md` names a path that existed
at a known commit.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `learn [<dir>]` | Repo directory (default: cwd), `git rev-parse HEAD` | `.howl/dev/project.md` ≤ 120 lines |
| `learn [<dir>] --refresh` | The existing map and its `verified_sha`, when stale ([rule](references/project-map.md#staleness-rule)) | The same file, only the affected scopes re-run |

- Frontmatter: `verified_at, verified_sha, stack, modules[]` ([templates/project.template.md](templates/project.template.md)).
- `stack` is a short phrase detected from manifests (e.g. "TypeScript · Node · PostgreSQL"), never assumed.

## Fan-out scopes

Exactly these five, in parallel, agent type `Explore` on a fast read-only model, briefs verbatim in
[references/project-map.md](references/project-map.md#the-five-subagent-briefs). Skip a scope that clearly does
not apply (no client code → no scope 3) and say so in the done report.

Scopes: 1 Build & modules · 2 Server map · 3 Client map · 4 Runtime & wiring · 5 Docs & history.

## References to load

| Situation | File |
| --- | --- |
| Writing or refreshing the map: section order, staleness rule, consumers, the five briefs, merge recipe | [references/project-map.md](references/project-map.md) |
| Frontmatter and table headers of the output file | [templates/project.template.md](templates/project.template.md) |

## Rules

1. Never read every file. Discovery is `git ls-files` plus targeted globs and greps; an agent reads only the
   lines it cites.
2. Every claimed path is checked with `test -e` in the main session before it enters the document; a line whose
   path does not resolve is **dropped**, not softened into a guess.
3. The map is pointers, not content: no pasted code, no directory dump longer than 15 lines, at most one clause
   of meaning per line.
4. At most 5 Explore agents, fixed scopes, brief copied verbatim; each returns ≤ 40 lines of
   `path:line — role`, never a file dump.
5. Commands are recorded only as caveats — the non-obvious invocation and why the obvious one fails; anything
   readable from manifest scripts or `.howl/config.yaml` is left out.
6. "Known pitfalls" links lesson ids from `.howl/pm/study/index.md` only (`pm-case-study`); none → `none yet`.
7. Existing SRS documents and design docs are recorded as pointers only: never copied, never rewritten.
8. Show the whole document before writing it. Only the main session writes the file.
9. `--refresh` re-runs only the scopes whose files changed; re-running all five is a defect, not thoroughness.
10. No time estimates, no effort ratings, no praise; `Open questions` is capped at 3.
11. Never commit and never edit code. Writing `.howl/dev/project.md` is the whole side effect.

## Done report (< 30 lines)

One block headed `### Done — learn`:

- `stack` · module count · `verified_sha` (short) · `verified_at`.
- Scopes run (or, with `--refresh`, re-run) and why; scopes skipped and why.
- Counts: endpoints, entities/tables, screens, jobs.
- Paths dropped as unverifiable, and dead paths removed by `--refresh`.
- Open questions (≤ 3) and the next phase (`pm-orchestrate` sizing, or `ba-srs` / `ba-design`).
