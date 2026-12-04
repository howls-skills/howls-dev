# The TDD cycle

Load before `red`/`green`, and again whenever you catch yourself arguing with the Iron Law.

## Modes

The mode decides how tightly you run the loop, never whether a test is written first.

| Mode | Loop | Evidence |
| --- | --- | --- |
| `vertical` (default inside `pm-orchestrate` / `pm-orca`) | One tracer-bullet slice at a time: write 1 seam test → run ONLY that targeted test file/filter (fast RED) → write minimal code → run targeted test (GREEN) → repeat. Run full suite once at integration check, not per slice. | `RED:` → `GREEN:` targeted lines + `Verify` exit 0 |
| `strict` (standalone, bug fixes, or when asked) | Same vertical RED → GREEN per behaviour, plus full test file + typecheck verification | `RED` → `GREEN` per behaviour |
| `deferred` (fallback only when runner cannot execute incrementally) | Write test before editing production code, verify once at task end | `TEST-FIRST:` lines + task-end log |

**Avoid horizontal slicing (bulk test writing before running):** writing all tests up front before running the first one commits to imagined internal structure, lowers real branch coverage and creates brittle mock assertions. Prefer `vertical`: each passing slice informs the next.

## The Iron Law

```
NO PRODUCTION LOGIC WITHOUT ITS TEST WRITTEN FIRST
(vertical / strict: ...SEEN FAILING ON TARGETED RUN FIRST)
```

Wrote code first? Delete it, then implement again from the test. Never edit a test, loosen an assertion, add a skip or widen a matcher to make a suite green: fix the code.

## RED → GREEN (vertical tracer-bullet)

| Step | What you do | What proves it |
| --- | --- | --- |
| **RED** | One seam, one behaviour, real public interface, name states the break | Targeted run: `RED: <cmd> exit <code> · <n> failed: <name>` |
| **GREEN** | Simplest production code that passes — no speculative option, flag or abstraction | Same targeted run: `GREEN: <cmd> exit 0 · <n> passed` |
| **NEXT SLICE** | Repeat for the next behaviour in the brief; run the slice's `Verify` command + typecheck once done | `Verify` exit 0 |

**Refactoring belongs after GREEN / at review stage:** keep the RED → GREEN loop tight and minimal; defer structural refactoring until the slice is green or the integration `dev-review` flags duplication/smells.

Verify-RED outcomes:
- Fails with the expected assertion/status → GREEN.
- Fails to compile/import because the unit does not exist yet → legitimate RED for a new unit (typos are not).
- **Passes immediately** → you tested existing behaviour or wrote a tautology. Fix or delete the test.

## Rationalizations

| Excuse | Reality |
| --- | --- |
| "Too simple to break" | One-line permission checks are where the worst findings live. A targeted test takes seconds. |
| "I'll write all tests first, then all code" | Horizontal slicing tests imagined shape instead of real behaviour and leaves uncovered branches. Go one slice at a time. |
| "Running tests per slice is too slow" | Run ONLY the single test file or filter (`-Dtest=FooTest`, `vitest run foo.test.ts`), not the full repo suite. |
| "I clicked through it, it works" | No record, no re-run, and no coverage of direct API calls bypassing the UI. |
| "This framework is hard to test" | Test at the pre-agreed public seam (HTTP/controller/mounted view) and stub only external boundaries. |
| "The test runner is not installed" | Report `pending: <missing>` and the install command; never fake `passed`. |

## Red flags — stop and restart the cycle

- Production code exists with no `RED:` (or `TEST-FIRST:`) predating it.
- The new test passed on its first run before the production code existed.
- Expected values were recomputed using production logic (tautological assertion) or the test only asserts mock calls.
- "And" in a test name; "just this once" in your reasoning.

## When stuck

| Problem | Move |
| --- | --- |
| Don't know how to test it | Write the call at the public seam and the expected response first; the implementation falls out of it. |
| Test needs six mocks | The unit is too coupled or the seam is too low. Move up to the public seam and keep local collaborators real. |
| Setup longer than the test | Extract a fixture/builder in the test tree, never in production code. |
| Behaviour needs the database | Use the real test engine at the seam (`H2`/test Postgres); flag `pending` only if no engine exists. |
| Behaviour needs a running browser | Blackbox runtime checks belong to `tester-run`; unit-test the view/service seam underneath. |
| Test keeps changing shape | Requirement is ambiguous — report to PM for BA (`ba-srs`), do not guess. |

## Bug fix, worked example (`strict`)

**Bug:** a reviewer can approve a record they submitted themselves.

**RED** — real authorization, storage stubbed at the boundary:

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
```

**GREEN** — minimal, in the application service:

```python
if actor.username == rec.submitted_by:
    raise Forbidden("FORBIDDEN")
```

```
GREEN: pytest tests/test_approval.py exit 0 · 9 passed
```

Never fix a bug without the regression test that reproduces it.
