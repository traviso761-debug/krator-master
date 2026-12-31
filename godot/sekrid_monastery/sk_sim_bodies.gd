extends RefCounted
## SEKRIḌ CRIMSON MONASTERY MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 64 citizens (28 unarmed Crimson Order monks, 2 Beacon liaisons, 2 Violet Storm couriers,
## 2 Rare Devisers archival scholars, 12 Sekriḍ villagers, 12 Cataract pilgrims, 4 boatmen,
## and 2 Askari garrison riders outside precinct) onto 100% verified post-override runtime
## MakeHuman MPFB2 outfits & pose clips in KratorSimCrowd!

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
	"abbot":           [["xanadu", "qib_prismarch_councillor"]],
	"archivist":       [["xanadu", "monk_crimson"]],
	"heliographer":    [["xanadu", "monk_crimson"]],
	"mirror_polisher": [["xanadu", "monk_crimson"]],
	"kora_monk":       [["xanadu", "monk_crimson"]],
	"scout_runner":    [["xanadu", "monk_crimson"]],
	"hospice_brother": [["xanadu", "monk_crimson"]],
	"beacon_liaison":  [["xanadu", "monk_beacon"]],
	"violet_courier":  [["xanadu", "monk_violet_storm"]],
	"deviser_scholar": [["xanadu", "house_rare_devisers"], ["xanadu", "rare_deviser_theodiga"]],
	"villager":        [["xanadu", "town"], ["xanadu", "guild"]],
	"pilgrim":         [["xanadu", "qib_kora_pilgrim"], ["xanadu", "pilgrim_festival_longsong"], ["xanadu", "priest"], ["xanadu", "rich"]],
	"boatman":         [["xanadu", "lake_boatman"]],
	"askari_rider":    [["xanadu", "askari"]],
}

const ELSE := {
	"qib_prismarch_councillor":  ["xanadu", "priest"],
	"monk_crimson":              ["xanadu", "priest"],
	"monk_beacon":               ["xanadu", "priest"],
	"monk_violet_storm":         ["xanadu", "priest"],
	"house_rare_devisers":       ["xanadu", "rich"],
	"rare_deviser_theodiga":     ["xanadu", "rich"],
	"qib_kora_pilgrim":          ["xanadu", "town"],
	"pilgrim_festival_longsong": ["xanadu", "town"],
	"lake_boatman":              ["xanadu", "town"],
}

## Role-calibrated idle pose schedules (every clip verified in godot/data/characters/clips.json!).
const ROLE_IDLE := {
	"abbot":           [["ual_arms_folded", 9.0], ["talk_open", 7.5], ["bow_formal", 6.0]],
	"archivist":       [["ops_cipher_write", 8.5], ["khipu_tie_read", 7.5], ["ual_talk", 7.0]],
	"heliographer":    [["zeijani_skylight_mirror_signal", 8.5], ["ops_map_point", 7.5], ["ual_arms_folded", 6.5]],
	"mirror_polisher": [["craft_bench", 9.0], ["ual_talk", 7.0]],
	"kora_monk":       [["bow_formal", 7.5], ["ual_arms_folded", 8.0], ["talk_open", 7.0]],
	"scout_runner":    [["khipu_tie_read", 8.0], ["ops_map_point", 8.0], ["ual_talk", 7.0]],
	"hospice_brother": [["pour_high_chai", 8.0], ["talk_open", 7.5], ["ual_talk", 7.0]],
	"beacon_liaison":  [["ops_map_point", 8.5], ["talk_open", 7.5], ["ual_arms_folded", 7.0]],
	"violet_courier":  [["khipu_tie_read", 8.0], ["ual_talk", 7.5], ["ual_arms_folded", 7.5]],
	"deviser_scholar": [["ops_cipher_write", 9.0], ["craft_bench", 7.5], ["ual_talk", 7.0]],
	"villager":        [["ual_talk", 8.5], ["talk_open", 7.5]],
	"pilgrim":         [["bow_formal", 7.5], ["ual_talk", 8.5], ["talk_open", 7.0]],
	"boatman":         [["ual_arms_folded", 8.0], ["ual_talk", 8.0]],
	"askari_rider":    [["ual_arms_folded", 10.0], ["ual_talk", 7.5]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("sk_role", "pilgrim"))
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
	var role := str(c.get("sk_role", "pilgrim"))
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
			"id": "Sekrid_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 63000 + int(c.get("i", i)) * 137,
			"group": "sekrid_monastery",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float, kora_active := false) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("sk_role", "pilgrim"))
	var clip := "ual_sit_talk"
	if sitting:
		if str(c.get("seat_id", "")).begins_with("vigil_"):
			clip = "monk_chant_seated"
		elif str(c.get("seat_id", "")).begins_with("tea_") or str(c.get("seat_id", "")).begins_with("ref_"):
			clip = "sit_drink"
		elif role in ["archivist", "deviser_scholar"]:
			clip = "write"
	else:
		clip = idle_clip_for(c, t)
	var move_clip := "monk_kora_walk_wheel" if (kora_active and bool(c.get("kora_eligible", false))) else "walk"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 63000 + int(c.get("i", 0)) * 137,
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
