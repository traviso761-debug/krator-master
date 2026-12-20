extends RefCounted
## KLPLANT presets for the SE Basin Trio (`loom-chasms`, `siphon-pits`, `slabfields`) (`tb.*`), behind
## `KRATOR_LPLANT_TB` / `KRATOR_LPLANT_SURVEY`.
##
## NOT PORTED (kept on `godot/tectonic_basin/tb_flora.gd`):
##   - All 9 endemic xeno organs: `woolly_siphon`, `cable_anchor_rosette`, `cable_epiphyte_cluster`, `slot_shade_drape`,
##     `brine_stromatolite`, `fumarole_broodcone`, `wax_cistern_bellows`, `frost_wax_wirebush`, `slab_sturzstrom_xeno`.
##   - All 4 herbaceous Yuni crops: `yuni_crop_grain`, `yuni_crop_flax_woad`, `yuni_crop_saffron_yam`, `yuni_crop_helix_bean`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"yuni_homestead_tree": {
			"name": "Yuni homestead orchard tree", "habit": "spread", "H": [5.6, 8.2], "R": [3.4, 5.0], "rb": [0.24, 0.40], "boughs": 6,
			"leaf": [0x9ab04c, 0xb8a446, 0xc89844, 0x869e44], "bark": [0xc8c0b2, 0xd6cec0, 0xb8b0a2],
			"card": "card.apricot.whorl", "bset": "bark.poplar.euphrates",
			"lean": [38, 56], "bole": 1.45, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "puff": 1, "lum": 1.24,
			"fruit": {
				"form": "drupe", "where": "under_crown", "count": [14, 20], "drupes": 2, "length": 0.092, "radius": 0.044,
				"stalk_len": 0.065, "bloom": 0.36, "gloss": 0.48, "ripen_amount": 0.72, "min_sep": 0.36,
				"colours": [0xe89838, 0xf2b048, 0xd87c2c], "catalog": "generic_fruit_cherry",
			},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "tb." + key + ("" if stg == "mature" else ("@" + stg)), key)
