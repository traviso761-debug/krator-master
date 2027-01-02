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
	# Twin carved mooring bollards, coiled hawsers & articulated Berth B Mooring Gate!
	for bz_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(-26.25, py + 0.58, bz_m), 0.22, 1.16, 12, true)
		k.call("cyl", "sr.rope",        Vector3(-26.25, py + 0.72, bz_m), 0.25, 0.28, 12, false)
	Parts.coiled_hawser(k, Vector3(-27.2, py, -2.5), 0.34)
	Parts.wooden_bucket(k, Vector3(-27.4, py,  5.6), 1.05)
	var gate_b := _make_gate(z, "BerthGate_B", Vector3(-26.20, py, 0.0), PI * 0.5, lmask)
	z.set_meta("berth_gate_B", gate_b)
	# 2-Ring Indigo Buoy off Berth B + Berth B Reed-Ring Bell + Grounded Waterfront Lamp-Post!
	var bell_b := Parts.berth_bell_stand(k, z, Vector3(-27.6, py, 3.6), PI * 0.5, 2, lmask)
	Parts.pier_lantern_post(k, z, Vector3(-26.8, py, -5.2), Vector3(1.0, 0.0, 0.0), false, lmask, 3.6)
	Parts.channel_buoy(k, z, Vector3(-23.4, 0.0, -4.4), 2, lmask)

	# ---- 2. Four Walled Blue-Lotus Ponds & Cross Dike (X in [-54, -36], Z in [-8, +4], y = +0.90 m!)
	# Walkable perimeter dike + central cross-causeway dividing 4 sunken crystalline turquoise lotus basins!
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -2.0), Vector3(18.0, 0.28, 2.4), true)   # East-West central dike
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -2.0), Vector3(2.4, 0.28, 12.0), true)   # North-South central dike
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14,  3.2), Vector3(18.0, 0.28, 1.6), true)   # South dike rim
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -7.2), Vector3(18.0, 0.28, 1.6), true)   # North dike rim
	k.call("bx", "sr.stone.ghat", Vector3(-53.2, py - 0.14, -2.0), Vector3(1.6, 0.28, 12.0), true)   # West dike rim
	k.call("bx", "sr.stone.ghat", Vector3(-36.8, py - 0.14, -2.0), Vector3(1.6, 0.28, 12.0), true)   # East dike rim
	# Solid wet-stone lakebed foundation slab (y = -2.38..-0.22) + 4 perimeter masonry seawall skirts (y = -2.38..+0.76) enclosing the pond terrace cleanly into Lake Erehwon (FIXES P0-1 floating koi/basins under Dye Workshop in Shot 20!)
	k.call("bx", "sr.stone.wet", Vector3(-45.0, -1.30, -2.0), Vector3(17.8, 2.16, 11.8), false)
	k.call("bx", "sr.stone.wet", Vector3(-45.0, -0.81,  3.62), Vector3(17.9, 3.14, 0.68), false)
	k.call("bx", "sr.stone.wet", Vector3(-45.0, -0.81, -7.62), Vector3(17.9, 3.14, 0.68), false)
	k.call("bx", "sr.stone.wet", Vector3(-53.62, -0.81, -2.0), Vector3(0.68, 3.14, 11.6), false)
	k.call("bx", "sr.stone.wet", Vector3(-36.38, -0.81, -2.0), Vector3(0.68, 3.14, 11.6), false)
	# West outer garden parapet wall + grounded lakeside willow islet cleanly behind Shot 08's lens (ZERO foreground lens occlusion!)
	k.call("bx", "sr.stone.wet", Vector3(-53.8, py + 0.55, -2.0), Vector3(0.32, 1.10, 12.0), true)
	k.call("lathe_at", "sr.stone.wet", Vector2(-57.6, 2.2), [Vector2(3.6, -2.25), Vector2(3.0, -0.10), Vector2(2.4, 0.40), Vector2(1.6, 0.86)], 10, 0.0)
	k.call("lathe_at", "sr.moss",      Vector2(-57.6, 2.2), [Vector2(2.1, 0.42), Vector2(1.5, 0.86), Vector2(0.1, 0.96)], 10, 0.0)
	Parts.marsh_willow(k, Vector3(-57.6, 0.88, 2.2), 1.05)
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
		Parts.lotus_cluster(k, Vector3(pc.x, 0.46, pc.z), 8, 1.85, 20 + pi)
		Parts.koi_fish(k, Vector3(pc.x - 0.9, 0.20, pc.z + 0.4), 0.7 + float(pi), true)
		Parts.koi_fish(k, Vector3(pc.x + 1.0, 0.18, pc.z - 0.3), -1.4 + float(pi), false)
	# Carved low stone garden-lantern pedestals framing the central lotus pond corners!
	for glp: Vector3 in [Vector3(-46.3, py, -3.1), Vector3(-43.7, py, -3.1), Vector3(-37.8, py, 2.5), Vector3(-37.8, py, -6.5)]:
		k.call("bx",  "sr.stone.ghat", glp + Vector3(0.0, 0.32, 0.0), Vector3(0.38, 0.64, 0.38), true)
		k.call("cyl", "sr.bronze",     glp + Vector3(0.0, 0.74, 0.0), 0.12, 0.16, 10, false)
		k.call("cyl", "sr.glow.lantern", glp + Vector3(0.0, 0.92, 0.0), 0.10, 0.18, 10, false)
		k.call("cyl", "sr.lacq.teal",  glp + Vector3(0.0, 1.06, 0.0), 0.16, 0.08, 10, false)
	# Carved travertine Lotus Fountain Bowl centerpiece at cross-dike center of the 4 Blue Lotus Ponds (Meshy PBR!)
	var KMeshySR := preload("res://data/props/xanadu_landmarks/kmeshy_props.gd")
	KMeshySR.place(z, "meshy_xanadu_lotus_fountain_bowl", Vector3(-45.0, py, -2.0), 0.0, 1.38, true, true, lmask)
	# Woven blue-lotus harvest baskets brimming with individual sculpted blossoms + watering bucket along cross-dike!
	for bx_h: float in [-46.1, -43.9]:
		Parts.lotus_bouquet_basket(k, Vector3(bx_h, py, -0.75))
	Parts.wooden_bucket(k, Vector3(-47.4, py, -1.3), 0.95)
	# Sunlit North Pond Terrace Apron Dressing (Shot 08 foreground-left — carved cedar viewing bench & twin octagonal travertine iris planters!)
	k.call("bx", "sr.cedar.carv", Vector3(-45.0, py + 0.46, -7.62), Vector3(2.20, 0.09, 0.62), false)
	k.call("bx", "sr.curt.ind",   Vector3(-45.0, py + 0.53, -7.62), Vector3(1.96, 0.06, 0.50), false)
	for blx: float in [-45.88, -44.12]:
		for blz: float in [-7.84, -7.40]:
			k.call("bx", "sr.cedar.carv", Vector3(blx, py + 0.22, blz), Vector3(0.09, 0.44, 0.09), false)
	k.call("bx", "sr.cedar", Vector3(-45.0, py + 0.16, -7.62), Vector3(1.78, 0.05, 0.36), false)
	k.k.call("sol_box", -46.12, py, -7.95, -43.88, py + 0.58, -7.29)
	for pl_x: float in [-49.8, -38.0]:
		k.call("cyl", "sr.stone.ghat", Vector3(pl_x, py + 0.20, -7.70), 0.54, 0.40, 8, true)
		k.call("cyl", "sr.stone.wet",  Vector3(pl_x, py + 0.44, -7.70), 0.58, 0.16, 8, false)
		k.call("lathe_at", "sr.silt", Vector2(pl_x, -7.70), [Vector2(0.42, 0.0), Vector2(0.48, 0.36), Vector2(0.32, 0.42), Vector2(0.06, 0.46)], 8, py + 0.12)
		Parts.knoll_shrub(k, Vector3(pl_x, py + 0.48, -7.70), 0.56, int(abs(pl_x) * 3.0))

	# ---- 3. Pleasure-Dome Steward's Triple-Gold Scales Pavilion (X in [-54, -36], Z in [-20, -8], y = +0.90 m!)
	k.call("bx", "sr.stone.ghat", Vector3(-45.0, py - 0.14, -14.0), Vector3(18.0, 0.28, 12.0), true)
	# Grounded timber pier foundation extending cleanly down to y = -2.40 m into silt bed (ZERO floating foundation in Shot 19!)
	k.call("bx", "sr.timber.wet", Vector3(-45.0, -0.82, -14.0), Vector3(17.4, 3.16, 11.4), false)
	# Low carved stone lakeside balustrade & corner lantern piers edging the West terrace drop-off (Shot 09 far-left!)
	k.call("bx", "sr.stone.wet",  Vector3(-53.65, py + 0.36, -8.20), Vector3(0.42, 0.76, 0.56), true)
	k.call("bx", "sr.stone.ghat", Vector3(-53.65, py + 0.76, -8.20), Vector3(0.50, 0.10, 0.64), false)
	k.call("cyl", "sr.glow.lantern", Vector3(-53.65, py + 0.96, -8.20), 0.11, 0.22, 10, false)
	k.call("cyl", "sr.lacq.teal",    Vector3(-53.65, py + 1.12, -8.20), 0.18, 0.08, 10, false)
	# Ornate Crimson-Lacquered & Gilded Xanadu Pavilion Colonnade with Carved Knee-Braces + Luminous Warm Coffered Ceiling!
	for px: float in [-53.0, -47.6, -42.4, -37.0]:
		for pz: float in [-19.2, -8.8]:
			k.call("cyl", "sr.lacq.crim", Vector3(px, py + 2.02, pz), 0.18, 3.96, 12, true)
			k.call("cyl", "sr.gilt",      Vector3(px, py + 3.88, pz), 0.24, 0.18, 12, false)
			k.call("cyl", "sr.gilt",      Vector3(px, py + 0.09, pz), 0.24, 0.22, 12, false)
			var dz_br := 0.82 if pz < -14.0 else -0.82
			k.call("rod", "sr.cedar.carv", Vector3(px, py + 3.12, pz), Vector3(px, py + 3.90, pz + dz_br), 0.065, 0.058, 6, true)
			if px > -52.0:
				k.call("rod", "sr.cedar.carv", Vector3(px, py + 3.12, pz), Vector3(px - 0.78, py + 3.90, pz), 0.065, 0.058, 6, true)
			if px < -38.0:
				k.call("rod", "sr.cedar.carv", Vector3(px, py + 3.12, pz), Vector3(px + 0.78, py + 3.90, pz), 0.065, 0.058, 6, true)
		k.call("bx", "sr.cedar",  Vector3(px, py + 4.00, -14.0), Vector3(0.32, 0.26, 11.4), false)
		k.call("bx", "sr.gilt",   Vector3(px, py + 3.86, -14.0), Vector3(0.18, 0.05, 11.2), false)
	# Warm glowing brass column-sconce lanterns mounted on all 4 corner columns (0 extra OmniLight3Ds!)
	for cx_sc: float in [-53.0, -37.0]:
		for cz_sc: float in [-19.2, -8.8]:
			var ix_d := 0.44 if cx_sc < -45.0 else -0.44
			k.call("rod", "sr.bronze", Vector3(cx_sc, py + 2.90, cz_sc), Vector3(cx_sc + ix_d, py + 2.86, cz_sc), 0.032, 0.026, 6, true)
			Parts.hanging_wax_lantern(k, z, Vector3(cx_sc + ix_d, py + 2.52, cz_sc), false, lmask, 0.22)
	for cz: float in [-19.2, -14.0, -8.8]:
		k.call("bx", "sr.cedar",  Vector3(-45.0, py + 4.00, cz), Vector3(17.4, 0.26, 0.32), false)
		k.call("bx", "sr.gilt",   Vector3(-45.0, py + 3.86, cz), Vector3(17.2, 0.05, 0.18), false)
	# Luminous Warm Cedar Coffered Ceiling with Carved Bronze-and-Gilt Octagonal Lotus Bosses (ZERO flat white squares in Shot 09!)
	k.call("bx", "sr.softwood", Vector3(-45.0, py + 4.24, -14.0), Vector3(18.4, 0.26, 12.4), false)
	for bx_cf: float in [-50.3, -45.0, -39.7]:
		for bz_cf: float in [-16.6, -11.4]:
			k.call("bx", "sr.band",      Vector3(bx_cf, py + 4.10, bz_cf), Vector3(4.30, 0.05, 4.10), false)
			k.call("bx", "sr.broc.crim", Vector3(bx_cf, py + 4.07, bz_cf), Vector3(3.75, 0.05, 3.55), false)
			k.call("cyl", "sr.bronze",   Vector3(bx_cf, py + 4.03, bz_cf), 0.56, 0.06, 8, false)
			k.call("cyl", "sr.gilt",     Vector3(bx_cf, py + 4.00, bz_cf), 0.28, 0.08, 8, false)
	# Swept Four-Sided Hipped Glazed-Teal Xanadu Pagoda Roof & Golden Lotus Cupola (replaces flat stepped boxes in Shot 08!)
	k.call("hipped_pagoda_roof", "sr.lacq.teal", "sr.cedar.carv", Vector3(-45.0, py + 4.38, -14.0), 19.6, 13.6, 6.2, 5.2, 1.85)
	k.call("lathe_at", "sr.gilt", Vector2(-45.0, -14.0),
		[Vector2(2.4, 0.0), Vector2(2.2, 0.42), Vector2(1.6, 0.90), Vector2(0.72, 1.32), Vector2(0.14, 1.82)], 16, py + 6.20)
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
	# Framed carved cedar doorway leading north from Steward's Pavilion into the Reed-Screen Lantern Gallery!
	Parts.door_frame(k, Vector3(-45.0, py, -20.0), 2.6, 3.15, true)
	# Hero Prop: Ornate TRUE 3-PAN Triple-Gold Balance Scales, Gilded Coffers, Tribute Celadon Amphorae, Rolled Carpets & Dressed Clerk's Lectern!
	var scales := Parts.triple_gold_scales(k, z, Vector3(-45.0, py, -14.8), lmask)
	Parts.woven_chest(k, Vector3(-49.2, py, -16.8), 0.0, true)
	Parts.woven_chest(k, Vector3(-40.8, py, -16.8), 0.0, true)
	Parts.mat_roll_stack(k, Vector3(-50.4, py, -10.2), 0.0)
	Parts.barrel_cask(k, Vector3(-51.8, py, -12.6), 0.32, 0.72)
	# Twin chased brass tripod Palace incense braziers flanking the scales counter!
	for ix_s: float in [-47.8, -42.2]:
		Parts.brazier_tripod(k, Vector3(ix_s, py, -11.8), true)
	# Glazed celadon tribute amphorae on carved crimson plinths flanking the West banners!
	for az_p: float in [-17.4, -10.6]:
		k.call("bx", "sr.cedar.carv", Vector3(-52.2, py + 0.23, az_p), Vector3(0.70, 0.50, 0.70), true)
		k.call("lathe_at", "sr.celadon", Vector2(-52.2, az_p),
			[Vector2(0.16, 0.0), Vector2(0.28, 0.30), Vector2(0.22, 0.62), Vector2(0.12, 0.74), Vector2(0.16, 0.82)], 14, py + 0.48)
		k.k.call("sol_cyl", Vector3(-52.2, py + 0.85, az_p), 0.28, 0.85)
	# Pleasure-Dome Clerk's slender four-legged lacquer writing lectern with cross-stretchers, inkstone, brush cup & scroll!
	k.call("bx", "sr.cedar.pitch", Vector3(-39.6, py + 0.05, -12.6), Vector3(0.78, 0.14, 0.62), true)
	for lx_c: float in [-0.30, 0.30]:
		for lz_c: float in [-0.22, 0.22]:
			k.call("cyl", "sr.cedar", Vector3(-39.6 + lx_c, py + 0.56, -12.6 + lz_c), 0.04, 0.96, 8, false)
	k.call("bx",  "sr.cedar.carv", Vector3(-39.6, py + 0.36, -12.6), Vector3(0.62, 0.05, 0.46), false)
	k.call("bx",  "sr.lacq.crim",  Vector3(-39.6, py + 1.06, -12.6), Vector3(0.84, 0.10, 0.66), true)
	k.call("bx",  "sr.gilt",       Vector3(-39.6, py + 1.00, -12.6), Vector3(0.86, 0.04, 0.68), false)
	k.call("bx",  "sr.parch",      Vector3(-39.65, py + 1.13, -12.62), Vector3(0.56, 0.03, 0.42), false)
	k.call("bx",  "sr.stone.wet",  Vector3(-39.28, py + 1.14, -12.74), Vector3(0.14, 0.04, 0.10), false)
	k.call("cyl", "sr.celadon",    Vector3(-39.28, py + 1.18, -12.46), 0.045, 0.14, 8, false)
	k.call("rod", "sr.parch",      Vector3(-39.90, py + 1.16, -12.44), Vector3(-39.44, py + 1.16, -12.44), 0.032, 0.032, 8, true)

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
	# North wall facing Azure Hermit Cove (z = -28.0) with framed 2.8 m portal guarded by the Sliding Reed Channel Blind!
	k.call("wall", "sr.cedar", Vector3(-36.0, py, -28.0), Vector3(-26.0, py, -28.0), 4.0, 0.34, [
		{"u": 5.0, "w": 2.8, "y": 0.0, "h": 3.1},
	])
	Parts.door_frame(k, Vector3(-31.0, py, -28.0), 2.8, 3.10, true)
	# Solid corner cedar pier capping the wall junction at (-26.0, -28.0) (prevents LookAudit open wall end-cap!)
	k.call("bx", "sr.cedar", Vector3(-26.0, py + 2.05, -28.0), Vector3(0.46, 4.10, 0.46), true)
	# Open-Truss Pitched Reed-Thatch Roof over Fishermonks' Tea Hut (replaces flat box roof in Shot 08!)
	k.call("pitched_open_roof", "sr.reed.thatch", "sr.cedar.carv", Vector3(-31.0, py + 4.02, -18.0), 10.4, 20.6, 1.78, false, 4)
	# Woven indigo floor runner, framed 4-legged cedar tea table with celadon tea-service & indigo benches (warm inviting interior in Shot 08!)
	k.call("bx", "sr.reed.indmat", Vector3(-30.5, py + 0.016, -18.0), Vector3(4.2, 0.016, 6.2), false)
	for tlx: float in [-0.46, 0.46]:
		for tlz: float in [-1.72, 1.72]:
			k.call("bx", "sr.cedar.carv", Vector3(-30.5 + tlx, py + 0.22, -18.0 + tlz), Vector3(0.10, 0.44, 0.10), false)
	k.call("bx", "sr.cedar", Vector3(-30.5, py + 0.45, -18.0), Vector3(1.12, 0.08, 3.82), false)
	k.k.call("sol_box", -31.06, py, -19.92, -29.94, py + 0.50, -16.08)
	for cz_t: float in [-19.0, -18.0, -17.0]:
		k.call("lathe_at", "sr.celadon", Vector2(-30.5, cz_t), [Vector2(0.05, 0.0), Vector2(0.10, 0.09), Vector2(0.09, 0.15)], 10, py + 0.49)
	for tz: float in [-16.5, -19.5]:
		k.call("bx", "sr.cedar.carv", Vector3(-28.9, py + 0.21, tz), Vector3(0.76, 0.46, 0.92), true)
		k.call("bx", "sr.curt.ind",   Vector3(-28.9, py + 0.47, tz), Vector3(0.72, 0.08, 0.86), false)
	Parts.hanging_wax_lantern(k, z, Vector3(-31.0, py + 3.05, -12.6), false, lmask, 0.78)
	Parts.hanging_wax_lantern(k, z, Vector3(-31.0, py + 3.05, -23.4), false, lmask, 0.78)
	# Cross-Zone Link #3: Articulated Sliding Woven-Reed Channel Blind + Wall-Bracketed Hooded Indigo Beacon Lamp!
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
	# Carved wall bracket anchoring the indigo Channel Blind beacon lamp solidly to the north wall!
	k.call("rod", "sr.cedar.carv", Vector3(-29.2, py + 3.05, -27.85), Vector3(-29.2, py + 3.00, -27.15), 0.045, 0.038, 6, true)
	var buoy_lamp := Parts.hanging_wax_lantern(k, z, Vector3(-29.2, py + 2.65, -27.2), true, lmask, 0.24)
	z.set_meta("channel_blind", {"node": blind_rig, "lamp": buoy_lamp, "closed_x": -31.0, "open_x": -28.4})

	# ---- 5. Zone III Lighting (3 lamps — strictly within 24-lamp total budget; rich golden Pavilion bounce eliminates dark ceiling!)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, py + 3.35, -14.0), false, lmask, 0.56)
	Parts.hanging_wax_lantern(k, z, Vector3(-31.0, py + 3.12, -18.0), true,  lmask, 0.72)
	var l1: OmniLight3D = z.call("lamp", Vector3(-45.0, py + 2.95, -14.0), Color(1.0, 0.78, 0.44), 5.8, 24.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-31.0, py + 3.00, -18.0), Color(0.76, 0.78, 0.92), 3.4, 20.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3(-27.8, py + 3.20,   0.0), Color(0.95, 0.80, 0.48), 2.6, 20.0, false)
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
