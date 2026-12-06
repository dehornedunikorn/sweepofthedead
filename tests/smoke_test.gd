extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_tests")

func _run_smoke_tests() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	assert(packed != null, "Main scene must load")
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame

	game.call("_new_game")
	assert(int(game.get("mode")) == 2, "New game should enter bunker mode")
	assert(game.get("zombies").is_empty(), "Bunker should not contain active expedition zombies")

	game.call("_start_expedition")
	assert(int(game.get("mode")) == 1, "Starting a mission should enter expedition mode")
	assert(game.get("zombies").size() >= 2, "Mission should spawn zombies")

	game.call("_extract_expedition")
	assert(int(game.get("mode")) == 1, "Extraction must be blocked before the loot objective")
	game.set("mission_loot_count", 1)
	game.call("_extract_expedition")
	assert(int(game.get("mode")) == 2, "Extraction should return to bunker after objective completion")

	var inventory: Dictionary = game.get("inventory")
	inventory["scrap"] = 10
	game.set("selected_bunker_room", 0)
	game.call("_upgrade_selected_system")
	var systems: Dictionary = game.get("bunker_systems")
	assert(int(systems["storage"]["level"]) == 2, "Bunker upgrade should increase selected system level")

	game.call("_save_game")
	game.set("health", 1)
	game.call("_load_game")
	assert(int(game.get("health")) == 100, "Save/load should restore player health")

	game.queue_free()
	await process_frame
	print("BUNKER_SURVIVAL_SMOKE_TESTS_PASSED")
	quit(0)
