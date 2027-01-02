extends RefCounted
## SUMMIT OF MT. ABORA PILGRIMAGE SHRINE MATERIALS.
## Deep charcoal volcanic andesite, warm ochre-red tuff, weathered Himalayan cedar soundboards,
## hammered brass prayer wheels & armillary rings, Azure-Dream cobalt-blue cloth & lotus tiles,
## 8 distinct Prismarchy enamel medallion hues, alpine volcanic scrub, shoreline reeds,
## sapphire crater-lake mirror water, and 3-tier Station-pass luminescence.
## 100% mapped onto verified pulled PBR texture sets in core/materials/library/ (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Volcanic Charcoal Andesite, Basalt, Ruddy Tuff, Travertine Trim & Solid Section Poché
	m.call("add", "ab.andesite",    {"lib": "stone.flag.basalt",      "tile": 2.2, "tint": "686d76", "sat": 0.34, "rough_add": 0.28, "nscale": 0.52, "spec": 0.09, "macro_k": 0.30, "gi": Color(0.20, 0.21, 0.24)})
	m.call("add", "ab.basalt",      {"lib": "stone.flag.basalt",      "tile": 2.0, "tint": "5a606a", "sat": 0.36, "rough_add": 0.28, "nscale": 0.54, "spec": 0.10, "macro_k": 0.28, "gi": Color(0.16, 0.17, 0.20)})
	m.call("add", "ab.basalt.d",    {"lib": "stone.flag.basalt",      "tile": 2.0, "tint": "4e545e", "sat": 0.36, "rough_add": 0.32, "nscale": 0.54, "spec": 0.11, "macro_k": 0.26, "gi": Color(0.13, 0.14, 0.17)})
	m.call("add", "ab.basalt.wet",  {"lib": "stone.flag.basalt",      "tile": 1.8, "tint": "485462", "sat": 0.38, "rough_mul": 0.82, "rough_min": 0.58, "nscale": 0.54, "spec": 0.16, "macro_k": 0.24, "gi": Color(0.11, 0.14, 0.18)})
	m.call("add", "ab.tuff",        {"lib": "stone.sandstone.ashlar", "tile": 2.0, "tint": "b66a48", "sat": 0.88, "rough_add": 0.22, "nscale": 0.52, "spec": 0.14, "macro_k": 0.26, "gi": Color(0.38, 0.22, 0.14)})
	m.call("add", "ab.tuff.d",      {"lib": "brick.dark",             "tile": 2.0, "tint": "8c4832", "sat": 0.86, "rough_add": 0.24, "nscale": 0.52, "spec": 0.12, "macro_k": 0.28, "gi": Color(0.30, 0.16, 0.10)})
	m.call("add", "ab.trav",        {"lib": "stone.travertine",       "tile": 2.2, "tint": "dcc69e", "sat": 0.78, "rough_add": 0.18, "nscale": 0.36, "spec": 0.16, "macro_k": 0.22, "gi": Color(0.48, 0.42, 0.31)})
	m.call("add", "ab.sand",        {"lib": "stone.sandstone.ashlar", "tile": 2.2, "tint": "c6a880", "sat": 0.80, "rough_add": 0.20, "nscale": 0.46, "spec": 0.14, "macro_k": 0.26, "gi": Color(0.42, 0.34, 0.23)})
	m.call("add", "ab.marble",      {"lib": "stone.marble.calacatta", "tile": 2.0, "tint": "e6e0d4", "sat": 0.46, "rough_add": 0.18, "nscale": 0.20, "spec": 0.24, "macro_k": 0.16, "gi": Color(0.52, 0.50, 0.45)})
	m.call("add", "ab.plaster",     {"lib": "plaster.white_stucco_02","tile": 2.4, "tint": "e4d6bc", "sat": 0.68, "rough_add": 0.22, "nscale": 0.28, "spec": 0.12, "macro_k": 0.18, "gi": Color(0.50, 0.45, 0.36)})
	m.call("add", "ab.ochre",       {"lib": "plaster.ochre",          "tile": 2.2, "tint": "d8a24a", "sat": 0.88, "rough_add": 0.20, "nscale": 0.32, "spec": 0.14, "macro_k": 0.20, "gi": Color(0.46, 0.34, 0.15)})
	m.call("add", "ab.poche",       {"both": true, "lib": "brick.dark","tile": 3.0, "tint": "14151a", "sat": 0.20, "rough_add": 0.48, "nscale": 0.30, "spec": 0.04, "gi": Color(0.03, 0.03, 0.04)})
	m.call("add", "ab.ash",         {"lib": "ash.hearth",             "tile": 1.4, "tint": "34302c", "sat": 0.22, "rough_add": 0.48, "nscale": 0.44, "spec": 0.05, "gi": Color(0.07, 0.06, 0.06)})

	# ---- Himalayan Cedar Soundboards, Smoked Walnut, Carved Timber & Coopered Oak (natural grain!)
	m.call("add", "ab.cedar",       {"lib": "wood.mahogany",          "tile": 2.0, "tint": "9a5e3a", "sat": 0.82, "rough_add": 0.30, "nscale": 0.36, "spec": 0.08, "gi": Color(0.30, 0.19, 0.11)})
	m.call("add", "ab.cedar.plank", {"lib": "wood.oak.coopered",      "tile": 2.0, "tint": "8c5d3a", "sat": 0.82, "rough_add": 0.24, "nscale": 0.36, "spec": 0.10, "gi": Color(0.28, 0.18, 0.10)})
	m.call("add", "ab.cedar.l",     {"lib": "wood.softwood",          "tile": 1.8, "tint": "c6925c", "sat": 0.78, "rough_add": 0.20, "nscale": 0.30, "spec": 0.10, "gi": Color(0.40, 0.28, 0.16)})
	m.call("add", "ab.cedar.both",  {"both": true, "lib": "wood.oak.coopered", "tile": 2.2, "tint": "8e5a38", "sat": 0.82, "rough_add": 0.24, "nscale": 0.36, "spec": 0.10, "gi": Color(0.28, 0.17, 0.10)})
	m.call("add", "ab.cedar.inlay", {"both": true, "lib": "wood.cedar.moorish","tile": 1.6, "tint": "865438", "sat": 0.80, "rough_add": 0.24, "nscale": 0.34, "spec": 0.10, "gi": Color(0.26, 0.16, 0.10)})
	m.call("add", "ab.walnut",      {"lib": "wood.plank.smoked",      "tile": 2.2, "tint": "543826", "sat": 0.80, "rough_add": 0.32, "nscale": 0.34, "spec": 0.06, "gi": Color(0.17, 0.11, 0.07)})
	m.call("add", "ab.carv.w",      {"lib": "wood.carved.reddish",    "tile": 1.5, "tint": "7c3c28", "sat": 0.88, "rough_add": 0.18, "nscale": 0.44, "spec": 0.12, "gi": Color(0.24, 0.12, 0.08)})
	m.call("add", "ab.oak",         {"lib": "wood.oak.coopered",      "tile": 2.0, "tint": "a27044", "sat": 0.84, "rough_add": 0.20, "nscale": 0.34, "spec": 0.12, "gi": Color(0.32, 0.22, 0.12)})

	# ---- Hammered Brass, Copper Prayer-Wheels, Gilt, Bronze, Exterior Copper-Slate Dome & Iron
	m.call("add", "ab.brass",       {"lib": "metal.brass.burnished",  "tile": 1.4, "metal": 0.72, "gain": 1.22, "tint": "e2ba5c", "sat": 0.90, "rough_mul": 0.56, "rough_min": 0.26, "nscale": 0.26, "gi": Color(0.48, 0.38, 0.16)})
	m.call("add", "ab.gilt",        {"lib": "metal.gilt.leaf",        "tile": 1.2, "metal": 0.88, "tint": "f2cc64", "sat": 0.92, "rough_mul": 0.52, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.52, 0.42, 0.16)})
	m.call("add", "ab.copper",      {"lib": "metal.copper.mantra",    "tile": 1.0, "metal": 0.84, "tint": "d88048", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.34, "gi": Color(0.44, 0.24, 0.12)})
	m.call("add", "ab.copper.w",    {"lib": "metal.copper.weathered.streaked", "tile": 1.6, "metal": 0.68, "tint": "4c7a6e", "sat": 0.82, "rough_mul": 0.72, "rough_min": 0.36, "nscale": 0.34, "gi": Color(0.16, 0.25, 0.22)})
	m.call("add", "ab.dome.ext",    {"both": true, "lib": "tile.dome.bannai", "tile": 2.4, "metal": 0.36, "tint": "466e6a", "sat": 0.74, "rough_mul": 0.74, "rough_min": 0.38, "nscale": 0.42, "gi": Color(0.14, 0.22, 0.21)})
	m.call("add", "ab.bronze",      {"lib": "metal.bronze.clockwork", "tile": 1.4, "metal": 0.76, "gain": 1.18, "tint": "b48c52", "sat": 0.86, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.32, "gi": Color(0.34, 0.25, 0.14)})
	m.call("add", "ab.bronze.d",    {"lib": "metal.bronze.black.inlaid","tile": 1.2, "metal": 0.70, "tint": "564a3a", "sat": 0.76, "rough_mul": 0.68, "rough_min": 0.32, "nscale": 0.34, "gi": Color(0.14, 0.12, 0.10)})
	m.call("add", "ab.iron",        {"lib": "metal.iron.pitted",      "tile": 1.4, "metal": 0.78, "tint": "545a64", "sat": 0.42, "rough_mul": 0.74, "rough_min": 0.38, "nscale": 0.40, "gi": Color(0.14, 0.15, 0.17)})

	# ---- Azure-Dream Cobalt, Glazed Lotus Tiles, Tocharian Syllabary Band & 8 Prismarchy Enamel Spokes!
	m.call("add", "ab.azure",       {"lib": "tile.muqarnas.turquoise","tile": 1.4, "tint": "254e8a", "sat": 0.96, "rough_mul": 0.72, "rough_min": 0.42, "nscale": 0.32, "spec": 0.16, "gi": Color(0.09, 0.18, 0.34)})
	m.call("add", "ab.kashi",       {"lib": "tile.kashi.teal_relief", "tile": 1.4, "tint": "228698", "sat": 0.94, "rough_mul": 0.56, "rough_min": 0.24, "nscale": 0.34, "gi": Color(0.08, 0.30, 0.36)})
	m.call("add", "ab.celadon",     {"lib": "ceramic.celadon.glazed", "tile": 1.5, "tint": "88beb2", "sat": 0.84, "rough_mul": 0.60, "rough_min": 0.22, "nscale": 0.22, "gi": Color(0.24, 0.38, 0.34)})
	m.call("add", "ab.band",        {"lib": "band.xanadu.twig",       "tile": 1.1, "tint": "dcb054", "sat": 0.90, "rough_add": 0.14, "nscale": 0.38, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "ab.terra",       {"lib": "ceramic.terracotta",     "tile": 1.5, "tint": "c0643c", "sat": 0.88, "rough_add": 0.18, "nscale": 0.40, "gi": Color(0.38, 0.20, 0.12)})

	# The 8 Pan-Prismarchy Spoke Enamel Medallions (Blue / Saffron / Gold / Crimson / Violet / Turquoise / White / Green)
	m.call("add", "ab.spoke.blue",      {"lib": "tile.muqarnas.turquoise", "tile": 1.2, "tint": "24529a", "sat": 0.96, "rough_mul": 0.52, "rough_min": 0.20, "gi": Color(0.10, 0.20, 0.38)})
	m.call("add", "ab.spoke.saffron",   {"lib": "ceramic.terracotta",      "tile": 1.2, "tint": "e89426", "sat": 0.96, "rough_mul": 0.56, "rough_min": 0.22, "gi": Color(0.48, 0.30, 0.08)})
	m.call("add", "ab.spoke.gold",      {"lib": "metal.gilt.leaf",         "tile": 1.2, "metal": 0.84, "tint": "f4cc42", "sat": 0.96, "rough_mul": 0.50, "rough_min": 0.22, "gi": Color(0.52, 0.42, 0.14)})
	m.call("add", "ab.spoke.crimson",   {"lib": "wood.lacquer.crimson",    "tile": 1.2, "tint": "b82a24", "sat": 0.96, "rough_mul": 0.52, "rough_min": 0.20, "gi": Color(0.38, 0.10, 0.08)})
	m.call("add", "ab.spoke.violet",    {"lib": "cloth.velvet",            "tile": 1.2, "tint": "623292", "sat": 0.94, "rough_add": 0.18, "gi": Color(0.22, 0.12, 0.34)})
	m.call("add", "ab.spoke.turquoise", {"lib": "tile.kashi.teal_relief",  "tile": 1.2, "tint": "20a6a8", "sat": 0.96, "rough_mul": 0.50, "rough_min": 0.18, "gi": Color(0.08, 0.36, 0.38)})
	m.call("add", "ab.spoke.white",     {"lib": "ceramic.mask.porcelain",  "tile": 1.2, "tint": "f2eee4", "sat": 0.32, "rough_mul": 0.48, "rough_min": 0.18, "gi": Color(0.56, 0.54, 0.50)})
	m.call("add", "ab.spoke.green",     {"lib": "stone.nephrite",          "tile": 1.2, "tint": "2e8854", "sat": 0.94, "rough_mul": 0.52, "rough_min": 0.20, "gi": Color(0.10, 0.30, 0.18)})

	# ---- Refuge Wool, Felt Curtains, Azure Brocade, Provisions & Parchment
	m.call("add", "ab.felt",        {"both": true, "lib": "cloth.velvet",          "tile": 1.6, "tint": "4c423a", "sat": 0.52, "rough_add": 0.34, "spec": 0.08, "gi": Color(0.16, 0.14, 0.12)})
	m.call("add", "ab.azure.c",     {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "244e8c", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.09, 0.18, 0.34)})
	m.call("add", "ab.saffron.c",   {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "e29628", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.48, 0.32, 0.08)})
	m.call("add", "ab.crimson.c",   {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "9a2622", "sat": 0.92, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.32, 0.09, 0.08)})
	m.call("add", "ab.rug",         {"lib": "cloth.rug.temple",        "tile": 1.5, "tint": "8a322e", "sat": 0.88, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.30, 0.12, 0.10)})
	m.call("add", "ab.wool.b",      {"lib": "cloth.cotton.muslin",     "tile": 1.5, "tint": "2e5282", "sat": 0.86, "rough_add": 0.32, "spec": 0.08, "gi": Color(0.12, 0.20, 0.32)})
	m.call("add", "ab.wool.o",      {"lib": "cloth.cotton.muslin",     "tile": 1.5, "tint": "c88a3e", "sat": 0.86, "rough_add": 0.32, "spec": 0.08, "gi": Color(0.40, 0.28, 0.12)})
	m.call("add", "ab.linen",       {"lib": "cloth.cotton.muslin",     "tile": 1.6, "tint": "ece2ce", "sat": 0.62, "rough_add": 0.26, "spec": 0.10, "gi": Color(0.50, 0.48, 0.42)})
	m.call("add", "ab.reed",        {"lib": "reed.mat.woven",          "tile": 1.6, "tint": "c2a672", "sat": 0.82, "rough_add": 0.26, "spec": 0.10, "gi": Color(0.38, 0.32, 0.22)})
	m.call("add", "ab.parch",       {"lib": "paper.parchment",         "tile": 1.2, "tint": "e8d8b0", "sat": 0.78, "rough_add": 0.24, "spec": 0.10, "gi": Color(0.50, 0.46, 0.36)})
	m.call("add", "ab.honey",       {"lib": "stone.alabaster",         "tile": 1.0, "tint": "e49c20", "sat": 0.96, "rough_mul": 0.44, "rough_min": 0.16, "nscale": 0.16, "gi": Color(0.50, 0.34, 0.06)})
	m.call("add", "ab.milk",        {"lib": "ceramic.mask.porcelain",  "tile": 1.2, "tint": "f4f0e6", "sat": 0.38, "rough_mul": 0.48, "rough_min": 0.20, "nscale": 0.08, "gi": Color(0.58, 0.56, 0.52)})
	m.call("add", "ab.wax",         {"lib": "stone.alabaster",         "tile": 1.0, "tint": "ebd498", "sat": 0.76, "rough_add": 0.22, "nscale": 0.18, "spec": 0.18, "gi": Color(0.48, 0.40, 0.24)})

	# ---- Bare Matte Volcanic Andesite/Scoria Massifs, Wind-Bent Scrub, Crater Reeds & Misty Deep Valley (ZERO SNOW!)
	m.call("add", "ab.crag",        {"both": true, "lib": "brick.dark",         "tile": 24.0, "tint": "383539", "sat": 0.14, "rough_add": 0.50, "nscale": 0.24, "spec": 0.01, "gi": Color(0.10, 0.09, 0.10)})
	m.call("add", "ab.scoria",      {"both": true, "lib": "brick.dark",         "tile": 22.0, "tint": "643c2c", "sat": 0.54, "rough_add": 0.50, "nscale": 0.24, "spec": 0.01, "gi": Color(0.18, 0.11, 0.08)})
	m.call("add", "ab.hill.far",    {"both": true, "lib": "brick.dark",         "tile": 26.0, "tint": "464b56", "sat": 0.20, "rough_add": 0.52, "nscale": 0.18, "spec": 0.01, "gi": Color(0.13, 0.14, 0.17)})
	m.call("add", "ab.hill.mist",   {"both": true, "lib": "brick.dark",         "tile": 28.0, "tint": "4a5260", "sat": 0.18, "rough_add": 0.54, "nscale": 0.12, "spec": 0.01, "gi": Color(0.14, 0.16, 0.20)})
	m.call("add", "ab.turf",        {"lib": "ground.turf.native",      "tile": 3.0, "tint": "4e643a", "sat": 0.72, "rough_add": 0.36, "nscale": 0.50, "spec": 0.08, "gi": Color(0.14, 0.19, 0.10)})
	m.call("add", "ab.bark",        {"lib": "bark.bark015",            "tile": 1.6, "tint": "5e4736", "sat": 0.76, "rough_add": 0.30, "nscale": 0.58, "spec": 0.08, "gi": Color(0.18, 0.13, 0.09)})
	m.call("add", "ab.scrub",       {"lib": "ground.moss001",          "tile": 1.6, "tint": "548046", "sat": 0.82, "rough_add": 0.30, "spec": 0.08, "gi": Color(0.17, 0.26, 0.14)})
	m.call("add", "ab.scrub.d",     {"lib": "ground.moss001",          "tile": 1.6, "tint": "3c6134", "sat": 0.80, "rough_add": 0.32, "spec": 0.08, "gi": Color(0.12, 0.20, 0.10)})
	m.call("add", "ab.reed.g",      {"lib": "ground.moss001",          "tile": 1.2, "tint": "548244", "sat": 0.84, "rough_add": 0.30, "spec": 0.08, "gi": Color(0.16, 0.26, 0.13)})
	m.call("add", "ab.reed.dry",    {"lib": "reed.mat.woven",          "tile": 1.2, "tint": "c0a266", "sat": 0.80, "rough_add": 0.34, "spec": 0.08, "gi": Color(0.36, 0.29, 0.18)})
	m.call("add", "ab.crater.water",{"both": true, "lib": "stone.basalt.polished", "tile": 8.0, "tint": "103854", "sat": 0.88, "rough_mul": 0.22, "rough_min": 0.10, "nscale": 0.16, "spec": 0.75, "gi": Color(0.03, 0.11, 0.17)})
	m.call("add", "ab.lake.far",    {"both": true, "lib": "stone.basalt.polished", "tile": 24.0, "tint": "4a6882", "sat": 0.42, "rough_mul": 0.48, "rough_min": 0.34, "nscale": 0.10, "spec": 0.28, "gi": Color(0.14, 0.20, 0.26)})

	# ---- 3-Tier Luminescence: Hearth Amber, Butter-Lamps, Leaded Glass & Glazier Station-Pass Prisms!
	m.call("add", "ab.win.glass",   {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.56, 0.72, 0.88), "energy": 0.42, "tile": 1.2, "rim": 0.42, "lit": 1.0, "cast": false})
	m.call("add", "ab.mineral.pool",{"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.16, 0.56, 0.52), "energy": 0.62, "tile": 2.4, "rim": 0.52, "lit": 1.0, "cast": false})
	m.call("add", "ab.water.glow",  {"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.08, 0.36, 0.52), "energy": 0.24, "tile": 2.8, "rim": 0.48, "lit": 1.0, "cast": false})
	m.call("add", "ab.glow.fire",   {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.60, 0.16), "energy": 2.60, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "ab.glow.candle", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.56, 0.14), "energy": 2.45, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "ab.ember",       {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.32, 0.04), "energy": 3.10, "tile": 1.2, "rim": 0.45, "lit": 1.0})
	m.call("add", "ab.glow.cyan",   {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.22, 0.88, 0.94), "energy": 1.25, "tile": 1.5, "rim": 0.55, "lit": 1.0})
	m.call("add", "ab.glow.amber",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.56, 0.14), "energy": 1.85, "tile": 1.5, "rim": 0.55, "lit": 1.0})
	m.call("add", "ab.glow.lotus",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.72, 0.24), "energy": 2.85, "tile": 1.2, "rim": 0.55, "lit": 1.0})
	m.call("add", "ab.glow.blue",   {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.18, 0.56, 0.96), "energy": 1.45, "tile": 1.2, "rim": 0.55, "lit": 1.0})
