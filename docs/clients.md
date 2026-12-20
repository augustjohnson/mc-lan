# Setting up a player's computer

Players use [Prism Launcher](https://prismlauncher.org/). One instance per
server, named after the server, is the only rule to learn: pick the instance
with the server's name.

## copper.lan

1. Prism: Add Instance, Import, then paste the pack link from http://mc.lan
   (for example `http://mc.lan/packs/copper-v2.mrpack`).
2. Rename the instance `copper.lan`.
3. Settings: give it 4 to 6 GB of memory (Create likes memory).
4. Launch and open Multiplayer. `copper.lan` is already in the list (packs
   from v2 on). It also shows under "Scanning for games on your local
   network", so a player who skipped the import steps can still find it.

When the pack gets a new version, import the new file and delete the old
instance (worlds live on the server, so nothing is lost).

Players can add client-only extras (shaders, minimaps) to their own instance.
The server doesn't care.

## Opening http://mc.lan

Browsers search for `mc.lan` instead of opening it, because `.lan` isn't a
real internet domain. Type `mc.lan/` (with the slash) or `http://mc.lan`
once, then bookmark it. In Firefox you can make plain `mc.lan` work: in
`about:config`, add a Boolean `browser.fixup.domainsuffixwhitelist.lan` set
to `true`.

The world map is at http://mc.lan/map/copper/, also linked from the status
page. Put up a sign starting with `[map]` and it shows on the map within 5
minutes.

## If it won't connect

- Not under "local network": the computer is on another network (guest
  Wi-Fi) or its firewall blocks the announcement. The `copper.lan` entry
  still works.
- "Unknown host": the computer isn't using the house router for DNS. Check
  with `nslookup copper.lan`.
- "Incompatible" or "mismatched mods": the instance is on an older pack.
  Import the current one.
- "You are not white-listed": add the username to `WHITELIST` in the box's `.env`.
