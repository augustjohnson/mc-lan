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
| LAN games list announcement | `docker logs lan-ad` |
| Status page | http://mc.lan, or regenerate now with `sudo bin/mc-status` |
| World map | http://mc.lan/map/copper/, or redraw now with `sudo bin/mc-map` |

## Status page

`bin/mc-status` runs every 5 minutes and writes `/var/lib/mc-lan/site`,
which the `site` container serves on port 80. It reads only what the servers
already produce: container state, the RCON `list` command, each world's
`stats/*.json`, and the newest backup. It also copies `packs/*.mrpack` to
`http://mc.lan/packs/` for Prism imports. The page links only the newest
version of each pack; older files stay at their URLs for rollback.

The page shows usernames, so keep port 80 off the internet (no port forward
on the router).

## Maps

`bin/mc-map` runs every 5 minutes and draws each world with
[MinedMap](https://github.com/neocturne/MinedMap) into
`/var/lib/mc-lan/site/map/<server>/`. The status page links it once the
first render finishes, which can take several minutes for a big world. Later
runs redraw only what changed.

- Only vanilla blocks show. Modded blocks (Create, furniture) are skipped.
- A sign whose first line starts with `[map]` becomes a clickable marker.
- MinedMap is downloaded once to `/var/lib/mc-lan/minedmap/` and checked
  against the hash in `bin/mc-map`. To upgrade, change `VERSION` and both
  hashes there (from the GitHub release page). The next run redraws every map.
- Map broken or stale? `sudo rm -r /var/lib/mc-lan/site/map/copper` and the
  next run draws it fresh.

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
4. Pack: add `server = newname.lan` to its mod list so the address is pre-filled.

`lan-ad` advertises only the router's `DEFAULT` server. A click in the LAN
list joins by bare IP, which carries no hostname, so mc-router can't tell
servers apart. Advertising a second server would need its own port.

Backups and the status page pick up the new server automatically. Folders
under `/srv/mc` with a dot in the name (like `copper.broken`) are ignored by both.
