extends RefCounted
## ZONE VI: grammarians_house — Temple Grammarians' Study & 400-Year Ephemeris Copyroom,
## Shrine Kitchen & Honey-Milk Dairy, and Visiting Monks' & Oidong Archivist's Guest Cells!
## Study slabs & roof split cleanly across x = -0.01 / +0.01 for airtight Shot 18 N-S section cut!

const Parts := preload("res://gardans_brait/gb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Walkable Floors at y = +2.40 m & Solid Bedrock Poché Underneath
	# grammarians_study [-10..+12] x [-34..-20] edge-to-edge at x = 0.0!
	k.call("bx", "gb.trav",   Vector3(-5.0, 2.15, -27.0), Vector3(10.0, 0.50, 14.0), true)
	k.call("bx", "gb.trav",   Vector3( 6.0, 2.15, -27.0), Vector3(12.0, 0.50, 14.0), true)
	# honey_dairy_kitchen [+12..+24] x [-34..-20] & monks_guest_cells [+18..+32] x [-20..-4.44] (clear of Zone VII z=-4.0!)
	k.call("bx", "gb.trav.d", Vector3(18.0, 2.15, -27.0), Vector3(12.0, 0.50, 14.0), true)
	k.call("bx", "gb.trav",   Vector3(25.0, 2.15, -12.22), Vector3(14.0, 0.50, 15.56), true)
	# Solid bedrock poché beneath Zone VI (y = -6.80 .. +1.89 m, recessed 2 cm behind x = 0.0 -> 100% solid Shot 19!)
	k.call("bx", "gb.poche",  Vector3(-5.01, -2.50, -27.0), Vector3( 9.98, 8.78, 14.0), false)
	k.call("bx", "gb.poche",  Vector3( 6.01, -2.50, -27.0), Vector3(11.98, 8.78, 14.0), false)
	k.call("bx", "gb.poche",  Vector3(18.0, -2.50, -27.0), Vector3(12.0, 8.78, 14.0), false)
	k.call("bx", "gb.poche",  Vector3(25.0, -2.50, -12.22), Vector3(14.0, 8.78, 15.56), false)

	# ---- 2. Temple Grammarians' Study & Syllabary Copyroom (X[-10..+12], Z[-34..-20], h = 4.4 m)
	k.call("wall", "gb.plaster", Vector3(-10.0, 2.4, -34.0), Vector3( 12.0, 2.4, -34.0), 4.4, 0.65, [])
	k.call("wall", "gb.plaster", Vector3(-10.0, 2.4, -34.0), Vector3(-10.0, 2.4, -20.0), 4.4, 0.60, [])
	k.call("wall", "gb.plaster", Vector3( 12.0, 2.4, -34.0), Vector3( 12.0, 2.4, -20.0), 4.4, 0.55, [
		{"u": 7.0, "w": 2.0, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	# Section-cut poché plug right behind x = -0.08 in north wall z = -34.0 (full wall height -> ZERO Shot 19 roof slit!)
	k.call("bx", "gb.poche", Vector3(-0.08, 4.62, -34.0), Vector3(0.14, 4.48, 0.44), false)
	# Ceiling & glazed roof cap + STEPPED CLERESTORY SKYLIGHT MONITOR over Study (breaks flat roof in Shot 19!)
	k.call("bx", "gb.walnut", Vector3(-5.14, 6.90, -27.0), Vector3(10.24, 0.28, 14.48), true)
	k.call("bx", "gb.walnut", Vector3( 6.14, 6.90, -27.0), Vector3(12.24, 0.28, 14.48), true)
	k.call("bx", "gb.cobalt", Vector3(-5.02, 7.09, -27.0), Vector3( 9.96, 0.14, 14.0), false)
	k.call("bx", "gb.cobalt", Vector3( 6.02, 7.09, -27.0), Vector3(11.96, 0.14, 14.0), false)
	k.call("bx", "gb.walnut", Vector3( 0.0, 7.08, -27.0), Vector3( 0.42, 0.08, 14.48), false)
	# Stepped terracotta-and-cobalt clerestory lantern monitor crowning the Study (recessed at x=-0.02!)
	k.call("bx", "gb.roof.tile", Vector3(-4.01, 7.46, -27.0), Vector3(7.98, 0.54, 9.6), false)
	k.call("bx", "gb.roof.tile", Vector3( 4.01, 7.46, -27.0), Vector3(7.98, 0.54, 9.6), false)
	k.call("bx", "gb.kashi",     Vector3(-3.21, 7.88, -27.0), Vector3(6.38, 0.28, 7.2), false)
	k.call("bx", "gb.kashi",     Vector3( 3.21, 7.88, -27.0), Vector3(6.38, 0.28, 7.2), false)
	# Study Structural Beams on corbels + continuous walnut cornice (ZERO orphaned posts missing beams!) & cut-stone Dairy door surround!
	for sx_b: float in [-7.2, -2.4, 2.4, 7.2]:
		k.call("bx", "gb.beam",   Vector3(sx_b, 6.58, -27.0), Vector3(0.30, 0.30, 13.4), false)
		k.call("bx", "gb.walnut", Vector3(sx_b, 6.32, -33.46),Vector3(0.28, 0.24,  0.42), false)
		k.call("bx", "gb.walnut", Vector3(sx_b, 6.32, -20.54),Vector3(0.28, 0.24,  0.42), false)
	k.call("bx", "gb.walnut", Vector3( 11.62, 6.46, -27.0), Vector3(0.24, 0.28, 13.4), false)
	k.call("bx", "gb.walnut", Vector3( -9.62, 6.46, -27.0), Vector3(0.24, 0.28, 13.4), false)
	k.call("bx", "gb.cedar",  Vector3( -9.64, 2.94, -27.0), Vector3(0.10, 1.12, 13.0), false)
	k.call("bx", "gb.kashi",  Vector3( 11.64, 5.90, -27.0), Vector3(0.08, 0.38, 13.0), false)
	# Cut-stone moulded architrave surround framing the east doorway into the Honey-Milk Dairy!
	k.call("bx", "gb.trav.d", Vector3(11.66, 3.85, -28.18), Vector3(0.16, 2.92, 0.24), false)
	k.call("bx", "gb.trav.d", Vector3(11.66, 3.85, -25.82), Vector3(0.16, 2.92, 0.24), false)
	k.call("bx", "gb.trav.d", Vector3(11.64, 5.38, -27.00), Vector3(0.18, 0.24, 2.70), false)

	# Study Interior Craft: 3 Real Carved Pigeonhole Scroll Bookcases + HERO CENTERPIECE EPHEMERIS LECTERN ON DAIS!
	Parts.scroll_shelf(k, Vector3(-5.8, 2.40, -33.2), 4.0, true)
	Parts.scroll_shelf(k, Vector3( 0.0, 2.40, -33.2), 4.0, true)
	Parts.scroll_shelf(k, Vector3( 5.8, 2.40, -33.2), 4.0, true)
	Parts.celestial_globe(k, Vector3( 9.2, 2.40, -31.8))
	# Twin Grammarians' Writing Desks & Stools (aligned cleanly with SEATS study_1..4 at z = -27.2 facing North!)
	Parts.writing_desk(k, Vector3(-3.3, 2.4, -28.45), 3.4)
	Parts.writing_desk(k, Vector3( 3.3, 2.4, -28.45), 3.4)
	Parts.low_stool(k, Vector3(-4.2, 2.4, -27.2), 1.2, "gb.saffron.c")
	Parts.low_stool(k, Vector3(-2.4, 2.4, -27.2), 1.2, "gb.saffron.c")
	Parts.low_stool(k, Vector3( 2.4, 2.4, -27.2), 1.2, "gb.saffron.c")
	Parts.low_stool(k, Vector3( 4.2, 2.4, -27.2), 1.2, "gb.saffron.c")
	# HERO FOCAL CENTERPIECE: 400-Year Sound-Grid Ephemeris Lectern prominently elevated on a stepped brass-rimmed octagonal dais!
	k.call("cyl", "gb.trav.d",  Vector3(0.0, 2.48, -24.8), 1.38, 0.16, 8, false)
	k.call("cyl", "gb.brass",   Vector3(0.0, 2.57, -24.8), 1.24, 0.04, 8, false)
	k.call("bx",  "gb.carv.w",  Vector3(0.0, 3.12, -24.8), Vector3(1.16, 1.12, 0.84), true)
	k.call("bx",  "gb.indigo.c",Vector3(0.0, 3.74, -24.8), Vector3(0.98, 0.10, 0.68), false)
	k.call("bx",  "gb.parch",   Vector3(0.0, 3.81, -24.8), Vector3(0.86, 0.04, 0.58), false)
	# Twin flanking brass standing scholar candelabra illuminating the centerpiece lectern!
	for clx: float in [-0.92, 0.92]:
		k.call("cyl", "gb.bronze.d",  Vector3(clx, 3.04, -24.8), 0.045, 1.12, 8, false)
		k.call("cyl", "gb.gilt",      Vector3(clx, 3.62, -24.8), 0.11,  0.05, 10, false)
		k.call("cyl", "gb.linen",     Vector3(clx, 3.76, -24.8), 0.032, 0.22, 8, false)
		k.call("cyl", "gb.glow.fire", Vector3(clx, 3.92, -24.8), 0.028, 0.11, 8, false)
	# Furnishing the right foreground of Study: carved scroll-sorting table, codex stack & archival chest!
	Parts.writing_desk(k, Vector3(8.4, 2.4, -23.4), 2.6)
	Parts.archival_chest(k, Vector3(9.4, 2.4, -28.8), "gb.walnut", "gb.brass")
	k.call("bx", "gb.rug", Vector3(-3.3, 2.416, -26.0), Vector3(4.2, 0.020, 6.2), false)
	k.call("bx", "gb.rug", Vector3( 3.3, 2.416, -26.0), Vector3(4.2, 0.020, 6.2), false)
	k.call("bx", "gb.rug", Vector3( 8.4, 2.416, -23.4), Vector3(3.6, 0.020, 3.8), false)

	# ---- 3. Shrine Kitchen & Honey-Milk Dairy (X[+12..+24], Z[-34..-20], h = 4.0 m)
	k.call("wall", "gb.brick", Vector3(12.0, 2.4, -34.0), Vector3(24.0, 2.4, -34.0), 4.0, 0.60, [])
	k.call("wall", "gb.brick", Vector3(24.0, 2.4, -34.0), Vector3(24.0, 2.4, -20.0), 4.0, 0.60, [])
	k.call("wall", "gb.brick", Vector3(18.0, 2.4, -20.0), Vector3(24.0, 2.4, -20.0), 4.0, 0.55, [
		{"u": 3.0, "w": 1.8, "y": -0.02, "h": 2.72, "orders": 1, "head": "flat"},
	])
	# Corner masonry pier sealing the 0.65m kora_cloister / 0.55m Dairy wall junction at (18.0, -20.0) (LookAudit backs=0!)
	k.call("bx", "gb.trav.d", Vector3(18.0, 4.40, -20.0), Vector3(0.76, 4.04, 0.76), true)
	# Brick inner return cladding on West Dairy wall (eliminates abrupt white-plaster-to-red-brick corner seam!)
	k.call("bx", "gb.brick", Vector3(12.34, 4.40, -31.0), Vector3(0.10, 3.96, 5.80), false)
	k.call("bx", "gb.brick", Vector3(12.34, 4.40, -23.0), Vector3(0.10, 3.96, 5.80), false)
	k.call("bx", "gb.walnut",    Vector3(18.0, 6.50, -27.0), Vector3(12.48, 0.28, 14.48), true)
	k.call("bx", "gb.roof.tile", Vector3(18.0, 6.72, -27.0), Vector3(11.80, 0.20, 13.80), false)
	k.call("bx", "gb.brick",  Vector3(18.0, 7.62, -33.0), Vector3(1.85, 1.80, 1.35), false)
	k.call("bx", "gb.trav.d", Vector3(18.0, 8.58, -33.0), Vector3(2.10, 0.16, 1.56), false)
	# Rustic smoked-oak utilitarian kitchen rafters (NO ornate red palace silk beams inside a brick dairy!)
	for dz_b: float in [-31.0, -27.0, -23.0]:
		k.call("bx", "gb.oak.d",  Vector3(18.0, 6.20, dz_b), Vector3(11.3, 0.26, 0.28), false)
		k.call("bx", "gb.walnut", Vector3(12.66, 5.96, dz_b), Vector3(0.42, 0.22, 0.24), false)
		k.call("bx", "gb.walnut", Vector3(23.44, 5.96, dz_b), Vector3(0.42, 0.22, 0.24), false)

	# Authentic Kiln-Brick Walk-In Cooking Hearth: Copper Cauldron SUSPENDED BY WROUGHT-IRON CRANE DIRECTLY OVER OPEN LIVE FIRE!
	# (NO solid stone counter shelf blocking heat between fire and cauldron!)
	for hx_base: float in [16.15, 19.85]:
		k.call("bx", "gb.brick", Vector3(hx_base, 3.85, -32.7), Vector3(1.22, 2.94, 1.65), true)
	k.call("bx", "gb.basalt.d", Vector3(18.0, 2.54, -32.65), Vector3(2.55, 0.28, 1.50), true)    # raised dark basalt fire-bed!
	k.call("bx", "gb.basalt.d", Vector3(18.0, 3.85, -33.32), Vector3(2.55, 2.90, 0.36), true)    # deep soot-blackened hearth back!
	# Stepped corbeled brick chimney mantle & hood rising cleanly into the ceiling!
	k.call("bx", "gb.trav.d",   Vector3(18.0, 5.26, -32.55), Vector3(5.05, 0.16, 1.88), false)
	k.call("bx", "gb.brick",    Vector3(18.0, 5.62, -32.75), Vector3(4.40, 0.60, 1.56), false)
	k.call("bx", "gb.brick",    Vector3(18.0, 6.08, -32.90), Vector3(3.10, 0.44, 1.32), false)
	# Crossed charred hearth logs + glowing orange ember bed + layered warm flame licks directly UNDER the hanging copper cauldron!
	k.call("bx", "gb.ember",  Vector3(18.0, 2.72, -32.55), Vector3(1.62, 0.14, 0.78), false)
	k.call("bx", "gb.walnut", Vector3(17.68, 2.86, -32.52), Vector3(1.24, 0.18, 0.20), false)
	k.call("bx", "gb.walnut", Vector3(18.30, 2.92, -32.46), Vector3(1.10, 0.18, 0.18), false)
	for fl_spec: Array in [
		[17.65, -32.52, 0.14, 0.36],
		[18.00, -32.56, 0.19, 0.46],
		[18.34, -32.50, 0.13, 0.34],
	]:
		var fh := float(fl_spec[3]); var fr := float(fl_spec[2])
		var fprof: Array[Vector2] = [
			Vector2(fr * 0.76, 0.00), Vector2(fr, fh * 0.32),
			Vector2(fr * 0.56, fh * 0.72), Vector2(0.015, fh),
		]
		k.call("lathe_at", "gb.ember", Vector2(float(fl_spec[0]), float(fl_spec[1])), fprof, 8, 2.84)
	if Parts.MeshyProp.place(z, "res://data/gardans_brait/props/gb_honey_milk_cauldron.glb", Vector3(18.0, 2.68, -32.55), 0.0, 1.80, lmask, {"max_span": 1.88}) == null:
		# Forged bronze hearth swing crane arm, wall pivot bracket & heavy chain suspending the burnished copper cauldron cleanly in Shot 13!
		k.call("bx",  "gb.bronze", Vector3(16.82, 4.58, -32.55), Vector3(0.16, 0.56, 0.16), false)
		k.call("bx",  "gb.bronze", Vector3(17.48, 4.78, -32.55), Vector3(1.52, 0.11, 0.11), false)
		k.call("cyl", "gb.brass",  Vector3(18.00, 4.42, -32.55), 0.055, 0.72, 10, false)
		k.call("bx",  "gb.bronze", Vector3(18.00, 4.08, -32.55), Vector3(1.38, 0.08, 0.08), false)
		var caul_prof: Array[Vector2] = [
			Vector2(0.36, 0.00), Vector2(0.64, 0.16), Vector2(0.72, 0.46),
			Vector2(0.66, 0.72), Vector2(0.74, 0.78),
		]
		k.call("lathe_at", "gb.copper", Vector2(18.0, -32.55), caul_prof, 16, 3.30)
		k.call("cyl", "gb.milk", Vector3(18.0, 4.06, -32.55), 0.62, 0.05, 14, false)

	# Open Slatted Cedar Honeycomb & Waxed-Cheese Aging Rack (authentic wooden bee-frames + stacked round cheese wheels!)
	k.call("bx", "gb.walnut", Vector3(22.4, 2.58, -27.0), Vector3(0.46, 0.36, 5.10), true)
	for fz: float in [-29.4, -27.0, -24.6]:
		k.call("bx", "gb.walnut", Vector3(22.4, 3.68, fz), Vector3(0.14, 2.60, 0.14), true)
	for fy: float in [2.95, 3.85, 4.75]:
		k.call("bx", "gb.cedar", Vector3(22.4, fy, -27.0), Vector3(0.32, 0.09, 5.05), true)
	for hz: float in [-28.8, -27.6, -26.4, -25.2]:
		k.call("bx", "gb.cedar",  Vector3(22.36, 4.30, hz), Vector3(0.14, 0.78, 0.94), false)
		k.call("bx", "gb.honey",  Vector3(22.32, 4.30, hz), Vector3(0.10, 0.64, 0.80), false)
		k.call("cyl", "gb.cheese", Vector3(22.36, 3.12, hz), 0.28, 0.22, 12, false)
		k.call("cyl", "gb.cheese", Vector3(22.36, 3.36, hz), 0.24, 0.20, 12, false)
	# Dairy Prep Table + Scaled Tabletop Apricot Basket + Copper Churns + Larder Chest neatly flush against West Wall!
	Parts.writing_desk(k, Vector3(18.4, 2.4, -26.8), 2.8)
	Parts.harvest_basket(k, Vector3(17.5, 3.24, -26.8), 0.62)
	Parts.dairy_churn(k, Vector3(13.4, 2.40, -30.5), "gb.copper")
	Parts.dairy_churn(k, Vector3(13.4, 2.40, -29.3), "gb.terra")
	Parts.dairy_churn(k, Vector3(13.4, 2.40, -28.1), "gb.copper")
	Parts.archival_chest(k, Vector3(13.4, 2.4, -25.4), "gb.oak", "gb.copper")

	# ---- 4. Visiting Monks' & Oidong Archivist's Guest Cells (X[+18..+32], Z[-20..-4.44], h = 3.9 m)
	# FIX P0-2: East windows centered STRICTLY inside sleeping/study bays (z=-17.4 & z=-12.1) — 100% UNOBSTRUCTED by z=-14.8 & z=-9.4 partitions!
	k.call("wall", "gb.plaster", Vector3(24.0, 2.4, -20.0), Vector3(32.0, 2.4, -20.0), 3.9, 0.60, [
		{"u": 4.0, "w": 2.8, "y": 1.00, "h": 1.95, "orders": 1, "head": "point"},   # Unobstructed North mountain/lake arch!
	])
	k.call("wall", "gb.plaster", Vector3(32.0, 2.4, -20.0), Vector3(32.0, 2.4, -4.44), 3.9, 0.60, [
		{"u": 2.6, "w": 2.4, "y": 1.00, "h": 1.90, "orders": 1, "head": "point"},   # Unobstructed North Cell East Lake arch!
		{"u": 7.9, "w": 2.8, "y": 1.00, "h": 1.95, "orders": 1, "head": "point"},   # Unobstructed Central Study Bay Lake arch!
	])
	k.call("wall", "gb.plaster", Vector3(18.0, 2.4, -4.44), Vector3(32.0, 2.4, -4.44), 3.9, 0.55, [])
	# Warm terracotta-tiled monastic roof (reads unmistakably as roof below Transit Loggia!)
	k.call("bx", "gb.walnut",    Vector3(25.0, 6.40, -12.22), Vector3(14.48, 0.28, 16.04), true)
	k.call("bx", "gb.roof.tile", Vector3(25.0, 6.62, -12.22), Vector3(13.80, 0.18, 15.30), false)
	k.call("bx", "gb.roof.tile", Vector3(25.0, 6.84, -12.22), Vector3(10.60, 0.20, 12.20), false)
	# Simple monastic dark smoked-oak ceiling tie-beams aligned STRICTLY over z = -14.8 & z = -9.4 colonnette partitions (ZERO floating headers/corbels!)
	for gz_b: float in [-18.0, -14.8, -9.4, -6.2]:
		k.call("bx", "gb.oak.d",  Vector3(25.0, 6.10, gz_b), Vector3(13.2, 0.26, 0.26), false)
		k.call("bx", "gb.walnut", Vector3(18.54, 5.88, gz_b), Vector3(0.42, 0.20, 0.22), false)
		k.call("bx", "gb.walnut", Vector3(31.46, 5.88, gz_b), Vector3(0.42, 0.20, 0.22), false)
	# Carved Monastic Timber-and-Plaster Sleeping Alcove Arcades seating SOLIDLY up into the z = -14.8 & z = -9.4 structural tie-beams!
	for sz_sc: float in [-14.8, -9.4]:
		k.call("bx", "gb.trav.d",  Vector3(29.0, 2.86, sz_sc), Vector3(4.6, 0.92, 0.22), true)
		k.call("bx", "gb.plaster", Vector3(29.0, 3.68, sz_sc), Vector3(4.5, 0.72, 0.18), true)
		k.call("bx", "gb.cedar",   Vector3(29.0, 4.10, sz_sc), Vector3(4.7, 0.12, 0.24), false)
		for cx_p: float in [26.8, 28.2, 29.6, 31.1]:
			k.call("cyl", "gb.walnut", Vector3(cx_p, 5.04, sz_sc), 0.085, 1.84, 10, false)
			k.call("cyl", "gb.gilt",   Vector3(cx_p, 5.90, sz_sc), 0.12,  0.08, 10, false)
		k.call("bx", "gb.walnut",  Vector3(29.0, 5.98, sz_sc), Vector3(4.7, 0.14, 0.24), false)
	# Dressed monastic cedar beds with quilted brocade blankets, saffron bolsters, nightstands & glowing oil lamps!
	for cz: float in [-17.4, -7.0]:
		k.call("bx", "gb.rug",      Vector3(26.2, 2.416, cz), Vector3(3.8, 0.020, 2.6), false)
		k.call("bx", "gb.cedar",    Vector3(29.0, 2.74,  cz), Vector3(2.4, 0.56, 1.25), true)
		k.call("bx", "gb.walnut",   Vector3(30.15,3.16,  cz), Vector3(0.14, 1.38, 1.32), false)
		k.call("bx", "gb.linen",    Vector3(28.9, 3.08,  cz), Vector3(2.2, 0.14, 1.12), false)
		k.call("bx", "gb.brocade",  Vector3(28.4, 3.16,  cz), Vector3(1.25, 0.08, 1.14), false)
		k.call("bx", "gb.saffron.c",Vector3(29.65,3.20,  cz), Vector3(0.45, 0.14, 0.96), false)
		var nz := cz + (1.15 if cz < -12.0 else -1.15)
		k.call("bx",  "gb.walnut",    Vector3(29.6, 2.76, nz), Vector3(0.62, 0.72, 0.56), true)
		k.call("cyl", "gb.brass",     Vector3(29.5, 3.22, nz), 0.11, 0.18, 10, false)
		k.call("cyl", "gb.glow.fire", Vector3(29.5, 3.35, nz), 0.04, 0.10, 8, false)
	# Central Oidong Archivist's Study Bay + Full Inward-Facing Pigeonhole Bookcase + West Wall Reading Credenza (fills right foreground!)
	k.call("bx", "gb.rug", Vector3(26.8, 2.416, -12.1), Vector3(5.2, 0.020, 3.8), false)
	Parts.writing_desk(k, Vector3(29.2, 2.4, -12.1), 2.4)
	Parts.low_stool(k, Vector3(27.8, 2.4, -12.1), 1.15, "gb.saffron.c")
	k.call("cyl", "gb.copper",  Vector3(29.2, 3.30, -12.1), 0.16, 0.14, 12, false)
	k.call("cyl", "gb.celadon", Vector3(29.4, 3.36, -11.4), 0.10, 0.28, 10, false)
	Parts.scroll_shelf(k, Vector3(21.2, 2.40, -5.12), 3.8, true, true)
	# Furnishing right foreground along west wall: scholar's washstand & linen chest on woven runner!
	k.call("bx", "gb.rug", Vector3(21.2, 2.416, -11.5), Vector3(3.4, 0.020, 5.4), false)
	Parts.archival_chest(k, Vector3(19.2, 2.40, -13.6), "gb.walnut", "gb.brass")
	k.call("bx",  "gb.cedar",  Vector3(19.2, 2.84, -10.8), Vector3(0.84, 0.88, 1.35), true)
	k.call("cyl", "gb.copper", Vector3(19.2, 3.44, -10.8), 0.24, 0.28, 12, false)

	# ---- 5. Dramatic Chiaroscuro Zone-Authentic Lighting (4 lamps within budget; iron lamp in Dairy!)
	Parts.hanging_lamp(z, Vector3(-3.5, 5.85, -27.5), 6.72, "gb.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3( 4.5, 5.85, -27.5), 6.72, "gb.glow.fire", "palace")
	Parts.hanging_lamp(z, Vector3(18.0, 5.55, -26.5), 6.36, "gb.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(26.5, 5.45, -12.1), 6.26, "gb.glow.fire", "iron")
	z.call("lamp", Vector3(-3.5, 5.70, -27.5), Color(1.00, 0.70, 0.30), 4.8, 16.5, true)
	z.call("lamp", Vector3( 4.5, 5.70, -27.5), Color(1.00, 0.70, 0.30), 4.4, 16.5, false)
	# Warm fiery orange hearth-spill directly from inside the open Dairy brick firebox beneath the hanging copper cauldron!
	z.call("lamp", Vector3(18.0, 3.35, -31.2), Color(1.00, 0.48, 0.14), 6.0, 17.5, true)
	z.call("lamp", Vector3(26.5, 5.30, -12.1), Color(1.00, 0.70, 0.30), 5.0, 16.5, true)

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "ephemeris_ledger", Vector3(0.0, 3.8, -24.8), "Read the 400-Year Sound-Grid Ephemeris Ledger", func() -> void:
		host.call("action_read_ephemeris_ledger")
	)
	z.call("u", "honey_dairy", Vector3(18.0, 3.8, -31.4), "Inspect the Honey-Milk Dairy & Cauldron", func() -> void:
		host.call("note", "honey_dairy")
	)
	z.call("u", "dairy_chest", Vector3(14.3, 3.3, -25.4), "Open the Honey-Milk Dairy Larder", func() -> void:
		host.call("open_chest", "dairy_alms_chest")
	, "loot")
	z.call("u", "guest_cells", Vector3(28.0, 3.4, -12.1), "Inspect the Oidong Archivist's Field Desk", func() -> void:
		host.call("note", "guest_cells")
	)
