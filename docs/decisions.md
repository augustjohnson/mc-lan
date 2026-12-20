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
  does. Only the default server, since a LAN click joins by IP, not name.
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

## Maps

- **MinedMap, run from cron, outside the server.** A 2.5 MB renderer that
  reads the world's region files and writes static tiles plus a viewer that
  Caddy serves. After the first render it redraws only changed regions, in
  seconds, using under 100 MB of memory. BlueMap's 3D map is far heavier;
  server-side maps (squaremap, BlueMap as a mod) would mean a new pack for
  everyone and another mod that can take the server down.
- **Vanilla blocks only, accepted.** MinedMap doesn't know modded blocks, so
  Create machines and furniture are missing from the map. Builds still show.
- **No live player dots.** Those need a server mod.
- **The pinned release is downloaded by `bin/mc-map` and checked by SHA-256.**
  It isn't in the Ubuntu archive, and a hash in the repo means the box runs
  exactly what was reviewed.
- **Signs starting with `[map]` become markers**, so kids can label builds.

## Deferred

- **Paper with Multiverse, GriefPrevention, CoreProtect, LuckPerms, ViaVersion**
  for vanilla worlds (dirt, sand, grass) at `mc.lan`.
- **Live player positions** (squaremap mod), if wanted later.
- **Packwiz** for automatic client mod sync, if re-importing packs gets old.
