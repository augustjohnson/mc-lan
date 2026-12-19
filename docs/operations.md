# Operations

All commands run on the box from `/opt/mc-lan` with sudo.

## Looking at things

| What | Command |
|---|---|
| Is everything up? | `docker compose ps` |
| Reconcile and backup logs | `journalctl -t mc-lan` |
| Server log | `docker logs -f copper` |
| Server console | `docker exec -it copper rcon-cli` |
| Who connected where | `docker logs router` |

## Changing things

Edit files in the repo, commit, push. Within the hour the box pulls and
applies the change. To apply now: `sudo bin/mc-reconcile`.

Private settings (whitelist, ops, pack location) live in `.env` on the box.
Edit it there, then run `sudo bin/mc-reconcile`.

## Updating container images

Images change only when you pull them, so a server never updates on its own:

    docker compose pull && docker compose up -d

## Backups

Nightly at 03:17 to the USB drive at `/mnt/mcbackup`:

- `daily/`: one archive per server per day it changed, kept 60 days.
- `monthly/`: the last daily of each month, kept forever (hard links, no extra space).

Check them: `ls -lh /mnt/mcbackup/daily /mnt/mcbackup/monthly`

## Restoring a server

Replace `copper` and the date with the ones you want.

    docker compose stop copper
    mv /srv/mc/copper /srv/mc/copper.broken
    tar -xzf /mnt/mcbackup/daily/copper-2026-12-20.tar.gz -C /srv/mc
    docker compose start copper

Delete `copper.broken` once the restored world looks right.

## Adding a server

1. Add a service to `compose.yaml` (copy `copper`, change the name, data path and settings).
2. Add `newname.lan=newname:25565` to the router's `MAPPING`.
3. Add a `config domain` entry on OpenWrt (see `openwrt/dhcp.example`).

Backups pick up the new server automatically.
