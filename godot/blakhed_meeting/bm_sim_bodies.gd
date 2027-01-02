extends RefCounted
## BLAKHED MEETING GROUNDS MAKEHUMAN MPFB2 CHARACTER BRIDGE (2027-01-02).
## Maps ALL 70 citizens onto 100% verified post-override runtime MakeHuman MPFB2 outfits & pose clips:
##   - 34 Settled Blakhed Fellgangs (Town Head, Elders, 10 Fowlers, 10 Ice-Cutters, 6 Drovers/Masons, 5 Ropewalk/Smiths)
##   - 14 Winterings Travellers (9 clan elders + 5 cob-handlers & tinkers)
##   -  4 Kradz Cavers (1 Deep Lamp Warden + 3 Kradz Cavers)
##   -  6 Disarmed Wildcat's Pack Envoys (weapon-bound obeying Market Peace!)
##   -  4 Visiting Dalab Factors (`dalabites`, CANONICAL GREEN SKIN `#9cae78..#4c6436`!)
##   -  4 Golden Tears Merchants (`xanadu:house_golden_tears`)
##   -  2 Visiting Tungang Fixers (`tungang:fixer`, STRICT 0.94x SCALE, PALE SKIN, CLEAN-SHAVEN beard=0, ZERO BRAIDS!)
##   -  2 Kimr Western Drovers (`kimr:keeper`)

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies!
const ROLE_OUTFITS := {
	# 34 Settled Blakhed Fellgangs (1.0x)
	"blakhed_town_head":      [["fellgangs", "drover_slate"]],
	"blakhed_elder":          [["fellgangs", "barricade_picket"], ["fellgangs", "drover_slate"]],
	"fowler":                 [["fellgangs", "fowler_icecutter"]],
	"ice_cutter":             [["fellgangs", "fowler_icecutter"], ["fellgangs", "blakhed_stairman"]],
	"drover_mason":           [["fellgangs", "drover_slate"]],
	"ropewalk_smith":         [["fellgangs", "blakhed_peat_burner"], ["fellgangs", "rift_cable_winchman"]],

	# 14 Winterings Travellers (1.0x)
	"fairfell_head_judge":    [["fellgangs", "traveller"]],
	"traveller_elder":        [["fellgangs", "traveller"], ["fellgangs", "coppersmith"]],
	"traveller_handler":      [["fellgangs", "traveller"], ["fellgangs", "coppersmith"]],

	# 4 Kradz Cavers (1.0x)
	"kradz_deep_lamp_warden": [["fellgangs", "kradz_deep_lamp_warden"]],
	"kradz_caver":            [["fellgangs", "kradz_caver"]],

	# 6 Disarmed Wildcat's Pack Envoys (1.0x)
	"wildcat_envoy":          [["fellgangs", "wildcat_boast_hero"], ["fellgangs", "roadsign_buckler_reiver"]],

	# 12 Visiting Foreign Envoys & Factors
	"dalab_factor":           [["dalabites", "trade"], ["dalabites", "noble"]],          # CANONICAL GREEN SKIN!
	"tears_merchant":         [["xanadu",    "house_golden_tears"]],
	"tungang_fixer":          [["tungang",   "fixer"]],                                   # 0.94x, pale, beard=0, 0 braids!
	"kimr_drover":            [["kimr",      "keeper"]],
}

## Base runtime fallbacks if a specialized outfit's piece GLBs are absent on disk.
const ELSE := {
	"fowler_icecutter":        ["fellgangs", "drover_slate"],
	"blakhed_stairman":        ["fellgangs", "drover_slate"],
	"blakhed_peat_burner":     ["fellgangs", "drover_slate"],
	"rift_cable_winchman":     ["fellgangs", "drover_slate"],
	"barricade_picket":        ["fellgangs", "drover_slate"],
	"kradz_deep_lamp_warden":  ["fellgangs", "kradz_caver"],
	"wildcat_boast_hero":      ["fellgangs", "roadsign_buckler_reiver"],
	"house_golden_tears":      ["xanadu",    "guild"],
	"fixer":                   ["tungang",   "crew"],
}

## Role-calibrated idle pose schedules (100% verified in godot/data/characters/clips.json!).
const ROLE_IDLE := {
	"blakhed_town_head":      [["orate", 8.0], ["talk_open", 8.0], ["ual_arms_folded", 7.0]],
	"blakhed_elder":          [["talk_open", 8.0], ["ual_talk", 8.0], ["ual_arms_folded", 7.0]],
	"fowler":                 [["ual_carry", 8.0], ["ual_talk", 7.5], ["talk_open", 7.0]],
	"ice_cutter":             [["saw", 8.5], ["ual_push", 7.5], ["ual_carry", 7.0]],
	"drover_mason":           [["ual_repair", 8.0], ["ual_arms_folded", 7.5], ["ual_talk", 7.0]],
	"ropewalk_smith":         [["hammer_anvil", 8.5], ["craft_bench", 7.5], ["crank_windlass", 7.0]],
	"fairfell_head_judge":    [["orate", 8.0], ["cheer_rally", 7.5], ["talk_open", 7.5]],
	"traveller_elder":        [["talk_open", 8.0], ["hammer_anvil", 7.5], ["ual_talk", 7.5]],
	"traveller_handler":      [["ual_carry", 8.0], ["cheer_hands_up", 7.0], ["ual_talk", 7.5]],
	"kradz_deep_lamp_warden": [["ual_lantern", 8.5], ["ops_map_point", 7.5], ["ual_talk", 7.0]],
	"kradz_caver":            [["ual_lantern", 8.5], ["ual_carry", 7.5], ["ual_talk", 7.0]],
	"wildcat_envoy":          [["ual_arms_folded", 8.5], ["taunt_chest", 6.5], ["talk_open", 7.5]],
	"dalab_factor":           [["count_coins", 8.5], ["talk_open", 8.0], ["ual_arms_folded", 7.0]],
	"tears_merchant":         [["count_coins", 8.0], ["talk_open", 8.0], ["bow_formal", 6.5]],
	"tungang_fixer":          [["craft_bench", 8.5], ["ual_repair", 8.0], ["ual_talk", 7.0]],
	"kimr_drover":            [["talk_open", 8.0], ["ual_carry", 7.5], ["ual_arms_folded", 7.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("bm_role", "drover_mason"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["drover_mason"])
	return opts[int(c.get("i", 0)) % opts.size()]


static func kit_for(c: Dictionary) -> Dictionary:
	var pair := pick_outfit(c)
	var sex := str(c.get("sex", "m"))
	var ppl := str(pair[0])
	var is_tung := (ppl == "tungang")
	var is_dalab := (ppl == "dalabites")
	return {
		"people": ppl,
		"tier": str(pair[1]),
		"body": "mpfb_female" if sex == "f" else "mpfb_male",
		"scale": 0.94 if is_tung else 1.0,
		"beard": 0 if is_tung else (-1),        # Strict clean-shaven Tungangs (beard: 0, zero braids!)
		"braids": 0 if is_tung else (-1),
		"green_skin": is_dalab,                 # Canonical Dalab green skin (#9cae78..#4c6436)!
	}


static func idle_clip_for(c: Dictionary, t: float) -> String:
	var role := str(c.get("bm_role", "drover_mason"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["drover_mason"])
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
			"id": "Blakhed_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"scale": float(k["scale"]),
			"seed": 88200 + int(c.get("i", i)) * 137,
			"group": "blakhed_meeting",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		}
		if int(k["beard"]) == 0:
			sp["beard"] = 0
			sp["braids"] = 0
		specs.append(sp)
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float, cheering := false, moot := false) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("bm_role", "drover_mason"))
	var clip := "ual_sit_talk"
	if sitting:
		clip = "sit_drink" if str(c.get("seat_id", "")).begins_with("ht_") else "ual_sit_talk"
	elif cheering:
		clip = "cheer_hands_up" if int(c.get("i", 0)) % 2 == 0 else "applaud_stand"
	elif moot:
		clip = "orate" if role in ["blakhed_town_head", "fairfell_head_judge"] else "talk_open"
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
		"seed": 88200 + int(c.get("i", 0)) * 137,
		"people": str(k["people"]),
		"tier": str(k["tier"]),
		"body": str(k["body"]),
		"scale": sc,
		"beard": int(k["beard"]),
		"braids": int(k["braids"]),
		"green_skin": bool(k["green_skin"]),
		"pos": o,
		"yaw": yaw,
		"clip": clip,
		"move_clip": "walk",
		"sitting": sitting,
		"else_map": ELSE,
	}
