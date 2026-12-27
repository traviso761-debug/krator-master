extends RefCounted
## KLPLANT's Oidong Valley and High Rift trees (2026-12-19): every branching species of
## biomes/oidong/src/50-biome-oidong-species.js plus the woody 5-stage species of
## godot/oidong_highrift/oh_flora.gd, grown from their own records by shared habit grammars
## (spread, stems, weep, cone, culms). Where Oidong grows a Xanadu species (cloudpine, topiary,
## hazeblossom, wisteria, ginkgo), its record is derived from lplant_xanadu.gd with Oidong's colours.
##
##   var pr := KLOidong.preset("cedar")              # mature (default)
##   var pr_s := KLOidong.preset("cedar", "sapling") # growth stage: seedling|sapling|juvenile|mature|veteran
##   # or KLPresets.by_name("oi.cedar@sapling")
##
## STAGES FROM GROWTH, NOT SCALE: a younger stage runs fewer generations and a younger record
## (fewer boughs/whorls/culms, no bole flare, narrower crown, leaf card size held near real size);
## a veteran adds heavier bole flare, extra boughs, and a snapped bare deadwood leader (`jin`).
##
## NOT PORTED (non-branching forms kept on the kit / oh_flora.gd builders):
##   - giantlotus          (floating water pads + giant blooms; not a branching tree)
##   - lotustrumpet        (ribbed unbranched succulent trumpet arms; same as Xanadu's)
##   - opal_cane           (unbranched hydrothermal mineral silica chimneys with terminal plumes)
##   - cold_hearth_spindle (limpet-foot geothermal heat-pipe radiator rosette)
##
## COLOUR: card/bark tints divide the species' mean linear colour by the map's measured mean
## linear colour (MEAN below + KLX.MEAN). Painted multi-colour maps (bark.marble, bark.carved,
## card.beads.bell) remain untinted so their own patterns read cleanly.

const KLX := preload("res://krator/lplant/lplant_xanadu.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

## Measured linear RGB means of Oidong/High-Rift 1K library maps (solid pixels, alpha >= 0.85)
const MEAN := {
	"card.blossom.cherry": Vector3(0.617, 0.349, 0.340),
	"card.bamboo.giant": Vector3(0.167, 0.245, 0.038),
	"card.beads.bell": Vector3(0.654, 0.519, 0.359),
	"card.fig": Vector3(0.135, 0.153, 0.068),
	"card.lace.birch": Vector3(0.644, 0.563, 0.560),
	"card.samara.maple": Vector3(0.496, 0.211, 0.099),
	"bark.bamboo.jade": Vector3(0.446, 0.332, 0.128),
	"bark.carved": Vector3(0.427, 0.274, 0.150),
	"bark.whorled": Vector3(0.278, 0.274, 0.266),
	# Measured linear RGB means for surveyed-biome namespaces (lb/ctb/ae/rf/rr/tb/fb)
	"bark.larch": Vector3(0.212, 0.163, 0.136),
	"bark.birch": Vector3(0.564, 0.525, 0.484),
	"bark.birch.lichen": Vector3(0.391, 0.383, 0.287),
	"bark.poplar.euphrates": Vector3(0.257, 0.226, 0.199),
	"bark.bark_willow_02": Vector3(0.247, 0.195, 0.152),
	"bark.saxaul": Vector3(0.237, 0.211, 0.187),
	"bark.juniper": Vector3(0.262, 0.193, 0.146),
	"bark.baobab": Vector3(0.261, 0.183, 0.130),
	"bark.dragon": Vector3(0.330, 0.304, 0.281),
	"bark.ponderosa": Vector3(0.276, 0.160, 0.105),
	"bark.amber": Vector3(0.436, 0.213, 0.109),
	"bark.pine.scale": Vector3(0.204, 0.157, 0.124),
	"bark.spruce": Vector3(0.204, 0.157, 0.124),
	"bark.strangler": Vector3(0.290, 0.281, 0.265),
	"bark.mesquite": Vector3(0.224, 0.211, 0.207),
	"bark.ragbark": Vector3(0.310, 0.310, 0.310),
	"bark.cork": Vector3(0.310, 0.215, 0.152),
	"bark.araucaria": Vector3(0.246, 0.225, 0.205),
	"bark.ghostwood": Vector3(0.551, 0.493, 0.413),
	"bark.smooth": Vector3(0.390, 0.373, 0.342),
	"bark.mossy": Vector3(0.162, 0.143, 0.049),
	"bark.char": Vector3(0.093, 0.080, 0.074),
	"bark.paperbark": Vector3(0.390, 0.374, 0.359),
	"stone.geyserite": Vector3(0.402, 0.389, 0.373),
	"rock.opal.matrix": Vector3(0.289, 0.155, 0.103),
	"card.larch": Vector3(0.364, 0.239, 0.035),
	"card.birch.silver": Vector3(0.266, 0.275, 0.079),
	"card.poplar.euphrates": Vector3(0.380, 0.293, 0.078),
	"card.weeper": Vector3(0.700, 0.333, 0.326),
	"card.tamarisk": Vector3(0.167, 0.165, 0.119),
	"card.calligonum": Vector3(0.287, 0.191, 0.076),
	"card.krummholz": Vector3(0.101, 0.101, 0.079),
	"card.spruce": Vector3(0.094, 0.124, 0.092),
	"card.pine": Vector3(0.107, 0.104, 0.047),
	"card.pine.b": Vector3(0.101, 0.104, 0.045),
	"card.acacia": Vector3(0.147, 0.176, 0.073),
	"card.flower.bloom": Vector3(0.665, 0.227, 0.139),
	"card.sword": Vector3(0.140, 0.187, 0.120),
	"card.beard": Vector3(0.278, 0.266, 0.199),
	"card.juniper": Vector3(0.159, 0.192, 0.147),
	"card.broadleaf": Vector3(0.063, 0.138, 0.045),
	"card.broadleaf.cloud": Vector3(0.150, 0.148, 0.054),
	"card.broadleaf.dry": Vector3(0.466, 0.248, 0.040),
	"card.aspen": Vector3(0.461, 0.347, 0.018),
	"card.lobelarch": Vector3(0.184, 0.094, 0.032),
	"card.apricot.whorl": Vector3(0.375, 0.241, 0.121),
	"card.orchard.small": Vector3(0.664, 0.584, 0.445),
	"card.heath.whorl": Vector3(0.190, 0.158, 0.052),
	# Measured linear RGB means for Wave-2 surveyed-biome namespaces (rs/cd/eh/gp/sr/nc)
	"bark.ironbark": Vector3(0.116, 0.054, 0.031),
	"bark.prismgum": Vector3(0.314, 0.214, 0.105),
	"bark.lava.charred": Vector3(0.118, 0.044, 0.029),
	"bark.bark_bluegum": Vector3(0.107, 0.078, 0.054),
	"bark.tualang": Vector3(0.421, 0.395, 0.382),
	"bark.bloodwood": Vector3(0.127, 0.063, 0.047),
	"bark.madrone": Vector3(0.444, 0.220, 0.103),
	"bark.mahogany": Vector3(0.190, 0.075, 0.035),
	"bark.kapok": Vector3(0.380, 0.301, 0.242),
	"card.prismgum": Vector3(0.061, 0.119, 0.021),
	"card.leaf.miombo": Vector3(0.408, 0.090, 0.033),
	"card.blade.pyre": Vector3(0.120, 0.028, 0.010),
	"card.beech.southern": Vector3(0.224, 0.197, 0.049),
	"card.bellfir": Vector3(0.144, 0.243, 0.203),
	"card.ragleaf": Vector3(0.101, 0.104, 0.028),
	"card.heartleaf": Vector3(0.191, 0.327, 0.062),
	"card.umbrella.plate": Vector3(0.175, 0.179, 0.051),
	"card.lichen": Vector3(0.448, 0.263, 0.098),
	"card.mahogany": Vector3(0.107, 0.157, 0.035),
	"card.osmanthus": Vector3(0.217, 0.174, 0.043),
	"card.croptree.glossy": Vector3(0.083, 0.148, 0.038),
	"card.baobab": Vector3(0.086, 0.195, 0.018),
	"card.ironbark": Vector3(0.071, 0.103, 0.018),
	"card.ghostwood": Vector3(0.344, 0.410, 0.019),
	"card.blossom": Vector3(0.500, 0.409, 0.291),
	# Measured linear RGB means for Wave-3 surveyed-biome namespaces (hl/wr/na/sp)
	"bark.cedar.red": Vector3(0.289, 0.150, 0.088),
	"bark.cedar.rustscale": Vector3(0.182, 0.094, 0.063),
	"bark.cord.braided": Vector3(0.171, 0.146, 0.114),
	"bark.twisted.red": Vector3(0.091, 0.048, 0.042),
	"bark.snag.oyster": Vector3(0.354, 0.285, 0.232),
	"bark.bamboo.bored": Vector3(0.202, 0.210, 0.162),
	"bark.willow.spindle": Vector3(0.356, 0.301, 0.184),
	"bark.frill.ribbed": Vector3(0.154, 0.177, 0.158),
	"bark.wrung": Vector3(0.199, 0.166, 0.130),
	"bark.mangrove": Vector3(0.162, 0.130, 0.107),
	"bark.mangrove.tealsap": Vector3(0.133, 0.117, 0.096),
	"bark.alder.lichen": Vector3(0.325, 0.307, 0.226),
	"card.willow.woolly": Vector3(0.361, 0.320, 0.239),
	"card.shelfoak": Vector3(0.191, 0.154, 0.061),
	"card.birch.dwarf": Vector3(0.397, 0.060, 0.031),
	"card.lacefan.tree": Vector3(0.782, 0.246, 0.096),
	"card.spiral": Vector3(0.385, 0.220, 0.258),
	"card.fern.green": Vector3(0.283, 0.352, 0.099),
	# Measured linear RGB means for custom library & bespoke biome foliage sheets
	"card.coin.tree": Vector3(0.506, 0.330, 0.298),
	"card.stormpod": Vector3(0.344, 0.365, 0.119),
	"card.seabuckthorn": Vector3(0.464, 0.213, 0.082),
	"card.breadfruit": Vector3(0.089, 0.140, 0.035),
	"card.flametip": Vector3(0.261, 0.133, 0.051),
	"card.wineweed": Vector3(0.328, 0.018, 0.048),
	"card.saltbush": Vector3(0.283, 0.274, 0.193),
	"card.fogcomber": Vector3(0.258, 0.266, 0.281),
	"card.outlands.wadi": Vector3(0.104, 0.206, 0.156),
	"card.moss.hanging": Vector3(0.251, 0.161, 0.096),
	"card.lavaleaf": Vector3(0.270, 0.034, 0.019),
	"card.dwarfbirch": Vector3(0.242, 0.227, 0.045),
	"card.seagrape": Vector3(0.187, 0.127, 0.027),
	"card.naupaka": Vector3(0.190, 0.306, 0.067),
	"card.broom": Vector3(0.393, 0.223, 0.037),
	"card.leaf.redvein": Vector3(0.171, 0.053, 0.026),
	"card.leaf.wave": Vector3(0.106, 0.250, 0.277),
	"card.leaf.photonic": Vector3(0.125, 0.165, 0.147),
	"card.bamboo.leaf": Vector3(0.275, 0.362, 0.050),
	"card.frond.needle": Vector3(0.108, 0.075, 0.045),
	"biomes/drownlands/tex/mangroveLeaf.albedo.webp": Vector3(0.421, 0.477, 0.363),
	"biomes/drownlands/tex/coppiceLeaf.albedo.webp": Vector3(0.520, 0.487, 0.352),
	"biomes/veiledmountains/tex/drape.albedo.webp": Vector3(0.569, 0.569, 0.569),
	"biomes/nhighlands/tex/drape.albedo.webp": Vector3(0.356, 0.356, 0.356),
}

## Foliage sheets whose stem sits at the top of each atlas cell (leaf_flip_v = false); KLX.STEM_ON_TOP has the library's others
const TOP_STEM_CARDS := [
	"card.spruce",
	"card.larch",
	"card.wineweed",
	"card.moss.hanging",
	"card.fogcomber",
	"biomes/veiledmountains/tex/drape.albedo.webp",
	"biomes/nhighlands/tex/drape.albedo.webp",
]

## Species kept as the kit's / old builder's (owner ruling 2026-12-20):
##   KLPLANT (14): cedar, temple_cedar, cherry, shangri_cherry, bamboo, jade_bamboo, camphor,
##                 ginkgo, hazeblossom, lattice, maple, rift_larch, wisteria, marblebirch
##   Kept on kit (9): bellpod, bodhi, chalice, cloudpad, cloudpine, mossball, pagodafir, stupa, topiary
const KEEP_KIT: Array = [
	"bellpod",
	"bodhi",
	"chalice",
	"cloudpad",
	"cloudpine",
	"mossball",
	"pagodafir",
	"stupa",
	"topiary",
]


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key)


static func _from_xa(xa_key: String, over: Dictionary) -> Dictionary:
	var base: Dictionary = (KLX.SPECIES.get(xa_key, {}) as Dictionary).duplicate(true)
	for k: String in over.keys():
		base[k] = over[k]
	return base


static func _species_table() -> Dictionary:
	return {
		# --- Reused from Xanadu (lplant_xanadu.gd) with Oidong's pastel colours & barks ---
		"cloudpine": _from_xa("cloudpine", {
			"H": [6.0, 14.0],
			"leaf": [0x6e8a68, 0x7a9a74, 0x628060, 0x88a880],
			"bark": [0x8a6a58, 0x9a7a64, 0x7a5e4e],
			"bset": "bark.whorled",
			"bark_con": 1.45,
			"lk": 1.25,
		}),
		"topiary": _from_xa("topiary", {
			"H": [6.0, 12.0],
			"leaf": [0x9ab888, 0xa8c494, 0x8cac7c, 0xb4cc9e],
			"bark": [0x8a7a70, 0x968678],
			"bset": "bark.whorled",
			"bark_con": 1.4,
			"bole": 1.7,
			"puff": 2,
			"lk": 1.45,
		}),
		"hazeblossom": _from_xa("hazeblossom", {
			"habit": "spread",
			"boughs": 6,
			"lean": [50, 64],
			"bole": 1.1,
			"forks": 3,
			"twigs": 2,
			"droop": -0.02,
			"H": [7.0, 13.0],
			"leaf": [0xf4f6f0, 0xe4f2dc, 0xeee2f8, 0xd8ecd0, 0xf8f0fc],
			"bark": [0x7a5a5c, 0x6c4e50, 0x886662],
			"bset": "bark.cherry",
			"cells": [0, 1, 2, 3, 4, 5],
			"pale": true,
			"lk": 1.70,
			"puff": 2,
			"lum": 1.25,
		}),
		"wisteria": _from_xa("wisteria", {
			"H": [6.0, 11.0],
			"leaf": [0xcbb8e6, 0xd8c9ee, 0xbfa9dc, 0xe2d6f2, 0xf0ecf8],
			"bark": [0x8a7a9a, 0x9a8aa8],
			"bset": "bark.whorled",
			"bark_con": 1.4,
			"bole": 1.7,
			"lk": 1.55,
			"lum": 1.25,
		}),
		"ginkgo": _from_xa("ginkgo", {
			"leaf": [0xc8d87a, 0xd8e08a, 0xb8cc6e, 0xe2e498],
			"bark": [0x9a8874, 0x8a7a68],
			"bset": "bark.larch",
			"btile": 1.8,
			"bark_con": 1.25,
		}),

		# --- Oidong Valley's own species ---
		"cherry": {"name": "Cherry blossom", "habit": "spread", "H": [6.0, 12.0], "R": [4.0, 7.0], "rb": [0.30, 0.55], "boughs": 6,
			"leaf": [0xffb8cc, 0xffccdc, 0xf8a4be, 0xffdce6], "bark": [0x5a4a48, 0x66544e, 0x4e403e],
			"card": "card.blossom.cherry", "leaf_cells": 1, "leaf_uv_mode": 1, "bset": "bark.cherry", "btile": 1.6,
			"lean": [44, 60], "bole": 1.1, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.75, "puff": 2, "lum": 1.25, "pale": true},
		"bodhi": {"name": "Sacred fig", "habit": "stems", "H": [14.0, 26.0], "R": [9.0, 15.0], "rb": [0.90, 1.60], "boughs": 7,
			"leaf": [0xa8c49c, 0xb4cca4, 0x9cbc90, 0xc0d4b0], "bark": [0xb8b4a8, 0xc4c0b4, 0xaaa69a],
			"card": "card.fig", "bset": "bark.smooth",
			"lean": [42, 58], "bole": 2.1, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.35,
			"beards": [7, 12, 1.3, 0.42, 0.16]},
		"marblebirch": {"name": "Marble birch", "habit": "spread", "H": [18.0, 34.0], "R": [5.0, 9.0], "rb": [0.50, 1.00], "boughs": 7,
			"leaf": [0xefdce2, 0xf5e6ea, 0xe4d0dc, 0xf0dfe6], "bark": [0xf4ece4, 0xf8f0ea, 0xeee4dc],
			"card": "card.lace.birch", "leaf_cells": 1, "leaf_uv_mode": 1,
			"bset": "core/materials/library/bark.marble/albedo.jpg", "bark_n": "bark.marble",
			"bark_con": 1.75, "bark_sat": 1.35, "bark_tint_lin": Color(1.02, 0.96, 0.94), "btile": 2.4,
			"lean": [20, 34], "bole": 4.2, "forks": 3, "twigs": 2, "droop": -0.04, "lk": 1.55, "puff": 1, "leader": true, "pale": false,
			"shader_over": {"scattering_exposure": 2.15, "edge_scattering_minimum_power": 0.28}},
		"maple": {"name": "Paper maple", "habit": "spread", "H": [5.0, 10.0], "R": [4.0, 7.0], "rb": [0.20, 0.40], "boughs": 5,
			"leaf": [0xf29a82, 0xf6b094, 0xe88670, 0xfac0a2, 0xee927c], "bark": [0x9a9088, 0xa89e94, 0x8c8278],
			"card": "card.samara.maple", "bset": "bark.smooth",
			"lean": [48, 64], "bole": 1.1, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.35, "lum": 1.15, "flat": true, "pale": true},
		"camphor": {"name": "Camphor laurel", "habit": "spread", "H": [12.0, 22.0], "R": [7.0, 12.0], "rb": [0.70, 1.30], "boughs": 7,
			"leaf": [0x2c5a30, 0x34663a, 0x28502c, 0x3c7040], "bark": [0x7a7064, 0x86786c, 0x6e645a],
			"card": "card.croptree.glossy", "bset": "bark.smooth",
			"lean": [34, 50], "bole": 1.1, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.2, "puff": 1,
			"bottle": [1.55, 1.30, 1.12, 1.0]},
		"cedar": {"name": "Temple cedar", "habit": "cone", "tip": true, "H": [18.0, 34.0], "R": [3.0, 5.5], "rb": [0.50, 0.90],
			"leaf": [0x2e5a34, 0x366a3c, 0x2a5030, 0x3e7244], "bark": [0x6a4a3c, 0x5e4236, 0x785248],
			"card": "card.spruce", "bset": "bark.cedar.red", "btile": 2.0, "bark_con": 1.25,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
			"lean": [74, 86], "lmax": 0.16, "cp": 0.78, "n": 18, "droop": -0.04, "lk": 1.15},
		"pagodafir": {"name": "Pagoda fir", "habit": "cone", "H": [14.0, 28.0], "R": [4.0, 7.0], "rb": [0.40, 0.70],
			"leaf": [0x24503a, 0x2c5c44, 0x1e4834, 0x346a4c], "bark": [0x4e4a44, 0x5a5650, 0x444038],
			"card": "card.pine", "bset": "bark.cedar.red",
			"lean": [82, 90], "lmax": 0.22, "cp": 0.85, "n": 10, "droop": 0.01, "lk": 1.2, "pads": true},
		"stupa": {"name": "Stupa tree", "habit": "cone", "H": [20.0, 36.0], "R": [2.6, 4.4], "rb": [0.34, 0.56],
			"leaf": [0x6aa898, 0x78b4a4, 0x5e9c8c, 0x88c0b0], "bark": [0x9aa8a0, 0xa6b2aa, 0x8e9c94],
			"card": "card.sage", "bset": "bark.smooth",
			"lean": [70, 82], "lmax": 0.15, "cp": 0.85, "n": 9, "droop": 0.0, "lk": 1.45, "puffs": true, "pale": true},
		"cloudpad": {"name": "Cloud-pad tree", "habit": "spread", "H": [5.0, 9.0], "R": [2.2, 3.6], "rb": [0.17, 0.30], "boughs": 5,
			"leaf": [0x8a9a5c, 0x96a468, 0x7e8e52, 0xa2ae74], "bark": [0xc8b494, 0xbca888, 0xd4c0a0],
			"card": "card.sage", "bset": "bark.carved", "untinted_bark": true, "bark_lift": 1.15, "btile": 0.9,
			"lean": [48, 66], "bole": 1.4, "forks": 1, "twigs": 1, "droop": 0.0, "lk": 1.15, "flat": true, "pads": true, "s_bole": true},
		"mossball": {"name": "Moss-ball tree", "habit": "spread", "H": [7.0, 13.0], "R": [3.5, 6.0], "rb": [0.30, 0.55], "boughs": 5,
			"leaf": [0xa6c45e, 0xb0cc68, 0x98b852, 0xbcd47c], "bark": [0x6a5a50, 0x76665a, 0x5e4e46],
			"card": "card.sage", "bset": "bark.whorled", "bark_con": 1.4,
			"lean": [34, 52], "bole": 1.2, "forks": 3, "twigs": 1, "droop": 0.0, "lk": 1.3, "lmode": 3, "puff": 6},
		"bellpod": {"name": "Bell-pod willow", "habit": "weep", "H": [4.0, 8.0], "R": [3.0, 5.0], "rb": [0.25, 0.45], "boughs": 6,
			"leaf": [0xcfe0d4, 0xd8e8dc, 0xc4d8ca, 0xdcecd8], "bark": [0xd0a0a8, 0xdcb0b8],
			"card": "card.beads.bell", "leaf_cells": 1, "untinted_leaf": true, "leaf_lift": 1.05, "hang": true, "bset": "bark.smooth",
			"lean": [38, 56], "bole": 1.1, "forks": 2, "twigs": 1, "droop": -0.18, "lk": 1.0, "pale": true,
			"strands": [2, 3, 1.3, 0.36, 0.42, 4], "ribbon_w": 0.24, "lmode": 1},
		"lattice": {"name": "Lattice tree", "habit": "spread", "H": [13.0, 19.0], "R": [9.0, 13.0], "rb": [1.20, 1.70], "boughs": 6,
			"leaf": [0x9cc49a, 0xa8c0dc, 0x8eb890, 0xb4c8e4], "bark": [0xa09484, 0xaca090, 0x948878],
			"card": "card.sage", "bset": "bark.smooth",
			"lean": [46, 62], "bole": 2.2, "forks": 2, "twigs": 1, "droop": 0.0, "lk": 1.3, "flat": true, "pads": true, "lattice_bole": true, "pale": true},
		"chalice": {"name": "Chalice tree", "habit": "spread", "H": [16.0, 30.0], "R": [6.0, 11.0], "rb": [0.70, 1.20], "boughs": 6,
			"leaf": [0x8ec7c0, 0x9fd2cb, 0x7ab8b0, 0xb0dcd6], "bark": [0xd8e4e2, 0xe4ecea, 0xc8d8d6],
			"card": "card.sage", "bset": "bark.smooth",
			"lean": [76, 86], "bole": 6.5, "forks": 1, "twigs": 1, "droop": -0.02, "lk": 1.35, "flat": true, "pads": true, "pale": true,
			"bottle": [1.45, 1.15, 1.0, 0.92, 0.88, 1.15],
			"strands": [1, 2, 1.5, 0.42, 0.45, 4], "ribbon_w": 0.12, "hang": true},
		"bamboo": {"name": "Jade bamboo", "habit": "culms", "H": [10.0, 20.0], "R": [1.5, 3.0], "rb": [0.07, 0.13], "culms": 8, "nodes": 12,
			"leaf": [0xa9cf9a, 0xb8d8a8, 0x98c088, 0xc4e0b6], "bark": [0x6ca464, 0x7cb472, 0x5c9054],
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "btile": 0.65, "lk": 1.1, "pale": true, "leaf_roughness": 0.84},

		# --- oh_flora.gd's 5-stage woody species (same valley) ---
		"rift_larch": {"name": "Golden rift larch", "habit": "cone", "tip": true, "H": [8.5, 14.0], "R": [2.2, 3.8], "rb": [0.20, 0.34],
			"leaf": [0xe8b848, 0xd8a034, 0xf0c858, 0xc89228], "bark": [0x7a6250, 0x6a5444],
			"card": "card.larch", "bset": "bark.larch", "btile": 1.8, "bark_con": 1.25,
			"leaf_roughness": 0.88, "shader_over": {"leaf_specular": 0.18},
			"lean": [68, 82], "lmax": 0.19, "cp": 0.80, "n": 14, "droop": -0.08, "lk": 1.2, "pale": true},
		"shangri_cherry": {"name": "Shangri-La cherry", "habit": "spread", "H": [6.0, 9.5], "R": [3.2, 5.2], "rb": [0.24, 0.40], "boughs": 6,
			"leaf": [0xffb8cc, 0xffccdc, 0xf8a4be, 0xffdce6], "bark": [0x5a4a48, 0x66544e, 0x4e403e],
			"card": "card.blossom.cherry", "leaf_cells": 1, "leaf_uv_mode": 1, "bset": "bark.cherry", "btile": 1.6,
			"lean": [44, 60], "bole": 1.0, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.75, "puff": 2, "lum": 1.25, "pale": true},
		"jade_bamboo": {"name": "Jade bamboo", "habit": "culms", "H": [7.0, 11.5], "R": [1.5, 2.8], "rb": [0.055, 0.095], "culms": 7, "nodes": 10,
			"leaf": [0xa9cf9a, 0xb8d8a8, 0x98c088, 0xc4e0b6], "bark": [0xa9cf9a, 0xb8d8a8, 0x98c088],
			"card": "card.bamboo.giant", "bset": "bark.bamboo.jade", "btile": 0.65, "lk": 1.1, "pale": true, "leaf_roughness": 0.84},
		"temple_cedar": {"name": "Temple cedar", "habit": "cone", "tip": true, "H": [10.0, 16.5], "R": [2.6, 4.2], "rb": [0.28, 0.46],
			"leaf": [0x2e5a34, 0x366a3c, 0x2a5030, 0x3e7244], "bark": [0x6a4a3c, 0x5e4236, 0x785248],
			"card": "card.spruce", "bset": "bark.cedar.red", "btile": 2.0, "bark_con": 1.25,
			"leaf_roughness": 0.90, "shader_over": {"leaf_specular": 0.16},
			"lean": [74, 86], "lmax": 0.16, "cp": 0.78, "n": 14, "droop": -0.04, "lk": 1.15},
	}


static func keys() -> Array:
	var k: Array = _species_table().keys()
	k.sort()
	return k


static func species_record(key: String) -> Dictionary:
	return (_species_table().get(key, {}) as Dictionary)


static func _mean_of(set_id: String) -> Vector3:
	if MEAN.has(set_id):
		return MEAN[set_id]
	if KLX.MEAN.has(set_id):
		return KLX.MEAN[set_id]
	return Vector3(0.3, 0.3, 0.3)


static func _tint(set_id: String, hexes: Array, lo: float, hi: float) -> Color:
	var m := _mean_of(set_id)
	var t := KLX._mean_lin(hexes)
	var k := Vector3(clampf(t.x / maxf(m.x, 0.01), lo, hi), clampf(t.y / maxf(m.y, 0.01), lo, hi), clampf(t.z / maxf(m.z, 0.01), lo, hi))
	return Color(k.x, k.y, k.z).linear_to_srgb()


static func _f(x: float) -> String:
	return "%.3f" % x


## Adjusts a mature species record into one of the five growth stages (growth rules, never uniform scaling).
## Shared by lplant_opal.gd so both biomes follow the exact same ecological progression.
static func stage_record(base_S: Dictionary, stage: String) -> Dictionary:
	var S := base_S.duplicate(true)
	var stg := stage if STAGES.has(stage) else "mature"
	var H0 := float(S["H"][0])
	var H1 := float(S["H"][1])
	var R0 := float(S["R"][0])
	var R1 := float(S["R"][1])
	var rb0 := float(S["rb"][0])
	var rb1 := float(S["rb"][1])
	var Hm := 0.5 * (H0 + H1)
	var Rm := 0.5 * (R0 + R1)
	var lean: Array = S.get("lean", [35, 50])
	S["leaf_hm"] = Hm
	S["stage"] = stg
	match stg:
		"seedling":
			var lo0 := maxf(0.42, Hm * 0.12)
			var hi0 := maxf(lo0 + 0.14, minf(Hm * 0.18, Hm * 0.24))
			S["H"] = [lo0, hi0]
			var rl0 := maxf(0.24, Rm * 0.14)
			S["R"] = [rl0, maxf(rl0 + 0.12, Rm * 0.22)]
			S["rb"] = [maxf(0.018, rb0 * 0.14), maxf(0.028, rb1 * 0.16)]
			S["flare"] = 1.0
			S["leaf_hm"] = Hm * 0.62
			S["boughs"] = mini(2, int(S.get("boughs", 5)))
			S["forks"] = 0
			S["twigs"] = 0
			S["lean"] = [float(lean[0]) * 0.55, float(lean[1]) * 0.60]
			S["n"] = maxi(3, int(round(float(S.get("n", 12)) * 0.24)))
			S["culms"] = 2
			S["nodes"] = 5
			S["stems"] = 1
			S.erase("beards")
			S.erase("aerial_roots")
			S.erase("strands")
			S.erase("bottle")
			S.erase("puff")
			S.erase("lattice_bole")
			S.erase("browse_y")
			S.erase("fruit")
			S.erase("s_bole")
			S.erase("dome_cap")
			if S.has("trunk_lower_band"):
				if bool(S.get("lower_band_harvest", false)):
					S.erase("trunk_lower_band")
				else:
					var tlb0: Color = S["trunk_lower_band"]
					S["trunk_lower_band"] = Color(tlb0.r, tlb0.g, tlb0.b, tlb0.a * (0.5 * (lo0 + hi0)) / maxf(Hm, 0.5))
			if str(S.get("habit", "")) == "stems":
				S["habit"] = "spread"
		"sapling":
			var lo1 := maxf(0.95, Hm * 0.30)
			var hi1 := maxf(lo1 + 0.22, Hm * 0.40)
			S["H"] = [lo1, hi1]
			var rl1 := maxf(0.55, Rm * 0.28)
			S["R"] = [rl1, maxf(rl1 + 0.25, Rm * 0.38)]
			S["rb"] = [maxf(0.04, rb0 * 0.28), maxf(0.06, rb1 * 0.32)]
			S["flare"] = 1.06
			S["leaf_hm"] = Hm * 0.80
			S["boughs"] = maxi(3, int(round(float(S.get("boughs", 6)) * 0.55)))
			S["forks"] = maxi(1, int(S.get("forks", 3)) - 2)
			S["twigs"] = maxi(1, int(S.get("twigs", 2)) - 1)
			S["lean"] = [float(lean[0]) * 0.72, float(lean[1]) * 0.78]
			S["n"] = maxi(5, int(round(float(S.get("n", 12)) * 0.45)))
			S["culms"] = maxi(3, int(round(float(S.get("culms", 7)) * 0.55)))
			S["nodes"] = 8
			S["stems"] = 1
			S.erase("beards")
			S.erase("aerial_roots")
			S.erase("bottle")
			S.erase("lattice_bole")
			S.erase("browse_y")
			S.erase("fruit")
			if S.has("trunk_lower_band"):
				if bool(S.get("lower_band_harvest", false)):
					S.erase("trunk_lower_band")
				else:
					var tlb1: Color = S["trunk_lower_band"]
					S["trunk_lower_band"] = Color(tlb1.r, tlb1.g, tlb1.b, tlb1.a * (0.5 * (lo1 + hi1)) / maxf(Hm, 0.5))
			if S.has("strands"):
				var st_a: Array = (S["strands"] as Array).duplicate()
				st_a[3] = float(st_a[3]) * 0.55
				S["strands"] = st_a
		"juvenile":
			var lo2 := Hm * 0.58
			var hi2 := maxf(lo2 + 0.35, minf(H0 * 0.94, Hm * 0.72) if H0 * 0.94 > lo2 + 0.1 else Hm * 0.70)
			S["H"] = [lo2, hi2]
			S["R"] = [R0 * 0.56, R1 * 0.62]
			S["rb"] = [rb0 * 0.56, rb1 * 0.60]
			S["flare"] = 1.22
			S["leaf_hm"] = Hm * 0.94
			S["boughs"] = maxi(3, int(S.get("boughs", 6)) - 1)
			S["forks"] = maxi(1, int(S.get("forks", 3)) - 1)
			S["lean"] = [float(lean[0]) * 0.88, float(lean[1]) * 0.90]
			S["n"] = maxi(7, int(round(float(S.get("n", 12)) * 0.72)))
			S["culms"] = maxi(5, int(round(float(S.get("culms", 7)) * 0.78)))
			S["nodes"] = 10
			S["stems"] = 1
			S.erase("fruit")
			if S.has("browse_y"):
				S["browse_y"] = minf(float(S["browse_y"]) * 0.52, lo2 * 0.55)
			if S.has("trunk_lower_band"):
				var tlb2: Color = S["trunk_lower_band"]
				S["trunk_lower_band"] = Color(tlb2.r, tlb2.g, tlb2.b, tlb2.a * (0.5 * (lo2 + hi2)) / maxf(Hm, 0.5))
		"veteran":
			S["H"] = [H1 * 1.04, H1 * 1.18]
			S["R"] = [R0 * 1.16, R1 * 1.26]
			S["rb"] = [rb0 * 1.32, rb1 * 1.38]
			S["flare"] = 1.75
			S["boughs"] = int(S.get("boughs", 6)) + 1
			S["culms"] = int(S.get("culms", 7)) + 2
			S["nodes"] = int(S.get("nodes", 12)) + 1
			if int(S.get("stems", 1)) > 1:
				S["stems"] = int(S["stems"]) + 1
			if str(S.get("habit", "")) != "dragon":
				S["jin"] = true
		_:
			S["flare"] = 1.45
	if bool(S.get("no_leaves", false)) and (stg == "mature" or stg == "veteran"):
		S["jin"] = true
	if S.has("bottle") and (stg == "juvenile" or stg == "mature" or stg == "veteran"):
		S["flare"] = 1.08 if stg == "veteran" else float(S.get("flare_over", 1.0))
	return S


## Build the complete KLPLANT preset dict for an Oidong/High-Rift species and growth stage.
static func preset(key: String, stage: String = "mature", far := false) -> Dictionary:
	var tbl := _species_table()
	if not tbl.has(key):
		return {}
	var stg := stage if STAGES.has(stage) else "mature"
	var S := KLX.leafy("oi." + key, stage_record(tbl[key] as Dictionary, stg), far)
	return build_from_record(S, "oi." + key + ("" if stg == "mature" else ("@" + stg)), key)


## Shared builder turning any staged species record into a KLPLANT preset (used by lplant_opal.gd too).
static func build_from_record(S: Dictionary, pname: String, sp_key: String) -> Dictionary:
	var habit := str(S["habit"])
	var pr: Dictionary
	if habit == "culms":
		pr = _culms(S)
	elif habit == "cone" or habit == "column":
		pr = _cone(S)
	elif habit == "dragon":
		pr = _dragon(S)
	elif habit == "krumm":
		pr = _krumm(S)
	elif habit == "helix":
		pr = _helix(S)
	else:
		pr = _spread(S, habit)
	pr["name"] = pname
	pr["species"] = sp_key
	pr["stage"] = str(S.get("stage", "mature"))
	pr["fit_h"] = S["H"]
	pr["fit_r"] = S["R"]
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	pr["lod_r_k"] = clampf(Hm / 7.0, 0.55, 4.0)
	pr["r_root"] = lerpf(float(S["rb"][0]), float(S["rb"][1]), 0.5) * 0.78
	pr["flare"] = float(S.get("flare", 1.45))
	pr["leaf"] = S["card"]
	pr["leaf_cells"] = int(S.get("leaf_cells", 9))
	pr["bark"] = S["bset"]
	if S.has("bark_n"):
		pr["bark_n"] = S["bark_n"]
	if S.has("bark_con"):
		pr["bark_con"] = float(S["bark_con"])
	if S.has("bark_sat"):
		pr["bark_sat"] = float(S["bark_sat"])
	if S.has("cells"):
		pr["leaf_cell_list"] = S["cells"]
	if S.has("btile"):
		pr["bark_tile"] = float(S["btile"])
	if S.has("ribbon_w"):
		pr["ribbon_w"] = float(S["ribbon_w"])
	if bool(S.get("nacre_caps", false)):
		pr["nacre_caps"] = true
		pr["nacre_stems"] = int(S.get("stems", 1))
		pr["nacre_tiers"] = int(S.get("n", 3))
	if bool(S.get("no_leaves", false)):
		pr["no_leaves"] = true
	if S.has("browse_y"):
		pr["browse_y"] = float(S["browse_y"])
	if S.has("dome_cap"):
		pr["dome_cap"] = S["dome_cap"]
	if S.has("aerial_roots") or S.has("prop_roots") or S.has("buttress_roots"):
		pr["clamp_roots_y0"] = true
	if S.has("fruit"):
		pr["fruit"] = S["fruit"]
	pr["neutral_rand"] = true

	var pale := bool(S.get("pale", false))
	var sh: Dictionary = pr.get("shader", {}).duplicate()
	if S.has("leaf_tint_lin"):
		var ll: Color = S["leaf_tint_lin"]
		sh["leaf_tint"] = Color(ll.r, ll.g, ll.b).linear_to_srgb()
	elif bool(S.get("untinted_leaf", false)):
		var lk_l := float(S.get("leaf_lift", 1.0))
		sh["leaf_tint"] = Color(lk_l, lk_l, lk_l)
	else:
		sh["leaf_tint"] = _tint(str(S["card"]), S["leaf"], 0.10, 3.6)
	var is_hang: bool = bool(S["hang"]) if S.has("hang") else (TOP_STEM_CARDS.has(str(S["card"])) or KLX.stem_on_top(str(S["card"])))
	if is_hang:
		sh["leaf_flip_v"] = false
	if int(S.get("leaf_uv_mode", 0)) > 0:
		sh["leaf_uv_mode"] = int(S["leaf_uv_mode"])
	if S.has("lum"):
		var lm := float(S["lum"])
		var lt0: Color = sh["leaf_tint"]
		sh["leaf_tint"] = Color(lt0.r * lm, lt0.g * lm, lt0.b * lm)
	if S.has("bark_tint_lin"):
		var bl: Color = S["bark_tint_lin"]
		sh["trunk_tint"] = Color(bl.r, bl.g, bl.b).linear_to_srgb()
	elif bool(S.get("untinted_bark", false)):
		var bk_l := float(S.get("bark_lift", 1.0))
		sh["trunk_tint"] = Color(bk_l, bk_l, bk_l)
	else:
		sh["trunk_tint"] = _tint(str(S["bset"]), S["bark"], 0.28, 3.2)
	if S.has("leaf_irid"):
		var li: Color = S["leaf_irid"]
		sh["leaf_irid"] = Vector4(li.r, li.g, li.b, li.a)
	if S.has("trunk_irid"):
		var ti: Color = S["trunk_irid"]
		sh["trunk_irid"] = Vector4(ti.r, ti.g, ti.b, ti.a)
	if S.has("trunk_lower_band"):
		var tlb: Color = S["trunk_lower_band"]
		sh["trunk_lower_band"] = Vector4(tlb.r, tlb.g, tlb.b, tlb.a)
	var lt: Color = sh["leaf_tint"]
	sh["scatter_tint"] = Color(lt.r * 1.08, lt.g * 1.08, lt.b * 1.0)
	sh["scattering_exposure"] = 2.25 if pale else 1.75
	sh["edge_scattering_minimum_power"] = 0.34 if pale else 0.28
	sh["leaf_roughness"] = float(S.get("leaf_roughness", 0.86))
	sh["leaf_specular"] = float(S.get("leaf_specular", 0.22))
	if str(S["card"]) == "card.blossom":
		sh["leaf_alpha_scissors_threshold"] = 0.50
	if S.has("shader_over"):
		var so: Dictionary = S["shader_over"]
		for sk: String in so.keys():
			sh[sk] = so[sk]
	pr["shader"] = sh
	pr.erase("bark_tint")
	pr.erase("tint")
	return pr


static func _spread(S: Dictionary, habit: String) -> Dictionary:
	var n := int(S.get("boughs", 6))
	var lean: Array = S["lean"]
	var forks := int(S.get("forks", 3))
	var tw := int(S.get("twigs", 2))
	var droop := float(S.get("droop", 0.0))
	var Hm_leaf := float(S.get("leaf_hm", lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)))
	var lf_a := clampf(0.30 + 0.028 * Hm_leaf, 0.32, 1.35) * float(S.get("lk", 1.0))
	var lf := "rr(%s,%s,20)" % [_f(lf_a * 0.8), _f(lf_a * 1.15)]
	var weep := habit == "weep"
	var bole := float(S.get("bole", 1.0))
	var lmode := int(S.get("lmode", 0))
	var LF := ("L(%s, %d)" % [lf, lmode]) if lmode != 0 else ("L(%s)" % lf)
	var tipx := ""
	for _i in range(int(S.get("puff", 0))):
		tipx += " " + LF
	var st: Array = S.get("strands", [])
	var bd: Array = S.get("beards", [])
	var ar: Array = S.get("aerial_roots", [])
	var prop_r: Array = S.get("prop_roots", [])
	var but_r: Array = S.get("buttress_roots", [])
	var has_ht := _has_horiz_tufts(S)
	var pads := bool(S.get("pads", false)) or has_ht
	var umbrella := bool(S.get("umbrella", false))
	var jin := bool(S.get("jin", false))
	var Hm_cur := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	if not st.is_empty():
		tipx += " W(l)"
	var ax := ""
	var has_lean_yaw := S.has("lean_yaw")
	var lean_yaw := float(S.get("lean_yaw", 0.0))
	var trunk_lean := float(S.get("trunk_lean", 0.0))
	var bare_crown := bool(S.get("bare_crown", false))
	if bool(S.get("lattice_bole", false)):
		# Openwork helical lattice trunk converging at the crown collar before forking into saucer limbs
		var k := 8
		var d := bole * 0.42
		var r_lat := maxf(0.35, float(S["rb"][0]) * 0.85)
		for i in range(6):
			var dir_tw := 26.0 if (i % 2 == 0) else -26.0
			ax += "[ ~(%s) &(90) f(%s) ^(90) +(%s) " % [_f(60.0 * i), _f(r_lat), _f(dir_tw * 0.65)]
			for _j in range(k):
				ax += "F(%s) ~(%s) " % [_f(d), _f(dir_tw)]
			ax += "$ &(rr(%s,%s,%d)) B(rr(1.6,2.0,%d), 0) ] " % [_f(float(lean[0])), _f(float(lean[1])), 50 + i, 60 + i]
	elif habit == "stems" and bool(S.get("braid", false)):
		var k2 := 10
		var d2 := bole * 0.26
		for i in range(3):
			ax += "[ ~(%s) &(90) f(%s) ^(90) +(30) " % [_f(120.0 * i), _f(d2 * 0.966)]
			for _j in range(k2):
				ax += "F(%s) ~(30) " % _f(d2)
			ax += "$ &(rr(%s,%s,%d)) B(rr(1.4,1.7,%d), 0) ] " % [_f(float(lean[0])), _f(float(lean[1])), 50 + i, 60 + i]
	elif habit == "stems":
		for i in range(n):
			ax += "[ /(%s + rr(-20,20,%d)) &(rr(%s,%s,%d)) F(%s) B(rr(1.5,1.9,%d), 0) ] " % [_f(360.0 * i / maxi(1, n)), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, _f(bole * 0.6), 10 * i + 13]
	else:
		var bt: Array = S.get("bottle", [])
		var r_tip_est := clampf(0.008 * maxf(1.0, Hm_cur / 14.0), 0.005, 0.018)
		var but_s := ""
		var but_start := 0.25
		if not but_r.is_empty():
			var br_cnt := maxi(4, int(but_r[0]))
			but_start = clampf(float(but_r[1]), 0.14, 0.45)
			var br_span := float(but_r[2])
			var br_tf := float(but_r[3])
			var br_k := clampf(float(S["rb"][0]) * br_tf / maxf(0.005, r_tip_est), 5.0, 28.0)
			var br_k2 := maxf(3.8, br_k * 0.90)
			var br_k3 := maxf(3.0, br_k * 0.80)
			var br_seg := maxf(0.65, maxf(bole * but_start * 0.72, br_span * 0.45))
			for bri in range(br_cnt):
				var bra := fmod(360.0 * float(bri) / float(br_cnt), 360.0)
				but_s += "[ /(%s + rr(-12,12,%d)) &(rr(124,136,%d)) Q(0.0) !(%s) F(%s) !(%s) F(%s) !(%s) F(%s) F(%s) ] " % [
					_f(bra), 300 + bri * 5 + 1, 300 + bri * 5 + 2,
					_f(br_k), _f(br_seg), _f(br_k2), _f(br_seg), _f(br_k3), _f(br_seg), _f(br_seg),
				]
		if bool(S.get("s_bole", false)):
			ax = "F(%s) &(rr(18,28,2)) F(%s) ^(rr(24,36,3)) /(rr(60,120,4)) F(%s) " % [_f(bole * 0.36), _f(bole * 0.36), _f(bole * 0.38)]
		elif has_lean_yaw:
			ax = "~(%s) F(%s) &(%s) F(%s) &(%s) F(%s) " % [_f(lean_yaw), _f(bole * 0.32), _f(trunk_lean * 0.55), _f(bole * 0.34), _f(trunk_lean * 0.45), _f(bole * 0.34)]
		elif bt.is_empty():
			if not prop_r.is_empty():
				# Stout arched Rhizophora/banyan stilt/prop roots emerging in 2 staggered rings along the lower bole
				var pr_cnt := maxi(4, int(prop_r[0]))
				var pr_start := clampf(float(prop_r[1]), 0.16, 0.72)
				var pr_span := float(prop_r[2])
				var pr_seg := float(prop_r[3])
				var pr_k := clampf(float(S["rb"][0]) * 0.28 / maxf(0.005, r_tip_est), 3.0, 14.0)
				var pr_k_mid := maxf(2.4, pr_k * 0.82)
				var pr_k_fork := maxf(2.0, pr_k * 0.68)
				var y1_f := pr_start
				var y2_f := minf(0.88, pr_start + 0.24)
				var n_r1 := int(ceili(float(pr_cnt) * 0.5))
				var n_r2 := pr_cnt - n_r1
				var pr_arch_out := float(prop_r[4]) if (prop_r.size() >= 5 and float(prop_r[4]) > 0.5) else 0.0
				var emit_ring := func(cnt: int, yaw_off: float, seed_off: int, span_sc: float) -> String:
					var rs := ""
					for ri in range(cnt):
						var ra := fmod(yaw_off + 360.0 * float(ri) / float(maxi(1, cnt)), 360.0)
						var fork_s := ("[ +(rr(18,32,%d)) !(%s) F(%s) F(%s) F(%s) ] " % [seed_off + ri * 7 + 5, _f(pr_k_fork), _f(pr_seg), _f(pr_seg), _f(pr_seg)]) if (ri % 2 == 0) else ""
						if pr_arch_out > 0.5:
							rs += "[ /(%s + rr(-10,10,%d)) &(rr(72,84,%d)) !(%s) F(%s) &(rr(26,36,%d)) !(%s) F(%s) Q(-0.55) &(rr(26,36,%d)) F(%s) F(%s) %sF(%s) F(%s) F(%s) ] " % [
								_f(ra), seed_off + ri * 7 + 1, seed_off + ri * 7 + 2, _f(pr_k), _f(pr_span * pr_arch_out * 0.52 * span_sc),
								seed_off + ri * 7 + 3, _f(pr_k_mid), _f(pr_span * pr_arch_out * 0.44 * span_sc),
								seed_off + ri * 7 + 4, _f(pr_seg), _f(pr_seg), fork_s,
								_f(pr_seg), _f(pr_seg), _f(pr_seg),
							]
						else:
							rs += "[ /(%s + rr(-10,10,%d)) &(rr(62,78,%d)) !(%s) F(%s) Q(-0.78) &(rr(42,56,%d)) !(%s) F(%s) F(%s) %sF(%s) F(%s) F(%s) F(%s) ] " % [
								_f(ra), seed_off + ri * 7 + 1, seed_off + ri * 7 + 2, _f(pr_k), _f(pr_span * 0.42 * span_sc),
								seed_off + ri * 7 + 3, _f(pr_k_mid), _f(pr_seg), _f(pr_seg), fork_s,
								_f(pr_seg), _f(pr_seg), _f(pr_seg), _f(pr_seg),
							]
					return rs
				ax = "F(%s) %sF(%s) %s/(rr(0,360,2)) &(rr(1,5,3)) F(%s) " % [
					_f(bole * y1_f),
					emit_ring.call(n_r1, 0.0, 200, 1.0),
					_f(bole * (y2_f - y1_f)),
					emit_ring.call(n_r2, 180.0 / float(maxi(1, n_r1)), 260, 1.18),
					_f(bole * (1.0 - y2_f)),
				]
			elif but_s != "":
				ax = "F(%s) %sF(%s) /(rr(0,360,2)) &(rr(1,5,3)) F(%s) " % [_f(bole * but_start), but_s, _f(bole * 0.35), _f(bole * maxf(0.15, 0.65 - but_start))]
			else:
				ax = "F(%s) F(%s) /(rr(0,360,2)) &(rr(1,5,3)) F(%s) " % [_f(bole * 0.4), _f(bole * 0.3), _f(bole * 0.3)]
		else:
			var but_idx := clampi(int(round(float(bt.size()) * but_start)) - 1, 0, bt.size() - 1)
			for j in range(bt.size()):
				ax += "!(%s) F(%s) " % [_f(float(bt[j])), _f(bole / float(bt.size()))]
				if but_s != "" and j == but_idx:
					ax += but_s
			ax += "/(rr(0,360,2)) "
		if umbrella:
			for i in range(n):
				ax += "[ /(%s + rr(-8,8,%d)) &(rr(%s,%s,%d)) B(rr(1.65,1.85,%d), 0) ] " % [_f(360.0 * i / maxi(1, n)), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13]
		elif has_lean_yaw:
			var span_l := 150.0
			for i in range(n):
				var yaw_l := (-0.5 * span_l + span_l * (float(i) / float(maxi(1, n - 1)))) if n > 1 else 0.0
				ax += "[ /(%s + rr(-14,14,%d)) &(rr(%s,%s,%d)) B(rr(1.55,1.95,%d), 0) ] " % [_f(yaw_l), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13]
		else:
			for i in range(n):
				ax += "[ /(%s + rr(-18,18,%d)) &(rr(%s,%s,%d)) B(rr(1.55,1.95,%d), 0) ] " % [_f(360.0 * i / maxi(1, n)), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13]
		if jin:
			# Veteran snapped bare deadwood leader spire (no leaves!)
			ax += "[ &(rr(6,16,91)) Q(0.08) F(1.05) +(rr(18,32,92)) F(0.68) [ -(rr(26,44,93)) F(0.42) ] ^(rr(10,20,94)) F(0.46) ]"
		elif bool(S.get("leader", false)):
			ax += "[ &(rr(2,8,90)) B(1.85, 0) ]"
		elif forks > 0 and not umbrella:
			ax += "[ &(rr(14,26,90)) B(1.35, 1) ]"
		if bool(S.get("dome_fill", false)):
			ax += " [ /(rr(30,70,85)) &(rr(14,24,86)) B(rr(1.35,1.60,87), 1) ] [ /(rr(210,250,88)) &(rr(14,24,89)) B(rr(1.35,1.60,90), 1) ]"
	var flat := bool(S.get("flat", false))
	var ck := 0.9 if weep else 0.78
	var tpitch := "^(rr(10,25,16)) " if flat else ""
	var tdroop := "Q(%s) " % _f(droop) if droop != 0.0 else ""
	var b1 := "F(l) [ +(rr(24,40,1)) &(rr(4,16,2)) B(l*0.72, o+1) ] /(rr(110,150,3)) F(l*0.8) [ -(rr(24,40,4)) &(rr(4,16,5)) B(l*0.7, o+1) ] ^(rr(2,10,6)) B(l*0.82, o+1)"
	var b2 := "F(l) /(rr(80,140,7)) [ +(rr(28,44,8)) B(l*0.76, o+1) ] [ -(rr(22,38,9)) ^(rr(0,8,10)) B(l*0.8, o+1) ]"
	if umbrella:
		# Upturned dichotomous Y-candelabra branching (Dracaena cinnabari wide shallow umbrella skeleton)
		b1 = "F(l*0.78) [ +(rr(22,30,1)) ^(rr(12,20,2)) B(l*0.76, o+1) ] [ -(rr(22,30,4)) ^(rr(12,20,5)) B(l*0.76, o+1) ]"
		b2 = "F(l*0.72) /(rr(65,115,7)) [ +(rr(22,30,8)) ^(rr(12,20,11)) B(l*0.74, o+1) ] [ -(rr(22,30,9)) ^(rr(12,20,10)) B(l*0.74, o+1) ]"
	if not bd.is_empty():
		b1 = b1.replace("F(l*0.8) [", "F(l*0.8) [ V(l) ] [")
		b2 = b2.replace("F(l) /(", "F(l) [ V(l) ] /(")
	if not ar.is_empty():
		b1 = b1.replace("F(l*0.8) [", "F(l*0.8) [ R(l) ] [")
		b2 = b2.replace("F(l) /(", "F(l) [ R(l) ] /(")
	var bterm := tdroop + tpitch + "C(l*%s, o)" % _f(0.9 if weep else 0.8)
	var bend := "F(l*0.6)" if bare_crown else ("F(l*0.6) " + LF)
	if pads:
		bterm = "F(l*0.5) P(l)" + (" W(l)" if not st.is_empty() else "")
		bend = "F(l*0.5) P(l)"
	if umbrella:
		bterm = "$(1) ^(rr(8,14,16)) F(l*0.35) P(l)"
		bend = "$(1) ^(rr(8,14,16)) F(l*0.35) P(l)"
	var end := {
		"B(l,o)": bend,
		"C(l,o)": ("F(l*0.6) V(l)" if not bd.is_empty() else "F(l*0.6)") if bare_crown else ("F(l*0.6) [ &(rr(35,55,30)) %s ] %s%s" % [LF, LF, tipx]),
	}
	var strand := func(cnt: int, seg: float, card: String) -> String:
		var s := "[ Q(-0.9) "
		for _j in range(cnt):
			s += "F(l*%s) %s " % [_f(seg), card]
		return s + "]"
	if not st.is_empty():
		var smode := int(st[5]) if st.size() > 5 else 1
		var alts: Array = [{"p": float(st[2]), "then": ""}]
		if smode == 4:
			var rl := Hm_cur * float(st[3])
			var lr := "L(rr(%s,%s,21), 4)" % [_f(rl * 0.7), _f(rl * 1.15)]
			for ns in range(int(st[0]), int(st[1]) + 1):
				var arch := "[ Q(-0.9) "
				for _j in range(ns):
					arch += "F(l*%s) " % _f(float(st[4]))
				alts.append({"p": 1.0, "then": arch + lr + " ]"})
		else:
			var lw := "L(rr(%s,%s,21), 1)" % [_f(lf_a * float(st[3]) * 0.82), _f(lf_a * float(st[3]) * 1.18)]
			for ns in range(int(st[0]), int(st[1]) + 1):
				alts.append({"p": 1.0, "then": strand.call(ns, float(st[4]), lw)})
		end["W(l)"] = alts
	if not bd.is_empty():
		var lv := "L(rr(%s,%s,22), 1)" % [_f(lf_a * float(bd[3]) * 0.8), _f(lf_a * float(bd[3]) * 1.15)]
		var alts2: Array = [{"p": float(bd[2]), "then": ""}]
		for nb in range(int(bd[0]), int(bd[1]) + 1):
			alts2.append({"p": 1.0, "then": strand.call(nb, float(bd[4]), lv)})
		end["V(l)"] = alts2
	if not ar.is_empty():
		var r_tip_ar := clampf(0.008 * maxf(1.0, Hm_cur / 14.0), 0.005, 0.018)
		var ar_k := clampf(float(S["rb"][0]) * float(ar[4]) / maxf(0.005, r_tip_ar), 1.5, 10.0) if (ar.size() >= 5 and float(ar[4]) > 0.0) else 0.55
		var alts_r: Array = [{"p": float(ar[2]), "then": ""}]
		for nr in range(int(ar[0]), int(ar[1]) + 1):
			var rs := "[ Q(-0.9) !(%s) " % _f(ar_k)
			for _jr in range(nr):
				rs += "F(l*%s) " % _f(float(ar[3]))
			alts_r.append({"p": 1.0, "then": rs + "]"})
		end["R(l)"] = alts_r
	if pads and has_ht:
		end["P(l)"] = _horiz_tuft_pad(lf_a, _ht_opts(S))
	elif pads and umbrella:
		var LPU := "L(%s, 2)" % ("rr(%s,%s,23)" % [_f(lf_a * 1.10), _f(lf_a * 1.48)])
		var LCU := "L(%s, 0)" % ("rr(%s,%s,24)" % [_f(lf_a * 0.90), _f(lf_a * 1.22)])
		var pad_u := "$(1) %s " % LPU
		for i in range(10):
			pad_u += "[ +(%s) F(l*0.18) %s F(l*0.14) %s ] " % [_f(36.0 * i + 5.0), LPU, LCU]
		pad_u += "[ ^(90) F(l*0.07) &(90) $(1) %s " % LPU
		for i in range(6):
			pad_u += "[ +(%s) F(l*0.14) %s ] " % [_f(60.0 * i + 20.0), LPU]
		pad_u += "] [ ^(90) F(l*0.10) %s %s ]" % [LCU, LPU]
		end["P(l)"] = pad_u
	elif pads:
		var LP := "L(%s, 2)" % ("rr(%s,%s,23)" % [_f(lf_a * 1.15), _f(lf_a * 1.55)])
		var pad := "$(1) %s " % LP
		for i in range(9):
			pad += "[ +(%s) F(l*0.2) %s F(l*0.16) %s ] " % [_f(40.0 * i + 7.0), LP, LP]
		pad += "[ ^(90) F(l*0.1) &(90) $(1) %s " % LP
		for i in range(6):
			pad += "[ +(%s) F(l*0.15) %s ] " % [_f(60.0 * i + 25.0), LP]
		pad += "] [ ^(90) F(l*0.18) %s %s ]" % [LP, LP]
		end["P(l)"] = pad
	return {
		"axiom": ax,
		"angle": 30.0,
		"tropism": S.get("tropism", Vector3.UP),
		"tropism_e": float(S.get("tropism_e", 0.03)),
		"r_tip": clampf(0.008 * maxf(1.0, Hm_cur / 14.0), 0.005, 0.018),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": maxi(2, forks + tw + 3),
		"max_modules": 36000,
		"bark_tile": 1.8,
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 1.0,
		"leaf_lift": 0.3,
		"leaf_out": 0.55,
		"leaf_fold": 0.1,
		"leaf_sphere_n": 0.6,
		"wind_power": 0.12,
		"rules": {
			"B(l,o)": [
				{"if": "o < %d" % forks, "p": 0.55, "then": b1},
				{"if": "o < %d" % forks, "p": 0.45, "then": b2},
				{"if": "o >= %d" % forks, "then": bterm},
			],
			"C(l,o)": [
				{"if": "o < %d" % (forks + tw), "p": 0.6, "then": "F(l)%s /(137.5) [ +(rr(25,45,13)) C(l*0.72, o+1) ] C(l*%s, o+1)" % [("" if bare_crown else (" [ &(rr(30,55,12)) %s ]" % LF)), _f(ck)]},
				{"if": "o < %d" % (forks + tw), "p": 0.4, "then": "F(l) [ -(rr(25,45,14)) C(l*0.7, o+1) ] /(137.5)%s C(l*%s, o+1)" % [("" if bare_crown else (" [ ^(rr(20,40,15)) %s ]" % LF)), _f(ck + 0.02)]},
				{"if": "o >= %d" % (forks + tw), "then": ("F(l)" + (" V(l)" if not bd.is_empty() else "")) if bare_crown else ("F(l) %s%s" % [LF, tipx])},
			],
		},
		"end": end,
	}


static func _cone(S: Dictionary) -> Dictionary:
	var N := int(S.get("n", 14))
	var lean: Array = S["lean"]
	var lm := float(S.get("lmax", 0.22)) * float(N)
	var cp := float(S.get("cp", 0.8))
	var droop := float(S.get("droop", -0.05))
	var Hm_leaf := float(S.get("leaf_hm", lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)))
	var Hm_cur := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.30 + 0.028 * Hm_leaf, 0.32, 1.35) * float(S.get("lk", 1.0))
	var lf := "rr(%s,%s,20)" % [_f(lf_a * 0.8), _f(lf_a * 1.15)]
	var has_ht := _has_horiz_tufts(S)
	var pads := bool(S.get("pads", false)) or has_ht
	var puffs := bool(S.get("puffs", false))
	var jin := bool(S.get("jin", false))
	var cone_spire := bool(S.get("cone_spire", false))
	var st: Array = S.get("strands", [])
	# tip: a cone whose twigs shorten with the bough that bears them, so its crown runs out into a point (2026-12-27; lplant_xanadu.gd _flame says why; --old-conifers)
	var tip := bool(S.get("tip", false)) and not cone_spire and not OS.get_cmdline_user_args().has("--old-conifers")
	var sl_floor := 0.08 if cone_spire else (0.18 if tip else 0.35)
	var sl := "(%s * pow(1.0 - o / %s, %s) + %s)" % [_f(lm), _f(float(maxi(1, N))), _f(cp), _f(sl_floor)]
	var lf_s := ("rr(%s,%s,20) * clamp(0.46 + 0.54 * l / %s, 0.44, 1.15)" % [_f(lf_a * 0.8), _f(lf_a * 1.15), _f(maxf(0.1, lm))]) if cone_spire else lf
	var lf_top := _f(lf_a * 0.52) if cone_spire else lf
	if tip:
		lf_s = "%s * min(1.0, 0.30 + 0.9 * l / (pow(0.53, o) * %s))" % [lf, _f(maxf(0.1, lm))]
		lf_top = _f(lf_a * 0.42)
	var la := "rr(%s,%s,%%d)" % [_f(float(lean[0])), _f(float(lean[1]))]
	var stems := int(S.get("stems", 1))
	var ax := ""
	if stems > 1:
		for i in range(stems):
			ax += "[ /(%s) &(rr(5,12,%d)) F(1.2) T(1, 0) ] " % [_f(360.0 * i / float(stems)), 40 + i]
	else:
		ax = "F(1.0) F(0.8) /(rr(0,360,2)) T(1, 0)"
	var arm_sym := "P(%s)" % sl if pads else ("U(%s)" % sl if puffs else ("S(%s, 0)" % sl))
	var node := "F(l) [ &(%s) %s ] /(rr(100,140,2)) [ &(%s) %s ] /(rr(100,140,4)) [ &(%s) %s ] /(rr(20,50,6)) T(l*0.985, o+1)" % [la % 1, arm_sym, la % 3, arm_sym, la % 5, arm_sym]
	if cone_spire and not pads and not puffs:
		node = "F(l) [ &(%s) %s ] /(rr(78,102,2)) [ &(%s) %s ] /(rr(78,102,4)) [ &(%s) %s ] /(rr(78,102,6)) [ &(%s) %s ] /(rr(18,42,8)) T(l*0.985, o+1)" % [la % 1, arm_sym, la % 3, arm_sym, la % 5, arm_sym, la % 7, arm_sym]
	var top_rule := "F(l*0.6) [ &(22) F(l*0.85) [ -(28) F(l*0.42) ] ] [ -(28) L(%s) ]" % lf_top if jin else (
		("F(l*0.7) [ &(22) L(%s) ] /(120) [ &(22) L(%s) ] /(120) [ &(22) L(%s) ] F(l*0.5) L(%s)" % [lf_top, lf_top, lf_top, lf_top]) if cone_spire
		else ("F(l*0.6) L(%s) [ &(30) L(%s) ]" % [lf_top, lf_top])
	)
	var w_tag := " W(l)" if not st.is_empty() else ""
	var rules := {
		"T(l,o)": [
			{"if": "o < %d" % N, "then": node},
			{"if": "o >= %d" % N, "then": top_rule},
		],
		"S(l,o)": [
			{"if": "o < 2", "then": "Q(%s) F(l*0.45) [ &(rr(30,50,7)) L(%s) ] [ +(rr(30,50,8)) S(l*0.5, o+1) ] [ -(rr(30,50,9)) S(l*0.5, o+1) ] F(l*0.4) [ ^(rr(30,50,10)) L(%s) ] S(l*0.55, o+1)" % [_f(droop), lf_s, lf_s]},
			{"if": "o >= 2", "then": "F(l*0.6) L(%s)%s [ +(35) L(%s) ] [ -(35) L(%s) ]" % [lf_s, w_tag, lf_s, lf_s]},
		],
	}
	var end := {
		"T(l,o)": "F(l) L(%s)" % lf_top,
		"S(l,o)": "F(l*0.5) L(%s)%s" % [lf_s, w_tag],
	}
	if pads and has_ht:
		end["P(l)"] = _horiz_tuft_pad(lf_a, _ht_opts(S))
	elif pads:
		var LP := "L(%s, 2)" % ("rr(%s,%s,23)" % [_f(lf_a * 1.15), _f(lf_a * 1.55)])
		var pad := "F(l*0.55) $(1) %s " % LP
		for i in range(6):
			pad += "[ +(%s) F(l*0.24) %s ] " % [_f(60.0 * i + 10.0), LP]
		pad += "[ ^(90) F(l*0.12) %s ]" % LP
		end["P(l)"] = pad
	if puffs:
		var LU := "L(%s, 3)" % ("rr(%s,%s,24)" % [_f(lf_a * 1.3), _f(lf_a * 1.75)])
		var pf := "F(l*0.45) "
		for _i in range(5):
			pf += "%s " % LU
		end["U(l)"] = pf
	if not st.is_empty():
		var smode := int(st[5]) if st.size() > 5 else 1
		var alts: Array = [{"p": float(st[2]), "then": ""}]
		if smode == 4:
			var rl := Hm_cur * float(st[3])
			var lr := "L(rr(%s,%s,21), 4)" % [_f(rl * 0.7), _f(rl * 1.15)]
			for ns in range(int(st[0]), int(st[1]) + 1):
				var arch := "[ Q(-0.9) "
				for _j in range(ns):
					arch += "F(l*%s) " % _f(float(st[4]))
				alts.append({"p": 1.0, "then": arch + lr + " ]"})
		else:
			var lw := "L(rr(%s,%s,21), 1)" % [_f(lf_a * float(st[3]) * 0.82), _f(lf_a * float(st[3]) * 1.18)]
			for ns in range(int(st[0]), int(st[1]) + 1):
				var s_str := "[ Q(-0.9) "
				for _j in range(ns):
					s_str += "F(l*%s) %s " % [_f(float(st[4])), lw]
				alts.append({"p": 1.0, "then": s_str + "]"})
		end["W(l)"] = alts
	return {
		"axiom": ax,
		"angle": 30.0,
		"tropism": S.get("tropism", Vector3.UP),
		"tropism_e": float(S.get("tropism_e", 0.06)),
		"r_tip": clampf(0.008 * maxf(1.0, Hm_cur / 9.0), 0.008, 0.017),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": N + 5,
		"max_modules": 38000,
		"bark_tile": 1.8,
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 1.0,
		"leaf_lift": 0.3,
		"leaf_out": 0.5,
		"leaf_fold": 0.12,
		"leaf_sphere_n": 0.4,
		"wind_power": 0.1,
		"rules": rules,
		"end": end,
	}


## Dragon habit: dense alternating-plane dichotomous Y-branching basket (Dracaena cinnabari mushroom dome).
static func _dragon(S: Dictionary) -> Dictionary:
	var n := int(S.get("boughs", 4))
	var lean: Array = S.get("lean", [38, 48])
	var bole := float(S.get("bole", 2.4))
	var forks := int(S.get("forks", 5))
	var Hm_leaf := float(S.get("leaf_hm", lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)))
	var Hm_cur := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.32 + 0.032 * Hm_leaf, 0.34, 1.45) * float(S.get("lk", 1.0))
	var LR := "L(rr(%s,%s,23), 0)" % [_f(lf_a * 0.85), _f(lf_a * 1.18)]
	var LT := "L(rr(%s,%s,24), 3)" % [_f(lf_a * 0.78), _f(lf_a * 1.10)]
	var ax := "F(%s) F(%s) /(rr(0,360,2)) &(rr(1,4,3)) F(%s) " % [_f(bole * 0.36), _f(bole * 0.34), _f(bole * 0.30)]
	for i in range(n):
		ax += "[ /(%s + rr(-10,10,%d)) &(rr(%s,%s,%d)) B(rr(1.05,1.20,%d), 0) ] " % [
			_f(360.0 * float(i) / float(maxi(1, n))), 10 * i + 11,
			_f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13
		]
	var split := "F(l) /(90 + rr(-20,20,7)) [ +(rr(24,32,1)) ^(rr(4,12,2)) B(l*0.80, o+1) ] [ -(rr(24,32,4)) ^(rr(4,12,5)) B(l*0.80, o+1) ]"
	var rosette := "$(1) %s [ &(28) %s ] /(72) [ &(28) %s ] /(72) [ &(28) %s ] /(72) [ &(28) %s ] /(72) [ &(28) %s ]" % [LR, LT, LT, LT, LT, LT]
	if bool(S.get("rosette_dense", false)):
		rosette = "$(1) %s [ &(30) %s ] /(72) [ &(30) %s ] /(72) [ &(30) %s ] /(72) [ &(30) %s ] /(72) [ &(30) %s ] /(36) [ &(14) %s ] /(120) [ &(14) %s ] /(120) [ &(14) %s ]" % [LR, LT, LT, LT, LT, LT, LR, LR, LR]
	return {
		"axiom": ax,
		"angle": 28.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.04,
		"r_tip": clampf(0.038 * maxf(0.45, Hm_cur / 6.0), 0.016, 0.052),
		"pipe_e": 2.6,
		"r_max": float(S["rb"][1]),
		"max_gen": forks + 3,
		"max_modules": 36000,
		"bark_tile": float(S.get("btile", 1.6)),
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 1.0,
		"leaf_lift": 0.95,
		"leaf_out": 0.40,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.75,
		"wind_power": 0.08,
		"rules": {
			"B(l,o)": [
				{"if": "o < %d" % forks, "then": split},
				{"if": "o >= %d" % forks, "then": "F(l*0.75) P(l)"},
			],
		},
		"end": {
			"B(l,o)": "F(l*0.6) P(l)",
			"P(l)": rosette,
		},
	}


## Krummholz habit: strongly wind-flagged leaning alpine trunk with leeward-swept asymmetric limbs and flat needle pads.
static func _krumm(S: Dictionary) -> Dictionary:
	var n := int(S.get("boughs", 5))
	var lean: Array = S.get("lean", [26, 46])
	var forks := int(S.get("forks", 2))
	var tw := int(S.get("twigs", 1))
	var bole := float(S.get("bole", 1.45))
	var jin := bool(S.get("jin", false))
	var Hm_leaf := float(S.get("leaf_hm", lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)))
	var Hm_cur := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.32 + 0.045 * Hm_leaf, 0.34, 1.15) * float(S.get("lk", 1.0))
	var LP := "L(%s, 2)" % ("rr(%s,%s,23)" % [_f(lf_a * 0.95), _f(lf_a * 1.42)])
	var LT := "L(%s, 3)" % ("rr(%s,%s,24)" % [_f(lf_a * 0.78), _f(lf_a * 1.12)])
	# Rotate frame around UP so &() pitches directly downwind (default -65 deg for Twins; -90 deg for East Highlands +X)
	var k_yaw := float(S.get("krumm_yaw", -65.0))
	var k_tilt: Array = S.get("krumm_trunk_tilt", [24, 36])
	var k_banner := bool(S.get("krumm_banner", false))
	var ax := ""
	if k_banner:
		ax = "~(%s) F(%s) &(rr(%s,%s,2)) [ &(rr(44,58,31)) B(rr(0.95,1.25,32), 1) ] F(%s) &(rr(8,16,3)) [ /(rr(-24,24,33)) &(rr(40,56,34)) B(rr(0.95,1.30,35), 1) ] /(rr(-14,14,4)) F(%s) &(rr(6,14,5)) " % [
			_f(k_yaw), _f(bole * 0.32), _f(float(k_tilt[0])), _f(float(k_tilt[1])), _f(bole * 0.34), _f(bole * 0.34)
		]
	else:
		ax = "~(%s) F(%s) &(rr(%s,%s,2)) F(%s) &(rr(12,20,3)) /(rr(-18,18,4)) F(%s) &(rr(8,16,5)) " % [
			_f(k_yaw), _f(bole * 0.28), _f(float(k_tilt[0])), _f(float(k_tilt[1])), _f(bole * 0.38), _f(bole * 0.36)
		]
	var k_lift := bool(S.get("krumm_lift", false))
	if k_lift:
		ax += "$ "
		for i in range(n):
			var span := 130.0
			var yaw := (-0.5 * span + span * (float(i) / float(maxi(1, n - 1)))) if n > 1 else 0.0
			ax += "[ +(%s + rr(-12,12,%d)) ^(rr(%s,%s,%d)) B(rr(0.90,1.25,%d), 0) ] " % [
				_f(yaw), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13
			]
	else:
		for i in range(n):
			var span := 140.0
			var yaw := (-0.5 * span + span * (float(i) / float(maxi(1, n - 1)))) if n > 1 else 0.0
			ax += "[ /(%s + rr(-14,14,%d)) &(rr(%s,%s,%d)) B(rr(0.95,1.35,%d), 0) ] " % [
				_f(yaw), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13
			]
	if jin:
		ax += "[ /(180) ^(rr(28,42,91)) F(0.55) +(rr(18,30,92)) F(0.32) ]"
	ax += "[ ^(rr(14,24,90)) B(1.10, 0) ]" if k_lift else "[ &(rr(10,20,90)) B(1.15, 0) ]"
	var pad := _horiz_tuft_pad(lf_a, _ht_opts(S)) if _has_horiz_tufts(S) else ""
	if pad == "":
		pad = "$(1) %s " % LP
		for j in range(7):
			pad += "[ +(%s) F(l*0.20) %s ] " % [_f(51.4 * float(j) + 8.0), LP]
		pad += "[ ^(90) F(l*0.09) %s %s ]" % [LP, LT]
	var kb1 := "F(l*0.68) [ +(rr(22,36,1)) ^(rr(6,16,2)) B(l*0.72, o+1) ] [ -(rr(22,36,4)) B(l*0.68, o+1) ] P(l*0.6)" if k_lift else "F(l*0.72) [ +(rr(20,34,1)) &(rr(4,12,2)) B(l*0.72, o+1) ] [ -(rr(20,34,4)) B(l*0.68, o+1) ]"
	var kb2 := "F(l*0.64) /(rr(-20,20,3)) ^(rr(8,18,5)) B(l*0.76, o+1) P(l*0.55)" if k_lift else "F(l*0.68) /(rr(-25,25,3)) &(rr(8,18,5)) B(l*0.76, o+1)"
	return {
		"axiom": ax,
		"angle": 28.0,
		"tropism": S.get("tropism", Vector3(0.84, 0.36, -0.40).normalized()),
		"tropism_e": float(S.get("tropism_e", 0.14)),
		"r_tip": clampf(0.008 * maxf(0.65, Hm_cur / 3.0), 0.006, 0.015),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": maxi(2, forks + tw + 3),
		"max_modules": 28000,
		"bark_tile": float(S.get("btile", 1.8)),
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 1.0,
		"leaf_lift": 0.28,
		"leaf_out": 0.62,
		"leaf_fold": 0.12,
		"leaf_sphere_n": 0.55,
		"wind_power": 0.10,
		"rules": {
			"B(l,o)": [
				{"if": "o < %d" % forks, "p": 0.6, "then": kb1},
				{"if": "o < %d" % forks, "p": 0.4, "then": kb2},
				{"if": "o >= %d" % forks, "then": "F(l*0.48) P(l)"},
			],
		},
		"end": {
			"B(l,o)": "F(l*0.45) P(l)",
			"P(l)": pad,
		},
	}


static func _has_horiz_tufts(S: Dictionary) -> bool:
	var ht: Variant = S.get("horizontal_tufts", false)
	if ht is Dictionary:
		return true
	return bool(ht)


static func _ht_opts(S: Dictionary) -> Dictionary:
	var ht: Variant = S.get("horizontal_tufts", {})
	return (ht as Dictionary) if ht is Dictionary else {}


## Monterey-cypress / cloud-pruned bonsai horizontal foliage shelf built strictly from mode-5 flat tuft cards.
static func _horiz_tuft_pad(lf_a: float, opts: Dictionary) -> String:
	var spokes := int(opts.get("spokes", 7))
	var reach := float(opts.get("reach", 0.44))
	var sc := float(opts.get("scale", 1.05))
	var rings := int(opts.get("rings", 2))
	var LH := "L(rr(%s,%s,23), 5)" % [_f(lf_a * 0.92 * sc), _f(lf_a * 1.32 * sc)]
	var LH2 := "L(rr(%s,%s,24), 5)" % [_f(lf_a * 0.76 * sc), _f(lf_a * 1.08 * sc)]
	var pad := "$(1) "
	for i in range(spokes):
		var a := 360.0 * float(i) / float(maxi(1, spokes)) + 7.0
		pad += "[ +(%s) F(l*%s) %s [ +(26) F(l*%s) %s ] [ -(26) F(l*%s) %s ] F(l*%s) %s ] " % [
			_f(a), _f(reach * 0.52), LH, _f(reach * 0.48), LH2, _f(reach * 0.48), LH2, _f(reach * 0.46), LH2
		]
	if rings >= 2:
		pad += "[ ^(90) f(l*0.05) &(90) $(1) %s " % LH
		for j in range(5):
			pad += "[ +(%s) F(l*%s) %s ] " % [_f(72.0 * float(j) + 22.0), _f(reach * 0.44), LH2]
		pad += "] "
	pad += "[ ^(90) f(l*0.09) &(90) $(1) %s %s ]" % [LH, LH2]
	return pad


## Helix habit: mirror-chirality spiral trunk & ascending curled arms (Godstep coilbark_r/l, volute_r/l).
static func _helix(S: Dictionary) -> Dictionary:
	var chir := 1.0 if float(S.get("chirality", 1.0)) >= 0.0 else -1.0
	var turns := float(S.get("turns", 1.35))
	var coil_tilt := float(S.get("coil_tilt", 18.0))
	var n_steps := maxi(3, int(S.get("n", 10)))
	var deg_step := chir * (turns * 360.0 / float(n_steps))
	var Hm_leaf := float(S.get("leaf_hm", lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)))
	var Hm_cur := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.32 + 0.042 * Hm_leaf, 0.32, 1.05) * float(S.get("lk", 1.0))
	var LF := "L(rr(%s,%s,20))" % [_f(lf_a * 0.80), _f(lf_a * 1.18)]
	var has_ht := _has_horiz_tufts(S)
	var ax := "&(%s) K(0.85, 0)" % _f(coil_tilt)
	var curl := "+(%s)" % _f(chir * 22.0)
	var rules: Dictionary
	var end: Dictionary
	if has_ht:
		var arm_start_ht := maxi(2, int(floor(float(n_steps) * 0.34)))
		var pad_ht := _horiz_tuft_pad(lf_a, _ht_opts(S))
		rules = {
			"K(l,o)": [
				{"if": "o < %d" % arm_start_ht, "then": "F(l) ~(%s) K(l*0.97, o+1)" % _f(deg_step)},
				{"if": "o >= %d and o < %d" % [arm_start_ht, n_steps], "then": "F(l) ~(%s) [ &(rr(64,78,2)) A(l*1.45, 0) ] J(l*0.95, o+1)" % _f(deg_step)},
				{"if": "o >= %d" % n_steps, "then": "F(l*0.75) P(l*1.25)"},
			],
			"J(l,o)": [
				{"if": "o < %d" % n_steps, "then": "F(l) ~(%s) K(l*0.95, o+1)" % _f(deg_step)},
				{"if": "o >= %d" % n_steps, "then": "F(l*0.75) P(l*1.25)"},
			],
			"A(l,o)": [
				{"if": "o < 1", "then": "$(1) ^(rr(4,12,3)) F(l*0.72) %s [ +(34) $(1) F(l*0.34) P(l*0.72) ] A(l*0.90, o+1)" % curl},
				{"if": "o >= 1", "then": "$(1) F(l*0.55) P(l*1.12)"},
			],
		}
		end = {
			"K(l,o)": "F(l*0.75) P(l*1.25)",
			"J(l,o)": "F(l*0.75) P(l*1.25)",
			"A(l,o)": "$(1) F(l*0.55) P(l*1.12)",
			"P(l)": pad_ht,
		}
	else:
		var arm_start := maxi(1, int(floor(float(n_steps) * 0.28)))
		var LP := "L(rr(%s,%s,23), 2)" % [_f(lf_a * 0.95), _f(lf_a * 1.42)]
		var pad := "$(1) %s " % LP
		for pi in range(6):
			pad += "[ +(%s) F(l*0.22) %s ] " % [_f(60.0 * float(pi) + 12.0), LP]
		pad += "[ ^(90) F(l*0.10) %s %s ]" % [LP, LF]
		rules = {
			"K(l,o)": [
				{"if": "o < %d" % arm_start, "then": "F(l) ~(%s) K(l*0.97, o+1)" % _f(deg_step)},
				{"if": "o >= %d and o < %d" % [arm_start, n_steps], "then": "F(l) ~(%s) [ &(rr(48,66,2)) A(l*1.18, 0) ] K(l*0.95, o+1)" % _f(deg_step)},
				{"if": "o >= %d" % n_steps, "then": "F(l*0.8) P(l)"},
			],
			"A(l,o)": [
				{"if": "o < 2", "then": "F(l*0.64) %s ~(%s) [ +(28) F(l*0.42) P(l*0.78) ] [ -(28) F(l*0.40) P(l*0.78) ] A(l*0.74, o+1)" % [curl, _f(chir * 16.0)]},
				{"if": "o >= 2", "then": "F(l*0.46) %s P(l*0.88)" % curl},
			],
		}
		end = {
			"K(l,o)": "F(l*0.6) P(l)",
			"A(l,o)": "F(l*0.45) P(l)",
			"P(l)": pad,
		}
	return {
		"axiom": ax,
		"angle": 28.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.04,
		"r_tip": clampf(0.008 * maxf(0.7, Hm_cur / 6.0), 0.006, 0.016),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": n_steps + 4,
		"max_modules": 30000,
		"bark_tile": float(S.get("btile", 1.6)),
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 1.0,
		"leaf_lift": 0.30,
		"leaf_out": 0.58,
		"leaf_fold": 0.12,
		"leaf_sphere_n": 0.58,
		"wind_power": 0.10,
		"rules": rules,
		"end": end,
	}


## Culms habit: tight clump of unbranched jointed bamboo canes with nodal rings and upper feathery leaf whorls.
static func _culms(S: Dictionary) -> Dictionary:
	var nc := int(S.get("culms", 7))
	var nodes := int(S.get("nodes", 12))
	var Hm_leaf := float(S.get("leaf_hm", lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)))
	var lf_a := clampf(0.45 + 0.055 * Hm_leaf, 0.45, 1.35) * float(S.get("lk", 1.0))
	var lf := "rr(%s,%s,20)" % [_f(lf_a * 0.8), _f(lf_a * 1.15)]
	var r_clump := maxf(0.12, float(S["R"][0]) * 0.24)
	var ax := ""
	for i in range(nc):
		var ang := 360.0 * float(i) / float(maxi(1, nc))
		var off := 0.0 if i == 0 else r_clump * (0.45 + 0.55 * float((i * 3) % maxi(1, nc)) / float(maxi(1, nc)))
		ax += "[ ~(%s) &(90) f(%s) ^(90) &(rr(1.5,5.0,%d)) K(0.85, 0) ] " % [_f(ang), _f(off), 10 + i]
	var leaf_start := maxi(2, int(round(float(nodes) * 0.36)))
	return {
		"axiom": ax,
		"angle": 28.0,
		"tropism": Vector3.UP,
		"tropism_e": -0.010,
		"r_tip": 0.008,
		"pipe_e": 2.4,
		"r_max": float(S["rb"][1]) * 1.25,
		"max_gen": nodes + 3,
		"max_modules": 28000,
		"bark_tile": 0.65,
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 0.9,
		"leaf_lift": 0.22,
		"leaf_out": 0.62,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.45,
		"wind_power": 0.14,
		"rules": {
			"K(l,o)": [
				{"if": "o < %d" % leaf_start, "then": "!(1.18) F(l*0.09) !(1.0) F(l*0.91) &(rr(0.3,1.0,1)) K(l*0.97, o+1)"},
				{"if": "o >= %d and o < %d" % [leaf_start, nodes], "then": "!(1.16) F(l*0.09) !(1.0) F(l*0.91) [ /(rr(0,360,2)) &(rr(42,68,3)) F(l*0.58) L(%s) [ +(32) L(%s) ] [ -(32) L(%s) ] ] [ /(rr(120,240,4)) &(rr(42,68,5)) F(l*0.52) L(%s) ] &(rr(0.5,1.4,6)) K(l*0.95, o+1)" % [lf, lf, lf, lf]},
				{"if": "o >= %d" % nodes, "then": "F(l*0.7) L(%s) [ &(28) L(%s) ] [ ^(28) L(%s) ]" % [lf, lf, lf]},
			],
		},
		"end": {
			"K(l,o)": "F(l*0.5) L(%s)" % lf,
		},
	}
