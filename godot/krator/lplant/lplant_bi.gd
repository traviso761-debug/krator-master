extends RefCounted
## KLPLANT presets for Battered Isle (`bi.*`), behind `KRATOR_LPLANT_BI` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 10 wind-sheared (`102 deg` ESE -> `krumm_yaw: -102.0`) 5-stage woody species from
## `godot/batteredisle/bi_flora_and_landforms.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/batteredisle/bi_flora_and_landforms.gd`):
##   - Palms, pandans, tree-ferns, kelp, cushions, crusts, herbs & ferns:
##     `soundkelp`, `coconut`, `covepandan`, `gullytreefern`, `nickelphyllanthus`, `plugcushion`,
##     `tuffcress`, `springsundew`, `gullyliverwort`, `dikesedge`, `rampartcushion`, `saltthrift`,
##     `scorialichen`, `cliffsamphire`, `sprayfern`, `wrackgrass`, `coalseamfern`, `tarlichen`, `exiletaro`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []

# Matches BiFloraAndLandforms.ESE_SHEAR_DIR = Vector3(0.9781, 0.0, 0.2079)
const ESE_YAW := -102.0
const ESE_TROPISM := Vector3(0.916, 0.340, 0.195)


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"batteredlaurel": {
			"name": "Battered laurel", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [26, 38], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.15,
			"H": [5.0, 6.8], "R": [3.0, 4.4], "rb": [0.24, 0.36], "boughs": 5,
			"leaf": [0x26582c, 0x34723a, 0x1c4422], "bark": [0x605246, 0x706052, 0x4f4339], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.wrung",
			"lean": [36, 54], "bole": 1.9, "forks": 3, "twigs": 2, "lk": 1.44, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"ironkneepodocarp": {
			"name": "Iron-knee podocarp", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [36, 48], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.17,
			"H": [6.8, 9.0], "R": [3.6, 5.2], "rb": [0.28, 0.44], "boughs": 5,
			"leaf": [0x224e2b, 0x30683c, 0x1a3d22], "bark": [0x5d4e42, 0x6e5c4e, 0x4b3f35], "btile": 1.7,
			"card": "card.spruce", "bset": "bark.juniper",
			"lean": [40, 58], "bole": 2.4, "forks": 3, "twigs": 2, "lk": 1.38, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"scoriapine": {
			"name": "Scoria pine", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [28, 40], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.15,
			"H": [5.0, 6.8], "R": [2.8, 4.2], "rb": [0.24, 0.36], "boughs": 5,
			"leaf": [0x26542c, 0x356c3a, 0x1c4021], "bark": [0x6e4e3c, 0x805c48, 0x5a4031], "btile": 1.6,
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [36, 54], "bole": 1.8, "forks": 3, "twigs": 2, "lk": 1.57, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"seatamanu": {
			"name": "Sea tamanu", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [24, 36], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.14,
			"H": [6.8, 9.0], "R": [4.0, 5.8], "rb": [0.30, 0.46], "boughs": 6,
			"leaf": [0x2a5e2c, 0x387638, 0x1f4821], "bark": [0x645649, 0x746455, 0x52473c], "btile": 1.7,
			"card": "card.croptree.glossy", "bset": "bark.bark_willow_02",
			"lean": [38, 56], "bole": 2.4, "forks": 3, "twigs": 2, "lk": 1.57, "lum": 1.18,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"beachsheoak": {
			"name": "Beach sheoak", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [26, 38], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.15,
			"H": [6.8, 9.0], "R": [3.6, 5.2], "rb": [0.26, 0.42], "boughs": 5,
			"leaf": [0x366248, 0x467a5b, 0x284c38], "bark": [0x66584c, 0x776759, 0x54483e], "btile": 1.7,
			"card": "card.tamarisk", "bset": "bark.saxaul",
			"lean": [38, 56], "bole": 2.3, "forks": 3, "twigs": 2, "lk": 1.63, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"nickelmyrtle": {
			"name": "Nickel myrtle", "habit": "krumm", "krumm_lift": true,
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [12, 20],
			"tropism": Vector3(0.72, 0.68, 0.14).normalized(), "tropism_e": 0.11,
			"H": [2.0, 3.0], "R": [1.5, 2.3], "rb": [0.10, 0.16], "boughs": 6,
			"leaf": [0x267e6a, 0x369a82, 0x1c6252], "bark": [0x446258, 0x547468, 0x354d45], "btile": 1.2,
			"card": "card.broadleaf.cloud", "bset": "bark.mangrove.tealsap",
			"lean": [16, 30], "bole": 0.68, "forks": 3, "twigs": 2, "lk": 1.52, "lum": 1.26,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"olivinesheoak": {
			"name": "Olivine sheoak", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [26, 40], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.15,
			"H": [5.0, 6.8], "R": [2.8, 4.2], "rb": [0.22, 0.34], "boughs": 5,
			"leaf": [0x287c68, 0x389a82, 0x1e6050], "bark": [0x425e52, 0x527062, 0x344a40], "btile": 1.6,
			"card": "card.tamarisk", "bset": "bark.mangrove.tealsap",
			"lean": [36, 54], "bole": 1.85, "forks": 3, "twigs": 2, "lk": 1.48, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"plugohia": {
			"name": "Plug ohia", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [28, 42], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.16,
			"H": [5.0, 6.8], "R": [2.8, 4.2], "rb": [0.22, 0.35], "boughs": 5,
			"leaf": [0xb8382c, 0xd4483a, 0x8e2a20], "bark": [0x5e5248, 0x6e6054, 0x4c423a], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.wrung",
			"lean": [38, 56], "bole": 1.85, "forks": 3, "twigs": 2, "lk": 1.54, "pale": true, "lum": 1.32,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"brackencoppice": {
			"name": "Bracken coppice", "habit": "krumm", "krumm_lift": true,
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [12, 20],
			"horizontal_tufts": {"spokes": 6, "reach": 0.40, "scale": 1.14},
			"tropism": Vector3(0.72, 0.68, 0.14).normalized(), "tropism_e": 0.12,
			"H": [2.0, 3.0], "R": [1.5, 2.3], "rb": [0.10, 0.16], "boughs": 6,
			"leaf": [0x386e2e, 0x4c8a3e, 0x2a5624], "bark": [0x5e4e3e, 0x6e5c4a, 0x4c3f32], "btile": 1.2,
			"card": "card.fern.green", "bset": "bark.bark_willow_02",
			"lean": [14, 28], "bole": 0.62, "forks": 3, "twigs": 2, "lk": 1.58, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"exilemulberry": {
			"name": "Exile mulberry", "habit": "krumm",
			"krumm_yaw": ESE_YAW, "krumm_trunk_tilt": [22, 34], "krumm_banner": true,
			"tropism": ESE_TROPISM, "tropism_e": 0.13,
			"H": [5.0, 6.8], "R": [3.0, 4.4], "rb": [0.24, 0.36], "boughs": 5,
			"leaf": [0x2e642c, 0x3e7e3a, 0x244e22], "bark": [0x6a5848, 0x7a6654, 0x56483b], "btile": 1.6,
			"card": "card.broadleaf", "bset": "bark.smooth",
			"lean": [34, 52], "bole": 1.85, "forks": 3, "twigs": 2, "lk": 1.44, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "bi." + key + ("" if stg == "mature" else ("@" + stg)), key)
