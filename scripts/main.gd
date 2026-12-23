extends Control

enum Screen { MENU, PLAYING, PAUSED, GAMEOVER, SHOP, COLLECTION, SETTINGS, HOWTO, MISSIONS, ABOUT, BADGES }

# Baloo 2 (SIL OFL 1.1, see assets/fonts/OFL.txt), subsetted to the
# characters the UI uses. SemiBold is the body font, ExtraBold is
# reserved for large titles so they read as display type.
const FONT_BODY: Font = preload("res://assets/fonts/Baloo2-SemiBold.ttf")
const FONT_DISPLAY: Font = preload("res://assets/fonts/Baloo2-ExtraBold.ttf")
const DISPLAY_FONT_MIN_SIZE := 36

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
var keys_label: Label
var score_label: Label
var map_label: Label
var powerup_label: Label
var delivery_label: Label
var hint_label: Label
var banner_label: Label
var pause_button: Button
var board_button: Button
var powerup_pill: Panel
var delivery_pill: Panel
var popup_layer: Control

var menu_wallet_label: Label
var menu_best_label: Label
var shop_wallet_label: Label
var shop_list: VBoxContainer
var collection_grid: GridContainer
var collection_stats_label: Label
var gameover_stats_label: Label
var pause_stats_label: Label
var gameover_best_label: Label

var setting_music: CheckBox
var setting_sfx: CheckBox
var setting_vibration: CheckBox
var setting_flash: CheckBox
var reset_button: Button

var _reset_disarm_left: float = 0.0
var _reduce_motion_on: bool = false
var howto_start_button: Button
var howto_back_button: Button
var _run_recorded: bool = true
var _pending_tour_start: bool = false
var hud_top_panel: PanelContainer
var panel_margins: Array[MarginContainer] = []
var _hud_text_cache: Dictionary = {}
var _last_music_variant: int = -1
var _last_music_intensity: int = -1
var _last_rain_level: int = -1
var setting_motion: CheckBox
var setting_outline: CheckBox
var music_volume_slider: HSlider
var sfx_volume_slider: HSlider
var shop_preview: CourierPreview
var shop_equipped_label: Label
var _last_run_stats: Dictionary = {}
var _gameover_elapsed: float = 0.0
var _gameover_new_record: bool = false
var _gameover_done: bool = true
var revive_button: Button
var missions_list: VBoxContainer
var missions_keys_label: Label
var tour_label: Label
var tour_button: Button
var shop_filter: String = "all"
var shop_filter_buttons: Dictionary = {}
var _revived_this_run: bool = false
var _checking_missions: bool = false
var menu_play_button: Button
var menu_focus_buttons: Array[Button] = []
var pause_resume_button: Button
var gameover_again_button: Button
var collection_back_button: Button
var about_back_button: Button
var about_log_label: Label
var badges_grid: GridContainer
var badges_stats_label: Label
var badges_back_button: Button
var menu_logo_rect: TextureRect
var menu_wallet_chip: PanelContainer
var menu_best_chip: PanelContainer
var menu_secondary_grid: GridContainer
var menu_tagline_label: Label
var _menu_time: float = 0.0
var _play_scale_base: float = 1.0
var _play_pivot_size: Vector2 = Vector2.ZERO
var _icon_check_checked: Texture2D
var _icon_check_unchecked: Texture2D
var _icon_check_checked_disabled: Texture2D
var _icon_check_unchecked_disabled: Texture2D
var _icon_slider_grabber: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_fonts()
	_register_actions()
	_connect_world()
	SaveData.data_changed.connect(_on_save_changed)
	_build_hud()
	_build_menu()
	_build_pause()
	_build_gameover()
	_build_shop()
	_build_collection()
	_build_missions()
	_build_settings()
	_build_howto()
	_build_about()
	_build_badges()
	_refresh_settings_controls()
	_apply_cosmetics()
	world.set_reduce_flash(SaveData.setting_enabled("reduce_flash"))
	_reduce_motion_on = SaveData.setting_enabled("reduce_motion")
	world.set_reduce_motion(_reduce_motion_on)
	world.set_outline_boost(SaveData.setting_enabled("outline_boost"))
	world.set_tutorial_enabled(_tutorial_needed(SaveData.is_first_run(), int(SaveData.data.get("total_runs", 0)), int(SaveData.data.get("total_deliveries", 0))))
	get_tree().root.size_changed.connect(_apply_safe_area)
	call_deferred("_apply_safe_area")
	_show_menu()


func _register_actions() -> void:
	_add_action_keys("move_left", [KEY_LEFT, KEY_A])
	_add_action_keys("move_right", [KEY_RIGHT, KEY_D])
	_add_action_keys("jump", [KEY_UP, KEY_W, KEY_SPACE])
	_add_action_keys("slide", [KEY_DOWN, KEY_S])
	_add_action_keys("pause", [KEY_ESCAPE, KEY_P])
	_add_action_keys("deploy_board", [KEY_Q])
	_add_joypad_button("deploy_board", JOY_BUTTON_Y)
	_add_joypad_button("move_left", JOY_BUTTON_DPAD_LEFT)
	_add_joypad_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_joypad_button("move_right", JOY_BUTTON_DPAD_RIGHT)
	_add_joypad_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_joypad_button("jump", JOY_BUTTON_DPAD_UP)
	_add_joypad_axis("jump", JOY_AXIS_LEFT_Y, -1.0)
	_add_joypad_button("jump", JOY_BUTTON_A)
	_add_joypad_button("slide", JOY_BUTTON_DPAD_DOWN)
	_add_joypad_axis("slide", JOY_AXIS_LEFT_Y, 1.0)
	_add_joypad_button("slide", JOY_BUTTON_B)
	_add_joypad_button("pause", JOY_BUTTON_START)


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


func _add_joypad_button(action: String, button: JoyButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event_v: Variant in InputMap.action_get_events(action):
		var event: InputEvent = event_v as InputEvent
		if event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == button:
			return
	var joy_event := InputEventJoypadButton.new()
	joy_event.device = -1
	joy_event.button_index = button
	joy_event.pressed = true
	InputMap.action_add_event(action, joy_event)


func _add_joypad_axis(action: String, axis: JoyAxis, axis_value: float) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for event_v: Variant in InputMap.action_get_events(action):
		var event: InputEvent = event_v as InputEvent
		if event is InputEventJoypadMotion and (event as InputEventJoypadMotion).axis == axis and is_equal_approx((event as InputEventJoypadMotion).axis_value, axis_value):
			return
	var joy_event := InputEventJoypadMotion.new()
	joy_event.device = -1
	joy_event.axis = axis
	joy_event.axis_value = axis_value
	InputMap.action_add_event(action, joy_event)


func _connect_world() -> void:
	world.delivery_made.connect(_on_delivery_made)
	world.food_collected.connect(_on_food_collected)
	world.bonus_money.connect(_on_bonus_money)
	world.key_gained.connect(_on_key_gained)
	world.feedback.connect(_on_world_feedback)
	world.run_finished.connect(_on_run_finished)


func _on_save_changed() -> void:
	_check_missions_rewarded()
	_refresh_menu_labels()
	if screen == Screen.SHOP:
		_refresh_shop()
	if screen == Screen.COLLECTION:
		_refresh_collection()
	if screen == Screen.MISSIONS:
		_refresh_missions()
	if screen == Screen.BADGES:
		_refresh_badges()


func _check_missions_rewarded() -> void:
	if _checking_missions:
		return
	_checking_missions = true
	var completed: Array = SaveData.check_missions()
	_checking_missions = false
	if completed.is_empty():
		return
	var total_money: int = 0
	var total_keys: int = 0
	for def_v: Variant in completed:
		var def: Dictionary = def_v as Dictionary
		total_money += int(def.get("reward", 0))
		total_keys += int(def.get("keys", 0))
	if screen == Screen.PLAYING or screen == Screen.GAMEOVER:
		_spawn_popup("Misi selesai! +" + GameConfig.format_rupiah(total_money) + " • Kunci +" + str(total_keys))
		SoundBank.play("unlock")


func _should_record_on_background(screen_value: int, run_recorded: bool) -> bool:
	return screen_value == Screen.GAMEOVER and not run_recorded


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		SaveData.flush_pending_save()
		if screen == Screen.PLAYING:
			_pause_game()
		elif _should_record_on_background(screen, _run_recorded):
			_record_run_stats(_last_run_stats)
			revive_button.visible = false
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		SaveData.flush_pending_save()
		if screen == Screen.PLAYING:
			_pause_game()
		elif _should_record_on_background(screen, _run_recorded):
			_record_run_stats(_last_run_stats)
			revive_button.visible = false
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if screen == Screen.MENU:
			get_tree().quit()
			return
		var back := InputEventKey.new()
		back.physical_keycode = KEY_ESCAPE
		back.keycode = KEY_ESCAPE
		back.pressed = true
		_unhandled_input(back)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		var joy_event: InputEventJoypadButton = event as InputEventJoypadButton
		if not joy_event.pressed or joy_event.echo:
			return
		var synthetic_code: Key = KEY_NONE
		if joy_event.button_index == JOY_BUTTON_A:
			synthetic_code = KEY_ENTER
		elif joy_event.button_index == JOY_BUTTON_START:
			synthetic_code = KEY_ESCAPE
		elif joy_event.button_index == JOY_BUTTON_B and screen != Screen.PLAYING:
			synthetic_code = KEY_ESCAPE
		if synthetic_code == KEY_NONE:
			return
		var synthetic_event := InputEventKey.new()
		synthetic_event.physical_keycode = synthetic_code
		synthetic_event.keycode = synthetic_code
		synthetic_event.pressed = true
		_unhandled_input(synthetic_event)
		return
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
		if _is_confirm_key(code):
			var confirm_action: String = _confirm_action_for_screen(screen)
			if confirm_action == "play":
				_click()
				_on_play_pressed()
				get_viewport().set_input_as_handled()
				return
			if confirm_action == "resume":
				_click()
				_resume_game()
				get_viewport().set_input_as_handled()
				return
			if confirm_action == "restart":
				_record_run_stats(_last_run_stats)
				_click()
				_begin_run()
				get_viewport().set_input_as_handled()
				return
		if screen == Screen.MENU:
			var shortcut_action: String = _menu_shortcut_action(code)
			if shortcut_action != "":
				_click()
				match shortcut_action:
					"tour":
						_on_tour_pressed()
					"missions":
						_show_missions()
					"collection":
						_show_collection()
					"settings":
						_show_settings()
					"howto":
						_show_howto(false)
				get_viewport().set_input_as_handled()
				return
		if not is_pause:
			return
		match screen:
			Screen.PLAYING:
				_click()
				_pause_game()
			Screen.PAUSED:
				_click()
				_resume_game()
			Screen.SHOP, Screen.COLLECTION, Screen.SETTINGS, Screen.MISSIONS, Screen.ABOUT, Screen.BADGES:
				_click("back")
				_show_menu()
			Screen.HOWTO:
				if howto_from_first_run:
					_click()
					_begin_run(_pending_tour_start)
				else:
					_click("back")
					_show_menu()
			Screen.GAMEOVER:
				_record_run_stats(_last_run_stats)
				_click("back")
				_show_menu()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if reset_armed and _reset_disarm_left > 0.0:
		_reset_disarm_left -= delta
		if _reset_disarm_left <= 0.0:
			reset_armed = false
			reset_button.text = "Hapus Semua Data"
	if screen == Screen.MENU:
		_menu_time += delta
		if menu_play_button != null and menu_play_button.size.x > 0.0:
			if menu_play_button.size != _play_pivot_size:
				_play_pivot_size = menu_play_button.size
				menu_play_button.pivot_offset = menu_play_button.size * 0.5
			var pulse: float = 1.0 if _reduce_motion_on else 1.0 + 0.025 * sin(_menu_time * 3.4)
			menu_play_button.scale = Vector2.ONE * _play_scale_base * pulse
	if screen == Screen.GAMEOVER and not _gameover_done:
		_gameover_elapsed += delta
		var countup_progress: float = clampf(_gameover_elapsed / 0.6, 0.0, 1.0)
		_update_gameover_labels(countup_progress)
		if countup_progress >= 1.0:
			_gameover_done = true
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


func _apply_fonts() -> void:
	var app_theme := Theme.new()
	app_theme.default_font = FONT_BODY
	app_theme.default_font_size = 24
	theme = app_theme


func _make_label(text: String, font_size: int, color: Color = GameConfig.COL_INK, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", FONT_DISPLAY if font_size >= DISPLAY_FONT_MIN_SIZE else FONT_BODY)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _focus_style(border_color: Color = Color(0.98, 0.95, 0.84, 1.0)) -> StyleBoxFlat:
	return _style(Color(0.0, 0.0, 0.0, 0.0), 16, border_color, 5)


func _make_focusable(button: Button) -> Button:
	button.focus_mode = Control.FOCUS_ALL
	return button


func _grab_focus_first(buttons: Array) -> bool:
	for button_v: Variant in buttons:
		var button: Button = button_v as Button
		if button != null and is_instance_valid(button) and button.is_visible_in_tree():
			button.grab_focus()
			return button.has_focus()
	return false


func _release_ui_focus() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree != null and tree.root != null:
		tree.root.gui_release_focus()


func _make_menu_button_focusable(button: Button) -> void:
	_make_focusable(button)
	if not menu_focus_buttons.has(button):
		menu_focus_buttons.append(button)


func _make_button(text: String, min_height: float = 62.0) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0.0, min_height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_override("font", FONT_BODY)
	button.add_theme_font_size_override("font_size", 27)
	button.add_theme_color_override("font_color", GameConfig.COL_WHITE)
	button.add_theme_color_override("font_hover_color", GameConfig.COL_WHITE)
	button.add_theme_color_override("font_pressed_color", GameConfig.COL_WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1.0, 1.0, 1.0, 0.65))
	button.add_theme_stylebox_override("normal", _style(GameConfig.COL_TEAL, 16, GameConfig.COL_TEAL_DARK, 2))
	button.add_theme_stylebox_override("hover", _style(GameConfig.COL_TEAL.lightened(0.16), 16, GameConfig.COL_GOLD, 2))
	button.add_theme_stylebox_override("pressed", _style(GameConfig.COL_GOLD.darkened(0.08), 16, GameConfig.COL_TEAL_DARK, 2))
	button.add_theme_stylebox_override("disabled", _style(Color(0.45, 0.52, 0.55, 1.0), 16))
	button.add_theme_stylebox_override("focus", _focus_style())
	return button


func _make_gold_button(text: String, min_height: float = 62.0) -> Button:
	var button: Button = _make_button(text, min_height)
	button.add_theme_stylebox_override("normal", _style(GameConfig.COL_GOLD.darkened(0.03), 16, GameConfig.COL_TEAL_DARK, 2))
	button.add_theme_stylebox_override("focus", _focus_style(GameConfig.COL_TEAL_DARK))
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
	var money_row := HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 8)
	money_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var coin_icon := MenuIcon.new("coin", GameConfig.COL_GOLD, GameConfig.COL_CREAM)
	coin_icon.custom_minimum_size = Vector2(34.0, 34.0)
	money_row.add_child(coin_icon)
	money_row.add_child(money_label)
	top_vbox.add_child(money_row)
	var package_row := HBoxContainer.new()
	package_row.add_theme_constant_override("separation", 8)
	package_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box_icon := MenuIcon.new("box", GameConfig.COL_BROWN, GameConfig.COL_BROWN_DARK)
	box_icon.custom_minimum_size = Vector2(34.0, 34.0)
	package_row.add_child(box_icon)
	package_row.add_child(packages_label)
	top_vbox.add_child(package_row)
	score_label = _make_label("Skor 0", 21, Color(0.55, 0.38, 0.10, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	top_vbox.add_child(score_label)
	keys_label = _make_label("Kunci 0", 21, Color(0.55, 0.38, 0.10, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	var key_row := HBoxContainer.new()
	key_row.add_theme_constant_override("separation", 8)
	key_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var key_icon := MenuIcon.new("key", GameConfig.COL_GOLD, GameConfig.COL_CREAM)
	key_icon.custom_minimum_size = Vector2(34.0, 26.0)
	key_row.add_child(key_icon)
	key_row.add_child(keys_label)
	top_vbox.add_child(key_row)

	map_label = _make_label("", 20, GameConfig.COL_CREAM)
	map_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	map_label.offset_left = -240.0
	map_label.offset_right = 240.0
	map_label.offset_top = 236.0
	map_label.offset_bottom = 266.0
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

	board_button = _make_button("Papan", 50.0)
	board_button.custom_minimum_size = Vector2(150.0, 64.0)
	board_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	board_button.offset_left = -166.0
	board_button.offset_right = -16.0
	board_button.offset_top = -182.0
	board_button.offset_bottom = -118.0
	board_button.pressed.connect(func() -> void:
		world.try_deploy_board()
	)
	hud_root.add_child(board_button)

	powerup_pill = Panel.new()
	powerup_pill.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	powerup_pill.offset_left = -412.0
	powerup_pill.offset_right = -8.0
	powerup_pill.offset_top = 272.0
	powerup_pill.offset_bottom = 352.0
	powerup_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	powerup_pill.add_theme_stylebox_override("panel", _pill_style())
	powerup_pill.visible = false
	hud_root.add_child(powerup_pill)

	powerup_label = _make_label("", 21, GameConfig.COL_GOLD_LIGHT, HORIZONTAL_ALIGNMENT_RIGHT)
	powerup_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	powerup_label.offset_left = -400.0
	powerup_label.offset_right = -16.0
	powerup_label.offset_top = 280.0
	powerup_label.offset_bottom = 344.0
	powerup_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	powerup_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	powerup_label.add_theme_constant_override("outline_size", 6)
	powerup_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.85))
	hud_root.add_child(powerup_label)

	delivery_pill = Panel.new()
	delivery_pill.set_anchors_preset(Control.PRESET_CENTER_TOP)
	delivery_pill.offset_left = -330.0
	delivery_pill.offset_right = 330.0
	delivery_pill.offset_top = 356.0
	delivery_pill.offset_bottom = 414.0
	delivery_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	delivery_pill.add_theme_stylebox_override("panel", _pill_style())
	delivery_pill.visible = false
	hud_root.add_child(delivery_pill)

	delivery_label = _make_label("", 29, GameConfig.COL_GOLD_LIGHT)
	delivery_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	delivery_label.offset_left = -320.0
	delivery_label.offset_right = 320.0
	delivery_label.offset_top = 360.0
	delivery_label.offset_bottom = 406.0
	delivery_label.add_theme_constant_override("outline_size", 8)
	delivery_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.90))
	hud_root.add_child(delivery_label)

	banner_label = _make_label("", 30, GameConfig.COL_CREAM)
	banner_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	banner_label.offset_left = -330.0
	banner_label.offset_right = 330.0
	banner_label.offset_top = 360.0
	banner_label.offset_bottom = 406.0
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


class MenuIcon:
	extends Control

	var kind: String = ""
	var icon_color: Color = Color.WHITE
	var bg_color: Color = Color.BLACK

	func _init(p_kind: String, p_color: Color, p_bg: Color) -> void:
		kind = p_kind
		icon_color = p_color
		bg_color = p_bg
		custom_minimum_size = Vector2(30.0, 30.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.36
		match kind:
			"play":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-r * 0.62, -r * 0.78),
					c + Vector2(r * 0.85, 0.0),
					c + Vector2(-r * 0.62, r * 0.78),
				]), icon_color)
			"coin":
				draw_circle(c, r, icon_color)
				draw_circle(c, r * 0.52, bg_color)
				draw_circle(c, r * 0.20, icon_color)
			"box":
				draw_rect(Rect2(c.x - r * 0.8, c.y - r * 0.62, r * 1.6, r * 1.24), icon_color)
				draw_line(c + Vector2(0.0, -r * 0.62), c + Vector2(0.0, r * 0.62), bg_color, 2.5)
				draw_line(c + Vector2(-r * 0.8, -r * 0.1), c + Vector2(r * 0.8, -r * 0.1), bg_color, 2.5)
			"shop":
				draw_arc(c + Vector2(0.0, -r * 0.25), r * 0.42, PI, TAU, 16, icon_color, 2.5)
				draw_rect(Rect2(c.x - r * 0.8, c.y - r * 0.3, r * 1.6, r * 1.25), icon_color)
				draw_circle(c + Vector2(0.0, r * 0.28), r * 0.16, bg_color)
			"collection":
				draw_colored_polygon(PackedVector2Array([
					c + Vector2(-r, -r * 0.7),
					c + Vector2(0.0, -r * 0.42),
					c + Vector2(r, -r * 0.7),
					c + Vector2(r, r * 0.7),
					c + Vector2(0.0, r * 0.42),
					c + Vector2(-r, r * 0.7),
				]), icon_color)
				draw_line(c + Vector2(0.0, -r * 0.42), c + Vector2(0.0, r * 0.42), bg_color, 2.5)
			"key":
				draw_arc(c + Vector2(-r * 0.45, 0.0), r * 0.52, 0.0, TAU, 20, icon_color, 3.5)
				draw_line(c + Vector2(-r * 0.05, 0.0), c + Vector2(r * 1.05, 0.0), icon_color, 3.5)
				draw_line(c + Vector2(r * 0.55, 0.0), c + Vector2(r * 0.55, r * 0.42), icon_color, 3.5)
				draw_line(c + Vector2(r * 0.9, 0.0), c + Vector2(r * 0.9, r * 0.42), icon_color, 3.5)
			"mission":
				draw_arc(c, r * 0.95, 0.0, TAU, 24, icon_color, 3.0)
				draw_arc(c, r * 0.58, 0.0, TAU, 20, icon_color, 3.0)
				draw_circle(c, r * 0.22, icon_color)
			"settings":
				for i: int in 6:
					var angle: float = TAU * float(i) / 6.0
					var direction: Vector2 = Vector2(cos(angle), sin(angle))
					draw_line(c + direction * r * 0.55, c + direction * r * 1.18, icon_color, 4.0)
				draw_circle(c, r * 0.68, icon_color)
				draw_circle(c, r * 0.30, bg_color)
			"info":
				draw_arc(c, r * 0.8, 0.0, TAU, 32, icon_color, 3.0)
				draw_circle(c + Vector2(0.0, -r * 0.42), r * 0.13, icon_color)
				draw_line(c + Vector2(0.0, -r * 0.12), c + Vector2(0.0, r * 0.48), icon_color, 3.5)


func _make_chip(text_color: Color) -> Array:
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", _style(Color(0.985, 0.965, 0.925, 0.92), 14, GameConfig.COL_GOLD, 2))
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	chip.add_child(margin)
	var label: Label = _make_label("", 20, text_color)
	margin.add_child(label)
	return [chip, label]


func _make_icon_button(text: String, kind: String, gold: bool, min_height: float, font_size: int = 24) -> Button:
	var button: Button = _make_gold_button("", min_height) if gold else _make_button("", min_height)
	var icon_color: Color = GameConfig.COL_TEAL_DARK if gold else GameConfig.COL_CREAM
	var bg_color: Color = GameConfig.COL_GOLD.darkened(0.03) if gold else GameConfig.COL_TEAL
	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 10)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := MenuIcon.new(kind, icon_color, bg_color)
	hbox.add_child(icon)
	var label: Label = _make_label(text, font_size, icon_color)
	hbox.add_child(label)
	button.add_child(hbox)
	return button


func _connect_press_anim(button: Button, is_main: bool) -> void:
	if is_main:
		button.button_down.connect(func() -> void:
			var tw: Tween = create_tween()
			tw.tween_property(self, "_play_scale_base", 0.92, 0.07)
		)
		button.button_up.connect(func() -> void:
			var tw2: Tween = create_tween()
			tw2.tween_property(self, "_play_scale_base", 1.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)
	else:
		button.button_down.connect(func() -> void:
			var tw3: Tween = create_tween()
			tw3.tween_property(button, "scale", Vector2(0.94, 0.94), 0.07)
		)
		button.button_up.connect(func() -> void:
			var tw4: Tween = create_tween()
			tw4.tween_property(button, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		)


func _make_scrim(top_alpha: float, bottom_alpha: float) -> TextureRect:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.05, 0.14, 0.17, top_alpha))
	gradient.set_color(1, Color(0.05, 0.14, 0.17, bottom_alpha))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	texture.width = 4
	texture.height = 256
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _build_menu() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.visible = false
	ui_layer.add_child(root)
	panels["menu"] = root
	var top_scrim: TextureRect = _make_scrim(0.32, 0.0)
	top_scrim.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_scrim.offset_bottom = 430.0
	root.add_child(top_scrim)
	var bottom_scrim: TextureRect = _make_scrim(0.0, 0.40)
	bottom_scrim.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_scrim.offset_top = -330.0
	root.add_child(bottom_scrim)
	var wallet_parts: Array = _make_chip(Color(0.55, 0.38, 0.10, 1.0))
	menu_wallet_chip = wallet_parts[0] as PanelContainer
	menu_wallet_label = wallet_parts[1] as Label
	menu_wallet_chip.position = Vector2(16.0, 16.0)
	root.add_child(menu_wallet_chip)
	var best_parts: Array = _make_chip(GameConfig.COL_TEAL_DARK)
	menu_best_chip = best_parts[0] as PanelContainer
	menu_best_label = best_parts[1] as Label
	menu_best_chip.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_best_chip.offset_left = -284.0
	menu_best_chip.offset_right = -16.0
	menu_best_chip.offset_top = 16.0
	menu_best_chip.offset_bottom = 58.0
	root.add_child(menu_best_chip)
	menu_logo_rect = TextureRect.new()
	var logo_texture: Texture2D = load("res://assets/branding/serantau-logo.png") as Texture2D
	if logo_texture != null:
		menu_logo_rect.texture = logo_texture
	menu_logo_rect.set_anchors_preset(Control.PRESET_CENTER_TOP)
	menu_logo_rect.offset_left = -300.0
	menu_logo_rect.offset_right = 300.0
	menu_logo_rect.offset_top = 40.0
	menu_logo_rect.offset_bottom = 330.0
	menu_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	menu_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(menu_logo_rect)
	menu_play_button = _make_icon_button("MAIN", "play", true, 84.0, 32)
	_make_menu_button_focusable(menu_play_button)
	menu_play_button.set_anchors_preset(Control.PRESET_CENTER_TOP)
	menu_play_button.offset_left = -220.0
	menu_play_button.offset_right = 220.0
	menu_play_button.offset_top = 344.0
	menu_play_button.offset_bottom = 428.0
	menu_play_button.pressed.connect(func() -> void:
		_click()
		_on_play_pressed()
	)
	_connect_press_anim(menu_play_button, true)
	root.add_child(menu_play_button)
	menu_secondary_grid = GridContainer.new()
	menu_secondary_grid.columns = 2
	menu_secondary_grid.set_anchors_preset(Control.PRESET_CENTER_TOP)
	menu_secondary_grid.offset_left = -290.0
	menu_secondary_grid.offset_right = 290.0
	menu_secondary_grid.offset_top = 444.0
	menu_secondary_grid.offset_bottom = 632.0
	menu_secondary_grid.add_theme_constant_override("h_separation", 10)
	menu_secondary_grid.add_theme_constant_override("v_separation", 10)
	menu_secondary_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(menu_secondary_grid)
	var howto_button: Button = _make_icon_button("Cara Bermain", "info", false, 56.0, 22)
	howto_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	howto_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	howto_button.pressed.connect(func() -> void:
		_click()
		_show_howto(false)
	)
	_connect_press_anim(howto_button, false)
	menu_secondary_grid.add_child(howto_button)
	var shop_button: Button = _make_icon_button("Toko", "shop", false, 56.0, 22)
	shop_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_button.pressed.connect(func() -> void:
		_click()
		_show_shop()
	)
	_connect_press_anim(shop_button, false)
	menu_secondary_grid.add_child(shop_button)
	var collection_button: Button = _make_icon_button("Koleksi Oleh-oleh", "collection", false, 56.0, 22)
	collection_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	collection_button.pressed.connect(func() -> void:
		_click()
		_show_collection()
	)
	_connect_press_anim(collection_button, false)
	menu_secondary_grid.add_child(collection_button)
	var settings_button: Button = _make_icon_button("Pengaturan", "settings", false, 56.0, 22)
	settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_button.pressed.connect(func() -> void:
		_click()
		_show_settings()
	)
	_connect_press_anim(settings_button, false)
	menu_secondary_grid.add_child(settings_button)
	var missions_button: Button = _make_icon_button("Misi", "mission", false, 56.0, 22)
	missions_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	missions_button.size_flags_vertical = Control.SIZE_EXPAND_FILL
	missions_button.pressed.connect(func() -> void:
		_click()
		_show_missions()
	)
	_connect_press_anim(missions_button, false)
	menu_secondary_grid.add_child(missions_button)
	var tour_button_menu: Button = _make_icon_button("Tur Nusantara", "mission", false, 56.0, 22)
	tour_button_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tour_button_menu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tour_button_menu.pressed.connect(func() -> void:
		_click()
		_on_tour_pressed()
	)
	_connect_press_anim(tour_button_menu, false)
	menu_secondary_grid.add_child(tour_button_menu)
	for menu_button: Button in [howto_button, shop_button, collection_button, settings_button, missions_button, tour_button_menu]:
		_make_menu_button_focusable(menu_button)
	menu_tagline_label = _make_label("Tiga jalur. Tumpuk paket. Antar sampai tujuan.  •  v" + GameConfig.GAME_VERSION, 20, GameConfig.COL_CREAM)
	menu_tagline_label.add_theme_constant_override("outline_size", 6)
	menu_tagline_label.add_theme_color_override("font_outline_color", Color(0.04, 0.13, 0.16, 0.85))
	menu_tagline_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	menu_tagline_label.offset_left = -340.0
	menu_tagline_label.offset_right = 340.0
	menu_tagline_label.offset_top = 650.0
	menu_tagline_label.offset_bottom = 686.0
	root.add_child(menu_tagline_label)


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
	pause_stats_label = _make_label("", 24, GameConfig.COL_TEAL_DARK)
	vbox.add_child(pause_stats_label)
	pause_resume_button = _make_gold_button("Lanjut")
	pause_resume_button.pressed.connect(func() -> void:
		_click()
		_resume_game()
	)
	vbox.add_child(pause_resume_button)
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
	for pause_button_item: Button in [pause_resume_button, restart_button, menu_button]:
		_make_focusable(pause_button_item)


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
	revive_button = _make_gold_button("Hidupkan Lagi (1 Kunci)", 62.0)
	revive_button.visible = false
	revive_button.pressed.connect(_on_revive_pressed)
	vbox.add_child(revive_button)
	gameover_again_button = _make_gold_button("Main Lagi", 68.0)
	gameover_again_button.pressed.connect(func() -> void:
		_record_run_stats(_last_run_stats)
		_click()
		_begin_run()
	)
	vbox.add_child(gameover_again_button)
	var menu_button: Button = _make_button("Menu Utama")
	menu_button.pressed.connect(func() -> void:
		_record_run_stats(_last_run_stats)
		_click("back")
		_show_menu()
	)
	vbox.add_child(menu_button)
	for gameover_button: Button in [revive_button, gameover_again_button, menu_button]:
		_make_focusable(gameover_button)


func _on_revive_pressed() -> void:
	if screen != Screen.GAMEOVER:
		return
	if not SaveData.spend_key():
		revive_button.visible = false
		return
	_release_ui_focus()
	_revived_this_run = true
	revive_button.visible = false
	SoundBank.set_music_suspended(false)
	SoundBank.apply_volumes()
	world.revive_run()
	screen = Screen.PLAYING
	_apply_screen_keep_on()
	hud_root.visible = true
	_show_only("")


class CourierPreview:
	extends Control

	var uniform_color: Color = Color(0.071, 0.200, 0.231, 1.0)
	var uniform_accent: Color = Color(0.722, 0.537, 0.231, 1.0)
	var bag_color: Color = Color(0.720, 0.530, 0.320, 1.0)
	var bag_accent: Color = Color(0.976, 0.953, 0.902, 1.0)
	var cap_color: Color = Color(0.722, 0.537, 0.231, 1.0)
	var cap_accent: Color = Color(0.071, 0.200, 0.231, 1.0)
	var board_color: Color = Color(0.071, 0.200, 0.231, 1.0)
	var board_accent: Color = Color(0.722, 0.537, 0.231, 1.0)
	var courier_style: String = "cap"
	var courier_skin: Color = Color(0.91, 0.71, 0.55, 1.0)
	var courier_accent: Color = Color(0.722, 0.537, 0.231, 1.0)
	var _bob_time: float = 0.0

	func _init() -> void:
		custom_minimum_size = Vector2(150.0, 140.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if SaveData.setting_enabled("reduce_motion"):
			return
		_bob_time += delta
		queue_redraw()

	func _draw() -> void:
		var s: float = size.x / 120.0
		var c: Vector2 = size * 0.5
		if not SaveData.setting_enabled("reduce_motion"):
			c.y += sin(_bob_time * 2.4) * 3.0 * s
		var skin: Color = courier_skin
		draw_line(c + Vector2(-24.0 * s, 0.0), c + Vector2(-33.0 * s, 30.0 * s), uniform_color, 9.0 * s)
		draw_line(c + Vector2(24.0 * s, 0.0), c + Vector2(33.0 * s, 30.0 * s), uniform_color, 9.0 * s)
		draw_rect(Rect2(c.x - 26.0 * s, c.y - 6.0 * s, 52.0 * s, 48.0 * s), uniform_color)
		draw_line(c + Vector2(-24.0 * s, -2.0 * s), c + Vector2(24.0 * s, -2.0 * s), uniform_accent, 5.0 * s)
		draw_rect(Rect2(c.x - 16.0 * s, c.y + 10.0 * s, 32.0 * s, 30.0 * s), bag_color)
		draw_line(c + Vector2(-16.0 * s, c.y + 20.0 * s), c + Vector2(16.0 * s, c.y + 20.0 * s), bag_accent, 3.5 * s)
		draw_circle(c + Vector2(0.0, -24.0 * s), 15.0 * s, skin)
		if courier_style == "hijab":
			draw_arc(c + Vector2(0.0, -24.0 * s), 16.0 * s, PI * 0.92, PI * 2.08, 20, courier_accent, 7.0 * s)
			draw_line(c + Vector2(-15.0 * s, -20.0 * s), c + Vector2(-20.0 * s, 4.0 * s), courier_accent, 6.0 * s)
			draw_line(c + Vector2(15.0 * s, -20.0 * s), c + Vector2(20.0 * s, 4.0 * s), courier_accent, 6.0 * s)
		else:
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-16.0 * s, -30.0 * s),
				c + Vector2(16.0 * s, -30.0 * s),
				c + Vector2(9.0 * s, -42.0 * s),
				c + Vector2(-9.0 * s, -42.0 * s),
			]), cap_color)
			draw_line(c + Vector2(-17.0 * s, -29.0 * s), c + Vector2(17.0 * s, -29.0 * s), cap_accent, 4.0 * s)
			if courier_style == "bun":
				draw_circle(c + Vector2(-13.0 * s, -38.0 * s), 6.0 * s, Color(0.16, 0.10, 0.08, 1.0))
			elif courier_style == "ponytail":
				draw_line(c + Vector2(-11.0 * s, -36.0 * s), c + Vector2(-19.0 * s, -8.0 * s), Color(0.16, 0.10, 0.08, 1.0), 6.0 * s)
		draw_set_transform(c + Vector2(0.0, 34.0 * s), 0.0, Vector2(34.0 * s, 7.0 * s))
		draw_circle(Vector2.ZERO, 1.0, board_color)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_line(c + Vector2(-24.0 * s, 34.0 * s), c + Vector2(24.0 * s, 34.0 * s), board_accent, 3.0 * s)


class FoodIcon:
	extends Control

	var kind: String = ""
	var dim: bool = false

	func _init(p_kind: String, p_dim: bool) -> void:
		kind = p_kind
		dim = p_dim
		custom_minimum_size = Vector2(0.0, 76.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func uses_food_silhouette() -> bool:
		return kind in ["bukittinggi", "jakarta", "surabaya", "yogyakarta", "bandung", "semarang", "palembang", "makassar", "bali", "lombok", "medan", "solo", "pontianak"]


	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var u: float = minf(size.x, size.y)
		if dim and not uses_food_silhouette():
			var mystery: Color = Color(0.55, 0.52, 0.46, 1.0)
			var box := Rect2(c.x - u * 0.42, c.y - u * 0.32, u * 0.84, u * 0.64)
			draw_rect(box, mystery, false, 3.0)
			draw_line(box.position + Vector2(0.0, u * 0.18), box.position + Vector2(box.size.x, u * 0.18), mystery, 2.5)
			draw_line(c + Vector2(0.0, -u * 0.32), c + Vector2(0.0, u * 0.32), mystery, 2.5)
			draw_arc(c + Vector2(0.0, -u * 0.06), u * 0.11, PI, TAU, 16, mystery, 3.5)
			draw_line(c + Vector2(u * 0.11, -u * 0.06), c + Vector2(0.0, u * 0.05), mystery, 3.5)
			draw_circle(c + Vector2(0.0, u * 0.13), u * 0.035, mystery)
		elif kind == "yogyakarta":
			draw_set_transform(c + Vector2(0.0, u * 0.10), 0.0, Vector2(u * 0.42, u * 0.24))
			draw_circle(Vector2.ZERO, 1.0, Color(0.30, 0.20, 0.16, 1.0) if not dim else Color(0.65, 0.62, 0.58, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for chunk_i: int in 5:
				var chunk_center: Vector2 = c + Vector2((float(chunk_i) - 2.0) * u * 0.13, -u * 0.08 + float(chunk_i % 2) * u * 0.07)
				draw_circle(chunk_center, u * 0.085, Color(0.78, 0.48, 0.20, 1.0) if not dim else Color(0.72, 0.70, 0.66, 1.0))
			draw_circle(c + Vector2(u * 0.20, -u * 0.10), u * 0.10, Color(0.98, 0.94, 0.82, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
		elif kind == "bandung":
			draw_set_transform(c + Vector2(0.0, u * 0.14), 0.0, Vector2(u * 0.44, u * 0.20))
			draw_circle(Vector2.ZERO, 1.0, Color(0.92, 0.90, 0.84, 1.0) if not dim else Color(0.68, 0.66, 0.62, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for fritter_i: int in 3:
				var fritter_center: Vector2 = c + Vector2((float(fritter_i) - 1.0) * u * 0.20, -u * 0.06 + float(fritter_i % 2) * u * 0.08)
				draw_circle(fritter_center, u * 0.13, Color(0.82, 0.52, 0.20, 1.0) if not dim else Color(0.72, 0.70, 0.66, 1.0))
				draw_circle(fritter_center + Vector2(u * 0.04, -u * 0.04), u * 0.055, Color(0.62, 0.36, 0.16, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
			draw_polyline(PackedVector2Array([
				c + Vector2(-u * 0.30, -u * 0.16),
				c + Vector2(-u * 0.10, -u * 0.02),
				c + Vector2(u * 0.12, -u * 0.14),
				c + Vector2(u * 0.30, -u * 0.02),
			]), Color(0.55, 0.28, 0.12, 1.0) if not dim else Color(0.70, 0.68, 0.64, 1.0), u * 0.035)
		elif kind == "semarang":
			draw_set_transform(c, -0.45, Vector2(u * 0.42, u * 0.15))
			draw_circle(Vector2.ZERO, 1.0, Color(0.94, 0.84, 0.62, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(-u * 0.24, u * 0.10), -0.45, Vector2(u * 0.07, u * 0.13))
			draw_circle(Vector2.ZERO, 1.0, Color(0.72, 0.48, 0.24, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(u * 0.24, -u * 0.10), -0.45, Vector2(u * 0.07, u * 0.13))
			draw_circle(Vector2.ZERO, 1.0, Color(0.72, 0.48, 0.24, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_line(c + Vector2(-u * 0.16, u * 0.07), c + Vector2(u * 0.16, -u * 0.07), Color(0.35, 0.62, 0.30, 1.0) if not dim else Color(0.76, 0.74, 0.70, 1.0), u * 0.035)
			draw_circle(c + Vector2(u * 0.28, u * 0.18), u * 0.09, Color(0.62, 0.34, 0.16, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
		elif kind == "palembang":
			draw_set_transform(c + Vector2(0.0, u * 0.16), 0.0, Vector2(u * 0.44, u * 0.18))
			draw_circle(Vector2.ZERO, 1.0, Color(0.92, 0.90, 0.84, 1.0) if not dim else Color(0.68, 0.66, 0.62, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for slice_i: int in 3:
				var slice_center: Vector2 = c + Vector2((float(slice_i) - 1.0) * u * 0.21, -u * 0.04 + float(slice_i % 2) * u * 0.07)
				draw_set_transform(slice_center, -0.3 + float(slice_i) * 0.25, Vector2(u * 0.15, u * 0.10))
				draw_circle(Vector2.ZERO, 1.0, Color(0.90, 0.72, 0.48, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				draw_circle(slice_center, u * 0.035, Color(0.72, 0.48, 0.24, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
			draw_polyline(PackedVector2Array([
				c + Vector2(-u * 0.28, -u * 0.14),
				c + Vector2(-u * 0.08, -u * 0.03),
				c + Vector2(u * 0.14, -u * 0.12),
				c + Vector2(u * 0.30, -u * 0.02),
			]), Color(0.42, 0.24, 0.14, 1.0) if not dim else Color(0.70, 0.68, 0.64, 1.0), u * 0.035)
			for cucumber_i: int in 3:
				draw_circle(c + Vector2((float(cucumber_i) - 1.0) * u * 0.12, u * 0.13), u * 0.035, Color(0.45, 0.70, 0.35, 1.0) if not dim else Color(0.76, 0.74, 0.70, 1.0))
		elif kind == "makassar":
			draw_set_transform(c + Vector2(0.0, u * 0.10), 0.0, Vector2(u * 0.42, u * 0.24))
			draw_circle(Vector2.ZERO, 1.0, Color(0.38, 0.50, 0.58, 1.0) if not dim else Color(0.66, 0.68, 0.66, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(0.0, u * 0.03), 0.0, Vector2(u * 0.35, u * 0.16))
			draw_circle(Vector2.ZERO, 1.0, Color(0.80, 0.62, 0.38, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for ketupat_i: int in 3:
				var ketupat_center: Vector2 = c + Vector2((float(ketupat_i) - 1.0) * u * 0.17, -u * 0.08)
				draw_set_transform(ketupat_center, PI * 0.25, Vector2(u * 0.075, u * 0.075))
				draw_circle(Vector2.ZERO, 1.0, Color(0.94, 0.90, 0.78, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for shallot_i: int in 4:
				draw_circle(c + Vector2((float(shallot_i) - 1.5) * u * 0.11, u * 0.045), u * 0.022, Color(0.55, 0.32, 0.16, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
		elif kind == "bali":
			draw_set_transform(c + Vector2(0.0, u * 0.18), 0.0, Vector2(u * 0.44, u * 0.16))
			draw_circle(Vector2.ZERO, 1.0, Color(0.92, 0.90, 0.84, 1.0) if not dim else Color(0.68, 0.66, 0.62, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for skewer_i: int in 3:
				var skewer_base: Vector2 = c + Vector2(-u * 0.22 + float(skewer_i) * u * 0.16, u * 0.14 - float(skewer_i) * u * 0.03)
				var skewer_tip: Vector2 = skewer_base + Vector2(u * 0.20, -u * 0.34)
				draw_line(skewer_base, skewer_tip, Color(0.62, 0.42, 0.22, 1.0) if not dim else Color(0.72, 0.70, 0.66, 1.0), u * 0.028)
				for meat_i: int in 3:
					var meat_t: float = 0.30 + float(meat_i) * 0.22
					var meat_pos: Vector2 = skewer_base.lerp(skewer_tip, meat_t)
					draw_set_transform(meat_pos, -0.9, Vector2(u * 0.075, u * 0.050))
					draw_circle(Vector2.ZERO, 1.0, Color(0.78, 0.48, 0.24, 1.0) if not dim else Color(0.76, 0.74, 0.70, 1.0))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_circle(c + Vector2(u * 0.30, u * 0.14), u * 0.075, Color(0.55, 0.30, 0.16, 1.0) if not dim else Color(0.72, 0.70, 0.66, 1.0))
		elif kind == "lombok":
			draw_set_transform(c + Vector2(0.0, u * 0.16), 0.0, Vector2(u * 0.44, u * 0.17))
			draw_circle(Vector2.ZERO, 1.0, Color(0.92, 0.90, 0.84, 1.0) if not dim else Color(0.68, 0.66, 0.62, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(-u * 0.04, -u * 0.02), -0.35, Vector2(u * 0.24, u * 0.13))
			draw_circle(Vector2.ZERO, 1.0, Color(0.72, 0.42, 0.20, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_line(c + Vector2(u * 0.10, -u * 0.08), c + Vector2(u * 0.26, -u * 0.18), Color(0.55, 0.34, 0.18, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0), u * 0.045)
			draw_circle(c + Vector2(u * 0.03, -u * 0.10), u * 0.055, Color(0.80, 0.50, 0.26, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
			for sambal_i: int in 4:
				draw_circle(c + Vector2((float(sambal_i) - 1.5) * u * 0.10, u * 0.10), u * 0.030, Color(0.82, 0.24, 0.16, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
			for greens_i: int in 3:
				draw_circle(c + Vector2(-u * 0.18 + float(greens_i) * u * 0.07, u * 0.12), u * 0.038, Color(0.40, 0.66, 0.32, 1.0) if not dim else Color(0.76, 0.74, 0.70, 1.0))
		elif kind == "medan":
			draw_set_transform(c + Vector2(0.0, u * 0.16), 0.0, Vector2(u * 0.44, u * 0.17))
			draw_circle(Vector2.ZERO, 1.0, Color(0.92, 0.90, 0.84, 1.0) if not dim else Color(0.68, 0.66, 0.62, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(0.0, -u * 0.02), 0.0, Vector2(u * 0.32, u * 0.20))
			draw_circle(Vector2.ZERO, 1.0, Color(0.90, 0.66, 0.28, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for hole_row: int in 3:
				for hole_col: int in 5:
					var hole_pos: Vector2 = c + Vector2((float(hole_col) - 2.0) * u * 0.11, -u * 0.10 + float(hole_row) * u * 0.08)
					if absf(hole_pos.x - c.x) < u * 0.30 and absf(hole_pos.y - c.y) < u * 0.16:
						draw_circle(hole_pos, u * 0.026, Color(0.62, 0.40, 0.16, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
		elif kind == "solo":
			draw_set_transform(c + Vector2(0.0, u * 0.10), 0.0, Vector2(u * 0.42, u * 0.24))
			draw_circle(Vector2.ZERO, 1.0, Color(0.48, 0.58, 0.66, 1.0) if not dim else Color(0.66, 0.68, 0.66, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(0.0, u * 0.03), 0.0, Vector2(u * 0.35, u * 0.16))
			draw_circle(Vector2.ZERO, 1.0, Color(0.88, 0.80, 0.62, 1.0) if not dim else Color(0.74, 0.72, 0.68, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_circle(c + Vector2(-u * 0.12, -u * 0.04), u * 0.075, Color(0.78, 0.58, 0.34, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
			draw_circle(c + Vector2(u * 0.10, -u * 0.06), u * 0.065, Color(0.97, 0.94, 0.84, 1.0) if not dim else Color(0.82, 0.80, 0.76, 1.0))
			draw_circle(c + Vector2(u * 0.10, -u * 0.06), u * 0.032, Color(0.92, 0.62, 0.22, 1.0) if not dim else Color(0.86, 0.84, 0.80, 1.0))
			for mushroom_i: int in 3:
				draw_circle(c + Vector2((float(mushroom_i) - 1.0) * u * 0.13, u * 0.05), u * 0.045, Color(0.62, 0.48, 0.34, 1.0) if not dim else Color(0.82, 0.80, 0.76, 1.0))
			for celery_i: int in 3:
				draw_circle(c + Vector2((float(celery_i) - 1.0) * u * 0.09, -u * 0.13), u * 0.028, Color(0.42, 0.68, 0.32, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
		elif kind == "pontianak":
			draw_set_transform(c + Vector2(0.0, u * 0.16), 0.0, Vector2(u * 0.44, u * 0.17))
			draw_circle(Vector2.ZERO, 1.0, Color(0.92, 0.90, 0.84, 1.0) if not dim else Color(0.68, 0.66, 0.62, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for dumpling_i: int in 3:
				var dumpling_center: Vector2 = c + Vector2((float(dumpling_i) - 1.0) * u * 0.20, -u * 0.03 + float(dumpling_i % 2) * u * 0.05)
				draw_set_transform(dumpling_center, -0.25 + float(dumpling_i) * 0.20, Vector2(u * 0.14, u * 0.085))
				draw_circle(Vector2.ZERO, 1.0, Color(0.96, 0.90, 0.76, 1.0) if not dim else Color(0.76, 0.74, 0.70, 1.0))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				draw_arc(dumpling_center + Vector2(0.0, -u * 0.015), u * 0.055, PI * 1.15, PI * 1.85, 10, Color(0.78, 0.62, 0.38, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0), u * 0.020)
			for chili_i: int in 3:
				draw_circle(c + Vector2((float(chili_i) - 1.0) * u * 0.12, u * 0.10), u * 0.024, Color(0.82, 0.28, 0.18, 1.0) if not dim else Color(0.78, 0.76, 0.72, 1.0))
		elif kind == "jakarta":
			var pan_color: Color = Color(0.45, 0.45, 0.48, 1.0) if dim else Color(0.25, 0.25, 0.28, 1.0)
			var top_color: Color = Color(0.62, 0.62, 0.62, 1.0) if dim else Color(0.95, 0.62, 0.22, 1.0)
			var egg_color: Color = Color(0.80, 0.80, 0.80, 1.0) if dim else Color(0.98, 0.96, 0.90, 1.0)
			draw_circle(c, u * 0.40, pan_color)
			draw_circle(c, u * 0.31, top_color)
			draw_circle(c + Vector2(-u * 0.08, -u * 0.05), u * 0.17, egg_color)
			draw_circle(c + Vector2(-u * 0.08, -u * 0.05), u * 0.08, Color(0.95, 0.75, 0.25, 1.0) if not dim else egg_color)
		elif kind == "surabaya":
			draw_set_transform(c + Vector2(0.0, u * 0.10), 0.0, Vector2(u * 0.42, u * 0.24))
			draw_circle(Vector2.ZERO, 1.0, Color(0.22, 0.24, 0.28, 1.0) if not dim else Color(0.62, 0.62, 0.60, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_set_transform(c + Vector2(0.0, u * 0.03), 0.0, Vector2(u * 0.34, u * 0.16))
			draw_circle(Vector2.ZERO, 1.0, Color(0.10, 0.08, 0.07, 1.0) if not dim else Color(0.72, 0.70, 0.66, 1.0))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for meat_i: int in 4:
				var meat_center: Vector2 = c + Vector2((float(meat_i) - 1.5) * u * 0.16, -u * 0.02 + float(meat_i % 2) * u * 0.07)
				draw_circle(meat_center, u * 0.07, Color(0.48, 0.30, 0.18, 1.0) if not dim else Color(0.80, 0.78, 0.74, 1.0))
			for sprout_i: int in 3:
				var sprout_base: Vector2 = c + Vector2((float(sprout_i) - 1.0) * u * 0.14, -u * 0.10)
				draw_line(sprout_base, sprout_base + Vector2(u * 0.03, -u * 0.10), Color(0.35, 0.65, 0.30, 1.0) if not dim else Color(0.76, 0.74, 0.70, 1.0), u * 0.03)
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(u * 0.22, -u * 0.22),
				c + Vector2(u * 0.38, -u * 0.10),
				c + Vector2(u * 0.24, -u * 0.06),
			]), Color(0.92, 0.78, 0.45, 1.0) if not dim else Color(0.82, 0.80, 0.76, 1.0))
		else:
			for i: int in 3:
				var chip_color: Color = Color(0.62, 0.60, 0.55, 1.0) if dim else Color(0.85 - float(i) * 0.07, 0.62 - float(i) * 0.05, 0.35, 1.0)
				var center: Vector2 = c + Vector2(float(i - 1) * u * 0.10, float(i - 1) * u * 0.13)
				draw_set_transform(center, 0.0, Vector2(u * 0.30, u * 0.13))
				draw_circle(Vector2.ZERO, 1.0, chip_color)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _add_gold_rule(vbox: VBoxContainer) -> void:
	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(0.0, 6.0)
	rule.color = GameConfig.COL_GOLD
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(rule)


func _build_shop() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["shop"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_child(_make_label("Toko Kurir", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	shop_wallet_label = _make_label("Dompet: Rp0", 24, Color(0.55, 0.38, 0.10, 1.0))
	vbox.add_child(shop_wallet_label)
	vbox.add_child(_make_label("Kosmetik dan peningkatan permanen dari hasil lari.", 19, GameConfig.COL_TEAL_DARK))
	var preview_card := PanelContainer.new()
	preview_card.add_theme_stylebox_override("panel", _style(Color(1.0, 0.99, 0.96, 1.0), 14, GameConfig.COL_GOLD, 2))
	var preview_hbox := HBoxContainer.new()
	preview_hbox.add_theme_constant_override("separation", 14)
	preview_card.add_child(preview_hbox)
	shop_preview = CourierPreview.new()
	preview_hbox.add_child(shop_preview)
	shop_equipped_label = _make_label("", 21, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	shop_equipped_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	preview_hbox.add_child(shop_equipped_label)
	vbox.add_child(preview_card)
	var filter_grid := GridContainer.new()
	filter_grid.columns = 3
	filter_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filter_grid.add_theme_constant_override("h_separation", 8)
	filter_grid.add_theme_constant_override("v_separation", 8)
	vbox.add_child(filter_grid)
	var filter_defs: Array = [["Semua", "all"], ["Kurir", "courier"], ["Papan", "board"], ["Gaya", "gear"], ["Upgrade", "upgrade"]]
	for filter_def_v: Variant in filter_defs:
		var filter_def: Array = filter_def_v as Array
		var filter_id: String = String(filter_def[1])
		var filter_button: Button = _make_button(String(filter_def[0]), 48.0)
		_make_focusable(filter_button)
		filter_button.pressed.connect(func() -> void:
			_click()
			set_shop_filter(filter_id)
		)
		shop_filter_buttons[filter_id] = filter_button
		filter_grid.add_child(filter_button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)
	shop_list = VBoxContainer.new()
	shop_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_list.add_theme_constant_override("separation", 10)
	scroll.add_child(shop_list)
	var back_button: Button = _make_gold_button("Kembali")
	_make_focusable(back_button)
	back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(back_button)


func _build_collection() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["collection"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.add_child(_make_label("Koleksi Oleh-oleh", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	collection_stats_label = _make_label("", 22, GameConfig.COL_TEAL_DARK)
	collection_stats_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(collection_stats_label)
	collection_grid = GridContainer.new()
	collection_grid.columns = 3
	collection_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	collection_grid.add_theme_constant_override("h_separation", 12)
	collection_grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(collection_grid)
	var collection_actions := HBoxContainer.new()
	collection_actions.add_theme_constant_override("separation", 10)
	vbox.add_child(collection_actions)
	var badges_button: Button = _make_gold_button("Lencana", 54.0)
	badges_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badges_button.pressed.connect(func() -> void:
		_click()
		_show_badges()
	)
	collection_actions.add_child(badges_button)
	collection_back_button = _make_gold_button("Kembali", 54.0)
	collection_back_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_make_focusable(collection_back_button)
	collection_actions.add_child(collection_back_button)
	collection_back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)


func _build_missions() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["missions"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.add_child(_make_label("Misi Kurir", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	missions_keys_label = _make_label("", 23, Color(0.55, 0.38, 0.10, 1.0))
	vbox.add_child(missions_keys_label)
	missions_list = VBoxContainer.new()
	missions_list.add_theme_constant_override("separation", 10)
	vbox.add_child(missions_list)
	tour_label = _make_label("", 21, GameConfig.COL_TEAL_DARK)
	vbox.add_child(tour_label)
	tour_button = _make_gold_button("Mulai Tur Nusantara")
	_make_focusable(tour_button)
	tour_button.pressed.connect(func() -> void:
		_click()
		_begin_run(true)
	)
	vbox.add_child(tour_button)
	var back_button: Button = _make_gold_button("Kembali")
	_make_focusable(back_button)
	back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(back_button)


func _mission_progress_fraction(progress: int, target: int) -> float:
	if target <= 0:
		return 0.0
	return clampf(float(progress) / float(target), 0.0, 1.0)


func _daily_streak_label(streak: int) -> String:
	if streak <= 0:
		return ""
	return "Streak harian: " + str(streak) + " hari"


func _tour_label_text(has_record: bool, best_score: int, area_name: String) -> String:
	if has_record:
		return "Tur minggu ini (" + area_name + "): rekor " + str(best_score)
	return "Tur minggu ini (" + area_name + "): belum ada rekor"


func _refresh_missions() -> void:
	if missions_list == null:
		return
	var perm_mult: float = SaveData.get_score_multiplier()
	var daily_text: String = _daily_streak_label(int(SaveData.data.get("daily_streak", 0)))
	missions_keys_label.text = "Kunci: " + str(SaveData.get_keys()) + "  •  Pengganda Kurir x" + str(perm_mult).trim_suffix(".0").replace(".", ",") + "  •  Misi selesai " + str(int(SaveData.data.get("completed_missions", 0))) + ("  •  " + daily_text if daily_text != "" else "")
	var tour_area_name: String = String(GameConfig.map_data(SaveData.tour_map_index()).get("name", ""))
	if tour_label != null:
		var tour_area_id: String = String(GameConfig.map_data(SaveData.tour_map_index()).get("id", ""))
		var tour_best: int = SaveData.tour_best_for_area(tour_area_id)
		tour_label.text = _tour_label_text(tour_best > 0, tour_best, tour_area_name)
	if tour_button != null:
		tour_button.text = "Mulai Tur Nusantara: " + tour_area_name
	for child: Node in missions_list.get_children():
		missions_list.remove_child(child)
		child.queue_free()
	var active: Array = SaveData.data.get("missions_active", []) as Array
	for entry_v: Variant in active:
		var entry: Dictionary = entry_v as Dictionary
		var def: Dictionary = GameConfig.mission_def(String(entry.get("id", "")))
		if def.is_empty():
			continue
		var card: PanelContainer = _card()
		missions_list.add_child(card)
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 18)
		margin.add_theme_constant_override("margin_right", 18)
		margin.add_theme_constant_override("margin_top", 12)
		margin.add_theme_constant_override("margin_bottom", 12)
		card.add_child(margin)
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		margin.add_child(row)
		row.add_child(_make_label(String(def.get("text", "")), 24, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT))
		var progress: int = SaveData.mission_progress(entry)
		var target: int = int(def.get("target", 0))
		row.add_child(_make_label(str(progress) + "/" + str(target) + "  •  Hadiah " + GameConfig.format_rupiah(int(def.get("reward", 0))) + " • " + str(int(def.get("keys", 0))) + " Kunci", 20, Color(0.30, 0.42, 0.44, 1.0), HORIZONTAL_ALIGNMENT_LEFT))
		var progress_bar := ProgressBar.new()
		progress_bar.min_value = 0.0
		progress_bar.max_value = 100.0
		progress_bar.value = _mission_progress_fraction(progress, target) * 100.0
		progress_bar.show_percentage = false
		progress_bar.custom_minimum_size = Vector2(0.0, 16.0)
		progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		progress_bar.add_theme_stylebox_override("background", _style(Color(0.84, 0.86, 0.82, 1.0), 8))
		progress_bar.add_theme_stylebox_override("fill", _style(GameConfig.COL_GOLD.darkened(0.05), 8))
		row.add_child(progress_bar)
		var reroll_button: Button = _make_button("Ganti misi", 44.0)
		reroll_button.disabled = not SaveData.can_reroll_mission()
		reroll_button.custom_minimum_size = Vector2(0.0, 44.0)
		reroll_button.pressed.connect(_on_reroll_pressed.bind(String(entry.get("id", ""))))
		_make_focusable(reroll_button)
		row.add_child(reroll_button)


func _on_reroll_pressed(mission_id: String) -> void:
	_click()
	if SaveData.reroll_mission(mission_id) != "":
		SoundBank.play("unlock")
		_refresh_missions()


func _show_missions() -> void:
	screen = Screen.MISSIONS
	hud_root.visible = false
	_show_only("missions")
	_refresh_missions()
	_grab_focus_first([tour_button])


func _make_slider_focusable(slider: HSlider) -> HSlider:
	slider.focus_mode = Control.FOCUS_ALL
	slider.add_theme_stylebox_override("focus", _focus_style(GameConfig.COL_GOLD))
	return slider


func _add_volume_row(vbox: VBoxContainer, label_text: String, key: String) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caption: Label = _make_label(label_text, 22, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	caption.custom_minimum_size = Vector2(170.0, 48.0)
	row.add_child(caption)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = SaveData.setting_float(key, 0.8) * 100.0
	_make_slider_focusable(slider)
	slider.add_theme_icon_override("grabber", _make_grabber_texture())
	slider.custom_minimum_size = Vector2(0.0, 48.0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float) -> void:
		SaveData.set_setting_float(key, value / 100.0, true)
		SoundBank.apply_volumes()
	)
	slider.drag_ended.connect(func(_changed: bool) -> void:
		SaveData.flush_pending_save()
		SoundBank.play("click")
	)
	row.add_child(slider)
	vbox.add_child(row)
	return slider


func _build_settings() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["settings"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 14)
	vbox.add_child(_make_label("Pengaturan", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	setting_music = _make_check("Musik", "music")
	setting_sfx = _make_check("Efek suara", "sfx")
	setting_vibration = _make_check("Getaran", "vibration")
	setting_flash = _make_check("Kurangi kilat petir", "reduce_flash")
	setting_motion = _make_check("Kurangi gerakan", "reduce_motion")
	setting_outline = _make_check("Outline tebal", "outline_boost")
	vbox.add_child(setting_music)
	vbox.add_child(setting_sfx)
	vbox.add_child(setting_vibration)
	vbox.add_child(setting_flash)
	vbox.add_child(setting_motion)
	vbox.add_child(setting_outline)
	music_volume_slider = _add_volume_row(vbox, "Volume musik", "music_volume")
	sfx_volume_slider = _add_volume_row(vbox, "Volume efek", "sfx_volume")
	reset_button = _make_button("Hapus Semua Data")
	_make_focusable(reset_button)
	reset_button.add_theme_stylebox_override("normal", _style(GameConfig.COL_RED.darkened(0.10), 16, GameConfig.COL_TEAL_DARK, 2))
	reset_button.pressed.connect(_on_reset_pressed)
	vbox.add_child(reset_button)
	var about_button: Button = _make_gold_button("Tentang Serantau")
	about_button.pressed.connect(func() -> void:
		_click()
		_show_about()
	)
	vbox.add_child(about_button)
	var back_button: Button = _make_gold_button("Kembali")
	_make_focusable(back_button)
	back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(back_button)


func _make_check(text: String, key: String) -> CheckBox:
	var check := CheckBox.new()
	check.text = text
	check.focus_mode = Control.FOCUS_ALL
	check.custom_minimum_size = Vector2(0.0, 58.0)
	check.add_theme_font_override("font", FONT_BODY)
	check.add_theme_font_size_override("font_size", 26)
	check.add_theme_color_override("font_color", GameConfig.COL_TEAL_DARK)
	check.add_theme_color_override("font_checked_color", GameConfig.COL_TEAL_DARK)
	check.add_theme_color_override("font_hover_color", GameConfig.COL_TEAL_DARK)
	check.add_theme_color_override("font_hover_pressed_color", GameConfig.COL_TEAL_DARK)
	check.add_theme_color_override("font_pressed_color", GameConfig.COL_TEAL_DARK)
	check.add_theme_color_override("font_focus_color", GameConfig.COL_TEAL_DARK)
	check.add_theme_color_override("font_disabled_color", Color(GameConfig.COL_TEAL_DARK, 0.5))
	_ensure_checkbox_icons()
	check.add_theme_icon_override("checked", _icon_check_checked)
	check.add_theme_icon_override("unchecked", _icon_check_unchecked)
	check.add_theme_icon_override("checked_disabled", _icon_check_checked_disabled)
	check.add_theme_icon_override("unchecked_disabled", _icon_check_unchecked_disabled)
	check.add_theme_constant_override("h_separation", 14)
	check.toggled.connect(_on_setting_toggled.bind(key))
	return check


func _ensure_checkbox_icons() -> void:
	if _icon_check_checked != null:
		return
	_icon_check_checked = _make_checkbox_texture(true, false)
	_icon_check_unchecked = _make_checkbox_texture(false, false)
	_icon_check_checked_disabled = _make_checkbox_texture(true, true)
	_icon_check_unchecked_disabled = _make_checkbox_texture(false, true)


func _make_checkbox_texture(checked: bool, disabled: bool) -> Texture2D:
	var size: int = 36
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var border_color: Color = Color(0.45, 0.52, 0.55, 0.55) if disabled else Color(GameConfig.COL_TEAL_DARK, 0.92)
	var fill_color: Color = Color(0.45, 0.52, 0.55, 0.60) if disabled else GameConfig.COL_TEAL_DARK
	var mark_color: Color = Color(GameConfig.COL_CREAM, 0.75) if disabled else GameConfig.COL_CREAM
	var point_a := Vector2(10.0, 19.0)
	var point_b := Vector2(16.0, 26.0)
	var point_c := Vector2(27.0, 11.0)
	for y: int in size:
		for x: int in size:
			var p := Vector2(float(x) + 0.5, float(y) + 0.5)
			var dist: float = _rounded_box_distance(p, float(size), 3.0, 8.0)
			var color := Color(0.0, 0.0, 0.0, 0.0)
			if checked:
				var cover: float = clampf(0.5 - dist, 0.0, 1.0)
				color = Color(fill_color, fill_color.a * cover)
			elif dist <= 0.5:
				var outer: float = clampf(0.5 - dist, 0.0, 1.0)
				var inner: float = clampf(0.5 + dist + 4.0, 0.0, 1.0)
				color = Color(border_color, border_color.a * outer * inner)
			if checked:
				var line_dist: float = minf(_segment_distance(p, point_a, point_b), _segment_distance(p, point_b, point_c))
				var mark_cover: float = clampf(3.0 - line_dist, 0.0, 1.0)
				if mark_cover > 0.0:
					var stamp := Color(mark_color, mark_color.a * mark_cover)
					var out_a: float = stamp.a + color.a * (1.0 - stamp.a)
					if out_a > 0.001:
						var rest: float = color.a * (1.0 - stamp.a)
						color = Color(
							(stamp.r * stamp.a + color.r * rest) / out_a,
							(stamp.g * stamp.a + color.g * rest) / out_a,
							(stamp.b * stamp.a + color.b * rest) / out_a,
							out_a)
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _rounded_box_distance(p: Vector2, size: float, inset: float, radius: float) -> float:
	var center: Vector2 = Vector2(size, size) * 0.5
	var half: Vector2 = center - Vector2(inset, inset) - Vector2(radius, radius)
	var q: Vector2 = (p - center).abs() - half
	var outside := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0))
	return outside.length() + minf(maxf(q.x, q.y), 0.0) - radius


func _segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var t: float = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _make_grabber_texture() -> Texture2D:
	if _icon_slider_grabber != null:
		return _icon_slider_grabber
	var size: int = 44
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(float(size - 1) * 0.5, float(size - 1) * 0.5)
	for y: int in size:
		for x: int in size:
			var d: float = Vector2(float(x), float(y)).distance_to(center)
			var color := Color(0.0, 0.0, 0.0, 0.0)
			if d <= 20.5:
				var cover: float = clampf(20.5 - d, 0.0, 1.0)
				if d <= 12.5:
					color = Color(GameConfig.COL_CREAM, cover)
				elif d <= 16.5:
					color = Color(GameConfig.COL_GOLD, cover)
				else:
					color = Color(GameConfig.COL_TEAL_DARK, cover)
			image.set_pixel(x, y, color)
	_icon_slider_grabber = ImageTexture.create_from_image(image)
	return _icon_slider_grabber


func _build_howto() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["howto"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.add_child(_make_label("Cara Bermain", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	var lines: Array[String] = [
		"Geser kiri atau kanan untuk pindah jalur.",
		"Geser atas untuk melompat. Geser bawah untuk meluncur.",
		"Desktop: panah/WASD atau gamepad bergerak, Esc jeda. Di menu: M misi, C koleksi, S pengaturan, H bantuan, T tur.",
		"Kumpulkan paket sampai tumpukanmu besar.",
		"Saat rumah terlihat, pergi ke jalur terluar di sisinya.",
		"Saat sudah dekat, geser ke arah rumah untuk melempar paket.",
		"Makin banyak paket yang terantar, makin besar uangmu.",
		"Papan Kurir pecah pada satu tabrakan. Kumpulkan paket untuk mengisi ulangnya.",
		"120 meter pertama: satpam depo mengejar. Tabrakan saat itu berarti tertangkap kecuali papan atau jas hujan menyelamatkanmu.",
		"Truk melaju ke arahmu: pindah jalur. Naiki kontainer dan gerbong dari ramp atau lompatan.",
		"Tingkatkan power-up dan selesaikan misi untuk pengganda skor permanen.",
		"Jangan menabrak rintangan. Tanpa perlindungan, satu tabrakan selesai!",
	]
	for line: String in lines:
		var line_label: Label = _make_label(line, 23, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
		line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(line_label)
	howto_start_button = _make_gold_button("Mulai Lari", 68.0)
	_make_focusable(howto_start_button)
	howto_start_button.pressed.connect(func() -> void:
		_click()
		_begin_run(_pending_tour_start)
	)
	vbox.add_child(howto_start_button)
	howto_back_button = _make_gold_button("Kembali")
	_make_focusable(howto_back_button)
	howto_back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(howto_back_button)


func _show_only(panel_name: String) -> void:
	for key_v: Variant in panels.keys():
		var key: String = String(key_v)
		var panel: Control = panels[key] as Control
		panel.visible = key == panel_name
		if panel.visible:
			if SaveData.setting_enabled("reduce_motion"):
				panel.modulate.a = 1.0
			else:
				panel.modulate.a = 0.0
				var tw: Tween = create_tween()
				tw.tween_property(panel, "modulate:a", 1.0, 0.18)


func _show_menu() -> void:
	screen = Screen.MENU
	_apply_screen_keep_on()
	_last_music_intensity = 0
	_last_rain_level = 0
	SoundBank.set_music_intensity(0)
	SoundBank.set_rain_intensity(0)
	SoundBank.set_music_suspended(false)
	SoundBank.apply_volumes()
	world.set_idle_mode()
	hud_root.visible = false
	_show_only("menu")
	_refresh_menu_labels()
	_apply_cosmetics()
	_claim_daily_if_due()
	if menu_play_button != null and menu_play_button.is_inside_tree():
		menu_play_button.grab_focus()


func _show_shop() -> void:
	screen = Screen.SHOP
	hud_root.visible = false
	_show_only("shop")
	_refresh_shop()
	_grab_focus_first([shop_filter_buttons.get("all")])


func _show_collection() -> void:
	screen = Screen.COLLECTION
	hud_root.visible = false
	_show_only("collection")
	_refresh_collection()
	_grab_focus_first([collection_back_button])


func _run_log_summary_text(count: int) -> String:
	return "Log lari: " + str(count) + " entri tersimpan lokal"


func _copy_run_log() -> void:
	if not FileAccess.file_exists(SaveData.run_log_path):
		return
	var file: FileAccess = FileAccess.open(SaveData.run_log_path, FileAccess.READ)
	if file == null:
		return
	DisplayServer.clipboard_set(file.get_as_text())
	file.close()
	_spawn_popup("Log lari disalin")


func _about_text() -> String:
	return "Serantau: Kurir Nusantara v" + GameConfig.GAME_VERSION + "\n\nDibuat oleh Nicolas Dwi Dharma (nekonaru).\n\nKode dan konten dilisensikan MIT. Nama dan logo Serantau tetap identitas penulisnya.\n\nKredit:\n- Mesin Godot (MIT)\n- Font Baloo 2 (SIL OFL)\n- Sebagian audio dari Kenney (CC0)"


func _build_about() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["about"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(_make_label("Tentang Serantau", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	var text_label: Label = _make_label(_about_text(), 22, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(text_label)
	about_log_label = _make_label("", 20, Color(0.30, 0.42, 0.44, 1.0))
	vbox.add_child(about_log_label)
	var copy_log_button: Button = _make_button("Salin Log Lari", 54.0)
	_make_focusable(copy_log_button)
	copy_log_button.pressed.connect(func() -> void:
		_click()
		_copy_run_log()
	)
	vbox.add_child(copy_log_button)
	about_back_button = _make_gold_button("Kembali")
	_make_focusable(about_back_button)
	about_back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(about_back_button)


func _show_about() -> void:
	screen = Screen.ABOUT
	hud_root.visible = false
	_show_only("about")
	if about_log_label != null:
		about_log_label.text = _run_log_summary_text(SaveData.run_log_count())
	_grab_focus_first([about_back_button])


func _build_badges() -> void:
	var panel: PanelContainer = _panel_overlay(Color(0.976, 0.953, 0.902, 0.97))
	panels["badges"] = panel
	var vbox: VBoxContainer = _panel_vbox(panel, 12)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(_make_label("Lencana Kurir", 38, GameConfig.COL_TEAL_DARK))
	_add_gold_rule(vbox)
	badges_stats_label = _make_label("", 22, Color(0.55, 0.38, 0.10, 1.0))
	vbox.add_child(badges_stats_label)
	badges_grid = GridContainer.new()
	badges_grid.columns = 2
	badges_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badges_grid.add_theme_constant_override("h_separation", 12)
	badges_grid.add_theme_constant_override("v_separation", 12)
	vbox.add_child(badges_grid)
	badges_back_button = _make_gold_button("Kembali")
	_make_focusable(badges_back_button)
	badges_back_button.pressed.connect(func() -> void:
		_click("back")
		_show_menu()
	)
	vbox.add_child(badges_back_button)


func _show_badges() -> void:
	screen = Screen.BADGES
	hud_root.visible = false
	_show_only("badges")
	_refresh_badges()
	_grab_focus_first([badges_back_button])


func _refresh_badges() -> void:
	if badges_grid == null:
		return
	for child: Node in badges_grid.get_children():
		badges_grid.remove_child(child)
		child.queue_free()
	var badges: Array = SaveData.get_badges()
	var unlocked_count: int = 0
	for badge_v: Variant in badges:
		var badge: Dictionary = badge_v as Dictionary
		var unlocked: bool = bool(badge.get("unlocked", false))
		if unlocked:
			unlocked_count += 1
		var card: PanelContainer = _card()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badges_grid.add_child(card)
		var inner := VBoxContainer.new()
		inner.add_theme_constant_override("separation", 4)
		card.add_child(inner)
		inner.add_child(_make_label(String(badge.get("name", "")), 23, GameConfig.COL_TEAL_DARK))
		var desc_label: Label = _make_label(String(badge.get("desc", "")), 17, Color(0.30, 0.42, 0.44, 1.0))
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		inner.add_child(desc_label)
		inner.add_child(_make_label("Terbuka" if unlocked else "Belum", 18, GameConfig.COL_GOLD.darkened(0.15) if unlocked else Color(0.55, 0.52, 0.46, 1.0)))
	badges_stats_label.text = "Lencana " + str(unlocked_count) + "/" + str(badges.size())


func _show_settings() -> void:
	screen = Screen.SETTINGS
	hud_root.visible = false
	_show_only("settings")
	_refresh_settings_controls()
	_grab_focus_first([setting_music])


func _show_howto(from_first_run: bool) -> void:
	screen = Screen.HOWTO
	howto_from_first_run = from_first_run
	hud_root.visible = false
	_show_only("howto")
	howto_start_button.visible = true
	howto_back_button.visible = not from_first_run
	_grab_focus_first([howto_start_button])


func _tutorial_needed(is_first_run: bool, total_runs: int, total_deliveries: int) -> bool:
	return is_first_run or total_runs < 2 or total_deliveries < 1


func _pill_style() -> StyleBoxFlat:
	return _style(Color(0.04, 0.13, 0.16, 0.45), 12)


func _is_confirm_key(code: int) -> bool:
	return code == KEY_ENTER or code == KEY_KP_ENTER or code == KEY_SPACE


func _confirm_action_for_screen(screen_value: int) -> String:
	if screen_value == Screen.MENU:
		return "play"
	if screen_value == Screen.PAUSED:
		return "resume"
	if screen_value == Screen.GAMEOVER:
		return "restart"
	return ""


func _menu_shortcut_action(code: int) -> String:
	match code:
		KEY_T:
			return "tour"
		KEY_M:
			return "missions"
		KEY_C:
			return "collection"
		KEY_S:
			return "settings"
		KEY_H:
			return "howto"
	return ""


func _is_tour_key(code: int) -> bool:
	return code == KEY_T


func _on_play_pressed() -> void:
	if SaveData.is_first_run():
		_show_howto(true)
	else:
		_begin_run()


func _on_tour_pressed() -> void:
	if SaveData.is_first_run():
		_pending_tour_start = true
		_show_howto(true)
	else:
		_begin_run(true)


func _record_run_stats(stats: Dictionary) -> void:
	if _run_recorded:
		return
	_run_recorded = true
	SaveData.record_run(int(stats.get("score", 0)), int(stats.get("distance", 0)), int(stats.get("deliveries", 0)), int(stats.get("packages_delivered", 0)), int(stats.get("best_streak", 0)), int(stats.get("drone_uses", 0)), stats.get("area_distances", {}) as Dictionary, int(stats.get("run_seconds", 0)))
	SaveData.append_run_log(stats)
	if bool(stats.get("tour_mode", false)):
		var tour_area_id: String = String(GameConfig.map_data(int(stats.get("map_index", SaveData.tour_map_index()))).get("id", ""))
		var tour_keys: int = SaveData.record_tour_run(int(stats.get("score", 0)), tour_area_id)
		if tour_keys > 0:
			_spawn_popup("Rekor tur baru: +" + str(tour_keys) + " Kunci")
			SoundBank.play("unlock")


func _record_current_run_if_needed() -> void:
	if screen == Screen.PLAYING or screen == Screen.PAUSED:
		_record_run_stats(world.get_run_stats())


func _begin_run(tour: bool = false) -> void:
	_release_ui_focus()
	_pending_tour_start = false
	_run_recorded = false
	_revived_this_run = false
	if revive_button != null:
		revive_button.visible = false
	screen = Screen.PLAYING
	_apply_screen_keep_on()
	_show_only("")
	hud_root.visible = true
	world.set_tutorial_enabled(_tutorial_needed(SaveData.is_first_run(), int(SaveData.data.get("total_runs", 0)), int(SaveData.data.get("total_deliveries", 0))))
	world.set_reduce_flash(SaveData.setting_enabled("reduce_flash"))
	_apply_cosmetics()
	world.set_upgrade_levels(SaveData.data.get("upgrade_levels", {}) as Dictionary)
	world.set_permanent_score_multiplier(SaveData.get_score_multiplier())
	world.set_tour_mode(tour, SaveData.tour_seed() if tour else 0, SaveData.tour_map_index() if tour else -1)
	world.start_run()
	SoundBank.set_music_suspended(false)
	if SaveData.setting_enabled("music"):
		SoundBank.start_music()


func _pause_stats_text(stats: Dictionary) -> String:
	var text: String = "Jarak " + str(int(stats.get("distance", 0))) + " m\nUang lari " + GameConfig.format_rupiah(int(stats.get("money_run", 0))) + "\nPaket terantar " + str(int(stats.get("deliveries", 0))) + " kali (" + str(int(stats.get("packages_delivered", 0))) + " paket)\nSkor " + str(int(stats.get("score", 0)))
	if int(stats.get("best_streak", 0)) > 0:
		text += "\nStreak terbaik " + str(int(stats.get("best_streak", 0)))
	if int(stats.get("board_breaks", 0)) > 0:
		text += "\nPapan pecah " + str(int(stats.get("board_breaks", 0))) + " kali"
	if bool(stats.get("caught", false)):
		text += "\nTertangkap satpam depo!"
	var area_distances: Dictionary = stats.get("area_distances", {}) as Dictionary
	var area_index: int = int(stats.get("map_index", -1))
	var area_distance: float = float(area_distances.get(area_index, area_distances.get(str(area_index), 0.0)))
	if area_distance > 0.0:
		text += "\nDi daerah ini " + str(int(round(area_distance))) + " m"
	return text


func _pause_game() -> void:
	if screen != Screen.PLAYING:
		return
	screen = Screen.PAUSED
	if pause_stats_label != null:
		pause_stats_label.text = _pause_stats_text(world.get_run_stats())
	world.pause_game()
	SoundBank.set_music_suspended(true)
	hud_root.visible = true
	_show_only("pause")
	_grab_focus_first([pause_resume_button])


func _resume_game() -> void:
	if screen != Screen.PAUSED:
		return
	_release_ui_focus()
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
		map_label.offset_top = 236.0 + insets.y
		map_label.offset_bottom = 266.0 + insets.y
	if powerup_label != null:
		powerup_label.offset_top = 280.0 + insets.y
		powerup_label.offset_right = -16.0 - insets.z
	if powerup_pill != null:
		powerup_pill.offset_top = 272.0 + insets.y
		powerup_pill.offset_right = -8.0 - insets.z
	if delivery_label != null:
		delivery_label.offset_top = 360.0 + insets.y
	if delivery_pill != null:
		delivery_pill.offset_top = 356.0 + insets.y
	if banner_label != null:
		banner_label.offset_top = 360.0 + insets.y
		banner_label.offset_bottom = 406.0 + insets.y
	if hint_label != null:
		hint_label.offset_bottom = -92.0 - insets.w
	if menu_logo_rect != null:
		menu_logo_rect.offset_top = 40.0 + insets.y
		menu_logo_rect.offset_bottom = 330.0 + insets.y
	if menu_wallet_chip != null:
		menu_wallet_chip.position = Vector2(16.0 + insets.x, 16.0 + insets.y)
	if menu_best_chip != null:
		menu_best_chip.offset_top = 16.0 + insets.y
		menu_best_chip.offset_right = -16.0 - insets.z
	if menu_play_button != null:
		menu_play_button.offset_top = 344.0 + insets.y
		menu_play_button.offset_bottom = 428.0 + insets.y
	if menu_secondary_grid != null:
		menu_secondary_grid.offset_top = 444.0 + insets.y
		menu_secondary_grid.offset_bottom = 632.0 + insets.y
	if menu_tagline_label != null:
		menu_tagline_label.offset_top = 650.0 + insets.y
		menu_tagline_label.offset_bottom = 686.0 + insets.y


func _set_label_text(label: Label, value: String) -> void:
	if label == null:
		return
	var key: int = label.get_instance_id()
	if String(_hud_text_cache.get(key, "")) == value and label.text == value:
		return
	_hud_text_cache[key] = value
	label.text = value


func _music_variant_for(time_index: int, map_index: int) -> int:
	return int(posmod(float(time_index + map_index), 4.0))


func _daily_popup_text(keys: int, bonus: int) -> String:
	var text: String = "Hadiah harian: +" + str(keys) + " Kunci"
	if bonus > 0:
		text += " +" + GameConfig.format_rupiah(bonus)
	return text


func _claim_daily_if_due() -> void:
	# Claiming also on menu return covers sessions left open across midnight.
	var keys: int = SaveData.claim_daily_reward()
	if keys <= 0:
		return
	var bonus: int = SaveData.daily_bonus_money(int(SaveData.data.get("daily_streak", 0)))
	_spawn_popup(_daily_popup_text(keys, bonus))
	SoundBank.play("unlock")


func _should_keep_screen_on(screen_value: int) -> bool:
	return screen_value == Screen.PLAYING or screen_value == Screen.PAUSED


func _apply_screen_keep_on() -> void:
	DisplayServer.screen_set_keep_on(_should_keep_screen_on(screen))


func _score_label_text(score: int) -> String:
	return "Skor " + str(score)


func _distance_label_text(hud: Dictionary) -> String:
	return "Jarak " + str(int(hud.get("distance", 0))) + " m  •  " + str(int(round(float(hud.get("speed", 0.0)) * 3.6))) + " km/jam"


func _format_total_distance(total_m: int) -> String:
	if total_m < 1000:
		return str(total_m) + " m"
	return ("%0.1f" % snappedf(float(total_m) / 1000.0, 0.1)).replace(".", ",") + " km"


func _collection_stats_text(unlocked_count: int, map_count: int, total_runs: int, deliveries: int, packages: int, play_seconds: int, total_distance_m: int) -> String:
	var text: String = "Oleh-oleh " + str(unlocked_count) + "/" + str(map_count) + "  •  Lari " + str(total_runs) + "  •  Antar " + str(deliveries) + " kali (" + str(packages) + " paket)"
	if play_seconds > 0:
		text += "  •  Main " + str(play_seconds / 60) + " mnt"
	text += "  •  Jarak " + _format_total_distance(total_distance_m)
	return text


func _map_label_text(hud: Dictionary) -> String:
	var text: String = String(hud.get("map_name", "")) + "  •  " + String(hud.get("time_name", "")) + "  •  " + String(hud.get("weather_name", ""))
	var gate_m: int = int(hud.get("next_gate_m", 0))
	if gate_m > 0:
		text += "  •  " + str(gate_m) + " m"
	var weather_left: int = int(hud.get("weather_left", 0))
	if weather_left > 0 and String(hud.get("weather_name", "")) != GameConfig.WEATHER_NAMES[0]:
		text += "  •  " + String(hud.get("weather_name", "")) + " " + str(weather_left) + " dtk"
	return text


func _delivery_label_text(hud: Dictionary) -> String:
	var side: int = int(hud.get("house_side", 0))
	if side == 0:
		return ""
	var side_name: String = "KIRI" if side < 0 else "KANAN"
	var text: String = ("<< RUMAH DI " if side < 0 else "RUMAH DI ") + side_name
	if bool(hud.get("house_zone", false)):
		text += "  GESER!"
	else:
		text += " " + str(int(hud.get("house_distance", 0))) + " m"
	if int(hud.get("house_min", 0)) > 0:
		text += " (min " + str(int(hud.get("house_min", 0))) + ")"
	if side > 0:
		text += " >>"
	return text


func _hud_slot_texts(delivery_text: String, banner_text: String) -> Dictionary:
	if delivery_text != "":
		return {"delivery": delivery_text, "banner": ""}
	return {"delivery": "", "banner": banner_text}


func _hud_bits_text(hud: Dictionary) -> String:
	var bits: Array[String] = []
	if bool(hud.get("chase", false)):
		bits.append("Dikejar!")
	if float(hud.get("board_ride_left", 0.0)) > 0.0:
		bits.append("Papan " + str(int(ceilf(float(hud.get("board_ride_left", 0.0))))) + " dtk")
	elif bool(hud.get("board_ready", false)):
		bits.append("Papan siap")
	elif int(hud.get("board_needed", 0)) > 0:
		bits.append("Papan " + str(int(hud.get("board_charge", 0))) + "/" + str(int(hud.get("board_needed", 0))))
	if bool(hud.get("shield", false)):
		bits.append("Jas Hujan aktif")
	if float(hud.get("invincible_left", 0.0)) > 0.0:
		bits.append("Ojek " + str(int(ceilf(float(hud.get("invincible_left", 0.0))))) + " dtk")
	if float(hud.get("magnet_left", 0.0)) > 0.0:
		bits.append("Magnet " + str(int(ceilf(float(hud.get("magnet_left", 0.0))))) + " dtk")
	if float(hud.get("fly_left", 0.0)) > 0.0:
		bits.append("Drone " + str(int(ceilf(float(hud.get("fly_left", 0.0))))) + " dtk")
	if float(hud.get("sneakers_left", 0.0)) > 0.0:
		bits.append("Sepatu " + str(int(ceilf(float(hud.get("sneakers_left", 0.0))))) + " dtk")
	var streak_mult: float = float(hud.get("streak_mult", 1.0))
	if streak_mult > 1.01:
		var streak_text: String = "Streak x" + str(streak_mult).replace(".", ",")
		var streak_left: float = float(hud.get("streak_left", 0.0))
		if streak_left > 0.0:
			streak_text += " (" + str(int(ceilf(streak_left))) + " dtk)"
		bits.append(streak_text)
	var score_mult: float = float(hud.get("score_mult", 1.0))
	if score_mult > 1.01:
		bits.append("Skor x" + str(score_mult).trim_suffix(".0").replace(".", ","))
	return "  |  ".join(PackedStringArray(bits))


func _refresh_hud() -> void:
	var hud: Dictionary = world.get_hud_state()
	_set_label_text(distance_label, _distance_label_text(hud))
	_set_label_text(money_label, GameConfig.format_rupiah(int(hud.get("money_run", 0))) + " lari")
	var count: int = int(hud.get("packages", 0))
	var mult_text: String = ""
	if count >= 4:
		var mult: float = GameConfig.stack_multiplier(count)
		mult_text = " (x2)" if mult >= 2.0 else " (x1,5)"
	_set_label_text(packages_label, "Paket " + str(count) + "/10" + mult_text)
	_set_label_text(keys_label, "Kunci " + str(SaveData.get_keys()))
	_set_label_text(score_label, _score_label_text(int(hud.get("score", 0))))
	_set_label_text(map_label, _map_label_text(hud))
	var variant_index: int = _music_variant_for(int(hud.get("time_index", 0)), int(hud.get("map_index", 0)))
	if variant_index != _last_music_variant:
		_last_music_variant = variant_index
		SoundBank.set_music_variant(variant_index)
	var hud_speed: float = float(hud.get("speed", 0.0))
	var hud_streak_mult: float = float(hud.get("streak_mult", 1.0))
	var intensity: int = 2 if hud_speed >= 16.0 or hud_streak_mult >= 1.75 else (1 if hud_speed >= 12.0 else 0)
	if intensity != _last_music_intensity:
		_last_music_intensity = intensity
		SoundBank.set_music_intensity(intensity)
	var rain_level: int = int(hud.get("weather_index", 0)) if screen == Screen.PLAYING else 0
	if rain_level != _last_rain_level:
		_last_rain_level = rain_level
		SoundBank.set_rain_intensity(rain_level)
	_set_label_text(powerup_label, _hud_bits_text(hud))
	var slot: Dictionary = _hud_slot_texts(_delivery_label_text(hud), String(hud.get("banner", "")))
	_set_label_text(delivery_label, String(slot.get("delivery", "")))
	_set_label_text(banner_label, String(slot.get("banner", "")))
	if powerup_pill != null:
		powerup_pill.visible = powerup_label.text != ""
	if delivery_pill != null:
		delivery_pill.visible = delivery_label.text != ""
	_set_label_text(hint_label, String(hud.get("hint", "")))
	banner_label.modulate.a = clampf(float(hud.get("banner_alpha", 0.0)) * 1.6, 0.0, 1.0)
	pause_button.visible = screen == Screen.PLAYING
	if board_button != null:
		board_button.visible = screen == Screen.PLAYING
		var ride_left: float = float(hud.get("board_ride_left", 0.0))
		if ride_left > 0.0:
			board_button.text = "Papan " + str(int(ceilf(ride_left))) + " dtk"
			board_button.disabled = true
		elif bool(hud.get("board_ready", false)):
			board_button.text = "Pakai Papan"
			board_button.disabled = false
		else:
			board_button.text = "Papan " + str(int(hud.get("board_charge", 0))) + "/" + str(int(hud.get("board_needed", 0)))
			board_button.disabled = true


func set_shop_filter(filter_id: String) -> void:
	shop_filter = filter_id
	if shop_list != null:
		_refresh_shop()


func _shop_item_visible(category: String) -> bool:
	match shop_filter:
		"courier":
			return category == "courier"
		"board":
			return category == "board"
		"gear":
			return category in ["uniform", "bag", "cap"]
		"upgrade":
			return false
	return true


func _shop_upgrades_visible() -> bool:
	return shop_filter == "all" or shop_filter == "upgrade"


func _refresh_shop() -> void:
	shop_wallet_label.text = "Dompet: " + GameConfig.format_rupiah(SaveData.get_wallet())
	for filter_key_v: Variant in shop_filter_buttons.keys():
		var filter_key: String = String(filter_key_v)
		(shop_filter_buttons[filter_key] as Button).disabled = filter_key == shop_filter
	if shop_preview != null:
		var preview_uniform: Dictionary = GameConfig.shop_item(SaveData.equipped_id("uniform"))
		var preview_bag: Dictionary = GameConfig.shop_item(SaveData.equipped_id("bag"))
		var preview_cap: Dictionary = GameConfig.shop_item(SaveData.equipped_id("cap"))
		var preview_board: Dictionary = GameConfig.shop_item(SaveData.equipped_id("board"))
		var preview_courier: Dictionary = GameConfig.shop_item(SaveData.equipped_id("courier"))
		if not preview_uniform.is_empty():
			shop_preview.uniform_color = preview_uniform.get("color_a", GameConfig.COL_TEAL) as Color
			shop_preview.uniform_accent = preview_uniform.get("color_b", GameConfig.COL_GOLD) as Color
		if not preview_bag.is_empty():
			shop_preview.bag_color = preview_bag.get("color_a", GameConfig.COL_BROWN) as Color
			shop_preview.bag_accent = preview_bag.get("color_b", GameConfig.COL_CREAM) as Color
		if not preview_cap.is_empty():
			shop_preview.cap_color = preview_cap.get("color_a", GameConfig.COL_GOLD) as Color
			shop_preview.cap_accent = preview_cap.get("color_b", GameConfig.COL_TEAL_DARK) as Color
		if not preview_board.is_empty():
			shop_preview.board_color = preview_board.get("color_a", GameConfig.COL_TEAL) as Color
			shop_preview.board_accent = preview_board.get("color_b", GameConfig.COL_GOLD) as Color
		if not preview_courier.is_empty():
			shop_preview.courier_style = String(preview_courier.get("style", "cap"))
			shop_preview.courier_skin = preview_courier.get("skin", Color(0.91, 0.71, 0.55, 1.0)) as Color
			shop_preview.courier_accent = preview_courier.get("color_b", GameConfig.COL_GOLD) as Color
		shop_preview.queue_redraw()
		shop_equipped_label.text = "Kurir: " + String(preview_courier.get("name", "-")) + "\nSeragam: " + String(preview_uniform.get("name", "-")) + "\nTas: " + String(preview_bag.get("name", "-")) + "\nTopi: " + String(preview_cap.get("name", "-")) + "\nPapan: " + String(preview_board.get("name", "-"))
	for child: Node in shop_list.get_children():
		shop_list.remove_child(child)
		child.queue_free()
	for entry_v: Variant in GameConfig.SHOP_ITEMS:
		var item: Dictionary = (entry_v as Dictionary).duplicate(true)
		var item_id: String = String(item.get("id", ""))
		if not _shop_item_visible(String(item.get("category", ""))):
			continue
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
		var swatch_band := ColorRect.new()
		swatch_band.color = item.get("color_b", GameConfig.COL_GOLD) as Color
		swatch_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch_band.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		swatch_band.offset_top = -14.0
		swatch_band.offset_bottom = 0.0
		swatch.add_child(swatch_band)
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
		if not button.disabled:
			_make_focusable(button)
		hbox.add_child(button)
	var upgrade_header := PanelContainer.new()
	upgrade_header.add_theme_stylebox_override("panel", _style(GameConfig.COL_TEAL_DARK, 14, GameConfig.COL_GOLD, 2))
	if _shop_upgrades_visible():
		shop_list.add_child(upgrade_header)
		upgrade_header.add_child(_make_label("Peningkatan Permanen", 24, GameConfig.COL_CREAM, HORIZONTAL_ALIGNMENT_LEFT))
	for upgrade_v: Variant in GameConfig.UPGRADES:
		if not _shop_upgrades_visible():
			break
		var upgrade: Dictionary = (upgrade_v as Dictionary).duplicate(true)
		var upgrade_id: String = String(upgrade.get("id", ""))
		var level: int = SaveData.upgrade_level(upgrade_id)
		var cost: int = SaveData.upgrade_cost(upgrade_id)
		var upgrade_row := PanelContainer.new()
		upgrade_row.add_theme_stylebox_override("panel", _style(Color(1.0, 0.99, 0.96, 1.0), 14, GameConfig.COL_GOLD, 2))
		shop_list.add_child(upgrade_row)
		var upgrade_hbox := HBoxContainer.new()
		upgrade_hbox.add_theme_constant_override("separation", 12)
		upgrade_row.add_child(upgrade_hbox)
		var upgrade_swatch := ColorRect.new()
		upgrade_swatch.custom_minimum_size = Vector2(52.0, 52.0)
		upgrade_swatch.color = upgrade.get("color_a", GameConfig.COL_TEAL) as Color
		upgrade_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		upgrade_hbox.add_child(upgrade_swatch)
		var upgrade_texts := VBoxContainer.new()
		upgrade_texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		upgrade_hbox.add_child(upgrade_texts)
		upgrade_texts.add_child(_make_label(String(upgrade.get("name", "")) + " Lv" + str(level), 24, GameConfig.COL_TEAL_DARK, HORIZONTAL_ALIGNMENT_LEFT))
		upgrade_texts.add_child(_make_label(String(upgrade.get("desc", "")), 18, Color(0.30, 0.42, 0.44, 1.0), HORIZONTAL_ALIGNMENT_LEFT))
		var upgrade_button: Button
		if level >= 5:
			upgrade_button = _make_button("Maks", 54.0)
			upgrade_button.disabled = true
		else:
			upgrade_button = _make_button(GameConfig.format_rupiah(cost), 54.0)
			upgrade_button.disabled = SaveData.get_wallet() < cost
			upgrade_button.pressed.connect(_on_buy_upgrade_pressed.bind(upgrade_id))
		upgrade_button.custom_minimum_size = Vector2(150.0, 54.0)
		upgrade_button.size_flags_horizontal = Control.SIZE_SHRINK_END
		if not upgrade_button.disabled:
			_make_focusable(upgrade_button)
		upgrade_hbox.add_child(upgrade_button)


func _on_buy_upgrade_pressed(upgrade_id: String) -> void:
	_click()
	if SaveData.buy_upgrade(upgrade_id):
		SoundBank.play("unlock")
		_refresh_shop()
		_refresh_menu_labels()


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
		var swatch: FoodIcon = FoodIcon.new(String(map.get("id", "")), not owned)
		swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_child(swatch)
		vbox.add_child(_make_label(String(map.get("special_name", "")) if owned else "Belum ditemukan", 23, GameConfig.COL_TEAL_DARK))
		var area_best: int = int((SaveData.data.get("area_best_distance", {}) as Dictionary).get(String(map.get("id", "")), 0))
		var area_text: String = String(map.get("name", "")) + ("\n" + GameConfig.format_distance(float(area_best)) + " terbaik" if area_best > 0 else "")
		vbox.add_child(_make_label(area_text, 19, Color(0.30, 0.42, 0.44, 1.0)))
	collection_stats_label.text = _collection_stats_text(unlocked_count, GameConfig.map_count(), int(SaveData.data.get("total_runs", 0)), int(SaveData.data.get("total_deliveries", 0)), int(SaveData.data.get("total_packages", 0)), int(SaveData.data.get("total_play_seconds", 0)), int(SaveData.data.get("total_distance_m", 0)))


func _refresh_settings_controls() -> void:
	if setting_music == null:
		return
	setting_music.set_pressed_no_signal(SaveData.setting_enabled("music"))
	setting_sfx.set_pressed_no_signal(SaveData.setting_enabled("sfx"))
	setting_vibration.set_pressed_no_signal(SaveData.setting_enabled("vibration"))
	setting_flash.set_pressed_no_signal(SaveData.setting_enabled("reduce_flash"))
	setting_motion.set_pressed_no_signal(SaveData.setting_enabled("reduce_motion"))
	setting_outline.set_pressed_no_signal(SaveData.setting_enabled("outline_boost"))
	music_volume_slider.set_value_no_signal(SaveData.setting_float("music_volume", 0.8) * 100.0)
	sfx_volume_slider.set_value_no_signal(SaveData.setting_float("sfx_volume", 1.0) * 100.0)
	reset_armed = false
	_reset_disarm_left = 0.0
	reset_button.text = "Hapus Semua Data"


func _on_setting_toggled(enabled: bool, key: String) -> void:
	SaveData.set_setting(key, enabled)
	SoundBank.play("click")
	if key == "music":
		SoundBank.set_music_enabled(enabled)
	elif key == "reduce_flash":
		world.set_reduce_flash(enabled)
	elif key == "reduce_motion":
		_reduce_motion_on = enabled
		world.set_reduce_motion(enabled)
	elif key == "outline_boost":
		world.set_outline_boost(enabled)


func _on_reset_pressed() -> void:
	_click("back")
	if not reset_armed:
		reset_armed = true
		_reset_disarm_left = 4.0
		reset_button.text = "Tekan lagi untuk menghapus"
		return
	SaveData.reset_all()
	SoundBank.set_music_enabled(SaveData.setting_enabled("music"))
	SoundBank.apply_volumes()
	world.set_reduce_flash(SaveData.setting_enabled("reduce_flash"))
	_reduce_motion_on = SaveData.setting_enabled("reduce_motion")
	world.set_reduce_motion(_reduce_motion_on)
	world.set_outline_boost(SaveData.setting_enabled("outline_boost"))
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
	var uniform_accent: Color = (uniform_item.get("color_b", GameConfig.COL_GOLD) as Color) if not uniform_item.is_empty() else GameConfig.COL_GOLD
	var bag_accent: Color = (bag_item.get("color_b", GameConfig.COL_CREAM) as Color) if not bag_item.is_empty() else GameConfig.COL_CREAM
	var cap_accent: Color = (cap_item.get("color_b", GameConfig.COL_TEAL_DARK) as Color) if not cap_item.is_empty() else GameConfig.COL_TEAL_DARK
	var courier_item: Dictionary = GameConfig.shop_item(SaveData.equipped_id("courier"))
	var courier_style: String = String(courier_item.get("style", "cap")) if not courier_item.is_empty() else "cap"
	var courier_skin: Color = (courier_item.get("skin", Color(0.91, 0.71, 0.55, 1.0)) as Color) if not courier_item.is_empty() else Color(0.91, 0.71, 0.55, 1.0)
	var courier_accent: Color = (courier_item.get("color_b", GameConfig.COL_GOLD) as Color) if not courier_item.is_empty() else GameConfig.COL_GOLD
	world.set_cosmetics(uniform_color, bag_color, cap_color, uniform_accent, bag_accent, cap_accent, courier_style, courier_skin, courier_accent)
	var board_item: Dictionary = GameConfig.shop_item(SaveData.equipped_id("board"))
	if not board_item.is_empty():
		world.set_board_cosmetic(board_item.get("color_a", GameConfig.COL_TEAL) as Color, board_item.get("color_b", GameConfig.COL_GOLD) as Color)


func _on_delivery_made(amount: int, _package_count: int) -> void:
	SaveData.add_money(amount)
	SoundBank.play("delivery")
	_vibrate(45)
	_spawn_popup("+" + GameConfig.format_rupiah(amount))


func _on_bonus_money(amount: int) -> void:
	SaveData.add_money(amount)
	_spawn_popup("+" + GameConfig.format_rupiah(amount))


func _on_key_gained(amount: int) -> void:
	SaveData.add_keys(amount)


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
			SoundBank.play_with_pitch("pickup", 1.0 + float(mini(world.streak_count, 20)) * 0.01)
		"powerup_ojek":
			SoundBank.play("powerup_ojek")
			_vibrate(35)
		"powerup_shield":
			SoundBank.play("powerup_shield")
			_vibrate(35)
		"powerup_magnet":
			SoundBank.play("powerup_magnet")
			_vibrate(35)
		"powerup_drone":
			SoundBank.play("powerup_drone")
			_vibrate(35)
		"powerup_sneakers":
			SoundBank.play("powerup_sneakers")
			_vibrate(35)
		"powerup_mystery":
			SoundBank.play("powerup_mystery")
			_vibrate(35)
		"step":
			SoundBank.play(_step_sound_for_map(world.current_map_index))
		"land":
			SoundBank.play("land")
		"weather":
			SoundBank.play("weather")
		"gate":
			SoundBank.play("whoosh")
		"milestone":
			SoundBank.play("unlock")
		"whoosh":
			SoundBank.play("whoosh")
			_vibrate(20)
		"throw":
			SoundBank.play("whoosh")
		"miss":
			SoundBank.play("miss")
		"revive":
			SoundBank.play("unlock")
			_vibrate(60)
		"shield":
			SoundBank.play("shield")
			_vibrate(90)
		"board_break":
			SoundBank.play("board_break")
			_vibrate(110)
		"board_ready":
			SoundBank.play("board_ready")
			_vibrate(35)
		"board_ride":
			SoundBank.play("board_ride")
			_vibrate(45)
		"caught":
			SoundBank.play("caught")
			_vibrate(180)
		"escape":
			SoundBank.play("escape")
			_vibrate(25)
		"horn":
			SoundBank.play("horn")
			_vibrate(40)
		"streak_end":
			SoundBank.play("streak_end")
		"crash":
			SoundBank.play("crash")
			_vibrate(160)


func _step_sound_for_map(map_index: int) -> String:
	match String(GameConfig.map_data(map_index).get("id", "")):
		"bukittinggi":
			return "step_bukittinggi"
		"surabaya":
			return "step_surabaya"
		"yogyakarta":
			return "step_yogyakarta"
		"bandung":
			return "step_bandung"
		"semarang":
			return "step_semarang"
		"palembang":
			return "step_palembang"
		"makassar":
			return "step_makassar"
		"bali":
			return "step_bali"
		"lombok":
			return "step_lombok"
		"medan":
			return "step_medan"
		"solo":
			return "step_solo"
		"pontianak":
			return "step_pontianak"
	return "step_jakarta"


func _update_gameover_labels(progress: float) -> void:
	var eased: float = 1.0 - pow(1.0 - clampf(progress, 0.0, 1.0), 3.0)
	var dist: int = int(round(float(int(_last_run_stats.get("distance", 0))) * eased))
	var money: int = int(round(float(int(_last_run_stats.get("money_run", 0))) * eased))
	var score_now: int = int(round(float(int(_last_run_stats.get("score", 0))) * eased))
	var stats_text: String = "Jarak " + str(dist) + " m\nUang lari " + GameConfig.format_rupiah(money) + "\nPaket terantar " + str(int(_last_run_stats.get("deliveries", 0))) + " kali (" + str(int(_last_run_stats.get("packages_delivered", 0))) + " paket)\nSkor " + str(score_now)
	if int(_last_run_stats.get("board_breaks", 0)) > 0:
		stats_text += "\nPapan pecah " + str(int(_last_run_stats.get("board_breaks", 0))) + " kali"
	if bool(_last_run_stats.get("caught", false)):
		stats_text += "\nTertangkap satpam depo!"
	if bool(_last_run_stats.get("tour_mode", false)):
		stats_text += "\nTur Nusantara: " + String(_last_run_stats.get("map_name", "Yogyakarta"))
	gameover_stats_label.text = stats_text
	var best_text: String = ("Rekor baru " if _gameover_new_record else "Rekor ") + str(int(SaveData.data.get("best_score", 0)))
	if bool(_last_run_stats.get("tour_mode", false)):
		var tour_stats_area_id: String = String(GameConfig.map_data(int(_last_run_stats.get("map_index", SaveData.tour_map_index()))).get("id", ""))
		var tour_stats_best: int = SaveData.tour_best_for_area(tour_stats_area_id)
		if tour_stats_best > 0:
			best_text += "  •  Rekor tur " + str(tour_stats_best)
	gameover_best_label.text = best_text + "  •  Dompet " + GameConfig.format_rupiah(SaveData.get_wallet())


func _on_run_finished(stats: Dictionary) -> void:
	var score: int = int(stats.get("score", 0))
	var distance: int = int(stats.get("distance", 0))
	var previous_best: int = int(SaveData.data.get("best_score", 0))
	_gameover_new_record = score > previous_best
	_last_run_stats = stats
	_gameover_elapsed = 0.0
	_gameover_done = false
	if not _revived_this_run and SaveData.get_keys() > 0:
		revive_button.visible = true
	else:
		revive_button.visible = false
		_record_run_stats(stats)
	SoundBank.fade_music(0.35, 0.8)
	SoundBank.play("gameover")
	screen = Screen.GAMEOVER
	_apply_screen_keep_on()
	hud_root.visible = true
	_show_only("gameover")
	_grab_focus_first([revive_button, gameover_again_button])
	_update_gameover_labels(0.0)
	_refresh_hud()
	_claim_daily_if_due()


func _spawn_popup(text: String) -> void:
	while popups.size() >= 6:
		var oldest: Dictionary = popups[0] as Dictionary
		var old_label: Label = oldest.get("label", null) as Label
		if old_label != null:
			old_label.queue_free()
		popups.remove_at(0)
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
		if not _reduce_motion_on:
			label.position.y -= 42.0 * delta
		label.modulate.a = clampf(life / float(popup.get("max_life", 1.25)), 0.0, 1.0)
		popups[i] = popup
