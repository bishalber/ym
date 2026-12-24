#!/usr/bin/env bash
# Run ON THE HOST with sudo:  sudo bash host/backup-setup.sh
# Sets up the nightly encrypted restic backup of /srv/claude + the stack folder, into
# /var/backups/claude-restic on this machine (same disk as /: protects against mistakes and bad
# updates, NOT against the disk dying). Prints the repository password ONCE: save it elsewhere.
# It can run before or after host/ntfy-token.sh: backups read the ntfy token from .env each night.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "run with sudo"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
STACK="${STACK_DIR:-/opt/homelab-claude}"
command -v restic >/dev/null || { apt-get update -qq && apt-get install -y restic; }
install -m 755 "$HERE/backup.sh" /usr/local/bin/claude-backup
NEW=0
if [ ! -f /etc/claude-backup.env ]; then
  NEW=1; PW="$(openssl rand -base64 32)"
  umask 077
  cat > /etc/claude-backup.env <<E
RESTIC_REPOSITORY=/var/backups/claude-restic
RESTIC_PASSWORD=$PW
DATA_ROOT=/srv/claude
STACK_DIR=$STACK
NTFY_URL=http://127.0.0.1:2586/claude-jobs
NTFY_ON_OK=0
E
fi

show_password() {
  [ "$NEW" = 1 ] || return 0
  echo; echo "=== SAVE THIS PASSWORD OFF THIS SERVER (password manager). Shown once: ==="; echo "$PW"
  echo "(It is also in /etc/claude-backup.env, readable by root only.)"
}

if ! grep -q '^NTFY_RUNNER_TOKEN=.' "$STACK/.env" 2>/dev/null; then
  echo "note: no ntfy token in $STACK/.env yet. Backup failure alerts start once you run host/ntfy-token.sh."
fi

cp "$HERE"/claude-backup.service "$HERE"/claude-backup.timer /etc/systemd/system/
systemctl daemon-reload && systemctl enable --now claude-backup.timer
if claude-backup; then
  echo "first backup OK"
else
  echo "FIRST BACKUP FAILED. Fix the error above, then run: sudo claude-backup"
  show_password
  exit 1
fi
set -a; . /etc/claude-backup.env; set +a
restic snapshots --compact | tail -4; du -sh "$RESTIC_REPOSITORY"
systemctl list-timers claude-backup.timer --no-pager | head -2
show_password
