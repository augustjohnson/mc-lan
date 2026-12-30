# Operations

All commands run on the box from `/opt/mc-lan` with sudo.

## Looking at things

| What | Command |
|---|---|
| Is everything up? | `docker compose ps` |
| Reconcile and backup logs | `journalctl -t mc-lan` |
| Server log | `docker logs -f copper` (or `sand`, `dirt`) |
| Server console | `docker exec -it copper rcon-cli` |
| Version updates | `journalctl -t mc-lan \| grep mc-update` |
| Who connected where | `docker logs router` |
| LAN games list announcement | `docker logs lan-ad` |
| Status page | http://mc.lan, or regenerate now with `sudo bin/mc-status` |
| World map | http://mc.lan/map/copper/, or redraw now with `sudo bin/mc-map` |

## Status page

`bin/mc-status` runs every 5 minutes and writes `/var/lib/mc-lan/site`,
which the `site` container serves on port 80. It reads only what the servers
already produce: container state, the RCON `list` command, each world's
`stats/*.json`, and the newest backup. Player faces are cut from each
player's skin, which it looks up at Mojang once a day and keeps in
`/var/lib/mc-lan/faces.json` (delete that file to fetch everyone again). The
Snooze Champion award counts idle kicks in each server's `logs/`; old logs are
read once and their counts kept in `/var/lib/mc-lan/kicks.json`, so a player
keeps their tally only as long as the logs exist. It also copies `packs/*.mrpack` to
`http://mc.lan/packs/` for Prism imports. The page links only the newest
version of each pack; older files stay at their URLs for rollback.

The page shows usernames, so keep port 80 off the internet (no port forward
on the router).

## Maps

`bin/mc-map` runs every 4 hours (01:37, 05:37, ...) and draws each world with the
[BlueMap](https://bluemap.bluecolored.de) CLI into
`/var/lib/mc-lan/site/map/<server>/`. BlueMap runs in a throwaway
`eclipse-temurin` Java container with the server folder mounted read-only,
limited to 2 CPUs and 3 GB of memory. The status page links the map once the
first render finishes, which can take a while for a big world. Later runs
redraw only what changed, and a world nobody played since the last run is
skipped without starting Java.

- The map opens top-down. BlueMap's view buttons switch to 3D.
- Textures come from the Minecraft client of each world's own version, which
  BlueMap downloads from Mojang once per version. Mod jars in a server's
  `mods/` folder are read too, so copper shows Create and furniture.
- A sign whose first line starts with `[map]` becomes a clickable marker.
- BlueMap is downloaded once to `/var/lib/mc-lan/bluemap/` and checked
  against the hash in `bin/mc-map`. To upgrade, change `VERSION` and the hash
  there (from the GitHub release page). The next run refreshes each viewer.
- BlueMap's config for each server is written to
  `/var/lib/mc-lan/bluemap/servers/<server>/config/` on every run, so edit
  `bin/mc-map`, not those files.
- Want it now (say, right after a big build)? `sudo bin/mc-map`. It only
  redraws worlds that changed.
- Map broken or stale? `sudo rm -r /var/lib/mc-lan/site/map/copper` and the
  next run draws it fresh.
- See what it's doing: `journalctl -t mc-lan | grep mc-map`. A render that's
  running shows in `docker ps` as `mc-map-<server>`.

## Version updates (sand, dirt)

`bin/mc-update` runs every 10 minutes. When Mojang publishes a new snapshot
(sand) or release (dirt), it waits until nobody is on that server, backs it
up (`bin/mc-backup sand`) and restarts it. The server downloads the new
version as it starts.

- Players still on it see a log line instead: `sand: X is out; waiting for
  2 player(s) to leave`. Once they quit, it updates within 10 minutes.
- sand and dirt share one image. It's pulled fresh only when both are
  empty, because the hourly reconcile recreates every container still on an
  older copy, kicking whoever is on it.
- Update now, players or not: `docker restart sand`. Pulling the image by
  hand restarts dirt too, within the hour.
- A server that never finishes starting (crash loop, often a new version
  needing newer Java) gets the newest image and is recreated, once a day:
  `ERROR: sand: crash-looping` in the log. If that doesn't fix it, check
  `docker logs sand`.
- If a server comes back on the old version, the log says `still on ...`
  and it won't try that version again. Check `docker logs sand`.
- Snapshots upgrade a world one way only. If one breaks the world, restore
  the backup taken just before (below), and set `VERSION` in `compose.yaml`
  to the last good snapshot and remove its `mc-lan.update` label until
  Mojang fixes it.
- A new Minecraft version can come out before BlueMap supports it. The map
  then stops updating (or misses new blocks) until `bin/mc-map`'s `VERSION`
  is bumped to a BlueMap release that does. sand's snapshots hit this first.

Operators: sand's come from `SAND_OPS`, copper's and dirt's from `OPS`, both
in `.env`. To take operator rights away, also run
`docker exec sand rcon-cli deop NAME` (the list only adds).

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

## Wiping sand

sand is meant to be thrown away and started fresh: a new, empty superflat
world, set up by `LEVEL_TYPE` and `GENERATOR_SETTINGS` in `compose.yaml`
(which only take effect on a new world, so edit those first to change the
layers). Everyone's stats are carried over, so the status page keeps their
hours; inventories and positions aren't. Run these in one go, so the hourly
reconcile doesn't start sand halfway through:

    bin/mc-backup sand
    docker compose stop sand
    mv /srv/mc/sand/world /srv/mc/sand/world.old
    mkdir -p /srv/mc/sand/world/players
    cp -a /srv/mc/sand/world.old/players/stats /srv/mc/sand/world/players/
    docker compose start sand
    docker logs -f sand    # until "Done", then Ctrl-C
    docker exec sand rcon-cli gamerule spawn_mobs false
    rm -r /srv/mc/sand/world.old /var/lib/mc-lan/site/map/sand

The game rule stops wandering traders, the one mob the void biome and
peaceful don't already keep out. It's saved in the world, so it's needed once
per wipe. The map is drawn fresh on the next `bin/mc-map` run. To undo a wipe,
restore the backup it took (above).

## Adding a server

1. Add a service to `compose.yaml` (copy `copper` for a modpack, `dirt` for
   vanilla; change the name, data path and settings).
2. Add `newname.lan=newname:25565` to the router's `MAPPING`.
3. Add a `config domain` entry on OpenWrt (see `openwrt/dhcp.example`).
4. Pack: add `server = newname.lan` to its mod list so the address is pre-filled.
5. Always on the newest version? Give it the label `mc-lan.update: snapshot`
   or `release` (and `VERSION: SNAPSHOT` or `LATEST`), like sand and dirt.
6. LAN games list: publish the next free port (`"25568:25565"`) on the new
   service and add a `25568 newname.lan - ...` line to `LAN_ADS` in `lan-ad`.
   A click in that list joins by bare IP and port, with no hostname, so
   mc-router can't route it: each listed server needs its own port.

Backups and the status page pick up the new server automatically. Folders
under `/srv/mc` with a dot in the name (like `copper.broken`) are ignored by both.
