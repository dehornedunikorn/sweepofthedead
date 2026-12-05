# Project specification

## Product goal
A single-player zombie-apocalypse survival game. The developer handles implementation; the user should only need to install and play the finished build.

## Platforms
1. Android: installable APK; AAB only if/when store distribution is requested.
2. PC: standalone export suitable for later Steam publication.

## Core pillars
### 1. Bunker management
- Underground bunker shown in a hybrid isometric view.
- Walkable rooms and visible equipment.
- Detailed management panels for machines and rooms.
- Resources and systems: food, drinking water, electricity (solar panels + batteries), air filtration, water/sanitation, temperature.
- Equipment wear, failures, repairs and upgrades.

### 2. Outside expeditions
- Isometric, turn-based tactical exploration inspired by the readability and pacing of classic isometric RPGs.
- Stealth, zombies, scavenging and combat.
- Locations selected through an old Yellow Pages / telephone-directory style book.
- Example locations: pharmacy, hardware store, grocery, mechanic, electronics shop, waterworks and gas station.
- Each location has distinct loot and danger.

## Technical direction
- Godot 4.x, GDScript.
- Shared gameplay core with platform-specific input/UI adaptation.
- Raster art only (PNG/WebP). No SVG.
- No new bespoke art assets without user approval.
- Free tools and appropriately licensed assets preferred.

## Milestones
1. Isometric renderer, camera and input foundation.
2. Tile/map and object system.
3. Character movement, pathfinding and collision.
4. Android touch and PC mouse/keyboard controls.
5. Zombie perception and AI.
6. Turn-based tactical combat.
7. Interactions, loot and inventory.
8. Save/load.
9. Bunker management simulation.
10. Expeditions and bunker transition.
11. UI, accessibility, balancing and optimization.
12. Android and PC exports; device testing and Steam preparation.

## Acceptance standard
A milestone is not complete merely because code exists. It must be reviewed and, where possible, run in Godot and tested on target hardware. Never invent test results or completion percentages.
