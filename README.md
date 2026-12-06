# Bunker Survival

A Godot 4 isometric zombie-apocalypse survival game for Android and PC.

## Current development state

The project includes a main menu, a walkable isometric bunker with six management actions and five machine stations, per-system condition/levels, resource simulation, machine repair/upgrades, structural repair, air-filter and battery service, and a short recovery rest. Food, water, power, air, sanitation, temperature and structural integrity are simulated; neglect and equipment wear can damage the bunker.

The expedition loop has seven destinations with distinct obstacle layouts, loot and location-specific objectives. It includes tactical turns, pathfinding, line-of-sight shooting, stealth/noise, three zombie threat archetypes, first aid, loot, extraction and mission failure/recovery. Save data preserves the map, bunker systems, expedition state and objective progress.

An original transparent PNG pixel-art atlas is integrated for the survivor, zombies, floor/wall tiles, loot crates, bunker machinery, furniture and props. The art direction uses a restrained, worn post-apocalyptic palette. This is a coherent first asset pass, not final production-quality animation or a finished art set.

## Run locally

Open the project folder in Godot 4.3 or later and run scenes/main.tscn.

## Controls

- Touch toolbar: switch between expedition, bunker and destination directory; crouch, attack, loot, end turn, save/load and use medicine
- WASD / arrow keys: move or select a destination
- Click/tap a map tile: move by pathfinding
- C: toggle crouch/stealth
- SPACE: attack the nearest visible zombie within range
- E: pick up adjacent loot
- H: use medicine
- 1 / 2 / 3: expedition / bunker / destination directory
- ENTER: start selected expedition; from title screen starts a new game
- R / U in bunker mode: repair / upgrade selected machine
- F / G / B in bunker mode: service air filter / batteries / repair bunker structure
- F5 / F9: save / load
- Mouse wheel: zoom; drag: pan

## Export targets

export_presets.cfg defines Windows Desktop, Linux and Android presets. Windows and Linux exports have completed successfully and are stored as a GitHub Actions artifact: https://github.com/dehornedunikorn/sweepofthedead/actions/runs/47621736994

The Android APK workflow is configured and undergoing toolchain/export validation. A successful APK artifact has not yet been confirmed.

## Current limitations

- No Steam release or Play Store release has been produced.
- No physical Android or PC playtest has been performed.
- Character walk-cycle animation, sound/music, deeper progression, settings/accessibility, balance and final visual polish remain unfinished.
- The current raster atlas is a first coherent pass; production art and animation still need work.
- The user should not be asked to install tools or edit code; development and validation are handled in the repository/CI where possible.

See docs/PROJECT_SPEC.md, docs/DEVLOG.md and docs/CONVERSATION_LOG.md.
