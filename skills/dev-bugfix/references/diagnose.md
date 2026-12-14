# Diagnose

Load for `diagnose`, `reproduce` and the diagnosis step of `batch`: reproduce → evidence → hypotheses → confirm.
Standalone output: [../templates/diagnosis.template.md](../templates/diagnosis.template.md); in a batch, the root
cause goes into the fix-batch row.

## 0. Before reading code

1. Extract the greppable tokens from the report, verbatim: exact error string, status code, error `code`, class or
   component name, i18n key, endpoint, command.
2. Grep the repo for them, and recall past cases (`.howl/pm/study/`, via `pm-case-study` when installed). Each hit
   becomes a hypothesis with its confirm command pre-filled.
3. Read `.howl/dev/project.md` for the chain the symptom sits on (endpoint → handler → service → storage, or
   screen → service → API client) and open only the cited lines.

## 1. Reproduce

One reproduction command first: red-capable (fails while the bug exists), deterministic, fast, agent-runnable.
No fix before it exists. None can be built (no app, no data) → `repro: not reproduced — needs <what>`, continue
with static evidence only; the row goes under the fix batch's `Not fixed` as `hypothesis only`.

| Where the symptom lives | Smallest reproduction | Evidence line |
| --- | --- | --- |
| Service / domain / authorization logic | A unit test, named but not yet written | `REPRO: <test cmd filtered to it> exit 1 · <message>` (only if it exists) |
| Client logic (state, API-client error mapping) | A unit test name plus the fake response it needs | same |
| API (status, body, headers) | `curl -si` with the failing payload, or the browser's network entry | `REPRO: <METHOD> <path> → <status> · <code> · <correlation id>` |
| UI runtime only (render, navigation, i18n, CSS) | Browser automation (order in §2): navigate → wait → console + snapshot | `REPRO: <url> · console <n> errors · <first error line>` |
| Startup / configuration | The server or container log filtered to the tokens | `REPRO: <log cmd> \| grep -n "<token>" · <line>` |
| Build / compile | The project's build command, then the same with the toolchain version the project pins | `REPRO: <build cmd> exit 1 · <first error line>` |

- A unit-level reproduction becomes the regression test, written in the `fix` step with the `strict` cycle of
  `dev-implement`; during diagnosis only its name and the assertion it will make.
- A build that fails only under the build tool/CI: compare the toolchain that actually ran (`<tool> --version`
  inside and outside) and the effective configuration value (parent/inherited config counts).
- A reproduction needing a data fixture is still a reproduction: name the fixture precisely.
- It worked before → `git bisect run <reproduction command>` finds the commit.

## 2. Evidence by layer

Top-down; stop at the first layer that shows the mechanism. Each line: what was run, exit code or status, the one
line that matters.

| Layer | How | Write down |
| --- | --- | --- |
| Browser | console messages, network requests filtered to the API, DOM snapshot | first uncaught error, failing request + status + body `code`, raw i18n key visible |
| API | the failing response body; then the same call without the UI (`curl -si`) | status, `code`, correlation id; whether UI and direct call differ |
| Server log | the app/container log filtered by correlation id or token, with context lines | the first root-cause line (`Caused by`, innermost exception, panic line); the startup line that should exist and does not |
| Database | read-only `SELECT` on the rows involved and the migration history table | actual state/version vs what the UI showed; migration applied or missing |
| Tests | the existing tests for the path, filtered | already covered and passing → the bug is elsewhere; failing → that is the reproduction |
| Build | toolchain versions, effective configuration, dependency resolution | the version that ran vs what the project pins |

- Browser automation order: Orca's embedded browser when Orca is running, in a new tab of your own
  (`orca tab create --url <url> --profile <id> --json`, never the `default` profile, never a tab you did not open),
  then `orca snapshot`, `orca console`, `orca network` with `--page <browserPageId>`; only when Orca is not running:
  Playwright MCP, else chrome-devtools MCP; none available → say so and continue with the other evidence layers.
- A hidden button is not authorization: when UI and direct call differ, the backend gap is a security finding
  regardless of the UI.
- A line that supports or refutes no hypothesis is dropped.
- Temporary debug logs carry `[DEBUG-<4 chars>]`; `scripts/debug-clean.sh [--base <sha>]` over the changed paths
  returns `none` (exit 0) before the fix batch is written.
- Never print secrets from logs or env; redact tokens and personal data.

## 3. Hypotheses

- At most 3, ordered by evidence. Each falsifiable — `If <X> is the cause, then <observable>` · evidence for ·
  evidence against · confirm command (one command whose output settles it).
- Every hypothesis refuted → shrink the reproduction until every remaining element is load-bearing, then write a
  new set.
- A past-case hit is H1 only if nothing collected so far contradicts it.
- Two symptoms with different mechanisms are two root causes → note the second under Split out.
- Ask once per hypothesis "why did the code believe the wrong thing?" — the answer is the mechanism.

## 4. Confirm

`root cause: confirmed` only when the confirm command ran in this session and showed the mechanism. Otherwise
`hypothesis(n)` and the file names the command the reproduction task will run.

Then fill: blast radius (files, layer, whether authorization or schema change is implied), the regression test
name, split-out items, size suggestion — S: one function/component, files known · M: ≤ 5 files, ≤ 1 endpoint ·
L: schema, cross-module, or authorization matrix.

## When stuck

| Problem | Move |
| --- | --- |
| No running app | Static layers only (tests, code, config); `repro: not reproduced — needs running app` |
| No data to trigger the path | Name the fixture; a unit test with a stubbed repository usually reproduces the logic path |
| Generic error (`500`, `INTERNAL_ERROR`) | Follow the correlation id into the server log; the first root-cause line is the token |
| UI hides the action but the API allows it (or the reverse) | Two layers, two hypotheses; the backend one is a security finding |
| Same symptom, two mechanisms | Two root causes; never merge them |
| Intermittent, or two attempts failed | Stop; hand the file to the strongest available model with what was tried |
| Reproducing test would need six mocks | Design finding for the plan, not a reason to skip reproduction |

## Red flags — go back a step

- A fix is being written and no reproduction line exists.
- More than 3 hypotheses, or one whose confirm command is "read more code".
- "Probably", "should be", "chắc là" in a root-cause line.
- The proposed fix hides the symptom (catch-and-ignore, hide the button, retry loop).
- The diagnosis bundles a cosmetic change with the bug.
- A subagent's "found it" without a command and its output.
