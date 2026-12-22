extends RefCounted
## KLPLANT presets for NW Arch Region (`na.*`: `arch`, `steaming-seamounts`, `drownlands`, `arcflow`),
## behind `KRATOR_LPLANT_NA` / `KRATOR_LPLANT_SURVEY` (OFF by default pending owner ruling).
## Covers 13 branching 5-stage tree/krummholz species from `godot/nw_arch_region/na_shared_flora.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/nw_arch_region/na_shared_flora.gd`):
##   - Pandans, kelp/seagrass/wrack, pitcher plants, ferns, cushions, herbs & carnelian silica spires.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"verdigrismangrove": {
			"name": "Verdigris mangrove", "habit": "spread",
			"prop_roots": [10, 0.44, 2.35, 0.58, 0.85],
			"H": [8.4, 10.4], "R": [4.0, 5.8], "rb": [0.30, 0.48], "boughs": 5,
			"leaf": [0x2c6e4e, 0x3e8862, 0x20543c], "bark": [0x4c7c76, 0x5c908a, 0x3e6660], "btile": 1.6,
			"card": "biomes/drownlands/tex/mangroveLeaf.albedo.webp", "bset": "bark.mangrove.tealsap",
			"lean": [38, 56], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"pycnandra": {
			"name": "Pycnandra (Ni-latex tree)", "habit": "spread",
			"H": [15.8, 19.2], "R": [5.4, 7.8], "rb": [0.50, 0.78], "boughs": 6,
			"leaf": [0x205848, 0x2c6e5a, 0x174438], "bark": [0x447872, 0x568c86, 0x36625c], "btile": 1.8,
			"card": "biomes/drownlands/tex/mangroveLeaf.albedo.webp", "bset": "bark.mangrove.tealsap",
			"lean": [36, 54], "bole": 4.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"araucaria": {
			"name": "Columnar araucaria", "habit": "cone", "n": 16,
			"horizontal_tufts": {"spokes": 6, "reach": 0.42, "scale": 1.05},
			"H": [22.0, 27.0], "R": [2.8, 4.2], "rb": [0.50, 0.78],
			"leaf": [0x28563c, 0x366c4c, 0x1e422e], "bark": [0x7e766d, 0x90867c, 0x6a635b], "btile": 2.0,
			"card": "card.juniper", "bset": "bark.araucaria",
			"lean": [72, 86], "lmax": 0.11, "cp": 0.82, "droop": -0.02, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"kauri": {
			"name": "Gondwanan kauri", "habit": "spread",
			"H": [23.0, 28.0], "R": [6.2, 9.0], "rb": [0.82, 1.26], "boughs": 6,
			"leaf": [0x2a5a32, 0x387040, 0x204626], "bark": [0x8c847a, 0x9e968a, 0x787168], "btile": 2.1,
			"card": "card.spruce", "bset": "bark.araucaria",
			"lean": [38, 56], "bole": 9.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.38, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"gymnostoma": {
			"name": "Gymnostoma ironwood", "habit": "weep", "strands": [2, 3, 0.9, 1.1, 0.40],
			"H": [11.8, 14.6], "R": [3.8, 5.6], "rb": [0.32, 0.50], "boughs": 5,
			"leaf": [0x385e3e, 0x48744e, 0x2a4830], "bark": [0x6c5e54, 0x7c6d62, 0x5b4f46], "btile": 1.8,
			"card": "card.tamarisk", "bset": "bark.mangrove",
			"lean": [30, 48], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"strandcasuarina": {
			"name": "Strand casuarina", "habit": "krumm",
			"H": [10.4, 13.0], "R": [3.6, 5.2], "rb": [0.32, 0.50], "boughs": 5,
			"krumm_yaw": -65.0, "krumm_trunk_tilt": [16, 26],
			"leaf": [0x3c623e, 0x4c784e, 0x2e4c30], "bark": [0x6e6054, 0x7e6f62, 0x5c5046], "btile": 1.8,
			"card": "card.tamarisk", "bset": "bark.mangrove",
			"lean": [24, 44], "bole": 2.4, "forks": 3, "twigs": 1, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"paperbark_arch": {
			"name": "Arch paperbark", "habit": "spread",
			"H": [11.8, 14.6], "R": [4.2, 6.2], "rb": [0.38, 0.58], "boughs": 5,
			"leaf": [0x3e6c44, 0x4e8254, 0x305436], "bark": [0xc8c0b2, 0xd8d0c2, 0xb2aa9c],
			"bark_tint_lin": Color(0.84, 0.82, 0.78), "btile": 1.7,
			"card": "biomes/drownlands/tex/coppiceLeaf.albedo.webp", "bset": "bark.paperbark",
			"lean": [34, 52], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"bogwillow": {
			"name": "Bog willow", "habit": "weep", "strands": [2, 4, 0.9, 1.2, 0.42],
			"H": [9.0, 11.4], "R": [3.8, 5.6], "rb": [0.34, 0.52], "boughs": 5,
			"leaf": [0x446e42, 0x568452, 0x345634], "bark": [0x6e5e4e, 0x7e6d5c, 0x5c4f42], "btile": 1.7,
			"card": "card.willow.woolly", "bset": "bark.bark_willow_02",
			"lean": [34, 52], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.30, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"klint_spruce": {
			"name": "Klint spruce", "habit": "cone", "n": 15,
			"H": [18.5, 22.8], "R": [4.2, 6.0], "rb": [0.44, 0.68],
			"leaf": [0x1e4e2a, 0x2a6436, 0x163b20], "bark": [0x5e5046, 0x6e5e52, 0x4d423a], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.spruce",
			"lean": [68, 82], "lmax": 0.19, "cp": 0.78, "droop": -0.05, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"silver_birch": {
			"name": "Silver birch", "habit": "stems", "stems": 3,
			"H": [14.2, 17.5], "R": [3.8, 5.6], "rb": [0.28, 0.44], "boughs": 5,
			"leaf": [0x4c7e32, 0x609640, 0x3b6426], "bark": [0xd4d2cc, 0xe2e0da, 0xc0beb6],
			"bark_tint_lin": Color(1.18, 1.16, 1.12), "btile": 1.8,
			"card": "card.birch.silver", "bset": "bark.birch",
			"lean": [16, 30], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.68, "puff": 2, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"black_alder": {
			"name": "Black alder", "habit": "spread",
			"H": [11.8, 14.6], "R": [4.2, 6.0], "rb": [0.38, 0.58], "boughs": 5,
			"leaf": [0x34622a, 0x447836, 0x284c20], "bark": [0x6e6a5c, 0x7e7a6a, 0x5c584c], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.alder.lichen",
			"lean": [34, 52], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"small_linden": {
			"name": "Small linden", "habit": "spread",
			"H": [14.2, 17.5], "R": [5.0, 7.2], "rb": [0.42, 0.66], "boughs": 6,
			"leaf": [0x44782e, 0x568e3c, 0x345e24], "bark": [0x7c7468, 0x8e8678, 0x6a6358], "btile": 1.8,
			"card": "card.heartleaf", "bset": "bark.smooth",
			"lean": [36, 54], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.54, "puff": 1, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"alvar_juniper": {
			"name": "Alvar juniper", "habit": "krumm",
			"H": [5.2, 6.8], "R": [2.4, 3.6], "rb": [0.20, 0.32], "boughs": 5,
			"leaf": [0x2e5838, 0x3e6e48, 0x22442c], "bark": [0x756352, 0x86725e, 0x625244], "btile": 1.6,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [28, 48], "bole": 1.4, "forks": 2, "twigs": 1, "lk": 1.26, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	if key == "kauri" and (stg == "mature" or stg == "veteran"):
		S["flare"] = 2.0
	return KLOidong.build_from_record(S, "na." + key + ("" if stg == "mature" else ("@" + stg)), key)
