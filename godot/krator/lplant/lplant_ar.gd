extends RefCounted
## KLPLANT presets for Arachnoid Canyons (`ar.*`), behind `KRATOR_LPLANT_AR` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 8 gorge, ledge, bamboo, and frost-rim krummholz woody species from
## `godot/arachnoids/ar_flora_and_webs.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/arachnoids/ar_flora_and_webs.gd`):
##   - Ferns, mats, taros, teas, orchids, mosses, vines, lichens, cushions & sedges.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"gorgehemlock": {
			"name": "Gorge hemlock", "habit": "cone", "n": 14,
			"H": [10.2, 13.0], "R": [3.0, 4.4], "rb": [0.32, 0.50],
			"leaf": [0x204e2a, 0x2e643a, 0x173a1f], "bark": [0x604e42, 0x705c4e, 0x4e3f35], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.spruce",
			"lean": [64, 80], "lmax": 0.17, "cp": 0.78, "droop": -0.05, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"slotmulberry": {
			"name": "Slot mulberry", "habit": "spread",
			"H": [7.2, 9.4], "R": [3.6, 5.2], "rb": [0.28, 0.44], "boughs": 6, "leader": true,
			"leaf": [0x346a2c, 0x46843a, 0x265221], "bark": [0x6c5c4a, 0x7c6a56, 0x594c3d], "btile": 1.7,
			"card": "card.broadleaf", "bset": "bark.bark_willow_02",
			"lean": [38, 56], "bole": 2.1, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"columnarpine": {
			"name": "Columnar pine", "habit": "cone", "n": 13,
			"horizontal_tufts": {"spokes": 7, "reach": 0.46, "scale": 1.14},
			"H": [9.0, 11.6], "R": [2.4, 3.6], "rb": [0.28, 0.44],
			"leaf": [0x24522c, 0x326a3c, 0x1a3e21], "bark": [0x78503c, 0x8a5e46, 0x624231], "btile": 1.9,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [70, 84], "lmax": 0.14, "cp": 0.72, "droop": -0.03, "lk": 1.36, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"ledgeoak": {
			"name": "Ledge oak", "habit": "spread",
			"H": [6.4, 8.6], "R": [3.4, 5.0], "rb": [0.28, 0.44], "boughs": 6, "leader": true,
			"leaf": [0x385e2a, 0x487636, 0x2a4720], "bark": [0x645649, 0x746455, 0x52473c], "btile": 1.7,
			"card": "card.lobed", "bset": "bark.ironbark",
			"lean": [40, 58], "bole": 1.9, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"amberpistache": {
			"name": "Amber pistache", "habit": "spread",
			"H": [6.0, 7.8], "R": [3.2, 4.6], "rb": [0.24, 0.38], "boughs": 6, "leader": true,
			"leaf": [0xa86026, 0xc8742e, 0x7c5c22], "bark": [0x6e5444, 0x806250, 0x5b4638], "btile": 1.7,
			"card": "card.broadleaf.dry", "bset": "bark.madrone",
			"lean": [38, 56], "bole": 1.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"spokedikejuniper": {
			"name": "Spoke-dike juniper", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.44, "scale": 1.10},
			"H": [4.6, 6.0], "R": [2.6, 3.8], "rb": [0.24, 0.36], "boughs": 5,
			"leaf": [0x2a5234, 0x386844, 0x1e3e27], "bark": [0x7e543c, 0x906246, 0x684632], "btile": 1.6,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [54, 72], "bole": 1.5, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.40, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"canyonbamboo": {
			"name": "Canyon bamboo", "habit": "culms", "culms": 5, "nodes": 8,
			"H": [3.5, 4.7], "R": [1.2, 1.9], "rb": [0.06, 0.10],
			"leaf": [0x366e30, 0x488640, 0x285424], "bark": [0x507c3c, 0x609048, 0x406630], "btile": 0.65,
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "lk": 1.24, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"rimkrummholz": {
			"name": "Rim krummholz", "habit": "krumm",
			"krumm_yaw": 0.0, "krumm_trunk_tilt": [28, 42],
			"tropism": Vector3(0.0, 0.38, -0.92).normalized(), "tropism_e": 0.16,
			"H": [1.8, 2.8], "R": [1.5, 2.4], "rb": [0.12, 0.18], "boughs": 4,
			"leaf": [0x264e2e, 0x36663e, 0x1c3a22], "bark": [0x68503e, 0x785e4a, 0x564234], "btile": 1.3,
			"card": "card.krummholz", "bset": "bark.wrung",
			"lean": [30, 48], "bole": 0.55, "forks": 2, "twigs": 2, "lk": 1.44, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ar." + key + ("" if stg == "mature" else ("@" + stg)), key)
