#!/bin/bash
# ================================================
#  dev-logger — fill_history.sh
#  Backfill git history from a given date to today
# ================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="$SCRIPT_DIR/log.txt"

START_DATE="${1:-2023-01-01}"
TODAY=$(date +%Y-%m-%d)

# Validate date format
if ! date -d "$START_DATE" &>/dev/null && ! date -j -f "%Y-%m-%d" "$START_DATE" +%Y-%m-%d &>/dev/null; then
  echo "❌ Invalid date format: $START_DATE (expected YYYY-MM-DD)"
  exit 1
fi

echo "📅 Backfilling history from $START_DATE to $TODAY..."

# Detect whether GNU date or BSD date is available
if date --version &>/dev/null; then
  # GNU date
  CURRENT="$START_DATE"
  while [[ "$CURRENT" < "$TODAY" || "$CURRENT" == "$TODAY" ]]; do
    TIMESTAMP="${CURRENT}T12:00:00"
    echo "[$CURRENT] activity log entry" >> "$LOG_FILE"
    git add "$LOG_FILE"
    GIT_AUTHOR_DATE="$TIMESTAMP" GIT_COMMITTER_DATE="$TIMESTAMP" \
      git commit -m "chore: daily log $CURRENT" --quiet
    CURRENT=$(date -d "$CURRENT + 1 day" +%Y-%m-%d)
  done
else
  # BSD date (macOS)
  CURRENT="$START_DATE"
  while [[ "$CURRENT" < "$TODAY" || "$CURRENT" == "$TODAY" ]]; do
    TIMESTAMP="${CURRENT}T12:00:00"
    echo "[$CURRENT] activity log entry" >> "$LOG_FILE"
    git add "$LOG_FILE"
    GIT_AUTHOR_DATE="$TIMESTAMP" GIT_COMMITTER_DATE="$TIMESTAMP" \
      git commit -m "chore: daily log $CURRENT" --quiet
    CURRENT=$(date -j -v+1d -f "%Y-%m-%d" "$CURRENT" +%Y-%m-%d)
  done
fi

echo "✔ Backfill complete — commits created from $START_DATE to $TODAY."
