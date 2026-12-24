extends RefCounted
## KLPLANT presets for Ancient's Valley (`av.*`), behind `KRATOR_LPLANT_AV` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 9 perched-ruin, rainforest-giant, bluegum, ginkgo & deadwood snag species from
## `godot/ancientsvalley/av_flora_and_anomalies.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/ancientsvalley/av_flora_and_anomalies.gd`):
##   - Ground ferns, foul herbs, grasses, and `far_canopy_crown`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"av_rooftop_banyan": {
			"name": "Rooftop banyan", "habit": "spread", "dome_fill": true, "leader": true,
			"prop_roots": [12, 0.54, 1.15, 0.58],
			"aerial_roots": [10, 16, 0.30, 0.52, 0.16],
			"H": [9.8, 12.8], "R": [7.4, 10.6], "rb": [0.46, 0.72], "boughs": 7,
			"leaf": [0x2c602e, 0x3a7a3e, 0x224b24], "bark": [0x766c5c, 0x867c6a, 0x625a4c], "btile": 1.8,
			"card": "card.fig", "bset": "bark.strangler",
			"lean": [48, 64], "bole": 2.45, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.56, "puff": 2, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_ledge_strangler": {
			"name": "Ledge strangler", "habit": "spread",
			"aerial_roots": [6, 10, 0.46, 0.46, 0.12],
			"H": [9.8, 12.8], "R": [5.0, 7.4], "rb": [0.36, 0.56], "boughs": 6,
			"leaf": [0x2a5c2c, 0x38743a, 0x204822], "bark": [0x706658, 0x807566, 0x5d5448], "btile": 1.8,
			"card": "card.fig", "bset": "bark.strangler",
			"lean": [46, 64], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_viaduct_paperbark": {
			"name": "Viaduct paperbark", "habit": "spread",
			"buttress_roots": [6, 0.34, 1.5, 0.40],
			"H": [9.8, 12.8], "R": [4.6, 6.8], "rb": [0.34, 0.52], "boughs": 6,
			"leaf": [0x386636, 0x487e46, 0x2c502a], "bark": [0xb8b2a6, 0xcac4b8, 0xa29c90],
			"bark_tint_lin": Color(0.86, 0.84, 0.80), "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.paperbark",
			"lean": [38, 56], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_terrace_orchard_fig": {
			"name": "Terrace orchard fig", "habit": "spread",
			"H": [9.8, 12.6], "R": [5.0, 7.2], "rb": [0.36, 0.54], "boughs": 6,
			"leaf": [0x2e642c, 0x3e7e3a, 0x244e22], "bark": [0x766c5c, 0x867b6a, 0x625a4d], "btile": 1.8,
			"card": "card.fig", "bset": "bark.smooth",
			"lean": [42, 60], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_emergent_rainforest": {
			"name": "Emergent rainforest tree", "habit": "spread",
			"buttress_roots": [6, 0.30, 2.4, 0.44],
			"H": [19.0, 24.2], "R": [7.2, 10.4], "rb": [0.62, 0.96], "boughs": 7,
			"leaf": [0x22562a, 0x2f6e38, 0x1a4220], "bark": [0x7c6e5e, 0x8e7e6c, 0x685c4e], "btile": 2.2,
			"card": "card.mahogany", "bset": "bark.tualang",
			"lean": [42, 58], "bole": 7.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.50, "puff": 1, "lum": 1.18,
			"bottle": [1.32, 1.16, 1.06, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_buttress_hypertree": {
			"name": "Buttress hypertree", "habit": "spread",
			"buttress_roots": [7, 0.30, 3.0, 0.48],
			"aerial_roots": [8, 12, 0.34, 0.46, 0.08],
			"H": [23.0, 29.0], "R": [8.4, 12.0], "rb": [0.90, 1.40], "boughs": 7,
			"leaf": [0x205228, 0x2c6a34, 0x183e1f], "bark": [0x766858, 0x887866, 0x625649], "btile": 2.3,
			"card": "card.mahogany", "bset": "bark.kapok",
			"lean": [44, 62], "bole": 9.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.54, "puff": 1, "lum": 1.18,
			"bottle": [1.38, 1.20, 1.08, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_bluegum_shelf": {
			"name": "Shelf bluegum", "habit": "spread", "strands": [2, 3, 0.85, 1.15, 0.40],
			"H": [19.0, 24.2], "R": [6.4, 9.2], "rb": [0.60, 0.94], "boughs": 6,
			"leaf": [0x3c6e68, 0x4e867e, 0x2e5652], "bark": [0xa8b2b6, 0xbac4c8, 0x929ca0],
			"bark_tint_lin": Color(0.76, 0.80, 0.82), "btile": 2.0,
			"card": "card.bellfir", "bset": "bark.paperbark",
			"lean": [32, 48], "bole": 7.4, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.46, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"av_rad_glass_snag": {
			"name": "Radiation glass snag", "habit": "spread", "no_leaves": true,
			"H": [10.2, 13.0], "R": [3.2, 4.8], "rb": [0.38, 0.58], "boughs": 5,
			"leaf": [0x88847c, 0x9a968e, 0x726e66], "bark": [0x9e9a92, 0xb6b2aa, 0x7c7870],
			"bark_tint_lin": Color(0.82, 0.82, 0.80), "btile": 1.8,
			"card": "card.broadleaf", "bset": "bark.ghostwood",
			"lean": [26, 46], "bole": 3.6, "forks": 3, "twigs": 1, "droop": 0.0, "lk": 1.0, "lum": 1.1,
		},
		"av_plaza_ginkgo": {
			"name": "Plaza ginkgo", "habit": "spread",
			"H": [8.4, 10.8], "R": [3.8, 5.4], "rb": [0.32, 0.50], "boughs": 6,
			"leaf": [0xb8a22c, 0xd4ba38, 0x948222], "bark": [0xb0aaa0, 0xc2bcb2, 0x9a948a],
			"bark_tint_lin": Color(0.84, 0.82, 0.78), "btile": 1.7,
			"card": "card.ginkgo", "bset": "bark.paperbark",
			"lean": [32, 50], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.38, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "av." + key + ("" if stg == "mature" else ("@" + stg)), key)
