# Setting up a player's computer

Players use [Prism Launcher](https://prismlauncher.org/). One instance per
server, named after the server, is the only rule to learn: pick the instance
with the server's name.

## copper.lan

1. On http://mc.lan, click **Open in Prism** next to the pack (Prism 11 or
   newer; it asks before importing). Or in Prism: Add Instance, Import, then
   paste the pack link (the copy button next to it copies it).
2. Rename the instance `copper.lan`.
3. Settings: give it 4 to 6 GB of memory (Create likes memory).
4. Launch and open Multiplayer. `copper.lan` is already in the list (packs
   from v2 on). It also shows under "Scanning for games on your local
   network", so a player who skipped the import steps can still find it.

When the pack gets a new version, import the new file and delete the old
instance (worlds live on the server, so nothing is lost).

Players can add client-only extras (shaders, minimaps) to their own instance.
The server doesn't care.

## sand.lan and dirt.lan

Plain vanilla, no pack. They're always on Mojang's newest version, so use the
official Minecraft Launcher, which updates by itself:

- **dirt.lan** (survival): the default "Latest release" installation.
- **sand.lan** (snapshots, creative): Installations, enable "Snapshots", then
  New installation with version "Latest snapshot".

Then open Multiplayer. Both show under "Scanning for games on your local
network". To keep them at the top of the list, Add Server and type
`sand.lan` or `dirt.lan` once.

Prism works too, but doesn't follow new versions: when a new snapshot or
release comes out, Edit the instance, Version, Change, and pick the newest.

New snapshots usually land on Tuesdays. The launcher updates right away; the
server catches up within 10 minutes of everyone leaving it. Until then a
player on the new version sees "Outdated server": wait for whoever's on to
quit, or ask a grown-up.

On dirt, everyone's first visit puts a starter chest's worth of wood, tools
and food in their inventory. It's once per player.

## Opening http://mc.lan

Browsers search for `mc.lan` instead of opening it, because `.lan` isn't a
real internet domain. Type `mc.lan/` (with the slash) or `http://mc.lan`
once, then bookmark it. In Firefox you can make plain `mc.lan` work: in
`about:config`, add a Boolean `browser.fixup.domainsuffixwhitelist.lan` set
to `true`.

The world map is at http://mc.lan/map/copper/: click the map picture on the
status page. It opens top-down; the view buttons switch to 3D. Put up a sign
starting with `[map]` and it shows on the map within 4 hours.

## If it won't connect

- Not under "local network": the computer is on another network (guest
  Wi-Fi) or its firewall blocks the announcement. Adding the server by name
  (`copper.lan`, `sand.lan`, `dirt.lan`) still works.
- "Unknown host": the computer isn't using the house router for DNS. Check
  with `nslookup copper.lan`.
- "Incompatible" or "mismatched mods": the instance is on an older pack.
  Import the current one.
- "Outdated server" on sand or dirt: the launcher got a new version first.
  The server follows once nobody is on it (see above).
- "Outdated client" on sand or dirt: update the launcher's installation to
  the newest snapshot or release.
- "You are not white-listed": add the username to `WHITELIST` in the box's `.env`.
