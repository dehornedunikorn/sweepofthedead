extends SceneTree

const LootGenerator = preload("res://scripts/loot_generator.gd")
const ZombieAI = preload("res://scripts/zombie_ai.gd")
const GameData = preload("res://scripts/game_data.gd")
const BunkerSystems = preload("res://scripts/bunker_systems.gd")
const CombatRules = preload("res://scripts/combat_rules.gd")

func _initialize() -> void:
	call_deferred("_run_smoke_tests")

func _run_smoke_tests() -> void:
	assert(GameData.LOCATIONS.size() == 7 and GameData.BUNKER_ROOM_KEYS.size() == 5, "Shared content data must define seven destinations and five bunker systems")
	print("SMOKE: bunker system summaries")
	var sample_bunker := {"food":24.0,"water":30.0,"power":80.0,"air":95.0,"sanitation":92.0}
	var sample_system := {"condition":80.0,"level":1,"failed":false}
	for system_key in ["storage","water","power","air","sanitation"]:
		assert(not BunkerSystems.operational_summary(system_key,sample_bunker,sample_system).is_empty(), "Every bunker subsystem must expose an operational rate summary")
	assert(BunkerSystems.condition_state({"condition":80.0,"failed":false}) == "UZEMKEPES", "Healthy machinery should be marked operational")
	assert(BunkerSystems.condition_state({"condition":50.0,"failed":false}) == "KARBANTARTAS ESEDEKES", "Worn machinery should warn before critical failure")
	assert(BunkerSystems.condition_state({"condition":20.0,"failed":false}) == "KRITIKUS KARBANTARTAS", "Critical machinery should receive a distinct warning")
	assert(BunkerSystems.condition_state({"condition":90.0,"failed":true}) == "MEGHIBASODOTT", "A failed machine must override its condition percentage")

	print("SMOKE: combat rules")
	var close_accuracy := CombatRules.shot_accuracy(1,0,false)
	var long_accuracy := CombatRules.shot_accuracy(5,0,false)
	var covered_accuracy := CombatRules.shot_accuracy(3,0,true)
	assert(close_accuracy > long_accuracy, "Ranged accuracy must decrease with distance")
	assert(covered_accuracy < CombatRules.shot_accuracy(3,0,false), "Rubble cover must reduce ranged accuracy")
	assert(CombatRules.detection_range(1,false) > CombatRules.detection_range(2,false), "Fast infected should detect from farther away than armored infected")
	assert(CombatRules.zombie_move_count(1) == 2 and CombatRules.zombie_move_count(0) == 1, "Runner infected should move twice per turn")
	assert(CombatRules.noise_multiplier(2) < 1.0 and CombatRules.noise_multiplier(10) >= 0.35, "Quiet perk noise reduction must scale and retain a minimum noise floor")

	print("SMOKE: loot table")
	var loot_rng := RandomNumberGenerator.new()
	loot_rng.seed = 81273
	for danger in range(1,6):
		for cache_index in range(2):
			var rolled: Dictionary = LootGenerator.roll_supply_cache(loot_rng,danger,cache_index)
			assert(not rolled.is_empty(), "Supply cache must never be empty")
			for item in rolled.keys():
				assert(["scrap","medicine","food","water","ammo","electronics"].has(item), "Loot table must only return supported inventory items")

	var drop_rng := RandomNumberGenerator.new()
	drop_rng.seed = 9041
	for zombie_kind in range(3):
		for attempt in range(40):
			var drop: Dictionary = LootGenerator.roll_zombie_drop(drop_rng,zombie_kind)
			for item in drop.keys():
				assert(["ammo","scrap","medicine"].has(item), "Zombie drops must use supported inventory items")

	print("SMOKE: zombie pathfinding")
	var path_tiles: Array = []
	for y in range(5):
		var path_row: Array = []
		for x in range(5): path_row.append(0)
		path_tiles.append(path_row)
	path_tiles[2][2] = 1
	var no_zombies: Array[Vector2i] = []
	var path_step: Vector2i = ZombieAI.next_step(path_tiles,Vector2i(1,2),Vector2i(3,2),no_zombies,5,5,0)
	assert(path_step != Vector2i(1,2) and int(path_tiles[path_step.y][path_step.x]) == 0, "Zombie BFS must find a walkable route around a wall")

	print("SMOKE: scene")
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene must load")
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame

	print("SMOKE: new game")
	game.call("_new_game")
	assert(int(game.get("mode")) == 2, "New game should enter bunker mode")
	assert(game.get("zombies").is_empty(), "Bunker should not contain active expedition zombies")

	print("SMOKE: bunker room connectivity")
	var bunker_start: Vector2i = game.get("bunker_player")
	for room_position in GameData.BUNKER_ROOM_POSITIONS:
		game.call("_plan_bunker_move",room_position)
		var room_path: Array = game.get("bunker_move_path")
		assert(room_position == bunker_start or not room_path.is_empty(), "Every bunker machine room must be reachable through the corridor network")
		game.call("_build_bunker_map")

	print("SMOKE: danger-scaled mission objective")
	game.set("selected_location",6)
	game.call("_start_expedition")
	assert(int(game.get("mission_target_amount")) == 2, "Higher-danger electronics mission should require a larger objective")
	assert(int(game.get("mission_kill_target")) == 1 and int(game.get("mission_kills")) == 0, "Electronics mission should require one confirmed zombie kill")
	game.set("selected_location",5)
	game.call("_start_expedition")
	assert(int(game.get("mission_kill_target")) == 2, "Gas station mission should require two zombie kills")
	var kill_mission_inventory: Dictionary = game.get("inventory")
	kill_mission_inventory["water"] = int(kill_mission_inventory.get("water",0))+int(game.get("mission_target_amount"))
	game.call("_extract_expedition")
	assert(int(game.get("mode")) == 1, "Extraction must be blocked until the kill objective is complete")
	game.set("mission_kills",2)
	game.call("_extract_expedition")
	assert(int(game.get("mode")) == 2, "Extraction should succeed after both resource and kill objectives are complete")
	game.call("_new_game")

	print("SMOKE: expedition")
	game.call("_start_expedition")
	assert(int(game.get("mode")) == 1, "Starting a mission should enter expedition mode")
	assert(game.get("zombies").size() >= 2, "Mission should spawn zombies")
	assert(game.get("loot").size() >= 4, "Mission should contain objective, ammo and two randomized supply caches")

	print("SMOKE: melee fallback")
	var melee_target := Vector2i(3,8)
	game.set("zombies",[melee_target])
	var melee_hp: Dictionary = game.get("zombie_hp")
	var melee_kind: Dictionary = game.get("zombie_kind")
	var melee_key: String = str(game.call("_key",melee_target))
	melee_hp[melee_key] = 2
	melee_kind[melee_key] = 0
	var melee_inventory: Dictionary = game.get("inventory")
	melee_inventory["ammo"] = 0
	game.set("ap",2)
	game.call("_attack_target",melee_target)
	assert(int(melee_inventory["ammo"]) == 0, "Melee fallback must not consume ammunition")
	assert(int(melee_hp[melee_key]) == 1, "Melee fallback must damage an adjacent zombie")

	print("SMOKE: objective gate")
	game.call("_extract_expedition")
	assert(int(game.get("mode")) == 1, "Extraction must be blocked before the location objective")
	var mission_inventory: Dictionary = game.get("inventory")
	mission_inventory["medicine"] = 1
	game.set("mission_loot_count", 1)
	game.call("_extract_expedition")
	assert(int(game.get("mode")) == 2, "Extraction should return to bunker after objective completion")

	print("SMOKE: bunker ammunition crafting")
	game.set("selected_bunker_room",2)
	var craft_inventory: Dictionary = game.get("inventory")
	craft_inventory["scrap"] = 5
	craft_inventory["electronics"] = 1
	craft_inventory["ammo"] = 0
	craft_inventory["medicine"] = 0
	game.call("_craft_ammunition")
	assert(int(craft_inventory["scrap"]) == 3 and int(craft_inventory["ammo"]) == 3, "Engineering room should convert two scrap into three ammunition")
	game.call("_craft_medicine")
	assert(int(craft_inventory["scrap"]) == 0 and int(craft_inventory["electronics"]) == 0 and int(craft_inventory["medicine"]) == 1, "Engineering room should convert scrap and electronics into a medical kit")
	craft_inventory["scrap"] = 3
	craft_inventory["electronics"] = 1
	game.set("selected_bunker_room",0)
	game.call("_craft_medicine")
	assert(int(craft_inventory["scrap"]) == 3 and int(craft_inventory["electronics"]) == 1, "Medical crafting must be blocked outside the engineering room")

	print("SMOKE: water filter crafting")
	game.set("selected_bunker_room",1)
	craft_inventory["scrap"] = 2
	craft_inventory["electronics"] = 1
	var bunker_state: Dictionary = game.get("bunker")
	bunker_state["water"] = 40.0
	var water_systems: Dictionary = game.get("bunker_systems")
	water_systems["water"]["condition"] = 50.0
	water_systems["water"]["failed"] = true
	game.call("_craft_water_filter")
	assert(int(craft_inventory["scrap"]) == 0 and int(craft_inventory["electronics"]) == 0, "Water filter crafting must consume the required parts")
	assert(int(bunker_state["water"]) == 60 and int(water_systems["water"]["condition"]) == 65 and not bool(water_systems["water"]["failed"]), "Water filter crafting must restore water and repair the treatment system")
	craft_inventory["scrap"] = 2
	craft_inventory["electronics"] = 1
	game.set("selected_bunker_room",0)
	game.call("_craft_water_filter")
	assert(int(craft_inventory["scrap"]) == 2 and int(craft_inventory["electronics"]) == 1, "Water filter crafting must be blocked outside the water room")

	print("SMOKE: upgrade and save")
	var inventory: Dictionary = game.get("inventory")
	inventory["scrap"] = 10
	game.set("selected_bunker_room", 0)
	game.call("_upgrade_selected_system")
	var systems: Dictionary = game.get("bunker_systems")
	assert(int(systems["storage"]["level"]) == 2, "Bunker upgrade should increase selected system level")

	bunker_state["integrity"] = 50.0
	game.call("_repair_bunker")
	assert(int(bunker_state["integrity"]) == 75, "Structure repair should restore bunker integrity")
	bunker_state["air"] = 20.0
	systems["air"]["condition"] = 20.0
	game.call("_service_filter")
	assert(int(bunker_state["air"]) == 55, "Filter service should restore air reserve")
	assert(int(systems["air"]["condition"]) == 45, "Filter service should repair filter condition")
	bunker_state["power"] = 30.0
	systems["power"]["condition"] = 30.0
	game.call("_charge_batteries")
	assert(int(bunker_state["power"]) == 75, "Battery service should restore power reserve")
	assert(int(systems["power"]["condition"]) == 50, "Battery service should repair power system condition")

	print("SMOKE: bunker survival stress")
	var saved_health := int(game.get("health"))
	game.set("health",100)
	bunker_state["food"] = 0.0
	bunker_state["water"] = 0.0
	bunker_state["air"] = 10.0
	bunker_state["temperature"] = 5.0
	for second in range(60):
		game.call("_advance_bunker_time",1.0)
	assert(int(game.get("health")) < 100, "Critical bunker conditions must damage survivor health")
	assert(int(game.get("health")) >= 90, "Environmental damage must accumulate fractionally instead of rounding up every frame")
	game.set("health",saved_health)
	bunker_state["food"] = 24.0
	bunker_state["water"] = 30.0
	bunker_state["air"] = 95.0
	bunker_state["temperature"] = 19.0

	print("SMOKE: machine failure and repair")
	var power_state: Dictionary = systems["power"]
	power_state["failed"] = true
	power_state["condition"] = 0.0
	bunker_state["power"] = 50.0
	game.call("_advance_bunker_time", 60.0)
	assert(float(bunker_state["power"]) < 50.0, "Failed power system must stop solar generation")
	game.set("selected_bunker_room", 2)
	inventory["scrap"] = 2
	game.call("_repair_selected_system")
	assert(not bool(systems["power"]["failed"]), "Repair must clear the failed state")
	assert(float(systems["power"]["condition"]) > 0.0, "Repair must restore condition")

	game.set("health",100)
	game.set("max_health",105)
	game.set("survivor_level",2)
	game.set("survivor_xp",40)
	game.set("game_over",true)
	power_state["failed"] = true
	game.call("_save_game")
	game.set("health", 1)
	game.call("_load_game")
	assert(int(game.get("health")) == 100, "Save/load should restore player health")
	assert(int(game.get("survivor_level")) == 2 and int(game.get("max_health")) == 105 and int(game.get("survivor_xp")) == 40, "Save/load must preserve survivor progression")
	var level_up: bool = game.call("_gain_experience",160)
	assert(level_up and int(game.get("survivor_level")) == 3 and int(game.get("max_health")) == 110, "Experience threshold must level up and increase maximum health")
	assert(int(game.get("pending_perk_points")) == 1, "Each survivor level-up must award one perk point")
	game.call("_choose_perk",2)
	var selected_perks: Dictionary = game.get("survivor_perks")
	assert(int(selected_perks["medic"]) == 1 and int(game.get("pending_perk_points")) == 0, "Choosing the medic perk must consume the pending point")
	game.set("game_over",false)
	game.set("mode",1)
	game.set("health",50)
	inventory["medicine"] = 1
	game.set("ap",2)
	game.call("_use_medicine")
	assert(int(game.get("health")) == 95, "Medic perk must increase first-aid healing by ten")
	selected_perks["scavenger"] = 1
	var perk_tiles: Array = game.get("tiles")
	perk_tiles[8][4] = 3
	var perk_loot: Dictionary = {"4,8":{"scrap":2}}
	perk_tiles[8][2] = 0
	perk_tiles[7][3] = 0
	perk_tiles[9][3] = 0
	game.set("tiles",perk_tiles)
	game.set("loot",perk_loot)
	game.set("player",Vector2i(3,8))
	inventory["scrap"] = 0
	game.set("ap",2)
	game.call("_interact")
	assert(int(inventory["scrap"]) == 3, "Scavenger perk must add one scrap to a scrap cache")
	game.set("mode",2)
	game.set("game_over",true)
	game.call("_save_game")
	selected_perks["medic"] = 0
	game.call("_load_game")
	assert(int(game.get("survivor_perks")["medic"]) == 1 and int(game.get("survivor_perks")["scavenger"]) == 1, "Save/load must preserve selected survivor perks")
	var loaded_systems: Dictionary = game.get("bunker_systems")
	assert(bool(loaded_systems["power"]["failed"]), "Save/load must preserve a machine failure state")
	assert(bool(game.get("game_over")), "Save/load must preserve bunker game-over state")

	print("SMOKE: mission kill progress save/load")
	game.set("game_over",false)
	game.set("mode",1)
	game.set("selected_location",5)
	game.set("mission_target_item","water")
	game.set("mission_start_amount",2)
	game.set("mission_target_amount",2)
	game.set("mission_kills",1)
	game.set("mission_kill_target",2)
	game.call("_save_game")
	game.set("mission_kills",0)
	game.set("mission_kill_target",0)
	game.call("_load_game")
	assert(int(game.get("mission_kills")) == 1 and int(game.get("mission_kill_target")) == 2, "Save/load must preserve partial zombie-clear progress")
	assert(str(game.get("mission_target_item")) == "water" and int(game.get("mission_target_amount")) == 2, "Save/load must preserve the active mission resource objective")
	game.call("_new_game")
	assert(not bool(game.get("game_over")), "Starting a new game must clear the game-over state")
	assert(int(game.get("survivor_perks")["medic"]) == 0 and int(game.get("pending_perk_points")) == 0, "New Game must reset survivor perks and pending choices")
	assert(float(game.get("bunker").get("survival_damage",0.0)) == 0.0, "Starting a new game must reset fractional environmental damage")

	print("BUNKER_SURVIVAL_SMOKE_TESTS_PASSED")
	quit(0)
