extends RefCounted
## ZONE IV: rill_mouth_berths — SOUTH-EAST BRIDGE, EAST REED BOARDWALK, BERTH C CURRENT-RACE PIER,
## QORĪ RILL-MOUTH TIMBER WEIR SLUICE GATE (CROSS-ZONE LINK #2!), NORTH MIST DIKE,
## AND BERTH D OUTER MIST-REED LANTERN RING WITH FLOATING CANDLE-LOTUS VIGIL RAFTS!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func _make_gate(z: Node3D, name_s: String, pos: Vector3, yaw: float, lmask: int) -> AnimatableBody3D:
	var ab := AnimatableBody3D.new()
	ab.name = name_s
	ab.position = pos
	ab.rotation.y = yaw
	ab.sync_to_physics = false
	z.add_child(ab)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = Vector3(3.10, 1.40, 0.36)
	cs.shape = bs; cs.position = Vector3(0.0, 0.70, 0.0)
	ab.add_child(cs)
	var m_cedar := StandardMaterial3D.new(); m_cedar.albedo_color = Color(0.50, 0.30, 0.16); m_cedar.roughness = 0.74
	var m_rope := StandardMaterial3D.new(); m_rope.albedo_color = Color(0.16, 0.30, 0.62); m_rope.roughness = 0.80
	for ry: float in [0.46, 0.88]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(2.90, 0.10, 0.12)
		mi.mesh = bm; mi.material_override = m_cedar if ry > 0.7 else m_rope
		mi.position = Vector3(0.0, ry, 0.0); mi.layers = lmask; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		ab.add_child(mi)
	return ab


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var py := SrPlan.PIER_Y       # +0.90 m

	# ---- 1. South-East Marsh Channel Footbridge (X in [16, 36], Z in [26, 34]) & East Reed Boardwalk (X in [26, 36], Z in [8, 26])
	k.call("bx", "sr.timber", Vector3(26.0, py - 0.14, 30.0), Vector3(20.0, 0.28, 8.0), true)
	# East Boardwalk split cleanly at z = 11.7 for E-W orthographic section cut (Shot 20)!
	k.call("bx", "sr.timber", Vector3(31.0, py - 0.14,  9.85), Vector3(10.0, 0.28, 3.70), true)
	k.call("bx", "sr.timber", Vector3(31.0, py - 0.14, 18.85), Vector3(10.0, 0.28, 14.30), true)
	k.call("bx", "sr.poche",  Vector3(31.0, py - 0.14, 11.62), Vector3(9.6, 0.22, 0.12), false)
	for px: float in [18.0, 24.0, 30.0, 35.0]:
		k.call("cyl", "sr.timber.wet", Vector3(px, -0.82, 26.6), 0.20, 2.80, 8, false)
		k.call("cyl", "sr.timber.wet", Vector3(px, -0.82, 33.4), 0.20, 2.80, 8, false)
	for pz: float in [10.0, 15.5, 21.0]:
		k.call("cyl", "sr.timber.wet", Vector3(26.6, -0.82, pz), 0.20, 2.80, 8, false)
		k.call("cyl", "sr.timber.wet", Vector3(35.4, -0.82, pz), 0.20, 2.80, 8, false)
	# Open nautical post-and-rail cedar balustrades along East walkways & Berth C!
	k.call("pier_rail", Vector3(16.0, py, 26.15), Vector3(26.0, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(16.0, py, 33.85), Vector3(35.85, py, 33.85), 1.02)
	k.call("pier_rail", Vector3(35.85, py, 8.0),  Vector3(35.85, py, 33.85), 1.02)
	k.call("pier_rail", Vector3(26.15, py, 8.0),  Vector3(26.15, py, 26.15), 1.02)

	# ---- 2. Berth C — Rill-Mouth Current-Race Piling Dock (X in [26, 36], Z in [-10, +8], y = +0.90 m!)
	k.call("bx", "sr.timber", Vector3(31.0, py - 0.14, -1.0), Vector3(10.0, 0.28, 18.0), true)
	for pz: float in [-9.0, -4.0, 2.0, 7.0]:
		k.call("cyl", "sr.timber.wet", Vector3(26.6, -0.78, pz), 0.22, 2.92, 8, false)
		k.call("cyl", "sr.timber.wet", Vector3(35.4, -0.78, pz), 0.22, 2.92, 8, false)
	# Lagoon-edge open nautical balustrades at x = +26.15, leaving exact 3.2 m docking opening z in [-1.6, +1.6]!
	k.call("pier_rail", Vector3(26.15, py,  1.6), Vector3(26.15, py,  8.0), 1.02)
	k.call("pier_rail", Vector3(26.15, py, -10.0), Vector3(26.15, py, -1.6), 1.02)
	for bz_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(26.25, py + 0.58, bz_m), 0.22, 1.16, 12, true)
		k.call("cyl", "sr.rope",        Vector3(26.25, py + 0.72, bz_m), 0.25, 0.28, 12, false)
	var gate_c := _make_gate(z, "BerthGate_C", Vector3(26.20, py, 0.0), PI * 0.5, lmask)
	z.set_meta("berth_gate_C", gate_c)
	var bell_c := Parts.berth_bell_stand(k, z, Vector3(27.6, py, -3.8), -PI * 0.5, 3, lmask)
	Parts.channel_buoy(k, z, Vector3(23.4, 0.0, 4.4), 3, lmask)

	# ---- 3. Qorī Rill-Mouth Timber Weir Sluice Gate (X in [36, 52], Z in [-10, +8], Cross-Zone Link #2!)
	# Twin wet-basalt masonry flume piers framing Qorī's rushing inflow canal (z in [-3.4, +1.4]) + pedestrian timber footbridge!
	k.call("bx", "sr.stone.ghat", Vector3(44.0, py - 0.14,  4.75), Vector3(16.0, 0.28, 6.50), true)
	k.call("bx", "sr.stone.ghat", Vector3(44.0, py - 0.14, -6.75), Vector3(16.0, 0.28, 6.50), true)
	# Wet-stone canal cheek walls descending cleanly into the lagoon floor so the flume reads as a carved hydraulic channel!
	k.call("bx", "sr.stone.wet", Vector3(44.0, -0.78,  1.62), Vector3(16.0, 2.98, 0.42), false)
	k.call("bx", "sr.stone.wet", Vector3(44.0, -0.78, -3.62), Vector3(16.0, 2.98, 0.42), false)
	# Compact walkable bridge across Qorī canal (x: [36.0, 40.4]) leaving a wide open foaming spillway basin (x: [40.4, 44.6]) right below the Weir!
	k.call("bx", "sr.timber",    Vector3(38.2, py - 0.14, -1.00), Vector3(4.4, 0.28, 5.00), true)
	k.call("bx", "sr.timber",    Vector3(49.5, py - 0.14, -1.00), Vector3(5.0, 0.28, 5.00), true)   # East weir service deck!
	# Safety cedar rails guarding all 4 sides of the open foaming spillway notch (x in [40.4, 47.0], z in [-3.5, +1.5])
	k.call("pier_rail", Vector3(40.4, py,  1.50), Vector3(47.0, py,  1.50), 0.96)
	k.call("pier_rail", Vector3(40.4, py, -3.50), Vector3(47.0, py, -3.50), 0.96)
	k.call("pier_rail", Vector3(40.35, py, -3.50), Vector3(40.35, py, 1.50), 0.96)
	k.call("pier_rail", Vector3(47.05, py, -3.50), Vector3(47.05, py, 1.50), 0.96)
	# Open nautical perimeter balustrades on Weir Deck
	k.call("pier_rail", Vector3(36.0, py,  7.85), Vector3(51.85, py,  7.85), 1.02)
	k.call("pier_rail", Vector3(36.0, py, -9.85), Vector3(51.85, py, -9.85), 1.02)
	k.call("pier_rail", Vector3(51.85, py, -9.85), Vector3(51.85, py,  7.85), 1.02)
	# Heavy Cedar Sluice Gantry straddling Qorī's canal at x = 44.6 + iron-lined vertical sluice guide grooves, bolted pillow-block windlass shaft, toothed brass pinion drums & diagonal braces!
	for sz: float in [-3.5, 1.5]:
		k.call("cyl", "sr.cedar.pitch", Vector3(44.6, py + 2.15, sz), 0.24, 4.30, 10, true)
		k.call("rod", "sr.cedar.carv", Vector3(44.6, py + 3.15, sz), Vector3(44.6, py + 4.02, sz + (0.95 if sz < 0.0 else -0.95)), 0.075, 0.068, 6, true)
		# Grooved vertical iron-lined sluice channels framing the sliding sluice board on both gantry posts!
		var z_ch := sz + (0.22 if sz < 0.0 else -0.22)
		k.call("bx", "sr.iron", Vector3(44.44, py + 1.85, z_ch), Vector3(0.08, 3.85, 0.14), false)
		k.call("bx", "sr.iron", Vector3(44.76, py + 1.85, z_ch), Vector3(0.08, 3.85, 0.14), false)
	k.call("bx", "sr.cedar.carv", Vector3(44.6, py + 4.18, -1.0), Vector3(0.56, 0.38, 6.00), false)
	k.call("bx", "sr.bronze",     Vector3(44.6, py + 4.42, -1.0), Vector3(0.60, 0.12, 5.60), false)
	# Full-span horizontal dark-iron windlass drive shaft mounted cleanly on West face of gantry (x = 44.24, ZERO wood clipping!)
	k.call("rod", "sr.iron", Vector3(44.24, py + 4.44, -3.76), Vector3(44.24, py + 4.44, 1.62), 0.072, 0.072, 10, true)
	for bz_p: float in [-3.46, -1.00, 1.46]:
		k.call("bx", "sr.iron", Vector3(44.36, py + 4.38, bz_p), Vector3(0.38, 0.32, 0.24), false)
	# Twin toothed brass pinion gear drums & bolted guide-collar housings meshing directly with the sluice lifting racks at z = -2.45 & +0.45!
	for gz_p: float in [-2.45, 0.45]:
		k.call("rod", "sr.brass", Vector3(44.24, py + 4.44, gz_p - 0.14), Vector3(44.24, py + 4.44, gz_p + 0.14), 0.19, 0.19, 12, true)
		k.call("bx",  "sr.iron",  Vector3(44.30, py + 4.14, gz_p), Vector3(0.36, 0.22, 0.30), false)
		for gti in 8:
			var ga := float(gti) * TAU / 8.0
			k.call("bx", "sr.gilt", Vector3(44.24 + cos(ga) * 0.21, py + 4.44 + sin(ga) * 0.21, gz_p), Vector3(0.06, 0.06, 0.22), false)
	# Lived-in Hydraulic Maintenance Work-Pad & Berth C Quay Clutter (cleanly framed in Shot 13 — ZERO cropped foreground pile!):
	# Timber duckboard pad + carpenter's twin-sawhorse trestle holding a spare spoked wave-wheel frame & banded cedar stop-logs!
	k.call("bx", "sr.timber",    Vector3(41.4, py + 0.02,  5.3), Vector3(6.8, 0.04, 3.0), false)
	k.call("bx", "sr.stone.wet", Vector3(44.0, py + 0.04,  1.66), Vector3(15.6, 0.08, 0.34), false)
	k.call("bx", "sr.stone.wet", Vector3(44.0, py + 0.04, -3.66), Vector3(15.6, 0.08, 0.34), false)
	# Twin timber carpenter sawhorses supporting a spare spoked cedar-and-brass wave-wheel repair frame at (42.2, py, 5.2)!
	for shx: float in [41.25, 43.15]:
		k.call("bx", "sr.cedar.carv", Vector3(shx, py + 0.72, 5.20), Vector3(0.14, 0.10, 1.32), false)
		for shz: float in [4.62, 5.78]:
			k.call("rod", "sr.cedar", Vector3(shx - 0.22, py + 0.04, shz), Vector3(shx, py + 0.72, shz), 0.042, 0.038, 6, true)
			k.call("rod", "sr.cedar", Vector3(shx + 0.22, py + 0.04, shz), Vector3(shx, py + 0.72, shz), 0.042, 0.038, 6, true)
	# Horizontal axle + twin spoked cedar paddle-wheel hoops & blades resting cleanly across the sawhorses!
	k.call("rod", "sr.iron", Vector3(40.95, py + 0.84, 5.20), Vector3(43.45, py + 0.84, 5.20), 0.065, 0.065, 8, true)
	for wx_sp: float in [41.55, 42.85]:
		for pi_s in 6:
			var a_s := float(pi_s) * TAU / 6.0 + 0.25
			var p_in := Vector3(wx_sp, py + 0.84, 5.20)
			var p_out := Vector3(wx_sp, py + 0.84 + sin(a_s) * 0.68, 5.20 + cos(a_s) * 0.68)
			k.call("rod", "sr.cedar", p_in, p_out, 0.032, 0.028, 6, true)
			if wx_sp < 42.0:
				k.call("bx", "sr.cedar.carv", Vector3(42.20, py + 0.84 + sin(a_s) * 0.62, 5.20 + cos(a_s) * 0.62), Vector3(1.38, 0.06, 0.20), false)
	k.k.call("sol_box", 40.90, py, 4.42, 43.50, py + 1.54, 5.98)
	# Pair of iron-banded spare weir stop-logs racked neatly on skids beside the wheel trestle + tool crate & casks!
	for skz_s: float in [4.55, 5.85]:
		k.call("bx", "sr.cedar.carv", Vector3(39.4, py + 0.12, skz_s), Vector3(1.26, 0.16, 0.20), true)
	for slx_s: float in [39.15, 39.65]:
		k.call("bx", "sr.cedar", Vector3(slx_s, py + 0.31, 5.20), Vector3(0.32, 0.22, 2.30), true)
		for bdz_s: float in [4.35, 6.05]:
			k.call("bx", "sr.iron", Vector3(slx_s, py + 0.31, bdz_s), Vector3(0.34, 0.24, 0.08), false)
	# Painted wooden hydraulic depth-gauge staff standing in Qorī flume edge
	k.call("cyl", "sr.cedar.carv", Vector3(41.2, 0.55, 1.32), 0.055, 2.35, 8, false)
	for gi_w in 4:
		k.call("cyl", "sr.gilt" if gi_w % 2 == 0 else "sr.lacq.ind", Vector3(41.2, 0.25 + float(gi_w) * 0.36, 1.32), 0.068, 0.12, 8, false)
	Parts.barrel_cask(k, Vector3(36.8, py,  5.6), 0.34, 0.78)
	Parts.barrel_cask(k, Vector3(37.6, py,  5.9), 0.32, 0.72)
	Parts.wooden_crate(k, Vector3(45.2, py, 5.4), Vector3(0.84, 0.54, 0.62), 0.0)
	Parts.wooden_crate(k, Vector3(38.2, py, -6.2), Vector3(0.80, 0.52, 0.58), 0.0)
	Parts.wooden_crate(k, Vector3(33.8, py, -2.6), Vector3(0.78, 0.52, 0.58), 0.0)
	Parts.mat_roll_stack(k, Vector3(33.2, py,  4.8), PI * 0.5)
	Parts.barrel_cask(k, Vector3(33.4, py, -6.2), 0.35, 0.80)
	# Rich lived-in Berth C quay apron dressing (pole rack, repair reed-bundles, tripod brazier, quay workbench, hawsers & buckets!)
	Parts.pole_rack(k, Vector3(34.6, py, 3.2), PI * 0.5)
	k.call("bx", "sr.cedar.pitch", Vector3(30.4, py + 0.05, 6.2), Vector3(2.20, 0.14, 1.05), true)
	Parts.reed_truss_bundle(k, Vector3(30.4, py + 0.38, 6.2), PI * 0.5 + 0.06, 2.3, 0.28)
	Parts.brazier_tripod(k, Vector3(29.2, py, 3.6), false)
	Parts.wooden_bucket(k, Vector3(29.8, py, 4.3), 1.05)
	Parts.coiled_hawser(k, Vector3(31.2, py, 3.1), 0.34)
	Parts.wooden_crate(k, Vector3(30.6, py, -5.8), Vector3(0.82, 0.52, 0.60), 0.0)
	Parts.lotus_bouquet_basket(k, Vector3(29.4, py, -4.6))
	Parts.coiled_hawser(k, Vector3(30.8, py, -3.4), 0.34)
	Parts.wooden_bucket(k, Vector3(32.2, py, -5.4), 1.00)
	Parts.pier_lantern_post(k, z, Vector3(27.2, py,  4.8), Vector3(-1.0, 0.0, 0.0), false, lmask, 3.65)
	Parts.coiled_hawser(k, Vector3(45.8, py, -4.6), 0.36)
	Parts.coiled_hawser(k, Vector3(37.4, py,  5.2), 0.34)
	Parts.wooden_bucket(k, Vector3(46.8, py, -5.2), 1.1)
	Parts.pole_rack(k, Vector3(48.8, py, -7.8), 0.0)
	Parts.coiled_hawser(k, Vector3(27.5, py, 2.4), 0.34)
	# Spoked Cedar & Bronze Sluice Winch Handwheel mounted solidly onto the North end of the windlass shaft at (44.24, py + 4.44, -3.78)!
	var winch := Node3D.new(); winch.name = "WeirHoistWinch"; winch.position = Vector3(44.24, py + 4.44, -3.78); z.add_child(winch)
	var m_wh := StandardMaterial3D.new(); m_wh.albedo_color = Color(0.80, 0.60, 0.26); m_wh.metallic = 0.82; m_wh.roughness = 0.32
	var m_wd := StandardMaterial3D.new(); m_wd.albedo_color = Color(0.38, 0.22, 0.12); m_wd.roughness = 0.72
	var m_iron := StandardMaterial3D.new(); m_iron.albedo_color = Color(0.22, 0.24, 0.28); m_iron.metallic = 0.80; m_iron.roughness = 0.42
	var whub := MeshInstance3D.new(); var whm := CylinderMesh.new(); whm.top_radius = 0.14; whm.bottom_radius = 0.14; whm.height = 0.22; whm.radial_segments = 12
	whub.mesh = whm; whub.material_override = m_iron; whub.rotation.x = PI * 0.5; whub.layers = lmask; winch.add_child(whub)
	var wrim := TorusMesh.new(); wrim.inner_radius = 0.56; wrim.outer_radius = 0.68; wrim.rings = 16; wrim.ring_segments = 8
	var wmi := MeshInstance3D.new(); wmi.mesh = wrim; wmi.material_override = m_wh; wmi.rotation.x = PI * 0.5; wmi.layers = lmask; winch.add_child(wmi)
	for spi in 4:
		var sp := MeshInstance3D.new(); var spm := CylinderMesh.new(); spm.top_radius = 0.032; spm.bottom_radius = 0.032; spm.height = 1.24; spm.radial_segments = 8
		sp.mesh = spm; sp.material_override = m_wd; sp.rotation.z = float(spi) * PI / 4.0; sp.layers = lmask; winch.add_child(sp)

	# Articulated Timber-Planked Weir Sluice Board (6 banded cedar planks + 3 riveted iron straps + twin proud notched lifting racks aligned to pinion drums!)
	var weir_board := Node3D.new()
	weir_board.name = "WeirSluiceBoard"
	weir_board.position = Vector3(44.6, 0.55, -1.0)
	z.add_child(weir_board)
	var m_plank_a := StandardMaterial3D.new(); m_plank_a.albedo_color = Color(0.34, 0.21, 0.13); m_plank_a.roughness = 0.76
	var m_plank_b := StandardMaterial3D.new(); m_plank_b.albedo_color = Color(0.28, 0.17, 0.11); m_plank_b.roughness = 0.78
	for pli in 6:
		var py_pl := -0.92 + float(pli) * 0.365
		var pmi := MeshInstance3D.new(); var pbm := BoxMesh.new(); pbm.size = Vector3(0.24, 0.33, 4.62)
		pmi.mesh = pbm; pmi.material_override = m_plank_a if pli % 2 == 0 else m_plank_b
		pmi.position = Vector3(0.0, py_pl, 0.0); pmi.layers = lmask; weir_board.add_child(pmi)
	for sz_st: float in [-1.85, 0.0, 1.85]:
		var st_m := MeshInstance3D.new(); var st_b := BoxMesh.new(); st_b.size = Vector3(0.29, 2.18, 0.14)
		st_m.mesh = st_b; st_m.material_override = m_iron; st_m.position = Vector3(0.0, 0.0, sz_st); st_m.layers = lmask; weir_board.add_child(st_m)
	# Twin notched vertical bronze-and-iron lifting racks riding proudly at local x = -0.32 (world x = 44.28, meshing directly with pinion drums!)
	for sz_rk: float in [-1.45, 1.45]:
		var brk := MeshInstance3D.new(); var brb := BoxMesh.new(); brb.size = Vector3(0.36, 0.22, 0.22)
		brk.mesh = brb; brk.material_override = m_iron; brk.position = Vector3(-0.16, 0.88, sz_rk); brk.layers = lmask; weir_board.add_child(brk)
		var rack := MeshInstance3D.new(); var rbm := BoxMesh.new(); rbm.size = Vector3(0.12, 3.60, 0.16)
		rack.mesh = rbm; rack.material_override = m_wh; rack.position = Vector3(-0.32, 2.55, sz_rk); rack.layers = lmask; weir_board.add_child(rack)
		for ti_r in 10:
			var tth := MeshInstance3D.new(); var tbm := BoxMesh.new(); tbm.size = Vector3(0.07, 0.09, 0.14)
			tth.mesh = tbm; tth.material_override = m_iron; tth.position = Vector3(-0.40, 1.15 + float(ti_r) * 0.28, sz_rk); tth.layers = lmask; weir_board.add_child(tth)

	# Dedicated Spinning Rill-Mouth Mill-Race Wave-Wheel Prayer Drum anchored clearly out in Berth C's foaming outflow at (23.4, 0.56, -4.6)!
	var mill_wheel := Parts.wave_wheel_drum(z, Vector3(23.4, 0.56, -4.6), lmask)
	mill_wheel.rotation.y = PI * 0.5   # Axle aligned N-S so paddles bite East->West Qorī outflow!
	for sz_m: float in [-5.8, -3.4]:
		k.call("rod", "sr.cedar", Vector3(26.4, py - 0.04, sz_m), Vector3(22.2, 0.58, sz_m), 0.11, 0.11, 8, true)
	k.call("rod", "sr.cedar", Vector3(22.2, 0.58, -5.8), Vector3(22.2, 0.58, -3.4), 0.11, 0.11, 8, true)

	# Solid Elevated Upstream Head (+0.52 m behind sluice!) + Curved Frothy Whitewater Spillway Cascade roaring down into Berth C!
	var up_head_mat := StandardMaterial3D.new()
	up_head_mat.albedo_color = Color(0.06, 0.34, 0.44); up_head_mat.roughness = 0.12; up_head_mat.metallic = 0.08
	var up_solid := MeshInstance3D.new(); var up_bm := BoxMesh.new(); up_bm.size = Vector3(7.1, 0.56, 4.82)
	up_solid.mesh = up_bm; up_solid.material_override = up_head_mat; up_solid.position = Vector3(48.25, 0.24, -1.0); up_solid.layers = lmask; up_solid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(up_solid)
	var foam_group := Node3D.new()
	foam_group.name = "WeirSurgePlume"
	z.add_child(foam_group)
	var weir_sh := Shader.new()
	weir_sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform float time_s = 0.0;
uniform float intensity = 1.35;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	float across = sin(clamp(UV.y, 0.0, 1.0) * 3.14159);
	float along  = sin(clamp(UV.x, 0.0, 1.0) * 3.14159);
	float n1 = vn(vec2(UV.x * 14.0 + time_s * 1.4, UV.y * 5.0));
	float n2 = vn(vec2(UV.x * 32.0 + time_s * 2.2, UV.y * 12.0));
	float f = n1 * 0.58 + n2 * 0.42;
	vec3 col = mix(vec3(0.38, 0.84, 0.94), vec3(0.97, 0.99, 1.00), smoothstep(0.22, 0.60, f));
	ALBEDO = col;
	ALPHA = clamp(pow(across, 0.68) * pow(along, 0.48) * (0.62 + 0.54 * f) * intensity, 0.0, 0.96);
}
"""
	var foam_mat := StandardMaterial3D.new()
	foam_mat.albedo_color = Color(0.54, 0.92, 0.96, 0.74)
	foam_mat.emission_enabled = true; foam_mat.emission = Color(0.36, 0.84, 0.92); foam_mat.emission_energy_multiplier = 0.68
	var weir_smat := ShaderMaterial.new(); weir_smat.shader = weir_sh
	# Curved whitewater waterfall sheet pouring over the sluice lip (x: 44.7 -> 41.2, y: +0.52 -> +0.10)!
	var st_wf := SurfaceTool.new()
	st_wf.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wn := 8
	for wi in wn:
		var u0 := float(wi) / float(wn); var u1 := float(wi + 1) / float(wn)
		var x0 := lerpf(44.70, 41.20, u0); var x1 := lerpf(44.70, 41.20, u1)
		var y0 := lerpf(0.54, 0.11, u0 * u0); var y1 := lerpf(0.54, 0.11, u1 * u1)
		st_wf.set_uv(Vector2(u0, 0.0)); st_wf.add_vertex(Vector3(x0, y0, -3.30))
		st_wf.set_uv(Vector2(u1, 0.0)); st_wf.add_vertex(Vector3(x1, y1, -3.30))
		st_wf.set_uv(Vector2(u1, 1.0)); st_wf.add_vertex(Vector3(x1, y1,  1.30))
		st_wf.set_uv(Vector2(u0, 0.0)); st_wf.add_vertex(Vector3(x0, y0, -3.30))
		st_wf.set_uv(Vector2(u1, 1.0)); st_wf.add_vertex(Vector3(x1, y1,  1.30))
		st_wf.set_uv(Vector2(u0, 1.0)); st_wf.add_vertex(Vector3(x0, y0,  1.30))
	st_wf.generate_normals()
	var wf_mi := MeshInstance3D.new()
	wf_mi.mesh = st_wf.commit(); wf_mi.material_override = weir_smat
	wf_mi.layers = lmask; wf_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; wf_mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	foam_group.add_child(wf_mi)
	# Main foaming whitewater tailrace & current ribbons streaming through the bridge, Mill-Race Wheel & Berth C!
	for rspec: Array in [
		[Vector3(47.2, 0.55, -1.0), Vector2(5.2, 4.4),  0.0],
		[Vector3(41.2, 0.13, -1.0), Vector2(7.6, 4.5),  0.0],
		[Vector3(33.2, 0.11, -2.0), Vector2(15.2, 4.2), 0.12],
		[Vector3(22.6, 0.11, -4.4), Vector2(12.8, 5.2), 0.20],
		[Vector3(17.2, 0.10, -2.2), Vector2(9.6, 4.4), -0.18],
		[Vector3(24.0, 0.16, -4.6), Vector2(7.6, 3.0),  0.16],
	]:
		var fmi := MeshInstance3D.new()
		var fpm := PlaneMesh.new(); fpm.size = rspec[1] as Vector2
		fmi.mesh = fpm; fmi.material_override = weir_smat
		fmi.position = rspec[0] as Vector3; fmi.rotation.y = float(rspec[2])
		fmi.layers = lmask; fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		foam_group.add_child(fmi)
	z.set_meta("weir_rig", {
		"board": weir_board, "foam": foam_group, "foam_mat": foam_mat,
		"mill_wheel": mill_wheel, "winch": winch,
	})

	# ---- 4. North-East Mist-Reed Dike (X in [26, 36], Z in [-38, -10]) & Berth D Outer Mist-Reed Ring (X in [-22, +26], Z in [-38, -26])!
	k.call("bx", "sr.timber", Vector3(31.0, py - 0.14, -24.0), Vector3(10.0, 0.28, 28.0), true)
	# Berth D Pier split cleanly at x = 0.0 for airtight N-S longitudinal section cut (Shot 19)!
	k.call("bx", "sr.timber", Vector3(-11.0, py - 0.14, -32.0), Vector3(22.0, 0.28, 12.0), true)
	k.call("bx", "sr.timber", Vector3( 13.0, py - 0.14, -32.0), Vector3(26.0, 0.28, 12.0), true)
	k.call("bx", "sr.poche",  Vector3(-0.08, py - 0.14, -32.0), Vector3(0.12, 0.22, 11.6), false)
	for px: float in [-20.0, -12.0, -4.0, 4.0, 12.0, 20.0, 31.0]:
		k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, -26.8), 0.20, 3.04, 8, false)
		k.call("cyl", "sr.moss",       Vector3(px,  0.06, -26.8), 0.225, 0.34, 8, false)
		k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, -37.2), 0.20, 3.04, 8, false)
	# Open nautical post-and-rail balustrades along North-East Dike & Berth D Mist Ring (leaving x in [-1.6, +1.6] docking bay!)
	k.call("pier_rail", Vector3(35.85, py, -37.85), Vector3(35.85, py, -10.0), 1.02)
	k.call("pier_rail", Vector3(26.15, py, -26.15), Vector3(26.15, py, -10.0), 1.02)
	k.call("pier_rail", Vector3(-22.0, py, -37.85), Vector3(35.85, py, -37.85), 1.02)
	k.call("pier_rail", Vector3(-22.0, py, -26.15), Vector3(-1.6,  py, -26.15), 1.02)
	k.call("pier_rail", Vector3(  1.6, py, -26.15), Vector3(26.15, py, -26.15), 1.02)
	# Twin carved mooring bollards, vigil-candle baskets, coiled hawsers & articulated Berth D Mooring Gate!
	for bx_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(bx_m, py + 0.56, -26.25), 0.22, 1.20, 12, true)
		k.call("cyl", "sr.rope",        Vector3(bx_m, py + 0.72, -26.25), 0.25, 0.28, 12, false)
	Parts.coiled_hawser(k, Vector3(-2.8, py, -27.2), 0.34)
	Parts.coiled_hawser(k, Vector3( 2.8, py, -27.2), 0.34)
	Parts.wooden_bucket(k, Vector3(-6.2, py, -27.4), 1.0)
	var gate_d := _make_gate(z, "BerthGate_D", Vector3(0.0, py, -26.20), 0.0, lmask)
	z.set_meta("berth_gate_D", gate_d)

	# 4-Ring Indigo Channel Buoy, Berth D Bell, Tall Hooded Mist-Lantern Poles & 20 Floating Candle-Lotus Vigil Rafts!
	var bell_d := Parts.berth_bell_stand(k, z, Vector3(-3.8, py, -28.1), PI, 4, lmask)
	Parts.channel_buoy(k, z, Vector3(4.4, 0.0, -23.4), 4, lmask)
	for lx: float in [-16.0, -8.5, 8.5, 16.0]:
		k.call("cyl", "sr.cedar", Vector3(lx, py + 2.25, -26.8), 0.11, 4.50, 8, true)
		k.call("rod", "sr.cedar", Vector3(lx, py + 4.35, -26.8), Vector3(lx, py + 4.15, -25.6), 0.05, 0.04, 8, true)
		k.call("rod", "sr.cedar.carv", Vector3(lx, py + 3.65, -26.8), Vector3(lx, py + 4.20, -26.1), 0.04, 0.036, 6, true)
		Parts.hanging_wax_lantern(k, z, Vector3(lx, py + 3.82, -25.6), true, lmask, 0.24)
	# Shimmering open-water crescent of 20 Floating Candle-Lotus Vigil Rafts flanking BOTH sides of Berth D (clear of vessel hull!)
	var raft_flames: Array[MeshInstance3D] = []
	var raft_mats: Array[StandardMaterial3D] = []
	var raft_coords: Array[Vector3] = [
		# 12 West-flank foreground & midground rafts glowing across Berth D's dark open water!
		Vector3(-9.4,  0.02, -24.4), Vector3(-11.8, 0.02, -23.6), Vector3(-14.2, 0.02, -22.2),
		Vector3(-9.6,  0.02, -20.8), Vector3(-12.4, 0.02, -19.2), Vector3(-15.0, 0.02, -17.4),
		Vector3(-10.2, 0.02, -16.6), Vector3(-13.2, 0.02, -14.2), Vector3(-11.0, 0.02, -11.4),
		Vector3(-16.2, 0.02, -20.5), Vector3(-14.6, 0.02, -11.8), Vector3(-8.8,  0.02, -13.2),
		# 8 East-flank vigil rafts balancing the northern lantern ring!
		Vector3( 9.4,  0.02, -24.2), Vector3( 12.2, 0.02, -22.8), Vector3( 14.6, 0.02, -20.4),
		Vector3( 9.8,  0.02, -19.4), Vector3( 12.8, 0.02, -17.0), Vector3( 10.6, 0.02, -14.2),
		Vector3( 13.6, 0.02, -11.8), Vector3( 15.8, 0.02, -15.6),
	]
	for rp: Vector3 in raft_coords:
		var rf := Parts.candle_lotus_raft(k, z, rp, lmask)
		raft_flames.append(rf["flame"] as MeshInstance3D)
		raft_mats.append(rf["flame_mat"] as StandardMaterial3D)
	z.set_meta("vigil_rafts", {"flames": raft_flames, "mats": raft_mats})

	# Tall mist-reeds & grounded marsh-islet willows framing the eastern & northern banks (ZERO tree standing in open water!)
	for ri in 8:
		var rx := -18.0 + float(ri) * 5.2
		Parts.reed_clump(k, Vector3(rx, -0.2, -39.5), 1.35, 50 + ri, 14)
	Parts.reed_clump(k, Vector3(48.6, -0.2, -5.6), 1.20, 71, 12)
	Parts.reed_clump(k, Vector3(48.8, -0.2,  3.6), 1.20, 72, 12)
	# Sculpted dark-silt & lush mossy marsh-bank islets rising from the lakebed cleanly beneath BOTH eastern willows (ZERO bare grey stone collar in Shot 13!)
	for w_isle: Array in [[Vector3(39.4, 0.0, -18.0), 1.15, 81], [Vector3(40.2, 0.0, 16.0), 1.10, 82]]:
		var wp: Vector3 = w_isle[0] as Vector3
		var is_prof: Array[Vector2] = [
			Vector2(4.45, -2.25), Vector2(3.95, -0.35), Vector2(3.55, 0.06),
			Vector2(2.85, 0.44), Vector2(1.45, 0.88),
		]
		k.call("lathe_at", "sr.silt", Vector2(wp.x, wp.z), is_prof, 12, 0.0)
		var turf_p: Array[Vector2] = [
			Vector2(3.72, 0.04), Vector2(3.32, 0.42), Vector2(2.40, 0.82),
			Vector2(1.38, 1.00), Vector2(0.12, 1.05),
		]
		k.call("lathe_at", "sr.moss", Vector2(wp.x, wp.z), turf_p, 12, 0.0)
		for ri_w in 6:
			var ra := float(ri_w) * TAU / 6.0 + 0.35
			Parts.reed_clump(k, Vector3(wp.x + cos(ra) * 3.15, -0.15, wp.z + sin(ra) * 3.15), 1.02, int(w_isle[2]) * 7 + ri_w, 10)
		Parts.knoll_shrub(k, Vector3(wp.x + 1.45, 0.72, wp.z - 1.25), 0.78, int(w_isle[2]) + 11)
		Parts.marsh_willow(k, Vector3(wp.x, 0.96, wp.z), float(w_isle[1]))

	# ---- 5. Zone IV Lighting (4 lamps — strictly within 24-lamp total budget; warm golden bow vigil spill at Berth D!)
	var l_c: OmniLight3D = z.call("lamp", Vector3(28.5, py + 3.4,  -1.0), Color(0.86, 0.94, 1.0), 2.4, 20.0, false)
	var l_w: OmniLight3D = z.call("lamp", Vector3(44.0, py + 3.8,  -1.0), Color(1.0, 0.80, 0.48), 2.4, 20.0, false)
	var l_d1: OmniLight3D = z.call("lamp", Vector3(-8.5, py + 3.6, -24.5), Color(0.26, 0.54, 1.0), 2.5, 21.0, false)
	var l_d2: OmniLight3D = z.call("lamp", Vector3(-1.4, py + 3.2, -24.6), Color(1.0, 0.68, 0.24), 3.3, 24.0, false)
	z.call("lights_too", l_c,  ["shrine_mudhif_nave", "shrine_rudder_deck"])
	z.call("lights_too", l_d1, ["shrine_mudhif_nave", "shrine_rudder_deck", "azure_hermit_cove", "knoll_ghat"])
	z.call("lights_too", l_d2, ["shrine_mudhif_nave", "shrine_rudder_deck", "knoll_ghat"])
	z.set_meta("vigil_lights", [l_d1, l_d2])

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "berth_bell_c", Vector3(27.6, py + 1.6, -3.8), "Ring the Rill-Mouth Current Bell", func() -> void:
		host.call("action_ring_berth_bell", "C")
	, "use", {"shapes": [bell_c]})
	z.call("u", "weir_sluice_gate", Vector3(42.2, py + 1.5, -1.0), "Haul the Rill-Mouth Timber Weir Gate", func() -> void:
		host.call("action_toggle_weir_gate")
	, "use", {"reach": 4.2, "shapes": [weir_board]})
	z.call("u", "berth_bell_d", Vector3(-3.8, py + 1.6, -28.1), "Ring the Outer Mist-Reed Vigil Bell", func() -> void:
		host.call("action_ring_berth_bell", "D")
	, "use", {"shapes": [bell_d]})
	z.call("u", "vigil_candle_rafts", Vector3(2.8, py + 1.1, -27.2), "Light & Launch a Floating Candle-Lotus Raft", func() -> void:
		host.call("action_light_vigil_rafts")
	, "use")
