extends Node

const MIX_RATE := 22050
const PLAYER_COUNT := 6

var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var music_player: AudioStreamPlayer
var music_started: bool = false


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
	streams["shield"] = _tone_stream([220.0, 330.0], 0.14, 0.40)
	streams["crash"] = _noise_stream(0.35, 0.50, 320.0)
	streams["gameover"] = _tone_stream([392.0, 329.63, 261.63], 0.18, 0.34)
	streams["unlock"] = _tone_stream([659.25, 783.99, 987.77, 1318.5], 0.09, 0.34)
	music_player.stream = _music_stream()


func play(sound_name: String) -> void:
	if not _sfx_enabled():
		return
	if not streams.has(sound_name):
		return
	for player: AudioStreamPlayer in players:
		if not player.playing:
			player.stream = streams[sound_name] as AudioStream
			player.play()
			return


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


func _music_stream() -> AudioStreamWAV:
	var seconds: float = 8.0
	var total: int = int(seconds * float(MIX_RATE))
	var samples := PackedFloat32Array()
	samples.resize(total)
	var chords: Array = [
		[261.63, 329.63, 392.0],
		[220.0, 261.63, 329.63],
		[174.61, 220.0, 261.63],
		[196.0, 246.94, 293.66],
	]
	var melody: Array = [523.25, 659.25, 783.99, 659.25, 523.25, 659.25, 880.0, 783.99]
	var note_frames: int = int(0.5 * float(MIX_RATE))
	for i: int in total:
		var chord_index: int = mini(i / int(2.0 * float(MIX_RATE)), chords.size() - 1)
		var chord: Array = chords[chord_index] as Array
		var value: float = 0.0
		for freq_v: Variant in chord:
			value += sin(TAU * float(freq_v) * float(i) / float(MIX_RATE)) * 0.045
		var note_index: int = mini(i / maxi(note_frames, 1), melody.size() - 1)
		var note_local: float = float(i % maxi(note_frames, 1)) / float(maxi(note_frames, 1))
		var note_env: float = sin(PI * clampf(note_local, 0.0, 1.0))
		value += sin(TAU * float(melody[note_index]) * float(i) / float(MIX_RATE)) * 0.075 * note_env
		samples[i] = value
	# Replay through the finished signal instead of stream looping:
	# looping generated WAV data crashes the Android AudioTrack callback
	# on some drivers when playback wraps at the loop point.
	return _make_stream(samples)
