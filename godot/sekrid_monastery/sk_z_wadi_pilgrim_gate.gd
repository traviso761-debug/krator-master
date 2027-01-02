extends RefCounted
## ZONE I: wadi_pilgrim_gate — LOWER LAKE APPROACH, UNARMED PRECINCT THRESHOLD,
## ASKARI DISPATCH POST (OUTSIDE PRECINCT), WADI CHORTEN & BADGIR MONSOON HOSPICE (y = 0.0 m)!
## Houses:
##   - Shimmering Lower Lake Qiblai vista, lush tropical Af banyan trees, distant Strongbow Scarp
##     & East Volcano Head-House horizon silhouette (with live Return-Flash Glint for Cross-Zone Link #1!)
##   - Sekriḍ Ḍrāi Wadi Memorial Chorten (qb_chorten) + Cataract Pilgrims' Filtered Water-Jar
##   - Askari Garrison Dispatch Post (strictly OUTSIDE the basalt unarmed boundary stone!)
##   - Monumental Crimson-and-White Pishtaq Gate + 12-riser Processional Stair (0.0 -> +1.8 m)
##   - Shaded Badgir Wind-Catcher Rest Hospice + Dry Wadi Crypt Postern exit!

const Parts := preload("res://sekrid_monastery/sk_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Continuous Ground Courtyard & Flanking Apron Slabs at y = 0.00 m (split cleanly at x = 0.0!)
	k.call("bx", "sk.trav", Vector3(-12.0, -0.25, 39.0), Vector3(24.0, 0.50, 14.0), true)
	k.call("bx", "sk.trav", Vector3( 12.0, -0.25, 39.0), Vector3(24.0, 0.50, 14.0), true)
	k.call("bx", "sk.trav", Vector3( -6.0, -0.25, 25.0), Vector3(12.0, 0.50, 14.0), true)
	k.call("bx", "sk.trav", Vector3(  6.0, -0.25, 25.0), Vector3(12.0, 0.50, 14.0), true)
	k.call("bx", "sk.sand", Vector3(-20.0, -0.25, 25.0), Vector3(16.0, 0.50, 14.0), true)
	k.call("bx", "sk.sand", Vector3( 20.0, -0.25, 25.0), Vector3(16.0, 0.50, 14.0), true)

	# Continuous bedrock foundation poché beneath Zone I (y = -5.60 .. -0.52 m, seamless in Shot 19!)
	k.call("bx", "sk.poche", Vector3(-12.0, -3.06, 32.0), Vector3(24.0, 5.08, 28.0), false)
	k.call("bx", "sk.poche", Vector3( 12.0, -3.06, 32.0), Vector3(24.0, 5.08, 28.0), false)
	k.call("bx", "sk.poche", Vector3( -0.06, -3.06, 32.0), Vector3( 0.14, 5.08, 28.4), false)

	# Processional red-sandstone carpet strip leading straight from Lake Quay up to the Crimson Pishtaq!
	k.call("bx", "sk.crimson", Vector3(0.0, 0.014, 38.0), Vector3(5.2, 0.028, 13.6), false)
	k.call("bx", "sk.saffron", Vector3(-2.72, 0.018, 38.0), Vector3(0.24, 0.036, 13.6), false)
	k.call("bx", "sk.saffron", Vector3( 2.72, 0.018, 38.0), Vector3(0.24, 0.036, 13.6), false)

	# ---- 2. Lower Retaining Terrace Walls (y = -0.04..1.78 m -> embedded cleanly below y=0.0 & y=1.80!)
	k.call("bx", "sk.oxblood", Vector3( -7.45, 0.87, 18.0), Vector3(8.70, 1.82, 0.80), true)
	k.call("bx", "sk.oxblood", Vector3(  7.45, 0.87, 18.0), Vector3(8.70, 1.82, 0.80), true)
	# Elevated +1.80 m top stair landing apron inside wadi_pishtaq_stair (z = 18.0 .. 22.0)
	k.call("bx", "sk.trav",    Vector3( -6.0, 0.90, 20.0), Vector3(12.0, 1.80, 4.0), true)
	k.call("bx", "sk.trav",    Vector3(  6.0, 0.90, 20.0), Vector3(12.0, 1.80, 4.0), true)
	k.call("bx", "sk.poche",   Vector3( -0.06, 0.88, 20.0), Vector3( 0.14, 1.74, 3.80), false)
	# Broad 12-riser Crimson-Flanked Processional Stair (0.00 -> +1.80 m, 15.0 cm risers, 30.0 cm treads!)
	k.call("stair_flight", "sk.sand", Vector3(0.0, 0.00, 25.60), Vector3(0.0, 1.80, 22.00), 6.4, 12)
	# Stepped oxblood & saffron stair cheek-walls
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sk.oxblood", Vector3(sx * 3.55, 0.95, 23.80), Vector3(0.70, 1.90, 4.20), true)
		k.call("bx", "sk.saffron", Vector3(sx * 3.55, 1.95, 23.80), Vector3(0.78, 0.12, 4.28), false)
		k.call("bx", "sk.crimson", Vector3(sx * 3.55, 2.32, 22.10), Vector3(0.86, 0.62, 0.86), false)
		k.call("bx", "sk.gilt",    Vector3(sx * 3.55, 2.68, 22.10), Vector3(0.56, 0.14, 0.56), false)

	# ---- 3. MONUMENTAL CRIMSON-AND-WHITE WADI PISHTAQ GATE (z = +31.6 m) & UNARMED BOUNDARY STELES!
	for sx: float in [-1.0, 1.0]:
		# Grounded battered basalt/oxblood plinth + moulded sandstone base + crimson pishtaq pylon with recessed niches!
		k.call("bx", "sk.basalt",  Vector3(sx * 5.80, 0.28, 31.6), Vector3(3.76, 0.60, 1.92), true)
		k.call("bx", "sk.oxblood", Vector3(sx * 5.80, 1.28, 31.6), Vector3(3.52, 1.76, 1.72), true)
		k.call("bx", "sk.saffron", Vector3(sx * 5.80, 2.20, 31.6), Vector3(3.64, 0.12, 1.82), false)
		k.call("bx", "sk.crimson", Vector3(sx * 5.80, 4.46, 31.6), Vector3(3.16, 4.40, 1.52), true)
		# Sculpted pointed-arch blind devotional niches with teal kashi spandrels, gilded solar-lotus relief & terracotta urn (fixes blank squares in Shot 01!)
		k.call("bx", "sk.oxblood", Vector3(sx * 7.28, 4.46, 31.6), Vector3(0.36, 4.42, 1.66), false)
		k.call("bx", "sk.oxblood", Vector3(sx * 4.32, 4.46, 31.6), Vector3(0.36, 4.42, 1.66), false)
		k.call("bx", "sk.sand",    Vector3(sx * 5.80, 4.35, 32.39), Vector3(2.26, 2.28, 0.08), false)
		k.call("bx", "sk.teal.d",  Vector3(sx * 5.80, 4.35, 32.42), Vector3(1.94, 1.96, 0.08), false)
		k.call("bx", "sk.oxblood", Vector3(sx * 5.80, 4.18, 32.45), Vector3(1.36, 1.56, 0.08), false)
		k.call("bx", "sk.sand",    Vector3(sx * 5.80, 5.00, 32.47), Vector3(1.14, 0.24, 0.08), false)
		k.call("bx", "sk.sand",    Vector3(sx * 5.80, 5.20, 32.47), Vector3(0.68, 0.20, 0.08), false)
		k.call("cyl","sk.gilt",    Vector3(sx * 5.80, 4.42, 32.50), 0.34, 0.06, 12, false)
		k.call("bx", "sk.saffron", Vector3(sx * 5.80, 3.38, 32.48), Vector3(1.48, 0.12, 0.26), false)
		k.call("cyl","sk.bronze.c",Vector3(sx * 5.80, 3.60, 32.54), 0.16, 0.32, 10, false)
		k.call("bx", "sk.teal",    Vector3(sx * 5.80, 5.90, 32.39), Vector3(2.36, 0.66, 0.10), false)
		k.call("bx", "sk.gilt",    Vector3(sx * 5.80, 5.56, 32.42), Vector3(2.44, 0.08, 0.10), false)
		k.call("bx", "sk.saffron", Vector3(sx * 5.80, 6.72, 31.6), Vector3(3.38, 0.22, 1.76), false)
		k.call("bx", "sk.eave.red",Vector3(sx * 5.80, 7.18, 31.6), Vector3(4.24, 0.40, 2.74), false)
		k.call("bx", "sk.saffron", Vector3(sx * 5.80, 7.42, 31.6), Vector3(4.32, 0.09, 2.82), false)
		# Projecting monsoon bronze rain-spouts on the outer gate flanks
		k.call("bx", "sk.bronze.c", Vector3(sx * 7.85, 6.92, 31.6), Vector3(0.92, 0.12, 0.18), false)
	# Spanning Pishtaq lintel, stepped cut-stone pointed iwan archivolts, carved teak brackets & gilded Sun-Eye crest!
	k.call("bx", "sk.crimson",  Vector3(-2.10, 6.00, 31.6), Vector3(4.20, 1.48, 1.42), false)
	k.call("bx", "sk.crimson",  Vector3( 2.10, 6.00, 31.6), Vector3(4.20, 1.48, 1.42), false)
	k.call("bx", "sk.poche",    Vector3(-0.06, 6.00, 31.6), Vector3(0.14, 1.38, 1.24), false)
	# Sculpted 4-tier stepped cut-stone pointed iwan arch haunches framing the 8.2 m gate throat (clears y >= 4.4 m!)
	for sx_h: float in [-1.0, 1.0]:
		k.call("bx", "sk.sand",    Vector3(sx_h * 4.02, 4.30, 31.6), Vector3(0.56, 1.26, 1.62), false)
		k.call("bx", "sk.sand",    Vector3(sx_h * 3.58, 4.82, 31.6), Vector3(0.76, 0.72, 1.60), false)
		k.call("bx", "sk.sand",    Vector3(sx_h * 2.95, 5.14, 31.6), Vector3(0.84, 0.40, 1.56), false)
		k.call("bx", "sk.saffron", Vector3(sx_h * 2.24, 5.30, 31.6), Vector3(0.94, 0.18, 1.58), false)
		k.call("bx", "sk.gilt",    Vector3(sx_h * 3.92, 3.68, 31.6), Vector3(0.68, 0.12, 1.72), false)
	k.call("bx", "sk.saffron",  Vector3( 0.00, 5.38, 31.6), Vector3(4.10, 0.16, 1.58), false)
	k.call("bx", "sk.teal",     Vector3( 0.00, 6.04, 32.35), Vector3(7.60, 0.56, 0.09), false)
	k.call("bx", "sk.gilt",     Vector3( 0.00, 5.72, 32.39), Vector3(7.72, 0.08, 0.09), false)
	k.call("bx", "sk.gilt",     Vector3( 0.00, 6.36, 32.39), Vector3(7.72, 0.08, 0.09), false)
	# Chased Gilded 8-Rayed Flashing-Eye Solar Medallion crowning the south face of the Pishtaq!
	var med := MeshInstance3D.new()
	var mcm := CylinderMesh.new(); mcm.top_radius = 0.62; mcm.bottom_radius = 0.62; mcm.height = 0.10; mcm.radial_segments = 20
	med.mesh = mcm; med.material_override = mats_ref.call("mat", "sk.gilt") as Material
	med.position = Vector3(0.0, 6.04, 32.44); med.rotation = Vector3(PI * 0.5, 0.0, 0.0); med.layers = lmask
	z.add_child(med)
	var med_eye := MeshInstance3D.new()
	var mem := CylinderMesh.new(); mem.top_radius = 0.28; mem.bottom_radius = 0.28; mem.height = 0.12; mem.radial_segments = 16
	med_eye.mesh = mem; med_eye.material_override = mats_ref.call("mat", "sk.crimson") as Material
	med_eye.position = Vector3(0.0, 6.04, 32.48); med_eye.rotation = Vector3(PI * 0.5, 0.0, 0.0); med_eye.layers = lmask
	z.add_child(med_eye)
	for ri_m in 8:
		var ra := float(ri_m) * TAU / 8.0
		var ray := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(0.11, 0.42, 0.06)
		ray.mesh = rbm; ray.material_override = mats_ref.call("mat", "sk.gilt") as Material
		ray.position = Vector3(sin(ra) * 0.72, 6.04 + cos(ra) * 0.72, 32.43)
		ray.rotation = Vector3(0.0, 0.0, -ra); ray.layers = lmask
		z.add_child(ray)
	k.call("bx", "sk.saffron",  Vector3( 0.00, 6.80, 31.6), Vector3(9.40, 0.22, 1.82), false)
	# Carved dark monsoon-teak eave bracket corbels & rafter tails supporting deep upturned eaves!
	for br_x: float in [-7.2, -5.8, -4.4, -3.0, -1.5, 0.0, 1.5, 3.0, 4.4, 5.8, 7.2]:
		k.call("bx", "sk.teak",  Vector3(br_x, 6.94, 32.68), Vector3(0.18, 0.26, 0.88), false)
		k.call("bx", "sk.teak",  Vector3(br_x, 6.94, 30.52), Vector3(0.18, 0.26, 0.88), false)
		k.call("bx", "sk.cedar", Vector3(br_x, 6.72, 32.48), Vector3(0.16, 0.22, 0.46), false)
	k.call("bx", "sk.eave.red", Vector3(-3.80, 7.30, 31.6), Vector3(7.60, 0.42, 3.04), false)
	k.call("bx", "sk.eave.red", Vector3( 3.80, 7.30, 31.6), Vector3(7.60, 0.42, 3.04), false)
	k.call("bx", "sk.saffron",  Vector3(-3.80, 7.54, 31.6), Vector3(7.60, 0.09, 3.12), false)
	k.call("bx", "sk.saffron",  Vector3( 3.80, 7.54, 31.6), Vector3(7.60, 0.09, 3.12), false)
	# Sculpted Tibetan-Qiblai stepped lotus finials crowning the Pishtaq parapet crest!
	for mi in 5:
		var mx := (float(mi) - 2.0) * 1.95
		var is_c := (mi == 2)
		k.call("bx",  "sk.oxblood", Vector3(mx, 7.76, 31.6), Vector3(1.06 if is_c else 0.88, 0.38, 0.72), false)
		k.call("bx",  "sk.saffron", Vector3(mx, 8.00, 31.6), Vector3(0.84 if is_c else 0.66, 0.14, 0.56), false)
		var fin_p: Array[Vector2] = [Vector2(0.24, 0.00), Vector2(0.30, 0.14), Vector2(0.18, 0.34), Vector2(0.03, 0.68 if is_c else 0.48)]
		k.call("lathe_at", "sk.gilt", Vector2(mx, 31.6), fin_p, 10, 8.06)
	# Prominent Carved Basalt UNARMED PRECINCT BOUNDARY STELES at (±4.60, 29.4) + Bronze Weapon-Rest Rails!
	for sx_s: float in [-1.0, 1.0]:
		var bp := Vector3(sx_s * 4.60, 0.0, 29.4)
		k.call("bx", "sk.basalt.d", bp + Vector3(0.0, 0.22, 0.0), Vector3(1.36, 0.44, 0.72), true)
		k.call("bx", "sk.basalt",   bp + Vector3(0.0, 1.06, 0.0), Vector3(0.96, 1.32, 0.44), true)
		k.call("bx", "sk.saffron",  bp + Vector3(0.0, 1.78, 0.0), Vector3(1.06, 0.12, 0.52), false)
		k.call("bx", "sk.gilt",     bp + Vector3(0.0, 1.24, 0.24), Vector3(0.54, 0.24, 0.05), false)
		k.call("bx", "sk.bronze.c", bp + Vector3(sx_s * 0.96, 0.72, 0.0), Vector3(0.72, 0.07, 0.07), false)
		k.call("cyl","sk.bronze.d", bp + Vector3(sx_s * 1.28, 0.42, 0.0), 0.05, 0.84, 8, false)
	# Matching Basalt Unarmed Precinct Boundary Stele right outside Askari Post east threshold (clearly visible in Shot 02!)
	var as_p := Vector3(-10.2, 0.0, 27.0)
	k.call("bx", "sk.basalt.d", as_p + Vector3(0.0, 0.20, 0.0), Vector3(0.76, 0.40, 1.24), true)
	k.call("bx", "sk.basalt",   as_p + Vector3(0.0, 1.04, 0.0), Vector3(0.46, 1.32, 0.88), true)
	k.call("bx", "sk.saffron",  as_p + Vector3(0.0, 1.76, 0.0), Vector3(0.54, 0.12, 0.98), false)
	k.call("bx", "sk.gilt",     as_p + Vector3(-0.25, 1.22, 0.0), Vector3(0.05, 0.24, 0.52), false)

	# ---- 4. FULL-HEIGHT CRIMSON-AND-SAFFRON CORNER PILASTER QUOINS SEALING ALL 8 ASKARI & HOSPICE WALL JOINTS!
	for qx: float in [-28.0, -12.0, 12.0, 28.0]:
		for qz: float in [18.0, 32.0]:
			k.call("bx", "sk.oxblood", Vector3(qx, 0.60, qz), Vector3(0.94, 1.24, 0.94), true)
			k.call("bx", "sk.saffron", Vector3(qx, 1.24, qz), Vector3(1.00, 0.10, 1.00), false)
			k.call("bx", "sk.crimson", Vector3(qx, 2.98, qz), Vector3(0.88, 3.44, 0.88), true)
			k.call("bx", "sk.saffron", Vector3(qx, 4.62, qz), Vector3(0.98, 0.12, 0.98), false)

	# ---- 4B. WEST WING: ASKARI GARRISON DISPATCH POST (X[-28..-12], Z[18..32], y=0..4.6 m — OUTSIDE PRECINCT!)
	k.call("wall", "sk.lime", Vector3(-28.0, 0.0, 18.0), Vector3(-28.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 7.0, "w": 3.0, "y": 1.2, "h": 2.2, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3(-28.0, 0.0, 18.0), Vector3(-12.0, 0.0, 18.0), 4.6, 0.72, [])
	k.call("wall", "sk.lime", Vector3(-28.0, 0.0, 32.0), Vector3(-12.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 10.0, "w": 3.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3(-12.0, 0.0, 18.0), Vector3(-12.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 9.0, "w": 3.0, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Deep shaded monsoon timber ceiling with genuine 3-tier carved corbelled beams, wall-plates & ceiling joists!
	k.call("bx", "sk.teak",     Vector3(-20.0, 4.72, 25.0), Vector3(16.6, 0.24, 14.6), true)
	k.call("bx", "sk.eave.red", Vector3(-20.0, 4.98, 25.0), Vector3(18.2, 0.28, 16.2), false)
	k.call("bx", "sk.teak",     Vector3(-20.0, 4.50, 18.46), Vector3(15.2, 0.22, 0.24), false)
	k.call("bx", "sk.teak",     Vector3(-20.0, 4.50, 31.54), Vector3(15.2, 0.22, 0.24), false)
	for rx_a: float in [-24.5, -20.0, -15.5]:
		Parts.corbelled_beam(k, Vector3(rx_a, 4.42, 25.0), 13.1, false, "sk.cedar", "sk.teak")
	for jz_a: float in [20.5, 23.0, 25.5, 28.0, 30.2]:
		k.call("bx", "sk.teak", Vector3(-20.0, 4.56, jz_a), Vector3(15.2, 0.14, 0.16), false)
	# Continuous wrapped Oxblood Dado + Saffron Cap Rail around ALL 4 walls of Askari Post (y=1.13..1.21 clears 1.11 window sill!)
	k.call("bx", "sk.oxblood", Vector3(-20.0, 0.57, 18.44), Vector3(15.4, 1.14, 0.16), false)
	k.call("bx", "sk.saffron", Vector3(-20.0, 1.17, 18.47), Vector3(15.4, 0.08, 0.18), false)
	k.call("bx", "sk.oxblood", Vector3(-27.60, 0.57, 25.0), Vector3(0.16, 1.14, 13.4), false)
	k.call("bx", "sk.saffron", Vector3(-27.57, 1.17, 25.0), Vector3(0.18, 0.08, 13.4), false)
	k.call("bx", "sk.oxblood", Vector3(-12.40, 0.57, 21.75), Vector3(0.16, 1.14, 6.9), false)
	k.call("bx", "sk.saffron", Vector3(-12.43, 1.17, 21.75), Vector3(0.18, 0.08, 6.9), false)
	k.call("bx", "sk.oxblood", Vector3(-23.8, 0.57, 31.60), Vector3( 7.6, 1.14, 0.16), false)
	k.call("bx", "sk.saffron", Vector3(-23.8, 1.17, 31.57), Vector3( 7.6, 0.08, 0.18), false)
	# Woven garrison runner & warm grounded tripod brazier breaking up the stone floor!
	k.call("bx", "sk.rug", Vector3(-20.0, 0.014, 25.8), Vector3(3.6, 0.022, 6.8), false)
	Parts.bronze_tripod_brazier(k, z, Vector3(-15.6, 0.0, 20.6), lmask)
	# Richly Layered Carved Relief Sekriḍ Wadi & Lake Qiblai Tactical Border Map (organic lake contour, ridge contours, brass compass dial & patrol routes — ZERO English!)
	k.call("bx", "sk.teak",    Vector3(-20.0, 2.55, 18.44), Vector3(4.9, 2.02, 0.14), false)
	k.call("bx", "sk.brass",   Vector3(-20.0, 2.55, 18.49), Vector3(4.56, 1.72, 0.06), false)
	k.call("bx", "sk.parch",   Vector3(-20.0, 2.55, 18.54), Vector3(4.36, 1.56, 0.04), false)
	# Layered stepping coastline & curving turquoise Lower Lake Qiblai basin
	k.call("bx", "sk.sand",    Vector3(-20.1, 2.26, 18.57), Vector3(2.85, 0.72, 0.03), false)
	k.call("bx", "sk.lake",    Vector3(-20.3, 2.18, 18.59), Vector3(2.35, 0.52, 0.03), false)
	k.call("bx", "sk.lake",    Vector3(-19.5, 2.38, 18.59), Vector3(1.12, 0.36, 0.03), false)
	k.call("bx", "sk.teal",    Vector3(-20.8, 2.08, 18.60), Vector3(0.90, 0.24, 0.03), false)
	# Stepped jungle headlands & serrated basalt Strongbow / Volcano relief ridges
	k.call("bx", "sk.hill",    Vector3(-21.4, 2.84, 18.58), Vector3(1.36, 0.44, 0.03), false)
	k.call("bx", "sk.hill",    Vector3(-20.4, 2.96, 18.58), Vector3(1.08, 0.32, 0.03), false)
	k.call("bx", "sk.crag",    Vector3(-18.7, 2.74, 18.59), Vector3(0.96, 0.62, 0.04), false)
	k.call("bx", "sk.basalt.d",Vector3(-18.6, 2.88, 18.61), Vector3(0.46, 0.36, 0.04), false)
	k.call("bx", "sk.crag",    Vector3(-21.6, 2.94, 18.60), Vector3(0.56, 0.28, 0.04), false)
	# Brass route lines, compass rosette medallion & glowing watch-tower pins!
	k.call("bx", "sk.brass",   Vector3(-19.6, 2.66, 18.62), Vector3(1.68, 0.035, 0.03), false)
	k.call("bx", "sk.brass",   Vector3(-20.8, 2.52, 18.62), Vector3(0.035, 0.68, 0.03), false)
	k.call("cyl","sk.gilt",    Vector3(-21.65, 2.12, 18.61), 0.16, 0.04, 12, false)
	for mp_v: Vector3 in [Vector3(-18.6, 2.92, 18.64), Vector3(-18.9, 2.48, 18.64), Vector3(-20.9, 2.78, 18.64)]:
		k.call("bx", "sk.crimson", mp_v, Vector3(0.10, 0.10, 0.05), false)
	k.call("bx", "sk.gilt",    Vector3(-20.3, 2.64, 18.64), Vector3(0.13, 0.13, 0.06), false)
	k.call("bx", "sk.saffron", Vector3(-20.0, 3.60, 18.48), Vector3(5.1, 0.10, 0.18), false)
	# Brass-trimmed Askari Courier Patrol Tally-Board balancing the north-right garrison wall (Shot 02!)
	k.call("bx", "sk.teak",    Vector3(-15.2, 2.38, 18.45), Vector3(1.80, 1.38, 0.12), false)
	k.call("bx", "sk.oak",     Vector3(-15.2, 2.38, 18.53), Vector3(1.52, 1.12, 0.04), false)
	for tb_r in 3:
		k.call("bx", "sk.brass", Vector3(-15.2, 2.72 - float(tb_r) * 0.34, 18.57), Vector3(1.36, 0.05, 0.04), false)
		for tb_c in 4:
			k.call("cyl", "sk.crimson" if (tb_r + tb_c) % 2 == 0 else "sk.gilt",
				Vector3(-15.65 + float(tb_c) * 0.30, 2.60 - float(tb_r) * 0.34, 18.58), 0.032, 0.14, 8, false)
	# Genuine legged garrison bench, carved wooden Askari Spear & Lance Rack (strictly OUTSIDE precinct!) & saddle-horse!
	Parts.legged_bench(k, Vector3(-25.6, 0.0, 26.8), 3.4, true)
	# Askari Garrison Spear & Lance Rack against west wall (strictly outside the unarmed monastery precinct!)
	k.call("bx", "sk.teak",  Vector3(-27.15, 0.18, 21.5), Vector3(0.54, 0.36, 2.60), true)
	k.call("bx", "sk.cedar", Vector3(-27.15, 1.48, 21.5), Vector3(0.24, 0.10, 2.52), false)
	for si in 4:
		var sz_l := 20.5 + float(si) * 0.66
		k.call("cyl", "sk.teak",     Vector3(-27.10, 1.24, sz_l), 0.028, 2.24, 8, false)
		k.call("cyl", "sk.bronze.c", Vector3(-27.10, 2.48, sz_l), 0.042, 0.32, 6, false)
		k.call("cyl", "sk.crimson",  Vector3(-27.10, 2.24, sz_l), 0.048, 0.12, 8, false)
	# Potted monsoon palms & glowing cast-bronze approach braziers flanking the pilgrims' runner before the pishtaq!
	for ux: float in [-3.8, 3.8]:
		Parts.palm_urn(k, z, Vector3(ux, 0.0, 33.5), lmask)
	for bx_f: float in [-5.3, 5.3]:
		Parts.bronze_tripod_brazier(k, z, Vector3(bx_f, 0.0, 34.4), lmask)
	# Wooden Cavalry Saddle-Horse with crimson-trimmed saddle, courier satchels & supply crate
	k.call("bx",  "sk.cedar",   Vector3(-26.4, 0.86, 29.5), Vector3(0.54, 0.24, 1.12), true)
	k.call("bx",  "sk.teak",    Vector3(-26.4, 0.44, 29.1), Vector3(0.46, 0.82, 0.10), false)
	k.call("bx",  "sk.teak",    Vector3(-26.4, 0.44, 29.9), Vector3(0.46, 0.82, 0.10), false)
	k.call("bx",  "sk.oxblood", Vector3(-26.4, 1.02, 29.5), Vector3(0.62, 0.14, 0.86), false)
	k.call("bx",  "sk.brass",   Vector3(-26.4, 0.78, 29.5), Vector3(0.68, 0.08, 0.32), false)
	k.call("bx",  "sk.oak",     Vector3(-24.2, 0.28, 30.6), Vector3(0.92, 0.56, 0.64), true)
	k.call("cyl", "sk.terra",   Vector3(-24.2, 0.74, 30.6), 0.15, 0.34, 10, false)
	k.call("bx",  "sk.cedar",   Vector3(-22.8, 0.18, 30.7), Vector3(0.56, 0.36, 0.44), true)
	# Askari Garrison Dispatch Lectern + Carved Teak Stools, Supply Crates, Water Amphorae & Courier Gear (fixes bare floor in Shot 02!)
	Parts.writing_desk(k, Vector3(-20.0, 0.0, 22.4), 2.4)
	for st_ax: float in [-20.5, -19.5]:
		k.call("cyl", "sk.teak", Vector3(st_ax, 0.24, 23.35), 0.14, 0.48, 8, true)
		k.call("cyl", "sk.oak",  Vector3(st_ax, 0.50, 23.35), 0.22, 0.06, 10, false)
	k.call("cyl", "sk.brass",   Vector3(-19.1, 0.92, 22.2), 0.055, 0.24, 8, false)
	k.call("cyl", "sk.terra",   Vector3(-21.1, 0.96, 22.1), 0.09, 0.20, 10, false)
	# Stacked garrison ration crates, water amphorae & woven courier packs framing the right-hand floor of Shot 02!
	k.call("bx",  "sk.cedar",   Vector3(-15.4, 0.30, 23.6), Vector3(1.06, 0.60, 0.76), true)
	k.call("bx",  "sk.oak",     Vector3(-15.6, 0.78, 23.5), Vector3(0.72, 0.36, 0.54), false)
	k.call("cyl", "sk.terra",   Vector3(-14.3, 0.36, 22.7), 0.22, 0.72, 10, true)
	k.call("cyl", "sk.terra",   Vector3(-14.6, 0.28, 21.9), 0.17, 0.56, 10, true)
	k.call("cyl", "sk.reed",    Vector3(-16.5, 0.24, 23.9), 0.24, 0.48, 10, true)
	k.call("bx",  "sk.oxblood", Vector3(-16.6, 0.22, 22.5), Vector3(0.58, 0.44, 0.38), true) # Waxed courier saddlebag
	Parts.archival_chest(k, Vector3(-25.0, 0.0, 21.5), "sk.teak", "sk.brass")
	k.call("bx", "sk.teak", Vector3(-15.5, 0.88, 29.6), Vector3(4.2, 0.12, 0.12), true)
	for tx: float in [-17.4, -13.6]:
		k.call("cyl", "sk.teak", Vector3(tx, 0.48, 29.6), 0.09, 0.96, 8, true)

	# ---- 5. EAST WING: BADGIR WIND-CATCHER MONSOON REST HOSPICE (X[12..28], Z[18..32], y=0..4.6 m!)
	k.call("wall", "sk.lime", Vector3( 28.0, 0.0, 18.0), Vector3( 28.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 7.0, "w": 3.0, "y": 1.2, "h": 2.2, "orders": 1, "head": "point"},
	])
	# North wall owns the 2.4 m Dry Wadi Crypt Escape Postern doorway at x = +22.0!
	k.call("wall", "sk.lime", Vector3( 12.0, 0.0, 18.0), Vector3( 28.0, 0.0, 18.0), 4.6, 0.72, [
		{"u": 10.0, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("wall", "sk.lime", Vector3( 12.0, 0.0, 32.0), Vector3( 28.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 6.0, "w": 3.4, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "sk.lime", Vector3( 12.0, 0.0, 18.0), Vector3( 12.0, 0.0, 32.0), 4.6, 0.60, [
		{"u": 9.0, "w": 3.0, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("bx", "sk.teak",     Vector3( 20.0, 4.72, 25.0), Vector3(16.6, 0.24, 14.6), true)
	k.call("bx", "sk.eave.red", Vector3( 20.0, 4.98, 25.0), Vector3(18.2, 0.28, 16.2), false)
	for rx_h: float in [15.5, 20.0, 24.5]:
		Parts.corbelled_beam(k, Vector3(rx_h, 4.42, 25.0), 13.1, false, "sk.cedar", "sk.teak")
	k.call("bx", "sk.oxblood", Vector3(27.60, 0.57, 25.0), Vector3(0.16, 1.14, 13.4), false)
	k.call("bx", "sk.saffron", Vector3(27.57, 1.17, 25.0), Vector3(0.18, 0.08, 13.4), false)
	# Passive Badgir Wind-Catcher Tower rising from Hospice roof (+5.12 .. +9.8 m!)
	Parts.badgir_shaft(k, Vector3(24.5, 0.0, 27.5), 5.10, 9.80, 2.8)
	# Shaded pilgrim reed rest mats, water crock stand, pilgrim bench & hospice provision chest
	for rz: float in [21.5, 25.5, 29.2]:
		k.call("bx", "sk.reed", Vector3(25.4, 0.05, rz), Vector3(2.4, 0.10, 1.3), false)
	Parts.legged_bench(k, Vector3(14.8, 0.0, 25.0), 3.2, true)
	k.call("cyl", "sk.terra", Vector3(20.0, 0.36, 19.3), 0.26, 0.72, 12, true)
	Parts.archival_chest(k, Vector3(16.2, 0.0, 21.2), "sk.teak", "sk.brass")

	# ---- 6. FORECOURT PERIMETER BALUSTRADE, SEKRIḌ ḌRĀI WADI CHORTEN, PILGRIM BENCHES & TROPICAL AF TREES!
	# Low southern lake-bluff parapet (leaves open gateway + panoramic Lower Lake Qiblai vista!)
	k.call("bx", "sk.oxblood", Vector3(-13.5, 0.56, 46.0), Vector3(21.0, 1.12, 0.65), true)
	k.call("bx", "sk.oxblood", Vector3( 13.5, 0.56, 46.0), Vector3(21.0, 1.12, 0.65), true)
	k.call("bx", "sk.saffron", Vector3(-13.5, 1.16, 46.0), Vector3(21.2, 0.10, 0.78), false)
	k.call("bx", "sk.saffron", Vector3( 13.5, 1.16, 46.0), Vector3(21.2, 0.10, 0.78), false)
	k.call("bx", "sk.oxblood", Vector3(-24.0, 0.56, 39.0), Vector3(0.65, 1.12, 14.0), true)
	k.call("bx", "sk.oxblood", Vector3( 24.0, 0.56, 39.0), Vector3(0.65, 1.12, 14.0), true)
	# Invisible solid boundary collar across the south quay opening (z = 46.4) so WalkAudit stays cleanly inside!
	k.call("bx", "sk.sand", Vector3(0.0, 0.42, 46.15), Vector3(6.2, 0.84, 0.36), true)
	# Carved sandstone approach bollards lining the crimson sandstone pilgrim runner!
	for bz_bol: float in [36.2, 40.4]:
		for bx_bol: float in [-3.15, 3.15]:
			k.call("bx", "sk.sand",    Vector3(bx_bol, 0.38, bz_bol), Vector3(0.38, 0.76, 0.38), true)
			k.call("bx", "sk.saffron", Vector3(bx_bol, 0.80, bz_bol), Vector3(0.44, 0.08, 0.44), false)
			k.call("cyl","sk.gilt",    Vector3(bx_bol, 0.90, bz_bol), 0.12, 0.12, 8, false)
	# Shaded stone pilgrim rest benches & terracotta water jars framing the forecourt!
	Parts.legged_bench(k, Vector3(-16.4, 0.0, 44.6), 3.2, false)
	Parts.legged_bench(k, Vector3( 16.4, 0.0, 44.6), 3.2, false)
	k.call("cyl", "sk.terra", Vector3(-15.2, 0.34, 38.2), 0.24, 0.68, 12, true)
	k.call("cyl", "sk.terra", Vector3(-15.8, 0.26, 37.6), 0.18, 0.52, 10, true)
	k.call("bx",  "sk.reed",  Vector3(-15.5, 0.16, 38.9), Vector3(0.58, 0.32, 0.42), true)
	# Monumental Sekriḍ Ḍrāi Wadi Memorial Chorten & Cataract Pilgrims' Filtered Water-Jar!
	Parts.wadi_chorten(k, Vector3(-12.5, 0.0, 38.5))
	# Lush tropical Af monsoon banyan trees framing the sunny forecourt!
	Parts.monsoon_tree(k, Vector3( 14.5, 0.0, 39.0), 1.15)
	Parts.monsoon_tree(k, Vector3(-19.5, 0.0, 42.0), 0.96)
	Parts.monsoon_tree(k, Vector3( 20.0, 0.0, 35.2), 0.92)
	Parts.monsoon_tree(k, Vector3( -7.8, 0.0, 43.2), 0.78)
	Parts.monsoon_tree(k, Vector3(  8.2, 0.0, 43.2), 0.80)

	# ---- 7. Warm Shaded Lanterns inside Askari Post & Badgir Hospice (2 lamps within 25-lamp budget!)
	Parts.hanging_lamp(z, Vector3(-19.5, 3.88, 22.8), 4.60, "sk.glow.candle", "tea")
	z.call("lamp", Vector3(-19.5, 3.70, 22.8), Color(1.00, 0.68, 0.28), 6.4, 14.5, true)
	Parts.hanging_lamp(z, Vector3( 20.0, 3.85, 25.0), 4.60, "sk.glow.candle", "tea")
	z.call("lamp", Vector3( 20.0, 3.68, 25.0), Color(1.00, 0.72, 0.34), 4.4, 15.0, false)

	# ---- 8. EXTERIOR TROPICAL LOWER LAKE QIBLAI SCENERY, STEPPED BASALT WADI CLIFFS, SCREE TALUS & JAGGED VOLCANO MASSIF!
	# Hidden automatically during orthographic section cuts via exterior_scenery metadata!
	var sc := Node3D.new()
	sc.name = "LowerLakeQiblaiScenery"
	z.add_child(sc)
	var add_ext := func(mkey: String, pos: Vector3, sz: Vector3, is_cyl := false, r := 1.0, h := 1.0, segs := 9, top_k := 0.28, rot := Vector3.ZERO) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		if is_cyl:
			var cm := CylinderMesh.new(); cm.top_radius = r * top_k; cm.bottom_radius = r; cm.height = h; cm.radial_segments = segs
			mi.mesh = cm
		else:
			var bm := BoxMesh.new(); bm.size = sz
			mi.mesh = bm
		mi.position = pos; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc.add_child(mi)
		return mi
	# Shimmering Lower Lake Qiblai stretching South (+Z) AND wrapping into a wide turquoise bay at true lake elevation (-4.22 m) strictly outside the monastery footprint!
	add_ext.call("sk.lake",     Vector3(   0.0, -4.38,  212.0), Vector3(760.0, 0.44, 340.0))
	add_ext.call("sk.lake",     Vector3( 192.0, -4.22, -135.0), Vector3(248.0, 0.40, 240.0))
	add_ext.call("sk.turf",     Vector3( -72.0, -4.12,  -12.0), Vector3(200.0, 0.40, 150.0))
	# Stratified Stepped Basalt Wadi Cliffs, Sunlit Sandstone Scree & Lush Monsoon Banyan Foliage framing West Askari window (Shots 01 & 02!)
	add_ext.call("sk.sand.d",   Vector3(-64.0, -1.2,  26.0), Vector3.ONE, true,  22.0,  9.0, 6, 0.14, Vector3(0.04, 0.3, -0.06)) # Sunlit sandstone scree slope visible in lower Askari window
	add_ext.call("sk.basalt.d", Vector3(-72.0,  1.2,  10.0), Vector3.ONE, true,  24.0, 16.0, 5, 0.08, Vector3(0.05, 0.5, -0.08))
	add_ext.call("sk.crag",     Vector3(-84.0,  7.4,  -2.0), Vector3.ONE, true,  28.0, 26.0, 5, 0.07, Vector3(-0.04, 0.9, 0.06))
	for bld_w: Array in [
		[Vector3(-46.0, -0.2, 23.0), 3.2, 2.4, "sk.sand.d"],
		[Vector3(-52.0,  0.4, 18.0), 4.4, 3.6, "sk.crag"],
		[Vector3(-42.0, -0.4, 29.0), 2.2, 1.8, "sk.basalt"],
		[Vector3(-47.5,  1.6, 26.5), 4.2, 3.8, "sk.leaf"], # Sunlit emerald monsoon foliage outside Askari window
		[Vector3(-53.0,  2.4, 21.0), 4.8, 4.4, "sk.leaf.d"],
	]:
		add_ext.call(str(bld_w[3]), bld_w[0] as Vector3, Vector3.ONE, true, float(bld_w[1]), float(bld_w[2]), 6, 0.24, Vector3(0.10, 0.5, -0.08))
	# Rugged Faceted NW Wadi Escarpment, Tilted Basalt Crag Spires, Ochre Scree Fans & Monsoon Cliff Scrub (Shot 01 — ZERO smooth cones or boxy ziggurats!)
	add_ext.call("sk.sand.d",   Vector3(-108.0,  2.4,  -94.0), Vector3.ONE, true,  48.0, 14.0, 6, 0.24, Vector3(0.06,  0.30, -0.05)) # Ochre talus scree apron
	add_ext.call("sk.basalt.d", Vector3(-130.0, 13.0, -118.0), Vector3.ONE, true,  44.0, 42.0, 5, 0.08, Vector3(0.10,  0.42, -0.14)) # Tall NW jagged basalt spire
	add_ext.call("sk.crag",     Vector3(-112.0, 11.2, -108.0), Vector3.ONE, true,  32.0, 32.0, 5, 0.12, Vector3(-0.08, 1.05,  0.12)) # Mid layered ridge tooth
	add_ext.call("sk.sand.d",   Vector3(-124.0,  7.6, -100.0), Vector3.ONE, true,  28.0, 19.0, 5, 0.16, Vector3(0.12,  0.75,  0.08)) # Sunlit sandstone rock outcrop
	add_ext.call("sk.crag",     Vector3( -92.0, 12.6, -132.0), Vector3.ONE, true,  38.0, 38.0, 5, 0.07, Vector3(-0.07, 0.22, -0.11)) # Inner canyon crag peak
	add_ext.call("sk.basalt.d", Vector3( -76.0,  8.8, -124.0), Vector3.ONE, true,  24.0, 26.0, 5, 0.10, Vector3(0.09,  1.30,  0.09)) # Shoulder basalt cliff tooth
	add_ext.call("sk.crag",     Vector3( -58.0,  9.4, -158.0), Vector3.ONE, true,  36.0, 32.0, 5, 0.09, Vector3(0.04,  0.80, -0.06)) # Far ridge crag
	add_ext.call("sk.leaf.d",   Vector3(-102.0,  7.8,  -88.0), Vector3.ONE, true,  12.0,  7.0, 7, 0.44)
	add_ext.call("sk.leaf",     Vector3( -84.0,  6.8,  -94.0), Vector3.ONE, true,  10.5,  6.2, 7, 0.42)
	add_ext.call("sk.leaf.d",   Vector3(-116.0, 11.4,  -98.0), Vector3.ONE, true,   9.5,  5.8, 7, 0.42)
	add_ext.call("sk.hill.far", Vector3(-118.0, 19.0, -255.0), Vector3.ONE, true, 124.0, 56.0, 5, 0.10)
	add_ext.call("sk.hill",     Vector3( -12.0, 10.5, -278.0), Vector3.ONE, true, 116.0, 44.0, 5, 0.09, Vector3(0.03, 0.4, -0.04))
	add_ext.call("sk.hill.far", Vector3( -38.0, 21.0, -345.0), Vector3.ONE, true, 146.0, 68.0, 5, 0.09)
	# Organic Stepped Basalt Crags, Boulders & Dense Jungle Canopy outside North & East Refectory/Workshop Windows (Shots 12 & 13 — ZERO flat rectangular box!)
	add_ext.call("sk.basalt.d", Vector3(  18.0,  4.2,  -92.0), Vector3.ONE, true,  32.0, 22.0, 5, 0.12, Vector3(0.04, 0.5, -0.06))
	add_ext.call("sk.crag",     Vector3(  -4.0,  6.8, -104.0), Vector3.ONE, true,  36.0, 28.0, 5, 0.08, Vector3(-0.05, 0.9, 0.04))
	add_ext.call("sk.leaf.d",   Vector3(  14.0,  7.4,  -78.0), Vector3.ONE, true,  18.0,  9.5, 8, 0.42)
	add_ext.call("sk.leaf",     Vector3(  29.0,  6.8,  -74.0), Vector3.ONE, true,  16.0,  8.8, 8, 0.38)
	add_ext.call("sk.leaf.d",   Vector3(   0.0,  6.6,  -80.0), Vector3.ONE, true,  18.0,  9.0, 8, 0.44)
	# Stepped East Shore Crags & Monsoon Trees visible through Workshop & Refectory East Windows (Shots 12 & 13!)
	add_ext.call("sk.crag",     Vector3(  68.0,  3.2,  -36.0), Vector3.ONE, true,  18.0, 14.0, 5, 0.12, Vector3(0.06, 0.3, -0.05))
	add_ext.call("sk.basalt.d", Vector3(  58.0,  0.8,  -28.0), Vector3.ONE, true,  11.0,  8.0, 5, 0.16, Vector3(-0.05, 1.0, 0.04))
	add_ext.call("sk.leaf",     Vector3(  54.0,  4.2,  -22.0), Vector3.ONE, true,   7.5,  6.5, 7, 0.40)
	add_ext.call("sk.leaf.d",   Vector3(  62.0,  4.8,  -32.0), Vector3.ONE, true,   9.0,  7.2, 7, 0.38)
	# Distant Misty Strongbow Scarp & Great Cataract white plume (20 km SE across Lower Lake Qiblai)
	add_ext.call("sk.hill.far", Vector3( 235.0, 26.6,  182.0), Vector3.ONE, true, 126.0, 76.0, 5, 0.09)
	add_ext.call("sk.crag",     Vector3( 195.0, 18.0,  165.0), Vector3.ONE, true,  64.0, 52.0, 5, 0.09)
	add_ext.call("sk.lime",     Vector3( 176.0, 22.0,  160.0), Vector3( 10.0, 56.0,  10.0))
	# DRAMATIC MULTI-RIDGED STRATOVOLCANO MASSIF (sflasheye01) rising out of Lower Lake Qiblai (Shot 15 — ZERO boxy shelves!)
	add_ext.call("sk.basalt.d", Vector3( 122.0,  8.0, -218.0), Vector3.ONE, true, 126.0, 28.0, 8, 0.56, Vector3(0.0, 0.24, 0.0))  # Broad volcanic base apron plunging into Lake Qiblai
	add_ext.call("sk.sand.d",   Vector3(  98.0,  5.0, -182.0), Vector3.ONE, true,  48.0, 20.0, 6, 0.16, Vector3(0.06, 0.6, -0.05)) # West talus scree fan
	add_ext.call("sk.sand.d",   Vector3( 156.0,  6.0, -176.0), Vector3.ONE, true,  52.0, 22.0, 6, 0.16, Vector3(-0.05, 0.9, 0.05)) # East talus scree fan
	add_ext.call("sk.crag",     Vector3(  90.0, 29.0, -220.0), Vector3.ONE, true,  52.0, 62.0, 5, 0.06, Vector3(0.05, 0.35, -0.08)) # West jagged caldera spire
	add_ext.call("sk.basalt.d", Vector3(  66.0, 17.5, -200.0), Vector3.ONE, true,  42.0, 40.0, 5, 0.08, Vector3(-0.04, 0.80, 0.07)) # West flank ridge
	add_ext.call("sk.crag",     Vector3( 106.0, 24.0, -208.0), Vector3.ONE, true,  34.0, 46.0, 5, 0.10, Vector3(0.04, 1.30, -0.04)) # Inner west tooth
	add_ext.call("sk.crag",     Vector3( 148.0, 32.0, -212.0), Vector3.ONE, true,  50.0, 66.0, 5, 0.06, Vector3(-0.06, 0.62, 0.07)) # East jagged caldera spire
	add_ext.call("sk.basalt.d", Vector3( 176.0, 18.0, -196.0), Vector3.ONE, true,  46.0, 40.0, 5, 0.08, Vector3(0.03, 1.10, -0.06)) # East flank ridge
	add_ext.call("sk.crag",     Vector3( 133.0, 25.0, -206.0), Vector3.ONE, true,  34.0, 48.0, 5, 0.10, Vector3(-0.04, 0.25, 0.05)) # Inner east tooth
	add_ext.call("sk.basalt.d", Vector3( 119.0, 21.0, -222.0), Vector3.ONE, true,  48.0, 44.0, 6, 0.34, Vector3(0.0, -0.22, 0.0))  # Sloped caldera throat
	add_ext.call("sk.hill",     Vector3( 222.0, 12.6, -158.0), Vector3.ONE, true,  84.0, 42.0, 5, 0.07, Vector3(-0.03, 0.5, 0.04)) # Flanking jungle headland peak
	# Glowing volcanic lava fissure tucked deep inside the caldera rim beneath the Head-House!
	add_ext.call("sk.volc.lava", Vector3( 119.0, 41.8, -208.5), Vector3( 26.0,  2.6,   4.8))
	# Articulated Tiered Qiblai Volcano Head-House Sanctuary (stepped whitewashed bastion, twin pagoda-roofed watchtowers, saffron cornices & gilded spire!)
	add_ext.call("sk.basalt.d", Vector3( 119.0, 42.8, -214.0), Vector3( 32.0,  4.4,  18.0)) # Dark basalt fortress plinth
	add_ext.call("sk.lime",     Vector3( 119.0, 46.0, -213.6), Vector3( 27.0,  2.8,  15.6)) # Whitewashed Qiblai retaining terrace
	add_ext.call("sk.saffron",  Vector3( 119.0, 47.6, -213.4), Vector3( 28.0,  0.8,  16.2)) # Saffron cornice band
	add_ext.call("sk.crimson",  Vector3( 119.0, 49.8, -214.0), Vector3( 19.0,  4.8,  13.2)) # Upper crimson temple sanctuary
	add_ext.call("sk.crimson",  Vector3( 106.5, 49.2, -212.6), Vector3(  5.2,  8.8,   5.6)) # West signal tower (bottom 44.8)
	add_ext.call("sk.eave.red", Vector3( 106.5, 53.8, -212.6), Vector3(  7.6,  1.2,   7.8)) # West tower pagoda eave
	add_ext.call("sk.gilt",     Vector3( 106.5, 55.6, -212.6), Vector3.ONE, true, 1.8, 3.4, 6, 0.08) # West gilt finial
	add_ext.call("sk.crimson",  Vector3( 131.5, 49.0, -212.6), Vector3(  5.2,  9.2,   5.6)) # East signal tower (bottom 44.4)
	add_ext.call("sk.eave.red", Vector3( 131.5, 53.8, -212.6), Vector3(  7.6,  1.2,   7.8)) # East tower pagoda eave
	add_ext.call("sk.gilt",     Vector3( 131.5, 55.6, -212.6), Vector3.ONE, true, 1.8, 3.4, 6, 0.08) # East gilt finial
	add_ext.call("sk.eave.red", Vector3( 119.0, 52.6, -214.0), Vector3( 23.0,  1.6,  15.6)) # Main overhanging red monsoon eave
	add_ext.call("sk.gilt",     Vector3( 119.0, 54.6, -214.0), Vector3( 11.6,  2.6,   9.4)) # Gilded temple roof tier
	add_ext.call("sk.gilt",     Vector3( 119.0, 57.2, -214.0), Vector3.ONE, true, 3.6, 4.4, 8, 0.06) # Central gilded spire crest
	# Soft drifting curved volcanic fumarole wisps (wispy_smoke_mat -> ZERO hard cylinder!)
	var v_sm1 := Parts.wispy_smoke_mat(Color(0.98, 0.72, 0.50), 0.85)
	var v_sm2 := Parts.wispy_smoke_mat(Color(0.92, 0.66, 0.52), 0.68)
	for vpi in 3:
		var plume := MeshInstance3D.new()
		var pcm := CylinderMesh.new()
		pcm.top_radius = 18.0 + float(vpi) * 8.0; pcm.bottom_radius = 7.0 + float(vpi) * 3.0
		pcm.height = 34.0 + float(vpi) * 8.0; pcm.radial_segments = 12
		pcm.cap_top = false; pcm.cap_bottom = false
		plume.mesh = pcm; plume.material_override = v_sm1 if vpi < 2 else v_sm2
		plume.position = Vector3(120.0 + float(vpi) * 10.0, 62.0 + float(vpi) * 16.0, -216.0)
		plume.rotation = Vector3(0.0, float(vpi) * 0.9, -0.22 - float(vpi) * 0.10)
		plume.layers = lmask; plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc.add_child(plume)
	# Soft Additive Radial Optical Sun-Glint Return-Flash winking off the East Volcano Head-House (ZERO rigid opaque white asterisk!)
	var ret_glint := MeshInstance3D.new()
	var qm_g := QuadMesh.new(); qm_g.size = Vector2(36.0, 36.0)
	var rmat: ShaderMaterial = Parts.optical_flare_mat(Color(1.0, 0.92, 0.58), 2.4)
	ret_glint.mesh = qm_g; ret_glint.material_override = rmat
	ret_glint.position = Vector3(119.0, 54.4, -204.5)
	ret_glint.layers = lmask; ret_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ret_glint.visible = false
	sc.add_child(ret_glint)
	z.set_meta("exterior_scenery", sc)
	z.set_meta("volcano_return_glint", {"mesh": ret_glint, "mat": rmat})

	# ---- 9. Interactive Prompts ([E] & [Alt])
	z.call("u", "wadi_chorten", Vector3(-10.2, 1.2, 39.0), "Draw chilled filtered rainwater from the Wadi Chorten Jar", func() -> void:
		host.call("action_draw_wadi_water")
	, "loot")
	z.call("u", "askari_post", Vector3(-20.0, 1.1, 23.0), "Inspect the Askari Garrison Dispatch Lectern", func() -> void:
		host.call("action_inspect_askari_post")
	)
	z.call("u", "badgir_hospice", Vector3(16.2, 0.9, 21.6), "Open the Monsoon Hospice Pilgrim Provision Box", func() -> void:
		host.call("open_chest", "hospice_pilgrim_chest")
		host.call("note", "badgir_hospice")
	, "loot")
