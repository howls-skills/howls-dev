---
name: dev-codemap
description: 'Dev role: builds or refreshes `.howl/dev/project.md`, a verified map of an existing codebase — modules and entry points, request chains (endpoint → handler → service → storage), screens and client calls, runtime wiring, run caveats — by fanning out at most five read-only Explore agents with fixed scopes and path-checking every claim. Any language or stack. Use when asked to "learn the codebase", "get up to speed", "map this project", "refresh project map", "làm quen codebase", or when pm-orchestrate finds the map missing or stale. Commands: `learn [<dir>]` · `learn [<dir>] --refresh`. Not for: reading every file to summarise it, SRS or design/ADRs (ba-srs, ba-design), test cases (tester-testcase), changing code, or a question one grep answers.'
argument-hint: "[<dir>] [--refresh]"
---

# Codebase map

Project overrides: if `.claude/skills/dev-codemap-x-*/SKILL.md` exists in the project, read it first; its rules win
over this file (naming: see pm-evolve (howls-pm) references/constitution.md).

Produces a **map of pointers**, not a narrative. Every line of `.howl/dev/project.md` names a path that existed
at a known commit, so later phases jump straight to the code instead of re-exploring it. Reading the whole
codebase to summarise it is the failure mode this skill replaces.

## When to use

- A repo has no `.howl/dev/project.md` → `learn`.
- The map is stale (rule in [references/project-map.md](references/project-map.md#staleness-rule)) → `learn --refresh`.
- Before `ba-srs` or `ba-design` on a repo whose entities, screens or endpoints are not known yet.
- Not for: an empty repo (nothing to map), or a question one grep answers.

## Input / Output

| Command | Input | Output |
| --- | --- | --- |
| `learn [<dir>]` | Repo directory (default: cwd), `git rev-parse HEAD` | `.howl/dev/project.md` ≤ 120 lines |
| `learn [<dir>] --refresh` | The existing map and its `verified_sha` | The same file, only the affected scopes re-run |

- Frontmatter: `verified_at, verified_sha, stack, modules[]` ([templates/project.template.md](templates/project.template.md)).
- `stack` is a short phrase detected from manifests (e.g. "TypeScript · Node · PostgreSQL"), never assumed.
- The document is shown before it is written.

## Fan-out scopes

Exactly these five, in parallel, agent type `Explore` on a fast read-only model, briefs verbatim in
[references/project-map.md](references/project-map.md#the-five-subagent-briefs). Skip a scope that clearly does
not apply (no client code → no scope 3) and say so in the done report.

| # | Scope | Returns |
| --- | --- | --- |
| 1 | Build & modules | Manifests, workspaces/modules, toolchain versions, scripts — caveats and non-obvious invocations only |
| 2 | Server map | Entry/bootstrap, endpoint → handler → service → storage → table chains, migrations, authorization |
| 3 | Client map | Entry, routes/screens, services, API client, state, i18n/locale files, design-system notes |
| 4 | Runtime & wiring | Config/env files, DI/registration, jobs/queues, containers, CI/deploy descriptors |
| 5 | Docs & history | README, docs/, ADRs, top-10 churn files, agent notes (`CLAUDE.md`, `AGENTS.md`) |

The main session merges the returns, path-checks every claimed path, drops what it cannot verify, then shows
the document.

## References to load

| Situation | File |
| --- | --- |
| Writing or refreshing the map: section order, staleness rule, consumers, the five briefs, merge recipe | [references/project-map.md](references/project-map.md) |
| Frontmatter and table headers of the output file | [templates/project.template.md](templates/project.template.md) |

## Rules

1. Never read every file. Discovery is `git ls-files` plus targeted globs and greps; an agent reads only the
   lines it cites.
2. Every claimed path is checked with `test -e` in the main session before it enters the document.
   - A line whose path does not resolve is **dropped**, not softened into a guess.
3. The map is pointers, not content: no pasted code, no directory dump longer than 15 lines, at most one clause
   of meaning per line.
4. At most 5 Explore agents, fixed scopes, brief copied verbatim; each returns ≤ 40 lines of
   `path:line — role`, never a file dump.
5. Commands are recorded only as caveats — the non-obvious invocation and why the obvious one fails.
   - Anything readable from manifest scripts or `.howl/config.yaml` is left out.
6. "Known pitfalls" links lesson ids from `.howl/pm/study/index.md` only — `pm-case-study` owns the lessons.
   - No study index (or `howls-pm` not installed) → the section says `none yet`.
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
- Open questions (≤ 3) and the next phase.

## Previous / next phase

- Previous: `pm-orchestrate` (when installed), or the user directly.
- Next: `pm-orchestrate` sizing; then `ba-srs` or `ba-design` (howls-ba); `dev-implement` reads the map per task.
