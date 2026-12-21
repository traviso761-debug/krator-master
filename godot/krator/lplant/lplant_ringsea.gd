extends RefCounted
## KLPLANT presets for Ring Sea, Hyperjungle, Karst, NW/SW Bay, Throne, Ring Isles & Geyser (`rs.*`),
## behind `KRATOR_LPLANT_RINGSEA` / `KRATOR_LPLANT_SURVEY` (OFF by default pending owner ruling).
## Covers 14 branching 5-stage tree & culm species from `godot/ring_sea_hyperjungle/rs_flora.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/ring_sea_hyperjungle/rs_flora.gd`):
##   - Palms, tree ferns, bananas, rosettes, fungi, succulents, silica canes, cushions & xeno caps:
##     `hj_vfolded_palm_fern`, `hj_travellers_fan_banana`, `hj_scarlet_bromeliad`,
##     `hj_nurse_log_glowfungi`, `hj_sky_pitcher_carrion_arum`, `nhj_watcher_handflower`,
##     `nhj_blind_grass_ghostpipe`, `kg_sacred_lotus_rice`, `nw_spinewand_pachypodium`,
##     `sw_giant_captree_parasol`, `sw_weeping_wisp_coral`, `th_pagoda_lacefan_xeno`,
##     `ri_coconut_pandanus`, `gy_still_tree_black_sail`, `gy_opaline_glass_cane`, `gy_puna_yareta_ichu`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"hj_ironbark": {
			"name": "Hyperjungle ironbark", "habit": "spread",
			"H": [29.0, 36.0], "R": [9.5, 14.0], "rb": [1.1, 1.7], "boughs": 6,
			"leaf": [0x1d4d20, 0x265e28, 0x163d1a], "bark": [0x6e3a28, 0x5c3020, 0x7e4632], "btile": 2.0,
			"card": "card.ironbark", "leaf_cells": 1, "bset": "bark.ironbark",
			"lean": [44, 62], "bole": 4.5, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.40, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"hj_ghostwood": {
			"name": "Hyperjungle ghostwood", "habit": "spread",
			"H": [28.0, 35.0], "R": [9.0, 13.5], "rb": [1.0, 1.5], "boughs": 6,
			"leaf": [0x9ec048, 0xb0cc54, 0x8cb03c], "bark": [0xd8d4ca, 0xe4e0d6, 0xc8c4ba],
			"bark_tint_lin": Color(0.86, 0.85, 0.80), "btile": 2.0,
			"card": "card.ghostwood", "leaf_cells": 1, "bset": "bark.ghostwood",
			"lean": [36, 54], "bole": 4.2, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.38, "lum": 1.16,
			"strands": [2, 4, 1.2, 1.2, 0.45],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"hj_prism_gum": {
			"name": "Hyperjungle prism gum", "habit": "spread",
			"H": [30.0, 38.0], "R": [10.0, 14.5], "rb": [1.1, 1.7], "boughs": 6,
			"leaf": [0x3a8848, 0x489a56, 0x2c743c], "leaf_irid": Color(0.55, 1.25, 0.92, 0.30),
			"bark": [0xb88a68], "untinted_bark": true, "bark_lift": 0.92, "bark_con": 1.75, "bark_sat": 2.0, "btile": 1.8,
			"trunk_irid": Color(1.25, 0.90, 1.35, 0.28),
			"card": "card.prismgum", "leaf_cells": 1, "hang": true, "bset": "bark.prismgum",
			"lean": [36, 54], "bole": 4.6, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.42, "puff": 1, "lum": 1.16,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.24},
		},
		"hj_gate_baobab": {
			"name": "Gate baobab", "habit": "spread",
			"H": [23.0, 29.0], "R": [9.5, 13.5], "rb": [1.7, 2.4], "boughs": 6,
			"bottle": [1.35, 1.68, 1.72, 1.36, 0.92],
			"leaf": [0x4e7a2c, 0x5c8a36, 0x406a24], "bark": [0x8c745c, 0x7c6650, 0x9c846a], "btile": 2.0,
			"card": "card.baobab", "leaf_cells": 1, "bset": "bark.baobab",
			"lean": [46, 64], "bole": 4.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.38, "flat": true, "lum": 1.14,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"hj_cathedral_comb_fig": {
			"name": "Cathedral comb-fig", "habit": "spread",
			"H": [31.0, 38.0], "R": [11.5, 16.0], "rb": [1.3, 2.0], "boughs": 7,
			"leaf": [0x245a26, 0x2e6c30, 0x1c4a1e], "bark": [0x8a8278, 0x7a7268, 0x9a9288], "btile": 2.0,
			"card": "card.mahogany", "bset": "bark.strangler",
			"lean": [42, 58], "bole": 5.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.26, "lum": 1.16,
			"aerial_roots": [10, 15, 0.52, 0.44],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"hj_strangler_banyan": {
			"name": "Strangler banyan", "habit": "spread",
			"H": [20.0, 26.0], "R": [9.5, 14.0], "rb": [0.95, 1.45], "boughs": 6,
			"leaf": [0x2c642a, 0x387434, 0x225220], "bark": [0x8a8072, 0x7c7264, 0x988e80], "btile": 2.0,
			"card": "card.fig", "bset": "bark.strangler",
			"lean": [44, 62], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.22, "lum": 1.16,
			"aerial_roots": [9, 14, 0.48, 0.42],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"hj_candelabra_cecropia": {
			"name": "Candelabra cecropia", "habit": "spread",
			"H": [15.5, 20.5], "R": [6.0, 9.0], "rb": [0.45, 0.72], "boughs": 6,
			"leaf": [0x4c7e34, 0x5a8e3e, 0x3e6c2a], "bark": [0x8a7d6c, 0x7c7060], "btile": 1.8,
			"card": "card.baobab", "leaf_cells": 1, "bset": "bark.smooth",
			"lean": [38, 56], "bole": 4.4, "forks": 2, "twigs": 2, "droop": 0.0, "lk": 1.40, "pads": true, "lum": 1.14,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"nhj_bone_giant_widowhair": {
			"name": "Bone-giant widow's-hair", "habit": "spread",
			"H": [24.0, 30.0], "R": [8.0, 12.0], "rb": [0.85, 1.30], "boughs": 6,
			"leaf": [0x98a496, 0xa6b2a4, 0x889486], "bark": [0xd4d0c4, 0xc8c4b8],
			"bark_tint_lin": Color(0.84, 0.82, 0.76), "btile": 2.0,
			"card": "card.beard", "leaf_cells": 1, "bset": "bark.ghostwood",
			"lean": [34, 52], "bole": 4.8, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.24, "lum": 1.10,
			"beards": [4, 7, 0.50, 0.72, 0.24],
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.16},
		},
		"nhj_howl_bamboo": {
			"name": "Howl bamboo", "habit": "culms", "culms": 7, "nodes": 13,
			"H": [18.5, 24.0], "R": [3.2, 5.2], "rb": [0.18, 0.30],
			"leaf": [0x528836, 0x629842, 0x44762c], "bark": [0x669244, 0x76a24e, 0x56803a],
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "btile": 0.65, "lk": 1.18, "lum": 1.14,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"kg_camphor_osmanthus": {
			"name": "Camphor osmanthus", "habit": "spread",
			"H": [14.5, 19.5], "R": [6.5, 10.0], "rb": [0.55, 0.90], "boughs": 6,
			"leaf": [0xc4a438, 0xd4b644, 0xb09030], "bark": [0x766c5c, 0x847a6a], "btile": 1.8,
			"card": "card.osmanthus", "bset": "bark.strangler",
			"lean": [36, 54], "bole": 2.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"th_ranj_spice_tree": {
			"name": "Ranj spice tree", "habit": "spread",
			"H": [16.0, 21.0], "R": [6.5, 9.8], "rb": [0.60, 0.95], "boughs": 6,
			"leaf": [0x2a622a, 0x367234, 0x205222], "bark": [0x8c3a28, 0x9c4632, 0x783020], "btile": 1.8,
			"card": "card.mahogany", "bset": "bark.mahogany",
			"lean": [34, 52], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"th_pink_veil_tree": {
			"name": "Pink veil tree", "habit": "spread",
			"H": [14.0, 18.5], "R": [6.0, 9.2], "rb": [0.50, 0.82], "boughs": 6,
			"leaf": [0xd85c94, 0xe874aa, 0xc24882], "leaf_irid": Color(1.35, 0.45, 1.05, 0.32),
			"bark": [0x7e746a, 0x6e645c, 0x8e847a], "btile": 1.8,
			"card": "card.blossom.cherry", "leaf_cells": 1, "leaf_uv_mode": 1, "bset": "bark.strangler",
			"lean": [40, 58], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.48, "pale": true, "lum": 1.15,
			"strands": [2, 3, 1.0, 1.1, 0.40],
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"ri_breadfruit_clove_coral": {
			"name": "Breadfruit clove coral", "habit": "spread",
			"H": [15.0, 20.0], "R": [6.8, 10.2], "rb": [0.55, 0.90], "boughs": 6,
			"leaf": [0x467c32, 0x568c3e, 0x386a28], "bark": [0x7a4430, 0x8a503a, 0x6a3826], "btile": 1.8,
			"card": "card.baobab", "leaf_cells": 1, "bset": "bark.mahogany",
			"lean": [40, 58], "bole": 3.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.38, "lum": 1.14,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"gy_bobby_sock_lodgepole": {
			"name": "Bobby-sock lodgepole", "habit": "cone", "n": 14,
			"H": [16.5, 22.0], "R": [3.2, 5.2], "rb": [0.38, 0.62],
			"leaf": [0x305832, 0x3c683c, 0x264828], "bark": [0x6e5a48, 0x604e3e, 0x7e6854], "btile": 2.0,
			"trunk_lower_band": Color(3.6, 4.6, 5.4, 4.6), "browse_y": 5.2,
			"card": "card.pine", "bset": "bark.pine.scale",
			"lean": [68, 82], "lmax": 0.16, "cp": 0.72, "droop": -0.04, "lk": 1.24, "lum": 1.14,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "rs." + key + ("" if stg == "mature" else ("@" + stg)), key)
