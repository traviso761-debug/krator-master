# KAudioBuses: the game's bus layout, built or repaired in code (core/audio/PLAN.md step A7's host). The same layout is
# written out as res://default_bus_layout.tres, which Godot loads by itself at start; ensure() makes it exist when that
# file was not picked up (an old export, a tool scene) and repairs a bus that lost its effect or its place.
#   Master (compressor + hard limiter)
#     rev_hall, rev_vault, rev_cave, rev_street   one AudioEffectReverb each, -> Master (a room's sound runs through one)
#     music, ambience, ui                         -> Master
#     sfx, voice                                  -> Master in the open, -> rev_<kind> in a room (set_room)
#     sfx_occ                                     a low-pass, -> sfx: a source behind a wall plays here (the occlusion helper)
# A bus may only send to a bus on its left, which is why the reverbs stand before the buses that feed them.
#   KAudioBuses.ensure() -> number of buses added or repaired
#   KAudioBuses.resolve(name) -> a bus that exists ("amb" is the cue records' name for ambience; unknown -> Master)
#   KAudioBuses.set_room(kind) / room()        "" or "open" is the open air
#   KAudioBuses.set_gain(bus, linear)  gain(bus)
extends RefCounted

const MASTER := &"Master"
const MUSIC := &"music"
const AMBIENCE := &"ambience"
const SFX := &"sfx"
const VOICE := &"voice"
const UI := &"ui"
const OCCLUDED := &"sfx_occ"
const ROOMS := ["hall", "vault", "cave", "street"]
## the order the buses stand in (index 0 is Master)
const ORDER := [&"rev_hall", &"rev_vault", &"rev_cave", &"rev_street", &"music", &"ambience", &"sfx", &"voice", &"ui", &"sfx_occ"]
const ALIAS := {"amb": "ambience", "master": "Master"}
## a room kind's reverb: [room_size, damping, spread, hipass, predelay_msec, predelay_feedback, wet]
const REVERB := {
	"hall": [0.62, 0.45, 0.9, 0.08, 45.0, 0.25, 0.22],
	"vault": [0.86, 0.3, 1.0, 0.05, 70.0, 0.35, 0.34],
	"cave": [0.95, 0.62, 1.0, 0.0, 110.0, 0.45, 0.42],
	"street": [0.28, 0.72, 0.6, 0.2, 24.0, 0.1, 0.1],
}
const OCC_CUTOFF_HZ := 900.0

static var _room := ""


static func rev_bus(kind: String) -> StringName:
	return StringName("rev_" + kind)


static func has(bus: StringName) -> bool:
	return AudioServer.get_bus_index(bus) >= 0


static func resolve(bus: String) -> StringName:
	var b := String(ALIAS.get(bus, bus))
	return StringName(b) if AudioServer.get_bus_index(b) >= 0 else MASTER


static func _effect_index(bus_i: int, cls: String) -> int:
	for e in AudioServer.get_bus_effect_count(bus_i):
		var fx := AudioServer.get_bus_effect(bus_i, e)
		if fx != null and fx.is_class(cls):
			return e
	return -1


static func _reverb(kind: String) -> AudioEffectReverb:
	var p: Array = REVERB[kind]
	var r := AudioEffectReverb.new()
	r.resource_name = "Reverb"
	r.room_size = p[0]
	r.damping = p[1]
	r.spread = p[2]
	r.hipass = p[3]
	r.predelay_msec = p[4]
	r.predelay_feedback = p[5]
	r.wet = p[6]
	r.dry = 1.0
	return r


static func ensure() -> int:
	var n := 0
	# every bus present
	for nm: StringName in ORDER:
		if AudioServer.get_bus_index(nm) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nm)
			n += 1
	# in order, so that every send points left
	for i in ORDER.size():
		var at := AudioServer.get_bus_index(ORDER[i])
		if at != i + 1:
			AudioServer.move_bus(at, i + 1)
			n += 1
	# sends: the room's for sfx and voice, sfx for the occluded bus, Master for the rest
	for nm: StringName in ORDER:
		var bi := AudioServer.get_bus_index(nm)
		var want := MASTER
		if nm == OCCLUDED:
			want = SFX
		elif (nm == SFX or nm == VOICE) and _room != "":
			want = rev_bus(_room)
		if AudioServer.get_bus_send(bi) != want:
			AudioServer.set_bus_send(bi, want)
	# effects
	if _effect_index(0, "AudioEffectCompressor") < 0:
		var c := AudioEffectCompressor.new()
		c.resource_name = "Compressor"
		c.threshold = -10.0
		c.ratio = 3.0
		c.attack_us = 2000.0
		c.release_ms = 250.0
		c.gain = 1.5
		AudioServer.add_bus_effect(0, c, 0)
		n += 1
	if _effect_index(0, "AudioEffectHardLimiter") < 0 and ClassDB.class_exists("AudioEffectHardLimiter"):
		var l: AudioEffect = ClassDB.instantiate("AudioEffectHardLimiter")
		l.resource_name = "HardLimiter"
		l.set("ceiling_db", -0.5)
		l.set("pre_gain_db", 0.0)
		l.set("release", 0.1)
		AudioServer.add_bus_effect(0, l)
		n += 1
	for kind: String in ROOMS:
		var bi := AudioServer.get_bus_index(rev_bus(kind))
		if _effect_index(bi, "AudioEffectReverb") < 0:
			AudioServer.add_bus_effect(bi, _reverb(kind))
			n += 1
	var oi := AudioServer.get_bus_index(OCCLUDED)
	if _effect_index(oi, "AudioEffectLowPassFilter") < 0:
		var lp := AudioEffectLowPassFilter.new()
		lp.resource_name = "LowPassFilter"
		lp.cutoff_hz = OCC_CUTOFF_HZ
		lp.resonance = 0.5
		AudioServer.add_bus_effect(oi, lp)
		n += 1
	return n


## the room the listener stands in: sfx and voice run through its reverb. "" or "open" (or a kind with no bus) is the open air
static func set_room(kind: String) -> void:
	var k := kind if ROOMS.has(kind) and has(rev_bus(kind)) else ""
	_room = k
	var to := rev_bus(k) if k != "" else MASTER
	for nm: StringName in [SFX, VOICE]:
		var bi := AudioServer.get_bus_index(nm)
		if bi >= 0:
			AudioServer.set_bus_send(bi, to)


static func room() -> String:
	return _room


## how much the occluded bus muffles: 0 (open, 12 kHz) to 1 (a thick wall, 350 Hz)
static func set_occlusion_depth(x: float) -> void:
	var oi := AudioServer.get_bus_index(OCCLUDED)
	if oi < 0:
		return
	var e := _effect_index(oi, "AudioEffectLowPassFilter")
	if e >= 0:
		(AudioServer.get_bus_effect(oi, e) as AudioEffectLowPassFilter).cutoff_hz = lerpf(12000.0, 350.0, clampf(x, 0.0, 1.0))


static func set_gain(bus: StringName, linear: float) -> void:
	var bi := AudioServer.get_bus_index(bus)
	if bi >= 0:
		AudioServer.set_bus_volume_db(bi, linear_to_db(maxf(linear, 0.0001)))


static func gain(bus: StringName) -> float:
	var bi := AudioServer.get_bus_index(bus)
	return db_to_linear(AudioServer.get_bus_volume_db(bi)) if bi >= 0 else 0.0
