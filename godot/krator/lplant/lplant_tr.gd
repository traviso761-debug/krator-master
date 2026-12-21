extends RefCounted
## KLPLANT presets for The Tiers (`tr.*`), behind `KRATOR_LPLANT_TR` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 5 horizontally-tiered pagoda/whorl woody species from `godot/tiers/tr_flora_and_landforms.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
## Every species uses `horizontal_tufts` + `flat: true` so tiers stay crisp with zero poking umbrella sticks.
##
## NOT PORTED (kept on `godot/tiers/tr_flora_and_landforms.gd`):
##   - Palms, succulents, shrubs, mosses, lilies, ferns & perennials:
##     `steppalm`, `candelabra`, `ladderreed`, `stepmoss`, `ledgeheath`, `tiersage`, `tiergrass`,
##     `bandlichen`, `stairlily`, `pagodabush`, `stackcushion`, `collaredagave`, `whorlferula`,
##     `miststepfern`, `tufarosette`, `beddinghouseleek`, `saffroniris`, `stepastragalus`,
##     `pagodarhubarb`, `treadbistort`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"shelfoak": {
			"name": "Shelf oak", "habit": "spread",
			"horizontal_tufts": {"spokes": 8, "reach": 0.50, "scale": 1.22},
			"H": [7.8, 10.0], "R": [4.2, 6.2], "rb": [0.34, 0.52], "boughs": 6,
			"leaf": [0x2a5a26, 0x3a7234, 0x20461e], "bark": [0x685240, 0x78604c, 0x564435], "btile": 1.7,
			"card": "card.shelfoak", "bset": "bark.cord.braided",
			"lean": [56, 72], "bole": 2.6, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.46, "flat": true, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"whorlpine": {
			"name": "Whorl pine", "habit": "cone", "n": 9,
			"horizontal_tufts": {"spokes": 8, "reach": 0.52, "scale": 1.20},
			"tropism": Vector3(0.0, 0.96, 0.28).normalized(), "tropism_e": 0.08,
			"H": [9.4, 11.8], "R": [3.8, 5.6], "rb": [0.28, 0.44],
			"leaf": [0x24522a, 0x326a38, 0x1b4020], "bark": [0x76503a, 0x885e44, 0x614230], "btile": 1.8,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [74, 86], "lmax": 0.22, "cp": 0.62, "droop": -0.02, "lk": 1.40, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"pagodacornel": {
			"name": "Pagoda cornel", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.48, "scale": 1.18},
			"H": [5.6, 7.4], "R": [3.4, 5.0], "rb": [0.26, 0.40], "boughs": 6,
			"leaf": [0xd4cfc0, 0xe8e2d2, 0x487434], "bark": [0x6e5a4a, 0x7f6856, 0x5b4a3d], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [58, 74], "bole": 1.9, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.48, "flat": true, "pale": true, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"stepjuniper": {
			"name": "Step juniper", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.46, "scale": 1.14},
			"tropism": Vector3(0.0, 0.94, 0.34).normalized(), "tropism_e": 0.10,
			"H": [3.3, 4.4], "R": [2.2, 3.2], "rb": [0.20, 0.32], "boughs": 5,
			"leaf": [0x26542c, 0x356d3c, 0x1d4022], "bark": [0x6a5646, 0x7a6452, 0x58473a], "btile": 1.4,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [58, 76], "bole": 1.15, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.42, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"terracesumac": {
			"name": "Terrace sumac", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.48, "scale": 1.16},
			"H": [3.6, 4.8], "R": [2.3, 3.4], "rb": [0.20, 0.32], "boughs": 5,
			"leaf": [0x9e3e24, 0xc24c2a, 0x7c301c], "bark": [0x7e4c36, 0x905840, 0x693f2d], "btile": 1.4,
			"card": "card.broadleaf.cloud", "bset": "bark.madrone",
			"lean": [56, 72], "bole": 1.25, "forks": 2, "twigs": 2, "droop": 0.0, "lk": 1.48, "flat": true, "pale": true, "lum": 1.26,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "tr." + key + ("" if stg == "mature" else ("@" + stg)), key)
