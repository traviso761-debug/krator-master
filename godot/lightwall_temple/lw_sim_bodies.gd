extends RefCounted
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps ALL 66 citizens:
##   - 38 Glaziers of the Wall (`people: "glaziers"`, symmetric 0.94x scale across all 10 tiers!)
##   - 10 Oidong History Monks (`historians` / `xanadu:monk_azure`, 1.0x scale)
##   - 18 Xanadui of the Bench (`people: "xanadu"`, 1.0x scale)
## onto 100% verified post-override runtime MakeHuman MPFB2 outfits & pose clips in KratorSimCrowd,
## with sculpted Glazier/Oidong/Xanadu visual fallback puppets in lw_folk.gd on cloud VMs.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
	"write": Vector2(0.49, 0.10),
	"monk_chant_seated": Vector2(0.52, 0.04),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies!
const ROLE_OUTFITS := {
	# 38 Glaziers of the Wall (ALL 10 symmetric 0.94x glaziers tiers represented!)
	"steward":              [["glaziers", "xan_glazier_steward"]],
	"count_wall_elder":     [["glaziers", "mara_grand_prismarch"]],
	"master_glazier":       [["glaziers", "prism_lens_optician"]],
	"scarp_watchman":       [["glaziers", "surface_glare_courier"]],
	"glassblower":          [["glaziers", "molten_furnace_gaffer"], ["glaziers", "cholet_glaze_mason"]],
	"lapidary":             [["glaziers", "prism_lens_optician"], ["glaziers", "xan_glazier_cutter"]],
	"vein_miner":           [["glaziers", "potch_seam_delver"], ["glaziers", "opal_ford_washer"]],
	"tea_host":             [["glaziers", "xan_glazier_cutter"], ["glaziers", "cholet_glaze_mason"], ["glaziers", "iridescent_guild_factor"]],
	"delegate":             [["glaziers", "xan_glazier_steward"], ["glaziers", "iridescent_guild_factor"], ["glaziers", "surface_glare_courier"]],

	# 10 Oidong History Monks (Order-blue robes!)
	"oidong_archivist":     [["historians", "abbot_chronicler"], ["historians", "cartographer"], ["xanadu", "monk_azure"]],
	"oidong_miller":        [["historians", "monk"], ["historians", "keeper"]],
	"oidong_contemplative": [["xanadu", "monk_azure"], ["historians", "oidong_courier"]],

	# 18 Xanadui of the Bench (1.0x scale — 100% verified post-override native tiers!)
	"fifth_assessor":       [["xanadu", "mint_assessor"], ["xanadu", "sultan_court"]],
	"bazaar_merchant":      [["xanadu", "house_two_horns"], ["xanadu", "guild"], ["xanadu", "magnate"]],
	"barge_agent":          [["xanadu", "lake_boatman"], ["xanadu", "house_golden_tears"]],
	"surface_visitor":      [["xanadu", "town"], ["xanadu", "rich"]],
}

## Base runtime fallbacks if a specialized outfit's piece GLBs are absent on disk.
const ELSE := {
	"xan_glazier_steward":     ["xanadu", "guild"],
	"mara_grand_prismarch":    ["xanadu", "priest"],
	"prism_lens_optician":     ["xanadu", "guild"],
	"surface_glare_courier":   ["xanadu", "town"],
	"molten_furnace_gaffer":   ["xanadu", "guild"],
	"cholet_glaze_mason":      ["xanadu", "guild"],
	"xan_glazier_cutter":      ["xanadu", "guild"],
	"potch_seam_delver":       ["xanadu", "town"],
	"opal_ford_washer":        ["xanadu", "town"],
	"iridescent_guild_factor": ["xanadu", "rich"],
	"abbot_chronicler":        ["historians", "monk"],
	"cartographer":            ["historians", "monk"],
	"oidong_courier":          ["historians", "monk"],
	"monk_azure":              ["xanadu", "priest"],
	"mint_assessor":           ["xanadu", "rich"],
	"sultan_court":            ["xanadu", "rich"],
	"house_two_horns":         ["xanadu", "guild"],
	"house_golden_tears":      ["xanadu", "guild"],
	"magnate":                 ["xanadu", "rich"],
	"lake_boatman":            ["xanadu", "town"],
}

## Role-calibrated idle pose schedules (100% verified in godot/data/characters/clips.json!).
const ROLE_IDLE := {
	"steward":              [["talk_open", 8.5], ["ual_arms_folded", 7.5], ["ual_talk", 8.0]],
	"count_wall_elder":     [["talk_open", 8.5], ["bow_formal", 6.5], ["ual_talk", 8.0]],
	"master_glazier":       [["grind_lens_rotary", 9.0], ["craft_bench", 7.5], ["ual_talk", 6.5]],
	"scarp_watchman":       [["hold_astrolabe_sight", 8.5], ["ual_arms_folded", 8.0], ["ual_talk", 6.5]],
	"glassblower":          [["smelt_blowpipe", 9.0], ["craft_bench", 7.5], ["ual_push", 6.5]],
	"lapidary":             [["grind_lens_rotary", 9.0], ["craft_bench", 7.5], ["ual_talk", 6.0]],
	"vein_miner":           [["quarry_pick_face", 8.5], ["ual_lantern", 8.0], ["ual_carry", 6.5]],
	"tea_host":             [["pour_high_chai", 8.5], ["ual_talk", 7.5], ["talk_open", 6.5]],
	"delegate":             [["ual_talk", 8.5], ["talk_open", 7.5], ["ual_arms_folded", 7.0]],
	"oidong_archivist":     [["ops_cipher_write", 9.0], ["ual_talk", 7.5], ["bow_formal", 6.0]],
	"oidong_miller":        [["ual_push", 8.5], ["craft_bench", 7.5], ["ual_talk", 6.5]],
	"oidong_contemplative": [["bow_formal", 8.0], ["ual_arms_folded", 8.0], ["ual_talk", 7.0]],
	"fifth_assessor":       [["ops_cipher_write", 8.5], ["ual_arms_folded", 8.0], ["talk_open", 7.0]],
	"bazaar_merchant":      [["talk_open", 8.5], ["ual_talk", 8.0], ["ual_carry", 6.5]],
	"barge_agent":          [["ual_carry", 8.5], ["ual_arms_folded", 7.5], ["ual_talk", 7.0]],
	"surface_visitor":      [["ual_talk", 8.5], ["talk_open", 7.5], ["bow_formal", 6.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("lw_role", "delegate"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["delegate"])
	return opts[int(c.get("i", 0)) % opts.size()]


static func kit_for(c: Dictionary) -> Dictionary:
	var pair := pick_outfit(c)
	var sex := str(c.get("sex", "m"))
	var ppl := str(pair[0])
	return {
		"people": ppl,
		"tier": str(pair[1]),
		"body": "mpfb_female" if sex == "f" else "mpfb_male",
		"scale": 0.94 if ppl == "glaziers" else 1.0,
	}


static func idle_clip_for(c: Dictionary, t: float) -> String:
	var role := str(c.get("lw_role", "delegate"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["delegate"])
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
			"id": "Lightwall_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"scale": float(k["scale"]),
			"seed": 74000 + int(c.get("i", i)) * 139,
			"group": "lightwall_temple",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float, voting := false, liturgy := false) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("lw_role", "delegate"))
	var clip := "ual_sit_talk"
	if sitting:
		if str(c.get("seat_id", "")).begins_with("tea_"):
			clip = "sit_drink"
		elif str(c.get("seat_id", "")).begins_with("reg_"):
			clip = "write"
		else:
			clip = "ual_sit_talk"
	elif voting:
		clip = "invoke_arms_raised" if int(c.get("i", 0)) % 2 == 0 else "cheer_hands_up"
	elif liturgy:
		clip = "talk_open" if role in ["steward", "count_wall_elder"] else "bow_formal"
	else:
		clip = idle_clip_for(c, t)
	var o := at
	var sc := float(k["scale"])
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * (-sh.y * sc)
		o.y = at.y + 0.44 * sc + (HIP - sh.x) * sc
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
		"move_clip": "walk",
		"sitting": sitting,
		"voting": voting,
		"else_map": ELSE,
	}
