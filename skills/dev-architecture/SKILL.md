---
name: dev-architecture
description: 'Fix the module layout, directory tree, layering and dependency direction, API conventions and error codes, and the decisions that need an ADR — before the first line of code. Stack-agnostic: starts from the layout the repo already uses. Use when starting a new project or a large vertical slice, when a change splits a module, adds a runtime/framework/database, extracts a service or breaks an API contract, or when asked "chốt kiến trúc", "module layout", "API conventions", "write an ADR". Not for: writing feature code (dev-tdd + implementation), specs (ba-spec), UI design, or deployment.'
---

# Architecture

Fixes module boundaries, the API contract and every deviation from the defaults **before** code is written.
Output is decisions and pointers, never code.

## When to use

- A new project or a large vertical slice: a layout must be chosen and the directory tree laid out.
- A proposal to split a module, change packaging, add a runtime/library/framework/database, or extract a
  standalone service.
- Pre-merge review of a change that touches module boundaries, the API contract or deployment topology.
- Not for: writing code, UI design, or a change that stays inside one existing module and its contract.

## Input / Output

- **Input**:
  - the spec from `ba-spec` when installed (`.howl/ba/specs/<slug>.md`: entities, lifecycles, roles, screens,
    endpoints); otherwise the user's requirement;
  - `.howl/dev/project.md` when present (the layout already in use) — missing on an existing repo → run
    `dev-learn` first;
  - stack signals detected from the repo (manifests, `CLAUDE.md` / `AGENTS.md`).
- **Output**, shown in the session (and pasted into `pm-hub`'s plan when a run is open):
  1. the chosen layout + a concrete directory tree (≤ 25 lines);
  2. an API table: method, path, query, body, success status, error codes;
  3. the layering diagram and dependency direction;
  4. an ADR at `.howl/dev/adr/NNNN-<slug>.md` for every deviation from the defaults
     ([templates/ADR.template.md](templates/ADR.template.md));
  5. a post-deploy verification checklist.

## References to load

| Situation | File |
| --- | --- |
| Layout choice, directory tree, layering, API conventions, error codes, scalability, post-deploy chain | [references/module-architecture.md](references/module-architecture.md) |
| Recording a deviation from the defaults | [templates/ADR.template.md](templates/ADR.template.md) |

## Rules

1. Existing repo → the existing layout and conventions are the default. Read them from `.howl/dev/project.md`;
   departing from them needs an ADR.
2. New repo → the simplest layout the detected ecosystem expects (one deployable, layered by folder). Splitting
   into more modules/packages/services needs a demonstrated independent artifact, lifecycle, contract or
   pipeline — and an ADR.
3. One-way dependency direction: `transport (HTTP/CLI/UI) → application service → domain → storage`.
   - Persistence models never travel through the API or an event contract; DTOs do.
4. Business rules (authorization, validation, state transitions) live in the application/domain layer, never
   only in the transport layer or the UI.
5. API conventions and error codes follow
   [references/module-architecture.md](references/module-architecture.md#api-conventions) unless the repo already
   has its own — then the repo wins and the reference is not cited.
   - Status vocabulary and roles come from `ba-spec`; never invent them here.
6. Changing the database, migration tool, auth model, framework, runtime version or production topology means
   stopping for a user decision and recording an ADR.
7. Every proposed architecture ships with its post-deploy verification sequence; an architecture that cannot be
   verified is not finished.
8. ADRs: `.howl/dev/adr/NNNN-<slug>.md`, `NNNN` = next free number (4 digits). Status starts `Proposed`; only
   the user moves it to `Accepted`. Never edit an accepted ADR — supersede it.
9. No code, no config files, no scaffolding. Never commit.

## Done report (< 30 lines)

One block headed `### Done — architecture`:

- Layout chosen (existing / default / ADR) and module count.
- API table: endpoint count, new vs changed; breaking changes (or none).
- ADRs written: path · status, one sub-bullet each (or none).
- Post-deploy checklist length.
- Open decisions waiting for the user (≤ 3) and the next phase.

## Previous / next phase

- Previous: `ba-spec` (when installed), `dev-learn`.
- Next: `dev-tdd` for each implementation task; `dev-verify` at the end; `pm-hub` gates the ADRs it lists.
