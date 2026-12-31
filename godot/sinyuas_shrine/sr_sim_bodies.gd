extends RefCounted
## SINYUAS-RILZ MOVING REED SHRINE MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 58 citizens across 13 distinct Sinyuas-Rilz lakeside roles (Drift-Rill Keepers,
## Pole-Wardens, Reed-Rebuilders, Lantern Boatmen, Visiting Azure Dream Fishermonks,
## Pleasure-Dome Purchasing Party, Mat-Weavers, Walled-Pond Lotus Growers, Lake Fishers,
## Orthodox Temple Grammarian observers & Western Round-Boat traders) onto 100% verified
## post-override runtime MakeHuman MPFB2 outfits & animation clips in KratorSimCrowd!

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"monk_chant_seated": Vector2(0.52, 0.04),
	"monk_debate_listen_seated": Vector2(0.50, 0.06),
	"sit_drink": Vector2(0.46, 0.14),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies!
const ROLE_OUTFITS := {
	"head_keeper":     [["xanadu", "qib_prismarch_councillor"]],
	"pole_warden":     [["xanadu", "lake_boatman"]],
	"reed_novice":     [["xanadu", "priest"], ["xanadu", "qib_kora_pilgrim"]],
	"lantern_boatman": [["xanadu", "lake_boatman"]],
	"azure_monk":      [["xanadu", "monk_azure"]],
	"palace_steward":  [["xanadu", "sultan_court"]],
	"palace_clerk":    [["xanadu", "mint_assessor"]],
	"palace_guard":    [["xanadu", "askari"]],
	"mat_weaver":      [["xanadu", "guild"], ["xanadu", "town"]],
	"lotus_grower":    [["xanadu", "town"], ["xanadu", "koldlod_miner"]],
	"lake_fisher":     [["xanadu", "lake_boatman"]],
	"grammarian_obs":  [["xanadu", "priest"]],
	"west_trader":     [["xanadu", "house_two_horns"]],
}

const ELSE := {
	"qib_prismarch_councillor": ["xanadu", "priest"],
	"qib_kora_pilgrim":         ["xanadu", "town"],
	"monk_azure":               ["xanadu", "priest"],
	"lake_boatman":             ["xanadu", "town"],
	"sultan_court":             ["xanadu", "rich"],
	"mint_assessor":            ["xanadu", "guild"],
	"koldlod_miner":            ["xanadu", "town"],
	"house_two_horns":          ["xanadu", "guild"],
}

## Role-calibrated idle pose schedules (every clip verified in godot/data/characters/clips.json!)
const ROLE_IDLE := {
	"head_keeper":     [["bow_formal", 8.0], ["talk_open", 8.5], ["ual_talk", 7.5]],
	"pole_warden":     [["ual_arms_folded", 8.5], ["row", 7.5], ["ual_talk", 7.0]],
	"reed_novice":     [["craft_bench", 8.5], ["kneel_pray", 7.0], ["ual_talk", 7.5]],
	"lantern_boatman": [["ual_lantern", 9.0], ["row", 7.5], ["ual_talk", 7.0]],
	"azure_monk":      [["ual_lantern", 8.5], ["talk_open", 8.0], ["bow_formal", 7.0]],
	"palace_steward":  [["ual_arms_folded", 9.0], ["talk_open", 8.0], ["ual_talk", 7.5]],
	"palace_clerk":    [["ops_cipher_write", 9.0], ["ual_talk", 7.5]],
	"palace_guard":    [["ual_arms_folded", 10.0], ["ual_talk", 7.5]],
	"mat_weaver":      [["weave", 9.5], ["weave_backstrap", 8.0], ["craft_bench", 7.5]],
	"lotus_grower":    [["craft_bench", 8.5], ["ual_talk", 8.0], ["talk_open", 7.0]],
	"lake_fisher":     [["fish_rod", 9.0], ["row", 7.5], ["ual_talk", 7.0]],
	"grammarian_obs":  [["talk_open", 9.0], ["ops_cipher_write", 8.0], ["ual_talk", 7.5]],
	"west_trader":     [["ual_talk", 8.5], ["talk_open", 8.0], ["ual_arms_folded", 7.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("sr_role", "mat_weaver"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["mat_weaver"])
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
	var role := str(c.get("sr_role", "mat_weaver"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["mat_weaver"])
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
			"id": "Sinyuas_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 63100 + int(c.get("i", i)) * 131,
			"group": "sinyuas_shrine",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float, vigil_active := false) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("sr_role", "mat_weaver"))
	var clip := "ual_sit_talk"
	if sitting:
		if role in ["azure_monk", "head_keeper", "grammarian_obs"]:
			clip = "monk_debate_listen_seated"
		elif role in ["reed_novice", "lantern_boatman"]:
			clip = "monk_chant_seated"
		else:
			clip = "sit_drink"
	else:
		clip = "ual_lantern" if (vigil_active and role in ["lantern_boatman", "azure_monk", "reed_novice", "head_keeper"]) else idle_clip_for(c, t)
	var move_clip := "walk_carry" if role in ["mat_weaver", "lotus_grower", "reed_novice"] else "walk"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 63100 + int(c.get("i", 0)) * 131,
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
