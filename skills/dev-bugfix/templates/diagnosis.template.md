---
slug: <slug>
created: <YYYY-MM-DD>
root_cause: <confirmed | hypothesis>
---

# Diagnosis — <one-line symptom>

> < 30 lines. Written by `dev-bugfix diagnose`. Delete the `>` lines when done.

- **Symptom**: `<exact error text or console line>`
  - seen at <screen / endpoint / command / log>, as <role or user type>, since <commit | deploy | unknown>.
- **Expected vs actual**: expected <one sentence>; actual <one sentence>.
- **Repro**: ✓ `<cmd>` exit <code> · <what it showed>
  - or: not reproduced — needs <running app | data fixture | account | database | environment>.
- **Evidence** (layer order, stop at the first that shows the mechanism):
  - browser: <console line | request method path → status · code · correlation id> (or `n/a`)
  - API: <status · body code · direct call vs UI> (or `n/a`)
  - server log: `<cmd>` → <first root-cause line> (or `n/a`)
  - database: <row / state / migration> (or `n/a`)
  - tests: `<cmd>` exit <code> · <test name> (or `n/a`)
  - build: <toolchain version actually used · effective setting> (or `n/a`)
- **Hypotheses** (≤3, best first):
  - H1 <mechanism> — for: <evidence> · against: <evidence | none> · confirm: `<cmd>`
- **Root cause**: confirmed — <mechanism, one complete sentence> · `<confirm cmd>`
  - or: hypothesis(n) — confirm with `<cmd>` in task 1.
- **Fix candidate**: ✓ `<cmd>` exit 0 (scratch copy) | none.
- **Blast radius**: <file:line …> · layer <server | client | data | build | config>
  - authorization or schema change implied: <no | yes: what>.
- **Regression test**: `<test file> › <test name>` | runtime-only: <browser step>.
- **Split out**: <cosmetic or second-mechanism items | none>.
- **Size suggestion**: S | M | L — <reason from blast radius>.
- **Matched**: <past case id | none>.
