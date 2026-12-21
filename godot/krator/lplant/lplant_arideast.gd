extends RefCounted
## KLPLANT presets for SE Desert (`bowl-sedesert`) and E Badlands (`ebadlands`) (`ae.*`), behind `KRATOR_LPLANT_ARIDEAST` / `KRATOR_LPLANT_SURVEY`.
## Covers 8 woody 5-stage species from `godot/arid_east/ae_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
## Note: `bowl_nebkha_tamarisk` keeps its original wind-rippled `nebkha_sand` dune mound surface via `keep_extra_surfaces`.
##
## NOT PORTED (kept on `godot/arid_east/ae_flora.gd`):
##   - Cacti, succulents, ferns, cushions & wildflowers: `sedesert_cardon_candelabra`, `sedesert_boojum_ocotillo`,
##     `sedesert_welwitschia`, `bowl_brinelamp`, `ebad_cholla_yucca`, `ebad_sage_rabbitbrush`,
##     `ebad_maidenhair_hanging_garden`, `ebad_fireweed_lupine`, `ebad_alpine_cushion`.
##   - All `eastabyss` Carboniferous lycopods, seal-trees, horsetails, palms, and alien savannas.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"sedesert_cottonwood_acacia": {
			"name": "Cottonwood acacia", "habit": "spread", "H": [7.8, 10.8], "R": [4.6, 6.6], "rb": [0.36, 0.56], "boughs": 6,
			"leaf": [0x96ad4c, 0xaac058, 0x829842], "bark": [0x6e5c4a, 0x605040, 0x7c6a56],
			"card": "card.acacia", "bset": "bark.mesquite",
			"lean": [42, 60], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.25, "flat": true, "lum": 1.22,
		},
		"mantis_aerial_fig": {
			"name": "Mantis aerial fig", "habit": "spread", "H": [16.5, 21.5], "R": [8.0, 11.2], "rb": [0.92, 1.32], "boughs": 7,
			"leaf": [0x4c7c3e, 0x5c8e4c, 0x3e6a32], "bark": [0x9c8874, 0xaa9682],
			"card": "card.fig", "bset": "bark.strangler",
			"lean": [36, 52], "bole": 5.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.22,
			"beards": [10, 14, 0.25, 1.80, 0.50],
		},
		"bowl_nebkha_tamarisk": {
			"name": "Nebkha tamarisk", "habit": "stems", "stems": 5, "H": [2.8, 4.0], "R": [2.1, 3.1], "rb": [0.10, 0.17], "boughs": 5,
			"leaf": [0xb48c92, 0x8fa47c, 0xc49ca2], "bark": [0x766454, 0x685648, 0x847260],
			"card": "card.tamarisk", "bset": "bark.saxaul",
			"lean": [20, 38], "bole": 0.45, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.32, "pale": true, "lum": 1.32,
		},
		"ebad_twisted_juniper": {
			"name": "Twisted juniper", "habit": "spread", "s_bole": true, "jin": true,
			"H": [4.2, 6.4], "R": [2.8, 4.2], "rb": [0.28, 0.46], "boughs": 5,
			"leaf": [0x305028, 0x3c6032, 0x264220], "leaf_tint_lin": Color(0.28, 0.44, 0.11),
			"bark": [0xa86848, 0xb87654, 0x945a3e], "btile": 1.6,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [44, 66], "bole": 1.35, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.25, "pads": true,
			"leaf_roughness": 0.95,
			"shader_over": {
				"leaf_specular": 0.12,
				"scattering_exposure": 1.15,
				"edge_scattering_power": 0.72,
				"edge_scattering_minimum_power": 0.18,
				"back_scattering_power": 0.18,
			},
		},
		"ebad_pinyon_pine": {
			"name": "Pinyon pine", "habit": "cone", "H": [5.4, 7.8], "R": [2.6, 3.8], "rb": [0.24, 0.38],
			"leaf": [0x4a7242, 0x58824e, 0x3e6238], "bark": [0x6e5648, 0x604a3e, 0x7c6252],
			"card": "card.pine", "bset": "bark.pine.scale",
			"lean": [58, 76], "lmax": 0.24, "cp": 0.76, "n": 13, "droop": -0.03, "lk": 1.32, "lum": 1.22,
		},
		"ebad_canyon_maple_cottonwood": {
			"name": "Canyon maple-cottonwood", "habit": "spread", "H": [9.2, 12.8], "R": [4.6, 6.6], "rb": [0.38, 0.60], "boughs": 6,
			"leaf": [0xd46838, 0xe28c42, 0x9ab04a, 0xc85c34], "bark": [0x827464, 0x746656, 0x908272],
			"card": "card.samara.maple", "bset": "bark.poplar.euphrates",
			"lean": [34, 52], "bole": 1.8, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.32, "puff": 1, "lum": 1.24,
		},
		"ebad_ponderosa_aspen": {
			"name": "Ponderosa pine", "habit": "cone", "H": [14.5, 20.5], "R": [3.4, 4.8], "rb": [0.42, 0.66],
			"leaf": [0x467042, 0x54804e, 0x3a6038], "bark": [0xc47644, 0xd48450, 0xb0683a],
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [68, 82], "lmax": 0.20, "cp": 0.72, "n": 18, "droop": -0.04, "lk": 1.32, "lum": 1.22,
		},
		"ebad_bristlecone_krummholz": {
			"name": "Bristlecone krummholz", "habit": "spread", "s_bole": true, "jin": true,
			"H": [3.2, 5.0], "R": [2.6, 4.0], "rb": [0.44, 0.70], "boughs": 5,
			"leaf": [0x466c48, 0x547c56, 0x3a5c3c], "bark": [0xc8884c, 0xd89858, 0xb47840],
			"card": "card.krummholz", "bset": "bark.amber",
			"lean": [52, 74], "bole": 1.2, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.22, "pads": true, "lum": 1.25,
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ae." + key + ("" if stg == "mature" else ("@" + stg)), key)
