extends Node
## SYNTHESIZED AUDIO ENGINE FOR SINYUAS-RILZ MOVING REED SHRINE (2026-12-30):
## Procedural departure bronze bell, creaking lashed reeds, water-driven Wave-Wheel clatter,
## harmonic Reed Wind-Organ Gīt breath-chords, Qorī weir sluice rush, wooden mat-loom clack,
## honey-milk water-well pour, floating lantern chime, and gentle lakeside marsh ambiance.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 80.0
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
		"bell", "organ": dur = 2.2
		"weir", "sail": dur = 1.8
		"loom", "wheel", "rope": dur = 1.3
		"pour", "splash", "chime", "coin": dur = 1.0
		_: dur = 0.9
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.2)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"bell":
				# Deep bronze shrine departure & channel-ring bell (330 + 660 + 987 Hz)
				s = (0.44 * sin(TAU * 330.0 * t) + 0.28 * sin(TAU * 660.0 * t) * exp(-t * 0.9) + 0.18 * sin(TAU * 987.8 * t) * exp(-t * 2.4)) * exp(-t * 1.1)
			"organ":
				# Warm multi-harmonic Reed Wind-Organ Gīt breath-chord (196 + 293.7 + 392 + 493.9 Hz)
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.32 * sin(TAU * 196.0 * t) + 0.26 * sin(TAU * 293.66 * t) + 0.22 * sin(TAU * 392.0 * t) + 0.14 * sin(TAU * 493.88 * t) + 0.06 * noise) * swell
			"sail":
				# Cedar capstan creak + rhythmic poling water wash
				var creak := 0.26 * sin(TAU * (112.0 + 28.0 * sin(t * 7.0)) * t) * exp(-t * 0.8)
				s = creak + 0.24 * noise * sin(PI * minf(t / dur, 1.0))
			"weir":
				# Heavy timber weir lift + foaming Qorī stream rush
				var thud := 0.38 * sin(TAU * 124.0 * t) * exp(-t * 10.0)
				s = thud + 0.34 * noise * sin(PI * minf(t / dur, 1.0))
			"wheel":
				# Submerged Wave-Wheel wooden paddle clack + water drum hum
				var clack := 1.0 if fmod(t * 9.0, 1.0) < 0.16 else 0.0
				s = 0.26 * clack * (sin(TAU * 420.0 * t) + 0.35 * noise) + 0.22 * sin(TAU * 246.9 * t) * exp(-t * 1.6)
			"loom", "rope":
				# Crisp wooden shuttle & tight hemp reed-bundle lashing knock
				var tap := 1.0 if fmod(t * 6.0, 1.0) < 0.14 else 0.0
				s = 0.34 * tap * (sin(TAU * 310.0 * t) + 0.35 * noise) * exp(-t * 1.2)
			"pour", "splash":
				# Rippling clear reflection-well pour + soft resonant water drop
				s = 0.24 * noise * sin(PI * minf(t / dur, 1.0)) + 0.22 * sin(TAU * (380.0 + 220.0 * t) * t) * env
			"chime", "coin":
				s = (0.40 * sin(TAU * 1760.0 * t) + 0.26 * sin(TAU * 2637.0 * t)) * exp(-t * 5.2)
			_:
				s = (0.30 * sin(TAU * 260.0 * t) + 0.16 * noise) * env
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
