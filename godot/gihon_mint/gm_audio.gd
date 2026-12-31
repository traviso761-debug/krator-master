extends Node
## SYNTHESIZED AUDIO ENGINE FOR GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE (2026-12-30):
## Procedural coin-press THUNK-CLINK, smeltery furnace bellows, brass assay scale chime,
## vaulted bronze alarm bell, drawbridge chains, chahar-bagh fountain splash, dynamo chug,
## triple-lock vault iron tumbler, and Golden Tears cipher wheel clicks.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 75.0
		p.unit_size = 6.5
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
	var dur := 1.0
	match kind:
		"press", "alarm": dur = 1.8
		"bellows", "dynamo", "fountain": dur = 1.5
		"scale", "coin", "cipher": dur = 1.1
		"chains", "vault": dur = 1.4
		_: dur = 0.9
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
			"press":
				# Heavy screw-press THUNK at t=0.05 + sovereign gold qud CLINK at t=0.35!
				var thunk := (0.65 * sin(TAU * 68.0 * t) + 0.25 * noise) * exp(-t * 9.0)
				var ct := maxf(0.0, t - 0.32)
				var clink := (0.45 * sin(TAU * 2840.0 * ct) + 0.28 * sin(TAU * 4260.0 * ct)) * exp(-ct * 6.0) * (1.0 if t > 0.32 else 0.0)
				s = thunk + clink
			"alarm":
				# Urgent bronze fortress alarm bell tolling twice
				var t2 := fmod(t, 0.72)
				s = (0.52 * sin(TAU * 540.0 * t2) + 0.30 * sin(TAU * 1095.0 * t2) + 0.16 * sin(TAU * 1630.0 * t2)) * exp(-t2 * 3.4)
			"bellows":
				# Charcoal furnace whoosh + ember crackle
				s = (0.34 * noise * sin(PI * minf(t / dur, 1.0))) + 0.18 * sin(TAU * 92.0 * t) * exp(-t * 1.4)
			"dynamo":
				# 8% oil-licence generator rhythmic flywheel chug + electric arc hum
				var chug := 0.32 * sin(TAU * 120.0 * t) * (0.6 + 0.4 * sin(TAU * 6.0 * t))
				s = chug + 0.18 * sin(TAU * 240.0 * t) * exp(-t * 0.8) + 0.08 * noise * env
			"scale", "coin":
				s = (0.46 * sin(TAU * 2420.0 * t) + 0.26 * sin(TAU * 3630.0 * t)) * exp(-t * 5.8)
			"chains", "vault":
				var clank := 0.42 * sin(TAU * 155.0 * t) * exp(-fmod(t, 0.28) * 14.0)
				s = clank + 0.22 * noise * exp(-t * 2.4)
			"fountain":
				s = 0.24 * noise * sin(PI * minf(t / dur, 1.0)) + 0.14 * sin(TAU * (380.0 + 180.0 * fmod(t * 5.0, 1.0)) * t) * env
			"cipher":
				var click := 1.0 if fmod(t * 14.0, 1.0) < 0.16 else 0.0
				s = 0.32 * click * (sin(TAU * 940.0 * t) + 0.35 * noise)
			_:
				s = (0.36 * sin(TAU * 310.0 * t) + 0.16 * noise) * env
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
