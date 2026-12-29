class_name SoundFX
extends Node
## Leichter prozeduraler Sound-Generator ohne externe Audiodateien, inkl. Lautstärke-Regelung.

const SAMPLE_RATE := 22050

var enabled: bool = true
var volume: float = 0.8

var _player_pool: Array[AudioStreamPlayer] = []
var _streams := {}


func _ready() -> void:
	for i in range(4):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_player_pool.append(player)
	_apply_volume()

	_streams["swipe"] = _make_sweep(340.0, 620.0, 0.085, 0.28, false)
	_streams["tick"] = _make_tone(780.0, 0.03, 0.14)
	_streams["good"] = _make_arpeggio([523.25, 659.25], 0.06, 0.2)
	_streams["bad"] = _make_sweep(280.0, 175.0, 0.14, 0.22, false)
	_streams["start"] = _make_arpeggio([392.0, 493.88, 587.33], 0.065, 0.22)
	_streams["milestone"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.075, 0.22)
	_streams["luck"] = _make_arpeggio([587.33, 739.99, 880.0], 0.055, 0.22)
	_streams["victory"] = _make_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.09, 0.25)
	_streams["gameover"] = _make_arpeggio([392.0, 349.23, 311.13, 261.63], 0.11, 0.26)


func set_volume(linear_val: float) -> void:
	volume = clampf(linear_val, 0.0, 1.0)
	_apply_volume()


func _apply_volume() -> void:
	var db := -80.0 if volume <= 0.005 else (linear_to_db(volume) - 3.0)
	for player in _player_pool:
		player.volume_db = db


func play(sfx_name: String) -> void:
	if not enabled or volume <= 0.005 or not _streams.has(sfx_name):
		return
	for player in _player_pool:
		if not player.playing:
			player.stream = _streams[sfx_name]
			player.play()
			return
	_player_pool[0].stream = _streams[sfx_name]
	_player_pool[0].play()


func _make_tone(freq: float, duration: float, amp: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(SAMPLE_RATE)
		var env := pow(1.0 - float(i) / float(count), 1.8)
		var s := sin(TAU * freq * t) * amp * env
		_write_pcm16(data, i, s)
	return _finalize_wav(data)


func _make_sweep(f_start: float, f_end: float, duration: float, amp: float, add_noise: bool) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var u := float(i) / float(count)
		var freq := lerpf(f_start, f_end, u)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := sin(PI * u) * (1.0 - 0.25 * u)
		var s := sin(phase) * amp * env
		if add_noise:
			s += (randf() * 2.0 - 1.0) * amp * 0.12 * env
		_write_pcm16(data, i, s)
	return _finalize_wav(data)


func _make_arpeggio(freqs: Array, note_len: float, amp: float) -> AudioStreamWAV:
	var note_samples := int(SAMPLE_RATE * note_len)
	var total := note_samples * freqs.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	for n in range(freqs.size()):
		var freq: float = freqs[n]
		for i in range(note_samples):
			var idx := n * note_samples + i
			var t := float(i) / float(SAMPLE_RATE)
			var u := float(i) / float(note_samples)
			var env := minf(1.0, u * 10.0) * pow(1.0 - u, 1.4)
			var s := (sin(TAU * freq * t) + 0.25 * sin(TAU * freq * 2.0 * t)) * amp * env
			_write_pcm16(data, idx, s)
	return _finalize_wav(data)


func _write_pcm16(data: PackedByteArray, sample_idx: int, val: float) -> void:
	var clamped := clampf(val, -1.0, 1.0)
	var pcm := int(clamped * 32767.0)
	data.encode_s16(sample_idx * 2, pcm)


func _finalize_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav
