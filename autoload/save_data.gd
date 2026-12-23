extends Node

signal data_changed

const SAVE_PATH := "user://serantau_save.json"
const RUN_LOG_PATH := "user://serantau_runs.jsonl"
const RUN_LOG_MAX_LINES := 200

var save_path: String = SAVE_PATH
var run_log_path: String = RUN_LOG_PATH
var data: Dictionary = {}
var _save_pending: bool = false


func _ready() -> void:
	load_data()


func default_data() -> Dictionary:
	return {
		"version": GameConfig.SAVE_VERSION,
		"wallet": 0,
		"keys": 0,
		"best_score": 0,
		"best_distance": 0,
		"total_runs": 0,
		"total_deliveries": 0,
		"total_packages": 0,
		"total_distance_m": 0,
		"total_play_seconds": 0,
		"best_streak": 0,
		"drone_uses": 0,
		"daily_last_date": "",
		"daily_streak": 0,
		"mission_reroll_date": "",
		"completed_missions": 0,
		"mission_cursor": 0,
		"tour_best_score": 0,
		"tour_week": 0,
		"tour_best_by_area": {},
		"area_best_distance": {},
		"upgrade_levels": {"magnet": 1, "drone": 1, "sneakers": 1, "ojek": 1, "board": 1},
		"missions_active": [],
		"owned_cosmetics": ["uniform_default", "tas_default", "cap_default", "board_default", "courier_default"],
		"equipped": {
			"uniform": "uniform_default",
			"bag": "tas_default",
			"cap": "cap_default",
			"board": "board_default",
			"courier": "courier_default",
		},
		"collection": {},
		"settings": {
			"music": true,
			"sfx": true,
			"vibration": true,
			"reduce_flash": false,
			"reduce_motion": false,
			"outline_boost": false,
			"music_volume": 0.8,
			"sfx_volume": 1.0,
		},
		"first_run_done": false,
	}


func _load_from(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var incoming: Dictionary = parsed as Dictionary
	# Older saves migrate by merging into the current defaults: missing
	# keys keep their defaults and every value is clamped by _sanitize.
	# A save from a newer app version is rejected because its shape is
	# unknown to this build.
	if _to_int(incoming.get("version", 0)) > GameConfig.SAVE_VERSION:
		return false
	_merge_into(data, incoming)
	return true


func load_data() -> void:
	# The previous save is kept as a .bak copy, so a truncated or corrupt
	# primary file falls back to the last good state instead of wiping
	# every record, wallet and unlock back to defaults.
	data = default_data()
	if not FileAccess.file_exists(save_path) and not FileAccess.file_exists(save_path + ".bak"):
		_validate_missions()
		return
	if not _load_from(save_path):
		_load_from(save_path + ".bak")
	_sanitize()


func save_data() -> void:
	var tmp_path: String = save_path + ".tmp"
	var file: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_warning("Serantau: could not open temporary save file for writing.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if FileAccess.file_exists(save_path):
		var existing: FileAccess = FileAccess.open(save_path, FileAccess.READ)
		if existing != null:
			var previous_text: String = existing.get_as_text()
			existing.close()
			var backup: FileAccess = FileAccess.open(save_path + ".bak", FileAccess.WRITE)
			if backup != null:
				backup.store_string(previous_text)
				backup.close()
	var abs_tmp: String = ProjectSettings.globalize_path(tmp_path)
	var abs_target: String = ProjectSettings.globalize_path(save_path)
	var err: Error = DirAccess.rename_absolute(abs_tmp, abs_target)
	if err != OK:
		DirAccess.remove_absolute(abs_target)
		err = DirAccess.rename_absolute(abs_tmp, abs_target)
	if err != OK:
		push_warning("Serantau: could not replace save file atomically.")


func reset_all() -> void:
	data = default_data()
	_save_pending = false
	_validate_missions()
	for stale: String in [save_path, save_path + ".bak", save_path + ".tmp", run_log_path]:
		if FileAccess.file_exists(stale):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(stale))
	save_data()
	data_changed.emit()


func _merge_into(dst: Dictionary, src: Dictionary) -> void:
	for key_v: Variant in src.keys():
		var key: String = String(key_v)
		var value: Variant = src[key]
		if typeof(value) == TYPE_DICTIONARY and typeof(dst.get(key, null)) == TYPE_DICTIONARY:
			var nested_dst: Dictionary = dst[key] as Dictionary
			_merge_into(nested_dst, value as Dictionary)
			dst[key] = nested_dst
		else:
			dst[key] = value


func _to_int(value: Variant) -> int:
	if value is int or value is float:
		return int(value)
	return 0


func _sanitize() -> void:
	data["wallet"] = maxi(_to_int(data.get("wallet", 0)), 0)
	data["best_score"] = maxi(_to_int(data.get("best_score", 0)), 0)
	data["best_distance"] = maxi(_to_int(data.get("best_distance", 0)), 0)
	data["total_runs"] = maxi(_to_int(data.get("total_runs", 0)), 0)
	data["total_deliveries"] = maxi(_to_int(data.get("total_deliveries", 0)), 0)
	data["total_packages"] = maxi(_to_int(data.get("total_packages", 0)), 0)
	data["keys"] = maxi(_to_int(data.get("keys", 0)), 0)
	data["total_distance_m"] = maxi(_to_int(data.get("total_distance_m", 0)), 0)
	data["total_play_seconds"] = maxi(_to_int(data.get("total_play_seconds", 0)), 0)
	data["best_streak"] = maxi(_to_int(data.get("best_streak", 0)), 0)
	data["drone_uses"] = maxi(_to_int(data.get("drone_uses", 0)), 0)
	data["daily_streak"] = maxi(_to_int(data.get("daily_streak", 0)), 0)
	data["completed_missions"] = maxi(_to_int(data.get("completed_missions", 0)), 0)
	data["tour_best_score"] = maxi(_to_int(data.get("tour_best_score", 0)), 0)
	data["tour_week"] = maxi(_to_int(data.get("tour_week", 0)), 0)
	if not (data.get("tour_best_by_area", null) is Dictionary):
		data["tour_best_by_area"] = {}
	else:
		var cleaned_tour_bests: Dictionary = {}
		var raw_tour_bests: Dictionary = data.get("tour_best_by_area", {}) as Dictionary
		for tour_key_v: Variant in raw_tour_bests.keys():
			var tour_entry: Variant = raw_tour_bests[tour_key_v]
			if tour_entry is Dictionary:
				var tour_entry_dict: Dictionary = tour_entry as Dictionary
				cleaned_tour_bests[String(tour_key_v)] = {"week": maxi(int(tour_entry_dict.get("week", 0)), 0), "score": maxi(int(tour_entry_dict.get("score", 0)), 0)}
		data["tour_best_by_area"] = cleaned_tour_bests
	if not (data.get("area_best_distance", null) is Dictionary):
		data["area_best_distance"] = {}
	else:
		var cleaned_bests: Dictionary = {}
		var raw_bests: Dictionary = data.get("area_best_distance", {}) as Dictionary
		for best_key_v: Variant in raw_bests.keys():
			cleaned_bests[String(best_key_v)] = maxi(int(raw_bests[best_key_v]), 0)
		data["area_best_distance"] = cleaned_bests
	if not (data.get("upgrade_levels", null) is Dictionary):
		data["upgrade_levels"] = {"magnet": 1, "drone": 1, "sneakers": 1, "ojek": 1, "board": 1}
	else:
		var levels: Dictionary = data.get("upgrade_levels", {}) as Dictionary
		for upgrade_v: Variant in GameConfig.UPGRADES:
			var upgrade_id: String = String((upgrade_v as Dictionary).get("id", ""))
			if upgrade_id != "":
				levels[upgrade_id] = clampi(int(levels.get(upgrade_id, 1)), 1, 5)
		data["upgrade_levels"] = levels
	if not (data.get("daily_last_date", null) is String):
		data["daily_last_date"] = ""
	if not (data.get("mission_reroll_date", null) is String):
		data["mission_reroll_date"] = ""
	if not (data.get("owned_cosmetics", null) is Array):
		data["owned_cosmetics"] = ["uniform_default", "tas_default", "cap_default", "board_default", "courier_default"]
	if not (data.get("equipped", null) is Dictionary):
		data["equipped"] = {"uniform": "uniform_default", "bag": "tas_default", "cap": "cap_default", "board": "board_default", "courier": "courier_default"}
	if not (data.get("collection", null) is Dictionary):
		data["collection"] = {}
	if not (data.get("settings", null) is Dictionary):
		var settings: Dictionary = default_data()["settings"] as Dictionary
		data["settings"] = settings
	_restore_starters_and_validate_nested()
	_validate_missions()


func _restore_starters_and_validate_nested() -> void:
	var owned: Array = data.get("owned_cosmetics", []) as Array
	for starter: String in ["uniform_default", "tas_default", "cap_default", "board_default", "courier_default"]:
		if not owned.has(starter):
			owned.append(starter)
	data["owned_cosmetics"] = owned
	var equipped: Dictionary = data.get("equipped", {}) as Dictionary
	var equipped_defaults: Dictionary = {
		"uniform": "uniform_default",
		"bag": "tas_default",
		"cap": "cap_default",
		"board": "board_default",
		"courier": "courier_default",
	}
	for category_v: Variant in equipped_defaults.keys():
		var category: String = String(category_v)
		var equipped_value: Variant = equipped.get(category, null)
		var equipped_id: String = String(equipped_value) if typeof(equipped_value) == TYPE_STRING else ""
		if equipped_id == "" or not owned.has(equipped_id):
			equipped[category] = String(equipped_defaults[category])
	data["equipped"] = equipped
	var collection: Dictionary = data.get("collection", {}) as Dictionary
	for food_key_v: Variant in collection.keys().duplicate():
		var food_value: Variant = collection.get(food_key_v, null)
		if typeof(food_value) != TYPE_BOOL or not bool(food_value):
			collection.erase(food_key_v)
	data["collection"] = collection
	var settings: Dictionary = data.get("settings", {}) as Dictionary
	var setting_defaults: Dictionary = {
		"music": true,
		"sfx": true,
		"vibration": true,
		"reduce_flash": false,
		"reduce_motion": false,
		"outline_boost": false,
	}
	for setting_key_v: Variant in setting_defaults.keys():
		var setting_key: String = String(setting_key_v)
		if typeof(settings.get(setting_key, null)) != TYPE_BOOL:
			settings[setting_key] = bool(setting_defaults[setting_key])
	var float_defaults: Dictionary = {"music_volume": 0.8, "sfx_volume": 1.0}
	for float_key_v: Variant in float_defaults.keys():
		var float_key: String = String(float_key_v)
		var float_value: Variant = settings.get(float_key, null)
		if typeof(float_value) == TYPE_FLOAT or typeof(float_value) == TYPE_INT:
			settings[float_key] = clampf(float(float_value), 0.0, 1.0)
		else:
			settings[float_key] = float(float_defaults[float_key])
	data["settings"] = settings


func get_wallet() -> int:
	return int(data.get("wallet", 0))


func add_money(amount: int) -> int:
	data["wallet"] = maxi(get_wallet() + amount, 0)
	save_data()
	data_changed.emit()
	return get_wallet()


func spend_money(amount: int) -> bool:
	if get_wallet() < amount:
		return false
	data["wallet"] = get_wallet() - amount
	save_data()
	data_changed.emit()
	return true


func upgrade_level(upgrade_id: String) -> int:
	var levels: Dictionary = data.get("upgrade_levels", {}) as Dictionary
	return clampi(int(levels.get(upgrade_id, 1)), 1, 5)


func upgrade_cost(upgrade_id: String) -> int:
	var def: Dictionary = GameConfig.upgrade_def(upgrade_id)
	if def.is_empty() or upgrade_level(upgrade_id) >= 5:
		return 0
	return int(def.get("base_cost", 0)) * upgrade_level(upgrade_id)


func buy_upgrade(upgrade_id: String) -> bool:
	var cost: int = upgrade_cost(upgrade_id)
	if cost <= 0 or get_wallet() < cost:
		return false
	var levels: Dictionary = data.get("upgrade_levels", {}) as Dictionary
	levels[upgrade_id] = upgrade_level(upgrade_id) + 1
	data["upgrade_levels"] = levels
	data["wallet"] = get_wallet() - cost
	save_data()
	data_changed.emit()
	return true


func get_score_multiplier() -> float:
	return 1.0 + float(mini(int(data.get("completed_missions", 0)), 40)) / 10.0


func tour_week_number() -> int:
	return int(Time.get_unix_time_from_system() / 604800.0)


func tour_seed() -> int:
	return tour_week_number() * 9973 + 17


func tour_map_index() -> int:
	return int(posmod(float(tour_week_number()), float(GameConfig.map_count())))


func record_tour_run(score: int, area_id: String = "") -> int:
	var week: int = tour_week_number()
	var keys_awarded: int = 0
	if int(data.get("tour_week", 0)) != week:
		data["tour_best_score"] = maxi(score, 0)
	else:
		data["tour_best_score"] = maxi(int(data.get("tour_best_score", 0)), score)
	data["tour_week"] = week
	if area_id != "":
		var by_area: Dictionary = (data.get("tour_best_by_area", {}) as Dictionary).duplicate()
		var existing: Dictionary = by_area.get(area_id, {}) as Dictionary
		var previous_best: int = int(existing.get("score", 0)) if int(existing.get("week", -1)) == week else 0
		var best_score: int = maxi(score, 0)
		if int(existing.get("week", -1)) == week:
			best_score = maxi(int(existing.get("score", 0)), best_score)
		if score > previous_best and score > 0:
			keys_awarded = 1
			data["keys"] = get_keys() + 1
		by_area[area_id] = {"week": week, "score": best_score}
		data["tour_best_by_area"] = by_area
	save_data()
	data_changed.emit()
	return keys_awarded


func tour_best_for_area(area_id: String) -> int:
	var by_area: Dictionary = data.get("tour_best_by_area", {}) as Dictionary
	var entry: Dictionary = by_area.get(area_id, {}) as Dictionary
	if int(entry.get("week", -1)) != tour_week_number():
		return 0
	return maxi(int(entry.get("score", 0)), 0)


func append_run_log(stats: Dictionary) -> void:
	var entry: Dictionary = {
		"at": Time.get_datetime_string_from_system(),
		"version": GameConfig.GAME_VERSION,
		"device": OS.get_model_name(),
		"distance": int(stats.get("distance", 0)),
		"score": int(stats.get("score", 0)),
		"deliveries": int(stats.get("deliveries", 0)),
		"packages": int(stats.get("packages_delivered", 0)),
		"best_streak": int(stats.get("best_streak", 0)),
		"board_breaks": int(stats.get("board_breaks", 0)),
		"caught": bool(stats.get("caught", false)),
		"tour": bool(stats.get("tour_mode", false)),
		"avg_fps": int(stats.get("avg_fps", 0)),
		"play_seconds": int(stats.get("run_seconds", 0)),
	}
	var lines: PackedStringArray = PackedStringArray()
	if FileAccess.file_exists(run_log_path):
		var existing: FileAccess = FileAccess.open(run_log_path, FileAccess.READ)
		if existing != null:
			lines = existing.get_as_text().split("\n", false)
			existing.close()
	lines.append(JSON.stringify(entry))
	while lines.size() > RUN_LOG_MAX_LINES:
		lines.remove_at(0)
	var file: FileAccess = FileAccess.open(run_log_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string("\n".join(lines) + "\n")
	file.close()


func run_log_count() -> int:
	if not FileAccess.file_exists(run_log_path):
		return 0
	var file: FileAccess = FileAccess.open(run_log_path, FileAccess.READ)
	if file == null:
		return 0
	var count: int = file.get_as_text().split("\n", false).size()
	file.close()
	return count


func get_badges() -> Array:
	var collection: Dictionary = data.get("collection", {}) as Dictionary
	var area_bests: Dictionary = data.get("area_best_distance", {}) as Dictionary
	return [
		{"id": "lari_pertama", "name": "Lari Pertama", "desc": "Selesaikan satu lari.", "unlocked": int(data.get("total_runs", 0)) >= 1},
		{"id": "antar_25", "name": "25 Rumah", "desc": "Antarkan paket ke 25 rumah.", "unlocked": int(data.get("total_deliveries", 0)) >= 25},
		{"id": "paket_250", "name": "250 Paket", "desc": "Kumpulkan 250 paket.", "unlocked": int(data.get("total_packages", 0)) >= 250},
		{"id": "jarak_25km", "name": "25 km", "desc": "Tempuh 25 km seumur hidup.", "unlocked": int(data.get("total_distance_m", 0)) >= 25000},
		{"id": "streak_15", "name": "Streak 15", "desc": "Capai streak 15 dalam satu lari.", "unlocked": int(data.get("best_streak", 0)) >= 15},
		{"id": "misi_10", "name": "10 Misi", "desc": "Selesaikan 10 misi.", "unlocked": int(data.get("completed_missions", 0)) >= 10},
		{"id": "kolektor", "name": "Kolektor Oleh-oleh", "desc": "Temukan semua oleh-oleh daerah.", "unlocked": collection.size() >= GameConfig.map_count()},
		{"id": "penjelajah", "name": "Keliling Nusantara", "desc": "Berlari di semua daerah.", "unlocked": area_bests.size() >= GameConfig.map_count()},
	]


func get_keys() -> int:
	return maxi(int(data.get("keys", 0)), 0)


func add_keys(amount: int) -> int:
	data["keys"] = maxi(get_keys() + amount, 0)
	save_data()
	data_changed.emit()
	return get_keys()


func spend_key() -> bool:
	if get_keys() < 1:
		return false
	data["keys"] = get_keys() - 1
	save_data()
	data_changed.emit()
	return true


func _metric_value(metric: String) -> int:
	match metric:
		"distance":
			return int(data.get("total_distance_m", 0))
		"deliveries":
			return int(data.get("total_deliveries", 0))
		"packages":
			return int(data.get("total_packages", 0))
		"runs":
			return int(data.get("total_runs", 0))
		"best_score":
			return int(data.get("best_score", 0))
		"best_streak":
			return int(data.get("best_streak", 0))
		"drone_uses":
			return int(data.get("drone_uses", 0))
	return 0


func _baseline_zero_metric(metric: String) -> bool:
	return metric == "best_score" or metric == "best_streak"


func mission_progress(entry: Dictionary) -> int:
	var def: Dictionary = GameConfig.mission_def(String(entry.get("id", "")))
	if def.is_empty():
		return 0
	var metric: String = String(def.get("metric", ""))
	var baseline: int = 0 if _baseline_zero_metric(metric) else int(entry.get("baseline", 0))
	return maxi(_metric_value(metric) - baseline, 0)


func _mission_ids(active: Array) -> Array:
	var ids: Array = []
	for entry_v: Variant in active:
		if typeof(entry_v) == TYPE_DICTIONARY:
			ids.append(String((entry_v as Dictionary).get("id", "")))
	return ids


func _next_mission_id(active_ids: Array) -> String:
	var total: int = GameConfig.MISSIONS.size()
	var cursor: int = posmod(_to_int(data.get("mission_cursor", 0)), total)
	for step: int in total:
		var index: int = (cursor + step) % total
		var def: Dictionary = GameConfig.MISSIONS[index] as Dictionary
		var mission_id: String = String(def.get("id", ""))
		if active_ids.has(mission_id):
			continue
		var metric: String = String(def.get("metric", ""))
		if _baseline_zero_metric(metric) and _metric_value(metric) >= int(def.get("target", 0)):
			continue
		data["mission_cursor"] = (index + 1) % total
		return mission_id
	return ""


func _validate_missions() -> void:
	if not (data.get("missions_active", null) is Array):
		data["missions_active"] = []
	var active: Array = data.get("missions_active", []) as Array
	var cleaned: Array = []
	for entry_v: Variant in active:
		if typeof(entry_v) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = entry_v as Dictionary
		var mission_id: String = String(entry.get("id", ""))
		var def: Dictionary = GameConfig.mission_def(mission_id)
		if def.is_empty() or _mission_ids(cleaned).has(mission_id):
			continue
		var metric: String = String(def.get("metric", ""))
		var baseline: int = 0 if _baseline_zero_metric(metric) else maxi(int(entry.get("baseline", _metric_value(metric))), 0)
		cleaned.append({"id": mission_id, "baseline": baseline})
	while cleaned.size() < 3:
		var next_id: String = _next_mission_id(_mission_ids(cleaned))
		if next_id == "":
			break
		var next_def: Dictionary = GameConfig.mission_def(next_id)
		var next_metric: String = String(next_def.get("metric", ""))
		cleaned.append({"id": next_id, "baseline": 0 if _baseline_zero_metric(next_metric) else _metric_value(next_metric)})
	data["missions_active"] = cleaned


func can_reroll_mission() -> bool:
	return String(data.get("mission_reroll_date", "")) != Time.get_date_string_from_system()


func reroll_mission(mission_id: String) -> String:
	if not can_reroll_mission():
		return ""
	var active: Array = data.get("missions_active", []) as Array
	var index: int = -1
	for i: int in active.size():
		if String((active[i] as Dictionary).get("id", "")) == mission_id:
			index = i
	if index < 0:
		return ""
	var next_id: String = _next_mission_id(_mission_ids(active))
	if next_id == "":
		return ""
	var def: Dictionary = GameConfig.mission_def(next_id)
	var metric: String = String(def.get("metric", ""))
	active[index] = {"id": next_id, "baseline": 0 if _baseline_zero_metric(metric) else _metric_value(metric)}
	data["missions_active"] = active
	data["mission_reroll_date"] = Time.get_date_string_from_system()
	save_data()
	data_changed.emit()
	return next_id


func check_missions() -> Array:
	var completed: Array = []
	var active: Array = (data.get("missions_active", []) as Array).duplicate(true)
	var kept: Array = []
	var changed: bool = false
	for entry_v: Variant in active:
		var entry: Dictionary = entry_v as Dictionary
		var def: Dictionary = GameConfig.mission_def(String(entry.get("id", "")))
		if not def.is_empty() and mission_progress(entry) >= int(def.get("target", 0)):
			completed.append(def)
			data["wallet"] = get_wallet() + maxi(int(def.get("reward", 0)), 0)
			data["keys"] = get_keys() + maxi(int(def.get("keys", 0)), 0)
			changed = true
		else:
			kept.append(entry)
	if changed:
		data["completed_missions"] = int(data.get("completed_missions", 0)) + completed.size()
		data["missions_active"] = kept
		_validate_missions()
		save_data()
		data_changed.emit()
	return completed


func record_run(score: int, distance: int, deliveries: int, packages: int, best_streak: int = 0, drone_uses: int = 0, area_distances: Dictionary = {}, play_seconds: int = 0) -> void:
	data["best_score"] = maxi(int(data.get("best_score", 0)), score)
	data["best_distance"] = maxi(int(data.get("best_distance", 0)), distance)
	data["total_runs"] = int(data.get("total_runs", 0)) + 1
	data["total_deliveries"] = int(data.get("total_deliveries", 0)) + deliveries
	data["total_packages"] = int(data.get("total_packages", 0)) + packages
	data["total_distance_m"] = int(data.get("total_distance_m", 0)) + distance
	data["best_streak"] = maxi(int(data.get("best_streak", 0)), best_streak)
	data["drone_uses"] = int(data.get("drone_uses", 0)) + maxi(drone_uses, 0)
	var area_bests: Dictionary = (data.get("area_best_distance", {}) as Dictionary).duplicate()
	for area_key_v: Variant in area_distances.keys():
		var area_index: int = int(area_key_v)
		if area_index < 0 or area_index >= GameConfig.map_count():
			continue
		var area_id: String = String(GameConfig.map_data(area_index).get("id", ""))
		if area_id != "":
			area_bests[area_id] = maxi(int(area_bests.get(area_id, 0)), int(float(area_distances[area_key_v])))
	data["area_best_distance"] = area_bests
	data["total_play_seconds"] = int(data.get("total_play_seconds", 0)) + maxi(play_seconds, 0)
	data["first_run_done"] = true
	save_data()
	data_changed.emit()


func owns_cosmetic(item_id: String) -> bool:
	var owned: Array = data.get("owned_cosmetics", []) as Array
	return owned.has(item_id)


func buy_cosmetic(item_id: String) -> bool:
	if owns_cosmetic(item_id):
		return true
	var item: Dictionary = GameConfig.shop_item(item_id)
	if item.is_empty():
		return false
	var price: int = int(item.get("price", 0))
	if get_wallet() < price:
		return false
	# Deduct, grant ownership, and equip in one persisted transaction so
	# an interrupted save cannot charge the player without the item.
	data["wallet"] = get_wallet() - price
	var owned: Array = data.get("owned_cosmetics", []) as Array
	owned.append(item_id)
	data["owned_cosmetics"] = owned
	var equipped: Dictionary = data.get("equipped", {}) as Dictionary
	equipped[String(item.get("category", ""))] = item_id
	data["equipped"] = equipped
	save_data()
	data_changed.emit()
	return true


func equip_cosmetic(item_id: String) -> bool:
	if not owns_cosmetic(item_id):
		return false
	var item: Dictionary = GameConfig.shop_item(item_id)
	if item.is_empty():
		return false
	var equipped: Dictionary = data.get("equipped", {}) as Dictionary
	equipped[String(item.get("category", ""))] = item_id
	data["equipped"] = equipped
	save_data()
	data_changed.emit()
	return true


func equipped_id(category: String) -> String:
	var equipped: Dictionary = data.get("equipped", {}) as Dictionary
	return String(equipped.get(category, ""))


func has_food(food_id: String) -> bool:
	var collection: Dictionary = data.get("collection", {}) as Dictionary
	return bool(collection.get(food_id, false))


func unlock_food(food_id: String) -> bool:
	if has_food(food_id):
		return false
	var collection: Dictionary = data.get("collection", {}) as Dictionary
	collection[food_id] = true
	data["collection"] = collection
	save_data()
	data_changed.emit()
	return true


func setting_enabled(key: String) -> bool:
	var settings: Dictionary = data.get("settings", {}) as Dictionary
	var value: Variant = settings.get(key, null)
	if typeof(value) == TYPE_BOOL:
		return value as bool
	return key == "music" or key == "sfx" or key == "vibration"


func set_setting(key: String, enabled: bool) -> void:
	var settings: Dictionary = data.get("settings", {}) as Dictionary
	settings[key] = enabled
	data["settings"] = settings
	save_data()
	data_changed.emit()


func setting_float(key: String, default_value: float) -> float:
	var settings: Dictionary = data.get("settings", {}) as Dictionary
	var value: Variant = settings.get(key, null)
	if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
		return clampf(float(value), 0.0, 1.0)
	return default_value


func set_setting_float(key: String, value: float, defer_write: bool = false) -> void:
	var settings: Dictionary = data.get("settings", {}) as Dictionary
	settings[key] = clampf(value, 0.0, 1.0)
	data["settings"] = settings
	if defer_write:
		_save_pending = true
		return
	_save_pending = false
	save_data()
	data_changed.emit()


func flush_pending_save() -> void:
	if not _save_pending:
		return
	_save_pending = false
	save_data()
	data_changed.emit()


func daily_bonus_money(streak: int) -> int:
	var cycle_day: int = (maxi(streak, 1) - 1) % 7 + 1
	if cycle_day == 3:
		return 5000
	if cycle_day == 7:
		return 25000
	return 0


func claim_daily_reward() -> int:
	var today: String = Time.get_date_string_from_system()
	var last: String = String(data.get("daily_last_date", ""))
	if last == today:
		return 0
	var yesterday: String = Time.get_date_string_from_unix_time(Time.get_unix_time_from_datetime_string(today) - 86400)
	var streak: int = int(data.get("daily_streak", 0)) + 1 if last == yesterday else 1
	var rewards: Array[int] = [1, 1, 2, 2, 3, 3, 5]
	var reward: int = rewards[(streak - 1) % 7]
	data["daily_streak"] = streak
	data["daily_last_date"] = today
	data["keys"] = get_keys() + reward
	var bonus_money: int = daily_bonus_money(streak)
	if bonus_money > 0:
		data["wallet"] = get_wallet() + bonus_money
	save_data()
	data_changed.emit()
	return reward


func is_first_run() -> bool:
	return not bool(data.get("first_run_done", false))
