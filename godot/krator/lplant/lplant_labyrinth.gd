extends RefCounted
## KLPLANT presets for the Labyrinth mammoth-steppe biome (`lb.*`), behind `KRATOR_LPLANT_LABYRINTH` / `KRATOR_LPLANT_SURVEY`.
## All 4 woody species grow 5 rule-derived stages via `KLOidong.stage_record` + `KLOidong.build_from_record`.
##
## Features:
##   - Megafauna browse line (`browse_y = 4.35 m` on mature/veteran, scaled on juvenile, unbrowsed on seedling/sapling),
##     shearing foliage cleanly above 4.35 m while leaving bare browsed wooden lower branch stubs intact.
##
## NOT PORTED (kept on `godot/labyrinth/lb_steppe_flora.gd`):
##   - `steppe_pillow_shrub`, `steppe_melon_vine`, `tarn_lily`, `tarn_reed` (low cushions, prostrate melon runners, aquatic pads/reeds).

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"steppe_larch": {
			"name": "Steppe larch", "habit": "cone", "H": [14.0, 18.2], "R": [3.6, 5.0], "rb": [0.40, 0.62],
			"leaf": [0xc8963e, 0xd8a84c, 0xb88434, 0xe0b458], "bark": [0xb28c6e, 0xc29c7c, 0xa07c60],
			"card": "card.larch", "bset": "bark.larch",
			"lean": [68, 82], "lmax": 0.22, "cp": 0.78, "n": 16, "droop": -0.05, "lk": 1.18,
			"browse_y": 4.35, "lum": 1.18,
		},
		"silver_birch": {
			"name": "Silver birch", "habit": "spread", "leader": true, "H": [11.2, 14.6], "R": [3.2, 4.5], "rb": [0.24, 0.40], "boughs": 6,
			"leaf": [0xb4c256, 0xc6d264, 0x9eb04c], "bark": [0xe8e2d8, 0xdcd6cc, 0xf2ece2],
			"card": "card.birch.silver", "bset": "bark.birch",
			"bark_tint_lin": Color(1.68, 1.66, 1.62), "bark_con": 1.35, "bark_sat": 0.72,
			"lean": [26, 40], "bole": 2.0, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.35, "puff": 1,
			"browse_y": 4.35, "lum": 1.18,
		},
		"steppe_poplar": {
			"name": "Steppe poplar", "habit": "spread", "H": [13.2, 17.0], "R": [4.2, 5.8], "rb": [0.42, 0.68], "boughs": 7,
			"leaf": [0x8ca24e, 0x9eb45a, 0x7a9042, 0xb2bc5c], "bark": [0x9e9484, 0xaea494, 0x8e8476],
			"card": "card.poplar.euphrates", "bset": "bark.poplar.euphrates",
			"lean": [34, 50], "bole": 2.1, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.28, "puff": 1,
			"browse_y": 4.35, "lum": 1.16,
		},
		"gallery_willow": {
			"name": "Gallery willow", "habit": "weep", "H": [7.6, 10.2], "R": [3.6, 5.0], "rb": [0.32, 0.52], "boughs": 6,
			"leaf": [0x96ae5e, 0xa8be6c, 0x849c52], "bark": [0x6e5e4e, 0x605244, 0x7c6a58],
			"card": "card.weeper", "bset": "bark.bark_willow_02", "hang": true,
			"lean": [38, 54], "bole": 1.9, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.25,
			"strands": [3, 4, 0.25, 1.30, 0.52], "browse_y": 4.35, "lum": 1.18,
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "lb." + key + ("" if stg == "mature" else ("@" + stg)), key)
