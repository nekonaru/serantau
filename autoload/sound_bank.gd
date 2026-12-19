extends Node

const MIX_RATE := 22050
const PLAYER_COUNT := 6

# Kenney CC0 samples (see assets/audio/CREDITS.txt). Each entry replaces
# the generated stream of the same name when the file is present, so the
# game keeps a working generated fallback for every sound.
const SAMPLE_OVERRIDES: Dictionary = {
	"click": "res://assets/audio/click.ogg",
	"back": "res://assets/audio/back.ogg",
	"unlock": "res://assets/audio/unlock.ogg",
	"delivery": "res://assets/audio/delivery.ogg",
	"crash": "res://assets/audio/crash.ogg",
	"powerup_ojek": "res://assets/audio/powerup_ojek.ogg",
	"powerup_shield": "res://assets/audio/powerup_shield.ogg",
	"powerup_magnet": "res://assets/audio/powerup_magnet.ogg",
}

var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var rain_player: AudioStreamPlayer
var rain_level: int = 0
var rain_started: bool = false
var music_started: bool = false
var _music_fade_tween: Tween
var _pending_music_stream: AudioStream


func _ready() -> void:
	for i: int in PLAYER_COUNT:
		var player := AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		players.append(player)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	music_player.finished.connect(_on_music_finished)
	rain_player = AudioStreamPlayer.new()
	rain_player.bus = "Master"
	add_child(rain_player)
	rain_player.finished.connect(_on_rain_finished)
	build_streams()


func build_streams() -> void:
	if music_player == null:
		music_player = AudioStreamPlayer.new()
	streams["click"] = _tone_stream([660.0], 0.07, 0.35)
	streams["back"] = _tone_stream([440.0, 330.0], 0.09, 0.30)
	streams["jump"] = _sweep_stream(280.0, 620.0, 0.18, 0.32)
	streams["slide"] = _noise_stream(0.20, 0.22, 900.0)
	streams["pickup"] = _sweep_stream(760.0, 1240.0, 0.10, 0.35)
	streams["delivery"] = _tone_stream([523.25, 659.25, 783.99, 1046.5], 0.09, 0.38)
	streams["powerup"] = _tone_stream([392.0, 523.25, 659.25, 783.99], 0.08, 0.36)
	streams["powerup_ojek"] = _tone_stream([392.0, 523.25, 659.25, 1046.5], 0.07, 0.36)
	streams["powerup_shield"] = _tone_stream([329.63, 440.0, 587.33], 0.11, 0.36)
	streams["powerup_magnet"] = _tone_stream([783.99, 659.25, 523.25, 659.25], 0.08, 0.34)
	streams["powerup_drone"] = _sweep_stream(300.0, 900.0, 0.50, 0.32)
	streams["powerup_sneakers"] = _tone_stream([523.25, 659.25, 783.99, 1046.5], 0.07, 0.36)
	streams["powerup_mystery"] = _tone_stream([659.25, 783.99, 1046.5], 0.09, 0.34)
	streams["whoosh"] = _sweep_stream(950.0, 280.0, 0.16, 0.22)
	streams["step"] = _noise_stream(0.06, 0.12, 520.0)
	streams["step_bukittinggi"] = _noise_stream(0.07, 0.10, 380.0)
	streams["step_jakarta"] = _noise_stream(0.07, 0.13, 850.0)
	streams["step_surabaya"] = _noise_stream(0.07, 0.11, 620.0)
	streams["step_yogyakarta"] = _noise_stream(0.07, 0.12, 500.0)
	streams["step_bandung"] = _noise_stream(0.07, 0.12, 720.0)
	streams["step_semarang"] = _noise_stream(0.07, 0.11, 660.0)
	streams["step_palembang"] = _noise_stream(0.07, 0.12, 560.0)
	streams["step_makassar"] = _noise_stream(0.07, 0.12, 600.0)
	streams["step_bali"] = _noise_stream(0.07, 0.11, 640.0)
	streams["step_lombok"] = _noise_stream(0.07, 0.12, 580.0)
	streams["step_medan"] = _noise_stream(0.07, 0.11, 700.0)
	streams["step_solo"] = _noise_stream(0.07, 0.12, 540.0)
	streams["step_pontianak"] = _noise_stream(0.07, 0.11, 620.0)
	streams["land"] = _noise_stream(0.09, 0.16, 300.0)
	streams["weather"] = _noise_stream(0.45, 0.20, 600.0)
	streams["rain_ambient"] = _noise_stream(3.0, 0.50, 1800.0)
	streams["shield"] = _tone_stream([220.0, 330.0], 0.14, 0.40)
	streams["crash"] = _noise_stream(0.35, 0.50, 320.0)
	streams["gameover"] = _tone_stream([392.0, 329.63, 261.63], 0.18, 0.34)
	streams["board_break"] = _noise_stream(0.28, 0.42, 1400.0)
	streams["board_ready"] = _tone_stream([587.33, 783.99, 1046.5], 0.09, 0.34)
	streams["board_ride"] = _sweep_stream(420.0, 900.0, 0.30, 0.30)
	streams["caught"] = _tone_stream([392.0, 329.63, 261.63, 196.0], 0.16, 0.38)
	streams["escape"] = _sweep_stream(520.0, 980.0, 0.28, 0.30)
	streams["horn"] = _tone_stream([233.08, 233.08, 174.61], 0.16, 0.36)
	streams["streak_end"] = _tone_stream([349.23, 261.63], 0.12, 0.25)
	streams["miss"] = _tone_stream([330.0, 220.0], 0.11, 0.30)
	streams["unlock"] = _tone_stream([659.25, 783.99, 987.77, 1318.5], 0.09, 0.34)
	for variant_index: int in 4:
		streams["music_" + str(variant_index)] = _music_stream_variant(variant_index)
	_apply_sample_overrides()
	music_player.stream = streams["music_0"] as AudioStream
	if rain_player != null:
		rain_player.stream = streams["rain_ambient"] as AudioStream
	apply_volumes()


func _apply_sample_overrides() -> void:
	for key_v: Variant in SAMPLE_OVERRIDES.keys():
		var key: String = String(key_v)
		var path: String = String(SAMPLE_OVERRIDES[key])
		if not ResourceLoader.exists(path):
			continue
		var sample: AudioStream = load(path) as AudioStream
		if sample != null:
			streams[key] = sample


func play(sound_name: String) -> void:
	play_with_pitch(sound_name, -1.0)


func play_with_pitch(sound_name: String, pitch: float) -> void:
	if not _sfx_enabled():
		return
	if not streams.has(sound_name):
		return
	var sfx_volume: float = _setting_float("sfx_volume", 1.0)
	for player: AudioStreamPlayer in players:
		if not player.playing:
			player.stream = streams[sound_name] as AudioStream
			player.volume_db = linear_to_db(maxf(sfx_volume, 0.001)) if sfx_volume > 0.01 else -80.0
			if pitch > 0.0:
				player.pitch_scale = pitch
			else:
				var vary_pitch: bool = sound_name.begins_with("step") or sound_name in ["jump", "slide", "whoosh", "pickup", "land"]
				player.pitch_scale = randf_range(0.94, 1.06) if vary_pitch else 1.0
			player.play()
			return


func set_music_intensity(level: int) -> void:
	if music_player == null:
		return
	match clampi(level, 0, 2):
		1:
			music_player.pitch_scale = 1.02
		2:
			music_player.pitch_scale = 1.05
		_:
			music_player.pitch_scale = 1.0


func set_rain_intensity(level: int) -> void:
	rain_level = clampi(level, 0, 2)
	if rain_player == null:
		return
	if rain_level <= 0 or not _sfx_enabled():
		rain_started = false
		if rain_player.playing:
			rain_player.stop()
		return
	if rain_player.stream == null and streams.has("rain_ambient"):
		rain_player.stream = streams["rain_ambient"] as AudioStream
	_update_rain_volume()
	rain_started = true
	if not rain_player.playing:
		rain_player.play()


func _update_rain_volume() -> void:
	if rain_player == null:
		return
	var factor: float = 0.16 if rain_level >= 2 else 0.10
	var volume: float = _setting_float("sfx_volume", 1.0) * factor
	rain_player.volume_db = linear_to_db(maxf(volume, 0.001)) if volume > 0.01 else -80.0


func _on_rain_finished() -> void:
	if rain_started and rain_level > 0 and _sfx_enabled():
		_update_rain_volume()
		rain_player.play()


func apply_volumes() -> void:
	if music_player == null:
		return
	_flush_pending_music()
	if _music_fade_tween != null and _music_fade_tween.is_valid():
		_music_fade_tween.kill()
	var music_volume: float = _setting_float("music_volume", 0.8)
	music_player.volume_db = linear_to_db(maxf(music_volume, 0.001)) if music_volume > 0.01 else -80.0
	if rain_started:
		_update_rain_volume()


func fade_music(scale_factor: float, duration: float) -> void:
	if music_player == null:
		return
	_flush_pending_music()
	var music_volume: float = _setting_float("music_volume", 0.8) * scale_factor
	var target_db: float = linear_to_db(maxf(music_volume, 0.001)) if music_volume > 0.01 else -80.0
	if _music_fade_tween != null and _music_fade_tween.is_valid():
		_music_fade_tween.kill()
	_music_fade_tween = create_tween()
	_music_fade_tween.tween_property(music_player, "volume_db", target_db, duration)


func set_music_variant(time_index: int) -> void:
	var key: String = "music_" + str(clampi(time_index, 0, 3))
	if not streams.has(key) or music_player == null:
		return
	var target: AudioStream = streams[key] as AudioStream
	if music_player.stream == target:
		return
	if not music_started or music_player.stream_paused or not is_inside_tree():
		music_player.stream = target
		if music_started and not music_player.stream_paused:
			music_player.play()
		return
	if _music_fade_tween != null and _music_fade_tween.is_valid():
		_music_fade_tween.kill()
	_pending_music_stream = target
	var base_volume: float = _setting_float("music_volume", 0.8)
	var base_db: float = linear_to_db(maxf(base_volume, 0.001)) if base_volume > 0.01 else -80.0
	_music_fade_tween = create_tween()
	_music_fade_tween.tween_property(music_player, "volume_db", -40.0, 0.22)
	_music_fade_tween.tween_callback(_switch_music_stream)
	_music_fade_tween.tween_property(music_player, "volume_db", base_db, 0.35)


func _switch_music_stream() -> void:
	if music_player == null or _pending_music_stream == null:
		return
	music_player.stream = _pending_music_stream
	_pending_music_stream = null
	music_player.play()


func _flush_pending_music() -> void:
	if _pending_music_stream == null or music_player == null:
		return
	music_player.stream = _pending_music_stream
	_pending_music_stream = null
	if music_started and not music_player.stream_paused:
		music_player.play()


func _setting_float(key: String, default_value: float) -> float:
	var save_node: Node = get_node_or_null("/root/SaveData")
	if save_node == null or not save_node.has_method("setting_float"):
		return default_value
	return float(save_node.call("setting_float", key, default_value))


func start_music() -> void:
	if music_started:
		return
	if music_player.stream != null:
		music_player.play()
		music_started = true


func set_music_enabled(enabled: bool) -> void:
	if enabled:
		if not music_started and music_player.stream != null:
			music_player.play()
			music_started = true
		music_player.stream_paused = false
	else:
		music_player.stream_paused = true


func set_music_suspended(suspended: bool) -> void:
	if not _music_enabled():
		music_player.stream_paused = true
	else:
		music_player.stream_paused = suspended


func _sfx_enabled() -> bool:
	return _setting_enabled("sfx")


func _music_enabled() -> bool:
	return _setting_enabled("music")


func _setting_enabled(key: String) -> bool:
	var save_node: Node = get_node_or_null("/root/SaveData")
	if save_node == null:
		return true
	if save_node.has_method("setting_enabled"):
		return bool(save_node.call("setting_enabled", key))
	return true


func _on_music_finished() -> void:
	if music_started and _music_enabled():
		music_player.play()


func _make_stream(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in samples.size():
		var value: float = clampf(samples[i], -1.0, 1.0)
		bytes.encode_s16(i * 2, int(value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = bytes
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream


func _tone_stream(freqs: Array, step_duration: float, volume: float) -> AudioStreamWAV:
	var total: int = int(float(freqs.size()) * step_duration * float(MIX_RATE))
	var samples := PackedFloat32Array()
	samples.resize(total)
	var step_frames: int = int(step_duration * float(MIX_RATE))
	for i: int in total:
		var step_index: int = mini(i / maxi(step_frames, 1), freqs.size() - 1)
		var freq: float = float(freqs[step_index])
		var local: int = i - step_index * step_frames
		var envelope: float = 1.0 - float(local) / float(maxi(step_frames, 1))
		envelope = envelope * envelope
		samples[i] = sin(TAU * freq * float(i) / float(MIX_RATE)) * volume * envelope
	return _make_stream(samples)


func _sweep_stream(freq_start: float, freq_end: float, duration: float, volume: float) -> AudioStreamWAV:
	var total: int = int(duration * float(MIX_RATE))
	var samples := PackedFloat32Array()
	samples.resize(total)
	var phase: float = 0.0
	for i: int in total:
		var t: float = float(i) / float(maxi(total, 1))
		var freq: float = lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(MIX_RATE)
		var envelope: float = sin(PI * t)
		samples[i] = sin(phase) * volume * envelope
	return _make_stream(samples)


func _noise_stream(duration: float, volume: float, cutoff: float) -> AudioStreamWAV:
	var total: int = int(duration * float(MIX_RATE))
	var samples := PackedFloat32Array()
	samples.resize(total)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var smooth: float = 0.0
	var alpha: float = clampf(cutoff / float(MIX_RATE), 0.02, 0.60)
	for i: int in total:
		smooth = lerpf(smooth, rng.randf_range(-1.0, 1.0), alpha)
		var t: float = float(i) / float(maxi(total, 1))
		var envelope: float = (1.0 - t) * (0.35 + 0.65 * sin(PI * clampf(t, 0.0, 1.0)))
		samples[i] = smooth * volume * envelope
	return _make_stream(samples)


func _music_stream_variant(time_index: int) -> AudioStreamWAV:
	var all_chords: Array = [
		[[261.63, 329.63, 392.0], [196.0, 246.94, 293.66], [220.0, 261.63, 329.63], [174.61, 220.0, 261.63]],
		[[261.63, 329.63, 392.0], [174.61, 220.0, 261.63], [196.0, 246.94, 293.66], [261.63, 329.63, 392.0]],
		[[174.61, 220.0, 261.63], [220.0, 261.63, 329.63], [196.0, 246.94, 293.66], [174.61, 220.0, 261.63]],
		[[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [196.0, 246.94, 293.66], [164.81, 196.0, 246.94]],
	]
	var all_melodies: Array = [
		[523.25, 0.0, 659.25, 0.0, 783.99, 0.0, 659.25, 0.0],
		[523.25, 659.25, 783.99, 1046.5, 783.99, 659.25, 523.25, 659.25],
		[659.25, 783.99, 880.0, 783.99, 659.25, 587.33, 523.25, 587.33],
		[440.0, 523.25, 659.25, 523.25, 440.0, 392.0, 440.0, 0.0],
	]
	var volumes: Array[float] = [0.80, 1.0, 0.90, 0.55]
	var note_lengths: Array[float] = [0.50, 0.50, 0.50, 0.65]
	var chords: Array = all_chords[clampi(time_index, 0, 3)] as Array
	var melody: Array = all_melodies[clampi(time_index, 0, 3)] as Array
	var volume_factor: float = volumes[clampi(time_index, 0, 3)]
	var note_seconds: float = note_lengths[clampi(time_index, 0, 3)]
	var seconds: float = 8.0
	var total: int = int(seconds * float(MIX_RATE))
	var samples := PackedFloat32Array()
	samples.resize(total)
	var note_frames: int = int(note_seconds * float(MIX_RATE))
	for i: int in total:
		var chord_index: int = mini(i / int(2.0 * float(MIX_RATE)), chords.size() - 1)
		var chord: Array = chords[chord_index] as Array
		var value: float = 0.0
		for freq_v: Variant in chord:
			value += sin(TAU * float(freq_v) * float(i) / float(MIX_RATE)) * 0.045
		var note_index: int = mini(i / maxi(note_frames, 1), melody.size() - 1)
		var note_freq: float = float(melody[note_index])
		if note_freq > 0.0:
			var note_local: float = float(i % maxi(note_frames, 1)) / float(maxi(note_frames, 1))
			var note_env: float = sin(PI * clampf(note_local, 0.0, 1.0))
			value += sin(TAU * note_freq * float(i) / float(MIX_RATE)) * 0.075 * note_env
		samples[i] = value * volume_factor
	# Replay through the finished signal instead of stream looping:
	# looping generated WAV data crashes the Android AudioTrack callback
	# on some drivers when playback wraps at the loop point.
	return _make_stream(samples)
