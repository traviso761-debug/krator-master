extends RefCounted
## GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 60 citizens across 15 Shrine Clergy, Covert Singers, Saffron History Monk,
## Merchant Summer-Villa Household, Heir's Emissaries, Orchardists, Pilgrims & Boatmen
## onto 100% verified post-override runtime MakeHuman MPFB2 outfits in KratorSimCrowd.
## Activates automatically whenever gitignored `godot/data/characters/pieces/` is on disk,
## and falls back cleanly to sculpted articulated Xanadu lakeside figures in `gb_folk.gd`.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"monk_chant_seated": Vector2(0.52, 0.04),
	"sit_drink": Vector2(0.46, 0.14),
	"write": Vector2(0.49, 0.10),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies.
const ROLE_OUTFITS := {
	"head_grammarian": [["xanadu", "qib_prismarch_councillor"]],
	"senior_keeper":   [["xanadu", "priest"]],
	"grammarian":      [["xanadu", "priest"], ["xanadu", "monk_azure"]],
	"watcher":         [["historians", "astronomer_monk"], ["xanadu", "monk_beacon"]],
	"dairy_steward":   [["xanadu", "town"]],
	"historian_monk":  [["xanadu_expats", "xan_saffron_prismarch"]],
	"singer":          [["xanadu", "qib_damsel_cantor"], ["xanadu", "qib_kora_pilgrim"]],
	"villa_steward":   [["xanadu", "magnate"]],
	"villa_owner":     [["xanadu", "magnate"], ["xanadu", "rich"]],
	"villa_gardener":  [["xanadu", "town"]],
	"heir_emissary":   [["xanadu", "sultan_court"], ["xanadu", "rich"]],
	"villa_guard":     [["xanadu", "askari"]],
	"orchardist":      [["xanadu", "town"], ["xanadu", "koldlod_miner"]],
	"pilgrim":         [["xanadu", "pilgrim_festival_longsong"], ["xanadu", "guild"], ["xanadu", "qib_kora_pilgrim"]],
	"boatman":         [["xanadu", "lake_boatman"]],
}

## Base runtime fallbacks if a specialized outfit's piece GLBs are absent on disk.
const ELSE := {
	"qib_prismarch_councillor":  ["xanadu", "priest"],
	"monk_azure":                ["xanadu", "priest"],
	"monk_beacon":               ["xanadu", "priest"],
	"astronomer_monk":           ["historians", "monk"],
	"xan_saffron_prismarch":     ["xanadu", "priest"],
	"qib_damsel_cantor":         ["xanadu", "town"],
	"qib_kora_pilgrim":          ["xanadu", "town"],
	"pilgrim_festival_longsong": ["xanadu", "town"],
	"koldlod_miner":             ["xanadu", "town"],
	"sultan_court":              ["xanadu", "rich"],
	"magnate":                   ["xanadu", "rich"],
	"lake_boatman":              ["xanadu", "town"],
}

## Role-calibrated idle pose schedules (every clip verified in godot/data/characters/clips.json!).
const ROLE_IDLE := {
	"head_grammarian": [["ual_arms_folded", 9.0], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"senior_keeper":   [["ops_cipher_write", 8.0], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"grammarian":      [["ops_cipher_write", 8.0], ["ual_talk", 7.5], ["bow_formal", 6.0]],
	"watcher":         [["ops_cipher_write", 8.5], ["ual_arms_folded", 7.5], ["ual_talk", 7.0]],
	"dairy_steward":   [["craft_bench", 8.5], ["ual_talk", 7.5], ["talk_open", 6.5]],
	"historian_monk":  [["ops_cipher_write", 9.0], ["craft_bench", 7.5], ["ual_arms_folded", 7.0]],
	"singer":          [["talk_open", 8.5], ["ual_talk", 7.5], ["bow_formal", 6.0]],
	"villa_steward":   [["ual_arms_folded", 8.5], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"villa_owner":     [["ual_talk", 8.5], ["talk_open", 7.5], ["ual_arms_folded", 7.0]],
	"villa_gardener":  [["craft_bench", 8.5], ["ual_talk", 7.5]],
	"heir_emissary":   [["ual_arms_folded", 9.5], ["ual_talk", 7.5], ["talk_open", 6.5]],
	"villa_guard":     [["ual_arms_folded", 10.0], ["ual_talk", 8.0]],
	"orchardist":      [["craft_bench", 8.0], ["talk_open", 7.5], ["ual_talk", 7.0]],
	"pilgrim":         [["bow_formal", 7.5], ["ual_talk", 8.5], ["talk_open", 7.0]],
	"boatman":         [["ual_arms_folded", 8.0], ["ual_talk", 8.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("gb_role", "pilgrim"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["pilgrim"])
	return opts[int(c.get("i", 0)) % opts.size()]


static func kit_for(c: Dictionary) -> Dictionary:
	var pair := pick_outfit(c)
	var sex := str(c.get("sex", "m"))
	return {
		"people": str(pair[0]),
		"tier": str(pair[1]),
		"body": "mpfb_female" if sex == "f" else "mpfb_male",
		"scale": 1.0,
	}


static func idle_clip_for(c: Dictionary, t: float) -> String:
	var role := str(c.get("gb_role", "pilgrim"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["pilgrim"])
	var total := 0.0
	for s: Array in sched:
		total += float(s[1])
	var u := fposmod(t + float(int(c.get("i", 0)) * 3.7), maxf(total, 1.0))
	for s: Array in sched:
		u -= float(s[1])
		if u <= 0.0:
			return str(s[0])
	return "ual_talk"


static func spawn_specs_for(citizens: Array) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	for i in citizens.size():
		var c: Dictionary = citizens[i]
		var k := kit_for(c)
		specs.append({
			"id": "Gardans_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 52000 + int(c.get("i", i)) * 137,
			"group": "gardans_brait",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float, kora_active := false) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("gb_role", "pilgrim"))
	var clip := "ual_sit_talk"
	if sitting:
		if role == "singer":
			clip = "monk_chant_seated"
		elif role in ["villa_steward", "villa_owner", "heir_emissary"]:
			clip = "sit_drink"
		elif role in ["grammarian", "senior_keeper", "head_grammarian"]:
			clip = "write"
	else:
		clip = idle_clip_for(c, t)
	var move_clip := "monk_kora_walk_wheel" if kora_active else "walk"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 52000 + int(c.get("i", 0)) * 137,
		"people": str(k["people"]),
		"tier": str(k["tier"]),
		"body": str(k["body"]),
		"scale": 1.0,
		"pos": o,
		"yaw": yaw,
		"clip": clip,
		"move_clip": move_clip,
		"sitting": sitting,
		"else_map": ELSE,
	}
