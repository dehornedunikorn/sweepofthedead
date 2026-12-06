extends RefCounted

# Centralized randomized cache table, independently testable and balanceable.
static func roll_supply_cache(rng: RandomNumberGenerator, danger: int, cache_index: int) -> Dictionary:
	var contents := {}
	var roll := rng.randi_range(0,99)
	if danger >= 3 and roll < 18:
		contents["electronics"] = 1
	elif roll < 48:
		contents["scrap"] = rng.randi_range(1,2+mini(1,int(danger / 2)))
	elif roll < 68:
		contents["medicine"] = 1
	elif roll < 84:
		contents["food"] = rng.randi_range(1,2)
		contents["water"] = 1
	else:
		contents["ammo"] = rng.randi_range(1,2)
	if cache_index == 1 and danger >= 4 and rng.randf() < 0.35:
		contents["scrap"] = int(contents.get("scrap",0))+1
	return contents

static func roll_zombie_drop(rng: RandomNumberGenerator, zombie_kind: int) -> Dictionary:
	var drop_chance := 0.20 if zombie_kind == 1 else (0.42 if zombie_kind == 2 else 0.30)
	if rng.randf() >= drop_chance:
		return {}
	var roll := rng.randi_range(0,99)
	if zombie_kind == 2 and roll < 55:
		return {"scrap":1}
	if roll < 45:
		return {"ammo":1}
	if roll < 78:
		return {"scrap":1}
	return {"medicine":1}
