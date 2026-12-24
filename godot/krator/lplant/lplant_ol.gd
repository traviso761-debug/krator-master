extends RefCounted
## KLPLANT presets for Outlands Region (`ol.*`), behind `KRATOR_LPLANT_OL` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 3 woody tree species (`willow`, `gate_larch`, `gate_silk`) from
## `godot/outlands_region/ol_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/outlands_region/ol_flora.gd`):
##   - Alien fungal/crust/brine/ice/sac forms & palms (`veilcap`, `fogpelt`, `lantern`, `pleatcol`,
##     `deckcap`, `curtain`, `capshrub`, `combmast`, `greenfan`, `drums`, `tqshelf`, `lacecrust`,
##     `ribbon`, `bellpool`, `stilt`, `rosette`, `gallstack`, `podtower`, `broodpad`, `needlefur`,
##     `greycush`, `sacbrush`, `ember`, `brinefilm`, `glasstube`, `saltfan`, `mirepad`, `pipereed`,
##     `glowbell`, `icecrust`, `frostpuff`, `pebblemat`, `logcrust`, `bonebloom`, `glowtubes`, `palm`, `fieldweed`).

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"willow": {
			"name": "Outlands willow", "habit": "weep", "strands": [2, 3, 0.9, 1.2, 0.42],
			"H": [6.4, 8.6], "R": [3.4, 5.0], "rb": [0.24, 0.38], "boughs": 6,
			"leaf": [0x386e3c, 0x4a864e, 0x2a542d], "bark": [0x6e6254, 0x7e7060, 0x5c5246], "btile": 1.7,
			"card": "card.willow.woolly", "bset": "bark.bark_willow_02",
			"lean": [34, 52], "bole": 2.0, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"gate_larch": {
			"name": "Outland-gate larch", "habit": "cone", "n": 13,
			"H": [8.4, 10.8], "R": [2.8, 4.0], "rb": [0.26, 0.40],
			"leaf": [0x788e46, 0x92a856, 0x5c6e34], "bark": [0x745844, 0x866650, 0x604938], "btile": 1.8,
			"card": "card.larch", "bset": "bark.larch",
			"lean": [60, 76], "lmax": 0.17, "cp": 0.72, "droop": -0.04, "lk": 1.38, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"gate_silk": {
			"name": "Silkhead gallery broadleaf", "habit": "spread",
			"H": [9.0, 11.6], "R": [4.4, 6.4], "rb": [0.34, 0.52], "boughs": 6, "leader": true,
			"leaf": [0x3c763e, 0x508e52, 0x2e5c30], "bark": [0x787066, 0x888076, 0x645e55], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [38, 56], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ol." + key + ("" if stg == "mature" else ("@" + stg)), key)
