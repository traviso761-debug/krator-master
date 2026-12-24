extends RefCounted
## KLPLANT presets for Dam Basins (`db.*`), behind `KRATOR_LPLANT_DB` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 4 woody species (`hypertree_buttress`, `strand_tamarisk`, `saxaul`, `poplar`) from
## `godot/dambasins/db_wrecks_and_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/dambasins/db_wrecks_and_flora.gd`):
##   - Vines, ferns, epiphytes, mustards, thistles, reeds & grasses.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"hypertree_buttress": {
			"name": "Dam-basin hypertree", "habit": "spread",
			"buttress_roots": [7, 0.32, 2.2, 0.44],
			"aerial_roots": [7, 11, 0.34, 0.44, 0.08],
			"H": [13.5, 17.5], "R": [5.8, 8.4], "rb": [0.48, 0.74], "boughs": 7, "leader": true,
			"leaf": [0x24622a, 0x347c3a, 0x1b4b20], "bark": [0x705c4a, 0x806a56, 0x5c4b3c], "btile": 2.0,
			"card": "card.mahogany", "bset": "bark.kapok",
			"lean": [40, 58], "bole": 5.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.48, "puff": 1, "lum": 1.20,
			"bottle": [1.34, 1.18, 1.06, 1.0],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"strand_tamarisk": {
			"name": "Strand tamarisk", "habit": "spread",
			"H": [3.0, 4.4], "R": [2.0, 3.0], "rb": [0.15, 0.24], "boughs": 5, "leader": true,
			"leaf": [0xb87e84, 0xd4969c, 0x6c8056], "bark": [0x725848, 0x826654, 0x5e493b], "btile": 1.4,
			"card": "card.tamarisk", "bset": "bark.mesquite",
			"lean": [36, 54], "bole": 1.0, "forks": 2, "twigs": 2, "droop": -0.03, "lk": 1.48, "lum": 1.24,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"saxaul": {
			"name": "Basin saxaul", "habit": "spread",
			"H": [3.0, 4.4], "R": [2.0, 2.9], "rb": [0.15, 0.24], "boughs": 5, "leader": true,
			"leaf": [0x5e7242, 0x728852, 0x4b5c34], "bark": [0x766856, 0x867662, 0x625648], "btile": 1.4,
			"card": "card.tamarisk", "bset": "bark.saxaul",
			"lean": [38, 56], "bole": 0.95, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.46, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"poplar": {
			"name": "Basin poplar", "habit": "cone", "n": 13,
			"H": [6.8, 8.8], "R": [1.8, 2.8], "rb": [0.24, 0.38],
			"leaf": [0x728a3e, 0x8aa44c, 0x5a6e30], "bark": [0x827664, 0x948672, 0x6e6454], "btile": 1.7,
			"card": "card.poplar.euphrates", "bset": "bark.poplar.euphrates",
			"lean": [28, 44], "lmax": 0.15, "cp": 0.78, "droop": -0.01, "lk": 1.38, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "db." + key + ("" if stg == "mature" else ("@" + stg)), key)
