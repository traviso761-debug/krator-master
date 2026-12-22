extends RefCounted
## KLPLANT presets for Highlands & Lowlands (`hl.*`), behind `KRATOR_LPLANT_HL` / `KRATOR_LPLANT_SURVEY`
## (OFF by default pending owner ruling).
## Covers 18 branching 5-stage tree/culm/krummholz species from `godot/highlands_lowlands/hl_flora.gd`,
## grown via `KLOidong.stage_record` + `build_from_record`.
##
## Host extra surfaces preserved via `swap_nested_stage_meshes`:
##   - `nh_bog_krummholz_cottongrass`: surface 2 (`nh_cottongrass` basal fronds)
##   - `nh_hoh_moss_maple`: veteran surface 2 (`nh_moss_drape`)
##
## Owner ruling (Wave-3 lineup review): 9 species kept on original `hl_flora.gd` meshes (`KEEP_KIT`).
##
## NOT PORTED (kept on `godot/highlands_lowlands/hl_flora.gd`):
##   - Alien spore-pods, fungoid caps, sea-pens, palms, ferns & cushion rosettes:
##     `swh_pillar_cap`, `swh_bead_cone`, `swh_stilt_pod_pioneer`, `swh_anemone_tree`,
##     `swh_whorl_column`, `swh_star_caudex_glowwisp`, `swl_lantern_mangrove_canepalm`,
##     `nwl_ediacaran_sea_pen`, `nwl_caranda_flood_palm`, `nh_great_trumpet_xeno`,
##     `nh_sword_lace_fern_colony`, `sh_spiral_trumpet_tree`, `sh_spiral_frill_xeno`,
##     `sh_volute_groundsel`, `sh_helix_poplar_cushion`.

const KLOidong := preload("res://krator/lplant/lplant_oidong.gd")

const KEEP_KIT: Array = [
	"nh_great_spruce_cedar",
	"nwl_glow_willow",
	"nwl_tower_ash_bluegum",
	"sh_rope_pine_helix_fir",
	"sh_volute_crozier_tree",
	"swh_lattice_oak",
	"swl_cork_oak_chaparral",
	"swl_knee_spring_cypress",
	"swl_sprawl_oak",
]


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func keys() -> Array:
	return _species_table().keys()


static func _species_table() -> Dictionary:
	return {
		# SW Highlands (1)
		"swh_lattice_oak": {
			"name": "Lattice oak", "habit": "spread", "lattice_bole": true,
			"horizontal_tufts": {"spokes": 6, "reach": 0.44, "scale": 1.08},
			"H": [14.5, 17.5], "R": [4.8, 7.0], "rb": [0.55, 0.85], "boughs": 6,
			"leaf": [0x24624e, 0x307862, 0x1b4c3d], "bark": [0x756a5b, 0x857867, 0x62584c], "btile": 1.8,
			"card": "card.shelfoak", "bset": "bark.cord.braided",
			"lean": [36, 54], "bole": 3.2, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		# SW Lowlands (5)
		"swl_sprawl_oak": {
			"name": "Sprawl oak", "habit": "spread",
			"H": [14.8, 18.0], "R": [8.2, 11.4], "rb": [0.85, 1.30], "boughs": 7,
			"leaf": [0x245420, 0x326a2b, 0x1b4018], "bark": [0x5d4f42, 0x6e5e4e, 0x4b3f35], "btile": 2.0,
			"card": "card.lobed", "bset": "bark.ironbark",
			"lean": [50, 68], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.56, "puff": 1, "flat": true, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"swl_crimson_ghost_parasol": {
			"name": "Crimson-ghost parasol", "habit": "spread",
			"horizontal_tufts": {"spokes": 8, "reach": 0.52, "scale": 1.24},
			"H": [12.8, 15.8], "R": [6.5, 9.2], "rb": [0.60, 0.94], "boughs": 7,
			"leaf": [0xd83c32, 0xf05244, 0xba2c24], "bark": [0xa84a32, 0xba5c3c, 0x8e3a26], "btile": 1.7,
			"card": "card.broadleaf.cloud", "bset": "bark.madrone",
			"lean": [48, 66], "bole": 2.8, "forks": 3, "twigs": 2, "droop": -0.01, "lk": 1.62, "pale": true, "lum": 1.32,
			"leaf_roughness": 0.84, "shader_over": {"leaf_specular": 0.22},
		},
		"swl_crimson_ghost_madrone": {
			"name": "Crimson-ghost madrone", "habit": "spread",
			"aerial_roots": [7, 11, 0.46, 0.44],
			"H": [13.2, 16.2], "R": [6.2, 9.0], "rb": [0.58, 0.90], "boughs": 5,
			"leaf": [0x8c4c28, 0xa86032, 0x723d20], "bark": [0xb23e26, 0xc84c30, 0x94321e], "btile": 1.7,
			"card": "card.croptree.glossy", "bset": "bark.madrone",
			"lean": [44, 62], "bole": 3.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.34, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"swl_cork_oak_chaparral": {
			"name": "Cork-oak chaparral", "habit": "spread",
			"H": [9.2, 11.8], "R": [4.5, 6.6], "rb": [0.42, 0.66], "boughs": 5,
			"leaf": [0x466230, 0x58783c, 0x384e26], "bark": [0x926442, 0xa4744e, 0x7d5436], "btile": 1.7,
			"card": "card.broadleaf.cloud", "bset": "bark.cork",
			"lean": [40, 58], "bole": 2.2, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.30, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"swl_knee_spring_cypress": {
			"name": "Knee spring cypress", "habit": "cone", "n": 14,
			"H": [19.5, 23.8], "R": [4.5, 6.6], "rb": [0.68, 1.05],
			"leaf": [0x306636, 0x3f7c44, 0x26522c], "bark": [0x756858, 0x867866, 0x62574a], "btile": 2.0,
			"card": "card.pine", "bset": "bark.juniper",
			"lean": [68, 82], "lmax": 0.18, "cp": 0.72, "droop": -0.05, "lk": 1.28, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		# NW Lowlands (5)
		"nwl_tower_ash_bluegum": {
			"name": "Tower ash bluegum", "habit": "spread", "strands": [2, 3, 0.85, 1.15, 0.42],
			"H": [27.5, 34.0], "R": [6.0, 9.0], "rb": [0.76, 1.18], "boughs": 6,
			"leaf": [0x4c8284, 0x5c9698, 0x3c6a6c], "bark": [0xb8c2c6, 0xc8d2d6, 0xa2aeb4],
			"bark_tint_lin": Color(0.76, 0.80, 0.82), "btile": 2.0,
			"card": "card.bellfir", "bset": "bark.paperbark",
			"lean": [26, 44], "bole": 10.5, "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.48, "puff": 1, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"nwl_blue_spire_cypress": {
			"name": "Blue spire cypress", "habit": "cone", "n": 16,
			"H": [22.0, 27.5], "R": [2.2, 3.4], "rb": [0.44, 0.68],
			"leaf": [0x26525e, 0x326674, 0x1c404a], "bark": [0x586872, 0x687a86, 0x48565f], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.bark_bluegum",
			"lean": [48, 62], "lmax": 0.08, "cp": 0.84, "droop": -0.02, "lk": 1.24, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"nwl_golden_fastigiate_ginkgo": {
			"name": "Golden fastigiate ginkgo", "habit": "cone", "n": 13,
			"H": [19.5, 24.0], "R": [3.0, 4.6], "rb": [0.42, 0.66],
			"leaf": [0xa8922c, 0xc2aa36, 0x8e7b24], "bark": [0xb8bec4, 0xcad0d6, 0xa2a8b0],
			"bark_tint_lin": Color(0.84, 0.86, 0.88), "btile": 1.8,
			"card": "card.ginkgo", "bset": "bark.birch",
			"lean": [36, 52], "lmax": 0.13, "cp": 0.78, "droop": -0.01, "lk": 1.32, "lum": 1.22,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"nwl_sky_bamboo_clump": {
			"name": "Sky bamboo clump", "habit": "culms", "culms": 7, "nodes": 12,
			"H": [13.5, 16.8], "R": [2.6, 4.0], "rb": [0.16, 0.26],
			"leaf": [0x347c7e, 0x429294, 0x286466], "bark": [0x448e96, 0x54a2aa, 0x36767e], "btile": 0.65,
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "lk": 1.20, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"nwl_glow_willow": {
			"name": "Glow willow", "habit": "weep", "strands": [2, 4, 1.0, 1.3, 0.45],
			"H": [12.5, 15.5], "R": [4.4, 6.4], "rb": [0.44, 0.68], "boughs": 6,
			"leaf": [0x3a7a72, 0x4c9288, 0x2c605a], "bark": [0xb8c0c8, 0xcad2da, 0xa2aab2],
			"bark_tint_lin": Color(0.84, 0.86, 0.88), "btile": 1.8,
			"card": "card.willow.woolly", "bset": "bark.birch",
			"lean": [32, 48], "bole": 3.4, "forks": 3, "twigs": 2, "droop": -0.05, "lk": 1.32, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		# N Highlands (5)
		"nh_great_spruce_cedar": {
			"name": "Great spruce cedar", "habit": "cone", "n": 16,
			"H": [23.5, 28.5], "R": [5.2, 7.4], "rb": [0.68, 1.06],
			"leaf": [0x1c4a26, 0x265e32, 0x15381c], "bark": [0x5b4d42, 0x6b5c4f, 0x4b4036], "btile": 2.0,
			"card": "card.spruce", "bset": "bark.spruce",
			"lean": [70, 84], "lmax": 0.19, "cp": 0.78, "droop": -0.06, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"nh_ember_giant_sequoia": {
			"name": "Ember giant sequoia", "habit": "cone", "n": 15,
			"H": [25.0, 30.5], "R": [5.0, 7.2], "rb": [0.95, 1.48],
			"leaf": [0x24522a, 0x306636, 0x1b4020], "bark": [0x944028, 0xa84e32, 0x7c3420], "btile": 2.2,
			"card": "card.pine", "bset": "bark.cedar.red",
			"lean": [68, 82], "lmax": 0.18, "cp": 0.64, "droop": -0.04, "lk": 1.32, "lum": 1.16,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		"nh_hoh_moss_maple": {
			"name": "Hoh moss maple", "habit": "spread",
			"horizontal_tufts": {"spokes": 6, "reach": 0.44, "scale": 1.16},
			"strands": [2, 3, 0.55, 1.05, 0.46],
			"H": [14.5, 17.8], "R": [6.4, 9.2], "rb": [0.58, 0.90], "boughs": 7, "leader": true,
			"leaf": [0x4c8e34, 0x66aa44, 0x387026], "bark": [0x587240, 0x6e8a50, 0x465c32], "btile": 1.8,
			"card": "card.samara.maple", "bset": "bark.mossy",
			"lean": [44, 62], "bole": 2.4, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.88, "puff": 2, "lum": 1.26,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"nh_silver_birch_clump": {
			"name": "Silver birch clump", "habit": "stems", "stems": 3,
			"H": [15.0, 18.5], "R": [3.6, 5.4], "rb": [0.28, 0.44], "boughs": 5,
			"leaf": [0x4c7e30, 0x60963e, 0x3b6425], "bark": [0xd4d2cc, 0xe2e0da, 0xc0beb6],
			"bark_tint_lin": Color(1.18, 1.16, 1.12), "btile": 1.8,
			"card": "card.birch.silver", "bset": "bark.birch",
			"lean": [16, 30], "bole": 3.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.68, "puff": 2, "lum": 1.16,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"nh_bog_krummholz_cottongrass": {
			"name": "Bog krummholz", "habit": "krumm",
			"H": [3.6, 4.8], "R": [1.9, 3.0], "rb": [0.16, 0.26], "boughs": 5,
			"leaf": [0x94802a, 0xac9634, 0x7c6a22], "bark": [0xa89f92, 0xbab0a2, 0x928a7e], "btile": 1.6,
			"card": "card.larch", "bset": "bark.ghostwood",
			"lean": [28, 48], "bole": 1.3, "forks": 2, "twigs": 1, "lk": 1.28, "lum": 1.18,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
		# S Highlands (2 — STRICT +1 right-handed chirality, 0 night glow)
		"sh_volute_crozier_tree": {
			"name": "Volute crozier tree (+1)", "habit": "helix", "chirality": 1.0, "turns": 1.35, "coil_tilt": 23.0, "n": 10,
			"horizontal_tufts": {"spokes": 8, "reach": 0.54, "scale": 1.32},
			"H": [11.2, 14.0], "R": [4.0, 6.0], "rb": [0.46, 0.70],
			"leaf": [0x307036, 0x408646, 0x245828], "bark": [0x3d3632, 0x4c443e, 0x2f2a27], "btile": 1.7,
			"card": "card.fern.green", "bset": "bark.frill.ribbed",
			"lk": 1.54, "lum": 1.18,
			"leaf_roughness": 0.86, "shader_over": {"leaf_specular": 0.20},
		},
		"sh_rope_pine_helix_fir": {
			"name": "Rope-pine helix-fir (+1)", "habit": "helix", "chirality": 1.0, "turns": 1.55, "coil_tilt": 16.0, "n": 13,
			"horizontal_tufts": {"spokes": 8, "reach": 0.50, "scale": 1.28},
			"H": [17.0, 21.0], "R": [4.2, 6.2], "rb": [0.44, 0.68],
			"leaf": [0x225230, 0x2f683e, 0x183f24], "bark": [0x6e5442, 0x7e624e, 0x5c4636], "btile": 1.9,
			"card": "card.spruce", "bset": "bark.wrung",
			"lk": 1.50, "lum": 1.20,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
		},
	}


static func preset(key: String, stage: String = "mature") -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if KLOidong.STAGES.has(stage) else "mature"
	var S := KLOidong.stage_record(tbl[key] as Dictionary, stg)
	if key == "swl_knee_spring_cypress" or key == "nh_ember_giant_sequoia":
		S["flare"] = 2.2 if (stg == "mature" or stg == "veteran") else float(S.get("flare", 1.45))
	return KLOidong.build_from_record(S, "hl." + key + ("" if stg == "mature" else ("@" + stg)), key)
