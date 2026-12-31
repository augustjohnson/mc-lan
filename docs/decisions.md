# Decisions

Short record of what was chosen and why. Simplicity and reliability win ties.

## Platform

- **Ubuntu Server LTS, packages from the Ubuntu archive only.** unattended-upgrades
  patches everything, including Docker, and reboots at 04:00 when needed.
- **BIOS "Restore on AC Power Loss" set to Power On.** With Docker's restart
  policy, the box recovers from outages by itself.
- **Docker, using itzg images.** They pick the right Java, install loaders and
  modpacks, and include RCON. Image tag `java21` because Minecraft 1.21.1 and
  NeoForge expect Java 21.

## Configuration

- **Public repo, pulled hourly; the box only reads.** No credentials on the box.
  A failed pull is harmless. Anyone who can push here controls the box, so the
  GitHub account uses 2FA and the default branch is protected.
- **Private details only in `.env`.** Passwords, usernames and the whitelist
  never enter git.
- **Host config files live in the repo** and are copied into place by the
  reconcile job, so the box's cron and update settings can't drift.

## Servers

- **mc-router on port 25565, routing by hostname.** Players type a name
  (`copper.lan`), not a port. It also shows how DNS and hostname routing work.
  Static mappings only: no Docker socket, no auto-sleep.
- **copper: Create on NeoForge 1.21.1, pinned.** Official Create releases are
  NeoForge-only on 1.21.1. Mods don't keep up with new Minecraft versions, so
  this server never auto-upgrades.
- **Advertised in the LAN games list by a separate `lan-ad` container.**
  The servers' own announcements stay inside Docker's network, so a tiny
  script on the host network sends the same message an "Open to LAN" world
  does. A LAN click joins by IP and port, not name, so copper keeps 25565
  (mc-router's default) and sand and dirt also publish 25566 and 25567.
  Typed names all still go through mc-router on 25565.
- **Packs pre-fill the Multiplayer list** with the server's name
  (`servers.dat` in `client-overrides`), so nobody types an address.
- **Creative and peaceful, forced for everyone.** Kids build without operator
  rights, so nobody has `/kill` or `/fill` over anyone else.
- **One `.mrpack` defines the server and every client.** Versioned by
  filename, so server and clients can't drift.
- **A hand-picked mod list, not an off-the-shelf pack.** The popular Create
  packs (Create+, Homestead) carry 150 to 380 mods built for survival; copper
  is creative and needs about 20. `bin/mc-pack` builds the `.mrpack` from
  `packs/copper.txt` using Modrinth's API, so the list is a readable diff and
  rebuilding needs no clicking through Prism.
- **Images update only on `docker compose pull`.** Nothing changes versions
  behind your back.

- **dirt: plain vanilla, always on Mojang's newest release.** Replaces the
  Paper and Multiverse plan: a vanilla server behind mc-router needs no
  plugins. Survival, no operators.
- **sand runs copper's modpack.** It followed Mojang's snapshots until
  December 2026, when the kids wanted a flat world for Create builds more. It
  reads the same `COPPER_PACK`, so one Prism instance joins both servers and
  they can't drift apart. Unlike on copper, the kids are operators.
- **sand is a flat mushroom world, made to be wiped.** Level ground to build
  on, test machines, and throw away. An empty superflat looked the same in
  every direction, so the kids couldn't tell where or how fast they were
  going. Giant mushrooms fix that, and ruined portals are rare landmarks. No
  villages. Mushroom fields spawn mooshrooms but no monsters. Wiping keeps
  everyone's stats (docs/operations.md).
- **Upgrades wait until a server is empty.** `bin/mc-update` checks Mojang's
  version list every 10 minutes and restarts a server onto a new version only
  when nobody is on it, after backing it up. Kids' launchers update on their
  own, so a server that lagged would turn them away; one that restarted mid-game
  would kick them. Each version is tried once, so a bad release can't cause a
  restart loop.
- **dirt uses the image's `latest` tag, pulled by `bin/mc-update`.** New
  Minecraft versions can need newer Java (26.x needs 25), and `latest` follows
  what Mojang requires. It's the exception to "images update only on pull";
  copper and sand stay pinned to Java 21. If dirt can't start (the usual sign
  of a Java bump) it gets the newest image right away.
- **Starter chest as a data pack, given once per player.** Servers have no
  bonus chest setting, and one chest at spawn would go to whoever joins first.
  A hidden advancement gives each player the bonus chest's own loot table on
  their first join. Only `loot give` and `tellraw`, commands that haven't changed
  in years, so it survives automatic upgrades.
- **No spawn protection on dirt.** It only applies to non-operators, which is
  every kid there.
- **Idle players are kicked after 30 minutes, on every server.** Vanilla's
  `player-idle-timeout`, no plugin. A client left running overnight would
  otherwise keep its area loaded and ticking, and on dirt it would
  hold back `bin/mc-update`, which waits for an empty server.

## Backups

- **Plain `tar` and cron to a USB drive.** Daily if changed (kept 60 days),
  monthly forever via hard links. The script refuses to run if the drive isn't
  mounted, so it never fills the system disk.

## Status page

- **Static HTML regenerated every 5 minutes, served by Caddy.** No app, no
  database. A Python script (standard library only, so nothing to install)
  reads container state, RCON `list`, vanilla stats files, and the backup
  folder. If the script breaks, the last page stays up.
- **The site also hosts the modpack files** at `http://mc.lan/packs/`, so
  players import from a LAN URL.
- **"Open in Prism" is a `prismlauncher://import?url=...` link.** Prism 11+
  registers that scheme on Windows, macOS and Linux and asks before
  importing. Prism has no link that launches an instance or joins a server
  (only the `--launch`/`--server` command-line flags), and Minecraft Java has
  no join link at all, so server addresses get a copy button instead.
- **A Snooze Champion "award" for the most idle kicks**, in grey with 💤 instead
  of a trophy. Minecraft keeps no stat for kicks, so it counts the line each
  kick leaves in the server log. The match needs the name right after the log
  prefix, so typing the same words in chat can't frame anyone.
- **Player faces come from their real skins, fetched by the box.**
  `mc-status` asks Mojang's session server for each player's skin (where
  every game client already gets it) at most once a day, cuts out the face
  and draws it into the page, caching it in `/var/lib/mc-lan/faces.json`.
  Browsers never ask a skin service like Crafatar about anyone. Players with
  no skin, offline-mode accounts, and anyone whose lookup failed get a face
  made up from their name.
- **The map preview is the map's own tiles**: BlueMap's low-detail tiles at
  a zoom level that fits the card, cropped to their color half. Nothing new
  is rendered.

## Maps

- **BlueMap's CLI, run from cron, outside the server.** It reads the world's
  region files and writes static tiles plus a viewer that Caddy serves. It
  replaced MinedMap in December 2026: sand and dirt moved to Minecraft 26.4,
  MinedMap's newest release stopped at 26.3 and drew blank maps, and BlueMap
  already supported 26.4. BlueMap is heavier (Java, more CPU and disk for the
  first render), so it runs in a capped container, only when a world has
  changed, and only every 4 hours, so it doesn't compete with two busy
  servers. Server-side maps (squaremap, Dynmap, BlueMap as a mod) would mean
  Paper or Fabric on dirt, and another mod that can take a server
  down.
- **Opens top-down, 3D a click away.** Same first look as before; the 3D view
  is the bonus.
- **One viewer per server**, at the same `/map/<server>/` addresses as
  before, so links and bookmarks keep working.
- **Textures from Mojang, per world version.** BlueMap needs the Minecraft
  client's textures and downloads them itself (`accept-download`). The
  servers already accept Mojang's EULA. Copper's mod jars are read too, so
  Create machines and furniture show on its map.
- **No live player dots.** Those need a server mod.
- **The pinned release is downloaded by `bin/mc-map` and checked by SHA-256.**
  It isn't in the Ubuntu archive, and a hash in the repo means the box runs
  exactly what was reviewed. BlueMap's usage reports (`metrics`) are off.
- **Java comes from the `eclipse-temurin` image**, not the host, which keeps
  the host to Ubuntu packages (Ubuntu's archive may not have the Java 25
  BlueMap needs).
- **Signs starting with `[map]` become markers**, so kids can label builds.

## Deferred

- **Live player positions** (squaremap mod), if wanted later.
- **Packwiz** for automatic client mod sync, if re-importing packs gets old.
