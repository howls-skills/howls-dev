# Review checklist

Load for `review`. Input: the diff since the task's base commit, or a path. Output is **only** this block:

```md
### Findings — <scope>

#### block

- `<file>:<line>`
  - problem: <problem>
  - fix: <fix>

#### should

- …

#### nit

- …

block N · should N · nit N
```

No praise, no summary paragraph. No findings → `No findings.` A group with no finding is left out. The count
line is the single last line.

## Basic vs deep

| Pass | Sections | When |
| --- | --- | --- |
| **basic** (default) | A · B · C · D | every task; on a small (S) run report `block` lines only, count line still full |
| **deep** (`--deep`) | A–G | large runs, Gate 2 without a tester, or the user asks |

A basic pass never reads a deep section; a deep finding reported from a basic pass is a reviewer defect.

## A. SRS and design parity — basic

The SRS is `.howl/ba/srs/<slug>.md` (from `ba-srs`), the design `.howl/ba/design/<slug>.md` (from `ba-design`),
the task plan `.howl/dev/plans/<task>.md`. None present (S run, or `howls-ba` not installed) → skip A and say so
(the `DESIGN.md` item below still applies when that file exists).

- A field, column, DTO property, form field or label key with no row in the SRS's field tables → `block`.
  Fix: remove it, or report the gap to the PM for the BA.
- A table, column, endpoint or error code differing from the design → `block`.
- A behaviour row of the task plan with no implementation → `should`.
- A state, transition or role not in the SRS's lifecycle/role matrix → `block`.
- Label or status wording differing from the SRS's status vocabulary → `should`.
- A comment citing an SRS section that does not contain the claim → `should`.
- UI code diverging from the root `DESIGN.md` (owned by `ba-ui`, howls-ba): hard-coded color, spacing or type
  outside its tokens, a component not in its contract, a screen it does not list → `should`. Fix: use the
  token/component, or report the gap to the PM for `ba-ui`. No `DESIGN.md` in the repo → skip silently.

## B. Security — basic

Grade against [security.md](security.md); cite its section in each finding. Every item there that the diff
touches is checked; items the diff does not touch are not reported.

## C. Tests — basic

Rules owned by `dev-implement`; this section only grades:

- Logic change with no test written before it (no `TEST-FIRST:` / `RED:` evidence) → `block`.
- A test edited, loosened, skipped or widened to make a failure pass → `block`. Fix: revert, fix the code.
- Mirror assertion (expected value computed by the code under test) → `should`.
- Asserting a mock's own calls instead of the outcome → `should`.
- C1 of the changed source files < 90%, or no `COVERAGE:` line → `block` (statement-only tool: statements;
  rules in `dev-implement` `references/coverage.md`). Coverage exclusion or pragma added in the diff → `block`.
- A transition or role × action row the task implements with no unit test → `should`.
- A user-visible change with no bullet under `## [Unreleased]` in `CHANGELOG.md` → `should`. Fix: `dev-docs
  changelog`.

## D. Code quality — basic

- Business rule or query in the transport layer (handler/controller/component) → `should`
  (layering: `ba-design`).
- UI wired to hard-coded or empty data (`data={[]}`, stub arrays) or a form with no submit handler in a
  handed-over screen → `block`. Fix: bind it to the service layer, or report it unfinished.
- UI calling the API directly instead of through the project's service/client layer → `should`.
- Client-side filter/sort/pagination over a dataset that can grow → `block`.
- N+1 queries, unbounded loops over remote calls → `should`.
- Unjustified type escape (`any`, `# type: ignore`, unchecked casts, `@ts-ignore`) → `should`.
- Dead code: unused exports, props, params, branches → `nit`.
- Duplicated logic already available in the repo (helper, util, dependency) → `should`.
- List keys/ids derived from array index instead of a stable id → `should`.
- Resource not released (listener, timer, connection, file handle) → `block`.
- New dependency for what a few lines or the stdlib does → `should`.

## E. UX states & accessibility — deep (UI changes only)

- A data area missing one of `loading | empty | error | saving` → `block`, one finding per missing state.
- A write button not blocking double submit → `should`.
- A destructive action without confirmation → `block`.
- Empty-because-filtered not distinguished from no-data-yet, or no way to reset the filter → `should`.
- Load error with no retry → `should`.
- `403` leaking record details, `409` silently overwriting → `block`.
- Actions shown/hidden without the server's `allowedActions` (or equivalent) → `should`.
- Hard-coded display string in a project that has i18n; key missing in one locale → `should`.
- Icon-only button without an accessible label; control with only a placeholder as label → `should`.
- Click handler on a non-interactive element without role, tabindex and keyboard handling → `should`.
- Overlay that does not trap focus, close on `Esc`, or return focus → `should`.
- Focus outline removed without replacement → `block`.
- Color as the only signal; contrast < 4.5:1; tap target < 40×40 px → `nit`.

## F. AI tells — deep

- Placeholder copy, lorem ipsum, "Sample item 1", fake names in running code → `block`.
- Emoji instead of the project's icons → `should`.
- Comments that restate the code, "TODO: implement" in a handed-over file → `should`.
- Generic names: `MyComponent`, `data2`, `handleClick2`, `utils2` → `nit`.
- Over-engineering: interface with one implementation, factory for one product, config for a constant → `should`.

## G. Data & operations — deep

- Destructive or non-reversible migration without an ADR → `block`.
- An already-applied migration edited, reordered or removed → `block` (migrations are append-only).
- New table or column that no code in the diff reads or writes (zombie schema), or a form/DTO field absent from
  the persisted `create`/`update` data (silent drop) → `should`.
- Missing index for a new filter/sort/scope column → `should`.
- Log line missing correlation id/operation/outcome → `should`.
- Readiness check that does not cover a new dependency or migration → `should`.
- Dev URL, `localhost`, debug flag or sensitive source map in a production artifact → `block`.
