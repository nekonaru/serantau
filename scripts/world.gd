class_name GameWorld
extends Node2D

signal delivery_made(amount: int, package_count: int)
signal food_collected(food_id: String)
signal bonus_money(amount: int)
signal powerup_collected(kind: String)
signal feedback(kind: String)
signal crashed
signal run_finished(stats: Dictionary)

enum State { IDLE, RUNNING, PAUSED, CRASHED }
enum ObstacleType { LOW, HIGH, FULL }
enum PowerKind { OJEK, SHIELD, MAGNET }

const POWER_NAMES: Array[String] = ["Ojek Tumpangan", "Jas Hujan", "Magnet Paket"]

var state: int = State.IDLE
var distance_m: float = 0.0
var scroll_distance_total: float = 0.0
var speed_mps: float = GameConfig.START_SPEED
var money_run: int = 0
var package_count: int = 0
var shield_active: bool = false
var invincible_left: float = 0.0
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
var house_side: int = 0
var house_zone_ready: bool = false
var reduce_flash: bool = false
var tutorial_enabled: bool = true

var obstacles: Array[Dictionary] = []
var packages: Array[Dictionary] = []
var powerups: Array[Dictionary] = []
var houses: Array[Dictionary] = []
var props: Array[Dictionary] = []
var particles: Array[Dictionary] = []

var rng := RandomNumberGenerator.new()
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
var run_phase: float = 0.0
var crash_left: float = 0.0
var crash_speed: float = 0.0
var crash_emitted: bool = false
var shake_left: float = 0.0
var shake_power: float = 0.0

var next_obstacle_at: float = 40.0
var next_package_at: float = 18.0
var next_house_at: float = 85.0
var next_powerup_at: float = 260.0
var next_prop_at: float = 0.0
var next_special_at: float = 150.0
var safe_until_m: float = GameConfig.SAFE_START_METERS
var last_map_segment: int = 0
var last_time_segment: int = 0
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

var touch_active: bool = false
var touch_start: Vector2 = Vector2.ZERO
var paused_from_state: int = State.RUNNING
var _paused_drawn: bool = false
var _paused_size: Vector2 = Vector2.ZERO
var _draw_entries: Array[Dictionary] = []


func _ready() -> void:
	rng.randomize()
	set_idle_mode()


func set_cosmetics(uniform: Color, bag: Color, cap: Color) -> void:
	uniform_color = uniform
	bag_color = bag
	cap_color = cap
	queue_redraw()


func set_reduce_flash(enabled: bool) -> void:
	reduce_flash = enabled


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
	hint_text = ""
	banner_text = ""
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
	magnet_left = 0.0
	player_lane = 0
	player_lane_pos = 0.0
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
	current_map_index = _random_start_map()
	current_time_index = 0
	current_weather_index = 0
	run_clock = 0.0
	deliveries_made = 0
	packages_delivered = 0
	crash_left = 0.0
	crash_speed = 0.0
	crash_emitted = false
	shake_left = 0.0
	next_obstacle_at = GameConfig.SAFE_START_METERS
	next_package_at = 18.0
	next_house_at = 85.0
	next_powerup_at = 260.0
	next_special_at = 150.0
	safe_until_m = GameConfig.SAFE_START_METERS
	last_map_segment = 0
	last_time_segment = 0
	special_spawned_this_segment = false
	weather_left = 60.0
	weather_warning_left = 0.0
	pending_weather = 0
	lightning_left = 3.0
	flash_left = 0.0
	hint_moved_lane = false
	hint_jumped = false
	hint_slid = false
	house_side = 0
	house_zone_ready = false
	_show_banner("Lari! Ambil paket, antar ke rumah.", 2.2)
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
	return int(floor(distance_m)) + money_run / 100


func get_hud_state() -> Dictionary:
	var house: Dictionary = _active_house()
	var side: int = 0
	var zone: bool = false
	if not house.is_empty():
		side = int(house.get("side", 0))
		zone = float(house.get("z", 999.0)) <= GameConfig.HOUSE_ZONE_METERS
	var map: Dictionary = GameConfig.map_data(current_map_index)
	return {
		"distance": int(floor(distance_m)),
		"money_run": money_run,
		"score": get_score(),
		"packages": package_count,
		"speed": speed_mps,
		"map_name": String(map.get("name", "")),
		"time_name": GameConfig.TIME_NAMES[current_time_index],
		"weather_name": GameConfig.WEATHER_NAMES[current_weather_index],
		"shield": shield_active,
		"invincible_left": invincible_left,
		"magnet_left": magnet_left,
		"house_side": side,
		"house_zone": zone,
		"hint": hint_text,
		"banner": banner_text if banner_left > 0.0 else "",
		"banner_alpha": clampf(banner_left, 0.0, 1.0),
		"state": state,
	}


func _clear_objects() -> void:
	obstacles.clear()
	packages.clear()
	powerups.clear()
	houses.clear()
	props.clear()
	particles.clear()


func _random_start_map() -> int:
	return rng.randi_range(0, GameConfig.map_count() - 1)


func _show_banner(text: String, duration: float) -> void:
	banner_text = text
	banner_left = duration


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
		run_phase += delta * 7.0
	elif state == State.RUNNING:
		var base_speed: float = GameConfig.speed_for_distance(distance_m)
		speed_mps = minf(base_speed * (1.25 if invincible_left > 0.0 else 1.0), GameConfig.MAX_SPEED)
		move_speed = speed_mps
		run_clock += delta
		run_phase += delta * (6.0 + speed_mps * 0.55) if grounded and not is_sliding else delta * 2.0
	elif state == State.CRASHED:
		crash_speed = maxf(crash_speed - delta * 26.0, 0.0)
		move_speed = crash_speed
		crash_left -= delta
		if crash_left <= 0.0 and not crash_emitted:
			crash_emitted = true
			run_finished.emit(get_run_stats())

	if move_speed > 0.0:
		var travelled: float = move_speed * delta
		scroll_distance_total += travelled
		if state == State.RUNNING:
			distance_m += travelled
		_move_objects(move_speed, delta)

	if state == State.RUNNING:
		_update_lane(delta)
		_update_jump(delta)
		_update_spawning()
		_update_map_time_weather(delta)
		_update_hints()

	_update_house_hud()
	_update_particles(delta)


func get_run_stats() -> Dictionary:
	return {
		"distance": int(floor(distance_m)),
		"money_run": money_run,
		"score": get_score(),
		"deliveries": deliveries_made,
		"packages_delivered": packages_delivered,
		"carried": package_count,
	}


func _update_timers(delta: float) -> void:
	invincible_left = maxf(invincible_left - delta, 0.0)
	magnet_left = maxf(magnet_left - delta, 0.0)
	jump_buffer_left = maxf(jump_buffer_left - delta, 0.0)
	slide_left = maxf(slide_left - delta, 0.0)
	is_sliding = slide_left > 0.0 and grounded
	banner_left = maxf(banner_left - delta, 0.0)
	shake_left = maxf(shake_left - delta, 0.0)
	flash_left = maxf(flash_left - delta, 0.0)


func _update_lane(delta: float) -> void:
	if lane_timer >= lane_duration:
		return
	lane_timer += delta
	var t: float = clampf(lane_timer / maxf(lane_duration, 0.01), 0.0, 1.0)
	var eased: float = t * t * (3.0 - 2.0 * t)
	player_lane_pos = lerpf(lane_from_pos, lane_to_pos, eased)
	if t >= 1.0:
		player_lane_pos = lane_to_pos
		if pending_lane != 999 and pending_lane != player_lane:
			var next_lane: int = pending_lane
			pending_lane = 999
			_start_lane_change(next_lane)
		else:
			pending_lane = 999


func _update_jump(delta: float) -> void:
	if grounded:
		jump_height = 0.0
		return
	vertical_velocity -= GameConfig.GRAVITY * delta
	jump_height += vertical_velocity * delta
	if jump_height <= 0.0:
		jump_height = 0.0
		grounded = true
		vertical_velocity = 0.0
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
		houses[i] = house

	for i: int in range(obstacles.size() - 1, -1, -1):
		var obstacle: Dictionary = obstacles[i]
		var old_z: float = float(obstacle.get("z", 0.0))
		var new_z: float = old_z - travelled
		obstacle["z"] = new_z
		if new_z < -5.0:
			obstacles.remove_at(i)
			continue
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
		if bool(package.get("flying", false)):
			package["lane_pos"] = lerpf(float(package.get("lane_pos", float(package.get("lane", 0)))), player_lane_pos, clampf(delta * 7.0, 0.0, 1.0))
		if new_z < -4.0:
			packages.remove_at(i)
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
		if old_z > 1.1 and new_z <= 1.1 and not bool(powerup.get("taken", false)) and state == State.RUNNING:
			if absf(float(powerup.get("lane", 0)) - player_lane_pos) < 0.52:
				powerup["taken"] = true
				_collect_powerup(int(powerup.get("kind", 0)))
				powerups.remove_at(i)
				continue
		powerups[i] = powerup


func _update_spawning() -> void:
	while scroll_distance_total >= next_prop_at:
		_spawn_prop()
		next_prop_at = scroll_distance_total + rng.randf_range(14.0, 26.0)

	if distance_m >= next_obstacle_at:
		if distance_m < safe_until_m:
			next_obstacle_at = safe_until_m
		else:
			_spawn_obstacle_pattern()
			var gap: float = maxf(15.0, speed_mps * rng.randf_range(1.15, 1.55))
			next_obstacle_at = distance_m + gap

	if distance_m >= next_package_at:
		_spawn_package_group()
		next_package_at = distance_m + rng.randf_range(22.0, 34.0)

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
		next_powerup_at = distance_m + rng.randf_range(620.0, 950.0)


func _spawn_prop() -> void:
	var side: int = -1 if rng.randf() < 0.5 else 1
	var kind: String = "tree"
	var roll: float = rng.randf()
	if roll < 0.34:
		kind = "tree"
	elif roll < 0.54:
		kind = "bush"
	elif roll < 0.74:
		kind = "lamp"
	elif roll < 0.88:
		kind = "shop"
	elif current_time_index == 0:
		kind = "kid"
	props.append({"z": GameConfig.SPAWN_DISTANCE, "side": side, "kind": kind})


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
		if int(obstacle.get("lane", 99)) == lane and int(obstacle.get("type", -1)) == ObstacleType.FULL:
			if absf(float(obstacle.get("z", 0.0)) - adjusted) < 7.0:
				adjusted += 8.0
	return adjusted


func _spawn_obstacle_pattern() -> void:
	var pool: Array = _pattern_pool()
	if pool.is_empty():
		return
	var pattern: Array = _resolve_house_pattern_conflict(pool[rng.randi_range(0, pool.size() - 1)] as Array)
	for lane: int in [-1, 0, 1]:
		var obstacle_type: int = int(pattern[lane + 1])
		if obstacle_type < 0:
			continue
		obstacles.append({
			"z": GameConfig.SPAWN_DISTANCE,
			"lane": lane,
			"type": obstacle_type,
			"passed": false,
			"broken": false,
		})


func _pattern_pool() -> Array:
	var low: int = ObstacleType.LOW
	var high: int = ObstacleType.HIGH
	var full: int = ObstacleType.FULL
	var free: int = -1
	if distance_m < 250.0:
		return [
			[low, free, free],
			[free, high, free],
			[free, free, full],
			[free, low, free],
		]
	if distance_m < 800.0:
		return [
			[low, high, free],
			[full, low, free],
			[high, full, free],
			[free, full, high],
			[low, free, high],
		]
	return [
		[low, high, full],
		[full, low, high],
		[high, full, low],
		[low, free, full],
		[full, high, free],
	]


func _spawn_package_group() -> void:
	var lane: int = rng.randi_range(-1, 1)
	var start_z: float = _avoid_full_barriers(lane, GameConfig.SPAWN_DISTANCE)
	for i: int in 4:
		packages.append({
			"z": start_z + float(i) * 1.6,
			"lane": lane,
			"lane_pos": float(lane),
			"special": false,
			"taken": false,
			"flying": false,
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
	houses.append({
		"z": GameConfig.SPAWN_DISTANCE,
		"side": side,
		"active": true,
		"delivered": false,
		"missed": false,
	})
	_show_banner("Rumah di " + ("kiri" if side < 0 else "kanan") + "!", 1.8)
	return true


func _spawn_powerup() -> void:
	var kind: int = rng.randi_range(0, 2)
	powerups.append({
		"z": GameConfig.SPAWN_DISTANCE,
		"lane": rng.randi_range(-1, 1),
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
	var lane: int = int(obstacle.get("lane", 0))
	if absf(float(lane) - player_lane_pos) >= 0.42:
		return
	var obstacle_type: int = int(obstacle.get("type", ObstacleType.LOW))
	var cleared: bool = false
	if obstacle_type == ObstacleType.LOW and jump_height > 0.55:
		cleared = true
	if obstacle_type == ObstacleType.HIGH and is_sliding and jump_height < 0.30:
		cleared = true
	if invincible_left > 0.0:
		cleared = true
		obstacle["broken"] = true
		_spawn_burst(_screen_pos_for(lane, float(obstacle.get("z", 0.0))), GameConfig.COL_GOLD, 10, 190.0, 0.45, 5.0, 260.0)
	if cleared:
		return
	_hit_obstacle(obstacle)


func _hit_obstacle(obstacle: Dictionary) -> void:
	if state != State.RUNNING:
		return
	if shield_active:
		shield_active = false
		invincible_left = maxf(invincible_left, GameConfig.SHIELD_INVINCIBLE_DURATION)
		obstacle["broken"] = true
		shake_left = 0.25
		shake_power = 7.0
		_show_banner("Jas hujan menahan tabrakan!", 1.6)
		_spawn_burst(_player_screen_pos() + Vector2(0.0, -70.0), GameConfig.COL_BLUE, 14, 220.0, 0.50, 5.0, 300.0)
		feedback.emit("shield")
		return
	state = State.CRASHED
	crash_left = 0.9
	crash_speed = speed_mps
	shake_left = 0.35
	shake_power = 10.0
	_spawn_burst(_player_screen_pos() + Vector2(0.0, -70.0), GameConfig.COL_RED, 18, 260.0, 0.60, 6.0, 340.0)
	feedback.emit("crash")
	crashed.emit()


func _try_collect_package(package: Dictionary, _index: int) -> void:
	var lane_diff: float = absf(float(package.get("lane_pos", float(package.get("lane", 0)))) - player_lane_pos)
	if lane_diff >= 0.52 and magnet_left <= 0.0:
		return
	package["taken"] = true
	var special: bool = bool(package.get("special", false))
	var map: Dictionary = GameConfig.map_data(current_map_index)
	if special:
		var food_id: String = String(map.get("id", "map")) + "_food"
		food_collected.emit(food_id)
		_show_banner("Oleh-oleh: " + String(map.get("special_name", "")), 2.0)
	if package_count < GameConfig.MAX_PACKAGES:
		package_count += 1
		feedback.emit("pickup")
	elif special:
		feedback.emit("unlock")


func _collect_powerup(kind: int) -> void:
	var kind_name: String = POWER_NAMES[clampi(kind, 0, 2)]
	if kind == PowerKind.OJEK:
		invincible_left = GameConfig.INVINCIBLE_DURATION
	elif kind == PowerKind.SHIELD:
		if shield_active:
			money_run += 1000
			bonus_money.emit(1000)
		else:
			shield_active = true
	elif kind == PowerKind.MAGNET:
		magnet_left = GameConfig.MAGNET_DURATION
	_show_banner(kind_name + "!", 1.6)
	powerup_collected.emit(kind_name.to_lower())
	feedback.emit("powerup")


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
	feedback.emit("lane")


func try_jump() -> void:
	if state != State.RUNNING:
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
	vertical_velocity = GameConfig.JUMP_VELOCITY
	jump_height = 0.02
	feedback.emit("jump")


func try_slide() -> void:
	if state != State.RUNNING:
		return
	hint_slid = true
	if not grounded:
		vertical_velocity = -maxf(absf(vertical_velocity), 17.0)
		slide_after_land = true
		feedback.emit("slide")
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
	if dir != side or player_lane != side:
		return false
	if z > GameConfig.HOUSE_ZONE_METERS:
		_show_banner("Tunggu rumah lebih dekat.", 1.2)
		return false
	var amount: int = GameConfig.delivery_money(package_count, current_time_index, current_weather_index)
	money_run += amount
	deliveries_made += 1
	packages_delivered += package_count
	var delivered_count: int = package_count
	package_count = 0
	house["delivered"] = true
	house["active"] = false
	for i: int in houses.size():
		var candidate: Dictionary = houses[i]
		if int(candidate.get("side", 0)) == side and absf(float(candidate.get("z", 0.0)) - z) < 0.01:
			houses[i] = house
	next_house_at = distance_m + rng.randf_range(100.0, 150.0)
	_show_banner("Paket terantar +" + GameConfig.format_rupiah(amount), 2.0)
	_spawn_burst(_screen_pos_for(side * 2, z) + Vector2(0.0, -60.0), GameConfig.COL_GOLD_LIGHT, 16, 180.0, 0.55, 5.0, 120.0)
	delivery_made.emit(amount, delivered_count)
	return true


func _update_map_time_weather(delta: float) -> void:
	var segment: int = int(distance_m / GameConfig.MAP_LENGTH_METERS)
	if segment > last_map_segment:
		last_map_segment = segment
		var next_map: int = current_map_index
		while next_map == current_map_index and GameConfig.map_count() > 1:
			next_map = rng.randi_range(0, GameConfig.map_count() - 1)
		current_map_index = next_map
		safe_until_m = distance_m + GameConfig.MAP_SAFE_METERS
		next_special_at = distance_m + 130.0
		special_spawned_this_segment = false
		# Obstacles already in flight would arrive inside the safe window.
		# Drop passed ones and push the rest back by the safe distance so
		# the first obstacle after the gate arrives at least 45 m later.
		for i: int in range(obstacles.size() - 1, -1, -1):
			var obstacle: Dictionary = obstacles[i]
			if float(obstacle.get("z", 0.0)) < 0.0:
				obstacles.remove_at(i)
			else:
				obstacle["z"] = float(obstacle.get("z", 0.0)) + GameConfig.MAP_SAFE_METERS
				obstacles[i] = obstacle
		var map: Dictionary = GameConfig.map_data(current_map_index)
		_show_banner("Selamat datang di " + String(map.get("name", "")), 2.4)

	var time_segment: int = int(distance_m / GameConfig.TIME_LENGTH_METERS)
	if time_segment > last_time_segment:
		last_time_segment = time_segment
		current_time_index = (current_time_index + 1) % GameConfig.TIME_NAMES.size()
		_show_banner(GameConfig.TIME_NAMES[current_time_index] + " hari", 1.6)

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
			_show_banner(GameConfig.WEATHER_NAMES[current_weather_index], 1.8)
			feedback.emit("weather")
		return

	weather_left -= delta
	if weather_left <= 0.0:
		pending_weather = _next_weather()
		weather_warning_left = 3.0
		_show_banner(GameConfig.WEATHER_NAMES[pending_weather] + " akan tiba!", 2.2)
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

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.index == 0:
			if touch.pressed:
				touch_active = true
				touch_start = touch.position
			elif touch_active:
				touch_active = false
				_apply_swipe(touch.position - touch_start)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == 0 and touch_active:
			var drag_delta: Vector2 = drag.position - touch_start
			if drag_delta.length() >= 52.0:
				touch_active = false
				_apply_swipe(drag_delta)
	# Mouse events are intentionally not used for gameplay swipes. Android
	# touch generates emulated mouse events, so handling both would apply
	# every swipe twice. Desktop play uses the keyboard actions above.


func _is_action(event: InputEvent, action: String) -> bool:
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


func _ground_y(z: float, size: Vector2) -> float:
	var t: float = clampf(1.0 - z / GameConfig.VIEW_DISTANCE, 0.0, 1.0)
	var eased: float = pow(t, 1.45)
	return lerpf(_horizon_y(size), size.y * 0.90, eased)


func _perspective_t(z: float) -> float:
	var t: float = clampf(1.0 - z / GameConfig.VIEW_DISTANCE, 0.0, 1.0)
	return pow(t, 0.80)


func _road_half_width(z: float, size: Vector2) -> float:
	return lerpf(size.x * 0.055, size.x * 0.42, _perspective_t(z))


func _lane_offset_x(z: float, offset_fraction: float, size: Vector2) -> float:
	return size.x * 0.5 + offset_fraction * _road_half_width(z, size)


func _scale_for_z(z: float) -> float:
	var t: float = clampf(1.0 - z / GameConfig.VIEW_DISTANCE, 0.0, 1.0)
	return lerpf(0.16, 1.0, pow(t, 0.75))


func _effective_view() -> float:
	return GameConfig.NIGHT_VIEW_DISTANCE if current_time_index == 3 else GameConfig.VIEW_DISTANCE


func _width_scale(size: Vector2) -> float:
	return size.x / 720.0


func _jump_px() -> float:
	return jump_height * 68.0 * _width_scale(_view_size())


func _shade(color: Color) -> Color:
	var result: Color = color
	match current_time_index:
		0:
			result = result.lerp(Color(1.0, 0.90, 0.76, 1.0), 0.12)
		2:
			result = result.lerp(Color(1.0, 0.55, 0.25, 1.0), 0.22)
		3:
			result = Color(result.r * 0.42, result.g * 0.52, result.b * 0.70, result.a)
	if current_weather_index == 1:
		result = result.lerp(Color(0.55, 0.62, 0.70, result.a), 0.20)
	elif current_weather_index == 2:
		result = Color(result.r * 0.78, result.g * 0.82, result.b * 0.88, result.a)
	return result


func _spawn_burst(pos: Vector2, color: Color, count: int, speed_px: float, life: float, size_px: float, gravity: float) -> void:
	for i: int in count:
		var angle: float = rng.randf_range(0.0, TAU)
		var velocity: Vector2 = Vector2(cos(angle), sin(angle)) * speed_px * rng.randf_range(0.35, 1.0)
		particles.append({
			"pos": pos,
			"vel": velocity,
			"life": life * rng.randf_range(0.6, 1.15),
			"max_life": life,
			"color": color,
			"size": size_px * rng.randf_range(0.6, 1.4),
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
	obstacles.append({"z": z, "lane": lane, "type": obstacle_type, "passed": false, "broken": false})


func debug_spawn_house(side: int, z: float) -> void:
	houses.append({"z": z, "side": side, "active": true, "delivered": false, "missed": false})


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
	_draw_player(size)
	_draw_gate(size)
	_draw_particles()
	_draw_weather_overlay(size)


func _sky_colors() -> Array:
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var top: Color = map.get("sky_top", Color(0.45, 0.72, 0.90, 1.0)) as Color
	var bottom: Color = map.get("sky_bottom", Color(0.85, 0.94, 0.97, 1.0)) as Color
	match current_time_index:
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


func _draw_sky(size: Vector2, horizon: float) -> void:
	var colors: Array = _sky_colors()
	var top: Color = colors[0] as Color
	var bottom: Color = colors[1] as Color
	var bands: int = 10
	for i: int in bands:
		var y0: float = horizon * float(i) / float(bands)
		var y1: float = horizon * float(i + 1) / float(bands)
		var color: Color = top.lerp(bottom, float(i) / float(bands - 1))
		draw_rect(Rect2(0.0, y0, size.x, y1 - y0 + 1.0), color)

	var sun_x: float = size.x * 0.78
	var sun_y: float = horizon * 0.45
	var sun_r: float = size.x * 0.055
	if current_time_index == 0:
		sun_x = size.x * 0.24
		sun_y = horizon * 0.72
		draw_circle(Vector2(sun_x, sun_y), sun_r * 1.25, Color(1.0, 0.82, 0.45, 0.35))
		draw_circle(Vector2(sun_x, sun_y), sun_r, Color(1.0, 0.85, 0.45, 1.0))
	elif current_time_index == 1:
		draw_circle(Vector2(sun_x, sun_y), sun_r * 1.35, Color(1.0, 0.92, 0.55, 0.35))
		draw_circle(Vector2(sun_x, sun_y), sun_r, Color(1.0, 0.92, 0.55, 1.0))
	elif current_time_index == 2:
		sun_x = size.x * 0.72
		sun_y = horizon * 0.82
		draw_circle(Vector2(sun_x, sun_y), sun_r * 1.5, Color(1.0, 0.55, 0.25, 0.30))
		draw_circle(Vector2(sun_x, sun_y), sun_r * 1.15, Color(1.0, 0.62, 0.28, 1.0))
	else:
		draw_circle(Vector2(sun_x, sun_y), sun_r, Color(0.95, 0.95, 0.88, 1.0))
		draw_circle(Vector2(sun_x + sun_r * 0.45, sun_y - sun_r * 0.18), sun_r * 0.82, top)

	var cloud_color: Color = Color(1.0, 1.0, 1.0, 0.75 if current_time_index != 3 else 0.25)
	for i: int in 5:
		var speed_factor: float = 1.5 + float(i % 3)
		var x: float = fmod(float(i) * 173.0 + scroll_distance_total * speed_factor, size.x + 220.0) - 110.0
		var y: float = 42.0 + float(i) * 30.0
		var w: float = 70.0 + float((i * 37) % 50)
		_draw_ellipse(Vector2(x, y), Vector2(w, w * 0.32), cloud_color)
		_draw_ellipse(Vector2(x + w * 0.35, y - w * 0.14), Vector2(w * 0.55, w * 0.30), cloud_color)


func _draw_landmark(size: Vector2, horizon: float) -> void:
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var map_id: String = String(map.get("id", ""))
	var silhouette: Color = _shade((map.get("accent", GameConfig.COL_TEAL) as Color).darkened(0.45))
	silhouette.a = 0.88
	if map_id == "jakarta":
		var rng2 := RandomNumberGenerator.new()
		rng2.seed = 77
		for i: int in 14:
			var bw: float = size.x * rng2.randf_range(0.035, 0.075)
			var bh: float = size.x * rng2.randf_range(0.035, 0.115)
			var x: float = size.x * float(i) / 14.0
			draw_rect(Rect2(x, horizon - bh, bw, bh), silhouette)
		var monas_x: float = size.x * 0.66
		var monas_top: float = horizon - size.x * 0.24
		draw_colored_polygon(PackedVector2Array([
			Vector2(monas_x - size.x * 0.018, horizon),
			Vector2(monas_x + size.x * 0.018, horizon),
			Vector2(monas_x + size.x * 0.005, monas_top + size.x * 0.045),
			Vector2(monas_x - size.x * 0.005, monas_top + size.x * 0.045),
		]), silhouette)
		draw_circle(Vector2(monas_x, monas_top + size.x * 0.018), size.x * 0.016, GameConfig.COL_GOLD_LIGHT)
	else:
		var hill_color: Color = _shade(Color(0.30, 0.62, 0.38, 1.0))
		hill_color.a = 0.90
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


func _draw_ground_and_road(size: Vector2, horizon: float) -> void:
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var ground: Color = _shade(map.get("ground", GameConfig.COL_GREEN) as Color)
	draw_rect(Rect2(0.0, horizon, size.x, size.y - horizon + 2.0), ground)

	var center: float = size.x * 0.5
	var top_half: float = _road_half_width(GameConfig.VIEW_DISTANCE, size)
	var bottom_half: float = _road_half_width(0.0, size)
	var road_color: Color = _shade(map.get("road", Color(0.32, 0.34, 0.38, 1.0)) as Color)
	draw_polygon_outline(PackedVector2Array([
		Vector2(center - top_half, horizon),
		Vector2(center + top_half, horizon),
		Vector2(center + bottom_half, size.y + 4.0),
		Vector2(center - bottom_half, size.y + 4.0),
	]), road_color, Color(0.0, 0.0, 0.0, 0.0))

	var house: Dictionary = _active_house()
	if not house.is_empty():
		var side: int = int(house.get("side", 0))
		var pulse: float = 0.16 + 0.06 * sin(run_clock * 6.0)
		var highlight: Color = Color(1.0, 0.82, 0.30, pulse)
		var z_top: float = clampf(float(house.get("z", GameConfig.VIEW_DISTANCE)), 0.0, GameConfig.VIEW_DISTANCE)
		var points := PackedVector2Array([
			Vector2(_lane_offset_x(z_top, float(side) * 0.64 - 0.20, size), _ground_y(z_top, size)),
			Vector2(_lane_offset_x(z_top, float(side) * 0.64 + 0.20, size), _ground_y(z_top, size)),
			Vector2(_lane_offset_x(0.0, float(side) * 0.64 + 0.20, size), size.y * 0.90),
			Vector2(_lane_offset_x(0.0, float(side) * 0.64 - 0.20, size), size.y * 0.90),
		])
		draw_colored_polygon(points, highlight)

	var edge_color: Color = Color(1.0, 0.95, 0.82, 0.9)
	if current_time_index == 3 or current_weather_index > 0:
		edge_color = Color(1.0, 0.90, 0.45, 1.0)
	draw_line(Vector2(center - top_half, horizon), Vector2(center - bottom_half, size.y), edge_color, 4.0)
	draw_line(Vector2(center + top_half, horizon), Vector2(center + bottom_half, size.y), edge_color, 4.0)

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
				var width: float = lerpf(1.5, 7.0, _perspective_t(z1))
				draw_line(p1, p2, dash_color, width)
			z += 4.0

	var fog_alpha: float = 0.0
	if current_time_index == 3:
		fog_alpha = 0.20
	if current_weather_index == 1:
		fog_alpha = maxf(fog_alpha, 0.16)
	elif current_weather_index == 2:
		fog_alpha = maxf(fog_alpha, 0.26)
	if fog_alpha > 0.0:
		draw_rect(Rect2(0.0, horizon - size.y * 0.055, size.x, size.y * 0.12), Color(0.92, 0.95, 1.0, fog_alpha))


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
	for package_v: Variant in packages:
		var package: Dictionary = package_v as Dictionary
		if _object_visible(float(package.get("z", 0.0)), view):
			entries.append({"z": float(package.get("z", 0.0)), "kind": "package", "data": package})
	for powerup_v: Variant in powerups:
		var powerup: Dictionary = powerup_v as Dictionary
		if _object_visible(float(powerup.get("z", 0.0)), view):
			entries.append({"z": float(powerup.get("z", 0.0)), "kind": "powerup", "data": powerup})
	for obstacle_v: Variant in obstacles:
		var obstacle: Dictionary = obstacle_v as Dictionary
		if bool(obstacle.get("broken", false)):
			continue
		if _object_visible(float(obstacle.get("z", 0.0)), view):
			entries.append({"z": float(obstacle.get("z", 0.0)), "kind": "obstacle", "data": obstacle})
	entries.sort_custom(Callable(self, "_draw_entry_before"))
	for entry: Dictionary in entries:
		var data: Dictionary = entry.get("data", {}) as Dictionary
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
			draw_line(Vector2(x, y), Vector2(x, y - 92.0 * s), _shade(GameConfig.COL_TEAL), 5.0 * s)
			draw_circle(Vector2(x, y - 98.0 * s), 9.0 * s, Color(1.0, 0.85, 0.40, 1.0))
			if current_time_index == 3:
				draw_circle(Vector2(x, y - 98.0 * s), 22.0 * s, Color(1.0, 0.85, 0.40, 0.20))
		"shop":
			var body: Color = _shade(Color(0.96, 0.88, 0.72, 1.0))
			draw_rect(Rect2(x - 38.0 * s, y - 62.0 * s, 76.0 * s, 62.0 * s), body)
			draw_colored_polygon(PackedVector2Array([
				Vector2(x - 46.0 * s, y - 62.0 * s),
				Vector2(x + 46.0 * s, y - 62.0 * s),
				Vector2(x + 34.0 * s, y - 84.0 * s),
				Vector2(x - 34.0 * s, y - 84.0 * s),
			]), _shade(GameConfig.COL_RED))
		"kid":
			_draw_mini_person(Vector2(x, y), s, Color(0.95, 0.75, 0.45, 1.0), GameConfig.COL_BLUE)
		_:
			draw_line(Vector2(x, y), Vector2(x, y - 52.0 * s), _shade(GameConfig.COL_BROWN_DARK), 8.0 * s)
			var leaf: Color = _shade(GameConfig.COL_GREEN)
			draw_circle(Vector2(x, y - 78.0 * s), 34.0 * s, leaf)
			draw_circle(Vector2(x - 24.0 * s, y - 58.0 * s), 24.0 * s, leaf.darkened(0.12))
			draw_circle(Vector2(x + 24.0 * s, y - 58.0 * s), 24.0 * s, leaf.darkened(0.06))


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
	var delivered: bool = bool(house.get("delivered", false))
	var wall: Color = _shade(Color(0.97, 0.90, 0.76, 1.0))
	var roof: Color = _shade(GameConfig.COL_RED.darkened(0.08))
	draw_rect(Rect2(x - 62.0 * s, y - 92.0 * s, 124.0 * s, 92.0 * s), wall)
	draw_colored_polygon(PackedVector2Array([
		Vector2(x - 76.0 * s, y - 92.0 * s),
		Vector2(x + 76.0 * s, y - 92.0 * s),
		Vector2(x, y - 142.0 * s),
	]), roof)
	draw_rect(Rect2(x - 14.0 * s, y - 58.0 * s, 28.0 * s, 58.0 * s), _shade(GameConfig.COL_BROWN_DARK))
	var window_color: Color = Color(1.0, 0.84, 0.42, 1.0) if current_time_index == 3 else _shade(Color(0.65, 0.85, 0.95, 1.0))
	draw_rect(Rect2(x - 46.0 * s, y - 74.0 * s, 24.0 * s, 24.0 * s), window_color)
	draw_rect(Rect2(x + 22.0 * s, y - 74.0 * s, 24.0 * s, 24.0 * s), window_color)
	if not delivered:
		var bounce: float = sin(run_clock * 5.0) * 5.0 * s
		var arrow_x: float = x - float(side) * 92.0 * s
		var arrow_y: float = y - 112.0 * s + bounce
		draw_line(Vector2(arrow_x, y), Vector2(arrow_x, arrow_y), _shade(GameConfig.COL_TEAL_DARK), 6.0 * s)
		var dir_sign: float = -float(side)
		draw_colored_polygon(PackedVector2Array([
			Vector2(arrow_x - dir_sign * 24.0 * s, arrow_y - 13.0 * s),
			Vector2(arrow_x + dir_sign * 22.0 * s, arrow_y),
			Vector2(arrow_x - dir_sign * 24.0 * s, arrow_y + 13.0 * s),
		]), GameConfig.COL_GOLD_LIGHT)


func _draw_package(package: Dictionary, size: Vector2) -> void:
	var z: float = float(package.get("z", 0.0))
	var lane_pos: float = float(package.get("lane_pos", float(package.get("lane", 0))))
	var base: Vector2 = Vector2(_lane_offset_x(z, lane_pos * 0.64, size), _ground_y(z, size))
	var bob: float = sin(run_clock * 4.0 + z) * 2.0 * _width_scale(size) * _scale_for_z(z)
	base.y += bob
	var s: float = _width_scale(size) * _scale_for_z(z)
	var special: bool = bool(package.get("special", false))
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var front: Color = _shade((map.get("special_color", GameConfig.COL_BROWN) as Color) if special else GameConfig.COL_BROWN)
	_draw_box(base, 46.0 * s, 42.0 * s, front)


func _outline_color() -> Color:
	if current_time_index == 3 or current_weather_index == 2:
		return Color(1.0, 0.90, 0.45, 1.0)
	return GameConfig.COL_INK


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
	_draw_polyline(rect_points, _outline_color(), maxf(2.0, w * 0.045), true)
	draw_line(base + Vector2(0.0, -h), base, front.darkened(0.35), maxf(2.0, w * 0.07))
	draw_line(base + Vector2(-w * 0.5, -h * 0.48), base + Vector2(w * 0.5, -h * 0.48), front.darkened(0.28), maxf(2.0, w * 0.06))


func _draw_powerup(powerup: Dictionary, size: Vector2) -> void:
	var z: float = float(powerup.get("z", 0.0))
	var lane: int = int(powerup.get("lane", 0))
	var base: Vector2 = Vector2(_lane_offset_x(z, float(lane) * 0.64, size), _ground_y(z, size))
	var s: float = _width_scale(size) * _scale_for_z(z)
	var bob: float = sin(run_clock * 4.5 + z * 0.7) * 6.0 * s
	var center: Vector2 = base + Vector2(0.0, -58.0 * s + bob)
	var kind: int = int(powerup.get("kind", 0))
	var color: Color = GameConfig.COL_GOLD_LIGHT
	if kind == PowerKind.SHIELD:
		color = Color(0.45, 0.80, 1.0, 1.0)
	elif kind == PowerKind.MAGNET:
		color = Color(0.95, 0.45, 0.35, 1.0)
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
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var accent: Color = _shade(map.get("accent", GameConfig.COL_RED) as Color)
	if obstacle_type == ObstacleType.LOW:
		_draw_ellipse(base + Vector2(0.0, 2.0 * s), Vector2(66.0 * s, 10.0 * s), Color(0.0, 0.0, 0.0, 0.18))
		_draw_box(base, 100.0 * s, 54.0 * s, accent)
		draw_line(base + Vector2(-48.0 * s, -18.0 * s), base + Vector2(48.0 * s, -40.0 * s), GameConfig.COL_CREAM, 7.0 * s)
	elif obstacle_type == ObstacleType.HIGH:
		var post_color: Color = _shade(GameConfig.COL_TEAL_DARK)
		draw_line(base + Vector2(-54.0 * s, 0.0), base + Vector2(-54.0 * s, -152.0 * s), post_color, 9.0 * s)
		draw_line(base + Vector2(54.0 * s, 0.0), base + Vector2(54.0 * s, -152.0 * s), post_color, 9.0 * s)
		var banner_rect := Rect2(base.x - 62.0 * s, base.y - 154.0 * s, 124.0 * s, 60.0 * s)
		draw_rect(banner_rect, _shade(GameConfig.COL_GOLD))
		_draw_polyline(PackedVector2Array([
			banner_rect.position,
			banner_rect.position + Vector2(banner_rect.size.x, 0.0),
			banner_rect.position + banner_rect.size,
			banner_rect.position + Vector2(0.0, banner_rect.size.y),
		]), _outline_color(), maxf(2.0, 4.0 * s), true)
		draw_rect(Rect2(banner_rect.position, Vector2(banner_rect.size.x, 12.0 * s)), _shade(GameConfig.COL_RED))
		draw_rect(Rect2(banner_rect.position + Vector2(0.0, banner_rect.size.y - 12.0 * s), Vector2(banner_rect.size.x, 12.0 * s)), _shade(GameConfig.COL_RED))
		var cx: float = base.x
		var cy: float = base.y - 124.0 * s
		draw_line(Vector2(cx, cy - 14.0 * s), Vector2(cx, cy + 5.0 * s), GameConfig.COL_TEAL_DARK, 7.0 * s)
		draw_circle(Vector2(cx, cy + 13.0 * s), 4.5 * s, GameConfig.COL_TEAL_DARK)
	else:
		_draw_ellipse(base + Vector2(0.0, 2.0 * s), Vector2(70.0 * s, 11.0 * s), Color(0.0, 0.0, 0.0, 0.20))
		var rect := Rect2(base.x - 54.0 * s, base.y - 158.0 * s, 108.0 * s, 158.0 * s)
		draw_rect(rect, _shade(Color(0.42, 0.44, 0.50, 1.0)))
		_draw_polyline(PackedVector2Array([
			rect.position,
			rect.position + Vector2(rect.size.x, 0.0),
			rect.position + rect.size,
			rect.position + Vector2(0.0, rect.size.y),
		]), _outline_color(), maxf(2.0, 4.0 * s), true)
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


func _draw_player(size: Vector2) -> void:
	var s: float = _width_scale(size)
	var ground_pos: Vector2 = _screen_pos_for(player_lane_pos, 0.0)
	var shake_offset: Vector2 = Vector2.ZERO
	if shake_left > 0.0:
		shake_offset = Vector2(sin(run_clock * 91.0) * shake_power, cos(run_clock * 83.0) * shake_power * 0.6) * s
	var feet: Vector2 = ground_pos + shake_offset
	feet.y -= _jump_px()
	var shadow_alpha: float = clampf(0.28 - jump_height * 0.08, 0.08, 0.28)
	_draw_ellipse(ground_pos + Vector2(0.0, 8.0 * s), Vector2(62.0 * s * (1.0 - jump_height * 0.12), 13.0 * s), Color(0.0, 0.0, 0.0, shadow_alpha))

	if current_time_index == 3:
		var lamp_points := PackedVector2Array([
			feet + Vector2(-18.0 * s, -118.0 * s),
			feet + Vector2(18.0 * s, -118.0 * s),
			feet + Vector2(150.0 * s, -420.0 * s),
			feet + Vector2(-150.0 * s, -420.0 * s),
		])
		draw_colored_polygon(lamp_points, Color(1.0, 0.88, 0.45, 0.10))

	if shield_active:
		draw_circle(feet + Vector2(0.0, -105.0 * s), 108.0 * s, Color(0.45, 0.80, 1.0, 0.13))
		_draw_circle_outline(feet + Vector2(0.0, -105.0 * s), 108.0 * s, Color(0.45, 0.80, 1.0, 0.75), 4.0 * s)

	if state == State.CRASHED:
		_draw_fallen_player(feet, s)
		return

	var skin: Color = _shade(Color(0.91, 0.71, 0.55, 1.0))
	var uniform: Color = _shade(uniform_color)
	var pants: Color = _shade(GameConfig.COL_TEAL_DARK)

	if is_sliding and grounded:
		var hip: Vector2 = feet + Vector2(0.0, -42.0 * s)
		draw_line(hip + Vector2(-12.0 * s, 0.0), feet + Vector2(-24.0 * s, -112.0 * s), pants, 15.0 * s)
		draw_line(hip + Vector2(14.0 * s, 0.0), feet + Vector2(22.0 * s, -118.0 * s), pants, 15.0 * s)
		draw_colored_polygon(PackedVector2Array([
			hip + Vector2(-28.0 * s, -6.0 * s),
			hip + Vector2(30.0 * s, -6.0 * s),
			hip + Vector2(22.0 * s, -72.0 * s),
			hip + Vector2(-20.0 * s, -72.0 * s),
		]), uniform)
		_draw_carried_packages(hip + Vector2(0.0, -44.0 * s), s)
		draw_circle(hip + Vector2(0.0, -92.0 * s), 24.0 * s, skin)
		_draw_cap(hip + Vector2(0.0, -104.0 * s), s)
		return

	var hip_y: float = feet.y - 82.0 * s
	var shoulder_y: float = feet.y - 154.0 * s
	var leg_swing: float = sin(run_phase) if grounded else 0.35
	var leg_lift: float = absf(cos(run_phase)) if grounded else 0.25
	var left_foot: Vector2 = Vector2(feet.x - 22.0 * s + leg_swing * 16.0 * s, feet.y - leg_lift * 14.0 * s)
	var right_foot: Vector2 = Vector2(feet.x + 24.0 * s - leg_swing * 16.0 * s, feet.y - (1.0 - leg_lift) * 12.0 * s)
	if not grounded:
		left_foot = feet + Vector2(-26.0 * s, -34.0 * s)
		right_foot = feet + Vector2(28.0 * s, -52.0 * s)
	_draw_leg(Vector2(feet.x - 14.0 * s, hip_y), left_foot, s, pants)
	_draw_leg(Vector2(feet.x + 16.0 * s, hip_y), right_foot, s, pants)

	var torso := PackedVector2Array([
		Vector2(feet.x - 36.0 * s, shoulder_y),
		Vector2(feet.x + 36.0 * s, shoulder_y),
		Vector2(feet.x + 28.0 * s, hip_y + 8.0 * s),
		Vector2(feet.x - 28.0 * s, hip_y + 8.0 * s),
	])
	draw_colored_polygon(torso, uniform)
	_draw_polyline(torso, GameConfig.COL_INK, 3.5 * s, true)

	var arm_swing: float = -leg_swing
	var left_hand: Vector2 = Vector2(feet.x - 54.0 * s, shoulder_y + 58.0 * s + arm_swing * 10.0 * s)
	var right_hand: Vector2 = Vector2(feet.x + 54.0 * s, shoulder_y + 58.0 * s - arm_swing * 10.0 * s)
	if not grounded:
		left_hand = Vector2(feet.x - 62.0 * s, shoulder_y + 30.0 * s)
		right_hand = Vector2(feet.x + 62.0 * s, shoulder_y + 30.0 * s)
	draw_line(Vector2(feet.x - 34.0 * s, shoulder_y + 8.0 * s), left_hand, uniform, 14.0 * s)
	draw_line(Vector2(feet.x + 34.0 * s, shoulder_y + 8.0 * s), right_hand, uniform, 14.0 * s)
	draw_circle(left_hand, 9.0 * s, skin)
	draw_circle(right_hand, 9.0 * s, skin)

	var bag_rect := Rect2(feet.x - 30.0 * s, shoulder_y + 22.0 * s, 60.0 * s, 62.0 * s)
	draw_rect(bag_rect, _shade(bag_color))
	draw_rect(Rect2(bag_rect.position, Vector2(bag_rect.size.x, 22.0 * s)), _shade(bag_color).darkened(0.18))
	draw_line(bag_rect.position + Vector2(0.0, 22.0 * s), bag_rect.position + Vector2(bag_rect.size.x, 22.0 * s), GameConfig.COL_GOLD, 4.0 * s)

	_draw_carried_packages(Vector2(feet.x, shoulder_y + 34.0 * s), s)
	var head_center: Vector2 = Vector2(feet.x, shoulder_y - 28.0 * s)
	draw_circle(head_center, 25.0 * s, skin)
	_draw_cap(head_center + Vector2(0.0, -10.0 * s), s)

	if invincible_left > 0.0:
		for i: int in 6:
			var angle: float = run_clock * 3.0 + float(i) * TAU / 6.0
			var sparkle_pos: Vector2 = feet + Vector2(cos(angle) * 86.0 * s, -105.0 * s + sin(angle) * 82.0 * s)
			_draw_diamond(sparkle_pos, 8.0 * s, GameConfig.COL_GOLD_LIGHT)


func _draw_fallen_player(feet: Vector2, s: float) -> void:
	var skin: Color = _shade(Color(0.91, 0.71, 0.55, 1.0))
	var uniform: Color = _shade(uniform_color)
	draw_line(feet + Vector2(-70.0 * s, -12.0 * s), feet + Vector2(-6.0 * s, -26.0 * s), _shade(GameConfig.COL_TEAL_DARK), 15.0 * s)
	draw_line(feet + Vector2(-52.0 * s, -6.0 * s), feet + Vector2(8.0 * s, -18.0 * s), _shade(GameConfig.COL_TEAL_DARK), 15.0 * s)
	draw_rect(Rect2(feet.x - 18.0 * s, feet.y - 58.0 * s, 76.0 * s, 38.0 * s), uniform)
	draw_circle(feet + Vector2(72.0 * s, -34.0 * s), 24.0 * s, skin)
	_draw_cap(feet + Vector2(72.0 * s, -46.0 * s), s)
	for i: int in 3:
		var star_pos: Vector2 = feet + Vector2(52.0 * s + float(i) * 24.0 * s, -78.0 * s - float(i % 2) * 10.0 * s)
		_draw_diamond(star_pos, 7.0 * s, GameConfig.COL_GOLD_LIGHT)


func _draw_leg(hip: Vector2, foot: Vector2, s: float, pants: Color) -> void:
	var knee: Vector2 = (hip + foot) * 0.5 + Vector2(0.0, -10.0 * s)
	draw_line(hip, knee, pants, 15.0 * s)
	draw_line(knee, foot, pants, 13.0 * s)
	draw_colored_polygon(PackedVector2Array([
		foot + Vector2(-10.0 * s, -2.0 * s),
		foot + Vector2(16.0 * s, -2.0 * s),
		foot + Vector2(12.0 * s, -12.0 * s),
		foot + Vector2(-8.0 * s, -12.0 * s),
	]), _shade(GameConfig.COL_GOLD))


func _draw_cap(center: Vector2, s: float) -> void:
	var cap: Color = _shade(cap_color)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-24.0 * s, 4.0 * s),
		center + Vector2(24.0 * s, 4.0 * s),
		center + Vector2(13.0 * s, -16.0 * s),
		center + Vector2(-13.0 * s, -16.0 * s),
	]), cap)
	draw_line(center + Vector2(-27.0 * s, 6.0 * s), center + Vector2(27.0 * s, 6.0 * s), cap.darkened(0.25), 6.0 * s)


func _draw_carried_packages(top_center: Vector2, s: float) -> void:
	if package_count <= 0:
		return
	var bounce: float = sin(run_phase * 2.0) * 2.5 * s
	for i: int in package_count:
		var row: int = i / 2
		var col: int = i % 2
		var offset_x: float = (float(col) - 0.5) * 34.0 * s
		var box_base: Vector2 = top_center + Vector2(offset_x, -float(row) * 25.0 * s + bounce)
		_draw_box(box_base, 32.0 * s, 27.0 * s, _shade(GameConfig.COL_BROWN))


func _draw_gate(size: Vector2) -> void:
	if state != State.RUNNING and state != State.CRASHED:
		return
	var boundary_m: float = float(last_map_segment + 1) * GameConfig.MAP_LENGTH_METERS
	var gate_z: float = boundary_m - distance_m
	if gate_z < 0.0 or gate_z > GameConfig.SPAWN_DISTANCE:
		return
	var y: float = _ground_y(gate_z, size)
	var x_left: float = _lane_offset_x(gate_z, -0.98, size)
	var x_right: float = _lane_offset_x(gate_z, 0.98, size)
	var s: float = _width_scale(size) * _scale_for_z(gate_z)
	var top_y: float = y - 176.0 * s
	var post_color: Color = _shade(GameConfig.COL_TEAL_DARK)
	draw_line(Vector2(x_left, y), Vector2(x_left, top_y), post_color, maxf(2.0, 10.0 * s))
	draw_line(Vector2(x_right, y), Vector2(x_right, top_y), post_color, maxf(2.0, 10.0 * s))
	var map: Dictionary = GameConfig.map_data(current_map_index)
	var banner := Rect2(x_left, top_y, x_right - x_left, 36.0 * s)
	draw_rect(banner, _shade(map.get("accent", GameConfig.COL_TEAL) as Color))
	draw_line(banner.position, banner.position + Vector2(banner.size.x, 0.0), GameConfig.COL_GOLD_LIGHT, maxf(2.0, 5.0 * s))
	draw_line(banner.position + Vector2(0.0, banner.size.y), banner.position + banner.size, GameConfig.COL_GOLD_LIGHT, maxf(2.0, 5.0 * s))


func _draw_particles() -> void:
	for particle_v: Variant in particles:
		var particle: Dictionary = particle_v as Dictionary
		var life_ratio: float = clampf(float(particle.get("life", 0.0)) / maxf(float(particle.get("max_life", 1.0)), 0.01), 0.0, 1.0)
		var color: Color = particle.get("color", GameConfig.COL_GOLD) as Color
		color.a = life_ratio
		draw_circle(particle.get("pos", Vector2.ZERO) as Vector2, float(particle.get("size", 4.0)), color)


func _draw_weather_overlay(size: Vector2) -> void:
	if flash_left > 0.0 and not reduce_flash:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 1.0, 1.0, 0.30))
	if current_weather_index == 0 or state != State.RUNNING:
		return
	var line_color: Color = Color(0.85, 0.92, 1.0, 0.55 if current_weather_index == 1 else 0.70)
	var slant: float = -8.0 if current_weather_index == 1 else -18.0
	for i: int in 64:
		var speed_px: float = 620.0 + float(i % 5) * 90.0
		var x: float = fmod(float(i * 131) + run_clock * (240.0 if current_weather_index == 2 else 60.0), size.x + 80.0) - 40.0
		var y: float = fmod(float(i * 197) + run_clock * speed_px, size.y + 40.0) - 20.0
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
