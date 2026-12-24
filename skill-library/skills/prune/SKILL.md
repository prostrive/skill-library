---
name: prune
description: Free disk by removing idle git worktrees, the Docker stacks they leave behind, and old Docker images and build cache. Can install a daily run.
disable-model-invocation: true
argument-hint: "[preview|apply|schedule] [folders to search]"
---

<!-- Original skill-library skill -->

# Prune

Agents make a worktree per task, and a Docker stack per worktree when they test. Nothing deletes them. This skill runs [scripts/prune.sh](scripts/prune.sh), which does.

## What the script removes

A worktree, when all of these hold:

- it is not the repo's main checkout and it is not locked
- `git status` shows no uncommitted or untracked files
- its commit is on a local or remote branch, so no work is lost
- git has not touched it for 12 hours (`PRUNE_IDLE_HOURS`)
- its branch has no open PR, checked with `gh`

The branch stays. Ignored files in the worktree, such as `node_modules` and local `.env` copies, go with it.

A Docker Compose stack, with its containers and volumes, when the folder that holds its compose file is gone.

Docker images that no container uses and build cache, both older than 7 days (`PRUNE_DOCKER_MAX_AGE_HOURS`).

It never removes other volumes, running containers or the main checkout's stack.

## Steps

1. **Pick the folders.** The script searches `~/.t3/worktrees` and the folders the dev passes, 3 levels deep. Ask the dev for the folder that holds their repos if it is not in the arguments.
2. **Preview.** Run `scripts/prune.sh <folders>`. It changes nothing. Show the dev a count per repo, the kept worktrees grouped by reason, and every Docker stack it would remove.
3. **Apply.** On the first run, ask the dev before you run it with `--apply`. Name the Docker stacks, because their volumes may hold local data. Run `scripts/prune.sh --apply <folders>`.
4. **Schedule**, when the dev asks for a daily run. Copy the script to `~/.claude/prune/prune.sh`, so plugin updates do not move it. Run `chmod +x` on it.
   - macOS: write `~/Library/LaunchAgents/com.skill-library.prune.plist` from [references/launchd.md](references/launchd.md). Load it with `launchctl bootstrap gui/$(id -u) <plist>`.
   - Linux: add `0 4 * * * ~/.claude/prune/prune.sh --apply <folders> >> ~/.claude/prune/prune.log 2>&1` to the crontab.

**Done when** the preview ran, the dev saw it, and any apply or schedule they asked for finished without errors.

Report the free disk before and after (`df -h ~`), the number of worktrees and stacks removed, and the schedule if one was installed.
