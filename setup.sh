#!/bin/bash
# ================================================
#  dev-logger — setup.sh
#  One-time setup: init repo, backfill, set cron
# ================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🔧 dev-logger setup"
echo "===================="
echo ""

# ── Step 1: Git config check ────────────────────
GIT_EMAIL=$(git config --global user.email || true)
GIT_NAME=$(git config --global user.name || true)

if [[ -z "$GIT_EMAIL" || -z "$GIT_NAME" ]]; then
  echo "⚠️  Git identity not configured globally."
  read -rp "   Enter your GitHub email: " input_email
  read -rp "   Enter your name: " input_name
  git config --global user.email "$input_email"
  git config --global user.name  "$input_name"
  echo "   ✔ Git identity saved."
else
  echo "✔ Git identity: $GIT_NAME <$GIT_EMAIL>"
fi
echo ""

# ── Step 2: Init repo if needed ─────────────────
if [[ ! -d "$SCRIPT_DIR/.git" ]]; then
  cd "$SCRIPT_DIR"
  git init
  echo "✔ Git repo initialized."
else
  echo "✔ Git repo already exists."
fi
echo ""

# ── Step 3: Remote check ────────────────────────
cd "$SCRIPT_DIR"
REMOTE=$(git remote get-url origin 2>/dev/null || true)

if [[ -z "$REMOTE" ]]; then
  echo "⚠️  No remote 'origin' found."
  read -rp "   Paste your GitHub repo URL (SSH or HTTPS): " repo_url
  git remote add origin "$repo_url"
  echo "   ✔ Remote added: $repo_url"
else
  echo "✔ Remote: $REMOTE"
fi
echo ""

# ── Step 4: Initial commit if empty ─────────────
if ! git log --oneline -1 &>/dev/null; then
  touch "$SCRIPT_DIR/log.txt"
  git add .
  git commit -m "init" --quiet
  echo "✔ Initial commit created."
fi
echo ""

# ── Step 5: Backfill history ────────────────────
read -rp "📅 Backfill from which date? (YYYY-MM-DD, default 2023-01-01): " start_date
start_date="${start_date:-2023-01-01}"

chmod +x "$SCRIPT_DIR/fill_history.sh"
"$SCRIPT_DIR/fill_history.sh" "$start_date"
echo ""

# ── Step 6: Push ────────────────────────────────
echo "🚀 Pushing to GitHub..."
if ! git push -u origin main && ! git push -u origin master; then
  echo "❌ Push failed. Check your remote URL and credentials, then run:"
  echo "   git push -u origin main"
  exit 1
fi
echo ""

# ── Step 7: Install daily cron job ──────────────
chmod +x "$SCRIPT_DIR/daily_commit.sh"

CRON_CMD="0 9 * * * /bin/bash $SCRIPT_DIR/daily_commit.sh >> $SCRIPT_DIR/cron.log 2>&1"

# Check if already installed
if crontab -l 2>/dev/null | grep -qF "$SCRIPT_DIR/daily_commit.sh"; then
  echo "✔ Cron job already installed."
else
  (crontab -l 2>/dev/null; echo "$CRON_CMD") | crontab -
  echo "✔ Cron job installed — runs daily at 9:00 AM."
fi

echo ""
echo "════════════════════════════════════"
echo "  ✅ Setup complete!"
echo "  Your GitHub graph will update daily."
echo "  Logs → $SCRIPT_DIR/cron.log"
echo "════════════════════════════════════"
