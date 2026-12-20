# mc-lan

Self-healing Minecraft Java servers for a home LAN. One box, always on,
no babysitting.

- **copper.lan**: Create, Aeronautics and vanilla-style furniture, creative mode.
- **http://mc.lan**: status page with who's playing, uptime, backups,
  player stats, and modpack download links.
- **http://mc.lan/map/copper/**: a top-down map of the world to explore,
  redrawn every 5 minutes.
- More servers later (see [roadmap](#roadmap)).

## How it works

```
player types copper.lan
   -> house router DNS: copper.lan is the server box
   -> mc-router on :25565 reads the name, forwards to the copper server
```

The box heals itself at every layer:

| Layer | What keeps it running |
|---|---|
| Power | BIOS powers on after an outage |
| OS | unattended-upgrades, automatic reboot at 04:00 when needed |
| Containers | Docker `restart: unless-stopped` |
| Config | hourly `git pull` and `docker compose up -d` (`bin/mc-reconcile`) |
| Worlds | nightly backups to a USB drive (`bin/mc-backup`) |

## Layout

```
compose.yaml          the servers
.env.example          private settings template (.env is git-ignored)
bin/mc-reconcile      hourly: pull, sync host files, compose up
bin/mc-backup         nightly: daily and monthly world backups
bin/mc-status         every 5 min: writes the http://mc.lan status page
bin/mc-map            every 5 min: redraws the world maps (MinedMap)
bin/mc-pack           by hand, anywhere: builds a versioned .mrpack from a mod list
bin/mc-lan-ad         always on: lists copper in Minecraft's LAN games list
host/setup.sh         one-time bootstrap for a fresh Ubuntu box
host/cron.d/          cron jobs (installed by mc-reconcile)
host/apt/             automatic update settings (installed by mc-reconcile)
host/fstab.example    mounting the USB backup drive
openwrt/              DNS entries for the house router
packs/                mod lists, built modpacks (.mrpack), how to build them
docs/                 clients, operations, decisions
```

## Setup

1. **BIOS:** set "Restore on AC Power Loss" (or "AC Power Recovery") to **Power On**.
2. **Install Ubuntu Server LTS.**
3. **Clone and bootstrap:**
   ```
   sudo git clone https://github.com/augustjohnson/mc-lan.git /opt/mc-lan
   sudo /opt/mc-lan/host/setup.sh
   ```
4. **Fill in `/opt/mc-lan/.env`:** at least `WHITELIST`.
5. **Modpack:** `packs/copper-v2.mrpack` is already in the repo ([packs/README.md](packs/README.md)).
6. **USB backup drive:** format and mount it ([host/fstab.example](host/fstab.example)).
7. **Router DNS:** add the entries in [openwrt/dhcp.example](openwrt/dhcp.example).
8. **Start:** `sudo /opt/mc-lan/bin/mc-reconcile`
9. **Players:** set up Prism ([docs/clients.md](docs/clients.md)).

After that, the hourly cron keeps it in line with this repo.

## Privacy

This repo is public. It never contains passwords, usernames, the whitelist,
real IP addresses or MAC addresses. Those live only in `.env` on the box or in
the router's own config.

## Roadmap

- `mc.lan`: Paper with Multiverse (dirt survival, sand creative, grass superflat),
  claims and rollback (GriefPrevention, CoreProtect), ViaVersion.
- Live player positions on the map (squaremap), if the kids ask for them.

See [docs/decisions.md](docs/decisions.md) for the reasoning behind each choice.
