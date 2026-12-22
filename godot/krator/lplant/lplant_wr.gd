extends RefCounted
## KLPLANT presets for Western Region (`wr.*`: `wouterwall`, `farside`, `crook`, `veiledmountains`),
## behind `KRATOR_LPLANT_WR` / `KRATOR_LPLANT_SURVEY` (OFF by default pending owner ruling).
## Covers 20 branching 5-stage tree/culm/krummholz/shrub species from
## `godot/western_region/wr_shared_flora.gd`, grown via `KLOidong.stage_record` + `build_from_record`.
## Owner ruling (Wave-3 lineup review): `cloudoak` kept on original `wr_shared_flora.gd` mesh;
## KLPLANT tiered bonsai oak split out as separate species `shelf_cloudoak`.
##
## NOT PORTED (kept on `godot/western_region/wr_shared_flora.gd`):
##   - Palms, pandans, tree ferns, puya, kelp/seaweeds, sponges, veilcomb, ground herbs & crops.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = ["cloudoak"]


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		# Conifers (7)
		"sitkaspruce": {
			"name": "Sitka spruce", "habit": "cone", "cone_spire": true, "n": 18,
			"H": [25.0, 30.5], "R": [5.4, 7.6], "rb": [0.68, 1.04],
			"leaf": [0x38785a, 0x4a9270, 0x285e46], "bark": [0x605246, 0x706052, 0x4f4338], "btile": 2.0,
			"card": "card.spruce", "bset": "bark.spruce",
			"lean": [74, 86], "lmax": 0.25, "cp": 1.08, "droop": -0.09, "lk": 1.32, "lum": 1.30,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"westernredcedar": {
			"name": "Western redcedar", "habit": "cone", "n": 16,
			"H": [25.0, 30.5], "R": [5.4, 7.8], "rb": [0.70, 1.08],
			"leaf": [0x24522a, 0x326838, 0x1b3f20], "bark": [0x8c4c34, 0x9e5c40, 0x763e2a], "btile": 2.0,
			"card": "card.pine", "bset": "bark.cedar.red",
			"lean": [68, 82], "lmax": 0.20, "cp": 0.76, "droop": -0.07, "lk": 1.30, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"benihi_veilcedar": {
			"name": "Benihi veil-cedar", "habit": "cone", "n": 15,
			"horizontal_tufts": {"spokes": 7, "reach": 0.46, "scale": 1.12},
			"H": [25.0, 30.5], "R": [5.6, 8.0], "rb": [0.74, 1.14],
			"leaf": [0x26542c, 0x346a3a, 0x1d4022], "bark": [0x924830, 0xa6583c, 0x7c3b26], "btile": 2.1,
			"card": "card.pine", "bset": "bark.cedar.red",
			"lean": [70, 84], "lmax": 0.21, "cp": 0.72, "droop": -0.05, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"furlarch": {
			"name": "Furlarch", "habit": "cone", "n": 14,
			"H": [15.5, 19.0], "R": [3.8, 5.4], "rb": [0.38, 0.58],
			"leaf": [0xb8962e, 0xd0ae3c, 0x9c7e26], "bark": [0x6e5c4e, 0x7e6b5b, 0x5c4c40], "btile": 1.9,
			"card": "card.larch", "bset": "bark.larch",
			"lean": [66, 80], "lmax": 0.17, "cp": 0.74, "droop": -0.05, "lk": 1.28, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"rustcedar": {
			"name": "Rust cedar", "habit": "cone", "cone_spire": true, "n": 18,
			"H": [15.5, 19.0], "R": [4.2, 6.0], "rb": [0.42, 0.64],
			"leaf": [0x46844e, 0x5c9e64, 0x34683a], "bark": [0x8c462c, 0xa25436, 0x743822], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.cedar.rustscale",
			"lean": [72, 84], "lmax": 0.24, "cp": 0.92, "droop": -0.07, "lk": 1.54, "lum": 1.28,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"cragpine": {
			"name": "Crag pine", "habit": "cone", "cone_spire": true, "jin": true, "n": 14,
			"H": [12.0, 15.0], "R": [2.8, 4.2], "rb": [0.36, 0.56],
			"leaf": [0x3c6a58, 0x4e826c, 0x2c5244], "bark": [0x78523e, 0x8a6048, 0x644332], "btile": 1.8,
			"card": "card.pine", "bset": "bark.ponderosa",
			"lean": [68, 82], "lmax": 0.18, "cp": 0.92, "droop": -0.07, "lk": 1.28, "lum": 1.26,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"benchcedar": {
			"name": "Bench cedar", "habit": "cone", "n": 13,
			"H": [12.0, 15.0], "R": [3.8, 5.4], "rb": [0.36, 0.56],
			"leaf": [0x265234, 0x346844, 0x1d4028], "bark": [0x884c34, 0x9c5c40, 0x723e2a], "btile": 1.8,
			"card": "card.spruce", "bset": "bark.cedar.red",
			"lean": [66, 80], "lmax": 0.19, "cp": 0.74, "droop": -0.05, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		# Broadleaf / Kauri / Snag / Bamboo (8)
		"column_kauri": {
			"name": "Column kauri", "habit": "spread",
			"H": [23.0, 28.0], "R": [6.0, 8.8], "rb": [0.82, 1.24], "boughs": 6,
			"leaf": [0x2c5c30, 0x3a743e, 0x224825], "bark": [0x8c5a3e, 0x9e6a4a, 0x764a32], "btile": 2.1,
			"card": "card.spruce", "bset": "bark.cedar.red",
			"lean": [36, 54], "bole": 9.8, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.38, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"kauri_snag": {
			"name": "Kauri snag", "habit": "spread", "bare_crown": true,
			"beards": [2, 4, 0.18, 1.45, 0.56],
			"H": [21.0, 26.5], "R": [4.4, 6.6], "rb": [0.78, 1.18], "boughs": 5,
			"leaf": [0x8a2030], "bark": [0xb8b2a8, 0xcac4ba, 0xa29c92],
			"bark_tint_lin": Color(0.84, 0.82, 0.78), "btile": 2.0,
			"card": "card.wineweed", "hang": true, "untinted_leaf": true, "leaf_lift": 1.18,
			"bset": "bark.snag.oyster",
			"lean": [30, 48], "bole": 8.6, "forks": 3, "twigs": 1, "droop": -0.01, "lk": 1.32, "lum": 1.0,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"clubmaple": {
			"name": "Club maple", "habit": "spread",
			"H": [14.2, 17.6], "R": [5.6, 8.2], "rb": [0.50, 0.78], "boughs": 6,
			"leaf": [0x44762e, 0x568e3a, 0x365e24], "bark": [0x5e6c4e, 0x6f7e5c, 0x4e5940], "btile": 1.8,
			"card": "card.samara.maple", "bset": "bark.mossy",
			"lean": [38, 56], "bole": 3.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"cloudoak": {
			"name": "Cloud oak", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.48, "scale": 1.12},
			"H": [10.2, 12.8], "R": [4.8, 7.2], "rb": [0.44, 0.68], "boughs": 5,
			"leaf": [0x32622e, 0x427a3c, 0x264c23], "bark": [0x5c6848, 0x6c7a56, 0x4b553b], "btile": 1.7,
			"card": "card.shelfoak", "bset": "bark.mossy",
			"lean": [42, 60], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"shelf_cloudoak": {
			"name": "Shelf cloud oak", "habit": "spread",
			"horizontal_tufts": {"spokes": 7, "reach": 0.48, "scale": 1.12},
			"H": [10.2, 12.8], "R": [4.8, 7.2], "rb": [0.44, 0.68], "boughs": 5,
			"leaf": [0x32622e, 0x427a3c, 0x264c23], "bark": [0x5c6848, 0x6c7a56, 0x4b553b], "btile": 1.7,
			"card": "card.shelfoak", "bset": "bark.mossy",
			"lean": [42, 60], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"umbrellaelm": {
			"name": "Umbrella elm", "habit": "spread", "umbrella": true, "flat": true,
			"horizontal_tufts": {"spokes": 8, "reach": 0.54, "scale": 1.24},
			"H": [14.2, 17.6], "R": [7.2, 10.2], "rb": [0.54, 0.84], "boughs": 7,
			"leaf": [0x4c8a3a, 0x62a44c, 0x3a6e2c], "bark": [0x60664a, 0x707858, 0x4f543d], "btile": 1.8,
			"card": "card.broadleaf.cloud", "bset": "bark.mossy",
			"lean": [56, 72], "bole": 6.4, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.48, "lum": 1.26,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"slidealder": {
			"name": "Slide alder", "habit": "spread",
			"H": [5.8, 7.6], "R": [2.8, 4.2], "rb": [0.22, 0.34], "boughs": 6,
			"leaf": [0x4e8c30, 0x62a43c, 0x3e7224], "bark": [0x7e7a68, 0x908c78, 0x6a6656], "btile": 1.6,
			"card": "card.broadleaf.cloud", "bset": "bark.alder.lichen",
			"lean": [36, 54], "bole": 1.5, "forks": 2, "twigs": 2, "droop": -0.02, "lk": 1.52, "puff": 1, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"strandcasuarina": {
			"name": "Strand casuarina", "habit": "krumm",
			"H": [10.0, 12.6], "R": [3.8, 5.4], "rb": [0.34, 0.52], "boughs": 5,
			"krumm_yaw": -65.0, "krumm_trunk_tilt": [16, 26],
			"leaf": [0x3c623e, 0x4c784e, 0x2e4c30], "bark": [0x6e6054, 0x7e6f62, 0x5c5046], "btile": 1.8,
			"card": "card.tamarisk", "bset": "bark.mangrove",
			"lean": [24, 44], "bole": 2.4, "forks": 3, "twigs": 1, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"chamberbamboo": {
			"name": "Chamber bamboo", "habit": "culms", "culms": 6, "nodes": 11,
			"H": [10.6, 13.4], "R": [2.2, 3.4], "rb": [0.14, 0.22],
			"leaf": [0x4a7c34, 0x5c9442, 0x3a6428], "bark": [0x627c44, 0x749052, 0x506636], "btile": 0.65,
			"card": "card.bamboo.giant", "bset": "bark.bamboo.bored", "lk": 1.18, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		# Woody krummholz & shrubs (4)
		"stonepine_krumm": {
			"name": "Stonepine krummholz", "habit": "krumm",
			"H": [2.4, 3.6], "R": [1.8, 2.8], "rb": [0.14, 0.22], "boughs": 5,
			"leaf": [0x2e5832, 0x3c6c40, 0x234426], "bark": [0x68584a, 0x786656, 0x56493d], "btile": 1.5,
			"card": "card.pine.b", "bset": "bark.spruce",
			"lean": [32, 52], "bole": 1.1, "forks": 2, "twigs": 1, "lk": 1.26, "lum": 1.18,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
		},
		"rimjuniper": {
			"name": "Rim juniper", "habit": "krumm",
			"H": [2.2, 3.4], "R": [1.7, 2.7], "rb": [0.13, 0.21], "boughs": 5,
			"leaf": [0x325a3c, 0x426e4c, 0x26462e], "bark": [0x756352, 0x86725e, 0x625244], "btile": 1.5,
			"card": "card.juniper", "bset": "bark.juniper",
			"lean": [34, 54], "bole": 1.0, "forks": 2, "twigs": 1, "lk": 1.24, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"woolwillow": {
			"name": "Wool willow", "habit": "weep", "strands": [2, 3, 0.45, 1.18, 0.44],
			"H": [2.2, 3.4], "R": [2.0, 3.2], "rb": [0.10, 0.16], "boughs": 6,
			"leaf": [0x588652, 0x70a068, 0x446a3e], "bark": [0x787464, 0x8a8674, 0x646052], "btile": 1.5,
			"card": "card.willow.woolly", "bset": "bark.alder.lichen",
			"lean": [42, 62], "bole": 0.42, "forks": 2, "twigs": 2, "droop": -0.08, "lk": 1.38, "puff": 1, "lum": 1.24,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"waxmyrtle": {
			"name": "Wax myrtle", "habit": "stems", "stems": 4,
			"H": [2.6, 3.8], "R": [1.8, 2.8], "rb": [0.10, 0.16], "boughs": 4,
			"leaf": [0x3c6434, 0x4e7a42, 0x2e4e28], "bark": [0x5e6648, 0x6e7856, 0x4d543c], "btile": 1.5,
			"card": "card.broadleaf.cloud", "bset": "bark.mossy",
			"lean": [26, 46], "bole": 0.75, "forks": 2, "twigs": 1, "droop": -0.02, "lk": 1.24, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	if key in ["sitkaspruce", "westernredcedar", "benihi_veilcedar", "column_kauri"] and (stg == "mature" or stg == "veteran"):
		S["flare"] = 2.0 if key != "sitkaspruce" else 1.9
	return KLOidong.build_from_record(S, "wr." + key + ("" if stg == "mature" else ("@" + stg)), key)
