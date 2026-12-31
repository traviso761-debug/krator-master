extends RefCounted
## ZONE I: orchard_gate_rills — Apricot & Citrus Forecourt, Pilgrims' Ascent Stair,
## Spring-Head Bronze Rill Water-Weir Gatehouse (Cross-Zone Link #2!), East Villa Rill Approach,
## and the full panoramic Gārdans-Brāit Bluff overlooking Lake Erehwon & Erehwon's skyline (10 km E)!
## All N-S cut straddling slabs split cleanly at x = -0.01 / +0.01 for airtight Shot 18 poché!

const Parts := preload("res://gardans_brait/gb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Ground Slabs at y = 0.0 & ONE UNIFIED MONOLITHIC BEDROCK POCHÉ BASE!
	# orchard_forecourt [-24..+24] x [+32..+46]
	k.call("bx", "gb.trav",   Vector3(-12.0, -0.25, 39.0), Vector3(24.0, 0.50, 14.0), true)
	k.call("bx", "gb.trav",   Vector3( 12.0, -0.25, 39.0), Vector3(24.0, 0.50, 14.0), true)
	# pilgrims_stair_court [-12..+12] x [+20..+32]
	k.call("bx", "gb.trav.d", Vector3( -6.0, -0.25, 26.0), Vector3(12.0, 0.50, 12.0), true)
	k.call("bx", "gb.trav.d", Vector3(  6.0, -0.25, 26.0), Vector3(12.0, 0.50, 12.0), true)
	# weir_gatehouse [-24..-12] x [+20..+32] & spring_cistern_court [+12..+24] x [+20..+32]
	k.call("bx", "gb.basalt", Vector3(-18.0, -0.25, 26.0), Vector3(12.0, 0.50, 12.0), true)
	k.call("bx", "gb.trav",   Vector3( 18.0, -0.25, 26.0), Vector3(12.0, 0.50, 12.0), true)

	# UNIFIED CONTINUOUS SUB-TEMPLE BEDROCK FOUNDATION MONOLITH (y = -7.00 .. -4.14 across entire X[-41..+42] x Z[-34..+46]!)
	# Overlapping seamlessly across Z and tucked right behind x = -0.015 & z = +3.06 -> ZERO vertical/horizontal slits in 19 & 20!
	k.call("bx", "gb.poche", Vector3(-20.51, -5.56,   6.00), Vector3(40.99, 2.88, 80.20), false)
	k.call("bx", "gb.poche", Vector3( 20.99, -5.56,   6.00), Vector3(42.02, 2.88, 80.20), false)
	# Upper bluff bedrock poché directly beneath ALL of Zone I (y = -4.22 .. -0.012, continuous across z=20..46 -> ZERO pergola slit!)
	k.call("bx", "gb.poche", Vector3(-11.99, -2.12,  33.00), Vector3(23.95, 4.21, 26.20), false)
	k.call("bx", "gb.poche", Vector3( 11.99, -2.12,  33.00), Vector3(23.95, 4.21, 26.20), false)
	# 2-stepped solid stone wedge strictly UNDER the Pilgrims' Stair diagonal (never pokes through treads!)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "gb.poche", Vector3(sx * 1.71, 0.72, 22.25), Vector3(3.38, 1.40, 1.90), false)
		k.call("bx", "gb.poche", Vector3(sx * 1.71, 0.36, 24.20), Vector3(3.38, 0.70, 1.95), false)

	# ---- 2. Grand 15-Riser Pilgrims' Apricot-Orchard Ascent Stair (y = 0.0 -> +2.40 m, z = 28.0 -> 21.0!)
	k.call("stair_flight", "gb.trav", Vector3(0.0, 0.0, 28.0), Vector3(0.0, 2.40, 21.2), 6.80, 15)
	k.call("bx", "gb.trav", Vector3(-1.75, 1.20, 20.6), Vector3(3.50, 2.40, 1.30), true)
	k.call("bx", "gb.trav", Vector3( 1.75, 1.20, 20.6), Vector3(3.50, 2.40, 1.30), true)
	# Twin carved stepped travertine cheek walls, cascading water channels & OPEN-RAFTER dressed walnut pergolas!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "gb.trav.d",     Vector3(sx * 3.85, 1.45, 24.4), Vector3(0.95, 2.90, 7.60), true)
		k.call("bx", "gb.trav",       Vector3(sx * 3.85, 2.92, 24.4), Vector3(1.06, 0.14, 7.72), false)
		k.call("bx", "gb.kashi",      Vector3(sx * 3.85, 3.01, 24.4), Vector3(0.68, 0.06, 7.20), false)
		k.call("bx", "gb.water.deep", Vector3(sx * 3.85, 3.06, 24.4), Vector3(0.42, 0.04, 7.00), false)
		# Carved walnut orchard pergola bays with moulded bases, corbel brackets & OPEN sunlit slatted cedar rafters (NO solid green slab!)
		for pz: float in [29.8, 34.4]:
			k.call("bx", "gb.trav.d", Vector3(sx * 4.4, 0.40, pz), Vector3(0.76, 0.80, 0.76), true)
			k.call("bx", "gb.trav",   Vector3(sx * 4.4, 0.84, pz), Vector3(0.86, 0.10, 0.86), false)
			k.call("bx", "gb.walnut", Vector3(sx * 4.4, 2.22, pz), Vector3(0.30, 2.66, 0.30), true)
			k.call("bx", "gb.gilt",   Vector3(sx * 4.4, 3.44, pz), Vector3(0.40, 0.10, 0.40), false)
			k.call("bx", "gb.cedar",  Vector3(sx * 4.4, 3.24, pz), Vector3(0.22, 0.22, 0.92), false)
		k.call("bx", "gb.walnut", Vector3(sx * 4.4, 3.60, 32.1), Vector3(0.34, 0.26, 5.50), false)
		# Seven crisp spaced horizontal cedar rafters letting sunlit sky filter between every slat!
		for r_i in 7:
			var rz_p := 29.6 + float(r_i) * 0.82
			k.call("bx", "gb.cedar",  Vector3(sx * 4.75, 3.79, rz_p), Vector3(2.35, 0.11, 0.13), false)
		# Delicate woven vine runners hugging ONLY the outer longitudinal tie-beam (keeps slats clearly open & airy!)
		k.call("bx", "gb.cedar",  Vector3(sx * 5.60, 3.62, 32.1), Vector3(0.18, 0.18, 5.40), false)
		k.call("bx", "gb.leaf",   Vector3(sx * 5.68, 3.84, 32.1), Vector3(0.34, 0.22, 4.80), false)

	# Flush Carved Travertine & Cobalt Rill-Aqueduct Portal Band sitting FLUSH against z = 20.0 wall (ZERO floating stub in Shot 19!)
	k.call("bx", "gb.trav.d", Vector3(-2.05, 5.68, 20.24), Vector3(4.06, 1.06, 0.44), false)
	k.call("bx", "gb.trav.d", Vector3( 2.05, 5.68, 20.24), Vector3(4.06, 1.06, 0.44), false)
	k.call("bx", "gb.cobalt", Vector3(-2.05, 5.68, 20.49), Vector3(3.86, 0.62, 0.06), false)
	k.call("bx", "gb.cobalt", Vector3( 2.05, 5.68, 20.49), Vector3(3.86, 0.62, 0.06), false)

	# ---- 3. Stepped Basalt Flagstone Processional Walkway with Translucent Axial Water Runnel & South Pishtaq Gate!
	k.call("bx", "gb.trav.d",     Vector3(-2.68, 0.020, 36.8), Vector3(0.34, 0.036, 15.8), false)
	k.call("bx", "gb.trav.d",     Vector3( 2.68, 0.020, 36.8), Vector3(0.34, 0.036, 15.8), false)
	k.call("bx", "gb.brass",      Vector3(-2.50, 0.036, 36.8), Vector3(0.06, 0.016, 15.6), false)
	k.call("bx", "gb.brass",      Vector3( 2.50, 0.036, 36.8), Vector3(0.06, 0.016, 15.6), false)
	for fi in 8:
		var fz := 29.8 + float(fi) * 1.98
		k.call("bx", "gb.basalt", Vector3(-1.38, 0.016, fz), Vector3(1.96, 0.024, 1.76), false)
		k.call("bx", "gb.basalt", Vector3( 1.38, 0.016, fz), Vector3(1.96, 0.024, 1.76), false)
	# Recessed central axial rill channel with dark carved stone bed & shimmering translucent emerald-teal water!
	k.call("bx", "gb.trav.d",     Vector3(-0.38, 0.032, 36.8), Vector3(0.18, 0.060, 15.6), false)
	k.call("bx", "gb.trav.d",     Vector3( 0.38, 0.032, 36.8), Vector3(0.18, 0.060, 15.6), false)
	k.call("bx", "gb.basalt.d",   Vector3( 0.00, 0.010, 36.8), Vector3(0.60, 0.016, 15.5), false)
	var axial_water := MeshInstance3D.new()
	var awm := BoxMesh.new(); awm.size = Vector3(0.58, 0.024, 15.4)
	axial_water.mesh = awm; axial_water.position = Vector3(0.0, 0.034, 36.8); axial_water.layers = lmask
	axial_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var awmat := StandardMaterial3D.new()
	awmat.albedo_color = Color(0.04, 0.22, 0.28, 0.80); awmat.roughness = 0.05; awmat.metallic = 0.56
	awmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	awmat.emission_enabled = true; awmat.emission = Color(0.06, 0.28, 0.36); awmat.emission_energy_multiplier = 0.20
	axial_water.material_override = awmat
	z.add_child(axial_water)

	# South Perimeter Orchard Wall (z = +46.0) with Monumental Glazed Turquoise Pishtaq Gate (100% solid poché in Shot 19!)
	k.call("wall", "gb.trav", Vector3(-24.0, 0.0, 46.0), Vector3(24.0, 0.0, 46.0), 3.4, 0.65, [
		{"u": 24.0, "w": 5.4, "y": -0.02, "h": 3.05, "orders": 1, "head": "point"},
	])
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "gb.trav.d", Vector3(sx * 3.56, 2.80, 46.0), Vector3(1.52, 5.60, 1.25), true)
		k.call("bx", "gb.kashi",  Vector3(sx * 3.56, 2.35, 46.65), Vector3(0.96, 3.60, 0.08), false)
		k.call("bx", "gb.kashi",  Vector3(sx * 3.56, 2.35, 45.35), Vector3(0.96, 3.60, 0.08), false)
		k.call("bx", "gb.trav.d", Vector3(sx * 14.0, 3.52, 46.0), Vector3(19.6, 0.24, 0.84), false)
	k.call("bx", "gb.trav",   Vector3(-2.15, 4.55, 46.0), Vector3(4.30, 2.70, 1.44), true)
	k.call("bx", "gb.trav",   Vector3( 2.15, 4.55, 46.0), Vector3(4.30, 2.70, 1.44), true)
	k.call("bx", "gb.trav.d", Vector3(-2.15, 5.98, 46.0), Vector3(4.36, 0.22, 1.62), false)
	k.call("bx", "gb.trav.d", Vector3( 2.15, 5.98, 46.0), Vector3(4.36, 0.22, 1.62), false)
	k.call("bx", "gb.cobalt", Vector3(-1.35, 5.15, 46.76), Vector3(2.60, 0.96, 0.08), false)
	k.call("bx", "gb.cobalt", Vector3( 1.35, 5.15, 46.76), Vector3(2.60, 0.96, 0.08), false)
	# Full-height solid poché plug sealing the South Gate header right behind x = -0.02 (kills hollow gate pillar in Shot 19!)
	k.call("bx", "gb.poche",  Vector3(-0.08, 4.55, 46.0), Vector3(0.14, 2.86, 1.30), false)
	k.call("wall", "gb.trav", Vector3(-24.0, 0.0, 32.0), Vector3(-24.0, 0.0, 46.0), 3.4, 0.65, [])
	k.call("wall", "gb.trav", Vector3( 24.0, 0.0, 32.0), Vector3( 24.0, 0.0, 46.0), 3.4, 0.65, [])

	# ---- 4. Roofed Spring-Head Rill Water-Weir Gatehouse (X[-24..-12], Z[20.52..32], h = 4.6 m!)
	# REAL SPRING-HEAD HYDROLOGY: north stone inflow spout + 3 distinct carved outlet sluice channels + rustic oak rafters + iron lamp!
	k.call("wall", "gb.trav", Vector3(-24.0, 0.0, 20.52), Vector3(-24.0, 0.0, 32.0), 4.6, 0.65, [])
	k.call("wall", "gb.trav", Vector3(-24.0, 0.0, 32.0),  Vector3(-12.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 6.0, "w": 3.0, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(-12.0, 0.0, 20.52), Vector3(-12.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 6.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(-24.0, 0.0, 20.52), Vector3(-12.0, 0.0, 20.52), 4.6, 0.56, [
		{"u": 3.0, "w": 2.0, "y": -0.02, "h": 2.72, "orders": 1, "head": "point"},
	])
	# Moulded stone plinths, carved north door architrave, rustic dark-oak rafters & terracotta roof!
	k.call("bx", "gb.trav.d", Vector3(-22.14, 1.44, 20.84), Vector3(0.24, 2.88, 0.14), false)
	k.call("bx", "gb.trav.d", Vector3(-19.86, 1.44, 20.84), Vector3(0.24, 2.88, 0.14), false)
	k.call("bx", "gb.trav.d", Vector3(-21.00, 2.94, 20.86), Vector3(2.60, 0.24, 0.18), false)
	k.call("bx", "gb.trav.d", Vector3(-23.62, 0.16, 26.2), Vector3(0.18, 0.32, 11.2), false)
	k.call("bx", "gb.trav.d", Vector3(-22.90, 0.16, 20.86), Vector3(1.24, 0.32, 0.18), false)
	k.call("bx", "gb.trav.d", Vector3(-16.08, 0.16, 20.86), Vector3(7.36, 0.32, 0.18), false)
	k.call("bx", "gb.walnut", Vector3(-18.0, 4.74, 26.26), Vector3(12.8, 0.34, 12.2), true)
	k.call("bx", "gb.roof.tile", Vector3(-18.0, 5.06, 26.26), Vector3(11.6, 0.30, 11.0), false)
	k.call("bx", "gb.roof.tile", Vector3(-18.0, 5.34, 26.26), Vector3( 8.4, 0.26,  7.8), false)
	k.call("bx", "gb.kashi",     Vector3(-18.0, 5.56, 26.26), Vector3( 4.2, 0.18,  3.8), false)
	# Raw dark smoked-oak hydraulic mill rafters (distinct from palace red beams!) + wrought-iron forge lantern!
	for rz: float in [22.8, 26.2, 29.6]:
		k.call("bx", "gb.oak.d",  Vector3(-18.0, 4.42, rz), Vector3(11.3, 0.28, 0.30), false)
		k.call("bx", "gb.walnut", Vector3(-23.46, 4.18, rz), Vector3(0.44, 0.24, 0.28), false)
		k.call("bx", "gb.walnut", Vector3(-12.54, 4.18, rz), Vector3(0.44, 0.24, 0.28), false)
	Parts.hanging_lamp(z, Vector3(-17.5, 3.65, 26.0), 4.55, "gb.glow.fire", "iron")

	# North-wall Carved Stone Spring-Head Inflow Conduit & Spout feeding crystal mountain spring water into the Weir Basin!
	k.call("bx",  "gb.trav.d",    Vector3(-17.5, 0.96, 21.15), Vector3(1.85, 1.92, 0.72), true)
	k.call("bx",  "gb.basalt.d",  Vector3(-17.5, 0.92, 21.52), Vector3(1.06, 1.24, 0.12), false)
	k.call("bx",  "gb.bronze.d",  Vector3(-17.5, 1.16, 21.82), Vector3(0.44, 0.26, 0.62), false)
	k.call("bx",  "gb.trav.d",    Vector3(-17.5, 0.10, 23.00), Vector3(1.36, 0.20, 2.70), false)
	k.call("bx",  "gb.basalt.d",  Vector3(-17.5, 0.11, 23.00), Vector3(0.84, 0.12, 2.55), false)
	# Vertical shimmering spring inflow jet & north inflow channel water!
	var make_rill_mesh := func(name_s: String, pos: Vector3, size: Vector3) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		mi.name = name_s
		var bm := BoxMesh.new(); bm.size = size
		mi.mesh = bm; mi.position = pos; mi.layers = lmask
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var wm := StandardMaterial3D.new()
		wm.albedo_color = Color(0.06, 0.34, 0.44, 0.86); wm.roughness = 0.05; wm.metallic = 0.48
		wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wm.emission_enabled = true; wm.emission = Color(0.08, 0.46, 0.58); wm.emission_energy_multiplier = 0.42
		mi.material_override = wm
		z.add_child(mi)
		return mi
	make_rill_mesh.call("SpringInflowWaterfall", Vector3(-17.5, 0.64, 22.06), Vector3(0.28, 1.02, 0.16))
	make_rill_mesh.call("SpringInflowTrough",    Vector3(-17.5, 0.17, 23.15), Vector3(0.78, 0.08, 2.35))

	# THREE DISTINCT STONE-CURBED BRANCHING OUTLET SLUICE CHANNELS radiating from the Weir Basin!
	# (1) West -> Poor Terraces | (2) East -> Villa Aqueduct | (3) South -> Sanctum Mirror Conduit
	k.call("bx", "gb.trav.d",   Vector3(-21.6, 0.10, 26.0), Vector3(4.2, 0.20, 1.24), false)
	k.call("bx", "gb.basalt.d", Vector3(-21.6, 0.11, 26.0), Vector3(4.1, 0.12, 0.80), false)
	k.call("bx", "gb.trav.d",   Vector3(-13.8, 0.10, 26.0), Vector3(3.4, 0.20, 1.24), false)
	k.call("bx", "gb.basalt.d", Vector3(-13.8, 0.11, 26.0), Vector3(3.3, 0.12, 0.80), false)
	k.call("bx", "gb.trav.d",   Vector3(-17.5, 0.10, 29.6), Vector3(1.24, 0.20, 3.8), false)
	k.call("bx", "gb.basalt.d", Vector3(-17.5, 0.11, 29.6), Vector3(0.80, 0.12, 3.7), false)
	# Live switching water meshes inside all 3 channels (visibly fill/drain & brighten/dim between Shot 02 & Shot 03!)
	var poor_ch: MeshInstance3D   = make_rill_mesh.call("WeirWestPoorChannel",   Vector3(-21.6, 0.14, 26.0), Vector3(4.0, 0.08, 0.74))
	var villa_ch: MeshInstance3D  = make_rill_mesh.call("WeirEastVillaChannel",  Vector3(-13.8, 0.14, 26.0), Vector3(3.2, 0.08, 0.74))
	var mirror_ch: MeshInstance3D = make_rill_mesh.call("WeirSouthMirrorChannel",Vector3(-17.5, 0.14, 29.6), Vector3(0.74, 0.08, 3.6))

	# Lived-in Weir hydraulic engineering craft: spring-keeper's tally bench, stacked clay water amphorae, spare bronze gear rack!
	Parts.archival_chest(k, Vector3(-22.8, 0.0, 29.6), "gb.oak", "gb.bronze")
	Parts.writing_desk(k, Vector3(-22.6, 0.0, 23.2), 2.1)
	Parts.dairy_churn(k, Vector3(-22.6, 0.0, 27.6), "gb.terra")
	Parts.dairy_churn(k, Vector3(-21.7, 0.0, 28.4), "gb.terra")
	Parts.dairy_churn(k, Vector3(-13.2, 0.0, 22.0), "gb.copper")
	k.call("bx", "gb.walnut", Vector3(-23.58, 2.20, 26.0), Vector3(0.12, 1.50, 2.60), false)
	for gr_z: float in [25.2, 26.0, 26.8]:
		k.call("bx", "gb.brass", Vector3(-23.48, 2.20, gr_z), Vector3(0.08, 0.44, 0.44), false)

	# HERO GADGET #5 / CROSS-ZONE LINK #2: Mastercrafted Bronze Spring-Head Water-Weir Gate Rig + 3-Way Flow Pointer!
	var weir_rig: Dictionary = Parts.weir_gate_rig(k, z, Vector3(-17.5, 0.0, 26.0), lmask)
	# Flush travertine-curbed Cross-Courtyard Aqueduct Rill (recessed cleanly flush at y = 0.02 — ZERO black speed-bump in Shot 01!)
	k.call("bx", "gb.trav.d",   Vector3(  0.0, 0.024, 30.8), Vector3(36.0, 0.048, 1.12), false)
	k.call("bx", "gb.basalt.d", Vector3(  0.0, 0.022, 30.8), Vector3(35.8, 0.020, 0.72), false)
	var poor_water: MeshInstance3D  = make_rill_mesh.call("PoorTerraceWater",   Vector3(-19.5, 0.06, 26.0), Vector3(1.8, 0.04, 0.68))
	var villa_water: MeshInstance3D = make_rill_mesh.call("VillaAqueductWater", Vector3(  0.0, 0.06, 30.8), Vector3(35.6, 0.04, 0.68))
	z.set_meta("weir_rig", {
		"pivot": weir_rig["pivot"],
		"poor_ch": poor_ch, "villa_ch": villa_ch, "mirror_ch": mirror_ch,
		"poor_water": poor_water, "villa_water": villa_water,
	})

	# ---- 5. East Rill Aqueduct & 8-Riser Stone Stair up to Merchant Summer-Villa Pavilion (0.0 -> +1.2 m!)
	k.call("stair_flight", "gb.trav", Vector3(19.6, 0.0, 26.0), Vector3(23.5, 1.20, 26.0), 3.40, 8)
	k.call("bx", "gb.trav",   Vector3(23.62, 0.60, 26.0), Vector3(0.76, 1.20, 3.50), true)
	k.call("bx", "gb.trav.d", Vector3(21.8, 0.48, 23.95), Vector3(4.8, 0.96, 0.45), true)
	k.call("bx", "gb.trav.d", Vector3(21.8, 0.48, 28.05), Vector3(4.8, 0.96, 0.45), true)
	k.call("bx", "gb.trav.d", Vector3(18.0, 1.40, 20.15), Vector3(11.6, 2.80, 0.55), true)

	# ---- 6. LUSH TERRACED APRICOT & GOLDEN CITRUS ORCHARD FORECOURT (Fixes barren beige forecourt in Shot 01!)
	# Four stepped stone-curbed dark-soil orchard planting beds flanking the axial flagstone walk!
	for bed_spec: Array in [
		[Vector3(-8.4, 0.0, 36.6), Vector3(5.6, 0.24, 5.4)],
		[Vector3( 8.4, 0.0, 36.6), Vector3(5.6, 0.24, 5.4)],
		[Vector3(-17.8, 0.0, 38.4), Vector3(7.4, 0.30, 8.8)],
		[Vector3( 17.8, 0.0, 38.4), Vector3(7.4, 0.30, 8.8)],
	]:
		var bp: Vector3 = bed_spec[0]
		var bs: Vector3 = bed_spec[1]
		k.call("bx", "gb.trav.d", bp + Vector3(0, bs.y * 0.5, 0), bs, true)
		k.call("bx", "gb.soil",   bp + Vector3(0, bs.y + 0.015, 0), Vector3(bs.x - 0.52, 0.04, bs.z - 0.52), false)
		# Low garden herb & flowering groundcover mounds inside each orchard terrace bed!
		for gi in 3:
			var gx := bp.x + (float(gi) - 1.0) * (bs.x * 0.26)
			k.call("cyl", "gb.leaf.d", Vector3(gx, bs.y + 0.14, bp.z + 1.15), 0.52, 0.24, 10, false)
			k.call("cyl", "gb.leaf",   Vector3(gx, bs.y + 0.12, bp.z - 1.15), 0.46, 0.22, 10, false)

	# Ten Lush Blossoming Apricot & Golden Citrus Trees (visibly framing Shot 01 on BOTH sides of the promenade!)
	var trees := [
		[Vector3( -8.3, 0.24, 36.6), 1.04, false],   # Hero left foreground blossoming apricot right in Shot 01!
		[Vector3(  8.3, 0.24, 36.6), 1.02, true],    # Hero right foreground golden citrus right in Shot 01!
		[Vector3(-10.0, 0.24, 35.0), 0.94, true],
		[Vector3( 10.0, 0.24, 35.0), 0.96, false],
		[Vector3(-18.2, 0.30, 41.2), 1.14, false],
		[Vector3( 18.2, 0.30, 41.2), 1.12, true],
		[Vector3(-17.4, 0.30, 35.4), 1.00, true],
		[Vector3( 17.4, 0.30, 35.4), 1.02, false],
		[Vector3( -7.8, 0.00, 25.5), 0.96, false],
		[Vector3(  7.8, 0.00, 25.5), 0.98, true],
	]
	for tr: Array in trees:
		var tp: Vector3 = tr[0]
		if tp.y < 0.05:
			k.call("cyl", "gb.trav.d", tp + Vector3(0, 0.16, 0), 1.32, 0.32, 12, true)
			k.call("cyl", "gb.soil",   tp + Vector3(0, 0.34, 0), 1.12, 0.06, 12, false)
			Parts.apricot_tree(k, tp + Vector3(0, 0.34, 0), float(tr[1]), bool(tr[2]))
		else:
			Parts.apricot_tree(k, tp, float(tr[1]), bool(tr[2]))

	Parts.garden_bench(k, Vector3(-12.6, 0.0, 41.8), 2.80, "n")
	Parts.garden_bench(k, Vector3( 12.6, 0.0, 41.8), 2.80, "n")
	Parts.harvest_basket(k, Vector3( 5.2, 0.0, 39.2))
	Parts.harvest_basket(k, Vector3( 4.5, 0.0, 39.8))
	Parts.harvest_basket(k, Vector3(-5.0, 0.0, 39.2))
	Parts.harvest_basket(k, Vector3(-4.4, 0.0, 39.8))

	# ---- 7. PANORAMIC GĀRDANS-BRĀIT BLUFF, CONTINUOUS LAKE EREHWON & GRAND DISTANT EREHWON SKYLINE!
	var scenery := Node3D.new()
	scenery.name = "ExteriorScenery"
	z.add_child(scenery)
	var mats_ref: RefCounted = z.get("mats")
	var add_sbox := func(mkey: String, pos: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = pos; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(mi)
	var add_scyl := func(mkey: String, pos: Vector3, r_top: float, r_bot: float, h: float, segs := 14) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = pos; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(mi)
	var add_shill := func(mkey: String, pos: Vector3, rx: float, ry: float, rz: float) -> void:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 20; sm.rings = 10
		mi.mesh = sm; mi.position = pos; mi.scale = Vector3(rx, ry, rz); mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(mi)

	# ONE single seamless continuous LAKE EREHWON surface stretching cleanly to the eastern horizon!
	add_sbox.call("gb.lake", Vector3(260.0, -14.0, 0.0), Vector3(520.0, 1.8, 860.0))

	# Sculpted terraced bluffs, limestone cliff strata & alpine ranges (strictly outside X[-42..+42] x Z[-36..+48]!)
	for ridge: Array in [
		["gb.hill",     Vector3( -72.0, -12.0, -102.0),  68.0, 28.0,  52.0],
		["gb.hill",     Vector3(  -4.0, -12.0, -114.0),  76.0, 30.0,  54.0],
		["gb.hill",     Vector3(  74.0, -14.0, -104.0),  66.0, 28.0,  52.0],
		["gb.hill",     Vector3(-126.0, -10.0,    8.0),  72.0, 28.0,  86.0],
		["gb.hill",     Vector3(-114.0, -12.0,  102.0),  62.0, 24.0,  56.0],
		["gb.hill",     Vector3(  10.0, -14.0,  116.0),  84.0, 18.0,  56.0],
		["gb.crag",     Vector3( -36.0,   4.0,  -92.0),  34.0, 18.0,  22.0],
		["gb.crag",     Vector3(  24.0,   5.0,  -98.0),  38.0, 20.0,  24.0],
		["gb.hill",     Vector3(  76.0, -14.0,  -56.0),  34.0, 13.0,  42.0],
		["gb.hill",     Vector3(  76.0, -14.0,   62.0),  34.0, 13.0,  46.0],
		["gb.crag",     Vector3(  68.0, -16.0,    6.0),  24.0, 11.0,  44.0],
		["gb.hill.far", Vector3(-135.0, -10.0, -175.0), 115.0, 56.0,  82.0],
		["gb.hill.far", Vector3( -18.0, -10.0, -210.0), 125.0, 62.0,  86.0],
		["gb.hill.far", Vector3( 118.0, -12.0, -195.0), 118.0, 58.0,  88.0],
		["gb.hill.far", Vector3( 435.0, -16.0, -140.0),  95.0, 52.0, 155.0],
		["gb.hill.far", Vector3( 445.0, -16.0,  135.0),  95.0, 48.0, 155.0],
		["gb.hill",     Vector3( 396.0, -14.0,   -2.0),  72.0, 28.0, 150.0],
	]:
		add_shill.call(str(ridge[0]), ridge[1] as Vector3, float(ridge[2]), float(ridge[3]), float(ridge[4]))
	# Layered silhouetted hillside cypress groves & limestone cliff ledges breaking up ALL smooth mountain profiles!
	for cp: Vector3 in [
		Vector3(-34, 4.2, -44), Vector3(-26, 4.8, -48), Vector3(-18, 5.4, -52), Vector3(-10, 5.2, -50),
		Vector3(  0, 5.6, -54), Vector3(  9, 5.4, -52), Vector3( 18, 4.8, -48), Vector3( 28, 4.4, -46),
		Vector3( 38, 3.2, -44), Vector3(-42, 4.4, -36), Vector3(-48, 3.8, -18), Vector3(-52, 4.0,   2),
		Vector3(-48, 3.6,  18), Vector3( 52, -4.5, -28), Vector3( 56, -6.0, -18), Vector3( 54, -5.2, 36),
		Vector3(-28, 12.0, -72), Vector3(-14, 13.5, -76), Vector3( -2, 14.0, -78), Vector3( 12, 13.5, -74),
		Vector3( 26, 12.2, -70), Vector3( 42, 10.5, -66), Vector3(315,  4.0, -48), Vector3(322,  4.5,  38),
	]:
		add_scyl.call("gb.leaf.d", cp + Vector3(0, 4.6, 0), 0.28, 1.55, 9.2, 8)

	# Monumental DISTANT EREHWON SKYLINE on the eastern shore across Lake Erehwon (x = 340, framed cleanly by BOTH Shot 09 & Shots 15/16!)
	var ex := 340.0
	add_sbox.call("gb.trav",    Vector3(ex,        -9.0,   2.0), Vector3(24.0, 12.5, 136.0))   # Lakeside citadel terrace!
	add_sbox.call("gb.kashi",   Vector3(ex - 12.2, -5.2,   2.0), Vector3( 0.8,  2.6, 120.0))   # Glazed turquoise waterfront arcade!
	add_sbox.call("gb.trav.d",  Vector3(ex +  6.0, -0.4,   2.0), Vector3(20.0, 13.5,  58.0))   # Upper Palace Acropolis!
	add_shill.call("gb.gilt",   Vector3(ex +  6.0,  7.4,   2.0), 10.5, 12.5, 10.5)             # Iconic Golden Pleasure Dome!
	add_scyl.call("gb.gilt",    Vector3(ex +  6.0, 22.0,   2.0),  0.26, 0.90, 5.2, 8)          # Spire finial
	# Flanking clustered turquoise & gold palace domes + slender white minarets!
	for md: Array in [
		[Vector3(ex + 2.0, 2.8, -32.0), 6.5, 8.0], [Vector3(ex + 2.0, 2.8, 34.0), 6.5, 8.0],
		[Vector3(ex + 4.0, 0.0, -56.0), 5.0, 6.2], [Vector3(ex + 4.0, 0.0, 56.0), 5.0, 6.2],
	]:
		add_shill.call("gb.kashi", md[0] as Vector3, float(md[1]), float(md[2]), float(md[1]))
	for mnz: float in [-46.0, -20.0, 22.0, 46.0]:
		add_scyl.call("gb.trav", Vector3(ex - 3.0, 3.6, mnz), 1.8, 2.2, 22.0, 10)
		add_shill.call("gb.gilt", Vector3(ex - 3.0, 15.8, mnz), 1.9, 2.8, 1.9)
	z.set_meta("exterior_scenery", scenery)

	# ---- 8. Warm Courtyard & Shadowed Gatehouse Lamps (3 lamps within budget)
	z.call("lamp", Vector3(-17.5, 3.55, 26.0), Color(1.00, 0.68, 0.28), 5.4, 16.5, true)   # Shadowed warm Weir Gatehouse hero pool!
	z.call("lamp", Vector3(  0.0, 3.6,  38.5), Color(1.00, 0.78, 0.42), 2.2, 18.0, false)
	z.call("lamp", Vector3( 17.5, 3.4,  26.0), Color(1.00, 0.76, 0.40), 2.2, 15.0, false)

	# ---- 9. Interactive Prompts ([E] & [Alt])
	z.call("u", "orchard_gate", Vector3(0.0, 1.4, 44.2), "Read the Apricot-Bluff Gate vista", func() -> void:
		host.call("note", "orchard_gate")
	)
	z.call("u", "apricot_basket", Vector3(8.5, 0.9, 38.5), "Pick sun-warmed Gārdans apricots", func() -> void:
		host.call("action_pick_apricots")
	, "loot")
	z.call("u", "water_weir", Vector3(-17.5, 1.4, 27.6), "Shift the Spring-Head Bronze Rill Water-Weir Gate", func() -> void:
		host.call("action_shift_water_weir")
	, "use", {"shapes": [weir_rig["pivot"]]})
	z.call("u", "spring_cistern", Vector3(17.5, 1.2, 26.0), "Inspect the East Villa Rill Aqueduct", func() -> void:
		host.call("note", "spring_cistern")
	)
