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
	# Heavy Cedar Sluice Frame straddling Qorī's canal at x = 44.6 + overhead spoked bronze hoist winch!
	for sz: float in [-3.5, 1.5]:
		k.call("cyl", "sr.cedar.pitch", Vector3(44.6, py + 2.15, sz), 0.24, 4.30, 10, true)
	k.call("bx", "sr.cedar.carv", Vector3(44.6, py + 4.18, -1.0), Vector3(0.56, 0.38, 6.00), false)
	k.call("bx", "sr.bronze",     Vector3(44.6, py + 4.44, -1.0), Vector3(0.62, 0.16, 5.60), false)
	# Spoked Cedar & Bronze Sluice Winch Wheel mounted atop the north pier post (z = -3.5)
	var winch := Node3D.new(); winch.name = "WeirHoistWinch"; winch.position = Vector3(44.6, py + 4.45, -3.5); z.add_child(winch)
	var m_wh := StandardMaterial3D.new(); m_wh.albedo_color = Color(0.80, 0.60, 0.26); m_wh.metallic = 0.82; m_wh.roughness = 0.32
	var m_wd := StandardMaterial3D.new(); m_wd.albedo_color = Color(0.38, 0.22, 0.12); m_wd.roughness = 0.72
	var wrim := TorusMesh.new(); wrim.inner_radius = 0.56; wrim.outer_radius = 0.68; wrim.rings = 16; wrim.ring_segments = 8
	var wmi := MeshInstance3D.new(); wmi.mesh = wrim; wmi.material_override = m_wh; wmi.rotation.x = PI * 0.5; wmi.layers = lmask; winch.add_child(wmi)
	for spi in 4:
		var sp := MeshInstance3D.new(); var spm := CylinderMesh.new(); spm.top_radius = 0.032; spm.bottom_radius = 0.032; spm.height = 1.24; spm.radial_segments = 8
		sp.mesh = spm; sp.material_override = m_wd; sp.rotation.z = float(spi) * PI / 4.0; sp.layers = lmask; winch.add_child(sp)

	# Articulated Timber-Planked Weir Sluice Board (6 banded dark cedar planks + 3 riveted iron straps + twin bronze gear racks!)
	var weir_board := Node3D.new()
	weir_board.name = "WeirSluiceBoard"
	weir_board.position = Vector3(44.6, 0.55, -1.0)
	z.add_child(weir_board)
	var m_plank_a := StandardMaterial3D.new(); m_plank_a.albedo_color = Color(0.34, 0.21, 0.13); m_plank_a.roughness = 0.76
	var m_plank_b := StandardMaterial3D.new(); m_plank_b.albedo_color = Color(0.28, 0.17, 0.11); m_plank_b.roughness = 0.78
	var m_iron := StandardMaterial3D.new(); m_iron.albedo_color = Color(0.22, 0.24, 0.28); m_iron.metallic = 0.80; m_iron.roughness = 0.42
	for pli in 6:
		var py_pl := -0.92 + float(pli) * 0.365
		var pmi := MeshInstance3D.new(); var pbm := BoxMesh.new(); pbm.size = Vector3(0.24, 0.33, 4.78)
		pmi.mesh = pbm; pmi.material_override = m_plank_a if pli % 2 == 0 else m_plank_b
		pmi.position = Vector3(0.0, py_pl, 0.0); pmi.layers = lmask; weir_board.add_child(pmi)
	for sz_st: float in [-1.85, 0.0, 1.85]:
		var st_m := MeshInstance3D.new(); var st_b := BoxMesh.new(); st_b.size = Vector3(0.29, 2.18, 0.14)
		st_m.mesh = st_b; st_m.material_override = m_iron; st_m.position = Vector3(0.0, 0.0, sz_st); st_m.layers = lmask; weir_board.add_child(st_m)
	for sz_rk: float in [-1.45, 1.45]:
		var rack := MeshInstance3D.new(); var rbm := BoxMesh.new(); rbm.size = Vector3(0.16, 3.80, 0.16)
		rack.mesh = rbm; rack.material_override = m_wh; rack.position = Vector3(0.0, 1.85, sz_rk); rack.layers = lmask; weir_board.add_child(rack)

	# Dedicated Spinning Rill-Mouth Mill-Race Wave-Wheel Prayer Drum anchored clearly out in Berth C's foaming outflow at (23.4, 0.56, -4.6)!
	var mill_wheel := Parts.wave_wheel_drum(z, Vector3(23.4, 0.56, -4.6), lmask)
	mill_wheel.rotation.y = PI * 0.5   # Axle aligned N-S so paddles bite East->West Qorī outflow!
	for sz_m: float in [-5.8, -3.4]:
		k.call("rod", "sr.cedar", Vector3(26.4, py - 0.04, sz_m), Vector3(22.2, 0.58, sz_m), 0.11, 0.11, 8, true)
	k.call("rod", "sr.cedar", Vector3(22.2, 0.58, -5.8), Vector3(22.2, 0.58, -3.4), 0.11, 0.11, 8, true)

	# Layered Sculpted Turbulent Whitewater Surge Plume (100% HIDDEN when weir_open = false -> ZERO Shot 03 rectangle!)
	var foam_group := Node3D.new()
	foam_group.name = "WeirSurgePlume"
	z.add_child(foam_group)
	var foam_mat := StandardMaterial3D.new()
	foam_mat.albedo_color = Color(0.54, 0.92, 0.96, 0.72)
	foam_mat.emission_enabled = true
	foam_mat.emission = Color(0.36, 0.84, 0.92)
	foam_mat.emission_energy_multiplier = 0.65
	foam_mat.roughness = 0.16
	foam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var foam_crest_mat := StandardMaterial3D.new()
	foam_crest_mat.albedo_color = Color(0.90, 0.98, 1.00, 0.78)
	foam_crest_mat.emission_enabled = true
	foam_crest_mat.emission = Color(0.75, 0.95, 1.00)
	foam_crest_mat.emission_energy_multiplier = 0.85
	foam_crest_mat.roughness = 0.22
	foam_crest_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Main foaming turquoise current roaring out beneath the Weir Sluice, under the footbridge & straight through the Mill-Race Wheel!
	for fspec: Array in [
		[Vector3(42.4, 0.06, -1.0), Vector3(5.6, 0.08, 3.8), foam_mat],
		[Vector3(31.2, 0.05, -2.2), Vector3(13.5, 0.07, 3.6), foam_mat],
		[Vector3(22.4, 0.05, -4.4), Vector3(8.2, 0.06, 4.6), foam_mat],
		[Vector3(43.4, 0.12, -1.0), Vector3(2.8, 0.12, 4.0), foam_crest_mat],
		[Vector3(41.2, 0.10, -1.2), Vector3(2.6, 0.08, 2.0), foam_crest_mat],
		[Vector3(24.0, 0.10, -4.6), Vector3(5.6, 0.08, 1.6), foam_crest_mat],
	]:
		var fmi := MeshInstance3D.new()
		var fbm := BoxMesh.new(); fbm.size = fspec[1] as Vector3
		fmi.mesh = fbm; fmi.material_override = fspec[2] as Material
		fmi.position = fspec[0] as Vector3; fmi.layers = lmask; fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
		k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, -37.2), 0.20, 3.04, 8, false)
	# Open nautical post-and-rail balustrades along North-East Dike & Berth D Mist Ring (leaving x in [-1.6, +1.6] docking bay!)
	k.call("pier_rail", Vector3(35.85, py, -37.85), Vector3(35.85, py, -10.0), 1.02)
	k.call("pier_rail", Vector3(26.15, py, -26.15), Vector3(26.15, py, -10.0), 1.02)
	k.call("pier_rail", Vector3(-22.0, py, -37.85), Vector3(35.85, py, -37.85), 1.02)
	k.call("pier_rail", Vector3(-22.0, py, -26.15), Vector3(-1.6,  py, -26.15), 1.02)
	k.call("pier_rail", Vector3(  1.6, py, -26.15), Vector3(26.15, py, -26.15), 1.02)
	# Twin carved mooring bollards & articulated Berth D Mooring Gate!
	for bx_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(bx_m, py + 0.58, -26.25), 0.22, 1.16, 12, true)
		k.call("cyl", "sr.rope",        Vector3(bx_m, py + 0.72, -26.25), 0.25, 0.28, 12, false)
	var gate_d := _make_gate(z, "BerthGate_D", Vector3(0.0, py, -26.20), 0.0, lmask)
	z.set_meta("berth_gate_D", gate_d)

	# 4-Ring Indigo Channel Buoy, Berth D Bell, Tall Hooded Mist-Lantern Poles & 16 Floating Candle-Lotus Vigil Rafts!
	var bell_d := Parts.berth_bell_stand(k, z, Vector3(-3.8, py, -27.4), PI, 4, lmask)
	Parts.channel_buoy(k, z, Vector3(4.4, 0.0, -23.4), 4, lmask)
	for lx: float in [-16.0, -8.5, 8.5, 16.0]:
		k.call("cyl", "sr.cedar", Vector3(lx, py + 2.25, -26.8), 0.11, 4.50, 8, true)
		k.call("rod", "sr.cedar", Vector3(lx, py + 4.35, -26.8), Vector3(lx, py + 4.15, -25.6), 0.05, 0.04, 8, true)
		Parts.hanging_wax_lantern(k, z, Vector3(lx, py + 3.82, -25.6), true, lmask)
	# Shimmering open-water crescent of 16 Floating Candle-Lotus Vigil Rafts flanking BOTH sides of Berth D (clear of vessel hull!)
	var raft_flames: Array[MeshInstance3D] = []
	var raft_mats: Array[StandardMaterial3D] = []
	var raft_coords: Array[Vector3] = [
		# 9 West-flank foreground rafts glowing across Berth D's dark open water!
		Vector3(-9.4,  0.02, -24.4), Vector3(-11.8, 0.02, -23.6), Vector3(-14.2, 0.02, -22.2),
		Vector3(-9.6,  0.02, -20.8), Vector3(-12.4, 0.02, -19.2), Vector3(-15.0, 0.02, -17.4),
		Vector3(-10.2, 0.02, -16.6), Vector3(-13.2, 0.02, -14.2), Vector3(-11.0, 0.02, -11.4),
		# 7 East-flank vigil rafts balancing the northern lantern ring!
		Vector3( 9.4,  0.02, -24.2), Vector3( 12.2, 0.02, -22.8), Vector3( 14.6, 0.02, -20.4),
		Vector3( 9.8,  0.02, -19.4), Vector3( 12.8, 0.02, -17.0), Vector3( 10.6, 0.02, -14.2),
		Vector3( 13.6, 0.02, -11.8),
	]
	for rp: Vector3 in raft_coords:
		var rf := Parts.candle_lotus_raft(k, z, rp, lmask)
		raft_flames.append(rf["flame"] as MeshInstance3D)
		raft_mats.append(rf["flame_mat"] as StandardMaterial3D)
	z.set_meta("vigil_rafts", {"flames": raft_flames, "mats": raft_mats})

	# Tall mist-reeds & willows framing the eastern & northern banks!
	for ri in 8:
		var rx := -18.0 + float(ri) * 5.2
		Parts.reed_clump(k, Vector3(rx, -0.2, -39.5), 1.35, 50 + ri, 10)
	Parts.marsh_willow(k, Vector3(38.0, py, -18.0), 1.15)
	Parts.marsh_willow(k, Vector3(39.0, py,  16.0), 1.10)

	# ---- 5. Zone IV Lighting (4 lamps — strictly within 24-lamp total budget!)
	var l_c: OmniLight3D = z.call("lamp", Vector3(28.5, py + 3.4,  -1.0), Color(0.86, 0.94, 1.0), 2.4, 20.0, false)
	var l_w: OmniLight3D = z.call("lamp", Vector3(44.0, py + 3.8,  -1.0), Color(1.0, 0.80, 0.48), 2.2, 20.0, false)
	var l_d1: OmniLight3D = z.call("lamp", Vector3(-6.0, py + 3.2, -27.5), Color(0.32, 0.62, 1.0), 3.0, 26.0, false)
	var l_d2: OmniLight3D = z.call("lamp", Vector3( 6.0, py + 3.2, -27.5), Color(1.0, 0.68, 0.24), 3.2, 26.0, false)
	z.call("lights_too", l_c,  ["shrine_mudhif_nave", "shrine_rudder_deck"])
	z.call("lights_too", l_d1, ["shrine_mudhif_nave", "shrine_rudder_deck", "azure_hermit_cove"])
	z.call("lights_too", l_d2, ["shrine_mudhif_nave", "shrine_rudder_deck"])
	z.set_meta("vigil_lights", [l_d1, l_d2])

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "berth_bell_c", Vector3(27.6, py + 1.6, -3.8), "Ring the Rill-Mouth Current Bell", func() -> void:
		host.call("action_ring_berth_bell", "C")
	, "use", {"shapes": [bell_c]})
	z.call("u", "weir_sluice_gate", Vector3(42.2, py + 1.5, -1.0), "Haul the Rill-Mouth Timber Weir Gate", func() -> void:
		host.call("action_toggle_weir_gate")
	, "use", {"reach": 4.2, "shapes": [weir_board]})
	z.call("u", "berth_bell_d", Vector3(-3.8, py + 1.6, -27.4), "Ring the Outer Mist-Reed Bell", func() -> void:
		host.call("action_ring_berth_bell", "D")
	, "use", {"shapes": [bell_d]})
	z.call("u", "vigil_candle_rafts", Vector3(2.8, py + 1.1, -27.2), "Light & Launch a Floating Candle-Lotus Raft", func() -> void:
		host.call("action_light_vigil_rafts")
	, "use")
