extends RefCounted
## GIHON FORBIDDEN CITY, IMPERIAL MINT & HEIR'S PALACE MATERIALS (2026-12-30).
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).
## Palette law:
##   - Dark dressed Gihon river-slate & weathered fortress ashlar on exterior bastions & moat walls;
##   - Warm cream travertine, veined white marble, crimson pishtaq plaster, Persian hazarbaf brick,
##     and turquoise kashi / muqarnas / bannai domes across the Assay Court & Heir's Palace;
##   - Gleaming sovereign gold bullion, burnished brass mint machinery, riveted oil-dynamo teal iron,
##     black velvet with shimmering Lightwall fire-opals, and dark obsidian inside Golden Tears HQ.

static func add_all(m: RefCounted) -> void:
	# ---- Fortress River-Slate, Ashlar, Marble & Obsidian
	m.call("add", "gm.slate",      {"lib": "stone.flag.basalt",        "tile": 2.4, "tint": "7c8694", "sat": 0.42, "rough_add": 0.22, "nscale": 0.56, "macro_k": 0.30, "gi": Color(0.24, 0.27, 0.30)})
	m.call("add", "gm.slate.d",    {"lib": "stone.flag.basalt",        "tile": 2.0, "tint": "565f6c", "sat": 0.40, "rough_add": 0.20, "nscale": 0.54, "macro_k": 0.32, "gi": Color(0.16, 0.18, 0.21)})
	m.call("add", "gm.slate.p",    {"lib": "stone.basalt.polished",    "tile": 2.0, "tint": "66707c", "sat": 0.38, "rough_add": 0.12, "nscale": 0.24, "macro_k": 0.20, "gi": Color(0.19, 0.21, 0.24)})
	m.call("add", "gm.ashlar",     {"lib": "stone.ashlar.tuff",        "tile": 2.4, "tint": "9a8d78", "sat": 0.72, "rough_add": 0.20, "nscale": 0.50, "macro_k": 0.30, "gi": Color(0.28, 0.25, 0.21)})
	m.call("add", "gm.sandstone",  {"lib": "stone.sandstone.ashlar",   "tile": 2.2, "tint": "c6a77e", "sat": 0.84, "rough_add": 0.16, "nscale": 0.44, "macro_k": 0.26, "gi": Color(0.42, 0.34, 0.24)})
	m.call("add", "gm.trav",       {"lib": "stone.travertine",         "tile": 2.0, "tint": "d8be96", "sat": 0.84, "rough_add": 0.16, "nscale": 0.30, "macro_k": 0.22, "gi": Color(0.48, 0.41, 0.30)})
	m.call("add", "gm.marble",     {"lib": "stone.marble.calacatta",   "tile": 2.2, "tint": "eae4d8", "sat": 0.45, "rough_mul": 0.72, "rough_min": 0.32, "nscale": 0.18, "macro_k": 0.14, "gi": Color(0.54, 0.52, 0.48)})
	m.call("add", "gm.marble.w",   {"lib": "stone.marble.ashlar",      "tile": 2.0, "tint": "dfd6c6", "sat": 0.52, "rough_add": 0.14, "nscale": 0.22, "macro_k": 0.18, "gi": Color(0.48, 0.45, 0.40)})
	m.call("add", "gm.marble.d",   {"lib": "stone.marble.black",       "tile": 1.8, "tint": "464c56", "sat": 0.38, "rough_mul": 0.68, "rough_min": 0.28, "nscale": 0.18, "gi": Color(0.14, 0.15, 0.18)})
	m.call("add", "gm.alabaster",  {"lib": "stone.alabaster",          "tile": 1.8, "tint": "e6dcc8", "sat": 0.55, "rough_add": 0.12, "nscale": 0.18, "gi": Color(0.52, 0.48, 0.42)})
	m.call("add", "gm.pietra",     {"lib": "stone.pietra-dura",        "tile": 1.4, "tint": "d4c4a8", "sat": 0.88, "rough_mul": 0.72, "rough_min": 0.28, "nscale": 0.20, "gi": Color(0.44, 0.38, 0.30)})
	m.call("add", "gm.obsidian",   {"lib": "stone.obsidian",           "tile": 1.6, "tint": "2e343e", "sat": 0.35, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.20, "gi": Color(0.08, 0.09, 0.12)})
	m.call("add", "gm.poche",      {"lib": "brick.dark",               "tile": 3.0, "tint": "2c2f34", "sat": 0.35, "rough_add": 0.30, "nscale": 0.40, "spec": 0.10, "gi": Color(0.05, 0.05, 0.06)})

	# ---- Crimson Pishtaq, Persian Hazarbaf Brick & Turquoise Kashi / Muqarnas / Bannai Tile
	m.call("add", "gm.crimson.w",  {"lib": "plaster.limewash.red",     "tile": 2.4, "tint": "a63228", "sat": 0.90, "rough_add": 0.22, "nscale": 0.38, "macro_k": 0.28, "gi": Color(0.34, 0.11, 0.09)})
	m.call("add", "gm.crimson.d",  {"lib": "plaster.limewash.red",     "tile": 2.2, "tint": "78221e", "sat": 0.88, "rough_add": 0.24, "nscale": 0.42, "gi": Color(0.24, 0.08, 0.07)})
	m.call("add", "gm.hazarbaf",   {"lib": "brick.hazarbaf.buff_rose", "tile": 2.0, "tint": "d09b7c", "sat": 0.84, "rough_add": 0.18, "nscale": 0.46, "macro_k": 0.26, "gi": Color(0.42, 0.30, 0.22)})
	m.call("add", "gm.ochre",      {"lib": "plaster.ochre",            "tile": 2.4, "tint": "d4b27e", "sat": 0.82, "rough_add": 0.20, "nscale": 0.32, "gi": Color(0.44, 0.36, 0.24)})
	m.call("add", "gm.stucco",     {"lib": "plaster.white_stucco_02",  "tile": 2.4, "tint": "e4dcc8", "sat": 0.45, "rough_add": 0.22, "nscale": 0.28, "gi": Color(0.50, 0.48, 0.42)})
	m.call("add", "gm.kashi",      {"both": true, "lib": "tile.kashi.teal_relief",   "tile": 1.4, "tint": "2c9aa0", "sat": 0.94, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.34, "gi": Color(0.09, 0.34, 0.36)})
	m.call("add", "gm.muqarnas",   {"both": true, "lib": "tile.muqarnas.turquoise",  "tile": 1.4, "tint": "36a4aa", "sat": 0.92, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.38, "gi": Color(0.11, 0.36, 0.38)})
	m.call("add", "gm.bannai",     {"both": true, "lib": "tile.dome.bannai", "tile": 1.6, "tint": "3aa0a8", "sat": 0.90, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.32, "gi": Color(0.13, 0.34, 0.37)})
	m.call("add", "gm.terra",      {"lib": "ceramic.terracotta",       "tile": 1.4, "tint": "b45e3e", "sat": 0.86, "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.36, 0.18, 0.11)})
	m.call("add", "gm.celadon",    {"lib": "ceramic.celadon.glazed",   "tile": 1.6, "tint": "9ac4b8", "sat": 0.84, "rough_mul": 0.64, "rough_min": 0.22, "nscale": 0.20, "gi": Color(0.28, 0.42, 0.38)})

	# ---- Metals: Bullion Gold, Burnished Brass, Cast Bronze, Iron Grilles, Steel Dies & Oil Dynamo
	m.call("add", "gm.gold",       {"lib": "metal.gilt.leaf",          "tile": 1.2, "metal": 0.96, "tint": "ffdb62", "sat": 0.96, "rough_mul": 0.36, "rough_min": 0.16, "nscale": 0.18, "gi": Color(0.62, 0.48, 0.16)})
	m.call("add", "gm.gold.m",     {"lib": "metal.gilt.leaf",          "tile": 1.4, "metal": 0.78, "tint": "e6bc50", "sat": 0.88, "rough_add": 0.24, "rough_min": 0.34, "nscale": 0.22, "gi": Color(0.50, 0.38, 0.14)})
	m.call("add", "gm.brass",      {"lib": "metal.brass.burnished",    "tile": 1.3, "metal": 0.88, "tint": "d6ae58", "sat": 0.86, "rough_mul": 0.50, "rough_min": 0.22, "nscale": 0.24, "gi": Color(0.44, 0.34, 0.15)})
	m.call("add", "gm.bronze",     {"lib": "metal.bronze.clockwork",   "tile": 1.4, "metal": 0.84, "tint": "a48250", "sat": 0.82, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.30, "gi": Color(0.30, 0.23, 0.13)})
	m.call("add", "gm.bronze.d",   {"lib": "metal.bronze.black.inlaid","tile": 1.2, "metal": 0.80, "tint": "4a443c", "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.32, "gi": Color(0.13, 0.12, 0.10)})
	m.call("add", "gm.verdigris",  {"lib": "metal.bronze.verdigris",   "tile": 1.6, "metal": 0.64, "tint": "5c8c7e", "sat": 0.82, "rough_add": 0.20, "nscale": 0.36, "gi": Color(0.18, 0.28, 0.25)})
	m.call("add", "gm.copper",     {"lib": "metal.copper.mantra",      "tile": 1.2, "metal": 0.88, "tint": "dc8652", "sat": 0.90, "rough_mul": 0.52, "rough_min": 0.22, "nscale": 0.32, "gi": Color(0.46, 0.25, 0.14)})
	m.call("add", "gm.iron",       {"lib": "metal.iron.pitted",        "tile": 1.4, "metal": 0.82, "tint": "4e545c", "rough_mul": 0.68, "rough_min": 0.34, "nscale": 0.42, "gi": Color(0.13, 0.14, 0.16)})
	m.call("add", "gm.steel",      {"lib": "metal.steel.hammered",     "tile": 1.4, "metal": 0.88, "tint": "8c949c", "sat": 0.30, "rough_mul": 0.54, "rough_min": 0.24, "nscale": 0.30, "gi": Color(0.28, 0.30, 0.32)})
	m.call("add", "gm.steel.oil",  {"lib": "metal.steel.hammered",     "tile": 1.2, "metal": 0.90, "tint": "48423a", "sat": 0.36, "rough_mul": 0.46, "rough_min": 0.26, "nscale": 0.34, "gi": Color(0.12, 0.11, 0.09)})
	m.call("add", "gm.dynamo",     {"lib": "metal.plate.riveted.painted","tile": 1.4,"metal": 0.72,"tint": "386268", "sat": 0.78, "rough_add": 0.12, "nscale": 0.38, "gi": Color(0.12, 0.22, 0.24)})
	m.call("add", "gm.firebrick",  {"lib": "brick.dark",               "tile": 1.6, "tint": "5a3428", "sat": 0.76, "rough_add": 0.28, "nscale": 0.58, "macro_k": 0.34, "gi": Color(0.18, 0.09, 0.06)})

	# ---- Carved Cedar Lattice, Lacquer, Timbers & Imperial Silks
	m.call("add", "gm.cedar",      {"lib": "wood.cedar.moorish",       "tile": 1.6, "tint": "825030", "sat": 0.84, "rough_add": 0.16, "nscale": 0.40, "gi": Color(0.26, 0.16, 0.09)})
	m.call("add", "gm.wood.carv",  {"lib": "wood.carved.reddish",      "tile": 1.6, "tint": "763a28", "sat": 0.86, "rough_add": 0.16, "nscale": 0.44, "gi": Color(0.22, 0.11, 0.07)})
	m.call("add", "gm.beam",       {"lib": "wood.plank.smoked",        "tile": 2.2, "tint": "543824", "sat": 0.78, "rough_add": 0.20, "nscale": 0.42, "gi": Color(0.16, 0.10, 0.06)})
	m.call("add", "gm.oak",        {"lib": "wood.oak.coopered",        "tile": 2.0, "tint": "885c38", "sat": 0.82, "rough_add": 0.18, "nscale": 0.36, "gi": Color(0.26, 0.18, 0.11)})
	m.call("add", "gm.lacquer.r",  {"lib": "wood.lacquer.crimson",     "tile": 1.4, "tint": "8c1e1e", "sat": 0.92, "rough_mul": 0.60, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.28, 0.07, 0.07)})
	m.call("add", "gm.lacquer.b",  {"lib": "wood.lacquer.black",       "tile": 1.4, "tint": "282422", "sat": 0.40, "rough_mul": 0.64, "rough_min": 0.28, "nscale": 0.22, "gi": Color(0.08, 0.07, 0.07)})
	m.call("add", "gm.silk.crim",  {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "9c2224", "sat": 0.92, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.32, 0.08, 0.08)})
	m.call("add", "gm.silk.saff",  {"both": true, "lib": "cloth.damask.maze",    "tile": 1.4, "tint": "d89c2e", "sat": 0.92, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.46, 0.32, 0.09)})
	m.call("add", "gm.silk.teal",  {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "227a84", "sat": 0.90, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.08, 0.26, 0.28)})
	m.call("add", "gm.rug",        {"lib": "cloth.rug.temple",         "tile": 1.5, "tint": "9e322a", "sat": 0.88, "rough_add": 0.34, "nscale": 0.30, "spec": 0.06, "gi": Color(0.32, 0.10, 0.08)})
	m.call("add", "gm.rug.teal",   {"lib": "cloth.rug.temple",         "tile": 1.5, "tint": "246872", "sat": 0.86, "rough_add": 0.38, "nscale": 0.30, "spec": 0.05, "gi": Color(0.08, 0.22, 0.24)})
	m.call("add", "gm.velvet.b",   {"lib": "cloth.velvet",             "tile": 1.2, "tint": "1c1c24", "sat": 0.45, "rough_add": 0.32, "spec": 0.10, "gi": Color(0.05, 0.05, 0.07)})
	m.call("add", "gm.linen",      {"both": true, "lib": "cloth.cotton.muslin",  "tile": 1.6, "tint": "ded6c4", "sat": 0.65, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.46, 0.44, 0.38)})
	m.call("add", "gm.leather",    {"lib": "leather.foundry.pigskin",  "tile": 1.2, "tint": "5c3c28", "rough_add": 0.18, "nscale": 0.36, "spec": 0.16, "gi": Color(0.18, 0.11, 0.07)})
	m.call("add", "gm.parch",      {"lib": "paper.parchment",          "tile": 1.2, "tint": "e2d2ae", "sat": 0.78, "rough_add": 0.26, "spec": 0.10, "gi": Color(0.48, 0.44, 0.34)})

	# ---- Tropical Chahar-Bagh Palms, Turf, Distant Terrain & Water
	m.call("add", "gm.turf",       {"lib": "ground.turf.native",       "tile": 3.0, "tint": "467038", "sat": 0.86, "rough_add": 0.28, "nscale": 0.50, "spec": 0.12, "gi": Color(0.14, 0.24, 0.11)})
	m.call("add", "gm.hill",       {"lib": "ground.turf.native",       "tile": 5.5, "tint": "587246", "sat": 0.78, "rough_add": 0.32, "nscale": 0.48, "spec": 0.10, "gi": Color(0.16, 0.21, 0.13)})
	m.call("add", "gm.crag",       {"lib": "stone.sandstone.ashlar",   "tile": 6.5, "tint": "7e6a56", "sat": 0.60, "rough_add": 0.36, "nscale": 0.52, "spec": 0.08, "gi": Color(0.22, 0.18, 0.14)})
	m.call("add", "gm.soil",       {"lib": "ground.moss001",           "tile": 2.0, "tint": "4e3a28", "sat": 0.80, "rough_add": 0.28, "nscale": 0.54, "spec": 0.12, "gi": Color(0.14, 0.10, 0.07)})
	m.call("add", "gm.palm.bark",  {"lib": "bark.bark015",             "tile": 1.4, "tint": "6a5038", "sat": 0.82, "rough_add": 0.24, "nscale": 0.56, "gi": Color(0.20, 0.15, 0.10)})
	m.call("add", "gm.palm.leaf",  {"both": true, "lib": "ground.moss001", "tile": 1.4, "tint": "386e34", "sat": 0.88, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.12, 0.24, 0.11)})

	# ---- Strict 3-Tier Luminescence, Deep Reflective Water & Glass
	m.call("add", "gm.water.moat", {"both": true, "lib": "stone.basalt.polished",  "tint": "164452", "sat": 0.92, "rough_mul": 0.14, "rough_min": 0.06, "spec": 0.90, "nscale": 0.32, "tile": 3.2, "cast": false, "gi": Color(0.05, 0.18, 0.22)})
	m.call("add", "gm.water.pool", {"both": true, "lib": "stone.basalt.polished",  "tint": "186a7c", "sat": 0.96, "rough_mul": 0.12, "rough_min": 0.05, "spec": 0.94, "nscale": 0.26, "tile": 2.2, "cast": false, "gi": Color(0.06, 0.26, 0.32)})
	m.call("add", "gm.water.lake", {"both": true, "lib": "stone.basalt.polished",  "tint": "1c4e6c", "sat": 0.90, "rough_mul": 0.16, "rough_min": 0.07, "spec": 0.88, "nscale": 0.28, "tile": 5.0, "cast": false, "gi": Color(0.07, 0.20, 0.28)})
	m.call("add", "gm.glow.furn",  {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.40, 0.06), "energy": 2.35, "tile": 1.4, "rim": 0.38, "lit": 1.0})
	m.call("add", "gm.glow.ember", {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "tint": "4a0e04", "glow": Vector3(0.98, 0.18, 0.02), "energy": 0.90, "tile": 2.0, "rim": 0.42, "lit": 1.0})
	m.call("add", "gm.glow.gold",  {"both": true, "s": "sn_glow", "lib": "metal.gilt.leaf",        "glow": Vector3(1.00, 0.72, 0.16), "energy": 1.85, "tile": 1.2, "rim": 0.48, "lit": 1.0})
	m.call("add", "gm.glow.arc",   {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.96, 0.94, 0.82), "energy": 1.55, "tile": 1.4, "rim": 0.36, "lit": 1.0})
	m.call("add", "gm.glow.lamp",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.62, 0.20), "energy": 1.35, "tile": 1.4, "rim": 0.42, "lit": 1.0})
	m.call("add", "gm.glow.amber", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.96, 0.56, 0.14), "energy": 0.78, "tile": 1.2, "rim": 0.38, "lit": 1.0})
	m.call("add", "gm.glow.opal",  {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.28, 0.82, 0.92), "energy": 1.30, "tile": 0.8, "rim": 0.85, "lit": 1.0})
	m.call("add", "gm.glow.opal.f",{"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.98, 0.44, 0.16), "energy": 1.45, "tile": 0.8, "rim": 0.85, "lit": 1.0})
	m.call("add", "gm.glass.prism",{"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.58, 0.84, 0.90), "energy": 0.82, "tile": 1.4, "rim": 0.54, "lit": 1.0})
	m.call("add", "gm.glass.clear",{"both": true, "lib": "glass.frosted",                          "tint": "bce6ee", "rough_mul": 0.16, "rough_min": 0.06, "alpha": 0.36, "spec": 0.78, "cast": false})
