# Runs once per player, ever: the hidden advancement mclan:starter_chest is
# granted on their first tick in the world, and this is its reward.
loot give @s loot minecraft:chests/spawn_bonus_chest
tellraw @s {"text":"Welcome to dirt.lan! Your starter chest is in your inventory.","color":"green"}
