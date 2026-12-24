---
name: hosted-machines
description: Build, test, run and look at a program on macOS or Windows without the owner, on GitHub's hosted machines, through a throwaway branch. Use it when a change must be checked on one of them - a build, tests, a window, its keyboard and pointer, a crash - before leaving anything in a list of checks by hand for the owner.
---

# macOS and Windows on GitHub's machines

A workflow on a throwaway branch builds the program on a hosted machine, opens it on that machine's
desktop, clicks, and sends back screenshots. Nothing runs on the owner's computer. Never set up a
virtual machine there instead: one that ran on 2026-12-24 very probably crashed it, twice.

## A trial

1. In a worktree of its own (`git worktree add -b try/<name> /tmp/<name>`), copy this folder's
   `screen.ps1` and `screen.swift` to `.github/try/`, and `try.yml` to `.github/workflows/`.
2. Edit the steps marked `EDIT`. Remove the project's other workflows from the branch when they
   would run on it.
3. Commit, push the branch alone, then from that worktree:

   ```sh
   gh run watch <id> --exit-status       # in the background; `gh run list --branch try/<name>`
   gh run download <id> -D /tmp/<name>-out
   gh run view <id> --log-failed
   ```

4. Read each image. A run cannot be steered while it goes: the first one shows where things are,
   the next one clicks there. Take a screenshot after each step.
5. Delete the branch, there and here, and the worktree. What must hold from then on becomes a test
   in the project's own CI, not a trial.

A push to the owner's repository publishes the branch, its log and its images: the rules on personal
data and on public repositories hold for them. In a private repository, hosted machines use up the
owner's included minutes, macOS much faster than the others: ask before a series of runs.

## What the machines give

- `macos-15`: Apple silicon, 3 cores, a 1024×768 screen, Metal on a paravirtual device. On
  2026-12-24, `macos-14` was refused and `macos-26` found no free machine in 15 minutes.
- `windows-2025`: a desktop at 1024×768, no graphics card. Direct3D 12 runs on WARP, on the processor.
- Neither tells speed, frame pacing, HDR, a real driver, sound or how it feels: those stay in the
  list of checks for the owner. Never report a figure measured there as a machine's performance.
