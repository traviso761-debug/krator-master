extends RefCounted
## KLPLANT presets for Painted Highlands (`ph.*`), behind `KRATOR_LPLANT_PH` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 4 crooked rim/seep tree species from `godot/paintedhighlands/ph_flora_and_landforms.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/paintedhighlands/ph_flora_and_landforms.gd`):
##   - Steppe bunchgrass, sage, rabbitbrush, painted camas & 9 superbloom wildflower species.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"paintedjuniper": {
			"name": "Painted juniper", "habit": "spread",
			"H": [4.0, 5.4], "R": [2.4, 3.6], "rb": [0.22, 0.34], "boughs": 5, "leader": true,
			"leaf": [0x2a5634, 0x3a6e44, 0x1e4026], "bark": [0x7e543e, 0x906248, 0x684633], "btile": 1.6,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [32, 48], "bole": 1.55, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.38, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"paintedpinyon": {
			"name": "Painted pinyon", "habit": "spread",
			"H": [4.8, 6.2], "R": [2.8, 4.0], "rb": [0.24, 0.36], "boughs": 5, "leader": true,
			"leaf": [0x305a32, 0x407240, 0x244626], "bark": [0x745844, 0x866650, 0x604938], "btile": 1.6,
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [42, 60], "bole": 1.55, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.38, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"paintedoak": {
			"name": "Painted oak", "habit": "spread",
			"H": [6.0, 7.8], "R": [3.4, 5.0], "rb": [0.28, 0.44], "boughs": 6, "leader": true,
			"leaf": [0x44682c, 0x588238, 0x345022], "bark": [0x6e5c4a, 0x7e6a56, 0x5b4c3d], "btile": 1.7,
			"card": "card.lobed", "bset": "bark.ironbark",
			"lean": [40, 58], "bole": 1.85, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"paintedmaple": {
			"name": "Painted maple", "habit": "spread",
			"H": [5.4, 7.2], "R": [3.2, 4.6], "rb": [0.24, 0.38], "boughs": 6, "leader": true,
			"leaf": [0xb86428, 0xd47832, 0x8e4c1e], "bark": [0x766858, 0x867664, 0x625649], "btile": 1.6,
			"card": "card.samara.maple", "bset": "bark.smooth",
			"lean": [40, 58], "bole": 1.75, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.50, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ph." + key + ("" if stg == "mature" else ("@" + stg)), key)
