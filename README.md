# Bunker Survival

Godot 4 isometric zombie-apocalypse survival game targeting Android and PC (Steam).

## Current status
A first systems prototype is committed. It contains an isometric expedition map, keyboard/mouse/basic touch input, click-to-move pathfinding, action points, basic zombie pursuit and perception, stealth/noise, ammunition-based combat, destination-specific loot, inventory, an old-directory destination selector, a bunker resource model with basic maintenance actions, expedition extraction, and JSON save/load.

**Important:** this is not yet a release build. The project has not yet been executed in the Godot editor or tested on Android/PC. The visuals are temporary geometric placeholders. No APK, AAB, or Steam build exists.

## Run
Open this folder in Godot 4.x and run scenes/main.tscn.

## Controls
- WASD / arrow keys: move or select a destination
- Click/tap a map tile: pathfind and move up to the remaining action points
- C: toggle crouch/stealth
- SPACE: attack an adjacent zombie
- E: pick up adjacent loot
- 1 / 2 / 3: expedition / bunker / destination directory
- ENTER: start the selected expedition
- R / F / G in bunker mode: repair / service air filter / service batteries
- F5 / F9: save / load
- Mouse wheel: zoom; drag: pan

## Development rules
- Be realistic: never report unimplemented or untested work as complete.
- The user does not perform development tasks; deliver a finished game for them to play.
- Keep a durable conversation and decision log in docs/CONVERSATION_LOG.md.
- Use raster assets only (PNG/WebP); no SVG. Do not introduce new bespoke art assets without approval.
- Prefer free tools and assets.
- Android APK and Steam-ready PC build are final targets.

See docs/PROJECT_SPEC.md, docs/DEVLOG.md, and docs/CONVERSATION_LOG.md.
