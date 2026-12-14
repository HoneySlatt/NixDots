# Plan: the cadence of milestones

How the owner's agents move from one milestone to the next, in every project. The quality bar and
its checks do not change; what changes is how often their fixed cost is paid and what waits on
what. This file holds the plan while it is carried out; once done, its rules live in `AGENTS.md`,
the `project-method` and `delegate` skills and their templates, and this file is deleted.

Sources and proofs stay local (`~/NixOS/.delegation/method-*`): six research reports, the lead's
measures and their challenge. Figures of spend stay local too.

## Goal

More milestones' worth of work per day at the same quality. Elapsed time first, tokens second.

## Facts (2026-12-13)

Measured on 26 hours of Claude Code transcripts, on the handheld; the desktop is not measured.

- A milestone takes 3.6–6.5 hours. Its fixed steps (challenge, closing review, its fixes, CI)
  take 1.6–4.2 hours; building takes 0.3–2.4.
- The largest project closed 39 milestones in 30 days at 7.8 commits each, and cuts them ever
  smaller: it pays the fixed steps more and more often.
- Of a lead's active time, builds, the project's check and CI take about 55 %, the model under a
  fifth, delegates about a tenth. Sessions waited 9.5 hours for the owner's answers, and nothing
  ran for six hours of one day.
- CI: 16–19 minutes at the median in the two most active projects, a quarter to a third of runs
  failing; 37–57 % of commits touch documents only, and most projects run full CI on them.
- Context read again is 54 % of spend, output 23 %, cache writes 23 %. Sessions reach 600k–800k
  tokens and never compact: Pluto leaves the auto-compact window at the 1M limit. The two roles at
  effort max hold 43 % of the subagents' spend. The rule files weigh about 1.5 %.
- Jujutsu 0.48 runs no commit hooks, which the owner's privacy guard needs, and neither Claude
  Code nor Codex has a mode for it. No version-control approach has independent evidence of a
  gain for parallel agents.
- The field: a fixed appetite with a stop at its limit, a strong verifier and rules held by hooks
  have support; heavy specifications, estimates and sprints have none.

## Owner's decisions (2026-12-13)

1. The owner's go covers a stage. Its milestones follow one another without a go for each. A
   session stops for a decision of direction, an appetite passed, a red CI or the stage's end.
2. A milestone is at least half a day of an agent's work and states its appetite in hours. At
   the appetite the session stops and reports; the owner cuts scope or extends.
3. The challenger runs only where `design.md` asks (a new project, a stage, a large feature, a
   rewrite). The closing review runs beside the final check, not after it. `reviewer-closing` and
   `challenger` go on trial at effort xhigh against max, by the `delegate` skill's replays.
4. Checks have two tiers: the affected crates while building; the full `scripts/check.sh` once
   before the push and in CI. A commit of documents only skips CI's heavy jobs. Flaky jobs come
   first among the debts.
5. The auto-compact window is 400k tokens, with a focused compaction at a milestone's two
   boundaries: design decided, build committed.
6. Git and worktrees stay. Jujutsu is revisited when it runs commit hooks or reaches 1.0, and
   Claude Code isolates a session in its workspaces.
7. Decisions for the owner wait in one Pluto thread per project. The session goes on with what
   does not depend on them.
8. The rules change for every project at once, at the owner's next rebuild; each project adapts
   at its next session.

Rejected, with reasons in the local reports: Jujutsu and GitButler now; spec-driven frameworks;
sprints and estimates; a 1-hour prompt cache for subagents (a net loss); a relay of three fresh
sessions per milestone (7–8 % of spend saved for more handoffs); quote checks in place of hidden
checks; lighter rules for subagents.

## Design

- **A milestone's chain.** Prepare, build under the fast tier, commit locally. Then the full
  check and the closing review start together. One round of fixes. One push. The session waits
  for CI with one background command, never a loop, and fixes a red run itself.
- **The next milestone** starts as soon as the push is made, in a fresh session that the closing
  session launches where the tool allows (Pluto: a new thread), in its own worktree. It first
  reads the state of CI on the main branch: a red run comes before new work. A lead reads its
  provider's usage windows before launching, and stops when a window is near its limit.
- **A decision of the owner's** goes to the project's decisions thread: the options, their pros
  and cons, a recommendation. The PLAN marks the milestone as waiting on it. The session takes
  the next milestone that does not depend on it; when none is left, it stops. Once taken, the
  decision is recorded as today (ADR, ROADMAP, PLAN).
- **Appetite.** The PLAN's status table gains two columns: appetite and hours spent. A cut of a
  milestone is a line in the PLAN, not an ADR.
- **The fast tier** is a part of each project's `scripts/check.sh`: format, lints and tests of the
  crates a change touches and of those that depend on them. It cannot see a changed shader, asset
  or build input; the full check does, and it still gates every push.
- **Measured.** An `agent-usage` command prints, from the transcripts, the hours and the spend of
  each session by step (prepare, build, checks, review, CI, waiting for the owner). Each project
  records hours per milestone in `docs/measurements.md`; the cadence is judged on them after one
  stage per project, and again on the desktop.

## Steps

*2026-12-13: all reverted on the handheld (`fbc0f72` reverts `9bd120f`; step 2 dropped before any
commit). The owner redoes it from the desktop, from the claude.ai doc "Milestone cadence:
handoff", which holds this plan, step 1's restore (`git revert fbc0f72`) and step 2's patch.*

1. **Rules and skills**, in this folder: `AGENTS.md` sections 3 and 7 (the go per stage, the next
   session, one push per milestone, CI in the background); `project-method` (`SKILL.md`,
   `design.md`, `audits.md`, the `AGENTS.md`, `PLAN.md`, `check.sh` and `ci.yml` templates);
   `delegate` (when the challenger runs, the closing review beside the full check, the final
   message as the report). The owner commits and rebuilds.
   *Done 2026-12-13, not committed:* the rules, both skills and the four templates carry the eight
   decisions. `check.sh --fast [crate…]` and `check.sh --docs` tested in a throwaway Cargo
   workspace; the `scope` and `gate` scripts tested with a fake `gh` and linted by `actionlint`.
   Left: the owner reads the diff, commits it and rebuilds. The template's fast tier knows Cargo
   workspaces only; a project in another language writes its own at step 6.
2. **Settings**: the auto-compact window at 400k in Claude Code's settings and in Pluto's
   provider options.
   A session can ask for its own compaction (the owner, 2026-12-13): the focused compactions at a
   milestone's two boundaries become a rule the session follows, with no `/compact` from the owner
   and no change in Pluto.
   *Done 2026-12-13, not committed:* `CLAUDE_CODE_AUTO_COMPACT_WINDOW=400000` in `agents.nix`, for
   shells and for systemd's user environment, which T3 Code and Pluto pass on to Claude; Pluto's
   own "Auto-compact after" option stays empty, so the variable rules. Under Pluto, a session
   compacts by queuing `/compact` to its own thread, then a message that resumes; the rule is in
   `project-method`. Left: the owner commits, rebuilds and logs in again; the first session that
   reaches 400k, or queues `/compact`, confirms it.
3. **`agent-usage`**, with tests, installed by `agents.nix`. It counts a message's output on its
   last line, prices cache reads and writes per model, and leaves idle gaps out of model time.
4. **Pluto**: the decisions thread. A message sent to a thread starts a turn of its agent today,
   so the thread needs a design of its own: a cheap clerk, or an inbox that starts no turn.
5. **The xhigh trial** of `reviewer-closing` and `challenger`, on saved briefs.
6. **Each project, at its next session**: the remaining milestones of its stage cut again to
   half a day or more, with appetites; the fast tier in `check.sh`; the `scope` job in CI, with a
   gate job that always runs so that a skipped required check does not stay pending; the
   sentences its `AGENTS.md` shares with the global rules removed.
7. **On the desktop**: the build levers measured before any project changes them (linker, a
   shared cache of compiled dependencies, `cargo-nextest`).

## Open

- How the closing session names the next milestone when two tracks of one project run at once.
- Until step 4 is built, decisions for the owner wait in the PLAN's open decisions.

## Ideas, not decided

- Hold in a hook what a rule only asks: built-in subagents ran against the `delegate` skill's
  rule, and sessions ended on "waiting" with work left.
- Run mutation tests outside a milestone's chain, at night or at the stage's audit.
