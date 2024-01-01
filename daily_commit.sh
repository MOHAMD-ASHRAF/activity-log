#!/bin/bash
# ================================================
#  dev-logger — daily_commit.sh
#  Append a timestamped entry and push to GitHub
# ================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/log.txt"

TODAY=$(date +%Y-%m-%d)
NOW=$(date +"%Y-%m-%d %H:%M:%S")

cd "$SCRIPT_DIR"

# Append today's log entry
echo "[$NOW] daily activity" >> "$LOG_FILE"

# Stage and commit
git add "$LOG_FILE"

if git diff --cached --quiet; then
  echo "ℹ️  Nothing to commit for $TODAY."
  exit 0
fi

git commit -m "chore: daily log $TODAY" --quiet
echo "✔ Committed daily log for $TODAY."

# Push to remote
if ! git push origin HEAD --quiet; then
  echo "❌ Push failed for $TODAY. Check network connectivity and credentials." >&2
  exit 1
fi
echo "✔ Pushed to remote."
