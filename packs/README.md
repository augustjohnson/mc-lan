# Modpacks

A modpack is one `.mrpack` file (Modrinth's format). The same file defines
the server and the players' Prism instances, so they can't drift apart.

## copper

Minecraft 1.21.1, NeoForge. The goal is Create plus furniture, close to
vanilla, with nothing extra running.

| Mod | Why |
|---|---|
| Create | The point of the server |
| Macaw's Furniture, Lights and Lamps, Windows, Doors, Roofs, Paintings | Vanilla-looking building pieces |
| Handcrafted | More vanilla-style furniture |
| JEI | Find any item or recipe in creative |
| ModernFix | Performance and memory, server and client |
| FerriteCore | Memory, server and client |
| Sodium | Frame rate; client only, the server skips it |

Every mod should list NeoForge 1.21.1 on its Modrinth page.

## Making or changing the pack

1. In Prism Launcher: Add Instance, Minecraft 1.21.1, NeoForge.
2. Edit the instance, open Mods, Download mods, and add the list above from
   Modrinth (Prism pulls in dependencies).
3. Launch it once in singleplayer to check it starts.
4. Export the instance as a Modrinth pack (`.mrpack`).
5. Name it with a version: `copper-v1.mrpack`, then `copper-v2.mrpack`, and so on.
   Never overwrite an old version; that is how you roll back.
6. Put it here (or on the web host), set `COPPER_PACK` in the box's `.env`,
   and commit.

Only add mods from Modrinth, not CurseForge, so the export contains working
download links.

## Hosting the file

Keep it in this folder. The server reads it as `/packs/copper-v1.mrpack`, and
the status page publishes it at `http://mc.lan/packs/copper-v1.mrpack` for
Prism imports. You can also upload it to another web host and set
`COPPER_PACK` to that https URL.

A `.mrpack` is a list of mod names and download links. It holds no mod files,
no passwords, and nothing about the players, so publishing it is fine. Keep a
copy here even when using a URL, so a rebuild never depends on the web host.
