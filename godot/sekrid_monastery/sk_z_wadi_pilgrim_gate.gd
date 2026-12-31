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
		k.call("bx", "sk.oxblood", Vector3(sx * 5.80, 1.10, 31.6), Vector3(3.40, 2.20, 1.60), true)
		k.call("bx", "sk.crimson", Vector3(sx * 5.80, 4.40, 31.6), Vector3(3.10, 4.40, 1.48), true)
		k.call("bx", "sk.teal",    Vector3(sx * 5.80, 5.85, 32.38), Vector3(2.40, 0.68, 0.10), false)
		k.call("bx", "sk.saffron", Vector3(sx * 5.80, 6.68, 31.6), Vector3(3.30, 0.22, 1.68), false)
		k.call("bx", "sk.eave.red",Vector3(sx * 5.80, 7.10, 31.6), Vector3(4.10, 0.42, 2.40), false)
		# Projecting monsoon bronze rain-spouts on the outer gate flanks
		k.call("bx", "sk.bronze.c", Vector3(sx * 7.80, 6.86, 31.6), Vector3(0.84, 0.12, 0.16), false)
	# Spanning Pishtaq lintel, recessed pointed iwan arch shoulder haunches, gilded Flashing Eye medallion & stepped merlon crest!
	k.call("bx", "sk.crimson",  Vector3(-2.10, 5.95, 31.6), Vector3(4.20, 1.48, 1.40), false)
	k.call("bx", "sk.crimson",  Vector3( 2.10, 5.95, 31.6), Vector3(4.20, 1.48, 1.40), false)
	k.call("bx", "sk.poche",    Vector3(-0.06, 5.95, 31.6), Vector3(0.14, 1.38, 1.24), false)
	# Angled Persian-Tibetan iwan arch spandrel brackets softening the 8.2 m gate throat
	for sx_h: float in [-1.0, 1.0]:
		k.call("bx", "sk.sand", Vector3(sx_h * 3.85, 4.78, 31.6), Vector3(0.90, 0.88, 1.54), false)
		k.call("bx", "sk.sand", Vector3(sx_h * 3.20, 5.10, 31.6), Vector3(0.80, 0.36, 1.52), false)
	k.call("bx", "sk.teal",     Vector3( 0.00, 6.00, 32.34), Vector3(7.60, 0.56, 0.08), false)
	# Chased Gilded Flashing-Eye Solar Medallion crowning the south face of the Pishtaq!
	var med := MeshInstance3D.new()
	var mcm := CylinderMesh.new(); mcm.top_radius = 0.58; mcm.bottom_radius = 0.58; mcm.height = 0.10; mcm.radial_segments = 20
	med.mesh = mcm; med.material_override = mats_ref.call("mat", "sk.gilt") as Material
	med.position = Vector3(0.0, 6.00, 32.42); med.rotation = Vector3(PI * 0.5, 0.0, 0.0); med.layers = lmask
	z.add_child(med)
	k.call("bx", "sk.saffron",  Vector3( 0.00, 6.76, 31.6), Vector3(9.20, 0.20, 1.72), false)
	k.call("bx", "sk.eave.red", Vector3(-3.80, 7.26, 31.6), Vector3(7.60, 0.44, 2.68), false)
	k.call("bx", "sk.eave.red", Vector3( 3.80, 7.26, 31.6), Vector3(7.60, 0.44, 2.68), false)
	# Stepped gilded-and-crimson Tibetan-Persian Pishtaq merlon parapet crest
	for mi in 5:
		var mx := (float(mi) - 2.0) * 1.95
		k.call("bx", "sk.crimson", Vector3(mx, 7.72, 31.6), Vector3(0.92, 0.50, 0.62), false)
		k.call("bx", "sk.gilt",    Vector3(mx, 8.04, 31.6), Vector3(0.56, 0.16, 0.44), false)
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

	# ---- 4. WEST WING: ASKARI GARRISON DISPATCH POST (X[-28..-12], Z[18..32], y=0..4.6 m — OUTSIDE PRECINCT!)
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
	# Deep shaded monsoon timber ceiling, exposed teak rafters with carved corbels & red-tiled eaves!
	k.call("bx", "sk.teak",     Vector3(-20.0, 4.72, 25.0), Vector3(16.6, 0.24, 14.6), true)
	k.call("bx", "sk.eave.red", Vector3(-20.0, 4.98, 25.0), Vector3(18.0, 0.28, 16.0), false)
	for rx_a: float in [-24.5, -20.0, -15.5]:
		k.call("bx", "sk.cedar", Vector3(rx_a, 4.46, 25.0), Vector3(0.26, 0.24, 13.0), false)
		k.call("bx", "sk.teak",  Vector3(rx_a, 4.24, 18.72), Vector3(0.30, 0.26, 0.56), false)
		k.call("bx", "sk.teak",  Vector3(rx_a, 4.24, 31.28), Vector3(0.30, 0.26, 0.56), false)
	# Continuous wrapped Oxblood Dado + Saffron Cap Rail around ALL 4 walls of Askari Post!
	k.call("bx", "sk.oxblood", Vector3(-20.0, 0.56, 18.42), Vector3(15.0, 1.12, 0.14), false)
	k.call("bx", "sk.saffron", Vector3(-20.0, 1.15, 18.45), Vector3(15.0, 0.07, 0.16), false)
	k.call("bx", "sk.oxblood", Vector3(-27.62, 0.56, 25.0), Vector3(0.14, 1.12, 13.0), false)
	k.call("bx", "sk.saffron", Vector3(-27.59, 1.15, 25.0), Vector3(0.16, 0.07, 13.0), false)
	k.call("bx", "sk.oxblood", Vector3(-12.38, 0.56, 21.6), Vector3(0.14, 1.12,  6.2), false)
	k.call("bx", "sk.saffron", Vector3(-12.41, 1.15, 21.6), Vector3(0.16, 0.07,  6.2), false)
	k.call("bx", "sk.oxblood", Vector3(-24.0, 0.56, 31.62), Vector3( 7.0, 1.12, 0.14), false)
	k.call("bx", "sk.saffron", Vector3(-24.0, 1.15, 31.59), Vector3( 7.0, 0.07, 0.16), false)
	# Mounted 3D Colored-Relief Sekriḍ Wadi & Lake Qiblai Tactical Border Map (ZERO English!)
	k.call("bx", "sk.teak",    Vector3(-20.0, 2.55, 18.44), Vector3(4.8, 1.95, 0.14), false)
	k.call("bx", "sk.parch",   Vector3(-20.0, 2.55, 18.53), Vector3(4.3, 1.55, 0.04), false)
	k.call("bx", "sk.lake",    Vector3(-20.3, 2.24, 18.57), Vector3(2.2, 0.62, 0.04), false)
	k.call("bx", "sk.hill",    Vector3(-21.3, 2.86, 18.57), Vector3(1.5, 0.56, 0.04), false)
	k.call("bx", "sk.crag",    Vector3(-18.8, 2.66, 18.57), Vector3(1.2, 0.96, 0.05), false)
	for mp_v: Vector3 in [Vector3(-18.9, 2.90, 18.62), Vector3(-18.6, 2.45, 18.62), Vector3(-20.9, 2.75, 18.62)]:
		k.call("bx", "sk.crimson", mp_v, Vector3(0.11, 0.11, 0.06), false)
	k.call("bx", "sk.gilt",    Vector3(-20.3, 2.62, 18.62), Vector3(0.14, 0.14, 0.06), false)
	k.call("bx", "sk.saffron", Vector3(-20.0, 3.56, 18.48), Vector3(5.0, 0.10, 0.18), false)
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
	# Potted monsoon palms flanking the pilgrims' runner before the pishtaq
	for ux: float in [-3.8, 3.8]:
		Parts.palm_urn(k, z, Vector3(ux, 0.0, 33.5), lmask)
	# Wooden Cavalry Saddle-Horse with crimson-trimmed saddle & coiled dispatch rope
	k.call("bx",  "sk.cedar",   Vector3(-26.4, 0.86, 29.5), Vector3(0.54, 0.24, 1.12), true)
	k.call("bx",  "sk.teak",    Vector3(-26.4, 0.44, 29.1), Vector3(0.46, 0.82, 0.10), false)
	k.call("bx",  "sk.teak",    Vector3(-26.4, 0.44, 29.9), Vector3(0.46, 0.82, 0.10), false)
	k.call("bx",  "sk.oxblood", Vector3(-26.4, 1.02, 29.5), Vector3(0.62, 0.14, 0.86), false)
	k.call("bx",  "sk.brass",   Vector3(-26.4, 0.78, 29.5), Vector3(0.68, 0.08, 0.32), false)
	# Askari Garrison Dispatch Lectern, Horse Tether-Rail, Saddle-Chests & Border-Watch Map Desk!
	Parts.writing_desk(k, Vector3(-20.0, 0.0, 22.4), 2.4)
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
	k.call("bx", "sk.eave.red", Vector3( 20.0, 4.98, 25.0), Vector3(18.0, 0.28, 16.0), false)
	# Passive Badgir Wind-Catcher Tower rising from Hospice roof (+5.12 .. +9.8 m!)
	Parts.badgir_shaft(k, Vector3(24.5, 0.0, 27.5), 5.10, 9.80, 2.8)
	# Shaded pilgrim reed rest mats, water crock & hospice provision chest
	for rz: float in [21.5, 25.5, 29.2]:
		k.call("bx", "sk.reed", Vector3(25.4, 0.05, rz), Vector3(2.4, 0.10, 1.3), false)
	Parts.archival_chest(k, Vector3(16.2, 0.0, 21.2), "sk.teak", "sk.brass")

	# ---- 6. FORECOURT PERIMETER BALUSTRADE, SEKRIḌ ḌRĀI WADI CHORTEN & TROPICAL AF TREES!
	# Low southern lake-bluff parapet (leaves open gateway + panoramic Lower Lake Qiblai vista!)
	k.call("bx", "sk.oxblood", Vector3(-13.5, 0.56, 46.0), Vector3(21.0, 1.12, 0.65), true)
	k.call("bx", "sk.oxblood", Vector3( 13.5, 0.56, 46.0), Vector3(21.0, 1.12, 0.65), true)
	k.call("bx", "sk.saffron", Vector3(-13.5, 1.16, 46.0), Vector3(21.2, 0.10, 0.78), false)
	k.call("bx", "sk.saffron", Vector3( 13.5, 1.16, 46.0), Vector3(21.2, 0.10, 0.78), false)
	k.call("bx", "sk.oxblood", Vector3(-24.0, 0.56, 39.0), Vector3(0.65, 1.12, 14.0), true)
	k.call("bx", "sk.oxblood", Vector3( 24.0, 0.56, 39.0), Vector3(0.65, 1.12, 14.0), true)
	# Invisible solid boundary collar across the south quay opening (z = 46.4) so WalkAudit stays cleanly inside!
	k.call("bx", "sk.sand", Vector3(0.0, 0.42, 46.15), Vector3(6.2, 0.84, 0.36), true)
	# Monumental Sekriḍ Ḍrāi Wadi Memorial Chorten & Cataract Pilgrims' Filtered Water-Jar!
	Parts.wadi_chorten(k, Vector3(-12.5, 0.0, 38.5))
	# Lush tropical Af monsoon banyan trees framing the sunny forecourt!
	Parts.monsoon_tree(k, Vector3( 14.5, 0.0, 39.0), 1.15)
	Parts.monsoon_tree(k, Vector3(-19.5, 0.0, 42.0), 0.96)
	Parts.monsoon_tree(k, Vector3( 20.0, 0.0, 35.2), 0.92)
	Parts.monsoon_tree(k, Vector3( -7.8, 0.0, 43.2), 0.78)
	Parts.monsoon_tree(k, Vector3(  8.2, 0.0, 43.2), 0.80)

	# ---- 7. Warm Shaded Lanterns inside Askari Post & Badgir Hospice (2 lamps within budget!)
	Parts.hanging_lamp(z, Vector3(-20.0, 3.85, 25.0), 4.60, "sk.glow.candle", "tea")
	z.call("lamp", Vector3(-20.0, 3.68, 25.0), Color(1.00, 0.72, 0.34), 4.8, 16.0, true)
	Parts.hanging_lamp(z, Vector3( 20.0, 3.85, 25.0), 4.60, "sk.glow.candle", "tea")
	z.call("lamp", Vector3( 20.0, 3.68, 25.0), Color(1.00, 0.72, 0.34), 4.4, 15.0, false)

	# ---- 8. EXTERIOR TROPICAL LOWER LAKE QIBLAI SCENERY, STRATIFIED WADI CRAGS & TWIN-PEAKED EAST VOLCANO CALDERA!
	# Hidden automatically during orthographic section cuts via exterior_scenery metadata!
	var sc := Node3D.new()
	sc.name = "LowerLakeQiblaiScenery"
	z.add_child(sc)
	var add_ext := func(mkey: String, pos: Vector3, sz: Vector3, is_cyl := false, r := 1.0, h := 1.0, segs := 9, top_k := 0.28) -> MeshInstance3D:
		var mi := MeshInstance3D.new()
		if is_cyl:
			var cm := CylinderMesh.new(); cm.top_radius = r * top_k; cm.bottom_radius = r; cm.height = h; cm.radial_segments = segs
			mi.mesh = cm
		else:
			var bm := BoxMesh.new(); bm.size = sz
			mi.mesh = bm
		mi.position = pos; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc.add_child(mi)
		return mi
	# Shimmering Lower Lake Qiblai stretching South (+Z) & SE (-4.0 m below monastery bench; staggered dimensions -> ZERO coplanar!)
	add_ext.call("sk.lake",     Vector3(   0.0, -4.38,  212.0), Vector3(760.0, 0.44, 340.0))
	add_ext.call("sk.turf",     Vector3(   0.0, -4.12,  -16.0), Vector3(680.0, 0.40, 156.0))
	# Stratified multi-clustered dark-basalt wadi crags & stepped monsoon jungle ridges (organic silhouettes!)
	add_ext.call("sk.hill",     Vector3(-195.0,  7.5, -105.0), Vector3.ONE, true, 108.0, 36.0, 7, 0.34)
	add_ext.call("sk.crag",     Vector3(-156.0, 13.8, -148.0), Vector3.ONE, true,  62.0, 44.0, 6, 0.18)
	add_ext.call("sk.hill.far", Vector3(-118.0, 16.4, -245.0), Vector3.ONE, true, 132.0, 56.0, 7, 0.26)
	add_ext.call("sk.hill",     Vector3(  18.0, 10.2, -268.0), Vector3.ONE, true, 138.0, 46.0, 8, 0.30)
	add_ext.call("sk.hill.far", Vector3( -38.0, 20.6, -345.0), Vector3.ONE, true, 154.0, 68.0, 7, 0.22)
	add_ext.call("sk.crag",     Vector3(  62.0, 14.2, -225.0), Vector3.ONE, true,  58.0, 42.0, 6, 0.20)
	# Distant Misty Strongbow Scarp & Great Cataract white plume (20 km SE across Lower Lake Qiblai)
	add_ext.call("sk.hill.far", Vector3( 235.0, 26.6,  182.0), Vector3.ONE, true, 126.0, 76.0, 7, 0.28)
	add_ext.call("sk.crag",     Vector3( 195.0, 18.0,  165.0), Vector3.ONE, true,  64.0, 52.0, 6, 0.24)
	add_ext.call("sk.lime",     Vector3( 176.0, 22.0,  160.0), Vector3( 10.0, 56.0,  10.0))
	# DRAMATIC JAGGED TWIN-PEAKED EAST VOLCANO CALDERA (sflasheye01) dead-center along Belfry Rig #1 NNE sightline!
	add_ext.call("sk.basalt.d", Vector3( 118.0, 16.0, -215.0), Vector3.ONE, true,  96.0, 52.0, 7, 0.42) # Wide volcanic massif apron
	add_ext.call("sk.crag",     Vector3( 100.0, 38.0, -218.0), Vector3.ONE, true,  44.0, 56.0, 6, 0.14) # West jagged caldera horn
	add_ext.call("sk.crag",     Vector3( 138.0, 38.4, -210.0), Vector3.ONE, true,  42.0, 50.0, 6, 0.16) # East jagged caldera horn
	add_ext.call("sk.hill",     Vector3( 192.0, 12.6, -168.0), Vector3.ONE, true,  88.0, 46.0, 7, 0.30) # Flanking jungle ridge
	# Crimson Order Volcano Head-House sanctuary walls perched inside the caldera saddle!
	add_ext.call("sk.crimson",  Vector3( 118.0, 46.5, -214.0), Vector3( 16.0, 10.0,  14.0))
	add_ext.call("sk.gilt",     Vector3( 118.0, 53.0, -214.0), Vector3(  7.2,  3.6,   7.2))
	# Subtle volcanic fumarole steam plume rising softly from the caldera saddle
	var plume := MeshInstance3D.new()
	var pcm := CylinderMesh.new(); pcm.top_radius = 22.0; pcm.bottom_radius = 7.5; pcm.height = 46.0; pcm.radial_segments = 12
	pcm.cap_top = false; pcm.cap_bottom = false
	plume.mesh = pcm; plume.material_override = Parts.volumetric_beam_mat(Color(1.0, 0.78, 0.56), 0.75)
	plume.position = Vector3(120.0, 74.0, -216.0); plume.layers = lmask
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sc.add_child(plume)
	# Blazing Golden Return-Flash Star winking back off the East Volcano Head House (Cross-Zone Link #1!)
	var ret_glint := MeshInstance3D.new()
	var rgm := SphereMesh.new(); rgm.radius = 5.4; rgm.height = 10.8; rgm.radial_segments = 14
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(1.0, 0.96, 0.76, 0.96)
	rmat.emission_enabled = true; rmat.emission = Color(1.0, 0.92, 0.56)
	rmat.emission_energy_multiplier = 0.0
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ret_glint.mesh = rgm; ret_glint.material_override = rmat
	ret_glint.position = Vector3(116.0, 54.0, -206.0); ret_glint.layers = lmask
	ret_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ret_glint.visible = false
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
