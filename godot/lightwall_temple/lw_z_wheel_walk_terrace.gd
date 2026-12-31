extends RefCounted
## ZONE II: wheel_walk_terrace — BAND 1 CLICK-WHEEL WALK, UPPER VISITOR BALCONY (+5.2 m)
## & BAND 2 FAULT-SCARP HELIOGRAPH LOOKOUT (+10.2 m)!
## Houses:
##   - Band 1 Civic Switchback Landing (y = 0.0 m) directly in front of the battered Potala Temple front
##   - Band 1 Eight-Spoked Gilt Click-Wheel Walk (gz-wheel-walk) with animated lw_ledge_spicule_click_wheel_row_rig
##     (CROSS-ZONE LINK #1: spinning releases chimes into Tea Hall & Count-Wall Temple!)
##   - West Ascent Stairwell climbing cleanly 0.0 -> +5.2 m (Upper Visitor Balcony) -> +10.2 m (Band 2!)
##   - Upper Visitor Balcony (+5.2 m) overlooking the 10.8 m Count-Wall Temple & Indigo-Ruled Count Wall!
##   - Band 2 Sinter Lake Cove Overlook Bench, Carved Opal-Cliff Brow Walk & Eastern Fault-Scarp Heliograph Lookout!
##   - East Cliff Switchback Stairwell descending cleanly +10.2 -> 0.0 m into Glaziers' Tea Hall!

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Band 1 Central Civic Landing (X[-10..+10], Z[+2..+6], y = 0.00 m — split cleanly at x = 0.0!)
	k.call("bx", "lw.stone", Vector3(-5.0, -0.25, 4.0), Vector3(10.0, 0.50, 4.0), true)
	k.call("bx", "lw.stone", Vector3( 5.0, -0.25, 4.0), Vector3(10.0, 0.50, 4.0), true)
	# Dressed-salvage steel guide line leading straight from top of cliff stair into the Temple Narthex!
	k.call("bx", "lw.rail.steel", Vector3(0.0, 0.015, 4.0), Vector3(0.42, 0.03, 3.6), false)
	# Massive battered whitewash retaining mass beneath Band 1 Landing (y = -13.21 .. -0.51 m, flush split at x = 0.0!)
	k.call("bx", "lw.poche", Vector3(-5.00, -6.86, 4.0), Vector3(10.00, 12.70, 3.96), false)
	k.call("bx", "lw.poche", Vector3( 5.00, -6.86, 4.0), Vector3(10.00, 12.70, 3.96), false)
	# South battered alecap-purple parapet along z = 5.82 (open 4.0 m at x[-6.5..-2.5] for switchback top landing!)
	k.call("bx", "lw.whitewash", Vector3(-8.25, 0.54, 5.82), Vector3(3.50, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(-8.25, 1.14, 5.82), Vector3(3.58, 0.16, 0.50), false)
	k.call("bx", "lw.whitewash", Vector3( 3.75, 0.54, 5.82), Vector3(12.5, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3( 3.75, 1.14, 5.82), Vector3(12.6, 0.16, 0.50), false)

	# ---- 2. Band 1 Eight-Spoked Gilt Click-Wheel Walk (gz-wheel-walk: X[-36..-10], Z[+2..+8], y = 0.00 m!)
	k.call("bx", "lw.stone",     Vector3(-23.0, -0.25, 5.0), Vector3(26.0, 0.50, 6.0), true)
	k.call("bx", "lw.whitewash", Vector3(-23.0, -5.36, 5.0), Vector3(25.8, 9.68, 5.8), false)
	k.call("bx", "lw.purple",    Vector3(-23.0, -0.68, 8.06), Vector3(26.0, 0.56, 0.24), false)
	Parts.cholet_frieze(k, Vector3(-35.2, 0.0, 8.04), Vector3(-10.8, 0.0, 8.04), -1.30, Vector3(0, 0, 1))
	# Solid outer parapets (south z=7.80, west x=-35.80) so WalkAudit leaks = 0!
	k.call("bx", "lw.whitewash", Vector3(-23.0, 0.54, 7.80), Vector3(26.0, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(-23.0, 1.14, 7.80), Vector3(26.1, 0.16, 0.50), false)
	k.call("bx", "lw.whitewash", Vector3(-35.80, 0.54, 5.0), Vector3(0.44, 1.08, 5.6), true)
	k.call("bx", "lw.purple",    Vector3(-35.80, 1.14, 5.0), Vector3(0.50, 0.16, 5.7), false)
	k.call("bx", "lw.whitewash", Vector3(-10.18, 0.54, 7.0), Vector3(0.40, 1.08, 1.6), true)
	# Solid west cliff buttress wall closing x=-36.0 behind wheel_walk_west
	k.call("wall", "lw.cliff", Vector3(-36.0, 0.0, 2.0), Vector3(-34.0, 0.0, 2.0), 9.6, 0.60, [])
	# Animated Hero Station #2: Three Eight-Spoked Gilt Spicule Click-Wheel Rows spanning gz-wheel-walk (CROSS-ZONE LINK #1!)
	var cw_rig0 := Parts.rig_spicule_click_wheel_row(k, z, Vector3(-17.4, 0.00, 6.72), PI, lmask)
	var cw_rig  := Parts.rig_spicule_click_wheel_row(k, z, Vector3(-24.0, 0.00, 6.72), PI, lmask)
	var cw_rig2 := Parts.rig_spicule_click_wheel_row(k, z, Vector3(-31.2, 0.00, 6.72), PI, lmask)
	var all_wheels: Array = []
	all_wheels.append_array(cw_rig0["wheels"] as Array)
	all_wheels.append_array(cw_rig["wheels"] as Array)
	all_wheels.append_array(cw_rig2["wheels"] as Array)
	z.set_meta("click_wheels", all_wheels)
	# Cliffside Glazier rest bench & warm glowing amber wall sconces along gz-wheel-walk!
	k.call("bx", "lw.carv.w", Vector3(-20.8, 0.24, 2.72), Vector3(2.20, 0.44, 0.68), true)
	k.call("bx", "lw.rug.teal", Vector3(-20.8, 0.50, 2.72), Vector3(2.08, 0.08, 0.60), false)
	for lx_w: float in [-16.6, -26.8, -33.0]:
		k.call("bx", "lw.bronze.d", Vector3(lx_w, 2.55, 2.46), Vector3(0.14, 0.14, 0.30), false)
		k.call("bx", "lw.lamp.amber", Vector3(lx_w, 2.34, 2.56), Vector3(0.18, 0.26, 0.18), false)
	Parts.frost_willow(k, Vector3(-34.2, 0.00, 3.6), 0.90)

	# ---- 3. West Cliff Ascent Stairwell (temple_ascent_stair: X[-16..-10], Z[-7..+2], y = 0.0 -> +5.2 -> +10.2 m!)
	k.call("bx", "lw.stone.d", Vector3(-13.0, -0.25, -2.5), Vector3(6.0, 0.50, 9.0), true)
	k.call("bx", "lw.poche",   Vector3(-13.0, -6.86, -2.5), Vector3(6.00, 12.70, 9.00), false)
	# Shared boundary walls owned by Zone II: south z=+2.0 (door from wheel_walk_west), north z=-7.0, west x=-16.0 (door at +10.2!)
	k.call("wall", "lw.whitewash", Vector3(-16.0, 0.0, 2.0), Vector3(-10.0, 0.0, 2.0), 13.6, 0.58, [
		{"u": 1.8, "w": 2.2, "y": -0.02, "h": 3.05, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(-14.2, 0.0, 2.0), 2.2, 3.05, 0.58, true)
	k.call("wall", "lw.cliff", Vector3(-16.0, 0.0, -7.0), Vector3(-10.0, 0.0, -7.0), 13.6, 0.60, [])
	k.call("wall", "lw.cliff", Vector3(-16.0, 0.0, -7.0), Vector3(-16.0, 0.0,  2.0), 13.6, 0.60, [
		{"u": 7.6, "w": 2.2, "y": 10.18, "h": 3.05, "orders": 1, "head": "flat"},
	])
	# Solid corner piers sealing BOTH (-16.0, -7.0) AND (-16.0, +2.0) stairwell junctions (eliminates black corner crack in shot 03!)
	k.call("bx", "lw.cliff",     Vector3(-16.0, 6.80, -7.0), Vector3(0.76, 13.6, 0.76), true)
	k.call("bx", "lw.whitewash", Vector3(-16.0, 6.78,  2.02), Vector3(0.78, 13.56, 0.78), true)
	# Stair tower roof cap at y = +13.6 m (solid -> LookAudit holes=0!)
	k.call("bx", "lw.whitewash", Vector3(-13.0, 13.74, -2.5), Vector3(6.6, 0.30, 9.6), true)
	k.call("bx", "lw.purple",    Vector3(-13.0, 14.04, -2.5), Vector3(6.8, 0.32, 9.8), false)
	k.call("bx", "lw.gilt",      Vector3(-13.0, 14.24, -2.5), Vector3(7.0, 0.08, 10.0), false)
	# Central spine divider between up/down flights (x = -13.1, z[-4.7..-0.1])
	k.call("bx", "lw.stone.d", Vector3(-13.1, 5.10, -2.4), Vector3(0.24, 10.1, 4.6), true)
	# Flight A (0.0 -> +2.6, 17 risers @ 15.29 cm): (-14.5, 0.0, 0.1) -> (-14.5, 2.6, -4.9)
	k.call("stair_flight", "lw.stone", Vector3(-14.5, 0.00,  0.1), Vector3(-14.5, 2.60, -4.9), 2.1, 17)
	k.call("bx", "lw.stone", Vector3(-13.0, 2.46, -5.85), Vector3(5.6, 0.28, 1.9), true)
	# Flight B (+2.6 -> +5.2, 17 risers): (-11.6, 2.6, -4.9) -> (-11.6, 5.2, 0.0)
	k.call("stair_flight", "lw.stone", Vector3(-11.6, 2.60, -4.9), Vector3(-11.6, 5.20,  0.0), 2.1, 17)
	# Landing B (+5.20 m -> opens East at x=-10.0 into upper_visitor_balcony!)
	k.call("bx", "lw.stone", Vector3(-13.0, 5.06,  0.85), Vector3(5.9, 0.28, 1.7), true)
	# Flight C (+5.2 -> +7.7, 16 risers @ 15.63 cm): (-14.5, 5.2, 0.0) -> (-14.5, 7.7, -4.8)
	k.call("stair_flight", "lw.stone", Vector3(-14.5, 5.20,  0.0), Vector3(-14.5, 7.70, -4.8), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(-13.0, 7.56, -5.85), Vector3(5.6, 0.28, 2.1), true)
	# Flight D (+7.7 -> +10.2, 16 risers): (-11.6, 7.7, -4.8) -> (-11.6, 10.2, 0.0)
	k.call("stair_flight", "lw.stone", Vector3(-11.6, 7.70, -4.8), Vector3(-11.6, 10.20,  0.0), 2.1, 16)
	# Top Landing D (+10.20 m -> opens West at x=-16.0 onto band2_west_terrace!)
	k.call("bx", "lw.stone", Vector3(-13.0, 10.06,  0.85), Vector3(5.9, 0.28, 1.7), true)

	# ---- 4. UPPER VISITOR BALCONY (+5.20 m, X[-10..+10], Z[-2..+2]) — Overlooking Count-Wall Temple!
	# 0.60 m structural slab (y = 4.60 .. 5.20 m, split cleanly at x = 0.0 for N-S section cut!)
	k.call("bx", "lw.walnut", Vector3(-5.0, 4.90, 0.0), Vector3(10.0, 0.60, 4.0), true)
	k.call("bx", "lw.walnut", Vector3( 5.0, 4.90, 0.0), Vector3(10.0, 0.60, 4.0), true)
	# Carved cedar & gilt viewing balustrade along z = -1.86 looking straight North down into Count-Wall Nave!
	k.call("bx", "lw.carv.w", Vector3(-5.0, 5.72, -1.86), Vector3(9.8, 1.04, 0.22), true)
	k.call("bx", "lw.carv.w", Vector3( 5.0, 5.72, -1.86), Vector3(9.8, 1.04, 0.22), true)
	k.call("bx", "lw.gilt",   Vector3(-5.0, 6.26, -1.86), Vector3(9.8, 0.06, 0.28), false)
	k.call("bx", "lw.gilt",   Vector3( 5.0, 6.26, -1.86), Vector3(9.8, 0.06, 0.28), false)
	for bp: float in [-8.0, -4.0, 0.0, 4.0, 8.0]:
		k.call("bx", "lw.cedar", Vector3(bp, 7.90, -1.86), Vector3(0.28, 5.30, 0.28), false)
	# Woven crimson visitor carpet & low viewing bench on balcony
	k.call("bx", "lw.rug",   Vector3(-4.6, 5.214, 0.1), Vector3(8.2, 0.020, 2.4), false)
	k.call("bx", "lw.rug",   Vector3( 4.6, 5.214, 0.1), Vector3(8.2, 0.020, 2.4), false)

	# ---- 5. BAND 2 WEST TERRACE, CARVED CLIFF-BROW WALK & EASTERN FAULT-SCARP HELIOGRAPH LOOKOUT (+10.20 m!)
	# Band 2 West Terrace (X[-34..-16], Z[-22..+2], y = +10.20 m -> continuous dark poché 7.53..9.96, zero gap in section 20!)
	k.call("bx", "lw.stone.d", Vector3(-25.0, 10.08, -10.0), Vector3(18.0, 0.24, 24.0), true)
	k.call("bx", "lw.poche",   Vector3(-25.0,  8.74, -10.0), Vector3(18.0, 2.44, 24.0), false)
	# Parapets & Band 3 cliff edge bounding Band 2 West Terrace (solid -> leaks=0!)
	k.call("bx", "lw.whitewash", Vector3(-24.6, 10.74,  1.80), Vector3(17.2, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(-24.6, 11.34,  1.80), Vector3(17.3, 0.16, 0.50), false)
	k.call("bx", "lw.cliff",     Vector3(-33.80, 11.60, -10.0), Vector3(0.56, 2.80, 24.0), true)
	k.call("bx", "lw.whitewash", Vector3(-16.18, 10.74, -14.10), Vector3(0.44, 1.08, 14.20), true)
	k.call("bx", "lw.purple",    Vector3(-16.18, 11.34, -14.10), Vector3(0.50, 0.16, 14.30), false)
	k.call("bx", "lw.cliff",     Vector3(-25.0,  11.60, -21.80), Vector3(17.6, 2.80, 0.56), true)
	# Band 2 Sinter Lake Cove Overlook Bench (aligned with SEATS b2_1, b2_2!)
	k.call("bx", "lw.carv.w", Vector3(-24.0, 10.44, 0.25), Vector3(3.2, 0.48, 0.72), true)
	k.call("bx", "lw.cedar",  Vector3(-24.0, 10.88, -0.06), Vector3(3.2, 0.46, 0.12), false)
	Parts.frost_willow(k, Vector3(-31.2, 10.20, -1.6), 1.05)

	# Band 2 Carved Opal-Cliff Brow Walk (X[-16..+10], Z[-30..-22], y = +10.20 m — flush split at x = 0.0!)
	k.call("bx", "lw.stone.d", Vector3(-8.0, 10.08, -26.0), Vector3(16.0, 0.24, 8.0), true)
	k.call("bx", "lw.stone.d", Vector3( 5.0, 10.08, -26.0), Vector3(10.0, 0.24, 8.0), true)
	# Solid rock overburden poché cleanly down to +4.71 m over timetable_back_passage & adit stairs!
	k.call("bx", "lw.poche", Vector3(-8.00, 7.33, -26.0), Vector3(16.00, 5.24, 8.00), false)
	k.call("bx", "lw.poche", Vector3( 5.00, 7.33, -26.0), Vector3(10.00, 5.24, 8.00), false)
	# Stepping apron connecting band2_west_terrace (-16, -22) cleanly to band2_cliff_walk!
	k.call("bx", "lw.stone.d", Vector3(-18.5, 10.08, -24.0), Vector3(5.0, 0.24, 4.0), true)
	k.call("bx", "lw.cliff", Vector3(-21.0, 11.60, -26.0), Vector3(0.56, 2.80, 8.0), true)
	k.call("bx", "lw.cliff", Vector3(-8.0, 14.20, -29.80), Vector3(16.4, 8.00, 0.60), true)
	k.call("bx", "lw.cliff", Vector3( 5.0, 14.20, -29.80), Vector3(10.4, 8.00, 0.60), true)
	# Low parapet along z = -22.15 facing south over the Temple's vaulted roof!
	k.call("bx", "lw.whitewash", Vector3(-5.0, 10.74, -22.15), Vector3(10.0, 1.08, 0.44), true)
	k.call("bx", "lw.whitewash", Vector3( 5.0, 10.74, -22.15), Vector3(10.0, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(-5.0, 11.34, -22.15), Vector3(10.0, 0.16, 0.50), false)
	k.call("bx", "lw.purple",    Vector3( 5.0, 11.34, -22.15), Vector3(10.0, 0.16, 0.50), false)
	# Link parapet around north-east corner at x = 10, z = -24..-30
	k.call("bx", "lw.cliff", Vector3(10.2, 11.60, -27.2), Vector3(0.56, 2.80, 5.6), true)

	# Band 2 Eastern Fault-Scarp Heliograph Lookout (X[+10..+28], Z[-24..+4], y = +10.20 m -> continuous poché 6.53..9.96!)
	k.call("bx", "lw.stone.d", Vector3(19.0, 10.08, -10.0), Vector3(18.0, 0.24, 28.0), true)
	k.call("bx", "lw.poche",   Vector3(19.0,  8.24, -10.0), Vector3(18.0, 3.44, 28.0), false)
	# Parapets & cliff backing around Heliograph Lookout (open at x=10, z[-24..-20] and x=28, z[-0.6..+1.8]!)
	k.call("bx", "lw.whitewash", Vector3(19.0, 10.74,  3.80), Vector3(18.0, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(19.0, 11.34,  3.80), Vector3(18.1, 0.16, 0.50), false)
	k.call("bx", "lw.cliff",     Vector3(19.0, 12.60, -23.80), Vector3(18.0, 4.80, 0.56), true)
	k.call("bx", "lw.whitewash", Vector3(10.18, 10.74, -8.0), Vector3(0.44, 1.08, 23.6), true)
	k.call("bx", "lw.whitewash", Vector3(27.82, 10.74, -12.30), Vector3(0.44, 1.08, 21.80), true)
	k.call("bx", "lw.purple",    Vector3(27.82, 11.34, -12.30), Vector3(0.50, 0.16, 21.90), false)
	k.call("bx", "lw.whitewash", Vector3(27.82, 10.74,   2.8), Vector3(0.44, 1.08,  2.0), true)
	# Shaded Watchman's Timber Gazebo (with stone plinths & carved gilt capitals!) & Brass Speculum Heliograph Rig!
	for gx: float in [16.4, 21.6]:
		for gz: float in [-4.6, 0.6]:
			k.call("bx", "lw.stone.d", Vector3(gx, 10.36, gz), Vector3(0.42, 0.32, 0.42), true)
			k.call("bx", "lw.cedar",   Vector3(gx, 12.05, gz), Vector3(0.24, 3.30, 0.24), true)
			k.call("bx", "lw.carv.w",  Vector3(gx, 13.56, gz), Vector3(0.48, 0.20, 0.48), false)
			k.call("bx", "lw.gilt",    Vector3(gx, 13.68, gz), Vector3(0.54, 0.08, 0.54), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 13.84, -2.0), Vector3(5.8, 0.24, 5.8), false)
	k.call("bx", "lw.purple", Vector3(19.0, 14.08, -2.0), Vector3(6.2, 0.22, 6.2), false)
	k.call("bx", "lw.gilt",   Vector3(19.0, 14.24, -2.0), Vector3(6.4, 0.08, 6.4), false)
	var helio_rig := Parts.fault_scarp_heliograph(k, z, Vector3(19.0, 10.20, -2.0), 0.72, lmask)
	z.set_meta("heliograph_rig", helio_rig)
	# Band 2 Watchman's log table (codex, brass sighting tube & scroll!), lookout bench & tapered swallowtail banner mast!
	Parts.desk(k, Vector3(14.0, 10.20, -6.2), 2.10, 0.84, false)
	k.call("bx", "lw.order.blue", Vector3(13.85, 11.06, -6.2), Vector3(0.62, 0.05, 0.44), false)
	k.call("bx", "lw.gilt",       Vector3(13.85, 11.09, -6.2), Vector3(0.14, 0.02, 0.46), false)
	k.call("bx", "lw.brass",      Vector3(14.55, 11.08, -6.2), Vector3(0.46, 0.09, 0.09), false)
	k.call("bx", "lw.parch",      Vector3(13.30, 11.06, -6.1), Vector3(0.32, 0.06, 0.14), false)
	k.call("bx", "lw.carv.w",     Vector3(24.2, 10.44,  1.6), Vector3(2.8, 0.48, 0.72), true)
	k.call("bx", "lw.rug.teal",   Vector3(24.2, 10.72,  1.6), Vector3(2.6, 0.08, 0.64), false)
	# Graceful tapered triangular highland wind-pennant mast (ZERO blocky F-shaped planks!)
	k.call("cyl", "lw.cedar", Vector3(12.2, 12.60, 2.2), 0.08, 4.80, 8, true)
	k.call("cyl", "lw.gilt",  Vector3(12.2, 15.10, 2.2), 0.04, 0.28, 8, false)
	var mats_ref2: RefCounted = z.get("mats")
	for pi_f in 2:
		var flag_m := MeshInstance3D.new()
		var fp := PrismMesh.new()
		fp.size = Vector3(0.38 if pi_f == 0 else 0.30, 1.38 if pi_f == 0 else 1.08, 0.04)
		fp.left_to_right = 0.5
		flag_m.mesh = fp
		flag_m.position = Vector3(12.2 + (0.72 if pi_f == 0 else 0.58), 14.66 - float(pi_f) * 0.52, 2.2)
		flag_m.rotation = Vector3(0.0, 0.12 if pi_f == 0 else -0.10, -PI * 0.5 - 0.10)
		flag_m.material_override = mats_ref2.call("mat", "lw.purple" if pi_f == 0 else "lw.sash.orange") as Material
		flag_m.layers = lmask
		flag_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(flag_m)
	Parts.frost_willow(k, Vector3(25.2, 10.20, -10.5), 0.92)

	# ---- 6. East Cliff Switchback Stairwell (band2_east_stair: X[+28..+34], Z[-8..+2], y = 0.0 -> +10.2 m!)
	k.call("bx", "lw.stone.d", Vector3(31.0, -0.25, -3.0), Vector3(6.0, 0.50, 10.0), true)
	k.call("bx", "lw.poche",   Vector3(31.0, -6.86, -3.0), Vector3(6.00, 12.70, 10.00), false)
	k.call("wall", "lw.whitewash", Vector3(28.0, 0.0, -8.0), Vector3(28.0, 0.0, 2.0), 13.6, 0.58, [
		{"u": 8.4, "w": 2.2, "y": -0.02, "h": 3.05, "orders": 1, "head": "flat"},
		{"u": 8.4, "w": 2.2, "y": 10.18, "h": 3.05, "orders": 1, "head": "flat"},
	])
	# Frame BOTH Band 1 Tea-Hall stairwell doorway (05) AND Band 2 Lookout stairwell doorway (17) with carved cusped portals!
	Parts.cusped_portal(k, Vector3(28.0,  0.0, 0.4), 2.2, 3.05, 0.58, false)
	Parts.cusped_portal(k, Vector3(28.0, 10.2, 0.4), 2.2, 3.05, 0.58, false)
	# Solid corner pier sealing the (28.0, 2.0) stairwell corner junction (LookAudit backs=0!)
	k.call("bx", "lw.whitewash", Vector3(28.0, 6.80, 2.0), Vector3(0.76, 13.6, 0.76), true)
	k.call("wall", "lw.whitewash", Vector3(34.0, 0.0, -8.0), Vector3(34.0, 0.0, 2.0), 13.6, 0.60, [])
	k.call("wall", "lw.whitewash", Vector3(28.0, 0.0,  2.0), Vector3(34.0, 0.0, 2.0), 13.6, 0.60, [])
	k.call("wall", "lw.cliff",     Vector3(28.0, 0.0, -8.0), Vector3(34.0, 0.0, -8.0), 13.6, 0.60, [])
	k.call("bx", "lw.whitewash", Vector3(31.0, 13.74, -3.0), Vector3(6.6, 0.30, 10.6), true)
	k.call("bx", "lw.purple",    Vector3(31.0, 14.04, -3.0), Vector3(6.8, 0.32, 10.8), false)
	k.call("bx", "lw.stone.d",   Vector3(30.9,  5.10, -3.3), Vector3(0.24, 10.1, 4.9), true)
	# 4 Switchback Flights (64 risers @ 15.94 cm, tread 31.25 cm!)
	k.call("stair_flight", "lw.stone", Vector3(29.5, 0.00, -0.8), Vector3(29.5, 2.55, -5.8), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(31.0, 2.41, -6.85), Vector3(5.6, 0.28, 2.1), true)
	k.call("stair_flight", "lw.stone", Vector3(32.4, 2.55, -5.8), Vector3(32.4, 5.10, -0.8), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(31.0, 4.96,  0.45), Vector3(5.6, 0.28, 2.5), true)
	k.call("stair_flight", "lw.stone", Vector3(29.5, 5.10, -0.8), Vector3(29.5, 7.65, -5.8), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(31.0, 7.51, -6.85), Vector3(5.6, 0.28, 2.1), true)
	k.call("stair_flight", "lw.stone", Vector3(32.4, 7.65, -5.8), Vector3(32.4, 10.20, -0.8), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(31.0, 10.06, 0.45), Vector3(5.9, 0.28, 2.5), true)

	# ---- 7. Zone II Lamps (3 lamps within budget: Click-Wheel Walk, Visitor Balcony & Heliograph!)
	z.call("lamp", Vector3(-24.0, 2.6, 5.5),  Color(1.00, 0.76, 0.42), 3.6, 16.0, false)
	z.call("lamp", Vector3(  0.0, 8.8, 0.0),  Color(0.94, 0.84, 0.68), 3.0, 14.0, false)
	z.call("lamp", Vector3( 19.0, 12.8, -2.0),Color(0.94, 0.96, 1.00), 2.8, 16.0, false)
	Parts.lamp_code_lantern(z, Vector3(-13.0, 8.2, 0.8), 13.5, "green")
	Parts.lamp_code_lantern(z, Vector3( 31.0, 8.2, 0.4), 13.5, "green")

	# ---- 8. Interactive Prompts ([E] & [Alt]) — Gadgets #3, #4 + Balcony & Heliograph!
	z.call("u", "click_wheel_row", Vector3(-24.0, 1.35, 6.2), "Spin the Eight-Spoked Gilt Spicule Click-Wheels", func() -> void:
		host.call("action_spin_click_wheels")
	)
	z.call("u", "band2_overlook_bench", Vector3(-24.0, 10.9, 0.25), "Rest on the Band 2 Sinter Lake Overlook Bench", func() -> void:
		host.call("note", "band2_overlook_bench")
	)
	z.call("u", "visitor_balcony_rail", Vector3(0.0, 6.2, -1.6), "Watch the Count-Wall Floor from the Upper Visitor Balcony", func() -> void:
		host.call("action_watch_balcony")
	)
	z.call("u", "heliograph_lookout", Vector3(19.0, 11.4, -2.0), "Inspect the Band 2 Fault-Scarp Speculum Heliograph", func() -> void:
		host.call("action_use_heliograph")
	)
