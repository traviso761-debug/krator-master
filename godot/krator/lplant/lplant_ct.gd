extends RefCounted
## KLPLANT presets for The Cut (`ct.*`), behind `KRATOR_LPLANT_CT` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 7 woody species from `godot/cut/ct_eigen_flora_and_bowl.gd`, grown via
## `KLOidong.stage_record` + `build_from_record`.
##
## Host extra surfaces preserved via `swap_nested_stage_meshes`:
##   - `glowwillow`: surface 1 (`glowwillow_mat` violet calyx blossoms at `stage 1..3`)
##
## NOT PORTED (kept on `godot/cut/ct_eigen_flora_and_bowl.gd`):
##   - `hyperbamboo`, `hyperbamboo_bitten`, `greattrumpet`, `mist_palm`, `tree_aloe_ranked`,
##     `measuremelon`, `circlelichen`, `rankgrass`, `ringreed`, `stepfern`, `plumbvine`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"glowwillow": {
			"name": "Cut glowwillow", "habit": "weep", "strands": [2, 3, 0.9, 1.2, 0.42],
			"H": [5.4, 7.2], "R": [3.0, 4.4], "rb": [0.22, 0.34], "boughs": 6,
			"leaf": [0x306a34, 0x428446, 0x245227], "bark": [0x686056, 0x786e63, 0x564f47], "btile": 1.6,
			"card": "card.willow.woolly", "bset": "bark.bark_willow_02",
			"lean": [34, 52], "bole": 1.8, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"spire_cedar": {
			"name": "Spire cedar", "habit": "cone", "n": 14,
			"H": [9.4, 11.8], "R": [2.2, 3.4], "rb": [0.28, 0.44],
			"leaf": [0x245238, 0x326a4a, 0x1a3e2a], "bark": [0x705440, 0x82624c, 0x5c4434], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.cedar.red",
			"lean": [56, 72], "lmax": 0.14, "cp": 0.78, "droop": -0.04, "lk": 1.30, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"crag_pine": {
			"name": "Crag pine", "habit": "cone", "n": 11,
			"H": [7.4, 9.6], "R": [2.8, 4.0], "rb": [0.26, 0.40],
			"leaf": [0x265436, 0x346c46, 0x1c4029], "bark": [0x725440, 0x84624c, 0x5e4434], "btile": 1.8,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [62, 78], "lmax": 0.18, "cp": 0.66, "droop": -0.03, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"parasol_pine": {
			"name": "Parasol pine", "habit": "spread",
			"horizontal_tufts": {"spokes": 8, "reach": 0.50, "scale": 1.22},
			"H": [7.4, 9.6], "R": [3.8, 5.4], "rb": [0.28, 0.44], "boughs": 6,
			"leaf": [0x2d5e32, 0x3d7642, 0x224826], "bark": [0x74543e, 0x86624a, 0x604533], "btile": 1.8,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [54, 72], "bole": 3.4, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.44, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"paperbark": {
			"name": "Cut paperbark", "habit": "spread",
			"H": [7.6, 9.8], "R": [3.4, 5.0], "rb": [0.24, 0.38], "boughs": 6, "leader": true,
			"leaf": [0x366642, 0x467e54, 0x284e32], "bark": [0xc8c4bc, 0xd8d4cc, 0xb2aea6],
			"bark_tint_lin": Color(0.88, 0.87, 0.84), "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.paperbark",
			"lean": [34, 52], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"ghostgum": {
			"name": "Cut ghostgum", "habit": "spread",
			"H": [7.6, 9.8], "R": [3.6, 5.2], "rb": [0.24, 0.38], "boughs": 6, "leader": true,
			"leaf": [0x3c6e50, 0x4e8864, 0x2e543e], "bark": [0xccd0ce, 0xdcdeda, 0xb6baba],
			"bark_tint_lin": Color(0.88, 0.90, 0.88), "btile": 1.8,
			"card": "card.bellfir", "bset": "bark.paperbark",
			"lean": [34, 52], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.42, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"rowan_stuck": {
			"name": "Stuck-berry rowan", "habit": "spread",
			"H": [5.0, 6.6], "R": [2.6, 3.8], "rb": [0.20, 0.32], "boughs": 6, "leader": true,
			"leaf": [0x446e34, 0xb8382c, 0x345628], "bark": [0x6e5a48, 0x7e6854, 0x5c4b3c], "btile": 1.5,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [36, 54], "bole": 1.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.40, "puff": 1, "lum": 1.22,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ct." + key + ("" if stg == "mature" else ("@" + stg)), key)
