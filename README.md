# Bunker Survival

A Godot 4 isometric zombie-apocalypse survival game for Android and PC.

## Current development state
The project now has a main menu, a bunker tutorial entry, a walkable isometric bunker map with five interactive machine stations, resource and subsystem simulation, repair/upgrade actions, and an expedition loop with seven destinations. Expeditions include destination-specific map layouts and caches, stealth/noise, tactical turns, line-of-sight shooting, three zombie threat archetypes, first aid, loot objectives, extraction and recovery after a failed mission.

An original transparent PNG pixel-art atlas is integrated for the survivor, zombies, floor/wall tiles, loot crates, bunker machinery, furniture and props. The art direction is a restrained, worn post-apocalyptic palette. This is a first coherent asset pass, not final production-quality animation or a finished art set.

## Run locally
Open the project folder in Godot 4.3 or later and run scenes/main.tscn.

## Controls
- Touch toolbar: switch between expedition, bunker and destination directory; crouch, attack, loot, end turn, save, load and use medicine.
- WASD / arrow keys: move or select a destination
- Click/tap a map tile: move by pathfinding
- C: toggle crouch/stealth
- SPACE: attack the nearest visible zombie within range
- E: pick up adjacent loot
- H: use medicine
- 1 / 2 / 3: expedition / bunker / destination directory
- ENTER: start selected expedition; from title screen starts a new game
- R / U in bunker mode: repair / upgrade selected machine
- F / G in bunker mode: service air filter / batteries
- F5 / F9: save / load
- Mouse wheel: zoom; drag: pan

## Export targets
export_presets.cfg defines Windows Desktop, Linux and Android presets. GitHub Actions attempts Windows and Linux desktop exports and stores the resulting packages as workflow artifacts. Android export still requires a configured Android SDK/JDK and signing setup.

## Current limitations
- No APK/AAB or Steam release has been produced.
- Desktop export pipeline has been added but its first run still needs to finish successfully.
- No physical Android or PC playtest has been performed.
- Character animation, sound/music, deeper progression, settings/accessibility, balance and final visual polish remain unfinished.
- The user should not be asked to install tools or edit code; development and validation are handled in the repository/CI where possible.

See docs/PROJECT_SPEC.md, docs/DEVLOG.md and docs/CONVERSATION_LOG.md.
