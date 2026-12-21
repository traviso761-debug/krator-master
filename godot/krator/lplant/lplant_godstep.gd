extends RefCounted
## KLPLANT presets for Godstep (`gp.*`), behind `KRATOR_LPLANT_GODSTEP` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 6 branching & mirror-chirality spiral 5-stage species from `godot/godstep/gp_flora_and_landforms.gd`,
## grown via `KLOidong.stage_record` + `build_from_record` (including the chiral `helix` habit for
## `coilbark_r`/`coilbark_l` and `volute_r`/`volute_l`).
##
## NOT PORTED (kept on `godot/godstep/gp_flora_and_landforms.gd`):
##   - `redstalk`, `alecap`, `trumpet_spiral`, `frill_spiral`, `crozier_fern`, `screwpine_spiral`,
##     and all steppe/metallophyte/halophyte grasses, cushions, and crusts.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"breakawaymulga": {
			"name": "Breakaway mulga", "habit": "stems", "stems": 3,
			"H": [3.4, 4.8], "R": [1.9, 3.0], "rb": [0.12, 0.20], "boughs": 4,
			"leaf": [0x566a44, 0x667a52, 0x485a38], "bark": [0x5a4c42, 0x68584c, 0x4c4038], "btile": 1.6,
			"card": "card.acacia", "bset": "bark.madrone",
			"lean": [26, 46], "bole": 0.9, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.28, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"tumulusthorn": {
			"name": "Tumulus thorn", "habit": "stems", "stems": 4,
			"H": [1.9, 2.9], "R": [1.4, 2.3], "rb": [0.09, 0.16], "boughs": 4,
			"leaf": [0x4a5e3c, 0x5a6e48, 0x3e5032], "bark": [0x4c423a, 0x5a4e46, 0x403832], "btile": 1.5,
			"card": "card.acacia", "bset": "bark.madrone",
			"lean": [30, 50], "bole": 0.55, "forks": 2, "twigs": 1, "droop": -0.02, "lk": 1.22, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"coilbark_r": {
			"name": "Coilbark (right-handed)", "habit": "helix", "chirality": 1.0, "turns": 1.45, "coil_tilt": 18.0, "n": 10,
			"horizontal_tufts": {"spokes": 6, "reach": 0.42, "scale": 1.05},
			"H": [6.2, 8.4], "R": [2.4, 3.8], "rb": [0.20, 0.32],
			"leaf": [0x2e6438, 0x3c7644, 0x24522e], "bark": [0x563826, 0x664430, 0x482e1e], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.madrone",
			"lk": 1.38, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"coilbark_l": {
			"name": "Coilbark (left-handed)", "habit": "helix", "chirality": -1.0, "turns": 1.45, "coil_tilt": 18.0, "n": 10,
			"horizontal_tufts": {"spokes": 6, "reach": 0.42, "scale": 1.05},
			"H": [6.2, 8.4], "R": [2.4, 3.8], "rb": [0.20, 0.32],
			"leaf": [0x2e6438, 0x3c7644, 0x24522e], "bark": [0x563826, 0x664430, 0x482e1e], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.madrone",
			"lk": 1.38, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"volute_r": {
			"name": "Volute tree (right-handed)", "habit": "helix", "chirality": 1.0, "turns": 1.25, "coil_tilt": 24.0, "n": 9,
			"horizontal_tufts": {"spokes": 7, "reach": 0.48, "scale": 1.12},
			"H": [6.2, 8.4], "R": [2.8, 4.4], "rb": [0.22, 0.34],
			"leaf": [0x387240, 0x48844c, 0x2c6034], "bark": [0x623c2a, 0x724834, 0x523222], "btile": 1.6,
			"card": "card.beech.southern", "bset": "bark.madrone",
			"lk": 1.40, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"volute_l": {
			"name": "Volute tree (left-handed)", "habit": "helix", "chirality": -1.0, "turns": 1.25, "coil_tilt": 24.0, "n": 9,
			"horizontal_tufts": {"spokes": 7, "reach": 0.48, "scale": 1.12},
			"H": [6.2, 8.4], "R": [2.8, 4.4], "rb": [0.22, 0.34],
			"leaf": [0x387240, 0x48844c, 0x2c6034], "bark": [0x623c2a, 0x724834, 0x523222], "btile": 1.6,
			"card": "card.beech.southern", "bset": "bark.madrone",
			"lk": 1.40, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "gp." + key + ("" if stg == "mature" else ("@" + stg)), key)
