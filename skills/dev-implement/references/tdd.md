# The TDD cycle

Load before `red`/`green`, and again whenever you catch yourself arguing with the Iron Law.

## Modes

The mode decides **when** a test runs, never **whether** it is written first.

| Mode | `red` | `green` | Evidence |
| --- | --- | --- | --- |
| `deferred` | Write the test, do not run it | Once, in the task-end `coverage` run | `TEST-FIRST:` lines + that single log |
| `strict` | Write and run | Right after the minimal code, per behaviour | `RED` → `GREEN` per behaviour |

- `deferred` buys one test pass per task instead of two per behaviour. It keeps the ordering guarantee — the
  `TEST-FIRST:` line predates the production edit — and gives up only the per-task observation of the failure.
- Pick `strict` for a bug fix (you need to *see* the reproduction), for standalone use, or when the user asks.

## The Iron Law

```
NO PRODUCTION LOGIC WITHOUT ITS TEST WRITTEN FIRST
(strict: ...SEEN FAILING FIRST)
```

A test written after the code tests what you remembered, not what you forgot. Wrote the code first? Delete it,
then implement again from the test.

## RED → verify → GREEN → verify → REFACTOR

| Step | What you do | What proves it |
| --- | --- | --- |
| **RED** | One test, one behaviour, real code, name states the break | The test file; `deferred`: `TEST-FIRST:` line |
| **verify RED** (`strict`) | Run the exact narrowed command | `RED: <cmd> exit <code> · <n> failed: <names>` |
| **GREEN** | Simplest production code that passes. No extra option, flag or abstraction for a caller that does not exist | — |
| **verify GREEN** | `strict`: same command, then the whole file | `GREEN: <cmd> exit 0 · <n> passed` |
| **REFACTOR** | Remove duplication, improve names — behaviour unchanged | Same command still exits 0 |

Verify-RED outcomes (under `deferred`, read the same three cases off the task-end log):

- Fails with the expected message → GREEN.
- Fails to compile/import because the unit does not exist yet → a legitimate RED for a new unit; say so. A typo
  in the test is not.
- **Passes** → you tested existing behaviour. Fix the test until it fails, or delete it.

## Rationalizations

| Excuse | Reality |
| --- | --- |
| "Too simple to break" | One-line permission checks are where the worst findings live. The test costs a minute. |
| "I'll write the tests after" | Tests after answer "what does this do?"; tests first answer "what should this do?". |
| "`deferred` means I can skip the test until the end" | It delays the *run*, never the *writing*. A task with no `TEST-FIRST:` line is a red flag. |
| "I clicked through it, it works" | No record, no re-run, and no coverage of a direct API call bypassing the UI. |
| "Deleting two hours of code is wasteful" | The hours are spent either way; untested code is waste with interest. |
| "It is only a copied template" | Unmodified → out of scope. Change one line of logic and it needs a test. |
| "This framework is hard to test" | Inject the boundary (storage, client, clock) through the constructor/parameters. A unit that truly needs the whole runtime is a design finding. |
| "The test runner is not installed" | That is `pending`, not "no test". Write it and name the install command. |
| "The SRS is not final yet" | Then the behaviour is not ready. Test the agreed row; leave the rest. |

## Red flags — stop and restart the cycle

- Production code exists and no `TEST-FIRST:` (or `RED:`) line predates it.
- The new test passed on its first run against code it was not written for.
- You cannot explain in one sentence why the test failed.
- You edited an assertion, added a skip or widened a matcher after seeing red.
- The evidence is "should pass now", "looks right", or a subagent's word.
- The test only asserts that a mock was called.
- "And" in a test name; "just this once" in your reasoning.

## When stuck

| Problem | Move |
| --- | --- |
| Don't know how to test it | Write the call you wish existed, then the assertion. The API falls out of it. |
| Test needs six mocks | The unit is too coupled. Inject the boundary; keep the rest real. |
| Setup longer than the test | Extract a fixture/builder in the test tree, never in production code. |
| Behaviour needs the database | Split: the rule goes to a service test with a stubbed repository; the query goes to a real-engine test (`pending` if none). |
| Behaviour needs a running app/browser | Not a unit test. Blackbox runtime checks belong to the tester (`tester-run`); unit-test the logic underneath. |
| The test keeps changing shape | The requirement is ambiguous. Report it to the PM for the BA (`ba-srs`); do not guess. |

## Bug fix, worked example

**Bug:** a reviewer can approve a record they submitted themselves.

**RED** (`strict`) — real authorization, storage stubbed at the boundary:

```python
def test_reviewer_cannot_approve_own_submission():
    repo = FakeRepo([record(id=7, status="PENDING_APPROVAL", submitted_by="ann")])
    service = ApprovalService(repo, authz=Authorization())

    with pytest.raises(Forbidden) as err:
        service.approve(record_id=7, actor=user("ann", roles=["reviewer"]))

    assert err.value.code == "FORBIDDEN"
    assert repo.get(7).status == "PENDING_APPROVAL"
    assert repo.history == []
```

```
RED: pytest tests/test_approval.py -k own_submission exit 1 · 1 failed: test_reviewer_cannot_approve_own_submission
  DID NOT RAISE Forbidden — status APPROVED
```

The record was approved: the bug is reproduced, not a typo.

**GREEN** — minimal, in the application service (not the handler, not the UI):

```python
if actor.username == rec.submitted_by:
    raise Forbidden("FORBIDDEN")
```

```
GREEN: pytest tests/test_approval.py exit 0 · 9 passed
```

**REFACTOR** — the same predicate belongs in `allowedActions`, so the UI hides the button for the same reason the
server refuses. Add the gating test first, then move the predicate into one function used by both.

Never fix a bug without the test that reproduces it: the test is what stops it coming back.
