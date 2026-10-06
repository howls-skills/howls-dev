# ADR-<NNNN>: <Short decision title, active voice>

> Write to `.howl/dev/adr/NNNN-<slug>.md` in the target repository (`NNNN` = next free number).
> Delete these `>` lines once filled in.

| Field | Value |
| --- | --- |
| Status | `Proposed` \| `Accepted` \| `Superseded by ADR-<NNNN>` \| `Rejected` |
| Date | `YYYY-MM-DD` |
| Scope | `<module / service / contract>` |
| Decision maker | `<role>` |
| Deviation | Layout split \| New service \| Database/auth/framework/runtime \| New dependency \| Breaking contract \| Repo convention |

## Context

The real constraints, not the solution, in complete sentences for a reader outside the session:

- What is the default for this situation (the repo's convention, or `dev-architecture/references/module-architecture.md`)?
- Why is it insufficient? Cite numbers, errors or a concrete requirement — not preference.
- The detected stack and the parts of it this decision touches.

## Decision

One declarative sentence: "We will <do what> for <what scope>." Then one sentence on where it applies (which
module, from which version).

## Options considered

| Option | Pros | Cons | Why not chosen |
| --- | --- | --- | --- |
| Keep the default | | | |
| <Option B> | | | |
| <Chosen option> | | | (chosen) |

## Evidence

Commands actually run and their real output, not predictions: smoke test, benchmark, size or build time,
compatibility check — whichever the decision rests on.

- `<command>` → `<result>`

## Consequences

- Positive: …
- Negative and maintenance cost: …
- Conditions under which this decision would be reversed: …

## Verify after applying

The post-deploy verification steps this decision changes or adds.

1. …
