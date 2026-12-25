# skill-library

The base skills for Prostrive projects, as one Claude Code plugin. It replaces `superpowers-lite`.

Most skills are reworked from [mattpocock/skills](https://github.com/mattpocock/skills), [backnotprop/pstack](https://github.com/backnotprop/pstack) and [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills). See `THIRD_PARTY_NOTICES.md`.

What it does not do: no startup hook, no lane question, no forced plan or spec docs. Nothing loads before your first message except the one-line skill descriptions.

## Install in a project

Commit this to the project's `.claude/settings.json`. Each dev then gets an install prompt when they open the repo.

```json
{
  "extraKnownMarketplaces": {
    "skill-library": {
      "source": { "source": "github", "repo": "prostrive/skill-library" }
    }
  },
  "enabledPlugins": {
    "skill-library@skill-library": true
  }
}
```

Or install it by hand in Claude Code:

```
/plugin marketplace add prostrive/skill-library
/plugin install skill-library@skill-library
```

Then run `/setup-repo` once in the project.

## Skills

Slash-only skills run only when you type `/name`. Auto skills also load by themselves when the work matches their trigger.

| Skill | Mode | What it does |
|---|---|---|
| `grill` | slash-only | Asks you questions about a plan until every decision is made |
| `triage` | slash-only | Moves tickets through triage and asks about unclear ones before it writes a brief |
| `setup-repo` | slash-only | Writes `AGENTS.md`, the glossary and the `docs/agents/` files for a repo, and asks where an agent can test a deployed change |
| `git-guardrails` | slash-only | Adds a hook that blocks push, `reset --hard`, `clean` and `branch -D` |
| `setup-pre-commit` | slash-only | Sets up pre-commit hooks for format, types and tests |
| `catch-up` | slash-only | Tells you what is next and what waits on you, in plain words |
| `where-are-we` | slash-only | Reminds you what the session is about and where it got to, in under 120 words, when you stopped paying attention |
| `wait-what` | slash-only | Says the last message again, with more context and plainer words |
| `handoff` | slash-only | Writes a handoff note so a new session can continue the work |
| `reflect` | slash-only | Reviews the session and turns each lesson into an edit of a skill |
| `babysit` | slash-only | Drives PRs to merge-ready (conflicts, review comments, CI); with `land`, merges them one at a time and follows the deploy |
| `ship` | slash-only | Takes a ticket or spec to staging with the other skills and tests it there before QA does. Sorts first and sends back tickets that need a decision. `check` only sorts |
| `prune` | slash-only | Removes idle worktrees, the Docker stacks they leave behind, and old Docker images and build cache. Previews first; can run daily |
| `verify` | auto | Drives the real app to prove a change works before it is called done |
| `accessibility` | auto | Checks a page or flow against WCAG 2.2 AA in the real app; with `fix`, repairs what fails |
| `diagnose` | auto | Finds the root cause of a bug, error or failing test |
| `implement` | auto | Builds a ticket test-first |
| `spec` | auto | Turns the conversation into a spec and tickets in the tracker |
| `review` | auto | Reviews a PR or branch for standards, spec and real bugs |
| `pr` | auto | Writes the PR body |
| `research` | auto | Researches a question from primary sources and saves the result |
| `blast-radius` | auto | Finds what a change can break outside the diff |
| `correct` | auto | Turns a mistake agents repeat into a type, lint or test that blocks it |
| `why` | auto | Explains why code is the way it is, from history and tickets |
| `how` | auto | Explains how code works and where new code goes |
| `domain-modeling` | auto | Keeps the glossary and decision records up to date |
| `writing-for-agents` | auto | Rules for writing skills, `AGENTS.md` and `CLAUDE.md` |
| `codebase-design` | auto | Shared words for module design: depth, seams, interfaces |
| `improve-codebase-architecture` | auto | Finds modules that can get a simpler interface |
| `statechart` | auto | Checks a state flow with a TLA+ model and draws it |
| `no-comments` | auto | Removes comments that only say what the code does |
| `wizard` | auto | Writes a step-by-step script for steps only a person can do |
| `ask` | auto | Lists, asks and creates topic experts for the repo |
| `video-feedback` | auto | Turns a screen recording with spoken feedback into a list with screenshots, then into tickets. Needs T3 Code, Codex with GPT-6.3 Astra, and `ffmpeg` |

## Hooks

One hook ships with the plugin: `hooks/heavy-slots.sh`. It stops parallel agents from flattening the machine when they all run tests at once.

- Before a Bash call that runs tests, a typecheck or a build (jest, vitest, pytest, tsc, `pnpm test`, `cargo build` and similar), it waits for one of 2 slots shared by every session on the machine. It frees the slot when the call ends.
- It adds `--maxWorkers` to a bare jest or vitest call that sets no worker count: the cores minus 2, split over the slots.
- It does not approve anything. Permission prompts work as before.

Settings, as environment variables: `HEAVY_SLOTS` (default 2, `0` turns it off), `HEAVY_MAX_WAIT_SECONDS` (default 1500, then the call runs anyway), `HEAVY_LEASE_SECONDS` (default 3600, after which a slot from a call that never ended is taken back).

## Extend it in a project

A project adds files that the base skills read: `AGENTS.md`, `GLOSSARY.md`, `docs/agents/*.md`, `features/` and topic experts. The table in `CLAUDE.md` lists each file and the skills that read it. A project can also add its own skills in `.claude/skills/`. It never edits a base skill.

## Contribute

1. Read the rules in `CLAUDE.md`.
2. Make the change on a branch.
3. Bump `version` in `skill-library/.claude-plugin/plugin.json`.
4. Run `bash scripts/check-skills.sh`.
5. Open a PR. The maintainer reviews every PR.

## Pilot data

`python3 -I scripts/mine-transcripts.py --days 14` counts how often each skill loaded, how often devs typed it, and the interrupts and corrections that came right after. It prints counts only, never message text.
