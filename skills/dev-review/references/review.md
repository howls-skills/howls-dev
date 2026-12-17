# Review checklist

Load for `review`. Input: `git diff <base>...HEAD` (integration branch or task diff), or a path. Two axes: **Spec** (section A) and **Standards** (sections B–G + Fowler smell baseline). Always run the two axes as **two parallel fresh reviewers** (`--axis spec` ∥ `--axis standards`, via two subagents or two panes) so neither context pollutes the other, and report them side by side without merging or reranking. **Cap each axis report at ≤400 words.** Output is **only** this block:

```md
### Findings — <scope>

#### Spec

- block · missing | scope creep | wrong · `<file>:<line>`
  - spec: "<quoted SRS / design row>" (`<path>` §<n>)
  - problem: <problem>
  - fix: <fix>

#### Standards

- block | nit · <section letter> · `<file>:<line>`
  - problem: <problem>
  - fix: <fix>

block N · nit N
```

Severities: `block` (must be fixed before merge) · `nit` (optional). Blocks first in each axis. No praise, no
summary paragraph. No findings → `No findings.` An axis with no finding is left out. The count line is the single
last line.

## Basic vs deep

| Pass | Sections | When |
| --- | --- | --- |
| **basic** (default) | A · B · C · D | every task; on a small (S) run report `block` lines only, count line still full |
| **deep** (`--deep`) | A–G | large runs, Gate 2 without a tester, or the user asks |

A basic pass never reads a deep section; a deep finding reported from a basic pass is a reviewer defect.

## A. Spec parity — basic

The SRS is `.howl/ba/srs/<slug>.html` (from `ba-srs`), the design `.howl/ba/design/<slug>.html` (from `ba-design`; legacy `.md` too),
the task plan `.howl/dev/plans/<task>.md`. None present (S run, or `howls-ba` not installed) → skip A and say so
(the `DESIGN.md` item below still applies when that file exists). Every finding quotes the row it grades against.

- A field, column, DTO property, form field or label key with no row in the SRS's field tables → `block`, scope
  creep. Fix: remove it, or report the gap to the PM for the BA.
- A state, transition or role not in the SRS's lifecycle/role matrix → `block`, scope creep.
- A table, column, endpoint or error code differing from the design → `block`, wrong.
- A behaviour row of the task plan with no implementation → `block`, missing.
- Label or status wording differing from the SRS's status vocabulary or `## Terms` → `block`, wrong.
- A comment citing an SRS section that does not contain the claim → `block`, wrong.
- UI code diverging from `.howl/ba/DESIGN.md` (owned by `ba-ui`, howls-ba): hard-coded color, spacing or type
  outside its tokens, a component not in its contract, a screen it does not list → `block`, wrong. Fix: use the
  token/component, or report the gap to the PM for `ba-ui`. No `.howl/ba/DESIGN.md` → skip silently.

## B. Security — basic

Grade against [security.md](security.md); cite its section in each finding. Every item there that the diff
touches is checked; items the diff does not touch are not reported.

## C. Tests — basic

Rules owned by `dev-implement` (`references/tdd.md`, `references/writing-good-tests.md`); this section only grades:

- Logic change with no test written before it (no `TEST-FIRST:` / `RED:` evidence) → `block`.
- A test edited, loosened, skipped or widened to make a failure pass → `block`. Fix: revert, fix the code.
- Mirror assertion (expected value computed by the code under test), or asserting a mock's own calls instead of
  the outcome → `block`.
- A seam test mocking a local-substitutable dependency (database, internal HTTP, queue) or an in-process guard,
  or a test at a seam neither the design nor the approved task plan names → `block`.
- The C1 gate failed, or no `COVERAGE:` line → `block` (`dev-implement` `references/coverage.md`). Coverage
  exclusion or pragma added in the diff → `block`.
- A transition or role × action row the task implements with no unit test → `block`.
- Outside a `pm-orchestrate` run (its docs pass comes after the review), any change with no bullet under
  `## [Unreleased]` in `CHANGELOG.md` → `block`. Fix: `dev-docs sync`.

## D. Code quality — basic

- Business rule or query in the transport layer (handler/controller/component) → `block` (layering: `ba-design`).
- UI wired to hard-coded or empty data (`data={[]}`, stub arrays) or a form with no submit handler in a
  handed-over screen → `block`. Fix: bind it to the service layer, or report it unfinished.
- UI calling the API directly instead of through the project's service/client layer → `block`.
- Client-side filter/sort/pagination over a dataset that can grow; N+1 queries, unbounded loops over remote
  calls → `block`.
- List keys/ids derived from array index; a resource not released (listener, timer, connection) → `block`.
- A new state or action added as an `if status ==` branch instead of a transition-table entry; a collaborator
  constructed inside logic instead of injected → `block`.
- Unjustified type escape (`any`, `# type: ignore`, `@ts-ignore`, unchecked casts) → `block`.
- Logic or a dependency duplicating what the repo, a few lines or the stdlib already give → `block`.
- Dead code: unused exports, props, params, branches → `nit`.

**Fowler smell baseline (`nit`, judgement calls only — documented repo standards always override, skip anything lint/tooling enforces):**
- **Mysterious Name**: unclear function/variable/type name → rename to reveal intent.
- **Duplicated Code**: same logic shape repeated across hunks/files in the diff → extract shared helper.
- **Feature Envy**: method reaches into another object's data more than its own → move onto that data.
- **Data Clumps / Primitive Obsession**: same params travelling together or raw string/number standing in for a domain concept → bundle into a small type/enum.
- **Repeated Switches**: same `switch`/`if`-cascade on a type repeated across the diff → map or polymorphism.
- **Speculative Generality / Middle Man**: abstraction, hook or pass-through wrapper added for unrequested future needs → inline/delete.
- **Shotgun Surgery / Divergent Change**: one logical change scattered needlessly or one file changing for unrelated reasons → co-locate by responsibility.

## E. UX states & accessibility — deep (UI changes only)

- A data area missing one of `loading | empty | error | saving` → `block`, one finding per missing state.
- A write button not blocking double submit, a destructive action without confirmation → `block`.
- `403` leaking record details, `409` silently overwriting → `block`.
- Actions shown/hidden without the server's `allowedActions` (or equivalent) → `block`.
- Hard-coded display string in a project that has i18n; key missing in one locale → `block`.
- Icon-only button or placeholder-only control without an accessible label; click handler on a
  non-interactive element without role, tabindex and keys; overlay not trapping focus, closing on `Esc` or
  returning focus; focus outline removed without replacement → `block`.
- Empty-because-filtered not distinguished from no-data-yet, or no way to reset the filter; load error with no
  retry → `block`.
- Color as the only signal; contrast < 4.5:1; tap target < 40×40 px → `nit`.

## F. AI tells — deep

- Placeholder copy, lorem ipsum, "Sample item 1", fake names, "TODO: implement" in a handed-over file → `block`.
- Emoji instead of the project's icons; comments that restate the code → `block`.
- Generic names: `MyComponent`, `data2`, `handleClick2`, `utils2` → `nit`.
- Over-engineering: interface with one implementation, factory for one product, config for a constant → `block`.

## G. Data & operations — deep

- Destructive or non-reversible migration without an ADR → `block`.
- An already-applied migration edited, reordered or removed → `block` (migrations are append-only).
- A form/DTO field absent from the persisted `create`/`update` data (silent drop); a new table or column
  no code in the diff reads or writes (zombie schema) → `block`.
- Missing index for a new filter/sort/scope column; readiness check missing a new dependency or migration → `block`.
- Log line missing correlation id/operation/outcome → `block`.
- Dev URL, `localhost`, debug flag or sensitive source map in a production artifact → `block`.
