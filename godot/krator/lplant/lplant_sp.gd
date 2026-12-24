extends RefCounted
## KLPLANT presets for Springhollows (`sp.*`), behind `KRATOR_LPLANT_SP` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 8 branching 5-stage karst & porphyry tree species from `godot/springhollows/sp_flora_and_karst.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/springhollows/sp_flora_and_karst.gd`):
##   - Shrubs, ferns, wildflowers, bioluminescent cave bryophytes/mushrooms & carnelian silica spires:
##     `fenestrespicebush`, `karstwildtea`, `karstsaffron`, `artesianwatercress`, `travertinemaidenhair`,
##     `calaminefern`, `zincviolet`, `bleachfireweed`, `tufabryum`, `fenestreglowmush`, `karstalecap`,
##     `springsponge`, `stranglervine`, `carnelian_organpipe`, `erythra_veil`, `agate_window`, `blood_strangler`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"springcypress": {
			"name": "Spring bald-cypress", "habit": "cone", "n": 15,
			"H": [22.0, 27.0], "R": [4.8, 6.8], "rb": [0.68, 1.04],
			"leaf": [0x2e6438, 0x3e7a48, 0x24502c], "bark": [0x756454, 0x867462, 0x625346], "btile": 2.0,
			"card": "card.pine", "bset": "bark.juniper",
			"lean": [68, 82], "lmax": 0.19, "cp": 0.72, "droop": -0.05, "lk": 1.30, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"springtupelo": {
			"name": "Spring tupelo", "habit": "spread",
			"H": [16.5, 20.2], "R": [5.4, 7.8], "rb": [0.58, 0.90], "boughs": 6,
			"leaf": [0x2c6036, 0x3c7644, 0x224c2a], "bark": [0x8c7e6c, 0x9e907c, 0x766a5a], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.plane",
			"lean": [36, 54], "bole": 3.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"chinkapinoak": {
			"name": "Chinkapin oak", "habit": "spread",
			"H": [15.8, 19.4], "R": [6.0, 8.6], "rb": [0.56, 0.88], "boughs": 6,
			"leaf": [0x38662c, 0x4a7e38, 0x2c5222], "bark": [0x6a6056, 0x7c7066, 0x585046], "btile": 1.9,
			"card": "card.lobed", "bset": "bark.ironbark",
			"lean": [42, 60], "bole": 3.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.36, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"dolomitehornbeam": {
			"name": "Dolomite hornbeam", "habit": "spread",
			"H": [11.8, 14.6], "R": [4.6, 6.6], "rb": [0.36, 0.56], "boughs": 5,
			"leaf": [0x36642e, 0x467a3c, 0x2a4e24], "bark": [0x646c56, 0x767e66, 0x525a46], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.mossy",
			"lean": [38, 56], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"weepingamberstorax": {
			"name": "Weeping amber storax", "habit": "spread",
			"H": [15.2, 18.8], "R": [5.4, 7.6], "rb": [0.46, 0.72], "boughs": 5,
			"leaf": [0x927c2e, 0xae9236, 0x766424], "bark": [0x98643a, 0xac7444, 0x805430], "btile": 1.8,
			"card": "card.samara.maple", "bset": "bark.amber",
			"lean": [38, 56], "bole": 3.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"porphyrypine": {
			"name": "Porphyry pitch pine", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.44, "scale": 1.08},
			"H": [13.0, 16.0], "R": [4.2, 6.2], "rb": [0.38, 0.58], "boughs": 5,
			"leaf": [0x265232, 0x346842, 0x1d4026], "bark": [0x7c483c, 0x905648, 0x663a30], "btile": 1.8,
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [40, 58], "bole": 3.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"redbudkarst": {
			"name": "Karst redbud", "habit": "spread",
			"H": [6.2, 8.0], "R": [3.2, 4.8], "rb": [0.20, 0.32], "boughs": 6,
			"leaf": [0xb85e8c, 0xcf72a2, 0x9c4c76], "bark": [0x6e4e50, 0x805c5e, 0x5c4042], "btile": 1.6,
			"card": "card.blossom.cherry", "leaf_cells": 1, "leaf_uv_mode": 1, "bset": "bark.madrone",
			"lean": [44, 62], "bole": 1.4, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.52, "puff": 1, "pale": true, "lum": 1.14,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"whorlolive": {
			"name": "Whorl olive", "habit": "spread",
			"H": [5.2, 7.0], "R": [2.8, 4.2], "rb": [0.24, 0.38], "boughs": 6,
			"leaf": [0x587250, 0x6a8660, 0x465c40], "bark": [0x686258, 0x7a7268, 0x565048], "btile": 1.6,
			"card": "card.orchard.broad", "bset": "bark.ironbark",
			"lean": [40, 58], "bole": 1.3, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.62, "puff": 1, "lum": 1.14,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	if key == "springcypress":
		if stg == "mature" or stg == "veteran":
			S["flare"] = 2.3
		if stg == "veteran":
			S["leaf"] = [0x8f6b38, 0xa87c3e, 0x74562c]
			S["leaf_tint_lin"] = Color(0.56, 0.42, 0.22)
	elif key == "springtupelo" and (stg == "mature" or stg == "veteran"):
		S["flare"] = 1.8
	return KLOidong.build_from_record(S, "sp." + key + ("" if stg == "mature" else ("@" + stg)), key)
