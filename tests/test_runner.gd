# Run with: godot --headless --path . --script res://tests/test_runner.gd
extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	await process_frame
	var tests: Array[String] = [
		"test_speed_curve",
		"test_delivery_money",
		"test_format_rupiah",
		"test_save_roundtrip",
		"test_corrupt_save",
		"test_sound_streams",
		"test_world_run",
		"test_world_crash",
		"test_world_delivery",
		"test_world_shield",
	]
	for test_name: String in tests:
		if call(test_name) != true:
			failed += 1
			push_error("FAIL %s: did not finish" % test_name)
	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func expect(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s" % label)


func expect_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s got %s" % [label, str(expected), str(actual)])


func test_speed_curve() -> bool:
	expect_eq(GameConfig.speed_for_distance(0.0), 8.0, "speed_start")
	expect_eq(GameConfig.speed_for_distance(200.0), 8.5, "speed_step")
	expect_eq(GameConfig.speed_for_distance(100000.0), 18.0, "speed_cap")
	return true


func test_delivery_money() -> bool:
	expect_eq(GameConfig.delivery_money(0, 0, 0), 0, "money_empty")
	expect_eq(GameConfig.delivery_money(3, 0, 0), 3000, "money_small_stack")
	expect_eq(GameConfig.delivery_money(5, 0, 0), 7500, "money_mid_stack")
	expect_eq(GameConfig.delivery_money(10, 2, 2), 50000, "money_best_case")
	return true


func test_format_rupiah() -> bool:
	expect_eq(GameConfig.format_rupiah(0), "Rp0", "rupiah_zero")
	expect_eq(GameConfig.format_rupiah(7500), "Rp7.500", "rupiah_thousands")
	expect_eq(GameConfig.format_rupiah(1234567), "Rp1.234.567", "rupiah_millions")
	return true


func test_save_roundtrip() -> bool:
	var script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.set("save_path", "user://test_serantau_save.json")
	inst.call("reset_all")
	inst.call("add_money", 5000)
	expect_eq(int(inst.call("get_wallet")), 5000, "save_wallet_add")
	expect(bool(inst.call("spend_money", 2000)), "save_wallet_spend")
	expect_eq(int(inst.call("get_wallet")), 3000, "save_wallet_after_spend")
	expect(not bool(inst.call("spend_money", 999999)), "save_wallet_no_overdraft")
	expect(bool(inst.call("unlock_food", "rendang")), "save_unlock_food")
	expect(not bool(inst.call("unlock_food", "rendang")), "save_unlock_food_once")
	inst.free()
	return true


func test_corrupt_save() -> bool:
	var script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.set("save_path", "user://test_serantau_corrupt.json")
	var bad_file: FileAccess = FileAccess.open("user://test_serantau_corrupt.json", FileAccess.WRITE)
	bad_file.store_string("{not valid json")
	bad_file.close()
	inst.call("load_data")
	expect_eq(int(inst.call("get_wallet")), 0, "corrupt_save_falls_back_to_defaults")
	expect(bool(inst.call("is_first_run")), "corrupt_save_is_first_run")
	var bad_file2: FileAccess = FileAccess.open("user://test_serantau_corrupt.json", FileAccess.WRITE)
	bad_file2.store_string(JSON.stringify({"version": 1, "wallet": -500, "best_score": "abc"}))
	bad_file2.close()
	inst.call("load_data")
	expect_eq(int(inst.call("get_wallet")), 0, "corrupt_save_negative_wallet_clamped")
	inst.free()
	return true


func _make_world() -> GameWorld:
	var world: GameWorld = (load("res://scripts/world.gd") as GDScript).new() as GameWorld
	root.add_child(world)
	return world


func test_world_run() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	for i: int in 120:
		world.advance_simulation(1.0 / 60.0)
	expect(world.distance_m > 10.0, "world_distance_moves")
	expect_eq(world.state, GameWorld.State.RUNNING, "world_still_running")
	world.queue_free()
	return true


func test_world_crash() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.CRASHED, "world_crash_on_obstacle")
	world.queue_free()
	return true


func test_world_delivery() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.add_packages_for_test(5)
	world.debug_spawn_house(-1, 30.0)
	world.set_player_lane_for_test(-1)
	expect(bool(world.call("_try_deliver", -1)), "world_delivery_works")
	expect_eq(world.package_count, 0, "world_delivery_clears_stack")
	expect_eq(world.money_run, 7500, "world_delivery_money")
	world.queue_free()
	return true


func test_world_shield() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.call("_collect_powerup", GameWorld.PowerKind.SHIELD)
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.RUNNING, "world_shield_saves_run")
	expect(not world.shield_active, "world_shield_consumed")
	world.queue_free()
	return true


func test_sound_streams() -> bool:
	var script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.call("build_streams")
	var streams: Dictionary = inst.get("streams") as Dictionary
	expect(streams.has("jump"), "sound_has_jump")
	expect(streams.has("delivery"), "sound_has_delivery")
	var music: AudioStream = inst.get("music_player").get("stream") as AudioStream
	expect(music is AudioStreamWAV, "sound_music_is_wav")
	inst.free()
	return true
