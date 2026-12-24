# Set up the test environment

Write the Staging part of `docs/agents/verify.md`, so an agent can test a deployed change before a tester sees it. `/setup-repo`, `/verify setup` and `/verify setup staging` use this file. The environment can be staging, a preview deploy or another shared test environment. It is never production.

## 1. Read first

Look in the deploy config, env templates, `docs/agents/deploy.md`, the README and the project's tester docs. Find:

- the URL of each app and API
- what stands in front of them: an access code, basic auth, a VPN, an IP list, single sign-on
- the roles, and the test accounts for each role
- where the access codes and passwords are kept
- any rule about what may be changed there
- where a deployed error shows up: logs or an error tracker

When you find a password in a doc, note the place. Never copy the value.

## 2. Ask what you could not find

Ask in one `AskUserQuestion` round, following the asking rules in the `grill` skill (`references/asking.md`). Leave out each question the repo already answers.

1. **Environment:** which one may an agent test on? Offer the ones you found, and "None".
2. **Access:** where does an agent get the access code and the passwords? Offer env vars, a password manager with a command-line tool, or an existing doc. Ask for the place, never for the value.
3. **Accounts:** which test accounts may an agent use? Offer the ones you found. Name each role that has none.
4. **Writes:** what may an agent change there?
   - Read only.
   - Create test data, and changes it can undo.
   - Also named actions it cannot undo, such as a payment to a sandbox. Ask which ones in the next round.

With "None", write `No test environment for agents.` as the Staging part and stop. `/ship` then hands over a PR instead of merging.

## 3. Write the Staging part

Add it to `docs/agents/verify.md`. Keep the rest of the file. When the file has a Staging part, change only the lines that are missing or wrong.

```markdown
## Staging

**Apps**
- <app>: <URL>. Up when <read-only check, for example the health URL answers 200>

**Access**
- <the gate, and where the code is kept: env var name or password manager item>

**Accounts**
| Role | Account | Password from |
|---|---|---|
| <role> | <login> | <env var name or password manager item> |

**Writes:** <read only, or what is allowed, with which accounts and which data>
- Never: <for example: real recipients, payments, reset, seed or cleanup commands>

**Outside services:** <each one, and whether it is a sandbox, off or real there>

**Errors:** <where to read the logs or the error tracker for this environment>

**Cannot be tested here:** <what, and why>
```

- Read only is the default. Without a written rule that allows a write, it is not allowed.
- Never write a password, code or token into the file. In a public repo, also leave out the URLs and logins, and name the env vars that hold them.
- Use a browser session name of its own for staging, never the local one.

## 4. Prove it

Do this for each role in the table:

1. Open the app and pass the gate.
2. Sign in the way a user does.
3. Open one page or call one read endpoint.

Change nothing. Sign out and delete the saved session after it. A role that fails gets `not proven: <reason>` in its row. Report what the dev must supply for it. A secret that is missing is the dev's to add: name the env var, and never ask for the value in the chat.
