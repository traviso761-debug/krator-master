extends RefCounted
## KLPLANT presets for Savannah Rim (`sr.*`), behind `KRATOR_LPLANT_SAVANNAH` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 9 branching 5-stage tree species from `godot/savannah_rim/sr_flora_and_landforms.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
## Note: `combtree_beehives` preserves host surface 2 (golden D-shaped giant-bee wax combs) on
## `juvenile`..`veteran` via `keep_extra_surfaces` with `min_stage: 2`.
##
## NOT PORTED (kept on `godot/savannah_rim/sr_flora_and_landforms.gd`):
##   - Caudex roses, palms, unbranched lycopsids, grass-trees & floor clusters:
##     `kopje_rainrose`, `borassus_fanpalm`, `firescale_sigillaria`, `emberspike_giantlean`,
##     `stub_lycopsid_colony`, and `floor_*` swards.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"rustmiombo": {
			"name": "Rust miombo", "habit": "spread",
			"H": [14.5, 18.5], "R": [6.5, 9.8], "rb": [0.42, 0.64], "boughs": 6,
			"leaf": [0xb0502a], "untinted_leaf": true, "leaf_lift": 1.15,
			"bark": [0x74665c, 0x645850, 0x84766a], "btile": 1.8,
			"card": "card.leaf.miombo", "leaf_cells": 1, "bset": "bark.ragbark",
			"lean": [46, 64], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.38, "flat": true, "lum": 1.12,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"incense_boswellia": {
			"name": "Incense boswellia", "habit": "spread", "s_bole": true,
			"H": [7.8, 10.6], "R": [3.6, 5.6], "rb": [0.28, 0.44], "boughs": 5,
			"leaf": [0x647e42, 0x74904e, 0x546e36], "bark": [0xd0be9e, 0xdccaac, 0xc0ae90], "btile": 1.6,
			"card": "card.acacia", "bset": "bark.paperbark",
			"lean": [40, 58], "bole": 2.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"raindragon_candelabra": {
			"name": "Rain-dragon candelabra", "habit": "dragon",
			"dome_cap": {"frac": 0.44, "rise": 0.14, "rim_frac": 0.16},
			"H": [15.0, 19.5], "R": [5.8, 8.6], "rb": [0.55, 0.82], "boughs": 5, "forks": 5,
			"leaf": [0x3c6a42, 0x4c7c50, 0x2e5834], "bark": [0x9a8c7a, 0xaa9c88, 0x8a7c6c], "btile": 1.8,
			"card": "card.blade.pyre", "bset": "bark.dragon",
			"lean": [34, 44], "bole": 3.6, "lk": 1.36, "lum": 1.14,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
		"cloudavocado_leanfern": {
			"name": "Cloud avocado (ENE-lean)", "habit": "spread",
			"H": [20.0, 25.5], "R": [7.5, 11.2], "rb": [0.55, 0.85], "boughs": 6,
			"lean_yaw": -66.0, "trunk_lean": 12.0,
			"tropism": Vector3(0.75, 0.56, -0.34).normalized(), "tropism_e": 0.12,
			"leaf": [0x326234, 0x427442, 0x265228], "bark": [0x88847c, 0x78746c, 0x96928a], "btile": 2.0,
			"card": "card.broadleaf.cloud", "bset": "bark.tualang",
			"lean": [34, 54], "bole": 4.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.36, "lum": 1.16,
			"beards": [7, 11, 0.40, 1.05, 0.24],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"umbrella_thorn": {
			"name": "Umbrella thorn", "habit": "spread",
			"H": [11.2, 14.8], "R": [6.4, 9.6], "rb": [0.34, 0.54], "boughs": 6,
			"leaf": [0x5a7a38, 0x6a8a44, 0x4a682e], "bark": [0x6e6054, 0x7e6e60, 0x5e5248], "btile": 1.8,
			"card": "card.acacia", "bset": "bark.ragbark",
			"lean": [52, 68], "bole": 3.4, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.38, "flat": true, "pads": true, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"combtree_beehives": {
			"name": "Comb tree (tualang)", "habit": "spread",
			"H": [24.0, 27.5], "R": [8.5, 12.2], "rb": [0.62, 0.95], "boughs": 6,
			"leaf": [0x366634, 0x467842, 0x2a5428], "bark": [0x88847c, 0x78746c, 0x96928a], "btile": 2.0,
			"card": "card.broadleaf.cloud", "bset": "bark.tualang",
			"lean": [46, 64], "bole": 6.8, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.38, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"bonegiant_widowhair": {
			"name": "Bone-giant widow's-hair", "habit": "spread", "bare_crown": true, "jin": true,
			"H": [36.0, 44.0], "R": [11.0, 15.5], "rb": [1.15, 1.75], "boughs": 5,
			"leaf": [0x9aa09a, 0xa8aea8, 0x8a908a], "bark": [0xe0dcd4, 0xebe6de, 0xd4d0c8],
			"bark_tint_lin": Color(0.88, 0.86, 0.82), "btile": 2.2,
			"card": "card.beard", "leaf_cells": 1, "bset": "bark.ghostwood",
			"lean": [36, 56], "bole": 6.2, "forks": 2, "twigs": 1, "droop": -0.03, "lk": 1.25, "pale": true, "lum": 1.08,
			"beards": [4, 7, 0.55, 0.95, 0.24],
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.14},
		},
		"bloodwood_gallery": {
			"name": "Bloodwood gallery tree", "habit": "spread",
			"H": [18.5, 23.5], "R": [6.8, 10.2], "rb": [0.48, 0.76], "boughs": 6,
			"leaf": [0x426c34, 0x527e42, 0x345a28], "bark": [0x6e3028, 0x7e3a30, 0x5c2620], "btile": 2.0,
			"card": "card.heartleaf", "leaf_cells": 1, "leaf_uv_mode": 1, "bset": "bark.bloodwood",
			"lean": [36, 54], "bole": 3.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.36, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"umbrella_shelf_absav": {
			"name": "Umbrella shelf-tree", "habit": "cone", "n": 9, "pads": true,
			"H": [13.2, 17.2], "R": [4.8, 7.2], "rb": [0.34, 0.54],
			"leaf": [0x526e36, 0x628042, 0x425c2c], "bark": [0x463a32, 0x54463c, 0x382e28], "btile": 1.8,
			"card": "card.umbrella.plate", "leaf_cells": 1, "bset": "bark.cork",
			"lean": [78, 88], "lmax": 0.34, "cp": 0.55, "droop": 0.0, "lk": 1.34, "lum": 1.14,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "sr." + key + ("" if stg == "mature" else ("@" + stg)), key)
