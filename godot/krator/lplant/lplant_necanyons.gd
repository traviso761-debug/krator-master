extends RefCounted
## KLPLANT presets for NE Canyons (`nc.*`), behind `KRATOR_LPLANT_NECANYONS` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers all 6 woody branching 5-stage tree species from `godot/necanyons/nc_flora_and_traps.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/necanyons/nc_flora_and_traps.gd`):
##   - Palms, lilies, caudex bottles, grasses, ferns & all 7 `KTRAPS` carnivores:
##     `fanpalm`, `treelily`, `rockbottle`, `fonio`, `ringgrass`, `seepfern`, `carnmoss`,
##     `rimdew`, `sunpitcher`, `monkeycup`, `clapjaw`, `yellowtube`, `turncoat`, `potholewort`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"prismgum": {
			"name": "Canyon prism gum", "habit": "spread",
			"H": [28.0, 36.0], "R": [8.5, 12.8], "rb": [0.95, 1.45], "boughs": 6,
			"leaf": [0x3c8444, 0x4c9652, 0x2e7238], "leaf_irid": Color(0.55, 1.22, 0.88, 0.28),
			"bark": [0xb88a68], "untinted_bark": true, "bark_lift": 0.90, "bark_con": 1.75, "bark_sat": 2.0, "btile": 1.8,
			"trunk_irid": Color(1.25, 0.90, 1.35, 0.28),
			"card": "card.prismgum", "leaf_cells": 1, "hang": true, "bset": "bark.prismgum",
			"lean": [36, 54], "bole": 4.8, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.40, "puff": 1, "lum": 1.16,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.24},
		},
		"mahogany": {
			"name": "Canyon mahogany", "habit": "spread",
			"H": [24.0, 31.0], "R": [8.0, 12.0], "rb": [0.90, 1.38], "boughs": 6,
			"leaf": [0x2a622a, 0x367234, 0x205222], "bark": [0x783c26, 0x884830, 0x663220], "btile": 2.0,
			"card": "card.mahogany", "bset": "bark.mahogany",
			"lean": [38, 56], "bole": 4.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.36, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"kapok": {
			"name": "Canyon kapok", "habit": "spread",
			"H": [24.0, 31.0], "R": [9.0, 13.5], "rb": [0.95, 1.48], "boughs": 6,
			"leaf": [0x32682c, 0x407838, 0x265622], "bark": [0x9c8876, 0xac9886, 0x8a7868], "btile": 2.0,
			"card": "card.broadleaf.cloud", "bset": "bark.kapok",
			"lean": [46, 64], "bole": 5.0, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.38, "flat": true, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"stackfig": {
			"name": "Stack fig", "habit": "spread",
			"H": [5.4, 7.4], "R": [2.6, 4.2], "rb": [0.26, 0.42], "boughs": 5,
			"leaf": [0x34642c, 0x447638, 0x285422], "bark": [0x88745a, 0x988266, 0x76644c], "btile": 1.6,
			"card": "card.fig", "bset": "bark.strangler",
			"lean": [40, 58], "bole": 1.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.30, "lum": 1.18,
			"aerial_roots": [6, 10, 0.50, 0.36],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"emberplum": {
			"name": "Ember plum", "habit": "spread",
			"H": [4.8, 6.6], "R": [2.4, 3.8], "rb": [0.24, 0.38], "boughs": 5,
			"leaf": [0x6a8038, 0x7c9244, 0x586e2e], "bark": [0x76604a, 0x866e56, 0x64503e], "btile": 1.6,
			"card": "card.orchard.small", "bset": "bark.madrone",
			"lean": [36, 54], "bole": 1.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.85, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"flametip": {
			"name": "Flametip", "habit": "spread",
			"H": [3.6, 5.2], "R": [2.0, 3.2], "rb": [0.18, 0.30], "boughs": 5,
			"leaf": [0xd83222], "untinted_leaf": true, "leaf_lift": 1.18,
			"bark": [0x6c5442, 0x7c624e, 0x5c4636], "btile": 1.5,
			"card": "card.leaf.miombo", "leaf_cells": 1, "bset": "bark.madrone",
			"lean": [38, 56], "bole": 1.1, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.32, "lum": 1.14,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "nc." + key + ("" if stg == "mature" else ("@" + stg)), key)
