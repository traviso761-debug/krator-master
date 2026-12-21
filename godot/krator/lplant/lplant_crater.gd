extends RefCounted
## KLPLANT presets for Crater Drylands (`cd.*`), behind `KRATOR_LPLANT_CRATER` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 5 branching 5-stage pyrophytic tree species from `godot/crater_drylands/cd_flora_and_landforms.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/crater_drylands/cd_flora_and_landforms.gd`):
##   - Unbranched xeno columns, frills, aloes, pincushions, rosettes & floor clusters:
##     `pyre_pillar`, `frill_tree`, `kopje_aloe_jade`, `pincushion_xeno`, `swordspire_bloom`,
##     `frill_burst_snag`, and `floor_*` burn-mosaic clusters.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"prismmallee": {
			"name": "Prism mallee", "habit": "stems", "stems": 4,
			"H": [7.2, 9.6], "R": [3.6, 5.6], "rb": [0.18, 0.30], "boughs": 4,
			"leaf": [0x6a843e, 0x7a944a, 0x5a7232],
			"bark": [0xb88a68], "untinted_bark": true, "bark_lift": 0.86, "bark_con": 1.55, "bark_sat": 1.75, "btile": 1.6,
			"card": "card.prismgum", "leaf_cells": 1, "hang": true, "bset": "bark.prismgum",
			"lean": [22, 40], "bole": 1.2, "forks": 2, "twigs": 2, "droop": -0.04, "lk": 1.38, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"blackmallee": {
			"name": "Black mallee", "habit": "stems", "stems": 4,
			"H": [7.2, 9.6], "R": [3.6, 5.6], "rb": [0.18, 0.30], "boughs": 4,
			"leaf": [0x4e3c46, 0x5c4854, 0x40303a], "bark": [0x3a3236, 0x483e44, 0x2e282c], "btile": 1.8,
			"card": "card.prismgum", "leaf_cells": 1, "hang": true, "bset": "bark.lava.charred",
			"lean": [22, 40], "bole": 1.2, "forks": 2, "twigs": 2, "droop": -0.04, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"parasolpine": {
			"name": "Parasol pine", "habit": "spread",
			"H": [16.0, 20.5], "R": [5.8, 8.6], "rb": [0.42, 0.68], "boughs": 5,
			"leaf": [0x3e6234, 0x4c723e, 0x32522a], "bark": [0x765844, 0x664a38, 0x866650], "btile": 2.0,
			"card": "card.pine", "bset": "bark.pine.scale",
			"lean": [48, 66], "bole": 5.5, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.36, "flat": true, "pads": true, "lum": 1.16,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
		"ghostgum": {
			"name": "Crater ghost gum", "habit": "spread",
			"H": [17.5, 22.0], "R": [6.0, 9.0], "rb": [0.46, 0.74], "boughs": 5,
			"leaf": [0x68825a, 0x789268, 0x58724c], "bark": [0xd8d4ca, 0xe4e0d6, 0xc8c4ba],
			"bark_tint_lin": Color(0.86, 0.85, 0.81), "btile": 2.0,
			"card": "card.prismgum", "leaf_cells": 1, "hang": true, "bset": "bark.ghostwood",
			"lean": [34, 52], "bole": 4.0, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.38, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"edge_thorn_baobab": {
			"name": "Edge thorn baobab", "habit": "spread",
			"H": [11.0, 14.5], "R": [5.2, 7.6], "rb": [0.72, 1.05], "boughs": 5,
			"bottle": [1.30, 1.65, 1.72, 1.38, 1.02],
			"leaf": [0x5a7836, 0x6a8842, 0x4a662c], "bark": [0x927c68, 0x826e5c, 0xa28c76], "btile": 1.8,
			"card": "card.acacia", "bset": "bark.baobab",
			"lean": [46, 66], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.36, "flat": true, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "cd." + key + ("" if stg == "mature" else ("@" + stg)), key)
