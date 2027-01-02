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

	# ---- 1. Band 1 Central Civic Landing (X[-10..+10], Z[+2..+6], y = 0.00 m — split cleanly at x = -0.02!)
	k.call("bx", "lw.stone", Vector3(-5.01, -0.25, 4.0), Vector3(9.98, 0.50, 4.0), true)
	k.call("bx", "lw.stone", Vector3( 4.99, -0.25, 4.0), Vector3(10.02, 0.50, 4.0), true)
	# Dressed-salvage steel guide line leading straight from top of cliff stair into the Temple Narthex!
	k.call("bx", "lw.rail.steel", Vector3(0.0, 0.015, 4.0), Vector3(0.42, 0.03, 3.6), false)
	# Massive retaining poché beneath Band 1 Landing (y = -13.21 .. -0.52 m, flush split at x = -0.02!)
	k.call("bx", "lw.poche", Vector3(-5.01, -6.87, 4.0), Vector3(9.98, 12.68, 3.96), false)
	k.call("bx", "lw.poche", Vector3( 4.99, -6.87, 4.0), Vector3(10.02, 12.68, 3.96), false)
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
	# Solid west cliff buttress wall closing x=-36.0 behind wheel_walk_west + CARVED TIBETAN CLIFF-SHRINE TERMINUS (kills black wall in 03!)
	k.call("wall", "lw.whitewash", Vector3(-36.0, 0.0, 2.0), Vector3(-34.0, 0.0, 2.0), 9.6, 0.60, [])
	k.call("bx", "lw.whitewash", Vector3(-35.62, 2.30, 5.00), Vector3(0.56, 4.60, 5.40), true)
	k.call("bx", "lw.purple",    Vector3(-35.56, 4.72, 5.00), Vector3(0.72, 0.34, 5.60), false)
	k.call("bx", "lw.gilt",      Vector3(-35.54, 4.94, 5.00), Vector3(0.78, 0.10, 5.70), false)
	Parts.cusped_portal(k, Vector3(-35.34, 0.0, 5.00), 2.20, 3.10, 0.36, false)
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable"), 1.38, 1.38, Vector3(-35.28, 2.15, 5.00), Vector3(0.0, PI * 0.5, 0.0), lmask, (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material)
	k.call("bx", "lw.stone.d",   Vector3(-35.12, 0.42, 5.00), Vector3(0.62, 0.84, 1.90), true)
	k.call("cyl","lw.celadon",   Vector3(-35.06, 0.94, 4.55), 0.14, 0.24, 10, false)
	k.call("cyl","lw.brass",     Vector3(-35.06, 0.94, 5.45), 0.14, 0.24, 10, false)
	# Animated Hero Station #2: Three Eight-Spoked Gilt Spicule Click-Wheel Rows spanning gz-wheel-walk (CROSS-ZONE LINK #1!)
	var cw_rig0 := Parts.rig_spicule_click_wheel_row(k, z, Vector3(-17.4, 0.00, 6.72), PI, lmask)
	var cw_rig  := Parts.rig_spicule_click_wheel_row(k, z, Vector3(-24.0, 0.00, 6.72), PI, lmask)
	var cw_rig2 := Parts.rig_spicule_click_wheel_row(k, z, Vector3(-31.2, 0.00, 6.72), PI, lmask)
	var all_wheels: Array = []
	all_wheels.append_array(cw_rig0["wheels"] as Array)
	all_wheels.append_array(cw_rig["wheels"] as Array)
	all_wheels.append_array(cw_rig2["wheels"] as Array)
	z.set_meta("click_wheels", all_wheels)
	# Cliffside Glazier rest bench, wheel-oiling tool crate, stacked spare moonglass cylinders, woven reed mats & warm amber wall sconces (03!)
	k.call("bx", "lw.carv.w",  Vector3(-20.8, 0.24, 2.72), Vector3(2.20, 0.44, 0.68), true)
	k.call("bx", "lw.rug.teal",Vector3(-20.8, 0.50, 2.72), Vector3(2.08, 0.08, 0.60), false)
	k.call("bx", "lw.oak",     Vector3(-19.1, 0.28, 2.74), Vector3(0.76, 0.54, 0.56), true)
	k.call("cyl","lw.brass",   Vector3(-19.1, 0.66, 2.74), 0.11, 0.24, 10, false)
	k.call("bx", "lw.oak",     Vector3(-28.4, 0.28, 2.74), Vector3(1.10, 0.56, 0.58), true)
	k.call("bx", "lw.gilt",    Vector3(-28.4, 0.62, 2.74), Vector3(0.86, 0.12, 0.42), false)
	# Extra lived-in Click-Wheel Walk craft props: woven reed prayer runners, brass incense bowls & spare glass-cylinder carrier crate!
	k.call("bx", "lw.reed",    Vector3(-17.4, 0.012, 5.10), Vector3(2.40, 0.020, 0.96), false)
	k.call("bx", "lw.reed",    Vector3(-24.0, 0.012, 5.10), Vector3(2.40, 0.020, 0.96), false)
	k.call("bx", "lw.oak",     Vector3(-21.2, 0.26, 7.15), Vector3(0.92, 0.52, 0.64), true)
	k.call("cyl","lw.pane.raw",Vector3(-21.0, 0.66, 7.15), 0.12, 0.28, 10, false)
	k.call("cyl","lw.pane.raw",Vector3(-21.4, 0.66, 7.15), 0.12, 0.28, 10, false)
	k.call("cyl","lw.celadon", Vector3(-14.6, 0.34, 7.10), 0.24, 0.68, 12, true)
	for lx_w: float in [-16.6, -26.8, -33.0]:
		Parts.caged_lantern(z, Vector3(lx_w, 2.38, 2.66), lmask, "lw.lamp.amber", Vector3(0, 0, -1))
	Parts.frost_willow(k, Vector3(-34.1, 0.00, 3.2), 0.86, true)

	# ---- 3. West Cliff Ascent Stairwell (temple_ascent_stair: X[-16..-10], Z[-7..+2], y = 0.0 -> +5.2 -> +10.2 m!)
	k.call("bx", "lw.stone.d", Vector3(-13.0, -0.25, -2.5), Vector3(6.0, 0.50, 9.0), true)
	k.call("bx", "lw.poche",   Vector3(-13.0, -6.86, -2.5), Vector3(6.00, 12.70, 9.00), false)
	k.call("wall", "lw.whitewash", Vector3(-16.0, 0.0, 2.0), Vector3(-10.0, 0.0, 2.0), 13.6, 0.58, [
		{"u": 1.8, "w": 2.2, "y": -0.02, "h": 3.05, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(-14.2, 0.0, 2.0), 2.2, 3.05, 0.58, true)
	# ARTICULATED POTALA TOWER FACADE ON STAIRWELL SOUTH WALL (fixes blank white box tower in shots 01 & 04!)
	Parts.cholet_frieze(k, Vector3(-15.5, 0.0, 2.36), Vector3(-10.5, 0.0, 2.36), 4.65, Vector3(0, 0, 1))
	Parts.cholet_frieze(k, Vector3(-15.5, 0.0, 2.36), Vector3(-10.5, 0.0, 2.36), 9.45, Vector3(0, 0, 1))
	var m_st_glass := StandardMaterial3D.new()
	m_st_glass.albedo_color = Color(0.46, 0.60, 0.72)
	m_st_glass.roughness = 0.12
	m_st_glass.metallic = 0.32
	m_st_glass.emission_enabled = true
	m_st_glass.emission = Color(0.48, 0.62, 0.74)
	m_st_glass.emission_energy_multiplier = 0.52
	z.set_meta("tower_moonglass_mat", m_st_glass)
	Parts.trapezoid_moonglass_window(k, z, Vector3(-13.0, 6.95, 2.38), 1.95, 2.15, true, lmask, m_st_glass)
	Parts.trapezoid_moonglass_window(k, z, Vector3(-13.0, 11.45, 2.38), 1.85, 1.85, true, lmask, m_st_glass)
	# Gilded 8-spoked Tungang rail-wheel relief medallion crowning stairwell mid-band!
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable"), 1.32, 1.05, Vector3(-13.0, 3.65, 2.36), Vector3.ZERO, lmask, (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material)
	k.call("wall", "lw.cliff", Vector3(-16.0, 0.0, -7.0), Vector3(-10.0, 0.0, -7.0), 13.6, 0.60, [])
	k.call("wall", "lw.cliff", Vector3(-16.0, 0.0, -7.0), Vector3(-16.0, 0.0,  2.0), 13.6, 0.60, [
		{"u": 7.6, "w": 2.2, "y": 10.18, "h": 3.05, "orders": 1, "head": "flat"},
	])
	# Solid corner piers sealing BOTH (-16.0, -7.0) AND (-16.0, +2.0) stairwell junctions!
	k.call("bx", "lw.cliff",     Vector3(-16.0, 6.80, -7.0), Vector3(0.76, 13.6, 0.76), true)
	k.call("bx", "lw.whitewash", Vector3(-16.0, 6.78,  2.02), Vector3(0.78, 13.56, 0.78), true)
	# Solid upper East sidewall closing temple_ascent_stair cleanly above Count Wall Temple roof (y = 10.80..13.60 -> ZERO sky slit in Section 19!)
	k.call("bx", "lw.whitewash", Vector3(-10.0, 12.22, -2.5), Vector3(0.58, 2.84, 9.0), true)
	k.call("bx", "lw.purple",    Vector3(-10.0, 13.46, -2.5), Vector3(0.64, 0.28, 9.1), false)
	# Stair tower roof cap at y = +13.6 m (solid -> LookAudit holes=0!)
	k.call("bx", "lw.whitewash", Vector3(-13.0, 13.74, -2.5), Vector3(6.6, 0.30, 9.6), true)
	k.call("bx", "lw.purple",    Vector3(-13.0, 14.04, -2.5), Vector3(6.8, 0.32, 9.8), false)
	k.call("bx", "lw.gilt",      Vector3(-13.0, 14.24, -2.5), Vector3(7.0, 0.08, 10.0), false)
	k.call("bx", "lw.stone.d",   Vector3(-13.1, 5.10, -2.4), Vector3(0.24, 10.1, 4.6), true)
	# Flight A -> B -> C -> D (0.0 -> +5.2 Balcony -> +10.2 Band 2)
	k.call("stair_flight", "lw.stone", Vector3(-14.5, 0.00,  0.1), Vector3(-14.5, 2.60, -4.9), 2.1, 17)
	k.call("bx", "lw.stone", Vector3(-13.0, 2.46, -5.85), Vector3(5.6, 0.28, 1.9), true)
	k.call("stair_flight", "lw.stone", Vector3(-11.6, 2.60, -4.9), Vector3(-11.6, 5.20,  0.0), 2.1, 17)
	k.call("bx", "lw.stone", Vector3(-13.0, 5.06,  0.85), Vector3(5.9, 0.28, 1.7), true)
	k.call("stair_flight", "lw.stone", Vector3(-14.5, 5.20,  0.0), Vector3(-14.5, 7.70, -4.8), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(-13.0, 7.56, -5.85), Vector3(5.6, 0.28, 2.1), true)
	k.call("stair_flight", "lw.stone", Vector3(-11.6, 7.70, -4.8), Vector3(-11.6, 10.20,  0.0), 2.1, 16)
	k.call("bx", "lw.stone", Vector3(-13.0, 10.06,  0.85), Vector3(5.9, 0.28, 1.7), true)

	# ---- 4. UPPER VISITOR BALCONY (+5.20 m, X[-10..+10], Z[-2..+2]) — Dressed Carved Cedar & Stone Balustrade (Shot 08!)
	k.call("bx", "lw.walnut", Vector3(-5.01, 4.90, 0.0), Vector3(9.98, 0.60, 4.0), true)
	k.call("bx", "lw.walnut", Vector3( 4.99, 4.90, 0.0), Vector3(10.02, 0.60, 4.0), true)
	k.call("bx", "lw.poche",  Vector3(-5.01, 4.90, 0.0), Vector3(9.94, 0.48, 3.88), false)
	k.call("bx", "lw.stone.d", Vector3(-5.01, 5.30, -1.86), Vector3(9.80, 0.20, 0.30), true)
	k.call("bx", "lw.stone.d", Vector3( 4.99, 5.30, -1.86), Vector3(9.80, 0.20, 0.30), true)
	k.call("bx", "lw.carv.w",  Vector3(-5.01, 5.76, -1.86), Vector3(9.76, 0.72, 0.20), true)
	k.call("bx", "lw.carv.w",  Vector3( 4.99, 5.76, -1.86), Vector3(9.76, 0.72, 0.20), true)
	k.call("bx", "lw.cedar",   Vector3(-5.01, 6.20, -1.86), Vector3(9.88, 0.14, 0.34), false)
	k.call("bx", "lw.cedar",   Vector3( 4.99, 6.20, -1.86), Vector3(9.88, 0.14, 0.34), false)
	k.call("bx", "lw.gilt",    Vector3(-5.01, 6.28, -1.86), Vector3(9.86, 0.03, 0.22), false)
	k.call("bx", "lw.gilt",    Vector3( 4.99, 6.28, -1.86), Vector3(9.86, 0.03, 0.22), false)
	k.call("bx", "lw.gilt",    Vector3(-5.01, 6.11, -1.70), Vector3(9.80, 0.05, 0.04), false)
	k.call("bx", "lw.gilt",    Vector3( 4.99, 6.11, -1.70), Vector3(9.80, 0.05, 0.04), false)
	for stx: float in [-9.0, -7.0, -6.0, -5.0, -3.0, -2.0, -1.0, 1.0, 2.0, 3.0, 5.0, 6.0, 7.0, 9.0]:
		k.call("bx", "lw.stone.d", Vector3(stx, 5.76, -1.73), Vector3(0.13, 0.68, 0.08), false)
	for bp: float in [-8.0, -4.0, 0.0, 4.0, 8.0]:
		k.call("bx", "lw.walnut", Vector3(bp, 7.90, -1.86), Vector3(0.28, 5.30, 0.28), false)
		k.call("bx", "lw.gilt",   Vector3(bp, 10.42, -1.86), Vector3(0.38, 0.14, 0.38), false)
	k.call("bx", "lw.rug",   Vector3(-4.6, 5.214, 0.1), Vector3(8.2, 0.020, 2.4), false)
	k.call("bx", "lw.rug",   Vector3( 4.6, 5.214, 0.1), Vector3(8.2, 0.020, 2.4), false)

	# ---- 5. BAND 2 WEST TERRACE, CARVED CLIFF-BROW WALK & EASTERN FAULT-SCARP HELIOGRAPH LOOKOUT (+10.20 m!)
	k.call("bx", "lw.stone.d", Vector3(-25.0, 10.08, -16.26), Vector3(18.0, 0.24, 11.48), true)
	k.call("bx", "lw.stone.d", Vector3(-25.0, 10.08,  -4.24), Vector3(18.0, 0.24, 12.48), true)
	k.call("bx", "lw.poche",   Vector3(-25.0,  8.58, -16.26), Vector3(18.0, 2.72, 11.46), false)
	k.call("bx", "lw.poche",   Vector3(-25.0,  8.58,  -4.24), Vector3(18.0, 2.72, 12.46), false)
	# Potala battered whitewash attic-gallery curtain wall clothing the Band 1->2 South face (X[-34..-16], y=7.2..10.2, z=+2.0 -> ZERO dark void slot in 01/04!)
	k.call("bx", "lw.whitewash", Vector3(-25.0,  8.72,  2.14), Vector3(18.0, 3.04, 0.44), false)
	k.call("bx", "lw.purple",    Vector3(-25.0,  9.92,  2.38), Vector3(18.2, 0.56, 0.24), false)
	k.call("bx", "lw.gilt",      Vector3(-25.0, 10.24,  2.42), Vector3(18.4, 0.08, 0.28), false)
	Parts.cholet_frieze(k, Vector3(-33.4, 7.2, 2.40), Vector3(-16.6, 7.2, 2.40), 2.15, Vector3(0, 0, 1))
	for awx: float in [-31.0, -27.0, -23.0, -19.0]:
		Parts.trapezoid_moonglass_window(k, z, Vector3(awx, 8.30, 2.40), 1.55, 1.30, true, lmask, m_st_glass)
	k.call("bx", "lw.whitewash", Vector3(-24.6, 10.74,  1.80), Vector3(17.2, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(-24.6, 11.34,  1.80), Vector3(17.3, 0.16, 0.50), false)
	k.call("bx", "lw.cliff",     Vector3(-33.80, 11.60, -10.0), Vector3(0.56, 2.80, 24.0), true)
	k.call("bx", "lw.whitewash", Vector3(-16.18, 10.74, -14.10), Vector3(0.44, 1.08, 14.20), true)
	k.call("bx", "lw.purple",    Vector3(-16.18, 11.34, -14.10), Vector3(0.50, 0.16, 14.30), false)
	k.call("bx", "lw.cliff",     Vector3(-27.2,  11.60, -21.80), Vector3(13.2, 2.80, 0.56), true)
	k.call("bx", "lw.carv.w", Vector3(-24.0, 10.44, 0.25), Vector3(3.2, 0.48, 0.72), true)
	k.call("bx", "lw.cedar",  Vector3(-24.0, 10.88, -0.06), Vector3(3.2, 0.46, 0.12), false)
	Parts.frost_willow(k, Vector3(-31.2, 10.20, -1.6), 1.05, true)
	# BAND 2 ROOFTOP SOLAR HELIOSTAT COLLECTOR CUPOLA — DEAD-PLUMB ABOVE GLASSWORKS OPTICAL LIGHT-PIPE (-19.0, -18.2)!
	# Proves 100% honest roof-to-mirror solar shaft architecture in Section 20!
	k.call("cyl", "lw.stone.d",  Vector3(-19.0, 10.56, -18.2), 0.94, 0.72, 12, true)
	k.call("cyl", "lw.gilt",     Vector3(-19.0, 10.95, -18.2), 0.98, 0.08, 12, false)
	k.call("cyl", "lw.bronze.d", Vector3(-19.0, 11.38, -18.2), 0.34, 1.18, 16, true)
	k.call("cyl", "lw.brass",    Vector3(-19.0, 11.88, -18.2), 0.42, 0.12, 16, false)
	k.call("cyl", "lw.lamp.white", Vector3(-19.0, 11.96, -18.2), 0.30, 0.05, 16, false)
	for hx_p: float in [-19.86, -18.14]:
		for hz_p: float in [-19.06, -17.34]:
			k.call("bx", "lw.cedar", Vector3(hx_p, 11.75, hz_p), Vector3(0.18, 2.38, 0.18), true)
			k.call("bx", "lw.gilt",  Vector3(hx_p, 12.92, hz_p), Vector3(0.24, 0.09, 0.24), false)
	k.call("bx", "lw.purple", Vector3(-19.0, 13.12, -18.2), Vector3(2.40, 0.28, 2.40), false)
	k.call("bx", "lw.gilt",   Vector3(-19.0, 13.32, -18.2), Vector3(2.54, 0.10, 2.54), false)
	k.call("cyl","lw.gilt",   Vector3(-19.0, 13.66, -18.2), 0.12, 0.60, 8, false)
	# Tilted 45-deg rooftop brass-and-speculum solar collector mirror angled skyward inside the cupola (clearly visible in Section 20!)
	var hm_n := Node3D.new(); hm_n.position = Vector3(-19.0, 12.38, -18.2); hm_n.rotation.x = 0.72; z.add_child(hm_n)
	var m_hm_g: Material = (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material
	var hm_f := CylinderMesh.new(); hm_f.top_radius = 0.56; hm_f.bottom_radius = 0.56; hm_f.height = 0.08; hm_f.radial_segments = 12
	Parts._add_m(hm_n, hm_f, m_hm_g, Vector3.ZERO, Vector3.ZERO, lmask, false)
	var hm_d := CylinderMesh.new(); hm_d.top_radius = 0.48; hm_d.bottom_radius = 0.48; hm_d.height = 0.10; hm_d.radial_segments = 16
	Parts._add_m(hm_n, hm_d, Parts.speculum_mirror_mat(), Vector3.ZERO, Vector3.ZERO, lmask, false)
	# Furnish Band 2 West Terrace (Z[-19..-13], visible in Section 20 top-left!) cleanly flanking the rooftop Heliostat Cupola!
	Parts.frost_willow(k, Vector3(-30.6, 10.20, -16.2), 0.94, true)
	Parts.frost_willow(k, Vector3(-22.2, 10.20, -16.2), 0.88, true)
	k.call("bx", "lw.carv.w", Vector3(-26.4, 10.46, -15.4), Vector3(3.2, 0.52, 0.84), true)
	k.call("bx", "lw.rug.teal", Vector3(-26.4, 10.76, -15.4), Vector3(2.9, 0.08, 0.72), false)
	for px_w2: float in [-28.8, -24.0]:
		k.call("cyl", "lw.stone.d", Vector3(px_w2, 10.50, -15.4), 0.34, 0.60, 10, true)
		k.call("cyl", "lw.gilt",    Vector3(px_w2, 11.12, -15.4), 0.24, 0.64, 8, false)
		k.call("cyl", "lw.purple",  Vector3(px_w2, 11.50, -15.4), 0.32, 0.14, 8, false)

	# Band 2 Carved Opal-Cliff Brow Walk (X[-16..+10], Z[-30..-22], y = +10.20 m — flush split at x = -0.02!)
	k.call("bx", "lw.stone.d", Vector3(-8.01, 10.08, -26.0), Vector3(15.98, 0.24, 8.0), true)
	k.call("bx", "lw.stone.d", Vector3( 4.99, 10.08, -26.0), Vector3(10.02, 0.24, 8.0), true)
	k.call("bx", "lw.poche", Vector3(-8.01, 7.18, -26.0), Vector3(15.98, 5.52, 8.00), false)
	k.call("bx", "lw.poche", Vector3( 4.99, 7.18, -26.0), Vector3(10.02, 5.52, 8.00), false)
	k.call("bx", "lw.stone.d", Vector3(-18.5, 10.08, -24.0), Vector3(5.0, 0.24, 4.0), true)
	k.call("bx", "lw.cliff", Vector3(-21.0, 11.60, -26.0), Vector3(0.56, 2.80, 8.0), true)
	# Retaining cliff face behind Brow Walk seated flush beneath North rock overburden (ZERO vertical tick in Section 19!)
	k.call("bx", "lw.cliff", Vector3(-8.01, 12.00, -29.80), Vector3(16.38, 3.60, 0.60), true)
	k.call("bx", "lw.cliff", Vector3( 4.99, 12.00, -29.80), Vector3(10.42, 3.60, 0.60), true)
	k.call("bx", "lw.whitewash", Vector3(-5.01, 10.74, -22.15), Vector3(9.98, 1.08, 0.44), true)
	k.call("bx", "lw.whitewash", Vector3( 4.99, 10.74, -22.15), Vector3(10.02, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(-5.01, 11.34, -22.15), Vector3(9.98, 0.16, 0.50), false)
	k.call("bx", "lw.purple",    Vector3( 4.99, 11.34, -22.15), Vector3(10.02, 0.16, 0.50), false)
	k.call("bx", "lw.cliff", Vector3(10.2, 11.60, -27.2), Vector3(0.56, 2.80, 5.6), true)

	# Band 2 Eastern Fault-Scarp Heliograph Lookout (X[+10..+28], Z[-24..+4], y = +10.20 m) — SOLID POCHÉ 6.22..9.94!
	k.call("bx", "lw.stone.d", Vector3(19.0, 10.08, -17.26), Vector3(18.0, 0.24, 13.48), true)
	k.call("bx", "lw.stone.d", Vector3(19.0, 10.08,  -3.24), Vector3(18.0, 0.24, 14.48), true)
	k.call("bx", "lw.poche",   Vector3(19.0,  8.08, -17.26), Vector3(18.0, 3.72, 13.46), false)
	k.call("bx", "lw.poche",   Vector3(19.0,  8.08,  -3.24), Vector3(18.0, 3.72, 14.46), false)
	k.call("bx", "lw.slate",   Vector3(19.0, 10.21, -2.0), Vector3(6.60, 0.03, 6.60), false)
	k.call("bx", "lw.stone",   Vector3(19.0, 10.225, -2.0), Vector3(6.10, 0.02, 6.10), false)
	k.call("bx", "lw.whitewash", Vector3(19.0, 10.74,  3.80), Vector3(18.0, 1.08, 0.44), true)
	k.call("bx", "lw.purple",    Vector3(19.0, 11.34,  3.80), Vector3(18.1, 0.16, 0.50), false)
	k.call("bx", "lw.cliff",     Vector3(19.0, 12.60, -23.80), Vector3(18.0, 4.80, 0.56), true)
	k.call("bx", "lw.whitewash", Vector3(10.18, 10.74, -8.0), Vector3(0.44, 1.08, 23.6), true)
	k.call("bx", "lw.purple",    Vector3(10.18, 11.34, -8.0), Vector3(0.50, 0.16, 23.7), false)
	k.call("bx", "lw.whitewash", Vector3(27.82, 10.74, -12.30), Vector3(0.44, 1.08, 21.80), true)
	k.call("bx", "lw.purple",    Vector3(27.82, 11.34, -12.30), Vector3(0.50, 0.16, 21.90), false)
	k.call("bx", "lw.whitewash", Vector3(27.82, 10.74,   2.8), Vector3(0.44, 1.08,  2.0), true)
	# SHADED WATCHMAN'S TIMBER GAZEBO — FLUSH MORTISED COFFERED CEILING & CONTRASTING CARVED PERIMETER BEAMS (ZERO stub gap in 17!)
	for gx: float in [16.4, 21.6]:
		for gz: float in [-4.6, 0.6]:
			k.call("bx", "lw.stone.d", Vector3(gx, 10.42, gz), Vector3(0.48, 0.44, 0.48), true)
			k.call("bx", "lw.cedar",   Vector3(gx, 12.10, gz), Vector3(0.24, 3.24, 0.24), true)
			k.call("bx", "lw.carv.w",  Vector3(gx, 13.48, gz), Vector3(0.54, 0.18, 0.54), false)
			k.call("bx", "lw.cedar",   Vector3(gx, 13.62, gz), Vector3(0.92, 0.14, 0.34), false)
			k.call("bx", "lw.cedar",   Vector3(gx, 13.62, gz), Vector3(0.34, 0.14, 0.92), false)
			k.call("bx", "lw.gilt",    Vector3(gx, 13.72, gz), Vector3(0.60, 0.06, 0.60), false)
	# Contrasting carved cedar & gilt-fillet perimeter ring beams + FLUSH coffered rafters mortising cleanly into ALL 4 ring beams!
	for gz_b: float in [-4.6, 0.6]:
		k.call("bx", "lw.carv.w", Vector3(19.0, 13.68, gz_b), Vector3(5.60, 0.24, 0.30), false)
		k.call("bx", "lw.gilt",   Vector3(19.0, 13.55, gz_b), Vector3(5.64, 0.03, 0.22), false)
	for gx_b: float in [16.4, 21.6]:
		k.call("bx", "lw.carv.w", Vector3(gx_b, 13.68, -2.0), Vector3(0.30, 0.24, 5.60), false)
		k.call("bx", "lw.gilt",   Vector3(gx_b, 13.55, -2.0), Vector3(0.22, 0.03, 5.64), false)
	for rx_g: float in [17.45, 19.0, 20.55]:
		k.call("bx", "lw.cedar",  Vector3(rx_g, 13.69, -2.0), Vector3(0.16, 0.20, 5.44), false)
	for rz_g: float in [-3.4, -2.0, -0.6]:
		k.call("bx", "lw.cedar",  Vector3(19.0, 13.70, rz_g), Vector3(5.44, 0.18, 0.16), false)
	k.call("bx", "lw.walnut", Vector3(19.0, 13.94, -2.0), Vector3(6.2, 0.22, 6.2), false)
	k.call("bx", "lw.purple", Vector3(19.0, 14.16, -2.0), Vector3(6.4, 0.22, 6.4), false)
	k.call("bx", "lw.gilt",   Vector3(19.0, 14.32, -2.0), Vector3(6.6, 0.08, 6.6), false)
	var helio_rig := Parts.fault_scarp_heliograph(k, z, Vector3(19.0, 10.20, -2.0), 1.35, lmask)
	z.set_meta("heliograph_rig", helio_rig)
	# RICH FAULT-SCARP SIGNAL STATION CLUTTER cleanly visible across Shot 17 (ZERO sparse floor!)
	# 1. Watchman's South-West Signal Log Desk with cipher book, spyglass, inkpot & parchment rolls
	Parts.desk(k, Vector3(16.0, 10.20, 2.3), 2.20, 0.88, false)
	k.call("bx",  "lw.order.blue", Vector3(15.70, 11.06, 2.3), Vector3(0.58, 0.06, 0.42), false)
	k.call("bx",  "lw.brass",      Vector3(16.50, 11.08, 2.3), Vector3(0.48, 0.09, 0.09), false)
	k.call("bx",  "lw.parch",      Vector3(15.15, 11.06, 2.2), Vector3(0.40, 0.04, 0.34), false)
	k.call("cyl", "lw.celadon",    Vector3(16.82, 11.12, 2.4), 0.08, 0.16, 10, false)
	# Low carved walnut surveyor instrument side-stand & coiled rope basket right beside the octagonal dais (breaks up empty floor in 17!)
	k.call("bx",  "lw.walnut",     Vector3(20.6, 10.50, -0.4), Vector3(0.76, 0.60, 0.56), true)
	k.call("bx",  "lw.brass",      Vector3(20.6, 10.84, -0.4), Vector3(0.52, 0.06, 0.38), false)
	Parts.sculpted_jar(k, Vector3(20.4, 10.86, -0.4), 0.24, 0.09, "lw.celadon", "lw.brass", false)
	k.call("cyl", "lw.reed",       Vector3(17.5, 10.38, -0.4), 0.28, 0.34, 10, false)
	k.call("bx",  "lw.oak",        Vector3(19.6, 10.42,  0.4), Vector3(0.84, 0.44, 0.54), true)
	k.call("bx",  "lw.brass",      Vector3(19.6, 10.66,  0.4), Vector3(0.86, 0.04, 0.56), false)
	# 2. Open Carved-Cedar & Gilt Signal-Flag & Weather-Code Station Rack along West parapet
	for fz_p: float in [-2.85, -0.75]:
		k.call("bx", "lw.stone.d", Vector3(12.2, 10.36, fz_p), Vector3(0.64, 0.32, 0.32), true)
		k.call("bx", "lw.cedar",   Vector3(12.2, 11.30, fz_p), Vector3(0.16, 1.88, 0.16), false)
	k.call("bx", "lw.purple", Vector3(12.2, 12.28, -1.8), Vector3(0.76, 0.18, 2.46), false)
	k.call("bx", "lw.gilt",   Vector3(12.2, 12.40, -1.8), Vector3(0.84, 0.06, 2.54), false)
	k.call("bx", "lw.oak",    Vector3(12.2, 10.86, -1.8), Vector3(0.50, 0.08, 2.04), false)
	k.call("bx", "lw.oak",    Vector3(12.2, 11.48, -1.8), Vector3(0.50, 0.08, 2.04), false)
	for fz_r: float in [-2.45, -2.05, -1.55, -1.15]:
		var fm: String = "lw.sash.orange" if fz_r < -2.2 else ("lw.rug" if fz_r < -1.7 else ("lw.order.blue" if fz_r < -1.3 else "lw.gilt"))
		k.call("cyl", fm, Vector3(12.24, 11.12, fz_r), 0.11, 0.42, 10, false)
	var m_gilt_h: Material = (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("timetable"), 1.24, 0.62, Vector3(12.44, 11.86, -1.8), Vector3(0.0, PI * 0.5, 0.0), lmask, m_gilt_h)
	k.call("cyl", "lw.oak",    Vector3(12.2, 10.66,  0.2), 0.38, 0.92, 12, true)
	k.call("cyl", "lw.lake",   Vector3(12.2, 11.14,  0.2), 0.32, 0.04, 12, false)
	# 3. Signalman's bound cipher chest, leather-strapped mirror transit crates, coiled hemp lines, firewood stack & SCULPTED oil-jars!
	Parts.archival_chest(k, Vector3(14.0, 10.20, -3.4), "lw.order.blue", "lw.brass")
	k.call("bx",  "lw.oak",        Vector3(14.2, 10.52, -0.6), Vector3(1.10, 0.64, 0.84), true)
	k.call("bx",  "lw.brass",      Vector3(14.2, 10.86, -0.6), Vector3(1.14, 0.04, 0.88), false)
	k.call("cyl", "lw.reed",       Vector3(15.2, 10.40, -0.8), 0.32, 0.38, 10, false)
	k.call("bx",  "lw.oak",        Vector3(21.0, 10.50,  2.4), Vector3(1.24, 0.60, 0.88), true)
	k.call("bx",  "lw.oak",        Vector3(22.4, 10.46,  1.6), Vector3(0.92, 0.52, 0.76), true)
	Parts.sculpted_jar(k, Vector3(19.8, 10.20,  2.6), 0.70, 0.24, "lw.celadon", "lw.brass", true)
	Parts.sculpted_jar(k, Vector3(18.6, 10.20,  2.8), 0.48, 0.14, "lw.brass", "lw.gilt", false)
	Parts.caged_lantern(z, Vector3(16.0, 11.18, 2.3), lmask, "lw.lamp.amber")
	Parts.desk(k, Vector3(14.0, 10.20, -6.2), 2.30, 0.92, false)
	k.call("bx",  "lw.order.blue", Vector3(13.80, 11.06, -6.2), Vector3(0.62, 0.05, 0.44), false)
	k.call("bx",  "lw.brass",      Vector3(14.55, 11.08, -6.2), Vector3(0.46, 0.09, 0.09), false)
	k.call("bx",  "lw.oak",        Vector3(24.4, 10.56, -4.4), Vector3(1.26, 0.72, 0.92), true)
	k.call("bx",  "lw.oak",        Vector3(25.2, 10.48, -3.2), Vector3(0.96, 0.56, 0.86), true)
	Parts.caged_lantern(z, Vector3(24.4, 11.18, -4.4), lmask, "lw.lamp.amber")
	# Stacked split firewood logs in a wood cradle beside Watchman's charcoal wind-brazier!
	k.call("bx", "lw.oak",  Vector3(22.6, 10.34, -0.45), Vector3(0.62, 0.26, 0.44), true)
	k.call("bx", "lw.bark", Vector3(22.46, 10.54, -0.45), Vector3(0.14, 0.14, 0.56), false)
	k.call("bx", "lw.bark", Vector3(22.64, 10.54, -0.45), Vector3(0.14, 0.14, 0.56), false)
	k.call("bx", "lw.bark", Vector3(22.55, 10.67, -0.45), Vector3(0.13, 0.12, 0.54), false)
	# Watchman's tripod charcoal wind-brazier with jagged dark charred coal chunks over glowing ember bed (ZERO yellow pancake discs in 17!)
	k.call("cyl", "lw.iron",        Vector3(23.2, 10.58, -1.6), 0.36, 0.76, 12, true)
	k.call("cyl", "lw.bronze.d",    Vector3(23.2, 11.02, -1.6), 0.48, 0.24, 12, false)
	k.call("cyl", "lw.iron",        Vector3(23.2, 11.15, -1.6), 0.46, 0.05, 12, false)
	k.call("cyl", "lw.brazier.coal",Vector3(23.2, 11.14, -1.6), 0.36, 0.06, 12, false)
	var m_coal_d: Material = (z.get("mats") as RefCounted).call("mat", "lw.basalt.d") as Material
	var m_coal_g: Material = (z.get("mats") as RefCounted).call("mat", "lw.brazier.coal") as Material
	for ci_h in 7:
		var ah := float(ci_h) * TAU / 7.0 + 0.3
		var hr := 0.06 if ci_h == 0 else (0.14 if (ci_h % 2 == 0) else 0.22)
		var ch_m := MeshInstance3D.new()
		var ch_s := SphereMesh.new(); ch_s.radius = 0.075; ch_s.height = 0.10; ch_s.radial_segments = 5; ch_s.rings = 2
		ch_m.mesh = ch_s; ch_m.position = Vector3(23.2 + cos(ah) * hr, 11.20 + (0.04 if ci_h == 0 else 0.0), -1.6 + sin(ah) * hr)
		ch_m.rotation = Vector3(0.4 * float(ci_h), 0.7 * float(ci_h), 0.3)
		ch_m.material_override = m_coal_g if ci_h < 2 else m_coal_d; ch_m.layers = lmask; ch_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(ch_m)
	k.call("bx",  "lw.carv.w",     Vector3(24.2, 10.44,  1.6), Vector3(2.8, 0.48, 0.72), true)
	k.call("bx",  "lw.rug.teal",   Vector3(24.2, 10.72,  1.6), Vector3(2.6, 0.08, 0.64), false)
	# Graceful tapered triangular highland wind-pennant mast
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
	# Relocated cleanly clear of z = -10.5 cross-section cut (zero stray green lines in section 20!) + stone planter!
	Parts.frost_willow(k, Vector3(24.8, 10.20, -14.2), 0.96, true)
	Parts.frost_willow(k, Vector3(13.2, 10.20, -14.2), 0.88, true)

	# ---- 6. East Cliff Switchback Stairwell (band2_east_stair: X[+28..+34], Z[-8..+2], y = 0.0 -> +10.2 m!)
	k.call("bx", "lw.stone.d", Vector3(31.0, -0.25, -3.0), Vector3(6.0, 0.50, 10.0), true)
	k.call("bx", "lw.poche",   Vector3(31.0, -6.86, -3.0), Vector3(6.00, 12.70, 10.00), false)
	k.call("wall", "lw.whitewash", Vector3(28.0, 0.0, -8.0), Vector3(28.0, 0.0, 2.0), 13.6, 0.58, [
		{"u": 8.4, "w": 2.2, "y": -0.02, "h": 3.05, "orders": 1, "head": "flat"},
		{"u": 8.4, "w": 2.2, "y": 10.18, "h": 3.05, "orders": 1, "head": "flat"},
	])
	Parts.cusped_portal(k, Vector3(28.0,  0.0, 0.4), 2.2, 3.05, 0.58, false)
	Parts.cusped_portal(k, Vector3(28.0, 10.2, 0.4), 2.2, 3.05, 0.58, false)
	# Warm cedar wainscoting, woven crimson wall tapestry & glowing amber wall lantern inside ground East Stairwell vestibule (kills grey-blue void in Shot 05!)
	k.call("bx", "lw.cedar",  Vector3(33.58, 0.72, 0.4), Vector3(0.14, 1.44, 3.6), false)
	k.call("bx", "lw.gilt",   Vector3(33.54, 1.46, 0.4), Vector3(0.12, 0.06, 3.64), false)
	k.call("bx", "lw.rug",    Vector3(33.56, 2.55, 0.4), Vector3(0.08, 1.95, 1.45), false)
	k.call("bx", "lw.gilt",   Vector3(33.54, 3.56, 0.4), Vector3(0.10, 0.08, 1.56), false)
	k.call("bx", "lw.stone",  Vector3(31.0,  0.015, 0.4), Vector3(5.2, 0.03, 2.2), false)
	Parts.caged_lantern(z, Vector3(33.24, 2.65, -0.55), lmask, "lw.lamp.amber", Vector3(1, 0, 0))
	Parts.caged_lantern(z, Vector3(33.24, 2.65,  1.35), lmask, "lw.lamp.amber", Vector3(1, 0, 0))
	# Warm wooden dado & glowing green way-lantern visible inside top stair-head vestibule (kills matte-grey doorway in 17!)
	k.call("bx", "lw.carv.w", Vector3(33.58, 11.05, 0.4), Vector3(0.14, 1.70, 3.2), false)
	k.call("bx", "lw.cedar",  Vector3(30.9, 10.95, -0.9), Vector3(4.6, 0.12, 0.12), false)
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
	z.call("lamp", Vector3( 19.0, 12.8, -2.0),Color(1.00, 0.88, 0.72), 3.4, 18.0, false)
	Parts.lamp_code_lantern(z, Vector3(-13.0, 8.2, 0.8), 13.5, "green")
	Parts.lamp_code_lantern(z, Vector3( 31.0, 12.2, 0.4), 13.5, "green")

	# Bind all three Click-Wheel Pavilions & Heliograph into [Alt] highlight shapes!
	z.set_meta("hl_shapes", {
		"click_wheel_row": [cw_rig0["root"], cw_rig["root"], cw_rig2["root"]],
		"heliograph_lookout": [helio_rig["root"]],
	})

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
