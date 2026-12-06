# Project specification

## Product goal
A single-player zombie-apocalypse survival game. Development is handled by the assistant; the user should only need to install and play the finished build.

## Platforms
- Android: installable APK; AAB if store distribution is requested.
- PC: standalone export suitable for later Steam publication.

## Core pillars
### Bunker management
- Underground bunker in hybrid isometric presentation.
- Visible, walkable rooms and equipment; detailed management interfaces.
- Food, drinking water, electricity (solar + batteries), air filtration, water/sanitation and temperature.
- Equipment wear, failures, repairs and upgrades.

### Outside expeditions
- Isometric, turn-based tactical exploration inspired by classic isometric RPGs.
- Stealth, zombies, scavenging and combat.
- Destinations selected through an old Yellow Pages / telephone-directory style book.
- Example destinations: pharmacy, hardware store, grocery, mechanic, electronics shop, waterworks and gas station.
- Each destination has distinct loot and danger.

## Technical direction
- Godot 4.x, GDScript.
- Shared gameplay core with platform-specific input/UI adaptation.
- Raster art only (PNG/WebP); no SVG.
- No new bespoke art assets without user approval.
- Free tools and appropriately licensed assets preferred.

## Current prototype coverage
| System | Prototype implementation |
|---|---|
| Isometric rendering/camera | Textured isometric floor/wall tiles, sprite atlas, pan and zoom |
| Map and objects | Seven destination layouts, textured walls/rubble/loot/exit, location-specific caches |
| Movement | Keyboard movement and BFS click-to-move |
| Controls | Keyboard, mouse and touch toolbar for navigation, stealth, combat, loot, end-turn and save/load |
| Zombie AI | Three threat archetypes with distinct detection, health and damage; basic pursuit and attack |
| Stealth | Crouch and noise-based detection threshold |
| Combat | Action points, line-of-sight ranged attacks, ammo, armored targets and first aid |
| Loot/inventory | Destination-specific caches, scrap, medicine, food, water, ammunition and electronics |
| Save/load | JSON save and load in user data |
| Bunker | Walkable isometric floor plan, five machine/furniture stations with original raster sprites, room selection, subsystem condition/levels, repair and upgrade actions, food/water/sanitation/air/power/temperature simulation |
| Expedition loop | Main menu, tutorial entry, seven destinations, distinct obstacle layouts/cache positions, one-cache mission objective, extraction and failure recovery |
| Release | Windows/Linux/Android export presets and desktop CI pipeline added; no confirmed packaged release or device tests yet |

## Remaining work
- Complete visual pass: coherent lighting, animation, impact feedback, additional environment/character sprites and UI polish.
- Improve collision/path preview, cover and zombie navigation; add more tactical encounter variety.
- Expand machine-specific bunker interfaces, construction and more detailed repair/failure events.
- Add working water/sanitation, temperature, equipment failures, upgrades and room construction.
- Add more location-specific layouts, deeper loot tables, mission objectives and progression.
- Build robust UI for phone and desktop, accessibility and settings.
- Finish and verify Windows/Linux exports; configure Android SDK/JDK/signing and produce an APK; run target-device testing.

## Acceptance standard
A milestone is not complete merely because code exists. It must be reviewed and, where possible, run in Godot and tested on target hardware. Never invent test results or completion percentages.
