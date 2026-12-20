# Data packs

Vanilla data packs for the vanilla servers. They're plain folders, not zips,
so they read as text and diff cleanly. The server copies each one into its
world on every start (`DATAPACKS` in `compose.yaml`).

## starter-chest (dirt.lan)

Every player's first join gives them what a singleplayer bonus chest holds
(the game's own `chests/spawn_bonus_chest` loot table): wood, tools, food.
It's once per player, ever, tracked by a hidden advancement, so dying or
rejoining doesn't hand out another.

To give someone the kit again:

    docker exec dirt rcon-cli advancement revoke NAME only mclan:starter_chest

`max_format` is set far ahead, so new releases don't flag the pack as made
for an older version.
