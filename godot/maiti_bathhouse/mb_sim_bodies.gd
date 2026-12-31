extends RefCounted
## MĀITI-PHĀUNTAN BATHHOUSE MAKEHUMAN MPFB2 CHARACTER BRIDGE (2026-12-30).
## Maps all 68 citizens (18 bathhouse staff, 10 Order of the White Lily, 16 traveling
## aristocratic launch delegations, 24 local bathers/boatmen/pilgrims/scrapers/smugglers)
## onto 100% verified post-KCharNativeKits-override runtime outfits in `xanadu` for BOTH
## male and female bodies, and 100% verified clips in `clips.json`.

const Crowd := preload("res://krator/sim_crowd.gd")

const DIR := "res://data/characters/pieces/"
const SLOTS := ["top", "bot", "shoe", "hair", "hat", "coat", "prop"]
const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
	"sit_drink": Vector2(0.46, 0.14),
	"monk_chant_seated": Vector2(0.48, 0.10),
}

## 100% verified post-override `xanadu` runtime outfits (present for BOTH male & female!).
const ROLE_OUTFITS := {
	"bath_master":  [["xanadu", "rich"]],
	"steward":      [["xanadu", "sultan_court"], ["xanadu", "mint_assessor"]],
	"attendant":    [["xanadu", "town"]],
	"waiter":       [["xanadu", "pleasure"], ["xanadu", "town"]],
	"musician":     [["xanadu", "qib_damsel_cantor"], ["xanadu", "pleasure"]],
	"plumber":      [["xanadu", "koldlod_miner"], ["xanadu", "town"]],
	"lily_prior":   [["xanadu", "monk_white_lily"]],
	"lily_monk":    [["xanadu", "monk_white_lily"]],
	"patient":      [["xanadu", "town"], ["xanadu", "rich"]],
	"guild_syndic": [["xanadu", "guild"]],
	"noble_guest":  [["xanadu", "rich"], ["xanadu", "magnate"]],
	"vizier":       [["xanadu", "vizier"]],
	"courtier":     [["xanadu", "pleasure"]],
	"magnate":      [["xanadu", "magnate"]],
	"chamberlain":  [["xanadu", "sultan_court"]],
	"askari":       [["xanadu", "askari"]],
	"veiled_envoy": [["xanadu", "pc_floral_envoy"]],
	"envoy_aide":   [["xanadu", "magnate"], ["xanadu", "rich"]],
	"boatman":      [["xanadu", "lake_boatman"], ["xanadu", "town"]],
	"pilgrim":      [["xanadu", "qib_kora_pilgrim"], ["xanadu", "priest"]],
	"scraper":      [["xanadu", "koldlod_miner"], ["xanadu", "town"]],
	"tollman":      [["xanadu", "mint_assessor"]],
	"smuggler":     [["xanadu", "house_two_horns"], ["xanadu", "lake_boatman"]],
}

## Base fallbacks (all verified post-override tiers in `xanadu`).
const ELSE := {
	"qib_damsel_cantor": ["xanadu", "pleasure"],
	"pc_floral_envoy":   ["xanadu", "sultan_court"],
	"qib_kora_pilgrim":  ["xanadu", "priest"],
	"house_two_horns":   ["xanadu", "town"],
	"koldlod_miner":     ["xanadu", "town"],
	"mint_assessor":     ["xanadu", "guild"],
	"monk_white_lily":   ["xanadu", "priest"],
	"sultan_court":      ["xanadu", "rich"],
	"vizier":            ["xanadu", "magnate"],
	"lake_boatman":      ["xanadu", "town"],
}

## Role-calibrated idle pose schedules (every clip verified in clips.json).
const ROLE_IDLE := {
	"bath_master":  [["talk_open", 8.0], ["ual_arms_folded", 8.5], ["ual_talk", 7.5]],
	"steward":      [["bow_court", 6.5], ["ops_cipher_write", 8.0], ["ual_talk", 7.5]],
	"attendant":    [["craft_bench", 7.5], ["ual_talk", 8.0], ["talk_open", 6.5]],
	"waiter":       [["bow_court", 6.0], ["ual_talk", 8.0], ["talk_open", 7.0]],
	"musician":     [["craft_bench", 9.0], ["talk_open", 6.0]],
	"plumber":      [["craft_bench", 8.5], ["ual_arms_folded", 7.0], ["ual_talk", 7.5]],
	"lily_prior":   [["talk_open", 8.5], ["ual_arms_folded", 7.5], ["ual_talk", 8.0]],
	"lily_monk":    [["craft_bench", 7.5], ["ual_talk", 8.0], ["bow_court", 6.0]],
	"patient":      [["ual_talk", 8.5], ["talk_open", 6.5]],
	"guild_syndic": [["talk_open", 8.0], ["ual_arms_folded", 7.5], ["ual_talk", 8.0]],
	"noble_guest":  [["ual_talk", 8.5], ["talk_open", 7.5]],
	"vizier":       [["ual_arms_folded", 9.0], ["talk_open", 8.0], ["ual_talk", 7.5]],
	"courtier":     [["talk_open", 8.5], ["ual_talk", 8.0]],
	"magnate":      [["ual_arms_folded", 8.5], ["talk_open", 7.5]],
	"chamberlain":  [["bow_court", 7.0], ["ops_cipher_write", 7.5], ["ual_talk", 8.0]],
	"askari":       [["ual_arms_folded", 10.0], ["ual_talk", 7.0]],
	"veiled_envoy": [["ual_arms_folded", 9.0], ["talk_open", 7.5], ["ual_talk", 8.0]],
	"envoy_aide":   [["ops_cipher_write", 7.5], ["ual_talk", 8.0]],
	"boatman":      [["ual_arms_folded", 8.0], ["ual_talk", 8.0]],
	"pilgrim":      [["bow_court", 7.0], ["ual_talk", 8.5]],
	"scraper":      [["craft_bench", 8.0], ["ual_talk", 7.5]],
	"tollman":      [["ops_cipher_write", 8.0], ["ual_talk", 7.5]],
	"smuggler":     [["ual_arms_folded", 9.0], ["ual_talk", 7.5]],
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func pick_outfit(c: Dictionary) -> Array:
	var role := str(c.get("mb_role", "attendant"))
	var opts: Array = ROLE_OUTFITS.get(role, ROLE_OUTFITS["attendant"])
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
	var role := str(c.get("mb_role", "attendant"))
	var sched: Array = ROLE_IDLE.get(role, ROLE_IDLE["attendant"])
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
			"id": "Maiti_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 62000 + int(c.get("i", i)) * 131,
			"group": "maiti_bathhouse",
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var k := kit_for(c)
	var role := str(c.get("mb_role", "attendant"))
	var clip := "ual_sit_talk" if sitting else idle_clip_for(c, t)
	if sitting and role in ["lily_prior", "lily_monk"]:
		clip = "monk_chant_seated"
	elif sitting and role in ["courtier", "magnate", "guild_syndic", "vizier"]:
		clip = "sit_drink"
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 62000 + int(c.get("i", 0)) * 131,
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
