---
name: accessibility
description: Check a page, component or flow in the running app against WCAG 2.2 AA with axe-core, the keyboard, zoom and contrast, and fix what fails. Use when the user asks for an accessibility check or reports that something does not work with a keyboard or screen reader.
argument-hint: "[fix] <page, component, flow or PR>"
---
<!-- Based on addyosmani/agent-skills: skills/accessibility-engineering, agents/accessibility-auditor (MIT) -->

# Accessibility

Check what a person with a keyboard, a screen reader, zoom or low vision gets. The target is WCAG 2.2 level AA, unless `AGENTS.md` names another one.

## Modes

- `/accessibility <scope>`: check and report. Change no code.
- `/accessibility fix <scope>`, or the user asks for fixes: check, fix, then check again.

For a PR, the scope is the screens it changes. With no scope, use the screens the current branch changes. If it changes none, ask for a page.

## 1. Open the app

Start the app and sign in the way `docs/agents/verify.md` says, with `playwright-cli` and a named session. Without that file, use an instance the dev names, or offer `/verify setup`. Follow its write policy on a shared environment.

List the states to check before you start. A page has more than one: empty, filled, loading, error, open menu, open dialog. Automated and manual checks only see the state that is on screen.

## 2. Run axe-core

In each state, run `scripts/axe-page.mjs -s=<session>` from this skill's folder. It checks the page that is open, also behind a sign-in. `--include=<selector>` limits it to one component.

- Exit 0 is no violations, 1 is violations, 2 is a check that did not run. Exit 2 is never a pass.
- Check that `url` in the output is the page you meant. A redirect to the login page also passes.
- Look at each violation in the page before you report it.
- `needsReview` holds what axe could not decide, often contrast over an image. Decide each one yourself.

## 3. Check what axe cannot see

axe-core finds only part of the problems. A `<div>` with a click handler passes it. Walk each state with [references/manual-checks.md](references/manual-checks.md): keyboard, names and structure, zoom and contrast, forms. Use real key presses, not clicks.

You cannot hear a screen reader. The accessibility snapshot shows the names and roles, not what is announced. Put each question about announcements under "Needs a person", with the screen reader, the browser and the expected result.

## 4. Fix

Only in `fix` mode.

1. Fix the cause in the shared component when the problem comes from there. Then list the other screens that change.
2. Use native HTML first: `<button>`, `<a href>`, `<label>`, `<dialog>`. Add ARIA only when HTML has no element for it.
3. Never remove a focus outline without a visible replacement. Never use a `tabindex` above 0.
4. Keep the design. When a fix changes a brand color or a layout, ask first, and show the contrast before and after.
5. Run the same check again in the same state. For a keyboard fix, press the keys again.

Add a test that fails without the fix when the repo has a test setup for components or pages.

## Report

First line: `Passes the checks`, `Passes, with gaps` or `Fails`, and the scope in one sentence. Never write "WCAG compliant" or "accessible": this check does not prove that.

Then the findings, worst first:

- **Blocks:** a person cannot finish the task.
- **Hard:** a person can finish it with much more effort.
- **Minor:** confusing, but the task works.

Each finding has the screen and state, what happens to the person, the WCAG criterion, how to repeat it, `path:line`, and the fix. A finding without a WCAG criterion is a suggestion. List suggestions separately.

Then "Needs a person" and "Not checked", each with the reason. Leave out an empty section.
