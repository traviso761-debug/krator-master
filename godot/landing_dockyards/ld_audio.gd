extends Node
## SYNTHESIZED HARBOR AUDIO ENGINE FOR THE LANDING DOCKYARDS & QUAY (2026-12-30):
## Procedural wharf crane chain ratchets, Fresnel lens brass gears, drydock sluice rush,
## boiling pine-pitch bubble, steam-box hiss, portage convoy dispatch bell, assay balance ping,
## rope-walk jack whirr, mooring hawser groan, and gold qud clink.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 85.0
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
	var dur := 1.2
	match kind:
		"bell": dur = 2.4
		"crane", "sluice", "steam": dur = 1.8
		"beacon", "capstan", "rope": dur = 1.4
		"pitch", "mallet", "forge": dur = 1.1
		"coin", "scale": dur = 0.9
		_: dur = 1.0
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
			"crane":
				# Heavy iron chain winch ratchet + timber jib groan
				var pawl := 1.0 if fmod(t * 11.0, 1.0) < 0.16 else 0.0
				s = 0.34 * pawl * (sin(TAU * 420.0 * t) + 0.5 * noise) * exp(-t * 1.1) + 0.18 * sin(TAU * 92.0 * t) * sin(PI * minf(t / dur, 1.0))
			"beacon":
				# Clockwork Fresnel brass lens ring turning + warm oil wick roar
				var click := 1.0 if fmod(t * 16.0, 1.0) < 0.10 else 0.0
				s = 0.24 * click * sin(TAU * 1320.0 * t) * exp(-t * 1.6) + 0.22 * noise * sin(PI * minf(t / dur, 1.0)) * 0.45 + 0.24 * sin(TAU * 660.0 * t) * exp(-maxf(t - 0.3, 0.0) * 3.0)
			"sluice":
				# Deep capstan clunk + draining drydock culvert water rush
				var clunk := 0.42 * sin(TAU * 110.0 * t) * exp(-t * 9.0)
				s = clunk + 0.34 * noise * sin(PI * minf(t / dur, 1.0))
			"steam":
				# Hissing hardwood plank steam-box release valve
				s = 0.40 * noise * sin(PI * minf(t / dur, 1.0)) * exp(-t * 0.8) + 0.10 * sin(TAU * 2100.0 * t) * exp(-t * 2.5)
			"pitch":
				# Bubbling black pine-pitch cauldron + charcoal crackle
				var pop := 1.0 if fmod(t * 7.5, 1.0) < 0.12 else 0.0
				s = 0.24 * pop * sin(TAU * 240.0 * t) + 0.16 * noise * env
			"bell":
				# Heavy cast-bronze Portage Convoy Dispatch Bell
				s = (0.44 * sin(TAU * 392.0 * t) + 0.28 * sin(TAU * 784.0 * t) + 0.16 * sin(TAU * 1175.0 * t)) * exp(-t * 1.25)
			"forge", "mallet":
				# Caulking mallet / wheelwright iron-tire hammer strikes
				var hit := exp(-fmod(t, 0.38) * 18.0)
				s = (0.42 * sin(TAU * (880.0 if kind == "forge" else 210.0) * t) + 0.18 * noise) * hit
			"capstan", "rope":
				# Creaking hemp hawser & wooden twisting-jack spindle
				var creak := sin(TAU * (150.0 + 40.0 * sin(TAU * 3.0 * t)) * t)
				s = (0.28 * creak + 0.16 * noise) * sin(PI * minf(t / dur, 1.0))
			"scale", "coin":
				# Crisp gold qud & brass bullion balance ping
				s = (0.40 * sin(TAU * 2480.0 * t) + 0.26 * sin(TAU * 3720.0 * t)) * exp(-t * 6.0)
			_:
				s = (0.28 * sin(TAU * 260.0 * t) + 0.18 * noise) * env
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
