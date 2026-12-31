extends Node
## SYNTHESIZED AUDIO ENGINE FOR THE FAIRGROUND AT PHĒR (2026-12-30):
## Wharf crane ratchet, ceremonial dragon-boat drum boom, bronze fair-day bell,
## hydraulic cacao screw-press thud, copper dynamo knife-switch snap + electrical hum,
## Two Horns coin scales, Azure Dream lake bell, greased-timber cask chute & glass clink.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 75.0
		p.unit_size = 8.0
		add_child(p)
		_pool.append(p)


func play(kind: String, pos: Vector3, vol := 1.0) -> void:
	if _pool.is_empty():
		return
	var stream: AudioStreamWAV = _get_wav(kind)
	var p: AudioStreamPlayer3D = _pool[_idx % _pool.size()]
	_idx += 1
	p.stop()
	p.stream = stream
	p.global_position = pos
	p.volume_db = linear_to_db(clampf(vol, 0.05, 1.4))
	p.play()


func _get_wav(kind: String) -> AudioStreamWAV:
	if _cache.has(kind):
		return _cache[kind] as AudioStreamWAV
	var dur := 1.1
	match kind:
		"bell", "azure_bell", "drum": dur = 2.0
		"press", "dynamo", "crane": dur = 1.6
		"chute", "roaster": dur = 1.5
		"coin", "stamp", "glass": dur = 0.9
		_: dur = 1.0
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.5)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"drum":
				# Deep resonant lacquered dragon-boat prow drum boom
				var f := 74.0 + 48.0 * exp(-t * 14.0)
				s = (0.62 * sin(TAU * f * t) + 0.22 * sin(TAU * f * 1.58 * t) + 0.14 * noise * exp(-t * 18.0)) * exp(-t * 2.2)
			"bell":
				# Bright Fair-Day market bell
				s = (0.42 * sin(TAU * 440.0 * t) + 0.28 * sin(TAU * 882.0 * t) + 0.18 * sin(TAU * 1318.0 * t)) * exp(-t * 1.8)
			"azure_bell":
				# Serene lake-pilgrim bronze chime
				s = (0.38 * sin(TAU * 329.6 * t) + 0.28 * sin(TAU * 493.9 * t) + 0.20 * sin(TAU * 659.3 * t)) * exp(-t * 1.4)
			"press":
				# Heavy hydraulic cacao press screw groan & deep cake-press thud
				var thud := 0.45 * sin(TAU * 62.0 * t) * exp(-maxf(t - 0.55, 0.0) * 8.0) if t > 0.55 else 0.0
				s = 0.26 * sin(TAU * (110.0 + 35.0 * t) * t) * exp(-t * 1.6) + thud + 0.12 * noise * exp(-t * 2.0)
			"dynamo":
				# Crisp copper knife-switch snap + 60 Hz electric hum surge
				var snap := 0.55 * noise * exp(-t * 28.0)
				s = snap + (0.32 * sin(TAU * 120.0 * t) + 0.18 * sin(TAU * 240.0 * t) + 0.10 * sin(TAU * 360.0 * t)) * sin(PI * minf(t / dur, 1.0))
			"crane":
				# Wooden wharf jib crane ratchet clicks
				var click := 1.0 if fmod(t * 10.0, 1.0) < 0.16 else 0.0
				s = 0.34 * click * (sin(TAU * 420.0 * t) + 0.5 * noise) * exp(-t * 0.9)
			"chute":
				# Sliding timber cask-chute bolt clank + rolling barrel rumble
				var bolt := 0.48 * sin(TAU * 190.0 * t) * exp(-t * 14.0)
				s = bolt + 0.28 * noise * sin(PI * minf(t / dur, 1.0)) + 0.22 * sin(TAU * 85.0 * t) * exp(-t * 1.8)
			"roaster":
				# Turning bronze cacao roaster hiss & ember crackle
				s = 0.26 * noise * sin(PI * minf(t / dur, 1.0)) + 0.22 * sin(TAU * 140.0 * t) * exp(-t * 1.4)
			"coin":
				s = (0.42 * sin(TAU * 2640.0 * t) + 0.26 * sin(TAU * 3960.0 * t)) * exp(-t * 6.5)
			"glass":
				s = (0.44 * sin(TAU * 1760.0 * t) + 0.24 * sin(TAU * 2820.0 * t)) * exp(-t * 5.2)
			"stamp":
				s = (0.40 * sin(TAU * 160.0 * t) + 0.26 * noise) * exp(-t * 12.0)
			_:
				s = (0.32 * sin(TAU * 290.0 * t) + 0.16 * noise) * env
		var iv := clampi(int(s * 24000.0), -32767, 32767)
		data[i * 2] = iv & 0xff
		data[i * 2 + 1] = (iv >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	_cache[kind] = wav
	return wav
