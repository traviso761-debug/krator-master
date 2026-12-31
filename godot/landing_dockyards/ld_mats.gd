extends RefCounted
## THE LANDING DOCKYARDS & QUAY PBR MATERIAL PALETTE (2026-12-30).
## Tropical Af Rift-floor Lake Qiblai (+31 C, 1.970 atm) waterfront craft:
##   - Pale coral-limestone & sun-bleached limewash plaster reflecting brutal equatorial glare
##   - Massive rusticated river-basalt & wet tide-stained pier/drydock masonry
##   - Tarred Timbar rainforest hardwood ship-timbers, warm oiled teak & louvered cedar
##   - Verdigris copper lighthouse dome & bollards, forged iron crane/chains, burnished brass optics
##   - Unbleached lateen sail-canvas, raw hemp cordage, glistening black pine-pitch, saffron & indigo flags
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Tropical Coral-Limestone, Cut Sandstone, Wet River-Basalt & Section Poché
	m.call("add", "ld.lime",       {"lib": "stone.travertine",           "tile": 2.4, "tint": "e6d6b6", "sat": 0.78, "rough_add": 0.22, "nscale": 0.36, "spec": 0.14, "macro_k": 0.24, "gi": Color(0.52, 0.46, 0.36)})
	m.call("add", "ld.lime.d",     {"lib": "stone.sandstone.ashlar",     "tile": 2.2, "tint": "bfa682", "sat": 0.80, "rough_add": 0.22, "nscale": 0.46, "spec": 0.14, "macro_k": 0.28, "gi": Color(0.38, 0.32, 0.24)})
	m.call("add", "ld.plaster",    {"lib": "plaster.white_stucco_02",    "tile": 2.6, "tint": "f0e6d2", "sat": 0.65, "rough_add": 0.28, "rough_min": 0.76, "nscale": 0.24, "spec": 0.08, "gi": Color(0.58, 0.54, 0.46)})
	m.call("add", "ld.ochre",      {"lib": "plaster.ochre",              "tile": 2.2, "tint": "dca85c", "sat": 0.86, "rough_add": 0.24, "nscale": 0.32, "spec": 0.12, "gi": Color(0.46, 0.34, 0.18)})
	m.call("add", "ld.basalt",     {"lib": "stone.flag.basalt",          "tile": 2.4, "tint": "62686e", "sat": 0.48, "rough_add": 0.22, "nscale": 0.52, "macro_k": 0.30, "gi": Color(0.18, 0.19, 0.21)})
	m.call("add", "ld.basalt.d",   {"lib": "stone.ashlar.tuff",          "tile": 2.2, "tint": "42484e", "sat": 0.52, "rough_add": 0.24, "nscale": 0.56, "macro_k": 0.30, "gi": Color(0.11, 0.12, 0.14)})
	m.call("add", "ld.basalt.wet", {"lib": "stone.flag.basalt",          "tile": 2.2, "tint": "465258", "sat": 0.56, "rough_add": 0.14, "rough_min": 0.52, "nscale": 0.56, "spec": 0.28, "macro_k": 0.26, "gi": Color(0.11, 0.14, 0.15)})
	m.call("add", "ld.flag",       {"lib": "stone.flag.basalt",          "tile": 2.6, "tint": "8a867a", "sat": 0.55, "rough_add": 0.22, "nscale": 0.48, "macro_k": 0.26, "gi": Color(0.28, 0.27, 0.24)})
	m.call("add", "ld.brick",      {"lib": "brick.dark",                 "tile": 1.8, "tint": "b46648", "sat": 0.84, "rough_add": 0.22, "nscale": 0.52, "macro_k": 0.24, "gi": Color(0.36, 0.20, 0.14)})
	m.call("add", "ld.brick.d",    {"lib": "brick.dark",                 "tile": 1.8, "tint": "764a3a", "sat": 0.82, "rough_add": 0.24, "nscale": 0.52, "gi": Color(0.20, 0.12, 0.10)})
	m.call("add", "ld.poche",      {"both": true, "lib": "brick.dark",   "tile": 3.0, "tint": "25282d", "sat": 0.30, "rough_add": 0.30, "nscale": 0.38, "spec": 0.08, "gi": Color(0.04, 0.04, 0.05)})
	m.call("add", "ld.chalk",      {"lib": "stone.alabaster",            "tile": 1.0, "tint": "faf6ee", "sat": 0.18, "rough_add": 0.32, "nscale": 0.16, "spec": 0.08, "gi": Color(0.70, 0.68, 0.64)})

	# ---- Glazed Turquoise & Cobalt Xanadu Harbor Accents + Terracotta Roof Tiles
	m.call("add", "ld.kashi",      {"lib": "tile.kashi.teal_relief",     "tile": 1.4, "tint": "208290", "sat": 0.88, "rough_mul": 0.72, "rough_min": 0.48, "nscale": 0.32, "spec": 0.26, "gi": Color(0.08, 0.30, 0.34)})
	m.call("add", "ld.cobalt",     {"lib": "tile.muqarnas.turquoise",    "tile": 1.4, "tint": "2458a0", "sat": 0.90, "rough_mul": 0.68, "rough_min": 0.42, "nscale": 0.30, "gi": Color(0.08, 0.19, 0.36)})
	m.call("add", "ld.band",       {"lib": "band.xanadu.twig",           "tile": 1.2, "tint": "d4a654", "sat": 0.88, "rough_add": 0.16, "nscale": 0.34, "gi": Color(0.42, 0.32, 0.16)})
	m.call("add", "ld.roof.tile",  {"lib": "ceramic.terracotta",         "tile": 1.6, "tint": "b65b38", "sat": 0.88, "rough_add": 0.20, "nscale": 0.46, "gi": Color(0.36, 0.18, 0.10)})
	m.call("add", "ld.terra",      {"lib": "ceramic.terracotta",         "tile": 1.5, "tint": "c26e44", "sat": 0.88, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.38, 0.22, 0.13)})
	m.call("add", "ld.celadon",    {"lib": "ceramic.celadon.glazed",     "tile": 1.6, "tint": "8ec4b8", "sat": 0.86, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.22, "gi": Color(0.26, 0.40, 0.36)})

	# ---- Timbar Rainforest Hardwoods, Tarred Ship-Hull Timber, Teak, Cedar & Fresh Planed Strakes
	m.call("add", "ld.timbar",     {"lib": "wood.plank.smoked",          "tile": 2.2, "tint": "644834", "sat": 0.78, "rough_add": 0.20, "nscale": 0.44, "gi": Color(0.20, 0.14, 0.10)})
	m.call("add", "ld.tarwood",    {"lib": "wood.plank.smoked",          "tile": 2.0, "tint": "382c24", "sat": 0.58, "rough_add": 0.16, "rough_min": 0.42, "nscale": 0.44, "spec": 0.32, "gi": Color(0.10, 0.08, 0.07)})
	m.call("add", "ld.teak",       {"lib": "wood.mahogany",              "tile": 2.2, "tint": "965e38", "sat": 0.84, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.32, 0.20, 0.12)})
	m.call("add", "ld.oak",        {"lib": "wood.oak.coopered",          "tile": 2.0, "tint": "ad7a4a", "sat": 0.84, "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.35, 0.24, 0.14)})
	m.call("add", "ld.pine",       {"lib": "wood.softwood",              "tile": 1.8, "tint": "cfa46e", "sat": 0.82, "rough_add": 0.18, "nscale": 0.34, "gi": Color(0.44, 0.34, 0.20)})
	m.call("add", "ld.carv.w",     {"lib": "wood.carved.reddish",        "tile": 1.5, "tint": "8a4c32", "sat": 0.84, "rough_add": 0.16, "nscale": 0.44, "gi": Color(0.28, 0.15, 0.10)})
	m.call("add", "ld.pitch",      {"lib": "stone.obsidian",             "tile": 1.2, "tint": "141210", "sat": 0.30, "rough_mul": 0.22, "rough_min": 0.08, "nscale": 0.18, "spec": 0.88, "gi": Color(0.03, 0.03, 0.03)})

	# ---- Naval & Bullion Metals: Verdigris Copper, Forged Iron Crane, Burnished Brass Optics, Qud Gold
	m.call("add", "ld.iron",       {"lib": "metal.iron.pitted",          "tile": 1.4, "metal": 0.68, "tint": "5a6068", "rough_mul": 0.74, "rough_min": 0.42, "nscale": 0.42, "gi": Color(0.16, 0.17, 0.18)})
	m.call("add", "ld.steel",      {"lib": "metal.steel.hammered",       "tile": 1.4, "metal": 0.76, "tint": "828b94", "rough_mul": 0.62, "rough_min": 0.34, "nscale": 0.32, "gi": Color(0.24, 0.26, 0.28)})
	m.call("add", "ld.brass",      {"lib": "metal.brass.burnished",      "tile": 1.4, "metal": 0.74, "tint": "deb454", "sat": 0.90, "rough_mul": 0.56, "rough_min": 0.30, "nscale": 0.24, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "ld.gilt",       {"lib": "metal.gilt.leaf",            "tile": 1.2, "metal": 0.84, "tint": "f4cc58", "sat": 0.94, "rough_mul": 0.48, "rough_min": 0.24, "nscale": 0.20, "gi": Color(0.56, 0.44, 0.16)})
	m.call("add", "ld.bronze",     {"lib": "metal.brass.burnished",      "tile": 1.4, "metal": 0.70, "tint": "b4884c", "sat": 0.82, "rough_mul": 0.64, "rough_min": 0.34, "nscale": 0.28, "gi": Color(0.34, 0.26, 0.15)})
	m.call("add", "ld.bronze.d",   {"lib": "metal.steel.hammered",       "tile": 1.6, "metal": 0.64, "tint": "765e44", "sat": 0.72, "rough_mul": 0.66, "rough_min": 0.36, "nscale": 0.26, "gi": Color(0.24, 0.18, 0.13)})
	m.call("add", "ld.verdigris",  {"both": true, "lib": "metal.bronze.verdigris", "tile": 1.8, "metal": 0.46, "tint": "549886", "sat": 0.86, "rough_mul": 0.70, "rough_min": 0.38, "nscale": 0.34, "gi": Color(0.16, 0.32, 0.28)})
	m.call("add", "ld.copper",     {"lib": "metal.copper.mantra",        "tile": 1.2, "metal": 0.76, "tint": "d6804a", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.28, "nscale": 0.32, "gi": Color(0.44, 0.24, 0.12)})
	m.call("add", "ld.drum",       {"lib": "metal.plate.riveted.painted","tile": 1.2, "metal": 0.58, "tint": "3e5258", "sat": 0.68, "rough_mul": 0.68, "rough_min": 0.36, "nscale": 0.36, "gi": Color(0.13, 0.17, 0.18)})

	# ---- Sailcloth, Hemp Cordage, Trade Sacks, Banners, Rugs & Parchment
	m.call("add", "ld.sail",       {"both": true, "lib": "cloth.cotton.muslin",      "tile": 1.8, "tint": "ede2c6", "sat": 0.72, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.54, 0.50, 0.42)})
	m.call("add", "ld.awning",     {"both": true, "lib": "cloth.canvas.striped",     "tile": 1.4, "tint": "d8b47c", "sat": 0.84, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.46, 0.38, 0.24)})
	m.call("add", "ld.rope",       {"lib": "reed.mat.woven",             "tile": 0.8, "tint": "c4a46c", "sat": 0.84, "rough_add": 0.28, "nscale": 0.58, "spec": 0.12, "gi": Color(0.38, 0.30, 0.18)})
	m.call("add", "ld.sack",       {"lib": "cloth.linen.stained_apron",  "tile": 1.2, "tint": "bca278", "sat": 0.78, "rough_add": 0.30, "spec": 0.10, "gi": Color(0.36, 0.30, 0.20)})
	m.call("add", "ld.saffron",    {"both": true, "lib": "cloth.brocade.damask",     "tile": 1.4, "tint": "e49824", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.48, 0.32, 0.08)})
	m.call("add", "ld.crimson",    {"both": true, "lib": "cloth.brocade.damask",     "tile": 1.4, "tint": "a82e28", "sat": 0.92, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.34, 0.09, 0.08)})
	m.call("add", "ld.teal.flag",  {"both": true, "lib": "cloth.brocade.damask",     "tile": 1.4, "tint": "1e7c8a", "sat": 0.92, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.06, 0.26, 0.30)})
	m.call("add", "ld.indigo",     {"both": true, "lib": "cloth.velvet",             "tile": 1.4, "tint": "223268", "sat": 0.90, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.07, 0.11, 0.22)})
	m.call("add", "ld.rug",        {"lib": "cloth.rug.temple",           "tile": 1.5, "tint": "a83c32", "sat": 0.88, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.34, 0.12, 0.10)})
	m.call("add", "ld.parch",      {"lib": "paper.parchment",            "tile": 1.2, "tint": "ead8b0", "sat": 0.78, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.46, 0.36)})
	m.call("add", "ld.salt",       {"lib": "stone.alabaster",            "tile": 1.2, "tint": "f0eee6", "sat": 0.35, "rough_add": 0.22, "nscale": 0.22, "gi": Color(0.58, 0.57, 0.54)})
	m.call("add", "ld.opal",       {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic", "glow": Vector3(0.42, 0.94, 0.96), "energy": 1.45, "tile": 1.0, "rim": 0.72, "lit": 1.0})

	# ---- Tropical Af Flora, Palms, Rainforest Canopies, Draft Oxen, Coastal Hills & Lake Qiblai
	m.call("add", "ld.bark",       {"lib": "bark.bark015",               "tile": 1.6, "tint": "644c36", "sat": 0.82, "rough_add": 0.26, "nscale": 0.56, "gi": Color(0.18, 0.13, 0.09)})
	m.call("add", "ld.palm",       {"lib": "ground.moss001",             "tile": 1.6, "tint": "387634", "sat": 0.92, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.11, 0.24, 0.10)})
	m.call("add", "ld.palm.d",     {"lib": "ground.moss001",             "tile": 1.6, "tint": "225422", "sat": 0.90, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.08, 0.18, 0.08)})
	m.call("add", "ld.foliage.a",  {"lib": "ground.moss001",             "tile": 2.4, "tint": "285e2a", "sat": 0.88, "rough_add": 0.30, "spec": 0.10, "gi": Color(0.08, 0.19, 0.09)})
	m.call("add", "ld.foliage.b",  {"lib": "ground.moss001",             "tile": 2.4, "tint": "467e32", "sat": 0.90, "rough_add": 0.28, "spec": 0.10, "gi": Color(0.14, 0.25, 0.10)})
	m.call("add", "ld.foliage.c",  {"lib": "ground.turf.native",         "tile": 2.4, "tint": "1c4624", "sat": 0.86, "rough_add": 0.32, "spec": 0.08, "gi": Color(0.06, 0.15, 0.08)})
	m.call("add", "ld.ox.hide",    {"lib": "bark.bark015",               "tile": 1.4, "tint": "6e442c", "sat": 0.84, "rough_add": 0.28, "nscale": 0.32, "spec": 0.12, "gi": Color(0.22, 0.14, 0.09)})
	m.call("add", "ld.horn",       {"lib": "stone.alabaster",            "tile": 1.0, "tint": "dcd0b4", "sat": 0.50, "rough_add": 0.16, "nscale": 0.18, "gi": Color(0.46, 0.43, 0.36)})
	m.call("add", "ld.turf",       {"lib": "ground.turf.native",         "tile": 3.2, "tint": "466e36", "sat": 0.86, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12, "gi": Color(0.14, 0.22, 0.10)})
	m.call("add", "ld.sand",       {"lib": "plaster.ochre",              "tile": 2.4, "tint": "c8ad7c", "sat": 0.74, "rough_add": 0.30, "nscale": 0.40, "spec": 0.10, "gi": Color(0.38, 0.32, 0.22)})
	m.call("add", "ld.hill",       {"lib": "ground.turf.native",         "tile": 7.0, "tint": "346036", "sat": 0.82, "rough_add": 0.34, "nscale": 0.44, "spec": 0.08, "gi": Color(0.11, 0.20, 0.11)})
	m.call("add", "ld.hill.far",   {"lib": "ground.turf.native",         "tile": 9.0, "tint": "4e7478", "sat": 0.50, "rough_add": 0.38, "nscale": 0.30, "spec": 0.06, "gi": Color(0.15, 0.23, 0.25)})
	m.call("add", "ld.lake",       {"lib": "stone.basalt.polished",      "tile": 14.0,"tint": "16546a", "sat": 0.88, "rough_mul": 0.34, "rough_min": 0.18, "nscale": 0.24, "spec": 0.68, "gi": Color(0.05, 0.18, 0.23)})
	m.call("add", "ld.water.pool", {"lib": "stone.basalt.polished",      "tile": 2.4, "metal": 0.26, "tint": "146474", "sat": 0.90, "rough_mul": 0.20, "rough_min": 0.10, "nscale": 0.22, "spec": 0.88, "gi": Color(0.05, 0.22, 0.26)})

	# ---- Luminescent Harbor Signals: Fresnel Beacon, Amber Oil Lanterns, Pitch Hearth, Smuggler Blue Glass
	m.call("add", "ld.glow.fire",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.66, 0.22), "energy": 2.80, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "ld.glow.beacon",{"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.82, 0.38), "energy": 4.80, "tile": 1.0, "rim": 0.72, "lit": 1.0})
	m.call("add", "ld.ember",      {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.32, 0.04), "energy": 3.40, "tile": 1.2, "rim": 0.48, "lit": 1.0})
	m.call("add", "ld.glow.blue",  {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.18, 0.68, 1.00), "energy": 2.35, "tile": 1.2, "rim": 0.68, "lit": 1.0})
	m.call("add", "ld.glass.clear",{"both": true, "lib": "glass.frosted",                          "tint": "c6e2e4", "rough_mul": 0.18, "rough_min": 0.06, "alpha": 0.22, "spec": 0.72, "cast": false})
	m.call("add", "ld.steam",      {"both": true, "lib": "cloth.cotton.muslin",                    "tint": "f4f8fa", "rough_add": 0.32, "alpha": 0.36, "spec": 0.04, "cast": false})
