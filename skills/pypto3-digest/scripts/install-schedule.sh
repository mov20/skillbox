#!/usr/bin/env bash
# =============================================================================
# Install a weekly schedule that runs the collector automatically.
#   macOS  -> a launchd user agent
#   Linux  -> a crontab entry
# Re-running is safe (idempotent). Reads the schedule from digest.config.
#
# Usage:   scripts/install-schedule.sh
# Remove:  scripts/install-schedule.sh --uninstall
# =============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COLLECT="$SCRIPT_DIR/collect.sh"
LABEL="local.pypto3-digest"

# ---- load config ------------------------------------------------------------
CONFIG="${DIGEST_CONFIG:-}"
if [ -z "$CONFIG" ]; then
  for c in "$SCRIPT_DIR/../digest.config" "$HOME/.config/pypto3-digest/digest.config"; do
    [ -f "$c" ] && CONFIG="$c" && break
  done
fi
[ -n "$CONFIG" ] && [ -f "$CONFIG" ] && source "$CONFIG"

DIGEST_HOME="${DIGEST_HOME:-$HOME/pypto3-digest-data}"
SCHED_HOUR="${SCHED_HOUR:-9}"
SCHED_MIN="${SCHED_MIN:-0}"
SCHED_DOW="${SCHED_DOW:-2}"
LOG="$DIGEST_HOME/last-run.log"
mkdir -p "$DIGEST_HOME"

UNINSTALL=0
[ "${1:-}" = "--uninstall" ] && UNINSTALL=1

case "$(uname)" in
  Darwin)
    PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
    launchctl unload "$PLIST" 2>/dev/null || true
    if [ "$UNINSTALL" = "1" ]; then
      rm -f "$PLIST"; echo "Removed launchd agent $LABEL."; exit 0
    fi
    mkdir -p "$HOME/Library/LaunchAgents"
    cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array><string>/usr/bin/env</string><string>bash</string><string>$COLLECT</string></array>
  <key>StartCalendarInterval</key>
  <dict><key>Weekday</key><integer>$SCHED_DOW</integer><key>Hour</key><integer>$SCHED_HOUR</integer><key>Minute</key><integer>$SCHED_MIN</integer></dict>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict>
</plist>
PL
    launchctl load "$PLIST"
    printf 'Installed launchd agent %s (weekly: dow=%s %02d:%02d).\n' "$LABEL" "$SCHED_DOW" "$SCHED_HOUR" "$SCHED_MIN"
    ;;

  Linux)
    MARKER="# pypto3-digest"
    CRON_LINE="$SCHED_MIN $SCHED_HOUR * * $SCHED_DOW /usr/bin/env bash $COLLECT >> $LOG 2>&1 $MARKER"
    # current crontab minus our previous marker lines
    CURRENT="$(crontab -l 2>/dev/null | grep -v -F "$MARKER" || true)"
    if [ "$UNINSTALL" = "1" ]; then
      printf '%s\n' "$CURRENT" | crontab -
      echo "Removed crontab entry."; exit 0
    fi
    printf '%s\n%s\n' "$CURRENT" "$CRON_LINE" | sed '/^$/d' | crontab -
    printf 'Installed crontab entry (weekly: dow=%s %02d:%02d).\n' "$SCHED_DOW" "$SCHED_HOUR" "$SCHED_MIN"
    echo "Tip: cron needs your machine awake at run time. For laptops, systemd timers"
    echo "     with Persistent=true are an alternative — see README."
    ;;

  *)
    echo "Unsupported OS: $(uname). Schedule the collector manually (see README)." >&2
    exit 1
    ;;
esac
