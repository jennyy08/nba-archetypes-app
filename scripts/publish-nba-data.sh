#!/bin/bash
set -euo pipefail

# Run from the LaunchAgent's dedicated directory, with its own checkout and venv.
export GIT_TERMINAL_PROMPT=0
export PYTHONDONTWRITEBYTECODE=1
python="$PWD/venv/bin/python"
snapshot=public/data/players.json

cd checkout
test -d .git
printf '\n[%s] Starting NBA stats refresh\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"
git fetch --no-tags origin main
# Clear a partial snapshot from an interrupted run in this dedicated checkout.
git restore --source=HEAD --staged --worktree -- "$snapshot"
git switch --quiet --detach FETCH_HEAD

"$python" backend/app.py refresh
if git diff --quiet -- "$snapshot"; then
  exit 0
fi

git add -- "$snapshot"
git commit -m "Refresh NBA player stats"
git push origin HEAD:refs/heads/main
