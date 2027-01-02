extends RefCounted
## LIGHTWALL HALF-UNDERGROUND GLAZIERS' TEMPLE MATERIALS (2026-12-30).
## Cultural Synthesis Palette:
##   - Battered Potala lime-whitewash, alecap-purple parapets (#5a3a5e), stepped-lozenge cholet
##     bands (rose #b65864, teal #2f8482, saffron #d89e34), carved cedar & smoked birch
##   - Indigo-Ruled White Count Wall (#1d2d6b counting lines over smooth lime plaster)
##   - Oidong History Monk Order-Blue enamel (#2a4f8a) & crackle-celadon glaze
##   - Carved opal-fault basalt bedrock, shimmering raw potch matrix & milky silica slurry
##   - Dressed-salvage rail steel, gilt brass, hammered copper & forged bronze
##   - 5-Color Lamp Code (Red home, Green Line/way, Amber work, Glow-Cap #4ce296, Hooded White)
##     + pearlescent sliced-potch moonglass + blazing molten gloryhole!
## 100% mapped onto verified non-LFS pulled PBR sets in core/materials/library/ (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Potala Lime-Whitewash, Count-Wall Plaster, Alecap-Purple Parapet & Stepped-Lozenge Cholet
	m.call("add", "lw.whitewash", {"lib": "plaster.white_stucco_02", "tile": 2.4, "tint": "efe6d6", "sat": 0.48, "rough_add": 0.24, "nscale": 0.28, "spec": 0.14, "gi": Color(0.58, 0.55, 0.48)})
	m.call("add", "lw.countwall", {"lib": "plaster.white_stucco_02", "tile": 2.6, "tint": "ded4c0", "sat": 0.26, "rough_add": 0.36, "nscale": 0.16, "spec": 0.04, "gi": Color(0.54, 0.50, 0.44)})
	m.call("add", "lw.plaster.w", {"lib": "plaster.ochre",           "tile": 2.2, "tint": "e4c89a", "sat": 0.72, "rough_add": 0.22, "nscale": 0.28, "spec": 0.14, "gi": Color(0.50, 0.42, 0.30)})
	m.call("add", "lw.purple",    {"lib": "plaster.white_stucco_02", "tile": 2.0, "tint": "6e4876", "sat": 0.92, "rough_add": 0.24, "nscale": 0.36, "spec": 0.12, "gi": Color(0.24, 0.15, 0.26)})
	m.call("add", "lw.cholet.r",  {"lib": "brick.hazarbaf.buff_rose","tile": 1.4, "tint": "b65864", "sat": 0.92, "rough_add": 0.16, "nscale": 0.34, "gi": Color(0.38, 0.18, 0.20)})
	m.call("add", "lw.cholet.t",  {"lib": "tile.kashi.teal_relief",  "tile": 1.4, "tint": "2f8482", "sat": 0.92, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.32, "gi": Color(0.10, 0.30, 0.28)})
	m.call("add", "lw.cholet.s",  {"lib": "ceramic.terracotta",      "tile": 1.4, "tint": "d89e34", "sat": 0.94, "rough_mul": 0.62, "rough_min": 0.24, "nscale": 0.32, "gi": Color(0.46, 0.32, 0.10)})
	m.call("add", "lw.indigo",    {"lib": "tile.muqarnas.turquoise", "tile": 1.6, "tint": "14235e", "sat": 0.96, "rough_add": 0.22, "nscale": 0.18, "spec": 0.14, "gi": Color(0.05, 0.09, 0.24)})
	m.call("add", "lw.band",      {"lib": "band.xanadu.twig",        "tile": 1.2, "tint": "d6aa56", "sat": 0.86, "rough_add": 0.14, "nscale": 0.34, "gi": Color(0.44, 0.34, 0.16)})

	# ---- Oidong History Monk Order-Blue Enamel (#2a4f8a) & Crackle-Celadon Glaze
	m.call("add", "lw.order.blue",{"lib": "tile.muqarnas.turquoise", "tile": 1.4, "tint": "2a4f8a", "sat": 0.95, "rough_mul": 0.50, "rough_min": 0.18, "nscale": 0.26, "gi": Color(0.10, 0.19, 0.34)})
	m.call("add", "lw.pigment.wet",{"lib": "tile.muqarnas.turquoise","tile": 1.2, "tint": "1e3c72", "sat": 0.96, "rough_mul": 0.22, "rough_min": 0.09, "nscale": 0.22, "spec": 0.82, "gi": Color(0.08, 0.16, 0.30)})
	m.call("add", "lw.celadon",   {"lib": "ceramic.celadon.glazed",  "tile": 1.4, "tint": "8ec4b4", "sat": 0.84, "rough_mul": 0.56, "rough_min": 0.20, "nscale": 0.22, "gi": Color(0.26, 0.40, 0.36)})
	m.call("add", "lw.bannai",    {"lib": "tile.dome.bannai",        "tile": 1.5, "tint": "3a7ea2", "sat": 0.90, "rough_mul": 0.58, "rough_min": 0.22, "nscale": 0.28, "gi": Color(0.12, 0.28, 0.36)})
	m.call("add", "lw.porcelain", {"lib": "ceramic.mask.porcelain",  "tile": 1.2, "tint": "eeeae0", "sat": 0.36, "rough_mul": 0.52, "rough_min": 0.22, "nscale": 0.10, "gi": Color(0.56, 0.54, 0.50)})

	# ---- Opal Fault Cliff Bedrock, Basalt Flags, Dressed Masonry, Potch Matrix & Section Poché
	m.call("add", "lw.cliff",     {"lib": "stone.ashlar.tuff",       "tile": 3.2, "tint": "80766e", "sat": 0.46, "rough_add": 0.36, "nscale": 0.64, "spec": 0.06, "macro_k": 0.34, "gi": Color(0.22, 0.20, 0.18)})
	m.call("add", "lw.cliff.d",   {"lib": "stone.flag.basalt",       "tile": 2.8, "tint": "4d484b", "sat": 0.42, "rough_add": 0.44, "nscale": 0.50, "spec": 0.02, "macro_k": 0.30, "gi": Color(0.13, 0.12, 0.13)})
	m.call("add", "lw.basalt",    {"lib": "stone.flag.basalt",       "tile": 2.2, "tint": "5a5c62", "sat": 0.34, "rough_add": 0.38, "nscale": 0.50, "spec": 0.14, "macro_k": 0.28, "gi": Color(0.16, 0.17, 0.19)})
	m.call("add", "lw.basalt.d",  {"lib": "stone.flag.basalt",       "tile": 2.0, "tint": "3c3f45", "sat": 0.32, "rough_add": 0.44, "nscale": 0.48, "spec": 0.12, "macro_k": 0.26, "gi": Color(0.10, 0.11, 0.13)})
	m.call("add", "lw.scree",     {"lib": "stone.flag.basalt",       "tile": 1.6, "tint": "464549", "sat": 0.36, "rough_add": 0.48, "nscale": 0.66, "spec": 0.06, "macro_k": 0.30, "gi": Color(0.12, 0.12, 0.13)})
	m.call("add", "lw.slate",     {"lib": "stone.flag.basalt",       "tile": 1.4, "tint": "3e434c", "sat": 0.34, "rough_add": 0.26, "nscale": 0.30, "spec": 0.20, "macro_k": 0.18, "gi": Color(0.12, 0.13, 0.15)})
	m.call("add", "lw.stone",     {"lib": "stone.sandstone.ashlar",  "tile": 2.0, "tint": "cbb99e", "sat": 0.68, "rough_add": 0.22, "nscale": 0.42, "spec": 0.14, "macro_k": 0.24, "gi": Color(0.42, 0.38, 0.32)})
	m.call("add", "lw.stone.d",   {"lib": "stone.travertine",        "tile": 2.0, "tint": "a89882", "sat": 0.64, "rough_add": 0.22, "nscale": 0.44, "spec": 0.14, "macro_k": 0.24, "gi": Color(0.32, 0.28, 0.24)})
	m.call("add", "lw.kiln.brick",{"lib": "brick.dark",              "tile": 1.6, "tint": "b45e46", "sat": 0.88, "rough_add": 0.24, "nscale": 0.54, "macro_k": 0.26, "gi": Color(0.34, 0.17, 0.12)})
	m.call("add", "lw.potch",     {"lib": "stone.marble.calacatta",  "tile": 1.6, "tint": "8da8b4", "sat": 0.56, "rough_mul": 0.36, "rough_min": 0.16, "nscale": 0.34, "spec": 0.62, "gi": Color(0.28, 0.36, 0.40)})
	m.call("add", "lw.slurry",    {"lib": "stone.alabaster",         "tile": 1.8, "tint": "9ec8d2", "sat": 0.48, "rough_mul": 0.20, "rough_min": 0.08, "nscale": 0.20, "spec": 0.84, "gi": Color(0.28, 0.40, 0.44)})
	m.call("add", "lw.pane.raw",  {"lib": "glass.moonglass.leaded",  "tile": 1.6, "tint": "5d8ea0", "sat": 0.72, "rough_mul": 0.22, "rough_min": 0.08, "nscale": 0.18, "spec": 0.88, "gi": Color(0.18, 0.30, 0.36)})
	m.call("add", "lw.poche",     {"both": true, "lib": "brick.dark","tile": 3.0, "tint": "252830", "sat": 0.30, "rough_add": 0.34, "nscale": 0.38, "spec": 0.06, "gi": Color(0.05, 0.05, 0.06)})

	# ---- Carved Cedar, Smoked Walnut, Pale Birch & Lacquer Timbers
	m.call("add", "lw.cedar",     {"lib": "wood.cedar.moorish",      "tile": 1.8, "tint": "8a4e32", "sat": 0.84, "rough_add": 0.18, "nscale": 0.36, "gi": Color(0.26, 0.15, 0.09)})
	m.call("add", "lw.carv.w",    {"lib": "wood.carved.reddish",     "tile": 1.4, "tint": "7c3a2a", "sat": 0.88, "rough_add": 0.16, "nscale": 0.44, "gi": Color(0.24, 0.11, 0.08)})
	m.call("add", "lw.walnut",    {"lib": "wood.plank.smoked",       "tile": 2.0, "tint": "4c3224", "sat": 0.78, "rough_add": 0.22, "nscale": 0.38, "gi": Color(0.15, 0.10, 0.07)})
	m.call("add", "lw.birch",     {"lib": "wood.softwood",           "tile": 1.8, "tint": "d6be94", "sat": 0.74, "rough_add": 0.20, "nscale": 0.30, "gi": Color(0.44, 0.38, 0.28)})
	m.call("add", "lw.oak",       {"lib": "wood.oak.coopered",       "tile": 1.8, "tint": "9a6a40", "sat": 0.82, "rough_add": 0.20, "nscale": 0.34, "gi": Color(0.30, 0.20, 0.12)})
	m.call("add", "lw.lacquer",   {"lib": "wood.lacquer.crimson",    "tile": 1.5, "tint": "8c2824", "sat": 0.88, "rough_mul": 0.54, "rough_min": 0.24, "nscale": 0.22, "gi": Color(0.28, 0.08, 0.06)})

	# ---- Dressed-Salvage Steel Rails, Gilt Brass, Speculum Mirror, Bronze & Copper
	m.call("add", "lw.rail.steel",{"lib": "metal.steel.hammered",    "tile": 1.6, "metal": 0.84, "tint": "606872", "sat": 0.42, "rough_mul": 0.56, "rough_min": 0.26, "nscale": 0.32, "gi": Color(0.16, 0.18, 0.20)})
	m.call("add", "lw.mirror",    {"both": true, "s": "sn_glow", "lib": "metal.pewter", "glow": Vector3(0.56, 0.72, 0.86), "energy": 0.36, "tile": 1.2, "rim": 0.78, "lit": 1.0})
	m.call("add", "lw.glass.spec",{"both": true, "s": "sn_glow", "lib": "metal.pewter", "glow": Vector3(0.54, 0.70, 0.84), "energy": 0.36, "tile": 1.2, "rim": 0.78, "lit": 1.0})
	m.call("add", "lw.brass",     {"lib": "metal.brass.burnished",   "tile": 1.4, "metal": 0.80, "tint": "dcb458", "sat": 0.88, "rough_mul": 0.56, "rough_min": 0.28, "nscale": 0.26, "gi": Color(0.46, 0.36, 0.16)})
	m.call("add", "lw.gilt",      {"lib": "metal.gilt.leaf",         "tile": 1.2, "metal": 0.88, "tint": "f0ca62", "sat": 0.92, "rough_mul": 0.56, "rough_min": 0.30, "nscale": 0.22, "gi": Color(0.52, 0.42, 0.16)})
	m.call("add", "lw.copper",    {"lib": "metal.copper.mantra",     "tile": 1.2, "metal": 0.84, "tint": "d47a46", "sat": 0.90, "rough_mul": 0.58, "rough_min": 0.26, "nscale": 0.32, "gi": Color(0.42, 0.24, 0.12)})
	m.call("add", "lw.bronze",    {"lib": "metal.bronze.clockwork",  "tile": 1.4, "metal": 0.82, "tint": "a28050", "sat": 0.82, "rough_mul": 0.62, "rough_min": 0.28, "nscale": 0.30, "gi": Color(0.32, 0.24, 0.14)})
	m.call("add", "lw.bronze.d",  {"lib": "metal.bronze.black.inlaid","tile": 1.2,"metal": 0.80, "tint": "423e38", "rough_mul": 0.66, "rough_min": 0.32, "nscale": 0.34, "gi": Color(0.11, 0.10, 0.09)})
	m.call("add", "lw.iron",      {"lib": "metal.iron.pitted",       "tile": 1.4, "metal": 0.80, "tint": "464a50", "rough_mul": 0.72, "rough_min": 0.36, "nscale": 0.40, "gi": Color(0.11, 0.12, 0.13)})

	# ---- Xanadui Carpets, Steward's Faded-Orange Sash, Striped Bazaar Awnings & Books
	m.call("add", "lw.rug",       {"lib": "cloth.rug.temple",        "tile": 1.4, "tint": "b43c32", "sat": 0.88, "rough_add": 0.28, "nscale": 0.30, "spec": 0.10, "gi": Color(0.36, 0.12, 0.10)})
	m.call("add", "lw.rug.teal",  {"lib": "cloth.brocade.damask",    "tile": 1.4, "tint": "24687a", "sat": 0.90, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.08, 0.22, 0.28)})
	m.call("add", "lw.sash.orange",{"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "d87c38", "sat": 0.82, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.46, 0.26, 0.12)})
	m.call("add", "lw.awning",    {"both": true, "lib": "cloth.canvas.striped",  "tile": 1.6, "tint": "c65a44", "sat": 0.86, "rough_add": 0.26, "spec": 0.10, "gi": Color(0.40, 0.18, 0.14)})
	m.call("add", "lw.awning.p",  {"both": true, "lib": "cloth.canvas.striped",  "tile": 1.6, "tint": "684874", "sat": 0.84, "rough_add": 0.26, "spec": 0.10, "gi": Color(0.22, 0.15, 0.26)})
	m.call("add", "lw.linen",     {"lib": "cloth.cotton.muslin",     "tile": 1.6, "tint": "ede4d2", "sat": 0.56, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.48, 0.42)})
	m.call("add", "lw.parch",     {"lib": "paper.parchment",         "tile": 1.2, "tint": "e8d6ae", "sat": 0.78, "rough_add": 0.24, "spec": 0.12, "gi": Color(0.50, 0.44, 0.34)})
	m.call("add", "lw.reed",      {"lib": "reed.mat.woven",          "tile": 1.6, "tint": "c4a874", "sat": 0.80, "rough_add": 0.26, "spec": 0.12, "gi": Color(0.38, 0.32, 0.20)})

	# ---- Highland Cfb Sinter Lake Cove, Frost-Willow Shrubs & Non-Ashlar Distant Alpine Ridges
	m.call("add", "lw.lake",      {"lib": "stone.basalt.polished",   "tile": 14.0, "tint": "1c546e", "sat": 0.82, "rough_mul": 0.42, "rough_min": 0.24, "nscale": 0.34, "spec": 0.38, "gi": Color(0.06, 0.18, 0.26)})
	m.call("add", "lw.turf",      {"lib": "ground.turf.native",      "tile": 3.4,  "tint": "4e7446", "sat": 0.78, "rough_add": 0.34, "nscale": 0.48, "spec": 0.08, "gi": Color(0.15, 0.23, 0.13)})
	m.call("add", "lw.alpine",    {"lib": "stone.flag.basalt",       "tile": 26.0, "tint": "767c82", "sat": 0.36, "rough_add": 0.56, "nscale": 0.40, "spec": 0.02, "gi": Color(0.22, 0.23, 0.25)})
	m.call("add", "lw.hill",      {"lib": "stone.flag.basalt",       "tile": 30.0, "tint": "627484", "sat": 0.38, "rough_add": 0.56, "nscale": 0.32, "spec": 0.02, "gi": Color(0.19, 0.23, 0.27)})
	m.call("add", "lw.ridge.far", {"lib": "stone.flag.basalt",       "tile": 36.0, "tint": "70869e", "sat": 0.34, "rough_add": 0.58, "nscale": 0.24, "spec": 0.02, "gi": Color(0.22, 0.27, 0.33)})
	m.call("add", "lw.bark",      {"lib": "bark.bark015",            "tile": 1.6,  "tint": "5c4a38", "sat": 0.76, "rough_add": 0.26, "nscale": 0.54, "gi": Color(0.16, 0.13, 0.09)})
	m.call("add", "lw.leaf",      {"lib": "ground.moss001",          "tile": 1.6,  "tint": "5a806e", "sat": 0.72, "rough_add": 0.30, "spec": 0.08, "gi": Color(0.16, 0.25, 0.21)})

	# ---- 5-Color Lamp Code, Pearlescent Moonglass, Fiery Fire-Opal & Gloryhole Molten Emissives
	m.call("add", "lw.moonglass", {"both": true, "s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.56, 0.68, 0.78), "energy": 0.65, "tile": 1.4, "rim": 0.72, "lit": 1.0})
	m.call("add", "lw.moonglass.w",{"both": true,"s": "sn_glow", "lib": "glass.moonglass.leaded", "glow": Vector3(0.96, 0.64, 0.24), "energy": 1.45, "tile": 1.4, "rim": 0.62, "lit": 1.0})
	m.call("add", "lw.lamp.red",  {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.10, 0.06), "energy": 3.40, "tile": 1.2, "rim": 0.56, "lit": 1.0})
	m.call("add", "lw.lamp.green",{"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.18, 0.94, 0.40), "energy": 2.85, "tile": 1.2, "rim": 0.52, "lit": 1.0})
	m.call("add", "lw.lamp.amber",{"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.56, 0.10), "energy": 3.05, "tile": 1.2, "rim": 0.54, "lit": 1.0})
	m.call("add", "lw.lamp.glowcap",{"both": true,"s": "sn_glow","lib": "glass.frosted",          "glow": Vector3(0.18, 0.95, 0.66), "energy": 2.95, "tile": 1.2, "rim": 0.58, "lit": 1.0})
	m.call("add", "lw.lamp.white",{"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.98, 0.98, 1.00), "energy": 3.20, "tile": 1.2, "rim": 0.60, "lit": 1.0})
	m.call("add", "lw.wax.flame", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(1.00, 0.72, 0.24), "energy": 3.40, "tile": 1.2, "rim": 0.50, "lit": 1.0})
	m.call("add", "lw.brazier.coal",{"both": true,"s": "sn_glow","lib": "ash.hearth",             "glow": Vector3(0.86, 0.18, 0.02), "energy": 1.25, "tile": 1.4, "rim": 0.35, "lit": 1.0})
	m.call("add", "lw.molten",    {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.40, 0.05), "energy": 3.60, "tile": 1.2, "rim": 0.48, "lit": 1.0})
	m.call("add", "lw.opal.fire", {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.96, 0.42, 0.14), "energy": 1.45, "tile": 1.2, "rim": 0.65, "lit": 1.0})
	m.call("add", "lw.opal.ember",{"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(1.00, 0.28, 0.08), "energy": 1.65, "tile": 1.2, "rim": 0.65, "lit": 1.0})
	m.call("add", "lw.opal.seam", {"both": true, "s": "sn_glow", "lib": "glass.stained.prismatic","glow": Vector3(0.24, 0.86, 0.78), "energy": 0.88, "tile": 1.6, "rim": 0.60, "lit": 1.0})
