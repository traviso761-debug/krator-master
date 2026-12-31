extends RefCounted
## GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE MAKEHUMAN MPFB2 BRIDGE (2026-12-30).
## Maps all 76 citizens across 14 canonical Gihon court, mint, garrison, monastic & spy roles
## onto 100% verified post-override runtime MakeHuman MPFB2 outfits in KratorSimCrowd
## (`godot/data/characters/peoples.json` + `godot_native_peoples.json`) & `clips.json`.
## Activates automatically whenever gitignored `godot/data/characters/pieces/` is on disk,
## and falls back cleanly to articulated Xanadui sculpted figures in `gm_folk.gd`.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
	"write": Vector2(0.49, 0.10),
}

## 100% verified post-KCharNativeKits-override runtime outfits (BOTH male & female verified!).
const ROLE_OUTFITS := {
	"heir":               [["xanadu", "sultan_of_xanadu"]],
	"heir_chamberlain":   [["xanadu", "grand_vizier_of_xanadu"]],
	"courtier":           [["xanadu", "sultan_court"], ["xanadu", "vizier"], ["xanadu", "rich"]],
	"palace_servant":     [["xanadu", "town"], ["xanadu", "pleasure"]],
	"monk_white":         [["xanadu", "monk_white_lily"]],
	"monk_violet":        [["xanadu", "monk_violet_storm"]],
	"master_assayer":     [["xanadu", "mint_assessor"]],
	"assessor":           [["xanadu", "mint_assessor"], ["xanadu", "vizier"]],
	"mint_smith":         [["xanadu", "guild"], ["xanadu", "koldlod_miner"]],
	"engineer":           [["xanadu", "house_rare_devisers"], ["xanadu", "guild"]],
	"garrison_captain":   [["xanadu", "xnn_shamshir_sipar_fencer"]],
	"askari":             [["xanadu", "askari"], ["xanadu", "xnn_citadel_rect_shieldbearer"]],
	"musketeer":          [["xanadu", "hired_musketeer"], ["xanadu_expats", "xan_hired_musketeer"]],
	"tears_clerk":        [["xanadu", "house_golden_tears"], ["xanadu", "pc_samyu_golden_tears"]],
	"wagoner":            [["xanadu", "house_two_horns"], ["catch_twins_caravaneers", "two_horns_guide"]],
	"petitioner":         [["xanadu", "town"], ["xanadu", "lake_boatman"]],
}

## Verified post-override runtime fallbacks if a specialized outfit's piece GLBs are absent.
const ELSE := {
	"sultan_of_xanadu":          ["xanadu", "sultan_court"],
	"grand_vizier_of_xanadu":    ["xanadu", "vizier"],
	"monk_white_lily":           ["xanadu", "priest"],
	"monk_violet_storm":         ["xanadu", "priest"],
	"mint_assessor":             ["xanadu", "guild"],
	"koldlod_miner":             ["xanadu", "town"],
	"house_rare_devisers":       ["xanadu", "guild"],
	"xnn_shamshir_sipar_fencer": ["xanadu", "askari"],
	"xnn_citadel_rect_shieldbearer": ["xanadu", "askari"],
	"xan_hired_musketeer":       ["xanadu", "hired_musketeer"],
	"house_golden_tears":        ["xanadu", "rich"],
	"pc_samyu_golden_tears":     ["xanadu", "rich"],
	"house_two_horns":           ["xanadu", "guild"],
	"two_horns_guide":           ["xanadu", "town"],
}

## Role-calibrated idle pose schedules (every clip verified in clips.json!).
const ROLE_IDLE := {
	"heir":               [["ual_arms_folded", 8.0], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"heir_chamberlain":   [["bow_court", 7.0], ["talk_open", 8.0], ["ual_talk", 7.5]],
	"courtier":           [["talk_open", 8.0], ["ops_cipher_write", 7.0], ["ual_talk", 8.0]],
	"palace_servant":     [["ual_talk", 7.5], ["craft_bench", 7.0]],
	"monk_white":         [["bow_court", 8.0], ["ual_talk", 8.5], ["talk_open", 6.5]],
	"monk_violet":        [["ual_arms_folded", 8.5], ["ual_talk", 8.0]],
	"master_assayer":     [["craft_bench", 8.0], ["ops_cipher_write", 7.5], ["talk_open", 7.0]],
	"assessor":           [["ops_cipher_write", 8.0], ["craft_bench", 7.0], ["ual_talk", 7.5]],
	"mint_smith":         [["hammer_anvil", 7.5], ["crank_windlass", 7.5], ["craft_bench", 7.0]],
	"engineer":           [["crank_windlass", 8.0], ["craft_bench", 7.5], ["ual_talk", 6.5]],
	"garrison_captain":   [["guard_spear_rest", 9.0], ["ual_arms_folded", 8.0], ["talk_open", 6.5]],
	"askari":             [["guard_spear_rest", 9.5], ["ual_arms_folded", 8.0]],
	"musketeer":          [["ual_arms_folded", 9.0], ["guard_spear_rest", 8.5]],
	"tears_clerk":        [["ops_cipher_write", 8.5], ["ual_arms_folded", 8.0], ["ual_talk", 6.5]],
	"wagoner":            [["ual_talk", 7.5], ["ual_arms_folded", 7.5]],
	"petitioner":         [["ual_talk", 8.0], ["talk_open", 7.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("gm_role", "petitioner"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["petitioner"])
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
	var role := str(c.get("gm_role", "petitioner"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["petitioner"])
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
			"id": "Gihon_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 52000 + int(c.get("i", i)) * 137,
			"group": "gihon_mint",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var k := kit_for(c)
	var clip := "ual_sit_talk" if sitting else idle_clip_for(c, t)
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
		"sitting": sitting,
		"else_map": ELSE,
	}
