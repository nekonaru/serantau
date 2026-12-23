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
		"test_input_modes",
		"test_jump_and_slide_clear",
		"test_gate_safety_and_house_conflicts",
		"test_pause_during_crash",
		"test_save_reload_and_shop",
		"test_safe_insets",
		"test_no_collect_while_crashed",
		"test_projection_consistency",
		"test_sky_blend_and_banner_queue",
		"test_pattern_pools_and_guided_start",
		"test_font_coverage",
		"test_ui_controls",
		"test_miss_feedback",
		"test_input_buffering",
		"test_spawn_invariants",
		"test_powerup_spawn_safety",
		"test_gate_feedback",
		"test_magnet_flyby",
		"test_airborne_crash",
		"test_gate_preview_pick",
		"test_storm_splashes",
		"test_weather_shade_blend",
		"test_time_shade_blend",
		"test_night_view_blend",
		"test_container_surface",
		"test_drone_and_sneakers",
		"test_mystery_rewards",
		"test_streak_multiplier",
		"test_daily_reward",
		"test_drone_collect_gates",
		"test_container_top_collect",
		"test_container_break_drops_package",
		"test_container_collect_gates",
		"test_prop_variety",
		"test_container_skill_streaks",
		"test_opening_chase_and_board",
		"test_moving_truck_and_freight_patterns",
		"test_courier_upgrades_and_multiplier",
		"test_yogyakarta_and_tour",
		"test_final_polish_feedback",
		"test_shop_filters_and_hud_polish",
		"test_tour_determinism_and_hud_bits",
		"test_mission_bars_step_and_horn",
		"test_rain_ambience_and_hud_weather",
		"test_semarang_milestones_and_daily_label",
		"test_makassar_and_area_music",
		"test_bali_and_accent_cache",
		"test_lombok_and_area_bests",
		"test_rotating_tour_area",
		"test_medan_and_tour_area_bests",
		"test_solo_area",
		"test_sky_cache_and_pause_stats",
		"test_menu_tour_and_confirm_keys",
		"test_hud_distances_and_playtime",
		"test_speed_label_and_total_distance",
		"test_outline_boost_and_streak_end",
		"test_streak_timer_and_pause_details",
		"test_pause_area_distance_and_tour_key",
		"test_menu_shortcuts_and_resume_confirm",
		"test_gamepad_actions_registered",
		"test_pontianak_area",
		"test_menu_focus_navigation",
		"test_focus_navigation_helpers",
		"test_recurring_chase",
		"test_mission_reroll",
		"test_tour_record_reward",
		"test_about_screen",
		"test_badges",
		"test_save_backup_recovery",
		"test_resume_releases_focus",
		"test_manual_board_deploy",
		"test_audit_batch_helpers",
		"test_save_migration",
		"test_late_pattern_tier",
		"test_run_log_and_avg_fps",
		"test_tap_target_and_draw_callable",
		"test_settings_slider_focus",
		"test_keep_screen_on_and_hud_score",
		"test_daily_popup_text",
		"test_double_tap_board_deploy",
		"test_weather_countdown_label",
		"test_audit_save_regressions",
		"test_audit_mission_rotation",
		"test_audit_input_regressions",
		"test_audit_speed_boost_source",
		"test_audit_platform_regressions",
		"test_audit_background_record_keeps_revive",
		"test_tour_determinism_across_fps",
		"test_weather_schedule_and_drone_landing",
		"test_hud_slot_and_gate_entry",
		"test_special_order_house",
		"test_branding_assets",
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
	expect_eq(GameConfig.map_count(), 13, "map_count_thirteen")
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
	expect_eq(int(inst.call("get_keys")), 0, "keys_start_zero")
	inst.call("add_keys", 2)
	expect_eq(int(inst.call("get_keys")), 2, "keys_added")
	expect(bool(inst.call("spend_key")), "keys_spend_one")
	expect_eq(int(inst.call("get_keys")), 1, "keys_after_spend")
	inst.call("record_run", 100, 600, 1, 3)
	expect_eq(int((inst.get("data") as Dictionary).get("total_distance_m", 0)), 600, "total_distance_recorded")
	var completed_missions: Array = inst.call("check_missions") as Array
	expect_eq(completed_missions.size(), 2, "missions_completed_two")
	expect_eq(int(inst.call("get_wallet")), 23000, "missions_reward_wallet")
	expect_eq(int(inst.call("get_keys")), 3, "missions_reward_keys")
	expect_eq(((inst.get("data") as Dictionary).get("missions_active", []) as Array).size(), 3, "missions_refilled_three")
	expect(inst.has_method("flush_pending_save"), "save_flush_method_exists")
	if inst.has_method("flush_pending_save"):
		inst.call("set_setting_float", "music_volume", 0.3, true)
		var pending_reload: Node = script.new() as Node
		pending_reload.set("save_path", "user://test_serantau_save.json")
		pending_reload.call("load_data")
		expect_eq(float(pending_reload.call("setting_float", "music_volume", 0.8)), 0.8, "save_deferred_not_yet_on_disk")
		pending_reload.free()
		inst.call("flush_pending_save")
		var flushed_reload: Node = script.new() as Node
		flushed_reload.set("save_path", "user://test_serantau_save.json")
		flushed_reload.call("load_data")
		expect_eq(float(flushed_reload.call("setting_float", "music_volume", 0.8)), 0.3, "save_flush_writes_deferred")
		flushed_reload.free()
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
	var bad_file3: FileAccess = FileAccess.open("user://test_serantau_corrupt.json", FileAccess.WRITE)
	bad_file3.store_string(JSON.stringify({"version": 1, "owned_cosmetics": [], "equipped": {"bag": "tas_teal"}, "settings": {"music": "false", "reduce_flash": "false"}, "collection": {"x": "yes"}}))
	bad_file3.close()
	inst.call("load_data")
	expect(bool(inst.call("owns_cosmetic", "uniform_default")), "corrupt_save_starters_restored")
	expect_eq(String(inst.call("equipped_id", "bag")), "tas_default", "corrupt_save_equipped_reset")
	expect(bool(inst.call("setting_enabled", "music")), "corrupt_save_music_default_true")
	expect(not bool(inst.call("setting_enabled", "reduce_flash")), "corrupt_save_flash_default_false")
	expect(not bool(inst.call("has_food", "x")), "corrupt_save_collection_cleaned")
	var bad_file4: FileAccess = FileAccess.open("user://test_serantau_corrupt.json", FileAccess.WRITE)
	bad_file4.store_string(JSON.stringify({"version": 1, "settings": {"music_volume": 5.0, "reduce_motion": "yes"}}))
	bad_file4.close()
	inst.call("load_data")
	expect_eq(float(inst.call("setting_float", "music_volume", 0.8)), 1.0, "corrupt_save_volume_clamped")
	expect(not bool(inst.call("setting_enabled", "reduce_motion")), "corrupt_save_reduce_motion_default")
	var bad_file5: FileAccess = FileAccess.open("user://test_serantau_corrupt.json", FileAccess.WRITE)
	bad_file5.store_string(JSON.stringify({"version": 1, "missions_active": "rusak", "keys": "banyak", "total_distance_m": "jauh", "daily_last_date": 123, "best_streak": -5, "drone_uses": "x"}))
	bad_file5.close()
	inst.call("load_data")
	expect_eq(int(inst.call("get_keys")), 0, "corrupt_save_keys_default")
	expect_eq(((inst.get("data") as Dictionary).get("missions_active", []) as Array).size(), 3, "corrupt_save_missions_refilled")
	expect_eq(String((inst.get("data") as Dictionary).get("daily_last_date", "x")), "", "corrupt_save_daily_date_default")
	inst.free()
	return true


func _yesterday_local() -> String:
	# Mirrors save_data.claim_daily_reward: yesterday is a calendar day in
	# local time, not 24 hours before the current instant in UTC.
	return Time.get_date_string_from_unix_time(Time.get_unix_time_from_datetime_string(Time.get_date_string_from_system()) - 86400)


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
	world.call("_spawn_burst", Vector2.ZERO, Color.WHITE, 300, 100.0, 0.5, 4.0, 0.0)
	expect(world.particles.size() <= 220, "particles_capped")
	expect(world.has_method("_cart_blink_on"), "cart_blink_helper_exists")
	if world.has_method("_cart_blink_on"):
		world.reduce_flash = true
		world.set("run_clock", 0.0)
		expect(bool(world.call("_cart_blink_on", 0.0)), "cart_blink_steady_phase_a")
		expect(bool(world.call("_cart_blink_on", 2.0)), "cart_blink_steady_phase_b")
		world.reduce_flash = false
		world.reduce_motion = true
		expect(bool(world.call("_cart_blink_on", 0.0)), "cart_blink_steady_reduce_motion")
	world.queue_free()
	return true


func test_world_crash() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("board_ready", false)
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.CRASHED, "world_crash_on_obstacle")
	var hit_broken: bool = false
	for obstacle_v: Variant in world.obstacles:
		if bool((obstacle_v as Dictionary).get("broken", false)):
			hit_broken = true
	expect(hit_broken, "world_crash_obstacle_marked_broken")
	world.call("revive_run")
	expect_eq(world.state, GameWorld.State.RUNNING, "world_revived_running")
	expect(world.grounded, "world_revived_grounded")
	expect(world.invincible_left > 0.0, "world_revived_invincible")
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
	expect(float(world.get("throw_pose_left")) > 0.0, "throw_pose_started")
	world.advance_simulation(0.31)
	expect_eq(float(world.get("throw_pose_left")), 0.0, "throw_pose_expires")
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


func test_input_modes() -> bool:
	expect(not bool(ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse", true)), "input_mouse_to_touch_emulation_off")
	var world: GameWorld = _make_world()
	world.start_run()
	var touch_press := InputEventScreenTouch.new()
	touch_press.index = 0
	touch_press.pressed = true
	touch_press.position = Vector2(100.0, 500.0)
	var touch_release := InputEventScreenTouch.new()
	touch_release.index = 0
	touch_release.pressed = false
	touch_release.position = Vector2(300.0, 500.0)
	world._unhandled_input(touch_press)
	world._unhandled_input(touch_release)
	expect_eq(world.player_lane, 1, "touch_swipe_moves_once")
	world.set_player_lane_for_test(0)
	var mouse_press := InputEventMouseButton.new()
	mouse_press.button_index = MOUSE_BUTTON_LEFT
	mouse_press.pressed = true
	mouse_press.position = Vector2(100.0, 500.0)
	var mouse_release := InputEventMouseButton.new()
	mouse_release.button_index = MOUSE_BUTTON_LEFT
	mouse_release.pressed = false
	mouse_release.position = Vector2(300.0, 500.0)
	world._unhandled_input(mouse_press)
	world._unhandled_input(mouse_release)
	expect_eq(world.player_lane, 0, "mouse_swipe_not_gameplay_input")
	world.queue_free()
	return true


func test_jump_and_slide_clear() -> bool:
	var jumper: GameWorld = _make_world()
	jumper.start_run()
	jumper.set_player_lane_for_test(0)
	jumper.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	jumper.try_jump()
	for i: int in 20:
		jumper.advance_simulation(1.0 / 60.0)
	expect_eq(jumper.state, GameWorld.State.RUNNING, "jump_clears_low")
	jumper.queue_free()
	var slider: GameWorld = _make_world()
	slider.start_run()
	slider.set_player_lane_for_test(0)
	slider.debug_spawn_obstacle(GameWorld.ObstacleType.HIGH, 0, 1.0)
	slider.try_slide()
	for i: int in 20:
		slider.advance_simulation(1.0 / 60.0)
	expect_eq(slider.state, GameWorld.State.RUNNING, "slide_clears_high")
	slider.queue_free()
	return true


func test_gate_safety_and_house_conflicts() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.distance_m = 499.9
	world.last_map_segment = 0
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 2, 10.0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.FULL, 1, 30.0)
	world.advance_simulation(0.05)
	var min_z: float = 999.0
	for obstacle_v: Variant in world.obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		min_z = minf(min_z, float(obstacle.get("z", 999.0)))
	expect(min_z >= 44.0, "gate_safe_window_clear")
	world.queue_free()
	var conflict_world: GameWorld = _make_world()
	conflict_world.start_run()
	conflict_world.debug_spawn_house(-1, 80.0)
	var resolved: Array = conflict_world.call("_resolve_house_pattern_conflict", [GameWorld.ObstacleType.FULL, GameWorld.ObstacleType.LOW, GameWorld.ObstacleType.FULL]) as Array
	expect_eq(int(resolved[0]), -1, "house_lane_full_removed")
	expect_eq(int(resolved[2]), GameWorld.ObstacleType.FULL, "house_other_lane_kept")
	conflict_world.queue_free()
	var far_world: GameWorld = _make_world()
	far_world.start_run()
	far_world.debug_spawn_house(-1, 30.0)
	var resolved_far: Array = far_world.call("_resolve_house_pattern_conflict", [GameWorld.ObstacleType.FULL, GameWorld.ObstacleType.LOW, -1]) as Array
	expect_eq(int(resolved_far[0]), GameWorld.ObstacleType.FULL, "house_far_pattern_unchanged")
	far_world.queue_free()
	var avoid_world: GameWorld = _make_world()
	avoid_world.start_run()
	avoid_world.debug_spawn_obstacle(GameWorld.ObstacleType.FULL, 1, 80.0)
	expect_eq(float(avoid_world.call("_avoid_full_barriers", 1, 80.0)), 88.0, "special_avoids_full_barrier")
	expect_eq(float(avoid_world.call("_avoid_full_barriers", 0, 80.0)), 80.0, "special_other_lane_unchanged")
	avoid_world.queue_free()
	return true


func test_pause_during_crash() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("board_ready", false)
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.CRASHED, "pause_crash_setup")
	var crash_left_before: float = world.crash_left
	world.pause_game()
	expect_eq(world.state, GameWorld.State.PAUSED, "pause_during_crash_pauses")
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.crash_left, crash_left_before, "pause_during_crash_freezes_timer")
	world.resume_game()
	expect_eq(world.state, GameWorld.State.CRASHED, "resume_returns_to_crashed")
	world.queue_free()
	return true


func test_save_reload_and_shop() -> bool:
	var script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.set("save_path", "user://test_serantau_reload.json")
	inst.call("reset_all")
	inst.call("add_money", 30000)
	var reloaded: Node = script.new() as Node
	reloaded.set("save_path", "user://test_serantau_reload.json")
	reloaded.call("load_data")
	expect_eq(int(reloaded.call("get_wallet")), 30000, "save_reload_persists_wallet")
	expect(bool(reloaded.call("buy_cosmetic", "tas_teal")), "shop_buy_cosmetic")
	expect(bool(reloaded.call("owns_cosmetic", "tas_teal")), "shop_owns_after_buy")
	expect_eq(String(reloaded.call("equipped_id", "bag")), "tas_teal", "shop_equips_after_buy")
	expect_eq(int(reloaded.call("get_wallet")), 0, "shop_charged_once")
	var reloaded2: Node = script.new() as Node
	reloaded2.set("save_path", "user://test_serantau_reload.json")
	reloaded2.call("load_data")
	expect(bool(reloaded2.call("owns_cosmetic", "tas_teal")), "shop_ownership_persists")
	expect_eq(String(reloaded2.call("equipped_id", "bag")), "tas_teal", "shop_equipped_persists")
	inst.free()
	reloaded.free()
	reloaded2.free()
	return true


func test_safe_insets() -> bool:
	var centered: Vector4 = GameConfig.compute_safe_insets(Vector2i(0, 120), Vector2i(1080, 2160), Vector2i(1080, 2400), Vector2(720.0, 1600.0))
	expect_eq(centered.x, 0.0, "safe_insets_left")
	expect_eq(centered.y, 80.0, "safe_insets_top")
	expect_eq(centered.z, 0.0, "safe_insets_right")
	expect_eq(centered.w, 80.0, "safe_insets_bottom")
	var side_cutout: Vector4 = GameConfig.compute_safe_insets(Vector2i(60, 0), Vector2i(960, 2400), Vector2i(1080, 2400), Vector2(720.0, 1600.0))
	expect_eq(side_cutout.x, 40.0, "safe_insets_side_left")
	expect_eq(side_cutout.z, 40.0, "safe_insets_side_right")
	var empty: Vector4 = GameConfig.compute_safe_insets(Vector2i.ZERO, Vector2i.ZERO, Vector2i.ZERO, Vector2.ZERO)
	expect_eq(empty, Vector4.ZERO, "safe_insets_empty_window")
	return true


func test_no_collect_while_crashed() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("board_ready", false)
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 0.6)
	world.packages.append({"z": 0.6, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false})
	world.advance_simulation(0.1)
	expect_eq(world.state, GameWorld.State.CRASHED, "crash_guard_setup_crashed")
	expect_eq(world.package_count, 0, "no_collect_while_crashed")
	world.queue_free()
	return true


func test_projection_consistency() -> bool:
	var world: GameWorld = _make_world()
	var size: Vector2 = Vector2(720.0, 1280.0)
	expect_eq(float(world.call("_perspective", 0.0)), 1.0, "perspective_at_player")
	expect_eq(float(world.call("_perspective", 20.0)), 0.5, "perspective_at_focal")
	expect(float(world.call("_ground_y", 0.0, size)) > float(world.call("_ground_y", 35.0, size)), "ground_y_decreases_with_distance_a")
	expect(float(world.call("_ground_y", 35.0, size)) > float(world.call("_ground_y", 70.0, size)), "ground_y_decreases_with_distance_b")
	var min_ratio: float = 999.0
	var max_ratio: float = 0.0
	for z: float in [0.0, 10.0, 35.0, 70.0]:
		var obj_scale: float = float(world.call("_scale_for_z", z))
		var half_width: float = float(world.call("_road_half_width", z, size))
		var ratio: float = (100.0 * obj_scale) / (2.0 * 0.64 * half_width)
		min_ratio = minf(min_ratio, ratio)
		max_ratio = maxf(max_ratio, ratio)
	expect(max_ratio - min_ratio < 0.03, "projection_size_ratio_constant")
	world.queue_free()
	return true


func test_sky_blend_and_banner_queue() -> bool:
	var world: GameWorld = _make_world()
	world.distance_m = 380.0
	world.current_time_index = 0
	var colors: Array = world.call("_sky_colors") as Array
	var top_color: Color = colors[0] as Color
	expect(top_color != Color(0.65, 0.75, 0.92, 1.0), "sky_blends_toward_next_phase")
	expect_eq(float(colors[2]), 0.0, "sky_night_factor_zero_in_morning")
	world.start_run()
	world.call("_show_banner", "Rendah", 2.0, 2)
	expect_eq(world.banner_text, "Rendah", "banner_shows_first")
	world.call("_show_banner", "Tinggi", 1.0, 3)
	expect_eq(world.banner_text, "Tinggi", "banner_higher_priority_replaces")
	world.call("_show_banner", "Sedang", 1.0, 1)
	expect_eq(world.banner_text, "Tinggi", "banner_lower_priority_queued")
	for i: int in 150:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.banner_text, "Sedang", "banner_queue_promoted_after_expiry")
	world.queue_free()
	return true


func test_pattern_pools_and_guided_start() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.distance_m = 100.0
	expect((world.call("_pattern_pool") as Array).size() >= 6, "pattern_pool_early_size")
	world.distance_m = 300.0
	expect((world.call("_pattern_pool") as Array).size() >= 8, "pattern_pool_mid_size")
	world.distance_m = 900.0
	expect((world.call("_pattern_pool") as Array).size() >= 8, "pattern_pool_late_size")
	world.start_run()
	world.call("_spawn_obstacle_pattern")
	expect(world.obstacles.size() == 1, "guided_first_pattern_single")
	expect_eq(int(world.obstacles[0].get("lane", 99)), 0, "guided_first_pattern_center")
	expect_eq(int(world.obstacles[0].get("type", -1)), GameWorld.ObstacleType.LOW, "guided_first_pattern_low")
	world.call("_spawn_obstacle_pattern")
	expect_eq(int(world.obstacles[world.obstacles.size() - 1].get("type", -1)), GameWorld.ObstacleType.HIGH, "guided_second_pattern_high")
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
	var music_wav: AudioStreamWAV = music as AudioStreamWAV
	expect_eq(music_wav.loop_mode, AudioStreamWAV.LOOP_DISABLED, "sound_music_loop_disabled")
	expect(streams.has("music_3"), "sound_has_night_variant")
	expect(streams.has("whoosh"), "sound_has_whoosh")
	expect(streams.has("step"), "sound_has_step")
	expect(streams["click"] is AudioStreamOggVorbis, "sound_click_is_sample")
	expect(streams["back"] is AudioStreamOggVorbis, "sound_back_is_sample")
	expect(streams["unlock"] is AudioStreamOggVorbis, "sound_unlock_is_sample")
	expect(streams["delivery"] is AudioStreamOggVorbis, "sound_delivery_is_sample")
	expect(streams["crash"] is AudioStreamOggVorbis, "sound_crash_is_sample")
	expect(streams["powerup_ojek"] is AudioStreamOggVorbis, "sound_powerup_ojek_is_sample")
	expect(streams["powerup_shield"] is AudioStreamOggVorbis, "sound_powerup_shield_is_sample")
	expect(streams["powerup_magnet"] is AudioStreamOggVorbis, "sound_powerup_magnet_is_sample")
	expect(streams["jump"] is AudioStreamWAV, "sound_jump_stays_generated")
	expect(streams.has("miss"), "sound_has_miss")
	expect(streams["miss"] is AudioStreamWAV, "sound_miss_is_generated")
	expect(streams.get("step_bukittinggi") is AudioStreamWAV, "sound_step_bukittinggi_generated")
	expect(streams.get("step_jakarta") is AudioStreamWAV, "sound_step_jakarta_generated")
	expect(streams.get("land") is AudioStreamWAV, "sound_land_generated")
	expect(streams.get("weather") is AudioStreamWAV, "sound_weather_generated")
	var night_wav: AudioStreamWAV = streams["music_3"] as AudioStreamWAV
	expect_eq(night_wav.loop_mode, AudioStreamWAV.LOOP_DISABLED, "sound_night_loop_disabled")
	inst.call("set_music_variant", 2)
	var switched_player: AudioStreamPlayer = inst.get("music_player") as AudioStreamPlayer
	expect(switched_player.stream == (streams["music_2"] as AudioStream), "sound_music_variant_switches")
	inst.free()
	return true


func test_font_coverage() -> bool:
	var sample_text: String = "SERANTAU Kurir Nusantara 0123456789 Rp.,:!?+-/()%"
	for path: String in ["res://assets/fonts/Baloo2-SemiBold.ttf", "res://assets/fonts/Baloo2-ExtraBold.ttf"]:
		expect(FileAccess.file_exists(path), "font_exists_" + path.get_file())
		var font: Font = load(path) as Font
		expect(font != null, "font_loads_" + path.get_file())
		if font == null:
			continue
		for i: int in sample_text.length():
			expect(font.has_char(sample_text.unicode_at(i)), "font_glyph_%s_%d" % [path.get_file(), sample_text.unicode_at(i)])
	return true


func test_ui_controls() -> bool:
	var script: GDScript = load("res://scripts/main.gd") as GDScript
	var inst: Control = script.new() as Control
	var check: CheckBox = inst.call("_make_check", "Musik", "music") as CheckBox
	expect(check != null, "ui_check_created")
	if check != null:
		expect_eq(check.get_theme_color("font_checked_color", "CheckBox"), GameConfig.COL_TEAL_DARK, "ui_check_checked_color_dark")
		expect_eq(check.get_theme_color("font_hover_color", "CheckBox"), GameConfig.COL_TEAL_DARK, "ui_check_hover_color_dark")
		var checked_icon: Texture2D = check.get_theme_icon("checked", "CheckBox")
		var unchecked_icon: Texture2D = check.get_theme_icon("unchecked", "CheckBox")
		expect(checked_icon != null, "ui_check_checked_icon_present")
		expect(unchecked_icon != null, "ui_check_unchecked_icon_present")
		if checked_icon != null:
			expect(checked_icon.get_width() >= 30, "ui_check_icon_not_tiny")
		expect(check.get_theme_constant("h_separation", "CheckBox") >= 12, "ui_check_label_gap")
		check.free()
	var title: Label = inst.call("_make_label", "Judul", 38) as Label
	expect(title != null and title.get_theme_font("font", "Label") != null and title.get_theme_font("font", "Label").resource_path.ends_with("Baloo2-ExtraBold.ttf"), "ui_title_uses_display_font")
	if title != null:
		title.free()
	var body: Label = inst.call("_make_label", "Isi", 23) as Label
	expect(body != null and body.get_theme_font("font", "Label") != null and body.get_theme_font("font", "Label").resource_path.ends_with("Baloo2-SemiBold.ttf"), "ui_body_uses_body_font")
	if body != null:
		body.free()
	expect(inst.has_method("_make_grabber_texture"), "ui_grabber_factory_exists")
	if inst.has_method("_make_grabber_texture"):
		var grabber: Texture2D = inst.call("_make_grabber_texture") as Texture2D
		expect(grabber != null, "ui_grabber_texture_created")
		if grabber != null:
			expect(grabber.get_width() >= 40 and grabber.get_height() >= 40, "ui_grabber_not_tiny")
	var popup_label: Label = inst.call("_make_label", "+Rp1.000", 32) as Label
	var popups_arr: Array = inst.get("popups") as Array
	popups_arr.append({"label": popup_label, "life": 1.0, "max_life": 1.25})
	inst.set("_reduce_motion_on", true)
	var popup_y_before: float = popup_label.position.y
	inst.call("_update_popups", 0.1)
	expect_eq(popup_label.position.y, popup_y_before, "popup_static_under_reduce_motion")
	popups_arr.remove_at(0)
	popup_label.free()
	var popup_layer_node := Control.new()
	inst.set("popup_layer", popup_layer_node)
	inst.set("_reduce_motion_on", false)
	for i: int in 8:
		inst.call("_spawn_popup", "+Rp1.000")
	expect((inst.get("popups") as Array).size() <= 6, "popups_capped")
	popup_layer_node.free()
	inst.free()
	return true


func test_miss_feedback() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	var seen: Array[String] = []
	world.feedback.connect(func(kind: String) -> void: seen.append(kind))
	world.add_packages_for_test(3)
	world.debug_spawn_house(-1, 50.0)
	world.set_player_lane_for_test(-1)
	expect(not bool(world.call("_try_deliver", -1)), "miss_early_throw_rejected")
	expect(seen.has("miss"), "miss_early_throw_plays_miss")
	seen.clear()
	world.set_player_lane_for_test(0)
	expect(not bool(world.call("_try_deliver", -1)), "miss_wrong_lane_rejected")
	expect(seen.has("miss"), "miss_wrong_lane_plays_miss")
	world.set_player_lane_for_test(-1)
	seen.clear()
	world.queue_free()
	var late_world: GameWorld = _make_world()
	late_world.start_run()
	var late_seen: Array[String] = []
	late_world.feedback.connect(func(kind: String) -> void: late_seen.append(kind))
	late_world.debug_spawn_house(1, 0.5)
	late_world.advance_simulation(0.1)
	expect(late_seen.has("miss"), "miss_passed_house_plays_miss")
	late_world.queue_free()
	return true


func test_input_buffering() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.try_jump()
	expect(not world.grounded, "buffer_first_jump_airborne")
	for i: int in 39:
		world.advance_simulation(1.0 / 60.0)
	world.try_jump()
	for i: int in 10:
		world.advance_simulation(1.0 / 60.0)
	expect(not world.grounded, "buffer_jump_rejumps_on_land")
	world.queue_free()
	var expiry_world: GameWorld = _make_world()
	expiry_world.start_run()
	var land_seen: Array[String] = []
	expiry_world.feedback.connect(func(kind: String) -> void: land_seen.append(kind))
	expiry_world.try_jump()
	for i: int in 36:
		expiry_world.advance_simulation(1.0 / 60.0)
	expiry_world.try_jump()
	for i: int in 20:
		expiry_world.advance_simulation(1.0 / 60.0)
	expect(expiry_world.grounded, "buffer_jump_expires_before_late_land")
	expect(land_seen.has("land"), "landing_plays_land_sound")
	expiry_world.queue_free()
	var slide_world: GameWorld = _make_world()
	slide_world.start_run()
	var slide_seen: Array[String] = []
	slide_world.feedback.connect(func(kind: String) -> void: slide_seen.append(kind))
	slide_world.try_jump()
	for i: int in 12:
		slide_world.advance_simulation(1.0 / 60.0)
	slide_seen.clear()
	slide_world.try_slide()
	expect_eq(slide_seen.count("slide"), 0, "airborne_slide_press_is_silent")
	for i: int in 18:
		slide_world.advance_simulation(1.0 / 60.0)
	expect(slide_world.grounded, "buffer_slide_slam_lands")
	expect(slide_world.is_sliding, "buffer_slide_runs_after_land")
	expect_eq(slide_seen.count("slide"), 1, "slide_sound_plays_once_on_land")
	slide_world.queue_free()
	return true


func test_spawn_invariants() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.tutorial_enabled = false
	for tier_distance: float in [100.0, 400.0, 1000.0, 3500.0]:
		world.distance_m = tier_distance
		world.rng.seed = 4242
		for spawn_index: int in 60:
			world.obstacles.clear()
			world.call("_spawn_obstacle_pattern")
			var types_by_lane: Dictionary = {}
			for obstacle_v: Variant in world.obstacles:
				var obstacle: Dictionary = obstacle_v as Dictionary
				types_by_lane[int(obstacle.get("lane", 99))] = int(obstacle.get("type", -1))
			var has_passable: bool = false
			for lane: int in [-1, 0, 1]:
				if not types_by_lane.has(lane) or int(types_by_lane[lane]) != GameWorld.ObstacleType.FULL:
					has_passable = true
			expect(has_passable, "spawn_pattern_has_passable_lane")
			for obstacle_v2: Variant in world.obstacles:
				var spawned_obstacle: Dictionary = obstacle_v2 as Dictionary
				if int(spawned_obstacle.get("type", -1)) == GameWorld.ObstacleType.CONTAINER:
					expect(spawned_obstacle.has("seed"), "container_spawn_has_seed")
	world.queue_free()
	var soak: GameWorld = _make_world()
	soak.rng.seed = 777
	soak.start_run()
	for step: int in 3600:
		soak.invincible_left = 5.0
		soak.advance_simulation(1.0 / 60.0)
		if step % 60 != 0:
			continue
		var row_fronts: Dictionary = {}
		for obstacle_v: Variant in soak.obstacles:
			var obstacle: Dictionary = obstacle_v as Dictionary
			var z_value: float = float(obstacle.get("z", 0.0))
			var row_id: int = int(obstacle.get("row", -1000000 - int(z_value * 10.0)))
			row_fronts[row_id] = minf(float(row_fronts.get(row_id, z_value)), z_value)
		var row_zs: Array[float] = []
		for row_id_v: Variant in row_fronts.keys():
			row_zs.append(float(row_fronts[row_id_v]))
		row_zs.sort()
		for row_index: int in range(row_zs.size() - 1):
			expect(row_zs[row_index + 1] - row_zs[row_index] >= 14.9, "soak_row_spacing")
	expect_eq(soak.state, GameWorld.State.RUNNING, "soak_run_survives")
	soak.queue_free()
	return true


func test_powerup_spawn_safety() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.debug_spawn_obstacle(GameWorld.ObstacleType.FULL, 1, GameConfig.SPAWN_DISTANCE)
	for seed_value: int in range(1, 51):
		world.powerups.clear()
		world.rng.seed = seed_value
		world.call("_spawn_powerup")
		var powerup: Dictionary = world.powerups[0] as Dictionary
		if int(powerup.get("lane", 0)) == 1:
			expect(absf(float(powerup.get("z", 0.0)) - GameConfig.SPAWN_DISTANCE) >= 7.0, "powerup_avoids_full_barrier")
	world.queue_free()
	return true


func test_gate_feedback() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	var seen: Array[String] = []
	world.feedback.connect(func(kind: String) -> void: seen.append(kind))
	world.distance_m = 499.9
	for i: int in 6:
		world.advance_simulation(1.0 / 60.0)
	expect(seen.has("gate"), "gate_crossing_plays_gate_feedback")
	world.queue_free()
	return true


func test_magnet_flyby() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("_collect_powerup", GameWorld.PowerKind.MAGNET)
	world.packages.append({"z": 14.0, "lane": 1, "lane_pos": 1.0, "special": false, "taken": false, "flying": false})
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	var flying_seen: bool = false
	for package_v: Variant in world.packages:
		var package: Dictionary = package_v as Dictionary
		if bool(package.get("flying", false)):
			flying_seen = true
	expect(flying_seen, "magnet_package_bends_into_flight")
	for i: int in 24:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.package_count, 1, "magnet_flying_package_collected")
	world.queue_free()
	return true


func test_airborne_crash() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("board_ready", false)
	world.set_player_lane_for_test(0)
	world.try_jump()
	for i: int in 6:
		world.advance_simulation(1.0 / 60.0)
	expect(not world.grounded, "airborne_crash_setup_airborne")
	world.debug_spawn_obstacle(GameWorld.ObstacleType.FULL, 0, 0.8)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.CRASHED, "airborne_crash_happens")
	expect(world.grounded, "airborne_crash_slams_to_ground")
	expect_eq(world.jump_height, 0.0, "airborne_crash_height_zeroed")
	world.queue_free()
	return true


func test_gate_preview_pick() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.distance_m = 430.0
	world.advance_simulation(1.0 / 60.0)
	var pending_v: Variant = world.get("pending_next_map")
	expect(pending_v != null, "gate_pending_map_exists")
	if pending_v == null:
		world.queue_free()
		return true
	var pending_map: int = int(pending_v)
	expect(pending_map != world.current_map_index, "gate_pending_map_differs")
	world.distance_m = 499.9
	for i: int in 6:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.current_map_index, pending_map, "gate_crossing_uses_pending_map")
	world.queue_free()
	return true


func test_storm_splashes() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_weather_index = 2
	world.try_slide()
	for i: int in 3:
		world.advance_simulation(1.0 / 60.0)
	expect(world.particles.size() > 0, "storm_spawns_splash_particles")
	world.queue_free()
	return true


func test_weather_shade_blend() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_time_index = 1
	world.current_weather_index = 0
	world._weather_fade = 0.0
	var base: Color = Color(0.5, 0.6, 0.7, 1.0)
	var clear_shade: Color = world.call("_shade", base) as Color
	world.current_weather_index = 2
	world._weather_fade = 0.0
	if world.get("_storm_fade") != null:
		world.set("_storm_fade", 0.0)
	var faded_shade: Color = world.call("_shade", base) as Color
	expect_eq(faded_shade, clear_shade, "weather_shade_starts_clear")
	world._weather_fade = 1.0
	if world.get("_storm_fade") != null:
		world.set("_storm_fade", 1.0)
	var storm_shade: Color = world.call("_shade", base) as Color
	expect(absf(storm_shade.r - 0.39) < 0.001 and absf(storm_shade.g - 0.492) < 0.001, "weather_shade_reaches_storm")
	world.queue_free()
	return true


func test_time_shade_blend() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_weather_index = 0
	world._weather_fade = 0.0
	if world.get("_storm_fade") != null:
		world.set("_storm_fade", 0.0)
	var base: Color = Color(0.5, 0.6, 0.7, 1.0)
	var evening_expected: Color = base.lerp(Color(1.0, 0.55, 0.25, 1.0), 0.22)
	world.current_time_index = 1
	world.distance_m = 340.0
	expect_eq(world.call("_shade", base) as Color, base, "time_shade_noon_identity")
	world.distance_m = 399.0
	var late_shade: Color = world.call("_shade", base) as Color
	expect(absf(late_shade.r - evening_expected.r) < 0.01 and absf(late_shade.g - evening_expected.g) < 0.01 and absf(late_shade.b - evening_expected.b) < 0.01, "time_shade_blends_to_evening")
	world.current_time_index = 2
	world.distance_m = 400.0
	var boundary_shade: Color = world.call("_shade", base) as Color
	expect(absf(boundary_shade.r - late_shade.r) < 0.01 and absf(boundary_shade.g - late_shade.g) < 0.01, "time_shade_continuous_at_boundary")
	world.queue_free()
	return true


func test_night_view_blend() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_time_index = 1
	world.distance_m = 340.0
	expect_eq(float(world.call("_effective_view")), GameConfig.VIEW_DISTANCE, "view_day_full")
	world.current_time_index = 2
	world.distance_m = 370.0
	expect(absf(float(world.call("_effective_view")) - 62.5) < 0.01, "view_halfway_to_night")
	world.current_time_index = 3
	world.distance_m = 10.0
	expect_eq(float(world.call("_effective_view")), GameConfig.NIGHT_VIEW_DISTANCE, "view_night_full")
	world.queue_free()
	return true


func test_container_surface() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("debug_spawn_obstacle", 3, 0, 14.0)
	for i: int in 90:
		world.advance_simulation(1.0 / 60.0)
	expect(world.grounded, "container_ramp_leaves_player_grounded")
	var surface_v: Variant = world.get("surface_height")
	expect(surface_v != null, "container_surface_exists")
	if surface_v != null:
		expect(absf(float(surface_v) - 1.2) < 0.01, "container_top_height")
	for i: int in 40:
		world.advance_simulation(1.0 / 60.0)
	expect(world.grounded, "container_drop_lands_grounded")
	if surface_v != null:
		expect_eq(float(world.get("surface_height")), 0.0, "container_surface_back_to_zero")
	world.queue_free()
	var side_world: GameWorld = _make_world()
	side_world.start_run()
	side_world.set("board_ready", false)
	side_world.set_player_lane_for_test(0)
	side_world.call("debug_spawn_obstacle", 3, 0, 2.0)
	for i: int in 4:
		side_world.advance_simulation(1.0 / 60.0)
	expect_eq(side_world.state, GameWorld.State.CRASHED, "container_side_entry_crashes")
	side_world.queue_free()
	return true


func test_drone_and_sneakers() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("_collect_powerup", 3)
	var fly_v: Variant = world.get("fly_left")
	expect(fly_v != null, "drone_fly_left_exists")
	if fly_v == null:
		world.queue_free()
		return true
	expect(float(fly_v) > 0.0, "drone_active")
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect(float(world.get("fly_height")) > 2.0, "drone_rises_high")
	world.call("debug_spawn_obstacle", GameWorld.ObstacleType.FULL, 0, 0.8)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.RUNNING, "drone_flies_over_full")
	world.queue_free()
	var shoe_world: GameWorld = _make_world()
	shoe_world.start_run()
	shoe_world.call("_collect_powerup", 4)
	var shoe_v: Variant = shoe_world.get("sneakers_left")
	expect(shoe_v != null, "sneakers_left_exists")
	if shoe_v != null:
		expect(float(shoe_v) > 0.0, "sneakers_active")
		shoe_world.try_jump()
		expect(shoe_world.vertical_velocity > GameConfig.JUMP_VELOCITY, "sneakers_jump_higher")
	shoe_world.queue_free()
	return true


func test_mystery_rewards() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	var key_seen: Array = []
	if world.has_signal("key_gained"):
		world.key_gained.connect(func(amount: int) -> void: key_seen.append(amount))
	var outcomes: Dictionary = {}
	for seed_value: int in range(1, 31):
		world.rng.seed = seed_value * 7 + 1
		world.invincible_left = 0.0
		world.shield_active = false
		world.magnet_left = 0.0
		world.money_run = 0
		key_seen.clear()
		world.call("_collect_powerup", 5)
		if world.money_run > 0:
			outcomes["money"] = true
		elif not key_seen.is_empty():
			outcomes["key"] = true
		elif world.invincible_left > 0.0 or world.shield_active or world.magnet_left > 0.0:
			outcomes["power"] = true
	expect(outcomes.size() >= 2, "mystery_outcomes_vary")
	world.queue_free()
	return true


func test_streak_multiplier() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.packages.append({"z": 2.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false})
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.package_count, 1, "streak_setup_package_collected")
	var streak_v: Variant = world.get("streak_count")
	expect(streak_v != null, "streak_count_exists")
	if streak_v == null:
		world.queue_free()
		return true
	expect_eq(int(streak_v), 1, "streak_first_pickup")
	world.set("streak_count", 20)
	world.add_packages_for_test(5)
	world.debug_spawn_house(-1, 30.0)
	world.set_player_lane_for_test(-1)
	expect(bool(world.call("_try_deliver", -1)), "streak_delivery_works")
	expect_eq(world.money_run, 15000, "streak_delivery_doubled")
	world.queue_free()
	var cap_world: GameWorld = _make_world()
	cap_world.start_run()
	cap_world.set_player_lane_for_test(0)
	cap_world.add_packages_for_test(GameConfig.MAX_PACKAGES)
	cap_world.packages.append({"z": 2.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 0.0})
	for i: int in 12:
		cap_world.advance_simulation(1.0 / 60.0)
	expect_eq(int(cap_world.get("streak_count")), 0, "streak_not_bumped_at_cap")
	cap_world.queue_free()
	return true


func test_daily_reward() -> bool:
	var script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.set("save_path", "user://test_serantau_daily.json")
	inst.call("reset_all")
	expect(inst.has_method("claim_daily_reward"), "daily_method_exists")
	if inst.has_method("claim_daily_reward"):
		expect_eq(int(inst.call("claim_daily_reward")), 1, "daily_first_claim")
		expect_eq(int(inst.call("claim_daily_reward")), 0, "daily_same_day_none")
		expect_eq(int(inst.call("get_keys")), 1, "daily_keys_granted")
	inst.free()
	return true


func test_drone_collect_gates() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("_collect_powerup", 3)
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect(float(world.get("fly_height")) > 2.0, "drone_gate_setup_high")
	world.packages.append({"z": 2.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 0.0})
	world.powerups.append({"z": 2.0, "lane": 0, "kind": 3, "taken": false})
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.package_count, 0, "drone_skips_ground_package")
	expect(float(world.get("fly_left")) < 3.9, "drone_skips_ground_powerup")
	world.queue_free()
	return true


func test_container_top_collect() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("debug_spawn_obstacle", 3, 0, 14.0)
	world.packages.append({"z": 8.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 1.2})
	for i: int in 90:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.package_count, 1, "container_top_package_collected")
	world.queue_free()
	return true


func test_container_break_drops_package() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("_collect_powerup", GameWorld.PowerKind.SHIELD)
	world.call("debug_spawn_obstacle", 3, 0, 2.0)
	world.packages.append({"z": 1.5, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 1.2})
	for i: int in 3:
		world.advance_simulation(1.0 / 60.0)
	expect(not world.shield_active, "container_break_consumes_shield")
	var top_package: Dictionary = world.packages[0] as Dictionary
	expect_eq(float(top_package.get("surface", -1.0)), 0.0, "broken_container_drops_top_package")
	world.queue_free()
	return true


func test_container_collect_gates() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("debug_spawn_obstacle", 3, 0, 14.0)
	for i: int in 63:
		world.advance_simulation(1.0 / 60.0)
	expect(absf(float(world.get("surface_height")) - 1.2) < 0.01, "roof_gate_setup_on_top")
	world.packages.append({"z": 2.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 0.0})
	world.powerups.append({"z": 2.0, "lane": 0, "kind": 0, "taken": false})
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.package_count, 0, "roof_skips_ground_package")
	expect_eq(world.invincible_left, 0.0, "roof_skips_ground_powerup")
	world.queue_free()
	return true


func test_container_skill_streaks() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.call("debug_spawn_obstacle", 3, 0, 14.0)
	for i: int in 38:
		world.advance_simulation(1.0 / 60.0)
	world.try_jump()
	for i: int in 50:
		world.advance_simulation(1.0 / 60.0)
	expect(world.grounded, "roof_landing_grounded")
	expect(absf(float(world.get("surface_height")) - 1.2) < 0.01, "roof_landing_on_top")
	expect(int(world.get("streak_count")) >= 1, "roof_landing_bumps_streak")
	world.queue_free()
	var near_world: GameWorld = _make_world()
	near_world.start_run()
	near_world.set_player_lane_for_test(0)
	near_world.call("debug_spawn_obstacle", 3, 1, 0.8)
	for i: int in 10:
		near_world.advance_simulation(1.0 / 60.0)
	expect(int(near_world.get("streak_count")) >= 1, "container_near_miss_bumps_streak")
	near_world.queue_free()
	return true


func test_prop_variety() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.rng.seed = 99
	for i: int in 200:
		world.call("_spawn_prop")
	var kinds_seen: Dictionary = {}
	for prop_v: Variant in world.props:
		kinds_seen[String((prop_v as Dictionary).get("kind", ""))] = true
	expect(kinds_seen.has("wall"), "prop_wall_spawned")
	expect(kinds_seen.has("gantry"), "prop_gantry_spawned")
	world.queue_free()
	return true


func test_opening_chase_and_board() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	expect(world.get("chase_active") == true, "chase_active_at_run_start")
	expect(world.get("board_ready") == true, "board_ready_at_run_start")
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.RUNNING, "board_saves_first_crash")
	expect(world.get("board_ready") != true, "board_consumed_on_crash")
	expect(world.invincible_left > 0.0, "board_grants_short_invincibility")
	world.set("board_charge", 24)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 1, 2.0)
	world.packages.append({"z": 2.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 0.0})
	for i: int in 10:
		world.advance_simulation(1.0 / 60.0)
	expect(world.get("board_ready") == true, "board_recharges_from_packages")
	world.set("board_ready", false)
	world.set("invincible_left", 0.0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.CRASHED, "second_crash_ends_run")
	expect(world.get("caught") == true, "crash_during_chase_is_caught")
	world.queue_free()
	var escape_world: GameWorld = _make_world()
	escape_world.start_run()
	escape_world.set("distance_m", 119.0)
	for i: int in 30:
		escape_world.advance_simulation(1.0 / 60.0)
	expect(escape_world.get("chase_active") != true, "chase_ends_after_safe_distance")
	escape_world.queue_free()
	return true


func test_moving_truck_and_freight_patterns() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("board_ready", false)
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(4, 1, 20.0)
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	var truck_z: float = 20.0
	for obstacle_v: Variant in world.obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("type", -1)) == 4:
			truck_z = float(obstacle.get("z", 20.0))
	expect(truck_z <= 13.6, "truck_moves_toward_player")
	world.debug_spawn_obstacle(4, 0, 2.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.CRASHED, "truck_same_lane_crashes")
	world.queue_free()
	var freight_world: GameWorld = _make_world()
	freight_world.start_run()
	if freight_world.has_method("_spawn_freight_lane"):
		freight_world.call("_spawn_freight_lane", 0, GameConfig.SPAWN_DISTANCE)
	var far_zs: Array[float] = []
	for obstacle_v: Variant in freight_world.obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("type", -1)) == GameWorld.ObstacleType.CONTAINER and int(obstacle.get("lane", 99)) == 0:
			far_zs.append(float(obstacle.get("z", 0.0)))
	far_zs.sort()
	expect_eq(far_zs.size(), 2, "freight_lane_has_two_cars")
	if far_zs.size() == 2:
		expect(absf(far_zs[1] - far_zs[0] - (GameConfig.CONTAINER_LEN + GameConfig.FREIGHT_GAP_METERS)) < 0.01, "freight_cars_have_small_gap")
	freight_world.queue_free()
	var shape_world: GameWorld = _make_world()
	shape_world.start_run()
	shape_world.rng.seed = 4242
	var shaped_found: bool = false
	for attempt: int in 40:
		shape_world.obstacles.clear()
		shape_world.packages.clear()
		shape_world.call("_spawn_package_group")
		for package_v: Variant in shape_world.packages:
			var package: Dictionary = package_v as Dictionary
			var lane_pos: float = float(package.get("lane_pos", 0.0))
			var surface: float = float(package.get("surface", 0.0))
			if absf(lane_pos - roundf(lane_pos)) > 0.01 or (surface > 0.2 and surface < 1.1):
				shaped_found = true
	expect(shaped_found, "package_groups_include_shaped_routes")
	shape_world.queue_free()
	var pool_world: GameWorld = _make_world()
	pool_world.start_run()
	pool_world.distance_m = 900.0
	var pool_values: Array = []
	for pattern_v: Variant in pool_world.call("_pattern_pool") as Array:
		for value_v: Variant in pattern_v as Array:
			pool_values.append(int(value_v))
	expect(pool_values.has(4), "late_pool_includes_truck")
	expect(pool_values.has(5), "late_pool_includes_freight")
	pool_world.queue_free()
	return true


func test_courier_upgrades_and_multiplier() -> bool:
	var nadia: Dictionary = GameConfig.shop_item("courier_nadia")
	expect(not nadia.is_empty(), "courier_nadia_exists")
	expect_eq(String(nadia.get("category", "")), "courier", "courier_nadia_category")
	var script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.set("save_path", "user://test_serantau_upgrades.json")
	inst.call("reset_all")
	inst.call("add_money", 600000)
	expect(bool(inst.call("buy_cosmetic", "courier_nadia")), "courier_buy")
	expect_eq(String(inst.call("equipped_id", "courier")), "courier_nadia", "courier_equipped")
	expect(inst.has_method("upgrade_level"), "upgrade_level_exists")
	expect(inst.has_method("buy_upgrade"), "buy_upgrade_exists")
	if inst.has_method("upgrade_level") and inst.has_method("buy_upgrade"):
		expect_eq(int(inst.call("upgrade_level", "magnet")), 1, "upgrade_starts_level_one")
		expect(bool(inst.call("buy_upgrade", "magnet")), "upgrade_buy_first")
		expect_eq(int(inst.call("upgrade_level", "magnet")), 2, "upgrade_level_two")
		for i: int in 3:
			inst.call("buy_upgrade", "magnet")
		expect_eq(int(inst.call("upgrade_level", "magnet")), 5, "upgrade_level_max")
		expect(not bool(inst.call("buy_upgrade", "magnet")), "upgrade_max_blocked")
	expect(inst.has_method("get_score_multiplier"), "score_multiplier_exists")
	if inst.has_method("get_score_multiplier"):
		expect_eq(float(inst.call("get_score_multiplier")), 1.0, "score_multiplier_starts_x1")
		var save_dict: Dictionary = inst.get("data") as Dictionary
		save_dict["completed_missions"] = 40
		expect_eq(float(inst.call("get_score_multiplier")), 5.0, "score_multiplier_caps_x5")
		save_dict["completed_missions"] = 0
	var save_data_dict: Dictionary = inst.get("data") as Dictionary
	save_data_dict["daily_last_date"] = _yesterday_local()
	save_data_dict["daily_streak"] = 6
	save_data_dict["wallet"] = 0
	var daily_keys: int = int(inst.call("claim_daily_reward"))
	expect_eq(daily_keys, 5, "daily_day_seven_keys")
	expect_eq(int(inst.call("get_wallet")), 25000, "daily_day_seven_money_bonus")
	inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	expect(world.has_method("set_upgrade_levels"), "world_upgrade_levels_exist")
	if world.has_method("set_upgrade_levels"):
		world.call("set_upgrade_levels", {"magnet": 3, "sneakers": 2, "drone": 4, "ojek": 5, "board": 3})
		world.call("_collect_powerup", GameWorld.PowerKind.MAGNET)
		expect_eq(world.magnet_left, 10.0, "upgrade_magnet_duration")
		world.call("_collect_powerup", GameWorld.PowerKind.SNEAKERS)
		expect_eq(world.sneakers_left, 7.0, "upgrade_sneakers_duration")
		world.call("_collect_powerup", GameWorld.PowerKind.DRONE)
		expect_eq(world.fly_left, 5.5, "upgrade_drone_duration")
		world.call("_collect_powerup", GameWorld.PowerKind.OJEK)
		expect_eq(world.invincible_left, 9.0, "upgrade_ojek_duration")
		expect_eq(int(world.get_hud_state().get("board_needed", 0)), 19, "upgrade_board_recharge")
	world.set("distance_m", 100.0)
	world.money_run = 0
	if world.has_method("set_permanent_score_multiplier"):
		world.call("set_permanent_score_multiplier", 2.0)
		expect_eq(world.get_score(), 200, "permanent_score_multiplier_applies")
	else:
		expect(false, "permanent_score_multiplier_exists")
	world.queue_free()
	return true


func test_yogyakarta_and_tour() -> bool:
	var map: Dictionary = GameConfig.map_data(3)
	expect_eq(String(map.get("id", "")), "yogyakarta", "yogyakarta_map_id")
	expect_eq(String(map.get("special_name", "")), "Gudeg", "yogyakarta_special_food")
	var bandung: Dictionary = GameConfig.map_data(4)
	expect_eq(String(bandung.get("id", "")), "bandung", "bandung_map_id")
	expect_eq(String(bandung.get("special_name", "")), "Batagor", "bandung_special_food")
	var palembang: Dictionary = GameConfig.map_data(6)
	expect_eq(String(palembang.get("id", "")), "palembang", "palembang_map_id")
	expect_eq(String(palembang.get("special_name", "")), "Pempek", "palembang_special_food")
	var sari: Dictionary = GameConfig.shop_item("courier_sari")
	var sari_accent: Color = sari.get("color_b", Color.BLACK) as Color
	expect(sari_accent.r > 0.9 and sari_accent.g > 0.85 and sari_accent.b > 0.7, "sari_hijab_cream_accent")
	var script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.set("save_path", "user://test_serantau_tour.json")
	inst.call("reset_all")
	expect(inst.has_method("record_tour_run"), "tour_record_exists")
	if inst.has_method("record_tour_run"):
		inst.call("record_tour_run", 1234)
		expect_eq(int((inst.get("data") as Dictionary).get("tour_best_score", 0)), 1234, "tour_best_recorded")
		inst.call("record_tour_run", 1000)
		expect_eq(int((inst.get("data") as Dictionary).get("tour_best_score", 0)), 1234, "tour_best_kept_same_week")
		var week_now: int = int(inst.call("tour_week_number"))
		(inst.get("data") as Dictionary)["tour_week"] = week_now - 1
		inst.call("record_tour_run", 500)
		expect_eq(int((inst.get("data") as Dictionary).get("tour_best_score", 0)), 500, "tour_best_resets_new_week")
	inst.free()
	var world: GameWorld = _make_world()
	expect(world.has_method("set_tour_mode"), "world_tour_mode_exists")
	if world.has_method("set_tour_mode"):
		world.call("set_tour_mode", true, 12345)
	world.start_run()
	expect(world.get("tour_mode") == true, "tour_mode_active")
	expect_eq(world.current_map_index, 3, "tour_starts_yogyakarta")
	world.queue_free()
	var first: GameWorld = _make_world()
	if first.has_method("set_tour_mode"):
		first.call("set_tour_mode", true, 777)
	first.start_run()
	first.set("tutorial_enabled", false)
	first.obstacles.clear()
	first.call("_spawn_obstacle_pattern")
	var first_types: Array = []
	for obstacle_v: Variant in first.obstacles:
		first_types.append(int((obstacle_v as Dictionary).get("type", -1)) * 10 + int((obstacle_v as Dictionary).get("lane", 0)) + 5)
	first.queue_free()
	var second: GameWorld = _make_world()
	if second.has_method("set_tour_mode"):
		second.call("set_tour_mode", true, 777)
	second.start_run()
	second.set("tutorial_enabled", false)
	second.obstacles.clear()
	second.call("_spawn_obstacle_pattern")
	var second_types: Array = []
	for obstacle_v: Variant in second.obstacles:
		second_types.append(int((obstacle_v as Dictionary).get("type", -1)) * 10 + int((obstacle_v as Dictionary).get("lane", 0)) + 5)
	expect_eq(second_types, first_types, "tour_seed_deterministic_pattern")
	second.queue_free()
	return true


func test_final_polish_feedback() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	var stumble_v: Variant = world.get("stumble_left")
	expect(stumble_v != null and float(stumble_v) > 0.0, "board_break_stumbles_player")
	world.queue_free()
	var near_world: GameWorld = _make_world()
	near_world.start_run()
	near_world.set_player_lane_for_test(0)
	near_world.debug_spawn_obstacle(GameWorld.ObstacleType.CONTAINER, 1, 0.8)
	for i: int in 10:
		near_world.advance_simulation(1.0 / 60.0)
	expect(near_world.shake_left > 0.0, "near_miss_camera_kick")
	near_world.queue_free()
	var script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var inst: Node = script.new() as Node
	inst.call("build_streams")
	expect(inst.has_method("set_music_intensity"), "music_intensity_exists")
	expect(inst.has_method("play_with_pitch"), "play_with_pitch_exists")
	if inst.has_method("set_music_intensity"):
		inst.call("set_music_intensity", 2)
		var intense_player: AudioStreamPlayer = inst.get("music_player") as AudioStreamPlayer
		expect(absf(intense_player.pitch_scale - 1.05) < 0.001, "music_intensity_raises_pitch")
		inst.call("set_music_intensity", 0)
		expect_eq(intense_player.pitch_scale, 1.0, "music_intensity_base_pitch")
	if inst.has_method("play_with_pitch"):
		if (inst.get("players") as Array).is_empty():
			inst.call("_ready")
		inst.call("play_with_pitch", "pickup", 1.2)
		var pitch_seen: bool = false
		for player_v: Variant in inst.get("players") as Array:
			if is_equal_approx((player_v as AudioStreamPlayer).pitch_scale, 1.2):
				pitch_seen = true
		expect(pitch_seen, "pickup_pitch_override_applies")
	inst.free()
	return true


func test_shop_filters_and_hud_polish() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("set_shop_filter"), "shop_filter_exists")
	if main_inst.has_method("set_shop_filter"):
		main_inst.call("set_shop_filter", "courier")
		expect(bool(main_inst.call("_shop_item_visible", "courier")), "shop_filter_shows_courier")
		expect(not bool(main_inst.call("_shop_item_visible", "uniform")), "shop_filter_hides_uniform")
		main_inst.call("set_shop_filter", "upgrade")
		expect(not bool(main_inst.call("_shop_item_visible", "board")), "shop_filter_upgrade_hides_cosmetic")
		main_inst.call("set_shop_filter", "all")
		expect(bool(main_inst.call("_shop_item_visible", "cap")), "shop_filter_all_shows_cap")
	expect(main_inst.has_method("_step_sound_for_map"), "step_sound_picker_exists")
	if main_inst.has_method("_step_sound_for_map"):
		expect_eq(String(main_inst.call("_step_sound_for_map", 2)), "step_surabaya", "step_sound_surabaya")
		expect_eq(String(main_inst.call("_step_sound_for_map", 3)), "step_yogyakarta", "step_sound_yogyakarta")
	main_inst.free()
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var save_inst: Node = save_script.new() as Node
	save_inst.set("save_path", "user://test_serantau_daily_bonus.json")
	save_inst.call("reset_all")
	expect(save_inst.has_method("daily_bonus_money"), "daily_bonus_helper_exists")
	if save_inst.has_method("daily_bonus_money"):
		expect_eq(int(save_inst.call("daily_bonus_money", 3)), 5000, "daily_bonus_day_three")
		expect_eq(int(save_inst.call("daily_bonus_money", 7)), 25000, "daily_bonus_day_seven")
		expect_eq(int(save_inst.call("daily_bonus_money", 10)), 5000, "daily_bonus_day_ten_cycle")
	save_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	var streams: Dictionary = sound_inst.get("streams") as Dictionary
	expect(streams.has("step_surabaya"), "sound_step_surabaya")
	expect(streams.has("step_yogyakarta"), "sound_step_yogyakarta")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_permanent_score_multiplier(2.5)
	expect_eq(float(world.get_hud_state().get("score_mult", 0.0)), 2.5, "hud_score_multiplier")
	world.queue_free()
	return true


func test_tour_determinism_and_hud_bits() -> bool:
	var noisy: GameWorld = _make_world()
	noisy.set_tour_mode(true, 777)
	noisy.start_run()
	noisy.set("tutorial_enabled", false)
	noisy.set("distance_m", 900.0)
	for i: int in 25:
		noisy.call("_spawn_prop")
	noisy.props.clear()
	noisy.obstacles.clear()
	noisy.call("_spawn_obstacle_pattern")
	var noisy_types: Array = []
	for obstacle_v: Variant in noisy.obstacles:
		noisy_types.append(int((obstacle_v as Dictionary).get("type", -1)))
	noisy.queue_free()
	var quiet: GameWorld = _make_world()
	quiet.set_tour_mode(true, 777)
	quiet.start_run()
	quiet.set("tutorial_enabled", false)
	quiet.set("distance_m", 900.0)
	quiet.obstacles.clear()
	quiet.call("_spawn_obstacle_pattern")
	var quiet_types: Array = []
	for obstacle_v: Variant in quiet.obstacles:
		quiet_types.append(int((obstacle_v as Dictionary).get("type", -1)))
	expect_eq(quiet_types, noisy_types, "tour_pattern_ignores_other_rng_use")
	expect(quiet.has_method("_tour_gap_seconds"), "tour_gap_helper_exists")
	if quiet.has_method("_tour_gap_seconds"):
		var gap_a: float = float(quiet.call("_tour_gap_seconds"))
		quiet.rng.seed = 999999
		var gap_b: float = float(quiet.call("_tour_gap_seconds"))
		expect_eq(gap_b, gap_a, "tour_gap_ignores_shared_rng")
	quiet.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_hud_bits_text"), "hud_bits_helper_exists")
	if main_inst.has_method("_hud_bits_text"):
		var hud: Dictionary = {"chase": true, "board_ready": false, "board_charge": 3, "board_needed": 25, "shield": true, "invincible_left": 0.0, "magnet_left": 0.0, "fly_left": 0.0, "sneakers_left": 0.0, "streak_mult": 1.5, "score_mult": 2.5}
		var bits: String = String(main_inst.call("_hud_bits_text", hud))
		expect(bits.contains("Dikejar!"), "hud_bits_short_chase")
		expect(bits.contains("Skor x2,5"), "hud_bits_score_multiplier")
		expect(not bits.contains("satpam"), "hud_bits_no_long_chase_text")
	main_inst.free()
	return true


func test_mission_bars_step_and_horn() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 4)), "step_bandung", "step_sound_bandung")
	expect(main_inst.has_method("_mission_progress_fraction"), "mission_bar_helper_exists")
	if main_inst.has_method("_mission_progress_fraction"):
		expect(absf(float(main_inst.call("_mission_progress_fraction", 250, 2000)) - 0.125) < 0.001, "mission_bar_fraction")
		expect_eq(float(main_inst.call("_mission_progress_fraction", 3000, 2000)), 1.0, "mission_bar_clamps_full")
		expect_eq(float(main_inst.call("_mission_progress_fraction", 5, 0)), 0.0, "mission_bar_zero_target")
	var food_script: GDScript = main_script
	var surabaya_icon: Variant = food_script.FoodIcon.new("surabaya", true)
	var unknown_icon: Variant = food_script.FoodIcon.new("tidak_ada", true)
	if surabaya_icon.has_method("uses_food_silhouette"):
		expect(bool(surabaya_icon.call("uses_food_silhouette")), "locked_surabaya_uses_food_silhouette")
		expect(not bool(unknown_icon.call("uses_food_silhouette")), "unknown_food_uses_mystery_box")
	else:
		expect(false, "food_silhouette_helper_exists")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_bandung"), "sound_step_bandung")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	var seen: Array[String] = []
	world.feedback.connect(func(kind: String) -> void: seen.append(kind))
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(4, 1, 50.0)
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(seen.count("horn"), 0, "horn_silent_when_truck_far")
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(seen.count("horn"), 1, "horn_when_truck_near")
	world.queue_free()
	return true


func test_rain_ambience_and_hud_weather() -> bool:
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("_ready")
	var streams: Dictionary = sound_inst.get("streams") as Dictionary
	expect(streams.has("rain_ambient"), "sound_rain_ambient")
	expect(sound_inst.has_method("set_rain_intensity"), "rain_intensity_exists")
	if sound_inst.has_method("set_rain_intensity"):
		sound_inst.call("set_rain_intensity", 2)
		expect_eq(int(sound_inst.get("rain_level")), 2, "rain_level_storm")
		sound_inst.call("set_rain_intensity", 0)
		expect_eq(int(sound_inst.get("rain_level")), 0, "rain_level_off")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_weather_index = 2
	expect_eq(int(world.get_hud_state().get("weather_index", -1)), 2, "hud_weather_index")
	world.queue_free()
	return true


func test_semarang_milestones_and_daily_label() -> bool:
	var semarang: Dictionary = GameConfig.map_data(5)
	expect_eq(String(semarang.get("id", "")), "semarang", "semarang_map_id")
	expect_eq(String(semarang.get("special_name", "")), "Lumpia", "semarang_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 5)), "step_semarang", "step_sound_semarang")
	expect_eq(String(main_inst.call("_step_sound_for_map", 6)), "step_palembang", "step_sound_palembang")
	expect(main_inst.has_method("_daily_streak_label"), "daily_label_helper_exists")
	if main_inst.has_method("_daily_streak_label"):
		expect_eq(String(main_inst.call("_daily_streak_label", 3)), "Streak harian: 3 hari", "daily_label_day_three")
		expect_eq(String(main_inst.call("_daily_streak_label", 0)), "", "daily_label_empty_zero")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_semarang"), "sound_step_semarang")
	expect((sound_inst.get("streams") as Dictionary).has("step_palembang"), "sound_step_palembang")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("banner_left", 0.0)
	world.set("distance_m", 1000.0)
	world.call("_update_map_time_weather", 0.016)
	expect(String(world.get("banner_text")).contains("1000"), "milestone_banner_1000m")
	expect(String(world.get("banner_text")).contains("Selamat datang"), "milestone_combines_gate_banner")
	expect(world.has_method("_area_tint"), "area_tint_helper_exists")
	if world.has_method("_area_tint"):
		world.current_map_index = 5
		var tinted: Color = world.call("_area_tint", Color(0.42, 0.44, 0.50, 1.0), 0.5) as Color
		expect(tinted.r != 0.42 or tinted.g != 0.44, "area_tint_changes_color")
	world.queue_free()
	return true


func test_makassar_and_area_music() -> bool:
	var makassar: Dictionary = GameConfig.map_data(7)
	expect_eq(String(makassar.get("id", "")), "makassar", "makassar_map_id")
	expect_eq(String(makassar.get("special_name", "")), "Coto Makassar", "makassar_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 7)), "step_makassar", "step_sound_makassar")
	expect(main_inst.has_method("_music_variant_for"), "music_variant_helper_exists")
	if main_inst.has_method("_music_variant_for"):
		expect_eq(int(main_inst.call("_music_variant_for", 0, 0)), 0, "music_variant_origin")
		expect_eq(int(main_inst.call("_music_variant_for", 3, 5)), 0, "music_variant_wraps_by_area")
		expect_eq(int(main_inst.call("_music_variant_for", 1, 2)), 3, "music_variant_area_plus_time")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_makassar"), "sound_step_makassar")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_map_index = 7
	expect_eq(int(world.get_hud_state().get("map_index", -1)), 7, "hud_map_index")
	world.queue_free()
	return true


func test_bali_and_accent_cache() -> bool:
	var bali: Dictionary = GameConfig.map_data(8)
	expect_eq(String(bali.get("id", "")), "bali", "bali_map_id")
	expect_eq(String(bali.get("special_name", "")), "Sate Lilit", "bali_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 8)), "step_bali", "step_sound_bali")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_bali"), "sound_step_bali")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	expect(world.has_method("_map_accent"), "map_accent_helper_exists")
	if world.has_method("_map_accent"):
		world.current_map_index = 5
		var semarang_accent: Color = world.call("_map_accent") as Color
		world.current_map_index = 7
		var makassar_accent: Color = world.call("_map_accent") as Color
		expect(makassar_accent != semarang_accent, "map_accent_updates_with_area")
	world.queue_free()
	return true


func test_lombok_and_area_bests() -> bool:
	var lombok: Dictionary = GameConfig.map_data(9)
	expect_eq(String(lombok.get("id", "")), "lombok", "lombok_map_id")
	expect_eq(String(lombok.get("special_name", "")), "Ayam Taliwang", "lombok_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 9)), "step_lombok", "step_sound_lombok")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_lombok"), "sound_step_lombok")
	sound_inst.free()
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_map_index = 9
	for i: int in 60:
		world.advance_simulation(1.0 / 60.0)
	var stats: Dictionary = world.get_run_stats()
	var area_distances: Dictionary = stats.get("area_distances", {}) as Dictionary
	expect(float(area_distances.get(9, area_distances.get("9", 0.0))) > 5.0, "area_distance_tracked_lombok")
	world.queue_free()
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var save_inst: Node = save_script.new() as Node
	save_inst.set("save_path", "user://test_serantau_area_bests.json")
	save_inst.call("reset_all")
	save_inst.call("record_run", 100, 900, 1, 3, 0, 0, {9: 900.0, 0: 250.0})
	var bests: Dictionary = (save_inst.get("data") as Dictionary).get("area_best_distance", {}) as Dictionary
	expect_eq(int(bests.get("lombok", 0)), 900, "area_best_lombok_saved")
	expect_eq(int(bests.get("bukittinggi", 0)), 250, "area_best_bukittinggi_saved")
	save_inst.call("record_run", 50, 300, 0, 0, 0, 0, {9: 300.0})
	bests = (save_inst.get("data") as Dictionary).get("area_best_distance", {}) as Dictionary
	expect_eq(int(bests.get("lombok", 0)), 900, "area_best_keeps_maximum")
	save_inst.free()
	return true


func test_rotating_tour_area() -> bool:
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var save_inst: Node = save_script.new() as Node
	save_inst.set("save_path", "user://test_serantau_tour_area.json")
	save_inst.call("reset_all")
	expect(save_inst.has_method("tour_map_index"), "tour_map_index_exists")
	if save_inst.has_method("tour_map_index"):
		var expected_area: int = int(save_inst.call("tour_week_number")) % GameConfig.map_count()
		expect_eq(int(save_inst.call("tour_map_index")), expected_area, "tour_map_rotates_by_week")
	save_inst.free()
	var world: GameWorld = _make_world()
	world.call("set_tour_mode", true, 4242, 8)
	world.start_run()
	expect_eq(world.current_map_index, 8, "tour_starts_in_given_area")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_tour_label_text"), "tour_label_helper_exists")
	if main_inst.has_method("_tour_label_text"):
		expect_eq(String(main_inst.call("_tour_label_text", true, 1234, "Bandung")), "Tur minggu ini (Bandung): rekor 1234", "tour_label_with_record")
		expect_eq(String(main_inst.call("_tour_label_text", false, 0, "Bandung")), "Tur minggu ini (Bandung): belum ada rekor", "tour_label_without_record")
	main_inst.free()
	return true


func test_medan_and_tour_area_bests() -> bool:
	var medan: Dictionary = GameConfig.map_data(10)
	expect_eq(String(medan.get("id", "")), "medan", "medan_map_id")
	expect_eq(String(medan.get("special_name", "")), "Bika Ambon", "medan_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 10)), "step_medan", "step_sound_medan")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_medan"), "sound_step_medan")
	sound_inst.free()
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var save_inst: Node = save_script.new() as Node
	save_inst.set("save_path", "user://test_serantau_tour_bests.json")
	save_inst.call("reset_all")
	expect(save_inst.has_method("tour_best_for_area"), "tour_best_for_area_exists")
	if save_inst.has_method("tour_best_for_area"):
		save_inst.call("record_tour_run", 800, "medan")
		expect_eq(int(save_inst.call("tour_best_for_area", "medan")), 800, "tour_area_best_recorded")
		save_inst.call("record_tour_run", 500, "medan")
		expect_eq(int(save_inst.call("tour_best_for_area", "medan")), 800, "tour_area_best_keeps_maximum")
		var by_area: Dictionary = (save_inst.get("data") as Dictionary).get("tour_best_by_area", {}) as Dictionary
		var medan_entry: Dictionary = by_area.get("medan", {}) as Dictionary
		medan_entry["week"] = int(save_inst.call("tour_week_number")) - 1
		by_area["medan"] = medan_entry
		(save_inst.get("data") as Dictionary)["tour_best_by_area"] = by_area
		expect_eq(int(save_inst.call("tour_best_for_area", "medan")), 0, "tour_area_best_expires_next_cycle")
	save_inst.free()
	return true


func test_solo_area() -> bool:
	var solo: Dictionary = GameConfig.map_data(11)
	expect_eq(String(solo.get("id", "")), "solo", "solo_map_id")
	expect_eq(String(solo.get("special_name", "")), "Timlo Solo", "solo_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 11)), "step_solo", "step_sound_solo")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_solo"), "sound_step_solo")
	sound_inst.free()
	return true


func test_sky_cache_and_pause_stats() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("distance_m", 100.0)
	world.call("_sky_colors")
	world.call("_sky_colors")
	var hits_v: Variant = world.get("_sky_cache_hits")
	expect(hits_v != null and int(hits_v) >= 1, "sky_colors_cached")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_pause_stats_text"), "pause_stats_helper_exists")
	if main_inst.has_method("_pause_stats_text"):
		var text: String = String(main_inst.call("_pause_stats_text", {"distance": 1234, "money_run": 7500, "deliveries": 2, "packages_delivered": 9, "score": 1309}))
		expect(text.contains("1234 m"), "pause_stats_distance")
		expect(text.contains("Rp7.500"), "pause_stats_money")
		expect(text.contains("1309"), "pause_stats_score")
	main_inst.free()
	return true


func test_menu_tour_and_confirm_keys() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_is_confirm_key"), "confirm_key_helper_exists")
	if main_inst.has_method("_is_confirm_key"):
		expect(bool(main_inst.call("_is_confirm_key", KEY_ENTER)), "confirm_enter")
		expect(bool(main_inst.call("_is_confirm_key", KEY_KP_ENTER)), "confirm_keypad_enter")
		expect(bool(main_inst.call("_is_confirm_key", KEY_SPACE)), "confirm_space")
		expect(not bool(main_inst.call("_is_confirm_key", KEY_A)), "confirm_rejects_letter")
	expect(main_inst.has_method("_on_tour_pressed"), "tour_button_handler_exists")
	main_inst.free()
	return true


func test_hud_distances_and_playtime() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("distance_m", 260.0)
	world.debug_spawn_house(-1, 34.0)
	var hud: Dictionary = world.get_hud_state()
	expect_eq(int(hud.get("house_distance", -1)), 34, "hud_house_distance")
	expect_eq(int(hud.get("next_gate_m", -1)), 240, "hud_next_gate_distance")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_map_label_text"), "map_label_helper_exists")
	expect(main_inst.has_method("_delivery_label_text"), "delivery_label_helper_exists")
	if main_inst.has_method("_map_label_text"):
		expect_eq(String(main_inst.call("_map_label_text", {"map_name": "Jakarta", "time_name": "Pagi", "weather_name": "Cerah", "next_gate_m": 240})), "Jakarta  •  Pagi  •  Cerah  •  240 m", "map_label_with_gate_distance")
	if main_inst.has_method("_delivery_label_text"):
		expect_eq(String(main_inst.call("_delivery_label_text", {"house_side": -1, "house_distance": 34, "house_zone": false})), "<< RUMAH DI KIRI 34 m", "delivery_label_with_distance")
		expect_eq(String(main_inst.call("_delivery_label_text", {"house_side": 1, "house_distance": 12, "house_zone": true})), "RUMAH DI KANAN  GESER! >>", "delivery_label_zone_priority")
	main_inst.free()
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var save_inst: Node = save_script.new() as Node
	save_inst.set("save_path", "user://test_serantau_playtime.json")
	save_inst.call("reset_all")
	save_inst.call("record_run", 100, 900, 1, 3, 0, 0, {}, 3661)
	expect_eq(int((save_inst.get("data") as Dictionary).get("total_play_seconds", 0)), 3661, "playtime_recorded")
	save_inst.call("record_run", 50, 300, 0, 0, 0, 0, {}, 59)
	expect_eq(int((save_inst.get("data") as Dictionary).get("total_play_seconds", 0)), 3720, "playtime_accumulates")
	save_inst.free()
	return true


func test_speed_label_and_total_distance() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_distance_label_text"), "distance_label_helper_exists")
	expect(main_inst.has_method("_format_total_distance"), "total_distance_helper_exists")
	expect(main_inst.has_method("_collection_stats_text"), "collection_stats_helper_exists")
	if main_inst.has_method("_distance_label_text"):
		expect_eq(String(main_inst.call("_distance_label_text", {"distance": 2600, "speed": 18.0})), "Jarak 2600 m  •  65 km/jam", "distance_label_with_speed")
	if main_inst.has_method("_format_total_distance"):
		expect_eq(String(main_inst.call("_format_total_distance", 850)), "850 m", "total_distance_meters")
		expect_eq(String(main_inst.call("_format_total_distance", 1234)), "1,2 km", "total_distance_kilometers")
	if main_inst.has_method("_collection_stats_text"):
		var text: String = String(main_inst.call("_collection_stats_text", 3, 12, 80, 39, 195, 3720, 1234))
		expect(text.contains("Main 62 mnt"), "collection_stats_playtime")
		expect(text.contains("Jarak 1,2 km"), "collection_stats_total_distance")
	main_inst.free()
	return true


func test_outline_boost_and_streak_end() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.current_time_index = 1
	world.set("distance_m", 400.0)
	var base_width: float = float(world.call("_outline_width_factor"))
	expect(world.has_method("set_outline_boost"), "outline_boost_exists")
	if world.has_method("set_outline_boost"):
		world.call("set_outline_boost", true)
		expect(float(world.call("_outline_width_factor")) > base_width + 0.4, "outline_boost_widens_lines")
	else:
		expect(false, "outline_boost_widens_lines")
	var seen: Array[String] = []
	world.feedback.connect(func(kind: String) -> void: seen.append(kind))
	world.set("streak_count", 5)
	world.set("streak_left", 0.01)
	world.advance_simulation(0.02)
	expect(seen.has("streak_end"), "streak_end_cue_at_five")
	world.set("streak_count", 1)
	world.set("streak_left", 0.01)
	seen.clear()
	world.advance_simulation(0.02)
	expect_eq(seen.count("streak_end"), 0, "streak_end_silent_below_five")
	world.queue_free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("streak_end"), "sound_streak_end")
	sound_inst.free()
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var save_inst: Node = save_script.new() as Node
	save_inst.set("save_path", "user://test_serantau_outline.json")
	var corrupt: FileAccess = FileAccess.open("user://test_serantau_outline.json", FileAccess.WRITE)
	corrupt.store_string(JSON.stringify({"version": 1, "settings": {"outline_boost": "ya"}}))
	corrupt.close()
	save_inst.call("load_data")
	expect(not bool(save_inst.call("setting_enabled", "outline_boost")), "outline_setting_defaults_off")
	save_inst.free()
	return true


func test_streak_timer_and_pause_details() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("streak_count", 10)
	world.set("streak_left", 2.5)
	var hud: Dictionary = world.get_hud_state()
	expect(absf(float(hud.get("streak_left", -1.0)) - 2.5) < 0.001, "hud_streak_left")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	if main_inst.has_method("_hud_bits_text"):
		var bits: String = String(main_inst.call("_hud_bits_text", {"streak_mult": 1.5, "streak_left": 2.5, "score_mult": 1.0}))
		expect(bits.contains("Streak x1,5 (3 dtk)"), "hud_bits_streak_timer")
	if main_inst.has_method("_pause_stats_text"):
		var text: String = String(main_inst.call("_pause_stats_text", {"distance": 1234, "money_run": 7500, "deliveries": 2, "packages_delivered": 9, "score": 1309, "best_streak": 7, "board_breaks": 1, "caught": true}))
		expect(text.contains("Streak terbaik 7"), "pause_stats_best_streak")
		expect(text.contains("Papan pecah 1 kali"), "pause_stats_board_breaks")
		expect(text.contains("Tertangkap satpam depo!"), "pause_stats_caught")
	main_inst.free()
	return true


func test_pause_area_distance_and_tour_key() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	if main_inst.has_method("_pause_stats_text"):
		var text: String = String(main_inst.call("_pause_stats_text", {"distance": 1234, "money_run": 7500, "deliveries": 2, "packages_delivered": 9, "score": 1309, "map_index": 3, "area_distances": {3: 123.0}}))
		expect(text.contains("Di daerah ini 123 m"), "pause_stats_current_area_distance")
	expect(main_inst.has_method("_is_tour_key"), "tour_key_helper_exists")
	if main_inst.has_method("_is_tour_key"):
		expect(bool(main_inst.call("_is_tour_key", KEY_T)), "tour_key_t")
		expect(not bool(main_inst.call("_is_tour_key", KEY_ENTER)), "tour_key_rejects_enter")
	main_inst.free()
	return true


func test_menu_shortcuts_and_resume_confirm() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_menu_shortcut_action"), "menu_shortcut_helper_exists")
	if main_inst.has_method("_menu_shortcut_action"):
		expect_eq(String(main_inst.call("_menu_shortcut_action", KEY_T)), "tour", "menu_shortcut_tour")
		expect_eq(String(main_inst.call("_menu_shortcut_action", KEY_M)), "missions", "menu_shortcut_missions")
		expect_eq(String(main_inst.call("_menu_shortcut_action", KEY_C)), "collection", "menu_shortcut_collection")
		expect_eq(String(main_inst.call("_menu_shortcut_action", KEY_S)), "settings", "menu_shortcut_settings")
		expect_eq(String(main_inst.call("_menu_shortcut_action", KEY_H)), "howto", "menu_shortcut_howto")
		expect_eq(String(main_inst.call("_menu_shortcut_action", KEY_A)), "", "menu_shortcut_unknown_empty")
	expect(main_inst.has_method("_confirm_action_for_screen"), "confirm_action_helper_exists")
	if main_inst.has_method("_confirm_action_for_screen"):
		expect_eq(String(main_inst.call("_confirm_action_for_screen", 0)), "play", "confirm_action_menu_play")
		expect_eq(String(main_inst.call("_confirm_action_for_screen", 2)), "resume", "confirm_action_pause_resume")
		expect_eq(String(main_inst.call("_confirm_action_for_screen", 3)), "restart", "confirm_action_gameover_restart")
		expect_eq(String(main_inst.call("_confirm_action_for_screen", 1)), "", "confirm_action_playing_empty")
	main_inst.free()
	return true


func test_gamepad_actions_registered() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	main_inst.call("_register_actions")
	for action_name: String in ["move_left", "move_right", "jump", "slide", "pause"]:
		var has_gamepad_event: bool = false
		for event_v: Variant in InputMap.action_get_events(action_name):
			if event_v is InputEventJoypadButton or event_v is InputEventJoypadMotion:
				has_gamepad_event = true
		expect(has_gamepad_event, "gamepad_event_for_" + action_name)
	main_inst.free()
	return true


func test_pontianak_area() -> bool:
	var pontianak: Dictionary = GameConfig.map_data(12)
	expect_eq(String(pontianak.get("id", "")), "pontianak", "pontianak_map_id")
	expect_eq(String(pontianak.get("special_name", "")), "Choi Pan", "pontianak_special_food")
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect_eq(String(main_inst.call("_step_sound_for_map", 12)), "step_pontianak", "step_sound_pontianak")
	main_inst.free()
	var sound_script: GDScript = load("res://autoload/sound_bank.gd") as GDScript
	var sound_inst: Node = sound_script.new() as Node
	sound_inst.call("build_streams")
	expect((sound_inst.get("streams") as Dictionary).has("step_pontianak"), "sound_step_pontianak")
	sound_inst.free()
	return true


func test_menu_focus_navigation() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_make_menu_button_focusable"), "menu_focus_helper_exists")
	expect(main_inst.has_method("_focus_style"), "focus_style_helper_exists")
	if main_inst.has_method("_make_menu_button_focusable"):
		var button := Button.new()
		main_inst.call("_make_menu_button_focusable", button)
		expect_eq(button.focus_mode, Control.FOCUS_ALL, "menu_button_focus_all")
		expect((main_inst.get("menu_focus_buttons") as Array).size() == 1, "menu_button_registered_for_focus")
		button.free()
	if main_inst.has_method("_focus_style"):
		var style: StyleBoxFlat = main_inst.call("_focus_style") as StyleBoxFlat
		expect(style != null and style.border_width_left >= 4, "focus_style_thick_border")
	main_inst.free()
	return true


func test_focus_navigation_helpers() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_make_focusable"), "focusable_helper_exists")
	expect(main_inst.has_method("_grab_focus_first"), "grab_focus_helper_exists")
	expect(main_inst.has_method("_release_ui_focus"), "release_focus_helper_exists")
	var holder := Control.new()
	root.add_child(holder)
	var hidden_button := Button.new()
	hidden_button.visible = false
	holder.add_child(hidden_button)
	var visible_button := Button.new()
	visible_button.focus_mode = Control.FOCUS_NONE
	holder.add_child(visible_button)
	if main_inst.has_method("_make_focusable"):
		main_inst.call("_make_focusable", hidden_button)
		main_inst.call("_make_focusable", visible_button)
		expect_eq(visible_button.focus_mode, Control.FOCUS_ALL, "focusable_sets_focus_all")
	if main_inst.has_method("_grab_focus_first"):
		expect(bool(main_inst.call("_grab_focus_first", [hidden_button, visible_button])), "grab_focus_first_skips_hidden")
		expect(visible_button.has_focus(), "grab_focus_first_focuses_visible")
		expect(not bool(main_inst.call("_grab_focus_first", [])) , "grab_focus_first_empty_false")
	if main_inst.has_method("_release_ui_focus"):
		main_inst.call("_release_ui_focus")
		expect(not visible_button.has_focus(), "release_ui_focus_clears")
	holder.queue_free()
	main_inst.free()
	return true


func test_recurring_chase() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("distance_m", 119.0)
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect(world.get("chase_active") != true, "chase_ends_first")
	var next_v: Variant = world.get("next_chase_at")
	expect(next_v != null and float(next_v) > 119.0, "chase_schedules_next")
	if next_v == null:
		world.queue_free()
		return true
	world.set("distance_m", float(next_v) - 1.0)
	for i: int in 30:
		world.advance_simulation(1.0 / 60.0)
	expect(world.get("chase_active") == true, "chase_returns_later")
	var until_v: Variant = world.get("chase_until_m")
	expect(until_v != null and float(until_v) > float(next_v) - 1.0, "chase_until_set")
	if until_v == null:
		world.queue_free()
		return true
	world.set("distance_m", float(until_v) + 1.0)
	world.advance_simulation(1.0 / 60.0)
	expect(world.get("chase_active") != true, "chase_ends_again")
	world.queue_free()
	return true


func test_branding_assets() -> bool:
	expect(FileAccess.file_exists("res://assets/branding/serantau-logo-game.svg"), "branding_logo_svg_exists")
	var logo: Texture2D = load("res://assets/branding/serantau-logo.png") as Texture2D
	expect(logo != null, "branding_logo_png_loads")
	if logo != null:
		var aspect: float = float(logo.get_width()) / float(logo.get_height())
		# The game lockup is 1000x840 in the committed SVG.
		expect(absf(aspect - 1000.0 / 840.0) < 0.02, "branding_logo_aspect")
		expect(logo.get_width() >= 1000, "branding_logo_high_res")
	return true


func test_mission_reroll() -> bool:
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", "user://test_serantau_reroll.json")
	inst.call("reset_all")
	expect(inst.has_method("can_reroll_mission"), "reroll_can_exists")
	expect(inst.has_method("reroll_mission"), "reroll_exists")
	if inst.has_method("can_reroll_mission") and inst.has_method("reroll_mission"):
		var active: Array = (inst.get("data") as Dictionary).get("missions_active", []) as Array
		var first_id: String = String((active[0] as Dictionary).get("id", ""))
		expect(bool(inst.call("can_reroll_mission")), "reroll_available_fresh")
		var new_id: String = String(inst.call("reroll_mission", first_id))
		expect(new_id != "" and new_id != first_id, "reroll_replaces_id")
		var active_after: Array = (inst.get("data") as Dictionary).get("missions_active", []) as Array
		expect_eq(active_after.size(), 3, "reroll_keeps_three")
		expect_eq(String((active_after[0] as Dictionary).get("id", "")), new_id, "reroll_applied_first")
		var ids_seen: Dictionary = {}
		for entry_v: Variant in active_after:
			ids_seen[String((entry_v as Dictionary).get("id", ""))] = true
		expect_eq(ids_seen.size(), 3, "reroll_no_duplicate_ids")
		expect(not bool(inst.call("can_reroll_mission")), "reroll_used_today")
		var second_id: String = String((active_after[1] as Dictionary).get("id", ""))
		expect_eq(String(inst.call("reroll_mission", second_id)), "", "reroll_blocked_same_day")
		(inst.get("data") as Dictionary)["mission_reroll_date"] = ""
		expect(bool(inst.call("can_reroll_mission")), "reroll_available_next_day")
	inst.free()
	return true


func test_tour_record_reward() -> bool:
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", "user://test_serantau_tour_reward.json")
	inst.call("reset_all")
	var first_keys: Variant = inst.call("record_tour_run", 800, "medan")
	expect_eq(typeof(first_keys), TYPE_INT, "tour_run_returns_key_count")
	if typeof(first_keys) != TYPE_INT:
		inst.free()
		return true
	expect_eq(int(first_keys), 1, "tour_first_record_pays_key")
	expect_eq(int(inst.call("get_keys")), 1, "tour_key_in_wallet")
	expect_eq(int(inst.call("record_tour_run", 500, "medan")), 0, "tour_lower_score_no_key")
	expect_eq(int(inst.call("record_tour_run", 900, "medan")), 1, "tour_new_record_pays_key")
	expect_eq(int(inst.call("get_keys")), 2, "tour_keys_accumulate")
	inst.free()
	return true


func test_about_screen() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_about_text"), "about_text_helper_exists")
	if main_inst.has_method("_about_text"):
		var text: String = String(main_inst.call("_about_text"))
		expect(text.contains(GameConfig.GAME_VERSION), "about_shows_version")
		expect(text.contains("MIT"), "about_shows_license")
		expect(text.contains("Godot"), "about_credits_engine")
		expect(text.contains("Baloo"), "about_credits_font")
		expect(text.contains("Kenney"), "about_credits_audio")
		expect(text.contains("nekonaru"), "about_credits_author")
	else:
		expect(false, "about_text_available")
	main_inst.free()
	return true


func test_badges() -> bool:
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", "user://test_serantau_badges.json")
	inst.call("reset_all")
	expect(inst.has_method("get_badges"), "badges_helper_exists")
	if not inst.has_method("get_badges"):
		inst.free()
		return true
	var fresh: Array = inst.call("get_badges") as Array
	expect(fresh.size() >= 8, "badge_count_eight")
	var first_badge: Dictionary = fresh[0] as Dictionary
	expect(first_badge.has("id") and first_badge.has("name") and first_badge.has("unlocked"), "badge_shape")
	var fresh_unlocked: int = 0
	for badge_v: Variant in fresh:
		if bool((badge_v as Dictionary).get("unlocked", false)):
			fresh_unlocked += 1
	expect_eq(fresh_unlocked, 0, "badges_locked_fresh")
	var area_distances: Dictionary = {}
	for map_index: int in GameConfig.map_count():
		area_distances[map_index] = 100.0
	inst.call("record_run", 5000, 26000, 30, 300, 20, 0, area_distances, 100)
	for map_index: int in GameConfig.map_count():
		inst.call("unlock_food", String(GameConfig.map_data(map_index).get("id", "")) + "_food")
	(inst.get("data") as Dictionary)["completed_missions"] = 10
	var unlocked_ids: Dictionary = {}
	for badge_v2: Variant in inst.call("get_badges") as Array:
		var badge: Dictionary = badge_v2 as Dictionary
		if bool(badge.get("unlocked", false)):
			unlocked_ids[String(badge.get("id", ""))] = true
	expect(unlocked_ids.has("lari_pertama"), "badge_first_run")
	expect(unlocked_ids.has("antar_25"), "badge_deliveries")
	expect(unlocked_ids.has("paket_250"), "badge_packages")
	expect(unlocked_ids.has("jarak_25km"), "badge_distance")
	expect(unlocked_ids.has("streak_15"), "badge_streak")
	expect(unlocked_ids.has("misi_10"), "badge_missions")
	expect(unlocked_ids.has("kolektor"), "badge_collector")
	expect(unlocked_ids.has("penjelajah"), "badge_explorer")
	inst.free()
	return true


func test_save_backup_recovery() -> bool:
	var save_path: String = "user://test_serantau_backup.json"
	var backup_path: String = save_path + ".bak"
	for cleanup_path: String in [save_path, backup_path, save_path + ".tmp"]:
		if FileAccess.file_exists(cleanup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", save_path)
	inst.call("reset_all")
	inst.call("add_money", 7000)
	inst.call("add_money", 1000)
	expect(FileAccess.file_exists(backup_path), "backup_written_on_save")
	var corrupt: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	corrupt.store_string("{rusak")
	corrupt.close()
	var reloaded: Node = save_script.new() as Node
	reloaded.set("save_path", save_path)
	reloaded.call("load_data")
	expect_eq(int(reloaded.call("get_wallet")), 7000, "backup_recovers_previous_wallet")
	reloaded.call("add_money", 500)
	var healed: Node = save_script.new() as Node
	healed.set("save_path", save_path)
	healed.call("load_data")
	expect_eq(int(healed.call("get_wallet")), 7500, "save_healed_after_recovery")
	inst.free()
	reloaded.free()
	healed.free()
	return true


func test_resume_releases_focus() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	var world: GameWorld = _make_world()
	world.start_run()
	world.pause_game()
	var hud_holder := Control.new()
	main_inst.set("world", world)
	main_inst.set("hud_root", hud_holder)
	main_inst.set("screen", 2)
	var focus_holder := Control.new()
	root.add_child(focus_holder)
	var button := Button.new()
	focus_holder.add_child(button)
	button.grab_focus()
	expect(button.has_focus(), "resume_focus_setup")
	main_inst.call("_resume_game")
	expect(not button.has_focus(), "resume_releases_focus")
	expect_eq(world.state, GameWorld.State.RUNNING, "resume_returns_to_running")
	world.queue_free()
	focus_holder.queue_free()
	hud_holder.free()
	main_inst.free()
	return true


func test_manual_board_deploy() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	expect(world.has_method("try_deploy_board"), "deploy_board_exists")
	if not world.has_method("try_deploy_board"):
		world.queue_free()
		return true
	world.call("try_deploy_board")
	expect(world.get("board_ready") != true, "deploy_consumes_board")
	var ride_v: Variant = world.get("board_ride_left")
	expect(ride_v != null and float(ride_v) > 0.0, "deploy_starts_ride")
	if ride_v == null:
		world.queue_free()
		return true
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.RUNNING, "ride_absorbs_crash")
	world.set("board_ride_left", 0.01)
	world.advance_simulation(0.02)
	expect_eq(float(world.get("board_ride_left")), 0.0, "ride_expires")
	world.call("try_deploy_board")
	expect_eq(float(world.get("board_ride_left")), 0.0, "deploy_requires_ready_board")
	world.set("board_ready", true)
	world.set("invincible_left", 0.0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	expect_eq(world.state, GameWorld.State.RUNNING, "auto_save_still_works")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	if main_inst.has_method("_hud_bits_text"):
		var bits: String = String(main_inst.call("_hud_bits_text", {"board_ride_left": 3.0, "board_ready": false, "board_needed": 25, "board_charge": 0}))
		expect(bits.contains("Papan 3 dtk"), "hud_bits_board_ride")
	var canvas := CanvasLayer.new()
	root.add_child(canvas)
	main_inst.set("ui_layer", canvas)
	if main_inst.has_method("_build_hud"):
		main_inst.call("_build_hud")
		expect(main_inst.get("board_button") != null, "board_button_field_exists")
	canvas.queue_free()
	main_inst.free()
	return true


func test_audit_batch_helpers() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_should_record_on_background"), "background_record_helper_exists")
	if main_inst.has_method("_should_record_on_background"):
		expect(bool(main_inst.call("_should_record_on_background", 3, false)), "background_record_at_gameover")
		expect(not bool(main_inst.call("_should_record_on_background", 3, true)), "background_record_once")
		expect(not bool(main_inst.call("_should_record_on_background", 1, false)), "background_record_not_playing")
	expect(main_inst.has_method("_tutorial_needed"), "tutorial_helper_exists")
	if main_inst.has_method("_tutorial_needed"):
		expect(bool(main_inst.call("_tutorial_needed", false, 5, 0)), "tutorial_until_first_delivery")
		expect(not bool(main_inst.call("_tutorial_needed", false, 5, 3)), "tutorial_ends_after_delivery")
		expect(bool(main_inst.call("_tutorial_needed", true, 0, 0)), "tutorial_first_run")
	expect(main_inst.has_method("_pill_style"), "pill_style_helper_exists")
	if main_inst.has_method("_pill_style"):
		var style: StyleBoxFlat = main_inst.call("_pill_style") as StyleBoxFlat
		expect(style != null and style.bg_color.a > 0.2 and style.bg_color.a < 1.0, "pill_translucent")
		expect(style != null and style.corner_radius_top_left > 0, "pill_rounded")
	main_inst.free()
	return true


func test_save_migration() -> bool:
	var save_path: String = "user://test_serantau_migration.json"
	for cleanup_path: String in [save_path, save_path + ".bak", save_path + ".tmp"]:
		if FileAccess.file_exists(cleanup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var old_file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	old_file.store_string(JSON.stringify({"version": 0, "wallet": 500, "best_score": 42}))
	old_file.close()
	var inst: Node = save_script.new() as Node
	inst.set("save_path", save_path)
	inst.call("load_data")
	expect_eq(int(inst.call("get_wallet")), 500, "migration_merges_old_version")
	expect_eq(int((inst.get("data") as Dictionary).get("best_score", 0)), 42, "migration_keeps_old_fields")
	expect_eq(((inst.get("data") as Dictionary).get("missions_active", []) as Array).size(), 3, "migration_fills_new_fields")
	inst.free()
	var future_file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	future_file.store_string(JSON.stringify({"version": 99, "wallet": 999}))
	future_file.close()
	var future_inst: Node = save_script.new() as Node
	future_inst.set("save_path", save_path)
	future_inst.call("load_data")
	expect_eq(int(future_inst.call("get_wallet")), 0, "future_version_rejected")
	future_inst.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	return true


func test_late_pattern_tier() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("distance_m", 900.0)
	var mid_pool: Array = world.call("_pattern_pool") as Array
	world.set("distance_m", 3500.0)
	var late_pool: Array = world.call("_pattern_pool") as Array
	expect(late_pool.size() >= mid_pool.size(), "late_pool_not_smaller")
	expect(late_pool != mid_pool, "late_pool_tier_differs")
	var mixed_hard_found: bool = false
	for pattern_v: Variant in late_pool:
		var pattern: Array = pattern_v as Array
		var truck_index: int = pattern.find(GameWorld.ObstacleType.TRUCK)
		if truck_index >= 0:
			for other_index: int in range(pattern.size()):
				if other_index != truck_index and int(pattern[other_index]) >= 0:
					mixed_hard_found = true
	expect(mixed_hard_found, "late_pool_has_mixed_hard_pattern")
	world.queue_free()
	return true


func test_run_log_and_avg_fps() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	for i: int in 60:
		world.advance_simulation(1.0 / 60.0)
	var stats: Dictionary = world.get_run_stats()
	expect(stats.has("avg_fps"), "run_stats_have_avg_fps")
	expect(absf(float(stats.get("avg_fps", 0.0)) - 60.0) < 2.0, "avg_fps_near_sixty")
	world.queue_free()
	var log_path: String = "user://test_serantau_runs.jsonl"
	if FileAccess.file_exists(log_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(log_path))
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", "user://test_serantau_logsave.json")
	inst.set("run_log_path", log_path)
	expect(inst.has_method("append_run_log"), "append_run_log_exists")
	expect(inst.has_method("run_log_count"), "run_log_count_exists")
	if inst.has_method("append_run_log") and inst.has_method("run_log_count"):
		inst.call("append_run_log", {"distance": 1200, "score": 1300, "avg_fps": 58})
		expect_eq(int(inst.call("run_log_count")), 1, "run_log_one_entry")
		inst.call("append_run_log", {"distance": 300})
		expect_eq(int(inst.call("run_log_count")), 2, "run_log_appends")
		var log_file: FileAccess = FileAccess.open(log_path, FileAccess.READ)
		var lines: PackedStringArray = log_file.get_as_text().split("\n", false)
		log_file.close()
		var second_entry: Dictionary = JSON.parse_string(lines[1]) as Dictionary
		expect_eq(int(second_entry.get("distance", 0)), 300, "run_log_keeps_fields")
		expect_eq(String(second_entry.get("version", "")), GameConfig.GAME_VERSION, "run_log_has_version")
		for i: int in 205:
			inst.call("append_run_log", {"distance": i})
		expect_eq(int(inst.call("run_log_count")), 200, "run_log_capped")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(log_path))
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_run_log_summary_text"), "run_log_summary_exists")
	if main_inst.has_method("_run_log_summary_text"):
		expect_eq(String(main_inst.call("_run_log_summary_text", 7)), "Log lari: 7 entri tersimpan lokal", "run_log_summary_text")
	main_inst.free()
	inst.free()
	return true


func test_tap_target_and_draw_callable() -> bool:
	var world: GameWorld = _make_world()
	var callable_v: Variant = world.get("_draw_sort_callable")
	expect(callable_v != null and callable_v is Callable, "draw_sort_callable_hoisted")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	var canvas := CanvasLayer.new()
	root.add_child(canvas)
	main_inst.set("ui_layer", canvas)
	if main_inst.has_method("_build_hud"):
		main_inst.call("_build_hud")
		var board_button: Button = main_inst.get("board_button") as Button
		expect(board_button != null, "board_button_built")
		if board_button != null:
			expect(board_button.custom_minimum_size.y >= 64.0, "board_button_tap_target")
	canvas.queue_free()
	main_inst.free()
	expect(String(ProjectSettings.get_setting("physics/3d/physics_engine", "")) != "GDScript", "physics_engine_setting_clean")
	return true


func test_settings_slider_focus() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_make_slider_focusable"), "slider_focus_helper_exists")
	if main_inst.has_method("_make_slider_focusable"):
		var slider := HSlider.new()
		slider.focus_mode = Control.FOCUS_NONE
		main_inst.call("_make_slider_focusable", slider)
		expect_eq(slider.focus_mode, Control.FOCUS_ALL, "slider_focus_all")
		expect(slider.get_theme_stylebox("focus", "HSlider") != null, "slider_focus_style")
		slider.free()
	var vbox := VBoxContainer.new()
	var row_slider_v: Variant = main_inst.call("_add_volume_row", vbox, "Volume uji", "music_volume")
	expect(row_slider_v is HSlider and (row_slider_v as HSlider).focus_mode == Control.FOCUS_ALL, "volume_row_slider_focusable")
	main_inst.free()
	return true


func test_keep_screen_on_and_hud_score() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_should_keep_screen_on"), "keep_screen_helper_exists")
	if main_inst.has_method("_should_keep_screen_on"):
		expect(bool(main_inst.call("_should_keep_screen_on", 1)), "keep_screen_playing")
		expect(bool(main_inst.call("_should_keep_screen_on", 2)), "keep_screen_paused")
		expect(not bool(main_inst.call("_should_keep_screen_on", 0)), "keep_screen_menu_off")
		expect(not bool(main_inst.call("_should_keep_screen_on", 3)), "keep_screen_gameover_off")
	expect(main_inst.has_method("_score_label_text"), "score_label_helper_exists")
	if main_inst.has_method("_score_label_text"):
		expect_eq(String(main_inst.call("_score_label_text", 1234)), "Skor 1234", "score_label_text")
	var canvas := CanvasLayer.new()
	root.add_child(canvas)
	main_inst.set("ui_layer", canvas)
	if main_inst.has_method("_build_hud"):
		main_inst.call("_build_hud")
		expect(main_inst.get("score_label") != null, "score_label_built")
	canvas.queue_free()
	main_inst.free()
	return true


func test_daily_popup_text() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_daily_popup_text"), "daily_popup_helper_exists")
	expect(main_inst.has_method("_claim_daily_if_due"), "daily_claim_helper_exists")
	if main_inst.has_method("_daily_popup_text"):
		expect_eq(String(main_inst.call("_daily_popup_text", 1, 0)), "Hadiah harian: +1 Kunci", "daily_popup_keys_only")
		expect_eq(String(main_inst.call("_daily_popup_text", 5, 25000)), "Hadiah harian: +5 Kunci +Rp25.000", "daily_popup_with_bonus")
	main_inst.free()
	return true


func test_double_tap_board_deploy() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	expect(world.has_method("_is_double_tap"), "double_tap_helper_exists")
	if world.has_method("_is_double_tap"):
		expect(bool(world.call("_is_double_tap", 1000, 1200)), "double_tap_within_window")
		expect(not bool(world.call("_is_double_tap", 1000, 1500)), "double_tap_outside_window")
		expect(not bool(world.call("_is_double_tap", -10000, 500)), "double_tap_first_tap_rejected")
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = Vector2(300.0, 600.0)
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = Vector2(300.0, 600.0)
	world._unhandled_input(press)
	world._unhandled_input(release)
	expect(world.get("board_ready") == true, "single_tap_keeps_board")
	world._unhandled_input(press)
	world._unhandled_input(release)
	expect(world.get("board_ready") != true, "double_tap_spends_board")
	expect(float(world.get("board_ride_left")) > 0.0, "double_tap_starts_ride")
	world.queue_free()
	return true


func test_weather_countdown_label() -> bool:
	var weather_world: GameWorld = _make_world()
	weather_world.start_run()
	weather_world.current_weather_index = 1
	weather_world.weather_left = 18.0
	var hud: Dictionary = weather_world.get_hud_state()
	expect_eq(int(hud.get("weather_left", -1)), 18, "hud_weather_left")
	weather_world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	if main_inst.has_method("_map_label_text"):
		var clear_text: String = String(main_inst.call("_map_label_text", {"map_name": "Jakarta", "time_name": "Pagi", "weather_name": "Cerah", "next_gate_m": 240, "weather_left": 0}))
		var rain_text: String = String(main_inst.call("_map_label_text", {"map_name": "Jakarta", "time_name": "Pagi", "weather_name": "Hujan", "next_gate_m": 240, "weather_left": 18}))
		expect(not clear_text.contains("dtk"), "map_label_no_countdown_when_clear")
		expect(rain_text.contains("Hujan 18 dtk"), "map_label_weather_countdown")
	main_inst.free()
	return true


# B01, B08, B10: new installs start with missions, corrupt types are safe,
# and reset_all removes the backup and run log.
func test_audit_save_regressions() -> bool:
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var fresh_path: String = "user://test_serantau_fresh_install.json"
	for cleanup_path: String in [fresh_path, fresh_path + ".bak"]:
		if FileAccess.file_exists(cleanup_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(cleanup_path))
	var fresh: Node = save_script.new() as Node
	fresh.set("save_path", fresh_path)
	fresh.call("load_data")
	expect_eq(((fresh.get("data") as Dictionary).get("missions_active", []) as Array).size(), 3, "fresh_install_has_three_missions")
	fresh.free()
	var corrupt_path: String = "user://test_serantau_wrong_types.json"
	if FileAccess.file_exists(corrupt_path + ".bak"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(corrupt_path + ".bak"))
	var wrong: FileAccess = FileAccess.open(corrupt_path, FileAccess.WRITE)
	wrong.store_string(JSON.stringify({"version": 1, "wallet": null, "keys": [], "best_score": {"a": 1}, "total_runs": "banyak"}))
	wrong.close()
	var typed: Node = save_script.new() as Node
	typed.set("save_path", corrupt_path)
	typed.call("load_data")
	expect_eq(int(typed.call("get_wallet")), 0, "wrong_type_wallet_default")
	expect_eq(int(typed.call("get_keys")), 0, "wrong_type_keys_default")
	expect_eq(int((typed.get("data") as Dictionary).get("best_score", 0)), 0, "wrong_type_best_default")
	expect_eq(((typed.get("data") as Dictionary).get("missions_active", []) as Array).size(), 3, "wrong_type_sanitize_finishes")
	typed.free()
	var reset_inst: Node = save_script.new() as Node
	reset_inst.set("save_path", corrupt_path)
	reset_inst.set("run_log_path", "user://test_serantau_reset_runs.jsonl")
	var backup_writer: FileAccess = FileAccess.open(corrupt_path + ".bak", FileAccess.WRITE)
	backup_writer.store_string("{}")
	backup_writer.close()
	var log_writer: FileAccess = FileAccess.open("user://test_serantau_reset_runs.jsonl", FileAccess.WRITE)
	log_writer.store_string("{}\n")
	log_writer.close()
	reset_inst.call("reset_all")
	expect(not FileAccess.file_exists(corrupt_path + ".bak"), "reset_removes_backup")
	expect(not FileAccess.file_exists("user://test_serantau_reset_runs.jsonl"), "reset_removes_run_log")
	reset_inst.free()
	return true


# B02: the mission rotation advances instead of repeating the same three ids.
func test_audit_mission_rotation() -> bool:
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", "user://test_serantau_rotation.json")
	inst.call("reset_all")
	var active_ids: Array = []
	for entry_v: Variant in (inst.get("data") as Dictionary).get("missions_active", []) as Array:
		active_ids.append(String((entry_v as Dictionary).get("id", "")))
	var seen: Dictionary = {}
	for i: int in 6:
		var next_id: String = String(inst.call("_next_mission_id", active_ids))
		if next_id == "":
			break
		seen[next_id] = true
		active_ids.erase(next_id)
		active_ids.append(next_id)
	expect(seen.size() >= 3, "mission_rotation_varies")
	inst.free()
	return true


# B03 and B04: joypad reaches gameplay and fast swipes never deploy the board.
func test_audit_input_regressions() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	main_inst.call("_register_actions")
	var world: GameWorld = _make_world()
	world.start_run()
	var jump_button := InputEventJoypadButton.new()
	jump_button.button_index = JOY_BUTTON_A
	jump_button.pressed = true
	expect(bool(world.call("_is_action", jump_button, "jump")), "joypad_button_reaches_gameplay")
	var axis_event := InputEventJoypadMotion.new()
	axis_event.axis = JOY_AXIS_LEFT_Y
	axis_event.axis_value = -1.0
	axis_event.device = 3
	expect(bool(world.call("_is_action", axis_event, "jump")), "joypad_axis_first_press")
	expect(not bool(world.call("_is_action", axis_event, "jump")), "joypad_axis_held_latched")
	world.set_player_lane_for_test(0)
	for swipe_side: float in [1.0, -1.0]:
		var press := InputEventScreenTouch.new()
		press.index = 0
		press.pressed = true
		press.position = Vector2(150.0, 600.0)
		var release := InputEventScreenTouch.new()
		release.index = 0
		release.pressed = false
		release.position = Vector2(150.0 + 300.0 * swipe_side, 600.0)
		world._unhandled_input(press)
		world._unhandled_input(release)
	expect(world.get("board_ready") == true, "fast_swipes_keep_board")
	expect_eq(float(world.get("board_ride_left")), 0.0, "fast_swipes_no_ride")
	world.queue_free()
	main_inst.free()
	return true


# B05: only Ojek boosts speed, not a board save, shield save or revive.
func test_audit_speed_boost_source() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(0)
	world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		world.advance_simulation(1.0 / 60.0)
	world.advance_simulation(1.0 / 60.0)
	expect(world.invincible_left > 0.0, "board_save_grants_invincible")
	expect(absf(world.speed_mps - GameConfig.speed_for_distance(world.distance_m)) < 0.001, "board_save_no_speed_boost")
	world.queue_free()
	var shield_world: GameWorld = _make_world()
	shield_world.start_run()
	shield_world.set("board_ready", false)
	shield_world.set_player_lane_for_test(0)
	shield_world.call("_collect_powerup", GameWorld.PowerKind.SHIELD)
	shield_world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		shield_world.advance_simulation(1.0 / 60.0)
	shield_world.advance_simulation(1.0 / 60.0)
	expect(shield_world.invincible_left > 0.0, "shield_save_grants_invincible")
	expect(absf(shield_world.speed_mps - GameConfig.speed_for_distance(shield_world.distance_m)) < 0.001, "shield_save_no_speed_boost")
	shield_world.queue_free()
	var revive_world: GameWorld = _make_world()
	revive_world.start_run()
	revive_world.set("board_ready", false)
	revive_world.set_player_lane_for_test(0)
	revive_world.debug_spawn_obstacle(GameWorld.ObstacleType.LOW, 0, 1.0)
	for i: int in 12:
		revive_world.advance_simulation(1.0 / 60.0)
	expect_eq(revive_world.state, GameWorld.State.CRASHED, "revive_setup_crashed")
	revive_world.revive_run()
	revive_world.advance_simulation(1.0 / 60.0)
	expect(absf(revive_world.speed_mps - GameConfig.speed_for_distance(revive_world.distance_m)) < 0.001, "revive_no_speed_boost")
	revive_world.queue_free()
	var ojek_world: GameWorld = _make_world()
	ojek_world.start_run()
	ojek_world.call("_collect_powerup", GameWorld.PowerKind.OJEK)
	ojek_world.advance_simulation(1.0 / 60.0)
	expect(ojek_world.speed_mps > GameConfig.speed_for_distance(ojek_world.distance_m) + 0.001, "ojek_still_boosts")
	ojek_world.queue_free()
	return true


# B06, B07, B11, B12: Android back, local daily streak, fresh RNG after a
# tour, and the throw origin while jumping.
func test_audit_platform_regressions() -> bool:
	expect(not bool(ProjectSettings.get_setting("application/config/quit_on_go_back", true)), "android_back_does_not_quit")
	var save_script: GDScript = load("res://autoload/save_data.gd") as GDScript
	var inst: Node = save_script.new() as Node
	inst.set("save_path", "user://test_serantau_daily_tz.json")
	inst.call("reset_all")
	var now: int = int(Time.get_unix_time_from_system())
	(inst.get("data") as Dictionary)["daily_last_date"] = _yesterday_local()
	(inst.get("data") as Dictionary)["daily_streak"] = 3
	inst.call("claim_daily_reward")
	# In any time zone the local yesterday must continue the streak.
	expect_eq(int((inst.get("data") as Dictionary).get("daily_streak", 0)), 4, "daily_streak_local_yesterday")
	inst.free()
	var tour_world: GameWorld = _make_world()
	tour_world.call("set_tour_mode", true, 777, 3)
	tour_world.start_run()
	tour_world.queue_free()
	var fresh_world: GameWorld = _make_world()
	fresh_world.start_run()
	fresh_world.set("current_map_index", 0)
	var map_counts: Dictionary = {}
	for i: int in 6:
		fresh_world.set_idle_mode()
		fresh_world.rng.randomize()
		map_counts[fresh_world.call("_random_start_map")] = true
	expect(map_counts.size() >= 2, "normal_runs_vary_after_tour")
	fresh_world.queue_free()
	var throw_world: GameWorld = _make_world()
	throw_world.start_run()
	throw_world.set_player_lane_for_test(0)
	throw_world.rng.seed = 99
	throw_world.fx_rng.seed = 99
	throw_world.call("_spawn_throw_projectiles", 1, -1, 30.0)
	var grounded_projectiles: Array = throw_world.get("_throw_projectiles") as Array
	expect(grounded_projectiles.size() == 1, "throw_projectile_spawned")
	var grounded_pos: Vector2 = (grounded_projectiles[0] as Dictionary).get("pos", Vector2.ZERO) as Vector2
	grounded_projectiles.clear()
	throw_world.try_jump()
	for i: int in 6:
		throw_world.advance_simulation(1.0 / 60.0)
	throw_world.rng.seed = 99
	throw_world.fx_rng.seed = 99
	throw_world.call("_spawn_throw_projectiles", 1, -1, 30.0)
	var jump_projectiles: Array = throw_world.get("_throw_projectiles") as Array
	expect(jump_projectiles.size() == 1, "jump_throw_projectile_spawned")
	if jump_projectiles.size() == 1:
		var jump_pos: Vector2 = (jump_projectiles[0] as Dictionary).get("pos", Vector2.ZERO) as Vector2
		var jump_px: float = float(throw_world.call("_jump_px"))
		# Same seed means the same jitter, so the only vertical difference
		# is the jump offset itself, applied once.
		expect(absf((grounded_pos.y - jump_pos.y) - jump_px) < 1.0, "throw_origin_not_double_offset")
	throw_world.queue_free()
	return true


# B09: backgrounding on the game over screen records the run and hides
# revive, with the save redirected so the shared dev save is untouched.
func test_audit_background_record_keeps_revive() -> bool:
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	var world: GameWorld = _make_world()
	world.start_run()
	var revive := Button.new()
	revive.visible = true
	main_inst.set("world", world)
	main_inst.set("hud_root", Control.new())
	main_inst.set("revive_button", revive)
	main_inst.set("screen", 3)
	main_inst.set("_run_recorded", false)
	main_inst.set("_last_run_stats", {})
	var save_node: Node = root.get_node("SaveData")
	var saved_path: String = String(save_node.get("save_path"))
	var saved_log_path: String = String(save_node.get("run_log_path"))
	var saved_data: Dictionary = (save_node.get("data") as Dictionary).duplicate(true)
	save_node.set("save_path", "user://test_serantau_notify.json")
	save_node.set("run_log_path", "user://test_serantau_notify_runs.jsonl")
	main_inst.call("_notification", NOTIFICATION_APPLICATION_PAUSED)
	expect(bool(main_inst.get("_run_recorded")), "background_records_run")
	expect(not revive.visible, "background_hides_revive")
	save_node.set("data", saved_data)
	save_node.set("save_path", saved_path)
	save_node.set("run_log_path", saved_log_path)
	main_inst.set("hud_root", null)
	world.queue_free()
	revive.free()
	main_inst.free()
	return true


# B13: the same tour seed spawns the same stream at 30, 60, and 120 fps,
# and visual effects never consume the gameplay RNG.
func test_tour_determinism_across_fps() -> bool:
	var states: Array[String] = []
	for delta: float in [1.0 / 30.0, 1.0 / 60.0, 1.0 / 120.0]:
		var world: GameWorld = _make_world()
		world.call("set_tour_mode", true, 777, 3)
		world.start_run()
		world.set("next_house_at", 100000.0)
		world.set("weather_left", 100000.0)
		while world.distance_m < 450.0:
			world.invincible_left = 5.0
			world.advance_simulation(delta)
		states.append(str(world.rng.state))
		world.queue_free()
	expect_eq(states[0], states[1], "tour_deterministic_30_vs_60")
	expect_eq(states[0], states[2], "tour_deterministic_30_vs_120")
	var clean: GameWorld = _make_world()
	var noisy: GameWorld = _make_world()
	for w: GameWorld in [clean, noisy]:
		w.call("set_tour_mode", true, 777, 3)
		w.start_run()
	noisy.call("_spawn_burst", Vector2.ZERO, Color.WHITE, 12, 80.0, 0.4, 4.0, 120.0)
	noisy.set("_splash_timer", 0.0)
	noisy.set("current_weather_index", 1)
	noisy.advance_simulation(1.0 / 60.0)
	clean.advance_simulation(1.0 / 60.0)
	expect_eq(clean.rng.state, noisy.rng.state, "visual_effects_use_own_rng")
	clean.queue_free()
	noisy.queue_free()
	var scheduled: GameWorld = _make_world()
	scheduled.start_run()
	scheduled.set("tutorial_enabled", false)
	scheduled.set("distance_m", 103.0)
	scheduled.set("next_obstacle_at", 100.0)
	scheduled.call("_update_spawning")
	expect_eq(float(scheduled.get("next_obstacle_at")), 115.0, "spawn_schedule_accumulates")
	scheduled.queue_free()
	return true


# B14 and B17: weather starts counting from zero and the drone landing is safe.
func test_weather_schedule_and_drone_landing() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	expect_eq(float(world.get("weather_left")), 0.0, "weather_starts_due")
	world.set("run_clock", 60.0)
	world.advance_simulation(1.0 / 60.0)
	expect(float(world.get("weather_warning_left")) > 0.0, "weather_warning_near_sixty")
	world.queue_free()
	var drone_world: GameWorld = _make_world()
	drone_world.start_run()
	drone_world.call("_collect_powerup", GameWorld.PowerKind.DRONE)
	var landed: bool = false
	for i: int in 400:
		drone_world.advance_simulation(1.0 / 60.0)
		if float(drone_world.get("fly_left")) <= 0.0:
			landed = true
			break
	expect(landed, "drone_flight_ended")
	expect(drone_world.invincible_left >= 0.9, "drone_landing_safe_window")
	drone_world.queue_free()
	return true


func test_hud_slot_and_gate_entry() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set("distance_m", 499.0)
	world.set("last_map_segment", 0)
	expect(world.has_method("_gate_draw_entry"), "gate_entry_helper_exists")
	if world.has_method("_gate_draw_entry"):
		var entry: Dictionary = world.call("_gate_draw_entry") as Dictionary
		expect_eq(String(entry.get("kind", "")), "gate", "gate_is_sorted_entry")
		expect(entry.has("z"), "gate_entry_has_z")
	world.set("distance_m", 100.0 + GameConfig.SPAWN_DISTANCE * 2.0)
	if world.has_method("_gate_draw_entry"):
		var far_entry: Dictionary = world.call("_gate_draw_entry") as Dictionary
		expect(far_entry.is_empty(), "gate_entry_empty_out_of_range")
	world.queue_free()
	var main_script: GDScript = load("res://scripts/main.gd") as GDScript
	var main_inst: Node = main_script.new() as Node
	expect(main_inst.has_method("_hud_slot_texts"), "hud_slot_helper_exists")
	if main_inst.has_method("_hud_slot_texts"):
		var house_priority: Dictionary = main_inst.call("_hud_slot_texts", "<< RUMAH DI KIRI 34 m", "Lari!") as Dictionary
		expect_eq(String(house_priority.get("delivery", "")), "<< RUMAH DI KIRI 34 m", "hud_slot_house_kept")
		expect_eq(String(house_priority.get("banner", "")), "", "hud_slot_banner_hidden_with_house")
		var banner_only: Dictionary = main_inst.call("_hud_slot_texts", "", "Lari!") as Dictionary
		expect_eq(String(banner_only.get("banner", "")), "Lari!", "hud_slot_banner_without_house")
	if main_inst.has_method("_delivery_label_text"):
		var min_text: String = String(main_inst.call("_delivery_label_text", {"house_side": -1, "house_distance": 34, "house_zone": false, "house_min": 5}))
		expect(min_text.contains("(min 5)"), "delivery_label_min_packages")
	main_inst.free()
	return true


func test_special_order_house() -> bool:
	var world: GameWorld = _make_world()
	world.start_run()
	world.set_player_lane_for_test(-1)
	world.add_packages_for_test(3)
	world.call("debug_spawn_house", -1, 30.0, 5)
	expect(not bool(world.call("_try_deliver", -1)), "special_order_rejects_small_stack")
	expect_eq(world.package_count, 3, "special_order_keeps_packages")
	world.add_packages_for_test(5)
	var base_money: int = GameConfig.delivery_money(5, world.current_time_index, world.current_weather_index)
	expect(bool(world.call("_try_deliver", -1)), "special_order_accepts_full_stack")
	expect(world.money_run > base_money, "special_order_pays_bonus")
	world.queue_free()
	return true
