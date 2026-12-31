# Modpacks

A modpack is one `.mrpack` file (Modrinth's format). The same file defines
the server and the players' Prism instances, so they can't drift apart.

Each pack has a mod list here (`copper.txt`) and versioned builds made from
it (`copper-v1.mrpack`, `copper-v2.mrpack`, ...).

`copper.png` (64×64, a pixel-art copper golem) is both the Prism instance
icon, packed into each `.mrpack` as `icon.png`, and the server's picture in
the multiplayer list (`ICON` in `compose.yaml`).

## copper

Runs on copper.lan and sand.lan, both from `COPPER_PACK`.

Minecraft 1.21.1, NeoForge. Create plus vanilla-style building, kept small:
about 20 mods instead of the 150 to 380 in off-the-shelf Create packs.
The list is [copper.txt](copper.txt).

| Mod | Why |
|---|---|
| Create | The point of the server |
| Create Aeronautics (+ Sable) | Planes, hot-air balloons and cars built from Create parts. One download that bundles Simulated, Aeronautics and Offroad |
| Interiors | Furniture and seats that work with Create |
| Macaw's Furniture, Lights and Lamps, Windows, Doors, Roofs, Paintings | Vanilla-looking building pieces |
| Another Furniture | Vanilla-style furniture, actively maintained |
| Cluttered | Cozier furniture and decor in a different style |
| Farmer's Delight | Kitchen blocks: stoves, cabinets, cutting boards |
| Create: Central Kitchen | Create machines that cook |
| Alex's Mobs Continued | About 100 new animals (its monsters don't spawn on peaceful) |
| JEI | Find any item or recipe in creative |
| ModernFix, FerriteCore | Performance and memory, server and client |
| Sodium | Frame rate; client only, the server skips it |

The `server = copper.lan` line in `copper.txt` puts that address in the
instance's Multiplayer list (`client-overrides/servers.dat`, from v2 on), so
players don't type it. v2 is otherwise the same as v1: same mods, same
NeoForge build.

Libraries (CodxLib, Create: Dragons Plus, MezzConfig, Sable) come in
automatically as dependencies.

Every mod must have a NeoForge 1.21.1 build on Modrinth. Prefer mods that
are still maintained: Handcrafted was dropped because it stopped updating
in March 2025. Alex's Mobs is the "Continued" port because the original
stopped at 1.20.1.

## Making or changing the pack

1. Edit `copper.txt`: one Modrinth slug per line (the last part of the mod's
   page URL, like `create-aeronautics`).
2. Build the next version (any computer with Python 3):
   ```
   bin/mc-pack packs/copper.txt v2
   ```
   It takes the newest release of each mod for 1.21.1 NeoForge, adds
   required dependencies, and prints what it picked. It stops if a mod has
   no 1.21.1 NeoForge build or two mods need different versions of a library.
3. Test it: Prism, Add Instance, Import, pick the new `.mrpack`, launch, and
   open a singleplayer creative world. The Prism flatpak can only read
   `~/Downloads`, so copy the file there first.
4. Set `COPPER_PACK` in the box's `.env` to the new file and commit. copper and
   sand both move to it, so both need the same new instance.

Never overwrite an old version (the script refuses); old files are how you
roll back. Rebuilding picks up mod updates, so a new version can change mods
you didn't touch. Check the printed list.

Only Modrinth mods work, not CurseForge, so the pack contains working
download links.

## Hosting the file

Keep it in this folder. The server reads it as `/packs/copper-v2.mrpack`, and
the status page publishes it at `http://mc.lan/packs/copper-v2.mrpack` for
Prism imports. You can also upload it to another web host and set
`COPPER_PACK` to that https URL.

A `.mrpack` is a list of mod names and download links. It holds no mod files,
no passwords, and nothing about the players, so publishing it is fine. Keep a
copy here even when using a URL, so a rebuild never depends on the web host.
