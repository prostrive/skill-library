# Test on staging

Two moments: prove access before you build, and check the change after the deploy.

Read how to reach staging from the Staging part of `docs/agents/verify.md`, from "Checks after the deploy" in `docs/agents/deploy.md`, and from the docs those two name. When `verify.md` has no Staging part, look in the project's tester docs, and say in the report that `/verify setup staging` adds it. Passwords come from where those docs say. Never print one, and never write one into a ticket, PR or report.

## Before you build: prove access

Do this once per batch, during the sort, for the tickets that can start. Read only.

1. Each app and API the tickets touch answers on its staging URL.
2. Sign in as each role the acceptance criteria name, in the browser for a screen and through the API for an endpoint. A login that is written down but not tried does not count.
3. Open the screen or call the read endpoint nearest to the change, as that role.
4. For each criterion, decide how you will see it pass on staging: the screen, the response, a read-back or a log you can reach. Note the test data it needs and whether that data exists there.
5. For a criterion that writes data, find the line in those docs that allows this kind of write with these accounts. A line that allows only writes you can undo does not cover one you cannot, such as a payment. Without a line that covers it, staging is read-only.

A criterion that fails any of these cannot be tested on staging. Name it, and name what would fix it, for example a test login for an approver.

## After the deploy: check the change

1. Confirm that the merged commit is live, the way `deploy.md` says. Testing the old version proves nothing.
2. Drive every `agent` point the way a user does, with the fail conditions of the `verify` skill. The local run does not count here.
3. Try the refusals that matter: wrong role, no session, invalid input, an empty state.
4. Check what sits next to the change: the list, detail page or total that shows the same data.
5. Capture evidence per criterion. Follow the write policy, and remove test data only when the project docs say how.

A criterion that fails on staging is a stop, also when it passed locally. Check first that the commit is live and the test data is right.

## Hand over to the tester

When `tracker.md` says the tester gets no comment, put the note in the PR instead. Otherwise post one comment on the ticket, in the format the project uses for its test note. Without one, use this:

```markdown
Pre-checked on staging by AI, commit <short sha>.

**What to test:** <the behavior in one sentence>
**How to reach it:** <path or endpoint, and which test account>

**Passed**
- <criterion>: <what was seen>

**Checked by a person**
- <criterion>: <who, and what was seen>

**Not checked**
- <criterion>: <why>

**Worth a person's eye:** <judgment calls: layout, wording, odd flows, risky data>
```

The pre-check saves the tester the routine cases. It does not replace them. Never move a ticket to a status that means a tester approved it, unless `tracker.md` lets an agent do that for this kind of ticket.
