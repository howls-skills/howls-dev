---
answers: bug-NN
---

# Fix batch fix-NN
- branch: <branch> · commit: <sha> · created: <yyyy-mm-dd hh:mm>

> Written by `dev-bugfix batch`. `NN` = the number of the bug batch it answers. Canonical format:
> pm-orchestrate (howls-pm) `references/handoff.md`. Rows: fixed bugs, and `wontdo` bugs (not a bug / not to be
> fixed) confirmed by the user or PM; delete the `>` lines.

| Testcase_ID | Root cause | Fix (files) | Regression unit test | Status |
| --- | --- | --- | --- | --- |
| `<ID>` | <mechanism, one sentence> · `<confirm cmd>` | `<path>`, `<path>` | `<test file> › <name>` \| runtime-only: <why> | fixed |
| `<ID>` | wontdo: <by design per SRS §<n> \| duplicate of `<ID>` \| intended behaviour> · confirmed by <user\|PM> | - | - | wontdo |

## Not fixed

- `<ID>` — not reproduced: needs <what> | hypothesis only: <H1> | not a bug per SRS §<n>: <why> (to PM) | design gap: <what> (to PM) | sweep: `<path>` same mechanism, out of batch scope.

## Evidence

- `SWEEP: <cmd> → <n> hits` per mechanism (hits fixed here or under Not fixed as `sweep: <path>`).
- RED → GREEN per regression test; `COVERAGE:` line for the changed files.
