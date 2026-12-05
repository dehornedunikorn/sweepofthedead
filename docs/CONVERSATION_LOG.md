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
- User explicitly authorized repurposing `dehornedunikorn/sweepofthedead` and said its existing contents may be deleted.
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

## 2026-12-05 — User instruction
- User asked to develop the project to 50%.
- Assistant interpreted this as a request to implement a substantial playable systems prototype, not to label an unverified project as 50% complete.

## 2026-12-05 — Gameplay prototype implementation
- Implemented an isometric expedition map, basic player movement/action points, simple zombie turns and melee-range shooting, loot pickup/inventory, destination directory, bunker resource simulation, and JSON save/load.
- Added touch/mouse controls and keyboard shortcuts.
- Current code is still unverified in the Godot runtime.