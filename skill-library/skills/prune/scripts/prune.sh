#!/usr/bin/env bash
# Removes idle git worktrees and the Docker stacks they leave behind, then trims old Docker images and build cache.
# Prints what it would do. Pass --apply to do it.
set -uo pipefail

IDLE_HOURS="${PRUNE_IDLE_HOURS:-12}"
DOCKER_MAX_AGE_HOURS="${PRUNE_DOCKER_MAX_AGE_HOURS:-168}"
SECONDS_PER_HOUR=3600
FIND_MAX_DEPTH=3

is_apply=false
roots=()
for arg in "$@"; do
  case "$arg" in
    --apply) is_apply=true ;;
    -h|--help)
      echo "usage: prune.sh [--apply] [root ...]"
      echo "Roots are folders to search for git repos and worktrees. Default: \$PRUNE_ROOTS (colon-separated) and ~/.t3/worktrees."
      exit 0 ;;
    *) roots+=("$arg") ;;
  esac
done
if [ -n "${PRUNE_ROOTS:-}" ]; then
  IFS=':' read -r -a env_roots <<< "$PRUNE_ROOTS"
  roots+=("${env_roots[@]}")
fi
[ -d "$HOME/.t3/worktrees" ] && roots+=("$HOME/.t3/worktrees")
if [ "${#roots[@]}" -eq 0 ]; then
  echo "No roots to search. Pass a folder or set PRUNE_ROOTS." >&2
  exit 1
fi

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
removed_paths="$work_dir/removed"
: > "$removed_paths"

run() {
  if $is_apply; then
    "$@"
  else
    echo "  would run: $*"
  fi
}

file_mtime() {
  stat -f %m "$1" 2> /dev/null || stat -c %Y "$1" 2> /dev/null || echo 0
}

last_git_activity() {
  local git_dir="$1" newest=0 mtime
  for file in "$git_dir/HEAD" "$git_dir/index" "$git_dir/logs/HEAD"; do
    [ -e "$file" ] || continue
    mtime="$(file_mtime "$file")"
    [ "$mtime" -gt "$newest" ] && newest="$mtime"
  done
  echo "$newest"
}

echo "== Worktrees"
for root in "${roots[@]}"; do
  [ -d "$root" ] || continue
  find "$root" -maxdepth "$FIND_MAX_DEPTH" -name node_modules -prune -o -name .git -print 2> /dev/null
done | while read -r dot_git; do
  common_dir="$(git -C "$(dirname "$dot_git")" rev-parse --path-format=absolute --git-common-dir 2> /dev/null)" || continue
  [ "$(basename "$common_dir")" = ".git" ] && dirname "$common_dir"
done | sort -u > "$work_dir/repos"

now="$(date +%s)"
idle_seconds=$((IDLE_HOURS * SECONDS_PER_HOUR))

while read -r repo; do
  echo "-- $repo"
  open_branches="$work_dir/open-branches"
  has_pr_list=true
  (cd "$repo" && gh pr list --state open --limit 500 --json headRefName --jq '.[].headRefName' > "$open_branches" 2> /dev/null) || has_pr_list=false

  git -C "$repo" worktree list --porcelain | awk '
    /^worktree / { path = substr($0, 10); branch = ""; locked = 0 }
    /^branch / { branch = substr($0, 8) }
    /^locked/ { locked = 1 }
    /^$/ { if (path != "") print path "\t" (branch == "" ? "-" : branch) "\t" locked; path = "" }
    END { if (path != "") print path "\t" (branch == "" ? "-" : branch) "\t" locked }
  ' | tail -n +2 | while IFS="$(printf '\t')" read -r path branch locked; do
    branch="${branch#refs/heads/}"
    [ "$branch" = "-" ] && branch=""
    [ -d "$path" ] || continue
    reason=""
    if [ "$locked" = "1" ]; then
      reason="locked"
    elif [ -n "$(git -C "$path" status --porcelain 2> /dev/null | head -n 1)" ]; then
      reason="has uncommitted or untracked files"
    elif [ -z "$(git -C "$path" for-each-ref --contains HEAD --count=1 refs/heads refs/remotes 2> /dev/null)" ]; then
      reason="HEAD is on no branch"
    elif [ $((now - $(last_git_activity "$(git -C "$path" rev-parse --absolute-git-dir)"))) -lt "$idle_seconds" ]; then
      reason="used in the last $IDLE_HOURS hours"
    elif [ -n "$branch" ] && ! $has_pr_list; then
      reason="could not read open PRs"
    elif [ -n "$branch" ] && grep -qxF "$branch" "$open_branches"; then
      reason="PR is open"
    fi
    if [ -n "$reason" ]; then
      echo "keep    $path ($reason)"
      continue
    fi
    echo "remove  $path ${branch:+(branch $branch stays)}"
    run git -C "$repo" worktree remove --force "$path" && echo "$path" >> "$removed_paths"
  done
  run git -C "$repo" worktree prune
done < "$work_dir/repos"

echo "== Docker"
if ! command -v docker > /dev/null || ! docker info > /dev/null 2>&1; then
  echo "Docker is not running. Skipped."
  exit 0
fi
if ! command -v jq > /dev/null; then
  echo "jq is missing, so Docker stacks were skipped. Install it with: brew install jq"
else
  docker compose ls --all --format json | jq -r '.[] | [.Name, .ConfigFiles] | @tsv' |
    while IFS="$(printf '\t')" read -r project config_files; do
      first_config="${config_files%%,*}"
      is_orphan=true
      IFS=',' read -r -a files <<< "$config_files"
      for file in "${files[@]}"; do
        [ -e "$file" ] && is_orphan=false
      done
      stack_dir="$(dirname "$first_config")"
      while read -r removed; do
        case "$stack_dir/" in "$removed"/*) is_orphan=true ;; esac
      done < "$removed_paths"
      $is_orphan || continue
      echo "remove  stack $project with its volumes (its folder is gone: $(dirname "$first_config"))"
      run docker compose -p "$project" down --volumes --remove-orphans
    done
fi

age_filter="until=${DOCKER_MAX_AGE_HOURS}h"
echo "remove  images no container uses and build cache, older than $DOCKER_MAX_AGE_HOURS hours"
run docker image prune --all --force --filter "$age_filter"
run docker builder prune --force --filter "$age_filter"
$is_apply || echo "Nothing was changed. Run again with --apply to do it."
