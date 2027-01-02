extends RefCounted
## ZONE VII: potch_vein_gallery — GREAT POTCH VEIN GALLERY (gz-vein-gallery) & RAIL ADIT (gz-adit, -1.80 m)!
## Carved deep beneath >= 6.2 m solid cliff rock overburden:
##   - West 12-riser Green-Lamp Rail Adit Stair (from mirror_silvering_hall) catching the bounced Seeing-Mirror Sunbeam!
##   - East 12-riser Rock-Cut Descent Stair (from timetable_back_passage behind the Timetable Shrine!)
##   - Dressed-salvage steel railway tie-plates flush in polished basalt floor + carved acoustic click-ribs
##   - Raw shimmering Great Potch Line (opal = 235) iridescent veins glittering along both rock walls
##   - Strict 5-Color Lamp Code progression: GREEN way-lamps -> Bioluminescent GLOW-CAP (#4ce296) lanterns!
##   - Interactive Lamp-Code Five-Color Junction Rack [E] (switches gallery signal color live!)

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Damp Slate Gallery Floors (y = -1.80 m, split cleanly at x = -0.02 for N-S section cut 19! Eliminates pitch-black floor voids in Shot 15!)
	# vein_gallery_main X[-24..+14], Z[-40..-30]
	k.call("bx", "lw.slate", Vector3(-12.01, -2.05, -35.0), Vector3(23.98, 0.50, 10.0), true)
	k.call("bx", "lw.slate", Vector3(  6.99, -2.05, -35.0), Vector3(14.02, 0.50, 10.0), true)
	# Solid bedrock poché under Gallery (-13.21 .. -2.31 m, flush split at x = -0.02!)
	k.call("bx", "lw.poche", Vector3(-12.01, -7.76, -35.0), Vector3(23.98, 10.90, 10.0), false)
	k.call("bx", "lw.poche", Vector3(  6.99, -7.76, -35.0), Vector3(14.02, 10.90, 10.0), false)

	# Crushed-basalt scree railbed ballast + closely-spaced timber sleepers + RAZOR-CONTINUOUS steel rails (exact split at x = -0.02, ZERO 40 cm gap in Shot 15!)
	k.call("bx", "lw.scree", Vector3(-12.01, -1.792, -35.0), Vector3(23.96, 0.020, 2.52), false)
	k.call("bx", "lw.scree", Vector3(  6.99, -1.792, -35.0), Vector3(13.98, 0.020, 2.52), false)
	# Oiled-oak miner timber walkway planks flanking BOTH sides of the rail track (grounds Shot 15 foreground & kills dark empty floor!)
	for wz_w: float in [-32.25, -37.75]:
		k.call("bx", "lw.oak", Vector3(-11.2, -1.790, wz_w), Vector3(21.4, 0.022, 1.12), false)
		k.call("bx", "lw.oak", Vector3(  6.2, -1.790, wz_w), Vector3(11.4, 0.022, 1.12), false)
	for rx_i in 30:
		var rx := -21.2 + float(rx_i) * 1.15
		k.call("bx", "lw.oak",        Vector3(rx, -1.775, -35.0), Vector3(0.24, 0.036, 2.12), false)
		k.call("bx", "lw.rail.steel", Vector3(rx, -1.752, -35.82), Vector3(0.28, 0.020, 0.16), false)
		k.call("bx", "lw.rail.steel", Vector3(rx, -1.752, -34.18), Vector3(0.28, 0.020, 0.16), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.01, -1.740, -35.82), Vector3(23.98, 0.05, 0.09), false)
	k.call("bx", "lw.rail.steel", Vector3(  6.99, -1.740, -35.82), Vector3(14.02, 0.05, 0.09), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.01, -1.740, -34.18), Vector3(23.98, 0.05, 0.09), false)
	k.call("bx", "lw.rail.steel", Vector3(  6.99, -1.740, -34.18), Vector3(14.02, 0.05, 0.09), false)

	# ---- 2. Vein Gallery Perimeter Rock Walls (h = 4.60 m -> ceiling +2.80 m!)
	# South wall z = -30.0 (portals at x = -19.0 from adit_west_stair & x = +6.0 from adit_east_stair!)
	k.call("wall", "lw.cliff.d", Vector3(-24.0, -1.8, -30.0), Vector3(14.0, -1.8, -30.0), 4.6, 0.70, [
		{"u":  5.0, "w": 3.4, "y": -0.02, "h": 3.25, "orders": 1, "head": "point"},
		{"u": 30.0, "w": 2.6, "y": -0.02, "h": 3.05, "orders": 1, "head": "flat"},
	])
	# North wall z = -40.0 in warm textured lw.cliff (legible subterranean gallery back wall in Section 19!)
	k.call("wall", "lw.cliff", Vector3(-24.0, -1.8, -40.0), Vector3(14.0, -1.8, -40.0), 4.6, 0.70, [
		{"u": 17.0, "w": 2.4, "y": -0.02, "h": 2.85, "orders": 1, "head": "flat"},
		{"u": 23.0, "w": 2.4, "y": -0.02, "h": 2.85, "orders": 1, "head": "flat"},
	])
	k.call("wall", "lw.cliff", Vector3(-24.0, -1.8, -40.0), Vector3(-24.0, -1.8, -30.0), 4.6, 0.70, [])
	k.call("wall", "lw.cliff", Vector3( 14.0, -1.8, -40.0), Vector3( 14.0, -1.8, -30.0), 4.6, 0.70, [])
	# Dressed stone portal surround & warm lantern on East descent arch (kills black doorway slit on right of Shot 15!)
	k.call("bx", "lw.stone.d", Vector3(4.56, -0.25, -30.36), Vector3(0.34, 3.12, 0.44), false)
	k.call("bx", "lw.stone.d", Vector3(7.44, -0.25, -30.36), Vector3(0.34, 3.12, 0.44), false)
	k.call("bx", "lw.stone.d", Vector3(6.00,  1.38, -30.36), Vector3(3.26, 0.32, 0.46), false)
	Parts.caged_lantern(z, Vector3(6.00, 1.02, -30.72), lmask, "lw.lamp.green", Vector3(0, 0, -1))
	# Section-cut poché plugs right behind x = -0.02 in south/north gallery walls!
	k.call("bx", "lw.poche", Vector3(-0.14, 0.50, -30.0), Vector3(0.24, 4.56, 0.52), false)
	k.call("bx", "lw.poche", Vector3(-0.14, 0.50, -40.0), Vector3(0.24, 4.56, 0.52), false)

	# Solid Rock Ceiling trimmed flush to Z[-40..-30] + poché cap & ORGANIC SLOPED MOUNTAIN POCHÉ starting cleanly behind band2_cliff_brow (z = -29.80)!
	k.call("bx", "lw.cliff.d", Vector3(-12.18, 2.95, -35.0), Vector3(24.24, 0.30, 9.96), true)
	k.call("bx", "lw.cliff.d", Vector3(  7.12, 2.95, -35.0), Vector3(14.36, 0.30, 9.96), true)
	k.call("bx", "lw.poche",   Vector3( -0.14, 2.95, -35.0), Vector3( 0.24, 0.34, 9.98), false)
	# Solid cliff pillar filling the unexcavated rock between West Adit Stair (x=-14) & East Adit Stair (x=+2) at Z[-30..-26] (kills bright horizontal seam in 19!)
	k.call("bx", "lw.poche",   Vector3( -6.82,  1.20, -28.0), Vector3(13.56, 7.00,  3.80), false)
	k.call("bx", "lw.poche",   Vector3(  0.90,  1.20, -28.0), Vector3( 1.76, 7.00,  3.80), false)
	# Continuous 2D smooth-domed Himalayan mountainside poché across X[-36.5..+31.0], Z[-40.0..-29.80] rising directly behind band2_cliff_brow's north wall!
	Parts.sculpted_mountain_poche(z, -36.5, -0.02, -40.0, -29.80, 4.74, lmask, true,  true,  true,  true)
	Parts.sculpted_mountain_poche(z, -0.02,  31.0, -40.0, -29.80, 4.74, lmask, false, true,  true,  true)
	# Lower solid poché core sealing Z[-39.96..-30.04], y = 3.11..4.73 cleanly above gallery ceiling (0 gap, 0 coplanar!)
	k.call("bx", "lw.poche", Vector3(-12.01, 3.92, -35.0), Vector3(23.92, 1.62, 9.92), false)
	k.call("bx", "lw.poche", Vector3(  6.99, 3.92, -35.0), Vector3(13.92, 1.62, 9.92), false)

	# Carved Acoustic Click-Ribs & Stepped Basalt Haunches spanning the subterranean tunnel!
	for rx_rib: float in [-21.0, -15.0, -10.5, -4.0, 2.5, 9.5]:
		k.call("bx", "lw.cliff",    Vector3(rx_rib, 0.50, -30.68), Vector3(0.72, 4.52, 0.72), true)
		k.call("bx", "lw.cliff",    Vector3(rx_rib, 0.50, -39.32), Vector3(0.72, 4.52, 0.72), true)
		k.call("bx", "lw.cliff",    Vector3(rx_rib, 2.56, -35.00), Vector3(0.64, 0.48, 8.60), false)
		k.call("bx", "lw.cliff.d",  Vector3(rx_rib, 2.02, -31.28), Vector3(0.58, 0.68, 0.58), false)
		k.call("bx", "lw.cliff.d",  Vector3(rx_rib, 2.02, -38.72), Vector3(0.58, 0.68, 0.58), false)

	# LUMINOUS EXCAVATED GREAT POTCH LINE MINERAL VEIN & TIMBER MINE-SHORING FRAME along South-West wall (unmistakable hero seam in Shot 15!)
	var mats_ref: RefCounted = z.get("mats")
	var m_cl: Material = mats_ref.call("mat", "lw.cliff") as Material
	var m_cld: Material = mats_ref.call("mat", "lw.cliff.d") as Material
	var m_bas: Material = mats_ref.call("mat", "lw.basalt.d") as Material
	var m_op: Material = mats_ref.call("mat", "lw.opal.seam") as Material
	var m_fi: Material = mats_ref.call("mat", "lw.opal.fire") as Material
	var m_ir: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_oak: Material = mats_ref.call("mat", "lw.oak") as Material
	var m_potch: Material = mats_ref.call("mat", "lw.potch") as Material
	var m_potch_n := Parts._std_mat(Color(0.24, 0.64, 0.66), 0.08, 0.42, Color(0.18, 0.66, 0.62), 0.68)
	var m_fire_n := Parts._std_mat(Color(0.72, 0.24, 0.04), 0.06, 0.48, Color(0.95, 0.34, 0.04), 0.72)
	# Heavy bolted oak & rail-steel mine shoring frames strictly INSIDE the open recessed rock bays between dressed piers [-15.0, -10.5, -4.0] (ZERO clipping through ashlar piers in Shot 15!)
	for sh_bay: Array in [[-13.90, -11.60], [-9.35, -5.20]]:
		var x_a: float = float(sh_bay[0]); var x_b: float = float(sh_bay[1])
		for sh_x: float in [x_a, x_b]:
			k.call("bx", "lw.oak",        Vector3(sh_x, 0.50, -30.44), Vector3(0.24, 4.52, 0.24), true)
			k.call("bx", "lw.rail.steel", Vector3(sh_x, 0.50, -30.58), Vector3(0.10, 4.44, 0.06), false)
		k.call("bx", "lw.oak", Vector3((x_a + x_b) * 0.5, 2.52, -30.44), Vector3((x_b - x_a) + 0.30, 0.24, 0.28), false)
	Parts.caged_lantern(z, Vector3(-7.30, 1.98, -30.72), lmask, "lw.lamp.amber", Vector3(0, 0, -1))
	# Recessed Potch Vein outcrops strictly centered inside the open bays (clear of ALL dressed stone piers by >= 0.85 m!)
	var vein_pts := [
		[-13.15, -0.10], [-12.35,  0.32],
		[ -8.55,  0.15], [ -7.45,  0.62], [ -6.35,  1.05],
	]
	for si_v in vein_pts.size():
		var vx: float = float(vein_pts[si_v][0])
		var vy: float = float(vein_pts[si_v][1])
		Parts.faceted_ore_boulder(z, Vector3(vx, vy, -30.18), Vector3(0.56, 0.34, 0.16), m_potch if si_v % 2 == 0 else m_cl, lmask, 40 + si_v, Vector3(0.08, 0.12 * sin(float(si_v)), 0.24))
		for ni_v in 3:
			var nx_o := -0.26 + float(ni_v) * 0.26
			var ny_o := sin(float(si_v * 3 + ni_v) * 1.7) * 0.12
			var nod := MeshInstance3D.new()
			var ncm := CylinderMesh.new()
			ncm.top_radius = 0.014; ncm.bottom_radius = 0.056 + float((si_v + ni_v) % 2) * 0.018
			ncm.height = 0.22 + float(ni_v % 2) * 0.09; ncm.radial_segments = 6
			nod.mesh = ncm
			nod.position = Vector3(vx + nx_o, vy + ny_o, -30.32)
			nod.rotation = Vector3(-1.18 + float(ni_v) * 0.14, 0.35 * float(ni_v - 1), 0.45 * float((si_v + ni_v) % 2 * 2 - 1))
			nod.material_override = m_fire_n if (si_v + ni_v) % 3 == 1 else m_potch_n
			nod.layers = lmask; nod.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			z.add_child(nod)
	# Organic sculpted volcanic basalt cave faces at West (-23.5) & East (+13.5) tunnel termini using real PBR dark basalt rock (ZERO bright static!)
	for end_x: float in [-23.55, 13.55]:
		var sgn := 1.0 if end_x < 0.0 else -1.0
		var rot_y := PI * 0.5 if end_x < 0.0 else -PI * 0.5
		Parts.sculpted_cave_wall(z, Vector3(end_x, -1.85, -35.0), rot_y, 9.80, 4.75, 0.92, lmask, 61 if end_x < 0.0 else 67, false, m_cld)
		Parts.faceted_ore_boulder(z, Vector3(end_x + sgn * 0.44, -1.35, -37.6), Vector3(0.42, 0.56, 0.82), m_bas, lmask, 71, Vector3(0.12, 0.34, -0.08))
		Parts.faceted_ore_boulder(z, Vector3(end_x + sgn * 0.44, -1.38, -32.4), Vector3(0.42, 0.52, 0.78), m_cld, lmask, 72, Vector3(-0.10, -0.28, 0.12))
		var csb := StaticBody3D.new(); var ccs := CollisionShape3D.new(); var cbs := BoxShape3D.new()
		cbs.size = Vector3(1.26, 4.70, 9.60); ccs.shape = cbs; ccs.position = Vector3(end_x + sgn * 0.40, 0.50, -35.0)
		csb.add_child(ccs); z.add_child(csb)
		# Subtle sunken organic mineral crystal clusters along the fractured far rock face!
		for vi in 5:
			var vm := MeshInstance3D.new()
			var vcm := CylinderMesh.new(); vcm.top_radius = 0.014; vcm.bottom_radius = 0.062; vcm.height = 0.28 + float(vi % 2) * 0.10; vcm.radial_segments = 6
			vm.mesh = vcm; vm.position = Vector3(end_x + sgn * 0.68, -0.50 + float(vi) * 0.34, -37.2 + float(vi) * 1.15)
			vm.rotation = Vector3(0.28, 0.20 * float(vi - 2), (1.15 if end_x < 0.0 else -1.15))
			vm.material_override = m_fire_n if vi % 2 == 1 else m_potch_n; vm.layers = lmask
			vm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.add_child(vm)

	# SIX SCULPTED BIOLUMINESCENT EMERALD-TEAL GLOW-CAP MUSHROOM CLUSTERS thriving along damp gallery ledges!
	for gc: Array in [
		[Vector3(-18.2, -1.80, -30.92), 1.05],
		[Vector3(-11.8, -1.80, -39.02), 1.18],
		[Vector3( -6.4, -1.80, -30.92), 0.96],
		[Vector3(  0.6, -1.80, -39.02), 1.12],
		[Vector3(  5.8, -1.80, -30.92), 1.00],
		[Vector3(-22.2, -1.80, -37.20), 1.25],
	]:
		Parts.glowcap_cluster(z, gc[0] as Vector3, lmask, float(gc[1]))

	# LOADED TIMBER & IRON MINE ORE CART + RICH GROUNDED SUBTERRANEAN MINING CLUTTER (cribbing, ore piles, crates, baskets, tools across BOTH flanks!)
	var cart_x := -12.6
	k.call("bx", "lw.oak",        Vector3(cart_x, -1.16, -35.0), Vector3(1.85, 0.72, 1.38), true)
	k.call("bx", "lw.rail.steel", Vector3(cart_x, -0.78, -35.0), Vector3(1.94, 0.08, 1.46), false)
	k.call("bx", "lw.rail.steel", Vector3(cart_x, -1.56, -35.0), Vector3(1.62, 0.14, 1.52), false)
	for wx_c: float in [-0.58, 0.58]:
		for wz_c: float in [-0.80, 0.80]:
			k.call("bx", "lw.iron", Vector3(cart_x + wx_c, -1.62, -35.0 + wz_c), Vector3(0.32, 0.32, 0.10), false)
	Parts.faceted_ore_boulder(z, Vector3(cart_x - 0.25, -0.66, -35.0), Vector3(0.46, 0.28, 0.44), m_potch, lmask, 81, Vector3(0.1, 0.4, 0.2))
	Parts.faceted_ore_boulder(z, Vector3(cart_x + 0.34, -0.68, -34.86), Vector3(0.34, 0.24, 0.36), m_fire_n, lmask, 82, Vector3(-0.2, 0.8, 0.1))
	# Stacked cedar mine-cribbing timbers, miner tool crates, brass oil cans, pale potch rubble piles & baskets filling foreground/midground flanks (Shot 15!)
	k.call("bx",  "lw.oak", Vector3(-12.8, -1.42, -38.4), Vector3(1.50, 0.74, 0.96), true)
	Parts.faceted_ore_boulder(z, Vector3(-12.8, -0.92, -38.4), Vector3(0.44, 0.24, 0.34), m_potch, lmask, 83, Vector3(0.1, 0.3, -0.1))
	# Foreground right-side timber crib stack, overflowing pale potch ore crate, woven sample baskets & iron tools (kills empty right foreground in Shot 15!)
	for crb_x: float in [-16.6, 1.4, 4.6]:
		for ci_l in 3:
			k.call("bx", "lw.oak", Vector3(crb_x, -1.66 + float(ci_l) * 0.22, -38.55), Vector3(1.65, 0.18, 0.22), true)
			k.call("bx", "lw.oak", Vector3(crb_x, -1.66 + float(ci_l) * 0.22, -38.22), Vector3(1.65, 0.18, 0.22), false)
	k.call("bx",  "lw.oak",    Vector3(2.8, -1.44, -37.15), Vector3(1.18, 0.70, 0.86), true)
	Parts.faceted_ore_boulder(z, Vector3(2.58, -0.98, -37.18), Vector3(0.30, 0.20, 0.26), m_cl, lmask, 84, Vector3(0.1, 0.5, 0.2))
	Parts.faceted_ore_boulder(z, Vector3(2.96, -0.99, -37.06), Vector3(0.22, 0.16, 0.20), m_potch, lmask, 85, Vector3(-0.2, 1.1, 0.1))
	Parts.faceted_ore_boulder(z, Vector3(3.18, -1.01, -37.24), Vector3(0.18, 0.14, 0.18), m_cld, lmask, 89, Vector3(0.3, 0.4, -0.2))
	k.call("cyl", "lw.reed",   Vector3(4.15, -1.52, -36.95), 0.30, 0.56, 10, true)
	k.call("cyl", "lw.brass",  Vector3(4.65, -1.60, -37.15), 0.14, 0.38, 10, true)
	# Scattered pale potch & dark basalt ore cobbles spilled along rail edges (breaks up dark sterile ground!)
	for cob: Array in [
		[Vector3(3.4, -1.72, -36.25), 0.14, m_cl, 91], [Vector3(1.6, -1.73, -36.45), 0.13, m_cld, 92],
		[Vector3(-1.4, -1.72, -36.35), 0.15, m_potch, 93], [Vector3(-4.2, -1.73, -33.35), 0.14, m_potch, 94],
		[Vector3(-7.8, -1.72, -33.40), 0.15, m_potch, 95], [Vector3(-10.6, -1.73, -36.40), 0.15, m_cl, 96],
	]:
		var c_s: float = float(cob[1])
		Parts.faceted_ore_boulder(z, cob[0] as Vector3, Vector3(c_s, c_s * 0.65, c_s), cob[2] as Material, lmask, int(cob[3]), Vector3(0.2, float(cob[3]), 0.1))
	# Jagged dark basalt & pale potch mined ore clusters studded with glinting fire-opal shards + coopered ore barrels!
	for om_p: Vector3 in [Vector3(-9.2, -1.80, -38.45), Vector3(-16.5, -1.80, -31.55), Vector3(-3.4, -1.80, -38.45)]:
		var ore_r := Node3D.new(); ore_r.position = om_p; z.add_child(ore_r)
		Parts.faceted_ore_boulder(ore_r, Vector3(0.0, 0.24, 0.0), Vector3(0.56, 0.34, 0.50), m_cl, lmask, 86, Vector3(0.1, 0.4, 0.0))
		Parts.faceted_ore_boulder(ore_r, Vector3(-0.26, 0.18, 0.18), Vector3(0.32, 0.24, 0.28), m_potch, lmask, 87, Vector3(0.2, 0.8, -0.2))
		Parts.faceted_ore_boulder(ore_r, Vector3( 0.28, 0.16, -0.14), Vector3(0.30, 0.22, 0.26), m_cld, lmask, 88, Vector3(-0.1, -0.5, 0.2))
		for sh_o: Array in [
			[Vector3(0.12, 0.38, 0.06), Vector3(0.32, 0.20, -0.45), m_fi],
			[Vector3(-0.14, 0.32, -0.08), Vector3(-0.28, 0.40, 0.36), m_op],
		]:
			var sm := MeshInstance3D.new(); var scm := CylinderMesh.new()
			scm.top_radius = 0.015; scm.bottom_radius = 0.065; scm.height = 0.22; scm.radial_segments = 6
			sm.mesh = scm; sm.position = sh_o[0] as Vector3; sm.rotation = sh_o[1] as Vector3
			sm.material_override = sh_o[2] as Material; sm.layers = lmask
			sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ore_r.add_child(sm)
		var osb := StaticBody3D.new(); var ocs := CollisionShape3D.new(); var obs := CylinderShape3D.new()
		obs.radius = 0.58; obs.height = 0.46; ocs.shape = obs; ocs.position = Vector3(0.0, 0.23, 0.0)
		osb.add_child(ocs); ore_r.add_child(osb)
		k.call("cyl", "lw.oak",        om_p + Vector3(0.82, 0.26, 0.08), 0.28, 0.52, 10, true)
		k.call("cyl", "lw.brass",      om_p + Vector3(-0.76, 0.18, 0.12), 0.11, 0.34, 8, false)
	# Leaning iron miner pickaxes resting cleanly against acoustic rock piers!
	for pk_x: float in [-10.0, -3.55, 2.95]:
		var pk_h := MeshInstance3D.new(); var pk_hm := CylinderMesh.new(); pk_hm.top_radius = 0.022; pk_hm.bottom_radius = 0.024; pk_hm.height = 1.26; pk_hm.radial_segments = 8
		pk_h.mesh = pk_hm; pk_h.position = Vector3(pk_x, -1.20, -38.82); pk_h.rotation = Vector3(-0.22, 0.0, 0.18)
		pk_h.material_override = m_oak; pk_h.layers = lmask; z.add_child(pk_h)
		var pk_b := MeshInstance3D.new(); var pk_bm := BoxMesh.new(); pk_bm.size = Vector3(0.56, 0.06, 0.06)
		pk_b.mesh = pk_bm; pk_b.position = Vector3(pk_x - 0.10, -0.64, -38.94); pk_b.rotation = Vector3(-0.22, 0.0, 0.18)
		pk_b.material_override = m_ir; pk_b.layers = lmask; z.add_child(pk_b)

	# ---- 3. West Green-Lamp Rail Adit Stair (adit_west_stair: X[-24..-14], Z[-30..-22], 0.0 -> -1.80 m!)
	# Dark weathered mine slate entrance landing (ZERO blown-out pale white floor under Shot 14 reflected sunbeam!)
	k.call("bx", "lw.basalt.d", Vector3(-19.0, -2.05, -26.0), Vector3(10.0, 0.50, 8.0), true)
	k.call("bx", "lw.poche",    Vector3(-19.0, -7.76, -26.0), Vector3(10.0, 10.90, 8.0), false)
	k.call("wall", "lw.cliff",  Vector3(-24.0, -1.8, -30.0), Vector3(-24.0, -1.8, -22.0), 5.8, 0.65, [])
	k.call("wall", "lw.cliff",  Vector3(-14.0, -1.8, -30.0), Vector3(-14.0, -1.8, -22.0), 5.8, 0.65, [])
	k.call("bx", "lw.cliff",    Vector3(-19.0,  4.15, -26.0), Vector3(10.6, 0.30, 8.6), true)
	k.call("bx", "lw.slate",    Vector3(-19.0, -0.25, -23.05), Vector3(9.4, 0.50, 2.1), true)
	k.call("bx", "lw.cliff",    Vector3(-19.0, -1.15, -23.05), Vector3(9.3, 1.30, 2.0), true)
	k.call("stair_flight", "lw.stone.d", Vector3(-19.0, 0.00, -24.1), Vector3(-19.0, -1.82, -27.7), 3.6, 12)
	k.call("bx", "lw.cliff", Vector3(-22.4, -0.75, -26.0), Vector3(3.0, 2.10, 4.2), true)
	k.call("bx", "lw.cliff", Vector3(-15.6, -0.75, -26.0), Vector3(3.0, 2.10, 4.2), true)
	# Dressed stone & steel tunnel ribs stepping down into the West Adit (visibly lit inside Shot 14's doorway!)
	for az_r: float in [-23.6, -26.2, -28.8]:
		k.call("bx", "lw.stone.d", Vector3(-21.15, 1.65, az_r), Vector3(0.46, 3.60, 0.44), false)
		k.call("bx", "lw.stone.d", Vector3(-16.85, 1.65, az_r), Vector3(0.46, 3.60, 0.44), false)
		k.call("bx", "lw.stone.d", Vector3(-19.00, 3.55, az_r), Vector3(4.76, 0.38, 0.48), false)
		k.call("bx", "lw.rail.steel", Vector3(-20.92, 1.65, az_r), Vector3(0.12, 3.50, 0.16), false)
		k.call("bx", "lw.rail.steel", Vector3(-17.08, 1.65, az_r), Vector3(0.12, 3.50, 0.16), false)
	# Full jamb-to-jamb dressed-stone portal curb + dark oak rail ties + continuous steel rails grounded into dark slate floor!
	k.call("bx", "lw.basalt.d", Vector3(-19.00, 0.012, -22.02), Vector3(3.48, 0.024, 0.36), false)
	for sl_z: float in [-22.46, -22.98, -23.50, -23.98]:
		k.call("bx", "lw.walnut", Vector3(-19.00, 0.012, sl_z), Vector3(1.96, 0.022, 0.18), false)
	for ax_rail: float in [-19.72, -18.28]:
		k.call("bx", "lw.rail.steel", Vector3(ax_rail, 0.030, -23.04), Vector3(0.08, 0.034, 2.22), false)
	Parts.caged_lantern(z, Vector3(-20.80, 2.25, -25.0), lmask, "lw.lamp.green", Vector3(-1, 0, 0))
	Parts.caged_lantern(z, Vector3(-17.20, 2.25, -25.0), lmask, "lw.lamp.green", Vector3( 1, 0, 0))

	# ---- 4. East Timetable-to-Vein Descent Stair (adit_east_stair: X[+2..+10], Z[-30..-26], 0.0 -> -1.80 m!)
	k.call("bx", "lw.basalt.d", Vector3(6.0, -2.05, -28.0), Vector3(8.0, 0.50, 4.0), true)
	k.call("bx", "lw.poche",    Vector3(6.0, -7.76, -28.0), Vector3(8.0, 10.90, 4.0), false)
	k.call("wall", "lw.cliff",  Vector3( 2.0, -1.8, -30.0), Vector3( 2.0, -1.8, -26.0), 5.8, 0.65, [])
	k.call("wall", "lw.cliff",  Vector3(10.0, -1.8, -30.0), Vector3(10.0, -1.8, -26.0), 5.8, 0.65, [])
	k.call("bx", "lw.cliff",    Vector3( 6.0,  4.15, -28.0), Vector3(8.6, 0.30, 4.6), true)
	k.call("stair_flight", "lw.stone.d", Vector3(6.0, 0.00, -25.96), Vector3(6.0, -1.82, -29.88), 2.8, 12)
	k.call("bx", "lw.cliff", Vector3(3.4, -0.75, -28.0), Vector3(2.2, 2.10, 3.6), true)
	k.call("bx", "lw.cliff", Vector3(8.6, -0.75, -28.0), Vector3(2.2, 2.10, 3.6), true)

	# ---- 5. PROMINENT FRONT-FACING FIVE-COLOR LAMP CODE MASTER BOARD (x = +0.6, z = -31.8, angled squarely toward Shot 15!)
	var master_board := Parts.lamp_code_master_board(k, z, Vector3(0.6, -1.80, -31.8), 2.25, lmask)
	z.set_meta("hl_shapes", {"lamp_code_rack": [master_board]})

	# ---- 6. DUAL-TONE 5-COLOR LIGHTING: GREEN Way-Lamp + WARM AMBER Work-Lamp + GLOW-CAP Emerald (EXACTLY 3 lamps, broad legible falloff -> ZERO floor/doorway black voids!)
	var green_l: OmniLight3D = z.call("lamp", Vector3(-19.0, 1.8, -29.2), Color(0.24, 0.94, 0.48), 8.2, 26.0, false)
	green_l.omni_attenuation = 1.15
	var amber_l: OmniLight3D = z.call("lamp", Vector3(-10.8, 1.9, -34.2), Color(1.00, 0.66, 0.28), 11.2, 28.0, true)
	amber_l.omni_attenuation = 1.12
	var glow_l2: OmniLight3D = z.call("lamp", Vector3(  4.2, 1.85, -35.6), Color(0.32, 0.96, 0.68), 10.4, 26.0, false)
	glow_l2.omni_attenuation = 1.12
	z.call("lights_too", amber_l, ["dark_adit_face"])
	z.call("lights_too", green_l, ["moonglass_glassworks"])
	z.call("lights_too", glow_l2, ["count_wall_temple"])
	Parts.lamp_code_lantern(z, Vector3(-19.0, 2.1, -28.6), 3.98, "green")
	Parts.lamp_code_lantern(z, Vector3(  6.0, 2.1, -28.8), 3.98, "green")
	Parts.lamp_code_lantern(z, Vector3(-11.5, 1.85, -35.0), 2.78, "amber")
	Parts.lamp_code_lantern(z, Vector3( -4.0, 1.85, -38.6), 2.78, "glowcap")
	Parts.lamp_code_lantern(z, Vector3(  6.2, 1.85, -35.0), 2.78, "glowcap")

	# Soft additive bounced sunlight pool on floor when Cross-Zone Link #3 Seeing-Mirror tilts!
	var pool_m := MeshInstance3D.new()
	var pcm := CylinderMesh.new(); pcm.top_radius = 1.95; pcm.bottom_radius = 1.95; pcm.height = 0.02; pcm.radial_segments = 18
	pool_m.mesh = pcm
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.76, 0.90, 1.00, 0.24)
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pool_m.material_override = pmat
	pool_m.position = Vector3(-19.0, -1.78, -33.2)
	pool_m.layers = lmask
	pool_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool_m.visible = false
	z.add_child(pool_m)

	z.set_meta("vein_rig", {
		"green_light": green_l,
		"amber_light": amber_l,
		"glow_lights": [glow_l2],
		"mirror_pool": pool_m,
	})

	# ---- 7. Interactive Prompts ([E] & [Alt]) — Gadget #18 + Potch Vein Seam!
	z.call("u", "lamp_code_rack", Vector3(1.1, -0.55, -32.6), "Switch the Five-Color Lamp Code Master Board", func() -> void:
		host.call("action_cycle_lamp_code")
	)
	z.call("u", "potch_vein_seam", Vector3(-22.5, -0.35, -35.0), "Inspect the Raw Great Potch Line Opal Seam", func() -> void:
		host.call("note", "potch_vein_seam")
	)
