---
name: where-are-we
description: Remind the dev what this session is about and where it got to, in under 120 words, for when they stopped paying attention.
argument-hint: "Optional: the part you lost, or 'more'"
disable-model-invocation: true
---

<!-- Original to skill-library. -->

# Where are we?

The dev has not followed this session and remembers none of it, including their own messages. Give them the picture first. Let them pull the detail.

## Gather

Keep this turn read-only. Leave running jobs and subagents running.

1. Find the dev's first request and each later message that changed the goal. The goal is what they want now.
2. Check the live state of what you will mention, with `git`, `gh`, the tracker and the subagent list. Live state wins over your memory. If you cannot check something, say so in the reply.
3. Look for anything the dev would not expect: a goal that drifted, a choice you made without asking, a failure, or something you changed outside this session.

**Done when** each fact you will give comes from the dev's messages or a live check.

## Write the reply

Write at most 120 words, as short paragraphs in this order. Use no headers, no tables and no bullets.

1. **What this is:** what the dev asked for and the problem it solves, in one or two sentences.
2. **Where it is:** what works now, what does not yet, and what is running at this moment. Describe the result, not the steps that led to it.
3. **What would surprise them:** the one or two most important items from step 3 of Gather. Skip this part when there are none.
4. **What you need from them:** the one thing that blocks the work most, asked so they can answer it now. If more things wait, give the count and point to `/catch-up`. If nothing waits, say "You don't need to do anything" and what you do next.

End with one line that offers up to three named parts they can ask about, for example: "Ask me about the login bug, the migration or the open PR."

Write for someone who has never seen this work:

- Name things by what they do: "the PR that fixes the login redirect", not "PR 41" or "phase 2".
- Leave out file paths, hashes, commands and labels made up in this session.
- Use the words from `GLOSSARY.md` when the repo has one.

Something that cannot be undone or that loses data goes first, before what this is.

## When they ask for more

This also applies when the dev passed an argument with `/where-are-we`.

- **A named part:** explain only that part, in at most 120 words. Start with why it matters to the goal.
- **"More":** tell the story in order, at most 5 bullets. Each bullet is one turning point and why it happened.
- **What to decide:** point to `/catch-up`.
