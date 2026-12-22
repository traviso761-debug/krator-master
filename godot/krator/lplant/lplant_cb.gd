extends RefCounted
## KLPLANT presets for Clivobredos (`cb.*`), behind `KRATOR_LPLANT_CB` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers the 2 woody branching trees (`spiral_coilbark`, `hyperjungle_ironbark`) from
## `godot/clivobredos/cb_lung_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
##
## NOT PORTED (kept on `godot/clivobredos/cb_lung_flora.gd`):
##   - All 17 cliff-lung breath-meadow, intake-bell, inner-bore & crust organs:
##     `fallout`, `dewcoil`, `rimecap`, `sporesail`, `warmcup`, `frostlip`, `sporerim`,
##     `holdclaw`, `mistfunnel`, `sumpfilter`, `coldcup`, `etchskirt`, `ribwalk`, `ventvalve`,
##     `gutterskin`, `huskmoss`, `borepleat`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"spiral_coilbark": {
			"name": "Spiral coilbark", "habit": "helix", "chirality": 1.0, "turns": 1.35, "coil_tilt": 18.0, "n": 10,
			"H": [5.4, 7.2], "R": [2.2, 3.4], "rb": [0.24, 0.38],
			"leaf": [0x2a662c, 0x3b803c, 0x1e4d20], "bark": [0x6c5a4a, 0x7c6856, 0x594a3d], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.wrung",
			"lk": 1.44, "lum": 1.20,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"hyperjungle_ironbark": {
			"name": "Clivobredos ironbark", "habit": "spread",
			"aerial_roots": [7, 10, 0.32, 0.42],
			"H": [9.4, 12.2], "R": [4.6, 6.8], "rb": [0.42, 0.64], "boughs": 6, "leader": true,
			"leaf": [0x225a24, 0x307232, 0x1a441c], "bark": [0x5e5044, 0x6e5e50, 0x4d4238], "btile": 1.9,
			"card": "card.ironbark", "bset": "bark.ironbark",
			"lean": [40, 58], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.44, "puff": 1, "lum": 1.18,
			"bottle": [1.32, 1.16, 1.06, 1.0],
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S: Dictionary = KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "cb." + key + ("" if stg == "mature" else ("@" + stg)), key)
