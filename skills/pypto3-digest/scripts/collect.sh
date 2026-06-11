#!/usr/bin/env bash
# =============================================================================
# pypto3-digest collector  (Linux + macOS)
# Clones/updates the configured repos and dumps the last N days of git activity
# into a dated folder. It does NOT analyse anything — the pypto3-digest skill
# (run inside Claude) reads these logs and writes the digest.
#
# Usage:   scripts/collect.sh
# Config:  digest.config  (copy from digest.config.example)
# =============================================================================
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---- locate and load config -------------------------------------------------
CONFIG="${DIGEST_CONFIG:-}"
if [ -z "$CONFIG" ]; then
  for c in "$SCRIPT_DIR/../digest.config" \
           "$SCRIPT_DIR/digest.config" \
           "$HOME/.config/pypto3-digest/digest.config"; do
    [ -f "$c" ] && CONFIG="$c" && break
  done
fi
if [ -z "$CONFIG" ] || [ ! -f "$CONFIG" ]; then
  echo "ERROR: no digest.config found." >&2
  echo "Copy digest.config.example to digest.config and edit it." >&2
  exit 1
fi
# shellcheck disable=SC1090
source "$CONFIG"

DIGEST_HOME="${DIGEST_HOME:-$HOME/pypto3-digest-data}"
DAYS="${DAYS:-7}"
ECOSYSTEM_DOC="${ECOSYSTEM_DOC:-}"
if [ "${#REPOS[@]}" -eq 0 ]; then
  echo "ERROR: REPOS is empty in $CONFIG" >&2
  exit 1
fi

# ---- macOS: make keychain SSH keys available to an unattended run -----------
if [ "$(uname)" = "Darwin" ]; then
  ssh-add --apple-load-keychain 2>/dev/null || true
fi

# ---- set up output folders --------------------------------------------------
REPOS_DIR="$DIGEST_HOME/repos"
DATE="$(date +%d-%m-%Y)"
OUT="$DIGEST_HOME/$DATE"
RAW="$OUT/raw"
mkdir -p "$REPOS_DIR" "$RAW"

SINCE="$DAYS days ago"
FACTS="$RAW/_facts.md"
{
  echo "# digest raw facts — generated $(date '+%Y-%m-%d %H:%M %Z')"
  echo "Look-back window: last $DAYS days (since: $SINCE)"
  echo ""
  echo "| Repo | Commits | Files changed | +ins | -del | Top authors |"
  echo "|------|---------|---------------|------|------|-------------|"
} > "$FACTS"

echo "pypto3-digest collector — window: last $DAYS days"
echo "Output: $OUT"
echo "----------------------------------------------------------------"

for entry in "${REPOS[@]}"; do
  name="${entry%%|*}"
  url="${entry#*|}"
  dir="$REPOS_DIR/$name"

  echo ">> $name"
  if [ -d "$dir/.git" ]; then
    git -C "$dir" fetch --all --prune --quiet 2>/dev/null
    def="$(git -C "$dir" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's#origin/##')"
    [ -z "$def" ] && def="$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)"
    git -C "$dir" pull --quiet origin "$def" 2>/dev/null
  else
    echo "   cloning (first run)…"
    if ! git clone --quiet "$url" "$dir" 2>"$RAW/${name}.clone-error.txt"; then
      echo "   !! clone FAILED — see raw/${name}.clone-error.txt"
      echo "| $name | CLONE FAILED | - | - | - | - |" >> "$FACTS"
      continue
    fi
    rm -f "$RAW/${name}.clone-error.txt"
  fi

  log="$RAW/${name}.log"
  {
    echo "########################################################"
    echo "# REPO: $name"
    echo "# URL:  $url"
    echo "########################################################"
    echo ""
    echo "=== Authors (last $DAYS days) ==="
    git -C "$dir" log --since="$SINCE" --no-merges --pretty='%an' | sort | uniq -c | sort -rn
    echo ""
    echo "=== Commits (newest first, with file stats) ==="
    git -C "$dir" log --since="$SINCE" --no-merges \
      --pretty=format:'%n--- %h | %an | %ad%n%s%n%b' --date=short --stat
    echo ""
  } > "$log"

  commits=$(git -C "$dir" log --since="$SINCE" --no-merges --oneline | wc -l | tr -d ' ')
  read -r files ins del <<<"$(git -C "$dir" log --since="$SINCE" --no-merges --numstat \
      | awk 'NF==3 && $1!="-"{f++; a+=$1; d+=$2} END{print (f+0), (a+0), (d+0)}')"
  authors=$(git -C "$dir" log --since="$SINCE" --no-merges --pretty='%an' | sort -u | paste -sd', ' - | cut -c1-60)
  echo "| $name | $commits | $files | $ins | $del | ${authors:-—} |" >> "$FACTS"
done

# ---- copy the ecosystem doc, if configured and present ----------------------
if [ -n "$ECOSYSTEM_DOC" ] && [ -f "$REPOS_DIR/$ECOSYSTEM_DOC" ]; then
  cp "$REPOS_DIR/$ECOSYSTEM_DOC" "$RAW/00-ecosystem.md"
  { echo ""; echo "_Ecosystem doc copied to raw/00-ecosystem.md_"; } >> "$FACTS"
fi

echo "----------------------------------------------------------------"
echo "DONE. Collected into: $OUT"
echo "Next: run the pypto3-digest skill in Claude to write the digest."
