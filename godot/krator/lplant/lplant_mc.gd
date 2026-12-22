extends RefCounted
## KLPLANT presets for Matron's Coast (`mc.*`), behind `KRATOR_LPLANT_MC` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 6 cathedral canopy & cloudslope woody species from `godot/matronscoast/mc_flora_and_landforms.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
## Lowland mature/veteran trees (`nacretree`, `shroud_kohekohe`, `shroud_amber_kauri`, `chalkfig`, `saltmyrtle`)
## enforce `browse_y: 2.6` to clear the 2.20 m radula browse-line; `cloudpodocarp` stays unbrowsed.
##
## Host extra surfaces preserved via `swap_nested_stage_meshes` (`min_stage: 2, surface: 2`):
##   - `nacretree`: cauliflorous pearl-plum trunk cords
##   - `shroud_amber_kauri`: weeping amber resin stalactites
##
## NOT PORTED (kept on `godot/matronscoast/mc_flora_and_landforms.gd`):
##   - Thorns, tree-ferns, ferns, orchids, mosses, algae, kelp stubs & crusts:
##     `radulathorn`, `opalthorn_briar`, `misttreefern`, `bitterfern`, `conchorchid`, `shellginger`,
##     `slimecup`, `mucusmoss`, `shellreed`, `tufalily`, `velvetkelp_stub`, `stormwrack`, `wineweed`,
##     `spraycoral`, `wracksamphire`, `shroud_sister_cups`, `nacrebracket`, `scrapelichen`, `murexwort`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"nacretree": {
			"name": "Nacre tree", "habit": "spread", "browse_y": 2.6, "dome_fill": true, "leader": true,
			"horizontal_tufts": {"spokes": 7, "reach": 0.46, "scale": 1.16},
			"strands": [2, 3, 0.45, 0.95, 0.42],
			"H": [9.8, 12.8], "R": [4.6, 6.8], "rb": [0.38, 0.58], "boughs": 7,
			"leaf": [0x5ea88c, 0x82ccb0, 0x42846c], "pale": true,
			"leaf_irid": Color(1.42, 1.62, 1.55, 0.55),
			"bark": [0xc2bcb4, 0xd8d2ca, 0xaaa49c],
			"bark_tint_lin": Color(0.94, 0.92, 0.96),
			"trunk_irid": Color(1.55, 1.38, 1.72, 0.72), "btile": 1.8,
			"card": "card.osmanthus", "bset": "bark.paperbark",
			"lean": [46, 64], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.56, "puff": 2, "lum": 1.28,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.24},
		},
		"shroud_kohekohe": {
			"name": "Shroud kohekohe", "habit": "spread", "browse_y": 2.6,
			"H": [11.8, 15.2], "R": [5.4, 7.8], "rb": [0.42, 0.64], "boughs": 6,
			"leaf": [0x2e642d, 0x3e7e3c, 0x234e22], "bark": [0x766452, 0x887460, 0x625242], "btile": 1.9,
			"card": "card.broadleaf", "bset": "bark.bark_willow_02",
			"lean": [40, 58], "bole": 3.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.20,
			"bottle": [1.55, 1.28, 1.10, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"shroud_amber_kauri": {
			"name": "Shroud amber kauri", "habit": "spread", "browse_y": 2.6,
			"H": [14.5, 18.5], "R": [5.6, 8.2], "rb": [0.52, 0.80], "boughs": 6,
			"leaf": [0x2c603c, 0x3b784e, 0x224a2e], "bark": [0x8c5e42, 0xa06d4e, 0x764e36], "btile": 2.1,
			"card": "card.spruce", "bset": "bark.cedar.red",
			"lean": [40, 56], "bole": 5.2, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.40, "puff": 1, "lum": 1.20,
			"bottle": [1.26, 1.14, 1.05, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"chalkfig": {
			"name": "Chalk fig", "habit": "spread", "browse_y": 2.6,
			"H": [11.8, 15.2], "R": [5.6, 8.2], "rb": [0.42, 0.64], "boughs": 6,
			"leaf": [0x326630, 0x42803e, 0x265025], "bark": [0xb8b4aa, 0xcac6bc, 0xa29e94],
			"bark_tint_lin": Color(0.88, 0.87, 0.84), "btile": 1.8,
			"card": "card.fig", "bset": "bark.paperbark",
			"lean": [42, 60], "bole": 3.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.20,
			"bottle": [1.52, 1.26, 1.10, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"saltmyrtle": {
			"name": "Salt myrtle", "habit": "spread", "browse_y": 2.6,
			"H": [6.4, 8.2], "R": [3.0, 4.4], "rb": [0.22, 0.34], "boughs": 5,
			"leaf": [0x3e6e42, 0x508654, 0x305633], "bark": [0x6e6050, 0x7e6f5d, 0x5b4f42], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [36, 54], "bole": 2.9, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.40, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"cloudpodocarp": {
			"name": "Cloudslope podocarp", "habit": "cone", "n": 13,
			"H": [9.4, 12.2], "R": [3.2, 4.8], "rb": [0.36, 0.56],
			"leaf": [0x2a5a3a, 0x38744c, 0x20452d], "bark": [0x6e5a48, 0x7e6854, 0x5c4b3c], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.juniper",
			"lean": [62, 76], "lmax": 0.18, "cp": 0.72, "droop": -0.05, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "mc." + key + ("" if stg == "mature" else ("@" + stg)), key)
