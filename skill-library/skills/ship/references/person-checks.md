# Checks for a person

Some points need a person. Collect them for the whole batch, so the dev does them in one sitting.

## What counts

Mark a point `person` only when it needs one of these:

- A real device or account the agent does not have: a phone payment, a wallet, a sign-in with an outside provider.
- A real inbox, for how an email looks or whether it lands in spam. Read the content and the links yourself when staging keeps sent mail.
- Taste: does the layout, the photo or the wording look right.
- Knowledge outside the project: legal text, accounting, a business rule.

Text, numbers, redirects, form rules, permissions and stored values are `agent` points. A point that is slow or awkward to drive is still an `agent` point. A point the agent cannot reach for lack of a login or test data is not a `person` point: it fails check 9 in [sorting.md](sorting.md).

## Before you hand one over

Every `agent` point of the ticket has passed on staging. Set up the test data, so the person starts at the screen that matters.

## The list

Show one list for the batch, grouped by place, so each device or inbox is opened once:

```markdown
**<Phone | Inbox | Look | Business rule>**
1. <ticket, linked>: open <URL> as <account>. Do <one action>. It should <one visible result>.
```

One action and one result per line. Say where a password is kept, never the password.

## After the answer

- **Pass:** note who checked it. The ticket can move when no other point is open.
- **Fail:** the point becomes an `agent` point with what the person saw. Go back to Build.
- **No answer:** the ticket keeps its in-progress status, and the report lists it as waiting.

Done when every `person` point has a pass, a fail or a line in the report.
