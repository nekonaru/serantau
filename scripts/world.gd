class_name GameWorld
extends Node2D

signal delivery_made(amount: int, package_count: int)
signal food_collected(food_id: String)
signal bonus_money(amount: int)
signal key_gained(amount: int)
signal powerup_collected(kind: String)
signal feedback(kind: String)
signal crashed
signal run_finished(stats: Dictionary)

enum State { IDLE, RUNNING, PAUSED, CRASHED }
enum ObstacleType { LOW, HIGH, FULL, CONTAINER, TRUCK, FREIGHT }
enum PowerKind { OJEK, SHIELD, MAGNET, DRONE, SNEAKERS, MYSTERY }

const POWER_NAMES: Array[String] = ["Ojek Tumpangan", "Jas Hujan", "Magnet Paket", "Drone Kurir", "Sepatu Lari", "Paket Misteri"]
const FONT_GATE: Font = preload("res://assets/fonts/Baloo2-SemiBold.ttf")

var state: int = State.IDLE
var distance_m: float = 0.0
var scroll_distance_total: float = 0.0
var speed_mps: float = GameConfig.START_SPEED
var money_run: int = 0
var package_count: int = 0
var shield_active: bool = false
var invincible_left: float = 0.0
var boost_left: float = 0.0
var _rng_tour_seeded: bool = false
var _axis_latch: Dictionary = {}
var magnet_left: float = 0.0
var player_lane: int = 0
var player_lane_pos: float = 0.0
var jump_height: float = 0.0
var is_sliding: bool = false
var current_map_index: int = 0
var current_time_index: int = 0
var current_weather_index: int = 0
var run_clock: float = 0.0
var deliveries_made: int = 0
var packages_delivered: int = 0
var hint_text: String = ""
var banner_text: String = ""
var banner_left: float = 0.0
var _banner_priority: int = 0
var _queued_banner_text: String = ""
var _queued_banner_duration: float = 0.0
var _queued_banner_priority: int = 0
var _pattern_spawn_count: int = 0
var _pending_pattern: Array = []
var _last_spawn_extra: float = 0.0
var _accent_cache_index: int = -1
var _accent_cache: Color = Color.WHITE
var _sky_cache_key: String = ""
var _sky_cache: Array = []
var _sky_cache_hits: int = 0
var _fps_accum: float = 0.0
var _fps_frames: int = 0
var _draw_sort_callable: Callable
var _near_miss_cooldown: float = 0.0
var _weather_fade: float = 0.0
var _storm_fade: float = 0.0
var _splash_timer: float = 0.0
var _crash_elapsed: float = 0.0
var house_side: int = 0
var house_zone_ready: bool = false
var reduce_flash: bool = false
var reduce_motion: bool = false
var outline_boost: bool = false
var tutorial_enabled: bool = true

var obstacles: Array[Dictionary] = []
var packages: Array[Dictionary] = []
var powerups: Array[Dictionary] = []
var houses: Array[Dictionary] = []
var props: Array[Dictionary] = []
var particles: Array[Dictionary] = []

var rng := RandomNumberGenerator.new()
# Visual-only randomness (dust, splashes, bursts, jitter) keeps its own
# stream so it can never shift gameplay spawn order or tour determinism.
var fx_rng := RandomNumberGenerator.new()
var lane_from_pos: float = 0.0
var lane_to_pos: float = 0.0
var lane_timer: float = 0.0
var lane_duration: float = GameConfig.LANE_CHANGE_NORMAL
var pending_lane: int = 999
var vertical_velocity: float = 0.0
var grounded: bool = true
var slide_left: float = 0.0
var jump_buffer_left: float = 0.0
var slide_after_land: bool = false
var surface_height: float = 0.0
var fly_left: float = 0.0
var fly_height: float = 0.0
var sneakers_left: float = 0.0
var streak_count: int = 0
var streak_left: float = 0.0
var run_best_streak: int = 0
var run_drone_uses: int = 0
var chase_active: bool = false
var chase_until_m: float = 0.0
var next_chase_at: float = 0.0
var caught: bool = false
var tour_mode: bool = false
var tour_seed: int = 0
var tour_map_index: int = -1
var board_ready: bool = false
var board_charge: int = 0
var board_breaks: int = 0
var board_ride_left: float = 0.0
var board_color: Color = Color(0.071, 0.200, 0.231, 1.0)
var board_accent: Color = GameConfig.COL_GOLD
var _board_break_left: float = 0.0
var _drone_spawn_left: float = 0.0
var throw_pose_left: float = 0.0
var throw_side: int = 0
var run_phase: float = 0.0
var crash_left: float = 0.0
var crash_speed: float = 0.0
var crash_emitted: bool = false
var shake_left: float = 0.0
var shake_power: float = 0.0
var stumble_left: float = 0.0

var next_obstacle_at: float = 40.0
var next_package_at: float = 18.0
var next_house_at: float = 85.0
var next_powerup_at: float = 260.0
var next_prop_at: float = 0.0
var next_special_at: float = 150.0
var safe_until_m: float = GameConfig.SAFE_START_METERS
var last_map_segment: int = 0
var pending_next_map: int = -1
var last_time_segment: int = 0
var milestone_segment: int = 0
var area_distances: Dictionary = {}
var special_spawned_this_segment: bool = false

var weather_left: float = 60.0
var weather_warning_left: float = 0.0
var pending_weather: int = 0
var lightning_left: float = 2.0
var flash_left: float = 0.0

var hint_moved_lane: bool = false
var hint_jumped: bool = false
var hint_slid: bool = false

var uniform_color: Color = GameConfig.COL_TEAL
var bag_color: Color = Color(0.72, 0.53, 0.32, 1.0)
var cap_color: Color = GameConfig.COL_GOLD
var uniform_accent: Color = GameConfig.COL_GOLD
var bag_accent: Color = GameConfig.COL_CREAM
var cap_accent: Color = GameConfig.COL_TEAL_DARK
var courier_style: String = "cap"
var courier_skin: Color = Color(0.91, 0.71, 0.55, 1.0)
var courier_accent: Color = GameConfig.COL_GOLD
var upgrade_levels: Dictionary = {"magnet": 1, "drone": 1, "sneakers": 1, "ojek": 1, "board": 1}
var permanent_score_multiplier: float = 1.0

var touch_active: bool = false
var touch_start: Vector2 = Vector2.ZERO
var _last_tap_ms: int = -10000
var paused_from_state: int = State.RUNNING
var _paused_drawn: bool = false
var _paused_size: Vector2 = Vector2.ZERO
var _draw_entries: Array[Dictionary] = []
var _squash: float = 0.0
var _stretch: float = 0.0
var _slide_pose: float = 0.0
var _lane_velocity: float = 0.0
var _package_lag_x: float = 0.0
var _stride_index: int = 0
var _object_fade: float = 1.0
var current_move_speed: float = 3.0
var _throw_projectiles: Array[Dictionary] = []


func _ready() -> void:
	rng.randomize()
	_draw_sort_callable = Callable(self, "_draw_entry_before")
	set_idle_mode()


func set_cosmetics(uniform: Color, bag: Color, cap: Color, uniform_accent_color: Color = Color(0.722, 0.537, 0.231, 1.0), bag_accent_color: Color = Color(0.976, 0.953, 0.902, 1.0), cap_accent_color: Color = Color(0.071, 0.200, 0.231, 1.0), style: String = "cap", skin: Color = Color(0.91, 0.71, 0.55, 1.0), accent: Color = Color(0.722, 0.537, 0.231, 1.0)) -> void:
	uniform_color = uniform
	bag_color = bag
	cap_color = cap
	uniform_accent = uniform_accent_color
	bag_accent = bag_accent_color
	cap_accent = cap_accent_color
	courier_style = style
	courier_skin = skin
	courier_accent = accent
	queue_redraw()


func set_upgrade_levels(levels: Dictionary) -> void:
	for upgrade_v: Variant in GameConfig.UPGRADES:
		var upgrade_id: String = String((upgrade_v as Dictionary).get("id", ""))
		if upgrade_id != "":
			upgrade_levels[upgrade_id] = clampi(int(levels.get(upgrade_id, 1)), 1, 5)
	queue_redraw()


func _upgrade_level(upgrade_id: String) -> int:
	return clampi(int(upgrade_levels.get(upgrade_id, 1)), 1, 5)


func board_needed() -> int:
	return maxi(10, GameConfig.BOARD_RECHARGE_PACKAGES - (_upgrade_level("board") - 1) * 3)


func set_permanent_score_multiplier(value: float) -> void:
	permanent_score_multiplier = maxf(value, 1.0)


func set_tour_mode(enabled: bool, seed_value: int = 0, map_index: int = -1) -> void:
	tour_mode = enabled
	tour_seed = seed_value
	tour_map_index = map_index


func _resolved_tour_map_index() -> int:
	if tour_map_index >= 0:
		return clampi(tour_map_index, 0, GameConfig.map_count() - 1)
	return clampi(GameConfig.TOUR_MAP_INDEX, 0, GameConfig.map_count() - 1)


func set_board_cosmetic(board: Color, accent: Color) -> void:
	board_color = board
	board_accent = accent
	queue_redraw()


func set_reduce_flash(enabled: bool) -> void:
	reduce_flash = enabled


func set_reduce_motion(enabled: bool) -> void:
	reduce_motion = enabled


func set_outline_boost(enabled: bool) -> void:
	outline_boost = enabled
	queue_redraw()


func set_tutorial_enabled(enabled: bool) -> void:
	tutorial_enabled = enabled


func set_idle_mode() -> void:
	state = State.IDLE
	_clear_objects()
	distance_m = 0.0
	package_count = 0
	money_run = 0
	next_prop_at = 0.0
	player_lane = 0
	player_lane_pos = 0.0
	jump_height = 0.0
	grounded = true
	is_sliding = false
	throw_pose_left = 0.0
	throw_side = 0
	surface_height = 0.0
	fly_left = 0.0
	fly_height = 0.0
	sneakers_left = 0.0
	streak_count = 0
	streak_left = 0.0
	chase_active = false
	chase_until_m = 0.0
	next_chase_at = 0.0
	caught = false
	tour_mode = false
	board_ready = false
	board_charge = 0
	board_breaks = 0
	board_ride_left = 0.0
	_board_break_left = 0.0
	hint_text = ""
	banner_text = ""
	banner_left = 0.0
	_banner_priority = 0
	_queued_banner_text = ""
	_queued_banner_duration = 0.0
	_queued_banner_priority = 0
	queue_redraw()


func start_run() -> void:
	_clear_objects()
	state = State.RUNNING
	distance_m = 0.0
	speed_mps = GameConfig.START_SPEED
	money_run = 0
	package_count = 0
	shield_active = false
	invincible_left = 0.0
	boost_left = 0.0
	magnet_left = 0.0
	player_lane = 0
	player_lane_pos = 0.0
	_last_tap_ms = -10000
	lane_from_pos = 0.0
	lane_to_pos = 0.0
	lane_timer = GameConfig.LANE_CHANGE_NORMAL
	pending_lane = 999
	jump_height = 0.0
	vertical_velocity = 0.0
	grounded = true
	slide_left = 0.0
	jump_buffer_left = 0.0
	slide_after_land = false
	throw_pose_left = 0.0
	throw_side = 0
	surface_height = 0.0
	fly_left = 0.0
	fly_height = 0.0
	sneakers_left = 0.0
	streak_count = 0
	streak_left = 0.0
	run_best_streak = 0
	run_drone_uses = 0
	_fps_accum = 0.0
	_fps_frames = 0
	chase_active = true
	chase_until_m = GameConfig.CHASE_DISTANCE_METERS
	next_chase_at = GameConfig.CHASE_REPEAT_METERS
	caught = false
	board_ready = true
	board_charge = 0
	board_breaks = 0
	board_ride_left = 0.0
	_board_break_left = 0.0
	_drone_spawn_left = 0.0
	if _rng_tour_seeded:
		rng.randomize()
		_rng_tour_seeded = false
	current_map_index = _random_start_map()
	if tour_mode:
		current_map_index = _resolved_tour_map_index()
		rng.seed = tour_seed
		_rng_tour_seeded = true
	current_time_index = 0
	current_weather_index = 0
	run_clock = 0.0
	deliveries_made = 0
	packages_delivered = 0
	crash_left = 0.0
	crash_speed = 0.0
	crash_emitted = false
	shake_left = 0.0
	stumble_left = 0.0
	_squash = 0.0
	_stretch = 0.0
	_slide_pose = 0.0
	_lane_velocity = 0.0
	_package_lag_x = 0.0
	_stride_index = 0
	_pattern_spawn_count = 0
	next_obstacle_at = GameConfig.SAFE_START_METERS
	next_package_at = 18.0
	next_house_at = 85.0
	next_powerup_at = 260.0
	next_special_at = 150.0
	safe_until_m = GameConfig.SAFE_START_METERS
	last_map_segment = 0
	pending_next_map = -1
	last_time_segment = 0
	milestone_segment = 0
	area_distances.clear()
	special_spawned_this_segment = false
	fx_rng.randomize()
	weather_left = 0.0
	weather_warning_left = 0.0
	pending_weather = 0
	lightning_left = 3.0
	flash_left = 0.0
	hint_moved_lane = false
	hint_jumped = false
	hint_slid = false
	house_side = 0
	house_zone_ready = false
	banner_text = ""
	banner_left = 0.0
	_banner_priority = 0
	_queued_banner_text = ""
	_queued_banner_duration = 0.0
	_queued_banner_priority = 0
	_show_banner("Lari! Satpam depo mengejar!", 2.2)
	queue_redraw()


func pause_game() -> void:
	if state == State.RUNNING or state == State.CRASHED:
		paused_from_state = state
		state = State.PAUSED
		queue_redraw()


func resume_game() -> void:
	if state == State.PAUSED:
		state = paused_from_state if paused_from_state != State.PAUSED else State.RUNNING
		queue_redraw()


func get_score() -> int:
	return int(floor(float(int(floor(distance_m)) + money_run / 100) * permanent_score_multiplier))


func get_hud_state() -> Dictionary:
	var house: Dictionary = _active_house()
	var side: int = 0
	var zone: bool = false
	var house_distance: int = 0
	var house_min: int = 0
	if not house.is_empty():
		side = int(house.get("side", 0))
		house_distance = maxi(int(round(float(house.get("z", 0.0)))), 0)
		house_min = int(house.get("min_packages", 0))
		zone = float(house.get("z", 999.0)) <= GameConfig.HOUSE_ZONE_METERS
	var next_gate_m: int = maxi(int(round(float(last_map_segment + 1) * GameConfig.MAP_LENGTH_METERS - distance_m)), 0)
	var map: Dictionary = GameConfig.map_data(current_map_index)
	return {
		"distance": int(floor(distance_m)),
		"money_run": money_run,
		"score": get_score(),
		"packages": package_count,
		"speed": speed_mps,
		"map_name": String(map.get("name", "")),
		"map_index": current_map_index,
		"time_name": GameConfig.TIME_NAMES[current_time_index],
		"time_index": current_time_index,
		"weather_name": GameConfig.WEATHER_NAMES[current_weather_index],
		"weather_index": current_weather_index,
		"weather_left": int(ceilf(weather_left)),
		"shield": shield_active,
		"invincible_left": invincible_left,
		"magnet_left": magnet_left,
		"fly_left": fly_left,
		"sneakers_left": sneakers_left,
		"streak_mult": streak_multiplier(),
		"streak_left": streak_left,
		"score_mult": permanent_score_multiplier,
		"chase": chase_active,
		"caught": caught,
		"tour_mode": tour_mode,
		"board_ready": board_ready,
		"board_charge": board_charge,
		"board_needed": board_needed(),
		"board_ride_left": board_ride_left,
		"house_side": side,
		"house_zone": zone,
		"house_distance": house_distance,
		"house_min": house_min,
		"next_gate_m": next_gate_m,
		"hint": hint_text,
		"banner": banner_text if banner_left > 0.0 else "",
		"banner_alpha": clampf(banner_left, 0.0, 1.0),
		"state": state,
	}


func _clear_objects() -> void:
	_pending_pattern.clear()
	obstacles.clear()
	packages.clear()
	powerups.clear()
	houses.clear()
	props.clear()
	particles.clear()
	_throw_projectiles.clear()


func _random_start_map() -> int:
	return rng.randi_range(0, GameConfig.map_count() - 1)


func _show_banner(text: String, duration: float, priority: int = 1) -> void:
	if banner_left > 0.0 and priority <= _banner_priority:
		if priority >= _queued_banner_priority:
			_queued_banner_text = text
			_queued_banner_duration = duration
			_queued_banner_priority = priority
		return
	banner_text = text
	banner_left = duration
	_banner_priority = priority


func _process(delta: float) -> void:
	if state == State.PAUSED:
		var current_size: Vector2 = get_viewport_rect().size
		if not _paused_drawn or current_size != _paused_size:
			_paused_size = current_size
			_paused_drawn = true
			queue_redraw()
		return
	_paused_drawn = false
	advance_simulation(clampf(delta, 0.0, 0.05))
	queue_redraw()


func advance_simulation(delta: float) -> void:
	if delta <= 0.0 or state == State.PAUSED:
		return

	_update_timers(delta)

	var move_speed: float = 0.0
	if state == State.IDLE:
		move_speed = 3.0
		current_move_speed = 3.0
		run_phase += delta * 7.0
	elif state == State.RUNNING:
		var base_speed: float = GameConfig.speed_for_distance(distance_m)
		speed_mps = minf(base_speed * (1.25 if boost_left > 0.0 else 1.0), GameConfig.MAX_SPEED)
		move_speed = speed_mps
		current_move_speed = speed_mps
		run_clock += delta
		if delta > 0.0:
			_fps_accum += 1.0 / delta
			_fps_frames += 1
		run_phase += delta * (6.0 + speed_mps * 0.55) if grounded and not is_sliding else delta * 2.0
		var stride: int = int(floor(run_phase / PI))
		if stride != _stride_index:
			_stride_index = stride
			if grounded and not is_sliding:
				var dust_pos: Vector2 = _player_screen_pos() + Vector2(fx_rng.randf_range(-16.0, 16.0) * _width_scale(_view_size()), 6.0 - _surface_px())
				_spawn_burst(dust_pos, Color(0.92, 0.88, 0.75, 1.0), 2, 45.0, 0.30, 3.0, 120.0)
				feedback.emit("step")
		if current_weather_index >= 1:
			_splash_timer -= delta
			if _splash_timer <= 0.0:
				_splash_timer = fx_rng.randf_range(0.12, 0.25)
				var splash_lane: float = float([-0.7, 0.0, 0.7][fx_rng.randi_range(0, 2)])
				var splash_z: float = fx_rng.randf_range(5.0, 14.0)
				_spawn_burst(_screen_pos_for(splash_lane, splash_z) + Vector2(0.0, -2.0), Color(0.70, 0.85, 0.95, 1.0), 3, 42.0, 0.25, 2.5, 320.0)
	elif state == State.CRASHED:
		crash_speed = maxf(crash_speed - delta * 26.0, 0.0)
		move_speed = crash_speed
		current_move_speed = crash_speed
		_crash_elapsed += delta
		crash_left -= delta
		if crash_left <= 0.0 and not crash_emitted:
			crash_emitted = true
			run_finished.emit(get_run_stats())

	if move_speed > 0.0:
		var travelled: float = move_speed * delta
		scroll_distance_total += travelled
		if state == State.RUNNING:
			distance_m += travelled
			area_distances[current_map_index] = float(area_distances.get(current_map_index, 0.0)) + travelled
		_move_objects(move_speed, delta)

	if state == State.RUNNING:
		if chase_active and distance_m >= chase_until_m:
			chase_active = false
			_show_banner("Lolos dari satpam depo!", 1.8, 2)
			feedback.emit("escape")
		elif not chase_active and distance_m >= next_chase_at:
			chase_active = true
			chase_until_m = distance_m + GameConfig.CHASE_DISTANCE_METERS
			next_chase_at = distance_m + GameConfig.CHASE_REPEAT_METERS
			_show_banner("Satpam kembali mengejar!", 1.8, 2)
		_update_lane(delta)
		_update_jump(delta)
		_update_spawning()
		_update_map_time_weather(delta)
		_update_hints()

	_update_house_hud()
	_update_particles(delta)
	_update_throws(delta)


func get_run_stats() -> Dictionary:
	return {
		"distance": int(floor(distance_m)),
		"money_run": money_run,
		"score": get_score(),
		"deliveries": deliveries_made,
		"packages_delivered": packages_delivered,
		"carried": package_count,
		"best_streak": run_best_streak,
		"drone_uses": run_drone_uses,
		"caught": caught,
		"board_breaks": board_breaks,
		"tour_mode": tour_mode,
		"map_index": current_map_index,
		"map_name": String(GameConfig.map_data(current_map_index).get("name", "")),
		"area_distances": area_distances.duplicate(),
		"run_seconds": int(run_clock),
		"avg_fps": int(round(_fps_accum / float(_fps_frames))) if _fps_frames > 0 else 0,
	}


func _update_timers(delta: float) -> void:
	invincible_left = maxf(invincible_left - delta, 0.0)
	boost_left = maxf(boost_left - delta, 0.0)
	magnet_left = maxf(magnet_left - delta, 0.0)
	jump_buffer_left = maxf(jump_buffer_left - delta, 0.0)
	slide_left = maxf(slide_left - delta, 0.0)
	throw_pose_left = maxf(throw_pose_left - delta, 0.0)
	is_sliding = slide_left > 0.0 and grounded
	_squash = maxf(_squash - delta * 6.5, 0.0)
	_stretch = maxf(_stretch - delta * 6.0, 0.0)
	var slide_target: float = 1.0 if is_sliding or slide_after_land else 0.0
	_slide_pose = move_toward(_slide_pose, slide_target, delta * 3.4)
	if lane_timer >= lane_duration:
		_lane_velocity = lerpf(_lane_velocity, 0.0, clampf(delta * 8.0, 0.0, 1.0))
	_package_lag_x = lerpf(_package_lag_x, clampf(-_lane_velocity * 0.012, -10.0, 10.0), clampf(delta * 9.0, 0.0, 1.0))
	banner_left = maxf(banner_left - delta, 0.0)
	if banner_left <= 0.0 and _queued_banner_text != "":
		banner_text = _queued_banner_text
		banner_left = _queued_banner_duration
		_banner_priority = _queued_banner_priority
		_queued_banner_text = ""
		_queued_banner_duration = 0.0
		_queued_banner_priority = 0
	_near_miss_cooldown = maxf(_near_miss_cooldown - delta, 0.0)
	_weather_fade = move_toward(_weather_fade, 1.0 if current_weather_index > 0 else 0.0, delta * 0.8)
	_storm_fade = move_toward(_storm_fade, 1.0 if current_weather_index == 2 else 0.0, delta * 0.8)
	shake_left = maxf(shake_left - delta, 0.0)
	flash_left = maxf(flash_left - delta, 0.0)
	var was_flying: bool = fly_left > 0.0
	fly_left = maxf(fly_left - delta, 0.0)
	if was_flying and fly_left <= 0.0:
		# Dropping from drone height can land in an obstacle, so the
		# landing gets a short safe window without a speed boost.
		invincible_left = maxf(invincible_left, 1.0)
	if fly_left > 0.0:
		fly_height = move_toward(fly_height, GameConfig.DRONE_HEIGHT, delta * 7.0)
		if fly_height > 2.5:
			_drone_spawn_left -= delta
			if _drone_spawn_left <= 0.0:
				_drone_spawn_left = 1.1
				_spawn_air_packages()
	sneakers_left = maxf(sneakers_left - delta, 0.0)
	_board_break_left = maxf(_board_break_left - delta, 0.0)
	board_ride_left = maxf(board_ride_left - delta, 0.0)
	stumble_left = maxf(stumble_left - delta, 0.0)
	if streak_left > 0.0:
		streak_left -= delta
		if streak_left <= 0.0:
			if streak_count >= 5:
				feedback.emit("streak_end")
			streak_count = 0


func _spawn_air_packages() -> void:
	var air_lane: int = rng.randi_range(-1, 1)
	for i: int in 5:
		packages.append({
			"z": 26.0 - float(i) * 4.0,
			"lane": air_lane,
			"lane_pos": float(air_lane),
			"special": false,
			"taken": false,
			"flying": false,
			"surface": GameConfig.DRONE_HEIGHT,
		})


func _bump_streak(amount: int) -> void:
	streak_count = mini(streak_count + amount, 99)
	streak_left = GameConfig.STREAK_TIMEOUT
	run_best_streak = maxi(run_best_streak, streak_count)


func streak_multiplier() -> float:
	return 1.0 + float(mini(streak_count, 20)) * 0.05


func _update_lane(delta: float) -> void:
	if lane_timer >= lane_duration:
		return
	var previous_pos: float = player_lane_pos
	lane_timer += delta
	var t: float = clampf(lane_timer / maxf(lane_duration, 0.01), 0.0, 1.0)
	var eased: float = t * t * (3.0 - 2.0 * t)
	player_lane_pos = lerpf(lane_from_pos, lane_to_pos, eased)
	if delta > 0.001:
		var instant_velocity: float = (player_lane_pos - previous_pos) / delta
		_lane_velocity = lerpf(_lane_velocity, instant_velocity, clampf(delta * 14.0, 0.0, 1.0))
	if t >= 1.0:
		player_lane_pos = lane_to_pos
		if pending_lane != 999 and pending_lane != player_lane:
			var next_lane: int = pending_lane
			pending_lane = 999
			_start_lane_change(next_lane)
		else:
			pending_lane = 999


func _surface_container() -> Dictionary:
	var lane_here: int = clampi(int(round(player_lane_pos)), -1, 1)
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("type", -1)) != ObstacleType.CONTAINER or bool(obstacle.get("broken", false)):
			continue
		if int(obstacle.get("lane", 99)) != lane_here:
			continue
		var far_z: float = float(obstacle.get("z", 0.0))
		var near_z: float = far_z - float(obstacle.get("len", GameConfig.CONTAINER_LEN))
		if 0.0 >= near_z and 0.0 <= far_z:
			return obstacle
	return {}


func _surface_height_at_player() -> float:
	var container: Dictionary = _surface_container()
	if container.is_empty():
		return 0.0
	var far_z: float = float(container.get("z", 0.0))
	var length_now: float = float(container.get("len", GameConfig.CONTAINER_LEN))
	var rel: float = length_now - far_z
	if rel < GameConfig.CONTAINER_RAMP:
		return GameConfig.CONTAINER_HEIGHT * clampf(rel / GameConfig.CONTAINER_RAMP, 0.0, 1.0)
	return GameConfig.CONTAINER_HEIGHT


func _container_under_package(package: Dictionary) -> bool:
	var lane_here: int = int(package.get("lane", 0))
	var package_z: float = float(package.get("z", 0.0))
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("type", -1)) != ObstacleType.CONTAINER or bool(obstacle.get("broken", false)):
			continue
		if int(obstacle.get("lane", 99)) != lane_here:
			continue
		var far_z: float = float(obstacle.get("z", 0.0))
		var near_z: float = far_z - float(obstacle.get("len", GameConfig.CONTAINER_LEN))
		if package_z >= near_z and package_z <= far_z:
			return true
	return false


func _update_jump(delta: float) -> void:
	var surf: float = _surface_height_at_player()
	if fly_left > 0.0:
		surface_height = surf
		grounded = false
		jump_height = 0.0
		vertical_velocity = 0.0
		return
	if fly_height > 0.02:
		jump_height += fly_height
		fly_height = 0.0
		grounded = false
		vertical_velocity = 0.0
		surface_height = surf
	if grounded:
		if surf < surface_height - 0.001:
			grounded = false
			jump_height = surface_height - surf
			surface_height = surf
			vertical_velocity = 0.0
		elif surf > surface_height + 0.5:
			var container: Dictionary = _surface_container()
			if not container.is_empty():
				_hit_obstacle(container)
				return
			surface_height = surf
		else:
			surface_height = surf
			jump_height = 0.0
			return
	vertical_velocity -= GameConfig.GRAVITY * delta
	jump_height += vertical_velocity * delta
	if jump_height <= 0.0:
		jump_height = 0.0
		grounded = true
		vertical_velocity = 0.0
		surface_height = surf
		_squash = 1.0
		_spawn_burst(_player_screen_pos() + Vector2(0.0, 6.0 - _surface_px()), Color(0.92, 0.88, 0.75, 1.0), 6, 75.0, 0.35, 4.0, 180.0)
		feedback.emit("land")
		if surf >= GameConfig.CONTAINER_HEIGHT - 0.001:
			_bump_streak(1)
		if slide_after_land:
			slide_after_land = false
			_start_slide()
		elif jump_buffer_left > 0.0:
			jump_buffer_left = 0.0
			_start_jump()


func _move_objects(move_speed: float, delta: float) -> void:
	var travelled: float = move_speed * delta

	for i: int in range(props.size() - 1, -1, -1):
		var prop: Dictionary = props[i]
		prop["z"] = float(prop.get("z", 0.0)) - travelled
		if float(prop["z"]) < -6.0:
			props.remove_at(i)
		else:
			props[i] = prop

	for i: int in range(houses.size() - 1, -1, -1):
		var house: Dictionary = houses[i]
		var old_z: float = float(house.get("z", 0.0))
		var new_z: float = old_z - travelled
		house["z"] = new_z
		if new_z < -5.0:
			houses.remove_at(i)
			continue
		if new_z <= 0.0 and old_z > 0.0 and not bool(house.get("delivered", false)) and not bool(house.get("missed", false)):
			house["missed"] = true
			house["active"] = false
			next_house_at = distance_m + rng.randf_range(100.0, 140.0)
			if state == State.RUNNING:
				_show_banner("Rumah terlewat. Paket tetap dibawa.", 1.8)
				feedback.emit("miss")
		houses[i] = house

	for i: int in range(obstacles.size() - 1, -1, -1):
		var obstacle: Dictionary = obstacles[i]
		var old_z: float = float(obstacle.get("z", 0.0))
		var obstacle_travelled: float = travelled
		if int(obstacle.get("type", -1)) == ObstacleType.TRUCK:
			obstacle_travelled += GameConfig.TRUCK_SPEED_MPS * delta
		var new_z: float = old_z - obstacle_travelled
		obstacle["z"] = new_z
		if new_z < -5.0:
			obstacles.remove_at(i)
			continue
		if state == State.RUNNING and int(obstacle.get("type", -1)) == ObstacleType.TRUCK and not bool(obstacle.get("horned", false)) and new_z <= 40.0 and new_z > 0.0:
			obstacle["horned"] = true
			feedback.emit("horn")
		if old_z > 0.0 and new_z <= 0.0 and not bool(obstacle.get("passed", false)):
			obstacle["passed"] = true
			_handle_obstacle_crossing(obstacle)
		obstacles[i] = obstacle

	for i: int in range(packages.size() - 1, -1, -1):
		var package: Dictionary = packages[i]
		var old_z: float = float(package.get("z", 0.0))
		var extra: float = travelled * 2.4 if bool(package.get("flying", false)) else travelled
		var new_z: float = old_z - extra
		package["z"] = new_z
		if is_equal_approx(float(package.get("surface", 0.0)), GameConfig.CONTAINER_HEIGHT) and not bool(package.get("flying", false)):
			if not _container_under_package(package):
				package["surface"] = 0.0
		if bool(package.get("flying", false)):
			package["lane_pos"] = lerpf(float(package.get("lane_pos", float(package.get("lane", 0)))), player_lane_pos, clampf(delta * 7.0, 0.0, 1.0))
			if fx_rng.randf() < 0.25:
				_spawn_burst(_screen_pos_for(float(package.get("lane_pos", 0.0)), float(package.get("z", 0.0))) + Vector2(0.0, -18.0), GameConfig.COL_GOLD_LIGHT, 1, 18.0, 0.30, 3.0, 0.0)
		if new_z < -4.0:
			packages.remove_at(i)
			continue
		if bool(package.get("flying", false)):
			if new_z <= 1.1 and state == State.RUNNING:
				_try_collect_package(package, i)
				if bool(package.get("taken", false)):
					packages.remove_at(i)
					continue
			packages[i] = package
			continue
		if magnet_left > 0.0 and new_z < 12.0 and absf(float(package.get("lane_pos", float(package.get("lane", 0)))) - player_lane_pos) >= 0.52:
			package["flying"] = true
			packages[i] = package
			continue
		if old_z > 1.1 and new_z <= 1.1 and not bool(package.get("taken", false)) and state == State.RUNNING:
			_try_collect_package(package, i)
			if i < packages.size():
				packages[i] = package
			continue
		packages[i] = package

	for i: int in range(powerups.size() - 1, -1, -1):
		var powerup: Dictionary = powerups[i]
		var old_z: float = float(powerup.get("z", 0.0))
		var new_z: float = old_z - travelled
		powerup["z"] = new_z
		if new_z < -4.0:
			powerups.remove_at(i)
			continue
		if old_z > 1.1 and new_z <= 1.1 and not bool(powerup.get("taken", false)) and state == State.RUNNING and fly_height <= 2.0 and surface_height < GameConfig.CONTAINER_HEIGHT:
			if absf(float(powerup.get("lane", 0)) - player_lane_pos) < 0.52:
				powerup["taken"] = true
				_collect_powerup(int(powerup.get("kind", 0)))
				powerups.remove_at(i)
				continue
		powerups[i] = powerup


func _update_spawning() -> void:
	while scroll_distance_total >= next_prop_at:
		_spawn_prop()
		next_prop_at += rng.randf_range(9.0, 16.0)

	if distance_m >= next_obstacle_at:
		if distance_m < safe_until_m:
			next_obstacle_at = maxf(next_obstacle_at, safe_until_m)
		else:
			# Spawning exactly on the threshold keeps row spacing exact
			# even though frames overshoot it by up to one frame of travel.
			var overshoot: float = maxf(distance_m - next_obstacle_at, 0.0)
			if _spawn_obstacle_pattern(overshoot):
				var gap_seconds: float
				if tour_mode:
					gap_seconds = _tour_gap_seconds()
				else:
					gap_seconds = rng.randf_range(1.15, 1.55)
					if distance_m < 250.0:
						gap_seconds = rng.randf_range(1.35, 1.70)
					elif distance_m >= 800.0:
						gap_seconds = rng.randf_range(1.0, 1.30)
				var gap: float = maxf(15.0, speed_mps * gap_seconds) + _last_spawn_extra
				next_obstacle_at += gap
			else:
				next_obstacle_at += 1.0

	if distance_m >= next_package_at:
		_spawn_package_group()
		next_package_at += rng.randf_range(22.0, 34.0)

	if distance_m >= next_special_at and not special_spawned_this_segment:
		_spawn_special_package()
		special_spawned_this_segment = true

	if distance_m >= next_house_at and package_count > 0:
		if _spawn_house():
			next_house_at = distance_m + 10000.0
		else:
			next_house_at = distance_m + 15.0

	if distance_m >= next_powerup_at:
		_spawn_powerup()
		next_powerup_at += rng.randf_range(620.0, 950.0)


func _tour_gap_seconds() -> float:
	var local_rng := RandomNumberGenerator.new()
	local_rng.seed = tour_seed + 555000 + _pattern_spawn_count * 104729
	if distance_m < 250.0:
		return local_rng.randf_range(1.35, 1.70)
	if distance_m >= 800.0:
		return local_rng.randf_range(1.0, 1.30)
	return local_rng.randf_range(1.15, 1.55)


func _spawn_prop() -> void:
	var side: int = -1 if rng.randf() < 0.5 else 1
	var kind: String = "tree"
	var roll: float = rng.randf()
	if roll < 0.28:
		kind = "tree"
	elif roll < 0.42:
		kind = "bush"
	elif roll < 0.58:
		kind = "lamp"
	elif roll < 0.72:
		kind = "shop"
	elif roll < 0.84:
		kind = "wall"
	elif roll < 0.93:
		kind = "gantry"
	elif current_time_index == 0:
		kind = "kid"
	props.append({"z": GameConfig.SPAWN_DISTANCE, "side": side, "kind": kind, "seed": rng.randf()})


func _resolve_house_pattern_conflict(pattern: Array) -> Array:
	var house: Dictionary = _active_house()
	if house.is_empty():
		return pattern
	var house_z: float = float(house.get("z", 999.0))
	if absf(GameConfig.SPAWN_DISTANCE - house_z) >= 8.0:
		return pattern
	var side: int = int(house.get("side", 0))
	if side < -1 or side > 1 or pattern.size() < 3:
		return pattern
	var resolved: Array = pattern.duplicate()
	if int(resolved[side + 1]) == ObstacleType.FULL:
		resolved[side + 1] = -1
	return resolved


func _avoid_full_barriers(lane: int, start_z: float) -> float:
	var adjusted: float = start_z
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		var obstacle_type: int = int(obstacle.get("type", -1))
		if int(obstacle.get("lane", 99)) == lane and (obstacle_type == ObstacleType.FULL or obstacle_type == ObstacleType.CONTAINER):
			if absf(float(obstacle.get("z", 0.0)) - adjusted) < 7.0:
				adjusted += 8.0
	return adjusted


func _pattern_has_truck(pattern: Array) -> bool:
	for value_v: Variant in pattern:
		if int(value_v) == ObstacleType.TRUCK:
			return true
	return false


func _truck_spawn_clearance() -> bool:
	var nearest_z: float = -100.0
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if bool(obstacle.get("broken", false)):
			continue
		nearest_z = maxf(nearest_z, float(obstacle.get("z", 0.0)))
	if nearest_z < 0.0:
		return true
	var closing: float = GameConfig.TRUCK_SPEED_MPS * GameConfig.SPAWN_DISTANCE / maxf(speed_mps + GameConfig.TRUCK_SPEED_MPS, 1.0)
	return GameConfig.SPAWN_DISTANCE - nearest_z >= closing + 17.0


func _spawn_obstacle_pattern(z_offset: float = 0.0) -> bool:
	var spawn_z: float = GameConfig.SPAWN_DISTANCE - z_offset
	var pattern: Array
	if not _pending_pattern.is_empty():
		pattern = _pending_pattern.duplicate()
	elif tutorial_enabled and _pattern_spawn_count < 3:
		var guided: Array = [
			[-1, ObstacleType.LOW, -1],
			[-1, ObstacleType.HIGH, -1],
			[-1, ObstacleType.FULL, -1],
		]
		pattern = guided[_pattern_spawn_count] as Array
	else:
		var pool: Array = _pattern_pool()
		if pool.is_empty():
			return false
		var pick_rng: RandomNumberGenerator = rng
		if tour_mode:
			var local_rng := RandomNumberGenerator.new()
			local_rng.seed = tour_seed + _pattern_spawn_count * 7919
			pick_rng = local_rng
		pattern = _resolve_house_pattern_conflict(pool[pick_rng.randi_range(0, pool.size() - 1)] as Array)
	if _pattern_has_truck(pattern) and not _truck_spawn_clearance():
		_pending_pattern = pattern.duplicate()
		return false
	_pending_pattern.clear()
	_last_spawn_extra = 0.0
	_pattern_spawn_count += 1
	for lane: int in [-1, 0, 1]:
		var obstacle_type: int = int(pattern[lane + 1])
		if obstacle_type < 0:
			continue
		if obstacle_type == ObstacleType.FREIGHT:
			_last_spawn_extra = GameConfig.CONTAINER_LEN + GameConfig.FREIGHT_GAP_METERS
			_spawn_freight_lane(lane, spawn_z)
			continue
		obstacles.append({
			"z": spawn_z,
			"lane": lane,
			"type": obstacle_type,
			"passed": false,
			"broken": false,
			"len": GameConfig.CONTAINER_LEN if obstacle_type == ObstacleType.CONTAINER else 0.0,
			"seed": rng.randf(),
			"row": _pattern_spawn_count,
		})
	return true


func _spawn_freight_lane(lane: int, near_far_z: float) -> void:
	for segment: int in 2:
		obstacles.append({
			"z": near_far_z + float(segment) * (GameConfig.CONTAINER_LEN + GameConfig.FREIGHT_GAP_METERS),
			"lane": lane,
			"type": ObstacleType.CONTAINER,
			"passed": false,
			"broken": false,
			"len": GameConfig.CONTAINER_LEN,
			"seed": rng.randf(),
			"freight_segment": segment,
			"row": _pattern_spawn_count,
		})


func _pattern_pool() -> Array:
	var low: int = ObstacleType.LOW
	var high: int = ObstacleType.HIGH
	var full: int = ObstacleType.FULL
	var container: int = ObstacleType.CONTAINER
	var truck: int = ObstacleType.TRUCK
	var freight: int = ObstacleType.FREIGHT
	var free: int = -1
	if distance_m < 250.0:
		return [
			[low, free, free],
			[free, high, free],
			[free, free, full],
			[free, low, free],
			[full, free, free],
			[free, free, high],
		]
	if distance_m < 800.0:
		return [
			[low, high, free],
			[full, low, free],
			[high, full, free],
			[free, full, high],
			[low, free, high],
			[free, low, full],
			[high, free, full],
			[full, free, low],
			[container, low, free],
			[free, container, high],
			[truck, free, low],
			[free, freight, high],
		]
	if distance_m >= 3000.0:
		return [
			[truck, low, high],
			[full, truck, free],
			[container, truck, free],
			[high, freight, low],
			[freight, free, truck],
			[low, high, container],
			[container, container, free],
			[truck, free, freight],
			[free, truck, high],
			[container, full, low],
			[low, truck, freight],
			[high, container, truck],
			[full, container, truck],
		]
	return [
		[low, high, full],
		[full, low, high],
		[high, full, low],
		[low, free, full],
		[full, high, free],
		[low, low, high],
		[high, full, full],
		[full, high, high],
		[container, full, low],
		[high, container, free],
		[truck, freight, free],
		[free, truck, high],
		[freight, full, truck],
	]


func _spawn_package_group() -> void:
	var containers: Array = []
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("type", -1)) == ObstacleType.CONTAINER and not bool(obstacle.get("broken", false)):
			containers.append(obstacle)
	if not containers.is_empty() and rng.randf() < 0.35:
		var container: Dictionary = containers[rng.randi_range(0, containers.size() - 1)] as Dictionary
		var top_lane: int = int(container.get("lane", 0))
		var far_z: float = float(container.get("z", 0.0))
		for i: int in 4:
			packages.append({
				"z": far_z - 1.5 - float(i) * 2.2,
				"lane": top_lane,
				"lane_pos": float(top_lane),
				"special": false,
				"taken": false,
				"flying": false,
				"surface": GameConfig.CONTAINER_HEIGHT,
			})
		return
	var lane: int = rng.randi_range(-1, 1)
	var start_z: float = _avoid_full_barriers(lane, GameConfig.SPAWN_DISTANCE)
	var shape_roll: float = rng.randf()
	if shape_roll < 0.22:
		var zig_dir: int = 1 if lane < 1 else -1
		if lane == 0 and rng.randf() < 0.5:
			zig_dir = -1
		for i: int in 6:
			var zig_pos: float = clampf(float(lane) + float(zig_dir) * float(maxi(i - 1, 0)) * 0.5, -1.0, 1.0)
			packages.append({
				"z": start_z + float(i) * 1.5,
				"lane": clampi(int(round(zig_pos)), -1, 1),
				"lane_pos": zig_pos,
				"special": false,
				"taken": false,
				"flying": false,
				"surface": 0.0,
			})
		return
	if shape_roll < 0.42:
		var arc_surfaces: Array[float] = [0.0, 0.45, 0.85, 0.45, 0.0]
		for i: int in arc_surfaces.size():
			packages.append({
				"z": start_z + float(i) * 1.6,
				"lane": lane,
				"lane_pos": float(lane),
				"special": false,
				"taken": false,
				"flying": false,
				"surface": arc_surfaces[i],
			})
		return
	if shape_roll < 0.58:
		var diag_from: float = -1.0 if rng.randf() < 0.5 else 1.0
		for i: int in 6:
			var diag_pos: float = lerpf(diag_from, -diag_from, float(i) / 5.0)
			packages.append({
				"z": start_z + float(i) * 1.5,
				"lane": clampi(int(round(diag_pos)), -1, 1),
				"lane_pos": diag_pos,
				"special": false,
				"taken": false,
				"flying": false,
				"surface": 0.0,
			})
		return
	for i: int in 4:
		packages.append({
			"z": start_z + float(i) * 1.6,
			"lane": lane,
			"lane_pos": float(lane),
			"special": false,
			"taken": false,
			"flying": false,
			"surface": 0.0,
		})


func _spawn_special_package() -> void:
	var lane: int = rng.randi_range(-1, 1)
	packages.append({
		"z": _avoid_full_barriers(lane, GameConfig.SPAWN_DISTANCE),
		"lane": lane,
		"lane_pos": float(lane),
		"special": true,
		"taken": false,
		"flying": false,
	})


func _house_side_blocked(side: int) -> bool:
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("lane", 99)) == side and int(obstacle.get("type", -1)) == ObstacleType.FULL:
			if absf(float(obstacle.get("z", 0.0)) - GameConfig.SPAWN_DISTANCE) < 8.0:
				return true
	return false


func _spawn_house() -> bool:
	if not _active_house().is_empty():
		return false
	var first_side: int = -1 if rng.randf() < 0.5 else 1
	var side: int = first_side
	if _house_side_blocked(side):
		side = -side
	if _house_side_blocked(side):
		return false
	var min_packages: int = 0
	if rng.randf() < GameConfig.SPECIAL_ORDER_CHANCE:
		min_packages = rng.randi_range(4, 7)
	houses.append({
		"z": GameConfig.SPAWN_DISTANCE,
		"side": side,
		"active": true,
		"delivered": false,
		"missed": false,
		"min_packages": min_packages,
	})
	if min_packages > 0:
		_show_banner("Pesanan khusus: minimal " + str(min_packages) + " paket!", 2.0)
	else:
		_show_banner("Rumah di " + ("kiri" if side < 0 else "kanan") + "!", 1.8)
	return true


func _spawn_powerup() -> void:
	var kind: int = rng.randi_range(0, 5)
	var lane: int = rng.randi_range(-1, 1)
	powerups.append({
		"z": _avoid_full_barriers(lane, GameConfig.SPAWN_DISTANCE),
		"lane": lane,
		"kind": kind,
		"taken": false,
	})


func _active_house() -> Dictionary:
	for house_v: Variant in houses:
		var house: Dictionary = house_v as Dictionary
		if bool(house.get("active", false)) and not bool(house.get("delivered", false)):
			return house
	return {}


func _update_house_hud() -> void:
	var house: Dictionary = _active_house()
	if house.is_empty():
		house_side = 0
		house_zone_ready = false
	else:
		house_side = int(house.get("side", 0))
		house_zone_ready = float(house.get("z", 999.0)) <= GameConfig.HOUSE_ZONE_METERS


func _handle_obstacle_crossing(obstacle: Dictionary) -> void:
	if bool(obstacle.get("broken", false)):
		return
	var obstacle_type: int = int(obstacle.get("type", ObstacleType.LOW))
	if obstacle_type == ObstacleType.CONTAINER:
		var container_diff: float = absf(float(int(obstacle.get("lane", 0))) - player_lane_pos)
		if state == State.RUNNING and container_diff >= 0.42 and container_diff < 1.05:
			_near_miss_feedback(obstacle)
		return
	if obstacle_type == ObstacleType.TRUCK:
		if fly_height > 2.0:
			return
		var truck_lane: int = int(obstacle.get("lane", 0))
		var truck_diff: float = absf(float(truck_lane) - player_lane_pos)
		if truck_diff >= 0.42:
			if state == State.RUNNING and truck_diff < 1.05:
				_near_miss_feedback(obstacle)
			return
		if invincible_left > 0.0 or board_ride_left > 0.0:
			obstacle["broken"] = true
			_spawn_burst(_screen_pos_for(truck_lane, float(obstacle.get("z", 0.0))), GameConfig.COL_GOLD, 10, 190.0, 0.45, 5.0, 260.0)
			return
		_hit_obstacle(obstacle)
		return
	if fly_height > 2.0:
		return
	var lane: int = int(obstacle.get("lane", 0))
	var cleared: bool = false
	var total_height: float = jump_height + surface_height + fly_height
	if obstacle_type == ObstacleType.LOW and total_height > 0.55:
		cleared = true
	if obstacle_type == ObstacleType.HIGH and is_sliding and total_height < 0.30:
		cleared = true
	var lane_diff: float = absf(float(lane) - player_lane_pos)
	if lane_diff >= 0.42:
		if state == State.RUNNING and lane_diff < 0.78:
			_near_miss_feedback(obstacle)
		return
	if invincible_left > 0.0 or board_ride_left > 0.0:
		cleared = true
		obstacle["broken"] = true
		_spawn_burst(_screen_pos_for(lane, float(obstacle.get("z", 0.0))), GameConfig.COL_GOLD, 10, 190.0, 0.45, 5.0, 260.0)
	if cleared:
		if state == State.RUNNING and invincible_left <= 0.0:
			if obstacle_type == ObstacleType.LOW and total_height < 0.95:
				_near_miss_feedback(obstacle)
			elif obstacle_type == ObstacleType.HIGH:
				_near_miss_feedback(obstacle)
		return
	_hit_obstacle(obstacle)


func _near_miss_feedback(obstacle: Dictionary) -> void:
	if _near_miss_cooldown > 0.0 or state != State.RUNNING:
		return
	_near_miss_cooldown = 0.30
	shake_left = maxf(shake_left, 0.12)
	shake_power = maxf(shake_power, 3.0)
	_bump_streak(1)
	feedback.emit("whoosh")
	var lane: int = int(obstacle.get("lane", 0))
	_spawn_burst(_screen_pos_for(lane, float(obstacle.get("z", 0.0))) + Vector2(0.0, -30.0), Color(1.0, 0.98, 0.92, 1.0), 3, 60.0, 0.25, 3.0, 0.0)


func _hit_obstacle(obstacle: Dictionary) -> void:
	if state != State.RUNNING:
		return
	if board_ride_left > 0.0:
		obstacle["broken"] = true
		_spawn_burst(_player_screen_pos() + Vector2(0.0, -60.0), _shade(board_accent), 10, 200.0, 0.40, 4.0, 240.0)
		return
	if shield_active:
		shield_active = false
		stumble_left = 0.45
		invincible_left = maxf(invincible_left, GameConfig.SHIELD_INVINCIBLE_DURATION)
		obstacle["broken"] = true
		shake_left = 0.25
		shake_power = 7.0
		_show_banner("Jas hujan menahan tabrakan!", 1.6, 2)
		_spawn_burst(_player_screen_pos() + Vector2(0.0, -70.0), GameConfig.COL_BLUE, 14, 220.0, 0.50, 5.0, 300.0)
		feedback.emit("shield")
		return
	if board_ready:
		board_ready = false
		board_charge = 0
		board_breaks += 1
		_board_break_left = 0.45
		stumble_left = 0.45
		invincible_left = maxf(invincible_left, GameConfig.BOARD_INVINCIBLE_DURATION)
		obstacle["broken"] = true
		shake_left = 0.25
		shake_power = 8.0
		_show_banner("Papan Kurir pecah!", 1.6, 2)
		_spawn_burst(_player_screen_pos() + Vector2(0.0, 6.0 - _surface_px()), _shade(board_accent), 16, 240.0, 0.50, 5.0, 260.0)
		feedback.emit("board_break")
		return
	caught = chase_active
	state = State.CRASHED
	grounded = true
	jump_height = 0.0
	vertical_velocity = 0.0
	slide_after_land = false
	jump_buffer_left = 0.0
	obstacle["broken"] = true
	_crash_elapsed = 0.0
	crash_left = 0.9
	crash_speed = speed_mps
	shake_left = 0.35
	shake_power = 10.0
	_spawn_burst(_player_screen_pos() + Vector2(0.0, -70.0), GameConfig.COL_RED, 18, 260.0, 0.60, 6.0, 340.0)
	feedback.emit("caught" if caught else "crash")
	crashed.emit()


func revive_run() -> void:
	if state != State.CRASHED:
		return
	chase_active = false
	caught = false
	state = State.RUNNING
	grounded = true
	jump_height = 0.0
	vertical_velocity = 0.0
	slide_after_land = false
	jump_buffer_left = 0.0
	stumble_left = 0.0
	invincible_left = 3.0
	_crash_elapsed = 0.0
	crash_left = 0.0
	crash_emitted = false
	feedback.emit("revive")


func _try_collect_package(package: Dictionary, _index: int) -> void:
	var lane_diff: float = absf(float(package.get("lane_pos", float(package.get("lane", 0)))) - player_lane_pos)
	if lane_diff >= 0.52 and magnet_left <= 0.0:
		return
	var package_surface: float = float(package.get("surface", 0.0))
	if fly_height > 2.0 and magnet_left <= 0.0 and package_surface < 2.8:
		return
	if surface_height >= GameConfig.CONTAINER_HEIGHT and package_surface < GameConfig.CONTAINER_HEIGHT and magnet_left <= 0.0:
		return
	if package_surface > 0.0 and magnet_left <= 0.0:
		var player_total_height: float = jump_height + surface_height + fly_height
		if player_total_height < package_surface - 0.4:
			return
	package["taken"] = true
	var special: bool = bool(package.get("special", false))
	var map: Dictionary = GameConfig.map_data(current_map_index)
	if special:
		var food_id: String = String(map.get("id", "map")) + "_food"
		food_collected.emit(food_id)
		_show_banner("Oleh-oleh: " + String(map.get("special_name", "")), 2.0)
	if not special and not board_ready:
		board_charge += 1
		if board_charge >= board_needed():
			board_ready = true
			board_charge = 0
			_show_banner("Papan Kurir siap lagi!", 1.6, 2)
			feedback.emit("board_ready")
	if package_count < GameConfig.MAX_PACKAGES:
		package_count += 1
		_bump_streak(1)
		feedback.emit("pickup")
	elif special:
		_bump_streak(1)
		feedback.emit("unlock")


func _apply_powerup_effect(kind: int) -> void:
	if kind == PowerKind.OJEK:
		invincible_left = GameConfig.INVINCIBLE_DURATION + float(_upgrade_level("ojek") - 1) * 0.75
		boost_left = invincible_left
	elif kind == PowerKind.SHIELD:
		if shield_active:
			money_run += 1000
			bonus_money.emit(1000)
		else:
			shield_active = true
	elif kind == PowerKind.MAGNET:
		magnet_left = GameConfig.MAGNET_DURATION + float(_upgrade_level("magnet") - 1) * 1.0
	elif kind == PowerKind.DRONE:
		fly_left = GameConfig.DRONE_DURATION + float(_upgrade_level("drone") - 1) * 0.5
		_drone_spawn_left = 0.0
		run_drone_uses += 1
	elif kind == PowerKind.SNEAKERS:
		sneakers_left = GameConfig.SNEAKERS_DURATION + float(_upgrade_level("sneakers") - 1) * 1.0


func _collect_powerup(kind: int) -> void:
	var kind_name: String = POWER_NAMES[clampi(kind, 0, POWER_NAMES.size() - 1)]
	if kind == PowerKind.MYSTERY:
		_collect_mystery()
		powerup_collected.emit("paket misteri")
		feedback.emit("powerup_mystery")
		return
	_apply_powerup_effect(kind)
	_show_banner(kind_name + "!", 1.6)
	powerup_collected.emit(kind_name.to_lower())
	feedback.emit("powerup_" + str(["ojek", "shield", "magnet", "drone", "sneakers"][clampi(kind, 0, 4)]))


func _collect_mystery() -> void:
	var roll: float = rng.randf()
	if roll < 0.4:
		money_run += 5000
		bonus_money.emit(5000)
		_show_banner("Paket Misteri: +Rp5.000!", 1.6)
	elif roll < 0.7:
		key_gained.emit(1)
		_show_banner("Paket Misteri: +1 Kunci!", 1.6)
	else:
		var reward_kind: int = rng.randi_range(0, 2)
		_apply_powerup_effect(reward_kind)
		_show_banner("Paket Misteri: " + POWER_NAMES[reward_kind] + "!", 1.6)


func _is_double_tap(previous_ms: int, current_ms: int) -> bool:
	return previous_ms >= 0 and current_ms >= previous_ms and current_ms - previous_ms <= 300


func try_deploy_board() -> bool:
	if state != State.RUNNING or not board_ready or board_ride_left > 0.0:
		return false
	board_ready = false
	board_charge = 0
	board_ride_left = GameConfig.BOARD_RIDE_DURATION
	_show_banner("Papan Kurir aktif!", 1.6, 2)
	feedback.emit("board_ride")
	return true


func try_move_left() -> void:
	try_move_dir(-1)


func try_move_right() -> void:
	try_move_dir(1)


func try_move_dir(dir: int) -> void:
	if state != State.RUNNING:
		return
	var target: int = clampi(player_lane + dir, -1, 1)
	if target == player_lane:
		_try_deliver(dir)
		return
	hint_moved_lane = true
	if lane_timer < lane_duration:
		pending_lane = target
		return
	_start_lane_change(target)


func _start_lane_change(target: int) -> void:
	player_lane = clampi(target, -1, 1)
	lane_from_pos = player_lane_pos
	lane_to_pos = float(player_lane)
	lane_timer = 0.0
	lane_duration = GameConfig.LANE_CHANGE_HEAVY if package_count >= GameConfig.HEAVY_PACKAGE_COUNT else GameConfig.LANE_CHANGE_NORMAL
	if current_weather_index == 1:
		lane_duration *= 1.15
	if grounded and state == State.RUNNING:
		_spawn_burst(_player_screen_pos() + Vector2(0.0, 6.0 - _surface_px()), Color(0.92, 0.88, 0.75, 1.0), 3, 55.0, 0.28, 3.0, 120.0)


func try_jump() -> void:
	if state != State.RUNNING or fly_left > 0.0:
		return
	hint_jumped = true
	if grounded:
		jump_buffer_left = 0.0
		_start_jump()
	else:
		jump_buffer_left = 0.12


func _start_jump() -> void:
	grounded = false
	is_sliding = false
	slide_left = 0.0
	slide_after_land = false
	_stretch = 1.0
	vertical_velocity = GameConfig.JUMP_VELOCITY * (GameConfig.SNEAKERS_JUMP_MULT if sneakers_left > 0.0 else 1.0)
	jump_height = 0.02
	feedback.emit("jump")


func try_slide() -> void:
	if state != State.RUNNING or fly_left > 0.0:
		return
	hint_slid = true
	if not grounded:
		vertical_velocity = -maxf(absf(vertical_velocity), 17.0)
		slide_after_land = true
	else:
		_start_slide()


func _start_slide() -> void:
	slide_left = GameConfig.SLIDE_DURATION
	is_sliding = true
	feedback.emit("slide")


func _try_deliver(dir: int) -> bool:
	var house: Dictionary = _active_house()
	if house.is_empty() or package_count <= 0:
		return false
	var side: int = int(house.get("side", 0))
	var z: float = float(house.get("z", 999.0))
	if dir != side:
		return false
	if player_lane != side:
		_show_banner("Pindah ke jalur rumah dulu.", 1.2)
		feedback.emit("miss")
		return false
	if z > GameConfig.HOUSE_ZONE_METERS:
		_show_banner("Tunggu rumah lebih dekat.", 1.2)
		feedback.emit("miss")
		return false
	var min_packages: int = int(house.get("min_packages", 0))
	if min_packages > 0 and package_count < min_packages:
		_show_banner("Pesanan khusus: minimal " + str(min_packages) + " paket!", 1.4)
		feedback.emit("miss")
		return false
	var amount: int = int(round(float(GameConfig.delivery_money(package_count, current_time_index, current_weather_index)) * streak_multiplier() / 100.0)) * 100
	if min_packages > 0:
		amount = int(round(float(amount) * GameConfig.SPECIAL_ORDER_BONUS / 100.0)) * 100
	money_run += amount
	deliveries_made += 1
	packages_delivered += package_count
	_bump_streak(2)
	var delivered_count: int = package_count
	_spawn_throw_projectiles(delivered_count, side, z)
	package_count = 0
	house["delivered"] = true
	house["active"] = false
	throw_pose_left = 0.28
	throw_side = side
	for i: int in houses.size():
		var candidate: Dictionary = houses[i]
		if int(candidate.get("side", 0)) == side and absf(float(candidate.get("z", 0.0)) - z) < 0.01:
			houses[i] = house
	next_house_at = distance_m + rng.randf_range(100.0, 150.0)
	_show_banner("Paket terantar +" + GameConfig.format_rupiah(amount), 2.0)
	_spawn_burst(_screen_pos_for(side * 2, z) + Vector2(0.0, -60.0), GameConfig.COL_GOLD_LIGHT, 16, 180.0, 0.55, 5.0, 120.0)
	feedback.emit("throw")
	delivery_made.emit(amount, delivered_count)
	if grounded:
		grounded = false
		vertical_velocity = 4.2
		_stretch = 1.0
	return true


func _map_accent() -> Color:
	if _accent_cache_index != current_map_index:
		var map: Dictionary = GameConfig.map_data(current_map_index)
		_accent_cache = map.get("accent", GameConfig.COL_RED) as Color
		_accent_cache_index = current_map_index
	return _shade(_accent_cache)


func _area_tint(base: Color, amount: float) -> Color:
	return _shade(base).lerp(_map_accent(), clampf(amount, 0.0, 1.0))


func _update_map_time_weather(delta: float) -> void:
	var gate_text: String = ""
	var segment: int = int(distance_m / GameConfig.MAP_LENGTH_METERS)
	if segment > last_map_segment:
		last_map_segment = segment
		if tour_mode:
			current_map_index = _resolved_tour_map_index()
		elif pending_next_map >= 0 and pending_next_map != current_map_index:
			current_map_index = pending_next_map % GameConfig.map_count()
		else:
			var next_map: int = current_map_index
			while next_map == current_map_index and GameConfig.map_count() > 1:
				next_map = rng.randi_range(0, GameConfig.map_count() - 1)
			current_map_index = next_map
		pending_next_map = -1
		safe_until_m = distance_m + GameConfig.MAP_SAFE_METERS
		next_special_at = distance_m + 130.0
		special_spawned_this_segment = false
		# Obstacles already in flight would arrive inside the safe window.
		# Drop passed ones and push the rest back by the safe distance so
		# the first obstacle after the gate arrives at least 45 m later.
		# Resume spawning 15 m after the window ends: the farthest pushed
		# row has travelled 60 m by then, keeping the usual 15 m spacing
		# to the first new row at the spawn distance.
		next_obstacle_at = safe_until_m + 15.0
		for i: int in range(obstacles.size() - 1, -1, -1):
			var obstacle: Dictionary = obstacles[i]
			if float(obstacle.get("z", 0.0)) < 0.0:
				obstacles.remove_at(i)
			else:
				obstacle["z"] = float(obstacle.get("z", 0.0)) + GameConfig.MAP_SAFE_METERS
				obstacles[i] = obstacle
		var map: Dictionary = GameConfig.map_data(current_map_index)
		gate_text = "Selamat datang di " + String(map.get("name", ""))
		_show_banner(gate_text, 2.4, 2)
		feedback.emit("gate")

	var time_segment: int = int(distance_m / GameConfig.TIME_LENGTH_METERS)
	if time_segment > last_time_segment:
		last_time_segment = time_segment
		current_time_index = (current_time_index + 1) % GameConfig.TIME_NAMES.size()
		_show_banner(GameConfig.TIME_NAMES[current_time_index] + " hari", 1.6)

	var current_milestone: int = int(distance_m / 1000.0)
	if current_milestone > milestone_segment:
		milestone_segment = current_milestone
		var milestone_text: String = str(current_milestone * 1000) + " m!"
		if gate_text != "":
			milestone_text += " • " + gate_text
		_show_banner(milestone_text, 1.6, 3)
		feedback.emit("milestone")

	if pending_next_map < 0 and GameConfig.map_count() > 1 and not tour_mode:
		var gate_zone_m: float = float(last_map_segment + 1) * GameConfig.MAP_LENGTH_METERS - distance_m
		if gate_zone_m >= 0.0 and gate_zone_m <= GameConfig.SPAWN_DISTANCE:
			pending_next_map = current_map_index
			while pending_next_map == current_map_index:
				pending_next_map = rng.randi_range(0, GameConfig.map_count() - 1)

	if run_clock < 60.0:
		current_weather_index = 0
		weather_left = maxf(weather_left, 1.0)
		return

	if weather_warning_left > 0.0:
		weather_warning_left -= delta
		if weather_warning_left <= 0.0:
			current_weather_index = pending_weather
			if current_weather_index == 2:
				weather_left = rng.randf_range(20.0, 30.0)
			elif current_weather_index == 1:
				weather_left = rng.randf_range(25.0, 40.0)
			else:
				weather_left = rng.randf_range(30.0, 50.0)
			_show_banner(GameConfig.WEATHER_NAMES[current_weather_index], 1.8, 3)
			feedback.emit("weather")
		return

	weather_left -= delta
	if weather_left <= 0.0:
		pending_weather = _next_weather()
		weather_warning_left = 3.0
		_show_banner(GameConfig.WEATHER_NAMES[pending_weather] + " akan tiba!", 2.2, 3)
		feedback.emit("weather")

	if current_weather_index == 2:
		lightning_left -= delta
		if lightning_left <= 0.0:
			flash_left = 0.10
			lightning_left = rng.randf_range(2.0, 6.0)


func _next_weather() -> int:
	var roll: float = rng.randf()
	var result: int = 0
	if roll < 0.30:
		result = 2
	elif roll < 0.62:
		result = 1
	if result == current_weather_index:
		result = 0 if current_weather_index != 0 else 1
	return result


func _update_hints() -> void:
	hint_text = ""
	if not tutorial_enabled or state != State.RUNNING:
		return
	var house: Dictionary = _active_house()
	if not house.is_empty():
		var side: int = int(house.get("side", 0))
		var side_name: String = "kiri" if side < 0 else "kanan"
		hint_text = "Ke jalur " + side_name + ", lalu geser ke " + side_name + " saat dekat"
		return
	if not hint_moved_lane and run_clock < 14.0:
		hint_text = "Geser kiri atau kanan untuk pindah jalur"
		return
	var nearest_low_z: float = 999.0
	var nearest_high_z: float = 999.0
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if int(obstacle.get("lane", 99)) != player_lane:
			continue
		var z: float = float(obstacle.get("z", 999.0))
		if int(obstacle.get("type", -1)) == ObstacleType.LOW:
			nearest_low_z = minf(nearest_low_z, z)
		elif int(obstacle.get("type", -1)) == ObstacleType.HIGH:
			nearest_high_z = minf(nearest_high_z, z)
	if not hint_jumped and nearest_low_z < 30.0:
		hint_text = "Geser atas untuk melompat"
	elif not hint_slid and nearest_high_z < 30.0:
		hint_text = "Geser bawah untuk meluncur"


func _unhandled_input(event: InputEvent) -> void:
	if state != State.RUNNING:
		return
	if _is_action(event, "move_left"):
		try_move_left()
		get_viewport().set_input_as_handled()
		return
	if _is_action(event, "move_right"):
		try_move_right()
		get_viewport().set_input_as_handled()
		return
	if _is_action(event, "jump"):
		try_jump()
		get_viewport().set_input_as_handled()
		return
	if _is_action(event, "slide"):
		try_slide()
		get_viewport().set_input_as_handled()
		return
	if _is_action(event, "deploy_board"):
		try_deploy_board()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.index == 0:
			if touch.pressed:
				touch_active = true
				touch_start = touch.position
			elif touch_active:
				touch_active = false
				var release_delta: Vector2 = touch.position - touch_start
				if release_delta.length() >= 34.0:
					_last_tap_ms = -10000
					_apply_swipe(release_delta)
				else:
					var now_ms: int = Time.get_ticks_msec()
					if _is_double_tap(_last_tap_ms, now_ms):
						_last_tap_ms = -10000
						try_deploy_board()
					else:
						_last_tap_ms = now_ms
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == 0 and touch_active:
			var drag_delta: Vector2 = drag.position - touch_start
			if drag_delta.length() >= 52.0:
				touch_active = false
				_last_tap_ms = -10000
				_apply_swipe(drag_delta)
	# Mouse events are intentionally not used for gameplay swipes. Android
	# touch generates emulated mouse events, so handling both would apply
	# every swipe twice. Desktop play uses the keyboard actions above.


func _is_action(event: InputEvent, action: String) -> bool:
	if not InputMap.has_action(action):
		if not event is InputEventKey:
			return false
	elif event is InputEventJoypadButton:
		return event.is_action_pressed(action)
	elif event is InputEventJoypadMotion:
		var key: String = str(event.device) + ":" + action
		var held: bool = event.is_action_pressed(action)
		var was_held: bool = _axis_latch.get(key, false)
		_axis_latch[key] = held
		return held and not was_held
	if not event is InputEventKey:
		return false
	var key_event: InputEventKey = event as InputEventKey
	if key_event.pressed and not key_event.echo:
		if InputMap.has_action(action) and event.is_action_pressed(action):
			return true
		var code: Key = key_event.physical_keycode
		if code == KEY_NONE:
			code = key_event.keycode
		match action:
			"move_left":
				return code == KEY_LEFT or code == KEY_A
			"move_right":
				return code == KEY_RIGHT or code == KEY_D
			"jump":
				return code == KEY_UP or code == KEY_W or code == KEY_SPACE
			"slide":
				return code == KEY_DOWN or code == KEY_S
			"deploy_board":
				return code == KEY_Q
	return false


func _apply_swipe(delta_pos: Vector2) -> void:
	if delta_pos.length() < 34.0:
		return
	if absf(delta_pos.x) > absf(delta_pos.y):
		try_move_dir(-1 if delta_pos.x < 0.0 else 1)
	else:
		if delta_pos.y < 0.0:
			try_jump()
		else:
			try_slide()


func _screen_pos_for(lane: float, z: float) -> Vector2:
	var size: Vector2 = _view_size()
	return Vector2(_lane_offset_x(z, lane * 0.64, size), _ground_y(z, size))


func _player_screen_pos() -> Vector2:
	var base: Vector2 = _screen_pos_for(player_lane_pos, 0.0)
	return base + Vector2(0.0, -_jump_px())


func _view_size() -> Vector2:
	var size: Vector2 = get_viewport_rect().size
	if size.x < 10.0 or size.y < 10.0:
		return Vector2(720.0, 1280.0)
	return size


func _horizon_y(size: Vector2) -> float:
	return size.y * 0.335


func _perspective(z: float) -> float:
	# One shared projection for ground position, road width, and object
	# scale, so size and position cues never disagree about distance.
	var focal: float = GameConfig.PERSPECTIVE_FOCAL_METERS
	return focal / (focal + maxf(z, 0.0))


func _ground_y(z: float, size: Vector2) -> float:
	return lerpf(_horizon_y(size), size.y * 0.90, _perspective(z))


func _road_half_width(z: float, size: Vector2) -> float:
	return lerpf(size.x * 0.030, size.x * 0.42, _perspective(z))


func _lane_offset_x(z: float, offset_fraction: float, size: Vector2) -> float:
	return size.x * 0.5 + offset_fraction * _road_half_width(z, size)


func _scale_for_z(z: float) -> float:
	return lerpf(0.10, 1.0, _perspective(z))


func _night_factor() -> float:
	return float(_sky_colors()[2])


func _effective_view() -> float:
	return lerpf(GameConfig.VIEW_DISTANCE, GameConfig.NIGHT_VIEW_DISTANCE, _night_factor())


func _width_scale(size: Vector2) -> float:
	return size.x / 720.0


func _surface_px() -> float:
	return surface_height * 68.0 * _width_scale(_view_size())


func _jump_px() -> float:
	return (jump_height + surface_height + fly_height) * 68.0 * _width_scale(_view_size())


func _apply_time_shade(color: Color, time_index: int) -> Color:
	var result: Color = color
	match time_index:
		0:
			result = result.lerp(Color(1.0, 0.90, 0.76, 1.0), 0.12)
		2:
			result = result.lerp(Color(1.0, 0.55, 0.25, 1.0), 0.22)
		3:
			result = Color(result.r * 0.42, result.g * 0.52, result.b * 0.70, result.a)
	return result


func _shade(color: Color) -> Color:
	var result: Color = _apply_time_shade(color, current_time_index)
	var blend_now: float = _sky_blend()
	if blend_now > 0.001:
		result = result.lerp(_apply_time_shade(color, (current_time_index + 1) % 4), blend_now)
	if _weather_fade > 0.001 or _storm_fade > 0.001:
		var rain_result: Color = result.lerp(Color(0.55, 0.62, 0.70, result.a), 0.20)
		var storm_result: Color = Color(result.r * 0.78, result.g * 0.82, result.b * 0.88, result.a)
		var wet_result: Color = rain_result.lerp(storm_result, _storm_fade)
		result = result.lerp(wet_result, _weather_fade)
	result.a *= _object_fade
	return result


func _spawn_burst(pos: Vector2, color: Color, count: int, speed_px: float, life: float, size_px: float, gravity: float) -> void:
	for i: int in count:
		if particles.size() >= 220:
			break
		var angle: float = fx_rng.randf_range(0.0, TAU)
		var velocity: Vector2 = Vector2(cos(angle), sin(angle)) * speed_px * fx_rng.randf_range(0.35, 1.0)
		particles.append({
			"pos": pos,
			"vel": velocity,
			"life": life * fx_rng.randf_range(0.6, 1.15),
			"max_life": life,
			"color": color,
			"size": size_px * fx_rng.randf_range(0.6, 1.4),
			"gravity": gravity,
		})


func _update_particles(delta: float) -> void:
	for i: int in range(particles.size() - 1, -1, -1):
		var particle: Dictionary = particles[i]
		var life: float = float(particle.get("life", 0.0)) - delta
		if life <= 0.0:
			particles.remove_at(i)
			continue
		var vel: Vector2 = particle.get("vel", Vector2.ZERO) as Vector2
		vel.y += float(particle.get("gravity", 0.0)) * delta
		particle["vel"] = vel
		particle["pos"] = (particle.get("pos", Vector2.ZERO) as Vector2) + vel * delta
		particle["life"] = life
		particles[i] = particle


func add_packages_for_test(count: int) -> void:
	package_count = clampi(count, 0, GameConfig.MAX_PACKAGES)


func debug_spawn_obstacle(obstacle_type: int, lane: int, z: float) -> void:
	obstacles.append({"z": z, "lane": lane, "type": obstacle_type, "passed": false, "broken": false, "len": GameConfig.CONTAINER_LEN if obstacle_type == ObstacleType.CONTAINER else 0.0})


func debug_spawn_house(side: int, z: float, min_packages: int = 0) -> void:
	houses.append({"z": z, "side": side, "active": true, "delivered": false, "missed": false, "min_packages": min_packages})


func set_player_lane_for_test(lane: int) -> void:
	player_lane = clampi(lane, -1, 1)
	player_lane_pos = float(player_lane)
	lane_from_pos = player_lane_pos
	lane_to_pos = player_lane_pos
	lane_timer = lane_duration
	pending_lane = 999


func _draw() -> void:
	var size: Vector2 = _view_size()
	var horizon: float = _horizon_y(size)
	_draw_sky(size, horizon)
	_draw_landmark(size, horizon)
	_draw_ground_and_road(size, horizon)
	_draw_sorted_objects(size)
	_draw_chasers(size)
	_draw_player(size)
	_draw_particles()
	_draw_weather_overlay(size)


func _time_palette(time_index: int, map: Dictionary) -> Array:
	var top: Color = map.get("sky_top", Color(0.45, 0.72, 0.90, 1.0)) as Color
	var bottom: Color = map.get("sky_bottom", Color(0.85, 0.94, 0.97, 1.0)) as Color
	match time_index:
		0:
			top = Color(0.65, 0.75, 0.92, 1.0)
			bottom = Color(0.99, 0.86, 0.70, 1.0)
		2:
			top = Color(0.45, 0.35, 0.65, 1.0)
			bottom = Color(1.0, 0.62, 0.32, 1.0)
		3:
			top = Color(0.05, 0.08, 0.22, 1.0)
			bottom = Color(0.16, 0.22, 0.38, 1.0)
	return [top, bottom]


func _sky_blend() -> float:
	var progress: float = fmod(maxf(distance_m, 0.0), GameConfig.TIME_LENGTH_METERS) / GameConfig.TIME_LENGTH_METERS
	if progress < 0.85:
		return 0.0
	var t: float = (progress - 0.85) / 0.15
	return t * t * (3.0 - 2.0 * t)


func _sky_colors() -> Array:
	var cache_key: String = str(current_map_index) + ":" + str(current_time_index) + ":" + str(int(distance_m * 2.0))
	if cache_key == _sky_cache_key and not _sky_cache.is_empty():
		_sky_cache_hits += 1
		return _sky_cache.duplicate()
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var blend: float = _sky_blend()
	var current_palette: Array = _time_palette(current_time_index, map)
	var next_palette: Array = _time_palette((current_time_index + 1) % 4, map)
	var top: Color = (current_palette[0] as Color).lerp(next_palette[0] as Color, blend)
	var bottom: Color = (current_palette[1] as Color).lerp(next_palette[1] as Color, blend)
	var night_factor: float = 0.0
	if current_time_index == 3:
		night_factor = 1.0 - blend
	elif (current_time_index + 1) % 4 == 3:
		night_factor = blend
	var result: Array = [top, bottom, night_factor]
	_sky_cache_key = cache_key
	_sky_cache = result.duplicate()
	return result


func _draw_sky(size: Vector2, horizon: float) -> void:
	var colors: Array = _sky_colors()
	var top: Color = colors[0] as Color
	var bottom: Color = colors[1] as Color
	var night_factor: float = float(colors[2])
	var bands: int = 48
	for i: int in bands:
		var y0: float = horizon * float(i) / float(bands)
		var y1: float = horizon * float(i + 1) / float(bands)
		var color: Color = top.lerp(bottom, float(i) / float(bands - 1))
		draw_rect(Rect2(0.0, y0, size.x, y1 - y0 + 1.0), color)
	if _weather_fade > 0.01:
		var sky_tint_alpha: float = lerpf(0.16, 0.28, _storm_fade) * _weather_fade
		draw_rect(Rect2(0.0, 0.0, size.x, horizon), Color(0.32, 0.38, 0.48, sky_tint_alpha))

	var celestial_positions: Array = [
		Vector2(0.24, 0.72),
		Vector2(0.78, 0.45),
		Vector2(0.72, 0.82),
		Vector2(0.78, 0.45),
	]
	var celestial: Vector2 = (celestial_positions[current_time_index] as Vector2).lerp(celestial_positions[(current_time_index + 1) % 4] as Vector2, _sky_blend())
	var sun_x: float = size.x * celestial.x
	var sun_y: float = horizon * celestial.y
	var sun_r: float = size.x * 0.055
	var body_color: Color = Color(1.0, 0.85, 0.45, 1.0).lerp(Color(0.95, 0.95, 0.88, 1.0), night_factor)
	body_color = body_color.lerp(Color(0.55, 0.55, 0.55, 1.0), _weather_fade * 0.45)
	var glow_color: Color = Color(1.0, 0.80, 0.40, 0.32).lerp(Color(0.90, 0.92, 0.80, 0.16), night_factor)
	draw_circle(Vector2(sun_x, sun_y), sun_r * 1.3, glow_color)
	draw_circle(Vector2(sun_x, sun_y), sun_r, body_color)
	var eclipse: float = clampf((night_factor - 0.45) / 0.55, 0.0, 1.0)
	if eclipse > 0.0:
		draw_circle(Vector2(sun_x + sun_r * lerpf(0.08, 0.45, eclipse), sun_y - sun_r * 0.18), sun_r * 0.82, top)
	if night_factor > 0.03:
		for i: int in 42:
			var star_x: float = fmod(float(i) * 173.3, size.x)
			var star_y: float = fmod(float(i) * 97.7, horizon * 0.85)
			var star_alpha: float = night_factor * (0.30 + 0.45 * fmod(float(i) * 0.37, 1.0))
			if not reduce_motion:
				star_alpha *= 0.75 + 0.25 * sin(run_clock * (1.5 + fmod(float(i) * 0.37, 1.0) * 1.5) + float(i) * 1.7)
			star_alpha *= 1.0 - 0.7 * _weather_fade
			draw_circle(Vector2(star_x, star_y), 1.3, Color(1.0, 1.0, 1.0, star_alpha))

	var cloud_color: Color = Color(1.0, 1.0, 1.0, lerpf(0.75, 0.25, night_factor))
	for i: int in 5:
		var speed_factor: float = 2.2 + float(i % 3) * 0.9
		var x: float = fmod(float(i) * 173.0 + scroll_distance_total * speed_factor, size.x + 220.0) - 110.0
		var y: float = 42.0 + float(i) * 30.0
		var w: float = 70.0 + float((i * 37) % 50)
		_draw_ellipse(Vector2(x, y), Vector2(w, w * 0.32), cloud_color)
		_draw_ellipse(Vector2(x + w * 0.35, y - w * 0.14), Vector2(w * 0.55, w * 0.30), cloud_color)
	if night_factor < 0.5:
		var bird_t: float = 0.0 if reduce_motion else run_clock
		for bird_i: int in 3:
			var bird_x: float = fmod(float(bird_i) * 260.0 + bird_t * 34.0, size.x + 90.0) - 45.0
			var bird_y: float = 58.0 + float(bird_i) * 26.0 + sin(bird_t * 2.0 + float(bird_i) * 1.7) * 4.0
			var flap: float = 0.0 if reduce_motion else sin(bird_t * 9.0 + float(bird_i) * 1.3) * 5.0
			var bird_color: Color = Color(0.16, 0.22, 0.26, 0.75)
			draw_line(Vector2(bird_x - 13.0, bird_y - flap), Vector2(bird_x, bird_y), bird_color, 2.5)
			draw_line(Vector2(bird_x, bird_y), Vector2(bird_x + 13.0, bird_y - flap), bird_color, 2.5)


func _draw_landmark(size: Vector2, horizon: float) -> void:
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var map_id: String = String(map.get("id", ""))
	var silhouette: Color = _shade((map.get("accent", GameConfig.COL_TEAL) as Color).darkened(0.45))
	silhouette.a = 0.88
	if map_id == "jakarta":
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 77
		var far_color: Color = silhouette.lightened(0.38)
		far_color.a = 0.50
		var far_rng := RandomNumberGenerator.new()
		far_rng.seed = 1234
		for i: int in 10:
			var far_bw: float = size.x * far_rng.randf_range(0.03, 0.06)
			var far_bh: float = size.x * far_rng.randf_range(0.045, 0.09)
			var far_x: float = size.x * float(i) / 10.0 + size.x * 0.02
			draw_rect(Rect2(far_x, horizon - far_bh, far_bw, far_bh), far_color)
		var buildings: Array[Rect2] = []
		for i: int in 14:
			var bw: float = size.x * rng2.randf_range(0.035, 0.075)
			var bh: float = size.x * rng2.randf_range(0.035, 0.115)
			var x: float = size.x * float(i) / 14.0
			var building := Rect2(x, horizon - bh, bw, bh)
			buildings.append(building)
			var shade_hash: float = fposmod(sin(float(i) * 78.233) * 43758.5453, 1.0)
			var shade_delta: float = shade_hash * 0.14 - 0.04
			var building_color: Color = silhouette.lightened(shade_delta) if shade_delta > 0.0 else silhouette.darkened(-shade_delta)
			draw_rect(building, building_color)
		var landmark_night: float = float(_sky_colors()[2])
		if landmark_night > 0.05:
			for bi: int in buildings.size():
				var window_rng := RandomNumberGenerator.new()
				window_rng.seed = 900 + bi
				var brect: Rect2 = buildings[bi]
				for wi: int in 3:
					var wx: float = brect.position.x + window_rng.randf_range(2.0, maxf(brect.size.x - 7.0, 3.0))
					var wy: float = brect.position.y + window_rng.randf_range(4.0, maxf(brect.size.y - 10.0, 5.0))
					draw_rect(Rect2(wx, wy, 4.0, 6.0), Color(1.0, 0.85, 0.50, landmark_night * 0.85))
		var monas_x: float = size.x * 0.66
		var monas_top: float = horizon - size.x * 0.24
		draw_colored_polygon(PackedVector2Array([
			Vector2(monas_x - size.x * 0.018, horizon),
			Vector2(monas_x + size.x * 0.018, horizon),
			Vector2(monas_x + size.x * 0.005, monas_top + size.x * 0.045),
			Vector2(monas_x - size.x * 0.005, monas_top + size.x * 0.045),
		]), silhouette)
		draw_circle(Vector2(monas_x, monas_top + size.x * 0.018), size.x * 0.016, GameConfig.COL_GOLD_LIGHT)
	elif map_id == "surabaya":
		var deck_y: float = horizon - size.x * 0.015
		var deck_h: float = maxf(3.0, size.x * 0.006)
		draw_rect(Rect2(0.0, deck_y, size.x, deck_h), silhouette)
		for pylon_frac: float in [0.30, 0.70]:
			var pylon_x: float = size.x * pylon_frac
			var pylon_top: float = horizon - size.x * 0.13
			draw_rect(Rect2(pylon_x - size.x * 0.006, pylon_top, size.x * 0.012, deck_y + deck_h - pylon_top), silhouette)
			for cable_i: int in range(-2, 3):
				if cable_i == 0:
					continue
				var anchor_x: float = pylon_x + float(cable_i) * size.x * 0.09
				draw_line(Vector2(pylon_x, pylon_top + size.x * 0.01), Vector2(anchor_x, deck_y), silhouette, 2.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.13, horizon),
			Vector2(size.x * 0.17, horizon - size.x * 0.05),
			Vector2(size.x * 0.21, horizon),
		]), silhouette)
		draw_circle(Vector2(size.x * 0.225, horizon - size.x * 0.035), size.x * 0.012, silhouette)
		var surabaya_night: float = _night_factor()
		if surabaya_night > 0.05:
			for light_i: int in 12:
				draw_circle(Vector2(size.x * (0.04 + float(light_i) * 0.083), deck_y - 2.0), maxf(2.0, size.x * 0.004), Color(1.0, 0.84, 0.42, surabaya_night * 0.9))
	elif map_id == "yogyakarta":
		var roof_rng := RandomNumberGenerator.new()
		roof_rng.seed = 55
		for i: int in 12:
			var roof_w: float = size.x * roof_rng.randf_range(0.05, 0.10)
			var roof_h: float = size.x * roof_rng.randf_range(0.025, 0.060)
			var roof_x: float = size.x * float(i) / 12.0 + size.x * 0.015
			draw_rect(Rect2(roof_x, horizon - roof_h, roof_w, roof_h), silhouette.lightened(0.08))
			draw_colored_polygon(PackedVector2Array([
				Vector2(roof_x - roof_w * 0.08, horizon - roof_h),
				Vector2(roof_x + roof_w * 0.5, horizon - roof_h - size.x * 0.018),
				Vector2(roof_x + roof_w * 1.08, horizon - roof_h),
			]), silhouette.darkened(0.15))
		var tugu_x: float = size.x * 0.50
		var tugu_base: float = horizon
		var tugu_top: float = horizon - size.x * 0.25
		draw_rect(Rect2(tugu_x - size.x * 0.045, tugu_base - size.x * 0.035, size.x * 0.09, size.x * 0.035), silhouette)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tugu_x - size.x * 0.028, tugu_base - size.x * 0.030),
			Vector2(tugu_x + size.x * 0.028, tugu_base - size.x * 0.030),
			Vector2(tugu_x + size.x * 0.010, tugu_top + size.x * 0.055),
			Vector2(tugu_x - size.x * 0.010, tugu_top + size.x * 0.055),
		]), silhouette)
		draw_rect(Rect2(tugu_x - size.x * 0.030, tugu_top + size.x * 0.045, size.x * 0.060, size.x * 0.016), silhouette.lightened(0.12))
		draw_colored_polygon(PackedVector2Array([
			Vector2(tugu_x - size.x * 0.012, tugu_top + size.x * 0.045),
			Vector2(tugu_x + size.x * 0.012, tugu_top + size.x * 0.045),
			Vector2(tugu_x, tugu_top),
		]), _shade(GameConfig.COL_GOLD))
		for tree_x_frac: float in [0.16, 0.30, 0.70, 0.84]:
			var tree_x: float = size.x * tree_x_frac
			draw_line(Vector2(tree_x, horizon), Vector2(tree_x, horizon - size.x * 0.045), silhouette, 3.0)
			draw_circle(Vector2(tree_x, horizon - size.x * 0.062), size.x * 0.026, silhouette.lightened(0.10))
		var yogyakarta_night: float = _night_factor()
		if yogyakarta_night > 0.05:
			var light_color: Color = Color(1.0, 0.84, 0.42, yogyakarta_night * 0.9)
			for light_frac: float in [0.14, 0.24, 0.38, 0.62, 0.74, 0.86]:
				draw_rect(Rect2(size.x * light_frac, horizon - size.x * 0.032, maxf(4.0, size.x * 0.008), maxf(5.0, size.x * 0.010)), light_color)
			for light_step: int in 3:
				draw_circle(Vector2(tugu_x, tugu_top + size.x * (0.07 + float(light_step) * 0.055)), maxf(2.0, size.x * 0.004), light_color)
	elif map_id == "bandung":
		var city_rng := RandomNumberGenerator.new()
		city_rng.seed = 88
		for i: int in 10:
			var block_w: float = size.x * city_rng.randf_range(0.05, 0.09)
			var block_h: float = size.x * city_rng.randf_range(0.025, 0.055)
			var block_x: float = size.x * float(i) / 10.0 + size.x * 0.012
			draw_rect(Rect2(block_x, horizon - block_h, block_w, block_h), silhouette.lightened(0.06))
			draw_colored_polygon(PackedVector2Array([
				Vector2(block_x - block_w * 0.06, horizon - block_h),
				Vector2(block_x + block_w * 0.5, horizon - block_h - size.x * 0.016),
				Vector2(block_x + block_w * 1.06, horizon - block_h),
			]), silhouette.darkened(0.12))
		var center_x: float = size.x * 0.50
		draw_rect(Rect2(center_x - size.x * 0.145, horizon - size.x * 0.070, size.x * 0.29, size.x * 0.070), silhouette)
		draw_rect(Rect2(center_x - size.x * 0.075, horizon - size.x * 0.125, size.x * 0.15, size.x * 0.060), silhouette.lightened(0.08))
		draw_colored_polygon(PackedVector2Array([
			Vector2(center_x - size.x * 0.042, horizon - size.x * 0.120),
			Vector2(center_x + size.x * 0.042, horizon - size.x * 0.120),
			Vector2(center_x + size.x * 0.018, horizon - size.x * 0.215),
			Vector2(center_x - size.x * 0.018, horizon - size.x * 0.215),
		]), silhouette)
		draw_line(Vector2(center_x, horizon - size.x * 0.215), Vector2(center_x, horizon - size.x * 0.262), silhouette, 3.0)
		draw_circle(Vector2(center_x, horizon - size.x * 0.266), size.x * 0.007, _shade(GameConfig.COL_GOLD))
		for spike_frac: float in [-0.055, 0.055]:
			var spike_x: float = center_x + size.x * spike_frac
			draw_line(Vector2(spike_x, horizon - size.x * 0.118), Vector2(spike_x, horizon - size.x * 0.158), silhouette.darkened(0.15), 2.5)
			draw_circle(Vector2(spike_x, horizon - size.x * 0.162), size.x * 0.006, silhouette.darkened(0.15))
		for bandung_tree_frac: float in [0.18, 0.32, 0.68, 0.82]:
			var bandung_tree_x: float = size.x * bandung_tree_frac
			draw_line(Vector2(bandung_tree_x, horizon), Vector2(bandung_tree_x, horizon - size.x * 0.040), silhouette, 3.0)
			draw_circle(Vector2(bandung_tree_x, horizon - size.x * 0.056), size.x * 0.024, silhouette.lightened(0.10))
		var bandung_night: float = _night_factor()
		if bandung_night > 0.05:
			var bandung_light: Color = Color(1.0, 0.84, 0.42, bandung_night * 0.9)
			for window_i: int in range(-2, 3):
				draw_rect(Rect2(center_x + float(window_i) * size.x * 0.048 - size.x * 0.005, horizon - size.x * 0.048, maxf(5.0, size.x * 0.010), maxf(6.0, size.x * 0.013)), bandung_light)
			draw_rect(Rect2(center_x - size.x * 0.006, horizon - size.x * 0.150, maxf(5.0, size.x * 0.012), maxf(7.0, size.x * 0.016)), bandung_light)
	elif map_id == "semarang":
		var sky_bottom: Color = _sky_colors()[1] as Color
		var hall_x: float = size.x * 0.08
		var hall_w: float = size.x * 0.84
		var hall_top: float = horizon - size.x * 0.095
		draw_rect(Rect2(hall_x, hall_top, hall_w, size.x * 0.095), silhouette)
		draw_colored_polygon(PackedVector2Array([
			Vector2(hall_x - size.x * 0.015, hall_top),
			Vector2(hall_x + hall_w * 0.5, hall_top - size.x * 0.035),
			Vector2(hall_x + hall_w + size.x * 0.015, hall_top),
		]), silhouette.darkened(0.18))
		for arch_i: int in 9:
			var arch_w: float = size.x * 0.052
			var arch_x: float = hall_x + size.x * 0.055 + float(arch_i) * size.x * 0.092
			draw_rect(Rect2(arch_x, horizon - size.x * 0.048, arch_w, size.x * 0.048), sky_bottom)
			draw_circle(Vector2(arch_x + arch_w * 0.5, horizon - size.x * 0.048), arch_w * 0.5, sky_bottom)
		for tower_frac: float in [0.30, 0.70]:
			var tower_x: float = size.x * tower_frac
			var tower_w: float = size.x * 0.075
			var tower_top: float = horizon - size.x * 0.205
			draw_rect(Rect2(tower_x - tower_w * 0.5, tower_top + size.x * 0.045, tower_w, horizon - tower_top - size.x * 0.045), silhouette.lightened(0.06))
			draw_colored_polygon(PackedVector2Array([
				Vector2(tower_x - tower_w * 0.68, tower_top + size.x * 0.048),
				Vector2(tower_x, tower_top),
				Vector2(tower_x + tower_w * 0.68, tower_top + size.x * 0.048),
			]), silhouette.darkened(0.15))
			draw_rect(Rect2(tower_x - size.x * 0.012, tower_top + size.x * 0.075, size.x * 0.024, size.x * 0.055), sky_bottom)
		var semarang_night: float = _night_factor()
		if semarang_night > 0.05:
			for arch_light_i: int in 9:
				var arch_light_x: float = hall_x + size.x * 0.055 + float(arch_light_i) * size.x * 0.092 + size.x * 0.026
				draw_circle(Vector2(arch_light_x, horizon - size.x * 0.026), maxf(2.5, size.x * 0.005), Color(1.0, 0.84, 0.42, semarang_night * 0.9))
	elif map_id == "palembang":
		var ampera_deck_y: float = horizon - size.x * 0.055
		for ampera_frac: float in [0.32, 0.68]:
			var ampera_x: float = size.x * ampera_frac
			var ampera_top: float = horizon - size.x * 0.20
			draw_rect(Rect2(ampera_x - size.x * 0.020, ampera_top, size.x * 0.040, horizon - ampera_top), silhouette)
			draw_colored_polygon(PackedVector2Array([
				Vector2(ampera_x - size.x * 0.032, ampera_top + size.x * 0.012),
				Vector2(ampera_x, ampera_top - size.x * 0.045),
				Vector2(ampera_x + size.x * 0.032, ampera_top + size.x * 0.012),
			]), silhouette.darkened(0.15))
			for cable_side: float in [-1.0, 1.0]:
				for cable_i: int in range(1, 4):
					draw_line(Vector2(ampera_x, ampera_top + size.x * 0.015), Vector2(ampera_x + cable_side * float(cable_i) * size.x * 0.085, ampera_deck_y), silhouette, 2.0)
		draw_rect(Rect2(0.0, ampera_deck_y, size.x, maxf(3.0, size.x * 0.008)), silhouette)
		for truss_i: int in 8:
			var truss_x: float = size.x * (0.06 + float(truss_i) * 0.11)
			draw_line(Vector2(truss_x, ampera_deck_y + size.x * 0.008), Vector2(truss_x + size.x * 0.055, horizon), silhouette, 2.0)
			draw_line(Vector2(truss_x + size.x * 0.055, ampera_deck_y + size.x * 0.008), Vector2(truss_x, horizon), silhouette, 2.0)
		var palembang_night: float = _night_factor()
		if palembang_night > 0.05:
			for deck_light_i: int in 12:
				draw_circle(Vector2(size.x * (0.04 + float(deck_light_i) * 0.083), ampera_deck_y - 2.0), maxf(2.0, size.x * 0.004), Color(1.0, 0.84, 0.42, palembang_night * 0.9))
	elif map_id == "makassar":
		var fort_wall_y: float = horizon - size.x * 0.075
		draw_rect(Rect2(size.x * 0.10, fort_wall_y, size.x * 0.80, size.x * 0.075), silhouette)
		for bastion_frac: float in [0.18, 0.50, 0.82]:
			var bastion_x: float = size.x * bastion_frac
			draw_colored_polygon(PackedVector2Array([
				Vector2(bastion_x - size.x * 0.075, fort_wall_y + size.x * 0.010),
				Vector2(bastion_x, fort_wall_y - size.x * 0.055),
				Vector2(bastion_x + size.x * 0.075, fort_wall_y + size.x * 0.010),
				Vector2(bastion_x + size.x * 0.035, fort_wall_y + size.x * 0.050),
				Vector2(bastion_x - size.x * 0.035, fort_wall_y + size.x * 0.050),
			]), silhouette.lightened(0.06))
		for merlon_i: int in 9:
			var merlon_x: float = size.x * (0.13 + float(merlon_i) * 0.0925)
			draw_rect(Rect2(merlon_x, fort_wall_y - size.x * 0.014, size.x * 0.030, size.x * 0.014), silhouette.darkened(0.10))
		var gate_w: float = size.x * 0.075
		var gate_sky: Color = _sky_colors()[1] as Color
		draw_rect(Rect2(size.x * 0.5 - gate_w * 0.5, horizon - size.x * 0.045, gate_w, size.x * 0.045), gate_sky)
		draw_circle(Vector2(size.x * 0.5, horizon - size.x * 0.045), gate_w * 0.5, gate_sky)
		var makassar_night: float = _night_factor()
		if makassar_night > 0.05:
			var makassar_light: Color = Color(1.0, 0.84, 0.42, makassar_night * 0.9)
			for fort_light_i: int in 8:
				draw_circle(Vector2(size.x * (0.16 + float(fort_light_i) * 0.095), fort_wall_y + size.x * 0.028), maxf(2.0, size.x * 0.004), makassar_light)
			draw_circle(Vector2(size.x * 0.5, horizon - size.x * 0.052), maxf(2.5, size.x * 0.005), makassar_light)
	elif map_id == "bali":
		var gate_base_y: float = horizon
		draw_rect(Rect2(size.x * 0.28, gate_base_y - size.x * 0.018, size.x * 0.44, size.x * 0.018), silhouette.darkened(0.12))
		for gate_side: float in [-1.0, 1.0]:
			var gate_center_x: float = size.x * 0.5 + gate_side * size.x * 0.115
			for tier_i: int in 4:
				var tier_frac: float = float(tier_i) / 4.0
				var tier_w: float = lerpf(size.x * 0.190, size.x * 0.085, tier_frac)
				var tier_y: float = gate_base_y - size.x * (0.015 + tier_frac * 0.165)
				var tier_h: float = size.x * 0.048
				draw_colored_polygon(PackedVector2Array([
					Vector2(gate_center_x - tier_w * 0.5, tier_y),
					Vector2(gate_center_x + tier_w * 0.5, tier_y),
					Vector2(gate_center_x + tier_w * 0.38, tier_y - tier_h),
					Vector2(gate_center_x - tier_w * 0.38, tier_y - tier_h),
				]), silhouette.lightened(float(tier_i) * 0.03))
			var gate_top_y: float = gate_base_y - size.x * 0.228
			draw_colored_polygon(PackedVector2Array([
				Vector2(gate_center_x - size.x * 0.052, gate_top_y + size.x * 0.035),
				Vector2(gate_center_x, gate_top_y - size.x * 0.030),
				Vector2(gate_center_x + size.x * 0.052, gate_top_y + size.x * 0.035),
			]), silhouette.darkened(0.18))
		var bali_night: float = _night_factor()
		if bali_night > 0.05:
			var bali_light: Color = Color(1.0, 0.84, 0.42, bali_night * 0.9)
			for gate_light_side: float in [-1.0, 1.0]:
				var light_x: float = size.x * 0.5 + gate_light_side * size.x * 0.061
				for light_step: int in 3:
					draw_circle(Vector2(light_x, gate_base_y - size.x * (0.055 + float(light_step) * 0.055)), maxf(2.5, size.x * 0.005), bali_light)
	elif map_id == "lombok":
		var peak_x: float = size.x * 0.50
		var peak_y: float = horizon - size.x * 0.27
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.16, horizon),
			Vector2(size.x * 0.38, horizon - size.x * 0.13),
			Vector2(peak_x - size.x * 0.045, peak_y + size.x * 0.018),
			Vector2(peak_x + size.x * 0.045, peak_y + size.x * 0.018),
			Vector2(size.x * 0.64, horizon - size.x * 0.12),
			Vector2(size.x * 0.86, horizon),
		]), silhouette)
		draw_colored_polygon(PackedVector2Array([
			Vector2(peak_x - size.x * 0.045, peak_y + size.x * 0.018),
			Vector2(peak_x, peak_y - size.x * 0.012),
			Vector2(peak_x + size.x * 0.045, peak_y + size.x * 0.018),
		]), silhouette.lightened(0.22))
		for ridge_i: int in 3:
			var ridge_y: float = horizon - size.x * (0.07 + float(ridge_i) * 0.045)
			draw_line(Vector2(peak_x - size.x * (0.16 - float(ridge_i) * 0.035), ridge_y), Vector2(peak_x + size.x * (0.10 - float(ridge_i) * 0.018), ridge_y - size.x * 0.012), silhouette.darkened(0.18), 2.5)
		_draw_ellipse(Vector2(size.x * 0.63, horizon - size.x * 0.085), Vector2(size.x * 0.055, size.x * 0.016), _shade(Color(0.45, 0.75, 0.92, 1.0)))
		var lombok_night: float = _night_factor()
		if lombok_night > 0.05:
			var lombok_light: Color = Color(1.0, 0.84, 0.42, lombok_night * 0.9)
			for village_i: int in 6:
				draw_circle(Vector2(size.x * (0.14 + float(village_i) * 0.13), horizon - size.x * 0.018), maxf(2.0, size.x * 0.004), lombok_light)
			draw_circle(Vector2(peak_x, peak_y + size.x * 0.010), maxf(2.0, size.x * 0.004), lombok_light)
	elif map_id == "medan":
		var palace_y: float = horizon - size.x * 0.085
		draw_rect(Rect2(size.x * 0.14, palace_y, size.x * 0.72, size.x * 0.085), silhouette)
		draw_circle(Vector2(size.x * 0.50, palace_y + size.x * 0.008), size.x * 0.085, silhouette)
		draw_circle(Vector2(size.x * 0.30, palace_y + size.x * 0.012), size.x * 0.052, silhouette.lightened(0.05))
		draw_circle(Vector2(size.x * 0.70, palace_y + size.x * 0.012), size.x * 0.052, silhouette.lightened(0.05))
		draw_line(Vector2(size.x * 0.50, palace_y - size.x * 0.082), Vector2(size.x * 0.50, palace_y - size.x * 0.108), silhouette.darkened(0.15), 3.0)
		draw_circle(Vector2(size.x * 0.50, palace_y - size.x * 0.112), size.x * 0.007, _shade(GameConfig.COL_GOLD))
		for palace_side: float in [-1.0, 1.0]:
			var palace_tower_x: float = size.x * 0.5 + palace_side * size.x * 0.395
			draw_rect(Rect2(palace_tower_x - size.x * 0.022, palace_y - size.x * 0.045, size.x * 0.044, size.x * 0.130), silhouette.darkened(0.08))
			draw_colored_polygon(PackedVector2Array([
				Vector2(palace_tower_x - size.x * 0.034, palace_y - size.x * 0.042),
				Vector2(palace_tower_x, palace_y - size.x * 0.085),
				Vector2(palace_tower_x + size.x * 0.034, palace_y - size.x * 0.042),
			]), silhouette.darkened(0.18))
		var palace_sky: Color = _sky_colors()[1] as Color
		for arch_i: int in 7:
			var arch_x: float = size.x * (0.20 + float(arch_i) * 0.095)
			draw_rect(Rect2(arch_x, horizon - size.x * 0.042, size.x * 0.042, size.x * 0.042), palace_sky)
			draw_circle(Vector2(arch_x + size.x * 0.021, horizon - size.x * 0.042), size.x * 0.021, palace_sky)
		var medan_night: float = _night_factor()
		if medan_night > 0.05:
			var medan_light: Color = Color(1.0, 0.84, 0.42, medan_night * 0.9)
			for dome_light_i: int in 5:
				draw_circle(Vector2(size.x * (0.30 + float(dome_light_i) * 0.10), palace_y - size.x * 0.018), maxf(2.0, size.x * 0.004), medan_light)
			for arch_light_i: int in 7:
				draw_circle(Vector2(size.x * (0.221 + float(arch_light_i) * 0.095), horizon - size.x * 0.024), maxf(2.0, size.x * 0.004), medan_light)
	elif map_id == "solo":
		var keraton_base_y: float = horizon
		draw_rect(Rect2(size.x * 0.08, keraton_base_y - size.x * 0.045, size.x * 0.84, size.x * 0.045), silhouette)
		for wing_side: float in [-1.0, 1.0]:
			var wing_center_x: float = size.x * 0.5 + wing_side * size.x * 0.27
			draw_colored_polygon(PackedVector2Array([
				Vector2(wing_center_x - size.x * 0.155, keraton_base_y - size.x * 0.045),
				Vector2(wing_center_x, keraton_base_y - size.x * 0.105),
				Vector2(wing_center_x + size.x * 0.155, keraton_base_y - size.x * 0.045),
			]), silhouette.lightened(0.05))
			draw_colored_polygon(PackedVector2Array([
				Vector2(wing_center_x - size.x * 0.105, keraton_base_y - size.x * 0.082),
				Vector2(wing_center_x, keraton_base_y - size.x * 0.122),
				Vector2(wing_center_x + size.x * 0.105, keraton_base_y - size.x * 0.082),
			]), silhouette.darkened(0.12))
		var kori_x: float = size.x * 0.5
		for tier_i: int in 4:
			var tier_frac: float = float(tier_i) / 4.0
			var tier_w: float = lerpf(size.x * 0.150, size.x * 0.062, tier_frac)
			var tier_y: float = keraton_base_y - size.x * (0.020 + tier_frac * 0.150)
			var tier_h: float = size.x * 0.042
			draw_colored_polygon(PackedVector2Array([
				Vector2(kori_x - tier_w * 0.5, tier_y),
				Vector2(kori_x + tier_w * 0.5, tier_y),
				Vector2(kori_x + tier_w * 0.36, tier_y - tier_h),
				Vector2(kori_x - tier_w * 0.36, tier_y - tier_h),
			]), silhouette.lightened(float(tier_i) * 0.025))
		var gate_sky: Color = _sky_colors()[1] as Color
		draw_rect(Rect2(kori_x - size.x * 0.020, keraton_base_y - size.x * 0.055, size.x * 0.040, size.x * 0.055), gate_sky)
		draw_circle(Vector2(kori_x, keraton_base_y - size.x * 0.055), size.x * 0.020, gate_sky)
		var solo_night: float = _night_factor()
		if solo_night > 0.05:
			var solo_light: Color = Color(1.0, 0.84, 0.42, solo_night * 0.9)
			for lantern_frac: float in [0.18, 0.32, 0.68, 0.82]:
				draw_circle(Vector2(size.x * lantern_frac, keraton_base_y - size.x * 0.032), maxf(2.5, size.x * 0.005), solo_light)
			for tier_light_i: int in 3:
				draw_circle(Vector2(kori_x, keraton_base_y - size.x * (0.075 + float(tier_light_i) * 0.045)), maxf(2.0, size.x * 0.004), solo_light)
	elif map_id == "pontianak":
		var monument_x: float = size.x * 0.50
		var monument_base: float = horizon
		draw_rect(Rect2(monument_x - size.x * 0.110, monument_base - size.x * 0.018, size.x * 0.220, size.x * 0.018), silhouette.darkened(0.10))
		draw_colored_polygon(PackedVector2Array([
			Vector2(monument_x - size.x * 0.030, monument_base - size.x * 0.016),
			Vector2(monument_x + size.x * 0.030, monument_base - size.x * 0.016),
			Vector2(monument_x + size.x * 0.014, monument_base - size.x * 0.210),
			Vector2(monument_x - size.x * 0.014, monument_base - size.x * 0.210),
		]), silhouette)
		var globe_center: Vector2 = Vector2(monument_x, monument_base - size.x * 0.225)
		draw_circle(globe_center, size.x * 0.042, silhouette.lightened(0.10))
		draw_arc(globe_center, size.x * 0.052, 0.0, TAU, 32, _shade(GameConfig.COL_GOLD), maxf(2.0, size.x * 0.007))
		draw_arc(globe_center, size.x * 0.042, PI * 0.15, PI * 0.85, 16, _shade(GameConfig.COL_GOLD), maxf(1.5, size.x * 0.004))
		draw_line(globe_center + Vector2(-size.x * 0.042, 0.0), globe_center + Vector2(size.x * 0.042, 0.0), _shade(GameConfig.COL_GOLD), maxf(1.5, size.x * 0.004))
		draw_line(globe_center + Vector2(0.0, -size.x * 0.042), globe_center + Vector2(0.0, size.x * 0.042), _shade(GameConfig.COL_GOLD), maxf(1.5, size.x * 0.004))
		draw_line(globe_center + Vector2(0.0, -size.x * 0.052), globe_center + Vector2(0.0, -size.x * 0.078), silhouette.darkened(0.15), 3.0)
		draw_circle(globe_center + Vector2(0.0, -size.x * 0.082), size.x * 0.007, _shade(GameConfig.COL_GOLD))
		for marker_frac: float in [0.24, 0.76]:
			var marker_x: float = size.x * marker_frac
			draw_line(Vector2(marker_x, horizon), Vector2(marker_x, horizon - size.x * 0.045), silhouette, 3.0)
			draw_circle(Vector2(marker_x, horizon - size.x * 0.052), size.x * 0.008, silhouette.lightened(0.12))
		var pontianak_night: float = _night_factor()
		if pontianak_night > 0.05:
			var pontianak_light: Color = Color(1.0, 0.84, 0.42, pontianak_night * 0.9)
			for monument_step: int in 3:
				draw_circle(Vector2(monument_x, monument_base - size.x * (0.070 + float(monument_step) * 0.050)), maxf(2.0, size.x * 0.004), pontianak_light)
			draw_arc(globe_center, size.x * 0.052, 0.0, TAU, 32, pontianak_light, maxf(1.5, size.x * 0.003))
	else:
		var hill_color: Color = _shade(Color(0.30, 0.62, 0.38, 1.0))
		hill_color.a = 0.90
		var far_hill: Color = hill_color.lightened(0.30)
		far_hill.a = 0.55
		draw_colored_polygon(PackedVector2Array([
			Vector2(0.0, horizon),
			Vector2(size.x * 0.30, horizon - size.x * 0.17),
			Vector2(size.x * 0.62, horizon),
		]), far_hill)
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.45, horizon),
			Vector2(size.x * 0.74, horizon - size.x * 0.19),
			Vector2(size.x, horizon),
		]), far_hill)
		draw_colored_polygon(PackedVector2Array([
			Vector2(0.0, horizon),
			Vector2(size.x * 0.20, horizon - size.x * 0.13),
			Vector2(size.x * 0.42, horizon),
		]), hill_color)
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.58, horizon),
			Vector2(size.x * 0.80, horizon - size.x * 0.15),
			Vector2(size.x, horizon),
		]), hill_color)
		var facet_color: Color = hill_color.darkened(0.14)
		facet_color.a = 0.45
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.20, horizon - size.x * 0.13),
			Vector2(size.x * 0.42, horizon),
			Vector2(size.x * 0.31, horizon),
		]), facet_color)
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.58, horizon),
			Vector2(size.x * 0.69, horizon),
			Vector2(size.x * 0.80, horizon - size.x * 0.15),
		]), facet_color)
		var terrace_color: Color = hill_color.darkened(0.18)
		terrace_color.a = 0.55
		draw_line(Vector2(size.x * 0.075, horizon - size.x * 0.045), Vector2(size.x * 0.335, horizon - size.x * 0.045), terrace_color, 3.0)
		draw_line(Vector2(size.x * 0.14, horizon - size.x * 0.085), Vector2(size.x * 0.335, horizon - size.x * 0.085), terrace_color, 3.0)
		draw_line(Vector2(size.x * 0.66, horizon - size.x * 0.05), Vector2(size.x * 0.93, horizon - size.x * 0.05), terrace_color, 3.0)
		draw_line(Vector2(size.x * 0.72, horizon - size.x * 0.09), Vector2(size.x * 0.87, horizon - size.x * 0.09), terrace_color, 3.0)
		var tower_x: float = size.x * 0.50
		var tower_w: float = size.x * 0.055
		var base_y: float = horizon
		draw_rect(Rect2(tower_x - tower_w * 0.65, base_y - size.x * 0.13, tower_w * 1.3, size.x * 0.13), silhouette)
		draw_rect(Rect2(tower_x - tower_w * 0.48, base_y - size.x * 0.19, tower_w * 0.96, size.x * 0.07), silhouette)
		draw_colored_polygon(PackedVector2Array([
			Vector2(tower_x - tower_w * 0.62, base_y - size.x * 0.19),
			Vector2(tower_x + tower_w * 0.62, base_y - size.x * 0.19),
			Vector2(tower_x, base_y - size.x * 0.27),
		]), silhouette)
		draw_circle(Vector2(tower_x, base_y - size.x * 0.155), tower_w * 0.28, GameConfig.COL_CREAM)
		var bukittinggi_night: float = _night_factor()
		if bukittinggi_night > 0.05:
			draw_circle(Vector2(tower_x, base_y - size.x * 0.155), tower_w * 0.42, Color(1.0, 0.84, 0.42, bukittinggi_night * 0.35))
			draw_rect(Rect2(tower_x - tower_w * 0.18, base_y - size.x * 0.105, tower_w * 0.36, size.x * 0.018), Color(1.0, 0.84, 0.42, bukittinggi_night * 0.9))


func _draw_ground_and_road(size: Vector2, horizon: float) -> void:
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var ground: Color = _shade(map.get("ground", GameConfig.COL_GREEN) as Color)
	draw_rect(Rect2(0.0, horizon, size.x, size.y - horizon + 2.0), ground)

	# Alternating grass bands beside the road give a strong sense of speed.
	var band_light: Color = ground.lightened(0.08)
	var band_dark: Color = ground.darkened(0.08)
	var band_len: float = 6.0
	var band_offset: float = fmod(scroll_distance_total, band_len)
	var band_base: int = int(floor(scroll_distance_total / band_len))
	for band_side: float in [-1.0, 1.0]:
		var band_index: int = 0
		var band_z: float = -band_offset
		while band_z < GameConfig.VIEW_DISTANCE:
			var bz1: float = clampf(band_z, 0.0, GameConfig.VIEW_DISTANCE)
			var bz2: float = clampf(band_z + band_len, 0.0, GameConfig.VIEW_DISTANCE)
			var by1: float = _ground_y(bz1, size)
			var by2: float = _ground_y(bz2, size)
			if bz2 > bz1 and by1 - by2 >= 2.0:
				var band_color: Color = band_light if (band_base + band_index) % 2 == 0 else band_dark
				draw_colored_polygon(PackedVector2Array([
					Vector2(_lane_offset_x(bz1, band_side * 1.02, size), by1),
					Vector2(_lane_offset_x(bz1, band_side * 1.85, size), by1),
					Vector2(_lane_offset_x(bz2, band_side * 1.85, size), by2),
					Vector2(_lane_offset_x(bz2, band_side * 1.02, size), by2),
				]), band_color)
			band_index += 1
			band_z += band_len

	var road_color: Color = _shade(map.get("road", Color(0.32, 0.34, 0.38, 1.0)) as Color)
	# Sample the road edges along the shared perspective curve so the
	# rendered surface matches lane and object projection at every depth.
	var road_points := PackedVector2Array()
	for edge_z: float in [400.0, 140.0, 70.0, 35.0, 10.0, 0.0, -6.0]:
		road_points.append(Vector2(_lane_offset_x(edge_z, -1.0, size), _ground_y(edge_z, size)))
	for edge_z: float in [-6.0, 0.0, 10.0, 35.0, 70.0, 140.0, 400.0]:
		road_points.append(Vector2(_lane_offset_x(edge_z, 1.0, size), _ground_y(edge_z, size)))
	draw_colored_polygon(road_points, road_color)

	var speck_fracs: Array[float] = [-0.8, -0.35, 0.15, 0.55, 0.85, -0.55, 0.3, -0.1]
	var speck_base: int = int(floor(scroll_distance_total / 5.0))
	var speck_offset: float = fmod(scroll_distance_total, 5.0)
	for speck_i: int in 8:
		var speck_z: float = float(speck_i) * 5.0 - speck_offset + 2.0
		if speck_z < 1.0 or speck_z > 65.0:
			continue
		var speck_frac: float = speck_fracs[(speck_base + speck_i) % 8]
		var speck_s: float = _width_scale(size) * _scale_for_z(speck_z)
		var speck_color: Color = Color(0.0, 0.0, 0.0, 0.10) if (speck_base + speck_i) % 2 == 0 else Color(1.0, 1.0, 1.0, 0.08)
		_draw_ellipse(Vector2(_lane_offset_x(speck_z, speck_frac, size), _ground_y(speck_z, size)), Vector2(16.0 * speck_s, 4.0 * speck_s), speck_color)

	var cloud_shadow_fracs: Array[float] = [-0.5, 0.45, -0.15, 0.7]
	var cloud_shadow_base: int = int(floor(scroll_distance_total * 0.55 / 30.0))
	var cloud_shadow_offset: float = fmod(scroll_distance_total * 0.55, 30.0)
	for cloud_i: int in 4:
		var cloud_z: float = float(cloud_i) * 30.0 - cloud_shadow_offset + 10.0
		if cloud_z < 2.0 or cloud_z > 68.0:
			continue
		var cloud_frac: float = cloud_shadow_fracs[(cloud_shadow_base + cloud_i) % 4]
		var cloud_s: float = _width_scale(size) * _scale_for_z(cloud_z)
		_draw_ellipse(Vector2(_lane_offset_x(cloud_z, cloud_frac, size), _ground_y(cloud_z, size)), Vector2(90.0 * cloud_s, 18.0 * cloud_s), Color(0.0, 0.0, 0.0, 0.09))

	if _weather_fade > 0.02:
		var puddle_alpha: float = lerpf(0.30, 0.38, _storm_fade) * _weather_fade
		var puddle_fracs: Array[float] = [-0.75, 0.35, -0.2, 0.75, -0.5, 0.05]
		var puddle_base: int = int(floor(scroll_distance_total / 11.0))
		var puddle_offset: float = fmod(scroll_distance_total, 11.0)
		for pi: int in 6:
			var pz: float = float(pi) * 11.0 - puddle_offset + 3.0
			if pz < 2.0 or pz > 65.0:
				continue
			var pfrac: float = puddle_fracs[(puddle_base + pi) % 6]
			var ps: float = _width_scale(size) * _scale_for_z(pz)
			_draw_ellipse(Vector2(_lane_offset_x(pz, pfrac, size), _ground_y(pz, size)), Vector2(30.0 * ps, 8.0 * ps), Color(0.62, 0.78, 0.90, puddle_alpha))

	var house: Dictionary = _active_house()
	if not house.is_empty():
		var side: int = int(house.get("side", 0))
		var pulse: float = 0.12 if reduce_motion else 0.10 + 0.04 * sin(run_clock * 6.0)
		var highlight: Color = Color(1.0, 0.82, 0.30, pulse)
		var z_top: float = clampf(float(house.get("z", GameConfig.VIEW_DISTANCE)), 0.0, GameConfig.VIEW_DISTANCE)
		var points := PackedVector2Array([
			Vector2(_lane_offset_x(z_top, float(side) * 0.64 - 0.16, size), _ground_y(z_top, size)),
			Vector2(_lane_offset_x(z_top, float(side) * 0.64 + 0.16, size), _ground_y(z_top, size)),
			Vector2(_lane_offset_x(0.0, float(side) * 0.64 + 0.16, size), size.y * 0.90),
			Vector2(_lane_offset_x(0.0, float(side) * 0.64 - 0.16, size), size.y * 0.90),
		])
		draw_colored_polygon(points, highlight)

	var edge_color: Color = Color(1.0, 0.95, 0.82, 0.9).lerp(Color(1.0, 0.90, 0.45, 1.0), maxf(_night_factor(), _weather_fade))
	for edge_side: float in [-1.0, 1.0]:
		var prev_point: Vector2 = Vector2(_lane_offset_x(400.0, edge_side, size), _ground_y(400.0, size))
		for edge_z: float in [140.0, 70.0, 35.0, 10.0, 0.0, -6.0]:
			var next_point: Vector2 = Vector2(_lane_offset_x(edge_z, edge_side, size), _ground_y(edge_z, size))
			draw_line(prev_point, next_point, edge_color, 3.0)
			prev_point = next_point

	# Alternating edge stripes moving with the scroll sell the speed.
	var stripe_len: float = 6.0
	var stripe_offset: float = fmod(scroll_distance_total, stripe_len)
	var stripe_base: int = int(floor(scroll_distance_total / stripe_len))
	for stripe_side: float in [-1.0, 1.0]:
		var stripe_index: int = 0
		var stripe_z: float = -stripe_offset
		while stripe_z < GameConfig.VIEW_DISTANCE:
			var sz1: float = clampf(stripe_z, 0.0, GameConfig.VIEW_DISTANCE)
			var sz2: float = clampf(stripe_z + 3.0, 0.0, GameConfig.VIEW_DISTANCE)
			if sz2 > sz1 and (stripe_base + stripe_index) % 2 == 0:
				var stripe_color: Color = _shade(Color(0.85, 0.32, 0.25, 1.0))
				var sp1: Vector2 = Vector2(_lane_offset_x(sz1, stripe_side * 0.97, size), _ground_y(sz1, size))
				var sp2: Vector2 = Vector2(_lane_offset_x(sz2, stripe_side * 0.97, size), _ground_y(sz2, size))
				draw_line(sp1, sp2, stripe_color, lerpf(1.5, 9.0, _perspective(sz1)) * _width_scale(size))
			stripe_index += 1
			stripe_z += stripe_len

	var dash_color: Color = Color(1.0, 1.0, 1.0, 0.75)
	var offset: float = fmod(scroll_distance_total, 4.0)
	for boundary: float in [-0.32, 0.32]:
		var z: float = -offset
		while z < GameConfig.VIEW_DISTANCE:
			var z1: float = clampf(z, 0.0, GameConfig.VIEW_DISTANCE)
			var z2: float = clampf(z + 2.0, 0.0, GameConfig.VIEW_DISTANCE)
			if z2 > z1:
				var p1: Vector2 = Vector2(_lane_offset_x(z1, boundary, size), _ground_y(z1, size))
				var p2: Vector2 = Vector2(_lane_offset_x(z2, boundary, size), _ground_y(z2, size))
				var width: float = lerpf(1.5, 7.0, _perspective(z1))
				draw_line(p1, p2, dash_color, width)
			z += 4.0

	var fog_alpha: float = float(_sky_colors()[2]) * 0.20
	if current_weather_index >= 1:
		fog_alpha = maxf(fog_alpha, lerpf(0.16, 0.26, _storm_fade) * _weather_fade)
	if fog_alpha > 0.0:
		var fog_steps: int = 6
		var fog_band_h: float = size.y * 0.12
		for fog_step: int in fog_steps:
			var fog_t: float = (float(fog_step) + 0.5) / float(fog_steps)
			var fog_profile: float = clampf(1.0 - pow(2.0 * fog_t - 1.0, 2.0), 0.0, 1.0)
			var fog_y: float = horizon - size.y * 0.055 + fog_band_h * float(fog_step) / float(fog_steps)
			draw_rect(Rect2(0.0, fog_y, size.x, fog_band_h / float(fog_steps) + 1.0), Color(0.92, 0.95, 1.0, fog_alpha * fog_profile))


func draw_polygon_outline(points: PackedVector2Array, fill: Color, _outline: Color) -> void:
	draw_colored_polygon(points, fill)


func _draw_sorted_objects(size: Vector2) -> void:
	var entries: Array[Dictionary] = _draw_entries
	entries.clear()
	var view: float = _effective_view()
	for prop_v: Variant in props:
		var prop: Dictionary = prop_v as Dictionary
		if _object_visible(float(prop.get("z", 0.0)), view):
			entries.append({"z": float(prop.get("z", 0.0)), "kind": "prop", "data": prop})
	for house_v: Variant in houses:
		var house: Dictionary = house_v as Dictionary
		if _object_visible(float(house.get("z", 0.0)), view):
			entries.append({"z": float(house.get("z", 0.0)), "kind": "house", "data": house})
	var roof_packages: Array = []
	for package_v: Variant in packages:
		var package: Dictionary = package_v as Dictionary
		if _object_visible(float(package.get("z", 0.0)), view):
			if float(package.get("surface", 0.0)) > 0.0:
				roof_packages.append(package)
			else:
				entries.append({"z": float(package.get("z", 0.0)), "kind": "package", "data": package})
	for powerup_v: Variant in powerups:
		var powerup: Dictionary = powerup_v as Dictionary
		if _object_visible(float(powerup.get("z", 0.0)), view):
			entries.append({"z": float(powerup.get("z", 0.0)), "kind": "powerup", "data": powerup})
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if bool(obstacle.get("broken", false)):
			continue
		var entry_z: float = float(obstacle.get("z", 0.0))
		if int(obstacle.get("type", -1)) == ObstacleType.CONTAINER:
			entry_z -= float(obstacle.get("len", GameConfig.CONTAINER_LEN))
		if entry_z <= view + 4.0 and float(obstacle.get("z", 0.0)) >= -6.0:
			entries.append({"z": entry_z, "kind": "obstacle", "data": obstacle})
	var gate_entry: Dictionary = _gate_draw_entry()
	if not gate_entry.is_empty():
		entries.append(gate_entry)
	entries.sort_custom(_draw_sort_callable)
	for entry: Dictionary in entries:
		var data: Dictionary = entry.get("data", {}) as Dictionary
		_object_fade = clampf((view + 4.0 - float(entry.get("z", 0.0))) / 16.0, 0.25, 1.0)
		match String(entry.get("kind", "")):
			"prop":
				_draw_prop(data, size)
			"house":
				_draw_house(data, size)
			"package":
				_draw_package(data, size)
			"powerup":
				_draw_powerup(data, size)
			"obstacle":
				_draw_obstacle(data, size)
			"gate":
				_draw_gate(size)
	for roof_package_v: Variant in roof_packages:
		var roof_package: Dictionary = roof_package_v as Dictionary
		_object_fade = clampf((view + 4.0 - float(roof_package.get("z", 0.0))) / 16.0, 0.25, 1.0)
		_draw_package(roof_package, size)
	_object_fade = 1.0


func _draw_entry_before(a: Dictionary, b: Dictionary) -> bool:
	return float(a.get("z", 0.0)) > float(b.get("z", 0.0))


func _object_visible(z: float, view: float) -> bool:
	return z <= view + 4.0 and z >= -6.0


func _draw_prop(prop: Dictionary, size: Vector2) -> void:
	var z: float = float(prop.get("z", 0.0))
	var side: int = int(prop.get("side", 1))
	var kind: String = String(prop.get("kind", "tree"))
	var x: float = _lane_offset_x(z, float(side) * 1.18, size)
	var y: float = _ground_y(z, size)
	var s: float = _width_scale(size) * _scale_for_z(z)
	match kind:
		"bush":
			_draw_ellipse(Vector2(x, y - 12.0 * s), Vector2(34.0 * s, 16.0 * s), _shade(GameConfig.COL_GREEN.darkened(0.18)))
		"lamp":
			draw_line(Vector2(x, y), Vector2(x, y - 92.0 * s), _area_tint(GameConfig.COL_TEAL, 0.25), 5.0 * s)
			draw_circle(Vector2(x, y - 98.0 * s), 9.0 * s, Color(1.0, 0.85, 0.40, 1.0))
			var lamp_night: float = _night_factor()
			if lamp_night > 0.02:
				draw_circle(Vector2(x, y - 98.0 * s), 22.0 * s, Color(1.0, 0.85, 0.40, 0.20 * lamp_night))
		"shop":
			var body: Color = _shade(Color(0.96, 0.88, 0.72, 1.0))
			draw_rect(Rect2(x - 38.0 * s, y - 62.0 * s, 76.0 * s, 62.0 * s), body)
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 46.0 * s, y - 62.0 * s),
				Vector2(x + 46.0 * s, y - 62.0 * s),
				Vector2(x + 34.0 * s, y - 84.0 * s),
				Vector2(x - 34.0 * s, y - 84.0 * s),
			]), _area_tint(GameConfig.COL_RED, 0.35))
		"wall":
			var wall_seed: float = float(prop.get("seed", 0.5))
			var wall_rect := Rect2(x - 78.0 * s, y - 66.0 * s, 156.0 * s, 66.0 * s)
			draw_rect(wall_rect, _shade(Color(0.92, 0.88, 0.80, 1.0)))
			draw_line(wall_rect.position + Vector2(0.0, 9.0 * s), wall_rect.position + Vector2(wall_rect.size.x, 9.0 * s), _shade(GameConfig.COL_TEAL_DARK), 3.0 * s)
			var graffiti_palette: Array[Color] = [GameConfig.COL_GOLD_LIGHT, Color(0.95, 0.45, 0.35, 1.0), Color(0.30, 0.75, 0.80, 1.0), Color(0.65, 0.45, 0.90, 1.0)]
			for gi: int in 3:
				var gcolor: Color = _shade(graffiti_palette[(int(wall_seed * 97.0) + gi * 2) % 4])
				var gx: float = fposmod(wall_seed * 7.0 + float(gi) * 0.37, 1.0)
				var gy: float = fposmod(wall_seed * 11.0 + float(gi) * 0.53, 1.0)
				var gcenter: Vector2 = Vector2(x + (gx - 0.5) * 110.0 * s, y - (16.0 + gy * 34.0) * s)
				draw_circle(gcenter, (10.0 + float(gi) * 4.0) * s, gcolor)
				draw_arc(gcenter, (14.0 + float(gi) * 4.0) * s, 0.2, PI * 1.2, 12, gcolor.darkened(0.25), 3.0 * s)
			draw_line(wall_rect.position + Vector2(8.0 * s, 58.0 * s), wall_rect.position + Vector2(52.0 * s, 44.0 * s), _shade(GameConfig.COL_TEAL_DARK), 3.0 * s)
			draw_line(wall_rect.position + Vector2(52.0 * s, 44.0 * s), wall_rect.position + Vector2(96.0 * s, 58.0 * s), _shade(GameConfig.COL_TEAL_DARK), 3.0 * s)
			draw_line(wall_rect.position + Vector2(96.0 * s, 58.0 * s), wall_rect.position + Vector2(148.0 * s, 44.0 * s), _shade(GameConfig.COL_TEAL_DARK), 3.0 * s)
		"gantry":
			var gantry_top: float = y - 232.0 * s
			var gantry_left_x: float = _lane_offset_x(z, -1.30, size)
			var gantry_right_x: float = _lane_offset_x(z, 1.30, size)
			var gantry_post: Color = _shade(GameConfig.COL_TEAL_DARK)
			draw_line(Vector2(gantry_left_x, y), Vector2(gantry_left_x, gantry_top), gantry_post, maxf(2.0, 7.0 * s))
			draw_line(Vector2(gantry_right_x, y), Vector2(gantry_right_x, gantry_top), gantry_post, maxf(2.0, 7.0 * s))
			draw_rect(Rect2(gantry_left_x, gantry_top, gantry_right_x - gantry_left_x, 24.0 * s), _area_tint(GameConfig.COL_TEAL, 0.30))
			var sign_w: float = 170.0 * s
			var sign_center_x: float = (gantry_left_x + gantry_right_x) * 0.5
			var sign_rect := Rect2(sign_center_x - sign_w * 0.5, gantry_top + 30.0 * s, sign_w, 38.0 * s)
			draw_rect(sign_rect, _shade(GameConfig.COL_CREAM))
			_draw_polyline(PackedVector2Array([
				sign_rect.position,
				sign_rect.position + Vector2(sign_rect.size.x, 0.0),
				sign_rect.position + sign_rect.size,
				sign_rect.position + Vector2(0.0, sign_rect.size.y),
			]), _shade(GameConfig.COL_TEAL_DARK), maxf(1.5, 3.0 * s), true)
			var sign_cy: float = sign_rect.position.y + sign_rect.size.y * 0.5
			for chevron_i: int in 3:
				var chevron_cx: float = sign_center_x + (float(chevron_i) - 1.0) * 34.0 * s
				draw_line(Vector2(chevron_cx - 12.0 * s, sign_cy - 11.0 * s), Vector2(chevron_cx, sign_cy), _area_tint(GameConfig.COL_GOLD, 0.25), 5.0 * s)
				draw_line(Vector2(chevron_cx, sign_cy), Vector2(chevron_cx - 12.0 * s, sign_cy + 11.0 * s), _area_tint(GameConfig.COL_GOLD, 0.25), 5.0 * s)
		"kid":
			_draw_mini_person(Vector2(x, y), s, Color(0.95, 0.75, 0.45, 1.0), GameConfig.COL_BLUE)
		_:
			var tree_seed: float = float(prop.get("seed", 0.5))
			var trunk_h: float = (46.0 + tree_seed * 18.0) * s
			draw_line(Vector2(x, y), Vector2(x, y - trunk_h), _shade(GameConfig.COL_BROWN_DARK), 8.0 * s)
			var leaf: Color = _shade(GameConfig.COL_GREEN)
			leaf = leaf.lightened((tree_seed - 0.5) * 0.22) if tree_seed >= 0.5 else leaf.darkened((0.5 - tree_seed) * 0.22)
			var canopy_r: float = (28.0 + tree_seed * 14.0) * s
			var canopy_y: float = y - trunk_h - canopy_r * 0.55
			draw_circle(Vector2(x, canopy_y), canopy_r, leaf)
			draw_circle(Vector2(x - canopy_r * 0.72, canopy_y + canopy_r * 0.34), canopy_r * 0.68, leaf.darkened(0.12))
			draw_circle(Vector2(x + canopy_r * 0.72, canopy_y + canopy_r * 0.34), canopy_r * 0.68, leaf.darkened(0.06))


func _draw_mini_person(pos: Vector2, s: float, skin: Color, shirt: Color) -> void:
	draw_circle(pos + Vector2(0.0, -52.0 * s), 11.0 * s, _shade(skin))
	draw_line(pos + Vector2(0.0, -40.0 * s), pos + Vector2(0.0, -16.0 * s), _shade(shirt), 13.0 * s)
	draw_line(pos + Vector2(0.0, -14.0 * s), pos + Vector2(-9.0 * s, 0.0), _shade(GameConfig.COL_TEAL_DARK), 7.0 * s)
	draw_line(pos + Vector2(0.0, -14.0 * s), pos + Vector2(9.0 * s, 0.0), _shade(GameConfig.COL_TEAL_DARK), 7.0 * s)


func _draw_house(house: Dictionary, size: Vector2) -> void:
	var z: float = float(house.get("z", 0.0))
	var side: int = int(house.get("side", 1))
	var x: float = _lane_offset_x(z, float(side) * 1.30, size)
	var y: float = _ground_y(z, size)
	var s: float = _width_scale(size) * _scale_for_z(z)
	if z <= GameConfig.HOUSE_ZONE_METERS and not bool(house.get("delivered", false)) and not reduce_motion:
		s *= 1.0 + 0.035 * sin(run_clock * 8.0)
	var delivered: bool = bool(house.get("delivered", false))
	var wall: Color = _shade(Color(0.97, 0.90, 0.76, 1.0))
	var roof: Color = _area_tint(GameConfig.COL_RED.darkened(0.08), 0.35)
	draw_rect(Rect2(x - 62.0 * s, y - 92.0 * s, 124.0 * s, 92.0 * s), wall)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 76.0 * s, y - 92.0 * s),
		Vector2(x + 76.0 * s, y - 92.0 * s),
		Vector2(x, y - 142.0 * s),
	]), roof)
	draw_rect(Rect2(x - 14.0 * s, y - 58.0 * s, 28.0 * s, 58.0 * s), _shade(GameConfig.COL_BROWN_DARK))
	var window_color: Color = _shade(Color(0.65, 0.85, 0.95, 1.0)).lerp(Color(1.0, 0.84, 0.42, 1.0), _night_factor())
	draw_rect(Rect2(x - 46.0 * s, y - 74.0 * s, 24.0 * s, 24.0 * s), window_color)
	draw_rect(Rect2(x + 22.0 * s, y - 74.0 * s, 24.0 * s, 24.0 * s), window_color)
	if not delivered:
		if int(house.get("min_packages", 0)) > 0:
			var badge_center: Vector2 = Vector2(x, y - 168.0 * s)
			var badge_rect := Rect2(badge_center - Vector2(34.0 * s, 18.0 * s), Vector2(68.0 * s, 36.0 * s))
			draw_rect(badge_rect, _shade(GameConfig.COL_GOLD))
			_draw_polyline(PackedVector2Array([
				badge_rect.position,
				badge_rect.position + Vector2(badge_rect.size.x, 0.0),
				badge_rect.position + badge_rect.size,
				badge_rect.position + Vector2(0.0, badge_rect.size.y),
			]), _outline_color(), maxf(2.0, 3.0 * s * _outline_width_factor()), true)
			var badge_font_size: int = maxi(10, int(22.0 * s))
			draw_string(FONT_GATE, badge_center + Vector2(-26.0 * s, float(badge_font_size) * 0.35), str(int(house.get("min_packages", 0))) + "+", HORIZONTAL_ALIGNMENT_CENTER, 52.0 * s, badge_font_size, GameConfig.COL_TEAL_DARK)
		var bounce: float = 0.0 if reduce_motion else sin(run_clock * 5.0) * 5.0 * s
		var arrow_x: float = x - float(side) * 92.0 * s
		var arrow_y: float = y - 112.0 * s + bounce
		draw_line(Vector2(arrow_x, y), Vector2(arrow_x, arrow_y), _shade(GameConfig.COL_TEAL_DARK), 6.0 * s)
		var dir_sign: float = -float(side)
		draw_colored_polygon(PackedVector2Array([
			Vector2(arrow_x - dir_sign * 24.0 * s, arrow_y - 13.0 * s),
			Vector2(arrow_x + dir_sign * 22.0 * s, arrow_y),
			Vector2(arrow_x - dir_sign * 24.0 * s, arrow_y + 13.0 * s),
		]), GameConfig.COL_GOLD_LIGHT)
		if z <= GameConfig.HOUSE_ZONE_METERS:
			var halo_alpha: float = 0.35 if reduce_motion else 0.28 + 0.14 * sin(run_clock * 6.0)
			var halo_points := PackedVector2Array()
			for hi: int in 25:
				var halo_angle: float = TAU * float(hi) / 24.0
				halo_points.append(Vector2(x + cos(halo_angle) * 88.0 * s, y + 4.0 * s + sin(halo_angle) * 15.0 * s))
			_draw_polyline(halo_points, Color(1.0, 0.85, 0.45, halo_alpha), maxf(2.0, 4.0 * s), true)


func _draw_package(package: Dictionary, size: Vector2) -> void:
	var z: float = float(package.get("z", 0.0))
	var lane_pos: float = float(package.get("lane_pos", float(package.get("lane", 0))))
	var base: Vector2 = Vector2(_lane_offset_x(z, lane_pos * 0.64, size), _ground_y(z, size))
	var bob: float = 0.0 if reduce_motion else sin(run_clock * 4.0 + z) * 2.0 * _width_scale(size) * _scale_for_z(z)
	base.y += bob
	var package_surface: float = float(package.get("surface", 0.0))
	if package_surface > 0.0:
		base.y -= package_surface * 68.0 * _width_scale(size) * _scale_for_z(z)
	var s: float = _width_scale(size) * _scale_for_z(z)
	var special: bool = bool(package.get("special", false))
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var front: Color = _shade((map.get("special_color", GameConfig.COL_BROWN) as Color) if special else GameConfig.COL_BROWN)
	_draw_box(base, 46.0 * s, 42.0 * s, front)
	if special:
		var star_angle: float = z if reduce_motion else run_clock * 2.0 + z
		var star_center: Vector2 = base + Vector2(0.0, -56.0 * s)
		var star_points := PackedVector2Array()
		for k: int in 4:
			var outer_angle: float = star_angle + float(k) * PI * 0.5
			star_points.append(star_center + Vector2(cos(outer_angle), sin(outer_angle)) * 11.0 * s)
			var inner_angle: float = outer_angle + PI * 0.25
			star_points.append(star_center + Vector2(cos(inner_angle), sin(inner_angle)) * 4.5 * s)
		draw_colored_polygon(star_points, GameConfig.COL_GOLD_LIGHT)


func _outline_color() -> Color:
	return GameConfig.COL_INK.lerp(Color(1.0, 0.90, 0.45, 1.0), maxf(_night_factor(), _storm_fade))


func _outline_width_factor() -> float:
	var factor: float = lerpf(1.0, 1.6, maxf(_night_factor(), _storm_fade))
	if outline_boost:
		factor *= 1.6
	return factor


func _cart_blink_on(z: float) -> bool:
	if reduce_flash or reduce_motion:
		return true
	return sin(run_clock * 6.0 + z) > 0.0


func _draw_box(base: Vector2, w: float, h: float, front: Color) -> void:
	var side_offset: Vector2 = Vector2(w * 0.22, -h * 0.18)
	var rect_points := PackedVector2Array([
		base + Vector2(-w * 0.5, -h),
		base + Vector2(w * 0.5, -h),
		base + Vector2(w * 0.5, 0.0),
		base + Vector2(-w * 0.5, 0.0),
	])
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(w * 0.5, -h),
		base + Vector2(w * 0.5, 0.0),
		base + Vector2(w * 0.5, 0.0) + side_offset,
		base + Vector2(w * 0.5, -h) + side_offset,
	]), front.darkened(0.22))
	draw_colored_polygon(PackedVector2Array([
		base + Vector2(-w * 0.5, -h),
		base + Vector2(w * 0.5, -h),
		base + Vector2(w * 0.5, -h) + side_offset,
		base + Vector2(-w * 0.5, -h) + side_offset,
	]), front.lightened(0.16))
	draw_colored_polygon(rect_points, front)
	_draw_polyline(rect_points, _outline_color(), maxf(2.0, w * 0.045 * _outline_width_factor()), true)
	draw_line(base + Vector2(0.0, -h), base, front.darkened(0.35), maxf(2.0, w * 0.07))
	draw_line(base + Vector2(-w * 0.5, -h * 0.48), base + Vector2(w * 0.5, -h * 0.48), front.darkened(0.28), maxf(2.0, w * 0.06))


func _draw_powerup(powerup: Dictionary, size: Vector2) -> void:
	var z: float = float(powerup.get("z", 0.0))
	var lane: int = int(powerup.get("lane", 0))
	var base: Vector2 = Vector2(_lane_offset_x(z, float(lane) * 0.64, size), _ground_y(z, size))
	var s: float = _width_scale(size) * _scale_for_z(z)
	var bob: float = 0.0 if reduce_motion else sin(run_clock * 4.5 + z * 0.7) * 6.0 * s
	var center: Vector2 = base + Vector2(0.0, -58.0 * s + bob)
	var kind: int = int(powerup.get("kind", 0))
	var color: Color = GameConfig.COL_GOLD_LIGHT
	if kind == PowerKind.SHIELD:
		color = Color(0.45, 0.80, 1.0, 1.0)
	elif kind == PowerKind.MAGNET:
		color = Color(0.95, 0.45, 0.35, 1.0)
	elif kind == PowerKind.DRONE:
		color = Color(0.20, 0.75, 0.85, 1.0)
	elif kind == PowerKind.SNEAKERS:
		color = Color(0.98, 0.55, 0.20, 1.0)
	elif kind == PowerKind.MYSTERY:
		color = Color(0.65, 0.40, 0.90, 1.0)
	draw_circle(center, 34.0 * s, Color(color.r, color.g, color.b, 0.28))
	draw_circle(center, 26.0 * s, color)
	draw_circle(center, 19.0 * s, Color(1.0, 1.0, 1.0, 0.92))
	if kind == PowerKind.OJEK:
		draw_circle(center + Vector2(-11.0 * s, 6.0 * s), 5.0 * s, GameConfig.COL_TEAL_DARK)
		draw_circle(center + Vector2(11.0 * s, 6.0 * s), 5.0 * s, GameConfig.COL_TEAL_DARK)
		draw_line(center + Vector2(-11.0 * s, 6.0 * s), center + Vector2(11.0 * s, 6.0 * s), GameConfig.COL_GOLD, 4.0 * s)
		draw_line(center + Vector2(0.0, 6.0 * s), center + Vector2(0.0, -10.0 * s), GameConfig.COL_TEAL_DARK, 4.0 * s)
	elif kind == PowerKind.SHIELD:
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(0.0, -13.0 * s),
			center + Vector2(10.0 * s, -8.0 * s),
			center + Vector2(8.0 * s, 6.0 * s),
			center + Vector2(0.0, 13.0 * s),
			center + Vector2(-8.0 * s, 6.0 * s),
			center + Vector2(-10.0 * s, -8.0 * s),
		]), Color(0.30, 0.65, 0.95, 1.0))
	elif kind == PowerKind.DRONE:
		for rotor_x: float in [-18.0, 18.0]:
			for rotor_y: float in [-12.0, 12.0]:
				var rotor_pos: Vector2 = center + Vector2(rotor_x * s, rotor_y * s)
				draw_line(center, rotor_pos, GameConfig.COL_TEAL_DARK, 3.0 * s)
				_draw_ellipse(rotor_pos, Vector2(9.0 * s, 3.5 * s), Color(GameConfig.COL_TEAL_DARK, 0.75))
		draw_rect(Rect2(center + Vector2(-14.0 * s, -8.0 * s), Vector2(28.0 * s, 16.0 * s)), GameConfig.COL_TEAL_DARK)
		draw_circle(center + Vector2(0.0, 4.0 * s), 4.0 * s, GameConfig.COL_GOLD_LIGHT)
	elif kind == PowerKind.SNEAKERS:
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-18.0 * s, 10.0 * s),
			center + Vector2(-18.0 * s, -4.0 * s),
			center + Vector2(-6.0 * s, -10.0 * s),
			center + Vector2(2.0 * s, -8.0 * s),
			center + Vector2(10.0 * s, 0.0 * s),
			center + Vector2(19.0 * s, 10.0 * s),
		]), GameConfig.COL_TEAL_DARK)
		draw_rect(Rect2(center + Vector2(-19.0 * s, 7.0 * s), Vector2(38.0 * s, 6.0 * s)), GameConfig.COL_GOLD)
		draw_line(center + Vector2(-10.0 * s, -2.0 * s), center + Vector2(-2.0 * s, -2.0 * s), Color.WHITE, 2.5 * s)
		draw_line(center + Vector2(-8.0 * s, 2.0 * s), center + Vector2(0.0, 2.0 * s), Color.WHITE, 2.5 * s)
	elif kind == PowerKind.MYSTERY:
		draw_rect(Rect2(center + Vector2(-15.0 * s, -11.0 * s), Vector2(30.0 * s, 26.0 * s)), Color(0.45, 0.25, 0.70, 1.0))
		draw_rect(Rect2(center + Vector2(-17.0 * s, -15.0 * s), Vector2(34.0 * s, 8.0 * s)), Color(0.58, 0.35, 0.88, 1.0))
		draw_rect(Rect2(center + Vector2(-3.5 * s, -15.0 * s), Vector2(7.0 * s, 30.0 * s)), GameConfig.COL_GOLD_LIGHT)
		draw_circle(center + Vector2(-8.0 * s, -16.0 * s), 5.0 * s, GameConfig.COL_GOLD_LIGHT)
		draw_circle(center + Vector2(8.0 * s, -16.0 * s), 5.0 * s, GameConfig.COL_GOLD_LIGHT)
	else:
		draw_line(center + Vector2(-9.0 * s, -10.0 * s), center + Vector2(-9.0 * s, 4.0 * s), Color(0.85, 0.25, 0.20, 1.0), 6.0 * s)
		draw_line(center + Vector2(9.0 * s, -10.0 * s), center + Vector2(9.0 * s, 4.0 * s), Color(0.85, 0.25, 0.20, 1.0), 6.0 * s)
		draw_arc(center + Vector2(0.0, 4.0 * s), 9.0 * s, 0.0, PI, 16, Color(0.85, 0.25, 0.20, 1.0), 6.0 * s)


func _draw_obstacle(obstacle: Dictionary, size: Vector2) -> void:
	var z: float = float(obstacle.get("z", 0.0))
	var lane: int = int(obstacle.get("lane", 0))
	var base: Vector2 = Vector2(_lane_offset_x(z, float(lane) * 0.64, size), _ground_y(z, size))
	var s: float = _width_scale(size) * _scale_for_z(z)
	var obstacle_type: int = int(obstacle.get("type", ObstacleType.LOW))
	var accent: Color = _map_accent()
	if obstacle_type == ObstacleType.LOW:
		_draw_ellipse(base + Vector2(0.0, 2.0 * s), Vector2(66.0 * s, 10.0 * s), Color(0.0, 0.0, 0.0, 0.18))
		_draw_box(base, 100.0 * s, 54.0 * s, accent)
		draw_line(base + Vector2(-48.0 * s, -18.0 * s), base + Vector2(48.0 * s, -40.0 * s), GameConfig.COL_CREAM, 7.0 * s)
		draw_line(base + Vector2(-16.0 * s, -16.0 * s), base + Vector2(0.0, -30.0 * s), GameConfig.COL_CREAM, 5.0 * s)
		draw_line(base + Vector2(0.0, -30.0 * s), base + Vector2(16.0 * s, -16.0 * s), GameConfig.COL_CREAM, 5.0 * s)
	elif obstacle_type == ObstacleType.HIGH:
		_draw_ellipse(base + Vector2(0.0, 2.0 * s), Vector2(66.0 * s, 10.0 * s), Color(0.0, 0.0, 0.0, 0.18))
		var post_color: Color = _shade(GameConfig.COL_TEAL_DARK)
		draw_line(base + Vector2(-54.0 * s, 0.0), base + Vector2(-54.0 * s, -152.0 * s), post_color, 9.0 * s)
		draw_line(base + Vector2(54.0 * s, 0.0), base + Vector2(54.0 * s, -152.0 * s), post_color, 9.0 * s)
		var banner_rect := Rect2(base.x - 62.0 * s, base.y - 154.0 * s, 124.0 * s, 60.0 * s)
		draw_rect(banner_rect, _area_tint(GameConfig.COL_GOLD, 0.35))
		_draw_polyline(PackedVector2Array([
			banner_rect.position,
			banner_rect.position + Vector2(banner_rect.size.x, 0.0),
			banner_rect.position + banner_rect.size,
			banner_rect.position + Vector2(0.0, banner_rect.size.y),
		]), _outline_color(), maxf(2.0, 4.0 * s * _outline_width_factor()), true)
		draw_rect(Rect2(banner_rect.position, Vector2(banner_rect.size.x, 12.0 * s)), _shade(GameConfig.COL_RED))
		draw_rect(Rect2(banner_rect.position + Vector2(0.0, banner_rect.size.y - 12.0 * s), Vector2(banner_rect.size.x, 12.0 * s)), _shade(GameConfig.COL_RED))
		var cx: float = base.x
		var cy: float = base.y - 124.0 * s
		draw_line(Vector2(cx, cy - 14.0 * s), Vector2(cx, cy + 5.0 * s), GameConfig.COL_TEAL_DARK, 7.0 * s)
		draw_circle(Vector2(cx, cy + 13.0 * s), 4.5 * s, GameConfig.COL_TEAL_DARK)
		draw_colored_polygon(PackedVector2Array([
			Vector2(cx - 11.0 * s, cy + 22.0 * s),
			Vector2(cx + 11.0 * s, cy + 22.0 * s),
			Vector2(cx, cy + 34.0 * s),
		]), GameConfig.COL_GOLD_LIGHT)
	elif obstacle_type == ObstacleType.TRUCK:
		_draw_ellipse(base + Vector2(0.0, 2.0 * s), Vector2(76.0 * s, 12.0 * s), Color(0.0, 0.0, 0.0, 0.22))
		var cargo_rect := Rect2(base.x - 64.0 * s, base.y - 205.0 * s, 128.0 * s, 112.0 * s)
		draw_rect(cargo_rect, _shade(Color(0.92, 0.90, 0.84, 1.0)))
		_draw_polyline(PackedVector2Array([
			cargo_rect.position,
			cargo_rect.position + Vector2(cargo_rect.size.x, 0.0),
			cargo_rect.position + cargo_rect.size,
			cargo_rect.position + Vector2(0.0, cargo_rect.size.y),
		]), _outline_color(), maxf(2.0, 4.0 * s * _outline_width_factor()), true)
		draw_line(cargo_rect.position + Vector2(10.0 * s, 28.0 * s), cargo_rect.position + Vector2(cargo_rect.size.x - 10.0 * s, 28.0 * s), accent, 9.0 * s)
		draw_line(cargo_rect.position + Vector2(10.0 * s, 48.0 * s), cargo_rect.position + Vector2(cargo_rect.size.x - 10.0 * s, 48.0 * s), _shade(GameConfig.COL_TEAL_DARK), 5.0 * s)
		var cab_rect := Rect2(base.x - 56.0 * s, base.y - 96.0 * s, 112.0 * s, 96.0 * s)
		draw_rect(cab_rect, _area_tint(GameConfig.COL_RED, 0.30))
		draw_rect(Rect2(cab_rect.position + Vector2(10.0 * s, 10.0 * s), Vector2(cab_rect.size.x - 20.0 * s, 34.0 * s)), _shade(Color(0.45, 0.75, 0.92, 1.0)))
		draw_rect(Rect2(cab_rect.position + Vector2(0.0, cab_rect.size.y - 14.0 * s), Vector2(cab_rect.size.x, 14.0 * s)), _shade(GameConfig.COL_TEAL_DARK))
		var headlight_color: Color = GameConfig.COL_GOLD_LIGHT if _cart_blink_on(z) else _shade(Color(0.75, 0.62, 0.30, 1.0))
		draw_circle(cab_rect.position + Vector2(16.0 * s, 62.0 * s), 8.0 * s, headlight_color)
		draw_circle(cab_rect.position + Vector2(cab_rect.size.x - 16.0 * s, 62.0 * s), 8.0 * s, headlight_color)
		draw_circle(base + Vector2(-42.0 * s, -10.0 * s), 13.0 * s, GameConfig.COL_TEAL_DARK)
		draw_circle(base + Vector2(42.0 * s, -10.0 * s), 13.0 * s, GameConfig.COL_TEAL_DARK)
	elif obstacle_type == ObstacleType.CONTAINER:
		_draw_container(obstacle, size, accent)
	else:
		_draw_ellipse(base + Vector2(0.0, 2.0 * s), Vector2(70.0 * s, 11.0 * s), Color(0.0, 0.0, 0.0, 0.20))
		var rect := Rect2(base.x - 54.0 * s, base.y - 158.0 * s, 108.0 * s, 158.0 * s)
		draw_rect(rect, _area_tint(Color(0.42, 0.44, 0.50, 1.0), 0.28))
		_draw_polyline(PackedVector2Array([
			rect.position,
			rect.position + Vector2(rect.size.x, 0.0),
			rect.position + rect.size,
			rect.position + Vector2(0.0, rect.size.y),
		]), _outline_color(), maxf(2.0, 4.0 * s * _outline_width_factor()), true)
		var blink_on: bool = _cart_blink_on(z)
		var blink_color: Color = GameConfig.COL_GOLD_LIGHT if blink_on else _shade(Color(0.55, 0.20, 0.16, 1.0))
		draw_circle(rect.position + Vector2(12.0 * s, 12.0 * s), 5.0 * s, blink_color)
		draw_circle(rect.position + Vector2(rect.size.x - 12.0 * s, 12.0 * s), 5.0 * s, blink_color)
		for i: int in 4:
			var y: float = rect.position.y + 18.0 * s + float(i) * 36.0 * s
			draw_line(Vector2(rect.position.x + 6.0 * s, y + 18.0 * s), Vector2(rect.position.x + rect.size.x - 6.0 * s, y), _shade(GameConfig.COL_RED), 13.0 * s)
		draw_circle(base + Vector2(-38.0 * s, -8.0 * s), 12.0 * s, GameConfig.COL_TEAL_DARK)
		draw_circle(base + Vector2(38.0 * s, -8.0 * s), 12.0 * s, GameConfig.COL_TEAL_DARK)
		var tri_center: Vector2 = base + Vector2(0.0, -92.0 * s)
		draw_colored_polygon(PackedVector2Array([
			tri_center + Vector2(0.0, -22.0 * s),
			tri_center + Vector2(20.0 * s, 14.0 * s),
			tri_center + Vector2(-20.0 * s, 14.0 * s),
		]), GameConfig.COL_GOLD_LIGHT)


func _container_point(size: Vector2, z: float, xoff: float, height_m: float) -> Vector2:
	return Vector2(_lane_offset_x(z, xoff, size), _ground_y(z, size) - height_m * 68.0 * _width_scale(size) * _scale_for_z(z))


func _draw_container(obstacle: Dictionary, size: Vector2, accent: Color) -> void:
	var far_z: float = float(obstacle.get("z", 0.0))
	var length_now: float = float(obstacle.get("len", GameConfig.CONTAINER_LEN))
	var near_z: float = far_z - length_now
	var ramp_z: float = near_z + GameConfig.CONTAINER_RAMP
	var center_off: float = float(int(obstacle.get("lane", 0))) * 0.64
	var half_w: float = 0.42
	var height_now: float = GameConfig.CONTAINER_HEIGHT
	var near_scale: float = _width_scale(size) * _scale_for_z(near_z)
	_draw_ellipse(Vector2(_lane_offset_x(near_z, center_off, size), _ground_y(near_z, size) + 2.0 * near_scale), Vector2(78.0 * near_scale, 10.0 * near_scale), Color(0.0, 0.0, 0.0, 0.20))
	var nl: Vector2 = _container_point(size, near_z, center_off - half_w, 0.0)
	var nr: Vector2 = _container_point(size, near_z, center_off + half_w, 0.0)
	var rtl: Vector2 = _container_point(size, ramp_z, center_off - half_w, height_now)
	var rtr: Vector2 = _container_point(size, ramp_z, center_off + half_w, height_now)
	var ftl: Vector2 = _container_point(size, far_z, center_off - half_w, height_now)
	var ftr: Vector2 = _container_point(size, far_z, center_off + half_w, height_now)
	var fbr: Vector2 = _container_point(size, far_z, center_off + half_w, 0.0)
	var container_seed: float = float(obstacle.get("seed", 0.5))
	var tinted_accent: Color = accent.lightened((container_seed - 0.5) * 0.24) if container_seed >= 0.5 else accent.darkened((0.5 - container_seed) * 0.24)
	draw_colored_polygon(PackedVector2Array([nr, fbr, ftr, rtr]), tinted_accent.darkened(0.25))
	for rib_i: int in range(1, 4):
		var rib_z: float = near_z + length_now * float(rib_i) / 4.0
		draw_line(_container_point(size, rib_z, center_off + half_w, 0.0), _container_point(size, rib_z, center_off + half_w, height_now), tinted_accent.darkened(0.38), maxf(1.5, 3.0 * near_scale))
	draw_colored_polygon(PackedVector2Array([nl, nr, rtr, rtl]), _shade(GameConfig.COL_GOLD).darkened(0.08))
	draw_colored_polygon(PackedVector2Array([rtl, rtr, ftr, ftl]), tinted_accent.lightened(0.18))
	for stripe_i: int in range(1, 3):
		var stripe_frac: float = float(stripe_i) / 3.0
		var stripe_z: float = near_z + GameConfig.CONTAINER_RAMP * stripe_frac
		var stripe_h: float = height_now * stripe_frac
		draw_line(_container_point(size, stripe_z, center_off - half_w, stripe_h), _container_point(size, stripe_z, center_off + half_w, stripe_h), _shade(GameConfig.COL_TEAL_DARK), maxf(1.5, 3.0 * near_scale))
	_draw_polyline(PackedVector2Array([rtl, rtr, ftr, ftl]), _outline_color(), maxf(2.0, 4.0 * near_scale * _outline_width_factor()), true)


func _apply_squash(point: Vector2, feet: Vector2, scale_x: float, scale_y: float) -> Vector2:
	return Vector2(feet.x + (point.x - feet.x) * scale_x, feet.y - (feet.y - point.y) * scale_y)


func _draw_chasers(size: Vector2) -> void:
	if not chase_active and not caught:
		return
	var progress: float = clampf(distance_m / GameConfig.CHASE_DISTANCE_METERS, 0.0, 1.0)
	if caught:
		progress = minf(progress, 0.82)
	var s: float = _width_scale(size) * lerpf(1.02, 0.52, progress)
	var player_x: float = _player_screen_pos().x
	var base_y: float = size.y * 0.985
	var phase: float = 0.0 if reduce_motion else run_phase
	var swing: float = sin(phase) * 20.0 * s
	var guard_away: float = 95.0 if caught else 150.0 + progress * 130.0
	var dog_away: float = 115.0 if caught else 165.0 + progress * 120.0
	var guard_feet: Vector2 = Vector2(player_x - guard_away * _width_scale(size), base_y)
	var dog_feet: Vector2 = Vector2(player_x + dog_away * _width_scale(size), base_y + 8.0 * s)
	var navy: Color = _shade(Color(0.10, 0.16, 0.36, 1.0))
	var skin: Color = _shade(Color(0.88, 0.66, 0.50, 1.0))
	_draw_ellipse(guard_feet + Vector2(0.0, 4.0 * s), Vector2(62.0 * s, 12.0 * s), Color(0.0, 0.0, 0.0, 0.22))
	draw_line(guard_feet + Vector2(-14.0 * s, -72.0 * s), guard_feet + Vector2(-24.0 * s + swing, -4.0 * s), navy, 15.0 * s)
	draw_line(guard_feet + Vector2(16.0 * s, -72.0 * s), guard_feet + Vector2(26.0 * s - swing, -4.0 * s), navy, 15.0 * s)
	draw_rect(Rect2(guard_feet.x - 34.0 * s, guard_feet.y - 150.0 * s, 68.0 * s, 84.0 * s), navy)
	draw_line(guard_feet + Vector2(-34.0 * s, -118.0 * s), guard_feet + Vector2(34.0 * s, -118.0 * s), _shade(GameConfig.COL_GOLD_LIGHT), 8.0 * s)
	draw_line(guard_feet + Vector2(-32.0 * s, -140.0 * s), guard_feet + Vector2(-58.0 * s + swing * 0.6, -82.0 * s), navy, 13.0 * s)
	draw_line(guard_feet + Vector2(32.0 * s, -140.0 * s), guard_feet + Vector2(58.0 * s - swing * 0.6, -82.0 * s), navy, 13.0 * s)
	draw_circle(guard_feet + Vector2(0.0, -172.0 * s), 27.0 * s, skin)
	draw_colored_polygon(PackedVector2Array([
		guard_feet + Vector2(-28.0 * s, -188.0 * s),
		guard_feet + Vector2(28.0 * s, -188.0 * s),
		guard_feet + Vector2(16.0 * s, -212.0 * s),
		guard_feet + Vector2(-16.0 * s, -212.0 * s),
	]), _shade(GameConfig.COL_GOLD))
	draw_line(guard_feet + Vector2(-30.0 * s, -186.0 * s), guard_feet + Vector2(30.0 * s, -186.0 * s), navy, 7.0 * s)
	var dog_body: Color = _shade(Color(0.62, 0.42, 0.24, 1.0))
	var dog_dark: Color = _shade(Color(0.34, 0.22, 0.14, 1.0))
	_draw_ellipse(dog_feet + Vector2(0.0, 4.0 * s), Vector2(66.0 * s, 11.0 * s), Color(0.0, 0.0, 0.0, 0.20))
	for leg_x: float in [-34.0, -12.0, 18.0, 40.0]:
		var leg_swing: float = swing * (0.5 if int(leg_x) % 2 == 0 else -0.5)
		draw_line(dog_feet + Vector2(leg_x * s, -34.0 * s), dog_feet + Vector2(leg_x * s + leg_swing, -2.0 * s), dog_dark, 9.0 * s)
	_draw_ellipse(dog_feet + Vector2(0.0, -46.0 * s), Vector2(62.0 * s, 30.0 * s), dog_body)
	draw_circle(dog_feet + Vector2(56.0 * s, -66.0 * s), 24.0 * s, dog_body)
	draw_colored_polygon(PackedVector2Array([
		dog_feet + Vector2(38.0 * s, -82.0 * s),
		dog_feet + Vector2(50.0 * s, -104.0 * s),
		dog_feet + Vector2(62.0 * s, -80.0 * s),
	]), dog_dark)
	draw_circle(dog_feet + Vector2(74.0 * s, -58.0 * s), 8.0 * s, dog_dark)
	var tail_wave: float = 0.0 if reduce_motion else sin(phase * 1.6) * 10.0 * s
	draw_line(dog_feet + Vector2(-56.0 * s, -58.0 * s), dog_feet + Vector2(-82.0 * s, -84.0 * s + tail_wave), dog_dark, 8.0 * s)
	draw_line(dog_feet + Vector2(34.0 * s, -48.0 * s), dog_feet + Vector2(58.0 * s, -70.0 * s), _shade(GameConfig.COL_RED), 7.0 * s)


func _draw_player(size: Vector2) -> void:
	var s: float = _width_scale(size) * (1.0 + clampf((current_move_speed - 14.0) / 4.0, 0.0, 1.0) * 0.06)
	var ground_pos: Vector2 = _screen_pos_for(player_lane_pos, 0.0)
	var shake_offset: Vector2 = Vector2.ZERO
	if shake_left > 0.0:
		shake_offset = Vector2(sin(run_clock * 91.0) * shake_power, cos(run_clock * 83.0) * shake_power * 0.6) * s * (0.35 if reduce_motion else 1.0)
	if stumble_left > 0.0:
		var stumble_amount: float = clampf(stumble_left / 0.45, 0.0, 1.0) * (0.30 if reduce_motion else 1.0)
		shake_offset += Vector2(sin(run_clock * 30.0) * 11.0 * stumble_amount, cos(run_clock * 24.0) * 4.0 * stumble_amount) * s
	var feet: Vector2 = ground_pos + shake_offset
	feet.y -= _jump_px()
	var total_height_now: float = jump_height + surface_height + fly_height
	var shadow_alpha: float = clampf(0.28 - total_height_now * 0.08, 0.08, 0.28)
	_draw_ellipse(ground_pos + Vector2(0.0, 8.0 * s - _surface_px()), Vector2(62.0 * s * maxf(1.0 - total_height_now * 0.12, 0.35), 13.0 * s), Color(0.0, 0.0, 0.0, shadow_alpha))
	if (board_ready or board_ride_left > 0.0) and state != State.CRASHED:
		var board_pos: Vector2 = feet + Vector2(clampf(_lane_velocity * 1.5, -8.0, 8.0) * s, 7.0 * s)
		_draw_ellipse(board_pos, Vector2(58.0 * s, 10.0 * s), _shade(board_color))
		draw_line(board_pos + Vector2(-50.0 * s, -2.0 * s), board_pos + Vector2(50.0 * s, -2.0 * s), _shade(board_accent), 5.0 * s)
		draw_circle(board_pos + Vector2(-34.0 * s, 4.0 * s), 6.0 * s, GameConfig.COL_INK)
		draw_circle(board_pos + Vector2(34.0 * s, 4.0 * s), 6.0 * s, GameConfig.COL_INK)
	if _board_break_left > 0.0:
		var frag_alpha: float = clampf(_board_break_left / 0.45, 0.0, 1.0)
		var frag_color: Color = _shade(board_accent)
		frag_color.a *= frag_alpha
		draw_line(feet + Vector2(-8.0 * s, 8.0 * s), feet + Vector2(-52.0 * s, 22.0 * s), frag_color, 6.0 * s)
		draw_line(feet + Vector2(10.0 * s, 8.0 * s), feet + Vector2(54.0 * s, 24.0 * s), frag_color, 6.0 * s)
	var lamp_night_now: float = _night_factor()
	if lamp_night_now > 0.02:
		var lamp_points := PackedVector2Array([
			feet + Vector2(-18.0 * s, -118.0 * s),
			feet + Vector2(18.0 * s, -118.0 * s),
			feet + Vector2(150.0 * s, -420.0 * s),
			feet + Vector2(-150.0 * s, -420.0 * s),
		])
		draw_colored_polygon(lamp_points, Color(1.0, 0.88, 0.45, 0.10 * lamp_night_now))
	if shield_active:
		draw_circle(feet + Vector2(0.0, -105.0 * s), 108.0 * s, Color(0.45, 0.80, 1.0, 0.13))
		_draw_circle_outline(feet + Vector2(0.0, -105.0 * s), 108.0 * s, Color(0.45, 0.80, 1.0, 0.75), 4.0 * s)
	if state == State.CRASHED:
		_draw_fallen_player(feet, s)
		return
	var skin: Color = _shade(courier_skin)
	var uniform: Color = _shade(uniform_color)
	var pants: Color = _shade(GameConfig.COL_TEAL_DARK)
	var speed_factor: float = clampf(current_move_speed / GameConfig.MAX_SPEED, 0.0, 1.0)
	var w: float = _slide_pose
	var run_bob: float = sin(run_phase * 2.0) * 3.5 * s if grounded and not is_sliding else 0.0
	var lean_px: float = (3.0 + speed_factor * 9.0) * s
	var tilt_px: float = clampf(_lane_velocity * 2.2, -11.0, 11.0) * s
	var hip_y: float = feet.y - lerpf(82.0, 44.0, w) * s + run_bob * 0.4
	var shoulder_rise: float = lerpf(72.0, 50.0, w) * s
	var shoulder_center: Vector2 = Vector2(feet.x + tilt_px * 0.55, hip_y - shoulder_rise + run_bob - lean_px * 0.35)
	var leg_swing: float = sin(run_phase) if grounded else 0.35
	var leg_lift: float = absf(cos(run_phase)) if grounded else 0.25
	var left_run_foot: Vector2 = Vector2(feet.x - 22.0 * s + leg_swing * 16.0 * s, feet.y - leg_lift * 14.0 * s)
	var right_run_foot: Vector2 = Vector2(feet.x + 24.0 * s - leg_swing * 16.0 * s, feet.y - (1.0 - leg_lift) * 12.0 * s)
	var left_slide_foot: Vector2 = feet + Vector2(-38.0 * s, -48.0 * s)
	var right_slide_foot: Vector2 = feet + Vector2(40.0 * s, -54.0 * s)
	var left_foot: Vector2
	var right_foot: Vector2
	if not grounded and not slide_after_land:
		left_foot = feet + Vector2(-30.0 * s, -58.0 * s)
		right_foot = feet + Vector2(34.0 * s, -30.0 * s)
	else:
		left_foot = left_run_foot.lerp(left_slide_foot, w)
		right_foot = right_run_foot.lerp(right_slide_foot, w)
	var left_hip: Vector2 = Vector2(feet.x - 14.0 * s, hip_y)
	var right_hip: Vector2 = Vector2(feet.x + 16.0 * s, hip_y)
	var left_knee_run: Vector2 = (left_hip + left_run_foot) * 0.5 + Vector2(leg_swing * 6.0 * s, -(6.0 + leg_lift * 12.0) * s)
	var right_knee_run: Vector2 = (right_hip + right_run_foot) * 0.5 + Vector2(-leg_swing * 6.0 * s, -(6.0 + (1.0 - leg_lift) * 12.0) * s)
	var left_knee_slide: Vector2 = (left_hip + left_slide_foot) * 0.5 + Vector2(-16.0 * s, -16.0 * s)
	var right_knee_slide: Vector2 = (right_hip + right_slide_foot) * 0.5 + Vector2(16.0 * s, -18.0 * s)
	var left_knee: Vector2
	var right_knee: Vector2
	if not grounded and not slide_after_land:
		left_knee = (left_hip + left_foot) * 0.5 + Vector2(-14.0 * s, -20.0 * s)
		right_knee = (right_hip + right_foot) * 0.5 + Vector2(12.0 * s, -22.0 * s)
	else:
		left_knee = left_knee_run.lerp(left_knee_slide, w)
		right_knee = right_knee_run.lerp(right_knee_slide, w)
	_draw_leg(left_hip, left_knee, left_foot, s, pants)
	_draw_leg(right_hip, right_knee, right_foot, s, pants)
	var squash_scale_y: float = clampf(1.0 - 0.16 * _squash + 0.12 * _stretch, 0.72, 1.18)
	var squash_scale_x: float = clampf(1.0 + 0.10 * _squash - 0.06 * _stretch, 0.88, 1.14)
	var shoulder_left: Vector2 = _apply_squash(Vector2(shoulder_center.x - 36.0 * s, shoulder_center.y), feet, squash_scale_x, squash_scale_y)
	var shoulder_right: Vector2 = _apply_squash(Vector2(shoulder_center.x + 36.0 * s, shoulder_center.y), feet, squash_scale_x, squash_scale_y)
	var waist_left: Vector2 = _apply_squash(Vector2(feet.x - 28.0 * s, hip_y + 8.0 * s), feet, squash_scale_x, squash_scale_y)
	var waist_right: Vector2 = _apply_squash(Vector2(feet.x + 28.0 * s, hip_y + 8.0 * s), feet, squash_scale_x, squash_scale_y)
	var torso := PackedVector2Array([shoulder_left, shoulder_right, waist_right, waist_left])
	draw_colored_polygon(torso, uniform)
	draw_line(shoulder_left, shoulder_right, _shade(uniform_accent), 7.0 * s)
	_draw_polyline(torso, GameConfig.COL_INK, 3.5 * s, true)
	var arm_swing: float = -leg_swing
	var left_hand_run: Vector2 = Vector2(shoulder_left.x - 18.0 * s, shoulder_center.y + 58.0 * s + arm_swing * 10.0 * s)
	var right_hand_run: Vector2 = Vector2(shoulder_right.x + 18.0 * s, shoulder_center.y + 58.0 * s - arm_swing * 10.0 * s)
	var left_hand_air: Vector2 = Vector2(feet.x - 62.0 * s, shoulder_center.y + 30.0 * s)
	var right_hand_air: Vector2 = Vector2(feet.x + 62.0 * s, shoulder_center.y + 30.0 * s)
	var left_hand_slide: Vector2 = Vector2(feet.x - 58.0 * s, hip_y + 16.0 * s)
	var right_hand_slide: Vector2 = Vector2(feet.x + 58.0 * s, hip_y + 10.0 * s)
	var left_hand: Vector2
	var right_hand: Vector2
	if not grounded and not slide_after_land:
		left_hand = left_hand_air
		right_hand = right_hand_air
	else:
		left_hand = left_hand_run.lerp(left_hand_slide, w)
		right_hand = right_hand_run.lerp(right_hand_slide, w)
	if throw_pose_left > 0.0:
		var throw_w: float = sin(clampf(throw_pose_left / 0.28, 0.0, 1.0) * PI * 0.5)
		if throw_side < 0:
			left_hand = left_hand.lerp(Vector2(feet.x - 74.0 * s, shoulder_center.y - 26.0 * s), throw_w)
		elif throw_side > 0:
			right_hand = right_hand.lerp(Vector2(feet.x + 74.0 * s, shoulder_center.y - 26.0 * s), throw_w)
	left_hand = _apply_squash(left_hand, feet, squash_scale_x, squash_scale_y)
	right_hand = _apply_squash(right_hand, feet, squash_scale_x, squash_scale_y)
	var left_elbow: Vector2 = (shoulder_left + left_hand) * 0.5 + Vector2(-9.0 * s, 5.0 * s)
	var right_elbow: Vector2 = (shoulder_right + right_hand) * 0.5 + Vector2(9.0 * s, 5.0 * s)
	draw_line(shoulder_left, left_elbow, uniform, 14.0 * s)
	draw_line(left_elbow, left_hand, skin, 11.0 * s)
	draw_line(shoulder_right, right_elbow, uniform, 14.0 * s)
	draw_line(right_elbow, right_hand, skin, 11.0 * s)
	draw_circle(left_elbow.lerp(left_hand, 0.68), 6.5 * s, _shade(uniform_accent))
	draw_circle(right_elbow.lerp(right_hand, 0.68), 6.5 * s, _shade(uniform_accent))
	draw_circle(left_hand, 9.0 * s, skin)
	draw_circle(right_hand, 9.0 * s, skin)
	var bag_top: Vector2 = _apply_squash(Vector2(shoulder_center.x - 30.0 * s, shoulder_center.y + 22.0 * s), feet, squash_scale_x, squash_scale_y)
	var bag_rect := Rect2(bag_top, Vector2(60.0 * s * squash_scale_x, 62.0 * s * squash_scale_y))
	draw_rect(bag_rect, _shade(bag_color))
	draw_rect(Rect2(bag_rect.position, Vector2(bag_rect.size.x, 22.0 * s * squash_scale_y)), _shade(bag_color).darkened(0.18))
	draw_line(bag_rect.position + Vector2(0.0, 22.0 * s * squash_scale_y), bag_rect.position + Vector2(bag_rect.size.x, 22.0 * s * squash_scale_y), _shade(bag_accent), 4.0 * s)
	var strap_color: Color = _shade(bag_color).darkened(0.30)
	var strap_w: float = maxf(2.0, 4.0 * s)
	draw_line(bag_rect.position + Vector2(bag_rect.size.x * 0.18, bag_rect.size.y * 0.42), bag_rect.position + Vector2(bag_rect.size.x * 0.82, bag_rect.size.y * 0.88), strap_color, strap_w)
	draw_line(bag_rect.position + Vector2(bag_rect.size.x * 0.82, bag_rect.size.y * 0.42), bag_rect.position + Vector2(bag_rect.size.x * 0.18, bag_rect.size.y * 0.88), strap_color, strap_w)
	var pocket := Rect2(bag_rect.position + Vector2(bag_rect.size.x * 0.30, bag_rect.size.y * 0.60), Vector2(bag_rect.size.x * 0.40, bag_rect.size.y * 0.30))
	_draw_polyline(PackedVector2Array([
		pocket.position,
		pocket.position + Vector2(pocket.size.x, 0.0),
		pocket.position + pocket.size,
		pocket.position + Vector2(0.0, pocket.size.y),
	]), strap_color, strap_w, true)
	var package_anchor: Vector2 = _apply_squash(Vector2(shoulder_center.x, shoulder_center.y + 34.0 * s), feet, squash_scale_x, squash_scale_y)
	_draw_carried_packages(package_anchor, s)
	var scarf_origin: Vector2 = Vector2(shoulder_center.x - 20.0 * s, shoulder_center.y + 2.0 * s)
	var scarf_prev: Vector2 = scarf_origin
	for scarf_i: int in range(1, 5):
		var scarf_frac: float = float(scarf_i) / 4.0
		var scarf_wave: float = 0.0 if reduce_motion else sin(run_clock * 9.0 - scarf_frac * 5.0) * 4.0 * s * scarf_frac
		var scarf_point: Vector2 = Vector2(scarf_origin.x - 42.0 * s * scarf_frac, scarf_origin.y + 14.0 * s * scarf_frac + scarf_wave)
		draw_line(scarf_prev, scarf_point, _shade(uniform_accent), lerpf(9.0, 3.0, scarf_frac) * s)
		scarf_prev = scarf_point
	var head_bob: float = sin(run_phase * 2.0 - 0.7) * 2.5 * s if grounded and not is_sliding else 0.0
	var look_x: float = 0.0
	var look_house: Dictionary = _active_house()
	if not look_house.is_empty():
		look_x = clampf((float(int(look_house.get("side", 0))) * 0.64 - player_lane_pos * 0.64) * 14.0, -9.0, 9.0) * s
	var head_center: Vector2 = _apply_squash(Vector2(shoulder_center.x + tilt_px * 0.3 + look_x, shoulder_center.y - 28.0 * s + head_bob), feet, squash_scale_x, squash_scale_y)
	draw_circle(head_center, 25.0 * s, skin)
	_draw_headwear(head_center, s)
	if fly_height > 0.1:
		var drone_bob: float = 0.0 if reduce_motion else sin(run_clock * 11.0) * 2.0 * s
		var drone_pos: Vector2 = feet + Vector2(0.0, -248.0 * s + drone_bob)
		for rotor_x: float in [-26.0, 26.0]:
			for rotor_y: float in [-10.0, 10.0]:
				var rotor_pos: Vector2 = drone_pos + Vector2(rotor_x * s, rotor_y * s)
				draw_line(drone_pos, rotor_pos, GameConfig.COL_TEAL_DARK, 3.0 * s)
				_draw_ellipse(rotor_pos, Vector2(13.0 * s, 4.5 * s), Color(1.0, 1.0, 1.0, 0.55))
		draw_rect(Rect2(drone_pos + Vector2(-15.0 * s, -9.0 * s), Vector2(30.0 * s, 18.0 * s)), GameConfig.COL_TEAL_DARK)
		draw_circle(drone_pos + Vector2(0.0, 10.0 * s), 4.5 * s, GameConfig.COL_GOLD_LIGHT)
		draw_line(drone_pos + Vector2(-10.0 * s, 9.0 * s), shoulder_left + Vector2(0.0, 6.0 * s), Color(1.0, 1.0, 1.0, 0.5), 2.0 * s)
		draw_line(drone_pos + Vector2(10.0 * s, 9.0 * s), shoulder_right + Vector2(0.0, 6.0 * s), Color(1.0, 1.0, 1.0, 0.5), 2.0 * s)
	if invincible_left > 0.0:
		for i: int in 6:
			var angle: float = run_clock * 3.0 + float(i) * TAU / 6.0
			var sparkle_pos: Vector2 = feet + Vector2(cos(angle) * 86.0 * s, -105.0 * s + sin(angle) * 82.0 * s)
			_draw_diamond(sparkle_pos, 8.0 * s, GameConfig.COL_GOLD_LIGHT)


func _draw_fallen_player(feet: Vector2, s: float) -> void:
	var skin: Color = _shade(courier_skin)
	var uniform: Color = _shade(uniform_color)
	draw_line(feet + Vector2(-70.0 * s, -12.0 * s), feet + Vector2(-6.0 * s, -26.0 * s), _shade(GameConfig.COL_TEAL_DARK), 15.0 * s)
	draw_line(feet + Vector2(-52.0 * s, -6.0 * s), feet + Vector2(8.0 * s, -18.0 * s), _shade(GameConfig.COL_TEAL_DARK), 15.0 * s)
	draw_rect(Rect2(feet.x - 18.0 * s, feet.y - 58.0 * s, 76.0 * s, 38.0 * s), uniform)
	var fallen_bag := Rect2(feet.x + 4.0 * s, feet.y - 54.0 * s, 46.0 * s, 32.0 * s)
	draw_rect(fallen_bag, _shade(bag_color))
	draw_rect(Rect2(fallen_bag.position, Vector2(fallen_bag.size.x, 10.0 * s)), _shade(bag_color).darkened(0.18))
	_draw_carried_packages(Vector2(feet.x + 27.0 * s, feet.y - 54.0 * s), s)
	draw_circle(feet + Vector2(72.0 * s, -34.0 * s), 24.0 * s, skin)
	_draw_headwear(feet + Vector2(72.0 * s, -34.0 * s), s)
	for i: int in 3:
		var star_pos: Vector2 = feet + Vector2(52.0 * s + float(i) * 24.0 * s, -78.0 * s - float(i % 2) * 10.0 * s)
		_draw_diamond(star_pos, 7.0 * s, GameConfig.COL_GOLD_LIGHT)


func _draw_leg(hip: Vector2, knee: Vector2, foot: Vector2, s: float, pants: Color) -> void:
	draw_line(hip, knee, pants, 15.0 * s)
	draw_line(knee, foot, pants, 13.0 * s)
	var shoe_color: Color = _shade(GameConfig.COL_GOLD_LIGHT if sneakers_left > 0.0 else GameConfig.COL_GOLD)
	draw_colored_polygon(PackedVector2Array([
		foot + Vector2(-10.0 * s, -2.0 * s),
		foot + Vector2(16.0 * s, -2.0 * s),
		foot + Vector2(12.0 * s, -12.0 * s),
		foot + Vector2(-8.0 * s, -12.0 * s),
	]), shoe_color)


func _draw_headwear(center: Vector2, s: float) -> void:
	var hair: Color = _shade(Color(0.16, 0.10, 0.08, 1.0))
	if courier_style == "hijab":
		var cloth: Color = _shade(courier_accent)
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-25.0 * s, 12.0 * s),
			center + Vector2(25.0 * s, 12.0 * s),
			center + Vector2(31.0 * s, 52.0 * s),
			center + Vector2(-31.0 * s, 52.0 * s),
		]), cloth)
		draw_arc(center, 26.0 * s, PI * 0.92, PI * 2.08, 24, cloth, 12.0 * s)
		draw_line(center + Vector2(-24.0 * s, 2.0 * s), center + Vector2(-29.0 * s, 46.0 * s), cloth.darkened(0.15), 8.0 * s)
		draw_line(center + Vector2(24.0 * s, 2.0 * s), center + Vector2(29.0 * s, 46.0 * s), cloth.darkened(0.15), 8.0 * s)
		return
	_draw_cap(center + Vector2(0.0, -10.0 * s), s)
	if courier_style == "bun":
		draw_circle(center + Vector2(-19.0 * s, -24.0 * s), 11.0 * s, hair)
		draw_circle(center + Vector2(-19.0 * s, -24.0 * s), 5.0 * s, _shade(courier_accent))
	elif courier_style == "ponytail":
		draw_line(center + Vector2(-16.0 * s, -20.0 * s), center + Vector2(-34.0 * s, 30.0 * s), hair, 11.0 * s)
		draw_circle(center + Vector2(-17.0 * s, -19.0 * s), 6.0 * s, _shade(courier_accent))


func _draw_cap(center: Vector2, s: float) -> void:
	var cap: Color = _shade(cap_color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-24.0 * s, 4.0 * s),
		center + Vector2(24.0 * s, 4.0 * s),
		center + Vector2(13.0 * s, -16.0 * s),
		center + Vector2(-13.0 * s, -16.0 * s),
	]), cap)
	draw_line(center + Vector2(-27.0 * s, 6.0 * s), center + Vector2(27.0 * s, 6.0 * s), _shade(cap_accent), 6.0 * s)


func _draw_carried_packages(top_center: Vector2, s: float) -> void:
	if package_count <= 0:
		return
	var bounce: float = sin(run_phase * 2.0) * 2.5 * s if grounded and not is_sliding else 0.0
	for i: int in package_count:
		var row: int = i / 2
		var col: int = i % 2
		var lag_factor: float = 0.0 if reduce_motion else 0.6 + float(row) * 0.35
		var offset_x: float = (float(col) - 0.5) * 34.0 * s + _package_lag_x * s * lag_factor
		var lag_y: float = (-_squash * 3.0 + _stretch * 2.0) * s * lag_factor
		var box_base: Vector2 = top_center + Vector2(offset_x, -float(row) * 25.0 * s + bounce + lag_y)
		_draw_box(box_base, 32.0 * s, 27.0 * s, _shade(GameConfig.COL_BROWN))


func _gate_z() -> float:
	if state != State.RUNNING and state != State.CRASHED:
		return -1.0
	var boundary_m: float = float(last_map_segment + 1) * GameConfig.MAP_LENGTH_METERS
	var gate_z: float = boundary_m - distance_m
	if gate_z < 0.0 or gate_z > GameConfig.SPAWN_DISTANCE:
		return -1.0
	return gate_z


func _gate_draw_entry() -> Dictionary:
	var gate_z: float = _gate_z()
	if gate_z < 0.0:
		return {}
	return {"z": gate_z, "kind": "gate", "data": {}}


func _draw_gate(size: Vector2) -> void:
	var gate_z: float = _gate_z()
	if gate_z < 0.0:
		return
	var y: float = _ground_y(gate_z, size)
	var x_left: float = _lane_offset_x(gate_z, -0.98, size)
	var x_right: float = _lane_offset_x(gate_z, 0.98, size)
	var s: float = _width_scale(size) * _scale_for_z(gate_z)
	var top_y: float = y - 176.0 * s
	var view_distance_now: float = _effective_view()
	var gate_fade: float = clampf((view_distance_now + 4.0 - gate_z) / 16.0, 0.25, 1.0)
	var post_color: Color = _shade(GameConfig.COL_TEAL_DARK)
	post_color.a *= gate_fade
	draw_line(Vector2(x_left, y), Vector2(x_left, top_y), post_color, maxf(2.0, 10.0 * s))
	draw_line(Vector2(x_right, y), Vector2(x_right, top_y), post_color, maxf(2.0, 10.0 * s))
	var gate_map: Dictionary = GameConfig.map_data(pending_next_map if pending_next_map >= 0 else current_map_index)
	var banner := Rect2(x_left, top_y, x_right - x_left, 36.0 * s)
	var banner_color: Color = _shade(gate_map.get("accent", GameConfig.COL_TEAL) as Color)
	banner_color.a *= gate_fade
	draw_rect(banner, banner_color)
	var trim_color: Color = GameConfig.COL_GOLD_LIGHT
	trim_color.a *= gate_fade
	draw_line(banner.position, banner.position + Vector2(banner.size.x, 0.0), trim_color, maxf(2.0, 5.0 * s))
	draw_line(banner.position + Vector2(0.0, banner.size.y), banner.position + banner.size, trim_color, maxf(2.0, 5.0 * s))
	var gate_font_size: int = maxi(8, int(20.0 * s))
	var gate_baseline_y: float = banner.position.y + banner.size.y * 0.5 + float(gate_font_size) * 0.36
	var gate_text: String = String(gate_map.get("name", ""))
	draw_string(FONT_GATE, Vector2(banner.position.x, gate_baseline_y + 1.0), gate_text, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, gate_font_size, Color(0.04, 0.13, 0.16, 0.85 * gate_fade))
	var gate_text_color: Color = GameConfig.COL_CREAM
	gate_text_color.a *= gate_fade
	draw_string(FONT_GATE, Vector2(banner.position.x, gate_baseline_y), gate_text, HORIZONTAL_ALIGNMENT_CENTER, banner.size.x, gate_font_size, gate_text_color)


func _spawn_throw_projectiles(count: int, side: int, house_z: float) -> void:
	var size: Vector2 = _view_size()
	var s: float = _width_scale(size)
	var start_pos: Vector2 = _player_screen_pos() + Vector2(0.0, -150.0 * s)
	var target_pos: Vector2 = Vector2(_lane_offset_x(house_z, float(side) * 1.30, size), _ground_y(house_z, size) - 70.0 * s)
	for i: int in count:
		var jitter: Vector2 = Vector2(fx_rng.randf_range(-12.0, 12.0) * s, fx_rng.randf_range(-6.0, 6.0) * s)
		var start_j: Vector2 = start_pos + jitter
		var target_j: Vector2 = target_pos + jitter
		_throw_projectiles.append({
			"start": start_j,
			"ctrl": (start_j + target_j) * 0.5 + Vector2(0.0, -110.0 * s),
			"target": target_j,
			"pos": start_j,
			"t": -float(i) * 0.16,
		})


func _update_throws(delta: float) -> void:
	for i: int in range(_throw_projectiles.size() - 1, -1, -1):
		var projectile: Dictionary = _throw_projectiles[i]
		var progress: float = float(projectile.get("t", 0.0)) + delta / 0.5
		projectile["t"] = progress
		if progress >= 1.0:
			_throw_projectiles.remove_at(i)
			continue
		if progress > 0.0:
			var start_pos: Vector2 = projectile.get("start", Vector2.ZERO) as Vector2
			var ctrl_pos: Vector2 = projectile.get("ctrl", Vector2.ZERO) as Vector2
			var target_pos: Vector2 = projectile.get("target", Vector2.ZERO) as Vector2
			projectile["pos"] = start_pos.lerp(ctrl_pos, progress).lerp(ctrl_pos.lerp(target_pos, progress), progress)
		_throw_projectiles[i] = projectile


func _draw_particles() -> void:
	for particle_v: Variant in particles:
		var particle: Dictionary = particle_v as Dictionary
		var life_ratio: float = clampf(float(particle.get("life", 0.0)) / maxf(float(particle.get("max_life", 1.0)), 0.01), 0.0, 1.0)
		var color: Color = particle.get("color", GameConfig.COL_GOLD) as Color
		color.a = life_ratio
		draw_circle(particle.get("pos", Vector2.ZERO) as Vector2, float(particle.get("size", 4.0)), color)
	var throw_scale: float = _width_scale(_view_size())
	for projectile_v: Variant in _throw_projectiles:
		var projectile: Dictionary = projectile_v as Dictionary
		if float(projectile.get("t", 0.0)) < 0.0:
			continue
		var pos: Vector2 = projectile.get("pos", Vector2.ZERO) as Vector2
		_draw_box(pos + Vector2(0.0, 13.0 * throw_scale), 30.0 * throw_scale, 26.0 * throw_scale, _shade(GameConfig.COL_BROWN))


func _draw_weather_overlay(size: Vector2) -> void:
	if flash_left > 0.0 and not reduce_flash:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 1.0, 1.0, 0.30))
		if flash_left > 0.05:
			var bolt_seed: float = float(int(run_clock * 10.0))
			var bolt_hash: float = fposmod(sin(bolt_seed * 12.9898) * 43758.5453, 1.0)
			var bolt_x: float = size.x * (0.15 + 0.7 * bolt_hash)
			var bolt_horizon: float = _horizon_y(size)
			var bolt_points := PackedVector2Array()
			var bolt_segments: int = 6
			for bolt_i: int in bolt_segments + 1:
				var bolt_jitter: float = fposmod(sin(bolt_seed * 78.233 + float(bolt_i) * 37.7) * 12543.0, 1.0) * 36.0 - 18.0
				bolt_points.append(Vector2(bolt_x + bolt_jitter + float(bolt_i) * 7.0, bolt_horizon * float(bolt_i) / float(bolt_segments)))
			_draw_polyline(bolt_points, Color(1.0, 1.0, 1.0, 0.35), 7.0, false)
			_draw_polyline(bolt_points, Color(1.0, 1.0, 1.0, 0.95), 3.0, false)
	if state != State.RUNNING:
		return
	if not reduce_motion and (invincible_left > 0.0 or speed_mps > 13.0 or streak_count >= 10):
		var streak_alpha: float = 0.22 + 0.14 * clampf(speed_mps / GameConfig.MAX_SPEED, 0.0, 1.0)
		for i: int in 12:
			var left_side: bool = i % 2 == 0
			var frac_part: float = fmod(float(i) * 0.618, 1.0)
			var streak_x: float = size.x * (0.02 + frac_part * 0.10) if left_side else size.x * (0.98 - frac_part * 0.10)
			var streak_y: float = fmod(float(i * 173) + run_clock * 950.0, size.y + 80.0) - 40.0
			var streak_len: float = 36.0 + 64.0 * clampf(speed_mps / GameConfig.MAX_SPEED, 0.0, 1.0)
			draw_line(Vector2(streak_x, streak_y), Vector2(streak_x, streak_y + streak_len), Color(1.0, 1.0, 1.0, streak_alpha), 2.0)
	if current_weather_index == 0 and _weather_fade <= 0.02:
		return
	var line_color: Color = Color(0.85, 0.92, 1.0, lerpf(0.55, 0.70, _storm_fade) * _weather_fade)
	var motion_t: float = 0.0 if reduce_motion else run_clock
	if _storm_fade > 0.02:
		for i: int in 10:
			var leaf_x: float = fmod(float(i * 211) + motion_t * 320.0, size.x + 40.0) - 20.0
			var leaf_y: float = fmod(float(i * 149) + motion_t * 140.0, size.y + 40.0) - 20.0
			_draw_ellipse(Vector2(leaf_x, leaf_y), Vector2(7.0, 3.0), Color(0.45, 0.62, 0.30, 0.70 * _weather_fade * _storm_fade))
	var slant: float = lerpf(-8.0, -18.0, _storm_fade)
	for i: int in 64:
		var speed_px: float = 620.0 + float(i % 5) * 90.0
		var x: float = fmod(float(i * 131) + motion_t * lerpf(60.0, 240.0, _storm_fade), size.x + 80.0) - 40.0
		var y: float = fmod(float(i * 197) + motion_t * speed_px, size.y + 40.0) - 20.0
		draw_line(Vector2(x, y), Vector2(x + slant, y + 22.0), line_color, 2.0)


func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	# Scale a unit circle through the canvas transform instead of building
	# a PackedVector2Array of points on every call (called many times a frame).
	draw_set_transform(center, 0.0, radii)
	draw_circle(Vector2.ZERO, 1.0, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_circle_outline(center: Vector2, radius: float, color: Color, width: float) -> void:
	draw_arc(center, radius, 0.0, TAU, 48, color, width, true)


func _draw_polyline(points: PackedVector2Array, color: Color, width: float, closed: bool) -> void:
	if points.size() < 2:
		return
	var limit: int = points.size() if closed else points.size() - 1
	for i: int in limit:
		var a: Vector2 = points[i]
		var b: Vector2 = points[(i + 1) % points.size()]
		draw_line(a, b, color, width)


func _draw_diamond(center: Vector2, radius: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(0.0, -radius),
		center + Vector2(radius, 0.0),
		center + Vector2(0.0, radius),
		center + Vector2(-radius, 0.0),
	]), color)
