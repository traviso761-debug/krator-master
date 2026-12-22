extends RefCounted
## KLPLANT presets for North Semi-Arid (`ns.*`), behind `KRATOR_LPLANT_NS` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 12 woody conifer, barchan saxaul, poplar, and feral orchard tree species from
## `godot/nsemiarid/ns_flora_and_steppe.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/nsemiarid/ns_flora_and_steppe.gd`):
##   - Walking/travelling steppe signatures & succulents: `frill`, `trumpet`, `lantern`, `strider`,
##     `mace`, `bead`, `sail`, `star`, `censer`, `horn`, `egg`, `furler`, `hitcher`, `stepcone`,
##     `window`, `finger`, `tumbler`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"drypine": {
			"name": "Dry pine", "habit": "cone", "n": 11,
			"H": [7.2, 9.4], "R": [2.4, 3.6], "rb": [0.24, 0.38],
			"leaf": [0x2e5232, 0x3c6842, 0x234026], "bark": [0x78543c, 0x8a6246, 0x644632], "btile": 1.8,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [62, 78], "lmax": 0.18, "cp": 0.64, "droop": -0.03, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"dryfir": {
			"name": "Dry fir", "habit": "cone", "n": 12,
			"H": [7.2, 9.4], "R": [2.2, 3.4], "rb": [0.24, 0.38],
			"leaf": [0x284e30, 0x366440, 0x1e3c24], "bark": [0x685444, 0x786250, 0x564538], "btile": 1.8,
			"card": "card.spruce", "bset": "bark.spruce",
			"lean": [64, 80], "lmax": 0.16, "cp": 0.72, "droop": -0.04, "lk": 1.30, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"juniper": {
			"name": "Steppe juniper", "habit": "spread",
			"H": [4.2, 5.6], "R": [2.4, 3.6], "rb": [0.22, 0.34], "boughs": 5, "leader": true,
			"leaf": [0x325636, 0x426e46, 0x264429], "bark": [0x6e5c4a, 0x7e6a56, 0x5c4d3e], "btile": 1.6,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [40, 58], "bole": 1.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.38, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"pinyon": {
			"name": "Steppe pinyon", "habit": "spread",
			"H": [4.2, 5.6], "R": [2.6, 3.8], "rb": [0.22, 0.34], "boughs": 5, "leader": true,
			"leaf": [0x305832, 0x406e40, 0x244426], "bark": [0x745842, 0x86664e, 0x604937], "btile": 1.6,
			"card": "card.pine.b", "bset": "bark.ponderosa",
			"lean": [42, 60], "bole": 1.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.36, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"bristlecone": {
			"name": "High-steppe bristlecone", "habit": "krumm",
			"krumm_yaw": -90.0, "krumm_trunk_tilt": [22, 34], "krumm_banner": true,
			"tropism": Vector3(0.84, 0.50, 0.08).normalized(), "tropism_e": 0.13,
			"H": [4.2, 5.6], "R": [2.4, 3.6], "rb": [0.24, 0.38], "boughs": 5,
			"leaf": [0x325836, 0x427046, 0x264429], "bark": [0x826e58, 0x947e66, 0x6d5c4a], "btile": 1.6,
			"card": "card.krummholz", "bset": "bark.wrung",
			"lean": [32, 48], "bole": 1.6, "forks": 3, "twigs": 2, "lk": 1.46, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"saxaul": {
			"name": "Barchan saxaul", "habit": "spread",
			"H": [2.6, 3.8], "R": [1.8, 2.7], "rb": [0.14, 0.22], "boughs": 6, "leader": true,
			"leaf": [0x5a6e44, 0x6e8454, 0x485836], "bark": [0x7a6c5a, 0x8a7b68, 0x665a4b], "btile": 1.3,
			"card": "card.tamarisk", "bset": "bark.saxaul",
			"lean": [32, 50], "bole": 0.85, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.46, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"apple": {
			"name": "Feral apple", "habit": "spread",
			"H": [4.8, 6.4], "R": [2.8, 4.2], "rb": [0.22, 0.34], "boughs": 6, "leader": true,
			"leaf": [0x4c7432, 0x608e40, 0x3b5c26], "bark": [0x6e5a48, 0x7e6854, 0x5c4b3c], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.smooth",
			"lean": [38, 56], "bole": 1.5, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"walnut": {
			"name": "Feral walnut", "habit": "spread",
			"H": [4.8, 6.4], "R": [3.0, 4.4], "rb": [0.24, 0.36], "boughs": 6, "leader": true,
			"leaf": [0x446c2e, 0x58863c, 0x345423], "bark": [0x685a4c, 0x786858, 0x564b3f], "btile": 1.6,
			"card": "card.broadleaf", "bset": "bark.ironbark",
			"lean": [40, 58], "bole": 1.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"apricot": {
			"name": "Feral apricot", "habit": "spread",
			"H": [4.8, 6.4], "R": [2.8, 4.2], "rb": [0.22, 0.34], "boughs": 6, "leader": true,
			"leaf": [0xb88030, 0xd4963a, 0x946624], "bark": [0x6c5848, 0x7d6654, 0x59493b], "btile": 1.6,
			"card": "card.broadleaf.dry", "bset": "bark.cherry",
			"lean": [38, 56], "bole": 1.5, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.42, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"pistachio": {
			"name": "Feral pistachio", "habit": "spread",
			"H": [4.8, 6.4], "R": [2.8, 4.2], "rb": [0.22, 0.34], "boughs": 6, "leader": true,
			"leaf": [0x507638, 0x649048, 0x3e5e2b], "bark": [0x766452, 0x86725e, 0x625344], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.mesquite",
			"lean": [40, 58], "bole": 1.5, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.40, "puff": 1, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"pomegranate": {
			"name": "Feral pomegranate", "habit": "spread",
			"H": [4.8, 6.4], "R": [2.6, 3.8], "rb": [0.20, 0.32], "boughs": 6, "leader": true,
			"leaf": [0x9a442e, 0xb85438, 0x7a3424], "bark": [0x6e5c4c, 0x7e6a58, 0x5b4c3f], "btile": 1.5,
			"card": "card.broadleaf.cloud", "bset": "bark.madrone",
			"lean": [36, 54], "bole": 1.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.42, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"poplar": {
			"name": "Steppe poplar", "habit": "cone", "n": 14,
			"H": [8.4, 10.6], "R": [1.8, 2.8], "rb": [0.26, 0.42],
			"leaf": [0xc29e2a, 0xdcb634, 0x9c7e20], "bark": [0x827664, 0x948672, 0x6e6454], "btile": 1.8,
			"card": "card.poplar.euphrates", "bset": "bark.poplar.euphrates",
			"lean": [26, 42], "lmax": 0.14, "cp": 0.78, "droop": -0.01, "lk": 1.38, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "ns." + key + ("" if stg == "mature" else ("@" + stg)), key)
