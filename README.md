# Bunker Survival

A Godot 4 isometric zombie-apocalypse survival game for Android and PC.

## Current development state

The project includes a main menu, a walkable isometric bunker with five separated utility rooms and connected corridors, per-system telemetry/condition/levels, explicit operational/maintenance/critical/failure warnings, resource simulation, equipment failure, machine repair/upgrades, structural repair, air-filter and battery service, a water-filter crafting recipe and recovery rest. Food, water, power, air, sanitation, temperature, structural integrity and survivor health are simulated; neglect and equipment wear can trigger a game-over state.

The expedition loop has seven destinations with distinct obstacle layouts, loot and location-specific objectives; the gas station and electronics shop additionally require clearing infected before extraction. It includes tactical turns, pathfinding, distance- and cover-based shooting accuracy, melee fallback, stealth/noise, three zombie threat archetypes, zombie loot drops, first aid, extraction and mission failure/recovery. Survivor level-ups grant selectable Scavenger, Quiet and Medic perks. Save data preserves the map, bunker systems, expedition state, objective progress and perk choices.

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
- 1 / 2 / 3 when a perk choice appears: choose Scavenger / Quiet / Medic
- R / U in bunker mode: repair / upgrade selected machine
- F / G / B in bunker mode: service air filter / batteries / repair bunker structure
- F5 / F9: save / load
- Mouse wheel: zoom; drag: pan

## Export targets

export_presets.cfg defines Windows Desktop, Linux and Android presets. The current main-branch revision has successful CI exports for all three targets:
- Android debug APK artifact: https://github.com/dehornedunikorn/sweepofthedead/actions/runs/47633478075
- Windows and Linux desktop artifacts: https://github.com/dehornedunikorn/sweepofthedead/actions/runs/47633478123
- Godot headless validation and gameplay smoke tests: https://github.com/dehornedunikorn/sweepofthedead/actions/runs/47633478076

The Android artifact is a debug build, not a Play Store release. Desktop exports are build artifacts, not a Steam release package.

## Current limitations

- No Steam release or Play Store release has been produced; current artifacts are CI builds.
- No physical Android or PC playtest has been performed.
- Character walk-cycle animation, sound/music, more locations and mission types, settings/accessibility, balance and final visual polish remain unfinished.
- The current raster atlas is a first coherent pass; production art and animation still need work.
- The user should not be asked to install tools or edit code; development and validation are handled in the repository/CI where possible.

See docs/PROJECT_SPEC.md, docs/DEVLOG.md and docs/CONVERSATION_LOG.md.
