extends RefCounted
## GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE MATERIALS (2026-12-30).
## Bright warm Cfa lakeside travertine, cobalt-and-turquoise glazed kora tiles, saffron terracotta,
## dark walnut colonnades, hammered brass meridian arcs, black-basalt mirror stone, lush apricot
## orchard flora, and Pre-Cataclysm copper-ceramic subterranean inductive roots.
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Golden-Ivory Gārdans Travertine, Honed Limestone, Basalt & Section Poché
	m.call("add", "gb.trav",      {"lib": "stone.travertine",       "tile": 2.2, "tint": "e4cba0", "sat": 0.86, "rough_add": 0.16, "nscale": 0.34, "macro_k": 0.24, "gi": Color(0.52, 0.44, 0.32)})
	m.call("add", "gb.trav.d",    {"lib": "stone.sandstone.ashlar", "tile": 2.2, "tint": "bfa27a", "sat": 0.82, "rough_add": 0.18, "nscale": 0.46, "macro_k": 0.28, "gi": Color(0.38, 0.31, 0.22)})
	m.call("add", "gb.carved",    {"lib": "stone.sandstone.ashlar", "tile": 1.3, "tint": "e8d2a8", "sat": 0.84, "rough_add": 0.14, "nscale": 0.56, "macro_k": 0.22, "gi": Color(0.50, 0.42, 0.30)})
	m.call("add", "gb.marble",    {"lib": "stone.marble.calacatta", "tile": 2.0, "tint": "e8e2d4", "sat": 0.50, "rough_add": 0.18, "nscale": 0.22, "macro_k": 0.16, "gi": Color(0.54, 0.52, 0.46)})
	m.call("add", "gb.basalt",    {"lib": "stone.flag.basalt",      "tile": 2.2, "tint": "5e6268", "sat": 0.45, "rough_add": 0.18, "nscale": 0.52, "macro_k": 0.30, "gi": Color(0.16, 0.17, 0.19)})
	m.call("add", "gb.basalt.d",  {"lib": "stone.basalt.polished",  "tile": 2.0, "tint": "383c42", "sat": 0.45, "rough_add": 0.34, "nscale": 0.42, "spec": 0.24, "macro_k": 0.26, "gi": Color(0.09, 0.10, 0.12)})
	m.call("add", "gb.basalt.m",  {"lib": "stone.marble.black",     "tile": 1.8, "tint": "222830", "sat": 0.55, "rough_mul": 0.48, "rough_min": 0.20, "nscale": 0.14, "spec": 0.65, "gi": Color(0.06, 0.08, 0.10)})
	m.call("add", "gb.brick",     {"lib": "brick.dark",             "tile": 1.8, "tint": "f0a884", "sat": 0.96, "rough_add": 0.20, "nscale": 0.52, "macro_k": 0.26, "gi": Color(0.42, 0.26, 0.18)})
	m.call("add", "gb.plaster",   {"lib": "plaster.white_stucco_02","tile": 2.4, "tint": "efe2c8", "sat": 0.72, "rough_add": 0.22, "nscale": 0.26, "spec": 0.14, "gi": Color(0.56, 0.50, 0.40)})
	m.call("add", "gb.ochre",     {"lib": "plaster.ochre",          "tile": 2.2, "tint": "dfaf5c", "sat": 0.88, "rough_add": 0.20, "nscale": 0.32, "spec": 0.14, "gi": Color(0.48, 0.36, 0.18)})
	m.call("add", "gb.poche",     {"both": true, "lib": "brick.dark", "tile": 3.0, "tint": "2f3135", "sat": 0.35, "rough_add": 0.28, "nscale": 0.40, "spec": 0.10, "gi": Color(0.05, 0.05, 0.06)})

	# ---- Glazed Cobalt, Turquoise & Saffron Xanadu Kora Frieze Tiles
	m.call("add", "gb.kashi",     {"lib": "tile.kashi.teal_relief",   "tile": 1.4, "tint": "248c9c", "sat": 0.94, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.34, "gi": Color(0.08, 0.32, 0.36)})
	m.call("add", "gb.cobalt",    {"lib": "tile.muqarnas.turquoise",  "tile": 1.4, "tint": "265ca8", "sat": 0.95, "rough_mul": 0.55, "rough_min": 0.20, "nscale": 0.32, "gi": Color(0.09, 0.20, 0.38)})
	m.call("add", "gb.bannai",    {"lib": "tile.dome.bannai",         "tile": 1.6, "tint": "4098a4", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.30, "gi": Color(0.14, 0.34, 0.38)})
	m.call("add", "gb.saffron.t", {"lib": "ceramic.terracotta",       "tile": 1.4, "tint": "df942c", "sat": 0.94, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.32, "gi": Color(0.48, 0.30, 0.08)})
	m.call("add", "gb.terra",     {"lib": "ceramic.terracotta",       "tile": 1.5, "tint": "bd6840", "sat": 0.88, "rough_add": 0.16, "nscale": 0.38, "gi": Color(0.38, 0.20, 0.12)})
	m.call("add", "gb.celadon",   {"lib": "ceramic.celadon.glazed",   "tile": 1.6, "tint": "8ec4b8", "sat": 0.86, "rough_mul": 0.60, "rough_min": 0.22, "nscale": 0.22, "gi": Color(0.26, 0.40, 0.36)})
	m.call("add", "gb.band",      {"lib": "band.xanadu.twig",         "tile": 1.2, "tint": "d6a856", "sat": 0.88, "rough_add": 0.14, "nscale": 0.34, "gi": Color(0.44, 0.34, 0.16)})

	# ---- Dark Walnut, Apricot-Wood & Carved Cedar Colonnades
	m.call("add", "gb.walnut",    {"lib": "wood.plank.smoked",        "tile": 2.2, "tint": "4e3222", "sat": 0.82, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.16, 0.10, 0.06)})
	m.call("add", "gb.cedar",     {"lib": "wood.mahogany",            "tile": 2.0, "tint": "8e5a38", "sat": 0.84, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.26, 0.16, 0.09)})
	m.call("add", "gb.beam",      {"lib": "wood.cedar.moorish",       "tile": 2.0, "tint": "8c5032", "sat": 0.86, "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.26, 0.15, 0.09)})
	m.call("add", "gb.carv.w",    {"lib": "wood.carved.reddish",      "tile": 1.5, "tint": "7c3c28", "sat": 0.88, "rough_add": 0.14, "nscale": 0.44, "gi": Color(0.24, 0.12, 0.08)})
	m.call("add", "gb.oak",       {"lib": "wood.oak.coopered",        "tile": 2.0, "tint": "a26f42", "sat": 0.84, "rough_add": 0.16, "nscale": 0.34, "gi": Color(0.32, 0.22, 0.12)})
	m.call("add", "gb.lacquer",   {"lib": "wood.lacquer.crimson",     "tile": 1.6, "tint": "9a2c24", "sat": 0.90, "rough_mul": 0.56, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.30, 0.08, 0.06)})

	# ---- Hammered Brass Meridian Arcs, Copper Prayer Wheels, Bronze & Pre-Cataclysm Crypt Alloy
	m.call("add", "gb.brass",     {"lib": "metal.brass.burnished",    "tile": 1.4, "metal": 0.82, "tint": "dcb458", "sat": 0.90, "rough_mul": 0.58, "rough_min": 0.28, "nscale": 0.26, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "gb.gilt",      {"lib": "metal.gilt.leaf",          "tile": 1.2, "metal": 0.90, "tint": "f0ca62", "sat": 0.92, "rough_mul": 0.52, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.52, 0.42, 0.16)})
	m.call("add", "gb.copper",    {"lib": "metal.copper.mantra",      "tile": 1.0, "metal": 0.86, "tint": "d8804a", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.34, "gi": Color(0.44, 0.24, 0.12)})
	m.call("add", "gb.copper.w",  {"lib": "metal.copper.weathered.streaked","tile": 1.6, "metal": 0.72, "tint": "649482", "sat": 0.84, "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.34, "gi": Color(0.18, 0.28, 0.24)})
	m.call("add", "gb.bronze",    {"lib": "metal.bronze.clockwork",   "tile": 1.4, "metal": 0.84, "tint": "a68452", "sat": 0.84, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.30, "gi": Color(0.32, 0.24, 0.14)})
	m.call("add", "gb.bronze.d",  {"lib": "metal.bronze.black.inlaid","tile": 1.2, "metal": 0.82, "tint": "444038", "rough_mul": 0.68, "rough_min": 0.32, "nscale": 0.34, "gi": Color(0.12, 0.11, 0.09)})
	m.call("add", "gb.iron",      {"lib": "metal.iron.pitted",        "tile": 1.4, "metal": 0.82, "tint": "4c5056", "rough_mul": 0.74, "rough_min": 0.38, "nscale": 0.40, "gi": Color(0.12, 0.13, 0.14)})
	m.call("add", "gb.anc.metal", {"both": true, "lib": "metal.ancient",            "tile": 2.0, "metal": 0.56, "tint": "46525c", "sat": 0.55, "rough_mul": 0.58, "rough_min": 0.24, "nscale": 0.36, "gi": Color(0.12, 0.16, 0.18)})
	m.call("add", "gb.anc.ceram", {"both": true, "lib": "cyber.ceramic.surgical",   "tile": 1.8, "metal": 0.14, "tint": "d6e2e8", "sat": 0.28, "rough_mul": 0.44, "rough_min": 0.20, "nscale": 0.14, "gi": Color(0.46, 0.52, 0.54)})
	m.call("add", "gb.anc.cable", {"both": true, "lib": "cyber.cable.bundle",       "tile": 1.4, "metal": 0.68, "tint": "b87242", "sat": 0.90, "rough_mul": 0.56, "rough_min": 0.24, "nscale": 0.44, "gi": Color(0.36, 0.22, 0.12)})

	# ---- Apricot & Citrus Orchard Flora, Lakeside Bluff, Crags & Lake Erehwon
	m.call("add", "gb.bark",      {"lib": "bark.bark015",             "tile": 1.6, "tint": "624a34", "sat": 0.82, "rough_add": 0.26, "nscale": 0.56, "gi": Color(0.18, 0.13, 0.09)})
	m.call("add", "gb.leaf",      {"lib": "ground.moss001",           "tile": 1.6, "tint": "467e3c", "sat": 0.88, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.14, 0.26, 0.12)})
	m.call("add", "gb.leaf.d",    {"lib": "ground.moss001",           "tile": 1.6, "tint": "2d5a2b", "sat": 0.86, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.10, 0.20, 0.09)})
	m.call("add", "gb.blossom",   {"lib": "cloth.cotton.muslin",      "tile": 1.2, "tint": "f6d4d8", "sat": 0.82, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.56, 0.46, 0.48)})
	m.call("add", "gb.apricot",   {"lib": "ceramic.terracotta",       "tile": 0.8, "tint": "f49830", "sat": 0.96, "rough_add": 0.14, "spec": 0.22, "gi": Color(0.54, 0.32, 0.08)})
	m.call("add", "gb.citrus",    {"lib": "ceramic.terracotta",       "tile": 0.8, "tint": "ecc834", "sat": 0.94, "rough_add": 0.14, "spec": 0.22, "gi": Color(0.50, 0.42, 0.10)})
	m.call("add", "gb.turf",      {"lib": "ground.turf.native",       "tile": 3.0, "tint": "547a3e", "sat": 0.84, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12, "gi": Color(0.16, 0.25, 0.11)})
	m.call("add", "gb.soil",      {"lib": "ground.moss001",           "tile": 2.0, "tint": "624a34", "sat": 0.80, "rough_add": 0.28, "nscale": 0.54, "spec": 0.12, "gi": Color(0.16, 0.12, 0.08)})
	m.call("add", "gb.hill",      {"lib": "ground.turf.native",       "tile": 6.5, "tint": "5e7c4c", "sat": 0.72, "rough_add": 0.32, "nscale": 0.46, "spec": 0.08, "gi": Color(0.18, 0.24, 0.14)})
	m.call("add", "gb.hill.far",  {"lib": "stone.ashlar.tuff",        "tile": 8.0, "tint": "7c90a4", "sat": 0.46, "rough_add": 0.38, "nscale": 0.32, "spec": 0.06, "gi": Color(0.24, 0.30, 0.36)})
	m.call("add", "gb.crag",      {"lib": "stone.ashlar.tuff",        "tile": 7.0, "tint": "706c64", "sat": 0.50, "rough_add": 0.36, "nscale": 0.54, "spec": 0.10, "gi": Color(0.18, 0.17, 0.16)})
	m.call("add", "gb.lake",      {"lib": "stone.basalt.polished",    "tile": 14.0, "tint": "1f5a78", "sat": 0.86, "rough_mul": 0.26, "rough_min": 0.10, "nscale": 0.16, "spec": 0.78, "gi": Color(0.06, 0.20, 0.28)})
	m.call("add", "gb.water.deep",{"lib": "stone.basalt.polished",    "tile": 2.4, "metal": 0.42, "tint": "0d3b46", "sat": 0.84, "rough_mul": 0.12, "rough_min": 0.04, "nscale": 0.26, "spec": 0.94, "gi": Color(0.03, 0.14, 0.18)})
	m.call("add", "gb.roof.tile", {"lib": "ceramic.terracotta",       "tile": 1.6, "tint": "b45c38", "sat": 0.88, "rough_add": 0.18, "nscale": 0.46, "gi": Color(0.36, 0.18, 0.10)})
	m.call("add", "gb.oak.d",     {"lib": "wood.plank.smoked",        "tile": 1.5, "tint": "4c3626", "sat": 0.76, "rough_add": 0.28, "nscale": 0.46, "gi": Color(0.14, 0.10, 0.07)})
	m.call("add", "gb.dome.in",   {"both": true, "lib": "tile.muqarnas.turquoise", "tile": 1.2, "tint": "1a3c64", "sat": 0.92, "rough_mul": 0.45, "rough_min": 0.20, "nscale": 0.34, "spec": 0.48, "gi": Color(0.08, 0.18, 0.32)})
	m.call("add", "gb.kashi.both",{"both": true, "lib": "tile.kashi.teal_relief",  "tile": 1.3, "tint": "1d8898", "sat": 0.94, "rough_mul": 0.38, "rough_min": 0.16, "nscale": 0.36, "spec": 0.62, "gi": Color(0.08, 0.32, 0.36)})

	# ---- Textiles, Rugs, Parchment, Honey & Milk
	m.call("add", "gb.rug",       {"lib": "cloth.rug.temple",         "tile": 1.5, "tint": "b24034", "sat": 0.88, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.36, 0.12, 0.10)})
	m.call("add", "gb.brocade",   {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "226686", "sat": 0.92, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.08, 0.22, 0.30)})
	m.call("add", "gb.saffron.c", {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "e49a2c", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.48, 0.32, 0.08)})
	m.call("add", "gb.indigo.c",  {"both": true, "lib": "cloth.velvet",          "tile": 1.4, "tint": "24346a", "sat": 0.90, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.08, 0.11, 0.24)})
	m.call("add", "gb.linen",     {"lib": "cloth.cotton.muslin",      "tile": 1.6, "tint": "ece2ce", "sat": 0.68, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.48, 0.42)})
	m.call("add", "gb.reed",      {"lib": "reed.mat.woven",           "tile": 1.6, "tint": "c8ad76", "sat": 0.82, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.40, 0.34, 0.22)})
	m.call("add", "gb.parch",     {"lib": "paper.parchment",          "tile": 1.2, "tint": "e8d8b0", "sat": 0.78, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.46, 0.36)})
	m.call("add", "gb.honey",     {"lib": "stone.alabaster",          "tile": 1.0, "tint": "e49e22", "sat": 0.96, "rough_mul": 0.45, "rough_min": 0.16, "nscale": 0.18, "gi": Color(0.50, 0.34, 0.06)})
	m.call("add", "gb.cheese",    {"lib": "stone.alabaster",          "tile": 1.0, "tint": "e8cf86", "sat": 0.80, "rough_mul": 0.60, "rough_min": 0.28, "nscale": 0.16, "gi": Color(0.48, 0.42, 0.24)})
	m.call("add", "gb.milk",      {"lib": "ceramic.mask.porcelain",   "tile": 1.2, "tint": "f4f0e4", "sat": 0.40, "rough_mul": 0.50, "rough_min": 0.20, "nscale": 0.08, "gi": Color(0.58, 0.56, 0.52)})

	# ---- Rill Water, Stained Glass & Dynamic 3-Tier Luminescence
	m.call("add", "gb.water.rill", {"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.08, 0.42, 0.50), "energy": 0.26, "tile": 2.6, "rim": 0.55, "lit": 1.0, "cast": false})
	m.call("add", "gb.glass.prism",{"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.92, 0.72, 0.36), "energy": 0.78, "tile": 1.4, "rim": 0.52, "lit": 1.0})
	m.call("add", "gb.glow.fire",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.66, 0.22), "energy": 2.75, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "gb.ember",      {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.34, 0.04), "energy": 3.20, "tile": 1.2, "rim": 0.45, "lit": 1.0})
	m.call("add", "gb.glow.cyan",  {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.24, 0.94, 0.98), "energy": 1.65, "tile": 1.5, "rim": 0.60, "lit": 1.0})
	m.call("add", "gb.glow.amber", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.58, 0.14), "energy": 2.15, "tile": 1.5, "rim": 0.58, "lit": 1.0})
