extends RefCounted
## KLPLANT's Xanadu trees (2026-12-15): every branching species of biomes/xanadu (src/50-biome-xanadu-species.js) as a
## preset of the method, grown from its own record (height band, crown radius, bole radius, boughs, leaf and bark colours)
## by its habit's grammar. Godot-only: a trial beside the kit's trees (lplant_shots.gd --mode=lineup), placed nowhere.
##   var pr := KLXanadu.preset("ginkgo")          # or KLPresets.by_name("xa.ginkgo")
##
## THE HABITS (one grammar each, the species' numbers fed in):
##   spread  a clear bole forking into leaning boughs, two- and three-way forks, twigs ending in cards (the broadleaves)
##   stems   the same from several stems out of the ground (cushion tree, ironwood, braided cloud tree, silver scrub)
##   weep    spread, its twigs long and bent down (frost willow, wisteria's racemes)
##   cone    an excurrent leader with whorls of laterals shortening up the stem, drooping (dawn redwood, Wollemi pine)
##   column  a cone of short, steep laterals (flame cypress)
##   spire   whorls of flat, hanging boughs from the foot to a point (the ranges' mist spruce); pine: a clear bole and level boughs in pads;
##           krumm: its mat at the treeline, creeping boughs longest down the wind
## A variant's height is drawn in the species' band (fit_h) and the bole's radius solved to its rb (r_root).
##
## NOT PORTED (they do not branch, or branch as no fork does): the palms (bottle, traveller's, silver fan, ember), the tree
## fern, the frills (barrel, chasm), the lotus trumpet's ribbed column, the cacti (pitaya, prickly pear), the desert rose,
## the violet plantain, the serpent stalk, the breaker crown's blades, the hive lily. They stay the kit's.
##
## COLOUR: a card is a photograph of its own leaf; the species' colour is reached by a tint, the species' mean colour over
## the card's (both linear: the card's measured over its solid pixels, alpha >= 0.85, by the session's cardmean.py), so
## an orange card is not tinted orange twice and a beige blossom card is lifted to white.

## the leaf cards' and barks' mean linear colours (solid pixels; 2026-12-15)
const MEAN := {
	"card.larch": Vector3(0.364, 0.239, 0.035), "card.ginkgo": Vector3(0.263, 0.284, 0.132),
	"card.pine": Vector3(0.107, 0.104, 0.047), "card.orchard.small": Vector3(0.664, 0.584, 0.445),
	"card.broadleaf.cloud": Vector3(0.150, 0.148, 0.054), "card.beech.southern": Vector3(0.224, 0.197, 0.049),
	"card.lobed": Vector3(0.333, 0.108, 0.012), "card.shelfoak": Vector3(0.191, 0.154, 0.061),
	"card.mahogany": Vector3(0.107, 0.157, 0.035), "card.croptree.glossy": Vector3(0.083, 0.148, 0.038),
	"card.willow.woolly": Vector3(0.361, 0.320, 0.239), "card.spruce": Vector3(0.094, 0.124, 0.092),
	"card.orchard.broad": Vector3(0.584, 0.494, 0.384), "card.juniper": Vector3(0.159, 0.192, 0.147),
	"card.sage": Vector3(0.341, 0.321, 0.226), "card.blossom": Vector3(0.500, 0.409, 0.291),
	"bark.marble": Vector3(0.883, 0.767, 0.643), "bark.banded.ring": Vector3(0.353, 0.298, 0.217),
	"bark.plane": Vector3(0.521, 0.429, 0.285), "bark.wrung": Vector3(0.199, 0.166, 0.130),
	"bark.bark_brown_01": Vector3(0.187, 0.125, 0.046), "bark.birch": Vector3(0.564, 0.524, 0.484),
	"bark.madrone": Vector3(0.444, 0.220, 0.103), "bark.twisted.red": Vector3(0.091, 0.048, 0.042),
	"bark.smooth": Vector3(0.390, 0.373, 0.343), "bark.larch": Vector3(0.212, 0.163, 0.136),
	"bark.cedar.red": Vector3(0.288, 0.150, 0.088), "bark.juniper": Vector3(0.261, 0.193, 0.146),
	"bark.cherry": Vector3(0.308, 0.138, 0.086),
	"bark.cord.braided": Vector3(0.171, 0.146, 0.114),
	"bark.wavy.slate": Vector3(0.231, 0.220, 0.195),
	"bark.prismgum": Vector3(0.314, 0.214, 0.105),
	"bark.ghostwood": Vector3(0.551, 0.493, 0.413), "bark.spruce": Vector3(0.204, 0.157, 0.124),
	"card.sword": Vector3(0.140, 0.187, 0.120),
	"card.prismgum": Vector3(0.061, 0.119, 0.021),
	"card.leaf.miombo": Vector3(0.408, 0.090, 0.033),
	# the kit's own hanging-frond sheet (grey, tinted by the kit; LFS: git lfs pull --include=<this path>)
	"biomes/xanadu/tex/willow.albedo.webp": Vector3(0.515, 0.515, 0.515),
	# the kit's own barks (xa_flora.gd BARK_PBR; grey but the agate, LFS like the sheet)
	"biomes/xanadu/tex/bark0.albedo.webp": Vector3(0.343, 0.343, 0.343),
	"biomes/xanadu/tex/bark1.albedo.webp": Vector3(0.435, 0.189, 0.099),
	"biomes/xanadu/tex/bark2.albedo.webp": Vector3(0.286, 0.286, 0.286),
	"biomes/xanadu/tex/bark3.albedo.webp": Vector3(0.132, 0.132, 0.132),
	"biomes/xanadu/tex/bark5.albedo.webp": Vector3(0.262, 0.262, 0.262),
}

## the kit's bark per species, as xa_flora.gd's look pass gives it (its sp lists by kit index): [map, library set for the
## relief, contrast]. The whorl (bark0) is the striped bole the kit's notes name (the twisted olive, the cloud pine, the
## ginkgo...): its stripes spread x1.5 to read through the tint; the agate (bark1) keeps its own colours (tint white)
const KBARK := {
	"ginkgo": [0, 1.5], "cloudpine": [0, 1.5], "topiary": [0, 1.5], "whorlolive": [0, 1.7], "wisteria": [0, 1.5],
	"hazeblossom": [0, 1.5], "frostwillow": [0, 1.6], "beardtree": [0, 1.5], "flamecypress": [0, 1.5],
	"braidcloud": [0, 1.6], "lanterntree": [0, 1.5],
	"agatetree": [1, 1.15], "arbutus": [1, 1.15], "agatepine": [1, 1.15], "krummholz": [1, 1.15],
	"parrotia": [2, 1.3],
	"dawnredwood": [3, 1.2], "hyrcanoak": [3, 1.2], "wingnut": [3, 1.2], "veiloak": [3, 1.2], "wollemi": [3, 1.2],
	"ringbeech": [5, 1.6],
}
## the species whose kit tree stays (the owner, 2026-12-16: "the old dawn redwood looks better, we'll keep that one"): a wiring
## of KLPLANT into the biome leaves these to the kit; the method still grows them, for the lineup's comparison
const KEEP_KIT := ["dawnredwood"]
## THE RANGES' CONIFERS (2026-12-26; the owner, 2026-12-25: "wanting to get every place up to the quality of the hero slice"): the stations'
## builder (xanadu/xa_station_flora.gd) hung three to five single needle cards 2 to 3 m long on a bough, and beside the eye they were flat
## slate and beige planks. Here they grow boughs, side boughs and twigs like the rest, by the same records. --old-conifers keeps the old ones
const RANGES := ["agatepine", "mistspruce", "krummholz"]
## KLPLANT-native Xanadu species (no legacy kit mesh; registered by KLPlantSwap.register_native)
const NATIVE_SPECIES := ["pompomspire", "prismgum", "chromaoak", "amethystgiant", "swirlpine"]


## the leaf pictures drawn with their stems at the TOP of each cell. Read from the foot like the rest, a spray hung by its tips, its cut end out
## in the air (the Wollemi pine, the ring beech, Oidong's bamboo and paper maple, until 2026-12-26: seen from 7 m). --old-sprays reads them so again
const STEM_ON_TOP := ["card.spruce", "card.larch", "card.beech.southern", "card.bamboo.giant", "card.birch.silver", "card.lobelarch", "card.samara.maple"]


static func stem_on_top(card: String) -> bool:
	return STEM_ON_TOP.has(card) and not OS.get_cmdline_user_args().has("--old-sprays")


static func keeps_kit(key: String) -> bool:
	return KEEP_KIT.has(key) or (RANGES.has(key) and OS.get_cmdline_user_args().has("--old-conifers"))


const KBARK_N := {0: "bark.whorled", 1: "wood.petrified", 2: "bark.bark015", 3: "bark.juniper", 5: "bark.smooth"}

## the species: the kit's record (H, crownR, rb, boughs, leaf, bark colours) and the port's choices (habit, card, bark set,
## the habit's shape numbers: lean of the boughs, bole as a share of a bough, forks, twig orders, droop, leaf size factor;
## the signatures: lmode (a card's mode), puff (extra cards a tip), strands and beards [n lo, n hi, weight of none, card
## size, segment, card mode (strands: 1, or 4 for ribbons)] hanging from the tips or the boughs, pads (flat pads at the boughs' ends), bottle (the bole's radius
## factors), braid (three stems on a helix))
const SPECIES := {
	"dawnredwood": {"name": "Dawn redwood", "habit": "cone", "H": [30, 48], "R": [5, 8], "rb": [0.9, 1.6],
		"leaf": [0xd87a30, 0xe08a38, 0xc86a28, 0xe89a48], "bark": [0xa05030, 0xb86038, 0x8a4428],
		"card": "card.larch", "bset": "bark.cedar.red", "lean": [72, 86], "lmax": 0.16, "cp": 0.9, "n": 18, "droop": -0.05, "lk": 1.0,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	"ginkgo": {"name": "Ginkgo", "habit": "spread", "H": [16, 30], "R": [6, 10], "rb": [0.6, 1.1], "boughs": 6,
		"leaf": [0x9ac040, 0xa8d048, 0x8ab838, 0xb8d058], "bark": [0x8a6a50, 0x7a5a48, 0x9a7a5a],
		"card": "card.ginkgo", "bset": "bark.larch", "lean": [26, 42], "bole": 1.6, "forks": 3, "twigs": 3, "droop": 0.0, "lk": 0.9, "leader": true},
	"cloudpine": {"name": "Cloud pine", "habit": "spread", "H": [7, 16], "R": [4, 7], "rb": [0.35, 0.7], "boughs": 6,
		"leaf": [0x3a6a2e, 0x4a7a34, 0x2e5a28, 0x5a8a3a], "bark": [0xa0522d, 0x8a4a3a, 0xb86a40],
		"card": "card.pine", "bset": "bark.cedar.red", "lean": [50, 66], "bole": 1.25, "forks": 2, "twigs": 2, "droop": 0.02, "lk": 1.0, "flat": true, "pads": true, "sinuous": true,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	"topiary": {"name": "Cushion tree", "habit": "stems", "H": [7, 13], "R": [5, 8], "rb": [0.25, 0.45], "boughs": 6,
		"leaf": [0x6a9a38, 0x7aa840, 0x5a8a34, 0x88b048], "bark": [0x7a6a60, 0x8a7a6a, 0x6a5a58],
		"card": "card.croptree.glossy", "bset": "bark.smooth", "lean": [16, 30], "bole": 0.8, "forks": 3, "twigs": 3, "droop": 0.0, "lk": 0.8},
	"whorlolive": {"name": "Whorl olive", "habit": "spread", "H": [5, 9], "R": [3, 5], "rb": [0.5, 0.9], "boughs": 5,
		"leaf": [0x8a9a70, 0x9aa878, 0x7a8a64], "bark": [0xc8a880, 0xb89870, 0xd8b890],
		"card": "card.orchard.small", "bset": "bark.smooth", "lean": [40, 56], "bole": 5.5, "forks": 3, "twigs": 3, "droop": 0.0, "lk": 2.0, "puff": 2, "lmode": 3,
		"bottle": [1.35, 1.6, 1.7, 1.65, 1.5, 1.3, 1.1, 0.95],
		"fruit": {"form": "drupe", "where": "under_crown", "count": [16, 22], "drupes": 2, "band": true, "length": 0.095, "radius": 0.042, "stalk_len": 0.07,
			"bloom": 0.52, "gloss": 0.48, "ripen_amount": 0.34, "min_sep": 0.38, "colours": [0x6a6a3a, 0x5c6234, 0x767442], "catalog": "generic_fruit_whorl_olive"}},
	"agatetree": {"name": "Agate tree", "habit": "spread", "H": [26, 42], "R": [8, 12], "rb": [0.9, 1.5], "boughs": 6,
		"leaf": [0x4a8a3a, 0x5a9a40, 0x3e7a36, 0x6aa848], "bark": [0xffffff, 0xf0e8e0, 0xfff0e8],
		"card": "card.broadleaf.cloud", "bset": "bark.marble", "lean": [16, 30], "bole": 6.0, "forks": 3, "twigs": 2, "droop": 0.0, "lk": 1.5,
		"puff": 1, "btile": 3.2},
	"ringbeech": {"name": "Ring beech", "habit": "spread", "H": [20, 30], "R": [5, 7], "rb": [0.45, 0.75], "boughs": 5,
		"leaf": [0x5a9a3a, 0x6aa840, 0x4a8a34, 0x7ab848], "bark": [0x8a8a9a, 0x9a98a8, 0x7a7a8a],
		"card": "card.beech.southern", "bset": "bark.banded.ring", "lean": [14, 24], "bole": 1.8, "forks": 4, "twigs": 3, "droop": 0.0, "lk": 0.9, "leader": true},
	"archhornbeam": {"name": "Arch hornbeam", "habit": "spread", "H": [14, 22], "R": [5, 8], "rb": [0.45, 0.7], "boughs": 6,
		"leaf": [0x4a8a34, 0x5a9a3a, 0x3e7a30, 0x6aa844], "bark": [0x8a8078, 0x7a7470, 0x9a8a80],
		"card": "card.shelfoak", "bset": "bark.plane", "lean": [32, 46], "bole": 1.3, "forks": 3, "twigs": 3, "droop": -0.03, "lk": 1.0},
	"wisteria": {"name": "Wisteria tree", "habit": "weep", "H": [7, 12], "R": [6, 9], "rb": [0.5, 0.9], "boughs": 6,
		"leaf": [0x9a78e0, 0xa888f0, 0x8a68d0, 0xb898f8, 0xe8e0f8], "bark": [0x7a5a8a, 0x6a4a7a, 0x8a6a90],
		"card": "card.blossom", "cells": [6, 7, 8], "bset": "bark.wrung", "lean": [56, 70], "bole": 1.0, "forks": 3, "twigs": 3, "droop": -0.16, "lk": 1.1, "pale": true,
		"lmode": 1, "strands": [1, 3, 1.0, 1.3, 0.5]},
	"parrotia": {"name": "Persian ironwood", "habit": "stems", "H": [9, 16], "R": [5, 8], "rb": [0.3, 0.5], "boughs": 4,
		"leaf": [0xd8a030, 0xc86a28, 0x6a9a3a, 0xb83a3a, 0xe0b840], "bark": [0x9a8a70, 0x8a7a78, 0xa89880],
		"card": "card.lobed", "bset": "bark.plane", "lean": [30, 46], "bole": 0.9, "forks": 3, "twigs": 3, "droop": 0.0, "lk": 1.0},
	"hyrcanoak": {"name": "Chestnut-leaved oak", "habit": "spread", "H": [22, 34], "R": [9, 14], "rb": [0.9, 1.5], "boughs": 7,
		"leaf": [0x2e6a2a, 0x3a7a30, 0x2a5a28, 0x447a34], "bark": [0x6a5a58, 0x7a6a60, 0x5a4a50],
		"card": "card.shelfoak", "bset": "bark.bark_brown_01", "lean": [38, 52], "bole": 1.3, "forks": 4, "twigs": 3, "droop": 0.0, "lk": 1.1},
	"wingnut": {"name": "Caucasian wingnut", "habit": "spread", "H": [16, 26], "R": [8, 12], "rb": [0.7, 1.1], "boughs": 5,
		"leaf": [0x4a8a3a, 0x5a9a44, 0x3e7a34], "bark": [0x6a6068, 0x7a7070, 0x5a5058],
		"card": "card.mahogany", "bset": "bark.bark_brown_01", "lean": [36, 50], "bole": 1.4, "forks": 4, "twigs": 3, "droop": -0.02, "lk": 1.1,
		"fruit": {"form": "catkin", "where": "under_crown", "count": [18, 26], "length": 1.18, "wing_span": 0.125, "stalk_len": 0.10,
			"thin_skin": 0.48, "gloss": 0.30, "ripen_amount": 0.45, "min_sep": 0.85, "colours": [0x9ac060, 0xa8cc68, 0x88b450], "catalog": "generic_fruit_wingnut"}},
	"cacao": {"name": "Cacao", "habit": "spread", "H": [4, 7], "R": [2.4, 3.8], "rb": [0.14, 0.24], "boughs": 4,
		"leaf": [0x3a6a2a, 0x4a7a30, 0x8a3a2a, 0x2e5a28], "bark": [0xb0a090, 0xa09080, 0xc0b0a0],
		"card": "card.croptree.glossy", "bset": "bark.plane", "lean": [44, 58], "bole": 1.6, "forks": 3, "twigs": 2, "droop": -0.02, "lk": 1.1,
		"fruit": {"form": "pod", "where": "branches", "count": [10, 15], "length": 0.28, "radius": 0.068, "stalk_len": 0.13, "ribs": 10,
			"gloss": 0.44, "ripen_amount": 0.36, "min_sep": 0.34, "colours": [0x8a2a3a, 0xd8a030, 0xe07a28, 0x9a3a2a, 0xc8b040], "catalog": "generic_fruit_cacao"}},
	"hazeblossom": {"name": "Haze blossom", "habit": "own", "H": [8, 14], "R": [6, 9], "rb": [0.4, 0.7],
		"leaf": [0xf4f6f0, 0xe4f2dc, 0xeee2f8, 0xd8ecd0, 0xf8f0fc], "bark": [0x6b4a4c, 0x5c3e40, 0x7a5652],
		"card": "card.blossom", "bset": "bark.cherry", "pale": true},
	"frostwillow": {"name": "Frost willow", "habit": "weep", "H": [10, 16], "R": [6, 9], "rb": [0.6, 1.0], "boughs": 6,
		"leaf": [0xd8e0f0, 0xe0e8f8, 0xc8d0e8], "bark": [0xc8c0c8, 0xb8b0c0, 0xd8d0d8],
		"card": "biomes/xanadu/tex/willow.albedo.webp", "bset": "bark.birch", "lean": [34, 48], "bole": 1.1, "forks": 3, "twigs": 1, "droop": -0.2, "lk": 1.1, "pale": true, "lmode": 1,
		"strands": [2, 3, 3.0, 0.5, 0.5, 4], "ribbon_w": 0.4, "hang": true, "lum": 1.3},
	"wollemi": {"name": "Wollemi pine", "habit": "cone", "H": [18, 30], "R": [3, 5], "rb": [0.35, 0.55], "stems": 3,
		"leaf": [0x3a6a3a, 0x2e5a30, 0x4a7a44], "bark": [0x7a5040, 0x6a4838, 0x8a5a48],
		"card": "card.spruce", "bset": "bark.larch", "lean": [60, 78], "lmax": 0.11, "cp": 0.6, "n": 16, "droop": -0.06, "lk": 0.9,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	"lanterntree": {"name": "Lantern tree", "habit": "spread", "H": [5, 10], "R": [3.5, 6], "rb": [0.25, 0.45], "boughs": 5,
		"leaf": [0x6aa850, 0x7ab858, 0x5a9848, 0x8ac860], "bark": [0x9a8a90, 0x8a7a80, 0xa89aa0],
		"card": "card.orchard.broad", "bset": "bark.smooth", "lean": [40, 56], "bole": 1.0, "forks": 3, "twigs": 3, "droop": -0.02, "lk": 1.1,
		"fruit": {"form": "lantern", "where": "under_crown", "count": [18, 26], "length": 0.28, "radius": 0.112, "stalk_len": 0.15,
			"thin_skin": 0.92, "gloss": 0.16, "ripen_amount": 0.18, "backlight": 2.0, "crown_fold": 0.08, "min_sep": 0.46,
			"colours": [0xff3fa4, 0xffb020, 0xff5a2a, 0x20d0e0, 0x8a3cff, 0xf8d838], "catalog": "generic_fruit_lantern_fruit"}},
	"beardtree": {"name": "Beard tree", "habit": "spread", "H": [7, 13], "R": [4, 7], "rb": [0.5, 0.9], "boughs": 4,
		"leaf": [0x5a9a48, 0x6aaa50, 0x4a8a40, 0x7aba58], "bark": [0x7a6a58, 0x6a5a4a, 0x8a7a64],
		"card": "card.broadleaf.cloud", "bset": "bark.bark_brown_01", "lean": [52, 66], "bole": 1.4, "forks": 3, "twigs": 3, "droop": -0.06, "lk": 1.0,
		"beards": [10, 16, 1.0, 0.6, 0.13], "bottle": [1.5, 1.35, 1.2, 1.0]},
	"flamecypress": {"name": "Flame cypress", "habit": "flame", "H": [12, 22], "R": [1.6, 2.6], "rb": [0.3, 0.5],
		"leaf": [0x3e6a38, 0x4a7a3e, 0x365e34, 0x547e40], "bark": [0x8a5a3a, 0x7a4a34, 0x9a6a44],
		"card": "card.juniper", "bset": "bark.juniper", "lean": [12, 22], "n": 30, "lk": 1.25,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	"arbutus": {"name": "Strawberry tree", "habit": "spread", "H": [5, 9], "R": [3, 5], "rb": [0.3, 0.5], "boughs": 5,
		"leaf": [0x2e5a2a, 0x3a6a30, 0x2a5028], "bark": [0xffb898, 0xffc8a8, 0xf0a888],
		"card": "card.croptree.glossy", "bset": "bark.madrone", "lean": [38, 54], "bole": 0.9, "forks": 3, "twigs": 3, "droop": 0.0, "lk": 1.0,
		"fruit": {"form": "bunch", "where": "twig_tips", "count": [20, 28], "length": 0.21, "berry_r": 0.032, "stalk_len": 0.075,
			"thin_skin": 0.52, "gloss": 0.54, "ripen_amount": 0.84, "unripe_hex": 0x9ab832, "crown_fold": 0.07, "min_sep": 0.40,
			"colours": [0xe02a20, 0xf05a20, 0xf08a20, 0xd01a28], "catalog": "generic_fruit_arbutus"}},
	"braidcloud": {"name": "Braided cloud tree", "habit": "stems", "H": [10, 16], "R": [3.6, 5.2], "rb": [0.45, 0.7], "boughs": 4,
		"leaf": [0xf4b0c8, 0xf8c8a0, 0xf6e6a0, 0xd4bcf2, 0xf0d0e8], "bark": [0x7a2a5a, 0x8a2e44, 0x6a2a6a],
		"card": "card.blossom", "cells": [0, 1, 2, 3, 4, 5], "bset": "bark.twisted.red", "lean": [10, 22], "bole": 1.6, "forks": 3, "twigs": 3, "droop": 0.0, "lk": 2.1, "pale": true,
		"braid": true, "lmode": 3, "puff": 5},
	"veiloak": {"name": "Veil oak", "habit": "spread", "H": [24, 32], "R": [12, 16], "rb": [0.9, 1.5], "boughs": 7,
		"leaf": [0x5a2290, 0x6a2aa0, 0x7a38b8, 0x4a1a7a], "bark": [0x4a3a48, 0x3e3040, 0x5a4858],
		"card": "card.shelfoak", "bset": "bark.bark_brown_01", "lean": [50, 64], "bole": 1.2, "forks": 4, "twigs": 3, "droop": -0.02, "lk": 1.1},
	"silverscrub": {"name": "Silver scrub", "habit": "stems", "H": [0.8, 2], "R": [0.8, 1.8], "rb": [0.08, 0.15], "boughs": 7,
		"leaf": [0xb0bca8, 0xa0ac98, 0xc0ccb8], "bark": [0x7a6a60],
		"card": "card.sage", "bset": "bark.smooth", "lean": [24, 44], "bole": 0.5, "forks": 2, "twigs": 3, "droop": 0.0, "lk": 1.0, "pale": true,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	# --- the ranges' conifers (RANGES): the records of xanadu/xa_station_flora.gd REC. The pine: a clear pale bole, long level boughs in its
	# upper half, tufted at the ends. The spire: drooping tiers from near the foot, their tips lifting. The krummholz: a mat laid down the wind ---
	"agatepine": {"name": "Agate pine", "habit": "pine", "H": [14, 26], "R": [4, 7], "rb": [0.4, 0.75],
		"leaf": [0x2e5a52, 0x3a6a60, 0x24504a], "bark": [0xffffff, 0xf4ece4, 0xfff2ea],      # (white: the agate's own bands, untinted)
		"card": "card.pine", "bset": "bark.marble", "btile": 2.6, "lk": 1.0, "lum": 1.25,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	"mistspruce": {"name": "Mist spruce", "habit": "spire", "H": [16, 30], "R": [2.4, 3.8], "rb": [0.35, 0.6],
		"leaf": [0x163a3a, 0x1c4440, 0x123234], "bark": [0x6a6470, 0x5a5662, 0x787080],
		"card": "card.spruce", "bset": "bark.spruce", "hang": true, "lk": 1.0, "lum": 1.45,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	"krummholz": {"name": "Agate krummholz", "habit": "krumm", "H": [1.5, 2.9], "R": [1.8, 3.2], "rb": [0.12, 0.22], "boughs": 10,
		"leaf": [0x2e5a52, 0x3a6a60, 0x24504a], "bark": [0xffffff, 0xf4ece4, 0xfff2ea], "btile": 1.3,
		"card": "card.pine", "bset": "bark.marble", "lk": 1.0, "lum": 1.25,
		"leaf_roughness": 0.90, "leaf_specular": 0.16},
	# --- 5 new KLPLANT-native Xanadu species (no legacy kit mesh; registered via KLPlantSwap.register_native) ---
	"pompomspire": {"name": "Sunpom spire", "habit": "pompom", "H": [7.5, 13.5], "R": [2.2, 3.6], "rb": [0.22, 0.38],
		"flare": 2.1, "bset": "bark.cord.braided", "bark": [0x9e7a56, 0x8a6848, 0xb08a64], "btile": 1.5, "bark_con": 1.40,
		"card": "card.sword", "cells": [0, 2, 4, 6, 8], "leaf": [0x5e8a48, 0x729e56, 0x4c763a, 0x86ad66],
		"lum": 1.24, "leaf_roughness": 0.90, "leaf_specular": 0.18},
	"prismgum": {"name": "Serpent prismgum", "habit": "serpent", "H": [11.0, 19.0], "R": [6.5, 10.5], "rb": [0.55, 0.95], "boughs": 5,
		"bole": 1.4, "lean": [44, 62], "forks": 3, "twigs": 3, "droop": -0.06, "lk": 1.48, "puff": 2, "flare": 2.05,
		"bset": "bark.prismgum", "untinted_bark": true, "bark_lift": 0.90, "bark_con": 1.85, "bark_sat": 2.15, "btile": 1.5,
		"card": "card.prismgum", "leaf_cells": 1, "hang": true, "leaf": [0x4c8a36, 0x5c9a40, 0x3e7a2e],
		"lum": 1.18, "leaf_roughness": 0.84, "leaf_specular": 0.24},
	"chromaoak": {"name": "Chroma oak", "habit": "spread", "H": [16.0, 26.0], "R": [8.5, 13.5], "rb": [0.85, 1.40], "boughs": 7,
		"bole": 1.35, "lean": [48, 66], "forks": 4, "twigs": 2, "droop": -0.02, "lk": 1.35, "puff": 1, "flare": 2.0,
		"bset": "bark.wavy.slate", "bark": [0x3c3a44, 0x4a444c, 0x32303a], "bark_con": 1.38, "btile": 2.0,
		"card": "card.leaf.miombo", "leaf_cells": 1, "untinted_leaf": true, "leaf_lift": 1.18,
		"leaf": [0xe03a2a, 0xf48a24, 0xc82858, 0xf8c030],
		"leaf_irid": Color(1.42, 0.70, 1.55, 0.52), "lum": 1.14, "leaf_roughness": 0.84, "leaf_specular": 0.24},
	"amethystgiant": {"name": "Amethyst hangvine giant", "habit": "spread", "H": [18.0, 28.0], "R": [9.0, 14.0], "rb": [0.95, 1.55], "boughs": 6,
		"bole": 1.7, "lean": [38, 56], "forks": 3, "twigs": 2, "droop": -0.03, "lk": 1.48, "puff": 2, "flare": 1.85,
		"bset": "bark.wrung", "bark": [0x7e48a6, 0x9058b8, 0x6a3890], "bark_con": 1.45, "btile": 2.0,
		"trunk_irid": Color(1.24, 0.86, 1.44, 0.30),
		"card": "card.broadleaf.cloud",
		"leaf": [0x7c28a8, 0x9a36c4, 0x621c8e, 0xb848d8],
		"leaf_irid": Color(1.45, 0.42, 0.92, 0.46), "beards": [7, 11, 0.75, 0.95, 0.18],
		"lum": 1.32, "leaf_roughness": 0.84, "leaf_specular": 0.24},
	"swirlpine": {"name": "Swirlbark ribbonpine", "habit": "cone", "H": [20.0, 34.0], "R": [4.2, 6.8], "rb": [0.55, 0.95],
		"bole": 7.5, "n": 13, "lean": [70, 86], "lmax": 0.24, "cp": 0.68, "droop": -0.05, "lk": 1.22,
		"bset": "bark.wavy.slate", "bark": [0x6e5e88, 0x7e6878, 0x5c6a7a], "bark_con": 1.95, "bark_sat": 1.85, "btile": 1.5,
		"trunk_irid": Color(1.32, 0.96, 0.62, 0.36),
		"card": "card.pine", "leaf": [0x86a034, 0xa8ad34, 0x48704c, 0xc0aa38],
		"lum": 1.32, "leaf_roughness": 0.90, "leaf_specular": 0.16},
}


static func keys() -> Array:
	var k: Array = SPECIES.keys()
	k.sort()
	return k


static func _lin(hex: int) -> Vector3:
	var c := Color.hex((hex << 8) | 0xff).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)


static func _mean_lin(hexes: Array) -> Vector3:
	var s := Vector3.ZERO
	for h: Variant in hexes:
		s += _lin(int(h))
	return s / float(maxi(1, hexes.size()))


## the tint taking a set's mean to the species' (linear, per channel, clamped), as an sRGB Color for a source_color uniform
static func _tint(set_id: String, hexes: Array, lo: float, hi: float) -> Color:
	var m: Vector3 = MEAN.get(set_id, Vector3(0.3, 0.3, 0.3))
	var t := _mean_lin(hexes)
	var k := Vector3(clampf(t.x / maxf(m.x, 0.01), lo, hi), clampf(t.y / maxf(m.y, 0.01), lo, hi), clampf(t.z / maxf(m.z, 0.01), lo, hi))
	return Color(k.x, k.y, k.z).linear_to_srgb()


## a species' preset (empty for one not ported)
static func preset(key: String) -> Dictionary:
	if not SPECIES.has(key):
		return {}
	var S: Dictionary = SPECIES[key]
	var habit := str(S["habit"])
	var pr: Dictionary
	if habit == "own":
		pr = (load("res://krator/lplant/lplant_presets.gd") as Script).call(key)
	elif habit == "flame":
		pr = _flame(S)
	elif habit == "cone" or habit == "column":
		pr = _cone(S)
	elif habit == "spire":
		pr = _spire(S)
	elif habit == "pine":
		pr = _pine(S)
	elif habit == "krumm":
		pr = _mat(S)
	elif habit == "pompom":
		pr = _pompom(S)
	elif habit == "serpent":
		pr = _serpent(S)
	else:
		pr = _spread(S, habit)
	pr["name"] = "xa." + key
	pr["species"] = key
	pr["fit_h"] = S["H"]
	pr["fit_r"] = S["R"]
	# a tree's twigs are thicker than a bush's: the far LODs drop wood by the tree's size
	pr["lod_r_k"] = clampf(lerpf(float(S["H"][0]), float(S["H"][1]), 0.5) / 7.0, 1.0, 4.0)
	pr["r_root"] = lerpf(float(S["rb"][0]), float(S["rb"][1]), 0.5) * 0.75
	pr["flare"] = float(S.get("flare", 1.45))
	pr["leaf"] = S["card"]
	pr["leaf_cells"] = int(S.get("leaf_cells", 9))
	pr["bark"] = S["bset"]
	var bset := str(S["bset"])
	if KBARK.has(key):
		var kb: Array = KBARK[key]
		bset = "biomes/xanadu/tex/bark%d.albedo.webp" % int(kb[0])
		pr["bark"] = bset
		pr["bark_n"] = KBARK_N[int(kb[0])]
		# the owner, 2026-12-16: "a little washed out": every kit bark's pattern a third stronger again
		pr["bark_con"] = float(kb[1]) * 1.3
		# the agate's own colours a third richer (it takes no tint to carry them)
		pr["bark_sat"] = 1.35 if int(kb[0]) == 1 else 1.0
	if S.has("bark_n"):
		pr["bark_n"] = S["bark_n"]
	if S.has("bark_con"):
		pr["bark_con"] = float(S["bark_con"])
	if S.has("bark_sat"):
		pr["bark_sat"] = float(S["bark_sat"])
	if S.has("cells"):
		pr["leaf_cell_list"] = S["cells"]
	# btile: metres a bark tile spans (the agate's bands are a metre and more, the kit's 4 round its bole)
	if S.has("btile"):
		pr["bark_tile"] = float(S["btile"])
	if S.has("ribbon_w"):
		pr["ribbon_w"] = S["ribbon_w"]
	if S.has("dome_cap"):
		pr["dome_cap"] = S["dome_cap"]
	if S.has("fruit"):
		pr["fruit"] = (S["fruit"] as Dictionary).duplicate(true)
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
		sh["leaf_tint"] = _tint(str(S["card"]), S["leaf"], 0.10, 3.5)
	if int(S.get("leaf_uv_mode", 0)) > 0:
		sh["leaf_uv_mode"] = int(S["leaf_uv_mode"])
	# hang: every card of the species hangs and its sheet draws the frond stem-up (the kit's willow sheet), where a library
	# sprig grows tip-up: leaf_flip_v off reads the cell from its top at the card's base (the wind still lifts a card by its
	# tip); lum: a brightness the shader's shade takes
	if bool(S.get("hang", stem_on_top(str(S["card"])))):
		sh["leaf_flip_v"] = false
	if S.has("lum"):
		var k := float(S["lum"])
		sh["leaf_tint"] = Color((sh["leaf_tint"] as Color).r * k, (sh["leaf_tint"] as Color).g * k, (sh["leaf_tint"] as Color).b * k)
	# the agate is painted in its own colours: untinted
	if S.has("bark_tint_lin"):
		var bl: Color = S["bark_tint_lin"]
		sh["trunk_tint"] = Color(bl.r, bl.g, bl.b).linear_to_srgb()
	elif bool(S.get("untinted_bark", false)):
		var bk_l := float(S.get("bark_lift", 1.0))
		sh["trunk_tint"] = Color(bk_l, bk_l, bk_l)
	else:
		sh["trunk_tint"] = Color.WHITE if bset.ends_with("bark1.albedo.webp") else _tint(bset, S["bark"], 0.3, 3.0)
	# the kit's bark draws brighter than the Realistic Tree trunk shades it (its bark shader, no crown AO on the bole):
	# calibrated under v4 Burley + crevice-AO + cotangent-normal wood shading
	if KBARK.has(key):
		var tt: Color = sh["trunk_tint"]
		var g := (tt.r + tt.g + tt.b) / 3.0
		var is_agate := bset.ends_with("bark1.albedo.webp")
		var lift := 1.18 if is_agate else 0.95
		var sat_k := 1.35 if is_agate else 1.20
		sh["trunk_tint"] = Color((g + (tt.r - g) * sat_k) * lift, (g + (tt.g - g) * sat_k) * lift, (g + (tt.b - g) * sat_k) * lift)
	if S.has("leaf_irid"):
		var li: Color = S["leaf_irid"]
		sh["leaf_irid"] = Vector4(li.r, li.g, li.b, li.a)
	if S.has("trunk_irid"):
		var ti: Color = S["trunk_irid"]
		sh["trunk_irid"] = Vector4(ti.r, ti.g, ti.b, ti.a)
	var lt: Color = sh["leaf_tint"]
	sh["scatter_tint"] = Color(lt.r * 1.08, lt.g * 1.08, lt.b * 1.0)
	sh["scattering_exposure"] = 2.25 if pale else 1.65
	sh["edge_scattering_minimum_power"] = 0.34 if pale else 0.26
	sh["leaf_roughness"] = float(S.get("leaf_roughness", 0.88))
	sh["leaf_specular"] = float(S.get("leaf_specular", 0.22))
	# card.blossom's keyed halo (grey stair-steps at alpha 0.4 to 0.85, a tenth of its shown pixels) cut off
	if str(S["card"]) == "card.blossom":
		sh["leaf_alpha_scissors_threshold"] = 0.82
	if S.has("shader_over"):
		var so: Dictionary = S["shader_over"]
		for sk: String in so.keys():
			sh[sk] = so[sk]
	pr["shader"] = sh
	pr.erase("bark_tint")
	pr.erase("tint")
	return pr


static func _f(x: float) -> String:
	return "%.3f" % x


## spread, stems and weep: a bole forking into leaning boughs (or several stems from the ground), forks, then twigs
static func _spread(S: Dictionary, habit: String) -> Dictionary:
	var n := int(S.get("boughs", 6))
	var lean: Array = S["lean"]
	var forks := int(S.get("forks", 3))
	var tw := int(S.get("twigs", 3))
	var droop := float(S.get("droop", 0.0))
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.3 + 0.028 * Hm, 0.32, 1.4) * float(S.get("lk", 1.0))
	var lf := "rr(%s,%s,20)" % [_f(lf_a * 0.8), _f(lf_a * 1.15)]
	var weep := habit == "weep"
	var bole := float(S.get("bole", 1.0))
	# THE SIGNATURES (2026-12-15): a card's mode (wisteria's racemes hang, the braided cloud tree's puff), extra cards at
	# a twig's tip (a puff), strands hanging from the tips (W: the frost willow's curtains, wisteria's racemes) or from
	# the boughs (V: the beard tree's beards), pads of flat cards at the boughs' ends (P: the cloud pine), a braid of
	# stems round the axis (~), a bottle bole (!)
	var lmode := int(S.get("lmode", 0))
	var LF := ("L(%s, %d)" % [lf, lmode]) if lmode != 0 else ("L(%s)" % lf)
	var tipx := ""
	for i in range(int(S.get("puff", 0))):
		tipx += " " + LF
	var st: Array = S.get("strands", [])
	var bd: Array = S.get("beards", [])
	var pads := bool(S.get("pads", false))
	if not st.is_empty():
		tipx += " W(l)"
	var ax := ""
	if habit == "stems" and bool(S.get("braid", false)):
		# three stems on a helix round the axis, each tilted t = 30 deg and turned 30 deg a step: on a circle of r0 = d sin t / 2 sin(15) = 0.966 d
		var k := 10
		var d := bole * 0.26
		for i in range(3):
			ax += "[ ~(%s) &(90) f(%s) ^(90) +(30) " % [_f(120.0 * i), _f(d * 0.966)]
			for j in range(k):
				ax += "F(%s) ~(30) " % _f(d)
			ax += "$ &(rr(%s,%s,%d)) B(rr(1.4,1.7,%d), 0) ] " % [_f(float(lean[0])), _f(float(lean[1])), 50 + i, 60 + i]
	elif habit == "stems":
		for i in range(n):
			ax += "[ /(%s + rr(-20,20,%d)) &(rr(%s,%s,%d)) F(%s) B(rr(1.5,1.9,%d), 0) ] " % [_f(360.0 * i / n), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, _f(bole * 0.6), 10 * i + 13]
	else:
		var bt: Array = S.get("bottle", [])
		if bool(S.get("sinuous", false)):
			ax = "F(%s) &(rr(12,20,2)) F(%s) ^(rr(16,26,3)) /(rr(40,90,4)) F(%s) " % [_f(bole * 0.35), _f(bole * 0.35), _f(bole * 0.35)]
		elif bt.is_empty():
			ax = "F(%s) F(%s) /(rr(0,360,2)) &(rr(1,5,3)) F(%s) " % [_f(bole * 0.4), _f(bole * 0.3), _f(bole * 0.3)]
		else:
			# a bottle bole: the radius factor at each of its points, the bole in as many steps
			for j in range(bt.size()):
				ax += "!(%s) F(%s) " % [_f(float(bt[j])), _f(bole / float(bt.size()))]
			ax += "/(rr(0,360,2)) "
		for i in range(n):
			ax += "[ /(%s + rr(-18,18,%d)) &(rr(%s,%s,%d)) B(rr(1.6,1.95,%d), 0) ] " % [_f(360.0 * i / n), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13]
		if bool(S.get("leader", false)):
			ax += "[ &(rr(2,8,90)) B(1.9, 0) ]"
		else:
			ax += "[ &(rr(14,26,90)) B(1.4, 1) ]"
	var flat := bool(S.get("flat", false))
	# a weeper's twigs run long (continuation 0.9) and bend down; a cloud pine's lie flat in pads
	var ck := 0.9 if weep else 0.78
	var tpitch := "^(rr(10,25,16)) " if flat else ""
	var tdroop := "Q(%s) " % _f(droop) if droop != 0.0 else ""
	var b1 := "F(l) [ +(rr(24,40,1)) &(rr(4,16,2)) B(l*0.72, o+1) ] /(rr(110,150,3)) F(l*0.8) [ -(rr(24,40,4)) &(rr(4,16,5)) B(l*0.7, o+1) ] ^(rr(2,10,6)) B(l*0.82, o+1)"
	var b2 := "F(l) /(rr(80,140,7)) [ +(rr(28,44,8)) B(l*0.76, o+1) ] [ -(rr(22,38,9)) ^(rr(0,8,10)) B(l*0.8, o+1) ]"
	if bool(S.get("sinuous", false)):
		b1 = "F(l*0.38) +(rr(18,30,1)) &(rr(10,18,2)) F(l*0.36) -(rr(22,36,3)) ^(rr(10,18,4)) [ +(rr(24,38,5)) B(l*0.72, o+1) ] /(rr(95,140,6)) F(l*0.34) [ -(rr(22,36,7)) B(l*0.70, o+1) ] B(l*0.76, o+1)"
		b2 = "F(l*0.38) -(rr(18,30,8)) ^(rr(8,16,9)) F(l*0.36) +(rr(22,36,10)) &(rr(10,18,11)) /(rr(75,130,12)) [ +(rr(24,38,13)) B(l*0.74, o+1) ] [ -(rr(22,36,14)) B(l*0.76, o+1) ]"
	if not bd.is_empty():
		b1 = b1.replace("F(l*0.8) [", "F(l*0.8) [ V(l) ] [")
		b2 = b2.replace("F(l) /(", "F(l) [ V(l) ] /(")
	var bterm := tdroop + tpitch + "C(l*%s, o)" % _f(0.9 if weep else 0.8)
	var bend := "F(l*0.6) " + LF
	if pads:
		bterm = "F(l*0.5) P(l)"
		bend = "F(l*0.5) P(l)"
	var end := {
		"B(l,o)": bend,
		"C(l,o)": "F(l*0.6) [ &(rr(35,55,30)) %s ] %s%s" % [LF, LF, tipx],
	}
	# a strand: Q bends it down a segment at a time, a hanging card at each joint; some tips hang none
	var strand := func(cnt: int, seg: float, card: String) -> String:
		var s := "[ Q(-0.9) "
		for j in range(cnt):
			s += "F(l*%s) %s " % [_f(seg), card]
		return s + "]"
	if not st.is_empty():
		# a strand's card mode (st[5], 1 by default). 4: a ribbon, one card the curtain's length (st[3] of the species'
		# height, in metres: a card is not scaled with the wood) hung from a short arch of st[0] to st[1] segments
		var smode := int(st[5]) if st.size() > 5 else 1
		var alts: Array = [{"p": float(st[2]), "then": ""}]
		if smode == 4:
			var rl := Hm * float(st[3])
			var lr := "L(rr(%s,%s,21), 4)" % [_f(rl * 0.7), _f(rl * 1.15)]
			for ns in range(int(st[0]), int(st[1]) + 1):
				var arch := "[ Q(-0.9) "
				for j in range(ns):
					arch += "F(l*%s) " % _f(float(st[4]))
				alts.append({"p": 1.0, "then": arch + lr + " ]"})
		else:
			var lw := "L(rr(%s,%s,21), 1)" % [_f(lf_a * float(st[3]) * 0.82), _f(lf_a * float(st[3]) * 1.18)]
			for ns in range(int(st[0]), int(st[1]) + 1):
				alts.append({"p": 1.0, "then": strand.call(ns, float(st[4]), lw)})
		end["W(l)"] = alts
	if not bd.is_empty():
		var lv := "L(rr(%s,%s,22), 1)" % [_f(lf_a * float(bd[3]) * 0.8), _f(lf_a * float(bd[3]) * 1.15)]
		var alts: Array = [{"p": float(bd[2]), "then": ""}]
		for nb in range(int(bd[0]), int(bd[1]) + 1):
			alts.append({"p": 1.0, "then": strand.call(nb, float(bd[4]), lv)})
		end["V(l)"] = alts
	if pads:
		# a pad: a level ring of flat cards on short spokes, a smaller ring above it, a crown of two: a cloud of needles
		var LP := "L(%s, 2)" % ("rr(%s,%s,23)" % [_f(lf_a * 1.2), _f(lf_a * 1.6)])
		var pad := "$(1) %s " % LP
		for i in range(10):
			pad += "[ +(%s) F(l*0.2) %s F(l*0.16) %s ] " % [_f(36.0 * i + 7.0), LP, LP]
		pad += "[ ^(90) F(l*0.1) &(90) $(1) %s " % LP
		for i in range(7):
			pad += "[ +(%s) F(l*0.15) %s ] " % [_f(51.4 * i + 25.0), LP]
		pad += "] [ ^(90) F(l*0.18) %s %s ]" % [LP, LP]
		end["P(l)"] = pad
	return {
		"axiom": ax,
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.03,
		"r_tip": clampf(Hm * 0.0010, 0.005, 0.020),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": forks + tw + 3,
		"max_modules": 36000,
		"bark_tile": 1.8,
		"leaf_cells": 9,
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
				{"if": "o < %d" % (forks + tw), "p": 0.6, "then": "F(l) [ &(rr(30,55,12)) %s ] /(137.5) [ +(rr(25,45,13)) C(l*0.72, o+1) ] C(l*%s, o+1)" % [LF, _f(ck)]},
				{"if": "o < %d" % (forks + tw), "p": 0.4, "then": "F(l) [ -(rr(25,45,14)) C(l*0.7, o+1) ] /(137.5) [ ^(rr(20,40,15)) %s ] C(l*%s, o+1)" % [LF, _f(ck + 0.02)]},
				{"if": "o >= %d" % (forks + tw), "then": "F(l) %s%s" % [LF, tipx]},
			],
		},
		"end": end,
	}


## cone and column: an excurrent leader, three laterals a node shortening up the stem (young at the top: they start late)
## THE FLAME CYPRESS (the owner, 2026-12-16: the kit's column "reads as a flat surface"; the kit's notes: "a Mediterranean
## column that twists as it rises, like a flame: dark sprays wound in a spiral, a whorled foot, bronze at the tips"):
## foliage to the foot on a short bole, a leader that winds a slow helix as it rises (each node turned and tipped a
## little, the tropism pulling it back up), three steep sprays a node on the golden angle plus a turn, their reach a
## flame's profile (widest a quarter up, a long taper to a flicking tip), each spray a dense fan of short twigs, so the
## column has depth and lumps where the kit's lathe was smooth
static func _flame(S: Dictionary) -> Dictionary:
	var N := int(S.get("n", 30))
	var lean: Array = S["lean"]
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var Rm := lerpf(float(S["R"][0]), float(S["R"][1]), 0.5)
	var lf_a := clampf(0.3 + 0.028 * Hm, 0.32, 1.4) * float(S.get("lk", 1.0))
	var lf := "rr(%s,%s,20)" % [_f(lf_a * 0.8), _f(lf_a * 1.15)]
	# a spray's reach (in the leader's units: a node is 1): the flame's profile on u = o / N, about the crown's radius
	# over the node's length at its widest
	var k := Rm / (Hm / float(N)) * 0.95
	var sl := "(%s * pow(max(o, 0.6) / %s, 0.3) * pow(1.0 - o / %s, 1.35) + 0.2)" % [_f(k * 2.0), _f(float(N)), _f(float(N + 1))]
	var la := "rr(%s,%s,%%d)" % [_f(float(lean[0])), _f(float(lean[1]))]
	var node := "F(l) [ &(%s) S(%s, 0) ] /(rr(110,130,2)) [ &(%s) S(%s, 0) ] /(rr(110,130,4)) [ &(%s) S(%s, 0) ] /(rr(150,175,6)) &(rr(1.5,3.5,7)) T(l*0.995, o+1)" % [la % 1, sl, la % 3, sl, la % 5, sl]
	return {
		"axiom": "F(0.5) /(rr(0,360,2)) T(1, 0)",
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.09,
		"r_tip": 0.008,
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": N + 6,
		"max_modules": 60000,
		"bark_tile": 1.8,
		"leaf_cells": 9,
		"leaf_aspect": 1.0,
		"leaf_lift": 0.35,
		"leaf_out": 0.35,
		"leaf_fold": 0.12,
		"leaf_sphere_n": 0.55,
		"wind_power": 0.1,
		"rules": {
			"T(l,o)": [
				{"if": "o < %d" % N, "then": node},
				{"if": "o >= %d" % N, "then": "F(l*0.7) [ &(25) L(%s) ] [ ^(25) L(%s) ] L(%s)" % [lf, lf, lf]},
			],
			# a spray: it rises along the column (the up tropism), fanning into short twigs, every twig carded
			"S(l,o)": [
				{"if": "o < 2", "then": "F(l*0.4) [ +(rr(28,44,8)) S(l*0.55, o+1) ] [ -(rr(28,44,9)) S(l*0.55, o+1) ] [ &(rr(20,40,10)) L(%s) ] F(l*0.35) [ ^(rr(20,40,11)) L(%s) ] S(l*0.6, o+1)" % [lf, lf]},
				{"if": "o >= 2", "then": "F(l*0.5) L(%s) [ +(40) L(%s) ] [ -(40) L(%s) ] F(l*0.4) L(%s)" % [lf, lf, lf, lf]},
			],
		},
		"end": {
			"T(l,o)": "F(l) L(%s)" % lf,
			"S(l,o)": "F(l*0.5) L(%s) L(%s)" % [lf, lf],
		},
	}

static func _cone(S: Dictionary) -> Dictionary:
	var N := int(S.get("n", 16))
	var lean: Array = S["lean"]
	var lm := float(S.get("lmax", 0.3)) * float(N)
	var cp := float(S.get("cp", 0.8))
	var droop := float(S.get("droop", -0.05))
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.3 + 0.028 * Hm, 0.32, 1.4) * float(S.get("lk", 1.0))
	var lf := "rr(%s,%s,20)" % [_f(lf_a * 0.8), _f(lf_a * 1.15)]
	var sl := "(%s * pow(1.0 - o / %s, %s) + 0.35)" % [_f(lm), _f(float(N)), _f(cp)]
	var la := "rr(%s,%s,%%d)" % [_f(float(lean[0])), _f(float(lean[1]))]
	var stems := int(S.get("stems", 1))
	var ax := ""
	if stems > 1:
		for i in range(stems):
			ax += "[ /(%s) &(rr(5,12,%d)) F(1.2) T(1, 0) ] " % [_f(360.0 * i / stems), 40 + i]
	elif S.has("bole"):
		var bl := float(S["bole"])
		ax = "F(%s) F(%s) /(rr(0,360,2)) &(rr(1,4,3)) F(%s) T(1, 0)" % [_f(bl * 0.36), _f(bl * 0.34), _f(bl * 0.30)]
	else:
		ax = "F(1.0) F(0.8) /(rr(0,360,2)) T(1, 0)"
	var node := "F(l) [ &(%s) S(%s, 0) ] /(rr(100,140,2)) [ &(%s) S(%s, 0) ] /(rr(100,140,4)) [ &(%s) S(%s, 0) ] /(rr(20,50,6)) T(l*0.985, o+1)" % [la % 1, sl, la % 3, sl, la % 5, sl]
	return {
		"axiom": ax,
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.06,
		"r_tip": clampf(0.008 * maxf(1.0, Hm / 9.0), 0.008, 0.020),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": N + 4,
		"max_modules": 36000,
		"bark_tile": 1.8,
		"leaf_cells": 9,
		"leaf_aspect": 1.0,
		"leaf_lift": 0.3,
		"leaf_out": 0.5,
		"leaf_fold": 0.12,
		"leaf_sphere_n": 0.4,
		"wind_power": 0.1,
		"rules": {
			"T(l,o)": [
				{"if": "o < %d" % N, "then": node},
				{"if": "o >= %d" % N, "then": "F(l*0.6) L(%s) [ &(30) L(%s) ]" % [lf, lf]},
			],
			"S(l,o)": [
				{"if": "o < 2", "then": "Q(%s) F(l*0.45) [ &(rr(30,50,7)) L(%s) ] [ +(rr(30,50,8)) S(l*0.5, o+1) ] [ -(rr(30,50,9)) S(l*0.5, o+1) ] F(l*0.4) [ ^(rr(30,50,10)) L(%s) ] S(l*0.55, o+1)" % [_f(droop), lf, lf]},
				{"if": "o >= 2", "then": "F(l*0.6) L(%s) [ +(35) L(%s) ] [ -(35) L(%s) ]" % [lf, lf, lf]},
			],
		},
		"end": {
			"T(l,o)": "F(l) L(%s)" % lf,
			"S(l,o)": "F(l*0.5) L(%s)" % lf,
		},
	}


## THE SPIRE (the mist spruce): whorls of four or five boughs from near the foot to the tip, shortening to nothing; the low ones hang and lift at
## their ends, the high ones reach up. A bough is a feather: at every joint a spray to either hand and one hanging under it, smaller toward the
## tree's tip, so the tiers read as tiers, and the needles as needles (laid quite flat, the low ones were blades to an eye at their own height). The tree's units are metres at its middle height
static func _spire(S: Dictionary) -> Dictionary:
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var Rm := lerpf(float(S["R"][0]), float(S["R"][1]), 0.5)
	var step := 0.82
	var N := int(round((Hm - 2.0) / step))
	var lf := clampf(0.3 + 0.028 * Hm, 0.32, 1.4) * float(S.get("lk", 1.0))
	# a bough's length and its sprays' size, by how far up the crown it stands
	var up := "(o / %s)" % _f(float(N))
	var long := "((%s * pow(1.0 - 0.97 * %s, 0.82) + 0.10) * rr(0.80, 1.10, %%d))" % [_f(maxf(0.6, Rm - 0.45 * lf)), up]
	var size := "(%s * (1.0 - 0.58 * %s))" % [_f(lf), up]
	var lean := "(rr(96, 108, %%d) - 52.0 * %s)" % up
	var ring := ""
	for i in 5:
		ring += "[ &(%s) S(%s, 0, %s) ] /(rr(62,82,%d)) " % [lean % (3 * i + 1), long % (3 * i + 2), size, 3 * i + 3]
	# and sprays that hang close about the stem, so it is seen in glimpses only
	for i in 7:
		ring += "[ /(%s + rr(-12,12,%d)) &(rr(62,84,%d)) F(%s*rr(0.50,0.72,%d)) &(rr(50,74,%d)) L(%s) ] " % [_f(360.0 / 7.0 * i + 36.0), 40 + i, 47 + i, size, 54 + i, 61 + i, size]
	return {
		"axiom": "F(0.7) F(0.7) /(rr(0,360,2)) &(rr(0.5,2.5,3)) F(0.6) T(%s, 0)" % _f(step),
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.05,
		"r_tip": 0.010,
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": N + 6,
		"max_modules": 60000,
		"bark_tile": 1.8,
		"leaf_cells": 9,
		"leaf_aspect": 1.0,
		"leaf_lift": 0.0,
		"leaf_out": 0.25,
		"leaf_fold": 0.18,
		"leaf_sphere_n": 0.6,
		"far_keep": 0.36,
		"wind_power": 0.1,
		"rules": {
			"T(l,o)": [
				{"if": "o < %d" % N, "then": "F(l) %s/(rr(20,50,17)) T(l, o+1)" % ring},
				{"if": "o >= %d" % N, "then": "F(l*0.5) [ &(24) L(%s) ] [ ^(24) L(%s) ] F(l*0.5) L(%s)" % [_f(lf * 0.46), _f(lf * 0.46), _f(lf * 0.5)]},
			],
			"S(l,o,k)": [
				{"if": "o < 3 and l > k * 0.62", "then": "Q(0.05) F(l*0.32) [ +(rr(38,58,21)) &(rr(4,26,26)) L(k*rr(0.72,1.0,22)) ] [ -(rr(38,58,23)) &(rr(4,26,27)) L(k*rr(0.72,1.0,24)) ] [ &(rr(28,56,25)) L(k*0.74) ] S(l*0.80, o+1, k*0.93)"},
				{"if": "o >= 3 or l <= k * 0.62", "then": "F(l*0.4) L(k) [ +(32) &(12) L(k*0.8) ] [ -(32) &(16) L(k*0.8) ]"},
			],
		},
		"end": {
			"T(l,o)": "F(l) L(%s)" % _f(lf * 0.5),
			"S(l,o,k)": "F(l*0.4) L(k, 2)",
		},
	}


## THE PINE (the agate pine): a clear bole in the agate tree's own bands (biomes/xanadu/stations/ranges), then in the upper half whorls of long level boughs, the lowest the longest, each forking flat and
## ending in pads of needles; two or three limbs of the lower crown reach up. The crown is broad and round-topped, with sky between its layers
static func _pine(S: Dictionary) -> Dictionary:
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var Rm := lerpf(float(S["R"][0]), float(S["R"][1]), 0.5)
	var lf := clampf(0.3 + 0.028 * Hm, 0.32, 1.4) * float(S.get("lk", 1.0))
	var bole := Hm * 0.44
	var step := 1.25
	var N := int(round((Hm - bole - 0.6) / step))
	var up := "(o / %s)" % _f(float(N))
	var long := "(%s * (1.0 - 0.50 * pow(%s, 1.4)) * rr(0.72, 1.08, %%d))" % [_f((Rm - 0.6 * lf) / 1.30), up]
	var lean := "(rr(74, 90, %%d) - 34.0 * %s)" % up
	var ring := ""
	for i in 4:
		ring += "[ &(%s) S(%s, 0) ] /(rr(78,102,%d)) " % [lean % (3 * i + 1), long % (3 * i + 2), 3 * i + 3]
	var LP := "L(rr(%s,%s,31), 2)" % [_f(lf * 0.85), _f(lf * 1.15)]
	var LT := "L(rr(%s,%s,32), 3)" % [_f(lf * 0.62), _f(lf * 0.85)]
	var pad := "$(1) %s " % LP
	for i in 5:
		pad += "[ +(%s) F(%s) %s ] " % [_f(72.0 * i + 14.0), _f(lf * 0.30), LP]
	pad += "[ ^(90) F(%s) %s %s ]" % [_f(lf * 0.16), LT, LT]
	return {
		"axiom": "F(%s) F(%s) /(rr(0,360,2)) &(rr(1,4,3)) F(%s) T(%s, 0)" % [_f(bole * 0.36), _f(bole * 0.34), _f(bole * 0.30), _f(step)],
		"angle": 30.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.05,
		"r_tip": 0.014,
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": N + 6,
		"max_modules": 60000,
		"bark_tile": 1.8,
		"leaf_cells": 9,
		"leaf_aspect": 1.0,
		"leaf_lift": 0.2,
		"leaf_out": 0.5,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.5,
		"wind_power": 0.1,
		"rules": {
			"T(l,o)": [
				{"if": "o < %d" % N, "then": "F(l) %s/(rr(20,50,17)) &(rr(0,4,18)) T(l*0.985, o+1)" % ring},
				{"if": "o >= %d" % N, "then": "F(l*0.6) P(l)"},
			],
			"S(l,o)": [
				{"if": "o < 2 and l > %s" % _f(lf * 0.7), "then": "Q(0.03) F(l*0.52) [ +(rr(28,48,21)) S(l*rr(0.50,0.66,22), o+1) ] [ -(rr(28,48,23)) S(l*rr(0.50,0.66,24), o+1) ] F(l*0.28) S(l*0.46, o+1)"},
				{"if": "o >= 2 or l <= %s" % _f(lf * 0.7), "then": "F(l*0.5) P(l)"},
			],
		},
		"end": {
			"T(l,o)": "F(l) P(l)",
			"S(l,o)": "F(l*0.5) P(l)",
			"P(l)": pad,
		},
	}


## THE KRUMMHOLZ (the agate pine at the treeline): knee-high boughs all round a short butt, creeping out and lifting at their ends, longest down
## the wind and cut short on its windward side, every one a row of needle pads: a thicket a man wades, not a small tree
static func _mat(S: Dictionary) -> Dictionary:
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var Rm := lerpf(float(S["R"][0]), float(S["R"][1]), 0.5)
	var n := int(S.get("boughs", 10))
	var lf := clampf(0.20 + 0.10 * Hm, 0.30, 0.62) * float(S.get("lk", 1.0))
	var ax := "~(0) F(0.10) "
	for i in n:
		# (the wind blows along the plant's own -z: no roll at all is down the wind)
		var a := 360.0 * float(i) / float(n)
		var lee := 0.5 + 0.5 * cos(deg_to_rad(a))
		# (every other one lies on the ground and hides the foot: that stood out, bare and orange, under a mat that hung clear of it)
		ax += "[ /(%s + rr(-14,14,%d)) &(rr(%s,%d)) %sS(%s * rr(0.8,1.12,%d), 0) ] " % [_f(a), 4 * i + 11, "74,90" if i % 2 == 0 else "93,99", 4 * i + 12, "" if i % 2 == 0 else "Q(0.02) ",
			_f(Rm * lerpf(0.46, 1.0, lee) * 0.94), 4 * i + 13]
	# (its middle, a low dome over them: as long as the mat is high, for build() draws every length to the species' height, and short ones drew the
	# whole mat out twice as wide)
	for i in 5:
		ax += "[ /(%s + rr(-20,20,%d)) &(rr(42,62,%d)) S(%s * rr(0.8,1.1,%d), 0) ] " % [_f(72.0 * i + 20.0), 90 + i, 80 + i, _f(Hm * 0.78), 100 + i]
	for i in 3:
		ax += "[ /(%s) &(rr(8,30,%d)) S(%s, 1) ] " % [_f(120.0 * i + 50.0), 110 + i, _f(Hm * 0.86)]
	var LP := "L(rr(%s,%s,31), 2)" % [_f(lf * 0.85), _f(lf * 1.2)]
	var LT := "L(rr(%s,%s,32), 3)" % [_f(lf * 0.7), _f(lf * 0.95)]
	var pad := "$(1) "
	for i in 3:
		pad += "[ +(%s) F(%s) %s ] " % [_f(120.0 * i + 20.0), _f(lf * 0.22), LP]
	pad += "[ ^(90) F(%s) %s %s ]" % [_f(lf * 0.14), LT, LT]
	return {
		"axiom": ax,
		"angle": 28.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.10,
		"r_tip": 0.008,
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": 8,
		"max_modules": 28000,
		"bark_tile": float(S.get("btile", 1.3)),
		"leaf_cells": 9,
		"leaf_aspect": 1.0,
		"leaf_lift": 0.3,
		"leaf_out": 0.5,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.5,
		"wind_power": 0.08,
		"rules": {
			"S(l,o)": [
				{"if": "o < 2 and l > %s" % _f(lf * 0.9), "then": "F(l*0.36) P(l) [ +(rr(26,48,21)) S(l*rr(0.42,0.60,22), o+1) ] [ -(rr(26,48,23)) S(l*rr(0.42,0.60,24), o+1) ] S(l*0.64, o+1)"},
				{"if": "o >= 2 or l <= %s" % _f(lf * 0.9), "then": "F(l*0.5) P(l) F(l*0.4) P(l)"},
			],
		},
		"end": {
			"S(l,o)": "F(l*0.5) P(l)",
			"P(l)": pad,
		},
	}


## Pom-pom habit: flared S-curved bole rising into a radial 3D sphere of spiky sword-leaf starbursts (Sunpom Spire).
static func _pompom(S: Dictionary) -> Dictionary:
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var Rm := lerpf(float(S["R"][0]), float(S["R"][1]), 0.5)
	var lf_a := clampf(Rm * 0.76, 1.25, 2.55)
	var L0 := "L(rr(%s,%s,20), 0)" % [_f(lf_a * 0.85), _f(lf_a * 1.15)]
	var L3 := "L(rr(%s,%s,21), 3)" % [_f(lf_a * 0.78), _f(lf_a * 1.08)]
	var bt := [2.25, 1.50, 1.08, 0.90, 0.80, 0.74, 0.78]
	var bole := maxf(4.8, Hm * 0.72)
	var ax := ""
	var tilts := [8.0, 4.0, -3.0, -6.0, -2.0, 4.0, 3.0]
	for j in range(bt.size()):
		ax += "!(%s) &(%.1f) F(%s) " % [_f(float(bt[j])), float(tilts[j]), _f(bole / float(bt.size()))]
	var spk := maxf(0.55, Rm * 0.42)
	# Top apex + 4 rings (upper +40 deg x6, inner-mid +64 deg x4, equatorial +88 deg x6, lower skirt +124 deg x6) = 23 spokes
	ax += "[ &(2) F(%s) %s %s %s ] " % [_f(spk), L0, L3, L3]
	var rings := [[40.0, 6, 0.0, 1.0], [64.0, 4, 45.0, 0.78], [88.0, 6, 30.0, 1.0], [124.0, 6, 15.0, 0.94]]
	var sid := 10
	for rg: Array in rings:
		var pitch := float(rg[0])
		var cnt := int(rg[1])
		var off := float(rg[2])
		var sk := float(rg[3])
		for i in range(cnt):
			sid += 1
			var yaw := off + 360.0 * float(i) / float(cnt)
			ax += "[ /(%s + rr(-10,10,%d)) &(%s + rr(-8,8,%d)) F(%s) %s [ +(22) %s ] [ -(22) %s ] ] " % [
				_f(yaw), sid, _f(pitch), sid + 40, _f(spk * sk), L0, L3, L3
			]
	return {
		"axiom": ax,
		"angle": 25.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.015,
		"r_tip": clampf(Hm * 0.0022, 0.014, 0.032),
		"pipe_e": 2.1,
		"r_max": float(S["rb"][1]),
		"max_gen": 3,
		"max_modules": 12000,
		"bark_tile": float(S.get("btile", 1.5)),
		"leaf_cells": int(S.get("leaf_cells", 9)),
		"leaf_aspect": 1.0,
		"leaf_lift": 0.0,
		"leaf_out": 0.95,
		"leaf_fold": 0.14,
		"leaf_sphere_n": 0.85,
		"wind_power": 0.10,
		"rules": {},
		"end": {},
	}


## Serpent habit: strongly root-flared sinuous trunk splitting into writhing S-wave boughs with drooping lance sprays.
static func _serpent(S: Dictionary) -> Dictionary:
	var n := int(S.get("boughs", 5))
	var lean: Array = S.get("lean", [44, 62])
	var forks := int(S.get("forks", 3))
	var tw := int(S.get("twigs", 2))
	var droop := float(S.get("droop", -0.06))
	var bole := float(S.get("bole", 1.4))
	var Hm := lerpf(float(S["H"][0]), float(S["H"][1]), 0.5)
	var lf_a := clampf(0.34 + 0.032 * Hm, 0.42, 1.45) * float(S.get("lk", 1.0))
	var LF := "L(rr(%s,%s,20), 1)" % [_f(lf_a * 0.85), _f(lf_a * 1.18)]
	var tipx := ""
	for _i in range(int(S.get("puff", 1))):
		tipx += " " + LF
	var bt := [1.75, 1.32, 1.05, 0.92]
	var ax := ""
	var btw := [14.0, -18.0, 12.0, -8.0]
	for j in range(bt.size()):
		ax += "!(%s) +(%.1f) &(%.1f) F(%s) " % [_f(float(bt[j])), float(btw[j]), float(btw[j]) * 0.6, _f(bole / float(bt.size()))]
	ax += "/(rr(0,360,2)) "
	for i in range(n):
		ax += "[ /(%s + rr(-20,20,%d)) &(rr(%s,%s,%d)) B(rr(1.5,1.9,%d), 0) ] " % [
			_f(360.0 * float(i) / float(maxi(1, n))), 10 * i + 11, _f(float(lean[0])), _f(float(lean[1])), 10 * i + 12, 10 * i + 13
		]
	ax += "[ &(rr(12,24,90)) B(1.5, 1) ]"
	var s1 := "F(l*0.46) +(rr(28,44,1)) ^(rr(10,20,2)) F(l*0.46) -(rr(32,50,3)) &(rr(8,18,4)) [ +(rr(24,38,5)) B(l*0.72, o+1) ] /(rr(90,145,6)) [ -(rr(24,38,7)) B(l*0.74, o+1) ]"
	var s2 := "F(l*0.50) -(rr(26,42,8)) &(rr(10,20,9)) F(l*0.42) +(rr(28,44,10)) [ +(rr(22,36,11)) B(l*0.75, o+1) ] /(rr(80,130,12)) B(l*0.78, o+1)"
	return {
		"axiom": ax,
		"angle": 32.0,
		"tropism": Vector3.UP,
		"tropism_e": 0.02,
		"r_tip": clampf(Hm * 0.0012, 0.008, 0.022),
		"pipe_e": 2.0,
		"r_max": float(S["rb"][1]),
		"max_gen": forks + tw + 3,
		"max_modules": 36000,
		"bark_tile": float(S.get("btile", 2.0)),
		"leaf_cells": int(S.get("leaf_cells", 1)),
		"leaf_aspect": 0.95,
		"leaf_lift": 0.15,
		"leaf_out": 0.65,
		"leaf_fold": 0.12,
		"leaf_sphere_n": 0.55,
		"wind_power": 0.12,
		"rules": {
			"B(l,o)": [
				{"if": "o < %d" % forks, "p": 0.52, "then": s1},
				{"if": "o < %d" % forks, "p": 0.48, "then": s2},
				{"if": "o >= %d" % forks, "then": "Q(%s) C(l*0.78, o)" % _f(droop)},
			],
			"C(l,o)": [
				{"if": "o < %d" % (forks + tw), "p": 0.55, "then": "F(l*0.85) [ &(rr(28,48,13)) %s ] /(137.5) [ +(rr(25,42,14)) C(l*0.72, o+1) ] C(l*0.78, o+1)" % LF},
				{"if": "o < %d" % (forks + tw), "p": 0.45, "then": "F(l*0.85) [ -(rr(25,42,15)) C(l*0.70, o+1) ] /(137.5) [ ^(rr(20,38,16)) %s ] C(l*0.80, o+1)" % LF},
				{"if": "o >= %d" % (forks + tw), "then": "F(l*0.85) %s%s" % [LF, tipx]},
			],
		},
		"end": {
			"B(l,o)": "F(l*0.55) " + LF,
			"C(l,o)": "F(l*0.55) [ &(rr(35,55,30)) %s ] %s%s" % [LF, LF, tipx],
		},
	}
