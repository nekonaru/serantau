extends Control

enum Screen { MENU, PLAYING, PAUSED, GAMEOVER, SHOP, COLLECTION, SETTINGS, HOWTO }

@onready var world: GameWorld = $World as GameWorld
@onready var ui_layer: CanvasLayer = $UI as CanvasLayer

var screen: int = Screen.MENU
var panels: Dictionary = {}
var popups: Array[Dictionary] = []
var howto_from_first_run: bool = false
var reset_armed: bool = false

var hud_root: Control
var distance_label: Label
var money_label: Label
var packages_label: Label
var map_label: Label
var powerup_label: Label
var delivery_label: Label
var hint_label: Label
var banner_label: Label
var pause_button: Button
var popup_layer: Control

var menu_wallet_label: Label
var menu_best_label: Label
var shop_wallet_label: Label
var shop_list: VBoxContainer
var collection_grid: GridContainer
var collection_stats_label: Label
var gameover_stats_label: Label
var gameover_best_label: Label

var setting_music: CheckBox
var setting_sfx: CheckBox
var setting_vibration: CheckBox
var setting_flash: CheckBox
var reset_button: Button

var howto_start_button: Button
var howto_back_button: Button
var _run_recorded: bool = true
var hud_top_panel: PanelContainer
var panel_margins: Array[MarginContainer] = []
var _hud_text_cache: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_register_actions()
	_connect_world()
	SaveData.data_changed.connect(_on_save_changed)
	_build_hud()
	_build_menu()
	_build_pause()
	_build_gameover()
	_build_shop()
	_build_collection()
	_build_settings()
	_build_howto()
	_refresh_settings_controls()
	_apply_cosmetics()
	world.set_reduce_flash(SaveData.setting_enabled("reduce_flash"))
	world.set_tutorial_enabled(SaveData.is_first_run() or int(SaveData.data.get("total_runs", 0)) < 2)
	get_tree().root.size_changed.connect(_apply_safe_area)
	call_deferred("_apply_safe_area")
	_show_menu()


func _register_actions() -> void:
	_add_action_keys("move_left", [KEY_LEFT, KEY_A])
	_add_action_keys("move_right", [KEY_RIGHT, KEY_D])
	_add_action_keys("jump", [KEY_UP, KEY_W, KEY_SPACE])
	_add_action_keys("slide", [KEY_DOWN, KEY_S])
	_add_action_keys("pause", [KEY_ESCAPE, KEY_P])


func _add_action_keys(action: String, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key_v: Variant in keys:
		var key_code: Key = key_v as Key
		var exists: bool = false
		for event_v: Variant in InputMap.action_get_events(action):
			var event: InputEvent = event_v as InputEvent
			if event is InputEventKey and (event as InputEventKey).physical_keycode == key_code:
				exists = true
		if not exists:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = key_code
			InputMap.action_add_event(action, key_event)


func _connect_world() -> void:
	world.delivery_made.connect(_on_delivery_made)
	world.food_collected.connect(_on_food_collected)
	world.bonus_money.connect(_on_bonus_money)
	world.feedback.connect(_on_world_feedback)
	world.run_finished.connect(_on_run_finished)


func _on_save_changed() -> void:
	_refresh_menu_labels()
	if screen == Screen.SHOP:
		_refresh_shop()
	if screen == Screen.COLLECTION:
		_refresh_collection()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		if screen == Screen.PLAYING:
			_pause_game()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if screen == Screen.PLAYING:
			_pause_game()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		var code: Key = key_event.physical_keycode
		if code == KEY_NONE:
			code = key_event.keycode
		var is_pause: bool = code == KEY_BACK or code == KEY_ESCAPE or code == KEY_P
		if InputMap.has_action("pause") and event.is_action_pressed("pause"):
			is_pause = true
		if not is_pause:
			return
		match screen:
			Screen.PLAYING:
				_pause_game()
			Screen.PAUSED:
				_resume_game()
			Screen.SHOP, Screen.COLLECTION, Screen.SETTINGS:
				_show_menu()
			Screen.HOWTO:
				if howto_from_first_run:
					_begin_run()
				else:
					_show_menu()
			Screen.GAMEOVER:
				_show_menu()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_update_popups(delta)
	if world == null:
		return
	if screen == Screen.PLAYING or screen == Screen.PAUSED or screen == Screen.GAMEOVER:
		_refresh_hud()


func _click(sound_name: String = "click") -> void:
	if SaveData.setting_enabled("music"):
		SoundBank.start_music()
	SoundBank.play(sound_name)


func _vibrate(duration_ms: int) -> void:
	if SaveData.setting_enabled("vibration"):
		Input.vibrate_handheld(duration_ms)


func _style(bg: Color, radius: int = 16, border: Color = Color(0, 0, 0, 0), border_width: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.set_corner_radius_all(radius)
	if border_width > 0:
		style.border_color = border
		style.set_border_width_all(border_width)
	style.set_content_margin_all(14.0)
	style.shadow_color = Color(0.05, 0.10, 0.12, 0.18)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0.0, 3.0)
	return style


func _make_label(text: String, font_size: int, color: Color = GameConfig.COL_INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, min_height: float = 62.0) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0.0, min_height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 27)
	button.add_theme_color_override("font_color", GameConfig.COL_WHITE)
	button.add_theme_color_override("font_hover_color", GameConfig.COL_WHITE)
	button.add_theme_color_override("font_pressed_color", GameConfig.COL_WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1.0, 1.0, 1.0, 0.65))
	button.add_theme_stylebox_override("normal", _style(GameConfig.COL_TEAL, 16, GameConfig.COL_TEAL_DARK, 2))
	button.add_theme_stylebox_override("hover", _style(GameConfig.COL_TEAL.lightened(0.16), 16, GameConfig.COL_GOLD, 2))
	button.add_theme_stylebox_override("pressed", _style(GameConfig.COL_GOLD.darkened(0.08), 16, GameConfig.COL_TEAL_DARK, 2))
	button.add_theme_stylebox_override("disabled", _style(Color(0.45, 0.52, 0.55, 1.0), 16))
	return button


func _make_gold_button(text: String, min_height: float = 62.0) -> Button:
	var button: Button = _make_button(text, min_height)
	button.add_theme_stylebox_override("normal", _style(GameConfig.COL_GOLD.darkened(0.03), 16, GameConfig.COL_TEAL_DARK, 2))
	button.add_theme_color_override("font_color", GameConfig.COL_TEAL_DARK)
	button.add_theme_color_override("font_hover_color", GameConfig.COL_TEAL_DARK)
	button.add_theme_color_override("font_pressed_color", GameConfig.COL_TEAL_DARK)
	return button


func _full_rect(control: Control) -> Control:
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	return control


func _panel_overlay(bg: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", _style(bg, 0))
	panel.visible = false
	ui_layer.add_child(panel)
	return panel


func _panel_vbox(panel: PanelContainer, separation: int = 14) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 30)
	margin.add_theme_constant_override("margin_bottom", 30)
	panel_margins.append(margin)
	panel.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", separation)
	margin.add_child(vbox)
	return vbox


func _card() -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _style(Color(0.985, 0.965, 0.925, 0.98), 24, GameConfig.COL_GOLD, 3))
	return card


func _build_hud() -> void:
	hud_root = Control.new()
	hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_layer.add_child(hud_root)

	var top_panel := PanelContainer.new()
	hud_top_panel = top_panel
	top_panel.position = Vector2(16.0, 16.0)
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_panel.add_theme_stylebox_override("panel", _style(Color(0.985, 0.965, 0.925, 0.90), 16, GameConfig.COL_GOLD, 2))
	hud_root.add_child(top_panel)
	var top_vbox := VBoxContainer.new()
	top_vbox.add_theme_constant_override("separation", 1)
	top_panel.add_child(top_vbox)
	distance_label = _make_label("Jarak 0 m", 27, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	money_label = _make_label("Rp0", 23, Color(0.55, 0.38, 0.10, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	packages_label = _make_label("Paket 0/10", 23, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	top_vbox.add_child(distance_label)
	top_vbox.add_child(money_label)
	top_vbox.add_child(packages_label)

	map_label = _make_label("", 20, GameConfig.COL_CREAM)
	map_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	map_label.offset_left = -240.0
	map_label.offset_right = 240.0
	map_label.offset_top = 14.0
	map_label.offset_bottom = 44.0
	map_label.add_theme_constant_override("outline_size", 6)
	map_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.85))
	hud_root.add_child(map_label)

	pause_button = _make_button("Jeda", 54.0)
	pause_button.custom_minimum_size = Vector2(96.0, 54.0)
	pause_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -112.0
	pause_button.offset_right = -16.0
	pause_button.offset_top = 16.0
	pause_button.offset_bottom = 70.0
	pause_button.pressed.connect(func() -> void:
		_click()
		_pause_game()
	)
	hud_root.add_child(pause_button)

	powerup_label = _make_label("", 21, GameConfig.COL_GOLD_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT)
	powerup_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	powerup_label.offset_left = -400.0
	powerup_label.offset_right = -16.0
	powerup_label.offset_top = 78.0
	powerup_label.offset_bottom = 110.0
	powerup_label.add_theme_constant_override("outline_size", 6)
	powerup_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.85))
	hud_root.add_child(powerup_label)

	delivery_label = _make_label("", 29, GameConfig.COL_GOLD_LIGHT)
	delivery_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	delivery_label.offset_left = -320.0
	delivery_label.offset_right = 320.0
	delivery_label.offset_top = 104.0
	delivery_label.offset_bottom = 150.0
	delivery_label.add_theme_constant_override("outline_size", 8)
	delivery_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.90))
	hud_root.add_child(delivery_label)

	banner_label = _make_label("", 34, GameConfig.COL_CREAM)
	banner_label.set_anchors_preset(Control.PRESET_CENTER)
	banner_label.offset_left = -330.0
	banner_label.offset_right = 330.0
	banner_label.offset_top = -250.0
	banner_label.offset_bottom = -190.0
	banner_label.add_theme_constant_override("outline_size", 9)
	banner_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.92))
	hud_root.add_child(banner_label)

	hint_label = _make_label("", 23, GameConfig.COL_CREAM)
	hint_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint_label.offset_left = -340.0
	hint_label.offset_right = 340.0
	hint_label.offset_top = -132.0
	hint_label.offset_bottom = -92.0
	hint_label.add_theme_constant_override("outline_size", 7)
	hint_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.92))
	hud_root.add_child(hint_label)

	popup_layer = Control.new()
	popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(popup_layer)
	hud_root.visible = false


func _build_menu() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.62))
	panels["menu"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 16)

	var logo := TextureRect.new()
	var logo_texture: Texture2D = load("res://assets/branding/serantau-logo.png") as Texture2D
	if logo_texture != null:
		logo.texture = logo_texture
	logo.custom_minimum_size = Vector2(560.0, 250.0)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(logo)

	menu_best_label = _make_label("Belum ada lari. Ayo mulai!", 24, GameConfig.COL_TEAL_DARK)
	vbox.add_child(menu_best_label)
	menu_wallet_label = _make_label("Dompet: Rp0", 24, Color(0.55, 0.38, 0.10, 1.0))
	vbox.add_child(menu_wallet_label)

	var play_button: Button = _make_gold_button("MAIN", 72.0)
	play_button.pressed.connect(func() -> void:
		_click()
		_on_play_pressed()
	)
	vbox.add_child(play_button)

	var howto_button: Button = _make_button("Cara Bermain")
	howto_button.pressed.connect(func() -> void:
		_click()
		_show_howto(false)
	)
	vbox.add_child(howto_button)

	var shop_button: Button = _make_button("Toko")
	shop_button.pressed.connect(func() -> void:
		_click()
		_show_shop()
	)
	vbox.add_child(shop_button)

	var collection_button: Button = _make_button("Koleksi Oleh-oleh")
	collection_button.pressed.connect(func() -> void:
		_click()
		_show_collection()
	)
	vbox.add_child(collection_button)

	var settings_button: Button = _make_button("Pengaturan")
	settings_button.pressed.connect(func() -> void:
		_click()
		_show_settings()
	)
	vbox.add_child(settings_button)

	vbox.add_child(_make_label("Tiga jalur. Tumpuk paket. Antar sampai tujuan. • v" + GameConfig.GAME_VERSION, 20, GameConfig.COL_TEAL_DARK))


func _build_pause() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.04, 0.13, 0.16, 0.45))
	panels["pause"] = panel
	var center := CenterContainer.new()
	panel.add_child(center)
	var card: PanelContainer = _card()
	card.custom_minimum_size = Vector2(520.0, 0.0)
	center.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	card.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)
	vbox.add_child(_make_label("Jeda", 40, GameConfig.COL_TEAL_DARK))
	var resume_button: Button = _make_gold_button("Lanjut")
	resume_button.pressed.connect(func() -> void:
		_click()
		_resume_game()
	)
	vbox.add_child(resume_button)
	var restart_button: Button = _make_button("Main Lagi")
	restart_button.pressed.connect(func() -> void:
		_click()
		_record_current_run_if_needed()
		_begin_run()
	)
	vbox.add_child(restart_button)
	var menu_button: Button = _make_button("Menu Utama")
	menu_button.pressed.connect(func() -> void:
		_click("back")
		_record_current_run_if_needed()
		_show_menu()
	)
	vbox.add_child(menu_button)


func _build_gameover() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.04, 0.13, 0.16, 0.45))
	panels["gameover"] = panel
	var center := CenterContainer.new()
	panel.add_child(center)
	var card: PanelContainer = _card()
	card.custom_minimum_size = Vector2(540.0, 0.0)
	center.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	card.add_child(margin)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)
	vbox.add_child(_make_label("Selesai!", 40, GameConfig.COL_TEAL_DARK))
	gameover_stats_label = _make_label("", 26, GameConfig.COL_TEAL_DARK)
	vbox.add_child(gameover_stats_label)
	gameover_best_label = _make_label("", 22, Color(0.55, 0.38, 0.10, 1.0))
	vbox.add_child(gameover_best_label)
	var again_button: Button = _make_gold_button("Main Lagi", 68.0)
	again_button.pressed.connect(func() -> void:
		_click()
		_begin_run()
	)
	vbox.add_child(again_button)
	var menu_button: Button = _make_button("Menu Utama")
	menu_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(menu_button)


func _build_shop() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["shop"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_child(_make_label("Toko Kurir", 38, GameConfig.COL_TEAL_DARK))
	shop_wallet_label = _make_label("Dompet: Rp0", 24, Color(0.55, 0.38, 0.10, 1.0))
	vbox.add_child(shop_wallet_label)
	vbox.add_child(_make_label("Kosmetik saja. Tidak ada efek permainan.", 19, GameConfig.COL_TEAL_DARK))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	shop_list = VBoxContainer.new()
	shop_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_list.add_theme_constant_override("separation", 10)
	scroll.add_child(shop_list)
	var back_button: Button = _make_button("Kembali")
	back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(back_button)


func _build_collection() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["collection"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_child(_make_label("Koleksi Oleh-oleh", 38, GameConfig.COL_TEAL_DARK))
	collection_stats_label = _make_label("", 22, GameConfig.COL_TEAL_DARK)
	vbox.add_child(collection_stats_label)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	collection_grid = GridContainer.new()
	collection_grid.columns = 2
	collection_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_grid.add_theme_constant_override("h_separation", 12)
	collection_grid.add_theme_constant_override("v_separation", 12)
	scroll.add_child(collection_grid)
	var back_button: Button = _make_button("Kembali")
	back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(back_button)


func _build_settings() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["settings"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 14)
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_child(_make_label("Pengaturan", 38, GameConfig.COL_TEAL_DARK))
	setting_music = _make_check("Musik", "music")
	setting_sfx = _make_check("Efek suara", "sfx")
	setting_vibration = _make_check("Getaran", "vibration")
	setting_flash = _make_check("Kurangi kilat petir", "reduce_flash")
	# reduce_flash default is off in save data; checkbox logic uses inverted default handling below.
	vbox.add_child(setting_music)
	vbox.add_child(setting_sfx)
	vbox.add_child(setting_vibration)
	vbox.add_child(setting_flash)
	reset_button = _make_button("Hapus Semua Data")
	reset_button.add_theme_stylebox_override("normal", _style(GameConfig.COL_RED.darkened(0.10), 16, GameConfig.COL_TEAL_DARK, 2))
	reset_button.pressed.connect(_on_reset_pressed)
	vbox.add_child(reset_button)
	var back_button: Button = _make_button("Kembali")
	back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(back_button)


func _make_check(text: String, key: String) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	check.focus_mode = Control.FOCUS_NONE
	check.custom_minimum_size = Vector2(0.0, 58.0)
	check.add_theme_font_size_override("font_size", 26)
	check.add_theme_color_override("font_color", GameConfig.COL_TEAL_DARK)
	check.toggled.connect(_on_setting_toggled.bind(key))
	return check


func _build_howto() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["howto"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_child(_make_label("Cara Bermain", 38, GameConfig.COL_TEAL_DARK))
	var lines: Array[String] = [
		"Geser kiri atau kanan untuk pindah jalur.",
		"Geser atas untuk melompat. Geser bawah untuk meluncur.",
		"Kumpulkan paket sampai tumpukanmu besar.",
		"Saat rumah terlihat, pergi ke jalur terluar di sisinya.",
		"Saat sudah dekat, geser ke arah rumah untuk melempar paket.",
		"Makin banyak paket yang terantar, makin besar uangmu.",
		"Jangan menabrak rintangan. Satu tabrakan selesai!",
	]
	for line: String in lines:
		var line_label: Label = _make_label(line, 23, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
		line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(line_label)
	howto_start_button = _make_gold_button("Mulai Lari", 68.0)
	howto_start_button.pressed.connect(func() -> void:
		_click()
		_begin_run()
	)
	vbox.add_child(howto_start_button)
	howto_back_button = _make_button("Kembali")
	howto_back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(howto_back_button)


func _show_only(panel_name: String) -> void:
	for key_v: Variant in panels.keys():
		var key: String = String(key_v)
		(panels[key] as Control).visible = key == panel_name


func _show_menu() -> void:
	screen = Screen.MENU
	SoundBank.set_music_suspended(false)
	world.set_idle_mode()
	hud_root.visible = false
	_show_only("menu")
	_refresh_menu_labels()
	_apply_cosmetics()


func _show_shop() -> void:
	screen = Screen.SHOP
	hud_root.visible = false
	_show_only("shop")
	_refresh_shop()


func _show_collection() -> void:
	screen = Screen.COLLECTION
	hud_root.visible = false
	_show_only("collection")
	_refresh_collection()


func _show_settings() -> void:
	screen = Screen.SETTINGS
	hud_root.visible = false
	_show_only("settings")
	_refresh_settings_controls()


func _show_howto(from_first_run: bool) -> void:
	screen = Screen.HOWTO
	howto_from_first_run = from_first_run
	hud_root.visible = false
	_show_only("howto")
	howto_start_button.visible = true
	howto_back_button.visible = not from_first_run


func _on_play_pressed() -> void:
	if SaveData.is_first_run():
		_show_howto(true)
	else:
		_begin_run()


func _record_run_stats(stats: Dictionary) -> void:
	if _run_recorded:
		return
	_run_recorded = true
	SaveData.record_run(int(stats.get("score", 0)), int(stats.get("distance", 0)), int(stats.get("deliveries", 0)), int(stats.get("packages_delivered", 0)))


func _record_current_run_if_needed() -> void:
	if screen == Screen.PLAYING or screen == Screen.PAUSED:
		_record_run_stats(world.get_run_stats())


func _begin_run() -> void:
	_run_recorded = false
	screen = Screen.PLAYING
	_show_only("")
	hud_root.visible = true
	world.set_tutorial_enabled(SaveData.is_first_run() or int(SaveData.data.get("total_runs", 0)) < 2)
	world.set_reduce_flash(SaveData.setting_enabled("reduce_flash"))
	_apply_cosmetics()
	world.start_run()
	SoundBank.set_music_suspended(false)
	if SaveData.setting_enabled("music"):
		SoundBank.start_music()


func _pause_game() -> void:
	if screen != Screen.PLAYING:
		return
	screen = Screen.PAUSED
	world.pause_game()
	SoundBank.set_music_suspended(true)
	hud_root.visible = true
	_show_only("pause")


func _resume_game() -> void:
	if screen != Screen.PAUSED:
		return
	screen = Screen.PLAYING
	world.resume_game()
	SoundBank.set_music_suspended(false)
	hud_root.visible = true
	_show_only("")


func _refresh_menu_labels() -> void:
	if menu_wallet_label == null:
		return
	menu_wallet_label.text = "Dompet: " + GameConfig.format_rupiah(SaveData.get_wallet())
	if int(SaveData.data.get("best_score", 0)) > 0:
		menu_best_label.text = "Rekor " + str(int(SaveData.data.get("best_score", 0))) + "  •  " + GameConfig.format_distance(float(int(SaveData.data.get("best_distance", 0))))
	else:
		menu_best_label.text = "Belum ada lari. Ayo mulai!"


func _apply_safe_area() -> void:
	var logical_size: Vector2 = get_viewport_rect().size
	var window_size: Vector2i = DisplayServer.window_get_size()
	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	var insets: Vector4 = GameConfig.compute_safe_insets(safe_area.position, safe_area.size, window_size, logical_size)
	for margin: MarginContainer in panel_margins:
		margin.add_theme_constant_override("margin_left", int(round(26.0 + insets.x)))
		margin.add_theme_constant_override("margin_right", int(round(26.0 + insets.z)))
		margin.add_theme_constant_override("margin_top", int(round(30.0 + insets.y)))
		margin.add_theme_constant_override("margin_bottom", int(round(30.0 + insets.w)))
	if hud_top_panel != null:
		hud_top_panel.position = Vector2(16.0 + insets.x, 16.0 + insets.y)
	if pause_button != null:
		pause_button.offset_top = 16.0 + insets.y
		pause_button.offset_right = -16.0 - insets.z
	if map_label != null:
		map_label.offset_top = 14.0 + insets.y
	if powerup_label != null:
		powerup_label.offset_top = 78.0 + insets.y
		powerup_label.offset_right = -16.0 - insets.z
	if delivery_label != null:
		delivery_label.offset_top = 104.0 + insets.y
	if hint_label != null:
		hint_label.offset_bottom = -92.0 - insets.w


func _set_label_text(label: Label, value: String) -> void:
	if label == null:
		return
	var key: int = label.get_instance_id()
	if String(_hud_text_cache.get(key, "")) == value and label.text == value:
		return
	_hud_text_cache[key] = value
	label.text = value


func _refresh_hud() -> void:
	var hud: Dictionary = world.get_hud_state()
	_set_label_text(distance_label, "Jarak " + str(int(hud.get("distance", 0))) + " m")
	_set_label_text(money_label, GameConfig.format_rupiah(int(hud.get("money_run", 0))) + " lari")
	var count: int = int(hud.get("packages", 0))
	var mult_text: String = ""
	if count >= 4:
		var mult: float = GameConfig.stack_multiplier(count)
		mult_text = " (x2)" if mult >= 2.0 else " (x1,5)"
	_set_label_text(packages_label, "Paket " + str(count) + "/10" + mult_text)
	_set_label_text(map_label, String(hud.get("map_name", "")) + "  •  " + String(hud.get("time_name", "")) + "  •  " + String(hud.get("weather_name", "")))
	var bits: Array[String] = []
	if bool(hud.get("shield", false)):
		bits.append("Jas Hujan aktif")
	if float(hud.get("invincible_left", 0.0)) > 0.0:
		bits.append("Ojek %.1f dtk" % float(hud.get("invincible_left", 0.0)))
	if float(hud.get("magnet_left", 0.0)) > 0.0:
		bits.append("Magnet %.1f dtk" % float(hud.get("magnet_left", 0.0)))
	_set_label_text(powerup_label, "  |  ".join(PackedStringArray(bits)))
	var side: int = int(hud.get("house_side", 0))
	if side != 0:
		var side_name: String = "KIRI" if side < 0 else "KANAN"
		var delivery_text: String = ("<< RUMAH DI " if side < 0 else "RUMAH DI ") + side_name + ("  GESER!" if bool(hud.get("house_zone", false)) else "")
		if side > 0:
			delivery_text += " >>"
		_set_label_text(delivery_label, delivery_text)
	else:
		_set_label_text(delivery_label, "")
	_set_label_text(hint_label, String(hud.get("hint", "")))
	_set_label_text(banner_label, String(hud.get("banner", "")))
	banner_label.modulate.a = clampf(float(hud.get("banner_alpha", 0.0)) * 1.6, 0.0, 1.0)
	pause_button.visible = screen == Screen.PLAYING


func _refresh_shop() -> void:
	shop_wallet_label.text = "Dompet: " + GameConfig.format_rupiah(SaveData.get_wallet())
	for child: Node in shop_list.get_children():
		shop_list.remove_child(child)
		child.queue_free()
	for entry_v: Variant in GameConfig.SHOP_ITEMS:
		var item: Dictionary = (entry_v as Dictionary).duplicate(true)
		var item_id: String = String(item.get("id", ""))
		var row := PanelContainer.new()
		row.add_theme_stylebox_override("panel", _style(Color(1.0, 0.99, 0.96, 1.0), 14, GameConfig.COL_GOLD, 2))
		shop_list.add_child(row)
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 12)
		row.add_child(hbox)
		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(52.0, 52.0)
		swatch.color = item.get("color_a", GameConfig.COL_TEAL) as Color
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(swatch)
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(texts)
		texts.add_child(_make_label(String(item.get("name", "")), 24, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT))
		texts.add_child(_make_label(String(item.get("desc", "")), 18, Color(0.30, 0.42, 0.44, 1.0), HORIZONTAL_ALIGNMENT_LEFT))
		var owned: bool = SaveData.owns_cosmetic(item_id)
		var equipped_here: bool = owned and SaveData.equipped_id(String(item.get("category", ""))) == item_id
		var button: Button
		if equipped_here:
			button = _make_button("Dipakai", 54.0)
			button.disabled = true
		elif owned:
			button = _make_button("Pakai", 54.0)
			button.pressed.connect(_on_equip_pressed.bind(item_id))
		else:
			var price: int = int(item.get("price", 0))
			button = _make_button(GameConfig.format_rupiah(price), 54.0)
			button.disabled = SaveData.get_wallet() < price
			button.pressed.connect(_on_buy_pressed.bind(item_id))
		button.custom_minimum_size = Vector2(150.0, 54.0)
		button.size_flags_horizontal = Control.SIZE_SHRINK_END
		hbox.add_child(button)


func _on_buy_pressed(item_id: String) -> void:
	_click()
	if SaveData.buy_cosmetic(item_id):
		SoundBank.play("unlock")
		_apply_cosmetics()
		_refresh_shop()
		_refresh_menu_labels()


func _on_equip_pressed(item_id: String) -> void:
	_click()
	if SaveData.equip_cosmetic(item_id):
		_apply_cosmetics()
		_refresh_shop()


func _refresh_collection() -> void:
	for child: Node in collection_grid.get_children():
		collection_grid.remove_child(child)
		child.queue_free()
	var unlocked_count: int = 0
	for map_index: int in GameConfig.map_count():
		var map: Dictionary = GameConfig.map_data(map_index)
		var food_id: String = String(map.get("id", "")) + "_food"
		var owned: bool = SaveData.has_food(food_id)
		if owned:
			unlocked_count += 1
		var card: PanelContainer = _card()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		collection_grid.add_child(card)
		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)
		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(0.0, 54.0)
		swatch.color = (map.get("special_color", GameConfig.COL_BROWN) as Color) if owned else Color(0.55, 0.60, 0.62, 1.0)
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(swatch)
		vbox.add_child(_make_label(String(map.get("special_name", "")) if owned else "Belum ditemukan", 23, GameConfig.COL_TEAL_DARK))
		vbox.add_child(_make_label(String(map.get("name", "")), 19, Color(0.30, 0.42, 0.44, 1.0)))
	collection_stats_label.text = "Oleh-oleh " + str(unlocked_count) + "/" + str(GameConfig.map_count()) + "  •  Lari " + str(int(SaveData.data.get("total_runs", 0))) + "  •  Antar " + str(int(SaveData.data.get("total_deliveries", 0))) + " kali (" + str(int(SaveData.data.get("total_packages", 0))) + " paket)"


func _refresh_settings_controls() -> void:
	if setting_music == null:
		return
	setting_music.set_pressed_no_signal(SaveData.setting_enabled("music"))
	setting_sfx.set_pressed_no_signal(SaveData.setting_enabled("sfx"))
	setting_vibration.set_pressed_no_signal(SaveData.setting_enabled("vibration"))
	setting_flash.set_pressed_no_signal(SaveData.setting_enabled("reduce_flash"))
	reset_armed = false
	reset_button.text = "Hapus Semua Data"


func _on_setting_toggled(enabled: bool, key: String) -> void:
	SaveData.set_setting(key, enabled)
	SoundBank.play("click")
	if key == "music":
		SoundBank.set_music_enabled(enabled)
	elif key == "reduce_flash":
		world.set_reduce_flash(enabled)


func _on_reset_pressed() -> void:
	_click("back")
	if not reset_armed:
		reset_armed = true
		reset_button.text = "Tekan lagi untuk menghapus"
		return
	SaveData.reset_all()
	SoundBank.set_music_enabled(SaveData.setting_enabled("music"))
	world.set_reduce_flash(SaveData.setting_enabled("reduce_flash"))
	_apply_cosmetics()
	_refresh_settings_controls()
	_refresh_menu_labels()


func _apply_cosmetics() -> void:
	var uniform_item: Dictionary = GameConfig.shop_item(SaveData.equipped_id("uniform"))
	var bag_item: Dictionary = GameConfig.shop_item(SaveData.equipped_id("bag"))
	var cap_item: Dictionary = GameConfig.shop_item(SaveData.equipped_id("cap"))
	var uniform_color: Color = (uniform_item.get("color_a", GameConfig.COL_TEAL) as Color) if not uniform_item.is_empty() else GameConfig.COL_TEAL
	var bag_color: Color = (bag_item.get("color_a", GameConfig.COL_BROWN) as Color) if not bag_item.is_empty() else GameConfig.COL_BROWN
	var cap_color: Color = (cap_item.get("color_a", GameConfig.COL_GOLD) as Color) if not cap_item.is_empty() else GameConfig.COL_GOLD
	world.set_cosmetics(uniform_color, bag_color, cap_color)


func _on_delivery_made(amount: int, _package_count: int) -> void:
	SaveData.add_money(amount)
	SoundBank.play("delivery")
	_vibrate(45)
	_spawn_popup("+" + GameConfig.format_rupiah(amount))


func _on_bonus_money(amount: int) -> void:
	SaveData.add_money(amount)
	_spawn_popup("+" + GameConfig.format_rupiah(amount))


func _on_food_collected(food_id: String) -> void:
	if SaveData.unlock_food(food_id):
		SoundBank.play("unlock")
		_vibrate(70)
		_spawn_popup("Oleh-oleh baru!")


func _on_world_feedback(kind: String) -> void:
	match kind:
		"jump":
			SoundBank.play("jump")
		"slide":
			SoundBank.play("slide")
		"pickup":
			SoundBank.play("pickup")
		"powerup":
			SoundBank.play("powerup")
			_vibrate(35)
		"shield":
			SoundBank.play("shield")
			_vibrate(90)
		"crash":
			SoundBank.play("crash")
			_vibrate(160)


func _on_run_finished(stats: Dictionary) -> void:
	var score: int = int(stats.get("score", 0))
	var distance: int = int(stats.get("distance", 0))
	_record_run_stats(stats)
	SoundBank.play("gameover")
	screen = Screen.GAMEOVER
	hud_root.visible = true
	_show_only("gameover")
	gameover_stats_label.text = "Jarak " + str(distance) + " m\nUang lari " + GameConfig.format_rupiah(int(stats.get("money_run", 0))) + "\nPaket terantar " + str(int(stats.get("deliveries", 0))) + " kali (" + str(int(stats.get("packages_delivered", 0))) + " paket)\nSkor " + str(score)
	gameover_best_label.text = "Rekor " + str(int(SaveData.data.get("best_score", 0))) + "  •  Dompet " + GameConfig.format_rupiah(SaveData.get_wallet())
	_refresh_hud()


func _spawn_popup(text: String) -> void:
	var label := _make_label(text, 32, GameConfig.COL_GOLD_LIGHT)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.92))
	label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	label.offset_left = -220.0
	label.offset_right = 220.0
	label.offset_top = 170.0
	label.offset_bottom = 220.0
	popup_layer.add_child(label)
	popups.append({"label": label, "life": 1.25, "max_life": 1.25})


func _update_popups(delta: float) -> void:
	for i: int in range(popups.size() - 1, -1, -1):
		var popup: Dictionary = popups[i]
		var label: Label = popup.get("label", null) as Label
		var life: float = float(popup.get("life", 0.0)) - delta
		if label == null or life <= 0.0:
			if label != null:
				label.queue_free()
			popups.remove_at(i)
			continue
		popup["life"] = life
		label.position.y -= 42.0 * delta
		label.modulate.a = clampf(life / float(popup.get("max_life", 1.25)), 0.0, 1.0)
		popups[i] = popup
