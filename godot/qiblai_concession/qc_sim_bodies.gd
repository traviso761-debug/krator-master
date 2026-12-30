extends RefCounted
## QIBLAI CONCESSION MAKEHUMAN MPFB2 & PBR PUPPET BRIDGE (2026-12-30).

const Crowd := preload("res://krator/sim_crowd.gd")

const HIP := 0.88
const SEAT := {
	"ual_sit": Vector2(0.49, 0.08),
	"ual_sit_talk": Vector2(0.49, 0.08),
}

const ROLE_OUTFITS := {
	"chief_geomancer":   [["yuni", "geomancer"], ["yuni", "noble"]],
	"geomancer_surveyor":[["yuni", "geomancer"], ["yuni", "guild"]],
	"rig_worker":        [["yuni", "town"], ["yuni", "peasant"]],
	"yuni_legate":       [["yuni", "noble"], ["yuni", "guild"]],
	"yuni_factor":       [["yuni", "guild"], ["yuni", "town"]],
	"yuni_teacher":      [["yuni", "guild"], ["yuni", "noble"]],
	"bath_healer":       [["yuni", "town"]],
	"hm03_auditor":      [["historians", "monk"]],
	"tithe_clerk":       [["qiblai", "guild"], ["xanadu", "mint_assessor"]],
	"two_horns_factor":  [["xanadu", "house_two_horns"], ["xanadu", "guild"]],
}

const ELSE := {
	"geomancer": ["yuni", "guild"],
	"house_two_horns": ["xanadu", "guild"],
	"mint_assessor": ["xanadu", "guild"],
	"monk": ["xanadu", "guild"],
}

const PUPPET_MATS := {
	"chief_geomancer":   {"coat": "qc.cloth.geo",  "trim": "qc.brass",       "skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.brass", "hat": "cork",   "prop": "gauge"},
	"geomancer_surveyor":{"coat": "qc.cloth.geo",  "trim": "qc.copper",      "skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.brass", "hat": "cork",   "prop": "gauge"},
	"rig_worker":        {"coat": "qc.cloth.geo",  "trim": "qc.ochre.rig",   "skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.iron",  "hat": "cork",   "prop": "wrench"},
	"yuni_legate":       {"coat": "qc.banner.yuni","trim": "qc.trenc.teal",  "skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.gilt",  "hat": "turban", "prop": "staff"},
	"yuni_factor":       {"coat": "qc.banner.yuni","trim": "qc.trenc.cobalt","skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.brass", "hat": "turban", "prop": "ledger"},
	"yuni_teacher":      {"coat": "qc.yuni.white", "trim": "qc.trenc.teal",  "skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.copper","hat": "turban", "prop": "ledger"},
	"bath_healer":       {"coat": "qc.tadelakt",   "trim": "qc.yuni.white",  "skin": "qc.skin.yuni", "boot": "qc.leather", "metal": "qc.copper","hat": "turban", "prop": "none"},
	"hm03_auditor":      {"coat": "qc.cloth.saf",  "trim": "qc.gilt",        "skin": "qc.skin.xan",  "boot": "qc.leather", "metal": "qc.brass", "hat": "turban", "prop": "gauge"},
	"tithe_clerk":       {"coat": "qc.saffron",    "trim": "qc.gilt",        "skin": "qc.skin.xan",  "boot": "qc.leather", "metal": "qc.gilt",  "hat": "turban", "prop": "ledger"},
	"two_horns_factor":  {"coat": "qc.cloth.two",  "trim": "qc.brass",       "skin": "qc.skin.xan",  "boot": "qc.leather", "metal": "qc.brass", "hat": "horns",  "prop": "ledger"},
}


static func pieces_present() -> bool:
	return Crowd.has_character_pieces()


static func puppet_mats_for(c: Dictionary) -> Dictionary:
	var rl := str(c.get("role", "rig_worker"))
	return PUPPET_MATS.get(rl, PUPPET_MATS["rig_worker"])


static func kit_for(c: Dictionary) -> Dictionary:
	var rl := str(c.get("role", "rig_worker"))
	var opts: Array = ROLE_OUTFITS.get(rl, ROLE_OUTFITS["rig_worker"])
	var pair: Array = opts[int(c.get("i", 0)) % opts.size()]
	var sex := str(c.get("sex", "m"))
	return {
		"people": str(pair[0]),
		"tier": str(pair[1]),
		"body": "mpfb_female" if sex == "f" else "mpfb_male",
		"scale": 1.0,
	}


static func spawn_specs_for(citizens: Array) -> Array[Dictionary]:
	var specs: Array[Dictionary] = []
	for i in citizens.size():
		var c: Dictionary = citizens[i]
		var k := kit_for(c)
		specs.append({
			"id": "QiblaiConc_%02d" % i,
			"people": str(k["people"]),
			"tier": str(k["tier"]),
			"body": str(k["body"]),
			"seed": 61000 + int(c.get("i", i)) * 131,
			"group": str(c.get("org_id", "yuni_geomancers")),
			"schedules": {"day": [Crowd._wp(Vector3.ZERO, 5.0)]},
		})
	return specs


static func build_crowd_actor(c: Dictionary, at: Vector3, yaw: float, sitting: bool, t: float) -> Dictionary:
	var k := kit_for(c)
	var clips := ["talk_open", "ops_cipher_write", "craft_bench", "ual_talk", "ual_arms_folded"]
	var clip: String = "ual_sit_talk" if sitting else str(clips[int(floor(t * 0.14 + float(c.get("i", 0)))) % clips.size()])
	var o := at
	if sitting and SEAT.has(clip):
		var sh: Vector2 = SEAT[clip]
		var f := Vector3(sin(yaw), 0.0, cos(yaw))
		o = at + f * -sh.y
		o.y = at.y + 0.45 + HIP - sh.x
	return {
		"id": str(c["id"]),
		"seed": 61000 + int(c.get("i", 0)) * 131,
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
