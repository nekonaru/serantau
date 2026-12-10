extends Node

signal data_changed

const SAVE_PATH := "user://serantau_save.json"

var save_path: String = SAVE_PATH
var data: Dictionary = {}


func _ready() -> void:
	load_data()


func default_data() -> Dictionary:
	return {
		"version": GameConfig.SAVE_VERSION,
		"wallet": 0,
		"best_score": 0,
		"best_distance": 0,
		"total_runs": 0,
		"total_deliveries": 0,
		"total_packages": 0,
		"owned_cosmetics": ["uniform_default", "tas_default", "cap_default"],
		"equipped": {
			"uniform": "uniform_default",
			"bag": "tas_default",
			"cap": "cap_default",
		},
		"collection": {},
		"settings": {
			"music": true,
			"sfx": true,
			"vibration": true,
			"reduce_flash": false,
		},
		"first_run_done": false,
	}


func load_data() -> void:
	data = default_data()
	if not FileAccess.file_exists(save_path):
		return
	var file: FileAccess = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var incoming: Dictionary = parsed as Dictionary
	if int(incoming.get("version", 0)) != GameConfig.SAVE_VERSION:
		return
	_merge_into(data, incoming)
	_sanitize()


func save_data() -> void:
	var file: FileAccess = FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Serantau: could not open save file for writing.")
		return
	file.store_string(JSON.stringify(data, "\t"))


func reset_all() -> void:
	data = default_data()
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


func _sanitize() -> void:
	data["wallet"] = maxi(int(data.get("wallet", 0)), 0)
	data["best_score"] = maxi(int(data.get("best_score", 0)), 0)
	data["best_distance"] = maxi(int(data.get("best_distance", 0)), 0)
	data["total_runs"] = maxi(int(data.get("total_runs", 0)), 0)
	data["total_deliveries"] = maxi(int(data.get("total_deliveries", 0)), 0)
	data["total_packages"] = maxi(int(data.get("total_packages", 0)), 0)
	if not (data.get("owned_cosmetics", null) is Array):
		data["owned_cosmetics"] = ["uniform_default", "tas_default", "cap_default"]
	if not (data.get("equipped", null) is Dictionary):
		data["equipped"] = {"uniform": "uniform_default", "bag": "tas_default", "cap": "cap_default"}
	if not (data.get("collection", null) is Dictionary):
		data["collection"] = {}
	if not (data.get("settings", null) is Dictionary):
		var settings: Dictionary = default_data()["settings"] as Dictionary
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


func record_run(score: int, distance: int, deliveries: int, packages: int) -> void:
	data["best_score"] = maxi(int(data.get("best_score", 0)), score)
	data["best_distance"] = maxi(int(data.get("best_distance", 0)), distance)
	data["total_runs"] = int(data.get("total_runs", 0)) + 1
	data["total_deliveries"] = int(data.get("total_deliveries", 0)) + deliveries
	data["total_packages"] = int(data.get("total_packages", 0)) + packages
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
	if not spend_money(int(item.get("price", 0))):
		return false
	var owned: Array = data.get("owned_cosmetics", []) as Array
	owned.append(item_id)
	data["owned_cosmetics"] = owned
	equip_cosmetic(item_id)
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
	return bool(settings.get(key, true))


func set_setting(key: String, enabled: bool) -> void:
	var settings: Dictionary = data.get("settings", {}) as Dictionary
	settings[key] = enabled
	data["settings"] = settings
	save_data()
	data_changed.emit()


func is_first_run() -> bool:
	return not bool(data.get("first_run_done", false))
