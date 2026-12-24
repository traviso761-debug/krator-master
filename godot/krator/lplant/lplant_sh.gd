extends RefCounted
## KLPLANT presets for Shrouded Hills (`sh.*`), behind `KRATOR_LPLANT_SH` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 6 cloud-forest host tree and woody shrub species from `godot/shroudhills/sh_flora_and_epiphytes.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/shroudhills/sh_flora_and_epiphytes.gd`):
##   - Palms, pandans, root-bridges, orchids, lichens, drum-galls, sky-ponds, ferns & lithophytes:
##     `shroudnikau`, `coconut`, `covepandan`, `shroud_rata_bridge`, `crimsonorchid`, `shroudlichen`,
##     `shroud_sister_cups`, `shroud_drum_gall`, `kiekievine`, `shroud_tree_fern`, `ravineblechnum`,
##     `giantleaf`, `shroud_cloak_bromeliad`, `saffroncloak`, `torcushion`, `torbutterwort`, `shroud_dew_strand`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"shroud_kohekohe": {
			"name": "Shroud kohekohe", "habit": "spread",
			"H": [12.8, 16.5], "R": [5.8, 8.4], "rb": [0.42, 0.66], "boughs": 6,
			"leaf": [0x2e642d, 0x3e7e3b, 0x224c22], "bark": [0x705e4a, 0x806c56, 0x5c4d3c], "btile": 1.9,
			"card": "card.broadleaf", "bset": "bark.mossy",
			"lean": [40, 58], "bole": 4.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.20,
			"bottle": [1.58, 1.30, 1.12, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"shroud_amber_kauri": {
			"name": "Shroud amber kauri", "habit": "spread",
			"H": [15.8, 20.2], "R": [6.0, 8.8], "rb": [0.54, 0.84], "boughs": 6,
			"leaf": [0x2c603c, 0x3c7a4e, 0x224a2f], "bark": [0x8c5e42, 0xa06e4f, 0x764e36], "btile": 2.1,
			"card": "card.spruce", "bset": "bark.cedar.red",
			"lean": [40, 56], "bole": 5.8, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.42, "puff": 1, "lum": 1.20,
			"bottle": [1.26, 1.14, 1.05, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"amberpodocarp": {
			"name": "Amber podocarp", "habit": "cone", "n": 14,
			"H": [11.8, 15.2], "R": [3.8, 5.6], "rb": [0.40, 0.62],
			"leaf": [0x2b5c3a, 0x3a744a, 0x21472d], "bark": [0x7a5c44, 0x8e6c50, 0x644b37], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.amber",
			"lean": [62, 78], "lmax": 0.18, "cp": 0.72, "droop": -0.05, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"shroud_myrtle_smudge": {
			"name": "Smudge myrtle", "habit": "spread",
			"H": [1.6, 2.4], "R": [1.1, 1.7], "rb": [0.08, 0.14], "boughs": 5,
			"leaf": [0x4c7c58, 0x649670, 0x3c6246], "bark": [0x6e5e4e, 0x7e6c5a, 0x5b4e41], "btile": 1.2,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [36, 54], "bole": 0.48, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.36, "puff": 1, "lum": 1.22,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"covehibiscus": {
			"name": "Cove hibiscus", "habit": "spread",
			"H": [1.6, 2.4], "R": [1.1, 1.7], "rb": [0.08, 0.14], "boughs": 5,
			"leaf": [0xc8a82e, 0xe0be3a, 0x988224], "bark": [0x6a5b4a, 0x7a6956, 0x584b3d], "btile": 1.2,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [36, 54], "bole": 0.48, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.38, "puff": 1, "lum": 1.26,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"canopyberry": {
			"name": "Canopy berry", "habit": "spread",
			"H": [1.0, 1.6], "R": [0.8, 1.3], "rb": [0.06, 0.11], "boughs": 4,
			"leaf": [0xa83834, 0xc84642, 0x3c682c], "bark": [0x665646, 0x766452, 0x544739], "btile": 1.1,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [38, 56], "bole": 0.32, "forks": 2, "twigs": 2, "droop": -0.01, "lk": 1.38, "puff": 1, "lum": 1.26,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "sh." + key + ("" if stg == "mature" else ("@" + stg)), key)
