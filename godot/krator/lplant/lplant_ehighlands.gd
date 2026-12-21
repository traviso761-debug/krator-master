extends RefCounted
## KLPLANT presets for East Highlands (`eh.*`), behind `KRATOR_LPLANT_EHIGHLANDS` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 6 prototypes (4 branching species including all 3 cold-gradient `eh_combed_fir` morphs) from
## `godot/ehighlands/eh_flora_and_landforms.gd`, all phototropically combed strictly toward local `+X`
## (NE Gas-Giant bearing at placement `yaw = PI / 6.0`).
##
## NOT PORTED (kept on `godot/ehighlands/eh_flora_and_landforms.gd`):
##   - Cushions, monocarpic spikes, daytime-translucent bract towers, cacti, rosettes, fungoids, tree ferns & palms:
##     `eh_poured_cushion`, `eh_woolback`, `eh_thorn_cushion`, `eh_vigil_spike`, `eh_glasstower`,
##     `eh_hoar_cereus`, `eh_paramo_frailejon`, `eh_highland_fungoid`, `eh_cloud_treefern`,
##     `eh_scarp_wax_palm`, `eh_wormwick`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = []


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		"eh_ragbark": {
			"name": "Highland ragbark", "habit": "spread",
			"H": [5.4, 7.2], "R": [2.8, 4.4], "rb": [0.22, 0.36], "boughs": 5,
			"lean_yaw": -90.0, "trunk_lean": 16.0,
			"tropism": Vector3(0.84, 0.54, 0.0).normalized(), "tropism_e": 0.14,
			"leaf": [0x466838, 0x567a44, 0x38582c], "bark": [0x9a4c2c, 0xb05e3a, 0x823e22], "btile": 1.6,
			"card": "card.ragleaf", "bset": "bark.ragbark",
			"lean": [32, 54], "bole": 1.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"eh_combed_laurel": {
			"name": "Combed cloud-laurel", "habit": "spread",
			"H": [12.5, 16.0], "R": [5.2, 7.8], "rb": [0.38, 0.58], "boughs": 6,
			"lean_yaw": -90.0, "trunk_lean": 16.0,
			"tropism": Vector3(0.85, 0.52, 0.0).normalized(), "tropism_e": 0.15,
			"leaf": [0x326434, 0x427842, 0x265228], "bark": [0x5e624c, 0x6e7258, 0x4e5240], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.mossy",
			"lean": [34, 56], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.36, "lum": 1.18,
			"beards": [6, 10, 0.45, 0.90, 0.24],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"eh_combed_beech": {
			"name": "Combed southern beech", "habit": "spread",
			"H": [14.0, 17.8], "R": [5.6, 8.4], "rb": [0.42, 0.64], "boughs": 6,
			"lean_yaw": -90.0, "trunk_lean": 15.0,
			"tropism": Vector3(0.85, 0.52, 0.0).normalized(), "tropism_e": 0.15,
			"leaf": [0x3c682e, 0x4c7c38, 0x305824], "bark": [0x6a6660, 0x7a7670, 0x5a5650], "btile": 1.8,
			"card": "card.beech.southern", "bset": "bark.ironbark",
			"lean": [38, 60], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.34, "flat": true, "lum": 1.16,
			"beards": [6, 10, 0.50, 0.85, 0.22],
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"eh_combed_fir": {
			"name": "Combed montane fir", "habit": "cone", "n": 14,
			"H": [13.2, 16.8], "R": [3.2, 4.8], "rb": [0.34, 0.52],
			"tropism": Vector3(0.45, 0.89, 0.0).normalized(), "tropism_e": 0.08,
			"leaf": [0x244e32, 0x32603e, 0x1c4028], "bark": [0x6e5846, 0x7e6652, 0x5e4a3c], "btile": 1.8,
			"card": "card.bellfir", "bset": "bark.ponderosa",
			"lean": [66, 80], "lmax": 0.18, "cp": 0.72, "droop": -0.05, "lk": 1.24, "lum": 1.14,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
		"eh_combed_fir_flagged": {
			"name": "Wind-flagged treeline fir", "habit": "krumm", "krumm_banner": true,
			"H": [8.6, 11.4], "R": [3.2, 4.8], "rb": [0.28, 0.44], "boughs": 7,
			"krumm_yaw": -90.0, "krumm_trunk_tilt": [12, 18],
			"tropism": Vector3(0.84, 0.54, 0.0).normalized(), "tropism_e": 0.14,
			"leaf": [0x244e32, 0x32603e, 0x1c4028], "bark": [0x6e5846, 0x7e6652, 0x5e4a3c], "btile": 1.8,
			"card": "card.bellfir", "bset": "bark.ponderosa",
			"lean": [18, 44], "bole": 1.8, "forks": 3, "twigs": 1, "lk": 1.24, "lum": 1.14,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
		"eh_combed_fir_krummholz": {
			"name": "Prostrate subalpine fir", "habit": "krumm",
			"H": [1.15, 1.75], "R": [1.8, 2.8], "rb": [0.16, 0.26], "boughs": 5,
			"krumm_yaw": -90.0, "krumm_trunk_tilt": [22, 30],
			"tropism": Vector3(0.84, 0.54, 0.0).normalized(), "tropism_e": 0.14,
			"leaf": [0x244e32, 0x32603e, 0x1c4028], "bark": [0x6e5846, 0x7e6652, 0x5e4a3c], "btile": 1.5,
			"card": "card.bellfir", "bset": "bark.ponderosa",
			"lean": [36, 56], "bole": 1.1, "forks": 2, "twigs": 1, "lk": 1.22, "lum": 1.14,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	return KLOidong.build_from_record(S, "eh." + key + ("" if stg == "mature" else ("@" + stg)), key)
