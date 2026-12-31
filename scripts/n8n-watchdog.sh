#!/bin/bash
# Watches n8n from outside n8n. Cron runs it every minute.
# If n8n is down or keeps crashing, it restarts it and sends a Telegram message.
#
# Settings: ~/.config/n8n-watchdog.env, readable only by you. Setup is in README.md, next to this script.
# To pause it, for example during maintenance: touch ~/.n8n-watchdog.pause

SETTINGS="${N8N_WATCHDOG_ENV:-$HOME/.config/n8n-watchdog.env}"
[ -r "$SETTINGS" ] && . "$SETTINGS"
COMPOSE="${N8N_COMPOSE_PATH:-/home/user/homelab/docker/automation/n8n/compose.yml}"
LOG="${N8N_WATCHDOG_LOG:-$HOME/n8n-watchdog.log}"
OWN="$HOME/.n8n-watchdog" # start of the names of its own files: .lock, .pause, .alerted, .restarted
WAIT=65                   # seconds, a bit more than the minute n8n needs to count as stable after a crash

[ -e "$OWN.pause" ] && exit 0

# A log or lock that can't be written must not stop the restart or the message
touch "$LOG" 2>/dev/null || LOG=/dev/null
# One run at a time. The lock is released when a run ends, even if it crashes.
{ exec 9>"$OWN.lock"; } 2>/dev/null && { flock -n 9 || exit 0; }

log() { echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] $1" >> "$LOG"; }

# Stops a command that hangs, and keeps it from holding the lock
run() { timeout -k 5 "$@" 9>&-; }

# Prints "up", "down", or "unknown" when Docker itself doesn't answer
n8n_state() {
  local status crashes started
  run 15 docker version > /dev/null 2>&1 || { echo unknown; return; }
  read -r status crashes started < <(
    run 15 docker container inspect -f '{{.State.Status}} {{.RestartCount}} {{.State.StartedAt}}' n8n 2>/dev/null)
  if [ "$status" = running ] &&
      { [ "$crashes" = 0 ] || [ $(($(date +%s) - $(date -d "$started" +%s))) -ge 60 ]; }; then
    echo up
  else
    echo down
  fi
}

# The token goes in through stdin, so it never shows in the process list or the log
send_telegram() {
  if [ -z "$TELEGRAM_BOT_TOKEN" ] || [ -z "$TELEGRAM_CHAT_ID" ]; then
    log "Not sent, no Telegram settings in $SETTINGS: $1"
    return 1
  fi
  if printf 'url = "https://api.telegram.org/bot%s/sendMessage"\ndata = "chat_id=%s"\n' \
      "$TELEGRAM_BOT_TOKEN" "$TELEGRAM_CHAT_ID" |
      run 20 curl -sS --fail -o /dev/null -K - --data-urlencode "text=$1" 2>> "$LOG"; then
    log "Sent: $1"
  else
    log "Not sent, Telegram refused it or can't be reached: $1"
    return 1
  fi
}

# One message an hour of each kind, however often it happens. The log has every time.
send_hourly() {
  if [ -n "$(find "$OWN.$1" -mmin -60 2>/dev/null)" ]; then
    log "Not sent again within the hour: $2"
  else
    send_telegram "$2" && touch "$OWN.$1"
  fi
}

state=$(n8n_state)
if [ "$state" != up ]; then
  sleep "$WAIT" # an update or a quick restart is over by then
  state=$(n8n_state)
fi
if [ "$state" = up ]; then
  [ -e "$OWN.alerted" ] && rm -f "$OWN.alerted" && send_telegram "n8n is running again."
  exit 0
fi

if [ "$state" = unknown ]; then
  problem="Docker is not answering, so n8n can't be checked or restarted."
else
  log "n8n is down, restarting it"
  if run 15 docker container inspect n8n > /dev/null 2>&1; then
    run 120 docker restart n8n >> "$LOG" 2>&1
  else
    run 600 docker compose -f "$COMPOSE" up -d --no-recreate >> "$LOG" 2>&1
  fi
  sleep "$WAIT"
  if [ "$(n8n_state)" = up ]; then
    [ -e "$OWN.alerted" ] && rm -f "$OWN.alerted" "$OWN.restarted" # after bad news, always send the good news
    send_hourly restarted "n8n was down. The watchdog restarted it and it is running again."
    exit 0
  fi
  problem="n8n is still down after a restart. To see why: docker logs n8n --tail 30"
fi

send_hourly alerted "$problem"
exit 0
