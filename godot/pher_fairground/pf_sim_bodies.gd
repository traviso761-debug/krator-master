extends RefCounted
## THE FAIRGROUND AT PHĒR — MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 68 citizens across 16 fairground roles (Customs, Two Horns, Cacao Pressers,
## Dynamo Engineers, Lamp-Tenders, Stallkeepers, Ferrymen, Mountain Caravaners, Smugglers,
## Azure Pilgrims & Fairgoers) onto 100% verified post-override runtime MPFB2 outfits & clips!
## Activates automatically whenever gitignored `godot/data/characters/pieces/` is on disk,
## and falls back cleanly to sculpted articulated fairground figures in `pf_folk.gd`.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"clap_sit": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
	"monk_chant_seated": Vector2(0.52, 0.04),
	"write": Vector2(0.49, 0.10),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies.
const ROLE_OUTFITS := {
	"patron_steward":   [["xanadu", "sultan_court"]],
	"livestock_factor": [["xanadu", "house_two_horns"]],
	"fair_ringmaster":  [["xanadu", "magnate"]],
	"twohorns_factor":  [["xanadu", "house_two_horns"], ["catch_twins_caravaneers", "xan_oasis_serai_factor"]],
	"customs_clerk":    [["xanadu", "mint_assessor"], ["xanadu_expats", "xan_izani_banker"]],
	"warehouseman":     [["xanadu", "town"], ["xanadu", "guild"]],
	"fair_watchman":    [["xanadu", "askari"]],
	"cacao_worker":     [["xanadu", "guild"], ["xanadu", "town"]],
	"dynamo_engineer":  [["xanadu", "koldlod_miner"], ["xanadu", "house_rare_devisers"]],
	"lamp_tender":      [["xanadu", "guild"]],
	"stallkeeper":      [["xanadu", "guild"], ["xanadu", "rich"], ["xanadu", "town"]],
	"ferryman":         [["xanadu", "lake_boatman"]],
	"caravaner":        [["dalabites", "trade"], ["dalabites", "lizard_herd_drover"], ["catch_twins_caravaneers", "two_horns_guide"]],
	"smuggler":         [["xanadu", "lake_boatman"], ["xanadu", "town"]],
	"azure_pilgrim":    [["xanadu", "monk_azure"]],
	"fairgoer":         [["xanadu", "pilgrim_festival_longsong"], ["xanadu", "town"], ["xanadu", "rich"], ["xanadu", "pleasure"]],
}

## Base runtime fallbacks if a specialized outfit's piece GLBs are absent on disk.
const ELSE := {
	"sultan_court":              ["xanadu", "rich"],
	"house_two_horns":           ["xanadu", "guild"],
	"xan_oasis_serai_factor":    ["xanadu", "guild"],
	"mint_assessor":             ["xanadu", "guild"],
	"xan_izani_banker":          ["xanadu", "rich"],
	"koldlod_miner":             ["xanadu", "town"],
	"house_rare_devisers":       ["xanadu", "guild"],
	"lake_boatman":              ["xanadu", "town"],
	"two_horns_guide":           ["xanadu", "town"],
	"lizard_herd_drover":        ["dalabites", "peasant"],
	"monk_azure":                ["xanadu", "priest"],
	"pilgrim_festival_longsong": ["xanadu", "town"],
	"pleasure":                  ["xanadu", "rich"],
	"magnate":                   ["xanadu", "rich"],
}

## Role-calibrated idle pose schedules (every clip verified in godot/data/characters/clips.json!).
const ROLE_IDLE := {
	"patron_steward":   [["ual_arms_folded", 8.5], ["talk_open", 7.5], ["bow_formal", 6.5]],
	"livestock_factor": [["ops_cipher_write", 8.0], ["ual_talk", 8.0], ["ual_arms_folded", 7.0]],
	"fair_ringmaster":  [["invoke_arms_raised", 7.5], ["talk_open", 8.5], ["ual_talk", 7.0]],
	"twohorns_factor":  [["ops_cipher_write", 8.5], ["ual_talk", 8.0], ["talk_open", 7.0]],
	"customs_clerk":    [["ops_cipher_write", 9.0], ["ual_talk", 7.5], ["ual_arms_folded", 6.5]],
	"warehouseman":     [["craft_bench", 8.0], ["ual_talk", 7.5], ["ual_arms_folded", 6.5]],
	"fair_watchman":    [["ual_arms_folded", 10.0], ["ual_talk", 7.5]],
	"cacao_worker":     [["craft_bench", 9.0], ["hammer_anvil", 7.0], ["ual_talk", 7.0]],
	"dynamo_engineer":  [["artisan_clockwork_tinker", 9.0], ["craft_bench", 8.0], ["ual_talk", 6.5]],
	"lamp_tender":      [["artisan_clockwork_tinker", 8.5], ["ual_talk", 7.5]],
	"stallkeeper":      [["talk_open", 9.0], ["ual_talk", 8.0], ["craft_bench", 6.5]],
	"ferryman":         [["ual_arms_folded", 8.5], ["ual_talk", 8.0], ["talk_open", 6.5]],
	"caravaner":        [["ual_talk", 8.5], ["craft_bench", 7.5], ["ual_arms_folded", 7.0]],
	"smuggler":         [["ual_arms_folded", 9.0], ["ual_talk", 7.5]],
	"azure_pilgrim":    [["bow_formal", 8.0], ["ual_talk", 7.5], ["talk_open", 6.5]],
	"fairgoer":         [["ual_talk", 8.5], ["talk_open", 8.0], ["ual_arms_folded", 6.5]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("pf_role", "fairgoer"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["fairgoer"])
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
	var role := str(c.get("pf_role", "fairgoer"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["fairgoer"])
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
			"id": "Pher_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 64000 + int(c.get("i", i)) * 139,
			"group": "pher_fairground",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("pf_role", "fairgoer"))
	var sid := str(c.get("seat_id", ""))
	var clip := "ual_sit_talk"
	if sitting:
		if sid.begins_with("bleach_"):
			clip = "clap_sit"
		elif sid.begins_with("patron_") or sid.begins_with("tavern_"):
			clip = "sit_drink"
		elif sid.begins_with("azure_"):
			clip = "monk_chant_seated"
	else:
		clip = idle_clip_for(c, t)
	var move_clip := "walk"
	if role in ["warehouseman", "cacao_worker"]:
		move_clip = "walk_carry"
	elif role == "caravaner":
		move_clip = "walk_herd_goad"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 64000 + int(c.get("i", 0)) * 139,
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
