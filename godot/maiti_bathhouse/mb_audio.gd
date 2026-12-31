extends Node
## SYNTHESIZED AUDIO ENGINE FOR MĀITI-PHĀUNTAN HERO BATHHOUSE (2026-12-30):
## Procedural Mighty Fountain geyser burst, bronze launch mooring bell, hammered dulcimer
## 3-mode arpeggios (Lake Calm / Pleasure-Dome Reel / Pilgrim Kora Hymn), marble salsabil splash,
## hypocaust bronze manifold valve hiss, herbal alembic bubble, nard dice clatter, and coin clink.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 75.0
		p.unit_size = 7.0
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
	var dur := 1.2
	match kind:
		"geyser", "dulcimer_calm", "dulcimer_reel", "dulcimer_hymn": dur = 2.2
		"valve", "sluice", "salsabil": dur = 1.6
		"bell": dur = 1.8
		"coin", "dice", "water": dur = 1.0
		_: dur = 0.95
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.4)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"bell":
				# Resonant Erehwon bronze launch mooring bell
				s = (0.48 * sin(TAU * 440.0 * t) + 0.28 * sin(TAU * 884.0 * t) + 0.16 * sin(TAU * 1326.0 * t)) * exp(-t * 2.1)
			"geyser":
				# Rising geothermal roar & steam hiss
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.36 * noise + 0.22 * sin(TAU * (78.0 + 24.0 * swell) * t)) * swell
			"salsabil", "water":
				# Musical rippling marble water cascade
				var rip := 0.5 + 0.5 * sin(TAU * 7.5 * t)
				s = (0.28 * noise * rip + 0.22 * sin(TAU * (380.0 + 140.0 * sin(TAU * 5.0 * t)) * t)) * exp(-t * 1.4)
			"valve", "sluice":
				var clunk := 0.38 * sin(TAU * 165.0 * t) * exp(-t * 14.0)
				s = clunk + 0.30 * noise * sin(PI * minf(t / dur, 1.0))
			"dulcimer_calm", "dulcimer_reel", "dulcimer_hymn":
				var notes: Array = [293.66, 329.63, 440.0, 523.25, 587.33] if kind == "dulcimer_calm" else ([329.63, 392.0, 493.88, 587.33, 659.25] if kind == "dulcimer_reel" else [261.63, 329.63, 392.0, 440.0, 523.25])
				var step := int(t * (4.5 if kind == "dulcimer_reel" else 2.8))
				var lt := fmod(t, 1.0 / (4.5 if kind == "dulcimer_reel" else 2.8))
				var f := float(notes[step % notes.size()])
				s = (0.42 * sin(TAU * f * t) + 0.24 * sin(TAU * f * 2.0 * t) + 0.12 * sin(TAU * f * 3.0 * t)) * exp(-lt * 5.5) * exp(-t * 0.45)
			"dice":
				var tap := 1.0 if fmod(t * 11.0, 1.0) < 0.18 else 0.0
				s = 0.40 * tap * noise * exp(-t * 3.5)
			"coin":
				s = (0.44 * sin(TAU * 2520.0 * t) + 0.24 * sin(TAU * 3780.0 * t)) * exp(-t * 6.0)
			_:
				s = (0.34 * sin(TAU * 310.0 * t) + 0.18 * noise) * env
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
