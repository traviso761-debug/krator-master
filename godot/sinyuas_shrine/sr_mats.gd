extends RefCounted
## SINYUAS-RILZ MOVING REED SHRINE MATERIALS (2026-12-30).
## Golden dried totora-reed bundles, parabolic Mudhif arches, indigo-and-ochre woven prayer mats,
## dark pitch-caulked cedar pontoons, weathered stilt timber, wet lake-shore ghat stone,
## lacquered teal & indigo prayer drums, Pleasure-Dome crimson lacquer, glowing cobalt blue-lotus
## petals, oiled beeswax lanterns, hooded Azure Dream night lamps & shimmering turquoise marsh water.
## 100% mapped onto verified non-LFS pulled PBR texture sets in `core/materials/library/` (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Bundled Totora Reed, Mudhif Arches, Checkerboard Woven Mats & Hemp Lashings
	m.call("add", "sr.reed.gold",   {"lib": "reed.mat.woven",         "tile": 1.3, "tint": "dfbe6e", "sat": 0.90, "rough_add": 0.22, "nscale": 0.62, "spec": 0.14, "macro_k": 0.26, "gi": Color(0.48, 0.39, 0.20)})
	m.call("add", "sr.reed.rib",    {"lib": "reed.mat.woven",         "tile": 1.0, "tint": "c89848", "sat": 0.92, "rough_add": 0.20, "nscale": 0.68, "spec": 0.14, "macro_k": 0.24, "gi": Color(0.42, 0.30, 0.14)})
	m.call("add", "sr.reed.thatch", {"both": true, "lib": "reed.mat.woven", "tile": 1.5, "tint": "c6a45c", "sat": 0.88, "rough_add": 0.26, "nscale": 0.64, "spec": 0.12, "macro_k": 0.28, "gi": Color(0.42, 0.34, 0.18)})
	m.call("add", "sr.reed.mat",    {"lib": "reed.mat.woven",         "tile": 1.4, "tint": "e2c684", "sat": 0.84, "rough_add": 0.24, "nscale": 0.56, "spec": 0.14, "macro_k": 0.22, "gi": Color(0.50, 0.42, 0.26)})
	m.call("add", "sr.reed.wet",    {"lib": "reed.mat.woven",         "tile": 1.3, "tint": "5f5236", "sat": 0.78, "rough_mul": 0.72, "nscale": 0.62, "spec": 0.26, "macro_k": 0.28, "gi": Color(0.18, 0.15, 0.09)})
	m.call("add", "sr.reed.check",  {"lib": "cloth.canvas.striped",   "tile": 1.3, "tint": "d89e3c", "sat": 0.94, "rough_add": 0.24, "nscale": 0.42, "spec": 0.12, "gi": Color(0.44, 0.31, 0.14)})
	m.call("add", "sr.reed.indmat", {"lib": "cloth.damask.maze",      "tile": 1.4, "tint": "2a4e90", "sat": 0.90, "rough_add": 0.24, "nscale": 0.56, "spec": 0.14, "gi": Color(0.09, 0.17, 0.34)})
	m.call("add", "sr.rope",        {"lib": "cyber.cable.bundle",     "tile": 0.8, "metal": 0.0, "tint": "b48e54", "sat": 0.84, "rough_add": 0.28, "nscale": 0.64, "spec": 0.12, "gi": Color(0.36, 0.28, 0.16)})
	m.call("add", "sr.lash.ind",    {"lib": "cyber.cable.bundle",     "tile": 0.8, "metal": 0.0, "tint": "243c78", "sat": 0.92, "rough_add": 0.24, "nscale": 0.58, "spec": 0.14, "gi": Color(0.08, 0.14, 0.28)})

	# ---- Pitch-Caulked Cedar Pontoons, Carved Joinery, Stilt Timber & Xanadu Lacquer
	m.call("add", "sr.cedar.pitch", {"lib": "wood.plank.smoked",      "tile": 2.0, "tint": "3e2c20", "sat": 0.78, "rough_add": 0.16, "nscale": 0.42, "spec": 0.22, "gi": Color(0.12, 0.08, 0.06)})
	m.call("add", "sr.cedar",       {"lib": "wood.softwood",          "tile": 2.0, "tint": "8a5230", "sat": 0.84, "rough_add": 0.18, "nscale": 0.40, "gi": Color(0.28, 0.16, 0.10)})
	m.call("add", "sr.cedar.carv",  {"lib": "wood.carved.reddish",    "tile": 2.6, "tint": "723822", "sat": 0.84, "rough_add": 0.22, "nscale": 0.24, "spec": 0.16, "gi": Color(0.24, 0.12, 0.08)})
	m.call("add", "sr.timber",      {"lib": "wood.oak.coopered",      "tile": 1.15, "tint": "9a7044", "sat": 0.82, "rough_add": 0.22, "nscale": 0.20, "gi": Color(0.32, 0.23, 0.14)})
	m.call("add", "sr.timber.wet",  {"lib": "wood.plank.smoked",      "tile": 1.8, "tint": "453528", "sat": 0.72, "rough_mul": 0.66, "nscale": 0.44, "spec": 0.28, "gi": Color(0.15, 0.12, 0.09)})
	m.call("add", "sr.softwood",    {"lib": "wood.softwood",          "tile": 1.8, "tint": "c69e68", "sat": 0.82, "rough_add": 0.20, "nscale": 0.34, "gi": Color(0.40, 0.31, 0.20)})
	m.call("add", "sr.lacq.teal",   {"lib": "tile.kashi.teal_relief", "tile": 1.3, "tint": "1c8898", "sat": 0.94, "rough_mul": 0.50, "rough_min": 0.18, "nscale": 0.30, "gi": Color(0.08, 0.30, 0.34)})
	m.call("add", "sr.lacq.ind",    {"lib": "tile.muqarnas.turquoise","tile": 1.3, "tint": "224a94", "sat": 0.95, "rough_mul": 0.50, "rough_min": 0.18, "nscale": 0.30, "gi": Color(0.08, 0.17, 0.34)})
	m.call("add", "sr.lacq.crim",   {"lib": "wood.lacquer.crimson",   "tile": 1.5, "tint": "b4241e", "sat": 0.96, "rough_mul": 0.40, "rough_min": 0.18, "nscale": 0.24, "gi": Color(0.38, 0.08, 0.06)})
	m.call("add", "sr.lacq.blk",    {"lib": "wood.lacquer.black",     "tile": 1.6, "tint": "26282e", "sat": 0.45, "rough_mul": 0.54, "rough_min": 0.22, "nscale": 0.22, "gi": Color(0.07, 0.08, 0.09)})
	m.call("add", "sr.band",        {"lib": "band.xanadu.twig",       "tile": 1.2, "tint": "daa852", "sat": 0.90, "rough_add": 0.14, "nscale": 0.34, "gi": Color(0.46, 0.35, 0.16)})

	# ---- Wet Ghat Stone, Marsh Bank, Silt Bed, Distant Hills & Section Poché
	m.call("add", "sr.stone.wet",   {"lib": "stone.flag.basalt",      "tile": 1.6, "tint": "8e8672", "sat": 0.58, "rough_mul": 0.68, "nscale": 0.48, "spec": 0.34, "macro_k": 0.28, "gi": Color(0.14, 0.16, 0.18)})
	m.call("add", "sr.stone.ghat",  {"lib": "stone.travertine",       "tile": 2.2, "tint": "b89b72", "sat": 0.80, "rough_add": 0.22, "nscale": 0.44, "macro_k": 0.30, "gi": Color(0.40, 0.34, 0.24)})
	m.call("add", "sr.stone.anc",   {"lib": "stone.ashlar.tuff",      "tile": 2.0, "tint": "546864", "sat": 0.52, "rough_add": 0.22, "nscale": 0.50, "gi": Color(0.16, 0.22, 0.20)})
	m.call("add", "sr.plaster",     {"lib": "plaster.white_stucco_02","tile": 2.2, "tint": "eee0c4", "sat": 0.72, "rough_add": 0.22, "nscale": 0.26, "spec": 0.14, "gi": Color(0.54, 0.48, 0.38)})
	m.call("add", "sr.ochre",       {"lib": "plaster.ochre",          "tile": 2.0, "tint": "dfa850", "sat": 0.88, "rough_add": 0.20, "nscale": 0.30, "spec": 0.14, "gi": Color(0.48, 0.35, 0.16)})
	m.call("add", "sr.turf",        {"lib": "ground.turf.native",     "tile": 3.4, "tint": "4c7838", "sat": 0.84, "rough_add": 0.28, "nscale": 0.48, "spec": 0.10, "gi": Color(0.15, 0.24, 0.11)})
	m.call("add", "sr.moss",        {"lib": "ground.moss001",         "tile": 2.2, "tint": "3c6430", "sat": 0.86, "rough_add": 0.28, "nscale": 0.50, "spec": 0.10, "gi": Color(0.12, 0.21, 0.09)})
	m.call("add", "sr.silt",        {"lib": "stone.sandstone.ashlar", "tile": 4.2, "tint": "5c7466", "sat": 0.62, "rough_add": 0.30, "nscale": 0.36, "spec": 0.10, "gi": Color(0.16, 0.22, 0.19)})
	m.call("add", "sr.hill",        {"lib": "ground.turf.native",     "tile": 8.0, "tint": "527462", "sat": 0.68, "rough_add": 0.34, "nscale": 0.42, "spec": 0.06, "gi": Color(0.16, 0.23, 0.19)})
	m.call("add", "sr.hill.far",    {"lib": "stone.ashlar.tuff",      "tile": 10.0, "tint": "7690a6", "sat": 0.46, "rough_add": 0.38, "nscale": 0.28, "spec": 0.05, "gi": Color(0.22, 0.28, 0.34)})
	m.call("add", "sr.poche",       {"both": true, "lib": "brick.dark", "tile": 3.0, "tint": "2d3034", "sat": 0.32, "rough_add": 0.28, "nscale": 0.40, "spec": 0.08, "gi": Color(0.05, 0.05, 0.06)})

	# ---- Metals: Hammered Copper, Burnished Brass, Gilt Spire, Verdigris Bronze & Iron
	m.call("add", "sr.brass",       {"lib": "metal.brass.burnished",  "tile": 1.3, "metal": 0.80, "tint": "deb454", "sat": 0.90, "rough_mul": 0.58, "rough_min": 0.28, "nscale": 0.24, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "sr.gilt",        {"lib": "metal.gilt.leaf",        "tile": 1.2, "metal": 0.88, "tint": "f4cc5e", "sat": 0.92, "rough_mul": 0.52, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.54, 0.42, 0.16)})
	m.call("add", "sr.copper",      {"lib": "metal.copper.mantra",    "tile": 1.0, "metal": 0.84, "tint": "d87e44", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.34, "gi": Color(0.44, 0.24, 0.12)})
	m.call("add", "sr.bronze",      {"lib": "metal.bronze.clockwork", "tile": 1.4, "metal": 0.82, "tint": "a88450", "sat": 0.84, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.30, "gi": Color(0.32, 0.24, 0.14)})
	m.call("add", "sr.verdigris",   {"lib": "metal.bronze.verdigris", "tile": 1.6, "metal": 0.55, "tint": "5a9886", "sat": 0.82, "rough_mul": 0.70, "rough_min": 0.34, "nscale": 0.32, "gi": Color(0.18, 0.30, 0.26)})
	m.call("add", "sr.iron",        {"lib": "metal.iron.pitted",      "tile": 1.4, "metal": 0.80, "tint": "484d54", "sat": 0.80, "rough_mul": 0.74, "rough_min": 0.38, "nscale": 0.40, "gi": Color(0.12, 0.13, 0.14)})

	# ---- Textiles, Curtains, Ceramics, Honey, Milk, Dye Vats & Wax
	m.call("add", "sr.curt.ochre",  {"both": true, "lib": "cloth.brocade.damask", "tile": 1.3, "tint": "e29c32", "sat": 0.92, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.48, 0.32, 0.10)})
	m.call("add", "sr.curt.ind",    {"both": true, "lib": "cloth.velvet",         "tile": 1.3, "tint": "223a78", "sat": 0.92, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.08, 0.14, 0.28)})
	m.call("add", "sr.broc.teal",   {"both": true, "lib": "cloth.brocade.damask", "tile": 1.3, "tint": "247488", "sat": 0.92, "rough_add": 0.24, "spec": 0.14, "gi": Color(0.08, 0.24, 0.30)})
	m.call("add", "sr.broc.crim",   {"both": true, "lib": "cloth.rug.temple",     "tile": 1.4, "tint": "b4362c", "sat": 0.90, "rough_add": 0.28, "spec": 0.10, "gi": Color(0.36, 0.10, 0.08)})
	m.call("add", "sr.linen",       {"both": true, "lib": "cloth.cotton.muslin",  "tile": 1.5, "tint": "efe5d0", "sat": 0.66, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.48, 0.42)})
	m.call("add", "sr.canvas",      {"both": true, "lib": "cloth.canvas.striped", "tile": 1.4, "tint": "dccba4", "sat": 0.78, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.44, 0.39, 0.28)})
	m.call("add", "sr.parch",       {"lib": "paper.parchment",        "tile": 1.1, "tint": "ecdcba", "sat": 0.76, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.46, 0.36)})
	m.call("add", "sr.terra",       {"lib": "ceramic.terracotta",     "tile": 1.3, "tint": "c26c3e", "sat": 0.88, "rough_add": 0.18, "nscale": 0.36, "gi": Color(0.38, 0.20, 0.12)})
	m.call("add", "sr.celadon",     {"lib": "ceramic.celadon.glazed", "tile": 1.4, "tint": "88c6bc", "sat": 0.86, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.20, "gi": Color(0.26, 0.40, 0.36)})
	m.call("add", "sr.honey",       {"lib": "stone.alabaster",        "tile": 1.0, "tint": "e6a020", "sat": 0.96, "rough_mul": 0.44, "rough_min": 0.16, "nscale": 0.16, "gi": Color(0.50, 0.34, 0.06)})
	m.call("add", "sr.milk",        {"lib": "ceramic.celadon.glazed", "tile": 1.3, "tint": "c8b89a", "sat": 0.58, "rough_mul": 0.62, "rough_min": 0.26, "nscale": 0.22, "gi": Color(0.44, 0.40, 0.34)})
	var mat_ind := StandardMaterial3D.new()
	mat_ind.albedo_color = Color(0.09, 0.20, 0.64)
	mat_ind.roughness = 0.36
	mat_ind.metallic_specular = 0.14
	mat_ind.emission_enabled = true
	mat_ind.emission = Color(0.05, 0.12, 0.42)
	mat_ind.emission_energy_multiplier = 0.26
	m.call("add", "sr.dye.indigo",  {"mat": mat_ind, "gi": Color(0.08, 0.18, 0.56)})
	var mat_och := StandardMaterial3D.new()
	mat_och.albedo_color = Color(0.76, 0.42, 0.06)
	mat_och.roughness = 0.38
	mat_och.metallic_specular = 0.14
	mat_och.emission_enabled = true
	mat_och.emission = Color(0.56, 0.28, 0.04)
	mat_och.emission_energy_multiplier = 0.28
	m.call("add", "sr.dye.ochre",   {"mat": mat_och, "gi": Color(0.50, 0.28, 0.05)})
	m.call("add", "sr.wax.gold",    {"lib": "stone.alabaster",        "tile": 1.2, "tint": "e2ac2c", "sat": 0.94, "rough_mul": 0.34, "rough_min": 0.14, "spec": 0.68, "gi": Color(0.46, 0.34, 0.09)})
	var mat_wax := StandardMaterial3D.new()
	mat_wax.albedo_color = Color(0.95, 0.66, 0.11)
	mat_wax.roughness = 0.28
	mat_wax.metallic_specular = 0.16
	mat_wax.emission_enabled = true
	mat_wax.emission = Color(0.84, 0.52, 0.07)
	mat_wax.emission_energy_multiplier = 0.40
	m.call("add", "sr.wax.molten",  {"mat": mat_wax, "gi": Color(0.58, 0.38, 0.06)})

	# ---- Living Marsh Reeds, Willows, Blue Lotus, Koi Carp & Luminous Water/Lanterns
	m.call("add", "sr.bark",        {"lib": "bark.bark015",           "tile": 1.6, "tint": "5d4a36", "sat": 0.80, "rough_add": 0.26, "nscale": 0.54, "gi": Color(0.18, 0.14, 0.10)})
	m.call("add", "sr.reed.green",  {"lib": "bark.bark015",           "tile": 1.2, "tint": "587a34", "sat": 0.88, "rough_add": 0.24, "nscale": 0.44, "spec": 0.14, "gi": Color(0.18, 0.28, 0.11)})
	m.call("add", "sr.reed.dry",    {"lib": "bark.bark015",           "tile": 1.2, "tint": "b89e52", "sat": 0.86, "rough_add": 0.26, "nscale": 0.44, "spec": 0.12, "gi": Color(0.36, 0.30, 0.14)})
	m.call("add", "sr.reed.plume",  {"lib": "cloth.cotton.muslin",    "tile": 0.8, "tint": "764a28", "sat": 0.86, "rough_add": 0.30, "spec": 0.08, "gi": Color(0.24, 0.14, 0.07)})
	m.call("add", "sr.willow",      {"lib": "ground.moss001",         "tile": 1.5, "tint": "427640", "sat": 0.86, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.14, 0.26, 0.14)})
	m.call("add", "sr.lotus.pad",   {"lib": "ground.moss001",         "tile": 1.0, "tint": "28763c", "sat": 0.90, "rough_mul": 0.72, "spec": 0.24, "gi": Color(0.08, 0.25, 0.12)})
	m.call("add", "sr.koi.gold",    {"lib": "ceramic.terracotta",     "tile": 0.6, "tint": "f67e1c", "sat": 0.98, "rough_mul": 0.42, "spec": 0.56, "gi": Color(0.54, 0.26, 0.06)})
	m.call("add", "sr.koi.white",   {"lib": "ceramic.mask.porcelain", "tile": 0.6, "tint": "f8f4ea", "sat": 0.30, "rough_mul": 0.42, "spec": 0.56, "gi": Color(0.56, 0.54, 0.50)})

	# ---- Shimmering Shallow Lake Erehwon Water, Foam Race, Moonglass Port, Blue Lotus & Lanterns
	m.call("add", "sr.water.lagoon",{"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.05, 0.28, 0.36), "energy": 0.22, "tile": 3.8, "rim": 0.55, "lit": 1.0, "cast": false})
	m.call("add", "sr.water.pond",  {"both": true, "s": "sn_glow", "lib": "stone.basalt.polished",  "glow": Vector3(0.04, 0.24, 0.34), "energy": 0.22, "tile": 2.4, "rim": 0.48, "lit": 1.0, "cast": false})
	m.call("add", "sr.water.foam",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.46, 0.88, 0.92), "energy": 0.72, "tile": 1.8, "rim": 0.48, "lit": 1.0, "cast": false})
	m.call("add", "sr.water.well",  {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.12, 0.64, 0.76), "energy": 0.82, "tile": 1.6, "rim": 0.54, "lit": 1.0, "cast": false})
	m.call("add", "sr.lotus.blue",  {"both": true, "lib": "cloth.velvet", "tile": 0.8, "tint": "1c4be6", "sat": 1.0, "rough_add": 0.10, "spec": 0.36, "gi": Color(0.10, 0.26, 0.78)})
	m.call("add", "sr.glow.lantern",{"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.72, 0.26), "energy": 2.15, "tile": 1.0, "rim": 0.48, "lit": 1.0})
	m.call("add", "sr.glow.indigo", {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.24, 0.58, 1.00), "energy": 1.95, "tile": 1.0, "rim": 0.52, "lit": 1.0})
	m.call("add", "sr.glow.candle", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.54, 0.12), "energy": 1.45, "tile": 1.0, "rim": 0.38, "lit": 1.0})
	m.call("add", "sr.ember",       {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(0.95, 0.22, 0.03), "energy": 0.68, "tile": 1.4, "rim": 0.18, "lit": 1.0})
