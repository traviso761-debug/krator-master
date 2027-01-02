extends RefCounted
## ZONE VIII: azure_hermit_cove — HIDDEN NORTH-WEST REED ISLE FOR GRĒṬ-ĀIL NIGHT-FISHERMONKS!
## Houses:
##   - Night-Fishermonks' Skiff Shed with moored dark-indigo Grēṭ-Āil fishing skiff & locker
##   - Sleeping-Wheel Doctrinal Debate Bench (4/4 seated!) & Azure Dream Lotus-Mortar Hearth
##   - West Reed-Screen Indigo Lantern Gallery linking back toward Pleasure-Dome Pavilion
## Tier 2-3 Mood: quiet indigo-and-amber refuge veiled by tall outer marsh reeds!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var py := SrPlan.PIER_Y       # +0.90 m

	# ---- 1. Night-Fishermonks' Skiff Shed (X in [-36, -22], Z in [-42, -28], y = +0.90 m!)
	# Walkable U-shaped dock wrapping around an open indoor skiff water-slip (x:[-33,-25], z:[-40,-35.5])!
	k.call("bx", "sr.timber", Vector3(-29.0, py - 0.14, -31.75), Vector3(14.0, 0.28, 7.50), true)   # South dock apron
	k.call("bx", "sr.timber", Vector3(-34.5, py - 0.14, -38.75), Vector3( 3.0, 0.28, 6.50), true)   # West dock finger
	k.call("bx", "sr.timber", Vector3(-23.5, py - 0.14, -38.75), Vector3( 3.0, 0.28, 6.50), true)   # East dock finger
	k.call("bx", "sr.timber", Vector3(-29.0, py - 0.14, -41.25), Vector3( 8.0, 0.28, 1.50), true)   # North slip rim
	# Guardrail curbing along open indoor water-slip edge so WalkAudit never leaks into water!
	k.call("bx", "sr.cedar", Vector3(-29.0, py + 0.45, -35.55), Vector3(8.0, 0.90, 0.20), true)
	k.call("bx", "sr.cedar", Vector3(-33.05, py + 0.45, -38.0), Vector3(0.20, 0.90, 5.0), true)
	k.call("bx", "sr.cedar", Vector3(-24.95, py + 0.45, -38.0), Vector3(0.20, 0.90, 5.0), true)
	# Moored dark indigo Grēṭ-Āil Night-Fishermonk Skiff floating inside the sheltered slip!
	Parts.azure_skiff(k, Vector3(-29.0, 0.0, -38.2), PI * 0.5)
	# Skiff Shed Walls (opening East to Berth D at z=-33, West to Debate Hearth at z=-34, South via Channel Blind!)
	k.call("wall", "sr.cedar", Vector3(-36.0, py, -42.0), Vector3(-22.0, py, -42.0), 4.2, 0.34, [
		{"u": 7.0, "w": 3.4, "y": 1.1, "h": 1.9},
	])
	k.call("wall", "sr.cedar", Vector3(-22.0, py - 0.08, -42.0), Vector3(-22.0, py - 0.08, -28.0), 4.28, 0.34, [
		{"u": 9.0, "w": 3.0, "y": 0.0, "h": 3.28},
	])
	Parts.door_frame(k, Vector3(-22.0, py, -33.0), 3.0, 3.20, false)
	k.call("bx", "sr.cedar", Vector3(-22.0, py + 2.15, -28.0), Vector3(0.46, 4.30, 0.46), true)
	k.call("wall", "sr.cedar", Vector3(-36.0, py - 0.08, -42.0), Vector3(-36.0, py - 0.08, -28.0), 4.62, 0.34, [
		{"u": 8.0, "w": 3.2, "y": 0.0, "h": 3.28},
	])
	Parts.door_frame(k, Vector3(-36.0, py, -34.0), 3.2, 3.14, false)
	k.call("bx", "sr.reed.thatch", Vector3(-29.0, py + 4.34, -35.0), Vector3(14.6, 0.28, 14.6), false)
	# Skiff Shed Locker & coiled fishing nets!
	Parts.woven_chest(k, Vector3(-26.8, py, -30.0), 0.0, false)
	Parts.reed_truss_bundle(k, Vector3(-33.8, py + 0.30, -30.2), 0.0, 2.2, 0.28)

	# ---- 2. Sleeping-Wheel Debate Circle & Azure Dream Lotus-Mortar Hearth (X in [-54, -36], Z in [-42, -28]!)
	k.call("bx", "sr.timber", Vector3(-45.0, py - 0.14, -35.0), Vector3(18.0, 0.28, 14.0), true)
	for px: float in [-53.2, -45.0, -36.8]:
		for pz: float in [-41.2, -28.8]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, pz), 0.20, 3.04, 8, false)
	# Enclosed cedar & indigo-curtained sanctuary walls starting at py - 0.12 (ZERO floor-wall light slit!)
	k.call("wall", "sr.cedar", Vector3(-54.0, py - 0.12, -42.0), Vector3(-54.0, py - 0.12, -28.0), 4.66, 0.36, [
		{"u": 7.0, "w": 2.6, "y": 1.32, "h": 1.6},
	])
	for dz_h: float in [-0.65, 0.0, 0.65]:
		k.call("cyl", "sr.cedar.carv", Vector3(-54.0, py + 2.00, -35.0 + dz_h), 0.04, 1.62, 6, false)
	k.call("bx", "sr.cedar.carv", Vector3(-54.0, py + 1.18, -35.0), Vector3(0.46, 0.09, 2.72), false)
	k.call("bx", "sr.cedar.carv", Vector3(-54.0, py + 2.82, -35.0), Vector3(0.46, 0.10, 2.72), false)
	k.call("wall", "sr.cedar", Vector3(-54.0, py - 0.12, -42.0), Vector3(-36.0, py - 0.12, -42.0), 4.66, 0.36, [
		{"u": 5.0, "w": 2.4, "y": 1.32, "h": 1.6},
		{"u": 13.0, "w": 2.4, "y": 1.32, "h": 1.6},
	])
	for wx_h: float in [-49.0, -41.0]:
		for dx_h: float in [-0.6, 0.0, 0.6]:
			k.call("cyl", "sr.cedar.carv", Vector3(wx_h + dx_h, py + 2.00, -42.0), 0.04, 1.62, 6, false)
		k.call("bx", "sr.cedar.carv", Vector3(wx_h, py + 1.18, -42.0), Vector3(2.52, 0.09, 0.46), false)
		k.call("bx", "sr.cedar.carv", Vector3(wx_h, py + 2.82, -42.0), Vector3(2.52, 0.10, 0.46), false)
	k.call("wall", "sr.cedar", Vector3(-54.0, py - 0.12, -28.0), Vector3(-36.0, py - 0.12, -28.0), 4.66, 0.36, [
		{"u": 9.0, "w": 3.2, "y": 0.0, "h": 3.32},
	])
	Parts.door_frame(k, Vector3(-45.0, py, -28.0), 3.2, 3.18, true)
	# Continuous dark carved-cedar floor baseboards, wall dado wainscot rails & vertical timber bay pilasters!
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, py + 0.09, -35.0), Vector3(0.18, 0.22, 13.6), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-45.0,  py + 0.09, -41.72), Vector3(17.4, 0.22, 0.18), false)
	k.call("bx", "sr.cedar.carv",  Vector3(-53.74, py + 1.12, -35.0), Vector3(0.12, 0.10, 13.5), false)
	k.call("bx", "sr.cedar.carv",  Vector3(-45.0,  py + 1.12, -41.74), Vector3(17.4, 0.10, 0.12), false)
	# Soaring Open-Truss Pitched Reed-Thatch Roof over Debate Sanctuary (removes flat ceiling & beam stub in Shot 16!)
	k.call("pitched_open_roof", "sr.reed.thatch", "sr.cedar.carv", Vector3(-45.0, py + 4.56, -35.0), 19.2, 14.4, 2.30, true, 3)
	# Vertical wall pilasters & curved knee-braces aligned cleanly to the 3 open trusses (-49.52, -45.00, -40.48)!
	for rx_h: float in [-49.52, -45.00, -40.48]:
		k.call("bx",  "sr.cedar.carv", Vector3(rx_h, py + 2.13, -41.74), Vector3(0.28, 4.26, 0.18), false)
		k.call("rod", "sr.cedar.carv", Vector3(rx_h, py + 3.36, -41.68), Vector3(rx_h, py + 4.22, -40.75), 0.068, 0.065, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(rx_h, py + 3.36, -28.32), Vector3(rx_h, py + 4.22, -29.25), 0.068, 0.065, 6, true)
	# Layered Indigo & Ochre Woven Sanctuary Carpet (staggered heights +1.8 cm & +3.2 cm -> ZERO coplanar!)
	k.call("bx", "sr.reed.indmat", Vector3(-44.6, py + 0.018, -34.5), Vector3(9.6, 0.018, 7.6), false)
	k.call("bx", "sr.band",        Vector3(-44.6, py + 0.032, -34.5), Vector3(7.6, 0.014, 5.8), false)
	k.call("bx", "sr.reed.indmat", Vector3(-44.6, py + 0.044, -34.5), Vector3(7.1, 0.012, 5.3), false)
	# Hero Prop: Azure Dream Lotus-Mortar & Dream-Cup Steeping Hearth at (-45.0, py, -37.2)!
	var hearth := Parts.lotus_mortar_hearth(k, z, Vector3(-45.0, py, -37.2), lmask)
	# Iconic Stopped "Sleeping-Wheel" Prayer Drum Stand positioned cleanly clear of archive cabinets at (-47.6, py, -39.6)!
	Parts.sleeping_wheel_stand(k, Vector3(-47.6, py, -39.6), 0.18)
	# Intimate Facing Sleeping-Wheel Doctrinal Debate Circle around a Framed 4-Legged Carved Scholar Scroll & Tea Table!
	# Tabletop, gilt trim border, recessed carved apron, lower slatted scroll shelf & 4 tapered legs with brass foot-caps!
	k.call("bx", "sr.lacq.ind",   Vector3(-44.6, py + 0.455, -34.2), Vector3(2.88, 0.055, 1.38), false)
	k.call("bx", "sr.gilt",       Vector3(-44.6, py + 0.415, -34.2), Vector3(2.80, 0.025, 1.30), false)
	k.call("bx", "sr.cedar.carv", Vector3(-44.6, py + 0.365, -34.2), Vector3(2.64, 0.085, 1.14), false)
	k.call("bx", "sr.cedar",      Vector3(-44.6, py + 0.145, -34.2), Vector3(2.44, 0.045, 0.94), false)
	for tlx: float in [-45.84, -43.36]:
		for tlz: float in [-34.74, -33.66]:
			k.call("bx", "sr.cedar.carv", Vector3(tlx, py + 0.21, tlz), Vector3(0.11, 0.41, 0.11), false)
			k.call("bx", "sr.gilt",       Vector3(tlx, py + 0.04, tlz), Vector3(0.13, 0.07, 0.13), false)
	k.k.call("sol_box", -46.04, py, -34.89, -43.16, py + 0.48, -33.51)
	k.call("bx", "sr.parch",      Vector3(-45.2, py + 0.50, -34.12), Vector3(0.88, 0.03, 0.56), false)
	k.call("bx", "sr.broc.crim",  Vector3(-44.0, py + 0.505, -34.10), Vector3(0.56, 0.04, 0.42), false)
	k.call("bx", "sr.parch",      Vector3(-44.0, py + 0.535, -34.10), Vector3(0.48, 0.025, 0.36), false)
	# Scholar's carved basalt inkstone, bamboo brush-cup with brushes, rolled scroll tubes & bronze tea-tray with celadon cups!
	k.call("bx",  "sr.stone.wet", Vector3(-45.75, py + 0.505, -34.08), Vector3(0.24, 0.045, 0.16), false)
	k.call("cyl", "sr.cedar",     Vector3(-45.75, py + 0.57, -33.82),  0.055, 0.16, 8, false)
	k.call("rod", "sr.reed.dry",  Vector3(-45.75, py + 0.58, -33.82), Vector3(-45.82, py + 0.78, -33.76), 0.012, 0.008, 5, true)
	k.call("rod", "sr.reed.dry",  Vector3(-45.75, py + 0.58, -33.82), Vector3(-45.68, py + 0.76, -33.86), 0.012, 0.008, 5, true)
	k.call("rod", "sr.parch",     Vector3(-43.65, py + 0.52, -33.80), Vector3(-43.35, py + 0.52, -34.18), 0.040, 0.040, 8, true)
	k.call("bx",  "sr.bronze",    Vector3(-44.60, py + 0.495, -34.56), Vector3(1.42, 0.025, 0.44), false)
	k.call("lathe_at", "sr.copper", Vector2(-44.60, -34.56), [Vector2(0.08, 0.0), Vector2(0.13, 0.08), Vector2(0.11, 0.17), Vector2(0.06, 0.22)], 10, py + 0.50)
	for cx_t: float in [-45.12, -44.12, -43.78]:
		k.call("lathe_at", "sr.celadon", Vector2(cx_t, -34.56), [Vector2(0.04, 0.0), Vector2(0.08, 0.08), Vector2(0.09, 0.13)], 10, py + 0.50)
	# Framed 6-Legged South Monastery Debate Bench with Carved Apron, Stretcher Rail, Brass Foot-Caps & Quilted Cushion!
	k.call("bx", "sr.cedar.carv", Vector3(-44.6, py + 0.425, -32.35), Vector3(4.20, 0.07, 0.62), false)
	k.call("bx", "sr.cedar",      Vector3(-44.6, py + 0.355, -32.35), Vector3(3.92, 0.08, 0.46), false)
	k.call("bx", "sr.cedar.carv", Vector3(-44.6, py + 0.135, -32.35), Vector3(3.86, 0.05, 0.10), false)
	for sbx: float in [-46.48, -44.60, -42.72]:
		for sbz: float in [-32.57, -32.13]:
			k.call("bx", "sr.cedar.carv", Vector3(sbx, py + 0.205, sbz), Vector3(0.095, 0.40, 0.095), false)
			k.call("bx", "sr.gilt",       Vector3(sbx, py + 0.035, sbz), Vector3(0.115, 0.06, 0.115), false)
	k.call("bx", "sr.band",       Vector3(-44.6, py + 0.468, -32.35), Vector3(4.02, 0.024, 0.54), false)
	k.call("bx", "sr.curt.ind",   Vector3(-44.6, py + 0.502, -32.35), Vector3(3.92, 0.055, 0.48), false)
	k.k.call("sol_box", -46.70, py, -32.66, -42.50, py + 0.52, -32.04)
	# Framed 4-Legged West & East Meditation Benches flanking the scroll table (debate_3 at x=-47.4, debate_4 at x=-41.8!)
	for bx_d: float in [-47.45, -41.75]:
		k.call("bx", "sr.cedar.carv", Vector3(bx_d, py + 0.425, -34.3), Vector3(0.64, 0.07, 2.20), false)
		k.call("bx", "sr.cedar",      Vector3(bx_d, py + 0.355, -34.3), Vector3(0.48, 0.08, 1.92), false)
		k.call("bx", "sr.cedar.carv", Vector3(bx_d, py + 0.135, -34.3), Vector3(0.10, 0.05, 1.86), false)
		for ldx: float in [-0.23, 0.23]:
			for ldz: float in [-0.92, 0.92]:
				k.call("bx", "sr.cedar.carv", Vector3(bx_d + ldx, py + 0.205, -34.3 + ldz), Vector3(0.095, 0.40, 0.095), false)
				k.call("bx", "sr.gilt",       Vector3(bx_d + ldx, py + 0.035, -34.3 + ldz), Vector3(0.115, 0.06, 0.115), false)
		k.call("bx", "sr.band",       Vector3(bx_d, py + 0.468, -34.3), Vector3(0.56, 0.024, 2.04), false)
		k.call("bx", "sr.curt.ind",   Vector3(bx_d, py + 0.502, -34.3), Vector3(0.50, 0.055, 1.94), false)
		k.k.call("sol_box", bx_d - 0.32, py, -35.40, bx_d + 0.32, py + 0.52, -33.20)
	# Perimeter Scholar & Monastery Storytelling Clutter along Right & Near Floor Margins (Shot 16 parity with Loom Hall & Nave!)
	Parts.brazier_tripod(k, Vector3(-40.1, py, -36.8), true, z, lmask)
	# Low 4-legged carved scholar's manuscript reading stand with open sutra scroll & brass oil lamp near North window!
	k.call("bx", "sr.cedar.carv", Vector3(-42.5, py + 0.56, -38.8), Vector3(0.92, 0.06, 0.58), false)
	for rlx: float in [-42.88, -42.12]:
		for rlz: float in [-39.02, -38.58]:
			k.call("bx", "sr.cedar.carv", Vector3(rlx, py + 0.28, rlz), Vector3(0.075, 0.54, 0.075), false)
	k.call("bx",  "sr.parch",       Vector3(-42.58, py + 0.61, -38.80), Vector3(0.52, 0.03, 0.36), false)
	k.call("cyl", "sr.bronze",      Vector3(-42.18, py + 0.64, -38.78), 0.07, 0.10, 8, false)
	k.call("cyl", "sr.glow.candle", Vector3(-42.18, py + 0.72, -38.78), 0.025, 0.07, 6, false)
	k.k.call("sol_box", -43.00, py, -39.12, -42.00, py + 0.72, -38.48)
	# Tufted woven reed & indigo meditation floor cushions + bamboo scroll-tube caddy brimming with scrolls!
	for cp_m: Vector3 in [Vector3(-39.6, py, -33.7), Vector3(-40.3, py, -32.0)]:
		k.call("cyl", "sr.reed.gold", cp_m + Vector3(0, 0.06, 0), 0.36, 0.10, 12, false)
		k.call("cyl", "sr.curt.ind",  cp_m + Vector3(0, 0.125, 0), 0.30, 0.05, 12, false)
		k.k.call("sol_cyl", cp_m + Vector3(0, 0.08, 0), 0.36, 0.16)
	k.call("cyl", "sr.cedar.carv", Vector3(-41.8, py + 0.34, -30.5), 0.22, 0.68, 10, true)
	k.call("cyl", "sr.bronze",     Vector3(-41.8, py + 0.62, -30.5), 0.24, 0.05, 10, false)
	for sri in 4:
		var sa := float(sri) * 1.55 + 0.3
		k.call("rod", "sr.parch", Vector3(-41.8 + cos(sa) * 0.06, py + 0.56, -30.5 + sin(sa) * 0.06),
			Vector3(-41.8 + cos(sa) * 0.16, py + 0.96 + float(sri % 2) * 0.08, -30.5 + sin(sa) * 0.16), 0.036, 0.036, 8, true)
	Parts.lotus_bouquet_basket(k, Vector3(-44.8, py, -30.2))
	# Tall Carved Cedar Scroll-Archive Shelves with varied bundles, celadon ink jars & bound sutra folios (ZERO identical white-dot grid!)
	for sh_i in 2:
		var sh_p := Vector3(-53.2, py, -38.8 if sh_i == 0 else -31.2)
		k.call("bx", "sr.cedar.carv", sh_p + Vector3(0.0, 1.14, 0.0), Vector3(0.56, 2.32, 2.40), true)
		for sy_i in 3:
			var sy_r: float = float([0.65, 1.25, 1.85][sy_i])
			k.call("bx", "sr.cedar", sh_p + Vector3(0.18, sy_r, 0.0), Vector3(0.32, 0.06, 2.20), false)
			k.call("bx", "sr.curt.ind" if (sy_i + sh_i) % 2 == 0 else "sr.curt.ochre", sh_p + Vector3(0.20, sy_r + 0.14, -0.68), Vector3(0.26, 0.20, 0.54), false)
			k.call("bx", "sr.parch", sh_p + Vector3(0.20, sy_r + 0.26, -0.68), Vector3(0.24, 0.06, 0.48), false)
			k.call("lathe_at", "sr.celadon" if sy_i % 2 == 0 else "sr.terra", Vector2(sh_p.x + 0.22, sh_p.z + 0.08),
				[Vector2(0.07, 0.0), Vector2(0.11, 0.14), Vector2(0.08, 0.26)], 9, sh_p.y + sy_r + 0.03)
			k.call("bx", "sr.cedar", sh_p + Vector3(0.20, sy_r + 0.13,  0.66), Vector3(0.26, 0.18, 0.48), false)
			k.call("rod", "sr.parch", sh_p + Vector3(0.16, sy_r + 0.26, 0.50), sh_p + Vector3(0.28, sy_r + 0.26, 0.88), 0.048, 0.048, 8, true)
	# Night-Fishermonks' Rich Lived-In Cove Clutter: celadon tea-jar sideboard, oar rack, brine casks, fish creels, crates & cushions!
	k.call("bx", "sr.cedar", Vector3(-38.0, py + 0.41, -40.8), Vector3(2.6, 0.86, 0.90), true)
	for jx_h: float in [-38.8, -38.0, -37.2]:
		k.call("lathe_at", "sr.celadon", Vector2(jx_h, -40.8), [Vector2(0.10, 0.0), Vector2(0.18, 0.18), Vector2(0.14, 0.36)], 10, py + 0.84)
	Parts.pole_rack(k, Vector3(-37.2, py, -30.2), PI * 0.5)
	Parts.barrel_cask(k, Vector3(-51.8, py, -34.8), 0.34, 0.76)
	Parts.barrel_cask(k, Vector3(-52.2, py, -35.6), 0.30, 0.68)
	Parts.mat_roll_stack(k, Vector3(-49.6, py, -29.2), 0.0)
	Parts.wooden_crate(k, Vector3(-51.6, py, -40.6), Vector3(0.84, 0.52, 0.62), 0.0)
	Parts.wooden_crate(k, Vector3(-42.0, py, -29.6), Vector3(0.76, 0.48, 0.58), 0.0)
	Parts.wooden_bucket(k, Vector3(-50.5, py, -40.8), 1.0)
	Parts.wooden_bucket(k, Vector3(-40.8, py, -30.0), 1.0)
	Parts.woven_chest(k, Vector3(-41.2, py, -40.8), 0.0, false)
	# Woven reed fish-creel baskets beside the West wall & South doorway!
	for fcp: Vector3 in [Vector3(-51.6, py, -33.2), Vector3(-47.4, py, -29.4)]:
		k.call("lathe_at", "sr.reed.gold", Vector2(fcp.x, fcp.z),
			[Vector2(0.24, 0.0), Vector2(0.36, 0.24), Vector2(0.32, 0.50), Vector2(0.18, 0.60)], 12, py)
		k.call("cyl", "sr.lash.ind", Vector3(fcp.x, py + 0.36, fcp.z), 0.36, 0.06, 12, false)
		k.k.call("sol_cyl", Vector3(fcp.x, py + 0.32, fcp.z), 0.36, 0.64)
	# Woven fishermonk net-drying rack with smooth double-scallop catenary drape & wooden cork floats (ZERO sharp V letter!)
	k.call("rod", "sr.cedar.carv", Vector3(-53.56, py + 2.46, -30.1), Vector3(-53.56, py + 2.46, -28.3), 0.042, 0.042, 6, true)
	for peg_z: float in [-30.0, -29.2, -28.4]:
		k.call("cyl", "sr.cedar.pitch", Vector3(-53.56, py + 2.46, peg_z), 0.055, 0.14, 8, false)
	for sc_pair: Array in [[-30.0, -29.2], [-29.2, -28.4]]:
		var z0 := float(sc_pair[0]); var z1 := float(sc_pair[1])
		var npts := PackedVector3Array()
		var nrads: Array = []
		for ni in 7:
			var u := float(ni) / 6.0
			var sag := sin(u * PI)
			npts.append(Vector3(-53.52 + sag * 0.06, py + 2.42 - sag * 0.42, lerpf(z0, z1, u)))
			nrads.append(0.036 + sag * 0.040)
		k.call("tube", "sr.lash.ind", npts, nrads, 8, true)
		for fi in 3:
			var fu := 0.25 + float(fi) * 0.25
			var fsag := sin(fu * PI)
			k.call("cyl", "sr.reed.gold", Vector3(-53.48 + fsag * 0.05, py + 2.38 - fsag * 0.42, lerpf(z0, z1, fu)), 0.042, 0.09, 8, false)
	# Patterned Indigo & Ochre Decree Tapestries mounted FLUSH on solid plank wall piers (-52.2 & -37.8, ZERO window or hearth collision!)
	Parts.woven_tapestry(k, Vector3(-52.2, py + 2.40, -41.76), 1.38, 2.35, true, true)
	Parts.woven_tapestry(k, Vector3(-37.8, py + 2.40, -41.76), 1.38, 2.35, true, true)

	# ---- 3. West Reed-Screen Indigo Lantern Gallery (X in [-54, -36], Z in [-28, -20], y = +0.90 m!)
	k.call("bx", "sr.timber", Vector3(-45.0, py - 0.14, -24.0), Vector3(18.0, 0.28, 8.0), true)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, py - 0.10, -28.0), Vector3(-54.0, py - 0.10, -20.0), 4.42, 0.34, [
		{"u": 4.0, "w": 2.4, "y": 1.20, "h": 1.6},
	])
	k.call("wall", "sr.reed.gold", Vector3(-54.0, py - 0.10, -20.0), Vector3(-36.0, py - 0.10, -20.0), 4.42, 0.34, [
		{"u": 9.0, "w": 2.6, "y": 0.0, "h": 3.2},
	])
	k.call("wall", "sr.reed.gold", Vector3(-36.0, py - 0.10, -28.0), Vector3(-36.0, py - 0.10, -20.0), 4.42, 0.34, [
		{"u": 4.0, "w": 2.6, "y": 0.0, "h": 3.2},
	])
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, py + 4.38, -24.0), Vector3(18.6, 0.28, 8.4), false)
	# Warm corridor scroll chest & golden lantern visible right through Steward's Pavilion rear doorway in Shot 09!
	k.call("bx", "sr.reed.check", Vector3(-45.0, py + 0.016, -24.0), Vector3(3.0, 0.016, 7.2), false)
	Parts.woven_chest(k, Vector3(-47.4, py, -22.6), 0.0, true)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, py + 3.05, -22.0), false, lmask, 1.15)

	# ---- 4. Zone VIII Lighting (3 lamps within 24-lamp budget — ALL lantern cords anchored cleanly up to open truss tie-beams!)
	Parts.hanging_wax_lantern(k, z, Vector3(-29.0, py + 3.40, -34.0), true,  lmask, 0.80)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.00, py + 3.45, -34.2), true,  lmask, 0.72)
	Parts.hanging_wax_lantern(k, z, Vector3(-49.52, py + 3.35, -37.2), true,  lmask, 0.82)
	Parts.hanging_wax_lantern(k, z, Vector3(-40.48, py + 3.35, -37.2), true,  lmask, 0.82)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, py + 3.30, -24.8), true,  lmask, 0.94)
	z.call("lamp", Vector3(-29.0, py + 3.2, -34.0), Color(0.28, 0.60, 1.00), 2.8, 18.0, false)
	z.call("lamp", Vector3(-44.8, py + 1.9, -36.0), Color(1.00, 0.68, 0.28), 4.2, 19.0, false)
	z.call("lamp", Vector3(-45.0, py + 3.2, -23.6), Color(0.92, 0.78, 0.56), 3.0, 18.0, false)

	# ---- 5. Interactive Prompts ([E] & [Alt])
	z.call("u", "lotus_mortar_hearth", Vector3(-44.0, py + 1.1, -36.8), "Steep a Blue-Lotus Dream Cup", func() -> void:
		host.call("action_steep_dream_cup")
	, "use", {"shapes": [hearth]})
	z.call("u", "debate_bench", Vector3(-44.5, py + 1.0, -32.2), "Listen at the Sleeping-Wheel Debate Bench", func() -> void:
		host.call("action_listen_debate")
	, "look")
	z.call("u", "skiff_locker", Vector3(-26.8, py + 0.8, -30.0), "Open the Night-Fishermonks' Skiff Locker", func() -> void:
		host.call("action_open_skiff_locker")
	, "store")
