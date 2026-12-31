extends RefCounted
## ZONE VIII: rampart_tears_bastion — Blind-Shuttered Dark-Slate Golden Tears HQ Cipher Room,
## Upper Courier Dovecote (+4.4 m), Northern Musketeers' Armory & Barracks, Commandant's
## `road.sw-gh` Goldclaw War-Map Hall, AND Continuous +7.6 m Guarded Treasury Rampart Walk
## ringing the West, South & East slate curtain walls!
## Every curtain wall, floor, ceiling & rampart slab is cleanly split across z = 0.0 AND x = -32.0!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Ground Floor Slabs (+0.40 m) & Bedrock Poche for Golden Tears HQ, Barracks & Commandant!
	# Golden Tears Cipher Hall & Stairwell (x in [-44, -18], z in [+24, +36], split cleanly at x = -32.0!)
	k.call("slab_cut", "gm.slate.d", -44.0, -18.0,  0.00,  0.40, 24.0, 36.0, true,  true, false, -0.04)
	k.call("slab_cut", "gm.poche",   -44.0, -18.0, -7.40, -0.02, 24.0, 36.0, false, true, false,  0.0)
	# Northern Musketeers' Barracks (x in [-18, -7], z in [+18, +36]) & Commandant's Bastion (x in [+7, +18], z in [+18, +36])
	k.call("bx", "gm.slate", Vector3(-12.5,  0.20, 27.0), Vector3(11.0, 0.40, 18.0), true)
	k.call("bx", "gm.poche", Vector3(-12.5, -3.72, 27.0), Vector3(11.0, 7.40, 18.0), false)
	k.call("bx", "gm.slate", Vector3( 12.5,  0.20, 27.0), Vector3(11.0, 0.40, 18.0), true)
	k.call("bx", "gm.poche", Vector3( 12.5, -3.72, 27.0), Vector3(11.0, 7.40, 18.0), false)
	# 3-step entrance thresholds from Parade Court (0.0 -> +0.40) into Barracks (-12.5, 18) & Commandant (+12.5, 18)
	k.call("stair_flight", "gm.slate", Vector3(-12.5, 0.0, 16.6), Vector3(-12.5, 0.40, 18.2), 2.3, 3)
	k.call("stair_flight", "gm.slate", Vector3( 12.5, 0.0, 16.6), Vector3( 12.5, 0.40, 18.2), 2.3, 3)
	# 3-step side entries from South Convoy Gatehouse (0.0 -> +0.40) at x = ±7.0, z = +27.0
	k.call("stair_flight", "gm.slate", Vector3(-5.8, 0.0, 27.0), Vector3(-7.2, 0.40, 27.0), 1.9, 3)
	k.call("stair_flight", "gm.slate", Vector3( 5.8, 0.0, 27.0), Vector3( 7.2, 0.40, 27.0), 1.9, 3)

	# ---- 2. GOLDEN TEARS DARK-SLATE CHANCELLERY & UPPER COURIER DOVECOTE (x in [-44, -18], z in [+24, +36])
	# Authentic blind-shuttered dark-slate Xanadui intelligence house (replaces xa_andean_rich!)
	# South wall (z = +36.0, x: -44 -> -18, h = 11.0) with +7.6 m rampart portal at x = -22.0!
	k.call("wall", "gm.slate.d", Vector3(-44.0, 0.4, 36.0), Vector3(-18.0, 0.4, 36.0), 11.00, 0.76, [
		{"u": 22.0, "w": 2.00, "y": 7.18, "h": 2.82, "orders": 1, "head": "flat"}, # x=-22, y=7.6 -> south_rampart_walk!
	])
	# West wall (x = -44.0, z: +24 -> +36, h = 7.4)
	k.call("wall", "gm.slate.d", Vector3(-44.0, 0.4, 24.0), Vector3(-44.0, 0.4, 36.0), 7.40, 0.76, [])
	# North wall of tears_vestibule_stair (z = +24.0, x: -26 -> -18, h = 11.0) with concealed vault door at x = -21.0!
	k.call("wall", "gm.slate.d", Vector3(-26.0, 0.4, 24.0), Vector3(-18.0, 0.4, 24.0), 11.00, 0.68, [
		{"u": 5.0, "w": 1.60, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"}, # x=-21 -> tears_secret_stair!
	])
	# Dividing wall between Cipher Hall/Dovecote and Stairwell (x = -26.0, z: +24 -> +36, h = 7.4!)
	k.call("wall", "gm.slate.d", Vector3(-26.0, 0.4, 24.0), Vector3(-26.0, 0.4, 36.0), 7.40, 0.64, [
		{"u": 6.0, "w": 1.80, "y": -0.02, "h": 2.62, "orders": 1, "head": "flat"}, # y=+0.4 -> golden_tears_cipher
		{"u": 6.0, "w": 1.60, "y":  3.98, "h": 2.42, "orders": 1, "head": "flat"}, # y=+4.4 -> courier_dovecote!
	])
	# East wall dividing tears_vestibule_stair from Musketeer Barracks (x = -18.0, z: +24 -> +36, h = 11.0)
	k.call("wall", "gm.slate", Vector3(-18.0, 0.4, 24.0), Vector3(-18.0, 0.4, 36.0), 11.00, 0.68, [
		{"u": 6.0, "w": 1.80, "y": -0.02, "h": 2.62, "orders": 1, "head": "flat"}, # z=+30 -> musketeer_barracks_w
	])
	# Upper floor slab (+3.90 -> +4.40, 0.50 m thick, matte smoked timber soffit!) & roof (+7.40 -> +7.88) split across x = -32.0!
	k.call("slab_cut", "gm.beam",      -44.2, -25.8, 3.90, 4.40, 23.8, 36.2, true, true, false, 0.04)
	k.call("slab_cut", "gm.slate.d",   -44.2, -25.8, 7.40, 7.90, 23.8, 36.2, true, true, false, 0.04)
	# Upper north spandrel wall sealing courier_dovecote (y: 6.50..7.86) above lower Dynamo roof (z=24.0 -> ZERO attic sliver in section 20!)
	k.call("slab_cut", "gm.slate.d",   -44.2, -25.8, 6.50, 7.86, 23.62, 24.38, true, true, false, 0.0)
	k.call("bx", "gm.slate.d", Vector3(-22.0, 11.65, 30.0), Vector3(8.6, 0.50, 12.6), true) # stairwell roof!
	# Solid wall-core section-cut poche plugs right behind x = -32.0 N-S cut plane!
	k.call("bx", "gm.poche", Vector3(-32.10, 4.00, 36.0), Vector3(0.14, 7.12, 0.58), false)
	k.call("bx", "gm.poche", Vector3(-32.10, 7.18, 24.0), Vector3(0.14, 1.32, 0.58), false)

	# Chancellery Dovecote & Rampart Stair Flights (`tears_vestibule_stair`, x in [-26, -18], z in [+24, +36])!
	# Flight 1 (+0.40 -> +4.40 along East side x = -19.6, z: 33.8 -> 26.2, rise 4.0 m, 26 risers @ 15.4 cm, 29.2 cm tread!)
	k.call("stair_flight", "gm.cedar", Vector3(-19.6, 0.40, 33.8), Vector3(-19.6, 4.40, 26.2), 1.80, 26)
	# Mid-Deck at y = +4.40 (x in [-25.8, -18.4], z in [24.4, 26.4]) + West branch to Dovecote door (x=-26, z=30)!
	k.call("bx", "gm.cedar",   Vector3(-22.1, 4.16, 25.4), Vector3(7.4, 0.48, 2.00), true)
	k.call("bx", "gm.cedar",   Vector3(-24.4, 4.16, 28.4), Vector3(2.8, 0.48, 4.60), true) # reaches z=30.7 dovecote door!
	k.call("bx", "gm.slate.d", Vector3(-24.8, 2.15, 25.4), Vector3(1.8, 3.55, 1.60), true) # pier support!
	# Flight 2 (+4.40 -> +7.60 along Center-West x = -22.2 from z=26.4 south to z=33.2, 20 risers @ 16.0 cm, 34 cm tread!)
	k.call("stair_flight", "gm.cedar", Vector3(-22.2, 4.40, 26.4), Vector3(-22.2, 7.60, 33.2), 1.90, 20)
	# Top Rampart Landing at y = +7.60 (x in [-24.4, -20.0], z in [33.2, 36.0]) opening South onto south_rampart_walk!
	k.call("bx", "gm.slate",   Vector3(-22.2, 7.36, 34.6), Vector3(4.4, 0.48, 2.80), true)

	# GOLDEN TEARS CIPHER HALL INTERIORS (`golden_tears_cipher`, y = +0.4):
	# Heavy carved cedar ceiling beams (one centered RIGHT on x=-32.0 sealing the section split seamlessly!) + hanging brass lanterns!
	for bx_c: float in [-41.0, -36.5, -32.0, -27.5]:
		k.call("bx", "gm.cedar", Vector3(bx_c, 3.74, 30.0), Vector3(0.32, 0.30, 11.2), false)
	for lx_c: float in [-38.0, -32.0]:
		Parts.hanging_lantern(k, Vector3(lx_c, 2.95, 29.2), 3.90, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3(-35.0, 2.95, 33.2), 3.90, "gm.glow.lamp")
	# Recessed Open-Shelved Dark-Lacquer Dispatch Cubbies with Individual Crimson & Parchment Scroll Tubes along West Wall!
	for wz_c: float in [27.5, 31.5]:
		k.call("bx", "gm.lacquer.b", Vector3(-43.54, 1.85, wz_c), Vector3(0.14, 2.85, 2.60), true)
		for st_w: float in [-1.22, 0.0, 1.22]:
			k.call("bx", "gm.lacquer.b", Vector3(-43.28, 1.85, wz_c + st_w), Vector3(0.46, 2.85, 0.14), false)
		k.call("bx", "gm.gold.m", Vector3(-43.24, 3.30, wz_c), Vector3(0.50, 0.10, 2.66), false)
		for sr_i in 3:
			var sy_w := 1.05 + float(sr_i) * 0.78
			k.call("bx", "gm.lacquer.b", Vector3(-43.28, sy_w - 0.14, wz_c), Vector3(0.44, 0.07, 2.48), false)
			for ci_w in 4:
				var cz_w := wz_c - 0.88 + float(ci_w) * 0.58
				k.call("bx", "gm.lacquer.r" if ((ci_w + sr_i) % 2 == 0) else "gm.parch",
					Vector3(-43.24, sy_w + 0.06, cz_w), Vector3(0.28, 0.28, 0.36), false)
	# Authentic Crisscrossed Carved Cedar Mashrabiya Diamond Lattice Shutters over Warm Amber Backlit Glass (ZERO modern Venetian blinds!)
	var bm_dg := BoxMesh.new(); bm_dg.size = Vector3(2.12, 0.09, 0.12)
	for sx: float in [-41.0, -35.0, -29.0]:
		k.call("bx", "gm.lacquer.b",  Vector3(sx, 2.15, 35.50), Vector3(2.44, 2.46, 0.20), false)
		k.call("bx", "gm.glow.amber", Vector3(sx, 2.15, 35.375), Vector3(2.06, 2.08, 0.03), false)
		# Vertical + horizontal cedar lattice mullions + diagonal Islamic star mashrabiya bars!
		for mi_v in 5:
			k.call("bx", "gm.cedar", Vector3(sx - 0.84 + float(mi_v) * 0.42, 2.15, 35.30), Vector3(0.08, 2.14, 0.09), false)
		for mi_h in 5:
			k.call("bx", "gm.cedar", Vector3(sx, 1.31 + float(mi_h) * 0.42, 35.30), Vector3(2.12, 0.08, 0.09), false)
		Parts._dyn(z, bm_dg, Color(0.26, 0.16, 0.10), 0.68, 0.10, Vector3(sx, 2.15, 35.24), Vector3(0, 0,  0.7854), lmask)
		Parts._dyn(z, bm_dg, Color(0.26, 0.16, 0.10), 0.68, 0.10, Vector3(sx, 2.15, 35.24), Vector3(0, 0, -0.7854), lmask)
	# Woven dark crimson runner rug anchoring the Cipher desks
	k.call("bx", "gm.rug", Vector3(-35.0, 0.416, 30.8), Vector3(11.6, 0.024, 6.80), false)
	# Obsidian Cipher Desks & Stools (matching cipher_1 @ -38, 30.4 & cipher_2 @ -32, 30.4!)
	Parts.open_desk(k, Vector3(-38.0, 0.40, 28.8), 2.2, 1.2, "gm.lacquer.b", "gm.obsidian")
	Parts.open_desk(k, Vector3(-32.0, 0.40, 28.8), 2.2, 1.2, "gm.lacquer.b", "gm.obsidian")
	for cx: float in [-38.0, -32.0]:
		k.call("cyl", "gm.lacquer.b", Vector3(cx, 0.64, 30.4), 0.25, 0.48, 10, true)
		k.call("cyl", "gm.silk.crim", Vector3(cx, 0.90, 30.4), 0.23, 0.06, 10, false)
	# HERO: Golden Tears Evidence Table with Missing-Tooth Bronze Goldclaw Gorget & Cipher Wheel (-35.0, 0.4, 33.2) [E]
	Parts.tears_evidence_table(k, z, Vector3(-35.0, 0.40, 33.2), lmask)
	Parts.treasury_chest(k, Vector3(-42.2, 0.40, 33.5), "gm.lacquer.b", "gm.bronze")
	# Red-cord Goldclaw Convoy Interdiction Board on North wall (z = 24.48)
	k.call("bx", "gm.lacquer.b", Vector3(-35.0, 2.15, 24.50), Vector3(5.20, 2.10, 0.14), false)
	k.call("bx", "gm.parch",     Vector3(-35.0, 2.15, 24.60), Vector3(4.80, 1.75, 0.04), false)
	k.call("bx", "gm.silk.crim", Vector3(-35.0, 2.25, 24.65), Vector3(3.80, 0.05, 0.03), false)
	k.call("bx", "gm.silk.crim", Vector3(-35.5, 1.85, 24.65), Vector3(2.80, 0.05, 0.03), false)

	# UPPER COURIER DOVECOTE (`courier_dovecote`, y = +4.4):
	for dx: float in [-41.5, -35.5, -29.5]:
		k.call("bx", "gm.oak", Vector3(dx, 5.75, 24.75), Vector3(3.60, 2.50, 0.72), true)
		for row_i in 4:
			k.call("bx", "gm.beam", Vector3(dx, 4.95 + float(row_i) * 0.52, 25.12), Vector3(3.40, 0.08, 0.12), false)
	Parts.open_desk(k, Vector3(-35.0, 4.40, 31.2), 2.4, 1.2, "gm.oak", "gm.cedar")
	Parts.hanging_lantern(k, Vector3(-35.0, 6.55, 30.0), 7.40, "gm.glow.lamp")

	# ---- 3. MUSKETEER BARRACKS (x in [-18, -7]) & COMMANDANT'S WAR-ROOM (x in [+7, +18], z in [+18, +36])
	# North Parade facades (z = +18.0) with pointed portals at x = -12.5 & x = +12.5!
	k.call("wall", "gm.slate", Vector3(-18.0, 0.4, 18.0), Vector3( -7.0, 0.4, 18.0), 6.20, 0.76, [
		{"u": 5.5, "w": 2.40, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "gm.slate", Vector3(  7.0, 0.4, 18.0), Vector3( 18.0, 0.4, 18.0), 6.20, 0.76, [
		{"u": 5.5, "w": 2.40, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Inner flanking walls along South Convoy Gatehouse (x = -7.0 & x = +7.0, z: +18 -> +36, doors at z = +27.0!)
	k.call("wall", "gm.slate", Vector3( -7.0, 0.4, 18.0), Vector3( -7.0, 0.4, 36.0), 6.20, 0.68, [
		{"u": 9.0, "w": 2.00, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("wall", "gm.slate", Vector3(  7.0, 0.4, 18.0), Vector3(  7.0, 0.4, 36.0), 6.20, 0.68, [
		{"u": 9.0, "w": 2.00, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	# South walls (z = +36.0) & Dressed Sandstone-Paved Roof Terraces with Perimeter Curbs, Chimneys & Roof Hatches!
	k.call("wall", "gm.slate", Vector3(-18.0, 0.4, 36.0), Vector3( -7.0, 0.4, 36.0), 6.20, 0.76, [])
	k.call("wall", "gm.slate", Vector3(  7.0, 0.4, 36.0), Vector3( 18.0, 0.4, 36.0), 6.20, 0.76, [])
	for rx_b: float in [-12.5, 12.5]:
		k.call("bx", "gm.slate.d", Vector3(rx_b, 6.85, 27.0), Vector3(11.4, 0.50, 18.4), true)
		k.call("bx", "gm.trav",    Vector3(rx_b, 7.16, 27.0), Vector3(10.0, 0.10, 16.8), false) # dressed sandstone paving!
		k.call("bx", "gm.slate",   Vector3(rx_b, 7.45, 18.1), Vector3(11.2, 0.68, 0.52), false) # north parapet curb
		k.call("bx", "gm.trav",    Vector3(rx_b, 7.82, 18.1), Vector3(11.3, 0.10, 0.62), false) # coping stone
		k.call("bx", "gm.crimson.w", Vector3(rx_b + 3.2, 8.20, 22.0), Vector3(1.15, 2.00, 1.15), false) # brick flue chimney!
		k.call("bx", "gm.slate.p",   Vector3(rx_b + 3.2, 9.26, 22.0), Vector3(1.36, 0.16, 1.36), false)
		k.call("bx", "gm.cedar",     Vector3(rx_b - 2.4, 7.48, 28.5), Vector3(2.20, 0.54, 1.80), false) # timber roof hatch!
	# 13-riser Marble Steps climbing +0.4 -> +2.4 East out of Commandant's War-Room into Chahar-Bagh Garden (z=+26.0)!
	k.call("stair_flight", "gm.marble", Vector3(14.0, 0.40, 26.0), Vector3(18.0, 2.40, 26.0), 2.10, 13)
	# Musketeer Armory Racks & Garrison Bunks in musketeer_barracks_w
	for mz: float in [21.5, 26.5, 31.5]:
		k.call("bx", "gm.oak", Vector3(-16.6, 1.35, mz), Vector3(0.85, 1.90, 2.40), true)
		for ri in 5:
			k.call("cyl", "gm.steel", Vector3(-16.12, 1.45, mz - 0.80 + float(ri) * 0.40), 0.024, 1.55, 6, false)
	for bz: float in [21.5, 31.5]:
		Parts.palace_bench(k, Vector3(-8.8, 0.40, bz), 2.4, false, -1.0, "gm.silk.crim")
	# Commandant's `road.sw-gh` Goldclaw Interdiction War-Map Table (11.5, 0.4, 29.5) [E]
	k.call("bx", "gm.wood.carv", Vector3(11.5, 0.88, 29.5), Vector3(3.40, 0.96, 2.20), true)
	k.call("bx", "gm.parch",     Vector3(11.5, 1.38, 29.5), Vector3(3.05, 0.04, 1.85), false)
	for gx: float in [10.6, 11.5, 12.4]:
		k.call("cyl", "gm.crimson.w", Vector3(gx, 1.46, 29.3), 0.14, 0.12, 8, false) # 3 crossed-out bullion wagon pins!
	k.call("bx", "gm.copper", Vector3(12.2, 1.42, 30.0), Vector3(0.38, 0.04, 0.28), false) # gorget charcoal sketch!
	Parts.hanging_lantern(k, Vector3(-12.5, 5.10, 27.0), 6.60, "gm.glow.lamp")
	Parts.hanging_lantern(k, Vector3( 12.5, 5.10, 27.0), 6.60, "gm.glow.lamp")

	# ---- 4. CONTINUOUS +7.6 m GUARDED TREASURY RAMPART WALK & BATTERED SLATE CURTAIN WALLS!
	# West Curtain Wall & Rampart Walk (x in [-48, -44], z in [-36, +36], split cleanly across z = 0.0!)
	k.call("slab_cut", "gm.slate",   -48.2, -44.0,  0.00, 7.60, -36.0, 36.0, true,  false, true, 0.0)
	k.call("slab_cut", "gm.slate.d", -48.6, -44.0, -3.90,-0.02, -36.0, 36.0, true,  false, true, 0.0) # rises from moat bed!
	k.call("slab_cut", "gm.poche",   -48.4, -44.0, -7.40,-3.92, -36.0, 36.0, false, false, true, 0.0)
	# East Curtain Wall & Rampart Walk (x in [+44, +48], z in [-36, +36], split cleanly across z = 0.0!)
	k.call("slab_cut", "gm.slate",    44.0,  48.2,  0.00, 7.60, -36.0, 36.0, true,  false, true, 0.0)
	k.call("slab_cut", "gm.slate.d",  44.0,  48.6, -3.90,-0.02, -36.0, 36.0, true,  false, true, 0.0)
	k.call("slab_cut", "gm.poche",    44.0,  48.4, -7.40,-3.92, -36.0, 36.0, false, false, true, 0.0)
	# South Bastion Curtain Wall & Rampart Walk (x in [-48, +48], z in [+36, +42], split cleanly across x = -32.0!)
	# Leave South Convoy Gate passage open underneath (x in [-7, +7], y < 6.6)!
	k.call("slab_cut", "gm.slate",   -48.2,  -7.0,  0.00, 7.60, 36.0, 42.2, true,  true, false, 0.0)
	k.call("slab_cut", "gm.slate.d", -48.2,  -7.0, -3.90,-0.02, 36.0, 42.5, true,  true, false, 0.0)
	k.call("slab_cut", "gm.poche",   -48.2,  -7.0, -7.40,-3.92, 36.0, 42.4, false, true, false, 0.0)
	k.call("bx", "gm.slate",   Vector3( 27.62,  3.80, 39.1), Vector3(41.16, 7.60, 6.2), true)
	k.call("bx", "gm.slate.d", Vector3( 27.64, -1.96, 39.25), Vector3(41.12, 3.88, 6.4), true)
	k.call("bx", "gm.poche",   Vector3( 27.64, -5.66, 39.25), Vector3(41.12, 3.48, 6.3), false)
	# Continuous South Rampart Deck over the South Gatehouse (x in [-7, +7], y: 7.1..7.6)
	k.call("bx", "gm.slate",   Vector3(  0.0,  7.35, 39.1), Vector3(14.2, 0.50, 6.2), true)

	# Crenelated Outer Battlements, Dressed Sandstone Coping & Inner Safety Parapets along ALL 3 Rampart Walks!
	# West Rampart outer parapet (x=-47.9) & inner rail (x=-44.2)
	k.call("slab_cut", "gm.slate.d", -48.2, -47.5, 7.60, 8.85, -36.0, 42.0, true, false, true, 0.0)
	k.call("slab_cut", "gm.slate",   -44.3, -43.9, 7.60, 8.65, -36.0, 36.0, true, false, true, 0.0)
	k.call("bx", "gm.slate.d", Vector3(-46.0, 8.62, -35.8), Vector3(4.02, 1.96, 0.65), true) # north end stop!
	# East Rampart outer parapet (x=+47.9) & inner rail (x=+44.2, leaving door gap at z in [-25,-23]!)
	k.call("slab_cut", "gm.slate.d",  47.5,  48.2, 7.60, 8.85, -36.0, 42.0, true, false, true, 0.0)
	k.call("bx", "gm.slate", Vector3(44.1, 8.12, -30.6), Vector3(0.42, 1.05, 10.6), true)
	k.call("slab_cut", "gm.slate",    43.9,  44.3, 7.60, 8.65, -22.6, 36.0, true, false, true, 0.0)
	k.call("bx", "gm.slate.d", Vector3( 46.0, 8.62, -35.8), Vector3(4.02, 1.96, 0.65), true) # north end stop!
	# South Rampart outer parapet (z=+41.9) & inner rail (z=+36.2, leaving stair portal open at x in [-23,-21]!)
	k.call("slab_cut", "gm.slate.d", -48.0,  48.0, 7.60, 8.85, 41.5, 42.2, true, true, false, 0.0)
	k.call("slab_cut", "gm.trav",    -48.0,  48.0, 8.86, 8.98, 41.42, 42.28, false, true, false, 0.0) # dressed coping!
	k.call("slab_cut", "gm.slate",   -44.0, -23.2, 7.60, 8.65, 36.0, 36.4, true, true, false, 0.0)
	k.call("bx", "gm.slate", Vector3(11.6, 8.12, 36.2), Vector3(64.8, 1.05, 0.42), true)
	k.call("bx", "gm.trav",  Vector3(11.6, 8.70, 36.2), Vector3(64.9, 0.10, 0.54), false) # dressed inner coping!
	# Rhythmic merlons with dressed sandstone capstones & crimson/saffron Imperial Rampart War Banners!
	for rz: float in [-32.0, -24.0, -16.0, -8.0, 8.0, 16.0, 24.0, 32.0]:
		k.call("bx", "gm.slate.d", Vector3(-47.85, 9.40, rz), Vector3(0.70, 1.10, 2.40), false)
		k.call("bx", "gm.trav",    Vector3(-47.85, 10.00, rz), Vector3(0.84, 0.12, 2.52), false)
		k.call("bx", "gm.slate.d", Vector3( 47.85, 9.40, rz), Vector3(0.70, 1.10, 2.40), false)
		k.call("bx", "gm.trav",    Vector3( 47.85, 10.00, rz), Vector3(0.84, 0.12, 2.52), false)
	for rx: float in [-42.0, -36.0, -26.0, -18.0, -10.0, 0.0, 10.0, 18.0, 26.0, 34.0, 42.0]:
		k.call("bx", "gm.slate.d", Vector3(rx, 9.40, 41.85), Vector3(2.40, 1.10, 0.70), false)
		k.call("bx", "gm.trav",    Vector3(rx, 10.00, 41.85), Vector3(2.52, 0.12, 0.84), false)
	# Guarded Treasury Rampart Equipment: 6 Persian Watch-Braziers, Mounted Bronze Alarm Gong, Matchlock Racks & War Banners!
	for rbx: float in [-28.0, -12.0, 12.0, 28.0]:
		Parts.persian_brazier(k, Vector3(rbx, 7.60, 40.5), 1.05)
	for rbz: float in [-12.0, 16.0]:
		Parts.persian_brazier(k, Vector3(46.8, 7.60, rbz), 1.05)
	# Mounted Bronze Rampart Alarm Gong in crimson timber gallows frame at (4.0, 7.6, 37.0) overlooking Parade Court!
	k.call("bx",  "gm.crimson.d", Vector3(2.9, 8.85, 37.0), Vector3(0.18, 2.50, 0.18), true)
	k.call("bx",  "gm.crimson.d", Vector3(5.1, 8.85, 37.0), Vector3(0.18, 2.50, 0.18), true)
	k.call("bx",  "gm.crimson.d", Vector3(4.0, 10.08, 37.0), Vector3(2.65, 0.22, 0.24), false)
	k.call("bx",  "gm.gold.m",    Vector3(4.0, 10.22, 37.0), Vector3(2.75, 0.08, 0.28), false)
	var gong_m := CylinderMesh.new(); gong_m.top_radius = 0.68; gong_m.bottom_radius = 0.68; gong_m.height = 0.10
	Parts._dyn(z, gong_m, Color(0.86, 0.66, 0.24), 0.24, 0.90, Vector3(4.0, 9.05, 37.0), Vector3(PI * 0.5, 0.0, 0.0), lmask)
	# Matchlock Musketeer Weapon Racks & Banded Powder Kegs along South Inner Rampart Parapet!
	for wrx: float in [-6.0, 20.0]:
		k.call("bx",  "gm.oak",   Vector3(wrx, 8.20, 36.85), Vector3(2.20, 1.18, 0.42), true)
		for mi in 5:
			k.call("cyl", "gm.steel", Vector3(wrx - 0.80 + float(mi) * 0.40, 8.55, 37.02), 0.025, 1.65, 6, false)
		k.call("cyl", "gm.oak",   Vector3(wrx + 1.55, 8.02, 37.05), 0.30, 0.82, 10, true)
		k.call("cyl", "gm.iron",  Vector3(wrx + 1.55, 8.24, 37.05), 0.31, 0.06, 10, false)
	# Grounded Stone-and-Bronze Socketed Imperial War Banners lining South & East Battlements (solidly seated on rampart deck!)
	for bnx: float in [-26.0, -4.0, 16.0, 36.0]:
		k.call("bx",  "gm.slate.p",  Vector3(bnx, 7.90, 41.20), Vector3(0.46, 0.60, 0.46), true)
		k.call("cyl", "gm.bronze.d", Vector3(bnx, 8.32, 41.20), 0.14, 0.28, 10, false)
		k.call("cyl", "gm.gold.m",   Vector3(bnx, 10.65, 41.20), 0.06, 4.90, 8, false)
		k.call("bx",  "gm.silk.crim" if int(absf(bnx)) % 8 != 0 else "gm.silk.saff",
			Vector3(bnx + 0.65, 12.10, 41.20), Vector3(1.20, 1.90, 0.06), false)
	for bnz: float in [-16.0, 4.0, 24.0]:
		k.call("bx",  "gm.slate.p",  Vector3(47.20, 7.90, bnz), Vector3(0.46, 0.60, 0.46), true)
		k.call("cyl", "gm.bronze.d", Vector3(47.20, 8.32, bnz), 0.14, 0.28, 10, false)
		k.call("cyl", "gm.gold.m",   Vector3(47.20, 10.65, bnz), 0.06, 4.90, 8, false)
		k.call("bx",  "gm.silk.crim", Vector3(47.20, 12.10, bnz + 0.65), Vector3(0.06, 1.90, 1.20), false)
	# South-West & South-East flush corner fortified watch-bartizans (flush inside ±48.2 -> clean N-S section edge!)
	for sx: float in [-46.4, 46.4]:
		k.call("cyl", "gm.slate.d",  Vector3(sx, 8.60, 40.4), 1.78, 2.60, 12, false)
		k.call("cyl", "gm.trav",     Vector3(sx, 9.94, 40.4), 1.86, 0.14, 12, false)
		k.call("cyl", "gm.brass",    Vector3(sx, 11.40, 40.4), 0.08, 4.40, 8, false)
		k.call("bx",  "gm.silk.crim",Vector3(sx + (-0.8 if sx > 0 else 0.8), 12.60, 40.4), Vector3(1.50, 2.10, 0.06), false)

	# ---- 5. Tier 3 Amber Cipher Slits, Warm Gorget Task Spot, Barracks & Guarded Rampart Lamps (10 total!)
	z.call("lamp", Vector3(-35.0, 2.02, 33.15), Color(1.00, 0.72, 0.30), 4.2, 11.0, false) # Golden Tears Gorget Hero Key!
	z.call("lamp", Vector3(-38.0, 2.45, 29.0), Color(0.98, 0.62, 0.24), 2.4, 11.0, false) # Cipher Desk West
	z.call("lamp", Vector3(-32.0, 2.45, 29.0), Color(0.98, 0.62, 0.24), 2.4, 11.0, false) # Cipher Desk East
	z.call("lamp", Vector3(-35.0, 6.40, 30.0), Color(0.92, 0.82, 0.58), 2.6, 13.0, false) # Upper Courier Dovecote!
	z.call("lamp", Vector3(-22.0, 5.20, 30.0), Color(0.94, 0.76, 0.44), 2.4, 12.0, false) # Chancellery Stairwell
	z.call("lamp", Vector3(-12.5, 4.50, 27.0), Color(1.00, 0.72, 0.36), 3.0, 15.0, true)  # Musketeer Barracks!
	z.call("lamp", Vector3( 12.5, 4.50, 28.5), Color(1.00, 0.70, 0.32), 3.4, 15.5, true)  # Commandant's War-Map!
	z.call("lamp", Vector3(  0.0, 9.60, 39.0), Color(1.00, 0.74, 0.38), 2.4, 18.0, false) # South Rampart Watch
	z.call("lamp", Vector3( 46.0, 9.60,  0.0), Color(1.00, 0.74, 0.38), 2.2, 16.0, false) # East Rampart Watch

	# ---- 6. Interactive Prompts (incl. Cross-Zone Link #4 Goldclaw Gorget Match!)
	z.call("u", "tears_cipher_tray", Vector3(-35.0, 1.5, 32.0), "Match Loose Bronze Tooth onto Captured Goldclaw Gorget", func() -> void:
		host.call("action_match_gorget")
	)
	z.call("u", "chest_tears_ledger", Vector3(-41.2, 1.0, 33.5), "Open Golden Tears Cipher & Pigeon Ledger Box", func() -> void:
		host.call("open_chest", "tears_courier_chest")
	, "store")
	z.call("u", "courier_dovecote", Vector3(-35.0, 5.5, 30.0), "Read Coded Pigeon Dispatches in Upper Dovecote", func() -> void:
		host.call("note", "courier_dovecote")
	)
	z.call("u", "commandant_war_map", Vector3(11.5, 1.6, 27.8), "Study Commandant's Strongwall Goldclaw War-Map", func() -> void:
		host.call("note", "commandant_war_map")
	)
	z.call("u", "rampart_walk_view", Vector3(0.0, 9.0, 39.2), "Survey Gihon & Lake Qiblai from Guarded Treasury Rampart", func() -> void:
		host.call("note", "rampart_walk_view")
	)
