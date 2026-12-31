extends RefCounted
## ZONE I: outer_gate_court — Crimson Pishtaq Outer Gate, North/South Slate-Moat Drawbridges,
## Askari Garrison & Bullion Muster Court, Marble Imperial Terrace Steps, 10.5 m Wide -3.4 m
## Slate Moat, Layered Gihon Rooftops, Sapphire Lake Qiblai (North) & Strongwall Mountains (South).
## Every floor, moat water volume & bedrock poche slab is cleanly split across z=0.0 AND x=-32.0!

const Parts := preload("res://gihon_mint/gm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Walkable Ground Slabs & Solid Subterranean Bedrock Poche (split across z=0.0 & x=-32.0!)
	# North Drawbridge spanning -3.4 m slate moat (x in [-7, +7], z in [-54, -36]): oak planking + iron wheel-tracks (zero moiré!)
	k.call("bx", "gm.oak",     Vector3(0.0, -0.22, -45.0), Vector3(13.6, 0.44, 18.0), true)
	for wt_x: float in [-1.14, 1.14]:
		k.call("bx", "gm.iron", Vector3(wt_x, 0.012, -45.0), Vector3(0.28, 0.02, 17.6), false)
	k.call("bx", "gm.slate.d", Vector3(0.0, -0.18, -56.5), Vector3(24.0, 0.40,  5.2), true)  # north road apron
	var ch_mesh := BoxMesh.new(); ch_mesh.size = Vector3(0.14, 0.14, 8.35)
	for sx: float in [-6.5, 6.5]:
		k.call("bx", "gm.slate.d", Vector3(sx, 0.56, -45.0), Vector3(0.75, 1.12, 18.0), true)
		# Bolted iron pulley housings on gate piers + continuous tensioned diagonal iron drawbridge chains!
		k.call("bx", "gm.bronze.d", Vector3(sx, 6.10, -38.8), Vector3(0.56, 0.56, 0.56), false)
		Parts._dyn(z, ch_mesh, Color(0.14, 0.14, 0.16), 0.42, 0.84,
			Vector3(sx, 3.55, -42.3), Vector3(-0.62, 0.0, 0.0), lmask)
		k.call("bx", "gm.bronze.d", Vector3(sx, 1.16, -45.6), Vector3(0.36, 0.36, 0.44), false)
	# Central Askari Muster & Parade Court (x in [-18, +12], z in [-36, +18], split at z=0.0!)
	k.call("slab_cut", "gm.slate", -18.0, 12.0, -0.50, 0.0, -36.0, 18.0, true, false, true, -0.05)
	k.call("slab_cut", "gm.poche", -18.0, 12.0, -7.40, -0.52, -36.0, 18.0, false, false, true, 0.0)
	# East Terrace Approach: flat court north & south bays + grand 15-step marble stairs to +2.4 m!
	k.call("bx", "gm.slate",  Vector3(15.0, -0.25, -21.0), Vector3(6.0, 0.50, 26.0), true)  # z in [-34, -8]
	k.call("bx", "gm.slate",  Vector3(15.0, -0.25,  13.0), Vector3(6.0, 0.50, 10.0), true)  # z in [+8, +18]
	k.call("slab_cut", "gm.poche", 12.0, 18.0, -7.40, -0.52, -34.0, 18.0, false, false, true, 0.0)
	# Sweeping 15-step Marble Imperial Staircase (0.0 -> +2.40 m over x: 12.2 -> 17.8, z in [-7.8, +7.8])!
	k.call("stair_flight", "gm.marble", Vector3(12.2, 0.0, 0.0), Vector3(17.8, 2.40, 0.0), 15.2, 15)
	k.call("slab_cut", "gm.marble.w", 12.2, 17.95, -0.45, 0.02, -7.8, 7.8, true, false, true, 0.0)
	k.call("slab_cut", "gm.marble.w", 15.0, 17.95,  0.04, 1.18, -7.8, 7.8, false, false, true, 0.0)
	k.call("slab_cut", "gm.marble",   17.65, 18.25, 1.90, 2.40, -8.2, 8.2, true, false, true, 0.0)
	# Flanking carved marble terrace balustrades & imperial urns at z = ±7.95
	for sz: float in [-7.95, 7.95]:
		k.call("bx", "gm.marble",   Vector3(15.0, 1.35, sz), Vector3(6.0, 2.70, 0.62), true)
		k.call("bx", "gm.kashi",    Vector3(15.0, 2.82, sz), Vector3(6.15, 0.24, 0.72), false)
		k.call("cyl","gm.brass",    Vector3(12.3, 1.65, sz), 0.36, 0.85, 12, false)
	# South Convoy Gatehouse (x in [-7, +7], z in [+18, +36]) + South Moat Drawbridge (z in [+36, +54])
	k.call("bx", "gm.slate",  Vector3(0.0, -0.25, 27.0), Vector3(14.0, 0.50, 18.0), true)
	k.call("bx", "gm.poche",  Vector3(0.0, -3.96, 27.0), Vector3(14.0, 6.88, 18.0), false)
	k.call("bx", "gm.oak",    Vector3(0.0, -0.22, 46.5), Vector3(13.4, 0.44, 18.0), false)
	for sx: float in [-6.4, 6.4]:
		k.call("bx", "gm.slate.d", Vector3(sx, 0.56, 46.5), Vector3(0.70, 1.12, 18.0), true)
	# South Convoy Gatehouse Inner & Outer Arched Fort Walls (z=18.0 & z=36.0) + Dressed Sandstone Terrace Roof!
	k.call("wall", "gm.slate", Vector3(-7.0, 0.0, 18.0), Vector3(7.0, 0.0, 18.0), 6.60, 0.85, [
		{"u": 7.0, "w": 4.20, "y": -0.02, "h": 4.62, "orders": 1, "head": "point"},
	])
	k.call("wall", "gm.slate", Vector3(-7.0, 0.0, 36.0), Vector3(7.0, 0.0, 36.0), 7.60, 0.90, [
		{"u": 7.0, "w": 4.20, "y": -0.02, "h": 4.62, "orders": 1, "head": "point"},
	])
	k.call("bx", "gm.slate.d", Vector3(0.0, 6.86, 27.0), Vector3(14.4, 0.52, 18.4), true)
	k.call("bx", "gm.trav",    Vector3(0.0, 7.16, 27.0), Vector3(13.2, 0.08, 16.6), false) # dressed sandstone terrace!
	k.call("bx", "gm.slate",   Vector3(0.0, 7.45, 18.1), Vector3(13.8, 0.66, 0.50), false) # parapet curb matching wings
	k.call("bx", "gm.trav",    Vector3(0.0, 7.82, 18.1), Vector3(13.9, 0.10, 0.60), false)
	# Solid masonry gate block sealing South Gatehouse exit at z=36.2
	k.call("bx", "gm.iron", Vector3(0.0, 2.35, 36.45), Vector3(4.30, 4.70, 0.14), true)
	for bi in 9:
		k.call("bx", "gm.bronze.d", Vector3(-1.80 + float(bi) * 0.45, 2.35, 36.56), Vector3(0.08, 4.60, 0.08), false)
	# Closed iron barrier across North Drawbridge far end (z = -53.6)
	k.call("bx", "gm.slate.d", Vector3(-5.2, 1.35, -53.6), Vector3(2.8, 2.70, 0.85), true)
	k.call("bx", "gm.slate.d", Vector3( 5.2, 1.35, -53.6), Vector3(2.8, 2.70, 0.85), true)
	k.call("bx", "gm.beam",    Vector3( 0.0, 0.95, -53.6), Vector3(7.8, 0.24, 0.28), true)

	# ---- 2. Axial Travertine Processional Runners, Drainage Channels & Imperial Solar Courtyard Medallion!
	k.call("bx", "gm.trav",     Vector3( 0.0, 0.016, -18.5), Vector3(4.20, 0.024, 32.0), false)
	k.call("bx", "gm.trav",     Vector3( 0.0, 0.016,   9.5), Vector3(4.20, 0.024, 15.0), false)
	k.call("bx", "gm.trav",     Vector3(-9.5, 0.016,   3.5), Vector3(14.5, 0.024,  3.2), false)
	# Inlaid travertine court drainage grid & bronze convoy hitching posts breaking up basalt expanse!
	for dx_c: float in [-8.5, 8.5]:
		k.call("bx", "gm.slate.p", Vector3(dx_c, 0.012, -20.0), Vector3(0.32, 0.016, 22.0), false)
	for hx_c: float in [-5.8, 8.2]:
		k.call("cyl", "gm.bronze.d", Vector3(hx_c, 0.45, -24.5), 0.12, 0.90, 10, true)
		k.call("cyl", "gm.gold.m",   Vector3(hx_c, 0.92, -24.5), 0.16, 0.10, 10, false)
	# Stacked Strongwall bullion convoy supply crates & iron-banded kegs beside parked wagon!
	k.call("bx", "gm.oak",   Vector3( 8.0, 0.44, -27.5), Vector3(1.10, 0.88, 1.10), true)
	k.call("bx", "gm.oak",   Vector3( 9.2, 0.36, -27.2), Vector3(0.90, 0.72, 0.90), true)
	k.call("bx", "gm.iron",  Vector3( 8.0, 0.44, -27.5), Vector3(1.14, 0.12, 1.14), false)
	k.call("cyl","gm.oak",   Vector3( 8.3, 0.46, -26.2), 0.34, 0.90, 10, true)
	k.call("cyl","gm.slate.d",  Vector3(-2.0, 0.032,  -4.0), 4.25, 0.014, 24, false)
	k.call("cyl","gm.kashi",    Vector3(-2.0, 0.046,  -4.0), 3.85, 0.014, 24, false)
	k.call("cyl","gm.crimson.w",Vector3(-2.0, 0.060,  -4.0), 2.55, 0.014, 20, false)
	k.call("cyl","gm.gold.m",   Vector3(-2.0, 0.072,  -4.0), 1.15, 0.012, 16, false)

	# ---- 3. MONUMENTAL NORTH CRIMSON PISHTAQ GATE & ARTICULATED BATTERED SLATE CURTAIN WALLS!
	Parts.crimson_pishtaq(k, 0.0, 0.0, -36.8, 4.4, 5.2, -1.0)
	# North fortified slate curtain wall descending cleanly into moat bed (-3.88 -> +7.8, split at x = -32.0!)
	k.call("slab_cut", "gm.slate",   -48.0, -6.2, -3.88, 7.8, -38.4, -34.2, true, true, false, 0.0)
	k.call("slab_cut", "gm.poche",   -48.0, -6.2, -7.40,-3.90,-38.4, -33.95,false, true, false, 0.0)
	k.call("bx", "gm.slate",   Vector3( 27.1, 1.96, -36.3), Vector3(41.8, 11.68, 4.20), true)
	k.call("bx", "gm.poche",   Vector3( 27.1, -5.65,-36.3), Vector3(41.8, 3.50, 4.20), false)
	# Dressed stone water-table plinth, sandstone stringcourse, battered buttresses & recessed arrow-slits on North Wall!
	for side_x: Array in [[-44.0, -8.0], [8.0, 44.0]]:
		var x0_w := float(side_x[0]); var x1_w := float(side_x[1]); var xm := (x0_w + x1_w) * 0.5; var xw := x1_w - x0_w
		k.call("bx", "gm.slate.d", Vector3(xm, -0.75, -38.75), Vector3(xw, 1.50, 0.80), false) # battered stone waterline plinth!
		k.call("bx", "gm.trav",    Vector3(xm,  0.12, -38.68), Vector3(xw, 0.24, 0.72), false) # dressed water-table coping!
		k.call("bx", "gm.trav",    Vector3(xm,  7.65, -38.54), Vector3(xw, 0.22, 0.42), false) # upper battlement stringcourse!
	for btx: float in [-38.0, -26.0, -14.0, 14.0, 26.0, 38.0]:
		k.call("bx", "gm.slate.d", Vector3(btx, 2.80, -38.70), Vector3(1.65, 9.60, 0.72), false) # battered buttress pier!
		k.call("bx", "gm.trav",    Vector3(btx, 7.74, -38.72), Vector3(1.80, 0.24, 0.84), false)
	for asx: float in [-32.0, -20.0, -10.0, 10.0, 20.0, 32.0]:
		k.call("bx", "gm.obsidian", Vector3(asx, 4.40, -38.48), Vector3(0.24, 1.85, 0.16), false) # arrow-slit embrasure!
		k.call("bx", "gm.trav",     Vector3(asx, 5.42, -38.52), Vector3(0.56, 0.16, 0.22), false)
	# Crenelated dark-slate merlons with dressed sandstone caps along north curtain wall crest
	for mx: float in [-45.5, -41.5, -37.5, -33.5, -29.5, -25.5, -21.5, -17.5, -13.5, -9.5, 9.5, 13.5, 17.5, 21.5, 25.5, 29.5, 33.5, 37.5, 41.5, 45.5]:
		k.call("bx", "gm.slate.d", Vector3(mx, 8.45, -38.0), Vector3(2.2, 1.30, 0.72), false)
		k.call("bx", "gm.trav",    Vector3(mx, 9.16, -38.0), Vector3(2.34, 0.12, 0.84), false)
	# Corner cylindrical watch-bastion towers at NW (-48, -36) & NE (+48, -36)!
	for cx: float in [-48.0, 48.0]:
		k.call("cyl", "gm.slate.d", Vector3(cx, 1.86, -36.6), 3.60, 11.36, 16, true)
		k.call("cyl", "gm.slate",   Vector3(cx, 8.60, -36.6), 3.30,  3.2, 16, true)
		k.call("cyl", "gm.kashi",   Vector3(cx, 10.35,-36.6), 3.45,  0.55, 16, false)
		k.call("cyl", "gm.crimson.w",Vector3(cx,11.10,-36.6), 2.50,  1.15, 14, false)
		k.call("cyl", "gm.gold.m",  Vector3(cx, 12.15,-36.6), 0.12,  1.10, 8, false)

	# ---- 4. HERO COURTYARD PROPS: Spoked Armored Bullion Ox-Wagon, Portcullis Winch & Musketeer Standard!
	Parts.bullion_wagon(k, z, Vector3(4.2, 0.0, -26.5), lmask)
	# Barbican Portcullis Chain Winch House on west inner gate pier (-5.4, 0.0, -33.2) [E]
	var wx := -5.4; var wz := -33.2
	k.call("bx", "gm.slate.d", Vector3(wx, 0.45, wz), Vector3(2.20, 0.90, 1.50), true)
	k.call("bx", "gm.beam",    Vector3(wx - 0.75, 1.45, wz), Vector3(0.24, 1.20, 0.28), true)
	k.call("bx", "gm.beam",    Vector3(wx + 0.75, 1.45, wz), Vector3(0.24, 1.20, 0.28), true)
	k.call("bx", "gm.iron",    Vector3(wx, 1.58, wz), Vector3(1.55, 0.44, 0.44), false)
	k.call("bx", "gm.brass",   Vector3(wx + 1.02, 1.58, wz), Vector3(0.14, 0.96, 0.14), false)
	# Musketeer Drill Standard & Matchlock Rack on east parade flank (7.2, 0.0, -14.5) [E]
	var sx_p := 7.2; var sz_p := -14.5
	k.call("bx", "gm.slate.d",   Vector3(sx_p, 0.22, sz_p), Vector3(2.60, 0.44, 1.40), true)
	k.call("cyl","gm.brass",     Vector3(sx_p, 2.85, sz_p), 0.07, 4.90, 8, false)
	k.call("bx", "gm.silk.crim", Vector3(sx_p + 0.65, 4.25, sz_p), Vector3(1.25, 1.80, 0.05), false)
	k.call("bx", "gm.gold.m",    Vector3(sx_p + 0.65, 4.35, sz_p + 0.04), Vector3(0.42, 0.42, 0.03), false)
	k.call("bx", "gm.oak",       Vector3(sx_p - 0.75, 1.05, sz_p), Vector3(0.95, 1.25, 0.45), true)
	for ri in 4:
		k.call("cyl", "gm.steel", Vector3(sx_p - 1.05 + float(ri) * 0.20, 1.25, sz_p + 0.26), 0.022, 1.45, 6, false)
	# Four imperial bronze-and-slate courtyard lantern standards placed >=3.5 m clear of wagon & stairs!
	for lx: float in [-13.5, 10.6]:
		for lz: float in [-30.8, 11.5]:
			k.call("bx",  "gm.slate.d",  Vector3(lx, 0.45, lz), Vector3(0.92, 0.90, 0.92), true)
			k.call("cyl", "gm.bronze.d", Vector3(lx, 2.35, lz), 0.14, 2.95, 10, true)
			k.call("cyl", "gm.glow.lamp",Vector3(lx, 4.02, lz), 0.24, 0.48, 10, false)
			k.call("cyl", "gm.gold.m",   Vector3(lx, 4.38, lz), 0.34, 0.18, 10, false)

	# ---- 5. 10.5 m WIDE -3.4 m DEEP SLATE MOAT RINGING ALL FOUR SIDES (FLUSH POCHE & WATERLINE!)
	# West Moat (x in [-59.5, -48.2], z in [-50.5, +53.5], split across z=0.0!)
	k.call("slab_cut", "gm.slate.d",    -59.5, -48.1, -3.90, -3.40, -50.5, 53.5, true,  false, true, 0.0)
	k.call("slab_cut", "gm.poche",      -66.6, -48.1, -7.40, -3.92, -50.5, 53.5, false, false, true, 0.0)
	k.call("slab_cut", "gm.water.moat", -59.5, -48.2, -3.38, -1.10, -50.2, 53.2, false, false, true, 0.0)
	# East Moat (x in [+48.2, +59.5], z in [-50.5, +53.5], split across z=0.0!)
	k.call("slab_cut", "gm.slate.d",     48.1,  59.5, -3.90, -3.40, -50.5, 53.5, true,  false, true, 0.0)
	k.call("slab_cut", "gm.poche",       48.1,  66.6, -7.40, -3.92, -50.5, 53.5, false, false, true, 0.0)
	k.call("slab_cut", "gm.water.moat",  48.2,  59.5, -3.38, -1.10, -50.2, 53.2, false, false, true, 0.0)
	# North Moat (x in [-48.0, +48.0], z in [-50.5, -38.3], poche flush to -59.6 -> ZERO cantilevered overhang or waterline sliver!)
	k.call("slab_cut", "gm.slate.d",    -48.0,  48.0, -3.96, -3.40, -50.5, -38.3, true,  true, false, 0.0)
	k.call("slab_cut", "gm.poche",      -48.0,  48.0, -7.40, -3.98, -59.6, -38.3, false, true, false, 0.0)
	k.call("slab_cut", "gm.water.moat", -48.0,  48.0, -3.38, -1.10, -50.5, -38.42,false, true, false, 0.0)
	# South Moat (x in [-48.0, +48.0], z in [+42.1, +53.6], split across x=-32.0! Poche flush with +59.6 bank!)
	k.call("slab_cut", "gm.slate.d",    -48.0,  48.0, -3.96, -3.40,  42.1,  53.6, true,  true, false, 0.0)
	k.call("slab_cut", "gm.poche",      -48.0,  48.0, -7.40, -3.98,  42.1,  59.6, false, true, false, 0.0)
	k.call("slab_cut", "gm.water.moat", -48.0,  48.0, -3.38, -1.10,  42.15, 53.5, false, true, false, 0.0)
	# Outer counterscarp retaining walls ringing the moat (base sits flush on poche top -> ZERO slit & ZERO coplanar!)
	k.call("slab_cut", "gm.slate", -66.6, -59.54, -3.92, 0.0, -60.0, 62.0, false, false, true, 0.0)
	k.call("slab_cut", "gm.slate",  59.54,  66.6, -3.92, 0.0, -60.0, 62.0, false, false, true, 0.0)
	k.call("slab_cut", "gm.slate", -59.4,   -7.1, -3.98, 0.0, -59.6,-50.54, false, true,  false, 0.0)
	k.call("slab_cut", "gm.slate",   7.1,   59.4, -3.98, 0.0, -59.6,-50.54, false, false, false, 0.0)
	k.call("slab_cut", "gm.slate", -59.4,   -7.1, -3.98, 0.0,  53.54, 59.6, false, true,  false, 0.0)
	k.call("slab_cut", "gm.slate",   7.1,   59.4, -3.98, 0.0,  53.54, 59.6, false, false, false, 0.0)

	# ---- 6. SURROUNDING GIHON SLATE CITY, SAPPHIRE LAKE QIBLAI (NORTH) & LAYERED STRONGWALL RIDGES (SOUTH)!
	k.call("bx", "gm.slate.d", Vector3(-120.0, -0.45, -50.5), Vector3(107.6, 0.80, 219.0), false)
	k.call("bx", "gm.slate.d", Vector3( 120.0, -0.45, -50.5), Vector3(107.6, 0.80, 219.0), false)
	k.call("bx", "gm.slate.d", Vector3(   0.0, -0.45,-106.0), Vector3(131.0, 0.80,  99.6), false)
	k.call("bx", "gm.hill",    Vector3(   0.0, -0.52, 118.2), Vector3(316.0, 0.80, 117.2), false)
	k.call("bx", "gm.water.lake", Vector3(0.0, -8.5, -240.0), Vector3(540.0, 1.0, 190.0), false)
	var city_blocks := [
		[Vector3(-76.0, 3.2, -32.0), Vector3(14.0, 6.4, 16.0), true],
		[Vector3(-78.0, 3.6,   4.0), Vector3(15.0, 7.2, 20.0), false],
		[Vector3(-74.0, 3.0,  36.0), Vector3(14.0, 6.0, 16.0), true],
		[Vector3( 76.0, 3.4, -28.0), Vector3(15.0, 6.8, 18.0), true],
		[Vector3( 78.0, 3.8,  10.0), Vector3(14.0, 7.6, 20.0), false],
		[Vector3( 74.0, 3.2,  42.0), Vector3(16.0, 6.4, 16.0), true],
		[Vector3( 94.0, 3.0,  64.0), Vector3(18.0, 6.0, 16.0), true],
		[Vector3( 66.0, 3.4,  78.0), Vector3(18.0, 6.8, 16.0), false],
		[Vector3( 98.0, 2.8,  92.0), Vector3(20.0, 5.6, 18.0), true],
		[Vector3(-34.0, 3.0, -76.0), Vector3(18.0, 6.0, 14.0), true],
		[Vector3( 34.0, 3.2, -76.0), Vector3(18.0, 6.4, 14.0), false],
		[Vector3(-62.0, 2.8, -88.0), Vector3(20.0, 5.6, 16.0), false],
		[Vector3(  0.0, 2.6,-102.0), Vector3(24.0, 5.2, 14.0), true],
		[Vector3( 62.0, 2.8, -88.0), Vector3(20.0, 5.6, 16.0), true],
		[Vector3(-36.0, 3.4,  76.0), Vector3(18.0, 6.8, 14.0), false],
		[Vector3(  0.0, 3.0,  82.0), Vector3(22.0, 6.0, 16.0), true],
		[Vector3( 36.0, 3.4,  76.0), Vector3(18.0, 6.8, 14.0), true],
		[Vector3( 14.0, 3.6, 102.0), Vector3(20.0, 7.2, 16.0), false],
		[Vector3( 52.0, 3.2, 104.0), Vector3(18.0, 6.4, 16.0), true],
	]
	for cb: Array in city_blocks:
		var p: Vector3 = cb[0]; var sz: Vector3 = cb[1]; var domed: bool = cb[2]
		k.call("bx", "gm.slate",   p, sz, false)
		k.call("bx", "gm.hazarbaf",Vector3(p.x, p.y + sz.y * 0.5 + 0.35, p.z), Vector3(sz.x + 0.30, 0.70, sz.z + 0.30), false)
		if domed:
			var dp: Array[Vector2] = [Vector2(3.1, 0.0), Vector2(3.2, 1.0), Vector2(2.4, 2.4), Vector2(1.0, 3.4), Vector2(0.2, 3.9)]
			k.call("lathe_at", "gm.bannai", Vector2(p.x, p.z), dp, 16, p.y + sz.y * 0.5 + 0.65)
	# Sculpted continuous multi-ridge stratified alpine Strongwall & Lightwall massif with atmospheric distance haze!
	Parts.strongwall_mountain_range(z, lmask)

	# ---- 7. Warm Courtyard Lantern Lamps (6 total — under budget!)
	z.call("lamp", Vector3(  0.0, 4.8, -36.8), Color(1.00, 0.72, 0.34), 2.8, 16.0, false)
	z.call("lamp", Vector3(-13.5, 4.4, -30.8), Color(1.00, 0.70, 0.32), 2.2, 15.0, false)
	z.call("lamp", Vector3( 10.6, 4.4, -30.8), Color(1.00, 0.70, 0.32), 2.2, 15.0, false)
	z.call("lamp", Vector3(-13.5, 4.4,  11.5), Color(1.00, 0.70, 0.32), 2.2, 15.0, false)
	z.call("lamp", Vector3( 10.6, 4.4,  11.5), Color(1.00, 0.70, 0.32), 2.2, 15.0, false)
	z.call("lamp", Vector3(  0.0, 4.6,  27.0), Color(1.00, 0.68, 0.30), 2.4, 15.0, false)

	# ---- 8. Interactive Prompts
	z.call("u", "north_barbican_winch", Vector3(wx, 1.35, wz + 0.8), "Operate North Slate-Moat Portcullis Winch", func() -> void:
		host.call("action_barbican_winch")
	)
	z.call("u", "musketeer_standard", Vector3(sx_p, 1.5, sz_p + 0.8), "Inspect Northern Musketeers' Drill Standard", func() -> void:
		host.call("note", "musketeer_standard")
	)
	z.call("u", "bullion_wagon", Vector3(4.2, 1.4, -25.0), "Inspect Armored Strongwall Bullion Ox-Wagon", func() -> void:
		host.call("sound", "chains", Vector3(4.2, 1.2, -27.5), 0.75)
		host.call("note", "north_barbican_winch")
	)
