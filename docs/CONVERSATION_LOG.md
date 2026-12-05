# Conversation and decision log

This file records project-relevant user decisions and assistant commitments so future sessions can resume without reconstructing the discussion. Entries are chronological; summaries preserve intent rather than verbatim chat.

## 2026-12-05 — Project direction and working rules

### User decisions
- The game is a zombie-apocalypse survival game with two connected pillars:
  - Bunker maintenance/management: food, drinking water, electricity from solar panels and batteries, air filtration, water and sanitation, temperature, breakdowns, repairs and upgrades.
  - Outside expeditions: isometric, turn-based tactical combat/exploration, stealth, zombies, looting buildings and collecting resources/parts.
- The outside destination selector should resemble an old Yellow Pages / telephone directory. Potential destinations include a pharmacy, hardware store, grocery store, mechanic, electronics store, waterworks and gas station. Destinations have different danger and loot.
- The bunker should use a hybrid isometric presentation: visible, walkable rooms and equipment, with detailed management interfaces for rooms/machines.
- Final delivery targets are a real Android application (APK; AAB may be needed for store distribution) and a PC game prepared for Steam.
- The assistant is responsible for development. The user does not want to program, edit files or perform development work; they want to play only after the game is finished.
- The user explicitly authorized repurposing `dehornedunikorn/sweepofthedead` and said all existing repository contents may be deleted.
- The user requested that project conversations be logged in the repository so the assistant can review decisions later.

### Working rules
- Realism only. No unnecessary reassurance, flattery or emotional padding.
- Do not claim code is finished, tested, playable or exported unless that has actually happened.
- Keep progress reporting factual and, when requested, split by module.
- Prefer free tools and assets.
- Raster assets only (PNG/WebP); no SVG.
- Do not introduce custom/bespoke art assets without user approval.
- User is a beginner and should not be given coding chores.
- Godot 4 is the intended engine. A previous machine setup may have required IT/admin permission; avoid making the user handle engine setup unless absolutely unavoidable.
- The existing project was previously a different 10×10 survival-puzzle game. User approved replacing its current contents for this new game.

### Assistant commitments
- Develop the game end-to-end as far as the available connected tools and build/test environment allow.
- Keep this conversation log and the development log updated as decisions and implementation change.
- Work toward Android APK and PC/Steam-ready exports.
- Preserve honesty about environment limitations, testing and store-publishing steps.

## 2026-12-05 — Initial implementation commit
- Repository converted to a Godot 4 project skeleton.
- Added the first isometric geometric test field with mouse drag/zoom and basic single-touch drag.
- This is only a technical starting point, not a playable game or completed isometric engine.
