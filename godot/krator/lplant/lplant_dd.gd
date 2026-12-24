extends RefCounted
## KLPLANT presets for Double Delta (`dd.*`), behind `KRATOR_LPLANT_DD` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 11 branching 5-stage bayou, bluff, and ultramafic woody species from
## `godot/doubledelta/dd_flora_and_bioherms.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/doubledelta/dd_flora_and_bioherms.gd`):
##   - Sponges, palms, pandans, reeds, floating pads, tea hedges, and flowers:
##     `chimneysponge`, `brainsponge`, `glassbasket`, `tarfelt`, `seapen`, `whippen`, `snaphydroid`,
##     `bellowsreed`, `bamboorice`, `tetherpad`, `deltalotus`, `redwaterfern`, `wildrice`,
##     `bayoucattail`, `silicarush`, `brimreed`, `fensedge`, `bayoulily`, `driftwrack`, `riaamber`,
##     `coconut`, `bayoufanpalm`, `chenierpandan`, `bayouhibiscus`, `chenierglory`, `tea`, `limeshelf`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"bayoutupelo": {
			"name": "Bayou tupelo", "habit": "spread",
			"H": [9.4, 12.2], "R": [4.2, 6.2], "rb": [0.36, 0.56], "boughs": 7, "leader": true,
			"leaf": [0x2c6434, 0x3b7c42, 0x224e28], "bark": [0x6e5c4a, 0x7e6b56, 0x5c4c3d], "btile": 1.8,
			"card": "card.broadleaf", "bset": "bark.bark_willow_02",
			"lean": [34, 50], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.40, "puff": 1, "lum": 1.20,
			"bottle": [1.35, 1.18, 1.06, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"bluffoak": {
			"name": "Bluff oak", "habit": "spread",
			"H": [9.6, 12.4], "R": [5.2, 7.6], "rb": [0.42, 0.64], "boughs": 6,
			"leaf": [0x2d5e2b, 0x3c7638, 0x234a22], "bark": [0x645444, 0x746250, 0x524538], "btile": 1.9,
			"card": "card.lobed", "bset": "bark.ironbark",
			"lean": [44, 62], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.48, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"bluffcedar": {
			"name": "Bluff cedar", "habit": "cone", "n": 13,
			"H": [9.6, 12.4], "R": [2.8, 4.2], "rb": [0.34, 0.52],
			"leaf": [0x2a5c38, 0x377247, 0x20472b], "bark": [0x764c38, 0x885842, 0x613d2d], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.cedar.red",
			"lean": [64, 78], "lmax": 0.17, "cp": 0.72, "droop": -0.05, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"bluffcypress": {
			"name": "Bluff cypress", "habit": "cone", "n": 16,
			"H": [12.8, 16.4], "R": [2.2, 3.3], "rb": [0.36, 0.56],
			"leaf": [0x275436, 0x346b46, 0x1e4029], "bark": [0x6e6050, 0x7f705e, 0x5c5042], "btile": 2.0,
			"card": "card.spruce", "bset": "bark.juniper",
			"lean": [50, 64], "lmax": 0.10, "cp": 0.84, "droop": -0.03, "lk": 1.24, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"bluffpine": {
			"name": "Bluff pine", "habit": "cone", "n": 12,
			"H": [9.6, 12.2], "R": [3.0, 4.4], "rb": [0.32, 0.50],
			"leaf": [0x2f5e34, 0x3c7442, 0x244a29], "bark": [0x7e543a, 0x906244, 0x6a4630], "btile": 1.9,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [62, 76], "lmax": 0.18, "cp": 0.62, "droop": -0.03, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"bluffbamboo": {
			"name": "Bluff bamboo", "habit": "culms", "culms": 5, "nodes": 9,
			"H": [5.4, 7.2], "R": [1.5, 2.4], "rb": [0.08, 0.13],
			"leaf": [0x3c7c38, 0x4e9446, 0x2e622b], "bark": [0x6e8842, 0x7f9a50, 0x5c7236], "btile": 0.65,
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "lk": 1.22, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"citrus": {
			"name": "Terrace citrus", "habit": "spread", "dome_fill": true, "leader": true,
			"H": [3.0, 4.2], "R": [1.8, 2.8], "rb": [0.14, 0.22], "boughs": 7,
			"leaf": [0x4c7c2c, 0x629638, 0x3c6422], "bark": [0x6e6050, 0x7e6e5c, 0x5b4f42], "btile": 1.4,
			"card": "card.croptree.glossy", "bset": "bark.smooth",
			"lean": [36, 54], "bole": 1.15, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.48, "puff": 2, "lum": 1.22,
			"leaf_roughness": 0.82, "shader_over": {"leaf_specular": 0.24},
		},
		"pycnandra": {
			"name": "Pycnandra", "habit": "spread",
			"H": [9.4, 12.2], "R": [4.0, 5.8], "rb": [0.34, 0.54], "boughs": 6,
			"leaf": [0x267e6a, 0x349c84, 0x1c6252], "bark": [0x446c64, 0x528076, 0x365750], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.mangrove.tealsap",
			"lean": [38, 54], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"verdigris": {
			"name": "Verdigris shrub", "habit": "spread",
			"H": [3.0, 4.2], "R": [1.8, 2.7], "rb": [0.13, 0.21], "boughs": 5,
			"leaf": [0x2e8872, 0x3ea48b, 0x226a58], "bark": [0x3f6860, 0x4d7a70, 0x32544d], "btile": 1.4,
			"card": "card.broadleaf.cloud", "bset": "bark.mangrove.tealsap",
			"lean": [40, 58], "bole": 0.72, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.44, "puff": 1, "lum": 1.26,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"gymnostoma": {
			"name": "Ultramafic gymnostoma", "habit": "cone", "n": 13,
			"H": [9.4, 12.2], "R": [2.8, 4.2], "rb": [0.30, 0.48],
			"leaf": [0x32624c, 0x407a60, 0x264c3a], "bark": [0x605448, 0x706254, 0x4e443a], "btile": 1.9,
			"card": "card.tamarisk", "bset": "bark.mangrove",
			"lean": [56, 72], "lmax": 0.16, "cp": 0.70, "droop": -0.04, "lk": 1.40, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"araucaria": {
			"name": "Ultramafic araucaria", "habit": "cone", "n": 16,
			"H": [12.8, 16.4], "R": [2.4, 3.6], "rb": [0.38, 0.58],
			"leaf": [0x2a5c3c, 0x38744e, 0x20472e], "bark": [0x5e5850, 0x6f685f, 0x4e4942], "btile": 2.0,
			"card": "card.pine.b", "bset": "bark.araucaria",
			"lean": [64, 78], "lmax": 0.12, "cp": 0.82, "droop": -0.02, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "dd." + key + ("" if stg == "mature" else ("@" + stg)), key)
