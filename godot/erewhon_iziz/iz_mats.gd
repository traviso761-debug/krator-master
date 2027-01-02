extends RefCounted
## CUSTOM IZIZ EMBASSY & TRADE MISSION FOR EREWHON — CANONICAL PBR MATERIALS.
## 100% mapped onto verified non-LFS pulled texture sets in `core/materials/library/` (0 missing!).
##
## Canon Palette Law (kits/iziz-vernacular/, kits/pylon/, LORE.md:304-356):
##   - Warm desert-sandstone render (#e9cb8c / #f1ece0 — STRICTLY NEVER pure #ffffff!)
##   - Battered sandstone ashlar, warm travertine, and Art Deco fluted limestone
##   - Vivid Iziz Orange (#e07a2a / #c4641e) quoins, awnings, banners, Twins choke-gauge
##   - Ribbed Verdigris Copper Dome (#4e8d7e) & weathered copper canopies
##   - Dark oiled hardwood jettied galleries (#4a2e1c) & hyper-mahogany court furniture
##   - Secondary deep teal (#2f8f8a) ceramic niche bands & glazed cab glass
##   - Gilt Imperial Sun-and-Orb finials (#d2a84a), burnished brass & wrought iron
##   - Warm electric filament sconces/chandeliers (#ffcf8a), green-shaded optical task lamp,
##     cool amber/cyan Ancient-radio scope, and warm altar taper glow.

static func add_all(m: RefCounted) -> void:
	# ---- Warm Desert-Sandstone Render, Battered Ashlar & Travertine (ZERO pure #fff!)
	m.call("add", "iz.sand",         {"lib": "plaster.ochre",            "tile": 2.4, "tint": "e9cb8c", "sat": 0.86, "rough_add": 0.22, "nscale": 0.34, "macro_k": 0.26, "gi": Color(0.56, 0.46, 0.28)})
	m.call("add", "iz.sand.d",       {"lib": "plaster.ochre",            "tile": 2.2, "tint": "cba668", "sat": 0.84, "rough_add": 0.24, "nscale": 0.40, "macro_k": 0.30, "gi": Color(0.44, 0.34, 0.20)})
	m.call("add", "iz.cream",        {"lib": "plaster.white_stucco_02",  "tile": 2.4, "tint": "f1ece0", "sat": 0.42, "rough_add": 0.24, "nscale": 0.30, "macro_k": 0.20, "gi": Color(0.58, 0.56, 0.50)})
	m.call("add", "iz.ashlar",       {"lib": "stone.sandstone.ashlar",   "tile": 2.2, "tint": "d4b178", "sat": 0.84, "rough_add": 0.18, "nscale": 0.48, "macro_k": 0.28, "gi": Color(0.46, 0.37, 0.24)})
	m.call("add", "iz.ashlar.d",     {"lib": "stone.ashlar.tuff",        "tile": 2.2, "tint": "9a8262", "sat": 0.72, "rough_add": 0.22, "nscale": 0.54, "macro_k": 0.32, "gi": Color(0.30, 0.25, 0.18)})
	m.call("add", "iz.trav",         {"lib": "stone.travertine",         "tile": 2.0, "tint": "e2cca0", "sat": 0.76, "rough_add": 0.16, "nscale": 0.32, "macro_k": 0.22, "gi": Color(0.52, 0.46, 0.34)})
	m.call("add", "iz.flag",         {"lib": "stone.travertine",         "tile": 2.8, "tint": "cfb484", "sat": 0.78, "rough_add": 0.20, "nscale": 0.40, "macro_k": 0.28, "gi": Color(0.44, 0.37, 0.26)})
	m.call("add", "iz.marble",       {"lib": "stone.marble.calacatta",   "tile": 2.2, "tint": "eae2d0", "sat": 0.45, "rough_mul": 0.74, "rough_min": 0.34, "nscale": 0.18, "macro_k": 0.14, "gi": Color(0.54, 0.51, 0.45)})
	m.call("add", "iz.marble.w",     {"lib": "stone.marble.ashlar",      "tile": 2.0, "tint": "dfd5be", "sat": 0.50, "rough_add": 0.16, "nscale": 0.22, "macro_k": 0.18, "gi": Color(0.48, 0.45, 0.39)})
	m.call("add", "iz.marble.d",     {"lib": "stone.marble.black",       "tile": 1.8, "tint": "464a50", "sat": 0.34, "rough_mul": 0.70, "rough_min": 0.30, "nscale": 0.20, "gi": Color(0.14, 0.15, 0.17)})
	m.call("add", "iz.alabaster",    {"lib": "stone.alabaster",          "tile": 1.8, "tint": "e8dec6", "sat": 0.52, "rough_add": 0.14, "nscale": 0.18, "gi": Color(0.52, 0.49, 0.41)})
	m.call("add", "iz.slate",        {"lib": "stone.flag.basalt",        "tile": 2.2, "tint": "7c828a", "sat": 0.34, "rough_add": 0.22, "nscale": 0.48, "macro_k": 0.28, "gi": Color(0.24, 0.26, 0.28)})
	m.call("add", "iz.vault.stone",  {"lib": "stone.ashlar.tuff",        "tile": 2.0, "tint": "8c8578", "sat": 0.46, "rough_add": 0.22, "nscale": 0.52, "macro_k": 0.30, "gi": Color(0.26, 0.25, 0.22)})
	m.call("add", "iz.poche",        {"lib": "brick.dark",               "tile": 3.0, "tint": "2d2a26", "sat": 0.35, "rough_add": 0.32, "nscale": 0.40, "spec": 0.10, "gi": Color(0.05, 0.05, 0.05)})
	m.call("add", "iz.bedrock",      {"lib": "stone.flag.basalt",        "tile": 4.0, "tint": "4c443a", "sat": 0.52, "rough_add": 0.36, "nscale": 0.54, "spec": 0.08, "gi": Color(0.12, 0.11, 0.09)})

	# ---- Signature Iziz Orange, Dasri Brick, Teal Ceramic Niche Bands & Reclaimed Ancient Casing
	m.call("add", "iz.orange",       {"lib": "plaster.limewash.red",     "tile": 2.0, "tint": "e07a2a", "sat": 0.96, "rough_add": 0.18, "nscale": 0.34, "macro_k": 0.22, "gi": Color(0.56, 0.28, 0.08)})
	m.call("add", "iz.orange.d",     {"lib": "plaster.limewash.red",     "tile": 2.0, "tint": "c4641e", "sat": 0.94, "rough_add": 0.20, "nscale": 0.38, "macro_k": 0.24, "gi": Color(0.46, 0.21, 0.06)})
	m.call("add", "iz.orange.paint", {"lib": "metal.plate.riveted.painted","tile": 1.6,"metal": 0.45,"tint": "e07a2a", "sat": 0.96, "rough_add": 0.12, "nscale": 0.26, "gi": Color(0.56, 0.28, 0.08)})
	m.call("add", "iz.cream.paint",  {"lib": "metal.plate.riveted.painted","tile": 1.6,"metal": 0.38,"tint": "e6d9b8", "sat": 0.58, "rough_add": 0.14, "nscale": 0.24, "gi": Color(0.54, 0.49, 0.39)})
	m.call("add", "iz.teal",         {"both": true, "lib": "tile.kashi.teal_relief",   "tile": 1.4, "tint": "2f8f8a", "sat": 0.92, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.32, "gi": Color(0.10, 0.34, 0.33)})
	m.call("add", "iz.teal.d",       {"both": true, "lib": "tile.muqarnas.turquoise",  "tile": 1.4, "tint": "226c68", "sat": 0.88, "rough_mul": 0.66, "rough_min": 0.28, "nscale": 0.34, "gi": Color(0.07, 0.24, 0.23)})
	m.call("add", "iz.celadon",      {"lib": "ceramic.celadon.glazed",   "tile": 1.6, "tint": "80b4a8", "sat": 0.78, "rough_mul": 0.64, "rough_min": 0.26, "nscale": 0.20, "gi": Color(0.24, 0.38, 0.35)})
	m.call("add", "iz.dasri.brick",  {"lib": "brick.hazarbaf.buff_rose", "tile": 2.0, "tint": "c88a68", "sat": 0.84, "rough_add": 0.20, "nscale": 0.48, "macro_k": 0.28, "gi": Color(0.42, 0.28, 0.20)})
	m.call("add", "iz.terra",        {"lib": "ceramic.terracotta",       "tile": 1.4, "tint": "b85e36", "sat": 0.86, "rough_add": 0.18, "nscale": 0.36, "gi": Color(0.38, 0.18, 0.10)})
	m.call("add", "iz.ancient",      {"lib": "metal.ancient.white",      "tile": 1.8, "metal": 0.36, "tint": "e2dcd0", "sat": 0.38, "rough_add": 0.16, "nscale": 0.24, "gi": Color(0.50, 0.49, 0.45)})

	# ---- Ribbed Verdigris Copper, Gilt Imperial Sun-and-Orb, Brass, Bronze & Industrial Iron/Steel
	m.call("add", "iz.copper.verd",  {"both": true, "lib": "metal.bronze.verdigris",         "tile": 1.8, "metal": 0.56, "tint": "4e8d7e", "sat": 0.88, "rough_add": 0.16, "nscale": 0.34, "gi": Color(0.16, 0.32, 0.28)})
	m.call("add", "iz.copper.rib",   {"both": true, "lib": "metal.copper.weathered.streaked","tile": 1.6, "metal": 0.68, "tint": "3c7064", "sat": 0.82, "rough_add": 0.14, "nscale": 0.32, "gi": Color(0.12, 0.24, 0.21)})
	m.call("add", "iz.copper.warm",  {"lib": "metal.copper.mantra",      "tile": 1.4, "metal": 0.84, "tint": "d88450", "sat": 0.88, "rough_mul": 0.52, "rough_min": 0.24, "nscale": 0.28, "gi": Color(0.46, 0.25, 0.14)})
	m.call("add", "iz.gilt",         {"lib": "metal.gilt.leaf",          "tile": 1.2, "metal": 0.86, "tint": "d2a84a", "sat": 0.90, "rough_mul": 0.44, "rough_min": 0.22, "nscale": 0.20, "gi": Color(0.52, 0.40, 0.16)})
	m.call("add", "iz.gilt.m",       {"lib": "metal.gilt.leaf",          "tile": 1.4, "metal": 0.68, "tint": "c69a42", "sat": 0.84, "rough_add": 0.24, "rough_min": 0.36, "nscale": 0.24, "gi": Color(0.44, 0.33, 0.14)})
	m.call("add", "iz.brass",        {"lib": "metal.brass.burnished",    "tile": 1.3, "metal": 0.82, "tint": "cfa450", "sat": 0.84, "rough_mul": 0.52, "rough_min": 0.24, "nscale": 0.24, "gi": Color(0.42, 0.32, 0.14)})
	m.call("add", "iz.bronze",       {"lib": "metal.bronze.clockwork",   "tile": 1.4, "metal": 0.78, "tint": "9a7848", "sat": 0.80, "rough_mul": 0.58, "rough_min": 0.28, "nscale": 0.28, "gi": Color(0.28, 0.21, 0.12)})
	m.call("add", "iz.iron",         {"lib": "metal.iron.pitted",        "tile": 1.4, "metal": 0.78, "tint": "383430", "sat": 0.30, "rough_mul": 0.68, "rough_min": 0.34, "nscale": 0.40, "gi": Color(0.11, 0.10, 0.10)})
	m.call("add", "iz.gunmetal",     {"lib": "metal.steel.hammered",     "tile": 1.4, "metal": 0.82, "tint": "5a6066", "sat": 0.28, "rough_mul": 0.58, "rough_min": 0.28, "nscale": 0.32, "gi": Color(0.18, 0.19, 0.20)})
	m.call("add", "iz.steel",        {"lib": "metal.steel.hammered",     "tile": 1.4, "metal": 0.86, "tint": "98a0a8", "sat": 0.24, "rough_mul": 0.50, "rough_min": 0.24, "nscale": 0.28, "gi": Color(0.32, 0.34, 0.36)})
	m.call("add", "iz.rubber",       {"lib": "leather.foundry.pigskin",  "tile": 1.2, "tint": "262422", "sat": 0.20, "rough_add": 0.32, "nscale": 0.42, "spec": 0.12, "gi": Color(0.06, 0.06, 0.06)})
	m.call("add", "iz.lead",         {"lib": "metal.pewter",             "tile": 1.2, "metal": 0.72, "tint": "767c84", "sat": 0.20, "rough_add": 0.22, "nscale": 0.32, "gi": Color(0.22, 0.23, 0.24)})

	# ---- Dark Oiled Hardwood Jettied Galleries, Mahogany, Crates & Imperial Fabrics
	m.call("add", "iz.hardwood",     {"lib": "wood.plank.smoked",        "tile": 2.0, "tint": "4a2e1c", "sat": 0.84, "rough_add": 0.18, "nscale": 0.40, "gi": Color(0.17, 0.11, 0.06)})
	m.call("add", "iz.hardwood.l",   {"lib": "wood.cedar.moorish",       "tile": 1.8, "tint": "825634", "sat": 0.86, "rough_add": 0.16, "nscale": 0.38, "gi": Color(0.28, 0.18, 0.10)})
	m.call("add", "iz.mahogany",     {"lib": "wood.carved.reddish",      "tile": 1.6, "tint": "6e3222", "sat": 0.86, "rough_add": 0.16, "nscale": 0.40, "gi": Color(0.22, 0.10, 0.07)})
	m.call("add", "iz.crate",        {"lib": "wood.oak.coopered",        "tile": 1.8, "tint": "966e46", "sat": 0.82, "rough_add": 0.22, "nscale": 0.40, "gi": Color(0.30, 0.22, 0.13)})
	m.call("add", "iz.lacquer.b",    {"lib": "wood.lacquer.black",       "tile": 1.4, "tint": "282222", "sat": 0.36, "rough_mul": 0.48, "rough_min": 0.20, "nscale": 0.20, "gi": Color(0.08, 0.07, 0.07)})
	m.call("add", "iz.awning.o",     {"both": true, "lib": "cloth.canvas.striped",  "tile": 1.6, "tint": "e07a2a", "sat": 0.94, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.54, 0.27, 0.08)})
	m.call("add", "iz.awning.c",     {"both": true, "lib": "cloth.cotton.muslin",   "tile": 1.6, "tint": "ece2c6", "sat": 0.55, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.52, 0.49, 0.40)})
	m.call("add", "iz.banner.o",     {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "d86820", "sat": 0.94, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.50, 0.23, 0.06)})
	m.call("add", "iz.crimson",      {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "9a2624", "sat": 0.90, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.34, 0.09, 0.08)})
	m.call("add", "iz.silk.teal",    {"both": true, "lib": "cloth.brocade.damask",  "tile": 1.4, "tint": "2d8f8a", "sat": 0.92, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.11, 0.34, 0.32)})
	m.call("add", "iz.rug",          {"lib": "cloth.rug.temple",         "tile": 1.6, "tint": "b8502a", "sat": 0.88, "rough_add": 0.36, "nscale": 0.30, "spec": 0.06, "gi": Color(0.38, 0.16, 0.09)})
	m.call("add", "iz.rug.teal",     {"lib": "cloth.rug.temple",         "tile": 1.6, "tint": "34928e", "sat": 0.92, "rough_add": 0.34, "nscale": 0.30, "spec": 0.08, "gi": Color(0.14, 0.36, 0.34)})
	m.call("add", "iz.velvet",       {"lib": "cloth.velvet",             "tile": 1.2, "tint": "242830", "sat": 0.42, "rough_add": 0.34, "spec": 0.10, "gi": Color(0.07, 0.08, 0.10)})
	m.call("add", "iz.leather",      {"lib": "leather.foundry.pigskin",  "tile": 1.2, "tint": "643e26", "sat": 0.82, "rough_add": 0.20, "nscale": 0.36, "spec": 0.16, "gi": Color(0.20, 0.12, 0.07)})
	m.call("add", "iz.parch",        {"lib": "paper.parchment",          "tile": 1.2, "tint": "e4d5b2", "sat": 0.76, "rough_add": 0.28, "spec": 0.10, "gi": Color(0.49, 0.44, 0.34)})
	m.call("add", "iz.green.shade",  {"both": true, "lib": "ceramic.celadon.glazed","tile": 1.2, "tint": "228c4e", "sat": 0.96, "rough_mul": 0.42, "rough_min": 0.16, "nscale": 0.16, "gi": Color(0.09, 0.34, 0.18)})

	# ---- Lake Erehwon Waterfront, Courtyard Palms, Laurel & Distant Hills
	m.call("add", "iz.water.lake",   {"both": true, "lib": "stone.basalt.polished",  "tint": "1f7a92", "sat": 0.94, "rough_mul": 0.12, "rough_min": 0.05, "spec": 0.92, "nscale": 0.24, "tile": 5.0, "cast": false, "gi": Color(0.07, 0.30, 0.38)})
	m.call("add", "iz.turf",         {"lib": "ground.turf.native",       "tile": 3.0, "tint": "4e743c", "sat": 0.84, "rough_add": 0.30, "nscale": 0.48, "spec": 0.10, "gi": Color(0.16, 0.25, 0.12)})
	m.call("add", "iz.hill",         {"lib": "ground.turf.native",       "tile": 6.0, "tint": "8a9486", "sat": 0.48, "rough_add": 0.38, "nscale": 0.48, "spec": 0.06, "gi": Color(0.26, 0.28, 0.25)})
	m.call("add", "iz.crag",         {"lib": "stone.sandstone.ashlar",   "tile": 6.0, "tint": "a0968c", "sat": 0.42, "rough_add": 0.40, "nscale": 0.52, "spec": 0.06, "gi": Color(0.30, 0.28, 0.26)})
	m.call("add", "iz.soil",         {"lib": "ground.moss001",           "tile": 2.0, "tint": "543e2a", "sat": 0.78, "rough_add": 0.30, "nscale": 0.52, "spec": 0.10, "gi": Color(0.15, 0.11, 0.07)})
	m.call("add", "iz.palm.bark",    {"lib": "bark.bark015",             "tile": 1.4, "tint": "6e523a", "sat": 0.80, "rough_add": 0.26, "nscale": 0.56, "gi": Color(0.21, 0.15, 0.10)})
	m.call("add", "iz.foliage",      {"both": true, "lib": "ground.moss001", "tile": 1.4, "tint": "386c36", "sat": 0.88, "rough_add": 0.28, "spec": 0.12, "gi": Color(0.12, 0.24, 0.11)})
	m.call("add", "iz.laurel",       {"both": true, "lib": "ground.moss001", "tile": 1.0, "tint": "2f7c3a", "sat": 0.92, "rough_add": 0.22, "spec": 0.16, "gi": Color(0.10, 0.28, 0.12)})

	# ---- Strict 3-Tier Lighting Emissives & True Alpha-Transparent Architectural Glass
	m.call("add", "iz.glow.elec",    {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.78, 0.42), "energy": 2.25, "tile": 1.4, "rim": 0.44, "lit": 1.0})
	m.call("add", "iz.glow.win",     {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.87, 0.58), "energy": 1.48, "tile": 1.6, "rim": 0.36, "lit": 1.0})
	m.call("add", "iz.glow.green",   {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.32, 0.96, 0.58), "energy": 1.95, "tile": 1.2, "rim": 0.44, "lit": 1.0})
	m.call("add", "iz.glow.amber",   {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.62, 0.16), "energy": 1.85, "tile": 1.2, "rim": 0.46, "lit": 1.0})
	m.call("add", "iz.glow.crt",     {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(1.00, 0.68, 0.24), "energy": 1.55, "tile": 1.0, "rim": 0.55, "lit": 1.0})
	m.call("add", "iz.glow.red",     {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.96, 0.22, 0.14), "energy": 1.75, "tile": 1.0, "rim": 0.50, "lit": 1.0})
	m.call("add", "iz.glow.flame",   {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.66, 0.20), "energy": 2.30, "tile": 1.2, "rim": 0.48, "lit": 1.0})
	m.call("add", "iz.glow.ore",     {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.42, 0.90, 0.82), "energy": 1.65, "tile": 0.8, "rim": 0.70, "lit": 1.0})

	var gl_clear := StandardMaterial3D.new()
	gl_clear.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gl_clear.albedo_color = Color(0.76, 0.90, 0.92, 0.14)
	gl_clear.roughness = 0.05
	gl_clear.metallic_specular = 0.82
	gl_clear.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.call("add", "iz.glass.clear", {"mat": gl_clear, "gi": Color(0.60, 0.72, 0.74), "cast": false, "lit": 1.0})

	var gl_teal := StandardMaterial3D.new()
	gl_teal.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gl_teal.albedo_color = Color(0.18, 0.52, 0.58, 0.72)
	gl_teal.roughness = 0.08
	gl_teal.metallic_specular = 0.85
	gl_teal.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.call("add", "iz.glass.teal", {"mat": gl_teal, "gi": Color(0.14, 0.40, 0.46), "cast": false, "lit": 1.0})
