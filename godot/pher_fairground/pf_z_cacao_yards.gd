extends RefCounted
## ZONE IV: cacao_yards — TWIN CACAO ROASTING, WINNOWING & HYDRAULIC PRESSING HOUSES (+5.20 m, h = 8.4 m)!
##   - North Hall (cacao_roast_hall): Twin Rotating Perforated Bronze Roasting Drums over Glowing Brick Fireboxes,
##     Raw Bean Hopper [E], Fragrant Steam Timber Trusses & Clerestories!
##   - South Hall (cacao_press_hall): TWIN WIRED ANIMATED HYDRAULIC CACAO PRESS RIGS (auto-loads
##     xg_cacao_press_rig.glb when LFS binary present, else museum-grade sculpted screw-press!),
##     Hydraulic Press Lever [E] (CROSS-ZONE LINK #1 -> animates rigs, fills moulds & dispatches Two Horns carrier!),
##     Cacao Cake Cooling Moulds [E] yielding takeable Phēr Pressed Cacao Cake!
##   - Serving Cacao-Butter Flume & Husk-Furnace Gallery (cacao_husk_alley, h = 3.4 m, 0.60 m slab under Azure Cloister!)
## South Press Hall straddles z = 0.0 -> floors, roofs & wall poché split cleanly at z = 0.0 for airtight E-W cut!

const Parts := preload("res://pher_fairground/pf_parts.gd")
const Dress := preload("res://pher_fairground/pf_dress.gd")


static func build(z: Node3D) -> void:
	Dress.dress_cacao(z)   # working clutter (pf_dress.gd)
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Walkable Stone Floors at y = +5.20 m (split cleanly at z = +11.2 in cacao_press_hall!)
	# cacao_roast_hall [+28..+50] x [-20..-2]
	k.call("bx", "pf.basalt", Vector3(39.0, 4.95, -11.0), Vector3(22.0, 0.50, 18.0), true)
	# cacao_press_hall [+28..+50] x [-2..+16] (split cleanly at z = +11.2!)
	k.call("bx", "pf.basalt", Vector3(39.0, 4.95,   4.60), Vector3(22.0, 0.50, 13.20), true)
	k.call("bx", "pf.basalt", Vector3(39.0, 4.95,  13.60), Vector3(22.0, 0.50,  4.80), true)
	# cacao_husk_alley [+28..+38] x [+16..+26]
	k.call("bx", "pf.basalt.d", Vector3(33.0, 4.95, 21.0), Vector3(10.0, 0.50, 10.0), true)

	# ---- 2. North Cacao Roasting Hall & South Hydraulic Pressing Hall Masonry Walls (h = 8.40 m -> +13.60 m!)
	# West façade facing East Bazaar Arcade (x = +28.0, z = -20..+16) with 3 wide arched industrial portals!
	k.call("wall", "pf.brick", Vector3(28.0, 5.20, -20.0), Vector3(28.0, 5.20, 16.0), 8.40, 0.70, [
		{"u":  3.0, "w": 3.2, "y": -0.02, "h": 3.62, "orders": 1, "head": "point"},  # from fair_north_promenade
		{"u": 12.0, "w": 3.6, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},  # into cacao_roast_hall
		{"u": 25.0, "w": 4.0, "y": -0.02, "h": 3.82, "orders": 1, "head": "point"},  # into cacao_press_hall
	])
	# Dressed travertine exterior buttress pilasters, stepped cornice, base plinth & blind iron-mullioned clerestories articulating west brick facade!
	for cpz: float in [-19.4, -13.4, -5.0, 1.4, 8.6, 15.4]:
		k.call("bx", "pf.trav.d", Vector3(27.54, 9.40, cpz), Vector3(0.28, 8.36, 0.64), false)
	k.call("bx", "pf.trav.d", Vector3(27.52, 13.34, -2.0), Vector3(0.38, 0.48, 36.2), false)   # stepped corbelled cornice
	k.call("bx", "pf.trav.d", Vector3(27.56,  5.66, -2.0), Vector3(0.24, 0.90, 36.0), false)   # dressed stone base plinth
	for ccz: float in [-16.4, -9.2, -1.8, 5.0, 12.0]:
		k.call("bx", "pf.trav.d",    Vector3(27.58, 11.40, ccz), Vector3(0.18, 2.08, 2.50), false)
		k.call("bx", "pf.lacquer.b", Vector3(27.52, 11.40, ccz), Vector3(0.10, 1.66, 2.04), false)
		k.call("bx", "pf.iron",      Vector3(27.49, 11.40, ccz), Vector3(0.06, 1.66, 0.08), false)
		k.call("bx", "pf.iron",      Vector3(27.49, 11.40, ccz), Vector3(0.06, 0.08, 2.04), false)
	# East exterior industrial wall (x = +50.0, z = -20..+16) with framed arched clerestory windows (south window shifted north to u=25.4 clearing Press 2!)
	k.call("wall", "pf.brick", Vector3(50.0, 5.20, -20.0), Vector3(50.0, 5.20, 16.0), 8.40, 0.70, [
		{"u":  9.0, "w": 3.2, "y": 4.80, "h": 2.20, "orders": 1, "head": "point"},
		{"u": 25.4, "w": 3.2, "y": 4.80, "h": 2.20, "orders": 1, "head": "point"},
	])
	# Dressed stone sills, jamb reveals & dark wrought-iron factory window muntin grilles framing BOTH east clerestory arches!
	for clz_c: float in [-11.0, 5.4]:
		k.call("bx", "pf.trav.d", Vector3(49.64,  9.94, clz_c), Vector3(0.46, 0.18, 3.48), false)  # protruding travertine sill
		k.call("bx", "pf.trav.d", Vector3(49.68, 11.08, clz_c - 1.68), Vector3(0.36, 2.22, 0.18), false)
		k.call("bx", "pf.trav.d", Vector3(49.68, 11.08, clz_c + 1.68), Vector3(0.36, 2.22, 0.18), false)
		k.call("bx", "pf.iron",   Vector3(49.94, 11.04, clz_c - 0.76), Vector3(0.08, 2.04, 0.08), false)
		k.call("bx", "pf.iron",   Vector3(49.94, 11.12, clz_c),        Vector3(0.08, 2.22, 0.08), false)
		k.call("bx", "pf.iron",   Vector3(49.94, 11.04, clz_c + 0.76), Vector3(0.08, 2.04, 0.08), false)
		k.call("bx", "pf.iron",   Vector3(49.94, 10.76, clz_c),        Vector3(0.08, 0.08, 3.16), false)
		k.call("bx", "pf.iron",   Vector3(49.94, 11.48, clz_c),        Vector3(0.08, 0.08, 2.86), false)
	# North wall (z = -20.0), Dividing arch wall (z = -2.0), South wall (z = +16.0)
	k.call("wall", "pf.brick", Vector3(28.0, 5.20, -20.0), Vector3(50.0, 5.20, -20.0), 8.40, 0.70, [])
	k.call("wall", "pf.trav.d", Vector3(28.0, 5.20, -2.0), Vector3(50.0, 5.20,  -2.0), 8.40, 0.65, [
		{"u": 11.0, "w": 4.4, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "pf.brick", Vector3(28.0, 5.20,  16.0), Vector3(50.0, 5.20,  16.0), 8.40, 0.70, [
		{"u": 5.0, "w": 3.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	# Dressed Basalt & Travertine 0.88 m Interior Dado Wainscot + Dividing Archway Stone Jambs grounding hazarbaf brick cleanly!
	k.call("bx", "pf.basalt.d", Vector3(49.50, 5.64, -2.0), Vector3(0.18, 0.88, 35.0), false)
	k.call("bx", "pf.trav.d",   Vector3(49.46, 6.12, -2.0), Vector3(0.24, 0.12, 35.0), false)
	k.call("bx", "pf.basalt.d", Vector3(39.00, 5.64, -19.50), Vector3(21.0, 0.88, 0.18), false)
	k.call("bx", "pf.trav.d",   Vector3(39.00, 6.12, -19.46), Vector3(21.0, 0.12, 0.24), false)
	k.call("bx", "pf.basalt.d", Vector3(42.20, 5.64,  15.50), Vector3(14.4, 0.88, 0.18), false)
	k.call("bx", "pf.trav.d",   Vector3(42.20, 6.12,  15.46), Vector3(14.4, 0.12, 0.24), false)
	# Dividing wall (z = -2.0) skirting dado & stone arch jamb piers framing the 4.4 m central arch (both sides!)
	for dz_s: float in [-2.38, -1.62]:
		for dx_s: Array in [[32.4, 8.2], [45.6, 8.2]]:
			k.call("bx", "pf.basalt.d", Vector3(float(dx_s[0]), 5.64, dz_s), Vector3(float(dx_s[1]), 0.88, 0.16), false)
			k.call("bx", "pf.trav.d",   Vector3(float(dx_s[0]), 6.12, dz_s), Vector3(float(dx_s[1]), 0.12, 0.22), false)
	for djx: float in [36.58, 41.42]:
		k.call("bx", "pf.trav.d", Vector3(djx, 7.28, -2.0), Vector3(0.42, 4.20, 0.84), false)
	# Airtight Section-Cut Poché Plugs inside x = +28.0 & x = +50.0 walls right behind z = +11.10 (0.68 m wide, full floor-to-roof height!)
	k.call("bx", "pf.poche", Vector3(28.0, 9.30, 11.10), Vector3(0.68, 9.24, 0.14), false)
	k.call("bx", "pf.poche", Vector3(50.0, 9.30, 11.10), Vector3(0.68, 9.24, 0.14), false)

	# Authentic Heavy-Timber King-Post Roof Trusses (wall-to-wall tie-beams, pitched principal rafters, upward compression struts & anchored knee-braces!)
	for wx_p: float in [28.60, 49.40]:
		k.call("bx", "pf.walnut", Vector3(wx_p, 12.16, -2.0), Vector3(0.40, 0.34, 35.2), false)   # continuous wall-plate cornice!
	for pur_x: float in [34.2, 39.0, 43.8]:
		var pur_y := 13.48 if absf(pur_x - 39.0) < 0.5 else 12.88
		k.call("bx", "pf.walnut", Vector3(pur_x, pur_y, -2.0), Vector3(0.28, 0.30, 35.2), false)   # longitudinal purlins seated on principal rafters!
	for tz: float in [-16.0, -6.2, 2.2, 11.8]:
		k.call("bx", "pf.walnut",  Vector3(39.0, 11.96, tz), Vector3(21.4, 0.40, 0.36), false)   # horizontal tie-beam
		k.call("bx", "pf.walnut",  Vector3(39.0, 12.78, tz), Vector3(0.30, 1.62, 0.30), false)   # central vertical king-post
		k.call("bx", "pf.iron",    Vector3(39.0, 11.98, tz), Vector3(0.42, 0.50, 0.42), false)   # forged iron king-post stirrup strap
		# Twin pitched principal rafters spanning cleanly from wall-plates (28.6/49.4, 12.06) UP to king-post apex (39.0, 13.56)!
		for rs_s: float in [-1.0, 1.0]:
			var rf_mi := MeshInstance3D.new()
			var rf_bm := BoxMesh.new(); rf_bm.size = Vector3(10.60, 0.28, 0.24)
			rf_mi.mesh = rf_bm; rf_mi.position = Vector3(39.0 + rs_s * 5.20, 12.81, tz)
			rf_mi.rotation.z = -rs_s * 0.143; rf_mi.layers = lmask   # +rot.z raises +X -> west (-1) tilts UP toward center, east (+1) tilts UP toward center!
			rf_mi.material_override = mats_ref.call("mat", "pf.walnut") as Material
			z.add_child(rf_mi)
			# Compression strut from king-post foot (39.0, 12.08) UP-AND-OUT to mid-rafter (34.4/43.6, 12.76)!
			var st_mi := MeshInstance3D.new()
			var st_bm := BoxMesh.new(); st_bm.size = Vector3(4.70, 0.20, 0.20)
			st_mi.mesh = st_bm; st_mi.position = Vector3(39.0 + rs_s * 2.30, 12.42, tz)
			st_mi.rotation.z = rs_s * 0.146; st_mi.layers = lmask
			st_mi.material_override = mats_ref.call("mat", "pf.cedar") as Material
			z.add_child(st_mi)
		# Dressed wall corbels, pilasters & properly anchored 45-degree knee-braces (FROM corbel UP-AND-IN to tie-beam!)
		k.call("bx", "pf.trav.d",  Vector3(28.82, 10.68, tz), Vector3(0.84, 0.56, 0.52), false)
		k.call("bx", "pf.trav.d",  Vector3(49.18, 10.68, tz), Vector3(0.84, 0.56, 0.52), false)
		k.call("bx", "pf.brick.d", Vector3(28.62,  7.90, tz), Vector3(0.50, 5.40, 0.46), false)
		k.call("bx", "pf.brick.d", Vector3(49.38,  7.90, tz), Vector3(0.50, 5.40, 0.46), false)
		for kb_s: float in [-1.0, 1.0]:
			var kmi := MeshInstance3D.new()
			var kbm := BoxMesh.new(); kbm.size = Vector3(2.10, 0.24, 0.26)
			kmi.mesh = kbm; kmi.position = Vector3(39.0 + kb_s * 9.34, 11.35, tz)
			kmi.rotation.z = -kb_s * 0.62; kmi.layers = lmask        # west (-1) -> +0.62 raises +X UP-AND-IN into tie-beam!
			kmi.material_override = mats_ref.call("mat", "pf.cedar") as Material
			z.add_child(kmi)
	# Roof slabs & full-width airtight roof poché split cleanly across z = +11.2 + Twin Brick Aroma Chimneys rising to +17.5 m!
	k.call("bx", "pf.walnut",    Vector3(39.0, 13.78, -4.40), Vector3(22.8, 0.36, 31.20), true)
	k.call("bx", "pf.walnut",    Vector3(39.0, 13.78, 13.60), Vector3(22.8, 0.36,  4.80), true)
	k.call("bx", "pf.poche",     Vector3(39.0, 13.78, -4.39), Vector3(22.66, 0.32, 31.14), false)
	k.call("bx", "pf.poche",     Vector3(39.0, 13.78, 13.60), Vector3(22.66, 0.32,  4.74), false)
	k.call("bx", "pf.roof.tile", Vector3(39.0, 14.12, -4.40), Vector3(21.4, 0.30, 30.20), false)
	k.call("bx", "pf.roof.tile", Vector3(39.0, 14.12, 13.60), Vector3(21.4, 0.30,  4.00), false)
	for chz: float in [-14.0, -7.0]:
		k.call("bx", "pf.brick.d", Vector3(44.5, 15.80, chz), Vector3(2.20, 4.20, 2.20), false)
		k.call("bx", "pf.trav.d",  Vector3(44.5, 17.98, chz), Vector3(2.46, 0.24, 2.46), false)

	# Exterior Xanadui Guild Signs facing Fair Oval (ZERO English!)
	Parts.xanadu_sign(z, Vector3(27.54, 9.65, -8.0), Vector3(0, -90, 0), "CACAO_ROAST", "110_TON_WORKS", lmask, Color(0.28, 0.14, 0.08), 2.60, 0.78)
	Parts.xanadu_sign(z, Vector3(27.54, 9.65,  5.0), Vector3(0, -90, 0), "CACAO_PRESS", "HYDRAULIC_HALL", lmask, Color(0.28, 0.14, 0.08), 2.60, 0.78)

	# ---- 3. NORTH HALL HERO MACHINERY: Twin Rotating Bronze Cacao Roasting Drums over Blazing Recessed Fireboxes!
	var drum_a := Parts.cacao_roasting_drum(k, z, Vector3(43.6, 5.20, -14.2), -90.0, lmask, mats_ref)
	var drum_b := Parts.cacao_roasting_drum(k, z, Vector3(43.6, 5.20,  -7.2), -90.0, lmask, mats_ref)
	# Overflowing raw cacao bean iron-banded timber cooling bins with diagonal roasting paddles resting INSIDE the beans!
	for bzi in 3:
		var bz := -16.5 + float(bzi) * 3.8
		k.call("bx", "pf.oak",        Vector3(31.8, 5.72, bz), Vector3(2.20, 1.04, 2.40), true)
		k.call("bx", "pf.walnut",     Vector3(31.8, 6.24, bz), Vector3(2.30, 0.10, 2.50), false)
		k.call("bx", "pf.iron",       Vector3(31.8, 5.44, bz), Vector3(2.26, 0.08, 2.46), false)
		k.call("bx", "pf.cacao.dark", Vector3(31.8, 6.32, bz), Vector3(1.98, 0.14, 2.18), false)
		# Leaning wooden cacao-stirring paddle plunging cleanly into the dark bean heap (ZERO stubby floor sticks!)
		var pad := MeshInstance3D.new()
		var pbm := BoxMesh.new(); pbm.size = Vector3(0.08, 1.42, 0.16)
		pad.mesh = pbm; pad.position = Vector3(32.25, 6.72, bz + 0.35); pad.rotation = Vector3(0.18, 0.0, -0.44); pad.layers = lmask
		pad.material_override = mats_ref.call("mat", "pf.cedar") as Material
		z.add_child(pad)
	Parts.stacked_barrels_and_crates(k, Vector3(37.5, 5.20, -17.6), "pf.cacao.dark")
	# Foreground wooden cacao winnowing & sorting table with woven reed sifting trays & roasted bean heaps!
	Parts.writing_desk(k, Vector3(36.2, 5.20, -12.6), 2.80)
	k.call("cyl", "pf.reed",       Vector3(35.5, 6.06, -12.6), 0.36, 0.09, 12, false)
	k.call("cyl", "pf.cacao.dark", Vector3(35.5, 6.12, -12.6), 0.30, 0.06, 12, false)
	k.call("cyl", "pf.reed",       Vector3(36.8, 6.06, -12.5), 0.34, 0.09, 12, false)
	k.call("cyl", "pf.cacao.but",  Vector3(36.8, 6.12, -12.5), 0.26, 0.06, 12, false)
	for ski in 4:
		var skp := Vector3(34.2 + float(ski) * 0.92, 5.20, -16.6 + float(ski % 2) * 0.45)
		k.call("cyl", "pf.sack",       skp + Vector3(0.0, 0.36, 0.0), 0.38, 0.76, 10, true)
		k.call("cyl", "pf.reed",       skp + Vector3(0.0, 0.74, 0.0), 0.28, 0.08, 10, false)
		k.call("cyl", "pf.cacao.dark", skp + Vector3(0.0, 0.84, 0.0), 0.25, 0.10, 10, false)

	# ---- 4. SOUTH HALL HERO MACHINERY: TWIN WIRED ANIMATED HYDRAULIC CACAO PRESS RIGS (BOTH north of z=+11.2 cut!)
	var rig_a := Parts.cacao_press_rig(k, z, Vector3(43.0, 5.20, 2.6), -90.0, lmask, mats_ref)
	var rig_b := Parts.cacao_press_rig(k, z, Vector3(43.0, 5.20, 9.0), -90.0, lmask, mats_ref)
	# Sculptural Riveted Bronze & Cast-Iron Hydraulic Press Control Manifold Pedestal [E] (CROSS-ZONE LINK #1!)
	k.call("bx",  "pf.trav.d",  Vector3(37.6, 5.32, 5.8), Vector3(1.12, 0.24, 1.12), true)
	k.call("cyl", "pf.engine",  Vector3(37.6, 5.86, 5.8), 0.34, 0.90, 12, true)
	k.call("cyl", "pf.bronze",  Vector3(37.6, 5.56, 5.8), 0.40, 0.14, 12, false)
	k.call("cyl", "pf.brass",   Vector3(37.6, 6.32, 5.8), 0.42, 0.12, 12, false)
	k.call("bx",  "pf.copper",  Vector3(38.4, 5.54, 5.8), Vector3(1.50, 0.10, 0.10), false)  # copper hydraulic feed line!
	k.call("bx",  "pf.copper",  Vector3(39.1, 5.54, 5.8), Vector3(0.10, 0.10, 5.20), false)  # branch manifold to both presses!
	Parts.num_dial(z, Vector3(37.24, 6.08, 6.14), Vector3(0, -45, 0), "80", lmask, Color(0.92, 0.30, 0.16), 0.66)
	var press_lever := Node3D.new()
	press_lever.position = Vector3(37.6, 6.42, 5.8)
	z.add_child(press_lever)
	var pl_mi := MeshInstance3D.new()
	var pl_cm := CylinderMesh.new(); pl_cm.top_radius = 0.04; pl_cm.bottom_radius = 0.05; pl_cm.height = 0.92; pl_cm.radial_segments = 10
	pl_mi.mesh = pl_cm; pl_mi.position = Vector3(0, 0.44, 0); pl_mi.layers = lmask
	pl_mi.material_override = mats_ref.call("mat", "pf.copper") as Material
	press_lever.add_child(pl_mi)
	var pb_mi := MeshInstance3D.new()
	var pb_sm := SphereMesh.new(); pb_sm.radius = 0.10; pb_sm.height = 0.20; pb_sm.radial_segments = 10; pb_sm.rings = 6
	pb_mi.mesh = pb_sm; pb_mi.position = Vector3(0, 0.92, 0); pb_mi.layers = lmask
	pb_mi.material_override = mats_ref.call("mat", "pf.lacquer") as Material
	press_lever.add_child(pb_mi)

	# Stamped Cacao-Cake Cooling Mould Racks [E] (alternating creamy golden cacao-butter & dark chocolate cakes!) & Grounded Copper Flume + Collecting Tank!
	Parts.writing_desk(k, Vector3(33.0, 5.20, 12.6), 3.60)
	for mi in 4:
		var cake_m := "pf.cacao.but" if mi % 2 == 1 else "pf.cacao.dark"
		k.call("bx", "pf.copper", Vector3(31.8 + float(mi) * 0.78, 6.08, 12.6), Vector3(0.62, 0.10, 0.56), false)
		k.call("bx", cake_m,      Vector3(31.8 + float(mi) * 0.78, 6.16, 12.6), Vector3(0.50, 0.09, 0.44), false)
	Parts.stacked_barrels_and_crates(k, Vector3(31.4, 5.20, 1.4), "pf.cacao.but")
	# Full-length Copper Cacao-Butter Flume from riveted north collecting tank (z=-0.55) flush into south wall (z=15.72) on grounded iron trestle legs!
	k.call("cyl", "pf.trav.d",   Vector3(47.0, 5.34, -0.55), 0.72, 0.28, 14, true)   # north settling tank stone plinth
	k.call("cyl", "pf.copper",   Vector3(47.0, 6.20, -0.55), 0.58, 1.56, 14, true)   # riveted vertical copper cacao-butter collecting tank!
	k.call("cyl", "pf.brass",    Vector3(47.0, 6.96, -0.55), 0.62, 0.10, 14, false)
	k.call("cyl", "pf.cacao.but",Vector3(47.0, 7.02, -0.55), 0.50, 0.06, 14, false)
	k.call("bx",  "pf.copper",   Vector3(47.0, 6.14, 7.86), Vector3(0.58, 0.34, 15.72), true)
	k.call("bx",  "pf.cacao.but",Vector3(47.0, 6.32, 7.86), Vector3(0.40, 0.05, 15.30), false)
	k.call("bx",  "pf.brass",    Vector3(47.0, 6.16, 15.62), Vector3(0.86, 0.64, 0.18), false)   # south wall discharge flange collar!
	for flz: float in [0.8, 3.6, 6.4, 9.2, 12.0, 14.8]:
		k.call("bx", "pf.trav.d", Vector3(47.0, 5.30, flz), Vector3(0.76, 0.20, 0.34), true)
		k.call("bx", "pf.iron",   Vector3(46.76, 5.68, flz), Vector3(0.09, 0.62, 0.09), false)
		k.call("bx", "pf.iron",   Vector3(47.24, 5.68, flz), Vector3(0.09, 0.62, 0.09), false)
		k.call("bx", "pf.iron",   Vector3(47.00, 5.96, flz), Vector3(0.66, 0.08, 0.14), false)

	z.set_meta("cacao_rig", {
		"drums": [drum_a, drum_b],
		"presses": [rig_a, rig_b],
		"lever": press_lever,
	})

	# ---- 5. Cacao-Butter Flume & Husk-Furnace Serving Gallery (X[+28..+38], Z[+16..+26], h = 3.4 m!)
	# West wall offset to x = 28.36 (thickness 0.56) so dark basalt stays cleanly behind two_horns_house's plaster!
	k.call("wall", "pf.basalt", Vector3(28.36, 5.20, 16.0), Vector3(28.36, 5.20, 26.0), 3.40, 0.56, [])
	k.call("wall", "pf.basalt", Vector3(28.36, 5.20, 26.0), Vector3(38.00, 5.20, 26.0), 3.40, 0.65, [])
	k.call("wall", "pf.trav.d", Vector3(38.00, 5.20, 16.0), Vector3(38.00, 5.20, 26.0), 3.40, 0.60, [
		{"u": 5.0, "w": 2.6, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("bx", "pf.cedar",  Vector3(33.2, 8.76, 21.0), Vector3(10.2, 0.32, 10.6), true)
	k.call("bx", "pf.trav",   Vector3(33.2, 8.98, 21.0), Vector3(10.0, 0.14, 10.2), false)   # sunlit travertine roof cap (ZERO exposed black poché next to Azure Cloister!)
	Parts.stacked_barrels_and_crates(k, Vector3(30.6, 5.20, 23.6), "pf.cacao.but")

	# ---- 6. Blazing Orange Roasting-Kiln vs Warm Brass Press-Hall Lighting (4 lights within budget!)
	Parts.hanging_lamp(z, Vector3(37.5, 11.2, -11.0), 13.55, "pf.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(37.5, 11.2,   6.0), 13.55, "pf.glow.fire", "iron")
	Parts.hanging_lamp(z, Vector3(33.2,  7.7,  21.0),  8.56, "pf.glow.fire", "iron")
	var roast_l: OmniLight3D = z.call("lamp", Vector3(40.2, 6.8, -10.7), Color(1.00, 0.42, 0.08), 10.8, 22.0, true)
	z.call("lamp", Vector3(34.5, 9.6, -11.0), Color(1.00, 0.66, 0.28), 5.6, 18.0, false)
	z.call("lamp", Vector3(38.5, 9.6,   6.0), Color(1.00, 0.78, 0.42), 6.8, 22.0, true)
	z.call("lamp", Vector3(33.2, 7.6,  21.0), Color(1.00, 0.66, 0.28), 4.4, 13.0, false)
	z.set_meta("roast_light", roast_l)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "cacao_roaster", Vector3(41.2, 6.4, -10.8), "Tip Raw Cacao Beans into the Bronze Roasting Drum Hopper", func() -> void:
		host.call("action_cacao_roaster")
	)
	z.call("u", "cacao_press_lever", Vector3(37.6, 6.8, 5.8), "Pull the Hydraulic Cacao Press Master Lever", func() -> void:
		host.call("action_cacao_press")
	)
	z.call("u", "cacao_moulds", Vector3(33.0, 6.3, 12.6), "Take a Warm Stamped Phēr Pressed Cacao Cake", func() -> void:
		host.call("action_cacao_moulds")
	, "loot")
