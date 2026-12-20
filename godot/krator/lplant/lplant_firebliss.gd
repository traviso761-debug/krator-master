extends RefCounted
## KLPLANT presets for Firebliss (`fb.*`), behind `KRATOR_LPLANT_FIREBLISS` / `KRATOR_LPLANT_SURVEY`.
## Placed in 5-stage MultiMesh cohorts by `godot/mountain_volcano_glacier/mvg_region_look.gd`.
##
## Features:
##   - `silica_snag` is a leafless pipe-model deadwood snag (`no_leaves: true`, `jin: true`) with a chalk-white opaline
##     silica-sinter "bobbysock" mineral crust wicked up the lower 1.65 m (`trunk_lower_band` KRATOR 13).
##
## NOT PORTED (kept on Firebliss exported HTML meshes / understory):
##   - `blisstreefern`, `pandan`, `glasscane`, `steamcomb`, and subalpine/fumarolic cushion & herb species.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"blisspine": {
			"name": "Blisspine", "habit": "cone", "H": [8.5, 13.5], "R": [2.8, 4.4], "rb": [0.30, 0.50],
			"leaf": [0x446e48, 0x527e56, 0x385e3c], "bark": [0x5c4a3e, 0x4e3e34, 0x6a5648],
			"card": "card.pine", "bset": "bark.pine.scale",
			"lean": [64, 80], "lmax": 0.22, "cp": 0.78, "n": 16, "droop": -0.04, "lk": 1.32, "lum": 1.22,
		},
		"kanuka": {
			"name": "Geothermal kanuka", "habit": "stems", "stems": 4, "H": [2.4, 3.8], "R": [2.0, 3.2], "rb": [0.10, 0.18], "boughs": 5,
			"leaf": [0x68864c, 0x7a985a, 0x5a7640], "bark": [0x8e7e6c, 0x7e6e5c, 0x9c8c78],
			"card": "card.heath.whorl", "bset": "bark.paperbark",
			"lean": [44, 66], "bole": 0.65, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.28, "flat": true, "lum": 1.25,
		},
		"silica_snag": {
			"name": "Silica-socked snag", "habit": "spread", "no_leaves": true, "jin": true, "s_bole": true,
			"H": [5.5, 8.8], "R": [2.2, 3.6], "rb": [0.32, 0.50], "boughs": 5,
			"leaf": [0x908c86, 0x9e9a94], "bark": [0x68645e, 0x76726c, 0x5c5852],
			"card": "card.heath.whorl", "bset": "bark.ghostwood",
			"trunk_lower_band": Color(1.55, 1.52, 1.45, 2.05),
			"lean": [30, 52], "bole": 1.4, "forks": 2, "twigs": 1, "droop": -0.02, "lk": 1.0,
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "fb." + key + ("" if stg == "mature" else ("@" + stg)), key)
