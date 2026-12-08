extends Node

var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var mix_rate: float = 22050.0

func _ready() -> void:
	player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = mix_rate
	gen.buffer_length = 0.65
	player.stream = gen
	player.volume_db = -8.0
	add_child(player)
	player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback

func _input(event: InputEvent) -> void:
	if player != null and not player.playing:
		if event is InputEventKey or event is InputEventMouseButton:
			player.play()
			playback = player.get_stream_playback() as AudioStreamGeneratorPlayback

func play_sfx(sfx_name: String) -> void:
	if player == null:
		return
	if not player.playing:
		player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return

	match sfx_name:
		"stake_swing":
			_push_tone(260.0, 110.0, 0.08, 0.28, true)
		"stake_hit":
			_push_tone(190.0, 58.0, 0.14, 0.45, true)
		"garlic":
			_push_chime([680.0, 920.0, 1180.0], 0.06, 0.24)
		"repair":
			_push_chime([165.0, 210.0], 0.075, 0.38)
		"door":
			_push_tone(145.0, 195.0, 0.11, 0.26, false)
		"wood_hit":
			_push_tone(125.0, 48.0, 0.11, 0.36, true)
		"pickup":
			_push_chime([440.0, 660.0], 0.065, 0.26)
		"heal":
			_push_chime([392.0, 493.88, 587.33], 0.075, 0.28)
		"player_hurt":
			_push_tone(135.0, 42.0, 0.18, 0.48, true)
		"night_howl":
			_push_tone(310.0, 145.0, 0.42, 0.30, false)
		"dawn_chime":
			_push_chime([523.25, 659.25, 783.99], 0.12, 0.26)
		"boss_roar":
			_push_tone(115.0, 46.0, 0.42, 0.46, true)
		"special_activate":
			_push_chime([330.0, 440.0, 659.25, 880.0], 0.08, 0.34)
		"special_hit":
			_push_tone(240.0, 42.0, 0.22, 0.55, true)

func _push_tone(freq_start: float, freq_end: float, duration: float, volume: float, add_noise: bool) -> void:
	var total_frames: int = int(mix_rate * duration)
	var available: int = playback.get_frames_available()
	var count: int = mini(total_frames, available)
	if count <= 0:
		return
	var phase: float = 0.0
	for i in range(count):
		var t: float = float(i) / float(maxi(total_frames, 1))
		var freq: float = lerpf(freq_start, freq_end, t)
		var env: float = (1.0 - t) * (1.0 - t)
		phase += TAU * freq / mix_rate
		var sample: float = sin(phase)
		if add_noise:
			sample = sample * 0.65 + randf_range(-1.0, 1.0) * 0.35
		var out: float = clampf(sample * env * volume, -0.95, 0.95)
		playback.push_frame(Vector2(out, out))

func _push_chime(freqs: Array, note_duration: float, volume: float) -> void:
	for f in freqs:
		var freq_val: float = float(f)
		var total_frames: int = int(mix_rate * note_duration)
		var available: int = playback.get_frames_available()
		var count: int = mini(total_frames, available)
		if count <= 0:
			return
		var phase: float = 0.0
		for i in range(count):
			var t: float = float(i) / float(maxi(total_frames, 1))
			var env: float = sin(minf(t * 6.0, 1.0) * PI * 0.5) * (1.0 - t)
			phase += TAU * freq_val / mix_rate
			var sample: float = sin(phase) + 0.25 * sin(phase * 2.0)
			var out: float = clampf(sample * env * volume, -0.95, 0.95)
			playback.push_frame(Vector2(out, out))
