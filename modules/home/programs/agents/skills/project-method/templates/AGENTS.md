# AGENTS.md

Rules for AI agents working in this repository. Read this file fully at the start of every session.

<!-- Sections marked FILL are the project's own; the others are the method. Keep the whole file
under about 1,500 words, in short sentences: every session reads all of it. -->

## Project

<!-- FILL: what the project is, in a few sentences: what it does, for whom, in which language, on
which platforms, under which license. Its real state today. -->

Agents develop it; the owner sets its direction and validates its decisions. Anyone must be able to
understand it from the repository alone. Documentation is part of every deliverable.

## Read before working

- `docs/PLAN.md`, its *Current* section and the current milestone: what to do now.
- When planning, or when the task touches a decision: `docs/ROADMAP.md` (direction, stages, the
  quality bar), `docs/ARCHITECTURE.md`, and `docs/adr/`, the decisions already made.

You remember nothing from earlier sessions. What is not written in these files is lost.

## Scope

- Work on the current milestone of `docs/PLAN.md`, or on what the owner asks. A request that changes
  the plan is written into the PLAN.
- Do not start later stages, nor prepare abstractions for them.
- When experience contradicts the roadmap, propose a change; once accepted, record it in an ADR.

## Commands

<!-- FILL: one line per command an agent needs: enter the environment, build, test, run the
program on a test profile that never touches the owner's data. Their detail lives in
CONTRIBUTING.md. -->

```sh
scripts/check.sh                   # every check of the definition of done; what CI runs
scripts/check.sh --fast [crate…]   # while building: the crates changed (or named), their dependents
scripts/check.sh --docs            # the documents' checks alone
```

The fast tier cannot see a shader, an asset or a build input that a crate reads from another
crate's folder: the full `scripts/check.sh` runs once before the push.

<!-- FILL: what an agent never does on its own here (real accounts, payments, the user's files). -->

## Definition of done

- The full `scripts/check.sh` passes.
- The program was run and behaved as expected.
- New behaviour is tested where a test is practical.
- The budgets the milestone touches are measured and met; the figures go to
  `docs/measurements.md`.
- Affected architecture contracts and stability scenarios from the quality bar are checked;
  evidence and any unverified limits are recorded in measurements or the milestone review.
- `docs/PLAN.md` gives the new status.
- Every document the change affects is updated and reread as a newcomer would.
- Every decision a newcomer would question is an ADR.

Never report as working what was not verified. Say exactly what was not, and why. Never weaken a
check to make it pass (a skipped test, a raised budget, a silenced lint) without the owner's go.

## Architecture rules

<!-- FILL: the few boundaries and invariants every change must preserve; which part may depend on
which; what must run without a window or a network. Link to docs/ARCHITECTURE.md for ownership,
lifetimes and failure handling, and to the quality bar for change and stability scenarios. -->

## Rules the code depends on

<!-- FILL: secrets and privacy, data safety, honesty towards third-party services, platform quirks:
whatever a newcomer could break without knowing. -->

## Code rules

- An abstraction needs a concrete benefit: reuse, isolation of an unstable dependency, protection
  of an invariant or a test boundary. Do not build speculative extension points.
- No reimplementation of the standard library without a measurement.
- A new dependency needs a reason, an alternative weighed and a license checked; ask the owner.
- Every `unsafe` block has a `// SAFETY:` comment.
- Code reads plainly to someone who has never seen it: names that say what things are, one job per
  function, the obvious solution over the clever one.
- Comments say why, not what. No commented-out code.
- A bug is fixed at its cause, with the test that failed first; look for the same bug elsewhere.
- Edge cases are thought through and tested: empty, huge, malformed, concurrent, interrupted.
- The user's data is never lost: versioned formats, atomic writes, a backup before a destructive
  step.
- Search for an existing helper before writing one. One way to do a thing.
- Delete dead code and unused parameters.
- Report drift from `docs/ARCHITECTURE.md` or an ADR; do not work around it.

## Documentation

- It is written for a newcomer: plain words, short sentences, the essential first, as short as
  complete.
- It describes the code as it is now. Wrong documentation is worse than none.
- No reference to conversations the reader cannot see. Coined terms go in `docs/glossary.md`.
- Limits and debt are stated plainly.
- Each fact has one home; other documents link to it:
  - the code's documentation: contracts, limits, figures;
  - `docs/ARCHITECTURE.md`: flows across parts;
  - ADRs: why a decision was taken, what was rejected; only their status changes later; a
    decision changed is superseded by a new ADR that states it whole;
  - `docs/PLAN.md`: status and known debt;
  - `changelog.d/`: a fragment per change that users see, gathered into `CHANGELOG.md` at a
    release.
- A change that leaves a document wrong is not finished.

## Commits

- One logical change per commit, in English, its subject in the imperative.
- Never commit code that fails the fast tier; never push code that fails the full check.
- One push per milestone. A check that fails on the main branch is fixed before any new work.

## When to stop and ask

Before a decision no ADR covers, a new dependency, a request against the roadmap or an ADR, a plan
that turns out wrong, or deleting or rewriting a large part of the code. Give the options, their
trade-offs in plain terms and a recommendation for the long term, one decision at a time. Queue it
in the *Open decisions* of `docs/PLAN.md`, mark the milestone as waiting on it, and take the next
milestone that does not depend on it.

## Reporting

A stage ends with a stage audit, and a release is preceded by a release audit; their findings go to
`docs/audits/`. Ideas outside the current work go to the *Ideas* of `docs/PLAN.md`.

A milestone's chain: build under the fast tier, commit locally; then the full check and the
closing review (`reviewer-closing`, `delegate` skill) start together, the review against this
file, the ADRs and the quality bar; one round of fixes; one push; CI waited for in the background.

At the end of each milestone, report: what was done; the choices, why, and the alternatives
rejected; what to read first; the figures measured; the hours against the appetite; shortcuts and
debt; the state of CI. Inside a stage the owner approved, the next milestone follows without a go:
the closing session launches it in a fresh session where the tool allows, or names it, unless the
owner says to continue here. The chain stops at an appetite passed, a red CI it cannot fix, a usage
window near its limit, the stage's end, or a decision of the owner's that every milestone left
waits on; the next step then waits for the owner's go.

## Working with several agents

- One milestone per agent and per session, as `docs/PLAN.md` assigns it, each in its own worktree.
- A session first reads the state of CI on the main branch.
- Shared files (`docs/PLAN.md`, `docs/ARCHITECTURE.md`, the build manifests): one agent at a time.
- Commit your files by their paths, never with `git add -A`.
- Delegate broad searches to subagents; keep their conclusions, not the files they read.

## Language

Everything in the repository is in English.
