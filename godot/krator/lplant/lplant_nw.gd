extends RefCounted
## KLPLANT presets for NE Outer Wall (`nw.*`), behind `KRATOR_LPLANT_NW` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 5 skarn conifer, larch, dike-plum & willow woody species from
## `godot/neouterwall/nw_flora_and_cave.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/neouterwall/nw_flora_and_cave.gd`):
##   - Tree-ferns, reeds, sedges, cottongrass, ferns, mats, lichens & cushions.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"skarnpodo": {
			"name": "Skarn podocarp", "habit": "cone", "n": 12,
			"H": [6.4, 8.2], "R": [2.4, 3.6], "rb": [0.24, 0.38],
			"leaf": [0x2a5634, 0x386e44, 0x1e4027], "bark": [0x605244, 0x706050, 0x4f4338], "btile": 1.8,
			"card": "card.spruce", "bset": "bark.juniper",
			"lean": [60, 76], "lmax": 0.17, "cp": 0.72, "droop": -0.04, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"furlarch": {
			"name": "Skarn furlarch", "habit": "cone", "n": 12,
			"H": [5.8, 7.6], "R": [2.2, 3.4], "rb": [0.22, 0.34],
			"leaf": [0x6c844a, 0x869e5c, 0x566a3a], "bark": [0x928a80, 0xa69e94, 0x7c756c], "btile": 1.7,
			"card": "card.larch", "bset": "bark.birch.lichen",
			"lean": [58, 74], "lmax": 0.16, "cp": 0.72, "droop": -0.04, "lk": 1.38, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"stonepine": {
			"name": "Skarn stonepine", "habit": "cone", "n": 11,
			"H": [5.4, 7.2], "R": [2.4, 3.6], "rb": [0.24, 0.38],
			"leaf": [0x2a5436, 0x386a46, 0x1e3f28], "bark": [0x625042, 0x725e4e, 0x504136], "btile": 1.7,
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [62, 78], "lmax": 0.18, "cp": 0.62, "droop": -0.03, "lk": 1.36, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"dikeplum": {
			"name": "Dike plum", "habit": "spread",
			"H": [3.8, 5.2], "R": [2.2, 3.2], "rb": [0.18, 0.28], "boughs": 5, "leader": true,
			"leaf": [0x546834, 0x9c4650, 0x425429], "bark": [0x6a3c3c, 0x7e4848, 0x563030], "btile": 1.5,
			"card": "card.broadleaf.cloud", "bset": "bark.cherry",
			"lean": [36, 54], "bole": 1.3, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.42, "puff": 1, "lum": 1.22,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"skarnwillow": {
			"name": "Skarn willow", "habit": "weep", "strands": [2, 2, 0.8, 1.1, 0.36],
			"H": [2.4, 3.4], "R": [1.6, 2.4], "rb": [0.12, 0.20], "boughs": 5,
			"leaf": [0x426e40, 0x548852, 0x325631], "bark": [0x645446, 0x746252, 0x524539], "btile": 1.3,
			"card": "card.willow.woolly", "bset": "bark.bark_willow_02",
			"lean": [34, 52], "bole": 0.82, "forks": 2, "twigs": 2, "droop": -0.04, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "nw." + key + ("" if stg == "mature" else ("@" + stg)), key)
