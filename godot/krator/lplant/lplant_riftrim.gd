extends RefCounted
## KLPLANT presets for the Rift Rim (`rr.*`), behind `KRATOR_LPLANT_RIFTRIM` / `KRATOR_LPLANT_SURVEY`.
## Covers 4 woody 5-stage species from `godot/riftrim/rr_rim_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## Features:
##   - `dalab_cork_cedar` uses `trunk_lower_band` (KRATOR 13) to show freshly harvested raw cinnamon-terracotta cork on the
##     lower 2.25 m of mature/veteran boles (`lower_band_harvest: true` keeps seedlings/saplings unstripped).
##
## NOT PORTED (kept on `godot/riftrim/rr_rim_flora.gd`):
##   - `frost_frill`, `mist_frill` (unbranched glass/fin columns), `bell_fir` (glass bell whorls),
##     `lantern_lobelia`, `rimroot_pagoda` (giant Afroalpine rosettes), and all 7 Rim understory plants.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"lobe_larch": {
			"name": "Lobe larch", "habit": "cone", "H": [8.4, 12.2], "R": [3.2, 4.6], "rb": [0.32, 0.50],
			"leaf": [0xc88236, 0xd89642, 0xb46e2c, 0xe0a24c], "bark": [0x7c7872, 0x6e6a64, 0x8a8680],
			"card": "card.lobelarch", "bset": "bark.ragbark",
			"lean": [66, 82], "lmax": 0.22, "cp": 0.78, "n": 14, "droop": -0.04, "lk": 1.28, "lum": 1.15,
			"beards": [5, 8, 0.45, 1.25, 0.38],
		},
		"dalab_cork_cedar": {
			"name": "Dalab cork cedar", "habit": "spread", "H": [11.5, 15.5], "R": [5.2, 7.4], "rb": [0.46, 0.72], "boughs": 6,
			"leaf": [0x4c7852, 0x5c8862, 0x3e6844], "bark": [0x9c9284, 0xa89e90, 0x8e8476],
			"card": "card.spruce", "bset": "bark.cork",
			"trunk_lower_band": Color(0.76, 0.30, 0.15, 2.85), "lower_band_harvest": true,
			"lean": [44, 62], "bole": 4.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.28, "pads": true, "flat": true, "lum": 1.25,
			"beards": [3, 5, 0.62, 0.85, 0.26],
		},
		"rim_beard_araucaria": {
			"name": "Rim beard araucaria", "habit": "cone", "H": [13.0, 17.5], "R": [4.4, 6.2], "rb": [0.38, 0.60],
			"leaf": [0x446e4c, 0x527e5a, 0x385e40], "bark": [0x6e645c, 0x60564e, 0x7c7268],
			"card": "card.pine", "bset": "bark.araucaria",
			"lean": [64, 80], "lmax": 0.24, "cp": 0.80, "n": 15, "droop": -0.02, "lk": 1.32, "lum": 1.22,
			"beards": [4, 6, 0.55, 1.05, 0.32],
		},
		"black_krummholz_pine": {
			"name": "Black krummholz pine", "habit": "spread", "s_bole": true, "jin": true,
			"H": [2.4, 3.8], "R": [2.4, 3.8], "rb": [0.20, 0.34], "boughs": 5,
			"leaf": [0x345240, 0x40604c, 0x2a4434], "bark": [0x343236, 0x403e44, 0x2a282c],
			"card": "card.krummholz", "bset": "bark.char",
			"lean": [64, 80], "bole": 0.45, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.25, "pads": true, "flat": true, "lum": 1.22,
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "rr." + key + ("" if stg == "mature" else ("@" + stg)), key)
