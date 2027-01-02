extends RefCounted
## BLAKHED MEETING GROUNDS MATERIALS (2027-01-02).
## West Rift Rim Fellgang Palette (3,653 m, Dsb +3 C, Autumn Fair Day 262):
##   - Weathered charcoal-blue rim slate & battered coursed drystone masonry (zero cinderblock flatness!)
##   - Thick mossy-brown boulder-weighted turf roofs & insulated Ice-House earth berm
##   - Braided Ancient steel gale-cables & salvaged riveted hammered rail-plate lintels
##   - Peat-smoked timber, weathered oak, raw hemp/lobelarch coils & pale pine-shaving sawdust
##   - White & ochre lime clan marks + red-chalk Dalab 12% toll mark
##   - Fiery molten-orange peat hearths vs. glossy crystalline glacier-blue pond-ice lit strictly
##     by cold-blue bioluminescent lanternlobelia lamps (ZERO flame in Ice-House!)
##   - Bright Traveller burnished copper, tinware & woven wool blankets
##   - 100% mapped onto verified non-LFS pulled PBR sets in core/materials/library/ (0 missing!).

static func add_all(m: RefCounted) -> void:
	# ---- Charcoal-Blue Rim Slate, Weathered Battered Drystone Masonry, Flagstones & Section Poché
	# Note: stone.flag.basalt has deep base value (~0.16); calibrated gain lifts daytime slabs into crisp slate-blue!
	m.call("add", "bm.slate",      {"lib": "stone.flag.basalt",        "tile": 2.4, "tint": "bccce0", "gain": 2.15, "sat": 0.42, "rough_add": 0.28, "nscale": 0.54, "spec": 0.20, "macro_k": 0.34, "gi": Color(0.28, 0.33, 0.40)})
	m.call("add", "bm.slate.d",    {"lib": "stone.flag.basalt",        "tile": 2.1, "tint": "96a8be", "gain": 1.85, "sat": 0.40, "rough_add": 0.30, "nscale": 0.58, "spec": 0.18, "macro_k": 0.32, "gi": Color(0.20, 0.24, 0.30)})
	m.call("add", "bm.slate.pale", {"lib": "stone.travertine",         "tile": 2.4, "tint": "c6d0dc", "gain": 1.25, "sat": 0.30, "rough_add": 0.30, "nscale": 0.52, "spec": 0.16, "macro_k": 0.28, "gi": Color(0.36, 0.40, 0.46)})
	# Irregular weathered highland drystone slate masonry (replaces uniform rectangular ashlar cinderblock look!)
	m.call("add", "bm.drystone",   {"lib": "stone.flag.basalt",        "tile": 2.6, "tint": "b6c0cc", "gain": 2.10, "sat": 0.32, "rough_add": 0.36, "nscale": 0.78, "spec": 0.14, "macro_k": 0.44, "gi": Color(0.30, 0.33, 0.37)})
	m.call("add", "bm.drystone.w", {"lib": "stone.travertine",         "tile": 2.2, "tint": "c4baaa", "gain": 1.20, "sat": 0.42, "rough_add": 0.36, "nscale": 0.68, "spec": 0.12, "macro_k": 0.36, "gi": Color(0.34, 0.32, 0.28)})
	m.call("add", "bm.flag",       {"lib": "stone.flag.basalt",        "tile": 2.8, "tint": "c4d2e4", "gain": 2.40, "sat": 0.38, "rough_add": 0.24, "nscale": 0.48, "spec": 0.22, "macro_k": 0.30, "gi": Color(0.30, 0.34, 0.40)})
	m.call("add", "bm.kerb",       {"lib": "stone.sandstone.ashlar",   "tile": 1.8, "tint": "cec6b6", "gain": 1.18, "sat": 0.38, "rough_add": 0.28, "nscale": 0.52, "spec": 0.14, "macro_k": 0.26, "gi": Color(0.40, 0.38, 0.34)})
	m.call("add", "bm.boulder",    {"lib": "stone.flag.basalt",        "tile": 1.6, "tint": "a6b2c0", "gain": 1.95, "sat": 0.30, "rough_add": 0.44, "nscale": 0.76, "spec": 0.10, "macro_k": 0.38, "gi": Color(0.26, 0.29, 0.33)})
	m.call("add", "bm.tablet",     {"lib": "stone.marble.black",       "tile": 1.4, "tint": "647488", "gain": 1.45, "sat": 0.34, "rough_add": 0.22, "nscale": 0.32, "spec": 0.28, "macro_k": 0.18, "gi": Color(0.16, 0.20, 0.25)})
	var m_poche := StandardMaterial3D.new()
	m_poche.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_poche.albedo_color = Color(0.04, 0.045, 0.055)
	m_poche.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.call("add", "bm.poche", {"mat": m_poche, "gi": Color(0.02, 0.02, 0.03), "cast": false})

	# ---- Frost-Nipped Autumn Highland Sedge Turf (Day 262 +3 C), Insulated Earth Berms & Indoor Ropewalk Floor
	m.call("add", "bm.turf",       {"lib": "ground.turf.native",       "tile": 3.2, "tint": "baa862", "gain": 1.18, "sat": 0.56, "rough_add": 0.38, "nscale": 0.58, "spec": 0.05, "macro_k": 0.36, "gi": Color(0.26, 0.25, 0.14)})
	m.call("add", "bm.turf.moss",  {"lib": "ground.moss001",           "tile": 2.4, "tint": "a69a54", "gain": 1.20, "sat": 0.58, "rough_add": 0.40, "nscale": 0.64, "spec": 0.05, "macro_k": 0.34, "gi": Color(0.23, 0.24, 0.13)})
	m.call("add", "bm.earth.berm", {"lib": "bark.bark015",             "tile": 2.6, "tint": "967a5c", "gain": 1.25, "sat": 0.62, "rough_add": 0.44, "nscale": 0.68, "spec": 0.04, "macro_k": 0.32, "gi": Color(0.22, 0.18, 0.13)})
	m.call("add", "bm.fell.dirt",  {"lib": "bark.bark015",             "tile": 3.4, "tint": "9a7652", "gain": 1.36, "sat": 0.64, "rough_add": 0.46, "nscale": 0.62, "spec": 0.03, "macro_k": 0.36, "gi": Color(0.26, 0.20, 0.14)})
	m.call("add", "bm.ropewalk.flr",{"lib": "stone.travertine",        "tile": 2.4, "tint": "94826a", "gain": 0.94, "sat": 0.44, "rough_add": 0.42, "nscale": 0.50, "spec": 0.07, "macro_k": 0.32, "gi": Color(0.22, 0.19, 0.15)})
	m.call("add", "bm.snow.drift", {"lib": "plaster.white_stucco_02",  "tile": 2.8, "tint": "e2eaf4", "gain": 1.12, "sat": 0.24, "rough_add": 0.28, "nscale": 0.48, "spec": 0.18, "macro_k": 0.24, "gi": Color(0.56, 0.60, 0.66)})
	m.call("add", "bm.rim.ridge",  {"lib": "stone.flag.basalt",        "tile": 22.0,"tint": "8696a8", "gain": 1.65, "sat": 0.34, "rough_add": 0.58, "nscale": 0.36, "spec": 0.02, "gi": Color(0.24, 0.27, 0.32)})
	m.call("add", "bm.rim.far",    {"lib": "stone.flag.basalt",        "tile": 30.0,"tint": "9eaec2", "gain": 1.75, "sat": 0.30, "rough_add": 0.62, "nscale": 0.22, "spec": 0.02, "gi": Color(0.28, 0.32, 0.38)})

	# ---- Salvaged Riveted Rail-Plate Lintels, Braided Ancient Steel Gale-Cables & Hammered Metals
	# Calibrated metallic (0.54-0.62) + gain ensures riveted smoke-hoods & lintels catch rich firelight glints under --no-gi!
	m.call("add", "bm.rail.steel", {"lib": "metal.plate.riveted.painted","tile": 1.5, "metal": 0.56, "tint": "98a6b6", "gain": 1.65, "sat": 0.32, "rough_mul": 0.60, "rough_min": 0.28, "nscale": 0.52, "gi": Color(0.28, 0.31, 0.36)})
	m.call("add", "bm.cable.steel",{"lib": "cyber.cable.bundle",       "tile": 0.9, "metal": 0.62, "tint": "a6a098", "gain": 1.45, "sat": 0.30, "rough_mul": 0.62, "rough_min": 0.30, "nscale": 0.56, "gi": Color(0.28, 0.27, 0.25)})
	m.call("add", "bm.iron.rust",  {"lib": "metal.iron.pitted",        "tile": 1.4, "metal": 0.54, "tint": "b47450", "gain": 1.45, "sat": 0.72, "rough_mul": 0.68, "rough_min": 0.36, "nscale": 0.54, "gi": Color(0.30, 0.19, 0.12)})
	m.call("add", "bm.iron.dark",  {"lib": "metal.iron.pitted",        "tile": 1.4, "metal": 0.58, "tint": "7c8692", "gain": 1.55, "sat": 0.28, "rough_mul": 0.62, "rough_min": 0.30, "nscale": 0.48, "gi": Color(0.22, 0.24, 0.28)})
	m.call("add", "bm.bolt",       {"lib": "metal.steel.hammered",     "tile": 1.2, "metal": 0.76, "tint": "b8c0c8", "gain": 1.40, "sat": 0.22, "rough_mul": 0.48, "rough_min": 0.22, "nscale": 0.34, "gi": Color(0.36, 0.38, 0.42)})
	m.call("add", "bm.copper",     {"lib": "metal.copper.mantra",      "tile": 1.2, "metal": 0.78, "tint": "f4944e", "gain": 1.35, "sat": 0.94, "rough_mul": 0.42, "rough_min": 0.18, "nscale": 0.30, "gi": Color(0.56, 0.30, 0.14)})
	m.call("add", "bm.bronze",     {"lib": "metal.bronze.clockwork",   "tile": 1.4, "metal": 0.76, "tint": "d4a660", "gain": 1.30, "sat": 0.86, "rough_mul": 0.48, "rough_min": 0.22, "nscale": 0.32, "gi": Color(0.46, 0.34, 0.18)})
	m.call("add", "bm.tin",        {"lib": "metal.pewter",             "tile": 1.2, "metal": 0.76, "tint": "d2dae2", "gain": 1.30, "sat": 0.20, "rough_mul": 0.40, "rough_min": 0.16, "nscale": 0.26, "gi": Color(0.46, 0.48, 0.52)})

	# ---- Peat-Smoked Timber, Rugged Highland Timber, Weathered Oak, Hemp/Lobelarch Rope & Pale Sawdust
	m.call("add", "bm.timber.smoke",{"lib": "wood.plank.smoked",       "tile": 2.0, "tint": "967458", "gain": 1.25, "sat": 0.74, "rough_add": 0.24, "nscale": 0.46, "gi": Color(0.24, 0.18, 0.13)})
	m.call("add", "bm.timber",     {"lib": "wood.softwood",            "tile": 1.8, "tint": "a6805a", "gain": 1.15, "sat": 0.76, "rough_add": 0.24, "nscale": 0.42, "gi": Color(0.30, 0.22, 0.15)})
	m.call("add", "bm.oak",        {"lib": "wood.oak.coopered",        "tile": 1.8, "tint": "c69666", "gain": 1.18, "sat": 0.80, "rough_add": 0.20, "nscale": 0.38, "gi": Color(0.36, 0.26, 0.16)})
	m.call("add", "bm.plank.pale", {"lib": "wood.softwood",            "tile": 1.8, "tint": "dec092", "gain": 1.12, "sat": 0.70, "rough_add": 0.22, "nscale": 0.34, "gi": Color(0.48, 0.40, 0.28)})
	m.call("add", "bm.hemp",       {"lib": "reed.mat.woven",           "tile": 1.2, "tint": "dab87a", "gain": 1.18, "sat": 0.82, "rough_add": 0.26, "nscale": 0.56, "gi": Color(0.46, 0.38, 0.24)})
	# Warm pale pine-shaving wood-chips (high R/B relative to G so cold-blue lanternlobelia light NEVER turns sawdust green!)
	m.call("add", "bm.sawdust",    {"lib": "wood.softwood",            "tile": 1.1, "tint": "f6d2c6", "gain": 1.38, "sat": 0.36, "rough_add": 0.44, "nscale": 0.62, "spec": 0.04, "gi": Color(0.52, 0.44, 0.38)})
	m.call("add", "bm.peat.brick", {"lib": "brick.dark",               "tile": 1.4, "tint": "6e5442", "gain": 1.25, "sat": 0.58, "rough_add": 0.42, "nscale": 0.56, "spec": 0.04, "gi": Color(0.18, 0.13, 0.10)})
	m.call("add", "bm.hide",       {"lib": "leather.foundry.pigskin",  "tile": 1.4, "tint": "bc926a", "gain": 1.15, "sat": 0.78, "rough_add": 0.24, "nscale": 0.40, "gi": Color(0.38, 0.28, 0.19)})
	m.call("add", "bm.hide.dark",  {"lib": "leather.foundry.pigskin",  "tile": 1.4, "tint": "7e5a3e", "gain": 1.20, "sat": 0.76, "rough_add": 0.26, "nscale": 0.40, "gi": Color(0.24, 0.16, 0.11)})
	m.call("add", "bm.bone",       {"lib": "ceramic.mask.porcelain",   "tile": 1.2, "tint": "eee2c4", "sat": 0.46, "rough_add": 0.24, "nscale": 0.22, "gi": Color(0.54, 0.50, 0.42)})

	# ---- White/Ochre Lime Clan Marks, Red-Chalk Dalab 12% Mark, Trade Wares & Traveller Textiles
	m.call("add", "bm.lime.white", {"lib": "plaster.white_stucco_02",  "tile": 1.6, "tint": "f4eee2", "sat": 0.24, "rough_add": 0.28, "nscale": 0.24, "spec": 0.06, "gi": Color(0.62, 0.60, 0.55)})
	m.call("add", "bm.lime.ochre", {"lib": "plaster.ochre",            "tile": 1.6, "tint": "eca83e", "sat": 0.92, "rough_add": 0.22, "nscale": 0.26, "spec": 0.08, "gi": Color(0.54, 0.38, 0.14)})
	m.call("add", "bm.chalk.red",  {"lib": "plaster.limewash.red",     "tile": 1.4, "tint": "ec3c2c", "sat": 0.96, "rough_add": 0.20, "nscale": 0.24, "spec": 0.10, "gi": Color(0.56, 0.14, 0.09)})
	m.call("add", "bm.wool.red",   {"both": true, "lib": "cloth.rug.temple",     "tile": 1.4, "tint": "d44634", "sat": 0.92, "rough_add": 0.28, "nscale": 0.34, "spec": 0.08, "gi": Color(0.46, 0.14, 0.10)})
	m.call("add", "bm.wool.teal",  {"both": true, "lib": "cloth.brocade.damask", "tile": 1.4, "tint": "348896", "sat": 0.90, "rough_add": 0.26, "nscale": 0.32, "spec": 0.08, "gi": Color(0.12, 0.30, 0.34)})
	m.call("add", "bm.wool.ochre", {"both": true, "lib": "cloth.canvas.striped", "tile": 1.6, "tint": "e4b450", "sat": 0.88, "rough_add": 0.26, "nscale": 0.32, "spec": 0.08, "gi": Color(0.52, 0.40, 0.16)})
	m.call("add", "bm.canvas",     {"both": true, "lib": "cloth.cotton.muslin",  "tile": 1.8, "tint": "eee6d4", "sat": 0.38, "rough_add": 0.28, "nscale": 0.28, "spec": 0.06, "gi": Color(0.58, 0.54, 0.48)})
	m.call("add", "bm.vardo.green",{"lib": "wood.lacquer.crimson",     "tile": 1.4, "tint": "328858", "sat": 0.90, "rough_mul": 0.54, "rough_min": 0.22, "nscale": 0.24, "gi": Color(0.11, 0.28, 0.18)})
	m.call("add", "bm.vardo.red",  {"lib": "wood.lacquer.crimson",     "tile": 1.4, "tint": "c8342c", "sat": 0.92, "rough_mul": 0.52, "rough_min": 0.22, "nscale": 0.24, "gi": Color(0.40, 0.10, 0.08)})
	m.call("add", "bm.salt",       {"lib": "stone.alabaster",          "tile": 1.4, "tint": "f4f0e8", "sat": 0.22, "rough_mul": 0.54, "rough_min": 0.24, "nscale": 0.30, "spec": 0.34, "gi": Color(0.60, 0.58, 0.54)})
	m.call("add", "bm.cheese",     {"lib": "ceramic.terracotta",       "tile": 1.2, "tint": "eab44e", "sat": 0.90, "rough_mul": 0.56, "rough_min": 0.26, "nscale": 0.22, "gi": Color(0.54, 0.40, 0.15)})
	m.call("add", "bm.sack",       {"lib": "cloth.linen.stained_apron","tile": 1.4, "tint": "d0bc96", "sat": 0.56, "rough_add": 0.32, "nscale": 0.38, "gi": Color(0.46, 0.40, 0.30)})
	m.call("add", "bm.parch",      {"lib": "paper.parchment",          "tile": 1.2, "tint": "f0deb6", "sat": 0.74, "rough_add": 0.22, "spec": 0.10, "gi": Color(0.54, 0.48, 0.38)})
	m.call("add", "bm.feather",    {"lib": "cloth.velvet",             "tile": 1.0, "tint": "ec482c", "sat": 0.96, "rough_add": 0.16, "spec": 0.28, "gi": Color(0.56, 0.16, 0.09)})
	m.call("add", "bm.cob.bay",    {"lib": "leather.foundry.pigskin",  "tile": 1.2, "tint": "8a4c2a", "sat": 0.84, "rough_add": 0.22, "nscale": 0.28, "gi": Color(0.28, 0.14, 0.08)})
	m.call("add", "bm.cob.piebald",{"lib": "plaster.white_stucco_02",  "tile": 1.2, "tint": "eae2d6", "sat": 0.22, "rough_add": 0.26, "nscale": 0.24, "gi": Color(0.52, 0.50, 0.46)})
	m.call("add", "bm.lizard.skin",{"lib": "stone.nephrite",           "tile": 1.4, "tint": "6e8e56", "sat": 0.76, "rough_add": 0.22, "nscale": 0.42, "gi": Color(0.22, 0.29, 0.17)})
	# Unspecified highland rim herd beast shaggy dark-umber fleece (canonically unnamed!)
	m.call("add", "bm.herd.coat",  {"lib": "bark.bark015",             "tile": 1.0, "tint": "766656", "gain": 1.25, "sat": 0.44, "rough_add": 0.42, "nscale": 0.58, "gi": Color(0.22, 0.19, 0.16)})

	# ---- Silky Frosted Crystalline Glacier-Blue Pond Ice & Cold-Blue Lanternlobelia (ICE-HOUSE — zero pinpoint glare!)
	var ice_blue := StandardMaterial3D.new()
	ice_blue.albedo_color = Color(0.20, 0.70, 0.94)
	ice_blue.albedo_texture = m.call("tex", "stone.marble.calacatta", "albedo")
	ice_blue.normal_enabled = true
	ice_blue.normal_texture = m.call("tex", "glass.frosted", "normal")
	ice_blue.normal_scale = 0.55
	ice_blue.roughness = 0.30
	ice_blue.metallic = 0.02
	ice_blue.metallic_specular = 0.26
	ice_blue.clearcoat_enabled = true
	ice_blue.clearcoat = 0.36
	ice_blue.clearcoat_roughness = 0.34
	ice_blue.rim_enabled = true
	ice_blue.rim = 0.82
	ice_blue.rim_tint = 0.55
	ice_blue.emission_enabled = true
	ice_blue.emission = Color(0.08, 0.46, 0.78)
	ice_blue.emission_energy_multiplier = 0.46
	ice_blue.uv1_scale = Vector3(0.55, 0.55, 0.55)
	m.call("add", "bm.ice.blue", {"mat": ice_blue, "gi": Color(0.14, 0.48, 0.72), "cast": true})

	var ice_deep := StandardMaterial3D.new()
	ice_deep.albedo_color = Color(0.11, 0.50, 0.80)
	ice_deep.albedo_texture = m.call("tex", "stone.marble.calacatta", "albedo")
	ice_deep.normal_enabled = true
	ice_deep.normal_texture = m.call("tex", "glass.frosted", "normal")
	ice_deep.normal_scale = 0.58
	ice_deep.roughness = 0.32
	ice_deep.metallic = 0.02
	ice_deep.metallic_specular = 0.24
	ice_deep.clearcoat_enabled = true
	ice_deep.clearcoat = 0.34
	ice_deep.clearcoat_roughness = 0.36
	ice_deep.rim_enabled = true
	ice_deep.rim = 0.85
	ice_deep.rim_tint = 0.60
	ice_deep.emission_enabled = true
	ice_deep.emission = Color(0.05, 0.36, 0.66)
	ice_deep.emission_energy_multiplier = 0.40
	ice_deep.uv1_scale = Vector3(0.45, 0.45, 0.45)
	m.call("add", "bm.ice.deep", {"mat": ice_deep, "gi": Color(0.09, 0.34, 0.58), "cast": true})

	# Shaded ice-blue matte wood-slat paint for Double Hall's 48-slat tally board (distinct from glossy pond-ice blocks!)
	m.call("add", "bm.slat.ice",   {"lib": "wood.softwood",            "tile": 1.6, "tint": "54a4cc", "sat": 0.78, "rough_add": 0.24, "nscale": 0.34, "gi": Color(0.18, 0.36, 0.46)})

	m.call("add", "bm.lobelia.glow",{"both": true,"s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.20, 0.80, 1.00), "energy": 3.00, "tile": 1.2, "rim": 0.62, "lit": 1.0})
	m.call("add", "bm.kradz.glow", {"both": true, "s": "sn_glow", "lib": "glass.frosted",          "glow": Vector3(0.24, 0.92, 0.74), "energy": 2.60, "tile": 1.2, "rim": 0.56, "lit": 1.0})

	# ---- Fiery Molten-Orange Peat Hearths, Charred Embers & Tallow Vigil Dish (ZERO pale pink; NEVER in Ice-House!)
	var m_coal := StandardMaterial3D.new()
	m_coal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_coal.albedo_color = Color(0.88, 0.24, 0.025)
	m_coal.albedo_texture = m.call("tex", "ash.hearth", "albedo")
	m_coal.uv1_scale = Vector3(1.6, 1.6, 1.6)
	m.call("add", "bm.peat.coal", {"mat": m_coal, "gi": Color(0.60, 0.14, 0.02), "emit": Color(0.95, 0.22, 0.02), "e": 1.1, "cast": false, "lit": 1.0})
	var m_flame := StandardMaterial3D.new()
	m_flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_flame.albedo_color = Color(1.00, 0.34, 0.03)
	m_flame.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.call("add", "bm.peat.flame", {"mat": m_flame, "gi": Color(0.90, 0.30, 0.04), "emit": Color(1.0, 0.34, 0.04), "e": 1.6, "cast": false, "lit": 1.0})

	var m_flame_tip := StandardMaterial3D.new()
	m_flame_tip.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_flame_tip.albedo_color = Color(1.00, 0.66, 0.10)
	m_flame_tip.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.call("add", "bm.peat.flame.tip", {"mat": m_flame_tip, "gi": Color(0.95, 0.52, 0.10), "emit": Color(1.0, 0.56, 0.08), "e": 1.3, "cast": false, "lit": 1.0})

	m.call("add", "bm.tallow",     {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(1.00, 0.58, 0.14), "energy": 1.85, "tile": 1.0, "rim": 0.44, "lit": 1.0})
	m.call("add", "bm.water",      {"lib": "stone.basalt.polished",    "tile": 2.0, "tint": "38748e", "sat": 0.80, "rough_mul": 0.22, "rough_min": 0.10, "nscale": 0.24, "spec": 0.74, "gi": Color(0.11, 0.24, 0.30)})
	m.call("add", "bm.broth",      {"both": true, "s": "sn_glow", "lib": "ash.hearth",             "glow": Vector3(0.84, 0.42, 0.10), "energy": 0.58, "tile": 1.2, "rim": 0.32, "lit": 1.0})
