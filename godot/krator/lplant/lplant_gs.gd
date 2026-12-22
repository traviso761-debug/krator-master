extends RefCounted
## KLPLANT presets for Greenstep (`gs.*`), behind `KRATOR_LPLANT_GS` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 5 branching woody species (including right-handed `+1` chiral `coilbark` and `spiraltrumpet`)
## from `godot/greenstep/gs_flora_and_rilles.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/greenstep/gs_flora_and_rilles.gd`):
##   - Tree-ferns, groundsels, rhodos, taros, gingers, begonias, orchids & herbs.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"sprawloak": {
			"name": "Sprawl oak", "habit": "spread", "dome_fill": true,
			"horizontal_tufts": {"spokes": 6, "reach": 0.46, "scale": 1.14},
			"H": [7.4, 9.6], "R": [6.6, 9.4], "rb": [0.38, 0.58], "boughs": 7,
			"leaf": [0x265c28, 0x357436, 0x1d461f], "bark": [0x5e4d3e, 0x6e5b4a, 0x4c3e32], "btile": 1.8,
			"card": "card.lobed", "bset": "bark.ironbark",
			"lean": [58, 76], "bole": 1.6, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.60, "puff": 2, "flat": true, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"corkoak": {
			"name": "Cork oak", "habit": "spread", "dome_fill": true, "leader": true,
			"H": [7.6, 9.8], "R": [3.8, 5.6], "rb": [0.32, 0.50], "boughs": 7,
			"leaf": [0x32582c, 0x426e3a, 0x264422], "bark": [0x8e6b48, 0xa27b54, 0x76583b], "btile": 1.7,
			"card": "card.broadleaf.cloud", "bset": "bark.cork",
			"lean": [46, 64], "bole": 2.1, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.56, "puff": 2, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"coilbark": {
			"name": "Coilbark", "habit": "helix", "chirality": 1.0, "turns": 1.65, "coil_tilt": 20.0, "n": 11,
			"H": [8.6, 11.2], "R": [2.8, 4.2], "rb": [0.24, 0.38],
			"leaf": [0x265c2c, 0x35763c, 0x1d4622], "bark": [0x604e3d, 0x705c49, 0x4e3f31], "btile": 1.7,
			"card": "card.broadleaf.cloud", "bset": "bark.wrung",
			"lk": 1.42, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"spiraltrumpet": {
			"name": "Spiral trumpet", "habit": "helix", "chirality": 1.0, "turns": 1.55, "coil_tilt": 22.0, "n": 10,
			"horizontal_tufts": {"spokes": 6, "reach": 0.44, "scale": 1.12},
			"H": [7.4, 9.6], "R": [2.6, 3.8], "rb": [0.22, 0.34],
			"leaf": [0x2e6e4e, 0x408862, 0x22563c], "bark": [0x5d4c3c, 0x6d5a48, 0x4b3d30], "btile": 1.6,
			"card": "card.spiral", "bset": "bark.cord.braided",
			"lk": 1.48, "lum": 1.22,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"bamboo": {
			"name": "Greenstep bamboo", "habit": "culms", "culms": 4, "nodes": 9,
			"H": [5.0, 6.8], "R": [1.4, 2.2], "rb": [0.06, 0.11],
			"leaf": [0x386e2d, 0x48863a, 0x2a5422], "bark": [0x4c7e38, 0x5c9244, 0x3d682d], "btile": 0.65,
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "lk": 1.22, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "gs." + key + ("" if stg == "mature" else ("@" + stg)), key)
