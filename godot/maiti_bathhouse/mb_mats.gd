extends RefCounted
## MĀITI-PHĀUNTAN HERO BATHHOUSE & ARISTOCRATIC RETREAT MATERIALS (2026-12-30).
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).
## Palette: Cream opaline sinter, wet Lake Erehwon basalt, turquoise & cobalt muqarnas hammam
## tilework, gold-veined travertine & Calacatta marble, rosewood mashrabiya, scarlet-saffron suzani
## silk, burnished copper manifolds, pale alabaster White Lily sanctuary, and crystalline yellow sulfur.

static func add_all(m: RefCounted) -> void:
	# ---- Opaline Sinter, Travertine, Calacatta Marble & Readable Lake Erehwon Basalt
	m.call("add", "mb.sinter",     {"lib": "stone.travertine",      "tile": 2.2, "tint": "e8dcc4", "sat": 0.72, "rough_add": 0.34, "spec": 0.14, "nscale": 0.42, "macro_k": 0.28, "gi": Color(0.54, 0.48, 0.38)})
	m.call("add", "mb.sinter.wet", {"lib": "stone.travertine",      "tile": 1.8, "tint": "d4c49c", "sat": 0.78, "rough_mul": 0.48, "rough_min": 0.16, "nscale": 0.36, "macro_k": 0.24, "gi": Color(0.46, 0.40, 0.30)})
	m.call("add", "mb.trav",       {"lib": "stone.marble.calacatta","tile": 1.8, "tint": "eae0c6", "sat": 0.70, "rough_mul": 0.56, "rough_min": 0.22, "nscale": 0.26, "macro_k": 0.18, "gi": Color(0.54, 0.48, 0.38)})
	m.call("add", "mb.marble",     {"lib": "stone.marble.ashlar",   "tile": 2.0, "tint": "e8e2d6", "sat": 0.54, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.28, "macro_k": 0.20, "gi": Color(0.52, 0.50, 0.44)})
	m.call("add", "mb.marble.d",   {"lib": "stone.marble.black",    "tile": 1.8, "tint": "525860", "sat": 0.42, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.32, "macro_k": 0.22, "gi": Color(0.18, 0.20, 0.22)})
	m.call("add", "mb.pietra",     {"lib": "stone.pietra-dura",     "tile": 1.4, "tint": "dcd4c4", "sat": 0.85, "rough_mul": 0.55, "rough_min": 0.20, "nscale": 0.24, "gi": Color(0.46, 0.44, 0.38)})
	m.call("add", "mb.basalt",     {"lib": "stone.flag.basalt",     "tile": 2.4, "tint": "6e747c", "sat": 0.44, "rough_add": 0.18, "nscale": 0.58, "macro_k": 0.32, "gi": Color(0.22, 0.24, 0.26)})
	m.call("add", "mb.basalt.d",   {"both": true, "lib": "stone.flag.basalt", "tile": 1.8, "tint": "5c646e", "sat": 0.40, "rough_add": 0.26, "nscale": 0.62, "macro_k": 0.34, "spec": 0.22, "gi": Color(0.18, 0.20, 0.22)})
	m.call("add", "mb.sandstone",  {"lib": "stone.sandstone.ashlar","tile": 2.4, "tint": "d4b890", "sat": 0.82, "rough_add": 0.14, "nscale": 0.46, "macro_k": 0.28, "gi": Color(0.46, 0.38, 0.28)})
	m.call("add", "mb.brick",      {"lib": "brick.hazarbaf.buff_rose","tile": 2.2, "tint": "cca080", "sat": 0.84, "rough_add": 0.16, "nscale": 0.48, "macro_k": 0.26, "gi": Color(0.44, 0.32, 0.24)})
	m.call("add", "mb.plaster",    {"lib": "plaster.white_stucco_02","tile": 2.2, "tint": "ebe2d2", "sat": 0.62, "rough_add": 0.18, "nscale": 0.24, "gi": Color(0.54, 0.50, 0.44)})
	m.call("add", "mb.poche",      {"both": true, "lib": "brick.dark", "tile": 3.0, "tint": "24282e", "sat": 0.30, "rough_add": 0.34, "nscale": 0.36, "spec": 0.08, "gi": Color(0.04, 0.05, 0.06)})

	# ---- Turquoise, Cobalt, Bannai & Celadon Glazed Xanadu Hammam Tilework
	m.call("add", "mb.turq",       {"both": true, "lib": "tile.muqarnas.turquoise","tile": 1.6, "tint": "38a4aa", "sat": 0.94, "rough_mul": 0.72, "rough_min": 0.32, "nscale": 0.36, "macro_k": 0.16, "gi": Color(0.12, 0.38, 0.40)})
	m.call("add", "mb.kashi",      {"both": true, "lib": "tile.kashi.teal_relief", "tile": 1.4, "tint": "268092", "sat": 0.94, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.38, "macro_k": 0.16, "gi": Color(0.08, 0.28, 0.34)})
	m.call("add", "mb.bannai",     {"both": true, "lib": "tile.dome.bannai",       "tile": 1.8, "tint": "469ca0", "sat": 0.90, "rough_mul": 0.66, "rough_min": 0.26, "nscale": 0.32, "macro_k": 0.18, "gi": Color(0.16, 0.36, 0.38)})
	m.call("add", "mb.celadon",    {"lib": "ceramic.celadon.glazed", "tile": 1.6, "tint": "8ec0b0", "sat": 0.86, "rough_mul": 0.66, "rough_min": 0.28, "nscale": 0.22, "gi": Color(0.28, 0.42, 0.38)})
	m.call("add", "mb.alabaster",  {"lib": "stone.alabaster",        "tile": 2.0, "tint": "ece8dc", "sat": 0.42, "rough_mul": 0.76, "rough_min": 0.34, "nscale": 0.18, "gi": Color(0.56, 0.54, 0.48)})
	m.call("add", "mb.jade",       {"lib": "stone.nephrite",         "tile": 1.4, "tint": "247450", "sat": 0.94, "rough_mul": 0.54, "rough_min": 0.20, "nscale": 0.22, "gi": Color(0.09, 0.30, 0.18)})
	m.call("add", "mb.terra",      {"lib": "ceramic.terracotta",     "tile": 1.4, "tint": "bc6642", "sat": 0.88, "rough_add": 0.14, "nscale": 0.38, "gi": Color(0.38, 0.20, 0.12)})

	# ---- Timber, Carved Rosewood Mashrabiya, Silk Suzani & Court Textiles
	m.call("add", "mb.cedar",      {"lib": "wood.cedar.moorish",     "tile": 2.0, "tint": "684028", "sat": 0.84, "rough_add": 0.16, "nscale": 0.42, "gi": Color(0.22, 0.13, 0.08)})
	m.call("add", "mb.rosewood",   {"lib": "wood.carved.reddish",    "tile": 1.5, "tint": "763424", "sat": 0.88, "rough_add": 0.12, "nscale": 0.46, "gi": Color(0.24, 0.11, 0.07)})
	m.call("add", "mb.mahogany",   {"both": true, "lib": "wood.mahogany",          "tile": 1.8, "tint": "5c3020", "sat": 0.84, "rough_add": 0.12, "nscale": 0.34, "gi": Color(0.18, 0.10, 0.06)})
	m.call("add", "mb.plank",      {"both": true, "lib": "wood.oak.coopered",      "tile": 2.2, "tint": "886240", "sat": 0.80, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.28, 0.19, 0.12)})
	m.call("add", "mb.beam",       {"both": true, "lib": "wood.plank.smoked",      "tile": 2.2, "tint": "543824", "sat": 0.78, "rough_add": 0.18, "nscale": 0.40, "gi": Color(0.16, 0.11, 0.07)})
	m.call("add", "mb.bark",       {"lib": "wood.plank.smoked",      "tile": 1.2, "tint": "463426", "sat": 0.65, "rough_add": 0.34, "nscale": 0.65, "spec": 0.08, "gi": Color(0.12, 0.09, 0.06)})
	m.call("add", "mb.silk.red",   {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "b4302c", "sat": 0.94, "rough_add": 0.18, "spec": 0.18, "gi": Color(0.36, 0.10, 0.09)})
	m.call("add", "mb.silk.gold",  {"both": true, "lib": "cloth.damask.maze",    "tile": 1.4, "tint": "dc9e38", "sat": 0.92, "rough_add": 0.18, "spec": 0.18, "gi": Color(0.46, 0.32, 0.10)})
	m.call("add", "mb.silk.teal",  {"both": true, "lib": "cloth.velvet",         "tile": 1.4, "tint": "227874", "sat": 0.90, "rough_add": 0.18, "spec": 0.16, "gi": Color(0.08, 0.28, 0.26)})
	m.call("add", "mb.rug",        {"lib": "cloth.rug.temple",       "tile": 1.5, "tint": "a83e32", "sat": 0.88, "rough_add": 0.26, "nscale": 0.30, "spec": 0.10, "gi": Color(0.34, 0.13, 0.10)})
	m.call("add", "mb.linen",      {"both": true, "lib": "cloth.cotton.muslin",  "tile": 1.4, "tint": "ece6da", "sat": 0.65, "rough_add": 0.22, "spec": 0.12, "gi": Color(0.50, 0.48, 0.44)})
	m.call("add", "mb.canvas",     {"both": true, "lib": "cloth.canvas.striped", "tile": 0.9, "tint": "d4a468", "sat": 0.86, "rough_add": 0.22, "spec": 0.12, "gi": Color(0.44, 0.32, 0.18)})

	# ---- Metals: Burnished Copper, Verdigris Dome Roofs, Brass, Gilt Leaf & Iron (double-sided for clean section cuts!)
	m.call("add", "mb.copper",     {"both": true, "lib": "metal.copper.mantra",       "tile": 1.2, "metal": 0.92, "tint": "da8650", "sat": 0.92, "rough_mul": 0.54, "rough_min": 0.22, "nscale": 0.34, "gi": Color(0.46, 0.26, 0.14)})
	m.call("add", "mb.verdigris",  {"both": true, "lib": "metal.bronze.verdigris",    "tile": 1.8, "metal": 0.62, "tint": "5c9c8c", "sat": 0.84, "rough_mul": 0.68, "rough_min": 0.30, "nscale": 0.32, "gi": Color(0.18, 0.32, 0.28)})
	m.call("add", "mb.brass",      {"both": true, "lib": "metal.brass.burnished",     "tile": 1.4, "metal": 0.90, "tint": "d6b052", "sat": 0.88, "rough_mul": 0.56, "rough_min": 0.24, "nscale": 0.28, "gi": Color(0.44, 0.34, 0.14)})
	m.call("add", "mb.bronze.d",   {"both": true, "lib": "metal.bronze.black.inlaid", "tile": 1.2, "metal": 0.88, "tint": "4a443c", "rough_mul": 0.66, "rough_min": 0.30, "nscale": 0.34, "gi": Color(0.14, 0.12, 0.10)})
	m.call("add", "mb.gilt",       {"both": true, "lib": "metal.gilt.leaf",           "tile": 1.2, "metal": 0.94, "tint": "e8c254", "sat": 0.92, "rough_mul": 0.48, "rough_min": 0.20, "nscale": 0.24, "gi": Color(0.52, 0.42, 0.16)})
	m.call("add", "mb.iron",       {"both": true, "lib": "metal.iron.pitted",         "tile": 1.4, "metal": 0.86, "tint": "50565c", "rough_mul": 0.74, "rough_min": 0.34, "nscale": 0.42, "gi": Color(0.14, 0.15, 0.16)})

	# ---- Subtropical Erehwon Hills, Cypress Foliage & Crystalline Yellow Sulfur
	m.call("add", "mb.turf",       {"lib": "ground.turf.native",   "tile": 3.2, "tint": "4e7e46", "sat": 0.86, "rough_add": 0.28, "nscale": 0.50, "spec": 0.12, "gi": Color(0.14, 0.26, 0.13)})
	m.call("add", "mb.hill",       {"lib": "ground.turf.native",   "tile": 5.2, "tint": "5a7c4e", "sat": 0.80, "rough_add": 0.30, "nscale": 0.48, "spec": 0.10, "gi": Color(0.16, 0.24, 0.14)})
	m.call("add", "mb.crag",       {"both": true, "lib": "stone.flag.basalt", "tile": 6.4, "tint": "666c74", "sat": 0.48, "rough_add": 0.32, "nscale": 0.58, "spec": 0.12, "gi": Color(0.16, 0.18, 0.20)})
	m.call("add", "mb.leaf",       {"lib": "ground.moss001",       "tile": 1.4, "tint": "366c3e", "sat": 0.88, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.10, 0.22, 0.12)})
	m.call("add", "mb.sulfur",     {"lib": "stone.alabaster",      "tile": 1.5, "tint": "e8d43c", "sat": 0.96, "rough_add": 0.22, "nscale": 0.54, "spec": 0.18, "gi": Color(0.50, 0.44, 0.10)})

	# ---- Lake Erehwon Water, Translucent Glossy Thermal Mineral Pools, Steam & 3-Tier Luminescence
	m.call("add", "mb.lake",        {"both": true, "lib": "plaster.white_stucco_02","tile": 3.6, "tint": "1a6480", "sat": 0.92, "rough_mul": 0.18, "rough_min": 0.06, "spec": 0.82, "nscale": 0.24, "gi": Color(0.08, 0.26, 0.34)})
	m.call("add", "mb.lake.deep",   {"both": true, "lib": "stone.marble.black",     "tile": 4.8, "tint": "103c52", "sat": 0.88, "rough_add": 0.14, "nscale": 0.28, "spec": 0.24, "gi": Color(0.04, 0.14, 0.20)})
	m.call("add", "mb.water.pool",  {"both": true, "lib": "plaster.white_stucco_02", "tint": "16aca4", "sat": 0.96, "rough_mul": 0.12, "rough_min": 0.05, "alpha": 0.56, "spec": 0.88, "nscale": 0.18, "cast": false})
	m.call("add", "mb.water.cure",  {"both": true, "lib": "plaster.white_stucco_02", "tint": "5cb898", "sat": 0.90, "rough_mul": 0.14, "rough_min": 0.06, "alpha": 0.58, "spec": 0.84, "nscale": 0.20, "cast": false})
	m.call("add", "mb.water.rose",  {"both": true, "lib": "plaster.white_stucco_02", "tint": "127e60", "sat": 0.96, "rough_mul": 0.12, "rough_min": 0.05, "alpha": 0.58, "spec": 0.84, "nscale": 0.18, "cast": false})
	m.call("add", "mb.water.cold",  {"both": true, "lib": "plaster.white_stucco_02", "tint": "1864b0", "sat": 0.94, "rough_mul": 0.12, "rough_min": 0.05, "alpha": 0.60, "spec": 0.86, "nscale": 0.18, "cast": false})
	m.call("add", "mb.water.jet",   {"both": true, "lib": "glass.frosted",           "tint": "d4f8fc", "rough_mul": 0.14, "rough_min": 0.05, "alpha": 0.36, "spec": 0.82, "cast": false})
	m.call("add", "mb.steam",       {"both": true, "lib": "glass.frosted",           "tint": "eef7f7", "rough_mul": 0.90, "rough_min": 0.75, "alpha": 0.13, "spec": 0.06, "cast": false})
	m.call("add", "mb.glass.clear", {"both": true, "lib": "glass.frosted",           "tint": "b4dce0", "rough_mul": 0.22, "rough_min": 0.08, "alpha": 0.26, "spec": 0.65, "cast": false})
	m.call("add", "mb.glow.sun",    {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(1.00, 0.92, 0.70), "energy": 2.35, "tile": 1.4, "rim": 0.45, "lit": 1.0})
	m.call("add", "mb.glow.amber",  {"both": true, "s": "sn_glow", "lib": "stone.alabaster",        "glow": Vector3(1.00, 0.62, 0.22), "energy": 1.90, "tile": 1.2, "rim": 0.48, "lit": 1.0})
	m.call("add", "mb.glow.lily",   {"both": true, "s": "sn_glow", "lib": "stone.alabaster",        "glow": Vector3(0.92, 0.96, 0.90), "energy": 1.55, "tile": 1.2, "rim": 0.42, "lit": 1.0})
	m.call("add", "mb.glow.flue",   {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.34, 0.05), "energy": 2.35, "tile": 1.4, "rim": 0.35, "lit": 1.0})
	m.call("add", "mb.glow.sulfur", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.76, 0.96, 0.24), "energy": 1.50, "tile": 1.4, "rim": 0.50, "lit": 1.0})
	m.call("add", "mb.glow.eye",    {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.18, 0.90, 0.92), "energy": 2.25, "tile": 1.5, "rim": 0.55, "lit": 1.0})
	m.call("add", "mb.glow.moon",   {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.36, 0.58, 0.96), "energy": 1.65, "tile": 1.4, "rim": 0.52, "lit": 1.0})
