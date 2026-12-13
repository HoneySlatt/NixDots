# Plan

This file says what is being worked on now: the milestones of the current stage, their status, how
each one is checked, and the known debt. Direction beyond this stage is in
[`ROADMAP.md`](ROADMAP.md); decisions are in [`adr/`](adr/README.md). A *stage* is a step of the
roadmap; a *milestone* is a verifiable step of a stage, at least half a day of an agent's work.
Each states its appetite in hours: at the appetite the session stops and reports, and the owner cuts
scope or extends. A cut is a line under the milestone, not an ADR.

Every milestone ends with the definition of done in [`AGENTS.md`](../AGENTS.md#definition-of-done).

## Current

<!-- One bullet per stage in progress or just done: what it is, its ADR, where it stands, what comes
next. -->

## Status

| Milestone | Goal | Appetite (h) | Spent (h) | Status |
|---|---|---|---|---|
| [M1.1](#m11--title) | <!-- one sentence, the user's point of view --> | 4 | 0 | Planned |

<!-- Status: Planned, In progress, Waiting on D1 (an open decision), Done. -->

## Stage 1 — <!-- title -->

<!-- The stage's goal in two sentences, and a link to the ADR that planned it. -->

### M1.1 — <!-- title -->

- **Goal.** <!-- what the user or the owner can do afterwards -->
- **Delivers.** <!-- what is built, as the ADRs decide -->
- **Done when.** <!-- the verifiable criterion -->
- **How to test.** <!-- the commands; affected architecture contracts and stability scenarios from
  the quality bar, their checks and evidence links -->
- **Measured.** <!-- the budgets of the quality bar this milestone touches, and their figures once
  measured -->
- **By hand.** <!-- what the owner checks themselves, if anything -->
- **Cuts.** <!-- one dated line per cut of scope or extension of the appetite, and why -->

## Open decisions

<!-- The decisions a milestone of this stage waits on now; questions of direction for later stages
stay in the ROADMAP's open decisions. One entry per decision queued for the owner: D1, D2… Each:
the question, the options with their pros and cons in plain terms, a recommendation, and the
milestones waiting on it. Once taken, it is recorded (ADR, ROADMAP, this PLAN) and its entry
removed. -->

## Ideas

<!-- Improvements noticed outside the current work: what, why, the expected gain. The owner decides
which become milestones. -->

## Known debt

<!-- Each item: what is missing or wrong, why it was left, where it is tracked. Plainly. Once the
list outgrows a page, it moves to docs/debt.md and this section only links to it. -->

Finished stages move to [`history.md`](history.md), in a few lines each, so that this file holds the
current stage only, under about 2,000 words.
