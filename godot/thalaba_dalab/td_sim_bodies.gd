extends RefCounted
## DALAB TRADE MISSION & BIO-HUB MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 60 citizens across 14 Dalabite, Dalab Giant (mpfb_giant, scale 2.0, 2A & 4A!),
## and Thalaba local/envoy roles onto 100% verified post-override runtime MakeHuman MPFB2
## outfits in KratorSimCrowd (`krator/sim_crowd.gd`).
## Activates automatically whenever gitignored `godot/data/characters/pieces/` is on disk,
## and falls back cleanly to articulated Dalabite & 3.8 m Giant figures in `td_folk.gd`.

const Crowd := preload("res://krator/sim_crowd.gd")

const DIR := "res://data/characters/pieces/"
const SLOTS := ["top", "bot", "shoe", "hair", "hat", "coat", "prop"]
const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
	"write": Vector2(0.49, 0.10),
	"kneel": Vector2(0.55, 0.00),
}

## 100% verified post-KCharNativeKits-override runtime outfits per Dalab/Thalaba role.
## Note: `giants` uses `outfits["giant"]` ("patrol" 2A, "temple" 4A with mod_arms_flesh).
const ROLE_OUTFITS := {
	"arch_biologist": [["dalabites", "arch_biologist"]],
	"high_priest":    [["dalabites", "solar_eye_high_priest"]],
	"genepriest":     [["dalabites", "arch_biologist"], ["dalabites", "noble"]],
	"trade_factor":   [["dalabites", "trade"]],
	"skinchanger":    [["dalabites", "skinchanger_sica_agent"]],
	"servant":        [["dalabites", "peasant"], ["dalabites", "rammed_mound_mason"], ["dalabites", "lizard_herd_drover"]],
	"giant_patrol":   [["giants", "patrol"]],
	"giant_temple":   [["giants", "temple"]],
	"supplier":       [["xanadu", "koldlod_miner"], ["catch_twins_caravaneers", "jabal_camel_drover"], ["xanadu", "town"]],
	"patient":        [["xanadu", "town"], ["xanadu", "rich"]],
	"expedition":     [["catch_twins_caravaneers", "iziz_tube_packmaster"], ["xanadu", "town"]],
	"deviser_scout":  [["xanadu", "house_rare_devisers"], ["xanadu", "rare_deviser_theodiga"]],
	"horns_factor":   [["xanadu", "house_two_horns"], ["catch_twins_caravaneers", "two_horns_guide"]],
	"warden":         [["xanadu", "askari"], ["xanadu", "mint_assessor"]],
}

## Base runtime fallbacks if a specialized outfit's piece GLBs are absent on disk.
const ELSE := {
	"arch_biologist":         ["dalabites", "noble"],
	"solar_eye_high_priest":  ["dalabites", "noble"],
	"skinchanger_sica_agent": ["dalabites", "trade"],
	"rammed_mound_mason":     ["dalabites", "peasant"],
	"lizard_herd_drover":     ["dalabites", "peasant"],
	"temple":                 ["giants", "patrol"],
	"koldlod_miner":          ["xanadu", "town"],
	"jabal_camel_drover":     ["xanadu", "town"],
	"iziz_tube_packmaster":   ["xanadu", "town"],
	"rare_deviser_theodiga":  ["xanadu", "house_rare_devisers"],
	"house_rare_devisers":    ["xanadu", "guild"],
	"house_two_horns":        ["xanadu", "guild"],
	"two_horns_guide":        ["xanadu", "guild"],
	"mint_assessor":          ["xanadu", "guild"],
}

## Role-calibrated idle pose schedules (every clip verified in clips.json / UAL).
const ROLE_IDLE := {
	"arch_biologist": [["talk_open", 8.0], ["ops_cipher_write", 7.5], ["ual_talk", 8.0]],
	"high_priest":    [["ual_arms_folded", 9.0], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"genepriest":     [["ops_cipher_write", 7.5], ["craft_bench", 7.5], ["ual_talk", 8.0]],
	"trade_factor":   [["talk_open", 8.0], ["ops_cipher_write", 7.0], ["ual_talk", 7.5]],
	"skinchanger":    [["ual_arms_folded", 9.0], ["ual_talk", 8.5], ["ual_talk", 6.0]],
	"servant":        [["craft_bench", 8.5], ["ual_talk", 7.5], ["ual_talk", 6.0]],
	"giant_patrol":   [["ual_arms_folded", 10.0], ["ual_talk", 9.0], ["talk_open", 6.0]],
	"giant_temple":   [["ual_arms_folded", 10.0], ["ual_talk", 9.5]],
	"supplier":       [["ual_talk", 7.0], ["ual_arms_folded", 7.5], ["ual_talk", 8.0]],
	"patient":        [["ual_talk", 8.5], ["ual_talk", 6.5]],
	"expedition":     [["ual_arms_folded", 8.5], ["talk_open", 7.0], ["ual_talk", 7.5]],
	"deviser_scout":  [["ops_cipher_write", 7.5], ["ual_arms_folded", 8.0], ["ual_talk", 7.5]],
	"horns_factor":   [["talk_open", 8.0], ["ops_cipher_write", 7.0], ["ual_talk", 7.5]],
	"warden":         [["ual_arms_folded", 9.0], ["ual_talk", 8.5], ["ual_talk", 6.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("td_role", "patient"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["patient"])
	return opts[int(c.get("i", 0)) % opts.size()]


static func kit_for(c: Dictionary) -> Dictionary:
	var pair := pick_outfit(c)
	var is_giant := bool(c.get("is_giant", false))
	var sex := str(c.get("sex", "m"))
	var body := "mpfb_giant" if is_giant else ("mpfb_female" if sex == "f" else "mpfb_male")
	var k := {
		"people": str(pair[0]),
		"tier": str(pair[1]),
		"body": body,
		"scale": 2.0 if is_giant else 1.0,
	}
	if str(c.get("td_role", "")) == "giant_temple":
		k["mods"] = ["mod_arms_flesh"]
	return k


static func idle_clip_for(c: Dictionary, t: float) -> String:
	var role := str(c.get("td_role", "patient"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["patient"])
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
		var sp := {
			"id": "Dalab_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 41000 + int(c.get("i", i)) * 137,
			"group": "dalab",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		}
		if k.has("mods"):
			sp["mods"] = k["mods"]
		specs.append(sp)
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
	var d := {
		"id": str(c["id"]),
		"seed": 41000 + int(c.get("i", 0)) * 137,
		"people": str(k["people"]),
		"tier": str(k["tier"]),
		"body": str(k["body"]),
		"scale": float(k["scale"]),
		"pos": o,
		"yaw": yaw,
		"clip": clip,
		"sitting": sitting,
		"else_map": ELSE,
	}
	if k.has("mods"):
		d["mods"] = k["mods"]
	return d
