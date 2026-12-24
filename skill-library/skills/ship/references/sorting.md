# Sort a ticket

Decide the lane from evidence, not from how easy the ticket sounds. Read:

1. The ticket: body, every comment, attachments, status history, parent, blocking links and linked PRs. A later comment wins over the body.
2. `docs/agents/tracker.md`, `verify.md`, `review.md` and `deploy.md`, and the feature's file in `features/`.
3. The code the ticket would change. Find the nearest similar code. You need it to answer checks 1, 4 and 6.

## Point list

Write the ticket out as numbered points before the checks. The points are the acceptance criteria for the rest of the run.

- Take one point from each separate ask in the body and in every comment. A comment that says "works, thanks" can still hold asks further down.
- Drop a point only when a later comment replaces it or a tester confirmed it. Name that comment.
- Add a point for each other place that shows the same thing: every language, each role's view, the emails, the admin, phone width.
- When the ticket says "like the current product", open that product and write down what it does. That is the expected result.
- For a ticket that was reopened, read why. Each reason is a point, and so is what the earlier fix changed.
- Mark each point `agent` or `person` with [person-checks.md](person-checks.md).

Done when every ask in the ticket maps to a point or to the comment that settled it.

## Checks

Go through them in order. Give each a yes or no and the evidence: a ticket line, a `path:line` or a file.

| # | Check | If no |
|---|---|---|
| 1 | Does the code still lack it? Look for a merged PR and for the behavior itself | Already done |
| 2 | Can it start? Its status is one that `tracker.md` lets an agent take, no blocker is open, and no PR is in progress | Not ready |
| 3 | Can the agent get everything it needs to build it? No missing design, outside party, account or access | Not ready |
| 4 | Is every choice settled that a user or another system can see? Who may do it, what they see, errors, limits, defaults, data shape. A rule in the repo or the behavior of similar code settles a choice | Ask first |
| 5 | Can each acceptance criterion pass or fail in a test or in the app? | Ask first |
| 6 | Is it free of the paths under "Read yourself" in `review.md`, and cheap to undo? Without that file, use: migrations, auth and permissions, money, CI and deploy config | You merge |
| 7 | Can `verify` drive it? `verify.md` is set up and the change shows in the app. A change with no visible effect needs a test on the real function instead | You merge |
| 8 | Does `deploy.md` say how a merge reaches staging and how to see that it is live? A change that takes effect on merge, such as a CI job, needs a run you can read instead | You merge |
| 9 | Can the agent test every `agent` point on staging? Prove it with "Before you build" in [staging.md](staging.md). A point that only shows in production is a no. A `person` point is not a no | You merge |

The lane is the first one that applies: Already done, Not ready, Ask first, You merge, Run. List every failed check, not only the first, so the dev fixes the ticket once. Skip check 9 for a ticket that is Already done or Not ready.

When one part of a ticket can run and another part cannot, keep the lane of the whole ticket and suggest the split.

Check 4 decides most tickets. Do not settle a choice by picking the sensible option. Do not make up a question either: if the repo answers it, cite the answer.

A ticket whose text no longer matches the code is not settled. Follow the project's rule for correcting tickets in `tracker.md`. With no such rule, it is Ask first. In `check` mode, do not edit the ticket: list the correction you would make, and sort the ticket as if it was made.

## Output

One row per ticket, Run first:

```
| Ticket | Lane | Points | Why |
|---|---|---|---|
| <title, linked> | You merge | 5 agent, 1 person | Adds a migration (check 6: `review.md`) |
```

Below the table, per ticket that is not Run: the exact questions for Ask first, what is missing and who can supply it for Not ready, or the PR or code that did it for Already done. For a failed check 9, name the criterion and the login, data or write permission it needs.

End with one line: how many can run, and the reason that held back the most tickets. When that reason is a missing project file, name the command that creates it: `/verify setup` or `/setup-repo`. When it is a missing fact about staging, such as where the access code is kept, name the fact and `/verify setup staging`.
