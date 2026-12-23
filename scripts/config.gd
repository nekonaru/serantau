class_name GameConfig
extends RefCounted

const GAME_VERSION := "2.54.0"
const SAVE_VERSION := 1

const COL_TEAL := Color(0.071, 0.200, 0.231, 1.0)
const COL_TEAL_DARK := Color(0.043, 0.133, 0.157, 1.0)
const COL_GOLD := Color(0.722, 0.537, 0.231, 1.0)
const COL_GOLD_LIGHT := Color(0.902, 0.714, 0.380, 1.0)
const COL_CREAM := Color(0.976, 0.953, 0.902, 1.0)
const COL_INK := Color(0.110, 0.180, 0.200, 1.0)
const COL_WHITE := Color(1.0, 1.0, 1.0, 1.0)
const COL_RED := Color(0.850, 0.270, 0.220, 1.0)
const COL_GREEN := Color(0.250, 0.650, 0.380, 1.0)
const COL_BLUE := Color(0.250, 0.550, 0.850, 1.0)
const COL_BROWN := Color(0.720, 0.530, 0.320, 1.0)
const COL_BROWN_DARK := Color(0.540, 0.380, 0.220, 1.0)

const START_SPEED := 8.0
const MAX_SPEED := 18.0
const SPEED_STEP_EVERY_METERS := 200.0
const SPEED_STEP := 0.5

const PERSPECTIVE_FOCAL_METERS := 20.0
const VIEW_DISTANCE := 70.0
const NIGHT_VIEW_DISTANCE := 55.0
const SPAWN_DISTANCE := 80.0
const SAFE_START_METERS := 40.0
const MAP_LENGTH_METERS := 500.0
const MAP_SAFE_METERS := 45.0
const TIME_LENGTH_METERS := 400.0

const MAX_PACKAGES := 10
const HEAVY_PACKAGE_COUNT := 7
const PACKAGE_VALUE := 1000
const HOUSE_ZONE_METERS := 35.0
const SPECIAL_ORDER_CHANCE := 0.25
const SPECIAL_ORDER_BONUS := 1.25
const HOUSE_VISIBLE_METERS := 70.0

const LANE_CHANGE_NORMAL := 0.16
const LANE_CHANGE_HEAVY := 0.22
const JUMP_VELOCITY := 8.6
const GRAVITY := 23.0
const SLIDE_DURATION := 0.62
const INVINCIBLE_DURATION := 6.0
const MAGNET_DURATION := 8.0
const SHIELD_INVINCIBLE_DURATION := 1.0

const CONTAINER_HEIGHT := 1.2
const CONTAINER_LEN := 12.0
const CONTAINER_RAMP := 3.0
const DRONE_HEIGHT := 3.2
const DRONE_DURATION := 4.0
const SNEAKERS_DURATION := 6.0
const SNEAKERS_JUMP_MULT := 1.35
const STREAK_TIMEOUT := 4.0
const CHASE_DISTANCE_METERS := 120.0
const CHASE_REPEAT_METERS := 1500.0
const BOARD_RECHARGE_PACKAGES := 25
const BOARD_INVINCIBLE_DURATION := 2.0
const BOARD_RIDE_DURATION := 4.0
const TRUCK_SPEED_MPS := 5.0
const FREIGHT_GAP_METERS := 3.0
const TOUR_MAP_INDEX := 3

const WEATHER_NAMES: Array[String] = ["Cerah", "Hujan", "Badai"]
const TIME_NAMES: Array[String] = ["Pagi", "Siang", "Sore", "Malam"]

const MAPS: Array = [
	{
		"id": "bukittinggi",
		"name": "Bukittinggi",
		"tagline": "Jam Gadang dan bukit hijau",
		"special_name": "Keripik Sanjai",
		"sky_top": Color(0.450, 0.720, 0.900, 1.0),
		"sky_bottom": Color(0.850, 0.940, 0.970, 1.0),
		"ground": Color(0.420, 0.720, 0.420, 1.0),
		"road": Color(0.300, 0.320, 0.360, 1.0),
		"accent": Color(0.250, 0.650, 0.380, 1.0),
		"special_color": Color(0.950, 0.650, 0.250, 1.0),
	},
	{
		"id": "jakarta",
		"name": "Jakarta",
		"tagline": "Ibu kota dan langit Monas",
		"special_name": "Kerak Telor",
		"sky_top": Color(0.550, 0.750, 0.950, 1.0),
		"sky_bottom": Color(0.980, 0.900, 0.750, 1.0),
		"ground": Color(0.550, 0.620, 0.550, 1.0),
		"road": Color(0.330, 0.340, 0.380, 1.0),
		"accent": Color(0.900, 0.450, 0.250, 1.0),
		"special_color": Color(0.900, 0.400, 0.300, 1.0),
	},
	{
		"id": "surabaya",
		"name": "Surabaya",
		"tagline": "Jembatan Suramadu dan patung Suro Boyo",
		"special_name": "Rawon",
		"sky_top": Color(0.360, 0.620, 0.880, 1.0),
		"sky_bottom": Color(0.820, 0.920, 0.940, 1.0),
		"ground": Color(0.550, 0.680, 0.520, 1.0),
		"road": Color(0.320, 0.330, 0.360, 1.0),
		"accent": Color(0.900, 0.450, 0.200, 1.0),
		"special_color": Color(0.160, 0.300, 0.280, 1.0),
	},
	{
		"id": "yogyakarta",
		"name": "Yogyakarta",
		"tagline": "Tugu dan cahaya sore",
		"special_name": "Gudeg",
		"sky_top": Color(0.520, 0.700, 0.920, 1.0),
		"sky_bottom": Color(0.960, 0.880, 0.720, 1.0),
		"ground": Color(0.480, 0.680, 0.450, 1.0),
		"road": Color(0.340, 0.330, 0.350, 1.0),
		"accent": Color(0.850, 0.550, 0.200, 1.0),
		"special_color": Color(0.650, 0.380, 0.160, 1.0),
	},
	{
		"id": "bandung",
		"name": "Bandung",
		"tagline": "Gedung Sate dan udara sejuk",
		"special_name": "Batagor",
		"sky_top": Color(0.430, 0.680, 0.880, 1.0),
		"sky_bottom": Color(0.840, 0.910, 0.940, 1.0),
		"ground": Color(0.400, 0.660, 0.470, 1.0),
		"road": Color(0.310, 0.340, 0.370, 1.0),
		"accent": Color(0.780, 0.330, 0.220, 1.0),
		"special_color": Color(0.800, 0.470, 0.180, 1.0),
	},
	{
		"id": "semarang",
		"name": "Semarang",
		"tagline": "Lawang Sewu dan arsitektur tua",
		"special_name": "Lumpia",
		"sky_top": Color(0.480, 0.680, 0.860, 1.0),
		"sky_bottom": Color(0.940, 0.860, 0.700, 1.0),
		"ground": Color(0.440, 0.640, 0.420, 1.0),
		"road": Color(0.330, 0.330, 0.350, 1.0),
		"accent": Color(0.720, 0.420, 0.240, 1.0),
		"special_color": Color(0.850, 0.620, 0.280, 1.0),
	},
	{
		"id": "palembang",
		"name": "Palembang",
		"tagline": "Jembatan Ampera dan Sungai Musi",
		"special_name": "Pempek",
		"sky_top": Color(0.420, 0.660, 0.880, 1.0),
		"sky_bottom": Color(0.900, 0.880, 0.740, 1.0),
		"ground": Color(0.420, 0.620, 0.460, 1.0),
		"road": Color(0.320, 0.330, 0.360, 1.0),
		"accent": Color(0.780, 0.280, 0.180, 1.0),
		"special_color": Color(0.820, 0.550, 0.250, 1.0),
	},
	{
		"id": "makassar",
		"name": "Makassar",
		"tagline": "Benteng Rotterdam dan Pantai Losari",
		"special_name": "Coto Makassar",
		"sky_top": Color(0.400, 0.670, 0.850, 1.0),
		"sky_bottom": Color(0.920, 0.880, 0.720, 1.0),
		"ground": Color(0.460, 0.660, 0.430, 1.0),
		"road": Color(0.330, 0.340, 0.350, 1.0),
		"accent": Color(0.150, 0.550, 0.550, 1.0),
		"special_color": Color(0.750, 0.580, 0.350, 1.0),
	},
	{
		"id": "bali",
		"name": "Bali",
		"tagline": "Gerbang pura dan frangipani",
		"special_name": "Sate Lilit",
		"sky_top": Color(0.460, 0.700, 0.880, 1.0),
		"sky_bottom": Color(0.940, 0.900, 0.760, 1.0),
		"ground": Color(0.380, 0.650, 0.420, 1.0),
		"road": Color(0.320, 0.330, 0.350, 1.0),
		"accent": Color(0.700, 0.220, 0.280, 1.0),
		"special_color": Color(0.750, 0.450, 0.220, 1.0),
	},
	{
		"id": "lombok",
		"name": "Lombok",
		"tagline": "Gunung Rinjani dan sawah hijau",
		"special_name": "Ayam Taliwang",
		"sky_top": Color(0.440, 0.690, 0.860, 1.0),
		"sky_bottom": Color(0.920, 0.900, 0.760, 1.0),
		"ground": Color(0.420, 0.640, 0.440, 1.0),
		"road": Color(0.330, 0.340, 0.350, 1.0),
		"accent": Color(0.160, 0.500, 0.420, 1.0),
		"special_color": Color(0.700, 0.350, 0.180, 1.0),
	},
	{
		"id": "medan",
		"name": "Medan",
		"tagline": "Istana Maimun dan kubah emas",
		"special_name": "Bika Ambon",
		"sky_top": Color(0.470, 0.690, 0.860, 1.0),
		"sky_bottom": Color(0.940, 0.890, 0.740, 1.0),
		"ground": Color(0.440, 0.640, 0.430, 1.0),
		"road": Color(0.330, 0.340, 0.360, 1.0),
		"accent": Color(0.850, 0.650, 0.250, 1.0),
		"special_color": Color(0.880, 0.630, 0.260, 1.0),
	},
	{
		"id": "solo",
		"name": "Solo",
		"tagline": "Keraton dan budaya Jawa",
		"special_name": "Timlo Solo",
		"sky_top": Color(0.490, 0.690, 0.850, 1.0),
		"sky_bottom": Color(0.940, 0.890, 0.740, 1.0),
		"ground": Color(0.450, 0.640, 0.430, 1.0),
		"road": Color(0.330, 0.340, 0.360, 1.0),
		"accent": Color(0.620, 0.450, 0.240, 1.0),
		"special_color": Color(0.720, 0.580, 0.340, 1.0),
	},
	{
		"id": "pontianak",
		"name": "Pontianak",
		"tagline": "Tugu Khatulistiwa dan Sungai Kapuas",
		"special_name": "Choi Pan",
		"sky_top": Color(0.450, 0.700, 0.860, 1.0),
		"sky_bottom": Color(0.930, 0.900, 0.750, 1.0),
		"ground": Color(0.430, 0.640, 0.440, 1.0),
		"road": Color(0.330, 0.340, 0.360, 1.0),
		"accent": Color(0.200, 0.550, 0.600, 1.0),
		"special_color": Color(0.880, 0.720, 0.450, 1.0),
	},
]

const UPGRADES: Array = [
	{"id": "magnet", "name": "Magnet Paket", "desc": "Durasi magnet naik 1 detik per level.", "base_cost": 20000, "color_a": Color(0.850, 0.270, 0.220, 1.0)},
	{"id": "drone", "name": "Drone Kurir", "desc": "Durasi terbang naik 0,5 detik per level.", "base_cost": 30000, "color_a": Color(0.250, 0.550, 0.850, 1.0)},
	{"id": "sneakers", "name": "Sepatu Lari", "desc": "Durasi sepatu naik 1 detik per level.", "base_cost": 20000, "color_a": Color(0.950, 0.650, 0.250, 1.0)},
	{"id": "ojek", "name": "Ojek Tumpangan", "desc": "Durasi kebal naik 0,75 detik per level.", "base_cost": 35000, "color_a": Color(0.250, 0.650, 0.380, 1.0)},
	{"id": "board", "name": "Papan Kurir", "desc": "Paket untuk mengisi papan berkurang 3 per level.", "base_cost": 40000, "color_a": Color(0.071, 0.200, 0.231, 1.0)},
]

const SHOP_ITEMS: Array = [
	{"id": "uniform_default", "category": "uniform", "name": "Seragam Kurir", "price": 0, "color_a": Color(0.071, 0.200, 0.231, 1.0), "color_b": Color(0.722, 0.537, 0.231, 1.0), "desc": "Seragam utama Serantau."},
	{"id": "uniform_gold", "category": "uniform", "name": "Seragam Emas Tanah", "price": 25000, "color_a": Color(0.722, 0.537, 0.231, 1.0), "color_b": Color(0.071, 0.200, 0.231, 1.0), "desc": "Warna emas hangat untuk hari yang cerah."},
	{"id": "uniform_blue", "category": "uniform", "name": "Seragam Langit", "price": 60000, "color_a": Color(0.250, 0.550, 0.850, 1.0), "color_b": Color(0.976, 0.953, 0.902, 1.0), "desc": "Biru langit yang bersih dan ringan."},
	{"id": "uniform_red", "category": "uniform", "name": "Seragam Merah Bata", "price": 120000, "color_a": Color(0.850, 0.270, 0.220, 1.0), "color_b": Color(0.976, 0.953, 0.902, 1.0), "desc": "Balutan berani untuk lari jarak jauh."},
	{"id": "tas_default", "category": "bag", "name": "Tas Paket Klasik", "price": 0, "color_a": Color(0.720, 0.530, 0.320, 1.0), "color_b": Color(0.540, 0.380, 0.220, 1.0), "desc": "Tas paket andalan setiap hari."},
	{"id": "tas_teal", "category": "bag", "name": "Tas Paket Teal", "price": 30000, "color_a": Color(0.071, 0.200, 0.231, 1.0), "color_b": Color(0.722, 0.537, 0.231, 1.0), "desc": "Tas teal dengan aksen emas."},
	{"id": "tas_green", "category": "bag", "name": "Tas Paket Daun", "price": 80000, "color_a": Color(0.250, 0.650, 0.380, 1.0), "color_b": Color(0.720, 0.530, 0.320, 1.0), "desc": "Tas hijau segar khas perbukitan."},
	{"id": "cap_default", "category": "cap", "name": "Topi Kurir", "price": 0, "color_a": Color(0.722, 0.537, 0.231, 1.0), "color_b": Color(0.071, 0.200, 0.231, 1.0), "desc": "Topi emas dengan napas kecil."},
	{"id": "cap_cream", "category": "cap", "name": "Topi Krim", "price": 20000, "color_a": Color(0.976, 0.953, 0.902, 1.0), "color_b": Color(0.071, 0.200, 0.231, 1.0), "desc": "Topi krem yang lembut."},
	{"id": "cap_red", "category": "cap", "name": "Topi Merah", "price": 50000, "color_a": Color(0.850, 0.270, 0.220, 1.0), "color_b": Color(0.976, 0.953, 0.902, 1.0), "desc": "Topi merah yang mudah terlihat."},
	{"id": "board_default", "category": "board", "name": "Papan Kurir Klasik", "price": 0, "color_a": Color(0.071, 0.200, 0.231, 1.0), "color_b": Color(0.722, 0.537, 0.231, 1.0), "desc": "Papan andalan. Melindungi sekali setiap lari."},
	{"id": "board_teal", "category": "board", "name": "Papan Kurir Teal", "price": 30000, "color_a": Color(0.071, 0.450, 0.500, 1.0), "color_b": Color(0.55, 0.95, 0.90, 1.0), "desc": "Kulit papan teal dengan garis terang."},
	{"id": "board_red", "category": "board", "name": "Papan Kurir Merah", "price": 60000, "color_a": Color(0.780, 0.220, 0.180, 1.0), "color_b": Color(1.0, 0.80, 0.45, 1.0), "desc": "Kulit papan merah yang mencolok."},
	{"id": "board_gold", "category": "board", "name": "Papan Kurir Emas", "price": 120000, "color_a": Color(0.850, 0.600, 0.180, 1.0), "color_b": Color(1.0, 0.95, 0.70, 1.0), "desc": "Kulit papan emas untuk kurir tercepat."},
	{"id": "courier_default", "category": "courier", "name": "Rio Kurir", "price": 0, "color_a": Color(0.071, 0.200, 0.231, 1.0), "color_b": Color(0.722, 0.537, 0.231, 1.0), "style": "cap", "skin": Color(0.91, 0.71, 0.55, 1.0), "desc": "Kurir pertama Serantau."},
	{"id": "courier_nadia", "category": "courier", "name": "Nadia", "price": 60000, "color_a": Color(0.850, 0.420, 0.300, 1.0), "color_b": Color(1.0, 0.850, 0.450, 1.0), "style": "bun", "skin": Color(0.94, 0.76, 0.60, 1.0), "desc": "Kurir sanggul yang lincah."},
	{"id": "courier_bima", "category": "courier", "name": "Bima", "price": 90000, "color_a": Color(0.200, 0.450, 0.850, 1.0), "color_b": Color(0.950, 0.950, 0.900, 1.0), "style": "ponytail", "skin": Color(0.82, 0.62, 0.46, 1.0), "desc": "Kurir ekor kuda yang cepat."},
	{"id": "courier_sari", "category": "courier", "name": "Sari", "price": 120000, "color_a": Color(0.450, 0.300, 0.650, 1.0), "color_b": Color(0.960, 0.900, 0.780, 1.0), "style": "hijab", "skin": Color(0.96, 0.80, 0.66, 1.0), "desc": "Kurir berhijab yang tangguh."},
]

const MISSIONS: Array = [
	{"id": "jarak_500", "metric": "distance", "target": 500, "reward": 15000, "keys": 1, "text": "Lari sejauh 500 m"},
	{"id": "jarak_2000", "metric": "distance", "target": 2000, "reward": 40000, "keys": 2, "text": "Lari sejauh 2.000 m"},
	{"id": "antar_1", "metric": "deliveries", "target": 1, "reward": 5000, "keys": 1, "text": "Antarkan 1 rumah"},
	{"id": "antar_5", "metric": "deliveries", "target": 5, "reward": 25000, "keys": 2, "text": "Antarkan 5 rumah"},
	{"id": "paket_25", "metric": "packages", "target": 25, "reward": 20000, "keys": 1, "text": "Kumpulkan 25 paket"},
	{"id": "paket_100", "metric": "packages", "target": 100, "reward": 60000, "keys": 3, "text": "Kumpulkan 100 paket"},
	{"id": "lari_3", "metric": "runs", "target": 3, "reward": 10000, "keys": 1, "text": "Selesaikan 3 lari"},
	{"id": "skor_500", "metric": "best_score", "target": 500, "reward": 15000, "keys": 1, "text": "Capai skor 500"},
	{"id": "streak_10", "metric": "best_streak", "target": 10, "reward": 15000, "keys": 1, "text": "Capai streak 10"},
	{"id": "drone_1", "metric": "drone_uses", "target": 1, "reward": 10000, "keys": 1, "text": "Terbang dengan Drone sekali"},
]


static func upgrade_def(upgrade_id: String) -> Dictionary:
	for entry_v: Variant in UPGRADES:
		var entry: Dictionary = entry_v as Dictionary
		if String(entry.get("id", "")) == upgrade_id:
			return entry.duplicate(true)
	return {}


static func mission_def(mission_id: String) -> Dictionary:
	for entry_v: Variant in MISSIONS:
		var entry: Dictionary = entry_v as Dictionary
		if String(entry.get("id", "")) == mission_id:
			return entry.duplicate(true)
	return {}


static func speed_for_distance(distance_m: float) -> float:
	var steps: float = floorf(maxf(distance_m, 0.0) / SPEED_STEP_EVERY_METERS)
	return clampf(START_SPEED + steps * SPEED_STEP, START_SPEED, MAX_SPEED)

static func stack_multiplier(count: int) -> float:
	if count >= 7:
		return 2.0
	if count >= 4:
		return 1.5
	return 1.0

static func time_multiplier(time_index: int) -> float:
	return 1.25 if time_index == 2 else 1.0

static func weather_multiplier(weather_index: int) -> float:
	if weather_index == 2:
		return 2.0
	if weather_index == 1:
		return 1.5
	return 1.0

static func delivery_money(count: int, time_index: int, weather_index: int) -> int:
	if count <= 0:
		return 0
	var raw: float = float(PACKAGE_VALUE) * float(count)
	raw *= stack_multiplier(count)
	raw *= time_multiplier(time_index)
	raw *= weather_multiplier(weather_index)
	return int(round(raw / 100.0)) * 100

static func map_data(index: int) -> Dictionary:
	var n: int = MAPS.size()
	var safe_index: int = ((index % n) + n) % n
	return (MAPS[safe_index] as Dictionary).duplicate(true)

static func map_count() -> int:
	return MAPS.size()

static func shop_item(item_id: String) -> Dictionary:
	for entry_v: Variant in SHOP_ITEMS:
		var entry: Dictionary = entry_v as Dictionary
		if String(entry.get("id", "")) == item_id:
			return entry.duplicate(true)
	return {}

static func compute_safe_insets(safe_position: Vector2i, safe_size: Vector2i, window_size: Vector2i, logical_size: Vector2) -> Vector4:
	if window_size.x <= 0 or window_size.y <= 0 or logical_size.x <= 0.0 or logical_size.y <= 0.0:
		return Vector4.ZERO
	var scale_x: float = logical_size.x / float(window_size.x)
	var scale_y: float = logical_size.y / float(window_size.y)
	var left: float = maxf(float(safe_position.x) * scale_x, 0.0)
	var top: float = maxf(float(safe_position.y) * scale_y, 0.0)
	var right: float = maxf(float(window_size.x - (safe_position.x + safe_size.x)) * scale_x, 0.0)
	var bottom: float = maxf(float(window_size.y - (safe_position.y + safe_size.y)) * scale_y, 0.0)
	return Vector4(left, top, right, bottom)


static func format_rupiah(amount: int) -> String:
	var digits: String = str(int(amount))
	var out_text: String = ""
	var group: int = 0
	for i: int in range(digits.length() - 1, -1, -1):
		out_text = digits[i] + out_text
		group += 1
		if group == 3 and i > 0:
			out_text = "." + out_text
			group = 0
	return "Rp" + out_text

static func format_distance(meters: float) -> String:
	return str(int(floorf(meters))) + " m"
