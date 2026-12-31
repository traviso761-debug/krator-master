extends RefCounted
## ZONE III: blue_lotus_ponds — BERTH B BLUE-LOTUS PIER, FOUR WALLED BLUE-LOTUS PONDS,
## PLEASURE-DOME STEWARD'S TRIPLE-GOLD SCALES PAVILION & AZURE DREAM FISHERMONKS' TEA HUT!
## Houses Cross-Zone Link #3 (Sliding Woven-Reed Channel Blind & Indigo Buoy opening the
## secret northwest waterway to Azure Hermit Cove!) and the articulated Berth B Mooring Gate!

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

	# ---- 1. Berth B — Blue-Lotus Pier (X in [-36, -26], Z in [-8, +10], y = +0.90 m!)
	k.call("bx", "sr.timber", Vector3(-31.0, py - 0.14, 1.0), Vector3(10.0, 0.28, 18.0), true)
	for pz: float in [-7.0, -2.0, 3.0, 9.0]:
		for px: float in [-35.2, -26.6]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.82, pz), 0.20, 2.80, 8, false)
	# Open nautical post-and-rail cedar balustrades at x = -26.15, leaving exact 3.2 m docking opening z in [-1.6, +1.6]!
	k.call("pier_rail", Vector3(-26.15, py,  1.6), Vector3(-26.15, py,  10.0), 1.02)
	k.call("pier_rail", Vector3(-26.15, py, -8.0), Vector3(-26.15, py,  -1.6), 1.02)
	# Twin carved mooring bollards & articulated Berth B Mooring Gate!
	for bz_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(-26.25, py + 0.58, bz_m), 0.22, 1.16, 12, true)
		k.call("cyl", "sr.rope",        Vector3(-26.25, py + 0.72, bz_m), 0.25, 0.28, 12, false)
	var gate_b := _make_gate(z, "BerthGate_B", Vector3(-26.20, py, 0.0), PI * 0.5, lmask)
	z.set_meta("berth_gate_B", gate_b)
	# 2-Ring Indigo Buoy off Berth B + Berth B Reed-Ring Bell!
	var bell_b := Parts.berth_bell_stand(k, z, Vector3(-27.6, py, 3.6), PI * 0.5, 2, lmask)
	Parts.channel_buoy(k, z, Vector3(-23.4, 0.0, -4.4), 2, lmask)

	# ---- 2. Four Walled Blue-Lotus Ponds & Cross Dike (X in [-54, -36], Z in [-8, +4], y = +0.90 m!)
	# Walkable perimeter dike + central cross-causeway dividing 4 sunken crystalline turquoise lotus basins!
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -2.0), Vector3(18.0, 0.28, 2.4), true)   # East-West central dike
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -2.0), Vector3(2.4, 0.28, 12.0), true)   # North-South central dike
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14,  3.2), Vector3(18.0, 0.28, 1.6), true)   # South dike rim
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -7.2), Vector3(18.0, 0.28, 1.6), true)   # North dike rim
	k.call("bx", "sr.stone.ghat", Vector3(-53.2, py - 0.14, -2.0), Vector3(1.6, 0.28, 12.0), true)   # West dike rim
	k.call("bx", "sr.stone.ghat", Vector3(-36.8, py - 0.14, -2.0), Vector3(1.6, 0.28, 12.0), true)   # East dike rim
	# Solid masonry basin walls down to lakebed + west outer garden wall + willow shade!
	k.call("bx", "sr.stone.wet", Vector3(-53.8, py + 0.55, -2.0), Vector3(0.32, 1.10, 12.0), true)
	Parts.marsh_willow(k, Vector3(-52.8, py, -2.0), 1.05)
	# Four Glowing Walled Blue-Lotus Basins filled with turquoise water (y=+0.46), emerald pads, cobalt lotus & koi!
	var pond_centers := [
		Vector3(-49.2, 0.44,  0.8),
		Vector3(-40.8, 0.44,  0.8),
		Vector3(-49.2, 0.44, -4.8),
		Vector3(-40.8, 0.44, -4.8),
	]
	for pi in pond_centers.size():
		var pc: Vector3 = pond_centers[pi]
		# Solid basin bed at y = -0.15 m + raised travertine coping curbs (+12 cm tall -> crisp 4-pond geometry!)
		k.call("bx", "sr.silt",       Vector3(pc.x, -0.35, pc.z), Vector3(5.6, 0.40, 3.2), true)
		k.call("bx", "sr.water.pond", Vector3(pc.x,  0.42, pc.z), Vector3(5.5, 0.08, 3.1), false)
		k.call("bx", "sr.stone.ghat", Vector3(pc.x, py + 0.06, pc.z + 1.66), Vector3(5.96, 0.12, 0.22), false)
		k.call("bx", "sr.stone.ghat", Vector3(pc.x, py + 0.06, pc.z - 1.66), Vector3(5.96, 0.12, 0.22), false)
		k.call("bx", "sr.stone.ghat", Vector3(pc.x - 2.86, py + 0.06, pc.z), Vector3(0.22, 0.12, 3.10), false)
		k.call("bx", "sr.stone.ghat", Vector3(pc.x + 2.86, py + 0.06, pc.z), Vector3(0.22, 0.12, 3.10), false)
		Parts.lotus_cluster(k, Vector3(pc.x, 0.46, pc.z), 7, 1.75, 20 + pi)
		Parts.koi_fish(k, Vector3(pc.x - 0.9, 0.20, pc.z + 0.4), 0.7 + float(pi), true)
		Parts.koi_fish(k, Vector3(pc.x + 1.0, 0.18, pc.z - 0.3), -1.4 + float(pi), false)
	# Woven blue-lotus harvest baskets standing at the center of the cross-dike!
	for bx_h: float in [-46.1, -43.9]:
		k.call("lathe_at", "sr.reed.gold", Vector2(bx_h, -0.75),
			[Vector2(0.24, 0.0), Vector2(0.36, 0.26), Vector2(0.40, 0.46), Vector2(0.34, 0.48)], 12, py)
		k.call("lathe_at", "sr.lotus.blue", Vector2(bx_h, -0.75),
			[Vector2(0.04, 0.0), Vector2(0.22, 0.10), Vector2(0.16, 0.20), Vector2(0.04, 0.22)], 10, py + 0.44)

	# ---- 3. Pleasure-Dome Steward's Triple-Gold Scales Pavilion (X in [-54, -36], Z in [-20, -8], y = +0.90 m!)
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -14.0), Vector3(18.0, 0.28, 12.0), true)
	# Grounded timber pier foundation extending cleanly down to y = -2.40 m into silt bed (ZERO floating foundation in Shot 19!)
	k.call("bx", "sr.timber.wet", Vector3(-45.0, -0.82, -14.0), Vector3(17.4, 3.16, 11.4), false)
	# Ornate Crimson-Lacquered & Gilded Xanadu Pavilion Colonnade + Coffered Dark-Cedar Ceiling aligned DEAD-CENTER onto ALL 8 capitals!
	for px: float in [-53.0, -47.6, -42.4, -37.0]:
		for pz: float in [-19.2, -8.8]:
			k.call("cyl", "sr.lacq.crim", Vector3(px, py + 2.02, pz), 0.18, 3.96, 12, true)
			k.call("cyl", "sr.gilt",      Vector3(px, py + 3.88, pz), 0.24, 0.18, 12, false)
			k.call("cyl", "sr.gilt",      Vector3(px, py + 0.10, pz), 0.24, 0.20, 12, false)
		# Transverse carved-cedar coffer beam resting directly on North & South column capitals!
		k.call("bx", "sr.cedar.carv", Vector3(px, py + 4.02, -14.0), Vector3(0.32, 0.24, 11.4), false)
		k.call("bx", "sr.gilt",       Vector3(px, py + 3.88, -14.0), Vector3(0.14, 0.05, 11.2), false)
	for cz: float in [-19.2, -14.0, -8.8]:
		k.call("bx", "sr.cedar.carv", Vector3(-45.0, py + 4.02, cz), Vector3(17.4, 0.24, 0.32), false)
		k.call("bx", "sr.gilt",       Vector3(-45.0, py + 3.88, cz), Vector3(17.2, 0.05, 0.14), false)
	# Crimson-and-gold brocade silk valance swags draping between the East & North colonnade bays!
	for vx: float in [-50.3, -45.0, -39.7]:
		k.call("bx", "sr.broc.crim", Vector3(vx, py + 3.66, -19.2), Vector3(4.8, 0.38, 0.08), false)
		k.call("bx", "sr.gilt",      Vector3(vx, py + 3.45, -19.2), Vector3(4.8, 0.05, 0.10), false)
	# Crimson brocade back-screen wall on West with carved gilt window mullions + Imperial banners!
	k.call("wall", "sr.lacq.crim", Vector3(-54.0, py - 0.08, -20.0), Vector3(-54.0, py - 0.08, -8.0), 4.32, 0.36, [
		{"u": 6.0, "w": 3.0, "y": 1.28, "h": 1.8},
	])
	for dz_p: float in [-0.9, -0.3, 0.3, 0.9]:
		k.call("cyl", "sr.gilt", Vector3(-54.0, py + 2.10, -14.0 + dz_p), 0.035, 1.82, 6, false)
	k.call("bx", "sr.gilt", Vector3(-54.0, py + 1.18, -14.0), Vector3(0.46, 0.08, 3.12), false)
	k.call("bx", "sr.gilt", Vector3(-54.0, py + 3.02, -14.0), Vector3(0.46, 0.09, 3.12), false)
	for bz_p: float in [-17.4, -10.6]:
		k.call("bx", "sr.broc.crim", Vector3(-53.6, py + 2.30, bz_p), Vector3(0.06, 2.50, 1.35), false)
		k.call("bx", "sr.gilt",      Vector3(-53.6, py + 3.58, bz_p), Vector3(0.10, 0.08, 1.48), false)
	k.call("bx", "sr.broc.crim", Vector3(-45.0, py + 0.025, -14.0), Vector3(8.4, 0.03, 5.6), false)   # Raised 1 cm carpet -> 0 coplanar!
	# Matte dark-carved cedar soffit ceiling (ZERO harsh glossy specular glare!) crowned by upturned lacquered-teal & gilt roof!
	k.call("bx", "sr.cedar.carv", Vector3(-45.0, py + 4.24, -14.0), Vector3(18.4, 0.28, 12.4), false)
	k.call("bx", "sr.lacq.teal",  Vector3(-45.0, py + 4.58, -14.0), Vector3(19.2, 0.34, 13.2), false)
	k.call("bx", "sr.gilt",       Vector3(-45.0, py + 4.86, -14.0), Vector3(14.0, 0.18, 8.0), false)
	# Hero Prop: Ornate Triple-Gold Balance Scales, Gilded Coffers, Tribute Celadon Amphorae & Clerk's Ledger Desk!
	var scales := Parts.triple_gold_scales(k, z, Vector3(-45.0, py, -14.8), lmask)
	Parts.woven_chest(k, Vector3(-49.2, py, -16.8), 0.0, true)
	Parts.woven_chest(k, Vector3(-40.8, py, -16.8), 0.0, true)
	# Glazed celadon tribute amphorae on carved crimson plinths flanking the West banners!
	for az_p: float in [-17.4, -10.6]:
		k.call("bx", "sr.cedar.carv", Vector3(-52.2, py + 0.24, az_p), Vector3(0.70, 0.48, 0.70), true)
		k.call("lathe_at", "sr.celadon", Vector2(-52.2, az_p),
			[Vector2(0.16, 0.0), Vector2(0.28, 0.30), Vector2(0.22, 0.62), Vector2(0.12, 0.74), Vector2(0.16, 0.82)], 14, py + 0.48)
		k.k.call("sol_cyl", Vector3(-52.2, py + 0.85, az_p), 0.28, 0.85)
	# Pleasure-Dome Clerk's tall lacquer writing lectern & stacked tribute scrolls near East column!
	k.call("bx", "sr.cedar.carv", Vector3(-40.2, py + 0.56, -12.0), Vector3(0.84, 1.12, 0.66), true)
	k.call("bx", "sr.parch",      Vector3(-40.2, py + 1.14, -12.0), Vector3(0.62, 0.04, 0.46), false)
	k.call("rod", "sr.parch",     Vector3(-40.45, py + 1.18, -11.88), Vector3(-39.95, py + 1.18, -11.88), 0.035, 0.035, 8, true)

	# ---- 4. Azure Dream Fishermonks' Tea Hut & Cross-Zone Link #3 Sliding Woven-Reed Channel Blind!
	# (X in [-36, -26], Z in [-28, -8], y = +0.90 m)
	k.call("bx", "sr.timber", Vector3(-31.0, py - 0.14, -18.0), Vector3(10.0, 0.28, 20.0), true)
	for pz: float in [-27.0, -21.0, -15.0, -9.0]:
		for px: float in [-35.2, -26.6]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.82, pz), 0.20, 2.80, 8, false)
	# Lagoon-side reed-and-cedar wall with arched viewing windows onto the water!
	k.call("wall", "sr.cedar", Vector3(-26.0, py, -28.0), Vector3(-26.0, py, -8.0), 4.0, 0.34, [
		{"u": 5.0, "w": 3.0, "y": 1.0, "h": 2.0, "head": "point"},
		{"u": 14.0, "w": 3.0, "y": 1.0, "h": 2.0, "head": "point"},
	])
	# North wall facing Azure Hermit Cove (z = -28.0) with 2.8 m portal guarded by the Sliding Reed Channel Blind!
	k.call("wall", "sr.cedar", Vector3(-36.0, py, -28.0), Vector3(-26.0, py, -28.0), 4.0, 0.34, [
		{"u": 5.0, "w": 2.8, "y": 0.0, "h": 3.1},
	])
	# Solid corner cedar pier capping the wall junction at (-26.0, -28.0) (prevents LookAudit open wall end-cap!)
	k.call("bx", "sr.cedar", Vector3(-26.0, py + 2.05, -28.0), Vector3(0.46, 4.10, 0.46), true)
	k.call("bx", "sr.reed.thatch", Vector3(-31.0, py + 4.14, -18.0), Vector3(10.6, 0.28, 20.4), false)
	# Indigo tea cushions & low tea tray aligned with tea_1..2 seats in sr_sim_plan.gd!
	k.call("bx", "sr.cedar", Vector3(-30.5, py + 0.24, -18.0), Vector3(1.10, 0.48, 3.80), true)
	for tz: float in [-16.5, -19.5]:
		k.call("bx", "sr.curt.ind", Vector3(-28.9, py + 0.14, tz), Vector3(0.76, 0.24, 0.92), true)
	# Cross-Zone Link #3: Articulated Sliding Woven-Reed Channel Blind + Hooded Indigo Beacon Buoy!
	var blind_rig := Node3D.new()
	blind_rig.name = "ReedChannelBlind"
	blind_rig.position = Vector3(-31.0, py, -27.7)
	z.add_child(blind_rig)
	var m_br := StandardMaterial3D.new(); m_br.albedo_color = Color(0.74, 0.58, 0.30); m_br.roughness = 0.85
	var m_bi := StandardMaterial3D.new(); m_bi.albedo_color = Color(0.14, 0.28, 0.64); m_bi.roughness = 0.62
	var b_panel := MeshInstance3D.new()
	var b_bm := BoxMesh.new(); b_bm.size = Vector3(2.60, 2.75, 0.14)
	b_panel.mesh = b_bm; b_panel.material_override = m_br; b_panel.position = Vector3(0.0, 1.42, 0.0); b_panel.layers = lmask
	blind_rig.add_child(b_panel)
	var b_band := MeshInstance3D.new()
	var bb_m := BoxMesh.new(); bb_m.size = Vector3(2.64, 0.28, 0.18)
	b_band.mesh = bb_m; b_band.material_override = m_bi; b_band.position = Vector3(0.0, 1.42, 0.0); b_band.layers = lmask
	blind_rig.add_child(b_band)
	var buoy_lamp := Parts.hanging_wax_lantern(k, z, Vector3(-29.2, py + 2.65, -27.2), true, lmask)
	z.set_meta("channel_blind", {"node": blind_rig, "lamp": buoy_lamp, "closed_x": -31.0, "open_x": -28.4})

	# ---- 5. Zone III Lighting (3 lamps — strictly within 24-lamp total budget!)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, py + 3.4, -14.0), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-31.0, py + 3.2, -18.0), true,  lmask)
	var l1: OmniLight3D = z.call("lamp", Vector3(-45.0, py + 3.2, -14.0), Color(1.0, 0.72, 0.36), 2.8, 18.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-31.0, py + 3.0, -18.0), Color(0.36, 0.66, 1.0), 2.4, 18.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(-27.8, py + 3.2,   0.0), Color(0.95, 0.80, 0.48), 2.2, 18.0, false)
	z.call("lights_too", l2, ["azure_hermit_cove"])
	z.call("lights_too", l3, ["shrine_mudhif_nave", "shrine_rudder_deck"])

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "berth_bell_b", Vector3(-27.6, py + 1.6, 3.6), "Ring the Blue-Lotus Pier Bell", func() -> void:
		host.call("action_ring_berth_bell", "B")
	, "use", {"shapes": [bell_b]})
	z.call("u", "lotus_basket", Vector3(-45.0, py + 0.9, -0.8), "Gather Fresh Blue-Lotus Blossoms", func() -> void:
		host.call("action_gather_lotus")
	, "take")
	z.call("u", "triple_scales", Vector3(-45.0, py + 1.6, -14.6), "Examine the Triple-Gold Lotus Contract & Scales", func() -> void:
		host.call("action_inspect_triple_scales")
	, "look", {"shapes": [scales]})
	z.call("u", "channel_blind", Vector3(-31.0, py + 1.5, -26.8), "Slide Open the Woven-Reed Channel Blind", func() -> void:
		host.call("action_toggle_channel_blind")
	, "use", {"shapes": [blind_rig, buoy_lamp]})
