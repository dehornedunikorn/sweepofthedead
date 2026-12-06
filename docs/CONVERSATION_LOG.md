# Conversation and decision log

This file records project-relevant user decisions and assistant commitments so future sessions can resume without reconstructing the discussion. Entries are chronological; summaries preserve intent rather than verbatim chat.

## 2026-12-05 — Project direction and working rules

### User decisions
- The game is a zombie-apocalypse survival game with two connected pillars:
  - Bunker maintenance/management: food, drinking water, electricity from solar panels and batteries, air filtration, water and sanitation, temperature, breakdowns, repairs and upgrades.
  - Outside expeditions: isometric, turn-based tactical exploration/combat, stealth, zombies, scavenging and gathering resources/parts.
- The outside destination selector should resemble an old Yellow Pages / telephone directory. Potential destinations include a pharmacy, hardware store, grocery, mechanic, electronics store, waterworks and gas station. Destinations have different danger and loot.
- The bunker should use a hybrid isometric presentation: visible, walkable rooms and equipment, with detailed management interfaces for rooms/machines.
- Final delivery targets are Android APK and a PC game prepared for Steam.
- Assistant handles development; user does not want to program or edit files and wants to play only after the game is finished.
- User explicitly authorized repurposing dehornedunikorn/sweepofthedead and said its existing contents may be deleted.
- User requested that project conversations be logged in the repository for later review.

### Working rules
- Realism only. No unnecessary reassurance, flattery or emotional padding.
- Do not claim code is finished, tested, playable or exported unless that has actually happened.
- Keep progress reporting factual and, when requested, split by module.
- Prefer free tools and assets.
- Raster assets only (PNG/WebP); no SVG.
- Do not introduce custom/bespoke art assets without user approval.
- User is a beginner and should not be given coding chores.
- Godot 4 is the intended engine. The user's computer previously had an IT/admin permission issue installing Godot; avoid requiring the user to handle setup.
- Previous repository prototype was a different 10×10 survival-puzzle game. User approved replacing its current contents for this new game.

### Assistant commitments
- Develop the game end-to-end as far as connected tools and build/test environment allow.
- Keep conversation and development logs updated.
- Work toward Android APK and PC/Steam-ready exports.
- Preserve honesty about environment limitations, testing and store-publishing steps.

## 2026-12-05 — Initial implementation
- Repository converted to a Godot 4 project skeleton.
- Added project specification, scene, script and first geometric isometric test field.
- This was only a technical starting point, not a playable game.

## 2026-12-05 — User instruction to reach 50%
- User requested that development continue until the project reaches 50%.
- The implementation target for this work session was a substantial first systems prototype, with honest separation between prototype completion and full-game completion.

## 2026-12-05 — Systems prototype implementation
- Added isometric map, BFS movement, action points, basic zombie detection/pursuit/attacks, crouch stealth, ammunition combat, loot/inventory, destination-specific supply caches, directory selection, bunker resources and maintenance, extraction and JSON save/load.
- Added a headless Godot validation workflow, but no workflow result has yet been confirmed.
- The code has been committed and fetched back from GitHub. It has not been run in Godot. Do not call it verified or release-ready.

 
## 2026-12-05 — User instruction to reach 70%
- User requested continued development to 70%, referring to the first substantial prototype milestone rather than the finished commercial game.
- Added five selectable bunker room zones and per-system condition, wear, repair, upgrade and save/load state.
- Added sanitation reserve simulation and linked system condition/levels to selected resource efficiencies.
- CI on commit ee93e2974df1e42c6cfa93b7d1047204a8b84204 passed Godot 4.3 project import/script parse and a short headless main-scene launch. Later commits have their own pending validation runs at the time of this log update.

- Continued the 70% milestone work with touch-first navigation/action controls, end-turn on mobile, seven destination types including an electronics shop, location-specific map obstacles/cache positions, and electronic salvage.
- Latest implementation commits are in GitHub; the newest Godot CI run is pending at the time of this log update.
- Added a touch-accessible "Expedicio inditasa" button to the Yellow Pages directory, so mission launch does not require a physical keyboard. Storage and water-treatment system condition/upgrade level now directly affect food and water economy.

 
## 2026-12-06 — User requested completion with graphics quality as a priority
- User instructed to finish the game while paying particular attention to graphic quality.
- Added an original raster pixel-art atlas and integrated sprites into the game rather than delivering standalone concept art.
- Converted the bunker into a walkable isometric floor plan with five equipment stations.
- Added title menu/tutorial entry, responsive touch toolbar, ranged line-of-sight combat, first aid, a loot objective, recovery on expedition failure and three zombie archetypes.
- Added desktop and Android export presets and a desktop CI export pipeline. These are build configurations, not evidence that a release package has been generated.
- Continue prioritizing coherent art direction and tested gameplay; do not call the commercial game finished until all required systems, exports and device tests are complete.

 
## 2026-12-06 — Continued completion work
- Added location-specific objective requirements rather than allowing extraction after any generic loot crate.
- Added BFS zombie navigation and faster runner behavior.
- Added a bunker structure repair action accessible by touch and keyboard (B), and made filter/battery service restore both reserves and machine condition.
- Added smoke-test coverage for these maintenance actions; Godot 4.3 CI passed the current test suite.
- Desktop export artifact is available from workflow run 47621736994. Android export has not yet succeeded; current CI attempts are being corrected, and no APK/device test is claimed.
- The atlas is original raster pixel art; nearest-neighbor filtering, ambient light, shadows, loot glow, directory icons and toolbar icons are integrated. It remains a first production-art pass, not finished animation.


## 2026-12-06 — User requested continuation after progress review
- Rechecked the latest repository state and Actions results before continuing.
- Confirmed Godot 4.3 headless import, script parsing, gameplay smoke tests and brief main-scene launch succeeded on commit 4e529d871a4c7be035dc51dbd78b1f51855b0f7e.
- Confirmed Windows/Linux export artifact exists from run 47621736994; confirmed Android export was still failing at the export step.
- Added persistent machine failure states with real gameplay consequences, repair recovery, visual status labels, and responsive bunker action buttons.
- Extended smoke tests for failed power generation and machine repair. Latest validation result pending.
- Corrected Android workflow's editor settings filename; export result pending.


## 2026-12-06 — User instruction to continue through 50%
- User explicitly instructed the assistant not to stop until the full game reaches 50% completion.
- Development continues in the repository toward that milestone; interim status updates are not a stopping condition.
- Added two optional randomized scavenging caches per expedition, preserving the destination objective cache and ammunition cache. The implementation and smoke-test assertion were committed for CI verification.

- Follow-up implementation: added two randomized optional supply caches to every expedition, then extracted the drop table into a dedicated script and added deterministic loot-table smoke coverage. These changes are committed for CI verification.

- Additional gameplay iteration: defeated zombies can now leave recoverable ammunition, scrap or medicine, with drop chances differentiated by zombie archetype. Added smoke coverage for the drop table.

- Added a direct survival consequence to bunker management: food/water depletion, unsafe air and severe cold now drain survivor health, and zero health triggers game over. Added a smoke test for critical bunker conditions.

- Added a melee fallback for adjacent zombies when ammunition is exhausted. It consumes an action point, deals damage without ammunition and creates less noise than firing. Added a smoke test.

- Added a responsive compact HUD for narrow phone screens, separating core status from bunker resources or expedition inventory/objectives. Desktop status layout remains denser.

- Added the first survivor progression layer: XP from loot, kills and extraction; level-ups increase maximum health and restore health. Progression persists in saves and has smoke coverage.

- Added danger-scaled mission objective quantities: selected higher-risk locations require two units where their main cache supports it; objective count is displayed, enforced and saved. Added smoke coverage.

- CI exposed an unterminated string in the new level-up messages. Corrected the affected messages and advanced the save schema to version 6 with backward-compatible defaults; rerunning validation.

- Modularized bunker simulation into a dedicated script, separating resource economy, system degradation/failures and environmental health effects from scene/input code.

- Extracted zombie grid navigation into a dedicated module and added a smoke test for pathfinding around an obstacle.

- Extracted the seven destination definitions and five bunker room keys/positions into a shared game-data module, with a smoke assertion for the catalogue size.

- Added the first bunker crafting recipe: two scrap parts become three ammunition at the engineering station. The workbench action is touch-accessible and smoke-tested.

- Expanded the bunker workbench to a touch recipe menu with ammunition and medical-kit crafting. Both recipes enforce engineering-room access and exact material costs; smoke tests cover both.

- Continued toward 50%: fixed the stale-inventory medical-crafting test setup, added a regression check for crafting outside engineering, and implemented a separate bunker telemetry module. Selected machine panels now display system descriptions and live operating rates for all five subsystems.

- Tactical combat expansion: firearm hit probability now depends on distance, enemy archetype and rubble cover. A miss consumes ammo/AP and produces noise. Detection, enemy damage and movement values were extracted into a dedicated combat-rules module with smoke coverage.

- Visual pass: replaced flat polygon bunker floor tiles with the existing raster floor artwork from the atlas and added visible room labels beneath machine stations. No new custom art assets were created.

- Fixed the bunker failure lifecycle: game over now displays a restart screen, pauses further simulation, supports touch/keyboard restart and persists in save schema 7. Smoke coverage verifies save/load and new-game reset.

- Hardened the game-over state: gameplay inputs are blocked until restart, and the failure panel/button adapt to narrow mobile viewports.

- Added a third bunker workbench recipe: a water-filter module built at the water-treatment station for 2 scrap + 1 electronics. It restores 20 water, repairs 15 condition and clears a failed water system; smoke tests cover costs and room restrictions.

- Adjusted the smoke-test fixture scope after adding the water-filter recipe; the same bunker-state dictionary is reused for subsequent maintenance and survival assertions.

- Finalized the water-filter smoke fixture declaration so the shared bunker-state dictionary is declared at first use and remains available to later assertions.

- Expanded the bunker map into five distinct machine rooms with connecting corridors and doorway gaps. Added a smoke test proving every station is reachable from the starting position.

- Diagnosed the Android export's blank configuration error: Godot 4.3 requires ETC2/ASTC texture import for Android. Enabled the project setting and added a CI guard. Also aligned power telemetry with the simulation's exact condition formula. APK success remains pending until CI confirms it.

- Critical balance fix: environmental health loss no longer rounds up every simulation call. Fractional damage accumulates in the saved bunker state, and a 60-step smoke test checks that the rate remains proportional. Save schema advanced to 8.

- Completed the fractional-damage save-state migration by initializing the accumulator in the default bunker dictionary and adding a smoke assertion that New Game resets it.

- Hardened bunker connectivity smoke setup to reset typed paths through the bunker map builder, and aligned the water telemetry's minimum efficiency floor with the actual simulation.

- Fixed two menu draw calls that passed -1 as a font size, producing TextServer errors in headless runs. Added a CI assertion to prevent recurrence.

- Corrected the remaining Continue button font-size call; the prior patch had only changed the first matching menu label. Both title-menu buttons now pass explicit positive sizes.

- Added selectable survivor perks: one point per level-up, with touch and keyboard selection. Scavenger increases scrap from scrap caches, Quiet reduces combat noise, and Medic improves healing. Save schema 9 persists perks and pending points; smoke tests cover selection/effects/save reset.

- Made the scavenger perk smoke test deterministic by clearing nearby old loot and using a single controlled scrap cache before interaction.

- Expanded Quiet perk to reduce both movement and firearm/melee noise; centralized its rank scaling with a 35% floor and added smoke assertions.

- Applied the Quiet perk's movement-noise multiplier to both direct movement and pathfinding movement so control method does not change the perk effect.


## 2026-12-06 — 50% milestone confirmed
- User asked development to continue without stopping until the game reached 50% completion.
- Implemented and smoke-tested selectable Scavenger, Quiet and Medic perks, including level-up point selection, touch/keyboard input, gameplay effects and save persistence.
- Quiet now reduces movement and combat noise with a minimum-noise floor; Scavenger adds scrap from scrap caches; Medic increases first-aid healing.
- Latest headless validation passed on commit f6b1ea2. Windows/Linux desktop exports and Android debug APK exports also completed successfully; see Actions runs 47633478123, 47633478075 and validation run 47633478076.
- Overall estimated completion is now 50%. This is not a release-ready claim: physical device tests, production art/animation, audio, deeper content, balancing and store packaging remain outstanding.


## 2026-12-06 — Continued development beyond 50%
- Added a second objective dimension for selected destinations: recover the target supplies and eliminate a specified number of infected before extraction.
- Gas station requires two kills; electronics shop requires one. Other destinations retain resource-only objectives.
- Kill progress is stored in save schema 10 and shown in the expedition HUD. Extraction checks both conditions.
- Automated smoke tests cover destination requirements and extraction gating; validation pending.

- Follow-up CI fix: corrected a malformed GDScript message line and renamed a duplicate local variable in the smoke test. The original feature commit failed parsing; this correction is being revalidated.


- 2026-12-06 follow-up: CI isolated a remaining malformed string at `scripts/main.gd:1013`; corrected it and restarted validation. The Android and desktop export workflows for the same commit had succeeded, but the smoke-test validation had not.


- Added explicit save/load coverage for partial mission kill progress and the active resource objective; this guards the new mission state against regressions.

- 2026-12-06: traced the failed smoke run to two statements accidentally joined on one line during the earlier fix; corrected before continuing content work.

- 2026-12-06: expanded bunker equipment feedback with explicit maintenance warning thresholds and regression tests; status is visible in the selected system panel.
