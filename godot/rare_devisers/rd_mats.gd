extends RefCounted
## HOUSE OF THE RARE DEVISERS MATERIALS (2026-12-30).
## Theodiga limewashed canyon masonry, riveted corrugated iron, clockwork bronze, cold moonglass,
## HM-04 History Monk saffron, and seamless satin-white Pre-Cataclysm Bore liner (`rd.anc.white`).

static func add_all(m: RefCounted) -> void:
	m.call("add", "rd.lime",       {"lib": "plaster.white_stucco_02",         "tile": 2.4, "tint": "ebe4d4", "sat": 0.45, "rough_add": 0.16, "nscale": 0.30, "gi": Color(0.52, 0.48, 0.42)})
	m.call("add", "rd.ashlar",     {"lib": "stone.sandstone.ashlar",          "tile": 2.2, "tint": "bfb098", "sat": 0.72, "rough_add": 0.15, "nscale": 0.46, "gi": Color(0.38, 0.34, 0.28)})
	m.call("add", "rd.cliff",      {"lib": "stone.ashlar.tuff",               "tile": 4.2, "tint": "76726a", "sat": 0.55, "rough_add": 0.26, "nscale": 0.58, "gi": Color(0.22, 0.21, 0.19)})
	m.call("add", "rd.basalt",     {"lib": "stone.flag.basalt",               "tile": 2.2, "tint": "44484e", "sat": 0.55, "rough_add": 0.18, "nscale": 0.52, "gi": Color(0.13, 0.14, 0.16)})
	m.call("add", "rd.anc.white",  {"lib": "metal.ancient.white.macro",       "tile": 3.6, "metal": 0.14, "tint": "eaf2f6", "sat": 0.18, "rough_mul": 0.46, "rough_min": 0.18, "nscale": 0.06, "gi": Color(0.58, 0.64, 0.66)})
	m.call("add", "rd.anc.rib",    {"lib": "metal.pewter",                    "tile": 2.4, "metal": 0.42, "tint": "b2c2c8", "sat": 0.24, "rough_mul": 0.52, "rough_min": 0.20, "gi": Color(0.36, 0.42, 0.44)})
	m.call("add", "rd.iron.corr",  {"lib": "metal.iron.pitted",               "tile": 1.4, "metal": 0.86, "tint": "525860", "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.44, "gi": Color(0.15, 0.16, 0.18)})
	m.call("add", "rd.copper",     {"lib": "metal.copper.weathered.streaked", "tile": 1.8, "metal": 0.78, "tint": "5e9284", "sat": 0.84, "rough_mul": 0.68, "rough_min": 0.30, "gi": Color(0.18, 0.30, 0.26)})
	m.call("add", "rd.bronze",     {"lib": "metal.bronze.clockwork",          "tile": 1.2, "metal": 0.90, "tint": "b69258", "sat": 0.86, "rough_mul": 0.58, "rough_min": 0.24, "gi": Color(0.36, 0.28, 0.16)})
	m.call("add", "rd.brass",      {"lib": "metal.brass.burnished",           "tile": 1.2, "metal": 0.94, "tint": "e6c264", "sat": 0.88, "rough_mul": 0.52, "rough_min": 0.22, "gi": Color(0.46, 0.38, 0.18)})
	m.call("add", "rd.gilt",       {"lib": "metal.gilt.leaf",                 "tile": 1.2, "metal": 0.96, "tint": "ecc85c", "sat": 0.92, "rough_mul": 0.46, "rough_min": 0.20, "gi": Color(0.50, 0.42, 0.16)})
	m.call("add", "rd.wood",       {"lib": "wood.oak.coopered",               "tile": 2.0, "tint": "744a2c", "sat": 0.82, "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.23, 0.15, 0.09)})
	m.call("add", "rd.saffron",    {"both": true, "lib": "cloth.cotton.muslin","tile": 1.5, "tint": "dc8c26", "sat": 0.94, "rough_add": 0.20, "spec": 0.12, "gi": Color(0.44, 0.28, 0.08)})
	m.call("add", "rd.teal.coat",  {"both": true, "lib": "cloth.brocade.damask","tile": 1.5,"tint": "246e74", "sat": 0.90, "rough_add": 0.18, "spec": 0.14, "gi": Color(0.08, 0.24, 0.26)})
	m.call("add", "rd.salvage",    {"both": true, "lib": "cloth.linen.stained_apron","tile":1.5,"tint":"6e563c","sat":0.78,"rough_add":0.24,"spec":0.12})
	m.call("add", "rd.sulfur",     {"lib": "stone.alabaster",                 "tile": 1.4, "tint": "e4ce48", "sat": 0.94, "rough_add": 0.22, "nscale": 0.48, "gi": Color(0.46, 0.40, 0.12)})
	m.call("add", "rd.wax",        {"lib": "stone.alabaster",                 "tile": 1.2, "tint": "e2c474", "sat": 0.84, "rough_mul": 0.66, "rough_min": 0.24, "gi": Color(0.46, 0.38, 0.20)})
	m.call("add", "rd.leather",    {"lib": "leather.foundry.pigskin",         "tile": 1.2, "tint": "4e3422", "rough_add": 0.16, "nscale": 0.36})
	m.call("add", "rd.skin.xan",   {"lib": "stone.alabaster",                 "tile": 1.2, "tint": "ba8e6c", "sat": 0.72, "rough_add": 0.24, "nscale": 0.08})
	m.call("add", "rd.turf",       {"lib": "ground.turf.native",              "tile": 3.8, "tint": "587442", "sat": 0.82, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12})

	m.call("add", "rd.glow.moon",  {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.44, 0.92, 0.96), "energy": 2.15, "tile": 1.4, "rim": 0.58, "lit": 1.0})
	m.call("add", "rd.glow.warm",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.68, 0.28), "energy": 1.75, "tile": 1.4, "rim": 0.45, "lit": 1.0})
