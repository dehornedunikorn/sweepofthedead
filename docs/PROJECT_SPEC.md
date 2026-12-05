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
- Godot 4.x and GDScript.
- Shared gameplay core with platform-specific input/UI adaptation.
- Raster assets only (PNG/WebP); no SVG.
- No new bespoke art assets without user approval.
- Free tools and appropriately licensed assets preferred.

## Prototype milestone checklist
- [x] Isometric grid rendering and camera pan/zoom scaffold.
- [x] Static expedition map with tile classes and simple obstacles.
- [x] Player movement and action points.
- [x] Basic zombie pursuit and damage.
- [x] Adjacent combat and ammunition counter.
- [x] Loot pickup and inventory counters.
- [x] Directory-style destination selection.
- [x] Bunker resource values and passive consumption simulation.
- [x] JSON save/load implementation.
- [x] Keyboard, mouse and basic touch input paths.
- [ ] Pathfinding and tactical movement previews.
- [ ] Robust combat rules, zombie line-of-sight and stealth.
- [ ] Functional bunker equipment, repairs and upgrades.
- [ ] Procedural/location-specific maps and loot tables.
- [ ] UI polish, accessibility and balance.
- [ ] Automated/runtime tests and Android/PC exports.

## Acceptance standard
A milestone is not complete merely because code exists. It must be reviewed and, where possible, run in Godot and tested on target hardware. Never invent test results or completion percentages.
