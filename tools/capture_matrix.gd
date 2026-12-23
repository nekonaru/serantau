# Dev-only QA harness. Not shipped in release builds (tools/* is excluded
# from export presets). Run with:
#   godot --path . --script res://tools/capture_matrix.gd -- <output-dir>
# The output directory defaults to user://matrix_qa/.
extends SceneTree


func _initialize() -> void:
	await _run()


func _output_dir() -> String:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var raw_path: String = args[0] if args.size() > 0 else "user://matrix_qa/"
	var absolute: String = ProjectSettings.globalize_path(raw_path)
	DirAccess.make_dir_recursive_absolute(absolute)
	return absolute


func _save_shot(out_dir: String, name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	if image != null:
		var path: String = out_dir + "/" + name + ".png"
		image.save_png(path)
		print("saved ", path)


func _advance(world: Node, steps: int) -> void:
	for i: int in steps:
		world.call("advance_simulation", 1.0 / 60.0)


func _wait(seconds: float) -> void:
	await create_timer(seconds).timeout


func _run() -> void:
	var out_dir: String = _output_dir()
	var scene: PackedScene = load("res://scenes/main.tscn") as PackedScene
	var main: Node = scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	await process_frame
	await _save_shot(out_dir, "01-menu")
	main.call("_show_shop")
	await _wait(0.5)
	await _save_shot(out_dir, "02-shop")
	main.call("_show_collection")
	await _wait(0.5)
	await _save_shot(out_dir, "03-collection")
	main.call("_show_settings")
	await _wait(0.5)
	await _save_shot(out_dir, "04-settings")
	main.call("_show_howto", false)
	await _wait(0.5)
	await _save_shot(out_dir, "04b-howto")
	main.call("_show_missions")
	await _wait(0.5)
	await _save_shot(out_dir, "04c-missions")
	main.call("_begin_run")
	var world: Node = main.get("world")
	_advance(world, 300)
	world.call("debug_spawn_obstacle", 0, -1, 18.0)
	world.call("debug_spawn_obstacle", 1, 1, 26.0)
	world.call("debug_spawn_obstacle", 2, 0, 38.0)
	world.call("debug_spawn_house", -1, 34.0, 5)
	for i: int in 20:
		world.call("advance_simulation", 1.0 / 60.0)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "05-gameplay-morning-clear")
	world.set("current_map_index", 1)
	world.set("current_time_index", 2)
	world.set("current_weather_index", 1)
	world.set("run_clock", 120.0)
	await _wait(1.4)
	await _save_shot(out_dir, "06-gameplay-evening-rain")
	world.set("current_time_index", 3)
	world.set("current_weather_index", 2)
	await _wait(1.4)
	await _save_shot(out_dir, "07-gameplay-night-storm")
	world.set("current_time_index", 1)
	world.set("current_weather_index", 0)
	world.call("try_jump")
	_advance(world, 14)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "08-pose-jump")
	_advance(world, 60)
	world.call("try_slide")
	_advance(world, 16)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "09-pose-slide")
	_advance(world, 60)
	world.call("add_packages_for_test", 5)
	world.call("debug_spawn_house", -1, 30.0)
	world.call("set_player_lane_for_test", -1)
	world.call("_try_deliver", -1)
	_advance(world, 10)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "10-delivery-throw")
	main.call("_pause_game")
	await _wait(0.5)
	await _save_shot(out_dir, "11-pause")
	main.call("_resume_game")
	root.get_node("SaveData").call("add_keys", 1)
	world.call("set_player_lane_for_test", 0)
	world.set("board_ready", false)
	world.set("grounded", true)
	world.set("jump_height", 0.0)
	world.set("vertical_velocity", 0.0)
	world.set("invincible_left", 0.0)
	world.set("fly_left", 0.0)
	world.set("fly_height", 0.0)
	world.call("debug_spawn_obstacle", 0, 0, 1.0)
	_advance(world, 80)
	await _wait(1.5)
	await _save_shot(out_dir, "12-gameover")
	main.call("_begin_run")
	world.call("add_packages_for_test", 5)
	world.call("set_player_lane_for_test", 0)
	world.set("board_ready", false)
	world.set("grounded", true)
	world.set("jump_height", 0.0)
	world.set("vertical_velocity", 0.0)
	world.set("invincible_left", 0.0)
	world.set("fly_left", 0.0)
	world.set("fly_height", 0.0)
	world.call("debug_spawn_obstacle", 0, 0, 1.0)
	_advance(world, 60)
	await _wait(0.4)
	await _save_shot(out_dir, "13-crash-carrying")
	main.call("_begin_run")
	world.set("distance_m", 492.0)
	_advance(world, 6)
	await _wait(0.3)
	await _save_shot(out_dir, "14-gate")
	main.call("_begin_run")
	world.set("chase_active", false)
	world.set("banner_left", 0.0)
	world.set("milestone_segment", 2)
	world.set("last_map_segment", 5)
	world.set("last_time_segment", 6)
	world.set("distance_m", 2600.0)
	_advance(world, 10)
	await _wait(0.3)
	await _save_shot(out_dir, "15-speed-streaks")
	main.call("_begin_run")
	world.set("current_time_index", 3)
	world.set("last_time_segment", 1)
	world.set("distance_m", 492.0)
	_advance(world, 6)
	await _wait(0.3)
	await _save_shot(out_dir, "16-gate-night")
	main.call("_begin_run")
	world.set("distance_m", 300.0)
	world.call("debug_spawn_obstacle", 3, 0, 30.0)
	world.get("packages").append({"z": 24.0, "lane": 0, "lane_pos": 0.0, "special": false, "taken": false, "flying": false, "surface": 1.2})
	_advance(world, 30)
	await _save_shot(out_dir, "17-container-top")
	main.call("_begin_run")
	world.call("_collect_powerup", 3)
	_advance(world, 40)
	await _save_shot(out_dir, "18-drone-flight")
	main.call("_begin_run")
	world.powerups.append({"z": 18.0, "lane": -1, "kind": 3, "taken": false})
	world.powerups.append({"z": 24.0, "lane": 0, "kind": 4, "taken": false})
	world.powerups.append({"z": 30.0, "lane": 1, "kind": 5, "taken": false})
	_advance(world, 2)
	await _wait(0.2)
	await _save_shot(out_dir, "19-powerups")
	main.call("_begin_run")
	world.props.append({"z": 26.0, "side": -1, "kind": "wall", "seed": 0.3})
	world.props.append({"z": 34.0, "side": 1, "kind": "gantry", "seed": 0.7})
	_advance(world, 2)
	await _wait(0.2)
	await _save_shot(out_dir, "20-street-art")
	main.call("_begin_run")
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "21-chase-board")
	world.call("debug_spawn_obstacle", 0, 0, 1.0)
	_advance(world, 12)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "22-board-break")
	main.call("_begin_run")
	world.call("debug_spawn_obstacle", 4, -1, 34.0)
	world.call("_spawn_freight_lane", 1, 34.0)
	_advance(world, 24)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "23-truck-freight")
	root.get_node("SaveData").call("add_money", 300000)
	root.get_node("SaveData").call("buy_cosmetic", "courier_sari")
	main.call("_show_shop")
	await _wait(0.5)
	await _save_shot(out_dir, "24-courier-shop")
	main.call("_begin_run")
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "25-courier-sari")
	main.call("_begin_run", true)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "26-tour-area")
	main.call("_show_shop")
	main.call("set_shop_filter", "upgrade")
	await _wait(0.5)
	await _save_shot(out_dir, "27-shop-upgrades")
	main.call("_begin_run")
	world.set("current_map_index", 4)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "28-bandung")
	main.call("_begin_run")
	world.set("current_map_index", 5)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "29-semarang")
	main.call("_begin_run")
	world.set("current_map_index", 4)
	world.set("current_time_index", 3)
	world.set("current_weather_index", 0)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "30-bandung-night")
	main.call("_begin_run")
	world.set("current_map_index", 6)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "31-palembang")
	main.call("_begin_run")
	world.set("current_map_index", 7)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "32-makassar")
	main.call("_begin_run")
	world.set("current_map_index", 8)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "33-bali")
	main.call("_begin_run")
	world.set("current_map_index", 9)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "34-lombok")
	main.call("_begin_run")
	world.set("current_map_index", 10)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "35-medan")
	main.call("_begin_run")
	world.set("current_map_index", 11)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "36-solo")
	main.call("_begin_run")
	world.set("current_map_index", 12)
	_advance(world, 30)
	await process_frame
	await process_frame
	await _save_shot(out_dir, "37-pontianak")
	main.call("_show_about")
	await _wait(0.5)
	await _save_shot(out_dir, "38-about")
	main.call("_show_badges")
	await _wait(0.5)
	await _save_shot(out_dir, "39-badges")
	print("matrix done -> ", out_dir)
	quit(0)
