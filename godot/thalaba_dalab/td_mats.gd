extends RefCounted
## DALAB TRADE MISSION & BIO-HUB MATERIALS (2026-12-30).
## Canon Axiom: "What is grown is refined, what is built is crude, and what is copied is huge."
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Crude Masonry, Cyclopean Andesite & Warm Shumar Stone (Thalaba blend)
	m.call("add", "td.shumar",    {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "c6a882", "sat": 0.84, "rough_add": 0.16, "nscale": 0.48, "macro_k": 0.30, "gi": Color(0.42, 0.34, 0.24)})
	m.call("add", "td.shumar.d",  {"lib": "stone.ashlar.tuff",      "tile": 2.2, "tint": "9a7d5c", "sat": 0.82, "rough_add": 0.18, "nscale": 0.55, "macro_k": 0.32, "gi": Color(0.28, 0.22, 0.16)})
	m.call("add", "td.andesite",  {"lib": "stone.flag.basalt",      "tile": 2.4, "tint": "767874", "sat": 0.55, "rough_add": 0.20, "nscale": 0.60, "macro_k": 0.34, "gi": Color(0.20, 0.21, 0.20)})
	m.call("add", "td.andesite.d",{"lib": "stone.flag.basalt",      "tile": 2.0, "tint": "4c5052", "sat": 0.55, "rough_add": 0.18, "nscale": 0.54, "macro_k": 0.34, "gi": Color(0.12, 0.13, 0.14)})
	m.call("add", "td.cut",       {"lib": "stone.sandstone.ashlar", "tile": 2.0, "tint": "b4a288", "sat": 0.78, "rough_add": 0.15, "nscale": 0.46, "macro_k": 0.28, "gi": Color(0.36, 0.32, 0.25)})
	m.call("add", "td.carved",    {"lib": "stone.sandstone.ashlar", "tile": 1.3, "tint": "ccb48e", "sat": 0.80, "rough_add": 0.14, "nscale": 0.62, "macro_k": 0.24, "gi": Color(0.40, 0.34, 0.25)})
	m.call("add", "td.trav",      {"lib": "stone.travertine",       "tile": 1.8, "tint": "cfb084", "sat": 0.86, "rough_add": 0.16, "nscale": 0.34, "macro_k": 0.22, "gi": Color(0.46, 0.38, 0.28)})
	m.call("add", "td.scrub",     {"lib": "stone.ashlar.tuff",      "tile": 1.8, "tint": "8a9092", "sat": 0.45, "rough_add": 0.12, "nscale": 0.34, "macro_k": 0.22, "gi": Color(0.24, 0.26, 0.27)})
	m.call("add", "td.poche",     {"lib": "brick.dark",             "tile": 3.0, "tint": "343638", "sat": 0.40, "rough_add": 0.28, "nscale": 0.42, "spec": 0.12, "gi": Color(0.06, 0.06, 0.07)})

	# ---- Cahokian Rammed Earth, Mud Brick & Living Highland Turf Mounds
	m.call("add", "td.earth",     {"lib": "plaster.ochre",          "tile": 2.8, "tint": "8c6442", "sat": 0.80, "rough_add": 0.28, "nscale": 0.56, "macro_k": 0.34, "spec": 0.12, "gi": Color(0.28, 0.20, 0.13)})
	m.call("add", "td.adobe",     {"lib": "plaster.ochre",          "tile": 2.2, "tint": "c49e72", "sat": 0.84, "rough_add": 0.22, "nscale": 0.44, "spec": 0.14, "gi": Color(0.38, 0.30, 0.20)})
	m.call("add", "td.earth.f",   {"lib": "stone.ashlar.tuff",      "tile": 2.6, "tint": "8c765a", "sat": 0.78, "rough_add": 0.24, "nscale": 0.46, "spec": 0.14, "gi": Color(0.24, 0.20, 0.15)})
	m.call("add", "td.turf",      {"lib": "ground.turf.native",     "tile": 2.8, "tint": "5a7644", "sat": 0.84, "rough_add": 0.28, "nscale": 0.52, "spec": 0.12, "gi": Color(0.16, 0.22, 0.12)})
	m.call("add", "td.hill",      {"lib": "ground.turf.native",     "tile": 4.2, "tint": "62744a", "sat": 0.78, "rough_add": 0.30, "nscale": 0.48, "spec": 0.12, "gi": Color(0.18, 0.22, 0.14)})
	m.call("add", "td.crag",      {"lib": "stone.flag.basalt",      "tile": 6.0, "tint": "5e6268", "sat": 0.55, "rough_add": 0.34, "nscale": 0.56, "spec": 0.10, "gi": Color(0.14, 0.15, 0.17)})
	m.call("add", "td.soil",      {"lib": "ground.moss001",         "tile": 2.0, "tint": "5a4230", "sat": 0.82, "rough_add": 0.28, "nscale": 0.56, "spec": 0.12, "gi": Color(0.14, 0.10, 0.07)})
	m.call("add", "td.sulfur",    {"lib": "stone.alabaster",        "tile": 1.6, "tint": "e2cc46", "sat": 0.94, "rough_add": 0.24, "nscale": 0.54, "spec": 0.16, "gi": Color(0.46, 0.40, 0.12)})

	# ---- Refined Glazed Celadon & Turquoise Stoneware (Vats, Rotunda, Amphorae)
	m.call("add", "td.celadon",   {"lib": "ceramic.celadon.glazed", "tile": 1.8, "tint": "9ac4b8", "sat": 0.86, "rough_mul": 0.65, "rough_min": 0.22, "nscale": 0.22, "macro_k": 0.14, "gi": Color(0.28, 0.42, 0.38)})
	m.call("add", "td.celadon.d", {"lib": "ceramic.celadon.glazed", "tile": 1.6, "tint": "46807c", "sat": 0.90, "rough_mul": 0.60, "rough_min": 0.20, "nscale": 0.20, "gi": Color(0.12, 0.28, 0.26)})
	m.call("add", "td.glaze",     {"lib": "ceramic.mask.porcelain", "tile": 1.6, "tint": "d8d0bc", "sat": 0.72, "rough_mul": 0.62, "rough_min": 0.22, "nscale": 0.18, "gi": Color(0.46, 0.44, 0.38)})
	m.call("add", "td.kashi",     {"lib": "tile.kashi.teal_relief", "tile": 1.4, "tint": "388c8c", "sat": 0.92, "rough_mul": 0.62, "rough_min": 0.22, "nscale": 0.36, "gi": Color(0.10, 0.30, 0.30)})
	m.call("add", "td.terra",     {"lib": "ceramic.terracotta",     "tile": 1.4, "tint": "b46240", "sat": 0.88, "rough_add": 0.14, "nscale": 0.38, "gi": Color(0.36, 0.18, 0.11)})
	m.call("add", "td.terra.d",   {"lib": "ceramic.terracotta",     "tile": 1.4, "tint": "6c4434", "sat": 0.78, "rough_add": 0.18, "nscale": 0.42, "gi": Color(0.18, 0.11, 0.08)})
	m.call("add", "td.plaster",   {"lib": "plaster.ochre",          "tile": 2.0, "tint": "d6b888", "sat": 0.82, "rough_add": 0.18, "nscale": 0.28, "gi": Color(0.44, 0.36, 0.24)})

	# ---- Metals: Cahokian Copper Repousse, Bronze, Iron, Gilt & Strict Ancient White Alloy
	m.call("add", "td.copper",    {"lib": "metal.copper.mantra",             "tile": 1.2, "metal": 0.92, "tint": "d68452", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.24, "nscale": 0.36, "gi": Color(0.44, 0.24, 0.14)})
	m.call("add", "td.copper.w",  {"lib": "metal.copper.weathered.streaked", "tile": 1.6, "metal": 0.76, "tint": "8a9e88", "sat": 0.82, "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.34, "gi": Color(0.24, 0.30, 0.24)})
	m.call("add", "td.bronze",    {"lib": "metal.bronze.clockwork",          "tile": 1.4, "metal": 0.88, "tint": "9e8254", "sat": 0.82, "rough_mul": 0.64, "rough_min": 0.28, "nscale": 0.32, "gi": Color(0.30, 0.24, 0.14)})
	m.call("add", "td.bronze.d",  {"lib": "metal.bronze.black.inlaid",       "tile": 1.2, "metal": 0.88, "tint": "46423a", "rough_mul": 0.68, "rough_min": 0.30, "nscale": 0.34, "gi": Color(0.12, 0.11, 0.09)})
	m.call("add", "td.iron",      {"lib": "metal.iron.pitted",               "tile": 1.4, "metal": 0.86, "tint": "54585c", "rough_mul": 0.74, "rough_min": 0.36, "nscale": 0.42, "gi": Color(0.14, 0.15, 0.16)})
	m.call("add", "td.gilt",      {"lib": "metal.gilt.leaf",                 "tile": 1.2, "metal": 0.96, "tint": "e8c45c", "sat": 0.92, "rough_mul": 0.46, "rough_min": 0.20, "nscale": 0.24, "gi": Color(0.50, 0.40, 0.14)})
	# Smooth white Ancient alloy — seamless satin ceramic-white bulkheads (ZERO brick seams!) strictly for Relic Sanctum!
	m.call("add", "td.anc.white", {"lib": "stone.alabaster",           "tile": 5.5, "metal": 0.14, "tint": "eaf1f4", "sat": 0.15, "rough_mul": 0.42, "rough_min": 0.18, "nscale": 0.04, "macro_k": 0.05, "gi": Color(0.58, 0.64, 0.66)})
	m.call("add", "td.anc.trim",  {"lib": "metal.pewter",              "tile": 3.2, "metal": 0.38, "tint": "b4c4ca", "sat": 0.25, "rough_mul": 0.48, "rough_min": 0.18, "nscale": 0.08, "gi": Color(0.36, 0.44, 0.46)})
	m.call("add", "td.anc.floor", {"lib": "metal.pewter",              "tile": 3.6, "metal": 0.16, "tint": "768d96", "sat": 0.28, "rough_add": 0.14, "nscale": 0.08, "spec": 0.24, "gi": Color(0.24, 0.32, 0.36)})

	# ---- Timber, Pleached Rootwood, Cultured Hide & Textiles
	m.call("add", "td.cedar",     {"lib": "wood.oak.coopered",       "tile": 2.4, "tint": "7c4e2e", "sat": 0.84, "rough_add": 0.18, "nscale": 0.34, "gi": Color(0.24, 0.15, 0.09)})
	m.call("add", "td.beam",      {"lib": "wood.plank.smoked",       "tile": 2.2, "tint": "5c3c26", "sat": 0.80, "rough_add": 0.18, "nscale": 0.42, "gi": Color(0.18, 0.12, 0.07)})
	m.call("add", "td.carv.w",    {"lib": "wood.carved.reddish",     "tile": 1.6, "tint": "783e2a", "sat": 0.86, "rough_add": 0.14, "nscale": 0.44, "gi": Color(0.22, 0.12, 0.08)})
	m.call("add", "td.root",      {"lib": "bark.bark015",            "tile": 1.6, "tint": "5c4c34", "sat": 0.82, "rough_add": 0.24, "nscale": 0.58, "gi": Color(0.16, 0.14, 0.09)})
	m.call("add", "td.rug",       {"lib": "cloth.rug.temple",        "tile": 1.5, "tint": "a64c38", "sat": 0.86, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.32, 0.15, 0.10)})
	m.call("add", "td.hide.roof", {"both": true, "lib": "cloth.cotton.muslin",     "tile": 2.2, "tint": "e2cca0", "sat": 0.82, "rough_add": 0.18, "nscale": 0.26, "spec": 0.16, "gi": Color(0.50, 0.44, 0.32)})
	m.call("add", "td.hide.sewn", {"both": true, "lib": "cloth.linen.stained_apron","tile": 1.8, "tint": "b4885c", "sat": 0.84, "rough_add": 0.20, "nscale": 0.34, "spec": 0.16, "gi": Color(0.36, 0.26, 0.16)})
	m.call("add", "td.leather",   {"lib": "leather.foundry.pigskin", "tile": 1.2, "tint": "5c3c28", "rough_add": 0.16, "nscale": 0.36, "spec": 0.16, "gi": Color(0.18, 0.11, 0.07)})
	m.call("add", "td.banner.eye",{"both": true, "lib": "cloth.brocade.damask",    "tile": 1.4, "tint": "287a74", "sat": 0.90, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.08, 0.26, 0.24)})
	m.call("add", "td.cloth.ochre",{"both": true,"lib": "cloth.linen.stained_apron","tile": 1.6, "tint": "cc9644", "sat": 0.88, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.42, 0.30, 0.12)})
	m.call("add", "td.cloth.tartan",{"both": true,"lib": "cloth.canvas.striped",   "tile": 0.6, "tint": "98342c", "sat": 0.92, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.30, 0.10, 0.08)})
	m.call("add", "td.linen",     {"lib": "cloth.cotton.muslin",     "tile": 1.4, "tint": "d4cbb8", "sat": 0.70, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.44, 0.42, 0.36)})
	m.call("add", "td.lizard",    {"lib": "leather.foundry.pigskin", "tile": 0.9, "tint": "566e4a", "sat": 0.82, "rough_add": 0.16, "nscale": 0.48, "gi": Color(0.16, 0.22, 0.14)})

	# ---- Botanical / Godshearth Caldera Flora & Wax
	m.call("add", "td.leaf",      {"lib": "ground.moss001",          "tile": 1.4, "tint": "467642", "sat": 0.88, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.14, 0.24, 0.12)})
	m.call("add", "td.leaf.ember",{"lib": "ground.moss001",          "tile": 1.2, "tint": "c86a28", "sat": 0.94, "rough_add": 0.22, "spec": 0.14, "gi": Color(0.42, 0.20, 0.08)})
	m.call("add", "td.wax",       {"lib": "stone.alabaster",         "tile": 1.0, "tint": "e4c878", "sat": 0.84, "rough_mul": 0.68, "rough_min": 0.26, "nscale": 0.16, "gi": Color(0.48, 0.40, 0.22)})

	# ---- Glazing, Mineral Water & Strict 3-Tier Luminescence
	m.call("add", "td.glow.fire",     {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.54, 0.16), "energy": 1.75, "tile": 1.4, "rim": 0.45, "lit": 1.0})
	m.call("add", "td.ember",         {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.36, 0.05), "energy": 1.95, "tile": 1.4, "rim": 0.35, "lit": 1.0})
	m.call("add", "td.glow.biogel",   {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.24, 0.88, 0.42), "energy": 1.20, "tile": 1.6, "rim": 0.58, "lit": 1.0})
	m.call("add", "td.glow.emberleaf",{"both": true, "s": "sn_glow", "lib": "ground.moss001",         "glow": Vector3(0.96, 0.44, 0.12), "energy": 1.05, "tile": 1.2, "rim": 0.42, "lit": 1.0})
	m.call("add", "td.glow.god",      {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.36, 0.90, 0.94), "energy": 1.35, "tile": 1.5, "rim": 0.62, "lit": 1.0})
	m.call("add", "td.glow.clin",     {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.84, 0.92, 0.94), "energy": 1.30, "tile": 1.6, "rim": 0.35, "lit": 1.0})
	m.call("add", "td.glass.teal",    {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.24, 0.62, 0.66), "energy": 0.52, "tile": 1.5, "rim": 0.68, "lit": 1.0})
	m.call("add", "td.glass.obs",     {"both": true, "lib": "glass.moonglass.leaded",                 "tint": "4aa4a8", "rough_mul": 0.22, "rough_min": 0.08, "alpha": 0.24, "spec": 0.65, "cast": false})
	m.call("add", "td.glass.clear",   {"both": true, "lib": "glass.frosted",                          "tint": "b4d6d8", "rough_mul": 0.24, "rough_min": 0.08, "alpha": 0.30, "spec": 0.65, "cast": false})
	m.call("add", "td.water.rill",    {"both": true, "s": "sn_glow", "lib": "ground.moss001",         "glow": Vector3(0.18, 0.72, 0.44), "energy": 0.62, "tile": 2.0, "rim": 0.45, "lit": 1.0, "cast": false})
