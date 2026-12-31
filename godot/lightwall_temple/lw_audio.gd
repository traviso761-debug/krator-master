extends Node
## SYNTHESIZED AUDIO ENGINE FOR LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE (2026-12-30):
## Crystalline spicule click-wheel chimes, bronze station-bell, wax count-lamp hush,
## steaming brass samovar pour, wet moonglass gangsaw, gloryhole roar, opal lapidary whirr,
## edge-runner stone pigment mill, Fifth Assay balance clink & hooded white shutter click.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 72.0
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
	var dur := 1.1
	match kind:
		"station_bell", "click_wheel": dur = 2.0
		"gloryhole", "gangsaw", "mill": dur = 1.6
		"count_lamps", "mirror_beam": dur = 1.4
		"pour", "coin", "shutter", "lapidary": dur = 1.0
		_: dur = 0.9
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
			"click_wheel":
				# Crystalline frost-willow spicule & opal chip clicks chiming in highland wind
				var tap := 1.0 if fmod(t * 11.0, 1.0) < 0.14 else 0.0
				s = 0.30 * tap * (sin(TAU * 1760.0 * t) + 0.55 * sin(TAU * 2637.0 * t)) * exp(-t * 1.1) + 0.16 * sin(TAU * 880.0 * t) * exp(-t * 2.2)
			"station_bell":
				# Dressed-salvage bronze railway station bell ringing under Timetable Shrine
				s = (0.42 * sin(TAU * 392.0 * t) + 0.28 * sin(TAU * 784.0 * t) + 0.18 * sin(TAU * 1176.0 * t)) * exp(-t * 1.35)
			"count_lamps":
				# Warm striking flint + hushed acoustic click-rib temple echo
				var click := 0.42 * noise * exp(-t * 22.0)
				s = click + 0.24 * sin(TAU * 196.0 * t) * sin(PI * minf(t / dur, 1.0))
			"gloryhole":
				# Roaring molten cullet furnace + bellows draw
				s = 0.34 * noise * sin(PI * minf(t / dur, 1.0)) + 0.22 * sin(TAU * 92.0 * t) * exp(-t * 0.9)
			"gangsaw":
				# Reciprocating wet copper saw-blades + splashing milky silica slurry
				var stroke := 0.5 + 0.5 * sin(TAU * 3.0 * t)
				s = (0.26 * noise * stroke + 0.16 * sin(TAU * 240.0 * t) * stroke) * sin(PI * minf(t / dur, 1.0))
			"lapidary":
				# High-pitched wet crystal-opal grinding lap wheel
				s = (0.22 * sin(TAU * 680.0 * t) + 0.14 * sin(TAU * 1020.0 * t) + 0.14 * noise) * sin(PI * minf(t / dur, 1.0))
			"mirror_beam":
				# Crisp brass vernier worm-gear clicks + luminous crystal harmonic
				var gear := 1.0 if fmod(t * 16.0, 1.0) < 0.12 else 0.0
				s = 0.22 * gear * sin(TAU * 1560.0 * t) * exp(-t * 2.0) + 0.28 * sin(TAU * 1046.5 * t) * exp(-maxf(t - 0.3, 0.0) * 2.4)
			"mill":
				# Heavy sandstone edge-runner rolling slow through wet opal spoil
				s = (0.28 * noise + 0.24 * sin(TAU * 78.0 * t)) * sin(PI * minf(t / dur, 1.0))
			"shutter":
				# Crisp brass shutter latch clicking open in total dark
				s = (0.45 * sin(TAU * 1320.0 * t) + 0.28 * noise) * exp(-t * 14.0)
			"coin":
				s = (0.42 * sin(TAU * 2640.0 * t) + 0.25 * sin(TAU * 3960.0 * t)) * exp(-t * 6.5)
			"pour":
				s = 0.24 * noise * sin(PI * minf(t / dur, 1.0)) + 0.18 * sin(TAU * (320.0 + 180.0 * t) * t) * env
			_:
				s = (0.30 * sin(TAU * 260.0 * t) + 0.14 * noise) * env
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
