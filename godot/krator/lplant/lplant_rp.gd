extends RefCounted
## KLPLANT presets for Ricochet Peaks (`rp.*`), behind `KRATOR_LPLANT_RP` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 6 crater-rim conifer, birch, bonsai, krummholz, and alder-willow woody species from
## `godot/ricochetpeaks/rp_flora_and_craters.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/ricochetpeaks/rp_flora_and_craters.gd`):
##   - Dwarf heathers, berries, sedges, ferns, herbs, sulfur mats, algae & cushions.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"crater_spruce": {
			"name": "Crater spruce", "habit": "cone", "n": 14,
			"H": [9.4, 11.8], "R": [2.8, 4.0], "rb": [0.24, 0.38],
			"leaf": [0x224e30, 0x306840, 0x1a3b24], "bark": [0x604e42, 0x705c4e, 0x4e3f35], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.spruce",
			"lean": [64, 80], "lmax": 0.17, "cp": 0.78, "droop": -0.05, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"bowl_larch": {
			"name": "Bowl larch", "habit": "cone", "n": 13,
			"H": [8.2, 10.4], "R": [2.6, 3.8], "rb": [0.22, 0.34],
			"leaf": [0xba8e26, 0xd4a632, 0x96721e], "bark": [0x6c5240, 0x7e604c, 0x584334], "btile": 1.8,
			"card": "card.larch", "bset": "bark.larch",
			"lean": [60, 76], "lmax": 0.16, "cp": 0.74, "droop": -0.04, "lk": 1.38, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"glass_pine": {
			"name": "Tagamite glass pine", "habit": "krumm",
			"krumm_yaw": -72.0, "krumm_trunk_tilt": [20, 32],
			"tropism": Vector3(0.55, 0.80, 0.22).normalized(), "tropism_e": 0.11,
			"H": [2.4, 3.4], "R": [1.5, 2.4], "rb": [0.16, 0.24], "boughs": 4,
			"leaf": [0x2a5636, 0x386e46, 0x1e4028], "bark": [0x624e42, 0x725c4e, 0x4f3f36], "btile": 1.4,
			"card": "card.pine", "bset": "bark.wrung",
			"lean": [36, 54], "bole": 0.85, "forks": 2, "twigs": 2, "lk": 1.44, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"rim_juniper": {
			"name": "Rim juniper", "habit": "krumm",
			"krumm_yaw": -90.0, "krumm_trunk_tilt": [26, 38],
			"tropism": Vector3(0.88, 0.44, 0.08).normalized(), "tropism_e": 0.15,
			"H": [1.3, 2.1], "R": [1.2, 2.0], "rb": [0.12, 0.18], "boughs": 4,
			"leaf": [0x2a543c, 0x3a6c4e, 0x1e3f2d], "bark": [0x685242, 0x78604e, 0x564336], "btile": 1.2,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [26, 42], "bole": 0.48, "forks": 2, "twigs": 2, "lk": 1.42, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"paper_birch": {
			"name": "Crater paper birch", "habit": "stems", "stems": 3,
			"H": [6.8, 8.6], "R": [2.4, 3.6], "rb": [0.16, 0.26], "boughs": 5,
			"leaf": [0xc29e2a, 0xdcb634, 0x9c7e20], "bark": [0xd4d0c8, 0xe4e0d8, 0xc0bcb2],
			"bark_tint_lin": Color(1.16, 1.14, 1.10), "btile": 1.7,
			"card": "card.birch.silver", "bset": "bark.birch",
			"lean": [24, 40], "bole": 2.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.68, "puff": 2, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"alder_willow": {
			"name": "Alder willow shrub", "habit": "spread",
			"H": [1.2, 2.6], "leaf_hm": 1.5, "R": [1.0, 1.6], "rb": [0.06, 0.11], "boughs": 5, "leader": true,
			"leaf": [0x3c6a30, 0x4e843e, 0x2d5224], "bark": [0x605246, 0x706052, 0x4e4238], "btile": 1.1,
			"card": "card.broadleaf.cloud", "bset": "bark.alder.lichen",
			"lean": [32, 50], "bole": 0.42, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 0.96, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "rp." + key + ("" if stg == "mature" else ("@" + stg)), key)
