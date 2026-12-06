extends RefCounted

# Shared tactical combat values, kept deterministic for balancing and tests.
static func shot_accuracy(distance: int, zombie_kind: int, has_rubble_cover: bool) -> float:
	var accuracy := 0.94-float(maxi(0,distance-1))*0.09
	if zombie_kind == 1: accuracy -= 0.12
	elif zombie_kind == 2: accuracy -= 0.08
	if has_rubble_cover: accuracy -= 0.20
	return clampf(accuracy,0.35,0.95)

static func detection_range(zombie_kind: int, crouched: bool) -> int:
	if crouched: return 2
	return 4 if zombie_kind == 2 else (7 if zombie_kind == 1 else 5)

static func zombie_damage(zombie_kind: int) -> int:
	return 14 if zombie_kind == 2 else (6 if zombie_kind == 1 else 8)

static func zombie_move_count(zombie_kind: int) -> int:
	return 2 if zombie_kind == 1 else 1

static func noise_multiplier(quiet_rank: int) -> float:
	return maxf(0.35,1.0-float(maxi(0,quiet_rank))*0.1)
