extends RefCounted
## THE FAIRGROUND AT PHĒR — MATERIAL PALETTE (2026-12-30).
## Warm humid Cfa north-shore lime-whitewashed battered masonry, dark basalt seawalls,
## hazarbaf dynamo brickwork, smoked cedar & crimson lacquer, saffron-and-indigo striped
## fairground canvas, celadon & kashi shrine tiles, roasted cacao mounds, yellow highland sulfur,
## oiled copper dynamo busbars, and emerald water-bounce undercroft stone.
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Battered Limestone, Ochre Plaster, Seawall Basalt, Brick & Section Poché
	m.call("add", "pf.trav",      {"lib": "stone.travertine",        "tile": 2.4, "tint": "e4cfa4", "sat": 0.84, "rough_add": 0.16, "nscale": 0.34, "macro_k": 0.24, "gi": Color(0.52, 0.45, 0.34)})
	m.call("add", "pf.trav.d",    {"lib": "stone.sandstone.ashlar",  "tile": 2.2, "tint": "bda078", "sat": 0.82, "rough_add": 0.18, "nscale": 0.46, "macro_k": 0.28, "gi": Color(0.38, 0.31, 0.22)})
	m.call("add", "pf.plaster",   {"lib": "plaster.white_stucco_02", "tile": 2.4, "tint": "f0e5ce", "sat": 0.70, "rough_add": 0.22, "nscale": 0.28, "spec": 0.14, "gi": Color(0.56, 0.52, 0.42)})
	m.call("add", "pf.ochre",     {"lib": "plaster.ochre",           "tile": 2.2, "tint": "dfa854", "sat": 0.88, "rough_add": 0.20, "nscale": 0.32, "spec": 0.14, "gi": Color(0.48, 0.36, 0.18)})
	m.call("add", "pf.redwash",   {"lib": "plaster.limewash.red",    "tile": 2.2, "tint": "b44c38", "sat": 0.88, "rough_add": 0.22, "nscale": 0.32, "spec": 0.14, "gi": Color(0.38, 0.16, 0.12)})
	m.call("add", "pf.brick",     {"lib": "brick.hazarbaf.buff_rose","tile": 2.0, "tint": "d49474", "sat": 0.88, "rough_add": 0.18, "nscale": 0.48, "macro_k": 0.26, "gi": Color(0.42, 0.28, 0.20)})
	m.call("add", "pf.brick.d",   {"lib": "brick.dark",              "tile": 1.8, "tint": "764a3e", "sat": 0.80, "rough_add": 0.24, "nscale": 0.54, "macro_k": 0.28, "gi": Color(0.22, 0.14, 0.11)})
	m.call("add", "pf.brick.ind", {"lib": "brick.dark",              "tile": 2.2, "tint": "8c7466", "sat": 0.56, "rough_add": 0.24, "nscale": 0.54, "macro_k": 0.30, "gi": Color(0.28, 0.22, 0.18)})
	m.call("add", "pf.basalt",    {"lib": "stone.flag.basalt",       "tile": 2.2, "tint": "707880", "sat": 0.44, "rough_add": 0.18, "nscale": 0.52, "macro_k": 0.30, "gi": Color(0.22, 0.24, 0.26)})
	m.call("add", "pf.basalt.d",  {"lib": "stone.basalt.polished",   "tile": 2.0, "tint": "5c646e", "sat": 0.46, "rough_add": 0.30, "nscale": 0.46, "spec": 0.26, "macro_k": 0.28, "gi": Color(0.16, 0.18, 0.20)})
	m.call("add", "pf.marble",    {"lib": "stone.marble.calacatta",  "tile": 2.0, "tint": "ece6da", "sat": 0.48, "rough_add": 0.18, "nscale": 0.20, "macro_k": 0.16, "gi": Color(0.54, 0.52, 0.46)})
	m.call("add", "pf.sand",      {"lib": "stone.sandstone.ashlar",  "tile": 3.2, "tint": "d4b27c", "sat": 0.78, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.46, 0.38, 0.24)})
	m.call("add", "pf.poche",     {"both": true, "lib": "brick.dark","tile": 3.0, "tint": "16181c", "sat": 0.20, "rough_add": 0.40, "nscale": 0.20, "spec": 0.04, "gi": Color(0.02, 0.02, 0.02)})

	# ---- Glazed Kashi, Cobalt, Celadon, Bannai & Terracotta Roofs
	m.call("add", "pf.kashi",     {"lib": "tile.kashi.teal_relief",  "tile": 1.4, "tint": "248c9c", "sat": 0.94, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.34, "gi": Color(0.08, 0.32, 0.36)})
	m.call("add", "pf.cobalt",    {"lib": "tile.muqarnas.turquoise", "tile": 1.4, "tint": "2462b0", "sat": 0.95, "rough_mul": 0.55, "rough_min": 0.20, "nscale": 0.32, "gi": Color(0.09, 0.22, 0.40)})
	m.call("add", "pf.bannai",    {"lib": "tile.dome.bannai",        "tile": 1.6, "tint": "3c98a4", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.30, "gi": Color(0.14, 0.34, 0.38)})
	m.call("add", "pf.celadon",   {"lib": "ceramic.celadon.glazed",  "tile": 1.6, "tint": "88c4b8", "sat": 0.86, "rough_mul": 0.60, "rough_min": 0.22, "nscale": 0.22, "gi": Color(0.26, 0.40, 0.36)})
	m.call("add", "pf.roof.tile", {"lib": "ceramic.terracotta",      "tile": 1.6, "tint": "b65b36", "sat": 0.88, "rough_add": 0.18, "nscale": 0.46, "gi": Color(0.36, 0.18, 0.10)})
	m.call("add", "pf.terra",     {"lib": "ceramic.terracotta",      "tile": 1.4, "tint": "c66e3e", "sat": 0.88, "rough_add": 0.16, "nscale": 0.38, "gi": Color(0.40, 0.22, 0.12)})
	m.call("add", "pf.dome.in",   {"both": true, "lib": "tile.muqarnas.turquoise", "tile": 1.2, "tint": "246888", "sat": 0.92, "rough_mul": 0.46, "rough_min": 0.20, "nscale": 0.34, "spec": 0.48, "gi": Color(0.12, 0.30, 0.42)})

	# ---- Smoked Cedar, Moorish Timber, Indigo Cloister Timber, Coopered Oak & Lacquered Dragon-Boat Hulls
	m.call("add", "pf.walnut",    {"lib": "wood.plank.smoked",       "tile": 2.2, "tint": "4a3222", "sat": 0.82, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.16, 0.10, 0.06)})
	m.call("add", "pf.cedar",     {"lib": "wood.cedar.moorish",      "tile": 2.0, "tint": "8c5434", "sat": 0.86, "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.28, 0.16, 0.10)})
	m.call("add", "pf.azure.wood",{"lib": "wood.plank.smoked",       "tile": 2.0, "tint": "26465c", "sat": 0.74, "rough_add": 0.18, "nscale": 0.34, "gi": Color(0.09, 0.17, 0.24)})
	m.call("add", "pf.azure.ceil",{"lib": "wood.softwood",           "tile": 1.8, "tint": "48788a", "sat": 0.66, "rough_add": 0.20, "nscale": 0.26, "gi": Color(0.16, 0.28, 0.34)})
	m.call("add", "pf.carv.w",    {"lib": "wood.carved.reddish",     "tile": 1.5, "tint": "7c3a26", "sat": 0.88, "rough_add": 0.14, "nscale": 0.44, "gi": Color(0.24, 0.12, 0.08)})
	m.call("add", "pf.oak",       {"lib": "wood.oak.coopered",       "tile": 2.0, "tint": "a47244", "sat": 0.84, "rough_add": 0.16, "nscale": 0.34, "gi": Color(0.32, 0.22, 0.12)})
	m.call("add", "pf.pine",      {"lib": "wood.softwood",           "tile": 2.0, "tint": "c69a68", "sat": 0.82, "rough_add": 0.20, "nscale": 0.34, "gi": Color(0.38, 0.30, 0.20)})
	m.call("add", "pf.lacquer",   {"lib": "wood.lacquer.crimson",    "tile": 1.6, "tint": "a8241e", "sat": 0.94, "rough_mul": 0.48, "rough_min": 0.20, "nscale": 0.22, "gi": Color(0.34, 0.08, 0.06)})
	m.call("add", "pf.lacquer.b", {"lib": "wood.lacquer.black",      "tile": 1.6, "tint": "202428", "sat": 0.60, "rough_mul": 0.44, "rough_min": 0.18, "nscale": 0.20, "gi": Color(0.06, 0.07, 0.08)})

	# ---- Copper Busbars, Brass Fittings, Iron Engine Plate & Riveted Dynamo Steel
	m.call("add", "pf.copper",    {"lib": "metal.copper.mantra",     "tile": 1.2, "metal": 0.86, "tint": "dc7c44", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.26, "nscale": 0.32, "gi": Color(0.46, 0.24, 0.12)})
	m.call("add", "pf.copper.w",  {"lib": "metal.copper.weathered.streaked","tile": 1.6, "metal": 0.70, "tint": "5c9482", "sat": 0.84, "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.34, "gi": Color(0.18, 0.28, 0.24)})
	m.call("add", "pf.brass",     {"lib": "metal.brass.burnished",   "tile": 1.4, "metal": 0.82, "tint": "dfb656", "sat": 0.90, "rough_mul": 0.58, "rough_min": 0.28, "nscale": 0.26, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "pf.gilt",      {"lib": "metal.gilt.leaf",         "tile": 1.2, "metal": 0.90, "tint": "f2cc60", "sat": 0.92, "rough_mul": 0.52, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.52, 0.42, 0.16)})
	m.call("add", "pf.bronze",    {"lib": "metal.bronze.clockwork",  "tile": 1.4, "metal": 0.84, "tint": "a88450", "sat": 0.84, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.30, "gi": Color(0.32, 0.24, 0.14)})
	m.call("add", "pf.bronze.d",  {"lib": "metal.bronze.black.inlaid","tile": 1.2, "metal": 0.82, "tint": "423e36", "rough_mul": 0.68, "rough_min": 0.32, "nscale": 0.34, "gi": Color(0.12, 0.11, 0.09)})
	m.call("add", "pf.iron",      {"lib": "metal.iron.pitted",       "tile": 1.4, "metal": 0.80, "tint": "4c5258", "rough_mul": 0.74, "rough_min": 0.38, "nscale": 0.40, "gi": Color(0.12, 0.13, 0.14)})
	m.call("add", "pf.engine",    {"lib": "metal.plate.riveted.painted","tile": 1.4, "metal": 0.72, "tint": "3a5458", "sat": 0.78, "rough_mul": 0.66, "rough_min": 0.34, "nscale": 0.38, "gi": Color(0.12, 0.18, 0.20)})

	# ---- Striped Bazaar Awnings, Silk, Azure Prayer Cloths, Leather & Trade Commodities
	m.call("add", "pf.awning.saf",{"both": true, "lib": "cloth.canvas.striped", "tile": 1.4, "tint": "eaab38", "sat": 0.94, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.36, 0.12)})
	m.call("add", "pf.awning.ind",{"both": true, "lib": "cloth.canvas.striped", "tile": 1.4, "tint": "3c68a4", "sat": 0.92, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.12, 0.22, 0.36)})
	m.call("add", "pf.awning.crim",{"both": true,"lib": "cloth.canvas.striped", "tile": 1.4, "tint": "bc4438", "sat": 0.92, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.38, 0.14, 0.12)})
	m.call("add", "pf.azure.c",   {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "3888c4", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.12, 0.30, 0.44)})
	m.call("add", "pf.brocade",   {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "246888", "sat": 0.92, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.08, 0.22, 0.30)})
	m.call("add", "pf.saffron.c", {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "e69c2c", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.48, 0.32, 0.08)})
	m.call("add", "pf.velvet",    {"both": true, "lib": "cloth.velvet",         "tile": 1.4, "tint": "6e1e2e", "sat": 0.92, "rough_add": 0.28, "spec": 0.10, "gi": Color(0.24, 0.07, 0.10)})
	m.call("add", "pf.rug",       {"lib": "cloth.rug.temple",        "tile": 1.5, "tint": "b83c30", "sat": 0.88, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.36, 0.12, 0.10)})
	m.call("add", "pf.linen",     {"both": true, "lib": "cloth.cotton.muslin",  "tile": 1.6, "tint": "efe6d4", "sat": 0.68, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.52, 0.48, 0.42)})
	m.call("add", "pf.sack",      {"lib": "cloth.linen.stained_apron","tile": 1.4, "tint": "b89c72", "sat": 0.78, "rough_add": 0.28, "spec": 0.10, "gi": Color(0.36, 0.30, 0.20)})
	m.call("add", "pf.reed",      {"lib": "reed.mat.woven",          "tile": 1.6, "tint": "c6ab72", "sat": 0.82, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.40, 0.34, 0.22)})
	m.call("add", "pf.leather",   {"lib": "leather.foundry.pigskin", "tile": 1.4, "tint": "7c5034", "sat": 0.84, "rough_add": 0.22, "nscale": 0.36, "gi": Color(0.24, 0.15, 0.10)})
	m.call("add", "pf.parch",     {"lib": "paper.parchment",         "tile": 1.2, "tint": "ebdcb6", "sat": 0.78, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.46, 0.36)})

	# ---- Phēr Trade Commodities: Cacao, Cacao Butter, Sulfur, Salt, Wax, Brandy Glass & Beast Hide
	m.call("add", "pf.cacao.dark",{"lib": "wood.plank.smoked",       "tile": 1.2, "tint": "3e2214", "sat": 0.86, "rough_add": 0.16, "nscale": 0.42, "gi": Color(0.14, 0.08, 0.04)})
	m.call("add", "pf.cacao.but", {"lib": "stone.alabaster",         "tile": 1.0, "tint": "e8be5a", "sat": 0.90, "rough_mul": 0.48, "rough_min": 0.18, "nscale": 0.16, "gi": Color(0.50, 0.40, 0.18)})
	m.call("add", "pf.sulfur",    {"lib": "stone.ashlar.tuff",       "tile": 1.2, "tint": "e2cc34", "sat": 0.96, "rough_add": 0.22, "nscale": 0.42, "gi": Color(0.48, 0.44, 0.10)})
	m.call("add", "pf.wax",       {"lib": "stone.alabaster",         "tile": 1.0, "tint": "df9c34", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.24, "nscale": 0.18, "gi": Color(0.48, 0.34, 0.10)})
	m.call("add", "pf.wax.red",   {"lib": "ceramic.terracotta",      "tile": 0.8, "tint": "b41c1c", "sat": 0.96, "rough_mul": 0.46, "rough_min": 0.20, "nscale": 0.18, "gi": Color(0.38, 0.06, 0.06)})
	m.call("add", "pf.salt",      {"lib": "stone.alabaster",         "tile": 1.2, "tint": "eef2f4", "sat": 0.20, "rough_add": 0.18, "nscale": 0.28, "gi": Color(0.56, 0.58, 0.60)})
	m.call("add", "pf.glass.grn", {"lib": "stone.nephrite",          "tile": 1.0, "tint": "1c6a42", "sat": 0.92, "rough_mul": 0.30, "rough_min": 0.12, "spec": 0.82, "gi": Color(0.06, 0.24, 0.14)})
	m.call("add", "pf.glypt.shell",{"lib": "stone.ashlar.tuff",      "tile": 0.8, "tint": "8a785c", "sat": 0.68, "rough_add": 0.22, "nscale": 0.54, "gi": Color(0.28, 0.24, 0.18)})
	m.call("add", "pf.mule.hide", {"lib": "leather.foundry.pigskin", "tile": 1.0, "tint": "6a5240", "sat": 0.62, "rough_add": 0.28, "nscale": 0.32, "gi": Color(0.22, 0.17, 0.13)})

	# ---- Lake Erehwon, Swīṭ Siṭrīm Reeds, Trees & North-Shore Hills
	m.call("add", "pf.bark",      {"lib": "bark.bark015",            "tile": 1.6, "tint": "5e4632", "sat": 0.82, "rough_add": 0.26, "nscale": 0.56, "gi": Color(0.18, 0.13, 0.09)})
	m.call("add", "pf.leaf",      {"lib": "ground.moss001",          "tile": 1.6, "tint": "427a38", "sat": 0.88, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.14, 0.26, 0.12)})
	m.call("add", "pf.leaf.d",    {"lib": "ground.moss001",          "tile": 1.6, "tint": "2c5628", "sat": 0.86, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.10, 0.20, 0.09)})
	m.call("add", "pf.reed.grn",  {"lib": "ground.turf.native",      "tile": 1.4, "tint": "5c8a3e", "sat": 0.86, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.18, 0.28, 0.12)})
	m.call("add", "pf.turf",      {"lib": "ground.turf.native",      "tile": 3.0, "tint": "567a3e", "sat": 0.84, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12, "gi": Color(0.16, 0.25, 0.11)})
	m.call("add", "pf.hill",      {"lib": "ground.turf.native",      "tile": 8.0, "tint": "5a7248", "sat": 0.54, "rough_add": 0.72, "nscale": 0.56, "spec": 0.02, "gi": Color(0.16, 0.21, 0.12)})
	m.call("add", "pf.hill.far",  {"lib": "stone.ashlar.tuff",       "tile": 9.0, "tint": "768a9e", "sat": 0.36, "rough_add": 0.74, "nscale": 0.38, "spec": 0.02, "gi": Color(0.22, 0.28, 0.34)})
	m.call("add", "pf.lake",      {"both": true, "lib": "stone.basalt.polished", "tile": 14.0, "tint": "1e5e7c", "sat": 0.86, "rough_mul": 0.24, "rough_min": 0.10, "nscale": 0.16, "spec": 0.80, "gi": Color(0.06, 0.20, 0.28)})
	m.call("add", "pf.water.cove",{"both": true, "lib": "stone.basalt.polished", "tile": 2.6,  "tint": "2f7488", "sat": 0.78, "rough_mul": 0.16, "rough_min": 0.08, "nscale": 0.24, "spec": 0.90, "gi": Color(0.14, 0.32, 0.38)})

	# ---- Emissive Electric Globes, Cacao Fireboxes, Dynamo Commutator Arcs & Cove Water Bounce
	m.call("add", "pf.glow.lamp", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.88, 0.62), "energy": 2.40, "tile": 1.2, "rim": 0.55, "lit": 1.0})
	m.call("add", "pf.glow.fire", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.60, 0.18), "energy": 2.60, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "pf.ember",     {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.24, 0.02), "energy": 1.65, "tile": 1.2, "rim": 0.35, "lit": 1.0})
	m.call("add", "pf.glow.arc",  {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.36, 0.82, 1.00), "energy": 2.50, "tile": 1.4, "rim": 0.60, "lit": 1.0})
	m.call("add", "pf.glow.water",{"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.16, 0.52, 0.58), "energy": 0.90, "tile": 2.4, "rim": 0.30, "lit": 1.0, "cast": false})
	m.call("add", "pf.water.lit", {"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.05, 0.22, 0.26), "energy": 0.55, "tile": 3.0, "rim": 0.45, "lit": 1.0, "cast": false})
	m.call("add", "pf.glow.cove", {"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.02, 0.08, 0.10), "energy": 0.05, "tile": 2.4, "rim": 0.15, "lit": 1.0, "cast": false})
	m.call("add", "pf.glass.prism",{"both": true,"s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.88, 0.72, 0.38), "energy": 0.76, "tile": 1.4, "rim": 0.52, "lit": 1.0})
