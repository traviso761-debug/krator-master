extends RefCounted
## THE LANDING DOCKYARDS & QUAY MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 64 harbor citizens (Shipwrights, Caulkers, Sailmakers, Stevedores, Barge Pilots,
## Lighthouse Keepers, Lower-Quay Boatman, Customs & Harbormaster, Askari, Hired Musketeers,
## Portage Teamsters, Two Horns Factors & Visiting Traders) onto 100% verified post-override
## runtime MakeHuman MPFB2 outfits in KratorSimCrowd (`krator/sim_crowd.gd`).
## Activates automatically whenever gitignored `godot/data/characters/pieces/` is on disk,
## and falls back cleanly to sculpted articulated tropical Xanadui dockyard figures in `ld_folk.gd`.

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
	"write": Vector2(0.49, 0.10),
}

## 100% verified post-KCharNativeKits-override runtime outfits for BOTH male & female bodies.
## Note: In base peoples.json, warehouseman/twohorns_factor/craft_* map onto post-override
## godot_native_peoples.json xanadu tiers (`sultan_court`, `mint_assessor`, `askari`,
## `hired_musketeer`, `house_two_horns`, `lake_boatman`, `monk_beacon`, `guild`, `koldlod_miner`, `town`).
const ROLE_OUTFITS := {
	"harbormaster":       [["xanadu", "sultan_court"]],
	"customs_clerk":      [["xanadu", "mint_assessor"], ["xanadu", "sultan_court"]],
	"askari":             [["xanadu", "askari"]],
	"hired_musketeer":    [["xanadu", "hired_musketeer"], ["xanadu_expats", "xan_hired_musketeer"]],
	"master_shipwright":  [["xanadu", "guild"]],
	"shipwright":         [["xanadu", "guild"], ["xanadu", "koldlod_miner"]],
	"caulker":            [["xanadu", "koldlod_miner"], ["xanadu", "town"]],
	"sailmaker":          [["xanadu", "guild"], ["xanadu", "town"]],
	"stevedore":          [["xanadu", "koldlod_miner"], ["xanadu", "town"]],
	"barge_pilot":        [["xanadu", "lake_boatman"]],
	"lighthouse_keeper":  [["xanadu", "monk_beacon"]],
	"lower_quay_boatman": [["xanadu", "lake_boatman"]],
	"teamster":           [["xanadu", "town"], ["xanadu", "koldlod_miner"]],
	"twohorns_factor":    [["xanadu", "house_two_horns"]],
	"visiting_trader":    [["xanadu", "magnate"], ["xanadu", "rich"], ["xanadu", "guild"]],
}

## Base runtime fallbacks if a specialized outfit's piece GLBs are absent on disk.
const ELSE := {
	"sultan_court":        ["xanadu", "rich"],
	"mint_assessor":       ["xanadu", "guild"],
	"hired_musketeer":     ["xanadu", "askari"],
	"xan_hired_musketeer": ["xanadu", "askari"],
	"house_two_horns":     ["xanadu", "guild"],
	"lake_boatman":        ["xanadu", "town"],
	"monk_beacon":         ["xanadu", "guild"],
	"koldlod_miner":       ["xanadu", "town"],
	"magnate":             ["xanadu", "rich"],
}

## Role-calibrated idle pose schedules (every clip verified in godot/data/characters/clips.json!).
const ROLE_IDLE := {
	"harbormaster":       [["ops_cipher_write", 8.5], ["ual_arms_folded", 8.0], ["talk_open", 7.0]],
	"customs_clerk":      [["ops_cipher_write", 9.0], ["ual_talk", 7.5], ["talk_open", 6.5]],
	"askari":             [["ual_arms_folded", 10.0], ["ual_talk", 7.5]],
	"hired_musketeer":    [["ual_arms_folded", 10.5], ["ual_talk", 7.0]],
	"master_shipwright":  [["talk_open", 8.0], ["craft_bench", 8.0], ["ual_arms_folded", 7.5]],
	"shipwright":         [["craft_bench", 9.0], ["hammer_anvil", 7.5], ["ual_talk", 6.5]],
	"caulker":            [["hammer_anvil", 8.5], ["craft_bench", 8.5], ["ual_talk", 6.5]],
	"sailmaker":          [["craft_bench", 9.0], ["ual_talk", 7.5]],
	"stevedore":          [["ual_carry", 8.5], ["ual_talk", 7.5], ["ual_arms_folded", 6.5]],
	"barge_pilot":        [["ual_arms_folded", 8.5], ["ual_talk", 8.0], ["talk_open", 7.0]],
	"lighthouse_keeper":  [["craft_bench", 8.0], ["ual_arms_folded", 8.5], ["ual_talk", 7.0]],
	"lower_quay_boatman": [["ual_arms_folded", 9.0], ["ual_talk", 8.0]],
	"teamster":           [["ual_talk", 8.5], ["talk_open", 7.5], ["ual_arms_folded", 7.0]],
	"twohorns_factor":    [["ops_cipher_write", 8.5], ["talk_open", 8.0], ["ual_talk", 7.0]],
	"visiting_trader":    [["talk_open", 8.5], ["ual_talk", 8.0], ["bow_formal", 6.0]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("ld_role", "stevedore"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["stevedore"])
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
	var role := str(c.get("ld_role", "stevedore"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["stevedore"])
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
			"id": "Landing_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 64000 + int(c.get("i", i)) * 137,
			"group": "landing_dockyards",
			"carry_props": str(c.get("ld_role", "")) in ["stevedore", "teamster"],
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("ld_role", "stevedore"))
	var clip := "ual_sit_talk"
	if sitting:
		if role in ["barge_pilot", "teamster", "visiting_trader", "stevedore"]:
			clip = "sit_drink"
		elif role in ["customs_clerk", "harbormaster", "twohorns_factor"]:
			clip = "write"
	else:
		clip = idle_clip_for(c, t)
	var move_clip := "walk_carry" if role == "stevedore" else "walk"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 64000 + int(c.get("i", 0)) * 137,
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
