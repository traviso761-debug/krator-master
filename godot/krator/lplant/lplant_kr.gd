extends RefCounted
## KLPLANT presets for Korona (`kr.*`), behind `KRATOR_LPLANT_KR` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 4 woody species (`cointree`, `stormpod`, `abyssal_buttress_tree`, `dragon_blood_tree`)
## from `godot/korona/kr_flora.gd`, wired via flat colon-keyed `KLPlantSwap.swap_stage_meshes`.
##
## NOT PORTED (kept on `godot/korona/kr_flora.gd`):
##   - Carnivorous pitchers, rainbow-fans, lace-fans, bonnets, ferns, bottle-tree, cushions & vines.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"cointree": {
			"name": "Tepui coin-tree", "habit": "krumm",
			"krumm_yaw": -78.0, "krumm_trunk_tilt": [20, 32],
			"tropism": Vector3(0.45, 0.88, 0.14).normalized(), "tropism_e": 0.10,
			"H": [3.8, 5.2], "R": [2.2, 3.4], "rb": [0.20, 0.30], "boughs": 5,
			"leaf": [0x3c6c38, 0x528846, 0x2c5229], "bark": [0x6e5c4a, 0x7e6a56, 0x5c4d3e], "btile": 1.5,
			"card": "card.broadleaf.cloud", "bset": "bark.wrung",
			"lean": [34, 52], "bole": 1.25, "forks": 3, "twigs": 2, "lk": 1.44, "lum": 1.22,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"stormpod": {
			"name": "Cliff-lip stormpod", "habit": "spread",
			"H": [1.3, 2.0], "R": [1.0, 1.6], "rb": [0.06, 0.11], "boughs": 5, "leader": true,
			"leaf": [0x507832, 0x9c6e2c, 0x3b5c24], "bark": [0x5c4e42, 0x6c5c4e, 0x4b4036], "btile": 1.1,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [32, 50], "bole": 0.42, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.38, "puff": 1, "lum": 1.22,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"abyssal_buttress_tree": {
			"name": "Abyssal buttress tree", "habit": "spread",
			"aerial_roots": [8, 12, 0.34, 0.46],
			"horizontal_tufts": {"spokes": 7, "reach": 0.46, "scale": 1.18},
			"H": [24.0, 32.0], "R": [10.0, 14.5], "rb": [0.80, 1.22], "boughs": 7, "leader": true,
			"leaf": [0x22562a, 0x306e3a, 0x1a4220], "bark": [0x504438, 0x605244, 0x42382e],
			"bark_tint_lin": Color(0.62, 0.56, 0.50), "btile": 2.3,
			"card": "card.mahogany", "bset": "bark.kapok",
			"lean": [52, 68], "bole": 9.8, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.56, "flat": true, "lum": 1.18,
			"bottle": [1.24, 1.12, 1.04, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"dragon_blood_tree": {
			"name": "Dragon-blood umbrella", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.54, "scale": 1.28},
			"H": [8.6, 11.4], "R": [5.6, 8.2], "rb": [0.42, 0.66], "boughs": 6,
			"leaf": [0x1c3d22, 0x26522e, 0x142c19], "bark": [0xc2bcb4, 0xd4cec6, 0xa8a29a],
			"bark_tint_lin": Color(0.92, 0.90, 0.88), "btile": 1.8,
			"card": "card.sword", "bset": "bark.dragon",
			"lean": [46, 62], "bole": 3.4, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.50, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "kr." + key + ("" if stg == "mature" else ("@" + stg)), key)
