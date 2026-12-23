---
name: ship
description: Take a ticket or spec from the tracker to staging. Sorts each ticket first and only runs the ones that can finish without guessing.
disable-model-invocation: true
argument-hint: "[check] <ticket IDs, a spec, or a tracker status>"
---
<!-- Original skill for this library. -->

# Ship

Take a ticket to staging by running the other skills in order. Sort it first. A ticket that cannot run goes back with the reason, before any code exists.

## Modes

- `/ship check <tickets>`: sort the tickets and report. Read only: no code, no branches, no tracker writes. It does sign in to staging, to prove access.
- `/ship <tickets>`: sort them, ask the open questions, then take each ticket as far as its lane allows.

A spec or parent ticket means its open child tickets. Without children, sort the spec itself. If it needs more than one PR, its lane is Not ready, and `/spec` is the next step.

## 1. Sort

Sort each ticket with [references/sorting.md](references/sorting.md). Prove staging access in the same step, with "Before you build" in [references/staging.md](references/staging.md). Each ticket gets one lane:

| Lane | What happens |
|---|---|
| **Run** | Goes to staging, and is checked there. Checks only a person can do go on the person list |
| **Ask first** | Ask every open question now, then sort again |
| **You merge** | Goes to a merge-ready PR. A person reads it and merges |
| **Not ready** | Does not start. Say what is missing and who can supply it |
| **Already done** | Does not start. Say what fixed it, so the dev can close it |

Show the table from the reference. In `check` mode, stop here.

## 2. Ask once

Collect the questions of every Ask first ticket. Ask them with `AskUserQuestion`, following [the asking rules of the `grill` skill](../grill/references/asking.md). Write each answer into the ticket the way `docs/agents/tracker.md` says, so the ticket stays the spec. Then sort those tickets again.

## 3. Take one ticket at a time

Order the tickets by their blocking links, then as the dev gave them. Take one to merged, or handed over, before you start the next, so each one builds on a merged base. Deploy and check the merged ones together at the end when `deploy.md` allows one deploy for several. A ticket that waits on a person does not hold up a ticket that does not depend on it.

1. **Resume or start.** Look for a branch or PR for this ticket. If one exists and another session or person works on it, skip the ticket and say so. Otherwise continue from where it stopped. With none, create a worktree and a branch from the base branch that `AGENTS.md` names.
2. **Build.** Run the `implement` skill in that worktree. It runs `verify` and `review` and commits. Use one branch and one PR per ticket, also for a spec.
3. **Check the lane again.** Compare the changed files with "Read yourself" in `docs/agents/review.md`. A match moves a Run ticket to You merge. A lane never moves back to Run by your own judgment.
4. **Open the PR.** Write the body with the `pr` skill. Push the branch and open the PR against the base branch.
5. **Get it merge-ready.** Read [babysit](../babysit/SKILL.md) and follow "Drive one PR". A change a user can see needs a `Verify:` comment with `PASS` or `PASS+NOTES` on the current head.
6. **Merge.** Run lane only: follow "Land" in babysit. Starting `/ship` is the dev's request to merge the tickets in this lane, and nothing else. For You merge, stop here and hand over the PR.
7. **Staging.** Follow `docs/agents/deploy.md`. When it asks for a person's yes, ask with the list it wants shown. Tickets that merged together can share one deploy.
8. **Check it on staging.** Start a fresh subagent that did not build the change. Give it the ticket, the point list and [references/staging.md](references/staging.md), not your own findings. It follows "After the deploy" and returns pass, fail or not checked per point, with evidence. A fail goes back to step 2 once, then counts as a stop.
9. **Hand over the person checks.** Put every point marked `person` on the list in [references/person-checks.md](references/person-checks.md).
10. **Close out.** Move the ticket to the tester's status only when every point has passed, by the subagent or by a person. Until then it keeps its in-progress status. Follow `docs/agents/tracker.md` for the statuses and the test note. Remove the worktree.

The project files win over this skill. Never deploy past staging. Never go around a required approval, a failing check or a "Never" line in `deploy.md`.

## Stop

Stop the ticket, keep its branch, and say where it stands when:

- The same step fails twice for the same reason.
- The work needs a decision the ticket does not hold. Ask it if the dev is there. Otherwise the ticket goes back to Ask first.
- `verify` cannot drive the change in the real app. Leave the PR open and move the ticket to You merge.
- The deploy or the check on staging fails. Do not start another ticket or roll back until the dev answers.

A stopped ticket does not stop the others, except after a failed deploy.

## Report

One line per ticket: title and link, lane, how far it got (sorted, PR open, merged, live, checked on staging), and the proof for that, such as the `Verify:` comment, the deploy run or the test note. Then the person list, the criteria nobody checked, and what waits on the dev. Say "checked on staging" only for criteria you saw pass there.
