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
| Isometric rendering/camera | Basic tile rendering, pan and zoom |
| Map and objects | Static tile map, walls, rubble, loot and exit |
| Movement | Keyboard movement and BFS click-to-move |
| Controls | Keyboard, mouse and touch toolbar for navigation, stealth, combat, loot, end-turn and save/load |
| Zombie AI | Basic detection, pursuit and attack |
| Stealth | Crouch and noise-based detection threshold |
| Combat | Action points and one-shot ammo-based attacks |
| Loot/inventory | Destination-specific caches, scrap, medicine, food, water, ammunition and electronics |
| Save/load | JSON save and load in user data |
| Bunker | Selectable isometric room zones, system condition/levels, repair and upgrade actions, resource simulation with distinct storage, water, sanitation, air and power efficiency |
| Expedition loop | Seven destination types, distinct obstacle layouts/cache positions, touch-accessible directory launch and extraction |
| Release | Not started; no exports or device tests |

## Remaining work
- Validate and fix the project in a real Godot 4 runtime.
- Replace temporary geometry with approved, licensed raster art.
- Improve animation, collision, path preview and tactical map readability.
- Add line-of-sight, cover, varied zombie types, combat feedback and balancing.
- Convert selectable bunker room zones into genuinely walkable isometric rooms with clickable machines and detailed per-machine interfaces.
- Add working water/sanitation, temperature, equipment failures, upgrades and room construction.
- Add more location-specific layouts, deeper loot tables, mission objectives and progression.
- Build robust UI for phone and desktop, accessibility and settings.
- Implement Android and PC export presets, test builds and device testing.

## Acceptance standard
A milestone is not complete merely because code exists. It must be reviewed and, where possible, run in Godot and tested on target hardware. Never invent test results or completion percentages.
