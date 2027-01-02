extends RefCounted
## ZONE II: ab_refuge — PILGRIMS' BUTTER-TEA REFUGE, FELT WIND AIRLOCK,
## 8 WOOL SLEEPING ALCOVES & -2.4 m VOLCANIC GEOTHERMAL WARM-VENT CISTERN!
## Houses:
##   - Felt-Curtained Wind Airlock (0.0 m) breaking -7.0 deg C summit gales
##   - Sunken Butter-Tea & Warm-Milk Hearth Hall (-0.8 m, vaulted sod-and-stone ceiling)
##   - Converging forged-iron tripod & Hammered-Copper Butter-Tea Kettle (Gadget #3)
##   - Pilgrim Provisions & Prayer-Ribbon Table (KMoney exchange, Gadget #5)
##   - 8 Wool-Blanketed Pilgrim Sleeping Alcoves (-0.8 m)
##   - Lower Volcanic Geothermal Warm-Vent Cistern (-2.4 m, Gadget #4 — stepped basalt stair balustrade,
##     sunken warm mineral pool w/ bronze lotus spout, oak milk casks & sculpted terracotta amphorae!)
## Split cleanly across z = +3.0 for solid Shot 20 E-W Crest-Ridge Section Cut!

const Parts := preload("res://mt_abora/ab_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Continuous Floor Slabs (split cleanly at z = +3.0 for Shot 20 E-W Cut!)
	# All poché extends uniformly down to y = -16.0 m and up +4 cm inside slab bottoms (ZERO hairline cracks!)
	# refuge_airlock (X[-38..-24], Z[+16..+28], y = 0.0 m)
	k.call("bx", "ab.andesite", Vector3(-31.0, -0.25, 22.0), Vector3(14.0, 0.50, 12.0), true)
	k.call("bx", "ab.poche",    Vector3(-31.0, -8.23, 22.0), Vector3(13.80, 15.54, 11.80), false)
	# butter_tea_hearth (X[-38..-24], Z[-2..+16], y = -0.80 m, split at z = +3.0!)
	k.call("bx", "ab.basalt",   Vector3(-31.0, -1.05,  0.50), Vector3(14.0, 0.50,  5.0), true)
	k.call("bx", "ab.basalt",   Vector3(-31.0, -1.05,  9.50), Vector3(14.0, 0.50, 13.0), true)
	k.call("bx", "ab.poche",    Vector3(-31.0, -8.63,  0.50), Vector3(13.80, 14.74,  4.90), false)
	k.call("bx", "ab.poche",    Vector3(-31.0, -8.63,  9.50), Vector3(13.80, 14.74, 12.80), false)
	k.call("bx", "ab.poche",    Vector3(-31.0, -8.63,  2.94), Vector3(13.80, 14.74,  0.24), false)
	# geothermal_cistern (X[-46..-38], Z[-2..+16], y = -2.40 m, split at z = +3.0!)
	k.call("bx", "ab.basalt.d", Vector3(-42.0, -2.65,  0.50), Vector3( 8.0, 0.50,  5.0), true)
	k.call("bx", "ab.basalt.d", Vector3(-42.0, -2.65,  9.50), Vector3( 8.0, 0.50, 13.0), true)
	k.call("bx", "ab.poche",    Vector3(-42.0, -9.43,  0.50), Vector3( 7.80, 13.14,  4.90), false)
	k.call("bx", "ab.poche",    Vector3(-42.0, -9.43,  9.50), Vector3( 7.80, 13.14, 12.80), false)
	k.call("bx", "ab.poche",    Vector3(-42.0, -9.43,  2.94), Vector3( 7.80, 13.14,  0.24), false)
	# pilgrim_alcoves (X[-46..-24], Z[-12..-2], y = -0.80 m)
	k.call("bx", "ab.basalt",   Vector3(-35.0, -1.05, -7.00), Vector3(22.0, 0.50, 10.0), true)
	k.call("bx", "ab.poche",    Vector3(-35.0, -8.63, -7.00), Vector3(21.80, 14.74, 9.80), false)
	# Descending western volcanic mountain-flank poché off-frame for Shot 20 E-W Crest-Ridge Cut!
	Parts.poche_slope(z, mats_ref, Vector3(-45.90, -2.86, -12.0), Vector3(-96.0, -22.0, -12.0), -16.0, Vector3(0.0, 0.0, 28.0), lmask)

	# ---- 2. Thick Storm-Baffling Basalt Walls (Owns x = -24.0 for Z[-12..+28]!)
	# Walls rise +12 cm into the timber roof soffit (3.92 m) -> ZERO white eave sky-slits in Shot 20!
	k.call("wall", "ab.andesite", Vector3(-24.0,  0.0, 16.0), Vector3(-24.0,  0.0, 28.0), 3.92, 0.65, [
		{"u":  4.0, "w": 2.6, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
		{"u": 10.0, "w": 2.4, "y": -0.02, "h": 2.92, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.andesite", Vector3(-24.0, -0.8, -12.0), Vector3(-24.0, -0.8, 16.0), 4.72, 0.65, [
		{"u":  5.5, "w": 2.4, "y": -0.02, "h": 3.72, "orders": 1, "head": "point"},
		{"u": 19.0, "w": 2.6, "y": -0.02, "h": 3.72, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.andesite", Vector3(-38.0,  0.0, 28.0), Vector3(-24.0,  0.0, 28.0), 3.92, 0.65, [])
	k.call("wall", "ab.andesite", Vector3(-38.0,  0.0, 16.0), Vector3(-38.0,  0.0, 28.0), 3.92, 0.65, [])
	k.call("wall", "ab.andesite", Vector3(-46.0, -2.4, 16.0), Vector3(-38.0, -2.4, 16.0), 6.32, 0.65, [])
	k.call("wall", "ab.andesite", Vector3(-46.0, -2.4, -2.0), Vector3(-46.0, -2.4, 16.0), 6.32, 0.65, [
		{"u": 9.0, "w": 2.2, "y": 3.4, "h": 1.6, "orders": 1, "head": "point"},
	])
	Parts.window_mullions(k, Vector3(-46.0, 1.80, 7.0), 2.2, 1.6, true, true)
	k.call("wall", "ab.andesite", Vector3(-46.0, -0.8, -12.0), Vector3(-46.0, -0.8, -2.0), 4.72, 0.65, [])
	k.call("wall", "ab.andesite", Vector3(-46.0, -0.8, -12.0), Vector3(-24.0, -0.8, -12.0), 4.72, 0.65, [])

	# Internal Partition Walls
	k.call("wall", "ab.tuff", Vector3(-38.0, -0.8, 16.0), Vector3(-24.0, -0.8, 16.0), 4.62, 0.55, [
		{"u": 7.0, "w": 3.2, "y": -0.02, "h": 3.72, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.basalt", Vector3(-38.0, -2.4, -2.0), Vector3(-38.0, -2.4, 16.0), 6.22, 0.55, [
		{"u":  5.0, "w": 3.4, "y": 2.40, "h": 2.20, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 2.6, "y": -0.02,"h": 4.62, "orders": 1, "head": "point"},
	])
	k.call("wall", "ab.tuff", Vector3(-46.0, -2.4, -2.0), Vector3(-38.0, -2.4, -2.0), 6.22, 0.55, [])
	k.call("wall", "ab.tuff", Vector3(-38.0, -0.8, -2.0), Vector3(-24.0, -0.8, -2.0), 4.62, 0.55, [
		{"u": 7.0, "w": 3.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])

	# Corner Masonry Quoins & Section-Cut-Only Wall Poché Cores at z = +2.94 (invisible in perspective Shots 04/05!)
	for qx: float in [-46.0, -38.0, -24.0]:
		for qz: float in [-12.0, -2.0, 16.0]:
			k.call("bx", "ab.basalt.d", Vector3(qx, 1.48, qz), Vector3(0.84, 4.56, 0.84), true)
	Parts.cut_poche(z, mats_ref, Vector3(-24.0, 1.56, 2.94), Vector3(0.42, 4.72, 0.24), lmask)
	Parts.cut_poche(z, mats_ref, Vector3(-38.0, -1.20, 2.94), Vector3(0.36, 2.40, 0.24), lmask)
	Parts.cut_poche(z, mats_ref, Vector3(-38.0,  3.10, 2.94), Vector3(0.36, 1.50, 0.24), lmask)
	Parts.cut_poche(z, mats_ref, Vector3(-46.0,  0.76, 2.94), Vector3(0.42, 6.22, 0.24), lmask)

	# ---- 3. Sod-and-Stone Storm Roof Slabs & Corbelled Cedar Ceilings (split cleanly at z = +3.0!)
	k.call("bx", "ab.walnut", Vector3(-31.0, 3.94, 22.0), Vector3(14.6, 0.28, 12.6), true)
	k.call("bx", "ab.turf",   Vector3(-31.0, 4.18, 22.0), Vector3(13.8, 0.20, 11.8), false)
	k.call("bx", "ab.walnut", Vector3(-35.0, 3.94,  0.50), Vector3(22.7, 0.28,  5.0), true)
	k.call("bx", "ab.walnut", Vector3(-35.0, 3.94,  9.50), Vector3(22.7, 0.28, 13.0), true)
	k.call("bx", "ab.turf",   Vector3(-35.0, 4.18,  0.50), Vector3(21.9, 0.20,  4.8), false)
	k.call("bx", "ab.turf",   Vector3(-35.0, 4.18,  9.50), Vector3(21.9, 0.20, 12.6), false)
	Parts.cut_poche(z, mats_ref, Vector3(-35.0, 4.02, 2.94), Vector3(22.4, 0.38, 0.24), lmask)
	k.call("bx", "ab.walnut", Vector3(-35.0, 3.94, -7.00), Vector3(22.7, 0.28, 10.6), true)
	k.call("bx", "ab.turf",   Vector3(-35.0, 4.18, -7.00), Vector3(21.9, 0.20,  9.8), false)
	# Corbelled Himalayan cedar structural beams aligned strictly onto solid masonry piers (NEVER over arches!)
	for bz: float in [0.4, 5.0, 9.2, 13.8]:
		Parts.corbelled_beam(k, Vector3(-31.0, 3.58, bz), 13.4, true)
	for bx_a: float in [-42.5, -37.5, -32.5, -27.5]:
		Parts.corbelled_beam(k, Vector3(bx_a, 3.58, -7.0), 9.4, false)

	# ---- 4. Gentle Monolithic Stone Interior Stairs + Dressed Cheek Stringers & Balustrades!
	k.call("stair_flight", "ab.sand", Vector3(-31.0,  0.00, 16.10), Vector3(-31.0, -0.80, 14.50), 3.0, 5)
	k.call("stair_flight", "ab.sand", Vector3(-25.60, -0.80,  7.00), Vector3(-23.90, 0.00,  7.00), 2.5, 5)
	# Dressed ruddy-tuff stair cheek curbs anchoring the East Refuge steps solidly into the hearth floor!
	for sz_c: float in [5.66, 8.34]:
		k.call("bx", "ab.basalt.d", Vector3(-24.75, -0.44, sz_c), Vector3(1.82, 0.72, 0.22), true)
		k.call("bx", "ab.tuff",     Vector3(-24.75, -0.04, sz_c), Vector3(1.88, 0.08, 0.28), false)
	k.call("stair_flight", "ab.sand", Vector3(-25.60, -0.80, -6.50), Vector3(-23.90, 0.00, -6.50), 2.3, 5)
	k.call("stair_flight", "ab.sand", Vector3(-37.80, -0.80, 11.00), Vector3(-41.00, -2.40, 11.00), 2.3, 10)
	# Solid Stepped 1.18 m Basalt & Tuff Stair Balustrades guarding BOTH open sides of the Geothermal Stair!
	for bz_bal: float in [9.72, 12.28]:
		for bi in 4:
			var t0 := float(bi) / 4.0
			var bx_s := lerpf(-38.20, -40.60, t0)
			var by_top := lerpf(-0.80, -2.00, t0) + 1.18
			var bh := by_top - (-2.42)
			k.call("bx", "ab.basalt.d", Vector3(bx_s, -2.42 + bh * 0.5, bz_bal), Vector3(0.84, bh, 0.28), true)
			k.call("bx", "ab.tuff",     Vector3(bx_s, by_top + 0.04,    bz_bal), Vector3(0.88, 0.08, 0.34), false)
	# Honest Cedar & Brass Gallery Transom Balustrade + Glowing Arch Lantern in the z=3.0 Hearth-to-Bath Arch!
	k.call("bx", "ab.walnut", Vector3(-38.0, 0.06, 3.0), Vector3(0.68, 0.14, 3.44), false)
	k.call("bx", "ab.cedar",  Vector3(-38.0, 0.86, 3.0), Vector3(0.20, 0.10, 3.32), false)
	for b_z: float in [1.85, 2.42, 3.00, 3.58, 4.15]:
		k.call("cyl", "ab.brass", Vector3(-38.0, 0.48, b_z), 0.032, 0.72, 8, false)
	Parts.hanging_lamp(z, Vector3(-38.0, 1.48, 3.0), 2.18, "ab.glow.candle", "ab.azure")

	# ---- 5. FELT-CURTAINED WIND AIRLOCK DRESSING (Z[+16..+28])
	for cz_c: Array in [
		[Vector3(-24.55, 1.55, 20.0), Vector3(0.08, 2.8, 0.68), Vector3(0.0, 0.0, 1.35)],
		[Vector3(-24.55, 1.55, 26.0), Vector3(0.08, 2.8, 0.68), Vector3(0.0, 0.0, 1.25)],
		[Vector3(-31.0,  1.55, 16.55), Vector3(0.74, 2.8, 0.08), Vector3(1.55, 0.0, 0.0)],
	]:
		var cp: Vector3 = cz_c[0]; var csz: Vector3 = cz_c[1]; var off: Vector3 = cz_c[2]
		k.call("bx", "ab.felt", cp + off, csz, false)
		k.call("bx", "ab.felt", cp - off, csz, false)
		var rod_sz := Vector3(0.06, 0.06, 3.2) if csz.x < 0.2 else Vector3(3.6, 0.06, 0.06)
		k.call("bx", "ab.brass", cp + Vector3(0.0, 1.44, 0.0), rod_sz, false)
	Parts.legged_bench(k, Vector3(-35.6, 0.0, 22.0), 4.8, true)
	k.call("bx", "ab.cedar",  Vector3(-37.56, 1.68, 22.0), Vector3(0.10, 0.20, 6.2), false)
	for pz: float in [19.8, 21.2, 22.6, 24.0]:
		k.call("bx", "ab.wool.b" if int(pz) % 2 == 0 else "ab.wool.o", Vector3(-37.44, 1.22, pz), Vector3(0.12, 0.88, 0.44), false)
	k.call("bx", "ab.rug", Vector3(-31.0, 0.015, 22.0), Vector3(5.6, 0.024, 6.4), false)

	# ---- 6. SUNKEN BUTTER-TEA & SPICED-MILK HEARTH (Gadget #3) + PROVISIONS TABLE (Gadget #5)
	var hp := Vector3(-31.0, -0.80, 7.0)
	k.call("cyl", "ab.basalt.d", hp + Vector3(0.0, 0.24, 0.0), 1.54, 0.48, 12, true)
	k.call("cyl", "ab.tuff",     hp + Vector3(0.0, 0.52, 0.0), 1.62, 0.10, 12, false)
	k.call("cyl", "ab.ash",      hp + Vector3(0.0, 0.42, 0.0), 1.22, 0.10, 12, false)
	k.call("cyl", "ab.ember",    hp + Vector3(0.0, 0.48, 0.0), 0.96, 0.08, 12, false)
	# Suspended hammered-copper butter-tea cauldron over live hearth (Meshy hero PBR + procedural fallback)
	var KMeshy := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")
	var m_caul := KMeshy.place(z, "meshy_xanadu_copper_cauldron", hp + Vector3(0.0, 0.50, 0.0), 0.35, 1.48, true, false, lmask)
	if m_caul == null:
		var apex := hp + Vector3(0.0, 2.32, 0.0)
		for ti in 3:
			var ta := float(ti) * TAU / 3.0 + 0.35
			var foot := hp + Vector3(cos(ta) * 1.18, 0.44, sin(ta) * 1.18)
			var dv := apex - foot
			var leg := MeshInstance3D.new()
			var lcm := CylinderMesh.new(); lcm.top_radius = 0.032; lcm.bottom_radius = 0.042; lcm.height = dv.length() + 0.08; lcm.radial_segments = 8
			leg.mesh = lcm; leg.material_override = mats_ref.call("mat", "ab.iron") as Material
			var up_v := dv.normalized()
			var side_v := up_v.cross(Vector3.UP)
			if side_v.length() < 0.001:
				side_v = Vector3.RIGHT
			side_v = side_v.normalized()
			var fwd_v := side_v.cross(up_v).normalized()
			leg.transform = Transform3D(Basis(side_v, up_v, fwd_v), (foot + apex) * 0.5)
			leg.layers = lmask
			z.add_child(leg)
		k.call("cyl", "ab.iron",  apex, 0.12, 0.10, 10, false)
		k.call("cyl", "ab.iron",  hp + Vector3(0.0, 1.96, 0.0), 0.038, 0.72, 8, false)
		k.call("bx",  "ab.brass", hp + Vector3(0.0, 1.66, 0.0), Vector3(0.56, 0.06, 0.06), false)
		var ket_p: Array[Vector2] = [
			Vector2(0.36, 0.00), Vector2(0.56, 0.18), Vector2(0.58, 0.44),
			Vector2(0.42, 0.62), Vector2(0.46, 0.70), Vector2(0.30, 0.76),
		]
		k.call("lathe_at", "ab.copper", Vector2(hp.x, hp.z), ket_p, 16, hp.y + 0.88)
		k.call("cyl", "ab.gilt", hp + Vector3(0.0, 1.66, 0.0), 0.14, 0.10, 10, false)
	var hood_p: Array[Vector2] = [
		Vector2(1.42, 0.00), Vector2(1.18, 0.42), Vector2(0.70, 0.88), Vector2(0.46, 1.24),
	]
	k.call("lathe_at", "ab.bronze.d", Vector2(hp.x, hp.z), hood_p, 14, hp.y + 2.58)
	# Clear, unmistakable 74 cm forged-iron chimney flue & fireproof ruddy-tuff masonry ceiling thimble piercing timber roof!
	k.call("cyl", "ab.brass",    hp + Vector3(0.0, 2.58, 0.0), 1.46, 0.08, 16, false)
	k.call("cyl", "ab.brass",    Vector3(hp.x, 3.00, hp.z), 0.52, 0.10, 16, false)
	k.call("cyl", "ab.iron",     Vector3(hp.x, 3.52, hp.z), 0.44, 1.04, 14, false)
	k.call("cyl", "ab.copper",   Vector3(hp.x, 3.24, hp.z), 0.47, 0.09, 16, false)
	k.call("bx",  "ab.tuff",     Vector3(hp.x, 3.44, hp.z), Vector3(1.52, 0.14, 1.52), false)
	k.call("bx",  "ab.basalt.d", Vector3(hp.x, 3.74, hp.z), Vector3(1.36, 0.52, 1.36), false)
	k.call("bx",  "ab.tuff",     Vector3(hp.x, 3.60, hp.z), Vector3(1.44, 0.10, 1.44), false)
	# 4 diagonal forged-iron suspension tie-rods anchoring the wide bell rim squarely up to the stone ceiling thimble!
	for ci_h in 4:
		var ca_h := float(ci_h) * PI * 0.5 + PI * 0.25
		var p_rim := Vector3(hp.x + cos(ca_h) * 1.34, hp.y + 2.62, hp.z + sin(ca_h) * 1.34)
		var p_top := Vector3(hp.x + cos(ca_h) * 0.86, 3.44, hp.z + sin(ca_h) * 0.86)
		var ch_dv := p_top - p_rim
		var ch_m := MeshInstance3D.new()
		var ch_cm := CylinderMesh.new(); ch_cm.top_radius = 0.022; ch_cm.bottom_radius = 0.022; ch_cm.height = ch_dv.length(); ch_cm.radial_segments = 6
		ch_m.mesh = ch_cm; ch_m.material_override = mats_ref.call("mat", "ab.iron") as Material
		var ch_up := ch_dv.normalized()
		var ch_side := ch_up.cross(Vector3.UP)
		if ch_side.length() < 0.001:
			ch_side = Vector3.RIGHT
		ch_side = ch_side.normalized()
		ch_m.transform = Transform3D(Basis(ch_side, ch_up, ch_side.cross(ch_up).normalized()), (p_rim + p_top) * 0.5)
		ch_m.layers = lmask
		z.add_child(ch_m)
	var stm := MeshInstance3D.new()
	var scm := CylinderMesh.new(); scm.top_radius = 0.54; scm.bottom_radius = 0.22; scm.height = 1.45; scm.radial_segments = 12
	stm.mesh = scm; stm.material_override = Parts.wispy_steam_mat(Color(0.98, 0.94, 0.88), 0.90)
	stm.position = hp + Vector3(0.0, 2.22, 0.0); stm.layers = lmask; stm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(stm)

	# Warm Refuge Rugs, Legged Himalayan Cedar Benches & Elevated Low Tea-Trays (ZERO cups on floor carpet!)
	k.call("bx", "ab.rug", Vector3(-31.0, -0.785, 7.0), Vector3(8.6, 0.022, 9.6), false)
	Parts.legged_bench(k, Vector3(-28.1, -0.80, 7.0), 6.2, true)
	Parts.legged_bench(k, Vector3(-34.1, -0.80, 7.0), 6.2, true)
	for tx: float in [-29.05, -33.05]:
		for tz: float in [5.5, 8.5]:
			Parts.legged_table(k, Vector3(tx, -0.80, tz), 0.52, 0.84, 0.28, "ab.cedar", "ab.walnut")
			k.call("cyl", "ab.terra", Vector3(tx, -0.46, tz - 0.18), 0.058, 0.12, 8, false)
			k.call("cyl", "ab.milk",  Vector3(tx, -0.40, tz - 0.18), 0.046, 0.02, 8, false)
			k.call("cyl", "ab.copper",Vector3(tx, -0.40, tz + 0.18), 0.095, 0.24, 10, false)
			k.call("cyl", "ab.brass", Vector3(tx, -0.26, tz + 0.18), 0.065, 0.06, 10, false)
	# Stacked alpine cedar firewood cradle + sculpted stoneware milk amphorae!
	k.call("bx", "ab.walnut", Vector3(-35.4, -0.54, 14.0), Vector3(1.6, 0.48, 0.85), true)
	for fw_i in 4:
		k.call("bx", "ab.bark", Vector3(-35.4, -0.22 + float(fw_i % 2) * 0.12, 13.75 + float(fw_i) * 0.16), Vector3(1.35, 0.12, 0.13), false)
	Parts.sculpted_amphora(k, Vector3(-36.4, -0.80, 14.2), "ab.terra", 0.88, true)
	for tz_t: float in [7.2, 13.6]:
		k.call("bx", "ab.gilt",      Vector3(-37.56, 2.38, tz_t), Vector3(0.08, 0.08, 1.85), false)
		k.call("bx", "ab.crimson.c", Vector3(-37.58, 1.25, tz_t), Vector3(0.06, 2.18, 1.62), false)
		k.call("bx", "ab.saffron.c", Vector3(-37.54, 1.25, tz_t), Vector3(0.05, 1.56, 1.04), false)
	# Folded yak-wool pilgrim blanket rack on the south-east hearth flank
	k.call("bx", "ab.walnut", Vector3(-24.65, 0.35, 1.2), Vector3(0.56, 2.15, 2.6), true)
	for bi in 3:
		k.call("bx", "ab.wool.b" if bi % 2 == 0 else "ab.wool.o", Vector3(-24.65, -0.25 + float(bi) * 0.56, 1.2), Vector3(0.46, 0.24, 2.15), false)

	# Pilgrim Provisions & Prayer-Ribbon Table (Gadget #5 — KMoney!) at (-27.2, -0.80, 12.0)
	Parts.legged_table(k, Vector3(-27.2, -0.80, 12.0), 2.4, 1.1, 0.82)
	k.call("bx",  "ab.azure.c", Vector3(-27.2,  0.03, 12.0), Vector3(2.2, 0.025, 0.94), false)
	k.call("cyl", "ab.brass",   Vector3(-27.8,  0.09, 12.0), 0.16, 0.10, 12, false)
	k.call("cyl", "ab.honey",   Vector3(-27.1,  0.11, 12.0), 0.20, 0.14, 12, false)
	k.call("cyl", "ab.terra",   Vector3(-26.55, 0.14, 11.78), 0.09, 0.22, 10, false)
	k.call("cyl", "ab.azure",   Vector3(-26.32, 0.12, 12.16), 0.08, 0.18, 10, false)
	k.call("cyl", "ab.copper",  Vector3(-28.0,  0.20, 11.72), 0.11, 0.30, 10, false)
	k.call("bx", "ab.walnut", Vector3(-24.55, 0.65, 12.0), Vector3(0.46, 2.20, 3.2), true)
	for sh_i in 3:
		var sy := 0.20 + float(sh_i) * 0.62
		k.call("cyl", "ab.terra", Vector3(-24.55, sy, 11.0 + float(sh_i) * 0.45), 0.15, 0.32, 10, false)
		k.call("bx",  "ab.tuff.d", Vector3(-24.55, sy, 12.6 - float(sh_i) * 0.35), Vector3(0.24, 0.22, 0.42), false)

	# ---- 7. EIGHT WOOL-BLANKETED PILGRIM SLEEPING ALCOVES (Z[-12..-2], y = -0.80 m!)
	for ai in 8:
		var col := ai % 4
		var is_n := ai < 4
		var ax := -43.2 + float(col) * 4.4
		var az := -10.3 if is_n else -3.7
		k.call("bx", "ab.walnut", Vector3(ax - 1.55, 0.55, az), Vector3(0.18, 2.70, 2.60), true)
		k.call("bx", "ab.cedar",  Vector3(ax, -0.52, az), Vector3(2.36, 0.36, 1.32), true)
		k.call("bx", "ab.linen",  Vector3(ax, -0.28, az), Vector3(2.22, 0.14, 1.18), false)
		k.call("bx", "ab.wool.b" if ai % 2 == 0 else "ab.wool.o", Vector3(ax + 0.22, -0.18, az), Vector3(1.62, 0.12, 1.12), false)
		k.call("bx", "ab.felt",   Vector3(ax - 0.78, -0.15, az), Vector3(0.42, 0.16, 0.86), false)
	k.call("bx", "ab.rug", Vector3(-35.5, -0.785, -7.0), Vector3(18.0, 0.022, 2.8), false)

	# ---- 8. VOLCANIC GEOTHERMAL WARM-VENT CISTERN (-2.4 m, X[-46..-38], Z[-2..+16] — Gadget #4!)
	for gz_r: float in [0.4, 4.2, 8.0, 12.6]:
		Parts.corbelled_beam(k, Vector3(-42.0, 3.58, gz_r), 7.5, true)
		k.call("bx", "ab.basalt.d", Vector3(-45.52, 0.60, gz_r), Vector3(0.44, 5.80, 0.44), true)
		k.call("bx", "ab.tuff",     Vector3(-45.52, 3.54, gz_r), Vector3(0.54, 0.14, 0.54), false)
	var vp := Vector3(-42.0, -2.40, 6.2)
	k.call("bx", "ab.basalt.d", vp + Vector3(0.0, 0.14, 0.0), Vector3(3.40, 0.28, 3.80), true)
	k.call("bx", "ab.tuff",     vp + Vector3(0.0, 0.30, 0.0), Vector3(3.52, 0.08, 3.92), false)
	k.call("bx", "ab.ember",    vp + Vector3(0.0, 0.22, 0.0), Vector3(2.40, 0.06, 2.80), false)
	for gi in 7:
		var gx := vp.x - 1.05 + float(gi) * 0.35
		k.call("bx", "ab.iron", Vector3(gx, vp.y + 0.33, vp.z), Vector3(0.08, 0.07, 3.00), false)
	for gz_b: float in [-0.9, 0.0, 0.9]:
		k.call("bx", "ab.iron", Vector3(vp.x, vp.y + 0.33, vp.z + gz_b), Vector3(2.50, 0.06, 0.08), false)
	Parts.legged_bench(k, Vector3(-44.6, -2.40, 6.2), 3.6, true)
	k.call("bx", "ab.wool.b", Vector3(-44.6, -1.89, 5.1), Vector3(0.36, 0.12, 0.52), false)
	k.call("bx", "ab.wool.o", Vector3(-44.6, -1.77, 5.1), Vector3(0.32, 0.10, 0.46), false)
	k.call("bx", "ab.linen",  Vector3(-44.6, -1.89, 7.2), Vector3(0.36, 0.10, 0.48), false)
	for st_x: float in [-43.4, -39.6]:
		Parts.legged_table(k, Vector3(st_x, -2.40, 3.15), 0.56, 0.48, 0.42, "ab.cedar.l", "ab.walnut")
	for bk_p: Vector3 in [Vector3(-40.2, -2.40, 2.55), Vector3(-43.8, -2.40, 2.55)]:
		k.call("cyl", "ab.oak",   bk_p + Vector3(0.0, 0.19, 0.0), 0.21, 0.38, 12, true)
		k.call("cyl", "ab.iron",  bk_p + Vector3(0.0, 0.10, 0.0), 0.22, 0.04, 12, false)
		k.call("cyl", "ab.iron",  bk_p + Vector3(0.0, 0.30, 0.0), 0.22, 0.04, 12, false)
		k.call("cyl", "ab.brass", bk_p + Vector3(0.08, 0.44, 0.0), 0.024, 0.36, 8, false)
	k.call("bx", "ab.rug", Vector3(-42.0, -2.382, 9.6), Vector3(4.6, 0.020, 2.8), false)
	Parts.hanging_lamp(z, Vector3(-42.0, 1.35, 6.2), 3.78, "ab.glow.fire", "ab.azure")
	Parts.wall_sconce(k, z, Vector3(-45.45, -0.35, 2.6), Vector3(1.0, 0.0, 0.0), lmask)
	Parts.wall_sconce(k, z, Vector3(-45.45, -0.35, 10.2), Vector3(1.0, 0.0, 0.0), lmask)
	Parts.wall_sconce(k, z, Vector3(-38.55, -0.35, 7.6), Vector3(-1.0, 0.0, 0.0), lmask)
	var v_stm := MeshInstance3D.new()
	var vcm := CylinderMesh.new(); vcm.top_radius = 1.25; vcm.bottom_radius = 0.85; vcm.height = 2.10; vcm.radial_segments = 14
	v_stm.mesh = vcm; v_stm.material_override = Parts.wispy_steam_mat(Color(0.92, 0.84, 0.74), 0.75)
	v_stm.position = vp + Vector3(0.0, 1.35, 0.0); v_stm.layers = lmask; v_stm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(v_stm)

	# Carved Stepped Basalt Warm-Mineral Soaking & Milk-Warming Cistern Basin
	var bp := Vector3(-42.0, -2.40, 0.6)
	k.call("bx", "ab.basalt.d", bp + Vector3(0.0, 0.44,  1.45), Vector3(5.40, 0.88, 0.46), true)
	k.call("bx", "ab.basalt.d", bp + Vector3(0.0, 0.44, -1.45), Vector3(5.40, 0.88, 0.46), true)
	k.call("bx", "ab.basalt.d", bp + Vector3(-2.47, 0.44, 0.0), Vector3(0.46, 0.88, 2.44), true)
	k.call("bx", "ab.basalt.d", bp + Vector3( 2.47, 0.44, 0.0), Vector3(0.46, 0.88, 2.44), true)
	k.call("bx", "ab.tuff",     bp + Vector3(0.0, 0.92,  1.45), Vector3(5.48, 0.09, 0.54), false)
	k.call("bx", "ab.tuff",     bp + Vector3(0.0, 0.92, -1.45), Vector3(5.48, 0.09, 0.54), false)
	k.call("bx", "ab.tuff",     bp + Vector3(-2.47, 0.92, 0.0), Vector3(0.54, 0.09, 2.44), false)
	k.call("bx", "ab.tuff",     bp + Vector3( 2.47, 0.92, 0.0), Vector3(0.54, 0.09, 2.44), false)
	k.call("bx", "ab.mineral.pool", bp + Vector3(0.0, 0.76, 0.0), Vector3(4.52, 0.14, 2.46), false)
	Parts.wood_cask(k, bp + Vector3(-1.10, 0.24, 0.10), 0.72, false)
	Parts.wood_cask(k, bp + Vector3( 1.05, 0.24, -0.15), 0.68, false)
	# Harmonized Carved Dark Basalt & Warm Bronze Spring-Grotto Arch (refined, matte indigo back-panel, zero harsh glare!)
	k.call("bx", "ab.basalt.d", Vector3(-43.44, -0.02, -1.44), Vector3(0.44, 2.74, 0.36), true)
	k.call("bx", "ab.basalt.d", Vector3(-40.56, -0.02, -1.44), Vector3(0.44, 2.74, 0.36), true)
	k.call("bx", "ab.bronze",   Vector3(-43.44,  1.32, -1.38), Vector3(0.52, 0.12, 0.42), false)
	k.call("bx", "ab.bronze",   Vector3(-40.56,  1.32, -1.38), Vector3(0.52, 0.12, 0.42), false)
	k.call("bx", "ab.basalt.d", Vector3(-43.06,  1.18, -1.46), Vector3(0.40, 0.42, 0.30), false)
	k.call("bx", "ab.basalt.d", Vector3(-40.94,  1.18, -1.46), Vector3(0.40, 0.42, 0.30), false)
	k.call("bx", "ab.basalt.d", Vector3(-42.00,  1.54, -1.44), Vector3(3.38, 0.32, 0.40), false)
	k.call("bx", "ab.tuff.d",   Vector3(-42.00,  1.80, -1.42), Vector3(2.54, 0.24, 0.38), false)
	k.call("bx", "ab.bronze",   Vector3(-42.00,  2.00, -1.40), Vector3(1.56, 0.14, 0.34), false)
	k.call("bx", "ab.azure.c",  Vector3(-42.00, -0.05, -1.58), Vector3(2.44, 2.76, 0.12), false)
	k.call("cyl","ab.gilt",     Vector3(-42.00,  0.86, -1.46), 0.32, 0.08, 14, false)
	k.call("cyl","ab.brass",    Vector3(-42.00, -1.05, -1.24), 0.22, 0.20, 12, false)
	k.call("bx", "ab.bronze",   Vector3(-42.00, -1.05, -0.96), Vector3(0.14, 0.14, 0.56), false)
	k.call("cyl","ab.mineral.pool", Vector3(-42.00, -1.42, -0.74), 0.048, 0.64, 8, false)
	for ci in 3:
		Parts.wood_cask(k, Vector3(-44.0 + float(ci) * 1.45, -2.40, 14.2), 1.02, true)
	Parts.sculpted_amphora(k, Vector3(-44.7, -2.40, 2.6), "ab.terra", 0.96, true)
	Parts.sculpted_amphora(k, Vector3(-44.7, -2.40, 3.8), "ab.azure", 0.88, true)

	# ---- 9. Cozy Deep-Amber Hearth & Beeswax Sconces (5 active lamps within 26-lamp total budget!)
	Parts.hanging_lamp(z, Vector3(-31.0, 2.86, 22.0), 3.78, "ab.glow.candle", "ab.azure")
	z.call("lamp", Vector3(-31.0, 2.65, 22.0), Color(1.00, 0.70, 0.34), 2.8, 14.0, false)
	z.call("lamp", Vector3(-31.0, 0.65, 7.0), Color(1.00, 0.58, 0.20), 4.8, 18.0, true)
	Parts.hanging_lamp(z, Vector3(-27.2, 2.75, 11.8), 3.78, "ab.glow.fire", "ab.azure")
	z.call("lamp", Vector3(-27.2, 2.55, 11.8), Color(1.00, 0.74, 0.38), 3.2, 14.0, false)
	Parts.hanging_lamp(z, Vector3(-35.0, 2.75, -7.0), 3.78, "ab.glow.candle", "ab.azure")
	z.call("lamp", Vector3(-35.0, 2.55, -7.0), Color(1.00, 0.68, 0.32), 3.2, 16.0, false)
	Parts.wall_sconce(k, z, Vector3(-37.6, 1.35, 4.0), Vector3(1.0, 0.0, 0.0), lmask)
	Parts.wall_sconce(k, z, Vector3(-24.4, 1.35, 4.0), Vector3(-1.0, 0.0, 0.0), lmask)
	z.call("lamp", Vector3(-42.0, 0.15, 6.2), Color(1.00, 0.60, 0.24), 4.8, 18.0, false)

	# ---- 10. Interactive Prompts (Gadgets #3, #4, #5 + Geothermal Mineral Cistern!)
	z.call("u", "butter_tea_kettle", Vector3(-31.0, 0.5, 7.0),
		"Pour Steaming Butter-Tea & Spiced Milk",
		func() -> void: host.call("action_butter_tea"), "use", {"reach": 4.2})
	z.call("u", "geothermal_vent", Vector3(-42.0, -1.6, 6.2),
		"Warm Hands over Volcanic Geothermal Vent Grate",
		func() -> void: host.call("action_geothermal_vent"), "use", {"reach": 4.0})
	z.call("u", "geothermal_bath_cistern", Vector3(-42.0, -1.3, 1.6),
		"Wash Climb Dust in Steaming Geothermal Mineral Cistern",
		func() -> void: host.call("action_geothermal_bath"), "use", {"reach": 4.2})
	z.call("u", "provisions_table", Vector3(-27.2, 0.2, 12.0),
		"Exchange Quds for Honey Cakes & Prayer Ribbons",
		func() -> void: host.call("action_provisions_table"), "take", {"reach": 3.8})
