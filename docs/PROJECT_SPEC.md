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
| Movement | Keyboard movement, BFS click-to-move and tile-by-tile bunker corridor movement |
| Controls | Keyboard, mouse and touch toolbar for navigation, stealth, combat, loot, end-turn and save/load |
| Zombie AI | Three threat archetypes with distinct detection, health, damage and movement speed; BFS pursuit around obstacles |
| Stealth | Crouch and noise-based detection threshold |
| Combat | Action points, line-of-sight ranged attacks, ammo, armored targets, stealth/noise and first aid |
| Loot/inventory | Destination-specific caches, scrap, medicine, food, water, ammunition and electronics |
| Save/load | JSON save and load in user data |
| Bunker | Walkable isometric floor plan, five machine/furniture stations with original raster sprites, subsystem condition/levels/descriptions, persistent repairable failure states, responsive 3×2 mobile management controls, repairs/upgrades, structural repair, air-filter/battery service, rest and food/water/sanitation/air/power/temperature simulation |
| Expedition loop | Main menu/tutorial, seven destinations, distinct layouts, resource objectives, optional scavenging, location-specific zombie-clear requirements, objective/ammunition caches plus two randomized supplemental caches, extraction and failure recovery |
| Release | Windows and Linux exports completed successfully; Android APK workflow is being validated; no physical device test, Steam release or Play Store release yet |

## Remaining work
- Complete visual pass: add character walk-cycle animations, more environmental/character sprites, combat impact feedback and final UI polish.
- Expand mission variety with location-specific combat-clear requirements; add more encounter variety and mission types.
- Expand machine-specific management panels, room construction and more detailed breakdown/failure events.
- Expand machine-specific management panels, room construction and more detailed breakdown/failure events.
- Add more location-specific layouts, deeper loot tables, mission objectives and progression.
- Finish robust UI for phone and desktop, accessibility, settings and balance.
- Complete Android APK export and test on a physical device; smoke-test desktop exports on target hardware; prepare a Steam upload package.

## Acceptance standard
A milestone is not complete merely because code exists. It must be reviewed and, where possible, run in Godot and tested on target hardware. Never invent test results or completion percentages.


## 2026-12-06 — Expedition scavenging expansion
- Each mission now includes two extra randomized supply caches in walkable map cells. Cache contents are rolled from resource categories and scaled modestly by destination danger.
- The mandatory objective cache and ammunition cache remain separate, so optional scavenging does not replace the core mission objective.


## Code structure update
- Supplemental cache generation is isolated in `scripts/loot_generator.gd` and covered by deterministic headless smoke assertions across all five danger levels.


- Combat scavenging: defeated zombies may leave ammunition, scrap or medicine at the death location; the drop table varies by zombie archetype and uses the shared loot generator.


- Survivor condition: starvation, dehydration, low air and severe cold now cause health loss during bunker time; health reaching zero triggers game over.


- Combat fallback: when ammunition is exhausted, the survivor can make a lower-noise melee attack against an adjacent zombie. Ranged attacks still require ammunition and line of sight.


- HUD adapts to narrow screens by splitting core status, bunker reserves and expedition inventory/objective across compact rows; desktop keeps a denser status line.


- Progression foundation: XP from looting, combat and extraction; level-ups increase maximum health and restore health. Level and XP persist in saves. Perks/skill choices remain to be implemented.


- Expedition objective quantities scale with destination danger and available primary-cache stock (one or two units), are enforced before extraction and persist in saves.


- Save schema version 6 stores survivor level, XP, maximum health and danger-scaled mission objective quantity. Earlier saves receive safe defaults.


- Code structure: bunker economy, subsystem wear/failure and environmental survival stress are isolated in `scripts/bunker_simulation.gd`.


- Code structure: zombie BFS pursuit is isolated in `scripts/zombie_ai.gd`; detection, archetype behavior and combat remain in the scene controller.


- Shared content catalogue and bunker room-position data are centralized in `scripts/game_data.gd`.


- Bunker crafting foundation: at the engineering station, two scrap parts produce three ammunition through a touch-accessible workbench action.


- Engineering workbench offers two touch-selected recipes: 2 scrap -> 3 ammunition; 3 scrap + 1 electronics -> 1 medical kit. Both are resource-gated and smoke-tested.


- Bunker telemetry: selected subsystem panels show live per-minute operating rates for food storage, water, power, air and sanitation, calculated from the same coefficients as the simulation.


- Tactical combat: ranged accuracy falls with distance, is modified by infected type and decreases when rubble provides partial cover. Missed shots consume ammunition and an action point. Zombie behavior values are centralized in a testable combat-rules module.


- Bunker presentation: the walkable floor now uses the existing raster atlas floor tile with subtle alternating tint, and machine stations display their room labels on the map.


- Failure flow: critical bunker conditions can trigger a dedicated game-over screen. Simulation pauses at failure; restart is available by touch or keyboard. Save schema 7 preserves the terminal state.

- The terminal failure screen blocks gameplay input and scales its panel/button to narrow phone viewports.

- Water treatment crafting: a filter module can be assembled in the water room for 2 scrap and 1 electronics, restoring 20 water and 15 subsystem condition while clearing a failure state.

- Bunker floor plan: five machine rooms are separated by walls and connected through deliberate corridor/door openings. Smoke tests verify every station is reachable from the starting point.

- Android export prerequisite: ETC2/ASTC texture import is explicitly enabled in project settings and checked by the Android build workflow.

- Environmental health damage uses a persisted fractional accumulator to avoid frame-rate-dependent rounding; save schema 8 initializes this field safely for older saves.

- Rendering validation rejects the known invalid TextServer font-size error in the headless smoke log; menu button labels use explicit positive font sizes.

- Survivor progression: each level-up grants a perk point. Players choose Scavenger (extra scrap from scrap caches), Quiet (reduced combat noise) or Medic (+10 first-aid healing per rank). Perks and unspent points persist in save schema 9.

- Quiet perk reduces movement and combat noise using a rank-scaled multiplier with a 35% minimum noise floor.


## 50% milestone status — 2026-12-06

The project has reached an estimated 50% of its intended full-game scope. The current build is a functional vertical slice rather than a release candidate.

Completed and CI-validated in the current revision:
- Main menu, expedition directory, seven mission destinations, objective-based scavenging, extraction and recovery
- Turn-based movement/combat, range and rubble-cover accuracy, stealth/noise, three zombie archetypes, melee fallback and zombie supply drops
- Five connected bunker rooms, live subsystem telemetry, resource simulation, machine failures, maintenance/upgrades and location-specific crafting
- Survivor health consequences, terminal bunker failure/restart, XP and selectable Scavenger/Quiet/Medic perks
- Save schema 9 with migration-safe defaults
- Godot 4.3 headless smoke tests, Windows/Linux exports and Android debug APK export

Still required before release:
- Physical-device and desktop playtesting, bug fixing and performance profiling
- Production-quality character animations, additional environment art, audio and music
- More mission types, location variety, narrative/progression depth and balance passes
- Settings/accessibility, Steam packaging and Play Store signing/release preparation

CI references: validation run 47633478076; desktop export run 47633478123; Android APK run 47633478075.
