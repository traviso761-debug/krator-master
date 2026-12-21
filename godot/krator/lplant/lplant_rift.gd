extends RefCounted
## KLPLANT presets for the Rift cloud-forest horst Guild B (`rf.*`), behind `KRATOR_LPLANT_RIFT` / `KRATOR_LPLANT_SURVEY`.
## Covers 2 woody 5-stage species from `godot/rift/rf_alien_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/rift/rf_alien_flora.gd`):
##   - Guild A alien flora: `spore_lace_pagoda`, `guyed_funnel_palm`, `pleated_frill_spire`, `steppe_signal_acacia`.
##   - `glass_comb_frill`, `mantle_hood_palm`, and all 6 understory species.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"cloud_beard_lantern": {
			"name": "Cloud beard-lantern", "habit": "spread", "H": [12.5, 16.0], "R": [5.8, 8.2], "rb": [0.65, 0.95], "boughs": 6,
			"leaf": [0x668c6c, 0x769c7c, 0x587c5e], "bark": [0xaa9680, 0xbaa690, 0x988672],
			"card": "card.broadleaf.cloud", "bset": "bark.juniper", "btile": 2.0,
			"lean": [48, 64], "bole": 4.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "pads": true, "lum": 1.25,
			"beards": [4, 6, 0.55, 0.95, 0.30],
			"fruit": {
				"form": "lantern", "where": "under_crown", "count": [10, 16], "length": 0.36, "radius": 0.135,
				"stalk_len": 0.16, "thin_skin": 0.90, "gloss": 0.16, "ripen_amount": 0.25, "backlight": 2.0,
				"crown_fold": 0.05, "min_sep": 0.48, "colours": [0xf6b038, 0xe88628, 0xffc648],
				"catalog": "generic_fruit_lantern_fruit",
			},
		},
		"horst_table_pine": {
			"name": "Horst table pine", "habit": "spread", "H": [8.8, 12.0], "R": [4.8, 6.8], "rb": [0.48, 0.72], "boughs": 6,
			"leaf": [0x487050, 0x56805e, 0x3c6044], "bark": [0xb2a89c, 0xc2b8ac, 0xa0968a],
			"card": "card.pine", "bset": "bark.juniper", "btile": 2.0,
			"lean": [60, 76], "bole": 4.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.28, "pads": true, "flat": true, "lum": 1.25,
			"beards": [3, 5, 0.62, 0.85, 0.28],
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "rf." + key + ("" if stg == "mature" else ("@" + stg)), key)
