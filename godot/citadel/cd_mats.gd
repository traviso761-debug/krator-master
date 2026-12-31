extends "res://sanctum/sn_mats.gd"
## THE CITADEL'S MATERIALS (2026-12-24), on the Sanctum's table and loader (godot/sanctum/sn_mats.gd, in place): its keys all work here. New are
##   CD          named surfaces: the Xanadui's own patterns (core/materials/patterns/xanadu, xanadu-atitlan), stones, tiles, pictures (tools/art.js)
##   family.hue  a stuff in any colour of HUES: "pt.ma" is lime paint in madder, "sk.mg" silk in magenta. FAM says how each stuff takes a colour
## A spec with "cs" is a shader of godot/citadel/shaders: "art": a picture of data/art, "libs": the four stones of an inlay.
## hour(day, dark) sets what follows the clock: the light behind the stained glass, the sun on the water.

const CS := "res://citadel/shaders/"
const ART := "res://citadel/data/art/"
const X := "patterns/xanadu/"
const A := "patterns/xanadu-atitlan/"

## The owner, 2026-12-24: *"I'd prefer to avoid it looking like a kid's show"*; and on 2026-12-26, when that had turned to grey: *"The more realistic palace is ok but we don't need to
## desaturate the whole city. Xanadu is meant to be extravagant and colorful"*. So: what a colour lies ON is real (lime, glaze, silk, stone, all of it worn and streaked), and the colour
## itself has its whole strength, that of the strongest things people have ground, boiled and burnt for it: cinnabar, orpiment, malachite, turquoise glaze, lapis, cochineal, indigo.
## MUTED is what they were for the two days between (--fx-off=cd_full shows it, to compare), OLD what they were before (--fx-off=cd_sober).
const HUES := {"cr": "a2101b", "sf": "e2710a", "go": "dc9d10", "gr": "0c6439", "tq": "04938d", "bl": "0f34ac", "vi": "571e90", "wh": "ece3d0",
	"ma": "742c1f", "or": "d64c0a", "li": "91a50e", "em": "047c50", "sy": "54a6d0", "nv": "0c1d56", "mg": "b00f63", "pk": "da5f8b", "cm": "e5d1a4", "bk": "131216",
	"gy": "8d887e", "br": "5f3920", "sl": "474f5a", "oc": "c88b2c", "ro": "d08870", "pl": "461644", "dg": "0b3d2c", "ic": "c6e0e3",
	"ox": "5a100f"}      # (oxblood)
const MUTED := {"cr": "84191d", "sf": "c4661c", "go": "bd8a2b", "gr": "1c4733", "tq": "1f7d76", "bl": "1b3a7e", "vi": "44275f", "wh": "e6dcc6",
	"ma": "6b2417", "or": "b0491c", "li": "85862e", "em": "145c45", "sy": "6a9cac", "nv": "0f1b38", "mg": "871c49", "pk": "bf6f74", "cm": "dcc9a2", "bk": "131216",
	"gy": "8a857c", "br": "553726", "sl": "4b4a47", "oc": "ae7d38", "ro": "b78573", "pl": "36182f", "dg": "102e28", "ic": "c2d4d3", "ox": "4a1511"}
const OLD := {"cr": "980a18", "sf": "e06a06", "go": "dc9c0c", "gr": "0f4a2c", "tq": "06867e", "bl": "0f2f94", "vi": "4c1a80", "wh": "ece4d2",
	"ma": "80280f", "or": "d84a0a", "li": "93a608", "em": "046b44", "sy": "62aacb", "nv": "0c1a42", "mg": "a80a5c", "pk": "df6590", "cm": "e4d0a8", "bk": "131216",
	"gy": "8e8a84", "br": "5c3a24", "sl": "4a525a", "oc": "c08a3a", "ro": "c98a78", "pl": "3a1636", "dg": "0e2f24", "ic": "cfe3e6", "ox": "4a1511"}

const BRICK := {"": [Vector3(0.400, 0.262, 0.160), Vector3(0.330, 0.172, 0.104), Color(0.34, 0.22, 0.14)], "b": [Vector3(0.500, 0.372, 0.236), Vector3(0.420, 0.270, 0.160), Color(0.45, 0.33, 0.21)],
	"r": [Vector3(0.265, 0.098, 0.060), Vector3(0.170, 0.058, 0.040), Color(0.22, 0.08, 0.05)]}

## stuffs that take a colour: norm: the picture's own mean is divided out, so the hue is what one sees
const FAM := {
	"pach": {"cs": "cd_pachy", "lib": "hide.pachyderm", "norm": true},                                                                                                          # ... with its folds: only what tools/make_glyptodont.py makes, or Beast.plain has been over
	"hide": {"lib": "hide.pachyderm", "tile": 0.9, "sat": 0.3, "norm": true, "macro_k": 0.4, "nscale": 1.0, "spec": 0.25},                                                        # a beast's skin
	"lw": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 3.7, "norm": true, "nscale": 0.45, "flake": 0.25, "cloud": 0.55, "brush": 0.32, "spec": 0.22, "hand": 1.08},              # the same within doors, where no rain has drawn it out
	"pt": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.42, "cloud": 0.62, "brush": 0.75, "spec": 0.30},              # lime paint
	"pq": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.22, "cloud": 0.46, "brush": 0.30, "spec": 0.30},              # ... and lime laid on last summer: on a strong blue the rain's streaks looked like the grain of a cloth
	"ta": {"cs": "cd_wall", "lib": "plaster.ochre", "tile": 3.4, "norm": true, "nscale": 0.14, "flake": 0.10, "cloud": 0.95, "brush": 0.85, "rough_mul": 0.36, "rough_add": 0.08, "rough_min": 0.14, "spec": 0.5},   # polished lime (tadelakt)
	"tl": {"cs": "cd_pic", "art": "pi_tile", "size": Vector2(0.52, 0.52), "metres": true, "tess": 0.0, "age": 0.35, "rough": 0.20, "sat": 1.0},                    # glazed tile, a gilt seed in every star of it
	"rm": {"lib": "earth.rammed", "tile": 3.0, "sat": 0.0, "norm": true, "macro_k": 0.65, "nscale": 0.9, "spec": 0.12},                                       # rammed earth, lift upon lift
	"ad": {"lib": "earth.adobe.pale", "tile": 2.6, "sat": 0.25, "norm": true, "macro_k": 0.5, "nscale": 0.6, "spec": 0.2},                                       # adobe, painted
	"pw": {"lib": "ground.gypsum.crust", "tile": 0.62, "sat": 0.0, "norm": true, "macro_k": 0.0, "nscale": 0.55, "spec": 0.04},                                  # a powder, heaped
	"pg": {"lib": "ground.sand.black", "tile": 0.30, "sat": 0.0, "norm": true, "macro_k": 0.0, "nscale": 1.0, "spec": 0.16},                                     # grains
	"gz": {"lib": "ceramic.glaze", "tile": 1.6, "sat": 0.0, "norm": true, "calm": 0.7, "macro_k": 0.5, "nscale": 0.18, "rough_mul": 0.5, "rough_add": 0.04, "rough_min": 0.10, "spec": 0.6},   # glaze, a whole surface of it
	"st": {"lib": "stone.stucco.yeseria", "tile": 1.5, "sat": 0.0, "norm": true, "macro_k": 0.2, "nscale": 1.1, "spec": 0.35},                                  # carved stucco
	"gg": {"cs": "cd_ganch", "art": "gn_deep", "lib": "plaster.ganch.carved", "tile": 2.3, "norm": true, "nscale": 1.2, "gild": 1.0},                           # ... its straps gilded
	"fs": {"cs": "cd_fresco", "art": "tr_scroll", "lib": "plaster.white_stucco_02", "norm": true, "size": Vector2(0.59, 1.03), "turn": 1.0},                                  # painted lime, a scroll of vines on it (tools/make_trees.py)
	"ft": {"cs": "cd_fresco", "art": "tr_almond", "lib": "plaster.white_stucco_02", "norm": true, "size": Vector2(0, 0), "rub": Vector2(1.30, 1.75)},              # ... and a panel with a cypress and an almond tree: two of them side by side (UV 0 to .5 and .5 to 1)
	"sx": {"cs": "cd_starcross", "norm": true},                                                                                                                 # glazed stars and crosses, the crosses in this colour
	"gn": {"cs": "cd_ganch", "art": "gn_deep", "lib": "plaster.ganch.carved", "tile": 1.6, "norm": true, "nscale": 1.1},                                       # carved ganch, star work, painted
	"cv": {"lib": "stone.dome.mamluk", "tile": 1.8, "sat": 0.0, "norm": true, "macro_k": 0.25, "nscale": 1.0, "spec": 0.35},                                    # a deep relief
	"la": {"cs": "cd_fresco", "art": "tr_lac", "lib": "wood.timber", "norm": true, "size": Vector2(0, 0), "tile": 1.3, "nscale": 0.16, "rub": Vector2(0.92, 1.34), "age": 0.34, "gloss": 0.33, "spec": 0.42, "cloudy": 0.40, "lime": Vector3(0.105, 0.060, 0.034)},      # the doors: lacquer, a flowering plant to each field (tools/make_lacquer.py; cd_doors.gd cuts them out of it)
	"lq": {"cs": "cd_wall", "lib": "wood.lacquer", "tile": 1.8, "norm": true, "nscale": 0.20, "flake": 0.62, "cloud": 0.7, "brush": 0.8, "below": Vector3(0.105, 0.050, 0.024), "rough_mul": 0.55, "rough_add": 0.04, "rough_min": 0.14, "spec": 0.55},
	"wd": {"cs": "cd_wall", "lib": "wood.painted", "tile": 1.5, "norm": true, "nscale": 0.9, "flake": 0.68, "cloud": 0.75, "brush": 0.95, "below": Vector3(0.17, 0.115, 0.07), "spec": 0.3},
	"sk": {"lib": "cloth.silk", "tile": 1.3, "sat": 0.0, "norm": true, "macro_k": 0.2, "nscale": 0.35, "rough_mul": 0.8, "rough_min": 0.34, "spec": 0.45, "both": true},
	"vt": {"lib": "cloth.velvet", "tile": 1.4, "sat": 0.0, "norm": true, "macro_k": 0.2, "nscale": 0.4, "rough_add": 0.15, "spec": 0.14},
	"da": {"lib": "cloth.brocade.damask", "tile": 1.2, "sat": 0.0, "norm": true, "macro_k": 0.15, "nscale": 0.4, "rough_add": 0.05, "spec": 0.3},
	"dr": {"cs": "cd_hang", "lib": "cloth.silk", "size": Vector2(1.3, 1.3), "metres": false, "sway": 0.10, "fold": 0.18, "sat": 0.0, "gold": 0.0, "gain": 1.7, "rough": 0.6, "sheen": 0.5, "thru": 0.85, "both": true},      # a long length of thin silk, hung, that the room's own air moves
	"lent": {"cs": "cd_lent", "lib": "cloth.brocade.damask", "both": true},      # a silk robe on a rod under a roof of glass (cd_ushers.gd): the day comes through it
	"fl": {"cs": "cd_hang", "lib": "cloth.silk", "size": Vector2(1.3, 1.3), "metres": false, "sway": 0.32, "fold": 0.12, "sat": 0.0, "gold": 0.0, "gain": 1.7, "rough": 0.55, "sheen": 0.6, "both": true},      # a flag: silk that the wind has (UV: v from where it is held, 0..1)
	"mu": {"lib": "cloth.cotton.muslin", "tile": 1.4, "sat": 0.0, "norm": true, "macro_k": 0.2, "nscale": 0.4, "rough_add": 0.2, "spec": 0.14, "both": true},
	"rp": {"lib": "cloth.rug.pile", "tile": 1.4, "sat": 0.0, "norm": true, "macro_k": 0.3, "nscale": 0.7, "rough_add": 0.2, "spec": 0.1},
	"mb": {"lib": "stone.marble.calacatta", "tile": 2.6, "turn_k": 0.8, "sat": 0.0, "norm": true, "macro_k": 0.2, "nscale": 0.18, "rough_mul": 0.55, "spec": 0.5},      # a coloured marble
	"sy": {"s": "sn_glow", "lib": "glass.frosted", "glows": 1.0, "energy": 0.9, "tile": 0.7, "lit": 1.0, "rim": 0.6},                                            # coloured glass or syrup with a lamp behind it
	"ln": {"s": "sn_glow", "lib": "glass.frosted", "glows": 1.0, "energy": 1.5, "tile": 0.7, "lit": 1.0, "rim": 0.6, "eve": 0.05},                               # ... whose lamp is lit at dusk
	"sd": {"lib": "fruit.seeds", "tile": 0.55, "sat": 0.0, "norm": true, "macro_k": 0.25, "nscale": 1.0, "spec": 0.3},                                            # grain, in the heap
	"kn": {"lib": "cloth.knit", "tile": 0.11, "sat": 0.0, "norm": true, "macro_k": 0.1, "nscale": 1.2, "rough_add": 0.2, "spec": 0.08},                          # knitted wool
	"wo": {"lib": "cloth.wool", "tile": 0.42, "sat": 0.0, "norm": true, "macro_k": 0.2, "nscale": 1.0, "rough_add": 0.2, "spec": 0.1},                          # wool
	"bu": {"lib": "cloth.weave.burlap", "tile": 0.115, "sat": 0.0, "norm": true, "macro_k": 0.4, "nscale": 0.8, "rough_add": 0.2, "spec": 0.1, "both": true},     # sacking
	"pp": {"lib": "paper.parchment", "tile": 1.2, "sat": 0.3, "norm": true, "macro_k": 0.4, "nscale": 0.5, "rough_add": 0.1, "spec": 0.2, "both": true},         # paper on laths, painted
	"le": {"lib": "leather.buckskin", "tile": 0.7, "sat": 0.0, "norm": true, "macro_k": 0.35, "nscale": 0.7, "rough_mul": 0.8, "spec": 0.35},                      # leather, dyed
	"cu": {"lib": "stone.cut", "tile": 2.4, "sat": 0.1, "norm": true, "macro_k": 0.5, "nscale": 0.6, "spec": 0.22},                                               # cut stone
}

const CD := {
	"shade": {"cs": "cd_shade", "gi": Color(0.02, 0.02, 0.02)},      # (never drawn: cd_zone.gd `sh`. It stops the sky's sun, and no lamp)
	"blind": {"cs": "cd_blind", "gi": Color(0.02, 0.02, 0.02)},      # (nor this: it stops lamps as well, those above all that stand for the sun behind a glazed hole)
	# stones and earths
	"glass": {"cs": "cd_clear", "cast": false, "gi": Color(0.5, 0.55, 0.52)},      # clear glass, a little green
	# the lamps (cd_parts.gd): ml.* enamelled glass, pl.* pierced brass, gc.* the clear glasses that the oil stands in; each in the colours of the lantern glasses g.*
	"ml.oil": {"cs": "cd_mosque", "art": "la_mosque", "glow": Vector3(1, 0.6, 0.26), "energy": 5.67, "lit": 1.0, "cast": false, "gi": Color(0.20, 0.15, 0.10), "emit": Color(1, 0.6, 0.26), "e": 0.7},
	"pl.oil": {"cs": "cd_pierced", "lib": "metal.brass.burnished", "glow": Vector3(1, 0.56, 0.22), "energy": 2.4, "lit": 1.0, "cast": false, "gi": Color(0.30, 0.20, 0.08), "emit": Color(1, 0.56, 0.22), "e": 0.35},
	"gc.oil": {"cs": "cd_clear", "tint": Vector3(0.42, 0.62, 0.52), "warm": Vector3(0.16, 0.085, 0.03), "cast": false, "gi": Color(0, 0, 0)},
	"ml.amber": {"cs": "cd_mosque", "art": "la_mosque", "glow": Vector3(1, 0.44, 0.1), "energy": 5.67, "lit": 1.0, "cast": false, "gi": Color(0.20, 0.15, 0.10), "emit": Color(1, 0.44, 0.1), "e": 0.7},
	"pl.amber": {"cs": "cd_pierced", "lib": "metal.brass.burnished", "glow": Vector3(1, 0.42, 0.1), "energy": 2.4, "lit": 1.0, "cast": false, "gi": Color(0.30, 0.20, 0.08), "emit": Color(1, 0.42, 0.1), "e": 0.35},
	"gc.amber": {"cs": "cd_clear", "tint": Vector3(0.9, 0.42, 0.08), "warm": Vector3(0.34, 0.1, 0.012), "cast": false, "gi": Color(0, 0, 0)},
	"ml.rose": {"cs": "cd_mosque", "art": "la_mosque", "glow": Vector3(1, 0.3, 0.3), "energy": 5.04, "lit": 1.0, "cast": false, "gi": Color(0.20, 0.15, 0.10), "emit": Color(1, 0.3, 0.3), "e": 0.7},
	"pl.rose": {"cs": "cd_pierced", "lib": "metal.brass.burnished", "glow": Vector3(1, 0.2, 0.26), "energy": 2.2, "lit": 1.0, "cast": false, "gi": Color(0.30, 0.20, 0.08), "emit": Color(1, 0.2, 0.26), "e": 0.35},
	"gc.rose": {"cs": "cd_clear", "tint": Vector3(0.8, 0.1, 0.22), "warm": Vector3(0.3, 0.022, 0.05), "cast": false, "gi": Color(0, 0, 0)},
	"ml.lime": {"cs": "cd_mosque", "art": "la_mosque", "glow": Vector3(0.72, 0.92, 0.26), "energy": 4.62, "lit": 1.0, "cast": false, "gi": Color(0.20, 0.15, 0.10), "emit": Color(0.72, 0.92, 0.26), "e": 0.7},
	"pl.lime": {"cs": "cd_pierced", "lib": "metal.brass.burnished", "glow": Vector3(0.56, 0.86, 0.16), "energy": 2, "lit": 1.0, "cast": false, "gi": Color(0.30, 0.20, 0.08), "emit": Color(0.56, 0.86, 0.16), "e": 0.35},
	"gc.lime": {"cs": "cd_clear", "tint": Vector3(0.3, 0.62, 0.1), "warm": Vector3(0.1, 0.2, 0.02), "cast": false, "gi": Color(0, 0, 0)},
	"ml.sky": {"cs": "cd_mosque", "art": "la_mosque", "glow": Vector3(0.36, 0.66, 1), "energy": 5.04, "lit": 1.0, "cast": false, "gi": Color(0.20, 0.15, 0.10), "emit": Color(0.36, 0.66, 1), "e": 0.7},
	"pl.sky": {"cs": "cd_pierced", "lib": "metal.brass.burnished", "glow": Vector3(0.22, 0.58, 1), "energy": 2.2, "lit": 1.0, "cast": false, "gi": Color(0.30, 0.20, 0.08), "emit": Color(0.22, 0.58, 1), "e": 0.35},
	"gc.sky": {"cs": "cd_clear", "tint": Vector3(0.08, 0.34, 0.8), "warm": Vector3(0.02, 0.09, 0.26), "cast": false, "gi": Color(0, 0, 0)},
	"ml.violet": {"cs": "cd_mosque", "art": "la_mosque", "glow": Vector3(0.62, 0.4, 1), "energy": 5.04, "lit": 1.0, "cast": false, "gi": Color(0.20, 0.15, 0.10), "emit": Color(0.62, 0.4, 1), "e": 0.7},
	"pl.violet": {"cs": "cd_pierced", "lib": "metal.brass.burnished", "glow": Vector3(0.5, 0.24, 1), "energy": 2.2, "lit": 1.0, "cast": false, "gi": Color(0.30, 0.20, 0.08), "emit": Color(0.5, 0.24, 1), "e": 0.35},
	"gc.violet": {"cs": "cd_clear", "tint": Vector3(0.34, 0.1, 0.72), "warm": Vector3(0.09, 0.025, 0.24), "cast": false, "gi": Color(0, 0, 0)},
	"candle": {"s": "sn_glow", "lib": "plaster.white_stucco_02", "glow": Vector3(1.0, 0.56, 0.20), "energy": 0.30, "tile": 0.4, "flick": 1.0, "lit": 1.0, "cast": false},      # beeswax, the flame in its top
	"al.o": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.58, 0.25), "energy": 1.15, "tile": 0.42, "rim": 0.42, "flick": 0.35, "lit": 1.0, "eve": 0.06},      # a bowl of alabaster with a flame in it
	"hl.b": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.10, 0.27, 1.0), "energy": 0.72, "tile": 0.6, "rim": 0.25, "flick": 0.30, "lit": 1.0, "eve": 0.08}, "hl.y": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.55, 0.08), "energy": 0.62, "tile": 0.6, "rim": 0.25, "flick": 0.30, "lit": 1.0, "eve": 0.08},      # the panes of a lantern of two minds
	"egg.p": {"cs": "cd_pane", "lib": "stone.alabaster", "tint": "d3c8b2", "glow": Vector3(1.0, 0.72, 0.42), "energy": 1.10, "deep": 1.0, "tall": 2.75, "foot": 0.37, "spread": 0.46, "veil": 0.62, "cloudy": 1.3, "hoops": 0.6, "gloss": 0.20, "lit": 1.0, "cast": false, "eve": 0.05, "e": 1.8},      # the Dome's pearls: a shell of milk glass, a third full of oil, and a flame on it
	"horn.p": {"cs": "cd_pane", "lib": "paper.parchment", "tint": "a07a44", "glow": Vector3(1.0, 0.54, 0.19), "energy": 2.0, "spread": 0.32, "veil": 0.42, "streak": 1.0, "lit": 1.0, "cast": false, "eve": 0.05},      # a pane of horn with a flame behind it
	"horn.s": {"cs": "cd_pane", "lib": "paper.parchment", "tint": "a07a44", "glow": Vector3(1.0, 0.54, 0.19), "energy": 2.0, "spread": 0.32, "veil": 0.42, "streak": 1.0, "lit": 1.0, "cast": false, "eve": 0.05, "soon": true},
	"linen.p": {"cs": "cd_pane", "lib": "cloth.cotton.muslin", "tint": "d8c7a0", "glow": Vector3(1.0, 0.57, 0.24), "energy": 1.45, "deep": 1.0, "tall": 2.59, "foot": 0.30, "spread": 0.50, "veil": 0.46, "cloudy": 1.2, "hoops": 5.0, "gloss": 0.62, "lit": 1.0, "cast": false, "eve": 0.05},      # ... waxed linen over five wires
	"linen.s": {"cs": "cd_pane", "lib": "cloth.cotton.muslin", "tint": "d8c7a0", "glow": Vector3(1.0, 0.57, 0.24), "energy": 1.45, "deep": 1.0, "tall": 2.59, "foot": 0.30, "spread": 0.50, "veil": 0.46, "cloudy": 1.2, "hoops": 5.0, "gloss": 0.62, "lit": 1.0, "cast": false, "eve": 0.05, "soon": true},
	"talc.p": {"cs": "cd_pane", "lib": "stone.alabaster", "tint": "b3a88c", "glow": Vector3(1.0, 0.58, 0.24), "energy": 1.7, "deep": 1.21, "tall": 2.76, "foot": 0.30, "spread": 0.27, "veil": 0.40, "cloudy": 2.0, "gloss": 0.24, "lit": 1.0, "cast": false, "eve": 0.05},      # ... talc, split thin
	"talc.s": {"cs": "cd_pane", "lib": "stone.alabaster", "tint": "b3a88c", "glow": Vector3(1.0, 0.58, 0.24), "energy": 1.7, "deep": 1.21, "tall": 2.76, "foot": 0.30, "spread": 0.27, "veil": 0.40, "cloudy": 2.0, "gloss": 0.24, "lit": 1.0, "cast": false, "eve": 0.05, "soon": true},
	"al.r": {"s": "sn_glow", "lib": "stone.onyx", "glow": Vector3(1.0, 0.40, 0.16), "energy": 1.25, "tile": 0.42, "rim": 0.42, "flick": 0.35, "lit": 1.0, "eve": 0.06},      # ... of the red kind
	"pl.gourd": {"cs": "cd_pierced", "lib": "bark.birch", "tint": Vector3(0.150, 0.062, 0.020), "metal": 0.0, "cells": Vector2(14.0, 11.0), "glow": Vector3(1.0, 0.50, 0.16), "energy": 2.2, "lit": 1.0, "cast": false, "gi": Color(0.10, 0.05, 0.02), "emit": Color(1.0, 0.50, 0.16), "e": 0.30},      # a gourd with holes burnt in it
	"g.lees": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.36, 0.05), "energy": 0.20, "tile": 0.5, "flick": 1.0, "lit": 1.0},      # the oil under a flame
	"net": {"lib": "plaster.white_stucco_02", "tile": 2.8, "tint": "fbf6ea", "macro_k": 0.25, "nscale": 0.18, "calm": 0.45, "rough_mul": 0.8, "spec": 0.4},           # the white of the vaults
	"red": {"lib": "rock.sandstone.red", "tile": 2.6, "tint": "c39c8a", "macro_k": 0.8, "nscale": 0.6, "sat": 0.82, "spec": 0.22},
	"reda": {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "96675b", "macro_k": 0.6, "sat": 0.50, "gain": 0.92, "spec": 0.20},                                               # red sandstone, coursed
	"buff": {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "ecdcbc", "macro_k": 0.6, "sat": 0.8, "spec": 0.26},
	"poly": {"lib": "rock.basalt.polygonal", "tile": 3.6, "tint": "f4e8d8", "gain": 1.5, "macro_k": 0.6, "nscale": 0.8, "sat": 0.6, "spec": 0.22},                                 # the platform: stones of many corners, fitted dry
	"ablaq": {"lib": "masonry.ablaq.basalt", "tile": 2.4, "macro_k": 0.35, "nscale": 0.5},
	"amaz": {"lib": "stone.amazonite", "tile": 1.8, "rough_mul": 0.6, "macro_k": 0.2, "nscale": 0.18, "sat": 0.95},
	"ammo.d": {"lib": "stone.ammolite.opalshell", "tile": 1.1, "tint": "8d8274", "sat": 0.45, "rough_mul": 0.6, "macro_k": 0.4, "nscale": 0.3, "spec": 0.6},      # (a column stands out of doors, and three hundred winters go over it)
	"amaz.d": {"lib": "stone.amazonite", "tile": 1.8, "tint": "7d8f86", "sat": 0.55, "rough_mul": 0.7, "macro_k": 0.4, "nscale": 0.2}, "laz.d": {"lib": "stone.amazonite", "tile": 1.6, "sat": 0.0, "norm": true, "tint": "1a2c5c", "rough_mul": 0.7, "macro_k": 0.4, "nscale": 0.18}, "buff.d": {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "b7a281", "macro_k": 0.8, "sat": 0.7, "spec": 0.24},
	"ammo": {"lib": "stone.ammolite.opalshell", "tile": 1.5, "rough_mul": 0.5, "macro_k": 0.2, "nscale": 0.2, "spec": 0.7},
	"opal": {"cs": "cd_opal", "cell": 0.034, "fire": 0.60, "gi": Color(0.42, 0.55, 0.60)},                                      # (cut and polished: cd_opal.gdshader)
	"opal.g": {"cs": "cd_opal", "cell": 0.021, "zone": 0.155, "body": Color(0.07, 0.11, 0.18), "deep": Color(0.008, 0.014, 0.034), "fire": 1.35, "rough": 0.07, "gi": Color(0.08, 0.14, 0.24)},      # (the great one)
	"opal.b": {"cs": "cd_opal", "cell": 0.060, "body": Color(0.10, 0.16, 0.26), "deep": Color(0.01, 0.02, 0.05), "fire": 1.15, "gi": Color(0.08, 0.14, 0.24)},      # black opal
	"dip": {"cs": "cd_dip", "lib": "cloth.linen.sea", "tile": 0.30, "gi": Color(0.05, 0.08, 0.20), "both": true},      # linen dipped in indigo by lengths, white at the hem: the Room of Dreams
	"silk.wind": {"cs": "cd_hang", "lib": "cloth.silk", "size": Vector2(1.3, 1.3), "metres": false, "sway": 0.11, "rate": 8.4, "travel": 5.6, "fold": 0.14, "sat": 0.0, "gold": 0.0, "tint": "ece3d0", "gain": 1.65, "rough": 0.52, "sheen": 0.65, "thru": 0.65, "both": true},
	"silk.wind.c": {"cs": "cd_hang", "lib": "cloth.silk", "size": Vector2(1.3, 1.3), "metres": false, "sway": 0.11, "rate": 7.8, "travel": 5.3, "fold": 0.14, "sat": 0.0, "gold": 0.0, "tint": "d9cdb4", "gain": 1.58, "rough": 0.54, "sheen": 0.60, "thru": 0.60, "both": true},
	"opals": {"cs": "cd_opals", "gi": Color(0.035, 0.040, 0.042)},      # a wall of small niches with a stone in each: the Room of Opals (UV: niches and rows)
	"opal.m": {"lib": "rock.opal.matrix", "tile": 1.6, "rough_mul": 0.6, "macro_k": 0.2, "nscale": 0.4},
	"laz": {"lib": "stone.amazonite", "tile": 1.6, "sat": 0.0, "norm": true, "tint": "1b3a96", "rough_mul": 0.6, "macro_k": 0.2, "nscale": 0.15},                   # lazuli
	"pdur": {"lib": "stone.pietra-dura", "tile": 1.6, "rough_mul": 0.6, "macro_k": 0.15, "nscale": 0.2},
	"yes": {"lib": "stone.stucco.yeseria", "tile": 1.6, "macro_k": 0.2, "nscale": 1.0},
	"maml": {"lib": "stone.dome.mamluk", "tile": 2.0, "macro_k": 0.3, "nscale": 1.0},
	"adobe": {"lib": "earth.adobe.pale", "tile": 2.6, "macro_k": 0.6, "nscale": 0.7, "spec": 0.2, "tint": "f4dcc0"},
	"clay": {"lib": "earth.floor.packed", "tile": 3.4, "sat": 0.36, "macro_k": 0.7, "nscale": 0.7, "spec": 0.12, "tint": "f6ecdc", "gain": 1.50},      # a roof or a yard of beaten clay (`ramm` has the lifts of a wall in it: laid flat they look like boards)
	"ramm": {"lib": "earth.rammed", "tile": 2.8, "macro_k": 0.5, "nscale": 0.7, "spec": 0.2, "tint": "e8b088", "gain": 1.2},
	"brk": {"lib": "brick.buff", "tile": 2.0, "macro_k": 0.6, "nscale": 0.8, "spec": 0.3},
	"brkr": {"lib": "brick.red", "tile": 1.8, "macro_k": 0.6, "nscale": 0.8, "spec": 0.3},
	"trav": {"lib": "stone.travertine", "tile": 3.4, "macro_k": 0.40, "nscale": 0.6, "rough_mul": 0.9, "spec": 0.35, "sat": 0.9},      # travertine, sawn
	"trav.f": {"lib": "stone.travertine", "tile": 4.6, "macro_k": 0.40, "nscale": 0.16, "rough_mul": 0.36, "rough_add": 0.04, "spec": 0.5, "sat": 0.9},      # and walked on until it shines
	"tuffa": {"lib": "stone.ashlar.tuff", "tile": 2.22, "macro_k": 0.4, "nscale": 0.9, "rough_mul": 0.95, "spec": 0.3, "sat": 0.7, "calm": 0.52},      # dark tuff in courses 37 cm high
	"noir": {"lib": "stone.marble.black", "tile": 2.4, "sat": 0.4, "calm": 0.45, "macro_k": 0.2, "nscale": 0.10, "rough_mul": 0.45, "rough_min": 0.10, "spec": 0.5},      # the black of the Hall of the Decree: its floor's stone, everywhere
	"basp": {"lib": "stone.basalt.polished", "tile": 1.9, "macro_k": 0.3, "nscale": 0.14, "rough_mul": 0.40, "rough_min": 0.11, "spec": 0.5, "tint": "ffffff", "gain": 0.55},
	"porph": {"lib": "stone.basalt.polished", "tile": 1.4, "sat": 0.0, "norm": true, "tint": "33191d", "macro_k": 0.35, "nscale": 0.14, "rough_mul": 0.42, "rough_min": 0.12, "spec": 0.5},
	"serp": {"lib": "stone.soapstone", "tile": 2.2, "macro_k": 0.3, "nscale": 0.18, "rough_mul": 0.5, "rough_min": 0.14, "spec": 0.5},
	"fernt": {"lib": "fibre.rope.twist", "tile": 0.45, "norm": true, "tint": "2f2a22", "sat": 0.30, "macro_k": 0.7, "nscale": 1.3, "rough_mul": 1.0, "spec": 0.06},      # a tree fern's foot: old stalks and the roots that hold them
	"ghat.d": {"lib": "stone.ghat.wet", "tile": 2.0, "tint": "a5a698", "macro_k": 0.6, "nscale": 1.1, "spec": 0.40},      # (where no sun comes)
	"moss.y": {"lib": "ground.moss002", "tile": 0.9, "norm": true, "tint": "4c5230", "sat": 0.38, "macro_k": 1.0, "nscale": 1.2, "rough_mul": 1.0, "spec": 0.08},      # moss in the light: this year's
	"ghat": {"lib": "stone.ghat.wet", "tile": 2.0, "macro_k": 0.45, "nscale": 1.1, "spec": 0.45},
	"blkw": {"lib": "wood.plank.smoked", "tile": 2.4, "sat": 0.1, "tint": "ffffff", "gain": 0.27, "macro_k": 0.4, "nscale": 0.6, "rough_mul": 0.55, "spec": 0.45},      # boards rubbed with soot and oil
	"gl.sheet": {"cs": "cd_glass", "art": "gl_sheet", "size": Vector2(2.7, 4.0), "deep": 1.15, "share": 1.5},      # alabaster in one piece, and on it the shadow of the tree outside (the garden end of the Long Passage)
	"gl.alab": {"cs": "cd_glass", "lib": "stone.alabaster", "size": Vector2(1.2, 1.2), "metres": true},      # panes of alabaster
	"gl.moss": {"cs": "cd_glass", "art": "gl_moss", "size": Vector2(3.1, 3.1)},
	"haz": {"lib": "brick.hazarbaf.buff_rose", "tile": 2.0, "macro_k": 0.4, "nscale": 0.8, "spec": 0.3},
	"wetr": {"lib": "stone.ghat.wet", "tile": 2.4, "macro_k": 0.5, "nscale": 0.6},
	"rock": {"lib": "rock.sandstone.red", "tile": 5.0, "tint": "e0b8a0", "macro_k": 0.6, "nscale": 1.0, "spec": 0.20},
	"leafpalm": {"lib": "surface.cushion", "tile": 0.8, "tint": "66834b", "rough_mul": 0.8, "spec": 0.16},
	"leafdark": {"lib": "surface.cushion", "tile": 0.8, "tint": "3c5a30", "rough_mul": 1.0, "spec": 0.08},
	"leaffern": {"lib": "surface.cushion", "tile": 0.8, "tint": "587a3c", "rough_mul": 1.0, "spec": 0.08},
	"lilyleaf": {"cs": "cd_pic", "lib": "card.lily.victoria", "size": Vector2(1.7, 1.7), "tess": 0.0, "age": 0.1, "sat": 0.72, "tint": Vector3(0.33, 0.37, 0.36), "rough": 0.42, "gi": Color(0.04, 0.08, 0.03)},
	"soil": {"lib": "ground.dirt", "tile": 1.1, "tint": "503b2c", "norm": true, "nscale": 1.3, "rough_mul": 1.0, "spec": 0.06},
	"soil.k": {"lib": "ground.peat.black", "tile": 1.1, "tint": "241f1b", "norm": true, "nscale": 1.2, "rough_mul": 1.0, "spec": 0.05},      # black earth, for the garden that has no colours
	# underfoot, out of doors
	# the Chasm's stone: as it lies (rockb), a loose piece of it (rockd), carved (rockh), dressed and polished (rockp)
	"rockb": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "water": Vector2(-7.72, 0.0215), "fall": Vector4(-3.0, 60.5, 9.0, 3.0), "gi": Color(0.24, 0.13, 0.09)},
	"rockd": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "moss": 0.7, "tile": 2.6, "gi": Color(0.24, 0.13, 0.09)},
	"rockh": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "water": Vector2(-6.6, 0.0), "fall": Vector4(-3.0, 62.5, 6.0, 2.0), "moss": 0.45, "rough_k": 0.45, "calm": 0.30, "gi": Color(0.20, 0.12, 0.09)},
	"rockv": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "water": Vector2(-6.6, 0.0), "fall": Vector4(-3.0, 62.5, 9.0, 60.0), "moss": 0.10, "rough_k": 0.7, "gain": 0.24, "calm": 0.4, "even": 0.95, "gi": Color(0.02, 0.014, 0.012)},      # (inside it: wet, and out of the sun for some hundred years)
	"rockc": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "water": Vector2(-6.6, 0.0), "fall": Vector4(-3.0, 62.5, 6.0, 2.0), "moss": 0.30, "rough_k": 0.30, "calm": 0.40, "creased": 1.0, "varnish": 0.85, "dust": 0.75, "mean": Vector3(0.150, 0.100, 0.080), "gi": Color(0.18, 0.11, 0.085)},      # (cd_z_chasm.gd: a cloak cut out of it)
	"rockf": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "moss": 0.0, "rough_k": 0.30, "calm": 0.62, "gain": 0.98, "gi": Color(0.30, 0.18, 0.12)},      # (her face: rubbed down, its beds only a blush in it)
	"rockp": {"cs": "cd_rock", "libs": {"band_a": "rock.sandstone.liesegang/albedo", "band_n": "rock.sandstone.liesegang/normal", "top_a": "ground.moss002/albedo", "top_n": "ground.moss002/normal", "low_a": "ground.shingle/albedo"}, "moss": 0.0, "tile": 3.0, "rough_k": 0.10, "shine": 0.80, "calm": 0.62, "even": 0.95, "gi": Color(0.18, 0.11, 0.085)},
	"rope": {"lib": "fibre.rope.twist", "tile": 0.32, "tint": "a8957a", "sat": 0.55, "macro_k": 0.2, "nscale": 1.2, "spec": 0.12},
	"hair": {"lib": "fibre.rope.twist", "tile": 0.5, "tint": "17130f", "macro_k": 0.2, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.35},      # (a horse's tail)
	# (a company's tails, dyed)
	"hair.cr": {"lib": "fibre.rope.twist", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "94160f", "macro_k": 0.4, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.3},
	"hair.sf": {"lib": "fibre.rope.twist", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "cf7a10", "macro_k": 0.4, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.3},
	"hair.bl": {"lib": "fibre.rope.twist", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "16357e", "macro_k": 0.4, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.3},
	"hair.gr": {"lib": "fibre.rope.twist", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "14613f", "macro_k": 0.4, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.3},
	"hairw": {"lib": "fibre.rope.twist", "tile": 0.5, "sat": 0.35, "tint": "d9d0bd", "gain": 1.3, "macro_k": 0.2, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.3},
	"plait": {"lib": "straw.plaited", "tile": 0.9, "macro_k": 0.4, "nscale": 1.1, "spec": 0.12}, "plait.o": {"lib": "straw.plaited", "tile": 0.9, "tint": "c79a58", "gain": 0.95, "macro_k": 0.6, "nscale": 1.1, "spec": 0.10},
	"track": {"lib": "earth.floor.packed", "tile": 2.6, "sat": 0.42, "tint": "f4e2cc", "gain": 1.30, "macro_k": 0.5, "nscale": 0.5, "spec": 0.28, "rough_mul": 0.85},
	"moss": {"lib": "ground.moss002", "tile": 2.2, "macro_k": 0.7, "nscale": 0.9, "rough_mul": 1.0, "spec": 0.15},
	"moss.n": {"lib": "ground.moss002", "tile": 2.2, "tint": "6c7a6c", "gain": 1.5, "macro_k": 0.8, "nscale": 0.9, "rough_mul": 1.0, "spec": 0.12},      # (by the Dome: moss that is nearly black)
	"leaf.n": {"lib": "surface.cushion", "tile": 0.8, "norm": true, "sat": 0.4, "tint": "4c4e38", "rough_mul": 1.0, "spec": 0.05},
	"cal.o": {"lib": "stone.marble.calacatta", "tile": 2.6, "turn_k": 0.8, "rough_mul": 1.3, "rough_add": 0.10, "macro_k": 0.1, "nscale": 0.18},      # (marble that has stood out in the weather)
	"lawn": {"lib": "ground.leafy_grass", "tile": 1.7, "tint": "d8ffb0", "macro_k": 0.7, "nscale": 0.8, "spec": 0.12},
	"marm": {"lib": "rock.marble.white", "tile": 3.4, "macro_k": 0.35, "nscale": 0.7, "rough_mul": 0.85, "spec": 0.35},      # marble that has lain a long time in the rain, with what grows in its cracks
	"marm.r": {"lib": "rock.marble.white", "tile": 1.3, "macro_k": 0.3, "nscale": 1.5, "spec": 0.25},      # ... and where it is broken
	"sint": {"lib": "ground.travertine.white", "tile": 1.7, "macro_k": 0.3, "nscale": 1.0, "sat": 0.75, "spec": 0.35},      # what hot water leaves behind it: small white terraces
	"grav": {"lib": "ground.gravel019", "tile": 1.5, "tint": "fff4e4", "gain": 1.2, "macro_k": 0.5, "nscale": 0.8, "spec": 0.2},
	"grav.r": {"lib": "ground.gravel019", "tile": 1.5, "tint": "f0a078", "gain": 1.1, "macro_k": 0.5, "nscale": 0.8, "spec": 0.2},
	"pb.star": {"lib": "res://citadel/data/art/pb_star", "tile": 1.6, "macro_k": 0.35, "nscale": 1.0, "spec": 0.22},      # walks of river pebbles, set on edge in lime (tools/make_pebble.py)
	"pb.rose": {"lib": "res://citadel/data/art/pb_rose", "tile": 1.6, "macro_k": 0.35, "nscale": 1.0, "spec": 0.22},
	"pb.scale": {"lib": "res://citadel/data/art/pb_scale", "tile": 2.4, "macro_k": 0.35, "nscale": 1.0, "spec": 0.22},
	"pb.vine": {"lib": "res://citadel/data/art/pb_vine", "tile": 1.6, "macro_k": 0.35, "nscale": 1.0, "spec": 0.22},      # (a border .533 m wide, three to a picture)
	"pb.moon": {"lib": "res://citadel/data/art/pb_moon", "tile": 1.6, "macro_k": 0.35, "nscale": 1.0, "spec": 0.22},      # (the giant through one day)
	"surk": {"lib": "ground.gravel019", "tile": 1.5, "sat": 0.22, "norm": true, "tint": "5e4541", "macro_k": 0.7, "nscale": 0.8, "spec": 0.10},      # bricks beaten to a gravel: what garden walks are strewn with here
	"cobb": {"lib": "paving.cobblestone_01", "tile": 2.4, "macro_k": 0.5, "nscale": 0.9, "spec": 0.25},
	"bark.r": {"lib": "bark.cedar.red", "tile": 1.7, "tint": "a25a40", "gain": 1.25, "macro_k": 0.6, "nscale": 1.2, "spec": 0.12}, "bark.c": {"lib": "bark.cedar.red", "tile": 1.7, "sat": 0.85, "macro_k": 0.6, "nscale": 1.4, "spec": 0.12}, "bark.g": {"lib": "bark.cedar.red", "tile": 1.7, "sat": 0.28, "norm": true, "tint": "5d5347", "macro_k": 0.5, "nscale": 1.4, "spec": 0.12}, "bark.o": {"lib": "bark.mossy", "tile": 1.5, "macro_k": 0.6, "nscale": 1.1, "spec": 0.12},
	"ende": {"lib": "wood.endgrain", "tile": 1.0, "sat": 0.22, "norm": true, "tint": "8d8779", "macro_k": 0.1, "nscale": 0.9, "spec": 0.12},      # the ends of split wood, a year old: pale, ...
	"ende.d": {"lib": "wood.endgrain", "tile": 1.0, "sat": 0.20, "norm": true, "tint": "655f54", "macro_k": 0.1, "nscale": 0.9, "spec": 0.12}, "ende.g": {"lib": "wood.endgrain", "tile": 1.0, "sat": 0.08, "norm": true, "tint": "77766f", "macro_k": 0.1, "nscale": 0.9, "spec": 0.12},      # ... or browner, or already grey
	"endg": {"lib": "wood.endgrain", "tile": 1.0, "tint": "e0b088", "gain": 1.15, "macro_k": 0.2, "nscale": 0.7, "spec": 0.15},      # (one slice of a trunk to a metre: its middle at uv 0.5)
	# what hangs in the winter garden's leaf
	"drop": {"cs": "cd_drop", "cast": false, "gi": Color(0, 0, 0)},
	# the dulcimer's own two woods: its back and sides, and the board that sings
	"mapl": {"cs": "cd_flamed", "lib": "wood.timber", "tint": "96703f", "deep": "4e311b", "flame": 0.62, "wide": 0.105, "board": 0.46, "gi": Color(0.26, 0.155, 0.068)},      # its floor: maple in waves (the inside of an instrument is never varnished: in two hundred years it goes the colour of honey)
	"mapl.s": {"cs": "cd_flamed", "lib": "wood.timber", "tint": "9c7341", "deep": "4e311b", "flame": 0.72, "wide": 0.115, "board": 0.62, "turn": 1.0, "gi": Color(0.28, 0.165, 0.072)},      # ... its ribs, where the grain runs round
	"spru": {"cs": "cd_flamed", "lib": "wood.timber", "tint": "b69261", "deep": "76522f", "flame": 0.10, "wide": 0.30, "winters": 0.45, "ring": 0.034, "gloss": 0.5, "gi": Color(0.40, 0.27, 0.135)},
	"cdr": {"cs": "cd_flamed", "lib": "wood.timber", "tint": "7d4a35", "deep": "4b271a", "flame": 0.08, "wide": 0.30, "winters": 0.60, "ring": 0.021, "board": 0.27, "gloss": 0.25, "gi": Color(0.20, 0.068, 0.036)},      # red cedar, board by board: no moth will live in it
	"spru.s": {"cs": "cd_flamed", "lib": "wood.timber", "tint": "b69261", "deep": "76522f", "flame": 0.10, "wide": 0.30, "winters": 0.40, "ring": 0.026, "turn": 1.0, "gloss": 0.5, "gi": Color(0.40, 0.27, 0.135)},
	"gnarl": {"lib": "wood.gnarled", "tile": 2.3, "macro_k": 0.4, "nscale": 0.6, "rough_mul": 0.62, "spec": 0.4}, "gnarl.d": {"lib": "wood.gnarled", "tile": 1.3, "tint": "6a4a34", "macro_k": 0.6, "nscale": 0.8, "spec": 0.2},      # the inside of an old tree, rubbed by hands
	"velm": {"lib": "organic.mossball", "tile": 1.3, "macro_k": 0.6, "nscale": 0.8, "rough_mul": 1.0, "spec": 0.12}, "boul": {"lib": "rock.granite.tor", "tile": 2.2, "macro_k": 0.6, "nscale": 0.8, "spec": 0.25}, "river": {"lib": "rock.granite.tor", "tile": 1.25, "sat": 0.22, "norm": true, "tint": "6b6c69", "macro_k": 0.6, "nscale": 0.22, "rough_mul": 0.55, "rough_min": 0.28, "spec": 0.42}, "river.d": {"lib": "rock.granite.tor", "tile": 1.25, "sat": 0.22, "norm": true, "tint": "3f413b", "macro_k": 0.6, "nscale": 0.22, "rough_mul": 0.55, "rough_min": 0.34, "spec": 0.42},
	"gink.b": {"cs": "cd_pic", "art": "pi_fallen", "size": Vector2(0.60, 0.60), "metres": true, "tess": 0.0, "age": 0.0, "rough": 0.80, "sat": 0.96, "tint": Vector3(1.10, 0.90, 0.62), "gi": Color(0.44, 0.28, 0.07)},      # fallen ginkgo leaves, a great many
	"litt": {"lib": "ground.needles", "tile": 1.7, "norm": true, "sat": 0.5, "tint": "7d6f52", "macro_k": 0.7, "nscale": 0.9, "spec": 0.06},      # what falls off a bamboo
	"needl": {"lib": "ground.needles", "tile": 2.4, "tint": "8f7b67", "gain": 1.35, "sat": 0.62, "macro_k": 0.7, "nscale": 0.9, "spec": 0.12},
	"till": {"lib": "ground.tilled", "tile": 2.2, "macro_k": 0.6, "nscale": 1.0, "spec": 0.1},
	"dung": {"lib": "ground.stable.yard", "tile": 2.6, "macro_k": 0.6, "nscale": 0.9, "spec": 0.1},
	"rake": {"cs": "cd_rake", "lib": "ground.sand.black"},
	"rake.d": {"lib": "ground.sand.black", "tile": 1.6, "sat": 0.2, "macro_k": 0.4, "nscale": 0.9, "spec": 0.2},      # (its beds: black grit)
	"rake.v": {"cs": "cd_rake", "lib": "ground.sand.black", "dye": Vector3(0.185, 0.172, 0.152), "gap": 0.16},      # (the paths of the Vizier's garden)
	"rake.p": {"cs": "cd_rake", "lib": "ground.sand.black", "dye": Vector3(0.215, 0.195, 0.165), "gap": 0.21},
	"dune": {"lib": "ground.coast_sand_01", "tile": 1.6, "tint": "e2c795", "sat": 0.5, "norm": true, "macro_k": 0.3, "nscale": 0.8, "spec": 0.2},
	"smok": {"cs": "cd_smoke", "cast": false, "gi": Color(0, 0, 0)},
	"soot": {"cs": "cd_soot", "cast": false, "gi": Color(0, 0, 0)}, "soot.g": {"cs": "cd_soot", "halo": 0.16, "cast": false, "gi": Color(0, 0, 0)}, "soot.n": {"cs": "cd_soot", "halo": 0.26, "warm": Vector3(1.0, 0.50, 0.17), "rise": 0.62, "wide": 0.13, "cast": false, "gi": Color(0.05, 0.03, 0.01)},      # (Parts.soot; .g: over a lamp that is never put out)
	"leafg": {"cs": "cd_leafgold", "lib": "plaster.limewash.red", "gold": Vector3(0.68, 0.46, 0.19), "dim": 0.92, "gi": Color(0.36, 0.25, 0.10)},      # gold leaf on red bole, worn at the heights where things rub (UV in metres, v = -height)
	"leafg.w": {"cs": "cd_leafgold", "lib": "plaster.limewash.red", "rub": Vector4(1.28, 1.56, 0.58, 0.85), "worn": 0.03, "even": 0.55, "gi": Color(0.40, 0.29, 0.14)},      # (the same in a room where people stand and wait: the Room of Gifts)
	"leafg.v": {"cs": "cd_leafgold", "lib": "plaster.limewash.red", "rub": Vector4(0.0, 0.0, 0.0, 0.0), "worn": 0.06, "dull": 0.13, "gold": Vector3(0.72, 0.51, 0.23), "gi": Color(0.40, 0.28, 0.12)},      # (the same where nobody can reach)
	"wal.p": {"lib": "wood.timber", "tile": 1.3, "tint": "94714f", "gain": 0.86, "macro_k": 0.45, "nscale": 0.5, "rough_mul": 0.85, "spec": 0.32},      # (walnut that has been washed with sand every spring)
	"gauz": {"cs": "cd_gauze", "cast": false, "gi": Color(0, 0, 0)}, "gauz.go": {"cs": "cd_gauze", "tint": Color(0.98, 0.76, 0.36), "cast": false, "gi": Color(0, 0, 0)}, "gauz.k": {"cs": "cd_gauze", "tint": Color(0.10, 0.10, 0.115), "thin": 0.40, "cast": false, "gi": Color(0, 0, 0)}, "gauz.sm": {"cs": "cd_gauze", "tint": Color(0.36, 0.40, 0.50), "thin": 0.15, "cast": false, "gi": Color(0, 0, 0)}, "gauz.vi": {"cs": "cd_gauze", "tint": Color(0.66, 0.50, 0.90), "cast": false, "gi": Color(0, 0, 0)},
	"g.nook": {"s": "sn_glow", "lib": "plaster.white_stucco_02", "glow": Vector3(1.0, 0.58, 0.26), "energy": 0.55, "tile": 1.6, "flick": 1.0, "lit": 1.0},      # (a niche with a lamp in it)
	"woodw": {"lib": "wood.weathered_brown_planks", "tile": 2.0, "tint": "c8b8a8", "macro_k": 0.5, "nscale": 0.8, "spec": 0.25}, "wetm": {"lib": "wood.tarred", "tile": 1.6, "tint": "7a8a58", "gain": 1.5, "rough_mul": 0.45, "macro_k": 0.5, "nscale": 0.8, "spec": 0.5},      # (timber by the water, and in it)
	"leath": {"lib": "leather.buckskin", "tile": 1.2, "macro_k": 0.3, "nscale": 0.6, "spec": 0.25}, "strapl": {"lib": "leather.polished", "tile": 0.5, "macro_k": 0.2, "nscale": 0.4, "rough_mul": 1.0, "spec": 0.35},
	"relic": {"lib": "metal.titanium", "tile": 1.1, "metal": 0.9, "rough_mul": 0.9, "rough_add": 0.18, "macro_k": 0.5, "nscale": 0.5, "gi": Color(0.10, 0.10, 0.11)},
	"gl.lantern": {"cs": "cd_glass", "art": "pi_lantern", "size": Vector2(7.5, 3.75), "share": 0.0, "lamp": Vector3(1.0, 0.80, 0.56) * 3.2},
	"cave": {"lib": "rock.limestone.karst", "tile": 4.2, "tint": "fff0dc", "macro_k": 0.6, "nscale": 1.1, "rough_mul": 0.72, "spec": 0.20},
	"cavef": {"lib": "stone.travertine.tufa", "tile": 3.0, "tint": "e8d8c0", "macro_k": 0.6, "nscale": 1.0, "rough_mul": 0.7, "spec": 0.20},
	"terrw": {"lib": "ceramic.terracotta", "tile": 1.4, "macro_k": 0.7, "nscale": 0.5, "spec": 0.2, "sat": 0.20, "tint": "cdbfac", "gain": 1.4},      # (out of doors, walked on for centuries)
	"rooft": {"lib": "paving.tiles144", "tile": 2.7, "tint": "c9a9a2", "gain": 1.2, "sat": 0.60, "macro_k": 0.7, "nscale": 0.7, "spec": 0.2},      # (fired clay, two spans a side, laid on a flat roof)
	"terr": {"lib": "ceramic.terracotta", "tile": 1.4, "sat": 0.55, "macro_k": 0.4, "nscale": 0.4, "spec": 0.3},
	# tile
	"haft": {"lib": X + "haft-rangi", "tile": 1.5, "macro_k": 0.15, "nscale": 0.35, "rough_mul": 0.7, "spec": 0.6},
	"haft.s": {"lib": X + "haft-rangi", "tile": 0.56, "macro_k": 0.15, "nscale": 0.35, "rough_mul": 0.7, "spec": 0.6},
	"zell": {"lib": X + "zellige-star", "tile": 1.5, "macro_k": 0.15, "nscale": 0.4, "rough_mul": 0.7, "spec": 0.6},
	"mbro": {"lib": X + "xanadu-mosaic-brocade", "tile": 1.6, "macro_k": 0.15, "nscale": 0.4, "rough_mul": 0.7, "spec": 0.6},
	"opart": {"lib": X + "op-art-arcs", "tile": 2.0, "macro_k": 0.0, "nscale": 0.25, "rough_mul": 0.6, "spec": 0.6},
	"moon": {"lib": X + "moonglass-opal", "tile": 1.4, "macro_k": 0.1, "nscale": 0.4, "rough_mul": 0.6, "spec": 0.6},
	"bath": {"lib": "tile.bath.lens", "tile": 1.6, "macro_k": 0.2, "nscale": 0.4, "rough_mul": 0.7, "spec": 0.6},
	"bann": {"lib": "tile.dome.bannai", "tile": 2.2, "macro_k": 0.3, "nscale": 0.5, "rough_mul": 0.8, "spec": 0.5},
	"kash": {"lib": "tile.kashi.teal_relief", "tile": 1.4, "macro_k": 0.2, "nscale": 0.6, "rough_mul": 0.7, "spec": 0.6},
	"mtur": {"lib": "tile.muqarnas.turquoise", "tile": 1.4, "macro_k": 0.2, "nscale": 0.5, "rough_mul": 0.7, "spec": 0.6},
	"tren": {"lib": "mosaic.trencadis", "tile": 1.6, "macro_k": 0.2, "nscale": 0.5, "rough_mul": 0.7, "spec": 0.6},
	"tabi": {"lib": "mosaic.trencadis.tabisti", "tile": 1.6, "macro_k": 0.2, "nscale": 0.5, "rough_mul": 0.7, "spec": 0.6},
	"kale": {"lib": A + "kaleido-star", "tile": 1.6, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	"lake": {"lib": A + "chev-lake", "tile": 1.6, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	"greca": {"lib": A + "greca-sanjuan", "tile": 1.2, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	"sfret": {"lib": A + "stepped-fret", "tile": 1.4, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	"harl": {"lib": A + "harl-palopo", "tile": 1.4, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	"geom": {"lib": A + "geometric-weave", "tile": 1.6, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	"strp": {"lib": A + "stripes-palopo", "tile": 1.4, "macro_k": 0.15, "nscale": 0.3, "spec": 0.4},
	# roofs
	"rf.tq": {"lib": "roof.tile.zsolnay.teal", "tile": 2.0, "macro_k": 0.4, "nscale": 0.7, "rough_mul": 0.7},
	"rf.cel": {"lib": "roof.tile.celadon", "tile": 2.0, "macro_k": 0.4, "nscale": 0.7, "rough_mul": 0.7},
	"bara.teal": {"lib": "roof.tile.zsolnay.fine", "tile": 2.2, "sat": 0.92, "macro_k": 0.35, "nscale": 0.9, "rough_mul": 0.75, "spec": 0.5},      # the two houses of twelve doors (cd_baradari.gd): glazed scales, turquoise with a yellow one here and there, and
	"bara.amber": {"lib": "res://citadel/data/art/tl_amber", "tile": 2.2, "macro_k": 0.35, "nscale": 0.9, "rough_mul": 0.62, "rough_add": 0.05, "spec": 0.5},      # ... the other way about (tools/make_amber.py)
	"rf.go": {"lib": "roof.scale.gilt", "tile": 1.6, "metal": 0.95, "tint": "ffd888", "gain": 1.8, "sat": 1.15, "gi": Color(0.40, 0.26, 0.08), "macro_k": 0.25, "nscale": 0.7, "rough_mul": 0.8, "rough_add": 0.05},
	"rf.sl": {"lib": "roof.scale.slate", "tile": 1.6, "sat": 0.35, "macro_k": 0.4, "nscale": 0.9, "rough_add": 0.05, "spec": 0.30},
	"rf.pb": {"lib": "metal.lead.sheet", "tile": 2.4, "metal": 0.6, "macro_k": 0.4, "nscale": 0.4},
	# metal
	"gilt": {"lib": "metal.gilt.leaf", "calm": 0.65, "tile": 1.4, "metal": 1.0, "tint": "ffe0a0", "gain": 1.25, "rough_mul": 0.8, "rough_add": 0.06, "nscale": 0.3, "macro_k": 0.2, "gi": Color(0.42, 0.27, 0.08)},
	"gilt.2": {"both": true, "lib": "metal.gilt.leaf", "calm": 0.65, "tile": 1.4, "metal": 1.0, "tint": "ffe0a0", "gain": 1.25, "rough_mul": 0.8, "rough_add": 0.06, "nscale": 0.3, "macro_k": 0.2, "gi": Color(0.42, 0.27, 0.08)},
	"gbeat": {"lib": "metal.gold.sheet.beaten", "tile": 1.2, "metal": 1.0, "rough_mul": 0.8, "rough_add": 0.08, "nscale": 0.6, "macro_k": 0.2, "gi": Color(0.42, 0.27, 0.08)},
	"copp.w": {"lib": "metal.gold.sheet.beaten", "tile": 0.55, "metal": 0.95, "sat": 0.15, "norm": true, "tint": "b9643a", "rough_mul": 0.75, "rough_add": 0.16, "nscale": 0.7, "macro_k": 0.35, "gi": Color(0.32, 0.13, 0.06)},      # copper, beaten: the small wheels of the temple
	"copr": {"lib": "metal.copper.mantra", "tile": 1.6, "metal": 0.95, "rough_mul": 0.8, "rough_add": 0.08, "nscale": 0.6, "macro_k": 0.25, "gi": Color(0.30, 0.13, 0.07)},
	"copp.o": {"lib": "metal.copper.mantra", "tile": 1.4, "sat": 0.35, "tint": "9a7f6d", "gain": 0.55, "metal": 0.75, "rough_mul": 0.8, "rough_add": 0.26, "nscale": 0.4, "macro_k": 0.7, "gi": Color(0.09, 0.06, 0.045)},      # (copper that has stood in the rain for a generation)
	"copp": {"both": true, "lib": "metal.brass.burnished", "tile": 1.2, "metal": 1.0, "sat": 0.4, "tint": "ff9a70", "gain": 1.5, "calm": 0.5, "rough_mul": 0.6, "rough_add": 0.16, "nscale": 0.1, "macro_k": 0.2, "gi": Color(0.34, 0.15, 0.08)},      # a cook's copper
	"bron.d": {"lib": "metal.bronze.cast", "tile": 2.2, "tint": "8a7058", "gain": 0.7, "metal": 0.9, "rough_mul": 0.7, "rough_add": 0.16, "nscale": 0.25, "macro_k": 0.4, "gi": Color(0.10, 0.065, 0.035)},
	"bron": {"lib": "metal.bronze.cast", "tile": 1.6, "metal": 0.95, "rough_mul": 0.8, "rough_add": 0.1, "nscale": 0.4, "macro_k": 0.3, "gi": Color(0.16, 0.10, 0.05)},
	# painted and made
	"gceil": {"lib": X + "mughal-gilt-ceiling", "tile": 2.0, "macro_k": 0.1, "nscale": 0.4, "spec": 0.4},
	"coff": {"lib": "ceiling.coffer.mandala", "tile": 2.4, "macro_k": 0.1, "nscale": 0.7},
	"nstar": {"lib": "ceiling.night.stars", "tile": 2.6, "macro_k": 0.2, "nscale": 0.4},
	"cedar": {"lib": "wood.cedar.moorish", "tile": 2.2, "macro_k": 0.15, "nscale": 0.6}, "cedar.m": {"lib": "wood.cedar.moorish", "tile": 2.2, "tint": "b49a80", "sat": 0.80, "macro_k": 0.45, "nscale": 0.8},
	"cedar.d": {"lib": "wood.cedar.moorish", "tile": 2.2, "tint": "8c7f70", "sat": 0.55, "macro_k": 0.5, "nscale": 0.6},
	"carvw": {"lib": "wood.carved.reddish", "tint": "a8714e", "tile": 1.6, "macro_k": 0.3, "nscale": 0.9},
	"mail": {"lib": "armor.mail.hamata", "tile": 0.32, "metal": 0.9, "macro_k": 0.1},
	"plank": {"lib": "wood.softwood", "tile": 1.8, "macro_k": 0.3, "nscale": 0.5, "rough_mul": 0.75, "tint": "d6bb92", "sat": 0.72, "gain": 0.86, "spec": 0.26},
	"maho": {"lib": "wood.mahogany", "tile": 1.6, "sat": 0.46, "gain": 0.70, "tint": "e2cdb8", "macro_k": 0.35, "nscale": 0.3, "rough_mul": 0.9},
	"horn": {"lib": "bone.horn", "tile": 0.5, "macro_k": 0.4, "nscale": 0.4, "rough_mul": 0.7, "spec": 0.45},
	"wal": {"lib": "wood.timber", "tile": 1.3, "tint": "6f4b34", "gain": 0.62, "macro_k": 0.45, "nscale": 0.5, "rough_mul": 0.8, "spec": 0.35},      # (walnut, waxed)
	"wal.o": {"lib": "wood.timber", "tile": 1.3, "tint": "988f86", "macro_k": 0.6, "nscale": 0.42, "rough_add": 0.10, "spec": 0.22},      # (the same out of doors: the rain has had the wax and the red)
	"smok.w": {"lib": "wood.plank.smoked", "tile": 2.2, "tint": "b08a68", "gain": 0.62, "macro_k": 0.4, "nscale": 0.8},      # boards that have been smoked under
	"floorw.l": {"lib": "wood.old_wooden_floor_02", "tile": 2.4, "sat": 0.12, "tint": "d2c8ba", "gain": 1.30, "macro_k": 0.4, "nscale": 0.5, "rough_mul": 0.95, "spec": 0.24},      # ... walked pale
	"floorw": {"lib": "wood.old_wooden_floor_02", "tile": 2.4, "sat": 0.65, "tint": "c8a88c", "gain": 0.75, "macro_k": 0.4, "nscale": 0.5, "rough_mul": 0.9, "spec": 0.30},
	"beam": {"lib": "wood.beam", "tile": 1.6, "macro_k": 0.4, "nscale": 0.7, "spec": 0.26}, "beam.k": {"lib": "wood.beam", "tile": 1.6, "tint": "7a5f49", "gain": 0.60, "macro_k": 0.5, "nscale": 0.7, "spec": 0.20},      # (.k: under a roof with a fire below it)
	"gate": {"lib": "wood.gate.studded", "tile": 1.6, "macro_k": 0.3, "nscale": 0.9, "spec": 0.30},
	"muraD": {"lib": "wall.mural.dream", "tile": 3.0, "macro_k": 0.1, "nscale": 0.3},
	"muraT": {"lib": "wall.mural.temple", "tile": 3.0, "macro_k": 0.1, "nscale": 0.3},
	# cloth by the metre
	"br.wheel": {"lib": X + "khalat-wheel-brocade", "tile": 1.0, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true},
	"br.horn": {"lib": X + "two-horns-brocade", "tile": 1.0, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true},
	"br.eight": {"lib": X + "prismarchy-eight-spoke", "tile": 1.1, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true},
	"br.pea": {"lib": X + "peacock-band", "tile": 1.0, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true},
	"br.pang": {"lib": X + "cholet-pangden-stripe", "tile": 1.0, "macro_k": 0.1, "nscale": 0.4, "rough_add": 0.1, "spec": 0.25, "both": true},
	"lent.ab_red": {"cs": "cd_lent", "lib": "res://citadel/data/art/ab_red", "tile": 0.96, "tint": "7a1c20", "keep": 1.0, "both": true}, "lent.ab_blue": {"cs": "cd_lent", "lib": "res://citadel/data/art/ab_blue", "tile": 0.96, "tint": "1f3f74", "keep": 1.0, "both": true},
	"lent.ab_green": {"cs": "cd_lent", "lib": "res://citadel/data/art/ab_green", "tile": 0.96, "tint": "2b5a3a", "keep": 1.0, "both": true}, "lent.ab_gold": {"cs": "cd_lent", "lib": "res://citadel/data/art/ab_gold", "tile": 0.96, "tint": "96701c", "keep": 1.0, "both": true},
	"bed.gold": {"lib": "cloth.silk.golden_cable", "tile": 0.62, "norm": true, "sat": 0.0, "tint": "b9985c", "metal": 0.70, "macro_k": 0.14, "nscale": 0.7, "rough_mul": 0.62, "spec": 0.5, "both": true, "gi": Color(0.40, 0.27, 0.10)},      # cloth of gold: the thread is metal
	"br.gold": {"lib": "cloth.silk.golden_cable", "tile": 0.9, "macro_k": 0.1, "nscale": 0.4, "rough_add": 0.0, "spec": 0.4, "both": true},
	# the vale's own silks (tools/make_silk.py): the warp tied and dyed before it is woven ("cloud silk"), and watered stripes
	"ab.red": {"lib": "res://citadel/data/art/ab_red", "tile": 0.96, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"ab.gold": {"lib": "res://citadel/data/art/ab_gold", "tile": 0.96, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"ab.blue": {"lib": "res://citadel/data/art/ab_blue", "tile": 0.96, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"ab.green": {"lib": "res://citadel/data/art/ab_green", "tile": 0.96, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"rd.plum": {"lib": "res://citadel/data/art/rd_plum", "tile": 0.80, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"rd.madder": {"lib": "res://citadel/data/art/rd_madder", "tile": 0.80, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"rd.sea": {"lib": "res://citadel/data/art/rd_sea", "tile": 0.80, "macro_k": 0.12, "nscale": 0.45, "rough_mul": 0.52, "rough_add": 0.0, "spec": 0.35, "both": true},
	"br.suns": {"lib": "patterns/court/brocade", "tile": 0.62, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true, "tint": "e2e2e2"},      # cinnabar silk, woven with suns
	"br.purp": {"lib": "patterns/voth/damask-purple-gold", "tile": 0.80, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true},      # murex and gold, from Voth
	# (the valets' two houses in one room: the same hand, in blues and in yellows; .c the chimney, which each has painted for the others)
	"val.b": {"cs": "cd_geo", "lib": "earth.adobe.pale", "foot": 0.13, "head": 1.16, "finer": 1.9, "black": Vector3(0.011, 0.018, 0.046), "white": Vector3(0.36, 0.41, 0.46), "red": Vector3(0.040, 0.098, 0.235), "clay_": Vector3(0.085, 0.110, 0.150), "gi": Color(0.08, 0.13, 0.22)},
	"val.y": {"cs": "cd_geo", "lib": "earth.adobe.pale", "foot": 0.13, "head": 1.16, "finer": 1.9, "black": Vector3(0.050, 0.026, 0.012), "white": Vector3(0.50, 0.42, 0.28), "red": Vector3(0.36, 0.205, 0.045), "clay_": Vector3(0.21, 0.145, 0.075), "gi": Color(0.28, 0.20, 0.09)},
	"val.cb": {"cs": "cd_geo", "lib": "earth.adobe.pale", "foot": 0.0, "head": 2.30, "finer": 1.25, "black": Vector3(0.011, 0.018, 0.046), "white": Vector3(0.36, 0.41, 0.46), "red": Vector3(0.040, 0.098, 0.235), "clay_": Vector3(0.085, 0.110, 0.150), "gi": Color(0.08, 0.13, 0.22)},
	"val.cy": {"cs": "cd_geo", "lib": "earth.adobe.pale", "foot": 0.0, "head": 2.30, "finer": 1.25, "black": Vector3(0.050, 0.026, 0.012), "white": Vector3(0.50, 0.42, 0.28), "red": Vector3(0.36, 0.205, 0.045), "clay_": Vector3(0.21, 0.145, 0.075), "gi": Color(0.28, 0.20, 0.09)},
	"yuni.w": {"cs": "cd_geo", "lib": "earth.adobe.pale", "gi": Color(0.17, 0.10, 0.07)},      # a house wall in Yuni: black, white and red earths, put on with a feather
	"br.opal": {"lib": "patterns/yuni/eucalyptus-opal-bazin", "tile": 0.70, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.02, "spec": 0.40, "both": true},      # the opal valley's gums on waxed blue cotton
	"br.arch": {"lib": "patterns/scyvoi/arch-lining", "tile": 1.50, "macro_k": 0.15, "nscale": 0.35, "rough_add": 0.10, "spec": 0.20, "both": true},      # the lining of a tent: flowering arches on green
	"br.tent": {"lib": "patterns/nomad/lining-muted", "tile": 1.90, "macro_k": 0.15, "nscale": 0.35, "rough_add": 0.10, "spec": 0.18, "both": true},      # ... and on brown madder
	"ft.griff": {"lib": "patterns/beast-riders/scythian-pazyryk-felt", "tile": 1.30, "macro_k": 0.2, "nscale": 0.5, "rough_add": 0.20, "spec": 0.10, "both": true},      # felt let into felt: griffins and deer
	"ft.scroll": {"lib": "patterns/scyvoi/felt-scroll", "tile": 1.10, "macro_k": 0.2, "nscale": 0.5, "rough_add": 0.20, "spec": 0.10, "both": true},
	"kl.cold": {"lib": "patterns/scyvoi/kilim-cold-flame", "tile": 1.60, "macro_k": 0.2, "nscale": 0.4, "rough_add": 0.15, "spec": 0.12, "both": true},      # blue, green and black, stepped
	"rg.suna": {"cs": "cd_hang", "lib": "patterns/court/sun-carpet-a", "size": Vector2(4.5, 3.0), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0, "gi": Color(0.10, 0.16, 0.12)},      # the noon sun over a green sea, tied in Longsong
	"rg.sunb": {"cs": "cd_hang", "lib": "patterns/court/sun-carpet-b", "size": Vector2(4.5, 3.0), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0, "gi": Color(0.16, 0.13, 0.09)},
	"suz": {"cs": "cd_hang", "lib": "patterns/common/suzani-roundels", "size": Vector2(2.0, 2.0), "sway": 0.0, "fold": 0.0, "sheen": 0.25, "rough": 0.90, "gold": 0.0, "gi": Color(0.42, 0.26, 0.14)},      # embroidered by a bride, by lamplight
	"suz.b": {"cs": "cd_hang", "lib": "patterns/common/suzani-roundels.b", "size": Vector2(2.0, 2.0), "sway": 0.0, "fold": 0.0, "sheen": 0.25, "rough": 0.90, "gold": 0.0, "gi": Color(0.30, 0.10, 0.05)},
	"lat.b": {"lib": "patterns/common/tile-lattice-blue", "tile": 1.10, "sat": 0.95, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.65, "spec": 0.5},      # inlaid tile: blue and green bands on white
	"lat.r": {"lib": "patterns/common/tile-lattice-red", "tile": 1.10, "sat": 0.95, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.65, "spec": 0.5},
	"lat.s": {"lib": "patterns/common/tile-lattice-saffron", "tile": 1.10, "sat": 0.95, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.65, "spec": 0.5},
	"lot.b": {"lib": "patterns/common/tile-lotus-cross", "tile": 1.30, "sat": 0.95, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.65, "spec": 0.5},
	"opsec": {"lib": "patterns/court/opus-sectile", "tile": 2.40, "macro_k": 0.2, "nscale": 0.25, "rough_mul": 0.70, "spec": 0.5},      # a floor of cut stone: stars of porphyry in serpentine
	"pal.r": {"lib": "patterns/common/frieze-palmette-red", "tile": 1.40, "macro_k": 0.2, "nscale": 0.4, "spec": 0.3},      # palmettes, painted, a hand and a half high
	"rugt": {"lib": "cloth.rug.temple", "tile": 1.8, "macro_k": 0.2, "nscale": 0.6, "rough_add": 0.15, "spec": 0.12},
	# pictures in small tile (their true size is set by who lays them: `pic(...)`), painted ones, glass, carpets
	"pi.giant": {"cs": "cd_pic", "art": "pi_giant", "size": Vector2(3.7, 1.85), "tess": 0.0, "age": 0.25, "sat": 0.94, "rough": 0.42, "tint": Vector3(0.96, 0.96, 0.96), "gi": Color(0.42, 0.40, 0.34)},
	"pi.dawn": {"cs": "cd_pic", "lib": "patterns/common/zellige-rosette-colour", "size": Vector2(4.0, 4.0), "tess": 0.0, "age": 0.3, "sat": 0.86},
	"pi.deep": {"cs": "cd_pic", "lib": "patterns/common/zellige-lotus-teal", "size": Vector2(4.0, 4.0), "tess": 0.0, "age": 0.3, "sat": 0.86},
	"pi.ink": {"cs": "cd_pic", "art": "pi_mand_ink", "size": Vector2(4.0, 4.0), "tess": 0.0, "age": 0.15},
	"pi.vase": {"cs": "cd_pic", "art": "pi_vase", "size": Vector2(1.2, 2.4), "tess": 0.0, "age": 0.35},
	"pi.vaset": {"cs": "cd_pic", "art": "pi_vase", "size": Vector2(1.2, 2.4), "tess": 0.012, "age": 0.2},
	"pi.peak": {"cs": "cd_pic", "art": "pi_peak", "size": Vector2(1.16, 0.80), "tess": 0.0, "age": 0.35, "rough": 0.8},
	"gn.hours": {"cs": "cd_ganch", "art": "gn_deep", "lib": "plaster.ganch.carved", "tile": 1.6, "nscale": 1.1, "norm": true, "tint": "e6dcc6", "day": 1.0, "hours": ["b0524c", "d8873f", "e4bf6c", "ebe0c0", "8cc6c4", "2187a6", "1b4a98", "301f6c", "0a0f2a"], "gi": Color(0.60, 0.55, 0.46)},      # (the Hall of the Decree's: behind the white leaves the hour of the vault)
	"vnet": {"cs": "cd_net", "lib": "plaster.white_stucco_02", "day": 1.0, "hours": ["b0524c", "d8873f", "e4bf6c", "ebe0c0", "8cc6c4", "2187a6", "1b4a98", "301f6c", "0a0f2a"], "gi": Color(0.34, 0.29, 0.24)},      # the hall's vault between its ribs
	"leinen": {"cs": "cd_hang", "lib": "cloth.cotton.muslin", "size": Vector2(0.55, 0.55), "metres": true, "sway": 0.0, "fold": 0.0, "sat": 0.0, "tint": Vector3(2.75, 2.66, 2.46), "rough": 0.95, "sheen": 0.10, "gold": 0.0, "thru": 0.55, "lets": true, "both": true, "gi": Color(0.62, 0.60, 0.55)},      # (white linen gathered on a rod: the light comes through it)
	"pi.body": {"cs": "cd_pic", "art": "pi_body", "size": Vector2(2.28, 3.04), "tess": 0.0, "age": 0.10, "rough": 0.80, "sat": 1.0, "gi": Color(0.09, 0.09, 0.11), "metal": Vector3(0.72, 0.86, 2.6)},      # (somebody cut open like a house: the physicians)
	"pi.realm": {"cs": "cd_pic", "art": "pi_realm", "size": Vector2(2.04, 1.402), "tess": 0.0, "age": 0.12, "rough": 0.88, "sat": 0.92},      # (the whole country, pen and wash on hide: tools/make_chart.py; the library's great table)
	"pi.vale": {"cs": "cd_pic", "art": "pi_vale", "size": Vector2(1.80, 1.297), "tess": 0.0, "age": 0.15, "rough": 0.9, "sat": 1.0, "tint": Vector3(0.80, 0.765, 0.70), "gi": Color(0.33, 0.27, 0.18)},      # (the vale from the town's own heights: Room of Maps)
	"pi.pips": {"cs": "cd_pic", "art": "pi_pips", "size": Vector2(1.2, 0.36), "tess": 0.0, "age": 0.30, "rough": 0.46, "sat": 1.0, "metal": Vector3(0.62, 0.74, 5.6)},      # (the place-stones' numbers)
	"gl.wheel": {"cs": "cd_glass", "art": "gl_wheel", "size": Vector2(10.0, 10.0)},
	"gl.warm": {"cs": "cd_glass", "art": "gl_rose_warm", "size": Vector2(2.0, 2.0)},
	"gl.cool": {"cs": "cd_glass", "art": "gl_rose_cool", "size": Vector2(2.0, 2.0)},
	"gl.river": {"cs": "cd_glass", "art": "gl_river", "size": Vector2(1.6, 3.2)},
	"gl.tree": {"cs": "cd_glass", "art": "gl_tree", "size": Vector2(1.6, 3.2)},
	"gl.flame": {"cs": "cd_glass", "art": "gl_flame", "size": Vector2(1.6, 3.2)},
	"gl.frost": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true},
	"gl.sky": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true, "sky": 2.3},      # the panes in a roof
	"gl.val.b": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true, "tint": Vector3(0.70, 0.86, 1.0), "sky": 1.15, "gi": Color(0.34, 0.42, 0.50)}, "gl.val.y": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true, "tint": Vector3(1.0, 0.86, 0.58), "sky": 1.15, "gi": Color(0.50, 0.43, 0.29)},      # (the valets' windows)
	"gl.two.b": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true, "tint": Vector3(0.30, 0.50, 1.0), "deep": 1.0, "gi": Color(0.05, 0.09, 0.20)}, "gl.two.y": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true, "tint": Vector3(1.0, 0.76, 0.24), "deep": 1.0, "gi": Color(0.20, 0.15, 0.04)},      # the valets' two kinds of glass
	"boards": {"cs": "cd_boards", "lib": "wood.timber", "coat": "33528a", "gi": Color(0.16, 0.17, 0.22)},
	"gl.opal": {"cs": "cd_glass", "lib": "stone.alabaster", "size": Vector2(2.6, 2.6), "metres": true, "tint": "a9cfc4", "deep": 1.5},      # milk glass, thick, a little green: the winter garden's leaf
	"gl.lily": {"cs": "cd_lily", "cast": false, "gi": Color(0.20, 0.30, 0.10)},      # ... and as it is now, in the colours of the leaf
	"gl.star": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.0, 1.0), "metres": true, "share": 1.6}, "gl.spark": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.0, 1.0), "metres": true, "share": 3.4},
	"gl.oros": {"cs": "cd_glass", "art": "gl_orosi", "size": Vector2(0.9, 0.9), "metres": true},
	"gl.fan": {"cs": "cd_glass", "art": "gl_orosi", "size": Vector2(0.62, 0.62), "metres": true, "share": 0.0, "lamp": Vector3(1.0, 0.80, 0.56) * 1.15},      # the same over a door between two rooms: what comes through it is lamplight, by day and by night
	"lac.gold": {"cs": "cd_fresco", "art": "tr_lac", "lib": "wood.timber", "norm": true, "tint": "c99a45", "size": Vector2(0, 0), "tile": 1.3, "nscale": 0.10, "rub": Vector2(0.92, 1.34), "age": 0.30, "gloss": 0.34, "spec": 0.45, "cloudy": 0.25, "lime": Vector3(0.160, 0.030, 0.022), "leafc": Vector3(0.235, 0.040, 0.022), "leafm": 0.0, "gilded": 1.0, "gi": Color(0.40, 0.28, 0.10)},      # the doors of what is given to the Sultan, and of the golden room: plants on leaf, and bole where it has worn
	"lac.tin": {"cs": "cd_fresco", "art": "tr_lac", "lib": "wood.timber", "norm": true, "tint": "1c3a72", "size": Vector2(0, 0), "tile": 1.3, "nscale": 0.16, "rub": Vector2(0.92, 1.34), "age": 0.34, "gloss": 0.36, "spec": 0.40, "cloudy": 0.40, "lime": Vector3(0.105, 0.060, 0.034), "leafc": Vector3(0.50, 0.50, 0.49), "gi": Color(0.06, 0.09, 0.19)},      # (the Grand Vizier's: tin where the others have gold)
	"rg.river": {"cs": "cd_hang", "art": "rg_river", "size": Vector2(4.0, 6.0), "sway": 0.0, "fold": 0.0, "sheen": 0.15, "rough": 0.95, "gold": 0.0},
	"rg.eye": {"cs": "cd_hang", "art": "rg_eye", "size": Vector2(3.0, 4.5), "sway": 0.0, "fold": 0.0, "sheen": 0.15, "rough": 0.95, "gold": 0.0},
	"rg.andes": {"cs": "cd_hang", "art": "rg_andes", "size": Vector2(2.0, 3.0), "sway": 0.0, "fold": 0.0, "sheen": 0.15, "rough": 0.95, "gold": 0.0},
	"rg.still": {"cs": "cd_hang", "art": "rg_still", "size": Vector2(3.0, 4.5), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},
	"rg.order": {"cs": "cd_hang", "lib": "patterns/order/rug", "size": Vector2(3.0, 3.0), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},      # madder and blue, from the Order's own looms
	"rg.sun": {"cs": "cd_hang", "lib": "patterns/voth/carpet-palace", "size": Vector2(4.2, 2.8), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},      # (Voth's: the sun on wine red)
	"rg.sun.d": {"cs": "cd_hang", "lib": "patterns/voth/carpet-palace", "size": Vector2(4.2, 2.8), "sat": 0.78, "tint": Vector3(0.62, 0.60, 0.58), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0, "gi": Color(0.20, 0.07, 0.05)},      # the first consort's: older, darker
	"rg.sun.n": {"cs": "cd_hang", "lib": "patterns/voth/carpet-palace", "size": Vector2(4.2, 2.8), "neg": 1.0, "sat": 0.30, "tint": Vector3(0.78, 0.78, 0.78), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0, "gi": Color(0.42, 0.50, 0.51)},      # the second's: the same in the negative
	"po.sitar.n": {"cs": "cd_hang", "lib": X + "portrait-sultan-sitar", "size": Vector2(1.6, 2.4), "neg": 1.0, "sat": 0.25, "sway": 0.0, "fold": 0.0, "gi": Color(0.40, 0.44, 0.46)},
	"kl.brown": {"cs": "cd_hang", "lib": "patterns/common/kilim-banded-brown", "size": Vector2(1.7, 1.64), "metres": true, "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},      # flat weaves, by the metre: undyed browns
	"kl.hen": {"cs": "cd_hang", "lib": "patterns/common/kilim-banded-brown", "size": Vector2(0.86, 0.83), "metres": true, "sat": 0.75, "tint": Vector3(0.52, 0.48, 0.44), "sway": 0.0, "fold": 0.0, "sheen": 0.10, "rough": 0.95, "gold": 0.0, "gi": Color(0.07, 0.045, 0.03)},      # (finer and darker: the Valide's tent)
	"kl.sadu": {"cs": "cd_hang", "lib": "patterns/nomad/sadu-band", "size": Vector2(1.5, 1.33), "metres": true, "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},
	"kl.awayo": {"cs": "cd_hang", "lib": "patterns/reedlake/awayo", "size": Vector2(1.1, 1.09), "metres": true, "sat": 0.82, "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},
	"std": {"cs": "cd_hang", "art": "sd_silk", "size": Vector2(5.2, 0.62), "sway": 0.32, "fold": 0.06, "sheen": 0.6, "rough": 0.55, "gold": 1.0, "sat": 0.0, "thru": 0.32, "tint": "8a8a8a", "both": true, "gi": Color(0.2, 0.15, 0.12)},      # a standard on the road to the steps: printed silk, dyed by whoever carries it (`like`)
	"bd.tent": {"cs": "cd_hang", "art": "bd_tent", "size": Vector2(0.44, 1.76), "sway": 0.0, "fold": 0.0, "sheen": 0.12, "rough": 0.95, "gold": 0.0},      # a tent band: laid with Cd.ribbon
	"felt.w": {"lib": "cloth.felt", "tile": 0.9, "sat": 0.0, "norm": true, "tint": "a39478", "gain": 1.0, "macro_k": 0.5, "nscale": 0.9, "rough_add": 0.2, "spec": 0.08},      # felt of undyed wool: white, and
	"felt.m": {"lib": "cloth.felt", "tile": 0.9, "sat": 0.0, "norm": true, "tint": "6d5640", "gain": 1.0, "macro_k": 0.7, "nscale": 0.9, "rough_add": 0.2, "spec": 0.06},      # brown sheep, walked on
	"willow": {"lib": "wood.beam", "tile": 1.6, "tint": "6b5542", "gain": 0.52, "macro_k": 0.5, "nscale": 0.5, "rough_add": 0.35, "spec": 0.05}, "willow.w": {"lib": "wood.softwood", "tile": 0.6, "sat": 0.0, "norm": true, "tint": "b9b2a2", "nscale": 0.3, "rough_mul": 0.95, "spec": 0.08},      # rods and poles, sooty: thin things that must not glint
	"felt.b": {"lib": "cloth.felt", "tile": 0.9, "sat": 0.0, "norm": true, "tint": "3a2a1e", "gain": 1.0, "macro_k": 0.6, "nscale": 0.9, "rough_add": 0.2, "spec": 0.08},      # brown, smoked for some centuries
	"goat": {"lib": "cloth.tent.black", "tile": 0.55, "sat": 0.8, "tint": "ffffff", "gain": 0.8, "macro_k": 0.4, "nscale": 0.9, "spec": 0.12},      # black goats' hair cloth
	"zel.w": {"lib": "patterns/common/zellige-rosette", "tile": 2.6, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.6, "spec": 0.5},      # black and white: leaves that turn into a well
	"zel.k": {"lib": "patterns/common/zellige-black", "tile": 1.7, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.6, "spec": 0.5},
	"zel.t": {"lib": "patterns/common/zellige-lotus-teal", "tile": 0.96, "sat": 1.1, "gain": 1.0, "tint": "d8f0ea", "macro_k": 0.2, "nscale": 0.35, "rough_mul": 0.55, "spec": 0.5},      # lotus and stairs in teal, black and old white
	"zel.r": {"lib": "patterns/common/zellige-rosette-colour", "tile": 2.4, "sat": 0.86, "macro_k": 0.2, "nscale": 0.35, "rough_mul": 0.6, "spec": 0.5},
	"tile.s": {"lib": "patterns/common/tile-step-black", "tile": 1.5, "macro_k": 0.25, "nscale": 0.3, "rough_mul": 0.6, "spec": 0.45}, "tile.q": {"lib": "patterns/common/tile-quatrefoil-black", "tile": 1.6, "macro_k": 0.25, "nscale": 0.3, "rough_mul": 0.6, "spec": 0.45},
	"marq": {"lib": "patterns/court/marquetry", "tile": 0.74, "sat": 0.62, "tint": "ffffff", "gain": 0.56, "macro_k": 0.2, "nscale": 0.3, "rough_mul": 0.8, "spec": 0.35},      # stairs and suns let into walnut
	"zel.b": {"lib": "patterns/common/zellige-blue", "tile": 1.35, "sat": 0.92, "macro_k": 0.2, "nscale": 0.35, "rough_mul": 0.6, "spec": 0.5},      # twelve-pointed stars in blue, white and brick
	"rg.temple": {"cs": "cd_hang", "lib": "cloth.rug.temple", "size": Vector2(2.4, 2.4), "metres": true, "sway": 0.0, "fold": 0.0, "sheen": 0.15, "rough": 0.95, "gold": 0.0},
	# hangings: the Song in pictures, and the Sultan as he would like it known
	"hg.ice": {"cs": "cd_hang", "lib": X + "hanging-caves-of-ice", "size": Vector2(2.0, 3.0)},
	"hg.damsel": {"cs": "cd_hang", "lib": X + "hanging-damsel-dulcimer", "size": Vector2(2.0, 3.0)},
	"hg.dome": {"cs": "cd_hang", "lib": X + "hanging-pleasure-dome", "size": Vector2(2.0, 3.0)},
	"hg.rills": {"cs": "cd_hang", "lib": X + "hanging-sinuous-rills", "size": Vector2(2.0, 3.0)},
	"tp.ice": {"cs": "cd_hang", "lib": X + "tapestry-caves-of-ice", "size": Vector2(3.0, 2.0)},
	"tp.damsel": {"cs": "cd_hang", "lib": X + "tapestry-damsel-dulcimer", "size": Vector2(3.0, 2.0)},
	"tp.dome": {"cs": "cd_hang", "lib": X + "tapestry-pleasure-dome", "size": Vector2(3.0, 2.0)},
	"tp.dome2": {"cs": "cd_hang", "lib": X + "tapestry-pleasure-dome.b", "size": Vector2(3.0, 2.0)},
	"tp.rills": {"cs": "cd_hang", "lib": X + "tapestry-sinuous-rills", "size": Vector2(3.0, 2.0)},
	"po.pensive": {"cs": "cd_hang", "lib": X + "portrait-sultan-pensive", "size": Vector2(1.6, 2.4), "sway": 0.0, "fold": 0.0},
	"po.poet": {"cs": "cd_hang", "lib": X + "portrait-sultan-poet", "size": Vector2(1.6, 2.4), "sway": 0.0, "fold": 0.0},
	"po.sitar": {"cs": "cd_hang", "lib": X + "portrait-sultan-sitar", "size": Vector2(1.6, 2.4), "sway": 0.0, "fold": 0.0},
	"po.staff": {"cs": "cd_hang", "lib": X + "portrait-sultan-staff", "size": Vector2(1.6, 2.4), "sway": 0.0, "fold": 0.0},
	"po.triumph": {"cs": "cd_hang", "lib": X + "portrait-sultan-triumphant", "size": Vector2(1.6, 2.4), "sway": 0.0, "fold": 0.0},
	# floors of stone in stone: libs: the ground, then what the mask's red, green and blue are
	"mala": {"cs": "cd_mala", "gi": Color(0.030, 0.150, 0.085)},      # malachite in slices, polished
	"mala.d": {"cs": "cd_mala", "slab": Vector2(0.42, 0.42), "mid": Vector3(0.014, 0.096, 0.052), "pale": Vector3(0.070, 0.235, 0.135), "gi": Color(0.018, 0.090, 0.052)},      # (from the dark end of the seam)
	"bark.v": {"lib": "bark.cedar.red", "tile": 0.52, "sat": 0.22, "tint": "9a8570", "gain": 0.86, "macro_k": 0.6, "nscale": 1.5, "spec": 0.10},      # an old vine, that comes off in strings
	"leafg.t": {"cs": "cd_leafgold", "lib": "plaster.limewash.red", "rub": Vector4(0.0, 0.0, 0.0, 0.0), "worn": 0.02, "gold": Vector3(0.66, 0.47, 0.23), "dim": 0.86, "gi": Color(0.33, 0.23, 0.10)},      # (the same, over a kettle)
	"jad": {"lib": "stone.nephrite", "tile": 1.6, "sat": 0.35, "norm": true, "tint": "2c5c48", "rough_mul": 0.6, "macro_k": 0.25, "nscale": 0.18, "spec": 0.55},      # the dadoes' green: nephrite as it is where the light is behind one
	"strings": {"cs": "cd_river", "libs": ["stone.marble.black", "stone.marble.calacatta"], "gi": Color(0.055, 0.055, 0.058)},      # the Hall of the Decree's floor: seventy-two strings that part round a stone
	"warp": {"cs": "cd_warp", "gi": Color(0.20, 0.0075, 0.0100)},      # its aisles: a red thread for every petition
	"train": {"cs": "cd_train", "gi": Color(0.055, 0.095, 0.075)},      # the hollow behind its throne: a peacock's train, gold and shell on lacquer
	"thread.d": {"lib": "cloth.wool.fulled", "tile": 0.12, "sat": 0.0, "norm": true, "tint": "6e0d14", "gain": 1.0, "nscale": 1.0, "gi": Color(0.15, 0.005, 0.01)},      # a whole hank of it
	"thread": {"lib": "cloth.wool.fulled", "tile": 0.12, "sat": 0.0, "norm": true, "tint": "bb1420", "gain": 1.1, "gi": Color(0.4, 0.01, 0.02)},      # and the one that is in use
	"fi.rose": {"cs": "cd_inlay", "art": "fl_rose", "size": Vector2(6.0, 6.0), "libs": ["stone.marble.calacatta", "stone.marble.black", "stone.nephrite", "stone.onyx"], "slab": 0.0, "brass": 0.008},
	"fi.star": {"cs": "cd_inlay", "art": "fl_star", "size": Vector2(1.6, 1.6), "metres": true, "libs": ["stone.marble.calacatta", "stone.marble.black", "stone.nephrite", "stone.onyx"], "slab": 0.8, "lie": 0.006, "brass": 0.005, "calm": 0.6},
	"fi.starb": {"cs": "cd_inlay", "art": "fl_star", "size": Vector2(1.6, 1.6), "metres": true, "libs": ["stone.amazonite", "stone.marble.calacatta", "stone.marble.black", "stone.onyx"], "slab": 0.8, "lie": 0.006, "brass": 0.005, "t0": Vector3(0.9, 1.0, 1.0)},
	"fi.wave": {"cs": "cd_inlay", "art": "fl_wave", "size": Vector2(2.4, 2.4), "metres": true, "libs": ["stone.marble.calacatta", "stone.marble.black", "stone.marble.black", "stone.marble.black"], "slab": 0.8, "lie": 0.006, "brass": 0.0, "calm": 0.6},
	"fi.yard": {"cs": "cd_inlay", "art": "fl_yard", "size": Vector2(3.2, 3.2), "metres": true, "libs": ["ground.dirt", "stone.marble.calacatta", "ground.dirt", "stone.amazonite"],      # red sandstone in slabs, a net of pale lines. (Its grain is that of a dirt road: a sandstone
		"tile": Vector4(1.7, 2.4, 1.7, 0.9), "slab": 0.8, "brass": 0.0, "calm": 0.25, "vary": 0.17,      # with beds in it, sawn and turned, was parquet)
		"same": 1.0, "lie": 0.030, "spec": 0.22, "rough": Vector4(0.80, 0.55, 0.80, 0.34),
		"t0": Vector3(2.10, 1.42, 1.82), "t1": Vector3(0.66, 0.66, 0.60), "t2": Vector3(1.10, 0.68, 1.00), "t3": Vector3(0.95, 0.95, 1.05), "gi": Color(0.24, 0.12, 0.085)},
	"fi.waved": {"cs": "cd_inlay", "art": "fl_wave", "size": Vector2(2.4, 2.4), "metres": true, "libs": ["stone.travertine", "stone.marble.calacatta", "stone.marble.calacatta", "stone.marble.calacatta"], "slab": 0.8, "lie": 0.006, "brass": 0.0, "calm": 0.6, "t0": Vector3(0.52, 0.47, 0.38)},      # (the same river by day)
	# the Song (cd_kit.song): gilt on lazuli, gilt on crimson, ink on white, turquoise on brick
	"ink.a": {"cs": "cd_ink", "lib": "stone.chiselled", "tint": "8a8470", "letter": Vector3(0.030, 0.027, 0.021), "letter_metal": 0.0, "rough": 0.85, "rise": -1.4, "tile": 1.7, "gi": Color(0.27, 0.25, 0.19)},      # cut into the stone of the oath
	"ink.e": {"cs": "cd_ink", "vines": 1.0, "vine": "1d4f55", "bud": "e0d6b8", "lib": "plaster.white_stucco_02", "tint": "2f6f6d", "letter": Vector3(0.80, 0.53, 0.20), "letter_metal": 0.6, "rough": 0.36, "gi": Color(0.10, 0.17, 0.15)},      # leaf gold on the basin's own lime
	"ink.b": {"cs": "cd_ink", "vines": 1.0, "vine": "2f8f9c", "bud": "e6d9b8", "lib": "ceramic.glaze", "tint": "1a3a9e", "gi": Color(0.10, 0.10, 0.16)},
	"ink.r": {"cs": "cd_ink", "vines": 1.0, "vine": "b5653f", "bud": "ecd9b0", "lib": "ceramic.glaze", "tint": "a01420", "gi": Color(0.16, 0.06, 0.04)},
	"ink.t": {"cs": "cd_ink", "vines": 1.0, "vine": "0b4f63", "bud": "f0e6cc", "lib": "ceramic.glaze", "tint": "128a82", "gi": Color(0.08, 0.16, 0.13)},
	"ink.k": {"cs": "cd_ink", "vines": 1.0, "vine": "6a4a26", "bud": "a88450", "lib": "ceramic.glaze", "tint": "141218", "gi": Color(0.08, 0.06, 0.04)},
	"ink.o": {"cs": "cd_ink", "vines": 1.0, "vine": "5a4020", "bud": "8f7040", "lib": "ceramic.glaze", "tint": "17120d", "letter": Vector3(0.80, 0.53, 0.20), "letter_metal": 0.45, "rough": 0.34, "gi": Color(0.08, 0.06, 0.04)},      # (on dark bronze, for places with little light: leaf gone dull)
	"ink.w": {"cs": "cd_ink", "vines": 1.0, "vine": "8fa79a", "bud": "b2563f", "lib": "plaster.white_stucco_02", "tint": "f0e8d8", "letter": Vector3(0.02, 0.018, 0.022), "letter_metal": 0.0, "rough": 0.6, "gi": Color(0.5, 0.48, 0.43)},
	"ink.v": {"cs": "cd_ink", "lib": "stone.travertine", "tint": "c9b99c", "letter": Vector3(0.030, 0.024, 0.019), "letter_metal": 0.0, "rough": 0.6, "gi": Color(0.38, 0.33, 0.26)},      # cut in travertine, and blackened
	"ink.n": {"cs": "cd_ink", "vines": 1.0, "vine": "3f8f96", "bud": "d9a54c", "lib": "ceramic.glaze", "tint": "1b3a7e", "letter": Vector3(0.70, 0.65, 0.54), "letter_metal": 0.0, "rough": 0.32, "gi": Color(0.10, 0.12, 0.22)},      # white on blue, cut out of tile
	"ink.l": {"cs": "cd_inkbare", "lib": "paper.parchment", "tint": "c9bb9c", "letter": Vector3(0.026, 0.020, 0.016), "letter_metal": 0.0, "rough": 0.7, "rise": 0.0, "cast": false, "gi": Color(0.44, 0.39, 0.28)},      # written on whatever it lies on
	"ink.p": {"cs": "cd_ink", "lib": "paper.parchment", "tint": "c9bb9c", "letter": Vector3(0.022, 0.017, 0.013), "letter_metal": 0.0, "rough": 0.7, "rise": 0.0, "gi": Color(0.44, 0.39, 0.28)},      # written on a skin
	"ink.s": {"cs": "cd_ink", "vines": 1.0, "vine": "b29a72", "bud": "96463a", "lib": "stone.travertine", "tint": "e8dcc4", "letter": Vector3(0.03, 0.22, 0.22), "letter_metal": 0.0, "rough": 0.5, "gi": Color(0.4, 0.36, 0.3)},
	# water, mirrors, screens
	"wa.pool": {"cs": "cd_water", "lib": "patterns/xanadu/zellige-star", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.5, 0.75, 0.85), "body": Vector3(0.003, 0.035, 0.040), "see": 0.55, "rip": 0.05, "scale": 1.3, "cast": false, "gi": Color(0.02, 0.05, 0.05)},
	"wa.basin": {"cs": "cd_water", "lib": "stone.marble.black", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.5, 0.55, 0.56), "body": Vector3(0.002, 0.010, 0.012), "see": 0.5, "rip": 0.016, "scale": 2.0, "cast": false, "gi": Color(0.01, 0.015, 0.02)},
	"wa.tank": {"cs": "cd_water", "lib": "stone.cut", "bed_size": Vector2(1.4, 1.4), "bed_tint": Vector3(0.52, 0.58, 0.52), "body": Vector3(0.004, 0.017, 0.015), "see": 0.70, "flow": Vector2(0.12, 0.0), "rip": 0.0065, "scale": 0.9, "caustic": 0.12, "cast": false, "gi": Color(0.012, 0.018, 0.018)},
	"wa.strand": {"cs": "cd_water", "lib": "stone.marble.black", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.42, 0.46, 0.46), "body": Vector3(0.0015, 0.0055, 0.0060), "see": 0.42, "flow": Vector2(0.0, -0.22), "rip": 0.0055, "scale": 1.1, "caustic": 0.05, "cast": false, "gi": Color(0.01, 0.012, 0.014)},      # (dark water going by, without a sound: the hall's)
	"wa.black": {"cs": "cd_water", "lib": "stone.marble.black", "bed_size": Vector2(2.4, 2.4), "bed_tint": Vector3(0.4, 0.4, 0.4), "body": Vector3(0.002, 0.004, 0.005), "see": 0.25, "rip": 0.006, "scale": 0.7, "cast": false, "gi": Color(0.01, 0.01, 0.01)},
	"wa.run": {"cs": "cd_water", "lib": "patterns/xanadu/haft-rangi", "bed_size": Vector2(1.0, 1.0), "bed_tint": Vector3(0.55, 1.05, 1.05), "body": Vector3(0.004, 0.090, 0.095), "see": 0.72, "flow": Vector2(0.0, -0.6), "rip": 0.035, "scale": 2.6, "cast": false, "gi": Color(0.02, 0.05, 0.05)},
	"wa.sea": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.7, 1.7), "bed_tint": Vector3(0.30, 0.66, 0.70), "body": Vector3(0.004, 0.050, 0.058), "see": 0.62, "rip": 0.026, "scale": 1.5, "caustic": 0.55, "cast": false, "gi": Color(0.02, 0.07, 0.08)},
	"wa.pan": {"cs": "cd_water", "lib": "ground.gypsum.crust", "bed_size": Vector2(1.5, 1.5), "bed_tint": Vector3(0.40, 0.345, 0.27), "body": Vector3(0.020, 0.024, 0.022), "see": 0.72, "rip": 0.006, "scale": 1.7, "cast": false, "gi": Color(0.10, 0.09, 0.08)},      # (brine, a finger deep)
	"wa.trough": {"cs": "cd_water", "lib": "stone.cut", "bed_size": Vector2(2.0, 2.0), "bed_tint": Vector3(0.55, 0.60, 0.58), "body": Vector3(0.010, 0.030, 0.030), "see": 0.70, "flow": Vector2(0.0, -0.4), "rip": 0.045, "scale": 2.2, "cast": false, "gi": Color(0.05, 0.06, 0.06)},      # (clear water in a stone trough)
	"wa.blue": {"cs": "cd_water", "lib": "stone.cut", "bed_size": Vector2(2.0, 2.0), "bed_tint": Vector3(0.35, 0.50, 0.85), "body": Vector3(0.020, 0.060, 0.200), "see": 0.35, "rip": 0.020, "scale": 1.2, "caustic": 0.1, "cast": false, "gi": Color(0.03, 0.06, 0.16)},      # (the laundry's last rinse)
	"wa.still": {"cs": "cd_still", "cast": false, "gi": Color(0.004, 0.006, 0.006)},
	"wa.eye": {"cs": "cd_still", "fall": Vector3(0, 0, 0), "seen": 0.17, "drop": Vector4(-0.555, 0.95, 9.0, 1.9), "drop_fall": 1.44, "cast": false, "gi": Color(0.004, 0.006, 0.006)},
	"wa.lily": {"cs": "cd_still", "fall": Vector3(0, 0, 0), "seen": 0.22, "cast": false, "gi": Color(0.004, 0.006, 0.006)},
	"wa.cold": {"cs": "cd_still", "fall": Vector3(-7.3, -21.6, 0.05), "drops": 0.0, "seen": 0.30, "deep": Vector3(0.0012, 0.0040, 0.0060), "cast": false, "gi": Color(0.006, 0.012, 0.016)},      # (the bath's cold pool: it closes the five rings, so it is let in without a ripple)
	"wa.brim": {"cs": "cd_water", "lib": "stone.marble.black", "bed_size": Vector2(2.6, 2.6), "bed_tint": Vector3(0.16, 0.18, 0.19), "body": Vector3(0.0012, 0.0045, 0.0055), "see": 0.30, "rip": 0.0032, "scale": 1.5, "rough": 0.012, "cast": false, "gi": Color(0.01, 0.015, 0.02)},      # (a drum so full that the water stands on it like a lid: hardly anything moves it)
	"wa.well": {"cs": "cd_still", "fall": Vector3(0, 0, 0), "seen": 0.42, "drops": 0.0, "drop": Vector4(-63.90, 29.49, 8.0, 0.9), "cast": false, "gi": Color(0.004, 0.006, 0.006)},      # (at the foot of the Keeper's shaft; rings go out from her float)
	"wa.drop": {"cs": "cd_still", "fall": Vector3(0, 0, 0), "seen": 0.30, "drops": 0.0, "drop": Vector4(-7.6, 0.2, 6.0, 1.0), "cast": false, "gi": Color(0.01, 0.012, 0.012)},      # (a bowl, and what falls into it)
	"wa.sul": {"cs": "cd_still", "fall": Vector3(0, 0, 0), "drops": 0.0, "seen": 0.24, "deep": Vector3(0.0010, 0.0022, 0.0020), "cast": false, "gi": Color(0.006, 0.010, 0.008)},      # (the Sultan's pool, which has no edge)
	# the yard: dye, what has been in it, suds; the beasts' armour, soap, laths, ash
	"dye": {"cs": "cd_dye", "mode": 0, "lib": "plaster.white_stucco_02", "cast": false, "gi": Color(0.03, 0.05, 0.10)}, "dye.p": {"cs": "cd_dye", "mode": 1, "lib": "plaster.white_stucco_02", "gi": Color(0.22, 0.22, 0.26)}, "dye.w": {"cs": "cd_dye", "mode": 2, "lib": "plaster.white_stucco_02", "gi": Color(0.10, 0.13, 0.22)},
	"year": {"cs": "cd_year", "lib": "cloth.brocade.damask", "gi": Color(0.11, 0.075, 0.045)},      # a coat for every day but one (cd_z_sultan.gd)
	"dyed": {"cs": "cd_dyed", "n": 57.0, "gi": Color(0.10, 0.13, 0.22)},
	"foam": {"cs": "cd_foam", "cast": false, "gi": Color(0.8, 0.82, 0.85)}, "spilt": {"cs": "cd_film", "lib": "paving.cobblestone_01", "tile": 2.4, "tint": "716a59", "cast": false, "gi": Color(0.12, 0.11, 0.10)},      # lather on something; water spilt on the cobbles (`at` by whoever spills it)
	"suds": {"cs": "cd_suds", "gi": Color(0.8, 0.82, 0.85)}, "bubb": {"cs": "cd_bubble", "cast": false, "gi": Color(0.5, 0.5, 0.5)},
	# below stairs: brick black with two hundred years of lamps, the same limed; dark flags, where they walk, where the wheels go; tin; wicker; linen; staves
	"brk.s": {"lib": "brick.dark", "tile": 1.05, "sat": 0.20, "calm": 0.35, "tint": "ffffff", "gain": 0.70, "macro_k": 0.7, "nscale": 1.0, "rough_mul": 1.0, "spec": 0.25},
	"brk.w": {"lib": "brick.buff", "tile": 0.74, "sat": 0.10, "norm": true, "tint": "8f8571", "calm": 0.35, "macro_k": 0.8, "nscale": 0.9, "spec": 0.25},
	"old.a": {"lib": "stone.chiselled", "tile": 1.5, "sat": 0.0, "norm": true, "tint": "5f5f57", "macro_k": 0.7, "nscale": 1.1, "calm": 0.1, "rough_mul": 0.82, "spec": 0.36},      # the terrace: stones of many corners, laid without mortar by nobody knows whom (cd_old.gd)
	"old.b": {"lib": "stone.chiselled", "tile": 1.5, "sat": 0.0, "norm": true, "tint": "52534e", "macro_k": 0.7, "nscale": 1.1, "calm": 0.1, "rough_mul": 0.80, "spec": 0.36},
	"old.c": {"lib": "stone.chiselled", "tile": 1.5, "sat": 0.0, "norm": true, "tint": "6b685d", "macro_k": 0.7, "nscale": 1.1, "calm": 0.1, "rough_mul": 0.84, "spec": 0.36},
	"old.k": {"lib": "stone.chiselled", "tile": 1.9, "sat": 0.0, "norm": true, "tint": "191b1c", "macro_k": 0.5, "nscale": 0.55, "calm": 0.35, "rough_mul": 0.95, "spec": 0.16},      # the night garden's black stone
	"old.d": {"lib": "stone.chiselled", "tile": 1.9, "sat": 0.0, "norm": true, "tint": "57574f", "macro_k": 0.6, "nscale": 0.8, "calm": 0.3, "rough_mul": 0.80, "spec": 0.36},      # its doors and columns
	"old.p": {"lib": "stone.chiselled", "tile": 1.9, "sat": 0.0, "norm": true, "tint": "3d3c37", "macro_k": 0.3, "nscale": 0.25, "calm": 0.6, "rough_mul": 0.42, "spec": 0.5},      # and where everybody has touched it
	# the stone of the oath by the great door: pale and dull with age, dark and bright where eight hundred years of hands have been in it
	"oath": {"lib": "stone.chiselled", "tile": 1.7, "sat": 0.10, "norm": true, "tint": "8d8773", "macro_k": 0.7, "nscale": 0.9, "calm": 0.15, "rough_mul": 0.92, "spec": 0.24},
	"oath.d": {"lib": "stone.chiselled", "tile": 1.7, "sat": 0.10, "norm": true, "tint": "4c493f", "macro_k": 0.7, "nscale": 0.9, "calm": 0.15, "rough_mul": 0.95, "spec": 0.18},
	"oath.w": {"lib": "stone.chiselled", "tile": 1.7, "sat": 0.10, "norm": true, "tint": "2f2c26", "macro_k": 0.3, "nscale": 0.10, "calm": 0.75, "rough_mul": 0.30, "rough_min": 0.14, "spec": 0.55},
	"liz.r": {"lib": "stone.chiselled", "tile": 0.7, "sat": 0.12, "norm": true, "tint": "78857a", "macro_k": 0.3, "nscale": 0.4, "rough_mul": 0.70, "spec": 0.38},      # (what stands out on it: everybody has run a hand over that)
	"liz.s": {"lib": "stone.chiselled", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "6a5945", "nscale": 0.2, "spec": 0.05, "cast": false},      # a scratch in paving, with the dirt of the yard in it
	"liz.t": {"lib": "stone.chiselled", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "c9b698", "nscale": 0.2, "spec": 0.05, "cast": false},      # ... and where it is fresh
	"liz": {"lib": "stone.chiselled", "tile": 1.5, "sat": 0.12, "norm": true, "tint": "56625a", "macro_k": 0.6, "nscale": 1.0, "calm": 0.1, "rough_mul": 0.86, "spec": 0.30},      # the Lizardmen's: a dark green one, out of the high tundra by Kold-Lod
	"old.w": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.2, "norm": true, "nscale": 0.65, "flake": 0.16, "below": "6b675c", "cloud": 0.22, "brush": 0.42, "pour": 0.0, "tint": "cbc4b2", "spec": 0.25},      # (limed over, every spring)
	"oc.w": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.65, "flake": 0.20, "below": "7c6543", "cloud": 0.85, "brush": 0.85, "pour": 0.62, "tint": "9a7340", "spec": 0.22},      # (ochre lime thrown at a wall out of buckets from above, year after year)
	"lime.w": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.10, "below": "8a8272", "cloud": 0.22, "brush": 0.35, "pour": 0.15, "tint": "cbc4b2", "spec": 0.25},
	"one": {"cs": "cd_plank", "lib": "wood.weathered_brown_planks", "tile": 1.7, "gi": Color(0.26, 0.20, 0.13)},      # a plank thirty metres long (the table of the servants' hall)
	"boro": {"cs": "cd_boro", "lib": "cloth.linen.sea", "tile": 0.34, "gi": Color(0.10, 0.12, 0.17)},      # the quilt over forty beds
	"smoky": {"lib": "stone.obsidian", "tile": 1.4, "calm": 0.5, "nscale": 0.02, "rough_mul": 0.12, "rough_min": 0.05, "spec": 0.62},      # the lamps' glass: nobody has yet got all the smoke out of it
	"scrub": {"lib": "wood.plank.smoked", "tile": 1.9, "sat": 0.55, "norm": true, "tint": "85796a", "macro_k": 0.55, "nscale": 0.55, "rough_add": 0.06, "spec": 0.22}, "scrub.d": {"lib": "wood.plank.smoked", "tile": 1.9, "sat": 0.55, "norm": true, "tint": "4a4136", "macro_k": 0.5, "nscale": 0.55, "rough_add": 0.06, "spec": 0.22},      # boards that are scrubbed with sand on Ṭyūsḍē
	"old.m": {"lib": "stone.chiselled", "tile": 1.9, "sat": 0.0, "norm": true, "tint": "4b4b44", "macro_k": 0.6, "nscale": 0.16, "calm": 0.6, "rough_mul": 0.60, "rough_min": 0.34, "spec": 0.38},      # ... and along a passage
	"walk.in": {"cs": "cd_walkers", "art": "rl_makers", "lib": "plaster.white_stucco_02", "wash": ["4a1410", "6d1d14", "932c18", "b2441b", "c4641f", "cd8628", "d3a13c", "d8b85c"], "cast": false, "lit": true, "gi": Color(0, 0, 0)},      # those who go in, on the walls of the gate's western tower (cd_z_gate.gd)
	"walk.out": {"cs": "cd_walkers", "art": "rl_makers", "lib": "plaster.white_stucco_02", "wash": ["0b1130", "121f55", "1a357c", "26539e", "3d74b4", "5f97c4", "83b0cc", "a3c0cc"], "cast": false, "lit": true, "gi": Color(0, 0, 0)},      # ... and those who go out, on the eastern one's
	"rep.g": {"cs": "cd_ganch", "art": "gn_deep", "lib": "plaster.ganch.carved", "tile": 1.24, "nscale": 1.5, "beaten": 1.0, "tint": "c8a05a", "gi": Color(0.34, 0.22, 0.08)},      # sheet metal beaten into a carved board: gilt
	"rep.s": {"cs": "cd_ganch", "art": "gn_deep", "lib": "plaster.ganch.carved", "tile": 1.24, "nscale": 1.5, "beaten": 1.0, "tint": "b4bac0", "gi": Color(0.26, 0.28, 0.30)},      # ... silvered
	"leafs.v": {"cs": "cd_leafgold", "lib": "plaster.limewash.red", "rub": Vector4(0.0, 0.0, 0.0, 0.0), "worn": 0.06, "dull": 0.13, "gold": Vector3(0.60, 0.63, 0.66), "bole": Vector3(0.050, 0.060, 0.090), "under": Vector3(0.22, 0.22, 0.23), "gi": Color(0.34, 0.36, 0.40)},      # silver leaf, on blue bole
	"ink.wi": {"cs": "cd_ink", "lib": "ceramic.glaze", "tint": "4a110d", "letter_metal": 0.95, "rise": 2.0, "gi": Color(0.12, 0.05, 0.03)},      # the great wheel for going in: gilt letters on enamel like oxblood
	"ink.wo": {"cs": "cd_ink", "lib": "ceramic.glaze", "tint": "0f1c46", "letter": Vector3(0.66, 0.70, 0.74), "letter_metal": 0.95, "rise": 2.0, "gi": Color(0.04, 0.06, 0.13)},      # ... for going out: silver on blue
	"cry": {"cs": "cd_cry", "lib": "plaster.limewash.red", "tint": "16283f", "gi": Color(0.022, 0.034, 0.055)},      # what the gate company cries, chalked on their wall by everybody who has joined it (cd_z_court_rooms.gd)
	"makers": {"cs": "cd_relief", "lib": "stone.sandstone.ashlar", "art": "rl_makers", "tint": "764b41", "gi": Color(0.26, 0.13, 0.11)},      # the walls beside the great stairs (cd_relief.gd)
	"nine": {"cs": "cd_relief", "lib": "stone.sandstone.ashlar", "art": "rl_nine", "tint": "764b41", "gi": Color(0.26, 0.13, 0.11), "grid": Vector2(2.0, 5.0), "field": Vector2(2.76, 1.0), "rise": 0.0, "paint": 0.86, "lucky": 8.0, "lucky_at": Vector2(1.225, 0.285), "bare": 8.0, "keeps": 0.60, "hand": Vector3(-5.02, -4.52, 1.0)},      # ... and their outer sides
	"old.h": {"lib": "stone.chiselled", "tile": 1.9, "sat": 0.0, "norm": true, "tint": "4c4c45", "macro_k": 0.6, "nscale": 0.35, "calm": 0.4, "rough_mul": 0.42, "rough_min": 0.24, "spec": 0.45},      # ... where hands go round a column
	# the kitchens (cd_z_kitchen.gd): scrubbed white as high as the tallest scullion reaches, and black from there on
	"egg": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 3.1, "norm": true, "nscale": 0.20, "flake": 0.03, "below": "7f9a90", "cloud": 0.15, "brush": 0.20, "pour": 0.08, "tint": "86c2b8", "spec": 0.22},      # the lime of the basin's shell: one skin, floated till it shone
	"egg.l": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 3.1, "norm": true, "nscale": 0.20, "flake": 0.03, "below": "5f857e", "cloud": 0.18, "brush": 0.20, "pour": 0.10, "tint": "4f9c98", "spec": 0.22},      # ... as high as the water once stood
	"thin": {"cs": "cd_thin", "share": 1.0, "lamp": Vector3(0.10, 0.14, 0.22), "energy": 0.20, "cast": true, "gi": Color(0.55, 0.50, 0.42)},      # stone sawn a finger thick, with the day behind it (the Water Tower)
	"thin.s": {"cs": "cd_thin", "share": 1.0, "lamp": Vector3(0.10, 0.14, 0.22), "energy": 0.24, "behind": 0.52, "cast": true, "gi": Color(0.50, 0.45, 0.37)},      # ... with the shadow on it of the lattice that stands before it, outside
	"thin.h": {"cs": "cd_thin", "share": 1.0, "lamp": Vector3(0.05, 0.07, 0.11), "energy": 0.30, "leaf": Vector2(0.75, 1.65), "honey": Vector3(0.66, 0.46, 0.245), "rust": Vector3(0.34, 0.20, 0.095), "dim": 0.40, "cast": true, "gi": Color(0.55, 0.42, 0.24)},      # ... the darker beds of it, in the Sultan's bath
	"thin.o": {"cs": "cd_thin", "share": 0.0, "lamp": Vector3(0.95, 0.56, 0.25), "energy": 0.55, "cast": false, "gi": Color(0.45, 0.42, 0.36)},      # ... from without: by night the lamps are behind it
	"slit": {"cs": "cd_thin", "share": 1.0, "plain": 1.0, "energy": 3.4, "cast": false, "gi": Color(0.6, 0.65, 0.7)},      # nothing but the day, between two doors
	"breath": {"cs": "cd_breath", "cast": false, "gi": Color(0, 0, 0)},
	"lead.p": {"lib": "metal.pewter", "tile": 0.6, "metal": 0.55, "sat": 0.06, "tint": "c4c6c6", "gain": 1.25, "calm": 0.4, "nscale": 0.25, "rough_mul": 0.34, "rough_add": 0.10, "macro_k": 0.3, "gi": Color(0.20, 0.20, 0.20)},      # lead that is rubbed bright every week
	"pipe": {"lib": "metal.pewter", "tile": 0.9, "metal": 0.92, "sat": 0.1, "tint": "a9a9a3", "gain": 0.72, "calm": 0.65, "nscale": 0.10, "rough_mul": 0.55, "rough_add": 0.16, "macro_k": 0.6, "gi": Color(0.16, 0.16, 0.16)},      # lead with a little tin in it
	"tarr": {"lib": "wood.tarred", "tile": 1.8, "sat": 0.15, "tint": "8a857c", "gain": 0.75, "nscale": 0.55, "rough_mul": 0.8, "macro_k": 0.4, "spec": 0.35},      # a door that has been tarred, and tarred again
	"flag.n": {"lib": "stone.flag.basalt", "tile": 3.4, "sat": 0.25, "macro_k": 0.4, "nscale": 0.22, "tint": "ffffff", "gain": 0.62, "spec": 0.5, "rough_mul": 0.26, "rough_add": 0.03},      # wet, always
	"moss.d": {"lib": "ground.moss002", "tile": 1.7, "norm": true, "tint": "3f3f27", "sat": 0.30, "macro_k": 1.0, "nscale": 1.0, "rough_mul": 1.0, "spec": 0.08},      # moss in a place nobody goes to: old, brown under its green
	"moss.k": {"lib": "ground.moss002", "tile": 1.3, "norm": true, "tint": "2c3420", "sat": 0.35, "macro_k": 0.8, "nscale": 1.0, "rough_mul": 1.0, "spec": 0.08},      # ... in the wet
	"moss.o": {"lib": "ground.moss002", "tile": 1.2, "norm": true, "tint": "454729", "sat": 0.30, "macro_k": 0.8, "nscale": 1.0, "rough_mul": 1.0, "spec": 0.08},      # ... young
	"trod": {"lib": "earth.adobe.pale", "tile": 2.2, "norm": true, "sat": 0.75, "tint": "b79a72", "macro_k": 0.6, "nscale": 0.5, "rough_add": 0.1, "spec": 0.12},      # clay a great many feet have been over
	"trod.p": {"lib": "earth.adobe.pale", "tile": 2.2, "norm": true, "sat": 0.55, "tint": "cdbb9c", "macro_k": 0.6, "nscale": 0.5, "rough_add": 0.1, "spec": 0.12},      # ... with lime in it, for a walk that lies in the shade
	"trod.d": {"lib": "earth.adobe.pale", "tile": 0.9, "norm": true, "sat": 0.7, "tint": "6f5a42", "macro_k": 0.2, "nscale": 0.35, "rough_mul": 0.8, "spec": 0.2},      # ... pressed, and slow to dry
	"wa.sheet": {"cs": "cd_water", "lib": "stone.chiselled", "bed_size": Vector2(2.2, 2.2), "bed_tint": Vector3(0.27, 0.30, 0.31), "body": Vector3(0.004, 0.007, 0.0075), "see": 0.88, "flow": Vector2(0.0, 0.70), "rip": 0.036, "scale": 2.2, "rough": 0.07, "caustic": 0.0, "cast": false, "gi": Color(0.012, 0.014, 0.014)},      # water that comes down a black stone and is not heard
	"kit": {"cs": "cd_wall", "lib": "stone.chiselled", "tile": 1.5, "norm": true, "nscale": 0.9, "flake": 0.44, "below": "8f8a7c", "cloud": 0.58, "brush": 0.80, "pour": 0.16, "hand": 1.05, "tint": "5c7a9c", "spec": 0.26, "smoke": Vector3(2.26, 2.74, 1.0), "arm": 0.92, "gi": Color(0.11, 0.19, 0.25)},
	"kit.l": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.38, "below": "a9a290", "cloud": 0.62, "brush": 0.68, "pour": 0.14, "hand": 1.05, "tint": "5d7c9e", "spec": 0.24, "smoke": Vector3(2.26, 2.74, 1.0), "arm": 0.92, "gi": Color(0.11, 0.19, 0.25)},      # (blue, since flies will not sit on blue; and black from the line up)
	"kit.w": {"cs": "cd_wall", "lib": "stone.chiselled", "tile": 1.5, "norm": true, "nscale": 0.9, "flake": 0.30, "below": "57544c", "cloud": 0.26, "brush": 0.60, "tint": "b9b2a2", "spec": 0.30, "gi": Color(0.42, 0.40, 0.36)},      # (the same where nothing burns)
	"slab.g": {"lib": "rock.marble.white", "tile": 2.4, "sat": 0.10, "norm": true, "tint": "95979a", "nscale": 0.10, "rough_mul": 0.85, "rough_add": 0.08, "spec": 0.4, "macro_k": 0.4, "calm": 0.25},      # (the same, grey: the bath's great floor)
	"hotm": {"lib": "stone.marble.calacatta", "tile": 3.4, "turn_k": 0.8, "sat": 0.22, "norm": true, "tint": "b2ada3", "calm": 0.62, "macro_k": 0.25, "nscale": 0.12, "rough_mul": 0.9, "rough_add": 0.08, "spec": 0.45},      # white stone that has sweated for two hundred years: hardly a vein is left in it
	"slab": {"lib": "rock.marble.white", "tile": 2.4, "sat": 0.35, "norm": true, "tint": "a39c8d", "nscale": 0.10, "rough_mul": 0.9, "rough_add": 0.10, "spec": 0.35, "macro_k": 0.4},      # a table scrubbed three times a day
	"dish": {"lib": "ceramic.glaze", "tile": 0.6, "sat": 0.0, "norm": true, "tint": "d2ccbe", "nscale": 0.02, "rough_mul": 0.8, "rough_add": 0.12, "spec": 0.42, "macro_k": 0.0},
	"wa.clear": {"cs": "cd_brook", "cast": false, "gi": Color(0.40, 0.40, 0.37)},
	"fireback": {"cs": "cd_wall", "lib": "stone.chiselled", "tile": 1.5, "norm": true, "nscale": 1.1, "flake": 0.25, "below": "8a4c33", "cloud": 0.55, "brush": 0.30, "tint": "6e3f2e", "spec": 0.24, "smoke": Vector3(1.10, 1.85, 1.0), "gi": Color(0.045, 0.024, 0.016)},      # (behind the fires: where it is hottest the soot burns off again)
	"kit.h": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.2, "norm": true, "nscale": 0.8, "flake": 0.18, "below": "3a342c", "cloud": 0.7, "brush": 0.5, "tint": "3b352e", "spec": 0.42, "gi": Color(0.030, 0.026, 0.022)},      # (the hoods: lime under two centuries of dinners)
	"kit.v": {"cs": "cd_wall", "lib": "brick.buff", "tile": 0.74, "norm": true, "nscale": 1.0, "tint": "5a5244", "spec": 0.14, "smoke": Vector3(-9.0, -8.0, 1.0), "gi": Color(0.016, 0.013, 0.011)},
	"fire": {"cs": "cd_fire", "cast": false, "gi": Color(0, 0, 0)},
	"ash": {"lib": "ash.hearth", "tile": 0.9, "sat": 0.4, "macro_k": 0.3, "nscale": 1.2, "spec": 0.1},
	"tue": {"lib": "wood.tarred", "tile": 1.8, "sat": 0.50, "tint": "8a8078", "gain": 0.52, "nscale": 0.55, "rough_mul": 0.72, "macro_k": 0.6, "spec": 0.32},      # the boards of a chimney: two hundred years of smoke, and it shines
	"split": {"lib": "wood.timber", "tile": 0.8, "norm": true, "tint": "a48359", "sat": 0.6, "macro_k": 0.4, "nscale": 1.2, "spec": 0.12},      # wood as the axe leaves it
	"burnt": {"lib": "wood.tarred", "tile": 0.8, "sat": 0.0, "norm": true, "tint": "1c1a18", "nscale": 1.6, "rough_add": 0.2, "spec": 0.25},
	"bron.v": {"lib": "metal.bronze.verdigris", "tile": 0.7, "metal": 0.45, "sat": 0.75, "tint": "a8a08a", "gain": 0.52, "macro_k": 0.5, "nscale": 0.4, "rough_add": 0.10, "gi": Color(0.06, 0.07, 0.055)},      # old bronze that has lain on a road
	"bron.m": {"lib": "metal.brass.burnished", "tile": 1.1, "metal": 1.0, "sat": 0.35, "tint": "b0895e", "gain": 0.85, "calm": 0.6, "rough_mul": 0.30, "rough_add": 0.05, "nscale": 0.03, "macro_k": 0.5, "gi": Color(0.26, 0.19, 0.11)},      # bronze rubbed until it shows a face
	"chalk.hop": {"cs": "cd_chalk", "art": "pi_hop", "cast": false, "gi": Color(0, 0, 0)}, "chalk.kids": {"cs": "cd_chalk", "art": "pi_kids", "cast": false, "gi": Color(0, 0, 0)},      # chalk, on whatever is behind it (cd_traces.gd)
	# the house's papers, in its own letters (tools/make_fine.py sg_lines, pi_leaf): the same sheets as in the Sanctum, whose signs and numbers nobody can read here
	"page.b": {"cs": "cd_page", "lib": "paper.parchment", "tint": "efe6d2", "kind": 1, "size": Vector2(0.48, 0.629), "edge": Vector4(0.050, 0.046, 0.040, 0.052), "pitch": 0.0212, "high": 0.0150, "ruled": 1.0, "cast": false},
	"page.c": {"cs": "cd_page", "lib": "paper.parchment", "tint": "efe6d2", "kind": 1, "size": Vector2(0.48, 0.629), "edge": Vector4(0.040, 0.046, 0.050, 0.052), "pitch": 0.0212, "high": 0.0150, "ruled": 1.0, "written": 0.68, "fresh": 11.0, "cast": false},
	"flag.a": {"cs": "cd_page", "lib": "cloth.cotton.muslin", "tint": "c3b69b", "rubric": "18130f", "size": Vector2(0.28, 0.33), "edge": Vector4(0.020, 0.022, 0.018, 0.030), "pitch": 0.0530, "high": 0.0335, "tile": 0.5, "spec": 0.04},      # cotton printed from a block, a line of the Song on each, and rained on
	"flag.r": {"cs": "cd_page", "lib": "cloth.cotton.muslin", "tint": "59352b", "rubric": "18130f", "size": Vector2(0.28, 0.33), "edge": Vector4(0.020, 0.022, 0.018, 0.030), "pitch": 0.0530, "high": 0.0335, "tile": 0.5, "spec": 0.04},
	"flag.b": {"cs": "cd_page", "lib": "cloth.cotton.muslin", "tint": "a4967b", "rubric": "18130f", "size": Vector2(0.28, 0.33), "edge": Vector4(0.020, 0.022, 0.018, 0.030), "pitch": 0.0530, "high": 0.0335, "tile": 0.5, "spec": 0.04},
	"flag.c": {"cs": "cd_page", "lib": "cloth.cotton.muslin", "tint": "d0c5ae", "rubric": "18130f", "size": Vector2(0.28, 0.33), "edge": Vector4(0.020, 0.022, 0.018, 0.030), "pitch": 0.0530, "high": 0.0335, "tile": 0.5, "spec": 0.04},
	"page.n": {"cs": "cd_page", "lib": "paper.parchment", "tint": "efe6d2", "metres": true, "size": Vector2(0.143, 0.198), "edge": Vector4(0.014, 0.016, 0.012, 0.018), "pitch": 0.0092, "high": 0.0064},
	"page.h": {"cs": "cd_page", "lib": "paper.parchment", "tint": "efe6d2", "cast": false},
	"page.d": {"cs": "cd_page", "lib": "paper.parchment", "tint": "f3ecda", "kind": 2, "written": 0.7, "cast": false},
	"page.f": {"cs": "cd_page", "lib": "paper.parchment", "tint": "f3ecda", "kind": 2, "size": Vector2(0.36, 0.495), "edge": Vector4(0.034, 0.036, 0.030, 0.030), "pitch": 0.0235, "high": 0.0155, "written": 0.45, "cast": false},
	"page.l": {"cs": "cd_page", "lib": "paper.parchment", "tint": "f3ecda", "size": Vector2(0.30, 0.42), "edge": Vector4(0.040, 0.050, 0.036, 0.10), "pitch": 0.0215, "high": 0.0130, "written": 0.8, "cast": false},
	"page.y": {"cs": "cd_page", "lib": "paper.parchment", "tint": "f3ecda", "size": Vector2(0.284, 0.184), "edge": Vector4(0.046, 0.062, 0.046, 0.062), "pitch": 0.060, "high": 0.040, "written": 1.0, "cast": false},
	"page.a": {"cs": "cd_page", "lib": "paper.parchment", "tint": "efe6d2", "size": Vector2(0.30, 0.305), "edge": Vector4(0.030, 0.034, 0.026, 0.040), "pitch": 0.0200, "high": 0.0130, "written": 0.35, "cast": false},
	"page.s": {"cs": "cd_page", "lib": "paper.parchment", "tint": "efe6d2", "metres": true, "size": Vector2(0.11, 0.17), "edge": Vector4(0.010, 0.012, 0.008, 0.030), "pitch": 0.0098, "high": 0.0070, "written": 0.55},
	"great.a": {"cs": "cd_pic", "art": "pi_leaf_a", "size": Vector2(0.62, 0.84), "age": 0.22, "rough": 0.58, "sat": 1.0, "cast": false}, "great.b": {"cs": "cd_pic", "art": "pi_leaf_b", "size": Vector2(0.62, 0.84), "age": 0.22, "rough": 0.58, "sat": 1.0, "cast": false},      # the great book in the library
	"patina": {"cs": "cd_patina", "gi": Color(0.26, 0.19, 0.13)},      # the strip of copper over the hot pipe in the baths' lane
	"copp.k": {"both": true, "lib": "metal.brass.burnished", "tile": 1.2, "metal": 1.0, "sat": 0.3, "tint": "c48a72", "gain": 0.78, "calm": 0.4, "rough_mul": 0.8, "rough_add": 0.12, "nscale": 0.14, "macro_k": 0.5, "gi": Color(0.20, 0.10, 0.07)},      # (pans that hang by the fire all day)
	"sugar": {"cs": "cd_sugar", "lib": "stone.alabaster", "gi": Color(0.55, 0.40, 0.24)},
	"loaf": {"lib": "ground.gypsum.crust", "tile": 1.3, "sat": 0.0, "norm": true, "tint": "cfcac0", "nscale": 0.35, "calm": 0.4, "macro_k": 0.4, "rough_add": 0.10, "spec": 0.35},      # sugar as it comes, in a cone
	"fish": {"cs": "cd_fish", "cast": false, "gi": Color(0.02, 0.02, 0.02)},
	"flag": {"lib": "stone.flag.basalt", "tile": 2.7, "sat": 0.35, "macro_k": 0.5, "nscale": 0.9, "spec": 0.35, "rough_mul": 0.85},
	"flag.w": {"lib": "stone.flag.basalt", "tile": 2.7, "sat": 0.35, "macro_k": 0.4, "nscale": 0.35, "spec": 0.5, "rough_mul": 0.42, "rough_add": 0.04},
	"flag.t": {"lib": "stone.basalt.polished", "tile": 1.4, "sat": 0.3, "nscale": 0.4, "tint": "ffffff", "gain": 0.55, "spec": 0.5, "rough_mul": 0.6},
	"tin": {"lib": "metal.pewter", "tile": 0.9, "metal": 1.0, "sat": 0.1, "tint": "dfe0dc", "gain": 1.25, "calm": 0.4, "nscale": 0.35, "rough_mul": 0.55, "rough_add": 0.10, "macro_k": 0.2, "gi": Color(0.30, 0.30, 0.29)},
	"wick": {"lib": "fibre.wicker", "tile": 0.42, "sat": 0.30, "norm": true, "tint": "6d5a40", "nscale": 1.2, "spec": 0.25},
	"linen": {"lib": "cloth.linen.sea", "tile": 0.30, "sat": 0.0, "norm": true, "tint": "cfc8b8", "nscale": 0.5, "spec": 0.2},
	"stave": {"lib": "wood.oak.coopered", "tile": 1.1, "sat": 0.55, "tint": "ffffff", "gain": 0.80, "nscale": 0.8, "macro_k": 0.4, "spec": 0.3},
	"lime.c": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.60, "flake": 0.22, "below": "6b5f4d", "cloud": 0.30, "brush": 0.30, "pour": 0.35, "tint": "b9ad94", "spec": 0.25},      # a cellar's lime, some years old
	"wipes": {"cs": "cd_wipes", "lib": "plaster.limewash.red", "gi": Color(0.52, 0.49, 0.42)},      # white lime on which a hundred and ninety years of printers have wiped their brushes
	"shards": {"cs": "cd_shards", "lib": "plaster.limewash.red", "first": 1.53, "gi": Color(0.20, 0.21, 0.20)},      # (the scullery: every plate that ever broke here)
	"shards.v": {"cs": "cd_shards", "lib": "plaster.limewash.red", "first": 3.2, "upto": Vector2(3.0, 5.5), "gi": Color(0.24, 0.24, 0.22)},      # ... and as far as they have got overhead
	"shards.t": {"cs": "cd_shards", "lib": "plaster.limewash.red", "first": 6.1, "age": 1.6, "cell": 0.070, "gi": Color(0.20, 0.21, 0.20)},      # ... round the trough
	"shards.f": {"cs": "cd_shards", "lib": "plaster.limewash.red", "first": 0.4, "age": 1.9, "cell": 0.052, "gi": Color(0.18, 0.19, 0.18)},      # ... underfoot
	"comb.y": {"cs": "cd_comb", "lib": "earth.adobe.pale", "tint": "8a8073", "tile": 2.6, "gi": Color(0.27, 0.24, 0.19)},      # a ceiling of clay, drawn with four fingers
	"clay.red": {"lib": "earth.adobe.pale", "tile": 3.1, "sat": 0.25, "norm": true, "tint": "523026", "macro_k": 0.55, "nscale": 0.35, "rough_mul": 0.60, "rough_add": 0.05, "spec": 0.45},      # laterite, beaten, and rubbed with a stone
	"clay.wet": {"lib": "earth.adobe.pale", "tile": 0.9, "sat": 0.25, "norm": true, "tint": "5d4a37", "macro_k": 0.4, "nscale": 0.5, "rough_mul": 0.45, "rough_add": 0.02, "spec": 0.5},
	"wet.deep": {"cs": "cd_wet", "lib": "res://citadel/data/art/pb_deep", "tile": 2.4, "tint": "6a6d69", "sat": 1.0, "nscale": 0.9, "water": 0.36, "reach": 1.1, "gi": Color(0.10, 0.11, 0.10)},      # the Sultan's bath: river pebbles in long swells, black and green
	"wet.f": {"cs": "cd_wet", "lib": "stone.flag.basalt", "tile": 2.7, "tint": "7e7f7a", "sat": 0.35, "nscale": 0.8, "water": 0.52, "reach": 1.6, "gi": Color(0.10, 0.10, 0.095)},      # flags on which there is always water
	"wash.water": {"cs": "cd_water", "lib": "stone.cut", "bed_size": Vector2(2.0, 2.0), "bed_tint": Vector3(0.50, 0.58, 0.58), "body": Vector3(0.016, 0.034, 0.036), "see": 0.62, "flow": Vector2(0.0, -0.35), "rip": 0.040, "scale": 2.4, "cast": false, "gi": Color(0.10, 0.13, 0.13)},
	"ware.0": {"cs": "cd_ware", "ware": 0, "kind": 0.2, "seed": 0.4, "gi": Color(0.480, 0.460, 0.416)},      # (the house's plates, eight sets: cd_scullery.gd)
	"ware.1": {"cs": "cd_ware", "ware": 1, "kind": 0.6, "seed": 0.7, "gi": Color(0.014, 0.188, 0.212)},
	"ware.2": {"cs": "cd_ware", "ware": 2, "kind": 0.85, "seed": 0.2, "gi": Color(0.448, 0.368, 0.256)},
	"ware.3": {"cs": "cd_ware", "ware": 3, "kind": 0.55, "seed": 0.9, "gi": Color(0.008, 0.032, 0.164)},
	"ware.4": {"cs": "cd_ware", "ware": 4, "kind": 0.1, "seed": 0.55, "gi": Color(0.384, 0.216, 0.036)},
	"ware.5": {"cs": "cd_ware", "ware": 5, "kind": 0.9, "seed": 0.3, "gi": Color(0.132, 0.240, 0.172)},
	"ware.6": {"cs": "cd_ware", "ware": 6, "kind": 0.3, "seed": 0.6, "gi": Color(0.148, 0.018, 0.013)},
	"ware.7": {"cs": "cd_ware", "ware": 7, "kind": 0.65, "seed": 0.1, "gi": Color(0.013, 0.012, 0.014)},
	"hands.n": {"cs": "cd_hands", "art": "sg_hands", "lib": "plaster.limewash.red", "gi": Color(0.20, 0.16, 0.12)},      # (the Under-Way's two walls: tools/make_fine.py hands)
	"hands.s": {"cs": "cd_hands", "art": "sg_hands", "lib": "plaster.limewash.red", "side": 1.0, "from": Vector2(119.0, 1.0), "gi": Color(0.20, 0.16, 0.12)},
	"graff": {"cs": "cd_graff", "art": "sg_front", "lib": "plaster.limewash.red", "size": Vector2(31.0, 7.92), "under": Vector3(0.012, 0.036, 0.200), "gi": Color(0.25, 0.26, 0.30)},      # (the Vizier's front; tools/make_graff.py)
	"graff.pt": {"cs": "cd_graff", "art": "sg_point", "lib": "plaster.limewash.red", "size": Vector2(2.46, 1.64), "metres": true, "off": Vector2(0.0, 0.95), "under": Vector3(0.012, 0.036, 0.200), "gi": Color(0.30, 0.31, 0.33)},      # (blocks cut to a point)
	"graff.co": {"cs": "cd_graff", "art": "sg_corn", "lib": "plaster.limewash.red", "size": Vector2(2.46, 1.30), "under": Vector3(0.012, 0.036, 0.200), "gi": Color(0.30, 0.31, 0.33)},      # (its cornice; UV 0..1 in both, u goes on)
	"graff.wi": {"cs": "cd_graff", "art": "sg_win", "lib": "plaster.limewash.red", "size": Vector2(1.90, 2.50), "under": Vector3(0.012, 0.036, 0.200), "gi": Color(0.33, 0.33, 0.34)},      # (a window that is none)
	"sheet.a": {"cs": "cd_shroud", "lib": "cloth.cotton.muslin", "tint": Vector3(0.640, 0.590, 0.500), "gi": Color(0.52, 0.48, 0.41)},      # (dust sheets: linen, washed, forgotten, and the dust of some years)
	"sheet.b": {"cs": "cd_shroud", "lib": "cloth.cotton.muslin", "tint": Vector3(0.545, 0.490, 0.400), "gi": Color(0.44, 0.40, 0.33)},
	"sheet.c": {"cs": "cd_shroud", "lib": "cloth.cotton.muslin", "tint": Vector3(0.700, 0.665, 0.590), "gi": Color(0.56, 0.53, 0.47)},
	"sheet.d": {"cs": "cd_shroud", "lib": "cloth.cotton.muslin", "tint": Vector3(0.460, 0.420, 0.355), "gi": Color(0.38, 0.35, 0.30)},
	"bag.a": {"cs": "cd_shroud", "lib": "cloth.cotton.muslin", "tint": Vector3(0.600, 0.550, 0.460), "hem": 0.0, "gi": Color(0.48, 0.44, 0.37)},
	"bag.b": {"cs": "cd_shroud", "lib": "cloth.cotton.muslin", "tint": Vector3(0.500, 0.450, 0.370), "hem": 0.0, "gi": Color(0.40, 0.36, 0.30)},
	"haz.d": {"lib": "brick.hazarbaf.buff_rose", "tile": 2.0, "macro_k": 0.4, "nscale": 0.8, "spec": 0.25, "sat": 0.55, "tint": "ffffff", "gain": 0.80},      # (the same under a vault, two hundred years of lamps ago)
	"li.d0": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.36, 0.012, 0.012), "see": 0.0, "flow": Vector2(0.0, 0.5), "rip": 0.07, "scale": 3.4, "cast": false, "gi": Color(0.3, 0.02, 0.02)},      # (the red ink of the Vizier's house)
	"li.d1": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.060, 0.006, 0.006), "see": 0.0, "flow": Vector2(0.0, 0.12), "rip": 0.02, "scale": 3.4, "cast": false, "gi": Color(0.03, 0.004, 0.004)},      # (and gone thick, out of doors)
	"li.d3": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.006, 0.012, 0.045), "see": 0.0, "flow": Vector2(0.0, 0.50), "rip": 0.018, "scale": 2.0, "cast": false, "gi": Color(0.01, 0.015, 0.05)},      # (what is let out of the indigo vats)
	"li.grain": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.46, 0.30, 0.12), "see": 0.0, "flow": Vector2(0.0, 1.6), "rip": 0.12, "scale": 5.0, "cast": false, "gi": Color(0.4, 0.26, 0.10)},
	"glyp": {"lib": "shell.glyptodont", "tile": 0.95, "macro_k": 0.4, "nscale": 1.2, "spec": 0.3, "sat": 0.85, "tint": "d2bc98", "gain": 0.86}, "glyp.w": {"lib": "shell.glyptodont", "tile": 0.95, "macro_k": 0.4, "nscale": 1.2, "spec": 0.75, "rough_mul": 0.34, "sat": 1.0, "tint": "9a7450", "gain": 0.66},      # (washed, and wet yet)
	"cobb.w": {"lib": "paving.cobblestone_01", "tile": 2.4, "macro_k": 0.5, "nscale": 0.8, "spec": 0.75, "rough_mul": 0.30, "tint": "716b60", "gain": 0.62},
	"pach.w": {"cs": "cd_pachy", "lib": "hide.pachyderm", "norm": true, "tint": "8a7360", "wet": 1.0},      # (wet)
	# the chairs that kings have given (cd_thrones.gd). Cut out of one piece (UV: how open a point lies, and which of two stuffs it is of) ...
	"th.lime": {"cs": "cd_carved", "lib": "plaster.white_stucco_02", "norm": true, "tint": "aea392", "low": "4f3a2c", "rub": "73665a", "other": "aea392", "sat": 0.2, "tile": 1.1, "nscale": 0.8, "deep": 0.70, "edge": 1.0, "worn": 0.95, "rough": 0.92, "spec": 0.2},
	"th.gilt": {"cs": "cd_carved", "lib": "metal.gold", "norm": true, "tint": "e6bd78", "low": "3a1f0e", "rub": "712a1c", "other": "e6bd78", "sat": 0.5, "strong": 0.5, "tile": 1.3, "nscale": 0.5, "edge": 0.985, "worn": 0.6, "metal": 1.0, "rough": 0.30, "spec": 0.5, "gi": Color(0.42, 0.27, 0.08)},
	"th.mesa": {"cs": "cd_carved", "lib": "rock.sandstone.red", "norm": true, "tint": "806a62", "low": "241b1a", "rub": "76635b", "other": "2a3822", "sat": 0.30, "sat2": 0.0, "strong": 0.6, "tile": 0.7, "nscale": 0.5, "edge": 0.92, "worn": 0.5, "rough": 0.82, "rough2": 0.95, "spec": 0.25},
	"th.cedar": {"cs": "cd_carved", "lib": "bark.cedar.red", "norm": true, "tint": "6b4c3c", "low": "1d130e", "rub": "7d5b49", "other": "9a6f4a", "sat": 0.5, "hewn": 1.0, "tile": 1.5, "nscale": 1.1, "deep": 0.50, "edge": 0.92, "worn": 0.4, "rough": 0.92, "rough2": 0.62, "spec": 0.25},
	"th.walnut": {"cs": "cd_carved", "lib": "wood.timber", "norm": true, "tint": "33241b", "low": "0a0605", "rub": "6b4e37", "other": "33241b", "sat": 0.5, "strong": 0.6, "tile": 1.1, "nscale": 0.3, "deep": 0.70, "edge": 0.86, "worn": 0.7, "rough": 0.50, "spec": 0.42},
	"th.cotton": {"cs": "cd_carved", "lib": "wood.gnarled", "norm": true, "tint": "86735c", "low": "2e241a", "rub": "a48b69", "other": "b59a74", "sat": 0.35, "tile": 1.3, "nscale": 0.6, "edge": 0.88, "worn": 0.5, "rough": 0.78, "rough2": 0.52, "spec": 0.3},
	"th.ebony": {"cs": "cd_carved", "lib": "wood.timber", "norm": true, "tint": "2a1f19", "low": "0b0705", "rub": "57412f", "other": "2a1f19", "sat": 0.4, "strong": 0.5, "tile": 0.9, "nscale": 0.25, "edge": 0.84, "worn": 0.7, "rough": 0.40, "spec": 0.5},
	"th.saddle": {"cs": "cd_carved", "lib": "wood.mahogany", "norm": true, "tint": "4a2a1f", "low": "160906", "rub": "75462f", "other": "c2b08c", "sat": 0.16, "sat2": 0.0, "strong": 0.7, "tile": 0.8, "nscale": 0.2, "edge": 0.88, "worn": 0.6, "rough": 0.34, "rough2": 0.5, "spec": 0.5},
	"th.skull": {"cs": "cd_carved", "lib": "bone.skull", "norm": true, "tint": "bfae8c", "low": "3d2f20", "rub": "d6c8a8", "other": "bfae8c", "sat": 0.6, "tile": 0.75, "nscale": 0.5, "deep": 0.58, "edge": 0.86, "worn": 0.5, "rough": 0.68, "spec": 0.35},
	"ink.sky": {"cs": "cd_ink", "lib": "ceramic.glaze", "tint": "1a3486", "letter": Vector3(0.86, 0.60, 0.25), "letter_metal": 0.45, "rough": 0.40, "rise": 0.8, "gi": Color(0.07, 0.09, 0.18)},      # the heaven over the library, and the Song on it
	# the giant over the council's table (cd_council.gd)
	"agate": {"cs": "cd_agate", "ball": 0.42, "cast": false, "gi": Color(0.10, 0.16, 0.24)},
	# the antechamber (cd_sultan_ante.gd): five windows, a floor that is white for their sake, and the mirrors
	"gl.five0": {"cs": "cd_glass", "art": "gl_five0", "size": Vector2(1.5, 2.7), "share": 1.25}, "gl.five1": {"cs": "cd_glass", "art": "gl_five1", "size": Vector2(1.5, 2.7), "share": 1.25}, "gl.five2": {"cs": "cd_glass", "art": "gl_five2", "size": Vector2(1.5, 2.7), "share": 1.25},
	"gl.five3": {"cs": "cd_glass", "art": "gl_five3", "size": Vector2(1.5, 2.7), "share": 1.25}, "gl.five4": {"cs": "cd_glass", "art": "gl_five4", "size": Vector2(1.5, 2.7), "share": 1.25},
	"quilted": {"cs": "cd_quilted", "lib": "cloth.felt", "norm": true, "tint": "c3bdb0", "worn": "7d7567", "tile": 1.1, "nscale": 0.8, "gi": Color(0.52, 0.50, 0.45)},
	"sheesh": {"cs": "cd_sheesh", "norm": true, "white": "cfc8ba", "gold": "dcae66", "gi": Color(0.46, 0.44, 0.40)},
	# their room, which is a box for presents (cd_cups_given.gd)
	"makie": {"cs": "cd_makie", "norm": true, "lac": "7b3238", "old": "4a1c20", "gold": "dcc391", "gi": Color(0.20, 0.060, 0.055)},
	# the council's map (cd_craft.gd realm): the stones of cd_mats, a hand's breadth of each
	"rm.obs": {"lib": "stone.obsidian", "tile": 0.8, "rough_mul": 0.6, "calm": 0.45, "nscale": 0.04, "rough_min": 0.20, "spec": 0.45},
	"rm.blk": {"lib": "stone.basalt.polished", "tile": 0.7, "macro_k": 0.2, "nscale": 0.10, "rough_mul": 0.6, "rough_min": 0.28, "spec": 0.4, "tint": "ffffff", "gain": 0.62},
	"rm.serp": {"lib": "stone.soapstone", "tile": 0.9, "sat": 0.4, "norm": true, "tint": "1d3a31", "macro_k": 0.25, "nscale": 0.12, "rough_mul": 0.6, "rough_min": 0.26, "spec": 0.42},
	"rm.jad": {"lib": "stone.nephrite", "tile": 0.6, "sat": 0.35, "norm": true, "tint": "4c7a5c", "macro_k": 0.25, "nscale": 0.12, "rough_mul": 0.7, "rough_min": 0.26, "spec": 0.42},
	"rm.honey": {"lib": "stone.tuff.polished", "tile": 0.9, "sat": 0.45, "norm": true, "tint": "a3813f", "macro_k": 0.25, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.30, "spec": 0.4},
	"rm.sand": {"lib": "stone.tuff.polished", "tile": 0.7, "sat": 0.45, "norm": true, "tint": "a9835c", "macro_k": 0.25, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.30, "spec": 0.4},
	"rm.rosso": {"lib": "stone.basalt.polished", "tile": 0.6, "sat": 0.0, "norm": true, "tint": "77352c", "macro_k": 0.35, "nscale": 0.12, "rough_mul": 0.7, "rough_min": 0.28, "spec": 0.4},
	"rm.porph": {"lib": "stone.basalt.polished", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "46283a", "macro_k": 0.35, "nscale": 0.12, "rough_mul": 0.6, "rough_min": 0.26, "spec": 0.42},
	"rm.white": {"lib": "stone.marble.calacatta", "tile": 0.8, "norm": true, "tint": "a5a199", "macro_k": 0.1, "nscale": 0.12, "rough_mul": 0.8, "rough_min": 0.30, "spec": 0.38},
	"rm.rough": {"lib": "rock.hewn.drillmarked", "tile": 0.75, "sat": 0.0, "norm": true, "tint": "3d3b3a", "macro_k": 0.3, "nscale": 1.0, "spec": 0.25},
	"rm.laz": {"lib": "stone.amazonite", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "17358f", "rough_mul": 0.5, "rough_min": 0.12, "macro_k": 0.2, "nscale": 0.06, "spec": 0.55},
	"dead": {"cs": "cd_deadwood", "libs": {"bark_a": "bark.juniper/albedo", "bark_n": "bark.juniper/normal", "wood_a": "wood.gnarled/albedo", "wood_n": "wood.gnarled/normal"}, "bark": "6d645d", "wood": "9f978c", "low": "17130f", "gi": Color(0.20, 0.18, 0.16)},      # the mulberry on the stair, dead since it was given a roof
	"dead.t": {"cs": "cd_deadwood", "libs": {"bark_a": "bark.juniper/albedo", "bark_n": "bark.juniper/normal", "wood_a": "wood.gnarled/albedo", "wood_n": "wood.gnarled/normal"}, "bark": "6d645d", "wood": "9f978c", "low": "17130f", "plain": true, "gi": Color(0.20, 0.18, 0.16)},
	"crown": {"cs": "cd_pic", "art": "pi_crown", "size": Vector2(17.0, 10.8), "sat": 0.92, "tint": Color(0.86, 0.86, 0.86), "rough": 0.72, "age": 0.30, "gi": Color(0.13, 0.20, 0.09)},      # its leaves, painted
	"crown.f": {"cs": "cd_pic", "art": "pi_crown", "size": Vector2(17.0, 10.8), "sat": 0.85, "tint": Color(0.80, 0.80, 0.80), "rough": 0.80, "age": 0.0, "gi": Color(0.13, 0.20, 0.09)},      # ... and come down again
	"cocoon": {"cs": "cd_cocoon", "shine": 1.05, "cast": false, "gi": Color(0, 0, 0)}, "cocoon.i": {"cs": "cd_cocoon", "shine": 1.05, "inside": 1.0, "cast": false, "gi": Color(0, 0, 0)}, "cocoon.t": {"cs": "cd_cocoon", "thread": 1.0, "cast": false, "gi": Color(0, 0, 0)},
	"flag.m": {"lib": "stone.flag.basalt", "tile": 2.9, "sat": 0.12, "norm": true, "tint": "837c74", "macro_k": 0.70, "nscale": 0.80, "rough_mul": 0.95, "rough_add": 0.04, "spec": 0.26},      # the flags of what was a yard
	"juice": {"cs": "cd_fruit", "lib": "stone.flag.basalt", "tile": 2.9, "sat": 0.12, "tint": "837c74", "nscale": 0.7, "cast": false, "gi": Color(0, 0, 0)},      # ... and what has fallen on them
	"wool": {"cs": "cd_knots", "art": "rg_garden", "cast": false, "gi": Color(0.080, 0.042, 0.044)},      # the carpet of the Hall of Tiles, knot by knot (tools/make_garden_carpet.py)
	"wa.tea": {"cs": "cd_water", "lib": "ceramic.glaze", "bed_size": Vector2(0.9, 0.9), "bed_tint": Vector3(0.055, 0.40, 0.44), "body": Vector3(0.002, 0.036, 0.046), "see": 0.46, "caustic": 0.10, "flow": Vector2(0.0, -0.42), "rip": 0.050, "scale": 2.6, "cast": false, "gi": Color(0.02, 0.09, 0.10)},      # ... and the stream in it
	"li.tea": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.150, 0.036, 0.0045), "see": 0.0, "rip": 0.010, "scale": 9.0, "rough": 0.05, "cast": false, "gi": Color(0.10, 0.03, 0.005)},
	"step.b": {"lib": "rock.marble.white", "tile": 1.7, "sat": 0.0, "norm": true, "tint": "847c6d", "nscale": 0.30, "rough_mul": 1.0, "rough_add": 0.22, "spec": 0.25, "macro_k": 0.45},      # (a grey-brown stone, as the Bowl's flight is laid of: whole slabs, no joints drawn on it)
	"step.w": {"lib": "rock.marble.white", "tile": 1.9, "sat": 0.0, "norm": true, "tint": "c9c1b1", "nscale": 0.14, "rough_mul": 1.0, "rough_add": 0.16, "spec": 0.35, "macro_k": 0.35},      # a stone of no colour and no veins, honed by feet
	"lakest": {"cs": "cd_starcross", "norm": true, "tint": "0b2030", "white": Vector3(0.009, 0.048, 0.078), "pen": Vector3(0.045, 0.19, 0.20), "gold": Vector3(0.52, 0.32, 0.10), "gi": Color(0.03, 0.07, 0.10)},      # ... and below them its deepest: stars and crosses, both of them dark
	"lakew": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 3.7, "norm": true, "nscale": 0.45, "flake": 0.10, "cloud": 0.30, "brush": 0.26, "spec": 0.24, "tint": "173a4e", "lift": Vector4(-27.717, 0.3233, 9.0, 0.022), "pale": "a6cbbb", "gi": Color(0.18, 0.31, 0.33)},      # the porch under the lake's water: painted down like the lake, nine coats, a hundred metres to a coat
	"mulb": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 3.7, "norm": true, "nscale": 0.45, "flake": 0.12, "cloud": 0.34, "brush": 0.28, "spec": 0.22, "hand": 1.08, "tint": "56223a", "lift": Vector4(1.75, 1.39, 8.0, 0.05), "pale": "e0cdc6", "gi": Color(0.26, 0.13, 0.15)},      # the walls round it: painted with its last fruit, plank by plank
	"leaf.y": {"lib": "surface.cushion", "tile": 0.05, "norm": true, "sat": 0.0, "tint": "7da52f", "nscale": 0.3, "rough_mul": 0.7, "spec": 0.30},      # a leaf that has just come out
	"spilt.tree": {"cs": "cd_film", "lib": "stone.flag.basalt", "tile": 2.9, "sat": 0.12, "tint": "837c74", "nscale": 0.8, "cast": false, "gi": Color(0, 0, 0)},
	"cobb.d": {"lib": "stone.chiselled", "tile": 1.6, "sat": 0.0, "norm": true, "tint": "69645f", "macro_k": 0.5, "nscale": 0.8, "rough_mul": 0.95, "spec": 0.25},
	"beam.g": {"lib": "wood.beam", "tile": 1.6, "sat": 0.22, "norm": true, "tint": "5d554c", "macro_k": 0.4, "nscale": 0.8, "rough_mul": 0.95, "spec": 0.25},
	"lime.t": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.36, "flake": 0.0, "cloud": 0.20, "brush": 0.16, "tint": "dbd4c6", "spec": 0.42},      # lime rubbed with a stone and soap until it shines
	"gl.leaf0": {"cs": "cd_glass", "art": "gl_leaf0", "size": Vector2(1.3, 2.1)}, "gl.leaf1": {"cs": "cd_glass", "art": "gl_leaf1", "size": Vector2(1.3, 2.1)}, "gl.leaf2": {"cs": "cd_glass", "art": "gl_leaf2", "size": Vector2(1.3, 2.1)},      # clear, and burnt into it the shadow of leaves
	"sil.f": {"lib": "stone.tuff.polished", "tile": 2.7, "sat": 0.10, "norm": true, "tint": "85847f", "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.34, "spec": 0.42},      # the silver room's floor: bare, so that one hears it when one falls
	"silv.d": {"lib": "metal.pewter", "tile": 1.2, "metal": 0.9, "tint": "8d8069", "gain": 0.9, "macro_k": 0.5, "nscale": 0.2, "rough_mul": 1.1},      # silver that nobody has rubbed since the feast
	"silv.k": {"lib": "metal.pewter", "tile": 0.9, "metal": 0.85, "tint": "3b3835", "gain": 0.75, "macro_k": 0.55, "nscale": 0.2, "rough_mul": 1.0, "rough_min": 0.38},      # ... and silver that has never been rubbed at all
	"silv.m": {"lib": "metal.pewter", "tile": 1.6, "metal": 1.0, "tint": "dcdddc", "gain": 1.7, "macro_k": 0.06, "nscale": 0.16, "rough_mul": 0.30, "rough_min": 0.07},      # ... and silver that somebody rubs every day
	"giv.h0": {"lib": "stone.tuff.polished", "tile": 2.7, "sat": 0.45, "norm": true, "tint": "a38c69", "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.38, "spec": 0.42}, "giv.h1": {"lib": "stone.tuff.polished", "tile": 2.7, "sat": 0.45, "norm": true, "tint": "94805f", "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.38, "spec": 0.42},
	"giv.h2": {"lib": "stone.tuff.polished", "tile": 2.7, "sat": 0.45, "norm": true, "tint": "b09a78", "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.38, "spec": 0.42}, "giv.g": {"lib": "stone.soapstone", "tile": 2.7, "sat": 0.05, "norm": true, "tint": "68676a", "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.38, "spec": 0.42},
	"giv.p": {"lib": "stone.tuff.polished", "tile": 2.7, "sat": 0.12, "norm": true, "tint": "a29b8c", "macro_k": 0.35, "nscale": 0.10, "rough_mul": 0.9, "rough_min": 0.38, "spec": 0.42}, "giv.j": {"lib": "stone.basalt.polished", "tile": 1.0, "sat": 0.0, "norm": true, "tint": "2a2520", "rough_add": 0.5, "spec": 0.1},
	"mussel": {"cs": "cd_mussel", "gi": Color(0.42, 0.42, 0.42)},      # shells out of the lake, the good side outwards: the niche of the spring in the porch by the shore
	"nacre": {"cs": "cd_nacre", "gi": Color(0.20, 0.21, 0.20)}, "tren.y": {"cs": "cd_tren", "gi": Color(0.22, 0.24, 0.22)},
	# ... and bent, turned, laid and stretched
	"th.bone": {"lib": "bone.ivory", "tile": 0.7, "sat": 0.6, "norm": true, "tint": "c2ae88", "macro_k": 0.5, "nscale": 0.4, "rough_mul": 0.8, "spec": 0.4}, "th.cot": {"lib": "wood.gnarled", "tile": 1.3, "sat": 0.35, "norm": true, "tint": "9c8463", "macro_k": 0.4, "nscale": 0.5, "spec": 0.3},
	"th.ebo": {"lib": "wood.timber", "tile": 0.9, "sat": 0.4, "norm": true, "tint": "2a1f19", "macro_k": 0.4, "nscale": 0.3, "rough_mul": 0.6, "spec": 0.45}, "th.skin": {"lib": "leather.buckskin", "tile": 0.6, "sat": 0.0, "norm": true, "tint": "a8906a", "macro_k": 0.7, "nscale": 0.6, "spec": 0.25},
	"th.slab": {"lib": "stone.basalt.polished", "tile": 1.4, "sat": 0.0, "norm": true, "tint": "4d4a46", "macro_k": 0.6, "nscale": 0.6, "rough_add": 0.35, "spec": 0.25}, "th.sheet": {"lib": "cloth.cotton.coarse", "tile": 0.9, "sat": 0.0, "norm": true, "tint": "b7b1a3", "macro_k": 0.25, "nscale": 0.5, "rough_add": 0.1, "spec": 0.12, "both": true},
	"ivo": {"lib": "bone.ivory", "tile": 1.6, "sat": 0.2, "norm": true, "calm": 0.8, "tint": "cfc6b2", "macro_k": 0.3, "nscale": 0.10, "rough_mul": 0.5, "spec": 0.5}, "ivo.t": {"lib": "bone.ivory", "tile": 1.3, "sat": 0.8, "norm": true, "tint": "b9a177", "macro_k": 0.8, "nscale": 0.4, "rough_mul": 0.65, "spec": 0.45},
	"horn.k": {"lib": "bone.horn", "tile": 0.7, "sat": 0.45, "norm": true, "tint": "2f241b", "macro_k": 0.5, "nscale": 0.5, "rough_mul": 0.7, "spec": 0.45}, "horn.w": {"lib": "bone.horn", "tile": 0.8, "sat": 0.35, "norm": true, "tint": "bfae8a", "macro_k": 0.5, "nscale": 0.35, "rough_mul": 0.6, "spec": 0.45},
	"fur.y": {"lib": "fur.yak", "tile": 0.62, "sat": 0.0, "norm": true, "tint": "211a15", "macro_k": 0.5, "nscale": 1.5, "rough_add": 0.1, "spec": 0.25, "both": true}, "fur.w": {"lib": "wool.fleece.soft", "tile": 0.46, "sat": 0.45, "norm": true, "tint": "bdb096", "macro_k": 0.4, "nscale": 1.4, "rough_add": 0.1, "spec": 0.12, "both": true},
	"elm": {"lib": "wood.timber", "tile": 1.2, "sat": 0.5, "norm": true, "tint": "6a4e39", "macro_k": 0.45, "nscale": 0.4, "rough_mul": 0.75, "spec": 0.35}, "bamb.o": {"lib": "wood.mahogany", "tile": 0.9, "sat": 0.0, "norm": true, "tint": "a08a4c", "macro_k": 0.7, "nscale": 0.2, "rough_mul": 0.8, "spec": 0.42}, "turk": {"lib": "stone.basalt.polished", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "2a8a86", "macro_k": 0.8, "nscale": 0.3, "rough_mul": 0.7, "spec": 0.45},
	"quill.g": {"cs": "cd_quill", "hue": "0f6a3e", "turn": "0b4f74", "shaft": "231d13", "long_": 25.0, "loose": 0.7, "gloss": 0.95, "gi": Color(0.02, 0.12, 0.08)}, "quill.b": {"cs": "cd_quill", "hue": "0f4c74", "turn": "2a2a86", "shaft": "1c1a20", "long_": 13.0, "gloss": 0.95, "gi": Color(0.02, 0.10, 0.14)}, "quill.r": {"cs": "cd_quill", "hue": "5c1712", "turn": "6e2f1c", "shaft": "2c1410", "long_": 8.0, "loose": 0.75, "gloss": 0.4, "gi": Color(0.08, 0.02, 0.01)}, "quill.k": {"cs": "cd_quill", "hue": "17130f", "turn": "1a2630", "end_": "cfc6b4", "shaft": "8a7a60", "bars": 3.0, "tip": 0.10, "long_": 13.0, "loose": 0.3, "gloss": 0.4, "gi": Color(0.10, 0.09, 0.08)},
	"eye.br": {"lib": "stone.basalt.polished", "tile": 0.6, "sat": 0.0, "norm": true, "tint": "1c110a", "macro_k": 0.0, "nscale": 0.0, "rough_mul": 0.1, "rough_min": 0.04, "spec": 0.5},
	"hair.br": {"lib": "fibre.rope.twist", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "4a3a2a", "macro_k": 0.2, "nscale": 0.5, "rough_mul": 0.75, "spec": 0.3},
	"glyp.d": {"lib": "shell.glyptodont", "tile": 0.95, "macro_k": 0.4, "nscale": 1.2, "spec": 0.3, "sat": 0.8, "tint": "9c8468", "gain": 0.72},
	"hide": {"lib": "hide.pachyderm", "tile": 0.9, "sat": 0.4, "norm": true, "tint": "8a7360", "macro_k": 0.4, "nscale": 1.0, "spec": 0.25},
	"soap": {"lib": "wax.tallow", "tile": 0.7, "macro_k": 0.5, "nscale": 0.4, "spec": 0.4, "tint": "efe2b4"}, "soap.g": {"lib": "wax.tallow", "tile": 0.7, "sat": 0.0, "norm": true, "tint": "8d9a5a", "macro_k": 0.5, "nscale": 0.4, "spec": 0.4},
	"lath": {"lib": "wood.bamboo_wall", "tile": 0.8, "macro_k": 0.2, "nscale": 0.6, "spec": 0.3, "tint": "f2dcae"}, "reedm": {"lib": "fibre.reedmat", "tile": 1.2, "macro_k": 0.3, "nscale": 0.9, "spec": 0.15, "tint": "efdcb0"},
	"bamb": {"lib": "bark.bamboo.jade", "tile": 0.8, "macro_k": 0.2, "nscale": 0.6, "spec": 0.4}, "ashe": {"lib": "ash.hearth", "tile": 1.1, "macro_k": 0.4, "nscale": 0.9, "spec": 0.1}, "husk": {"lib": "organic.husk.dry", "tile": 0.4, "sat": 0.2, "norm": true, "tint": "d9c08a", "macro_k": 0.2, "nscale": 0.8, "spec": 0.15, "both": true},
	"rutt": {"lib": "ground.road.ruts", "tile": 3.0, "macro_k": 0.4, "nscale": 0.9, "spec": 0.15}, "hay": {"lib": "straw.bedding", "tile": 1.1, "macro_k": 0.6, "nscale": 1.2, "spec": 0.12, "tint": "dfc384", "gain": 1.08}, "meado": {"lib": "ground.moss001", "tile": 2.2, "macro_k": 0.6, "nscale": 0.8, "spec": 0.1, "tint": "a9b060"},
	# (the undressing hall's linen: as it comes from the loom, and dipped in the vat once, twice ... eleven times)
	"tow.d0": {"cs": "cd_towel", "pat": 0, "white": Vector3(0.6000, 0.5600, 0.4750), "dye": Vector3(0.0550, 0.0800, 0.1500), "cast": false, "gi": Color(0.612, 0.571, 0.484)},
	"tow.d1": {"cs": "cd_towel", "pat": 2, "white": Vector3(0.4658, 0.4811, 0.4470), "dye": Vector3(0.0550, 0.0800, 0.1500), "cast": false, "gi": Color(0.475, 0.491, 0.456)},
	"tow.d2": {"cs": "cd_towel", "pat": 1, "white": Vector3(0.3353, 0.3950, 0.4131), "dye": Vector3(0.0550, 0.0800, 0.1500), "cast": false, "gi": Color(0.342, 0.403, 0.421)},
	"tow.d3": {"cs": "cd_towel", "pat": 3, "white": Vector3(0.2329, 0.3174, 0.3785), "dye": Vector3(0.0629, 0.0857, 0.1022), "cast": false, "gi": Color(0.238, 0.324, 0.386)},
	"tow.d4": {"cs": "cd_towel", "pat": 1, "white": Vector3(0.1576, 0.2511, 0.3446), "dye": Vector3(0.0426, 0.0678, 0.0931), "cast": false, "gi": Color(0.161, 0.256, 0.352)},
	"tow.d5": {"cs": "cd_towel", "pat": 0, "white": Vector3(0.1046, 0.1963, 0.3123), "dye": Vector3(0.0282, 0.0530, 0.0843), "cast": false, "gi": Color(0.107, 0.200, 0.319)},
	"tow.d6": {"cs": "cd_towel", "pat": 2, "white": Vector3(0.0682, 0.1519, 0.2819), "dye": Vector3(0.0184, 0.0410, 0.0761), "cast": false, "gi": Color(0.070, 0.155, 0.288)},
	"tow.d7": {"cs": "cd_towel", "pat": 3, "white": Vector3(0.0439, 0.1165, 0.2535), "dye": Vector3(0.0118, 0.0315, 0.0685), "cast": false, "gi": Color(0.045, 0.119, 0.259)},
	"tow.d8": {"cs": "cd_towel", "pat": 1, "white": Vector3(0.0278, 0.0887, 0.2273), "dye": Vector3(0.1091, 0.3039, 0.6000), "cast": false, "gi": Color(0.028, 0.090, 0.232)},
	"tow.d9": {"cs": "cd_towel", "pat": 0, "white": Vector3(0.0175, 0.0671, 0.2033), "dye": Vector3(0.0759, 0.2346, 0.6000), "cast": false, "gi": Color(0.018, 0.068, 0.207)},
	"tow.d10": {"cs": "cd_towel", "pat": 1, "white": Vector3(0.0108, 0.0504, 0.1813), "dye": Vector3(0.0547, 0.1812, 0.6000), "cast": false, "gi": Color(0.011, 0.051, 0.185)},
	"tow.d11": {"cs": "cd_towel", "pat": 2, "white": Vector3(0.0067, 0.0376, 0.1613), "dye": Vector3(0.0413, 0.1404, 0.5362), "cast": false, "gi": Color(0.007, 0.038, 0.165)},
	"tow.sf": {"cs": "cd_towel", "pat": 5, "white": Vector3(0.640, 0.330, 0.040), "dye": Vector3(0.300, 0.030, 0.018), "cast": false, "gi": Color(0.60, 0.32, 0.06)}, "tow.in": {"cs": "cd_towel", "pat": 6, "white": Vector3(0.030, 0.085, 0.330), "dye": Vector3(0.520, 0.500, 0.440), "cast": false, "gi": Color(0.05, 0.11, 0.34)},
	"tow.ma": {"cs": "cd_towel", "pat": 6, "white": Vector3(0.400, 0.036, 0.022), "dye": Vector3(0.560, 0.330, 0.060), "cast": false, "gi": Color(0.38, 0.06, 0.03)}, "tow.tq": {"cs": "cd_towel", "pat": 5, "white": Vector3(0.022, 0.310, 0.330), "dye": Vector3(0.560, 0.540, 0.470), "cast": false, "gi": Color(0.04, 0.30, 0.32)},      # (... and those that the women of the baths have dyed: one goes home in them)
	"tow.0": {"cs": "cd_towel", "pat": 0, "cast": false, "gi": Color(0.58, 0.54, 0.46)}, "tow.1": {"cs": "cd_towel", "pat": 1, "white": Vector3(0.505, 0.480, 0.415), "cast": false, "gi": Color(0.50, 0.47, 0.41)},      # (linen, never dyed: the bath's)
	"tow.2": {"cs": "cd_towel", "pat": 2, "white": Vector3(0.665, 0.620, 0.525), "cast": false, "gi": Color(0.62, 0.58, 0.49)}, "tow.3": {"cs": "cd_towel", "pat": 3, "white": Vector3(0.560, 0.530, 0.455), "cast": false, "gi": Color(0.55, 0.52, 0.45)}, "tow.4": {"cs": "cd_towel", "pat": 4, "white": Vector3(0.600, 0.555, 0.470), "cast": false, "gi": Color(0.58, 0.54, 0.46)},
	"pearl": {"cs": "cd_pearl", "gi": Color(0.80, 0.72, 0.66)},
	# the Envoys' House: the Republic's iron (plain, in riveted squares, bright, painted red), a beetle's back, a lizard's, the God's one eye, Voth's window, the pool made warm for a foe
	"fe": {"lib": "metal.iron.pitted", "tile": 1.3, "metal": 0.62, "macro_k": 0.4, "nscale": 0.5, "gi": Color(0.07, 0.07, 0.075)},
	# the guard's: bright steel, blued steel, and the leaf their night watch sleeps under
	"steel": {"lib": "metal.steel.brushed", "tile": 0.7, "metal": 1.0, "sat": 0.25, "tint": "eef2f6", "gain": 1.45, "rough_mul": 0.55, "rough_add": 0.10, "nscale": 0.12, "macro_k": 0.15, "calm": 0.5, "gi": Color(0.36, 0.37, 0.39)},
	"blade": {"lib": "metal.steel.brushed", "tile": 0.35, "metal": 0.42, "sat": 0.2, "tint": "a9adb0", "gain": 1.0, "rough_mul": 0.45, "rough_add": 0.26, "nscale": 0.10, "macro_k": 0.25, "gi": Color(0.36, 0.37, 0.39)},      # ground a thousand times on a stone: it has a grey of its own also where there is only a black vault to mirror
	"ladle": {"lib": "metal.pewter", "tile": 0.5, "metal": 0.45, "sat": 0.1, "tint": "a5a49c", "gain": 1.0, "nscale": 0.3, "rough_mul": 0.6, "rough_add": 0.22, "macro_k": 0.3, "gi": Color(0.30, 0.30, 0.29)},
	"blued": {"lib": "metal.steel.brushed", "tile": 0.7, "metal": 1.0, "sat": 0.25, "tint": "3b57b4", "gain": 1.2, "rough_mul": 0.55, "rough_add": 0.10, "nscale": 0.12, "macro_k": 0.15, "calm": 0.5, "gi": Color(0.05, 0.08, 0.18)},
	"lily": {"s": "sn_glow", "lib": "cloth.silk", "glow": Vector3(0.16, 0.62, 0.18), "energy": 0.62, "tile": 1.6, "lit": 1.0, "eve": 0.62},
	"fe.w": {"lib": "metal.iron", "tile": 2.0, "metal": 0.55, "macro_k": 0.4, "nscale": 0.9, "sat": 0.35, "gi": Color(0.10, 0.09, 0.085)},
	"fe.b": {"lib": "metal.steel.hammered", "tile": 0.9, "metal": 0.88, "macro_k": 0.3, "nscale": 0.35, "rough_mul": 0.75, "both": true, "gi": Color(0.20, 0.20, 0.21)},
	"fe.r": {"lib": "metal.steel.hammered", "tile": 1.2, "sat": 0.0, "norm": true, "tint": "a5161a", "metal": 0.25, "macro_k": 0.4, "nscale": 0.4, "both": true, "gi": Color(0.35, 0.02, 0.02)},
	"elyt": {"cs": "cd_elyt", "gi": Color(0.10, 0.03, 0.18)},
	"scal": {"lib": "skin.reptile.scales", "tile": 1.1, "sat": 0.0, "norm": true, "tint": "2c8a63", "macro_k": 0.5, "nscale": 1.1, "rough_mul": 0.7, "spec": 0.5, "gi": Color(0.04, 0.22, 0.13)},
	"rosso": {"lib": "stone.basalt.polished", "tile": 1.7, "sat": 0.0, "norm": true, "tint": "6a302c", "macro_k": 0.45, "nscale": 0.14, "rough_mul": 0.45, "rough_min": 0.13, "spec": 0.5},      # the red stone of the south, polished
	"rosso.p": {"lib": "stone.basalt.polished", "tile": 1.7, "sat": 0.0, "norm": true, "tint": "6a302c", "macro_k": 0.45, "nscale": 0.14, "rough_mul": 0.70, "rough_min": 0.36, "spec": 0.4},      # ... rubbed and not polished: the shafts (else every corner of one is a strip of white light)
	"andf": {"lib": "stone.carved.glyph.sandstone", "tile": 2.1, "sat": 0.0, "norm": true, "tint": "5e3a2c", "macro_k": 0.3, "nscale": 1.5, "rough_mul": 0.9, "spec": 0.35}, "andf.r": {"lib": "stone.carved.glyph.sandstone", "tile": 1.05, "sat": 0.0, "norm": true, "tint": "7a352c", "macro_k": 0.3, "nscale": 1.4, "rough_mul": 0.8, "spec": 0.4},      # cut work of the high plain
	"jet": {"lib": "stone.basalt.polished", "tile": 0.9, "sat": 0.0, "norm": true, "tint": "1c1817", "nscale": 0.05, "rough_mul": 0.38, "rough_min": 0.09, "spec": 0.6},      # black ware, black lacquer: whatever is black and shines
	"obs.m": {"lib": "stone.obsidian", "tile": 3.4, "tint": "ffffff", "gain": 0.55, "calm": 0.4, "nscale": 0.0, "rough_mul": 0.10, "rough_min": 0.03, "spec": 0.30},      # a mirror of it
	"gl.honey": {"cs": "cd_glass", "lib": "stone.alabaster", "size": Vector2(1.6, 1.6), "metres": true, "tint": "f2b765", "deep": 1.7},      # alabaster that has yellowed
	"void": {"cs": "cd_void", "cast": false, "gi": Color(0.002, 0.002, 0.002)},
	"gsun.s": {"lib": "metal.gold", "tile": 1.3, "metal": 0.72, "sat": 1.0, "tint": "ffe0ac", "gain": 1.05, "rough_mul": 0.8, "rough_add": 0.18, "nscale": 0.30, "macro_k": 0.35, "gi": Color(0.42, 0.27, 0.08)},      # (the same laid smooth, over wood)
	"gsun": {"lib": "metal.gold", "tile": 1.9, "metal": 0.62, "sat": 1.1, "tint": "ffe2b0", "gain": 1.15, "rough_mul": 0.8, "rough_add": 0.24, "nscale": 1.2, "macro_k": 0.35, "gi": Color(0.45, 0.28, 0.08)},      # a sun of it: metal, and one sees the hammer
	"obs.k": {"lib": "stone.obsidian", "tile": 5.2, "tint": "8d8f98", "gain": 0.22, "calm": 0.85, "nscale": 0.0, "rough_mul": 0.08, "rough_min": 0.035, "spec": 0.42},      # the same glass, ground flat: a black in which one sees the room
	"lacq.k": {"cs": "cd_wall", "lib": "wood.lacquer", "tile": 1.8, "norm": true, "tint": "0c0a0d", "nscale": 0.12, "flake": 0.06, "cloud": 0.35, "brush": 0.5, "below": Vector3(0.050, 0.024, 0.014), "rough_mul": 0.5, "rough_add": 0.05, "rough_min": 0.16, "spec": 0.5},      # black lacquer that somebody looks after
	"br.voth": {"lib": "patterns/voth/damask-purple-gold", "tile": 0.80, "tint": "b2b0ff", "gain": 1.25, "macro_k": 0.1, "nscale": 0.3, "rough_add": 0.05, "spec": 0.35, "both": true},      # the same, and it stays violet by lamplight
	"goldm": {"lib": "metal.gold.sheet.beaten", "tile": 1.2, "metal": 0.30, "sat": 0.62, "tint": "fff3c8", "gain": 1.45, "rough_mul": 0.7, "rough_add": 0.34, "nscale": 0.8, "macro_k": 0.3, "gi": Color(0.55, 0.36, 0.12)},      # leaf laid on plaster and never burnished: it does not mirror a lamp, it takes its light
	"goldn": {"lib": "metal.gold.sheet.beaten", "tile": 0.62, "metal": 0.55, "sat": 0.72, "tint": "d8b878", "gain": 0.80, "calm": 0.35, "rough_mul": 0.7, "rough_add": 0.26, "nscale": 0.7, "macro_k": 0.6, "gi": Color(0.26, 0.18, 0.07)},      # leaf in the back of a niche, out of doors
	"goldw": {"lib": "metal.gold.sheet.beaten", "tile": 1.2, "metal": 0.0, "sat": 0.06, "norm": true, "tint": "27261f", "rough_mul": 0.8, "rough_add": 0.30, "nscale": 0.5, "macro_k": 0.5, "gi": Color(0.020, 0.019, 0.014)},      # leaf over a hot pool, all but black: only what the water throws up shows that it is gold
	"goldk": {"lib": "metal.gold.sheet.beaten", "tile": 1.2, "metal": 0.35, "sat": 0.55, "tint": "a98a55", "gain": 0.42, "rough_mul": 0.7, "rough_add": 0.30, "nscale": 0.9, "macro_k": 0.5, "gi": Color(0.10, 0.07, 0.035)},      # leaf that has hung over a kettle for a hundred years
	"lime": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.10, "cloud": 0.16, "brush": 0.30, "tint": "ece2cf", "spec": 0.25},      # whitewash put on last spring
	"sootw": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.50, "flake": 0.12, "cloud": 0.20, "brush": 0.34, "tint": "e2d6be", "spec": 0.32, "smoke": Vector3(3.2, 10.0, 1.0), "gi": Color(0.26, 0.21, 0.16)},      # (the temple's well: white, and black from the top down)
	"lay": {"cs": "cd_lay", "lib": "stone.basalt.polished", "tile": 2.1, "gi": Color(0.05, 0.04, 0.025)},
	"pt.wh": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.10, "cloud": 0.16, "brush": 0.30, "tint": "e6dcc8", "spec": 0.25},      # (white paint is lime too, a year older)
	"wa.table": {"cs": "cd_still", "fall": Vector3(0.0, 0.0, 0.0), "seen": 0.50, "deep": Vector3(0.0010, 0.0014, 0.0016), "cast": false, "gi": Color(0.004, 0.005, 0.005)},
	"wa.foe": {"cs": "cd_water", "lib": "roof.tile.celadon", "bed_size": Vector2(2.0, 2.0), "bed_tint": Vector3(0.75, 1.0, 0.85), "body": Vector3(0.006, 0.075, 0.055), "see": 0.62, "rip": 0.010, "scale": 0.8, "caustic": 0.35, "cast": false, "gi": Color(0.03, 0.12, 0.09)},
	# the Treasury: coin by the heap (gold, silver, and the false ones nailed up flat), one coin at any size, an earlier Sultan's paper money, metal as it runs
	"hoard": {"cs": "cd_hoard", "gi": Color(0.80, 0.54, 0.20)}, "hoard.s": {"cs": "cd_hoard", "tint": "d9d8d0", "other": "ffd98a", "some": 0.06, "gi": Color(0.6, 0.6, 0.58)},
	"hoard.f": {"cs": "cd_hoard", "size": 0.052, "tint": "b56a3c", "other": "b9b4a4", "some": 0.42, "tip": 0.10, "gi": Color(0.42, 0.28, 0.18)},
	"coin.w": {"cs": "cd_coin", "what": 0, "line": Vector4(0.0, 0.0, 0.2415, 0.05), "gi": Color(0.80, 0.54, 0.20)}, "coin.e": {"cs": "cd_coin", "what": 2, "line": Vector4(0.0, 0.05, 0.2545, 0.05), "gi": Color(0.80, 0.54, 0.20)},
	"coin.d": {"cs": "cd_coin", "what": 1, "line": Vector4(0.0, 0.0, 0.2415, 0.05), "gi": Color(0.80, 0.54, 0.20)}, "coin.m": {"cs": "cd_coin", "what": 3, "gi": Color(0.80, 0.54, 0.20)},
	"coin.s": {"cs": "cd_coin", "what": 0, "line": Vector4(0.0, 0.0, 0.2415, 0.05), "tint": "8d9a90", "metal": 0.0, "rough": 0.55, "worn": 0.75, "gi": Color(0.26, 0.30, 0.27)}, "coin.sm": {"cs": "cd_coin", "what": 3, "mill": 9.0, "tint": "8d9a90", "metal": 0.0, "rough": 0.6, "gi": Color(0.26, 0.30, 0.27)},
	"pi.thrown": {"cs": "cd_pic", "art": "pi_thrown", "size": Vector2(10.0, 5.0), "metres": true, "tess": 0.0, "age": 0.05, "rough": 0.93, "gi": Color(0.47, 0.52, 0.62)},      # the laundry's walls: washing blue, by the bucket
	"pi.money": {"cs": "cd_pic", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "tess": 0.0, "age": 0.12, "rough": 0.86, "sat": 0.96, "gi": Color(0.34, 0.25, 0.17)},      # an earlier Sultan's paper money, pasted up
	# (the four issues by themselves, each on the paper it is on in "notes")
	"pi.money.0": {"cs": "cd_pic", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "tess": 0.0, "age": 0.12, "rough": 0.86, "sat": 1.0, "tint": Vector3(0.95, 1.0, 1.08), "gi": Color(0.24, 0.32, 0.40)},
	"pi.money.1": {"cs": "cd_pic", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "tess": 0.0, "age": 0.12, "rough": 0.86, "sat": 1.0, "tint": Vector3(1.0, 0.90, 0.90), "gi": Color(0.33, 0.085, 0.055)},
	"pi.money.2": {"cs": "cd_pic", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "tess": 0.0, "age": 0.12, "rough": 0.86, "sat": 1.0, "tint": Vector3(1.0, 0.95, 1.06), "gi": Color(0.27, 0.18, 0.33)},
	"pi.money.3": {"cs": "cd_pic", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "tess": 0.0, "age": 0.12, "rough": 0.86, "sat": 1.0, "tint": Vector3(1.04, 1.0, 1.04), "gi": Color(0.56, 0.28, 0.25)},
	"notes": {"cs": "cd_notes", "art": "pi_notes", "gi": Color(0.32, 0.17, 0.22)},      # all of them over one another, as they came out: from blue at the floor to pink overhead
	"gl.notes": {"cs": "cd_glass", "art": "gl_notes", "size": Vector2(1.2, 1.8), "metres": true, "deep": 1.0, "lead": 0.0, "share": 1.9, "lamp": Vector3(0.05, 0.035, 0.022), "gi": Color(0.42, 0.24, 0.20)},      # ... and over a window, with the day behind them
	"pi.money.d": {"cs": "cd_pic", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "tess": 0.0, "age": 0.40, "rough": 0.9, "sat": 0.9, "tint": Vector3(0.70, 0.65, 0.57), "gi": Color(0.22, 0.16, 0.10)},      # ... on the ceiling, where the lamp has been at it
	"gl.money": {"cs": "cd_glass", "art": "pi_notes", "size": Vector2(1.2, 1.2), "metres": true, "deep": 1.25, "lead": 0.0, "share": 0.22, "lamp": Vector3(1.25, 0.92, 0.58), "gi": Color(0.30, 0.24, 0.16)},      # ... round a lamp
	"mill": {"lib": "stone.chiselled", "tile": 1.3, "sat": 0.15, "norm": true, "tint": "7d7a72", "macro_k": 0.3, "nscale": 1.0, "spec": 0.2},      # a millstone, a crucible: grey, and every blow of the chisel still to be seen
	"flag.q": {"lib": "stone.flag.basalt", "tile": 2.7, "sat": 0.20, "norm": true, "tint": "7f786b", "macro_k": 0.60, "nscale": 0.85, "rough_mul": 0.92, "rough_add": 0.04, "spec": 0.28},      # flags flour has been trodden into
	"arga": {"lib": "paving.shell.terrazzo", "tile": 1.35, "sat": 0.45, "norm": true, "tint": "93836a", "macro_k": 0.45, "nscale": 0.5, "rough_mul": 0.9, "rough_add": 0.06, "spec": 0.34},      # pebbles and clay, beaten for a week by singing people, and oiled
	"flag.d": {"lib": "stone.flag.basalt", "tile": 3.4, "sat": 0.15, "norm": true, "tint": "3b3833", "macro_k": 0.6, "nscale": 0.5, "rough_mul": 0.9, "rough_add": 0.05, "spec": 0.3},      # flags soot has been trodden into
	"mint.s": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.26, "below": "5b5347", "cloud": 0.30, "brush": 0.15, "pour": 0.04, "tint": "1f6468", "spec": 0.22, "smoke": Vector3(4.7, 6.3, 0.72), "gi": Color(0.05, 0.13, 0.14)},      # lime over a fire: sea green, for gold to be seen against
	"oak": {"lib": "wood.timber", "tile": 1.3, "norm": true, "tint": "6b6052", "sat": 0.30, "macro_k": 0.5, "nscale": 0.45, "rough_add": 0.05, "spec": 0.25},      # old oak nobody has ever oiled: grey, with a little brown left in it
	# the joiner's shop (cd_joiner.gd): split cane, rush twisted while it is wet, elm that has been scrubbed for a hundred years
	"cane": {"lib": "wood.timber", "tile": 0.5, "sat": 0.45, "norm": true, "tint": "85693f", "macro_k": 0.45, "nscale": 0.3, "rough_mul": 0.72, "spec": 0.40},
	"rush": {"lib": "fibre.rope.twist", "tile": 0.13, "tint": "857a4e", "sat": 0.40, "norm": true, "macro_k": 0.45, "nscale": 1.1, "spec": 0.16},
	"elm.g": {"lib": "wood.timber", "tile": 1.2, "sat": 0.32, "norm": true, "tint": "5a4b3d", "macro_k": 0.55, "nscale": 0.45, "rough_mul": 0.9, "spec": 0.26},
	"oak.d": {"lib": "wood.timber", "tile": 0.7, "norm": true, "tint": "40372c", "sat": 0.25, "macro_k": 0.4, "nscale": 0.35, "spec": 0.25},
	"wght": {"lib": "metal.bronze.cast", "tile": 0.8, "norm": true, "sat": 0.35, "tint": "5a4833", "metal": 0.85, "rough_mul": 0.6, "rough_add": 0.10, "nscale": 0.20, "macro_k": 0.7, "spec": 0.5, "gi": Color(0.085, 0.060, 0.036)},      # bronze a great many hands have been at
	"bar": {"lib": "metal.bronze.cast", "tile": 0.55, "norm": true, "sat": 0.35, "tint": "bd934c", "metal": 0.62, "rough_mul": 0.55, "rough_add": 0.12, "nscale": 0.12, "macro_k": 0.3, "spec": 0.6, "gi": Color(0.36, 0.23, 0.08)},      # gold as it comes from the mould
	"bar.f": {"lib": "metal.bronze.cast", "tile": 0.55, "norm": true, "sat": 0.35, "tint": "9c7437", "metal": 0.45, "rough_mul": 0.6, "rough_add": 0.20, "nscale": 0.12, "macro_k": 0.5, "spec": 0.5, "gi": Color(0.26, 0.16, 0.05)},      # ... and as it is painted
	# the Chancellery of Seals
	"rb.cr": {"cs": "cd_hung", "kind": 0, "tint": "c4201a", "through": 0.8}, "rb.sc": {"cs": "cd_hung", "kind": 0, "tint": "ab1738", "through": 0.8}, "rb.ma": {"cs": "cd_hung", "kind": 0, "tint": "84155c", "through": 0.8}, "rb.ro": {"cs": "cd_hung", "kind": 0, "tint": "501f74", "through": 0.8}, "rb.ol": {"cs": "cd_hung", "kind": 0, "tint": "26184a", "through": 0.8},
	"rb.sf": {"cs": "cd_hung", "kind": 0, "tint": "b9741a", "vary": 0.0, "through": 0.45},      # the History Monks' ribbon, that comes down to the floor
	"rb.bl": {"cs": "cd_hung", "kind": 0, "tint": "1560a8", "vary": 0.0, "through": 0.8}, "rb.wax": {"cs": "cd_hung", "kind": 1, "tint": "8a1d16", "rough": 0.46, "through": 0.15}, "rb.dk": {"cs": "cd_hung", "kind": 1, "tint": "2c1110", "rough": 0.52, "through": 0.1},
	"rb.wh": {"cs": "cd_hung", "kind": 1, "tint": "a89c84", "rough": 0.5}, "rb.gi": {"cs": "cd_hung", "kind": 1, "tint": "1d1714", "rough": 0.5, "through": 0.05}, "rb.le": {"cs": "cd_hung", "kind": 2, "tint": "c9bb9c", "rough": 0.7, "vary": 0.12},
	"wax.w": {"cs": "cd_wall", "lib": "plaster.limewash.red", "tile": 2.6, "norm": true, "nscale": 0.55, "flake": 0.14, "below": "6f6656", "cloud": 0.30, "brush": 0.38, "pour": 0.05, "tint": "2f7a7e", "spec": 0.25, "smoke": Vector3(2.9, 5.2, 0.85), "gi": Color(0.06, 0.18, 0.18)},      # a workroom's lime: a green blue on which nobody loses a red thing, and smoked under the ceiling
	"wax": {"lib": "plaster.ochre", "tile": 1.4, "norm": true, "tint": "471613", "sat": 0.12, "nscale": 0.30, "rough_mul": 0.45, "rough_add": 0.18, "spec": 0.5, "macro_k": 1.0, "calm": 0.3}, "wax.d": {"lib": "plaster.ochre", "tile": 1.4, "norm": true, "tint": "28100e", "sat": 0.12, "nscale": 0.30, "rough_mul": 0.5, "rough_add": 0.24, "spec": 0.45, "macro_k": 1.0},      # sealing wax, new and old
	"calf": {"cs": "cd_hide", "art": "gl_hide", "share": 1.0, "gi": Color(0.62, 0.50, 0.34)}, "calf.n": {"cs": "cd_hide", "art": "gl_hide", "share": 1.0, "through": 0.10, "gi": Color(0.34, 0.28, 0.19)},      # a calf's skin, stretched before the light; and one that stands elsewhere
	"calf.d": {"lib": "plaster.ochre", "tile": 0.5, "norm": true, "tint": "8c7650", "sat": 0.2, "nscale": 0.3, "spec": 0.25},
	"cont.w": {"cs": "cd_contour", "lib": "plaster.limewash.red", "tile": 2.6, "tint": "cbc4b2", "cloud": 0.22, "brush": 0.35, "nscale": 0.5, "every": 0.030, "fifth": 3.0, "wide": 0.0065, "dark": 0.90, "washes": 0.94,
		"wash": ["1b4a72", "2f7d9c", "6fb3a8", "3f8a55", "93a63c", "dba53a", "c9702c", "93402a", "5b3350", "cbc4b2"], "gi": Color(0.42, 0.33, 0.17)},      # the survey: lamp-black on lime, and tinted from the bottom of the sea to the snow
	"cont.f": {"cs": "cd_contour", "lib": "stone.basalt.polished", "tile": 2.2, "tint": "34383b", "cloud": 0.3, "brush": 0.5, "nscale": 0.12, "metal": 1.0, "ink": "a8854e", "every": 0.036, "wide": 0.0070, "dark": 1.0, "rough": 0.42, "spec": 0.5, "gi": Color(0.045, 0.05, 0.055)},      # ... brass in slate
	"cont.p": {"cs": "cd_contour", "lib": "paper.parchment", "tile": 0.9, "tint": "c2b596", "cloud": 0.3, "brush": 0.6, "nscale": 0.3, "every": 0.05, "wide": 0.0007, "grain": 3.4, "gone": 0.72, "dark": 0.80, "gi": Color(0.44, 0.39, 0.28)},      # ... ink on a sheet
	"pack.o": {"cs": "cd_layers", "lib": "paper.parchment", "tile": 0.5, "tint": "93866c", "other": "695f4c", "board": 0.0035, "rough": 0.9, "gi": Color(0.25, 0.22, 0.16)},      # (... older: ledgers nobody has opened)
	"pack.0": {"cs": "cd_layers", "lib": "paper.parchment", "tile": 0.5, "tint": "7a7b76", "other": "34485f", "board": 0.0024, "rough": 0.90, "gi": Color(0.17, 0.18, 0.18)},      # a pack of an earlier Sultan's notes from the side: the ink of their edges
	"pack.1": {"cs": "cd_layers", "lib": "paper.parchment", "tile": 0.5, "tint": "827656", "other": "4d5236", "board": 0.0024, "rough": 0.90, "gi": Color(0.20, 0.17, 0.10)},      # ...
	"pack.2": {"cs": "cd_layers", "lib": "paper.parchment", "tile": 0.5, "tint": "727a66", "other": "345a50", "board": 0.0024, "rough": 0.90, "gi": Color(0.15, 0.18, 0.13)},      # ...
	"pack.3": {"cs": "cd_layers", "lib": "paper.parchment", "tile": 0.5, "tint": "8a7265", "other": "77363f", "board": 0.0024, "rough": 0.90, "gi": Color(0.22, 0.15, 0.12)},      # ...
	"pack": {"cs": "cd_layers", "lib": "paper.parchment", "tile": 0.5, "tint": "aea48c", "other": "8d8370", "board": 0.0035, "rough": 0.85, "gi": Color(0.36, 0.33, 0.25)},      # paper, seen from the side
	"layers": {"cs": "cd_layers", "lib": "wood.timber", "tile": 0.8, "tint": "a2947b", "other": "4a3c2e", "stain": 0.60, "low": 0.95, "snow": 1.47, "wash": ["3b8a74", "5a9450", "a3ab45", "d8ab48", "c67433", "8a452c"], "gi": Color(0.27, 0.24, 0.12)},      # the valley, in boards
	"g.melt": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.50, 0.10), "energy": 5.0, "tile": 0.3, "flick": 0.4, "lit": 1.0}, "g.cool": {"s": "sn_glow", "lib": "metal.gold", "glow": Vector3(1.0, 0.24, 0.03), "energy": 1.1, "tile": 0.4, "lit": 1.0},
	# the Vizier's house: ink on lime, and one colour
	"dues": {"cs": "cd_dues", "lib": "plaster.limewash.red", "tile": 2.6, "tint": "cbc4b2", "room": Vector4(-20.0, -6.0, -2.0, 18.0), "begin": -12.9, "foot": 1.14, "year": 0.3119, "years": 194.0, "bare": 2.0,
		"pay": ["c98a1a", "3a2331", "9a2415", "ddd3bb", "1b6a4b", "173a88", "2b9a93", "bd5f34"], "sky_lo": "7fa9b4", "sky_hi": "2a4a86", "gi": Color(0.20, 0.22, 0.24)},      # the painted accounts of the counting hall: grain, iron, silk, salt, copper, indigo, opal, tea
	"two": {"cs": "cd_two", "art": "sh_orchard", "lib": "plaster.limewash.red", "tile": 2.6, "tint": "2f62cf", "shade": Vector3(0.36, 0.27, 0.52), "gi": Color(0.04, 0.12, 0.50)},      # the court of one tree: two in the afternoon, painted
	"two.o": {"cs": "cd_two", "art": "sh_orchard", "lib": "plaster.limewash.red", "tile": 2.6, "tint": "2f62cf", "shade": Vector3(0.36, 0.27, 0.52), "at": Vector3(118, 1, 195), "gi": Color(0.04, 0.12, 0.50)},      # (... in the citadel's own axes)
	"two.f": {"lib": "rock.marble.white", "tile": 2.4, "sat": 0.35, "norm": true, "tint": "cf9a55", "nscale": 0.12, "rough_mul": 0.9, "rough_add": 0.12, "spec": 0.3, "macro_k": 0.5},      # (the patch of sun on its pavement: pale stone ...
	"two.s": {"lib": "rock.marble.white", "tile": 2.4, "sat": 0.20, "norm": true, "tint": "70506a", "nscale": 0.12, "rough_mul": 0.9, "rough_add": 0.12, "spec": 0.3, "macro_k": 0.5},      # ... and the same in the shade: another stone)
	"li.ink": {"cs": "cd_water", "lib": "stone.marble.black", "body": Vector3(0.150, 0.0075, 0.0070), "see": 0.0, "flow": Vector2(0.0, 0.2), "rip": 0.012, "scale": 2.6, "rough": 0.05, "cast": false, "gi": Color(0.10, 0.006, 0.006)},      # red ink, a trough full
	"gl.dim": {"cs": "cd_glass", "lib": "glass.frosted", "size": Vector2(1.2, 1.2), "metres": true, "tint": Vector3(0.150, 0.138, 0.120), "gi": Color(0.05, 0.045, 0.04)},      # a pane nobody has washed (behind the year's red ink)
	"stain.r": {"cs": "cd_stain", "kind": 0, "tint": Vector3(0.44, 0.215, 0.165), "wide": 0.17, "tall": 1.22, "cast": false, "gi": Color(0, 0, 0)},      # what a thread of red ink has done to the lime under it
	"stain.k": {"cs": "cd_stain", "kind": 1, "tint": Vector3(0.16, 0.15, 0.155), "reach": 0.35, "cast": false, "gi": Color(0, 0, 0)},      # what a clerk's sleeves have
	"worn": {"cs": "cd_worn", "cast": false, "gi": Color(0, 0, 0)},      # polished by feet: a place where one stands
	"worn.l": {"cs": "cd_worn", "kind": 1, "much": 0.52, "body": Vector3(0.115, 0.108, 0.097), "polish": 0.20, "cast": false, "gi": Color(0, 0, 0)},      # ... on a floor that is darker than what is trodden into it
	"worn.p": {"cs": "cd_worn", "kind": 1, "much": 0.55, "cast": false, "gi": Color(0, 0, 0)},      # ... and a path
	"stain.s": {"cs": "cd_stain", "kind": 3, "tint": Vector3(0.115, 0.100, 0.090), "wide": 0.074, "reach": 6.35, "cast": false, "gi": Color(0, 0, 0)},      # everybody who has ever been measured for a robe
	"stain.b": {"cs": "cd_stain", "kind": 2, "tint": Vector3(0.300, 0.225, 0.150), "wide": 0.40, "tall": 0.75, "cast": false, "gi": Color(0, 0, 0)},      # ... and breath, and foreheads, and hands
	"slab.w": {"lib": "rock.marble.white", "tile": 2.4, "sat": 0.12, "norm": true, "tint": "68665f", "nscale": 0.05, "rough_mul": 0.42, "rough_add": 0.02, "spec": 0.5, "macro_k": 0.4, "calm": 0.3},      # a slab worn hollow by feet: they have polished it
	"tide": {"cs": "cd_tide", "lib": "paper.parchment", "tile": 0.9, "tint": "bfae8c", "gi": Color(0.30, 0.28, 0.24)},      # what the sea has written, strip under strip
	"rl.0": {"cs": "cd_pic", "art": "pi_roll", "size": Vector2(0.111, 0.111), "metres": true, "tess": 0.0, "age": 0.3, "rough": 0.9, "sat": 0.9, "tint": Vector3(0.085, 0.076, 0.066), "gi": Color(0.035, 0.028, 0.02)},      # rolls of accounts, end on, in five ages of paper
	"rl.1": {"cs": "cd_pic", "art": "pi_roll", "size": Vector2(0.111, 0.111), "metres": true, "tess": 0.0, "age": 0.3, "rough": 0.9, "sat": 1.0, "tint": Vector3(0.225, 0.192, 0.152), "gi": Color(0.09, 0.068, 0.045)},
	"rl.2": {"cs": "cd_pic", "art": "pi_roll", "size": Vector2(0.111, 0.111), "metres": true, "tess": 0.0, "age": 0.3, "rough": 0.9, "sat": 1.0, "tint": Vector3(0.50, 0.435, 0.345), "gi": Color(0.18, 0.14, 0.09)},
	"rl.3": {"cs": "cd_pic", "art": "pi_roll", "size": Vector2(0.111, 0.111), "metres": true, "tess": 0.0, "age": 0.3, "rough": 0.9, "sat": 1.0, "tint": Vector3(0.95, 0.85, 0.69), "gi": Color(0.30, 0.24, 0.16)},
	"rl.4": {"cs": "cd_pic", "art": "pi_roll", "size": Vector2(0.111, 0.111), "metres": true, "tess": 0.0, "age": 0.3, "rough": 0.9, "sat": 0.9, "tint": Vector3(1.62, 1.50, 1.26), "gi": Color(0.45, 0.38, 0.28)},
	"pi.covers": {"cs": "cd_pic", "art": "pi_covers", "size": Vector2(0.60, 1.60), "metres": true, "tess": 0.0, "age": 0.12, "rough": 0.82, "sat": 0.9, "gi": Color(0.40, 0.36, 0.29)},      # damask: the covers are woven in
	"inkf": {"lib": "wood.plank.smoked", "tile": 1.9, "sat": 0.30, "norm": true, "tint": "3d372f", "macro_k": 0.9, "nscale": 0.55, "rough_mul": 0.78, "rough_add": 0.04, "spec": 0.3},      # boards ink has been spilt on for two hundred years
	"drawn": {"cs": "cd_drawn", "gi": Color(0.50, 0.47, 0.41)},
	"drawn.l": {"cs": "cd_drawn", "share": 0.25, "lamp": Vector3(0.22, 0.20, 0.17), "gi": Color(0.52, 0.49, 0.43)},      # (its ceiling is oiled linen with the day behind it)
	"bill": {"cs": "cd_bill", "cast": false, "gi": Color(0.44, 0.39, 0.29)},
	"bill.f": {"cs": "cd_bill", "wind": 0.0, "cast": false, "gi": Color(0.44, 0.39, 0.29)},      # (one that has come down)
	"screen": {"cs": "cd_screen", "cast": false, "gi": Color(0.6, 0.55, 0.45)},
	"inkb": {"cs": "cd_bottle", "cast": false, "lamp": Vector3(0.12, 0.09, 0.07), "gi": Color(0.10, 0.004, 0.004)},
	# the household
	# the Valide's night room (cd_harem_night.gd): the flat, the same flat painted on the walls, the blocks her mother's house is built of, and the heaps
	"salt.f": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 0, "gi": Color(0.40, 0.40, 0.38)},
	"salt.w": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 1, "gi": Color(0.07, 0.075, 0.085)},
	"salt.b0": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 2, "seed": 0.0, "gi": Color(0.44, 0.43, 0.40)}, "salt.b1": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 2, "seed": 1.0, "gi": Color(0.44, 0.43, 0.40)},
	"salt.b2": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 2, "seed": 2.0, "gi": Color(0.44, 0.43, 0.40)}, "salt.b3": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 2, "seed": 3.0, "gi": Color(0.44, 0.43, 0.40)},
	"salt.c": {"lib": "ground.gypsum.crust", "tile": 0.95, "sat": 0.22, "macro_k": 0.5, "nscale": 1.1, "spec": 0.22}, "salt.e": {"lib": "ground.gypsum.crust", "tile": 1.4, "sat": 0.30, "tint": "c9bfae", "macro_k": 0.6, "nscale": 0.7, "spec": 0.30},      # (salt in its pans: a crust, a skin, the bed it lies on)
	"salt.d": {"lib": "ground.gypsum.crust", "tile": 1.6, "sat": 0.45, "tint": "8d7d68", "gain": 0.8, "macro_k": 0.8, "nscale": 0.5, "rough_mul": 0.7, "spec": 0.35},
	"salt.h": {"cs": "cd_salt", "lib": "ground.gypsum.crust", "mode": 3, "tile": 0.45, "gi": Color(0.50, 0.50, 0.47)},
	"thatch": {"cs": "cd_thatch", "gi": Color(0.13, 0.11, 0.08)},
	"thatch.u": {"cs": "cd_thatch", "pale": Vector3(0.105, 0.083, 0.057), "dark": Vector3(0.022, 0.017, 0.013), "bundle": 0.052, "hump": 0.35, "gi": Color(0.05, 0.04, 0.03)},      # from under it: a hearth has smoked there
	"g.starb": {"s": "sn_glow", "lib": "metal.steel.hammered", "glow": Vector3(0.66, 0.77, 1.0), "energy": 2.6, "tile": 0.5, "lit": 1.0}, "g.stary": {"s": "sn_glow", "lib": "metal.steel.hammered", "glow": Vector3(1.0, 0.82, 0.60), "energy": 2.2, "tile": 0.5, "lit": 1.0},
	"tail": {"cs": "cd_tail", "gi": Color(0.03, 0.10, 0.09)}, "gl.peye": {"cs": "cd_glass", "art": "gl_peye", "size": Vector2(0.64, 0.64)}, "gl.peye.l": {"cs": "cd_glass", "art": "gl_peye", "size": Vector2(0.64, 0.64), "tint": Vector3(2.0, 2.0, 2.0), "deep": 1.1, "gi": Color(0.02, 0.12, 0.12)}, 
	"paper": {"cs": "cd_paper", "share": 0.9, "lamp": Vector3(0.30, 0.20, 0.10), "gi": Color(0.6, 0.58, 0.5)},      # (mulberry paper with the shadows of leaves)
	"jar": {"cs": "cd_wall", "lib": "plaster.ochre", "tile": 3.4, "norm": true, "nscale": 0.12, "flake": 0.02, "cloud": 0.55, "brush": 0.35, "rough_mul": 0.5, "rough_add": 0.12, "rough_min": 0.20, "spec": 0.45, "tint": "6c2230"},      # lime rubbed with black soap and a river stone, for nine days every spring (the bath's warm room)
	"onedrop": {"cs": "cd_onedrop", "cast": false, "gi": Color(0, 0, 0)},
	"lens.wh": {"cs": "cd_lens", "tint": Vector3(1.0, 0.96, 0.88), "cast": false, "gi": Color(0, 0, 0)}, "lens.gn": {"cs": "cd_lens", "tint": Vector3(0.56, 0.98, 0.80), "cast": false, "gi": Color(0, 0, 0)}, "lens.go": {"cs": "cd_lens", "tint": Vector3(0.44, 0.95, 0.42), "cast": false, "gi": Color(0, 0, 0)}, "lens.ro": {"cs": "cd_lens", "tint": Vector3(0.66, 0.42, 1.0), "cast": false, "gi": Color(0, 0, 0)},
	"lens.aq": {"cs": "cd_lens", "tint": Vector3(0.22, 0.90, 0.76), "cast": false, "gi": Color(0, 0, 0)}, "lens.sk": {"cs": "cd_lens", "tint": Vector3(0.26, 0.54, 1.0), "cast": false, "gi": Color(0, 0, 0)}, "lens.am": {"cs": "cd_lens", "tint": Vector3(1.0, 0.50, 0.12), "energy": 6.5, "cast": false, "gi": Color(0, 0, 0)},
	"wa.foam": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.6, 1.6), "body": Vector3(0.05, 0.08, 0.08), "see": 0.2, "rip": 0.10, "scale": 3.4, "foam": 0.95, "cast": false, "gi": Color(0.3, 0.33, 0.33)},
	"wa.maze": {"cs": "cd_water", "lib": "patterns/xanadu/zellige-star", "bed_size": Vector2(0.8, 0.8), "bed_tint": Vector3(0.40, 1.15, 1.20), "body": Vector3(0.004, 0.17, 0.18), "see": 0.62, "flow": Vector2(0.0, 0.36), "rip": 0.009, "scale": 2.2, "cast": false, "gi": Color(0.02, 0.09, 0.09)},      # (the court's: over turquoise tile)
	"wa.swirl": {"cs": "cd_water", "lib": "patterns/xanadu/zellige-star", "bed_size": Vector2(0.8, 0.8), "bed_tint": Vector3(0.40, 1.0, 1.05), "body": Vector3(0.01, 0.12, 0.13), "see": 0.55, "flow": Vector2(0.0, 2.4), "rip": 0.06, "scale": 1.6, "foam": 0.42, "cast": false, "gi": Color(0.05, 0.10, 0.10)},
	"wa.rill": {"cs": "cd_water", "lib": "patterns/xanadu/haft-rangi", "bed_size": Vector2(1.0, 1.0), "bed_tint": Vector3(0.55, 1.05, 1.05), "body": Vector3(0.004, 0.090, 0.095), "see": 0.72, "flow": Vector2(0.0, 0.45), "rip": 0.035, "scale": 2.6, "cast": false, "gi": Color(0.02, 0.05, 0.05)},      # (cd_flow.ribbon: along its line)
	"wa.alph": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.10, 0.52, 0.56), "body": Vector3(0.004, 0.11, 0.12), "see": 0.55, "flow": Vector2(0.0, 0.16), "rip": 0.020, "scale": 14.0, "foam": 0.03, "caustic": 0.15, "cast": false, "gi": Color(0.03, 0.16, 0.18)},      # (the river on the province table)
	"wa.bay": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.05, 0.36, 0.52), "body": Vector3(0.003, 0.07, 0.11), "see": 0.50, "rip": 0.014, "scale": 9.0, "caustic": 0.15, "cast": false, "gi": Color(0.03, 0.12, 0.18)},      # (and its sea)
	"wa.tarn": {"cs": "cd_water", "lib": "ground.wadi.cobble", "bed_size": Vector2(2.4, 2.4), "bed_tint": Vector3(0.30, 0.46, 0.42), "body": Vector3(0.004, 0.034, 0.034), "see": 0.34, "rip": 0.085, "scale": 1.1, "foam": 0.10, "cast": false, "gi": Color(0.02, 0.05, 0.05)},      # (the pool under the fall: deep, never still)
	"wa.brook": {"cs": "cd_water", "lib": "ground.wadi.cobble", "bed_size": Vector2(2.4, 2.4), "bed_tint": Vector3(0.8, 0.9, 0.85), "body": Vector3(0.006, 0.040, 0.038), "see": 0.65, "flow": Vector2(0.0, 1.3), "rip": 0.06, "scale": 1.7, "foam": 0.07, "cast": false, "gi": Color(0.05, 0.08, 0.08)},
	"wa.chute": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.42, 0.78, 0.80), "body": Vector3(0.02, 0.09, 0.10), "see": 0.80, "flow": Vector2(0.0, 1.6), "rip": 0.045, "scale": 1.5, "foam": 0.06, "scales": 1.0, "caustic": 0.2, "cast": false, "gi": Color(0.42, 0.47, 0.47)},      # (a chute carved in scales, that the water breaks on)
	"wa.white": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(2.2, 2.2), "bed_tint": Vector3(0.40, 0.60, 0.62), "body": Vector3(0.02, 0.10, 0.11), "see": 0.80, "flow": Vector2(0.0, 2.4), "torrent": Vector2(1.0, 4.44), "rip": 0.070, "scale": 1.7, "foam": 0.30, "scales": 1.0, "caustic": 0.15, "cast": false, "gi": Color(0.58, 0.62, 0.62)},      # (the same as steep as a roof: cd_white.gd)
	"wa.canal": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(2.0, 2.0), "bed_tint": Vector3(0.46, 0.96, 0.98), "body": Vector3(0.008, 0.085, 0.092), "see": 0.74, "flow": Vector2(0.0, 0.50), "rip": 0.022, "scale": 1.5, "caustic": 0.16, "cast": false, "gi": Color(0.12, 0.22, 0.22)},      # (the town's gardens: cd_quarters.gd)
	"wa.lotus": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(2.4, 2.4), "bed_tint": Vector3(0.40, 0.92, 0.96), "body": Vector3(0.006, 0.080, 0.092), "see": 0.70, "rip": 0.030, "scale": 1.3, "caustic": 0.22, "cast": false, "gi": Color(0.10, 0.20, 0.21)},
	"hedgeb": {"lib": "foliage.tea.clipped", "tile": 1.1, "tint": "c4cfb0", "macro_k": 0.3, "nscale": 1.4, "spec": 0.12},
	"wa.whitep": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(2.4, 2.4), "bed_tint": Vector3(0.92, 1.12, 1.14), "body": Vector3(0.012, 0.085, 0.092), "see": 0.76, "rip": 0.045, "scale": 1.2, "caustic": 0.45, "cast": false, "gi": Color(0.34, 0.42, 0.42)},      # (its two basins)
	"wa.milk": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.6, 0.9, 0.9), "body": Vector3(0.24, 0.42, 0.44), "see": 0.10, "rip": 0.022, "scale": 0.9, "foam": 0.05, "rough": 0.10, "caustic": 0.0, "cast": false, "gi": Color(0.4, 0.5, 0.5)},      # (the Bowl's eye: hot, and white with what it has dissolved)
	"wa.fall": {"cs": "cd_water", "lib": "stone.marble.calacatta", "bed_size": Vector2(1.6, 1.6), "bed_tint": Vector3(0.55, 0.62, 0.62), "body": Vector3(0.02, 0.05, 0.05), "see": 0.5, "flow": Vector2(0.0, 2.2), "rip": 0.12, "scale": 3.0, "foam": 0.55, "cast": false, "gi": Color(0.3, 0.33, 0.33)},
	"mi": {"cs": "cd_mirror", "gi": Color(0.45, 0.45, 0.45)},
	# what else runs in the Dome: milk, honey, wine (*for he on honey-dew hath fed*), lying and falling
	"li.milk": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.66, 0.62, 0.55), "see": 0.0, "rip": 0.014, "scale": 1.2, "rough": 0.12, "cast": false, "gi": Color(0.6, 0.56, 0.5)},
	"li.milk.f": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.70, 0.665, 0.60), "see": 0.0, "flow": Vector2(0.0, 1.3), "rip": 0.020, "scale": 3.0, "rough": 0.24, "cast": false, "gi": Color(0.6, 0.56, 0.5)},
	"li.honey": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.21, 0.078, 0.006), "see": 0.0, "rip": 0.012, "scale": 0.8, "cast": false, "gi": Color(0.4, 0.17, 0.02)},
	"li.honey.f": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.33, 0.128, 0.009), "see": 0.0, "flow": Vector2(0.0, 0.16), "rip": 0.014, "scale": 2.0, "cast": false, "gi": Color(0.5, 0.21, 0.02)},
	"li.wine": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.085, 0.004, 0.012), "see": 0.0, "rip": 0.03, "scale": 1.2, "cast": false, "gi": Color(0.1, 0.01, 0.02)},
	"li.wine.f": {"cs": "cd_water", "lib": "stone.marble.calacatta", "body": Vector3(0.19, 0.008, 0.022), "see": 0.0, "flow": Vector2(0.0, 1.7), "rip": 0.035, "scale": 3.0, "cast": false, "gi": Color(0.2, 0.01, 0.03)},
	# the Caves of Ice: a block as it is sawn, one with a lamp behind the pile, one low in the bowl; a pane one looks into; snow, straw
	"ice": {"cs": "cd_ice", "libs": {"face": "ice.clear/albedo", "face_n": "ice.clear/normal"}, "energy": 0.10, "gi": Color(0.35, 0.52, 0.62)},
	"ice.l": {"cs": "cd_ice", "libs": {"face": "ice.clear/albedo", "face_n": "ice.clear/normal"}, "energy": 1.7, "top_y": -2.4, "fade": 4.8, "gi": Color(0.35, 0.52, 0.62), "emit": Color(0.10, 0.46, 0.80), "e": 0.35},
	"ice.w": {"cs": "cd_ice", "libs": {"face": "ice.glacier/albedo", "face_n": "ice.glacier/normal"}, "energy": 0.55, "glow": Vector3(0.42, 0.72, 0.86), "gi": Color(0.45, 0.58, 0.64), "emit": Color(0.42, 0.72, 0.86), "e": 0.4},
	"ice.b": {"cs": "cd_block", "libs": {"face": "ice.clear/albedo", "face_n": "ice.clear/normal"}, "cast": false, "gi": Color(0, 0, 0)},      # (a face one looks through: cd_z_ice.gd `_sawn`)
	"rime": {"cs": "cd_rime", "libs": {"face": "ice.clear/albedo"}, "cast": false, "gi": Color(0.20, 0.26, 0.29)},      # (what has grown between two of them)
	"hoar": {"cs": "cd_hoar", "tint": "a5aab6", "libs": {"alb": "brick.buff/albedo", "nrm": "brick.buff/normal", "rgh": "brick.buff/roughness", "ice": "ground.snow.drift/albedo", "ice_n": "ground.snow.drift/normal"}, "gi": Color(0.20, 0.22, 0.26)},
	"hoar.f": {"cs": "cd_hoar", "tint": "9aa2b0", "libs": {"alb": "stone.ghat.wet/albedo", "nrm": "stone.ghat.wet/normal", "rgh": "stone.ghat.wet/roughness", "ice": "ground.snow.drift/albedo", "ice_n": "ground.snow.drift/normal"}, "tile": 2.4, "reach": 5.4, "more": -0.25, "wet": 1.0, "gi": Color(0.12, 0.14, 0.17)},
	"mist.i1": {"cs": "cd_mist", "reach": 15.0, "seed": 2.3, "thick": 0.13, "tint": Vector3(0.40, 0.66, 1.0), "cast": false, "gi": Color(0, 0, 0)},
	"mist.i2": {"cs": "cd_mist", "reach": 15.0, "seed": 7.9, "thick": 0.13, "tint": Vector3(0.40, 0.66, 1.0), "cast": false, "gi": Color(0, 0, 0)},
	"hoar.c": {"cs": "cd_hoar", "tint": "a5aab6", "libs": {"alb": "brick.buff/albedo", "nrm": "brick.buff/normal", "rgh": "brick.buff/roughness", "ice": "ground.snow.drift/albedo", "ice_n": "ground.snow.drift/normal"},
		"pit0": Vector3(0, 1.0, 0), "pit1": Vector3(0, 1.0, 0), "pit2": Vector3(0, 1.0, 0), "reach": 9.5, "gi": Color(0.26, 0.29, 0.34)},      # (a vault that hangs over a pit: a part, so its own middle is the pit's)
	"hoar.v": {"cs": "cd_hoar", "tint": "a5aab6", "libs": {"alb": "brick.buff/albedo", "nrm": "brick.buff/normal", "rgh": "brick.buff/roughness", "ice": "ground.snow.drift/albedo", "ice_n": "ground.snow.drift/normal"},
		"pit0": Vector3(0, 1.0, 0), "pit1": Vector3(0, 1.0, 0), "pit2": Vector3(0, 1.0, 0), "reach": 6.4, "gi": Color(0.17, 0.18, 0.20)},
	"ice.o": {"cs": "cd_iceglass", "pond": Vector4(-10.66, 0.22, 0.0, 3.7), "cast": false, "gi": Color(0.05, 0.09, 0.12)},
	"ice.sun": {"cs": "cd_eclipse", "cast": false, "gi": Color(0, 0, 0), "emit": Color(0.72, 0.92, 1.0), "e": 0.6},
	# a window seen from the court: dark polished glass by day, somebody's lamp by night
	"win": {"s": "sn_glow", "lib": "stone.basalt.polished", "glow": Vector3(1.0, 0.56, 0.24), "energy": 1.5, "tile": 1.1, "lit": 1.0, "eve": 0.03},
	"win.e": {"s": "sn_glow", "lib": "stone.basalt.polished", "glow": Vector3(1.0, 0.56, 0.24), "energy": 1.5, "tile": 1.1, "lit": 1.0, "eve": 0.03, "soon": true},      # (somebody has lit it early)
	"win.l": {"s": "sn_glow", "lib": "stone.basalt.polished", "glow": Vector3(0.56, 0.74, 0.60), "energy": 0.42, "tile": 1.1, "lit": 1.0, "eve": 0.03},      # (a great pane with little behind it but leaves)
	"walk": {"cs": "cd_walk", "gi": Color(0.10, 0.08, 0.05)},      # (paper; somebody goes by behind it with a lamp: cd_shell_harem.gd)
	"win.p": {"s": "sn_glow", "lib": "cloth.cotton.muslin", "glow": Vector3(1.0, 0.70, 0.40), "energy": 0.50, "tile": 1.0, "lit": 1.0, "eve": 0.03},      # (paper with a lamp behind it by night)
	"win.r": {"s": "sn_glow", "lib": "stone.basalt.polished", "glow": Vector3(1.0, 0.20, 0.12), "energy": 1.3, "tile": 1.1, "lit": 1.0, "eve": 0.03},
	"win.b": {"s": "sn_glow", "lib": "stone.basalt.polished", "glow": Vector3(0.22, 0.55, 1.0), "energy": 1.2, "tile": 1.1, "lit": 1.0, "eve": 0.03},
	"win.g": {"s": "sn_glow", "lib": "stone.basalt.polished", "glow": Vector3(0.35, 0.95, 0.45), "energy": 1.1, "tile": 1.1, "lit": 1.0, "eve": 0.03},
	"g.ice": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(0.62, 0.88, 1.0), "energy": 0.95, "tile": 1.4, "lit": 1.0},
	"snow": {"lib": "ground.snow.drift", "tile": 2.2, "macro_k": 0.2, "nscale": 0.9, "spec": 0.20},
	"straw.k": {"lib": "straw.bedding", "tile": 0.50, "sat": 0.5, "tint": "c39a58", "macro_k": 0.5, "nscale": 0.9, "spec": 0.05},      # where a target has been shot to pieces
	"straw.b": {"lib": "straw.bedding", "tile": 0.62, "sat": 0.6, "tint": "d9bd84", "macro_k": 0.5, "nscale": 0.9, "spec": 0.06},      # pressed into a bale
	"straw": {"lib": "straw.bedding", "tile": 1.3, "macro_k": 0.4, "nscale": 1.0, "spec": 0.15},
	"mist.1": {"cs": "cd_mist", "seed": 0.0, "cast": false, "gi": Color(0, 0, 0)},
	"mist.d1": {"cs": "cd_mist", "seed": 0.0, "thick": 0.085, "tint": Vector3(0.62, 0.78, 1.0), "hole": 2.5, "cast": false, "gi": Color(0, 0, 0)},      # (in the Dome: it lies on the rings and leaves the water black)
	"mist.d2": {"cs": "cd_mist", "seed": 1.7, "thick": 0.085, "tint": Vector3(0.62, 0.78, 1.0), "hole": 2.6, "cast": false, "gi": Color(0, 0, 0)},
	"mist.d3": {"cs": "cd_mist", "seed": 4.1, "thick": 0.070, "tint": Vector3(0.62, 0.78, 1.0), "hole": 2.9, "cast": false, "gi": Color(0, 0, 0)},
	"mist.2": {"cs": "cd_mist", "seed": 1.7, "cast": false, "gi": Color(0, 0, 0)},
	"mist.3": {"cs": "cd_mist", "seed": 4.1, "cast": false, "gi": Color(0, 0, 0)},
	"cau.jar": {"cs": "cd_caustic", "col": Vector3(1.0, 0.72, 0.40), "energy": 0.20, "scale": 2.3, "speed": 0.07, "bent": 0.42, "soft": 0.24, "reach": 1000.0, "fade": Vector2(0.4, 4.6), "cast": false, "gi": Color(0, 0, 0)},      # (small flames on running water)
	"cau.pool": {"cs": "cd_caustic", "col": Vector3(1.0, 0.80, 0.50), "energy": 0.17, "scale": 1.35, "speed": 0.035, "bent": 0.42, "soft": 0.20, "reach": 1000.0, "by_sun": 1.0, "cast": false, "gi": Color(0, 0, 0)},      # (honey-coloured windows on water that hardly moves)
	"keel": {"cs": "cd_keel", "gate": Vector2(2.25, 2.95), "high": 3.1, "cast": false, "gi": Color(0.35, 0.50, 0.46)},      # (the water over the porch at the lake's end, seen from below, cd_lake_porch.gd)
	"net.keel": {"cs": "cd_keelnet", "gate": Vector2(2.25, 2.95), "cast": false, "gi": Color(0, 0, 0)},      # ... what comes down through it
	"cau.keel": {"cs": "cd_caustic", "col": Vector3(1.0, 0.95, 0.84), "energy": 0.80, "scale": 3.6, "speed": 0.08, "bent": 0.50, "reach": 1000.0, "by_sun": 1.0, "cast": false, "gi": Color(0, 0, 0)},      # ... and what it throws up onto its vault
	"cau.sun": {"cs": "cd_caustic", "col": Vector3(1.0, 0.93, 0.80), "energy": 0.40, "scale": 1.0, "speed": 0.10, "bent": 0.50, "at": Vector3(0.0, 0.0, 0.0), "reach": 1000.0, "by_sun": 1.0, "cast": false, "gi": Color(0, 0, 0)},      # (the sun, thrown up off water)
	# borders of glazed tile (tools/make_borders.py; cd_rooms.gd `framed`): the lower half a strip, the upper four tiles for the corners
	"ja.b": {"cs": "cd_pic", "art": "ja_blue", "size": Vector2(1.0, 1.0), "metres": true, "rough": 0.11, "age": 0.10, "sat": 1.0, "tint": Vector3(0.95, 0.95, 0.95)},      # a jar from the coast, painted once round
	# the Long Passage (cd_z_spine.gd): tiles that go dark by lot; and the river on its walls (cd_alph.gd)
	"dusk.w": {"cs": "cd_dusk", "mode": 0, "step_": 0.19667, "foot": 0.12, "wash": ["efe6d0", "ecdcb4", "dcd3a6", "b9cfae", "7fb9a6", "3f9a9a", "2a7796", "27558c", "2b3a78", "33265a", "2a1634", "150d16"], "pay": ["4f9fa6", "3f93a0", "2f8798", "24708c", "1f5a84", "1d447a", "1f3266", "2a2450", "3c1c3c", "451826", "2c0f16", "120a0c"], "gi": Color(0.20, 0.30, 0.31)},
	"dusk.l": {"cs": "cd_dusk", "mode": 2, "foot": 1.30, "high": 0.12, "wash": ["4f9fa6", "3f93a0", "2f8798", "24708c", "1f5a84", "1d447a", "1f3266", "2a2450", "3c1c3c", "451826", "2c0f16", "120a0c"], "pay": ["efe6d0", "ecdcb4", "dcd3a6", "b9cfae", "7fb9a6", "3f9a9a", "2a7796", "27558c", "2b3a78", "33265a", "2a1634", "150d16"], "gi": Color(0.10, 0.15, 0.22)},
	"dusk.f": {"cs": "cd_dusk", "mode": 1, "wash": ["d3c9b0", "c6bb9e", "b0ab92", "9a8672", "7f4d45", "6b3c42", "562f42", "432743", "321f3e", "241833", "170f22", "0b0810"], "pay": ["2f8a94", "2b7f90", "27728c", "236285", "1f527c", "1d4270", "1c3462", "1c2850", "1a1e3e", "16162c", "100e1c", "07070b"], "gi": Color(0.20, 0.13, 0.11)},
	# books, lying as they lie here (cd_craft.gd _tomes): eight hides, eight silks
	"tome": {"cs": "cd_tomes", "lib": "leather.buckskin", "wash": ["5e2019", "3a241a", "1f1714", "44432a", "20304c", "86603a", "40233a", "21402f"], "pay": ["8a5c22", "6b2022", "7a3d27", "2a3450", "4a2741", "2c4a45", "7a6334", "877a5e"], "gi": Color(0.10, 0.062, 0.036)},
	# the Sultan's bath: scales of glaze, from the green of deep water to the white of its surface
	"plume": {"cs": "cd_plume", "gi": Color(0.014, 0.040, 0.052)},      # the walls of the Hall of the Two Horns
	"scale.t": {"cs": "cd_scale", "wash": ["150b22", "2a2156", "1d4b84", "2a8792", "8cc4b3", "e8e8d9"], "deep_high": Vector2(0.0, 7.6), "gi": Color(0.16, 0.29, 0.33)},
	"alph": {"cs": "cd_alph", "lib": "plaster.white_stucco_02", "mode": 0, "wash": ["2f8f9c", "2a7f98", "39739a", "c8622e", "962f4a", "4a2450", "3a1216", "7a2a14"], "pay": ["176a86", "155e8a", "184c8c", "283a86", "2f2a72", "1f1a4c", "0e0a20", "050408"], "hours": ["4a6a58", "264a3a", "28402a", "3e3a20", "3e2b24", "261b28", "110f15", "08070a"], "gi": Color(0.24, 0.24, 0.19)},
	"alph.v": {"cs": "cd_alph", "lib": "plaster.white_stucco_02", "mode": 1, "wash": ["2f8f9c", "2a7f98", "39739a", "c8622e", "962f4a", "4a2450", "3a1216", "7a2a14"], "pay": ["176a86", "155e8a", "184c8c", "283a86", "2f2a72", "1f1a4c", "0e0a20", "050408"], "hours": ["4a6a58", "264a3a", "28402a", "3e3a20", "3e2b24", "261b28", "110f15", "08070a"], "gi": Color(0.18, 0.28, 0.36)},
	"pi.cartoon": {"cs": "cd_pic", "art": "pi_cartoon", "size": Vector2(3.05, 0.48), "tess": 0.0, "age": 0.10, "rough": 0.9, "sat": 1.0, "tint": Vector3(0.66, 0.62, 0.54), "gi": Color(0.30, 0.25, 0.17)},      # the drawing from which that wall was painted (tools/make_round.py ... cartoon)
	"round": {"cs": "cd_round", "art": "tr_round", "lib": "plaster.white_stucco_02", "gi": Color(0.36, 0.23, 0.12)},      # the country as one would see it if the house were not there: the walls of the Room of Maps
	"even": {"cs": "cd_evening", "lib": "plaster.white_stucco_02", "mode": 0, "gi": Color(0.13, 0.065, 0.10)},      # the evening on the porch's wall (cd_evening.gd): its sky,
	"even.t": {"cs": "cd_evening", "lib": "plaster.white_stucco_02", "mode": 1, "cast": false, "gi": Color(0, 0, 0)},      # its trees,
	"even.p": {"cs": "cd_waiters", "art": "tr_evening", "lib": "plaster.white_stucco_02", "cast": false, "lit": true, "gi": Color(0, 0, 0)},      # and those who wait
	"alph.fig": {"cs": "cd_alphfig", "art": "tr_mural", "lib": "plaster.white_stucco_02", "wash": ["fffaf2", "ffffff", "fff7ea", "ffeccd", "dccad2", "9c8ea2", "7a6e88", "5c546c"], "cast": false, "lit": true, "gi": Color(0, 0, 0)},
	"dome.old": {"cs": "cd_fresco", "art": "tr_carn", "lib": "plaster.white_stucco_02", "norm": true, "tint": "1f4a8c", "size": Vector2(0.62, 0.835), "gi": Color(0.05, 0.09, 0.24)},      # the walls of the Pleasure Dome, as they were before the wedding
	"dome.olds": {"cs": "cd_fresco", "art": "tr_carn", "lib": "plaster.white_stucco_02", "norm": true, "tint": "1f4a8c", "size": Vector2(0.62, 0.835), "rub": Vector2(1.34, 1.74), "age": 0.72, "gi": Color(0.05, 0.09, 0.24)},      # ... where the servants are, and nobody has done them over: rubbed by every tray that has gone by
	"bo.khat": {"cs": "cd_pic", "art": "bo_khat", "size": Vector2(0.576, 0.165), "metres": true, "rough": 0.34, "age": 0.10, "sat": 0.95, "tint": Vector3(0.92, 0.92, 0.92)},      # rods of brass, bone, ebony and red wood, glued and sawn across: round the rose of the household's instrument
	"rs.steps": {"cs": "cd_pic", "art": "rs_steps", "size": Vector2(0.64, 1.28), "metres": true, "rough": 0.20, "age": 0.35, "sat": 1.0, "tint": Vector3(0.94, 0.94, 0.94)},      # the risers of the steps from the town: eight strips of .16 m, one under the other
	"bo.blue": {"cs": "cd_pic", "art": "bo_blue", "size": Vector2(0.64, 0.32), "metres": true, "rough": 0.17, "age": 0.30, "sat": 1.0, "tint": Vector3(0.94, 0.94, 0.94)},
	"bo.turq": {"cs": "cd_pic", "art": "bo_turq", "size": Vector2(0.64, 0.32), "metres": true, "rough": 0.17, "age": 0.30, "sat": 1.0, "tint": Vector3(0.94, 0.94, 0.94)},
	"bo.white": {"cs": "cd_pic", "art": "bo_white", "size": Vector2(0.64, 0.32), "metres": true, "rough": 0.17, "age": 0.30, "sat": 1.0, "tint": Vector3(0.94, 0.94, 0.94)},
	"bo.plum": {"cs": "cd_pic", "art": "bo_plum", "size": Vector2(0.64, 0.32), "metres": true, "rough": 0.17, "age": 0.30, "sat": 1.0, "tint": Vector3(0.94, 0.94, 0.94)},
	"ai.s": {"cs": "cd_aina", "gi": Color(0.44, 0.45, 0.44)},      # mirror mosaic, stars and crosses: the walls round the Still Water
	"ai.t": {"cs": "cd_aina", "unit": 0.52, "tilt": 0.26, "loose": 0.40, "lime": Vector3(0.10, 0.045, 0.030), "ridge": 0.0060, "seam": 0.0016, "gi": Color(0.40, 0.41, 0.40)},      # the same, larger, in red plaster: the porch's ceiling
	"ai.l": {"cs": "cd_aina", "unit": 0.52, "tilt": 0.26, "loose": 0.40, "lime": Vector3(0.055, 0.030, 0.020), "ridge": 0.0060, "seam": 0.0016, "silver": Vector3(0.115, 0.215, 0.520), "gi": Color(0.05, 0.09, 0.20)},      # ... and of blue glass
	"ai.g": {"cs": "cd_aina", "silver": Vector3(0.80, 0.56, 0.26), "lime": Vector3(0.30, 0.18, 0.07), "gi": Color(0.42, 0.32, 0.16)},
	"mi.h": {"cs": "cd_mirror", "cut": 1, "cell": 0.09, "tilt": 0.16, "gi": Color(0.45, 0.45, 0.45)},
	"mi.o": {"cs": "cd_mirror", "cell": 0.40, "tilt": 0.026, "seam": 0.014, "tint": "cdbfa6", "plaster": Vector3(0.05, 0.022, 0.012), "gi": Color(0.42, 0.36, 0.32)},      # old looking-glass, in panes as large as they could be blown
	"mi.g": {"cs": "cd_mirror", "tint": "f0c070", "plaster": Vector3(0.40, 0.24, 0.08), "gi": Color(0.42, 0.32, 0.16)},
	"ja.y": {"cs": "cd_pic", "art": "ja_blue", "size": Vector2(1.0, 1.0), "metres": true, "rough": 0.14, "age": 0.16, "sat": 0.62, "tint": Vector3(0.80, 0.50, 0.105), "gi": Color(0.42, 0.24, 0.04)},      # ... and dipped in yellow glaze (the pots along the upper garden's water)
	"ja.w": {"cs": "cd_jali", "lib": "stone.marble.calacatta", "tile": 1.6, "gi": Color(0.4, 0.4, 0.4)},
	"ja.r": {"cs": "cd_jali", "lib": "rock.sandstone.red", "tile": 1.6, "pat": 1, "gi": Color(0.2, 0.1, 0.07)},
	"ja.g": {"cs": "cd_jali", "lib": "metal.gilt.leaf", "tile": 1.6, "metal": 1.0, "rough": 0.34, "pat": 1, "tint": "ffe0a0", "gi": Color(0.3, 0.2, 0.06)},
	"ja.k": {"cs": "cd_jali", "lib": "wood.timber", "tile": 1.6, "tint": "7b706a", "pat": 0, "cell": 0.16, "bar": 0.022, "gi": Color(0.045, 0.030, 0.020)},      # (dark walnut; it was the library's mahogany, which is crimson in the sun)
	"ja.c": {"cs": "cd_jali", "lib": "stone.travertine", "tile": 1.6, "pat": 2, "cell": 0.42, "bar": 0.05, "gi": Color(0.35, 0.3, 0.25)},
	"ja.tq": {"cs": "cd_jali", "lib": "ceramic.glaze", "tile": 1.6, "tint": "127f88", "pat": 0, "cell": 0.52, "bar": 0.062, "rough": 0.15, "gi": Color(0.03, 0.15, 0.17)},      # a panjara: a lattice of glazed clay before a window (the Water Tower's)
	"ja.co": {"cs": "cd_jali", "lib": "ceramic.glaze", "tile": 1.6, "tint": "20408f", "pat": 0, "cell": 0.26, "bar": 0.022, "rough": 0.15, "gi": Color(0.02, 0.05, 0.20)},      # ... and a finer one behind it
	"ja.wh": {"cs": "cd_jali", "lib": "stone.marble.calacatta", "tile": 1.6, "pat": 3, "cell": 0.5, "bar": 0.035, "gi": Color(0.4, 0.4, 0.4)},
	# what is eaten
	"food.butter": {"lib": "plaster.white_stucco_02", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "c2a35c", "macro_k": 0.0, "nscale": 0.10, "rough_mul": 0.6, "spec": 0.4},
	"food.egg": {"lib": "plaster.white_stucco_02", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "c4b090", "macro_k": 0.0, "nscale": 0.08, "rough_mul": 0.7, "spec": 0.35},
	"food.onion": {"lib": "ceramic.terracotta", "tile": 0.3, "sat": 0.0, "norm": true, "tint": "4f2f18", "macro_k": 0.5, "nscale": 0.4, "rough_mul": 0.6, "spec": 0.30},
	"food.crust": {"lib": "food.crust", "tile": 0.55, "sat": 0.75, "macro_k": 0.5, "nscale": 1.0, "spec": 0.25},
	"food.root": {"lib": "ceramic.terracotta", "tile": 0.3, "sat": 0.0, "norm": true, "tint": "3a1c20", "macro_k": 0.6, "nscale": 0.8, "spec": 0.2},
	"food.leaf": {"lib": "ceramic.terracotta", "tile": 0.25, "sat": 0.0, "norm": true, "tint": "2e381f", "macro_k": 0.9, "nscale": 1.4, "spec": 0.25},
	"food.rice": {"lib": "plaster.white_stucco_02", "tile": 0.35, "sat": 0.0, "norm": true, "tint": "ecc060", "macro_k": 0.0, "nscale": 1.0, "spec": 0.35},
	"food.ruby": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "8a0614", "macro_k": 0.0, "nscale": 0.1, "spec": 0.6},
	"food.ricew": {"lib": "plaster.white_stucco_02", "tile": 0.35, "sat": 0.0, "norm": true, "tint": "ddd0b2", "macro_k": 0.0, "nscale": 1.0, "spec": 0.30},
	"food.saff": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "e08a08", "macro_k": 0.0, "nscale": 0.1, "rough_add": 0.2, "spec": 0.45},
	"food.green": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "3a6a18", "macro_k": 0.0, "nscale": 0.1, "rough_add": 0.3, "spec": 0.4},
	"food.nut": {"lib": "ceramic.terracotta", "tile": 0.3, "sat": 0.0, "norm": true, "tint": "a8763c", "macro_k": 0.0, "nscale": 0.5, "spec": 0.3},
	"food.roast2": {"lib": "food.crust", "tile": 0.42, "sat": 0.30, "norm": true, "tint": "3f3222", "macro_k": 0.9, "nscale": 1.2, "rough_mul": 0.62, "spec": 0.42},      # (skin over a fire: dark, and it shines where it drips)
	"food.roast": {"lib": "ceramic.terracotta", "tile": 0.3, "sat": 0.0, "norm": true, "tint": "8a3e12", "macro_k": 0.6, "nscale": 0.6, "rough_mul": 0.5, "spec": 0.5},
	"food.pome": {"lib": "ceramic.terracotta", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "a01a1c", "macro_k": 0.7, "nscale": 0.3, "rough_mul": 0.90, "rough_add": 0.10, "spec": 0.24},
	"food.orange": {"lib": "ceramic.terracotta", "tile": 0.2, "sat": 0.0, "norm": true, "tint": "e2700c", "macro_k": 0.2, "nscale": 0.8, "rough_mul": 0.92, "rough_add": 0.10, "spec": 0.24},
	"food.pear": {"lib": "ceramic.terracotta", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "aab43a", "macro_k": 0.6, "nscale": 0.3, "rough_mul": 0.94, "rough_add": 0.10, "spec": 0.22},
	"grape": {"lib": "ceramic.glaze", "tile": 0.06, "sat": 0.0, "norm": true, "tint": "31284a", "macro_k": 0.5, "nscale": 0.1, "rough_add": 0.42, "spec": 0.30},      # (with the bloom on it)
	"food.pome2": {"lib": "ceramic.terracotta", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "a04420", "macro_k": 0.9, "nscale": 0.3, "rough_mul": 0.90, "rough_add": 0.10, "spec": 0.24},
	"food.pome3": {"lib": "ceramic.terracotta", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "a08a38", "macro_k": 0.9, "nscale": 0.3, "rough_mul": 0.92, "rough_add": 0.10, "spec": 0.24},
	"food.pear2": {"lib": "ceramic.terracotta", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "a07a34", "macro_k": 0.8, "nscale": 0.4, "rough_mul": 0.95, "rough_add": 0.10, "spec": 0.22},
	"food.orange2": {"lib": "ceramic.terracotta", "tile": 0.2, "sat": 0.0, "norm": true, "tint": "cc8418", "macro_k": 0.4, "nscale": 0.8, "rough_mul": 0.92, "rough_add": 0.10, "spec": 0.24},
	"food.onion2": {"lib": "ceramic.terracotta", "tile": 0.3, "sat": 0.0, "norm": true, "tint": "7a4a22", "macro_k": 0.6, "nscale": 0.4, "rough_mul": 0.6, "spec": 0.30},
	"food.apri": {"lib": "ceramic.terracotta", "tile": 0.3, "sat": 0.0, "norm": true, "tint": "a9601f", "macro_k": 1.1, "nscale": 0.8, "rough_mul": 0.8, "spec": 0.35},      # dried apricots
	"food.plum2": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "4a1a34", "macro_k": 0.4, "nscale": 0.1, "rough_add": 0.30, "spec": 0.35},
	"food.plum": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "3a1244", "macro_k": 0.3, "nscale": 0.1, "rough_add": 0.25, "spec": 0.4},
	"food.rose": {"lib": "plaster.white_stucco_02", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "e88aa0", "macro_k": 0.0, "nscale": 0.4, "spec": 0.3},
	"food.diced": {"lib": "ceramic.terracotta", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "b2591b", "macro_k": 0.8, "nscale": 0.5, "rough_mul": 0.75, "spec": 0.35},
	"food.marrowg": {"lib": "ceramic.terracotta", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "33553a", "macro_k": 0.9, "nscale": 0.5, "rough_mul": 0.75, "spec": 0.35},
	"food.squash2": {"cs": "cd_gourd", "tint": Vector3(0.36, 0.17, 0.040), "deep": Vector3(0.17, 0.060, 0.012), "gi": Color(0.36, 0.17, 0.040)},
	"food.squashg2": {"cs": "cd_gourd", "tint": Vector3(0.085, 0.115, 0.038), "deep": Vector3(0.030, 0.046, 0.016), "gi": Color(0.085, 0.115, 0.038)},
	"food.squashb2": {"cs": "cd_gourd", "tint": Vector3(0.25, 0.28, 0.20), "deep": Vector3(0.10, 0.12, 0.080), "gi": Color(0.25, 0.28, 0.20)},
	"food.squash": {"cs": "cd_gourd", "tint": Vector3(0.44, 0.125, 0.016), "deep": Vector3(0.20, 0.044, 0.006), "gi": Color(0.44, 0.125, 0.016)},
	"food.squashg": {"cs": "cd_gourd", "tint": Vector3(0.030, 0.072, 0.034), "deep": Vector3(0.010, 0.028, 0.014), "gi": Color(0.030, 0.072, 0.034)},
	"food.marrow": {"lib": "ceramic.terracotta", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "93a062", "macro_k": 0.9, "nscale": 0.5, "rough_mul": 0.75, "spec": 0.35},
	"food.squashb": {"cs": "cd_gourd", "tint": Vector3(0.155, 0.255, 0.265), "deep": Vector3(0.060, 0.110, 0.120), "gi": Color(0.155, 0.255, 0.265)},
	"food.pist": {"lib": "plaster.white_stucco_02", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "9ab860", "macro_k": 0.0, "nscale": 0.4, "spec": 0.3},
	"food.white": {"lib": "plaster.white_stucco_02", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "f4ead8", "macro_k": 0.0, "nscale": 0.4, "spec": 0.35},
	"food.bread": {"lib": "earth.adobe.pale", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "b98649", "macro_k": 1.0, "nscale": 0.8, "spec": 0.16},
	"food.rind": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "4a7a22", "macro_k": 0.4, "nscale": 0.2, "rough_add": 0.2, "spec": 0.4},
	"food.melon": {"lib": "plaster.white_stucco_02", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "f0843a", "macro_k": 0.0, "nscale": 0.4, "rough_mul": 0.5, "spec": 0.5},
	"food.soup": {"lib": "ceramic.glaze", "tile": 0.5, "sat": 0.0, "norm": true, "tint": "b04a0c", "macro_k": 0.3, "nscale": 0.05, "spec": 0.6},
	"food.date": {"lib": "ceramic.glaze", "tile": 0.4, "sat": 0.0, "norm": true, "tint": "4a1e0c", "macro_k": 0.0, "nscale": 0.3, "rough_add": 0.15, "spec": 0.5},
	# lamps
	"g.oil": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.50, 0.17), "energy": 1.9, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"g.flame": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.62, 0.24), "energy": 6.0, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"g.amber": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.34, 0.05), "energy": 1.9, "tile": 0.5, "flick": 1.0, "lit": 1.0},      # stained lantern glass
	"g.rose": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.09, 0.30), "energy": 1.9, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"g.lime": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.50, 0.90, 0.07), "energy": 1.7, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"g.sky": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.12, 0.55, 1.0), "energy": 1.9, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"g.violet": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.42, 0.12, 1.0), "energy": 2.0, "tile": 0.5, "flick": 1.0, "lit": 1.0},
	"g.cove": {"s": "sn_glow", "lib": "plaster.white_stucco_02", "glow": Vector3(1.0, 0.56, 0.21), "energy": 0.95, "eve": 0.16, "tile": 1.6, "lit": 1.0},      # plaster with a lamp behind a lip
	"ph.back": {"cs": "cd_phial", "panel": 1.0, "energy": 0.44, "cast": false, "gi": Color(0.4, 0.38, 0.34), "emit": Color(1.0, 0.84, 0.64), "e": 0.06},      # the lamps behind the physicians' bottles, through milky glass
	"ph.syr": {"cs": "cd_phial", "panel": 1.0, "energy": 0.40, "apart": Vector2(0.80, 0.92), "cast": false, "gi": Color(0.4, 0.38, 0.34), "emit": Color(1.0, 0.84, 0.64), "e": 0.05},      # ... behind the syrups in the caves of ice,
	"ph.ice": {"cs": "cd_phial", "panel": 1.0, "cool": 1.0, "energy": 0.34, "apart": Vector2(1.10, 1.15), "cast": false, "gi": Color(0.4, 0.42, 0.44), "emit": Color(0.60, 0.86, 0.94), "e": 0.05},      # and there again behind sheets of ice
	"ph.gn": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.055, 0.3, 0.075), "cast": false, "gi": Color(0.01, 0.06, 0.02)}, "ph.am": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.8, 0.22, 0.018), "cast": false, "gi": Color(0.10, 0.04, 0.00)}, "ph.sk": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.016, 0.13, 0.46), "cast": false, "gi": Color(0.00, 0.02, 0.09)}, "ph.ro": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.52, 0.014, 0.022), "cast": false, "gi": Color(0.09, 0.00, 0.01)}, "ph.aq": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.035, 0.36, 0.29), "cast": false, "gi": Color(0.01, 0.07, 0.06)}, "ph.go": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.86, 0.48, 0.035), "cast": false, "gi": Color(0.11, 0.08, 0.01)}, "ph.vi": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.13, 0.022, 0.24), "cast": false, "gi": Color(0.04, 0.01, 0.07)}, "ph.wh": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.74, 0.8, 0.74), "cast": false, "gi": Color(0.10, 0.10, 0.10)}, "ph.dk": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.17, 0.05, 0.014), "cast": false, "gi": Color(0.02, 0.01, 0.00)},
	"ph.cl": {"cs": "cd_phial", "energy": 0.60, "cloudy": 1.0, "cast": false, "gi": Color(0.3, 0.27, 0.2)},
	"ph.gl": {"cs": "cd_clear", "tint": Vector3(0.20, 0.25, 0.20), "cast": false, "gi": Color(0, 0, 0)},      # a bottle's own glass, with nothing in it, before the same sheet
	# the syrups: what they let through of a lamp, which is yellow to begin with
	"ph.s0": {"cs": "cd_phial", "energy": 0.62, "stuff": Vector3(0.40, 0.022, 0.030), "cast": false, "gi": Color(0.07, 0.01, 0.01)}, "ph.s1": {"cs": "cd_phial", "energy": 0.56, "stuff": Vector3(0.74, 0.29, 0.055), "cast": false, "gi": Color(0.09, 0.04, 0.01)},
	"ph.s2": {"cs": "cd_phial", "energy": 0.54, "stuff": Vector3(0.76, 0.47, 0.115), "cast": false, "gi": Color(0.09, 0.06, 0.02)}, "ph.s3": {"cs": "cd_phial", "energy": 0.66, "stuff": Vector3(0.25, 0.31, 0.070), "cast": false, "gi": Color(0.03, 0.05, 0.01)},
	"ph.s4": {"cs": "cd_phial", "energy": 0.74, "stuff": Vector3(0.125, 0.30, 0.175), "cast": false, "gi": Color(0.02, 0.05, 0.03)}, "ph.s5": {"cs": "cd_phial", "energy": 0.90, "stuff": Vector3(0.055, 0.120, 0.25), "cast": false, "gi": Color(0.01, 0.02, 0.05)},
	"ph.s6": {"cs": "cd_phial", "energy": 0.95, "stuff": Vector3(0.155, 0.034, 0.150), "cast": false, "gi": Color(0.03, 0.01, 0.03)}, "ph.s7": {"cs": "cd_phial", "energy": 0.46, "stuff": Vector3(0.80, 0.74, 0.60), "cloudy": 0.18, "cast": false, "gi": Color(0.3, 0.3, 0.26)},
	# ... and what has lain in some of them since the summer: cherries, apricots, quinces, greengages, plums
	"ph.j0": {"cs": "cd_phial", "energy": 0.70, "stuff": Vector3(0.26, 0.030, 0.030), "lumps": 0.030, "cast": false, "gi": Color(0.05, 0.01, 0.01)}, "ph.j1": {"cs": "cd_phial", "energy": 0.60, "stuff": Vector3(0.66, 0.27, 0.060), "lumps": 0.058, "cast": false, "gi": Color(0.08, 0.04, 0.01)}, "ph.j2": {"cs": "cd_phial", "energy": 0.56, "stuff": Vector3(0.70, 0.40, 0.150), "lumps": 0.050, "cast": false, "gi": Color(0.08, 0.05, 0.02)},
	"ph.j3": {"cs": "cd_phial", "energy": 0.66, "stuff": Vector3(0.27, 0.29, 0.085), "lumps": 0.040, "cast": false, "gi": Color(0.03, 0.05, 0.01)}, "ph.j6": {"cs": "cd_phial", "energy": 0.90, "stuff": Vector3(0.150, 0.045, 0.095), "lumps": 0.046, "cast": false, "gi": Color(0.03, 0.01, 0.02)},
	"g.flask": {"cs": "cd_flask", "glow": Vector3(1.0, 0.38, 0.065), "hot": Vector3(1.0, 0.62, 0.24), "energy": 0.66, "lit": 0.10, "gi": Color(0.10, 0.05, 0.02), "emit": Color(0, 0, 0), "e": 0.0},      # through a shape cut out of plaster: gold leaf on the wall behind, and a lamp out of sight below
	"skin.s": {"cs": "cd_skins", "lib": "leather.polished", "gi": Color(0.36, 0.20, 0.07)},      # stamped leather, dyed with saffron and walnut, its flowers gilt
	"skin.o": {"cs": "cd_skins", "lib": "leather.polished", "hand": Vector2(-20.0, 0.3), "gi": Color(0.40, 0.23, 0.08)},      # (overhead, where nobody leans)
	"g.shape": {"cs": "cd_flask", "glow": Vector3(1.0, 0.40, 0.11), "hot": Vector3(1.0, 0.54, 0.20), "energy": 0.40, "reach": 0.40, "left": 0.020, "gi": Color(0.30, 0.13, 0.05), "e": 0.22},      # (the thickness of the plaster round a shape, with its lamp's light on it)
	"lutew": {"lib": "wood.timber", "tile": 0.55, "norm": true, "tint": "bd8c50", "sat": 0.55, "macro_k": 0.30, "nscale": 0.22, "rough_mul": 0.62, "rough_add": 0.10, "spec": 0.42},      # spruce, varnished, and forty years old: what the strings lie on
	"g.dice": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.72, 0.42), "energy": 0.95, "tile": 0.7, "lit": 1.0},      # a lamp inside a block of alabaster
	"g.moon": {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(0.74, 0.86, 1.0), "energy": 0.66, "tile": 0.8, "lit": 1.0, "eve": 0.02},      # an alabaster disc with a lamp behind it, once it is dark
	"g.egg": {"s": "sn_glow", "lib": "glass.frosted", "glow": Vector3(1.0, 0.955, 0.88), "energy": 3.0, "tile": 1.0, "rim": 0.9, "lit": 1.0, "eve": 0.05},      # the Dome's pearls: milk glass, put out by day
	"g.star": {"s": "sn_glow", "lib": "metal.steel.hammered", "glow": Vector3(0.52, 0.70, 1.0), "energy": 0.55, "tile": 0.5, "lit": 1.0},      # a lamp of pierced silver, seen from outside
	"g.coal": {"s": "sn_glow", "lib": "rock.wet.dark", "glow": Vector3(1.0, 0.115, 0.008), "energy": 0.62, "tile": 0.3, "flick": 1.0, "lit": 1.0},      # charcoal, not a log fire
	"g.dull": {"s": "sn_glow", "lib": "rock.wet.dark", "glow": Vector3(1.0, 0.13, 0.015), "energy": 0.20, "tile": 0.5, "flick": 0.7, "lit": 1.0},      # what is round the embers, and has grown hot itself
	"g.hearth": {"s": "sn_glow", "lib": "rock.wet.dark", "glow": Vector3(1.0, 0.15, 0.02), "energy": 0.75, "tile": 0.5, "flick": 0.8, "lit": 1.0, "near": Vector2(0.21, 0.02)},      # the back of a small fire: hot at its foot and black above
	"g.ember": {"s": "sn_glow", "lib": "rock.wet.dark", "glow": Vector3(1.0, 0.17, 0.03), "energy": 1.7, "tile": 0.7, "flick": 1.0, "lit": 1.0},
}

var suns: Array = []      # what the hour turns up and down: [material, its share, the lamp behind it(, is it lit an hour before the others)]
var dusks: Array = []     # and who wants to know by itself how near the evening is
var eves: Array = []      # windows seen from outside, lit from dusk to dawn: [material, its energy, the share of it left by day]
var _day := Vector3(1, 1, 1)


## a colour asked for by its number, taken apart (OKLab) and put together again with more or less of itself: `full` gives every stuff that has a colour at all a third more of it (greys,
## whites and blacks stay what they are, and so does what is strong already); otherwise it is held in, most in the pale and the middle ones, as it was for two days in December
static func _strength(hex: String, full: bool) -> String:
	var c := Color(hex).srgb_to_linear()
	var l := pow(0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b, 1.0 / 3.0)
	var m := pow(0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b, 1.0 / 3.0)
	var s := pow(0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b, 1.0 / 3.0)
	var L := 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
	var a := 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
	var b := 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
	var C := sqrt(a * a + b * b)
	var k := 1.0 + 0.36 * smoothstep(0.024, 0.060, C) * (1.0 - smoothstep(0.110, 0.175, C))
	if not full:
		var most := lerpf(0.125, 0.085, smoothstep(0.45, 0.90, L))
		k = (C if C < most * 0.6 else most * 0.6 + (C - most * 0.6) * 0.42) / maxf(C, 1e-5)
		L -= 0.030 * smoothstep(0.30, 0.60, L) * (1.0 - smoothstep(0.88, 0.97, L))
	a *= k
	b *= k
	l = pow(maxf(L + 0.3963377774 * a + 0.2158037573 * b, 0.0), 3.0)
	m = pow(maxf(L - 0.1055613458 * a - 0.0638541728 * b, 0.0), 3.0)
	s = pow(maxf(L - 0.0894841775 * a - 1.2914855480 * b, 0.0), 3.0)
	return Color(clampf(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s, 0.0, 1.0), clampf(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s, 0.0, 1.0),
		clampf(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s, 0.0, 1.0)).linear_to_srgb().to_html(false)


## the same stuff where it rains: cd_kit.gd asks for it in a zone that has no roof
func weathered(key: String) -> String:
	var cs := str(spec(key).get("cs", ""))
	if not sober or key.ends_with("~o") or not (cs == "cd_wall" or cs == "cd_brick"):
		return key
	var nm := key + "~o"
	if not added.has(nm):
		var s := spec(key).duplicate()
		if cs == "cd_brick":
			s["pour"] = 0.60
			s["gone"] = 0.05
			added[nm] = s
			return nm
		s["pour"] = maxf(float(s.get("pour", 0.0)), 0.34 if key.begins_with("pt.") else 0.30)
		s["flake"] = float(s.get("flake", 0.4)) + 0.05
		s["cloud"] = float(s.get("cloud", 0.6)) + 0.12
		s["nscale"] = float(s.get("nscale", 0.5)) * 1.35
		added[nm] = s
	return nm


var sober := KFxSwitch.on("cd_sober")
var full := KFxSwitch.on("cd_full")
var outside := false      # (set by cd_kit.gd while it builds what has no roof)


const COATS := [      # brown tabby; black; cream with a white front; grey with white feet; red tabby; of three colours
	{"own": 1.0, "gi": Color(0.16, 0.115, 0.075)},
	{"dark": Vector3(0.0095, 0.0085, 0.0085), "light": Vector3(0.032, 0.027, 0.024), "gi": Color(0.02, 0.018, 0.016)},
	{"dark": Vector3(0.33, 0.215, 0.115), "light": Vector3(0.55, 0.42, 0.27), "white": 0.60, "gi": Color(0.45, 0.36, 0.25)},
	{"dark": Vector3(0.050, 0.055, 0.063), "light": Vector3(0.165, 0.175, 0.190), "white": 0.80, "gi": Color(0.13, 0.13, 0.14)},
	{"dark": Vector3(0.21, 0.062, 0.015), "light": Vector3(0.54, 0.27, 0.10), "white": 0.90, "gi": Color(0.38, 0.17, 0.06)},
	{"dark": Vector3(0.23, 0.072, 0.018), "light": Vector3(0.54, 0.28, 0.11), "patches": 0.50, "white": 0.52, "gi": Color(0.28, 0.17, 0.10)}]


func spec(key: String) -> Dictionary:
	if added.has(key):
		return added[key]
	if key.begins_with("gl.") and (key.ends_with(".o") or key.ends_with(".e")):      # a coloured window from without: all but black by day, by night somebody's lamp behind it (.e: where
		var s := spec(key.left(-2)).duplicate()      # there is one before it is night)
		s["early"] = key.ends_with(".e")
		s["share"] = 0.045
		s["lamp"] = Vector3(1.0, 0.76, 0.50) * (1.25 if not key.begins_with("gl.wheel.") else 1.9)
		added[key] = s
		return s
	if CD.has(key):
		return CD[key]
	if SPEC.has(key):
		return SPEC[key]
	if key.begins_with("cat."):      # a cat's coat, "cat.<which>", and with an s behind it asleep (cd_cats.gd)
		var s: Dictionary = (COATS[int(key.substr(4, 1))] as Dictionary).duplicate()
		var on := not key.ends_with("s")
		s.merge({"cs": "cd_cat", "art": "cat_map" if on else "cat_shut", "asleep": 0.0 if on else 1.0})
		added[key] = s
		return s
	if key.begins_with("bk."):      # brick with glazed headers in it: "bk.<figure>" (tools/make_bricks.py), "bk.<figure>.r" of a redder clay, ".b" of a paler one
		var q := key.split(".")
		var c: Array = BRICK[q[2] if q.size() > 2 else ""]
		var s := {"cs": "cd_brick", "art": "br_" + q[1], "lib": "ceramic.terracotta", "clay": c[0], "clay2": c[1], "gi": c[2], "sunk": 1.0 if q[1].begins_with("u") else 0.0}
		added[key] = s
		return s
	if key.begins_with("laid."):      # a polished stone sawn into slabs and laid (shaders/cd_slabs.gdshader)
		var b := spec(key.substr(5))
		if not b.is_empty() and not b.has("cs") and not b.has("s"):
			var q := {"cs": "cd_slabs"}
			for k: String in ["lib", "tile", "tint", "norm", "gain", "sat", "calm", "rough_mul", "rough_add", "rough_min", "nscale", "spec", "gi"]:
				if b.has(k):
					q[k] = b[k]
			added[key] = q
			return q
		return b
	var d := key.find(".")
	if d > 0 and FAM.has(key.left(d)):
		var hue := key.substr(d + 1).get_slice(".", 0)
		var hex: String = hue.substr(1) if hue.begins_with("#") else str((OLD if not sober else HUES if full else MUTED).get(hue, ""))      # ("sd.#7a1420": any colour at all)
		if hex != "":
			var s: Dictionary = (FAM[key.left(d)] as Dictionary).duplicate()
			if s.has("glows"):
				var c: Vector3 = lin(hex)
				s["glow"] = c / maxf(0.02, maxf(c.x, maxf(c.y, c.z)))
				s.erase("glows")
			else:
				s["tint"] = hex if HUES.has(hue) or not sober else _strength(hex, full)
			if key.ends_with(".m"):      # matt
				s["rough_add"] = float(s.get("rough_add", 0.0)) + 0.3
			added[key] = s
			return s
	return {}


## a picture's key at the size it is laid: pic("pi.vase", 1.1, 2.3) (a carpet, a hanging, a window: the weave and the tesserae keep their own size)
func pic(key: String, w: float, h: float, more := {}) -> String:
	var nm := "%s@%d.%d%s" % [key, roundi(w * 100), roundi(h * 100), "" if more.is_empty() else str(more.hash())]
	if not added.has(nm):
		var s := spec(key).duplicate()
		s["size"] = Vector2(w, h)
		s.merge(more, true)
		added[nm] = s
	return nm


## a stuff like another but for a few things, under a name of its own
func like(nm: String, key: String, more: Dictionary) -> String:
	if not added.has(nm):
		added[nm] = spec(key).duplicate().merged(more, true)
	return nm


func load_all(keys: Array) -> void:
	var all := keys.duplicate()
	for key: String in keys:
		var libs: Variant = spec(key).get("libs", [])
		if libs is Dictionary:      # ({uniform: "stuff/picture"}: read when the shader is made)
			continue
		for l: String in libs:
			added["lib:" + l] = {"lib": l}
			all.append("lib:" + l)
	super(all)


## CD_TEX=2 (or 4, or 8) in the environment: every picture is taken half (a quarter, an eighth) as wide. For whoever has little memory; and for the drawings from far above
## (tools/draw_section.py), where nobody sees what a cloth is woven of, and its threads take as much room as the house
static var _less_by := maxi(0, roundi(log(maxf(1.0, float(OS.get_environment("CD_TEX")))) / log(2.0)))


static func _less(im: Image) -> Image:
	if im == null or _less_by == 0 or im.is_compressed() or not im.has_mipmaps() or mini(im.get_width(), im.get_height()) < 256:
		return im
	return Image.create_from_data(im.get_width() >> _less_by, im.get_height() >> _less_by, true, im.get_format(), im.get_data().slice(im.get_mipmap_offset(_less_by)))


func _read(p: String, kind: String) -> Image:
	return _less(super(p, kind))


func art(nm: String) -> Texture2D:
	var id := "art:" + nm
	if not _tex.has(id):
		var t: Texture2D = null
		for ext: String in [".jpg", ".png", ".webp"]:
			var p := ProjectSettings.globalize_path(ART + nm + ext)
			if FileAccess.file_exists(p):
				if nm.begins_with("sg_"):      # (lines in lime: one number)
					var im := Image.load_from_file(p)
					im.convert(Image.FORMAT_R8)
					im.generate_mipmaps()
					t = ImageTexture.create_from_image(_less(im))
				elif ext == ".jpg":
					var im := _read(p, "albedo")
					_avg[id] = _mean(im)
					t = ImageTexture.create_from_image(im)
				else:      # (a mask: three numbers, not a colour; a figure in brick: a glaze and whether it is there)
					var im := Image.load_from_file(p)
					im.convert(Image.FORMAT_RGBA8 if nm.left(3) in ["br_", "la_", "tr_"] else Image.FORMAT_RGB8)
					im.generate_mipmaps()
					t = ImageTexture.create_from_image(_less(im))
				break
		if t == null:
			push_error("cd_mats: no picture " + nm + " (godot/citadel/tools/make_art.py)")
		_tex[id] = t
	return _tex[id]


func mat(key: String) -> Material:
	if outside:
		key = weathered(key)
	if _m.has(key):
		return _m[key]
	var s := spec(key)
	if not s.has("cs"):
		var m := super(key)
		if s.get("norm", false) and m is ShaderMaterial:
			var a := avg(s["lib"])
			var l := maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722)
			(m as ShaderMaterial).set_shader_parameter("tint", lin(s["tint"]) * float(s.get("gain", 1.0)) / l)
		if s.has("eve"):
			eves.append([m, float(s["energy"]), float(s["eve"]), bool(s.get("soon", false))])
		return m
	var m := ShaderMaterial.new()
	m.resource_name = key
	m.shader = load(CS + str(s["cs"]) + ".gdshader")
	var pic_: Texture2D = art(s["art"]) if s.has("art") else null
	var lib: String = s.get("lib", "")
	match str(s["cs"]):
		"cd_notes":
			m.set_shader_parameter("alb", pic_)
			m.set_shader_parameter("grain", tex("plaster.white_stucco_02", "roughness"))
		"cd_knots":
			m.set_shader_parameter("alb", pic_)
		"cd_pic":
			m.set_shader_parameter("alb", pic_ if pic_ != null else tex(lib, "albedo"))
			m.set_shader_parameter("grain", tex("plaster.white_stucco_02", "roughness"))
		"cd_inlay":
			m.set_shader_parameter("mask", pic_)
			var L: Array = s["libs"]
			for j in 4:
				m.set_shader_parameter("alb%d" % j, tex(L[j], "albedo"))
			m.set_shader_parameter("rgh0", tex(L[0], "roughness"))
			var a := avg(L[0])
			m.set_shader_parameter("mean0", Vector3(a.r, a.g, a.b))
		"cd_river":
			var L: Array = s["libs"]
			m.set_shader_parameter("alb0", tex(L[0], "albedo"))
			m.set_shader_parameter("alb1", tex(L[1], "albedo"))
			m.set_shader_parameter("rgh0", tex(L[0], "roughness"))
			var a := avg(L[0])
			m.set_shader_parameter("mean0", Vector3(a.r, a.g, a.b))
		"cd_lay":
			m.set_shader_parameter("ink", _song())
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			var a := avg(lib)
			m.set_shader_parameter("mean_l", maxf(0.005, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
		"cd_ink", "cd_inkbare":
			m.set_shader_parameter("ink", _song())
			if s.has("vines"):
				m.set_shader_parameter("scroll", art("tr_vine"))
			m.set_shader_parameter("ground", tex(lib, "albedo"))
			var a := avg(lib)
			var l := maxf(0.02, (a.r + a.g + a.b) / 3.0)
			m.set_shader_parameter("tint", lin(s["tint"]) / l / 1.6)
		"cd_glass":
			m.set_shader_parameter("alb", pic_ if pic_ != null else tex(lib, "albedo"))
			if not (s.get("tint", "") is Vector3):      # (a tint given as three numbers is set below, as it is)
				m.set_shader_parameter("tint", lin(str(s.get("tint", "ffffff"))))
			m.set_shader_parameter("day", _day * float(s.get("share", 1.0)))
			suns.append([m, float(s.get("share", 1.0)), s.get("lamp", Vector3.ZERO), bool(s.get("early", false))])
		"cd_hang":
			m.set_shader_parameter("alb", pic_ if pic_ != null else tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex("cloth.rug.pile" if float(s.get("sway", 0.03)) == 0.0 and s.has("art") else "cloth.silk", "normal"))
			m.set_shader_parameter("weave", tex("cloth.rug.pile" if float(s.get("sway", 0.03)) == 0.0 and s.has("art") else "cloth.silk", "roughness"))
		"cd_leaf", "cd_jali":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
		"cd_wall":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			m.set_shader_parameter("rgh", tex(lib, "roughness"))
			var a := avg(lib)
			m.set_shader_parameter("mean_l", maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
			if full and s.has("tint"):      # (a dark colour wears down to its own older coats, not to a white wall)
				var t := lin(s["tint"])
				var deep := 1.0 - smoothstep(0.04, 0.32, t.dot(Vector3(0.2126, 0.7152, 0.0722)))
				m.set_shader_parameter("below", Vector3(0.50, 0.41, 0.30).lerp(t * 1.7 + Vector3(0.050, 0.042, 0.034), 0.80 * deep))
		"cd_brick":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("pat", pic_)
			var a := avg(lib)
			m.set_shader_parameter("mean_l", maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
			if not s.has("pour"):
				m.set_shader_parameter("pour", 0.0)
		"cd_round", "cd_boards", "cd_quilted", "cd_film", "cd_fruit", "cd_carved", "cd_pachy", "cd_pierced", "cd_pane", "cd_comb", "cd_geo", "cd_shroud", "cd_leafgold", "cd_salt", "cd_net", "cd_plank", "cd_boro", "cd_sugar", "cd_contour", "cd_layers", "cd_tide", "cd_dues", "cd_vats", "cd_ganch", "cd_dip", "cd_skins", "cd_fresco", "cd_flamed", "cd_alph", "cd_alphfig", "cd_tomes", "cd_relief", "cd_walkers", "cd_cry", "cd_shards", "cd_wipes", "cd_wet", "cd_evening", "cd_waiters":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			var a := avg(lib)
			m.set_shader_parameter("mean_l", maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
			if s["cs"] == "cd_skins":
				m.set_shader_parameter("pat", tex("cloth.brocade.damask", "albedo"))
			if s["cs"] in ["cd_tomes", "cd_cry"]:
				m.set_shader_parameter("song", art("sg_cry") if s["cs"] == "cd_cry" else _song())
		"cd_cat":
			m.set_shader_parameter("alb", pic_)
			m.set_shader_parameter("mask", art("cat_mask"))
			m.set_shader_parameter("nrm", art("cat_nrm"))
		"cd_graff", "cd_hands", "cd_two":
			m.set_shader_parameter("pat", pic_)
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			var a := avg(lib)
			m.set_shader_parameter("mean_l", maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
		"cd_opal":
			m.set_shader_parameter("grain", tex("stone.alabaster", "albedo"))
		"cd_ice", "cd_block", "cd_rime", "cd_hoar", "cd_rock", "cd_deadwood":
			for n: String in s["libs"]:
				var q := str(s["libs"][n]).split("/")
				m.set_shader_parameter(n, tex(q[0], q[1]))
		"cd_water":
			m.set_shader_parameter("bed", pic_ if pic_ != null else tex(lib, "albedo"))
		"cd_coin":
			m.set_shader_parameter("song", _song())
		"cd_slabs":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			m.set_shader_parameter("rgh", tex(lib, "roughness"))
			var a := avg(lib)
			m.set_shader_parameter("mean_c", Vector3(a.r, a.g, a.b))
			m.set_shader_parameter("mean_l", (a.r + a.g + a.b) / 3.0)
		"cd_chalk":
			m.set_shader_parameter("pic", art(s["art"]))
		"cd_page":
			m.set_shader_parameter("alb", tex(s["lib"], "albedo"))
			m.set_shader_parameter("lines_", art("sg_lines"))
			m.set_shader_parameter("words", art("fl_words"))
		"cd_flask", "cd_patina", "cd_phial", "cd_starcross", "cd_dusk", "cd_scale", "cd_plume", "cd_ware", "cd_foam", "cd_quill", "cd_nacre", "cd_tren", "cd_makie", "cd_sheesh", "cd_agate", "cd_cocoon", "cd_keel", "cd_keelnet", "cd_mussel", "cd_gourd":
			pass
		"cd_mosque":
			m.set_shader_parameter("alb", pic_)
		"cd_dye":
			m.set_shader_parameter("grain", tex(lib, "roughness"))
		"cd_paper", "cd_towel", "cd_lens", "cd_bottle", "cd_thin", "cd_hide", "cd_lily":
			if str(s["cs"]) == "cd_hide":
				m.set_shader_parameter("alb", pic_)
			m.set_shader_parameter("day", _day * float(s.get("share", 1.0)))
			suns.append([m, float(s.get("share", 1.0)), s.get("lamp", Vector3.ZERO)])
		"cd_drawn":
			if s.has("share"):
				m.set_shader_parameter("day", _day * float(s["share"]))
				suns.append([m, float(s["share"]), s.get("lamp", Vector3.ZERO)])
		"cd_lent":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
			var a := avg(lib)
			m.set_shader_parameter("mean_l", (a.r + a.g + a.b) / 3.0)
			m.set_shader_parameter("day", _day * float(s.get("share", 1.0)))
			suns.append([m, float(s.get("share", 1.0)), s.get("lamp", Vector3.ZERO)])
		"cd_year":
			m.set_shader_parameter("alb", tex(lib, "albedo"))
			m.set_shader_parameter("nrm", tex(lib, "normal"))
		"cd_rake":
			m.set_shader_parameter("lib", tex(lib, "albedo"))
			m.set_shader_parameter("lib_n", tex(lib, "normal"))
	if s["cs"] == "cd_dues":
		m.set_shader_parameter("dues", _dues())
	if s["cs"] == "cd_ganch":
		m.set_shader_parameter("pat", pic_)
	if s["cs"] == "cd_round":      # (two tables that it draws from: tools/make_round.py)
		m.set_shader_parameter("tab", pic_)
		m.set_shader_parameter("far_", art("sg_round"))
	if s["cs"] in ["cd_relief", "cd_walkers"]:
		m.set_shader_parameter("form", pic_)
		m.set_shader_parameter("dye", art(str(s["art"]) + "_dye"))
	if s["cs"] in ["cd_fresco", "cd_alphfig", "cd_waiters"]:
		m.set_shader_parameter("pic", pic_)
	for k: String in ["wash", "pay", "hours"]:      # (rows of colours)
		if s.has(k):
			var row := PackedVector3Array()
			for hex: String in s[k]:
				row.append(lin(hex))
			m.set_shader_parameter(k, row)
	for k: String in s:
		if k in ["cs", "art", "lib", "libs", "lit", "cast", "gi", "emit", "e", "gain", "both", "share", "lamp", "norm", "wash", "pay", "hours", "early"] or (k == "tint" and str(s["cs"]).begins_with("cd_ink")):
			continue
		m.set_shader_parameter(k, lin(s[k]) * float(s.get("gain", 1.0)) if s[k] is String else s[k])
	if s.has("eve"):
		eves.append([m, float(s["energy"]), float(s["eve"]), bool(s.get("soon", false))])
	if s.has("vines") and not KFxSwitch.on("cd_vine"):
		m.set_shader_parameter("vines", 0.0)
	if s["cs"] == "cd_slabs":
		var a := avg(lib)
		var t: Vector3 = lin(s["tint"]) if s.has("tint") else Vector3.ONE
		m.set_shader_parameter("tint", t * float(s.get("gain", 1.0)) / (maxf(0.02, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722) if s.get("norm", false) else 1.0))
	_m[key] = m
	return m


## the painted accounts: a column to each of the hundred and ninety-four years, a row to each of the eight dues: how high its band reaches (metres over the foot), and how that year's
## paint came out. A war in the thirty-seventh year (iron, and little else), a wedding in the sixty-second (silk), three dry years from the eighty-eighth, the opal mines from the
## fifty-seventh on, tea from the hundred and twelfth, thirty fat years from the hundred and twentieth; and in the last twenty-two the Dome is being built, and it shows.
func _dues() -> Texture2D:
	if not _tex.has("dues"):
		var n := 194
		var rng := RandomNumberGenerator.new()
		rng.seed = 1940
		var slow := FastNoiseLite.new()
		slow.seed = 41
		slow.frequency = 0.045
		var bump := func(i: int, at: float, wide: float) -> float: return exp(-pow((i - at) / wide, 2.0))
		var im := Image.create(n, 8, false, Image.FORMAT_RGF)
		var last := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0])
		for i in n:
			var t := i / float(n - 1)
			var war: float = bump.call(i, 39.0, 2.6)
			var dry: float = bump.call(i, 90.0, 2.4) + 0.55 * bump.call(i, 151.0, 1.6)
			var fat: float = smoothstep(116.0, 128.0, i) * (1.0 - smoothstep(146.0, 158.0, i))
			var now: float = smoothstep(170.0, 186.0, i)
			var y := 0.0
			for j in 8:
				var h: float = [0.62 + 0.34 * t, 0.13 + 0.07 * t, 0.26 + 0.30 * t, 0.34 + 0.10 * t, 0.20 + 0.32 * t, 0.26 + 0.48 * t, 0.46 * smoothstep(55.0, 74.0, i), 0.44 * smoothstep(110.0, 132.0, i)][j]
				h *= 1.0 + 0.85 * slow.get_noise_2d(i, j * 71.0)
				h *= 1.0 + rng.randf_range(-1.0, 1.0) * [0.12, 0.16, 0.13, 0.05, 0.12, 0.10, 0.20, 0.09][j]
				h *= 1.0 - war * [0.35, -2.6, 0.80, 0.30, 0.35, 0.70, 0.0, 0.0][j]
				h *= 1.0 - dry * [0.62, 0.1, 0.35, 0.0, 0.10, 0.45, 0.10, 0.60][j]
				h *= 1.0 + fat * [0.18, 0.05, 0.55, 0.05, 0.35, 0.50, 0.40, 0.35][j]
				h *= 1.0 - now * [0.30, -0.45, 0.10, 0.05, 0.62, 0.38, 0.25, 0.20][j]
				if j == 2 and i == 62:
					h += 0.95
				last[j] = maxf(0.0, h)
				y += last[j]
				im.set_pixel(i, j, Color(y, rng.randf_range(0.18, 0.82), 0.0))
		_tex["dues"] = ImageTexture.create_from_image(im)
	return _tex["dues"]


func _song() -> Texture2D:
	if not _tex.has("song"):
		var im := Image.load_from_file(ProjectSettings.globalize_path("res://citadel/data/song.png"))
		im.convert(Image.FORMAT_L8)
		im.generate_mipmaps()
		_tex["song"] = ImageTexture.create_from_image(im)
	return _tex["song"]


## the light on the other side of the stained glass: a colour times a strength; what is in the materials already follows
func daylight(c: Vector3) -> void:
	_day = c
	var lum_ := c.dot(Vector3(0.2126, 0.7152, 0.0722))
	var night := 1.0 - smoothstep(0.03, 0.30, lum_)
	var soon := 1.0 - smoothstep(0.46, 0.74, lum_)      # (the lamps of the steps: cd_steps.gd EVE)
	for q: Array in suns:
		(q[0] as ShaderMaterial).set_shader_parameter("day", c * float(q[1]) + (q[2] as Vector3) * (maxf(night, soon * 0.8) if q.size() > 3 and bool(q[3]) else night))
	for m: ShaderMaterial in dusks:
		m.set_shader_parameter("early", soon)
	for q: Array in eves:
		(q[0] as ShaderMaterial).set_shader_parameter("energy", float(q[1]) * lerpf(float(q[2]), 1.0, maxf(night, soon) if bool(q[3]) else night))


func casts(key: String) -> bool:
	var s := spec(key)
	return bool(s.get("cast", not s.has("lit") and str(s.get("cs", "")) != "cd_glass"))


func gi(key: String) -> StandardMaterial3D:
	if _gi.has(key):
		return _gi[key]
	var s := spec(key)
	if s.has("gi") or s.has("mat") or (s.has("lib") and not s.has("norm") and not s.has("art")):
		return super(key)
	var c := Color(0.5, 0.5, 0.5)
	if s.has("norm"):
		var t := lin(s["tint"]) * float(s.get("gain", 1.0))
		c = Color(minf(t.x, 0.9), minf(t.y, 0.9), minf(t.z, 0.9))
	elif s.has("art"):
		if str(s["cs"]) == "cd_inlay":
			c = avg((s["libs"] as Array)[0]).lerp(avg((s["libs"] as Array)[1]), 0.35)
		else:
			art(s["art"])
			c = _avg.get("art:" + str(s["art"]), c)
	c.a = 1.0
	var m := StandardMaterial3D.new()
	m.albedo_color = c.linear_to_srgb()
	_gi[key] = m
	return m
