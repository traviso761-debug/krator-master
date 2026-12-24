extends RefCounted
## KLPLANT presets for Leucoxene (`lx.*`), behind `KRATOR_LPLANT_LX` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 2 cloud-edge volcanic woody species (`kipuka_ash_pine`, `lehua_scrub`) from
## `godot/leucoxene/lx_flora_and_fauna.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/leucoxene/lx_flora_and_fauna.gd`):
##   - Anatase dish/shelf/table/paper photocatalysts, cushions, tussocks & glassfern.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"kipuka_ash_pine": {
			"name": "Kipuka ash pine", "habit": "spread",
			"H": [7.2, 9.6], "R": [3.4, 5.0], "rb": [0.26, 0.40], "boughs": 6, "leader": true,
			"leaf": [0x2a5430, 0x3a6c40, 0x1e3f24], "bark": [0x6e5a4a, 0x7e6856, 0x5c4b3e], "btile": 1.8,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [40, 58], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.40, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"lehua_scrub": {
			"name": "Lehua volcanic scrub", "habit": "spread",
			"H": [2.2, 3.2], "R": [1.5, 2.3], "rb": [0.10, 0.16], "boughs": 5, "leader": true,
			"leaf": [0xb8382c, 0xd4483a, 0x486234], "bark": [0x605046, 0x705e52, 0x4e423a], "btile": 1.3,
			"card": "card.broadleaf.cloud", "bset": "bark.wrung",
			"lean": [34, 52], "bole": 0.72, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.44, "pale": true, "lum": 1.28,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "lx." + key + ("" if stg == "mature" else ("@" + stg)), key)
