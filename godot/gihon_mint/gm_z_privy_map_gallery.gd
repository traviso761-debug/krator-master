extends RefCounted
## ZONE VI: privy_map_gallery — Heir's Privy Council & Dual-Desk Study (+2.4 m), Grand Relief Map
## of Lake Qiblai & Strongwall, Sweeping Imperial Marble Stair (+2.4 -> +7.6 m), Upper Map Gallery,
## Imperial Sky-Bridge Antechamber, Arched Turquoise Sovereign Sky-Bridge (+7.6 m spanning Parade Court!)
## & Louvered Heir's Mint Overlook peering straight down onto the roaring Qud Screw-Press!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Elevated +2.40 m Privy Floor & Solid Foundation Poche (x in [+18, +44], z in [-34, -14])
	k.call("bx", "gm.marble",   Vector3(31.0,  2.15, -24.0), Vector3(26.0, 0.50, 20.0), true)
	k.call("bx", "gm.marble.w", Vector3(31.0,  0.94, -24.0), Vector3(26.0, 1.88, 20.0), true)
	k.call("bx", "gm.poche",    Vector3(31.0, -3.72, -24.0), Vector3(26.0, 7.38, 20.0), false)

	# ---- 2. Privy Council Study & Palace Grand Stair Perimeter Walls (single-owner boundaries!)
	# West wall facing Parade Court (x = +18.0, z: -34 -> -14, y: 2.4..11.8, h = 9.4!)
	k.call("wall", "gm.marble.w", Vector3(18.0, 2.4, -34.0), Vector3(18.0, 2.4, -14.0), 9.40, 0.72, [])
	k.call("bx", "gm.marble.w", Vector3(17.95, 1.18, -24.0), Vector3(0.84, 2.36, 20.2), true) # terrace base!
	# Dressed marble plinth baseboard wrapping cleanly to corner (z=-14.0!), pilasters, recessed window reveals & cornice!
	k.call("bx", "gm.marble.d", Vector3(17.50, 2.75, -24.0), Vector3(0.24, 0.70, 20.4), false)
	k.call("bx", "gm.kashi",    Vector3(17.52, 7.45, -24.0), Vector3(0.22, 0.44, 20.4), false)
	k.call("bx", "gm.muqarnas", Vector3(17.46, 11.75,-24.0), Vector3(0.36, 0.48, 20.4), false)
	for pil_z: float in [-33.0, -27.0, -21.0, -14.5]:
		k.call("bx", "gm.marble",   Vector3(17.46, 7.10, pil_z), Vector3(0.24, 9.20, 0.56), false)
		k.call("bx", "gm.gold.m",   Vector3(17.42, 11.45, pil_z), Vector3(0.30, 0.24, 0.66), false)
	for wz: float in [-30.0, -24.0, -18.0]:
		for wy_w: float in [5.20, 9.60]:
			var wh_w := 2.8 if wy_w < 7.0 else 2.6
			Parts.prismatic_window(k, Vector3(17.56, wy_w, wz), "x", 2.4, wh_w, "gm.glass.prism")
	# North perimeter wall (z = -34.0, x: +18 -> +44, h = 9.4)
	k.call("wall", "gm.slate", Vector3(18.0, 2.4, -34.0), Vector3(44.0, 2.4, -34.0), 9.40, 0.76, [])
	# East perimeter wall (x = +44.0, z: -34 -> -14, h = 9.4) with upper rampart door at z=-24, y=+7.6!
	k.call("wall", "gm.marble.w", Vector3(44.0, 2.4, -34.0), Vector3(44.0, 2.4, -14.0), 9.40, 0.76, [
		{"u": 10.0, "w": 2.00, "y": 5.18, "h": 2.82, "orders": 1, "head": "point"}, # y=7.6 -> east_rampart_walk!
	])
	# Dividing wall between Palace Grand Stair & Privy/Upper Galleries (x = +24.0, z: -34 -> -14, h = 9.4!)
	k.call("wall", "gm.marble", Vector3(24.0, 2.4, -34.0), Vector3(24.0, 2.4, -14.0), 9.40, 0.64, [
		{"u": 10.0, "w": 2.20, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"}, # y=2.4 -> privy_council_study
		{"u": 10.0, "w": 2.20, "y":  5.18, "h": 3.02, "orders": 1, "head": "point"}, # y=7.6 -> upper_map_gallery!
	])
	# Upper Floor Slab (+7.09 -> +7.61, calm cream stucco soffit!) fully sealing Privy Study from Upper Map Gallery!
	k.call("bx", "gm.stucco", Vector3(34.0,  7.35, -24.0), Vector3(20.9, 0.52, 20.9), true)
	# Roof Slab covering Upper Map Gallery & Palace Grand Stair (y = 11.79..12.31)
	k.call("bx", "gm.marble", Vector3(31.0, 12.05, -24.0), Vector3(27.0, 0.52, 21.0), true)
	Parts.badgir_tower(k, Vector3(41.2, 12.30, -24.0), 3.4) # cleanly clear of Turquoise Dome silhouette!

	# ---- 3. SWEEPING MARBLE PALACE GRAND STAIR (x in [+18, +24], z in [-34, -14], +2.4 -> +7.6 m!)
	# Wide 2-flight switchback with carved marble mid-landing (riser 15.29 cm, tread 30 cm!)
	# Flight 1 (+2.40 -> +5.00 along East lane x=22.4 from z=-16.5 north to z=-29.5, 17 risers!)
	k.call("stair_flight", "gm.marble", Vector3(22.4, 2.40, -16.5), Vector3(22.4, 5.00, -29.5), 2.10, 17)
	# Mid-Landing at y = +5.00 (x in [18.4, 23.6], z in [-33.6, -29.5]) supported solidly on marble piers!
	k.call("bx", "gm.marble",   Vector3(21.0, 4.76, -31.55), Vector3(5.2, 0.48, 4.10), true)
	k.call("bx", "gm.marble.w", Vector3(21.0, 3.45, -32.20), Vector3(4.6, 2.15, 2.40), true)
	# Flight 2 (+5.00 -> +7.60 along West lane x=19.6 from z=-29.5 south to z=-18.5, 17 risers!)
	k.call("stair_flight", "gm.marble", Vector3(19.6, 5.00, -29.5), Vector3(19.6, 7.60, -18.5), 2.10, 17)
	# Upper Landing (+7.60) connecting East into upper_map_gallery (x=24, z=-24) & South into palace_sky_vestibule (z=-14)!
	k.call("bx", "gm.marble", Vector3(21.0, 7.36, -16.2), Vector3(5.6, 0.48, 4.60), true)  # south deck z:[-18.5..-13.9]!
	k.call("bx", "gm.marble", Vector3(22.4, 7.36, -21.8), Vector3(2.8, 0.48, 6.80), true)  # east branch to z=-24 door!
	k.call("bx", "gm.brass",  Vector3(21.0, 8.15, -21.6), Vector3(0.10, 1.05, 5.40), true) # brass gallery handrail!

	# ---- 4. IMPERIAL SKY-BRIDGE ANTECHAMBER (`palace_sky_vestibule`, x:[18,24], z:[-14,-4], y:+7.6..+11.4!)
	# Sits directly above ceremonial_screen_loggia (+2.4..+7.1 -> 0.50 m slab at 7.1..7.6 already laid by Zone V!)
	k.call("wall", "gm.marble.w", Vector3(18.0, 7.6, -14.0), Vector3(24.0, 7.6, -14.0), 3.80, 0.64, [
		{"u": 3.0, "w": 2.60, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"}, # north <- palace_grand_stair!
	])
	k.call("wall", "gm.marble.w", Vector3(18.0, 7.6,  -4.0), Vector3(24.0, 7.6,  -4.0), 3.80, 0.64, []) # south closure!
	k.call("wall", "gm.marble.w", Vector3(18.0, 7.6, -14.0), Vector3(18.0, 7.6,  -4.0), 3.80, 0.68, [
		{"u": 7.0, "w": 2.60, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"}, # west -> sovereign_sky_bridge!
	])
	k.call("bx", "gm.marble", Vector3(21.0, 11.65, -9.0), Vector3(6.6, 0.50, 10.6), true) # roof!

	# ---- 5. MONUMENTAL 3-ARCH SOVEREIGN SKY-BRIDGE (x in [-18, +18], z in [-10, -4], y = +7.6..+11.4) & MINT OVERLOOK!
	# Continuous deck, continuous seamless crimson underside soffit & turquoise coping (ZERO broken soffit seam!)
	k.call("bx", "gm.marble",    Vector3(0.0,  7.35, -7.0), Vector3(36.2, 0.50, 6.20), true)  # bridge deck!
	k.call("bx", "gm.crimson.w", Vector3(0.0,  6.96, -7.0), Vector3(36.0, 0.30, 6.28), false) # ONE seamless continuous soffit!
	k.call("bx", "gm.kashi",     Vector3(0.0,  7.45, -3.86), Vector3(35.8, 0.42, 0.16), false)
	k.call("bx", "gm.kashi",     Vector3(0.0,  7.45,-10.14), Vector3(35.8, 0.42, 0.16), false)
	k.call("bx", "gm.marble",    Vector3(0.0, 11.65, -7.0), Vector3(36.2, 0.50, 6.40), true)  # bridge roof!
	k.call("bx", "gm.kashi",     Vector3(0.0, 12.02, -7.0), Vector3(36.4, 0.28, 6.60), false) # turquoise coping!
	# Four Grounded Arch Piers: Flanking Court Piers (x=±17.4) + Slender Intermediate Arcade Piers (x=±8.5, 15.9 m wide central convoy arch!)
	for px: float in [-17.4, -8.5, 8.5, 17.4]:
		for pz: float in [-9.65, -4.35]:
			k.call("bx", "gm.slate.d", Vector3(px, 0.45, pz), Vector3(1.26, 0.90, 1.26), true) # grounded stone pier plinth!
			k.call("bx", "gm.marble",  Vector3(px, 3.70, pz), Vector3(1.00, 5.60, 1.00), true) # marble pier shaft cleanly inside capital!
			k.call("bx", "gm.kashi",   Vector3(px, 6.62, pz), Vector3(1.22, 0.42, 1.22), false) # turquoise capital!
		# Stepped masonry arch springers & haunches bridging solidly into the continuous underside soffit!
		k.call("bx", "gm.marble.w", Vector3(px, 6.40, -7.0), Vector3(1.45, 0.80, 6.22), false)
		if absf(px) < 12.0:
			# Stepped curved haunch brackets springing into both the central convoy arch & outer side arches!
			for s_h: float in [-1.0, 1.0]:
				k.call("bx", "gm.crimson.w", Vector3(px + s_h * 1.45, 6.48, -7.0), Vector3(1.80, 0.66, 5.90), false)
				k.call("bx", "gm.kashi",     Vector3(px + s_h * 2.55, 6.70, -7.0), Vector3(1.30, 0.24, 5.94), false)
	for corb_x: float in [-15.8, -8.5, 8.5, 15.8]:
		k.call("bx", "gm.kashi",     Vector3(corb_x, 9.55,-10.30), Vector3(0.76, 3.55, 0.18), false)
		k.call("bx", "gm.kashi",     Vector3(corb_x, 9.55, -3.70), Vector3(0.76, 3.55, 0.18), false)
	Parts.solar_fifth_seal(k, Vector3(0.0, 9.55, -10.32), "z", 0.92, -1.0)
	Parts.solar_fifth_seal(k, Vector3(0.0, 9.55,  -3.68), "z", 0.92,  1.0)
	# North & South Sky-Bridge gallery walls with BOTH interior AND exterior glazed prismatic arcade bays!
	k.call("wall", "gm.trav", Vector3(-18.0, 7.6, -10.0), Vector3(18.0, 7.6, -10.0), 3.80, 0.48, [])
	k.call("wall", "gm.trav", Vector3(-18.0, 7.6,  -4.0), Vector3(18.0, 7.6,  -4.0), 3.80, 0.48, [])
	for wx: float in [-12.2, -4.2, 4.2, 12.2]:
		Parts.prismatic_window(k, Vector3(wx, 9.55, -9.68), "z", 4.4, 2.2, "gm.glass.prism")
		Parts.prismatic_window(k, Vector3(wx, 9.55, -4.32), "z", 4.4, 2.2, "gm.glass.prism")
		Parts.prismatic_window(k, Vector3(wx, 9.55,-10.30), "z", 4.4, 2.2, "gm.glass.prism")
		Parts.prismatic_window(k, Vector3(wx, 9.55, -3.70), "z", 4.4, 2.2, "gm.glass.prism")
	# Royal carpet runner along Sky-Bridge deck
	k.call("bx", "gm.rug", Vector3(0.0, 7.616, -7.0), Vector3(35.4, 0.024, 2.40), false)

	# LOUVERED HEIR'S MINT OVERLOOK (`mint_overlook_loggia`, x in [-24, -18], z in [-10, -4], y = +7.6..+11.4!)
	k.call("bx", "gm.marble", Vector3(-21.0,  7.35, -7.0), Vector3(6.4, 0.50, 6.2), true)
	k.call("bx", "gm.marble", Vector3(-21.0, 11.65, -7.0), Vector3(6.8, 0.50, 6.6), true)
	# Extend walls 0.35 m past x=-18.0 so the Sky-Bridge / Overlook seam is 100% airtight (zero vertical sky slit!)
	k.call("wall", "gm.trav", Vector3(-24.0, 7.6, -10.0), Vector3(-17.65, 7.6, -10.0), 3.80, 0.54, [])
	k.call("wall", "gm.trav", Vector3(-24.0, 7.6,  -4.0), Vector3(-17.65, 7.6,  -4.0), 3.80, 0.54, [])
	# Carved cedar royal box dado & turquoise frieze inside Overlook + portal pilasters!
	for pz: float in [-9.55, -4.45]:
		k.call("bx", "gm.cedar", Vector3(-18.0, 9.50, pz), Vector3(0.68, 3.76, 0.38), false)
		k.call("bx", "gm.cedar", Vector3(-21.0, 8.20, pz), Vector3(5.60, 1.20, 0.16), false)
		k.call("bx", "gm.kashi", Vector3(-21.0, 10.65, pz), Vector3(5.60, 0.42, 0.14), false)
	k.call("bx", "gm.kashi",  Vector3(-23.58, 10.65, -7.0), Vector3(0.16, 0.56, 5.40), false)
	# Upper closing wall above Mint Overlook west edge (y=9.82..11.4, cleanly above raised Mint opening!)
	k.call("bx", "gm.trav",   Vector3(-24.0, 10.65, -7.0), Vector3(0.72, 1.66, 6.4), true)
	# Low carved cedar & burnished brass royal viewing parapet (y=7.6..8.34 -> commanding unobstructed 30° view down!)
	k.call("bx", "gm.cedar",  Vector3(-23.38, 7.96, -7.0), Vector3(0.36, 0.72, 4.40), true)
	k.call("bx", "gm.gold.m", Vector3(-23.38, 8.36, -7.0), Vector3(0.46, 0.08, 4.52), false)
	k.call("bx", "gm.rug",    Vector3(-21.0,  7.616,-7.0), Vector3(4.2, 0.024, 3.60), false)
	Parts.hanging_lantern(k, Vector3(-21.0, 10.45, -7.0), 11.40, "gm.glow.lamp")

	# ---- 6. HEIR'S DUAL-DESK STUDY & GRAND RELIEF MAP OF LAKE QIBLAI (`privy_council_study`, y = +2.4!)
	# Rich Persian carpet framing the central Relief Map + dark cedar coffer beams cleanly below cream stucco ceiling (ZERO clipping!)
	k.call("bx", "gm.rug", Vector3(31.5, 2.416, -24.0), Vector3(9.40, 0.024, 7.40), false)
	for cx: float in [27.5, 34.0, 40.5]:
		k.call("bx", "gm.beam", Vector3(cx, 6.94, -24.0), Vector3(0.32, 0.24, 19.2), false)
	for cz: float in [-30.0, -24.0, -18.0]:
		k.call("bx", "gm.beam", Vector3(34.0, 6.94, cz), Vector3(19.2, 0.24, 0.32), false)
	# Recessed Open-Shelved Carved Cedar Scroll Bookcases with Individual Bound Codices & Brass Dividers (ZERO flat stripe blocks!)
	for sx: float in [28.0, 34.0, 40.0]:
		k.call("bx", "gm.cedar", Vector3(sx, 4.40, -33.54), Vector3(3.60, 4.00, 0.16), true) # back panel
		for s_st: float in [-1.72, 0.0, 1.72]:
			k.call("bx", "gm.cedar", Vector3(sx + s_st, 4.40, -33.24), Vector3(0.16, 4.00, 0.56), true) # solid upright stiles!
		k.call("bx", "gm.kashi", Vector3(sx, 6.56, -33.24), Vector3(3.80, 0.34, 0.62), false)
		for row_i in 4:
			var sy_b := 3.12 + float(row_i) * 0.78
			k.call("bx", "gm.cedar", Vector3(sx, sy_b - 0.14, -33.24), Vector3(3.48, 0.08, 0.54), true) # solid wooden shelf!
			for bi_s in 6:
				var bx_s := sx - 1.35 + float(bi_s) * 0.54
				var b_mat := "gm.lacquer.r" if ((bi_s + row_i) % 3 == 0) else ("gm.silk.teal" if ((bi_s + row_i) % 3 == 1) else "gm.parch")
				k.call("bx", b_mat, Vector3(bx_s, sy_b + 0.08, -33.20), Vector3(0.36, 0.32, 0.30), false)
	for ez: float in [-28.0, -24.0, -20.0]:
		k.call("bx", "gm.cedar", Vector3(43.54, 4.40, ez), Vector3(0.16, 3.80, 2.80), true)
		for e_st: float in [-1.32, 0.0, 1.32]:
			k.call("bx", "gm.cedar", Vector3(43.24, 4.40, ez + e_st), Vector3(0.56, 3.80, 0.16), true)
		k.call("bx", "gm.kashi", Vector3(43.24, 6.46, ez), Vector3(0.62, 0.34, 2.96), false)
		for row_i in 3:
			var ey_b := 3.35 + float(row_i) * 0.92
			k.call("bx", "gm.cedar", Vector3(43.24, ey_b - 0.14, ez), Vector3(0.54, 0.08, 2.68), true)
			for bi_e in 4:
				var bz_e := ez - 0.96 + float(bi_e) * 0.64
				var b_mat := "gm.lacquer.r" if ((bi_e + row_i) % 2 == 0) else "gm.parch"
				k.call("bx", b_mat, Vector3(43.20, ey_b + 0.10, bz_e), Vector3(0.30, 0.36, 0.42), false)
	# Central 3D Sculpted Topographic Relief Map Table of Lake Qiblai, Gihon, Strongwall & Lightwall (tapered lathe peaks — ZERO blocky boxes!)
	k.call("bx", "gm.cedar",      Vector3(31.5, 2.86, -24.0), Vector3(4.80, 0.92, 3.40), true)
	k.call("bx", "gm.marble.d",   Vector3(31.5, 3.36, -24.0), Vector3(5.08, 0.12, 3.68), true)
	k.call("bx", "gm.gold.m",     Vector3(31.5, 3.44, -25.78), Vector3(4.92, 0.08, 0.08), false) # brass coordinate rails!
	k.call("bx", "gm.gold.m",     Vector3(31.5, 3.44, -22.22), Vector3(4.92, 0.08, 0.08), false)
	k.call("bx", "gm.water.lake", Vector3(31.5, 3.44, -24.85), Vector3(4.35, 0.04, 1.38), false) # Deep Sapphire Lake Qiblai!
	k.call("bx", "gm.hill",       Vector3(31.5, 3.45, -23.35), Vector3(4.35, 0.06, 1.56), false) # Lush green river valley!
	k.call("bx", "gm.water.pool", Vector3(31.5, 3.49, -23.85), Vector3(0.24, 0.04, 1.15), false) # River feeding Lake Qiblai!
	# Sculpted multi-peak tapered Strongwall (west) & Lightwall (east) mountain ranges with snowy peaks!
	var map_pks := [
		[Vector2(29.85, -22.92), 0.56, 0.34, "gm.crag"],
		[Vector2(30.35, -22.74), 0.68, 0.48, "gm.slate.p"],
		[Vector2(30.72, -22.96), 0.44, 0.28, "gm.trav"],
		[Vector2(32.28, -22.95), 0.46, 0.30, "gm.trav"],
		[Vector2(32.75, -22.76), 0.66, 0.46, "gm.slate.p"],
		[Vector2(33.22, -22.94), 0.52, 0.34, "gm.crag"],
	]
	for mpi in map_pks.size():
		var mp: Array = map_pks[mpi]
		var mc: Vector2 = mp[0]; var mr: float = mp[1]; var mh: float = mp[2]; var mk: String = mp[3]
		var py0 := 3.49 + float(mpi) * 0.002
		var m_prof: Array[Vector2] = [Vector2(mr, 0.0), Vector2(mr * 0.62, mh * 0.42), Vector2(mr * 0.28, mh * 0.78), Vector2(0.02, mh)]
		k.call("lathe_at", mk, mc, m_prof, 7, py0)
		if mh > 0.40:
			var sn_p: Array[Vector2] = [Vector2(mr * 0.24, mh * 0.76), Vector2(0.015, mh + 0.03)]
			k.call("lathe_at", "gm.alabaster", mc, sn_p, 7, py0)
	# Miniature Gihon Forbidden City Citadel + Turquoise Bannai Dome + Territory Pins!
	k.call("bx", "gm.crimson.w",  Vector3(31.5, 3.54, -23.58), Vector3(0.46, 0.10, 0.42), false)
	k.call("bx", "gm.gold",       Vector3(31.5, 3.60, -23.58), Vector3(0.30, 0.12, 0.28), false)
	k.call("cyl","gm.bannai",     Vector3(31.5, 3.71, -23.58), 0.12, 0.14, 10, false)            # Miniature Heir Dome!
	k.call("cyl","gm.gold.m",     Vector3(31.5, 3.82, -23.58), 0.025, 0.12, 8, false)            # Spire!
	k.call("cyl","gm.crimson.w",  Vector3(30.35, 4.04, -22.74), 0.06, 0.14, 8, false)            # Strongwall gold pin!
	k.call("cyl","gm.glow.opal",  Vector3(32.75, 4.02, -22.76), 0.06, 0.14, 8, false)            # Lightwall opals pin!
	# HEIR'S DUAL DESKS (Silent Storytelling: Poetry & Tea Desk vs Debasement & Musketeer Payroll Desk!)
	# Desk 1 (North): Palace Poetry, Music Box & White Lily Celadon Teacups (38.5, 2.4, -28.0)
	Parts.open_desk(k, Vector3(38.5, 2.40, -28.0), 1.60, 2.40, "gm.wood.carv", "gm.pietra")
	k.call("cyl", "gm.celadon", Vector3(38.4, 3.42, -28.5), 0.14, 0.22, 10, false) # White Lily teapot!
	k.call("bx",  "gm.lacquer.r",Vector3(38.5, 3.40, -27.4), Vector3(0.38, 0.20, 0.30), false) # music box!
	# Desk 2 (South): Qud Purity Charts, Brass Balance & Musketeer Payrolls (38.5, 2.4, -20.0)
	Parts.open_desk(k, Vector3(38.5, 2.40, -20.0), 1.60, 2.40, "gm.lacquer.b", "gm.obsidian")
	k.call("cyl", "gm.brass",   Vector3(38.4, 3.48, -20.4), 0.12, 0.36, 10, false) # pocket qud scale!
	k.call("cyl", "gm.gold",    Vector3(38.6, 3.34, -19.6), 0.10, 0.04, 10, false) # single 4.00 g gold qud!
	# Two carved study chairs facing East desks (matches study_1 & study_2 seats!)
	for sz: float in [-28.0, -20.0]:
		k.call("cyl", "gm.cedar",     Vector3(37.05, 2.64, sz), 0.28, 0.48, 10, true)
		k.call("cyl", "gm.silk.saff", Vector3(37.05, 2.90, sz), 0.26, 0.06, 10, false)

	# Upper Map Gallery (`upper_map_gallery`, y = +7.6): Wall-mounted relief map frames & ledger chests!
	for mx: float in [29.0, 35.0, 40.5]:
		k.call("bx", "gm.cedar",  Vector3(mx, 9.65, -33.54), Vector3(3.60, 2.40, 0.16), false)
		k.call("bx", "gm.parch",  Vector3(mx, 9.65, -33.44), Vector3(3.20, 2.00, 0.06), false)
		k.call("bx", "gm.gold.m", Vector3(mx, 9.65, -33.40), Vector3(1.60, 0.08, 0.04), false)
	Parts.open_desk(k, Vector3(34.0, 7.60, -24.0), 4.2, 1.5, "gm.cedar", "gm.marble")
	Parts.hanging_lantern(k, Vector3(31.5, 5.85, -24.0), 7.10, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(38.5, 5.85, -24.0), 7.10, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(34.0, 10.30, -24.0), 11.80, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(  0.0, 10.20,  -7.0), 11.40, "gm.glow.lamp")

	# ---- 7. Warm Golden Study, Map Gallery & Sky-Bridge Lighting (9 total — shadowed key cleanly OFF lantern cap!)
	z.call("lamp", Vector3(31.5,  5.25, -24.0), Color(1.00, 0.84, 0.52), 3.2, 16.0, false) # Relief Map Fill (no lantern-cap shadow ring!)
	z.call("lamp", Vector3(34.8,  5.10, -21.8), Color(1.00, 0.82, 0.48), 2.8, 15.0, true)  # Off-axis Shadowed Study Key!
	z.call("lamp", Vector3(38.5,  5.20, -28.0), Color(1.00, 0.78, 0.44), 2.6, 13.0, false) # Poetry Desk Warm Lamp
	z.call("lamp", Vector3(21.0,  6.40, -24.0), Color(1.00, 0.82, 0.52), 2.8, 14.0, false) # Palace Grand Stair!
	z.call("lamp", Vector3(34.0, 10.20, -24.0), Color(1.00, 0.84, 0.54), 3.6, 17.0, true)  # Upper Map Gallery!
	z.call("lamp", Vector3(21.0, 10.00,  -9.0), Color(1.00, 0.82, 0.52), 2.4, 13.0, false) # Sky-Bridge Antechamber
	z.call("lamp", Vector3(  8.0, 10.00,  -7.0), Color(0.96, 0.90, 0.74), 2.6, 15.0, false) # Sky-Bridge East
	z.call("lamp", Vector3( -8.0, 10.00,  -7.0), Color(0.96, 0.90, 0.74), 2.6, 15.0, false) # Sky-Bridge West
	z.call("lamp", Vector3(-21.0, 10.00,  -7.0), Color(1.00, 0.72, 0.36), 2.8, 13.0, true)  # Heir's Mint Overlook!

	# ---- 8. Interactive Prompts
	z.call("u", "sultanate_relief_map", Vector3(31.5, 3.8, -22.2), "Examine Grand Relief Map of Lake Qiblai & Strongwall", func() -> void:
		host.call("note", "sultanate_relief_map")
	)
	z.call("u", "heir_dual_desk", Vector3(37.2, 3.7, -20.0), "Compare the Heir's Dual Desks (Poetry vs Qud Debasement)", func() -> void:
		host.call("note", "heir_dual_desk")
	)
	z.call("u", "sky_bridge_overlook", Vector3(-22.2, 8.9, -7.0), "Peer Through Gilded Louvers Down Onto the Royal Mint Press", func() -> void:
		host.call("note", "sky_bridge_overlook")
	)
