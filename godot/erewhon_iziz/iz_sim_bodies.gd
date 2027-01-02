extends RefCounted
## EREWHON IZIZ EMBASSY MAKEHUMAN MPFB2 BRIDGE (`KratorSimCrowd`).
## Maps all 66 citizens across canonical Iziz Diplomatic Corps, Rival Noble Houses
## (Getmastarz vs. Goldanda), Izani Watch Garrison, Courtyard Crew & Visiting Envoys
## (including 2 green-skinned Dalab reciprocal attachés!) onto 100% verified post-override
## runtime MakeHuman MPFB2 outfits (`peoples.json` + `godot_native_peoples.json`) & `clips.json`.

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
	"imperial_legate":   [["izani", "aedile"], ["izani", "pc_legatus"]],
	"chancery_scribe":   [["xanadu_expats", "xan_iziz_guild_archivist_09"]],
	"solar_flamen":      [["izani", "flamen"]],
	"herald_attache":    [["izani", "noble"]],
	"watch_quiet_copy":  [["xanadu_expats", "xan_iziz_guild_enforcer_18"], ["izani", "tal_scholar"]],
	"chancery_clerk":    [["izani", "trade"]],
	"getmastarz_chief":  [["xanadu_expats", "xan_izani_banker"]],
	"getmastarz_clerk":  [["izani", "trade"], ["xanadu_expats", "xan_iziz_guild_alchemist_03"]],
	"goldanda_chief":    [["xanadu_expats", "xan_izani_banker"]],
	"goldanda_clerk":    [["izani", "trade"]],
	"forgemaster":       [["izani", "forgemaster_pilot"], ["izani", "pyl_salvager"]],
	"watch_mc02":        [["izani", "watch"]],
	"praetorian":        [["izani", "praetorian"]],
	"hired_musketeer":   [["xanadu_expats", "xan_hired_musketeer"], ["izani", "pc_rigo_iziz_musketeer"]],
	"courier_crew":      [["izani", "trade"], ["xanadu_expats", "xan_iziz_guild_apprentice_12"]],
	"xanadu_envoy":      [["xanadu", "sultan_court"], ["xanadu", "mint_assessor"]],
	"two_horns_clerk":   [["xanadu", "house_two_horns"]],
	"dasri_merchant":    [["xanadu_expats", "xan_citadel_envoy"]],
	"deviser_broker":    [["xanadu", "house_rare_devisers"]],
	"dalab_attache":     [["dalabites", "noble"]],
}

## Verified post-override runtime fallbacks if specialized piece GLBs are absent.
const ELSE := {
	"aedile":                       ["izani", "noble"],
	"pc_legatus":                   ["izani", "noble"],
	"xan_iziz_guild_archivist_09":  ["izani", "trade"],
	"flamen":                       ["izani", "pontifex"],
	"xan_iziz_guild_enforcer_18":   ["izani", "watch"],
	"tal_scholar":                  ["izani", "phil"],
	"xan_izani_banker":             ["izani", "noble"],
	"xan_iziz_guild_alchemist_03":  ["izani", "trade"],
	"forgemaster_pilot":            ["izani", "trade"],
	"pyl_salvager":                 ["izani", "trade"],
	"xan_hired_musketeer":          ["xanadu", "hired_musketeer"],
	"pc_rigo_iziz_musketeer":       ["izani", "watch"],
	"xan_iziz_guild_apprentice_12": ["izani", "trade"],
	"mint_assessor":                ["xanadu", "guild"],
	"house_two_horns":              ["xanadu", "guild"],
	"xan_citadel_envoy":            ["xanadu", "rich"],
	"house_rare_devisers":          ["xanadu", "guild"],
}

## Role-calibrated idle pose schedules (every clip verified in clips.json!).
const ROLE_IDLE := {
	"imperial_legate":   [["ual_arms_folded", 8.0], ["talk_open", 8.0], ["ual_talk", 7.5]],
	"chancery_scribe":   [["ops_cipher_write", 8.0], ["read", 7.5], ["ual_talk", 7.0]],
	"solar_flamen":      [["bow_court", 8.0], ["kneel_pray", 7.0], ["talk_open", 7.5]],
	"herald_attache":    [["bow_court", 7.5], ["talk_open", 8.0], ["ual_talk", 7.5]],
	"watch_quiet_copy":  [["ops_cipher_write", 8.5], ["craft_bench", 7.5], ["ual_arms_folded", 7.0]],
	"chancery_clerk":    [["ops_cipher_write", 7.5], ["ual_talk", 7.5]],
	"getmastarz_chief":  [["talk_open", 8.0], ["craft_bench", 7.0], ["ual_arms_folded", 7.5]],
	"getmastarz_clerk":  [["ops_cipher_write", 8.0], ["craft_bench", 7.0], ["ual_talk", 7.5]],
	"goldanda_chief":    [["talk_open", 8.0], ["ual_arms_folded", 7.5], ["ops_cipher_write", 7.0]],
	"goldanda_clerk":    [["ops_cipher_write", 7.5], ["craft_bench", 7.5], ["ual_talk", 7.5]],
	"forgemaster":       [["craft_bench", 8.0], ["hammer_anvil", 7.5], ["crank_windlass", 7.0]],
	"watch_mc02":        [["guard_spear_rest", 9.0], ["ual_arms_folded", 8.0]],
	"praetorian":        [["guard_spear_rest", 9.5], ["ual_arms_folded", 8.5]],
	"hired_musketeer":   [["ual_arms_folded", 8.5], ["guard_spear_rest", 8.5]],
	"courier_crew":      [["craft_bench", 7.5], ["ual_talk", 8.0], ["crank_windlass", 7.0]],
	"xanadu_envoy":      [["talk_open", 8.0], ["bow_court", 7.5], ["ual_talk", 8.0]],
	"two_horns_clerk":   [["ops_cipher_write", 7.5], ["ual_talk", 8.0]],
	"dasri_merchant":    [["talk_open", 8.0], ["ual_talk", 8.0]],
	"deviser_broker":    [["ual_arms_folded", 8.0], ["talk_open", 7.5]],
	"dalab_attache":     [["bow_court", 7.5], ["talk_open", 8.0], ["ual_talk", 8.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("iz_role", "chancery_clerk"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["chancery_clerk"])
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
	var role := str(c.get("iz_role", "chancery_clerk"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["chancery_clerk"])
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
			"id": "IzizEmb_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 74000 + int(c.get("i", i)) * 139,
			"group": "erewhon_iziz_embassy",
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
		"seed": 74000 + int(c.get("i", 0)) * 139,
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
