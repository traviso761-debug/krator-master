extends RefCounted
## QIBLAI CONCESSION MATERIALS — THREE STRICTLY SEPARATED CULTURAL REGISTERS (2026-12-30).
##   1. Geomancer Register (South): Basalt, refractory fireclay brick, rust-patinated iron, brass dials, black pitch.
##   2. Yuni Register (North): Sahelian mud-plaster, Djenne toron beams, Gaudi trencadis mosaic (civic only!), tadelakt.
##   3. Qiblai Threshold (East): Saffron plaster, warm sandstone ashlar, gilt prayer wheels.
## 100% mapped onto verified non-LFS `core/materials/library/` sets (`missing []`).

static func add_all(m: RefCounted) -> void:
	# ---- 1. Geomancer Industrial & Occult Ley-Line Register
	m.call("add", "qc.basalt",     {"lib": "stone.flag.basalt",               "tile": 2.2, "tint": "46484e", "sat": 0.55, "rough_add": 0.18, "nscale": 0.54, "gi": Color(0.14, 0.14, 0.16)})
	m.call("add", "qc.basalt.p",   {"lib": "stone.basalt.polished",           "tile": 2.0, "tint": "32353c", "sat": 0.50, "rough_mul": 0.72, "nscale": 0.28, "gi": Color(0.10, 0.11, 0.13)})
	m.call("add", "qc.fireclay",   {"lib": "ceramic.terracotta",              "tile": 1.8, "tint": "9e4e2e", "sat": 0.88, "rough_add": 0.16, "nscale": 0.42, "gi": Color(0.32, 0.15, 0.09)})
	m.call("add", "qc.brick.soot", {"lib": "brick.dark",                      "tile": 2.2, "tint": "483c36", "sat": 0.65, "rough_add": 0.22, "nscale": 0.46, "gi": Color(0.12, 0.10, 0.09)})
	m.call("add", "qc.concrete",   {"lib": "concrete.ancient",                "tile": 3.2, "tint": "8a8880", "sat": 0.55, "rough_add": 0.18, "nscale": 0.38, "gi": Color(0.24, 0.24, 0.22)})
	m.call("add", "qc.iron",       {"lib": "metal.iron.pitted",               "tile": 1.5, "metal": 0.88, "tint": "4e5258", "rough_mul": 0.72, "rough_min": 0.34, "nscale": 0.42, "gi": Color(0.14, 0.15, 0.16)})
	m.call("add", "qc.rust",       {"lib": "metal.copper.weathered.streaked", "tile": 1.8, "metal": 0.72, "tint": "8a5234", "sat": 0.88, "rough_add": 0.14, "nscale": 0.44, "gi": Color(0.26, 0.15, 0.10)})
	m.call("add", "qc.ochre.rig",  {"lib": "metal.iron.pitted",               "tile": 1.6, "metal": 0.52, "tint": "c8962e", "sat": 0.92, "rough_add": 0.12, "nscale": 0.34, "gi": Color(0.38, 0.28, 0.09)})
	m.call("add", "qc.copper",     {"lib": "metal.copper.mantra",             "tile": 1.3, "metal": 0.92, "tint": "d6824e", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.24, "gi": Color(0.42, 0.24, 0.14)})
	m.call("add", "qc.brass",      {"lib": "metal.brass.burnished",           "tile": 1.2, "metal": 0.94, "tint": "e2be62", "sat": 0.88, "rough_mul": 0.54, "rough_min": 0.24, "gi": Color(0.44, 0.36, 0.16)})
	m.call("add", "qc.carbide",    {"lib": "metal.pewter",                    "tile": 1.0, "metal": 0.95, "tint": "b8c4cc", "sat": 0.35, "rough_mul": 0.38, "rough_min": 0.16, "gi": Color(0.36, 0.40, 0.42)})
	m.call("add", "qc.pitch",      {"lib": "stone.obsidian",                  "tile": 1.8, "tint": "18161a", "rough_mul": 0.32, "rough_min": 0.10, "nscale": 0.18, "gi": Color(0.04, 0.04, 0.05)})
	m.call("add", "qc.redclay",    {"lib": "plaster.ochre",                   "tile": 3.4, "tint": "9a5838", "sat": 0.86, "rough_add": 0.28, "nscale": 0.54, "spec": 0.12, "gi": Color(0.28, 0.16, 0.10)})
	m.call("add", "qc.turf",       {"lib": "ground.turf.native",              "tile": 3.8, "tint": "54743c", "sat": 0.84, "rough_add": 0.28, "nscale": 0.48, "spec": 0.12, "gi": Color(0.16, 0.22, 0.11)})

	# ---- 2. Yuni Sahelian-Gaudi Civic Register
	m.call("add", "qc.yuni.mud",   {"lib": "plaster.ochre",                   "tile": 2.4, "tint": "d4a46e", "sat": 0.86, "rough_add": 0.22, "nscale": 0.42, "spec": 0.14, "gi": Color(0.42, 0.32, 0.20)})
	m.call("add", "qc.yuni.white", {"lib": "plaster.white_stucco_02",         "tile": 2.2, "tint": "efe6d4", "sat": 0.45, "rough_add": 0.16, "nscale": 0.28, "gi": Color(0.54, 0.50, 0.44)})
	m.call("add", "qc.yuni.red",   {"lib": "plaster.ochre",                   "tile": 2.0, "tint": "a6422c", "sat": 0.90, "rough_add": 0.20, "nscale": 0.38, "gi": Color(0.34, 0.13, 0.09)})
	m.call("add", "qc.toron",      {"lib": "wood.plank.smoked",               "tile": 2.0, "tint": "523622", "sat": 0.80, "rough_add": 0.18, "nscale": 0.44, "gi": Color(0.16, 0.11, 0.07)})
	m.call("add", "qc.trenc.teal", {"lib": "tile.kashi.teal_relief",          "tile": 1.1, "tint": "2ca29e", "sat": 0.96, "rough_mul": 0.52, "rough_min": 0.18, "nscale": 0.38, "gi": Color(0.10, 0.36, 0.35)})
	m.call("add", "qc.trenc.gold", {"lib": "ceramic.celadon.glazed",          "tile": 1.1, "tint": "e6b432", "sat": 0.96, "rough_mul": 0.52, "rough_min": 0.18, "nscale": 0.32, "gi": Color(0.46, 0.36, 0.10)})
	m.call("add", "qc.trenc.cobalt",{"lib":"tile.kashi.teal_relief",          "tile": 1.1, "tint": "2858a8", "sat": 0.95, "rough_mul": 0.52, "rough_min": 0.18, "nscale": 0.36, "gi": Color(0.09, 0.18, 0.36)})
	m.call("add", "qc.tadelakt",   {"lib": "ceramic.celadon.glazed",          "tile": 1.8, "tint": "76b8b0", "sat": 0.82, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.20, "gi": Color(0.24, 0.38, 0.36)})
	m.call("add", "qc.banner.yuni",{"both": true, "lib": "cloth.brocade.damask","tile": 1.4, "tint": "e2b428", "sat": 0.94, "rough_add": 0.20, "spec": 0.14, "gi": Color(0.46, 0.36, 0.08)})

	# ---- 3. Qiblai Saffron & Gilt Threshold Register
	m.call("add", "qc.saffron",    {"lib": "plaster.ochre",                   "tile": 2.2, "tint": "df9428", "sat": 0.94, "rough_add": 0.18, "nscale": 0.30, "gi": Color(0.46, 0.30, 0.08)})
	m.call("add", "qc.sandstone",  {"lib": "stone.sandstone.ashlar",          "tile": 2.2, "tint": "c8aa80", "sat": 0.82, "rough_add": 0.15, "nscale": 0.46, "gi": Color(0.40, 0.34, 0.24)})
	m.call("add", "qc.trav",       {"lib": "stone.travertine",                "tile": 1.8, "tint": "d8be94", "sat": 0.80, "rough_add": 0.14, "nscale": 0.34, "gi": Color(0.46, 0.40, 0.30)})
	m.call("add", "qc.gilt",       {"lib": "metal.gilt.leaf",                 "tile": 1.2, "metal": 0.96, "tint": "ecc85a", "sat": 0.92, "rough_mul": 0.46, "rough_min": 0.20, "gi": Color(0.50, 0.42, 0.16)})
	m.call("add", "qc.anc.white",  {"lib": "metal.ancient.white.macro",       "tile": 3.0, "metal": 0.14, "tint": "eaf0f4", "sat": 0.20, "rough_mul": 0.55, "rough_min": 0.20, "gi": Color(0.56, 0.60, 0.62)})

	# ---- 4. Timber, Cloth, Folk & Luminescence
	m.call("add", "qc.wood",       {"lib": "wood.oak.coopered",               "tile": 2.0, "tint": "784c2c", "sat": 0.84, "rough_add": 0.16, "nscale": 0.36, "gi": Color(0.24, 0.15, 0.09)})
	m.call("add", "qc.leather",    {"lib": "leather.foundry.pigskin",         "tile": 1.2, "tint": "5c3a24", "rough_add": 0.16, "nscale": 0.36, "spec": 0.16, "gi": Color(0.18, 0.11, 0.07)})
	m.call("add", "qc.cloth.geo",  {"both": true, "lib": "cloth.linen.stained_apron", "tile": 1.5, "tint": "5e4632", "sat": 0.80, "rough_add": 0.22, "spec": 0.12})
	m.call("add", "qc.cloth.saf",  {"both": true, "lib": "cloth.cotton.muslin",       "tile": 1.5, "tint": "d88624", "sat": 0.92, "rough_add": 0.22, "spec": 0.12})
	m.call("add", "qc.cloth.two",  {"both": true, "lib": "cloth.brocade.damask",      "tile": 1.5, "tint": "7c2624", "sat": 0.90, "rough_add": 0.20, "spec": 0.14})
	m.call("add", "qc.skin.yuni",  {"lib": "leather.foundry.pigskin",         "tile": 0.9, "tint": "5a3c2a", "sat": 0.72, "rough_add": 0.20, "nscale": 0.14})
	m.call("add", "qc.skin.xan",   {"lib": "stone.alabaster",                 "tile": 1.2, "tint": "b88c6a", "sat": 0.72, "rough_add": 0.24, "nscale": 0.08})

	m.call("add", "qc.glow.fire",  {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.44, 0.10), "energy": 2.10, "tile": 1.4, "rim": 0.35, "lit": 1.0})
	m.call("add", "qc.glow.kero",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.64, 0.22), "energy": 1.65, "tile": 1.4, "rim": 0.45, "lit": 1.0})
	m.call("add", "qc.glow.arc",   {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.72, 0.90, 1.00), "energy": 2.25, "tile": 1.4, "rim": 0.55, "lit": 1.0})
	m.call("add", "qc.glow.grout", {"both": true, "s": "sn_glow", "lib": "stone.nephrite",         "glow": Vector3(0.28, 0.88, 0.68), "energy": 1.25, "tile": 1.2, "rim": 0.55, "lit": 1.0})
	m.call("add", "qc.water.qanat",{"both": true, "s": "sn_glow", "lib": "ceramic.celadon.glazed", "glow": Vector3(0.16, 0.68, 0.72), "energy": 0.55, "tile": 1.8, "rim": 0.45, "lit": 1.0, "cast": false})
