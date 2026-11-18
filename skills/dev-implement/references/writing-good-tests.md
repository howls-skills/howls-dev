# Writing good tests

Load when writing or changing a test, adding a mock, or adding a test helper. Examples are illustrative; use the
repo's own runner, assertion style and helpers.

Two questions govern everything below:

```
1. What production change would make this test fail?
2. Does this test exercise the real thing?
```

## 1. Name the break

The test name says which production change turns it red: a wrong branch, a missing side effect, a wrong argument,
a boundary, a broken contract. If the answer is "someone renamed a constant" or "reworded a message", the test is
a change detector: it fires on every intentional edit and sleeps through real bugs.

| Instead of | Assert |
| --- | --- |
| `MAX_LIMIT == 100` | `limit=101` → 400 `INVALID_LIMIT`, and `limit=100` returns a page |
| the exact error message text | the status and the stable error `code` |
| `SORTABLE contains "name"` | `sort=(SELECT 1)` → 400 `INVALID_SORT`, no query executed |

Good names: `submit_from_approved_is_rejected_as_invalid_transition`,
`record_outside_scope_is_reported_as_not_found`, `stale_version_is_rejected_before_any_write`.

## 2. Derive the expected value by hand

An expectation computed by the code under test is a tautology: it passes whatever the code does. Take it from an
independent source (the SRS row, a hand calculation).

```ts
// ❌ mirror assertion
expect(queryString(filters)).toBe(queryString(filters));
// ✅ hand-written literal
expect(queryString({ q: 'red car', status: 'DRAFT', year: undefined })).toBe('?q=red+car&status=DRAFT');
```

Build expected objects field by field with literals, or assert only the fields the behaviour is about.

## 3. Assert real behaviour, never the mock

A mock assertion passes because the mock is there. It says nothing about your code.

```ts
// ❌ tests the mocking library
expect(authz.require).toHaveBeenCalledWith(actor, 'SUBMIT');
// ✅ tests the service: no SUBMIT → 403 and nothing written
await expect(service.submit(1, actor)).rejects.toMatchObject({ status: 403 });
expect(repo.updates).toHaveLength(0);
```

Asserting a call earns its place only when the call **is** the behaviour (e.g. "the audit entry is written with
these fields") — then capture the argument and assert its fields.

## 4. Mock only at process boundaries

Unit tests:

In a unit test, below the seam:

| Dependency | Mock it? |
| --- | --- |
| Database / repository | Yes — stub reads, capture writes. Query and migration behaviour get a real-engine test; an in-memory substitute or mocked driver there is `pending`, naming the command the owner must run |
| HTTP / network / message broker | Yes |
| Clock, randomness, filesystem | Yes — inject them |
| Authorization component | **No** — build the real one with a fixture identity; mocking it deletes the rule under test |
| The service, inside a handler/transport test | Yes — that test is about status/body mapping only |
| The project's own API client, inside a client-service test | No — headers, auth, timeout and error mapping are part of the behaviour |
| i18n translate function | Stub to return the key, and assert keys |

- Before mocking a method, list its side effects; if the test depends on one, you are mocking too high.
- Fake responses mirror the **complete** real shape (`version`, `allowedActions`, pagination fields). A partial
  fixture passes the test and breaks the screen.

Seam tests: each behaviour the task delivers has one test driving the seam in the task plan's `Seam` column (from
the design's `## Test seams`; no design → named in the plan by the same rule, the highest seam that can drive the
behaviour, approved with it). At a seam, in-process code is real and local-substitutable dependencies (database,
internal HTTP, queue, the filesystem in a temp directory) run for real; only remote-owned and true-external dependencies are mocked, at the boundary.
The real dependency cannot run here → the row is `pending: <command the owner must run>`, never a mock passed off
as the seam test. Do not layer: a behaviour proved at a seam gets no second test lower down; a lower-level unit
test exists only for branches the seam test cannot reach (what the C1 gate asks for).

## 5. Test-only code stays in tests

A `reset()`, `clearCache()` or `setClockForTest()` on a production unit is production surface only tests call —
until a job calls it. Fixtures, builders and fake clocks live in the test tree. Production needs a seam → inject
it.

## 6. Table-driven tests for matrices

Spec matrices — role × action, status × action, input × status code — become one parameterized test with literal
expectations, one row per spec row, so a missing row is visibly a missing case:

```python
@pytest.mark.parametrize("role,status,expected", [
    ("reviewer", "PENDING_APPROVAL", {"VIEW", "APPROVE", "RETURN"}),
    ("reviewer", "DRAFT",            {"VIEW"}),
    ("editor",   "DRAFT",            {"VIEW", "EDIT"}),
])
def test_allowed_actions_match_spec_matrix(role, status, expected): ...
```

## The mutation check

Before calling a test file done, mutate the production code in your head; at least one test must fail for each:

- a flipped condition;
- a removed side effect (the audit write deleted);
- a wrong constant (403 → 404, limit 100 → 1000);
- an empty return (`allowedActions` → empty);
- missing validation for null, blank, zero, unauthenticated or out-of-scope input.

A mutation nothing catches means the behaviour is unprotected — or the test is tautological.

## Warning signs

- Setup and assertion share the same object or builder.
- The test can only fail by throwing (no assertion on a value).
- Mock setup is more than half the test.
- The test asserts a log line, a comment or a file's text — unless that output is the behaviour (CLI stdout, a
  generated report).
- The test would still pass if the feature were deleted.
- A helper on a production unit is called from tests only.
