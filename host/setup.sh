#!/usr/bin/env bash
# One-time bootstrap for a fresh Ubuntu Server LTS install. Safe to re-run.
#
#   sudo git clone https://github.com/augustjohnson/mc-lan.git /opt/mc-lan
#   sudo /opt/mc-lan/host/setup.sh
#
# Uses only packages from the Ubuntu archive, so unattended-upgrades keeps
# them patched.
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "run with sudo"; exit 1; }
REPO=$(cd "$(dirname "$0")/.." && pwd)
if [[ $REPO != /opt/mc-lan ]]; then
  echo "note: cron expects the repo at /opt/mc-lan (found $REPO)"
fi

apt-get update
apt-get install -y docker.io docker-compose-v2 unattended-upgrades git python3
systemctl enable --now docker

mkdir -p /srv/mc /mnt/mcbackup /var/lib/mc-lan/site
chmod +x "$REPO"/bin/*

if [[ ! -f $REPO/.env ]]; then
  install -m 0600 "$REPO/.env.example" "$REPO/.env"
  # Not `tr </dev/urandom | head`: under pipefail, tr's SIGPIPE aborts the script.
  pw=$(python3 -c 'import secrets; print(secrets.token_hex(16))')
  sed -i "s/^RCON_PASSWORD=.*/RCON_PASSWORD=$pw/" "$REPO/.env"
  echo
  echo "Created $REPO/.env with a generated RCON password."
  echo "Next: add usernames to WHITELIST in .env, then run:"
  echo "  sudo $REPO/bin/mc-reconcile"
  exit 0
fi

"$REPO/bin/mc-reconcile"
