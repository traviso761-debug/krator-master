extends RefCounted
## KLPLANT presets for NW Outer Wall (`no.*`), behind `KRATOR_LPLANT_NO` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 5 permafrost taiga & shrub woody species (`furlarch`, `stonepine`, `snowbirch`,
## `woolwillow`, `seathorn`) from `godot/nwouterwall/no_flora_and_permafrost.gd`, grown via
## `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/nwouterwall/no_flora_and_permafrost.gd`):
##   - Grasses, flowers, lichens, mosses, berries, cushions & roots.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"furlarch": {
			"name": "Dahurian furlarch", "habit": "cone", "n": 14,
			"H": [9.8, 12.6], "R": [2.8, 4.2], "rb": [0.28, 0.44],
			"leaf": [0xc29e2a, 0xdcb634, 0x9c7e20], "bark": [0x6e5442, 0x80624c, 0x5c4636], "btile": 1.9,
			"card": "card.larch", "bset": "bark.larch",
			"lean": [62, 78], "lmax": 0.16, "cp": 0.74, "droop": -0.05, "lk": 1.38, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"stonepine": {
			"name": "Siberian stonepine", "habit": "cone", "n": 13,
			"H": [8.4, 10.8], "R": [2.6, 3.8], "rb": [0.30, 0.46],
			"leaf": [0x224c32, 0x2f6444, 0x1a3a26], "bark": [0x604e42, 0x705c4e, 0x4e3f35], "btile": 1.9,
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [62, 78], "lmax": 0.17, "cp": 0.70, "droop": -0.04, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"snowbirch": {
			"name": "Snow birch", "habit": "stems", "stems": 3,
			"H": [6.0, 7.8], "R": [2.2, 3.4], "rb": [0.16, 0.26], "boughs": 5,
			"leaf": [0xc2a22c, 0xdcba38, 0x9e8222], "bark": [0xd4d0c8, 0xe4e0d8, 0xc0bcb2],
			"bark_tint_lin": Color(1.16, 1.14, 1.10), "btile": 1.7,
			"card": "card.birch.silver", "bset": "bark.birch",
			"lean": [24, 40], "bole": 1.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.68, "puff": 2, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"woolwillow": {
			"name": "Wool willow", "habit": "spread",
			"H": [1.0, 1.6], "R": [0.9, 1.4], "rb": [0.06, 0.10], "boughs": 5, "leader": true,
			"leaf": [0x6e7c6a, 0x869482, 0x586455], "bark": [0x645446, 0x746252, 0x524539], "btile": 1.1,
			"card": "card.willow.woolly", "bset": "bark.bark_willow_02",
			"lean": [34, 52], "bole": 0.32, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"seathorn": {
			"name": "Sea buckthorn", "habit": "spread",
			"H": [1.2, 2.6], "leaf_hm": 1.5, "R": [1.0, 1.6], "rb": [0.06, 0.11], "boughs": 5, "leader": true,
			"leaf": [0x586c52, 0xc26e28, 0x465842], "bark": [0x625244, 0x726050, 0x504237], "btile": 1.1,
			"card": "card.seabuckthorn", "untinted_leaf": true, "leaf_lift": 1.12, "bset": "bark.mesquite",
			"lean": [32, 50], "bole": 0.42, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 0.96, "lum": 1.0,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "no." + key + ("" if stg == "mature" else ("@" + stg)), key)
