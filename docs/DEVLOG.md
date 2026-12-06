# Development log

## 2026-12-05 — Repository repurposed
- Confirmed repository: dehornedunikorn/sweepofthedead.
- User explicitly authorized using this repository for the new bunker survival game and said its existing contents may be deleted.
- Replaced the current main tree with a clean Godot 4 project foundation. Previous commits remain in Git history; this is not destructive history rewriting.
- Added product specification, project rules, conversation log, Godot project configuration, first scene and a geometric isometric camera test field.

## 2026-12-05 — Systems prototype implementation
- Added a static isometric expedition map with floor, wall, rubble, loot and extraction tiles.
- Added BFS pathfinding for click/tap movement and keyboard movement, with two action points per player turn.
- Added basic zombies with proximity/noise detection, pursuit and adjacent damage.
- Added crouch stealth and noise accumulation; firing attracts attention more strongly than cautious movement.
- Added ammunition-based combat, loot pickup and inventory.
- Added a directory-style location selector with six destination types, danger levels and destination-specific supply caches.
- Added expedition start and extraction back to the bunker; carried food and water are deposited into bunker stock.
- Added bunker resource simulation, temperature response to power failure, structural repair, air-filter maintenance and battery service.
- Added JSON save/load for player, zombies, inventory, bunker stock, turn, selected destination and loot.
- Added keyboard, mouse and basic touch input paths, mouse-wheel zoom and drag pan.
- Added a GitHub Actions workflow intended to run Godot headless import and a short headless launch. No workflow run result has been observed yet.
- Fixed action-point exhaustion, no-ammunition action spending, map target bounds handling and extraction interaction edge cases.
- All visuals remain temporary geometric placeholders. No art assets have been added.

## Validation status
- GitHub writes were confirmed by fetching the committed files.
- Godot is not installed in the available execution environment, so GDScript parsing, runtime behavior, export and device testing remain unverified.
- The first prototype's implemented systems are roughly halfway through the intended prototype scope; this is not a claim that the full game is 50% complete.
- Next: obtain an actual Godot headless validation result, correct any parser/runtime issues, then deepen bunker interaction and expedition content.

## 2026-12-05 — Interactive bunker management milestone
- Replaced the static bunker schematic with five selectable isometric room zones: storage, waterworks, engineering/power, living/sanitation and air filtration.
- Added per-system condition and upgrade levels, room selection, repair and upgrade actions with scrap costs, and persistence of room/system state.
- Added ongoing wear to bunker systems and made solar output, water-treatment efficiency, air filtration and sanitation condition affect the bunker simulation.
- Added a sanitation reserve that degrades over time and contributes to structural deterioration when neglected.
- Added a Godot 4.3 headless CI workflow; an earlier commit's full import + short main-scene run passed. Newer commits are being checked separately.
- This remains a systems prototype: room zones are selectable but not yet physically walkable; the art is placeholder geometry, and no Android/PC export or device test exists.

## 2026-12-05 — Mobile controls and expedition variety
- Added a touch toolbar for switching between expedition, bunker and destination directory; crouch, attack, loot interaction, end-turn, save and load are now available through on-screen controls.
- Added a dedicated wait/end-turn action for tactical turns on touch devices.
- Added distinct obstacle layouts and cache positions for each destination instead of reusing one identical map arrangement.
- Added an electronics shop destination and an electronic salvage inventory resource, including save/load support.
- Godot 4.3 CI has passed the bunker-control layout and touch-toolbar commits. The newest location/content commits are queued or running and must be checked before calling the latest revision validated.

- Connected storage condition/level to food preservation and water-treatment condition/level to net water reserve change; each bunker subsystem now has a distinct economy effect.
- Added a touch-accessible expedition-start button to the directory screen, removing the need for a physical keyboard to launch a mission.

## Validation update
- The Godot 4.3 headless workflow for code commit `1e1ebb88b664e03a70392f6b9f47c9bd41e0537a` completed successfully: project import/script parsing and the short main-scene launch both passed.
- Subsequent commits up to the current main head `13945c2bde718713dda51c32b3e7c589a268144a` changed project documentation only; the validated game-code revision is unchanged.

 
## 2026-12-06 — Main menu, original art and expanded gameplay
- Added a compact original 256×256 transparent PNG atlas (16 hand-drawn pixel-art cells) and integrated it into the title screen, expedition actors, loot, tiles and bunker equipment.
- Replaced the selectable bunker-room diagram with an isometric walkable floor plan, room partitions, five placed machine/furniture sprites, player movement and room selection; added bunker-player position to save data.
- Replaced expedition placeholder actor/loot marks with sprite art and updated tile rendering; changed the touch toolbar to a responsive two-row layout.
- Added a title menu, new-game initialization and tutorial prompt.
- Added ranged line-of-sight shooting, first-aid use, a one-cache mission objective, expedition failure recovery and three zombie archetypes with distinct threat profiles.
- Added save versioning and backward migration for the earlier numeric game-mode values.
- Added Windows Desktop, Linux and Android export presets plus a Windows/Linux desktop export workflow. The first export run has not yet been confirmed.
- Godot 4.3 CI has passed the original art import, bunker-map code, responsive expedition HUD and mission objective commits. Latest combat/menu/save changes are still under CI validation.
- No APK/AAB, desktop release package, sound, full animation pass or device playtest exists yet.

 
## 2026-12-06 — Gameplay, art and release hardening
- Replaced the earlier corrupted indexed atlas with a verified RGBA PNG pixel-art atlas; the Godot 4.3 import workflow successfully imported it.
- Added crisp nearest-neighbor sprite rendering, idle character motion, shadowing, loot glows, ambient expedition light and room/equipment glows.
- Reworked the Yellow Pages destination screen with seven distinct icons and a responsive layout; added sprite icons to the touch toolbar.
- Converted bunker movement from instant relocation to tile-by-tile corridor movement. Five machine stations have individual condition/level, descriptions, repair and upgrade costs; level-three upgrades also require electronics.
- Added accessible bunker structure repair, air-filter and battery service that repair the corresponding system condition, and a short rest action that advances bunker time and restores health.
- Added destination-specific expedition objectives: pharmacy medicine, hardware/mechanic scrap, grocery food, waterworks/gas-station water and electronics-shop electronics. Extraction is blocked until the destination objective is collected.
- Improved zombie navigation with BFS around obstacles; runner zombies can move two tiles per turn.
- Versioned save data to preserve expedition tile state, objective progress, bunker room/system state, stealth/noise and player position; added migration for earlier saves.
- Expanded automated Godot smoke tests to cover new game, expedition start, objective-gated extraction, system upgrades, structural repair, filter/battery service and save/load. The latest Godot 4.3 validation run passed.
- Windows and Linux desktop export completed successfully. Artifact is available in GitHub Actions run 47621736994.
- Android export remains under investigation; earlier attempts exposed SDK/JDK/editor-settings configuration errors. No successful APK or physical-device test is claimed yet.
- Visuals are an original coherent pixel-art first pass with ambient effects, not final production-quality animation. Character walk cycles, audio, deeper progression, settings/accessibility, balance and device testing remain.


## 2026-12-06 — Equipment failures and mobile bunker controls
- Added persistent failed-state flags to all five bunker subsystems. A failure now changes the subsystem's actual output/efficiency rather than only displaying a warning.
- Power failure stops solar generation; water, air, sanitation and storage failures reduce their respective system performance. Sanitation failure accelerates structural deterioration.
- Repairing a failed machine now clears its failure state and restores condition. Older saves migrate with all systems marked operational unless saved otherwise.
- Added visible operational/failure labels to bunker stations.
- Reworked bunker action buttons into a responsive 3×2 layout so all six actions fit on narrow phone screens; touch hit-testing uses the same dynamic layout.
- Expanded smoke tests to cover failed power generation and machine repair. The result is pending the latest CI run.
- Investigated the Android export failure: the workflow wrote Godot editor settings to `editor_settings-4.3.tres`; corrected it to the Godot 4 settings filename `editor_settings-4.tres`. The next Android export run must confirm whether this resolves the configuration error.
- The latest confirmed Windows/Linux artifact is from run 47621736994 at commit e872d5fe. The newer commits have not yet produced a confirmed desktop artifact.
- No successful Android APK or physical-device test is claimed.


## 2026-12-06 — Expanded expedition scavenging
- Every expedition now generates two additional randomized supply caches in reachable floor cells, in addition to the destination objective cache and ammunition cache.
- Cache contents vary between scrap, medicine, food/water, ammunition and (at higher-risk destinations) electronics; high-risk locations have a small electronics chance and a danger-scaled scrap yield.
- Added a smoke-test assertion that a new mission contains all four expected loot containers.
- This increases the value of exploring the map beyond the mandatory mission objective. It is not yet a full procedural map or loot-table system.
- Godot validation is required before this change is treated as verified.


## 2026-12-06 — Loot system separation and verification
- Extracted randomized supplemental-cache drops into `scripts/loot_generator.gd`, separating loot probabilities from scene/input logic for independent balancing.
- Added deterministic smoke coverage across danger levels 1–5 and both supplemental-cache slots, checking non-empty results and supported inventory keys.
- The generator preserves danger-scaled electronics and scrap chances. Validation is pending for this commit.


## 2026-12-06 — Zombie scavenging drops
- Defeated zombies can now leave recoverable supplies at their death tile. Drop chance and contents vary by archetype; tougher armored zombies are more likely to leave scrap.
- Corpse drops use the same loot module as supplemental supply caches and can be collected through the existing interaction action.
- Added deterministic smoke coverage over all three zombie archetypes, validating every generated item against the supported inventory.
- Validation is pending for the newest commit.


## 2026-12-06 — Survivor condition linked to bunker failures
- Critical bunker conditions now affect the survivor directly: empty food, empty water, dangerously low air and severe cold each add health loss over elapsed bunker time.
- If health reaches zero during bunker simulation, the game enters its game-over state and records a clear failure message.
- Added a smoke test proving combined critical bunker conditions reduce survivor health.
- Validation is pending for this commit.


## 2026-12-06 — Ammunition-independent melee fallback
- When the survivor has no ammunition, an adjacent zombie can now be attacked in melee instead of making the player completely helpless.
- Melee requires adjacency, consumes an action point, deals the normal basic hit and creates less noise than a firearm shot. Ranged attacks retain their ammunition and noise costs.
- Added smoke coverage for melee damage and confirming that no ammunition is consumed.
- Validation is pending for this commit.


## 2026-12-06 — Compact mobile HUD
- Reworked the top status area for narrow screens: health/action points/noise, bunker reserves or expedition inventory/objective are split across readable compact rows instead of one overflowing line.
- Desktop retains the denser single-line status layout.
- Corrected the melee-action status text.
- Validation is pending for this revision.


## 2026-12-06 — Survivor progression foundation
- Added experience rewards for looting, defeating zombies and completing expeditions.
- Survivor levels increase at a rising 100 XP per current level; each level adds 5 maximum health and restores 10 health.
- Maximum health, level and remaining XP persist in save files; older saves default safely to level 1 and 100 maximum health.
- Added smoke assertions for progression persistence and level-up thresholds.
- This is a progression foundation; skill/perk selection and long-term balancing remain future work.


## 2026-12-06 — Danger-scaled expedition objectives
- Higher-danger destinations now require two units of their primary objective when the destination's main cache can supply them; lower-risk locations and low-stock caches retain a one-unit objective.
- Objective quantities are displayed in the mission HUD, enforced at extraction and persisted in saves. Older saves default to one unit.
- Added a smoke assertion for the higher-danger electronics-shop objective.


## 2026-12-06 — Progression parser correction
- Corrected unterminated level-up status strings found by the Godot smoke workflow after adding XP progression.
- Increased the save schema version to 6; progression and objective fields retain backward-compatible defaults when loading older saves.
- The next validation run must confirm the progression implementation and smoke assertions.


## 2026-12-06 — Bunker simulation modularization
- Moved resource consumption/production, temperature, structural deterioration, subsystem wear/failure and survivor environmental stress into `scripts/bunker_simulation.gd`.
- The main scene now delegates bunker time advancement to this isolated simulation module, keeping presentation/input logic separate from economy rules.
- Existing smoke tests continue to exercise the simulation through the scene wrapper; validation is pending.


## 2026-12-06 — Zombie navigation module
- Extracted grid-based BFS pursuit into `scripts/zombie_ai.gd`; the scene now delegates path selection while retaining zombie detection, archetype behavior and combat resolution.
- Added a deterministic pathfinding smoke case with a blocked direct route to verify the AI chooses a walkable alternative.
- Validation is pending for this revision.


## 2026-12-06 — Shared game data module
- Moved destination definitions, bunker room keys and machine station coordinates into `scripts/game_data.gd`.
- The main scene now reads shared immutable content data instead of embedding destination catalogues and room-position tables in the scene controller.
- Added a smoke assertion for the expected seven destinations and five bunker systems.
- Validation is pending for this revision.


## 2026-12-06 — Engineering workbench crafting
- Added a touch-accessible crafting action to the bunker machine panel.
- At the engineering/power station, two scrap parts can now be converted into three ammunition; crafting is blocked in other rooms or without sufficient materials.
- Added a smoke test for material consumption and ammunition output.
- This is the first crafting recipe; additional recipes and a fuller workbench interface remain future work.


## 2026-12-06 — Two-recipe touch crafting menu
- Expanded the engineering workbench into a touch-accessible recipe menu.
- Added a medical-kit recipe (3 scrap + 1 electronics) alongside ammunition crafting (2 scrap -> 3 rounds).
- Recipe selection is shown in a centered overlay and both recipes validate room and resource requirements before consuming materials.
- Smoke tests cover both recipes and their exact material/output changes.


## 2026-12-06 — Detailed bunker machine telemetry
- Added scripts/bunker_systems.gd to calculate live per-minute operating rates for storage, water treatment, power, air filtration and sanitation using the same coefficients as the bunker simulation.
- The selected machine panel now shows its functional description and current operating rate alongside condition, level and failure state.
- Expanded the management panel and moved its touch hitboxes to keep the six maintenance actions usable on narrow screens.
- Corrected the medical-crafting smoke setup: the preceding mission objective had intentionally left one medical item in inventory, which made the old exact-count assertion invalid. Added a check that medical crafting is blocked outside engineering.
- Validation is pending for this commit.


## 2026-12-06 — Tactical accuracy and cover
- Added a dedicated combat-rules module for ranged accuracy, zombie detection, damage and movement values.
- Firearm accuracy now falls with distance, varies by infected archetype and is reduced by rubble between shooter and target. Missed shots still consume ammunition, an action point and create noise.
- Zombie detection range, attack damage and runner movement now use the shared rules module rather than inline nested expressions.
- Added deterministic smoke checks for range falloff, rubble cover and archetype behavior.
- Validation is pending for this commit.


## 2026-12-06 — Bunker floor art pass
- Replaced the bunker room's flat polygon floor diamonds with the existing raster floor tile from the sprite atlas, retaining alternating tint for depth and readability.
- Added room labels under each machine station so the walkable bunker map communicates the purpose of each location without opening its detail panel.
- No new custom assets were introduced; existing raster atlas art is reused.
- Validation is pending for this commit.


## 2026-12-06 — Complete bunker game-over flow
- Bunker environmental collapse now has a visible full-screen failure state with a restart action; keyboard Enter and touch restart are both supported.
- Simulation and movement stop after game over instead of continuing to process bunker time in the background.
- New Game clears the terminal state, while save schema 7 persists it and older saves default to an active game.
- Added smoke assertions for game-over persistence and reset behavior.
- Validation is pending for this commit.


## 2026-12-06 — Game-over input hardening
- Restricted all keyboard and pointer input while the bunker failure screen is active; only Enter or the restart button can begin a new run.
- Made the failure panel and restart button responsive to narrow phone widths instead of assuming a desktop-sized viewport.
- Validation is pending for this commit.


## 2026-12-06 — Water-treatment crafting recipe
- Expanded the bunker workbench menu with a water-filter module recipe available at the water-treatment station.
- The recipe consumes 2 scrap and 1 electronics, restores 20 bunker water, repairs water-treatment condition by 15 points and clears a failed state.
- Added smoke coverage for exact resource consumption, water/system recovery and blocking the recipe outside the water room.
- Validation is pending for this commit.

- Follow-up smoke-test cleanup: declared the bunker state dictionary before the new water-filter recipe test so the shared fixture remains in scope for the later repair/survival tests.

- Corrected the water-filter smoke fixture declaration after the first scope edit did not match the file's indentation; the dictionary is now declared at the recipe test and reused later.


## 2026-12-06 — Distinct bunker rooms and corridor network
- Reworked the bunker floor plan into five more clearly separated machine/utility rooms with connected corridors and door gaps.
- Added partitions between storage, water treatment and power rooms, plus separate lower sanitation and air-filter rooms.
- Added a smoke test that checks all five machine stations are reachable from the starting position through the generated bunker layout.
- Validation is pending for this commit.


## 2026-12-06 — Android export configuration root cause
- Diagnosed the blank Android preset configuration failure: Godot 4.3 headless Android export requires ETC2/ASTC texture import to be enabled; the project had no such setting.
- Enabled rendering/textures/vram_compression/import_etc2_astc in project.godot and added a workflow guard so future changes cannot silently remove it.
- Corrected the power telemetry calculation to use the exact unclamped subsystem condition ratio used by the simulation.
- Android export must be considered fixed only after the next APK workflow completes successfully.


## 2026-12-06 — Fixed frame-rate-dependent bunker damage
- Found a critical simulation defect: rounding fractional environmental damage up on every frame would drain health far too quickly at normal frame rates.
- Replaced per-call ceiling damage with a persistent fractional damage accumulator stored in the bunker state. Health now decreases only when accumulated damage reaches a whole point.
- Added the accumulator to new-game defaults and save schema 8; older saves receive a zero default.
- Strengthened the smoke test to simulate 60 one-second updates and assert that damage remains proportional instead of losing one health point per update.
- Validation is pending for this commit.

- Follow-up save-state correction: initialized the fractional environmental damage accumulator in the controller's default bunker dictionary as well as the New Game reset dictionary, ensuring older saves and fresh sessions both start from zero.

- Test robustness: bunker connectivity checks now reset the typed movement path through the map builder rather than assigning an untyped array to a typed GDScript property.
- Telemetry consistency: water-balance figures now apply the simulation's minimum efficiency floor to both filtration loss and water recovery.


## 2026-12-06 — Removed invalid menu font sizes
- Smoke logs exposed two menu button draw calls passing -1 as the font size, which produced Godot TextServer errors despite the gameplay assertions passing.
- Set both menu button labels to an explicit 18 px font size and added a CI guard to fail if the invalid-size TextServer error reappears.
- Validation is pending for this commit.

- Follow-up rendering fix: the initial font-size edit corrected the New Game label but left the Continue label unchanged because the text replacement only affected the first match. Corrected the remaining call; the CI guard now checks both.


## 2026-12-06 — Selectable survivor perks
- Every level-up now awards a perk point and pauses normal input until the player chooses one of three touch/keyboard-selectable traits.
- Scavenger adds scrap when looting scrap caches; Quiet reduces firearm/melee noise; Medic increases first-aid healing by 10 per rank.
- Added a responsive perk-selection overlay and 1/2/3 keyboard shortcuts. Multiple level-ups queue multiple choices.
- Save schema 9 stores selected perks and pending perk points; old saves initialize all perks at zero.
- Smoke tests cover perk-point award, selection, medic healing, scavenger loot bonus, save/load and new-game reset.
- Validation is pending for this commit.

- Perk regression isolation: the scavenger loot test now clears other adjacent loot tiles and replaces the loot dictionary with a single controlled scrap cache, so the assertion cannot depend on the earlier expedition's random map.


## 2026-12-06 — Quiet perk applies to movement and combat
- Expanded the Quiet perk so it reduces both movement noise and firearm/melee noise, not only shots.
- Centralized the rank-to-noise multiplier in CombatRules with a 35% minimum noise floor to avoid making the survivor completely silent at high ranks.
- Added deterministic smoke coverage for scaling and the minimum floor.
- Validation and fresh desktop/Android exports are pending for this code update.

- Follow-up: applied the Quiet multiplier to the direct one-step movement path as well as the multi-tile pathfinding movement, keeping both control methods consistent.


## 2026-12-06 — 50% development milestone reached
- Core vertical slice now links the expedition loop, objective-based scavenging, tactical combat with range/cover accuracy, zombie archetypes and drops, bunker resource management, five walkable machine rooms, maintenance/crafting, survivor health failure and save/load.
- Added selectable survivor perks: Scavenger, Quiet and Medic, with touch and keyboard choice, gameplay effects and save persistence.
- Godot 4.3 headless validation and gameplay smoke tests passed on commit f6b1ea2. The smoke log includes all current system checks and no invalid TextServer font-size errors.
- Windows and Linux desktop exports completed successfully (run 47633478123). Android debug APK export completed successfully (run 47633478075). Artifacts were uploaded by GitHub Actions.
- Estimated total project completion: 50%. This is a development-scope estimate, not a claim that the game is release-ready.
- Remaining major work: physical Android/PC playtesting, production art and animation, sound/music, expanded mission/location content, balancing, accessibility/settings, Steam packaging and store-release preparation.


## 2026-12-06 — Location-specific combat objectives
- Added location-specific kill requirements to the gas station (two infected) and electronics shop (one infected), on top of each destination's resource recovery objective.
- Confirmed kills are tracked independently from zombie presence and persist through save/load (save schema 10).
- Extraction is now blocked until both the required resource quantity and the required number of infected are secured.
- Added compact and desktop HUD progress for combat objectives, plus smoke coverage for blocked and successful extraction.
- Godot validation and fresh exports are pending.

- CI caught two implementation typos in the first mission-objective commit (a malformed message string and a duplicate smoke-test variable). Both have been corrected before considering the feature validated.


- Validation follow-up: the prior correction left a literal line break inside a GDScript string at `scripts/main.gd:1013`. Replaced it with a valid single-line message; rerunning parse, smoke tests and exports.


- Added a regression smoke test that saves and reloads an in-progress gas-station mission, verifying both partial zombie-clear progress and the resource objective survive the round trip.

- Fixed the previous automated edit's joined GDScript statements: level-up message and noise increment are now separate lines. Previous validation failure traced to this exact formatting error.

- Bunker maintenance feedback: selected equipment now distinguishes operational, maintenance-due, critical-maintenance and failed states by condition; the status is color-coded in the management panel. Added deterministic smoke coverage for all four states.
