extends "res://sanctum/sn_audio.gd"
## STRONGBOW ARCOLOGY SOUND ARCHITECTURE (extends sanctum/sn_audio.gd, procedural — zero audio files).
## Each zone carries its own acoustic signature:
##   t3       — mountain scarp wind across the deck, faint timber creak & market murmur
##   burned   — dead hollow drum air, occasional ash settle & distant water drip far down
##   lobby    — wide rotunda stone reverb, bazaar murmur, lift ropes, hollow water beneath the flooded vaults
##   terminus — caravan embers & wind whistling through crushed hull plates beyond the Last Lamp

const SbiPlan := preload("res://strongbow/inside/sbi_plan.gd")

const ROOMS_SB := {
	"t3":       [[0.62, 35.0], {"wind": -18.0, "murmur": -24.0, "creak": -26.0}, "stone"],
	"burned":   [[0.24, 85.0], {"air": -22.0, "drip": -28.0}, "stone"],
	"lobby":    [[0.32, 65.0], {"murmur": -16.0, "water": -26.0, "creak": -27.0}, "stone"],
	"terminus": [[0.28, 75.0], {"wind": -20.0, "air": -23.0}, "stone"],
}
const BEDS_SB := ["air", "wind", "murmur", "creak", "drip", "water"]
const CUES_SB := ["step.stone.0", "step.stone.1", "step.stone.2", "step.soft.0", "step.soft.1", "step.wood.0", "step.wood.1", "step.gravel.0", "step.gravel.1", "cloth", "paper", "wood", "take", "chime", "door", "slab", "rope", "latch"]


func _init() -> void:
	its_rooms = ROOMS_SB
	its_beds = BEDS_SB
	its_cues = CUES_SB
	its_plan = SbiPlan


func made(n: String) -> AudioStreamWAV:
	var g := RandomNumberGenerator.new()
	g.seed = hash("strongbow " + n)
	match n:
		"wind":
			return _wav(_wind(g), LOW, true)
		"water":
			return _wav(_water(g), RATE, true)
		"creak":
			var s := _noise(g, int(9.0 * LOW), LOW, 210.0, 60.0)
			for i in s.size():
				s[i] *= 0.25 + 0.35 * pow(0.5 + 0.5 * sin(TAU * float(i) / (2.7 * LOW)), 4.0)
			return _wav(s, LOW, true)
		"drip":
			var s := _buf(10.0, RATE)
			for q in 14:
				var at := int(g.randf() * (s.size() - RATE))
				_add(s, at, g.randf_range(650.0, 1400.0), g.randf_range(0.12, 0.55), 0.03, RATE, 2200.0)
			return _wav(s, RATE, true)
		"slab":
			var s := _noise(g, int(1.6 * RATE), RATE, 280.0, 55.0)
			for i in s.size():
				var t := float(i) / RATE
				s[i] *= smoothstep(0.0, 0.04, t) * exp(-t / 0.38) * 1.8
			_add(s, int(0.08 * RATE), 52.0, 0.95, 0.18, RATE, -15.0)
			return _wav(s, RATE)
		"rope":
			var s := _noise(g, int(1.2 * RATE), RATE, 1100.0, 260.0)
			for i in s.size():
				var t := float(i) / RATE
				s[i] *= smoothstep(0.0, 0.1, t) * smoothstep(1.2, 0.7, t) * (0.4 + 0.6 * sin(TAU * 18.0 * t))
			return _wav(s, RATE)
		"latch":
			var s := _buf(0.45, RATE)
			_add(s, 0, 1280.0, 0.7, 0.018, RATE)
			_add(s, int(0.08 * RATE), 540.0, 0.85, 0.032, RATE)
			return _wav(s, RATE)
		"door":
			var s := _noise(g, int(0.85 * RATE), RATE, 340.0, 75.0)
			for i in s.size():
				var t := float(i) / RATE
				s[i] *= smoothstep(0.0, 0.12, t) * smoothstep(0.85, 0.5, t)
			_add(s, int(0.70 * RATE), 98.0, 0.75, 0.06, RATE)
			return _wav(s, RATE)
	return make(n)
