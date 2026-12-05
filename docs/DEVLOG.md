# Development log

## 2026-12-05 — Repository repurposed
- Confirmed repository: `dehornedunikorn/sweepofthedead`.
- User explicitly authorized using this repository for the new bunker survival game and said its existing contents may be deleted.
- Replaced the current `main` tree with a clean Godot 4 project foundation. Previous commits remain in Git history; this is not destructive history rewriting.
- Added product specification, project rules, conversation log, Godot project configuration, first scene and a geometric isometric camera test field.
- Initial renderer was not run in Godot.

## 2026-12-05 — First gameplay prototype pass
- Replaced the static grid with a fixed isometric expedition map containing walls, rubble, loot and an exit marker.
- Added player movement by keyboard and adjacent-cell tap/click, action points and turn advancement.
- Added basic zombies that approach the player and damage them when adjacent.
- Added ammunition-based adjacent combat, loot pickup and inventory counters.
- Added an old-directory-style location selection screen with six destination types and danger levels.
- Added a bunker schematic and simulated food, water, power, air and integrity values.
- Added JSON save/load through Godot user data.
- Added mouse/touch pan and mouse-wheel zoom.
- This remains a systems prototype using placeholder geometry. It has not been run in Godot, exported or tested on a physical device. No APK/PC build exists yet.
- Known limitations: no pathfinding, no proper turn-order UI, no balancing, no real bunker interactions/upgrades, no persistent destination-specific map generation, and no asset art.
