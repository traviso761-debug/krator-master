extends RefCounted
## SUMMIT OF MT. ABORA MAKEHUMAN MPFB2 CHARACTER BRIDGE.
## Maps all 54 shrine citizens across Azure-Dream Stewards, Damsel Cantors, Luthiers,
## History Monks, 0.94x symmetric Glazier Prism-Keepers, Pan-Prismarchy Delegates,
## Pilgrims, Noble Patrons, Grēṭ-Āil Pack-Porters & Orchard Poets onto 100% verified
## post-override runtime MakeHuman MPFB2 outfits & pose clips in KratorSimCrowd.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const GLAZIER_SCALE := 0.94

const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"monk_chant_seated": Vector2(0.52, 0.04),
	"sit_drink": Vector2(0.46, 0.14),
	"write": Vector2(0.49, 0.10),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies.
const ROLE_OUTFITS := {
	"azure_dream_steward": [["xanadu", "monk_azure"]],
	"blue_caretaker":      [["xanadu", "monk_azure"]],
	"lead_damsel_cantor":  [["xanadu", "qib_damsel_cantor"]],
	"damsel_cantor":       [["xanadu", "qib_damsel_cantor"]],
	"luthier":             [["xanadu", "guild"]],
	"ephemeris_keeper":    [["xanadu_expats", "xan_saffron_prismarch"]],
	"history_monk":        [["historians", "astronomer_monk"]],
	"glazier_keeper":      [["glaziers", "prism_lens_optician"], ["glaziers", "xan_glazier_steward"]],
	"beacon_monk":         [["xanadu", "monk_beacon"]],
	"crimson_monk":        [["xanadu", "monk_crimson"]],
	"white_healer":        [["xanadu", "monk_white_lily"]],
	"violet_scholar":      [["xanadu", "monk_violet_storm"]],
	"pilgrim":             [["xanadu", "qib_kora_pilgrim"], ["xanadu", "pilgrim_festival_longsong"], ["xanadu", "town"], ["xanadu", "guild"]],
	"noble_patron":        [["xanadu", "sultan_court"], ["xanadu", "rich"]],
	"pack_porter":         [["xanadu", "lake_boatman"], ["xanadu", "koldlod_miner"]],
	"orchard_poet":        [["xanadu", "town"], ["xanadu", "pc_floral_envoy"]],
}

const ELSE := {
	"monk_azure":                ["xanadu", "priest"],
	"qib_damsel_cantor":         ["xanadu", "town"],
	"xan_saffron_prismarch":     ["xanadu", "priest"],
	"astronomer_monk":           ["historians", "monk"],
	"prism_lens_optician":       ["glaziers", "xan_glazier_steward"],
	"monk_beacon":               ["xanadu", "priest"],
	"monk_crimson":              ["xanadu", "priest"],
	"monk_white_lily":           ["xanadu", "priest"],
	"monk_violet_storm":         ["xanadu", "priest"],
	"qib_kora_pilgrim":          ["xanadu", "town"],
	"pilgrim_festival_longsong": ["xanadu", "town"],
	"sultan_court":              ["xanadu", "rich"],
	"lake_boatman":              ["xanadu", "town"],
	"koldlod_miner":             ["xanadu", "town"],
	"pc_floral_envoy":           ["xanadu", "town"],
}

## Role-calibrated idle pose schedules (100% verified in godot/data/characters/clips.json!)
const ROLE_IDLE := {
	"azure_dream_steward": [["ual_arms_folded", 9.0], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"blue_caretaker":      [["craft_bench", 8.0], ["ual_talk", 7.5], ["bow_formal", 6.5]],
	"lead_damsel_cantor":  [["talk_open", 8.5], ["bow_formal", 7.0], ["ual_talk", 7.5]],
	"damsel_cantor":       [["talk_open", 8.0], ["ual_talk", 7.5], ["bow_formal", 6.0]],
	"luthier":             [["craft_bench", 9.5], ["ual_talk", 7.0]],
	"ephemeris_keeper":    [["ops_cipher_write", 9.0], ["ual_arms_folded", 7.5], ["talk_open", 7.0]],
	"history_monk":        [["ops_cipher_write", 8.5], ["ual_talk", 7.5], ["bow_formal", 6.0]],
	"glazier_keeper":      [["craft_bench", 8.5], ["ops_cipher_write", 8.0], ["ual_talk", 7.0]],
	"beacon_monk":         [["ual_arms_folded", 8.5], ["ual_talk", 7.5]],
	"crimson_monk":        [["bow_formal", 7.5], ["ual_arms_folded", 8.0]],
	"white_healer":        [["talk_open", 8.0], ["ual_talk", 7.5]],
	"violet_scholar":      [["ops_cipher_write", 8.5], ["ual_talk", 7.5]],
	"pilgrim":             [["bow_formal", 7.5], ["ual_talk", 8.5], ["talk_open", 7.0]],
	"noble_patron":        [["ual_arms_folded", 8.5], ["ual_talk", 7.5]],
	"pack_porter":         [["craft_bench", 8.0], ["ual_talk", 7.5]],
	"orchard_poet":        [["talk_open", 8.5], ["ual_talk", 8.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("ab_role", "pilgrim"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["pilgrim"])
	return opts[int(c.get("i", 0)) % opts.size()]


static func scale_for(c: Dictionary) -> float:
	return GLAZIER_SCALE if str(c.get("ab_role", "")) == "glazier_keeper" else 1.0


static func kit_for(c: Dictionary) -> Dictionary:
	var pair := pick_outfit(c)
	var sex := str(c.get("sex", "m"))
	return {
		"people": str(pair[0]),
		"tier": str(pair[1]),
		"body": "mpfb_female" if sex == "f" else "mpfb_male",
		"scale": scale_for(c),
	}


static func idle_clip_for(c: Dictionary, t: float) -> String:
	var role := str(c.get("ab_role", "pilgrim"))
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
			"id": "Abora_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"scale": float(k["scale"]),
			"seed": 74000 + int(c.get("i", i)) * 139,
			"group": "mt_abora",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float, kora_active := false) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("ab_role", "pilgrim"))
	var sc := float(k["scale"])
	var clip := "ual_sit_talk"
	if sitting:
		if role in ["lead_damsel_cantor", "damsel_cantor"]:
			clip = "monk_chant_seated"
		elif role in ["ephemeris_keeper", "history_monk", "violet_scholar"]:
			clip = "write"
		elif role in ["pilgrim", "noble_patron", "orchard_poet", "azure_dream_steward"]:
			clip = "sit_drink"
	else:
		clip = idle_clip_for(c, t)
	var move_clip := "monk_kora_walk_wheel" if kora_active else "walk"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * (-sh.y * sc)
		o.y = at.y + (0.45 + HIP - sh.x) * sc
	return {
		"id": str(c["id"]),
		"seed": 74000 + int(c.get("i", 0)) * 139,
		"people": str(k["people"]),
		"tier": str(k["tier"]),
		"body": str(k["body"]),
		"scale": sc,
		"pos": o,
		"yaw": yaw,
		"clip": clip,
		"move_clip": move_clip,
		"sitting": sitting,
		"else_map": ELSE,
	}
