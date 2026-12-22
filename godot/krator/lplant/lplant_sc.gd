extends RefCounted
## KLPLANT presets for Scablands (`sc.*`), behind `KRATOR_LPLANT_SC` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 4 flood-channel pioneer woody species (`pioneer_birch`, `pioneer_alder`, `glowwillow`,
## `tamarisk`) from `godot/scablands/sc_flora_and_cataracts.gd`, grown via
## `KLOidong.stage_record` + `build_from_record`.
##
## Host extra surfaces preserved via `swap_nested_stage_meshes`:
##   - `glowwillow`: surface 1 (`glowwillow_calyx_mat` violet calyx blossoms at `stage 1..3`)
##
## NOT PORTED (kept on `godot/scablands/sc_flora_and_cataracts.gd`):
##   - Lichens, sedges, sage, bunchgrass, vines, saxifrage, ferns, lupines, mosses & thistles.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"pioneer_birch": {
			"name": "Pioneer birch", "habit": "stems", "stems": 2,
			"H": [5.4, 7.2], "R": [2.2, 3.4], "rb": [0.16, 0.24], "boughs": 5,
			"leaf": [0x4c7e32, 0x629640, 0x3b6226], "bark": [0xd4d0c8, 0xe4e0d8, 0xc0bcb2],
			"bark_tint_lin": Color(1.16, 1.14, 1.10), "btile": 1.7,
			"card": "card.birch.silver", "bset": "bark.birch",
			"lean": [26, 42], "bole": 1.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.68, "puff": 2, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"pioneer_alder": {
			"name": "Pioneer alder", "habit": "spread",
			"H": [4.8, 6.4], "R": [2.4, 3.6], "rb": [0.18, 0.28], "boughs": 5, "leader": true,
			"leaf": [0x386c2c, 0x4a863a, 0x2b5422], "bark": [0x605850, 0x70675e, 0x4e4741], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.alder.lichen",
			"lean": [36, 54], "bole": 1.5, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.40, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"glowwillow": {
			"name": "Scablands glowwillow", "habit": "weep", "strands": [2, 3, 0.9, 1.2, 0.42],
			"H": [5.0, 6.8], "R": [2.8, 4.2], "rb": [0.22, 0.34], "boughs": 6,
			"leaf": [0x306a34, 0x428446, 0x245227], "bark": [0x645c52, 0x746b60, 0x524b43], "btile": 1.6,
			"card": "card.willow.woolly", "bset": "bark.bark_willow_02",
			"lean": [34, 52], "bole": 1.7, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"tamarisk": {
			"name": "Scablands tamarisk", "habit": "spread",
			"H": [3.0, 4.4], "R": [1.8, 2.8], "rb": [0.14, 0.22], "boughs": 5, "leader": true,
			"leaf": [0x587054, 0x8a6a6c, 0x465a42], "bark": [0x6e544a, 0x7e6256, 0x5b463d], "btile": 1.4,
			"card": "card.tamarisk", "bset": "bark.mesquite",
			"lean": [36, 54], "bole": 0.95, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.46, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "sc." + key + ("" if stg == "mature" else ("@" + stg)), key)
