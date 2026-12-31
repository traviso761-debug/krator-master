extends RefCounted
## QIBLAI CONCESSION — INDEPENDENT YUNI TRADE MISSION BUILDERS (ZONES VI..VIII) (2026-12-30).
## Strict Cultural Law:
##   - Sahelian mud-plaster, Djenne *toron* timber spines, Gaudi parabolic vaults & jewel *trencadis* mosaic
##     STRICTLY on civic buildings (Gatehouse, Cloister, School, Bathhouse, 22 m Bell Tower).
##   - UNIV. 27-letter Gate-Capital block relief (`&` included) strictly on Yuni Mission signs; ZERO Label3D!

static func build_yuni_cloister(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 1. Sunken `-2.4 m` Parabolic Cloister & A'yan Bourse Slab (`x:[-34..+34], z:[-74..-21.5]` + flanking wings to `-14`)
	k.call("stair_flight", "qc.trav", Vector3(-10.0, 0.0, -14.0), Vector3(-10.0, -2.4, -21.5), 4.6, 15)
	k.call("bx", "qc.trav", Vector3(  0.0, -2.70, -47.75), Vector3(68.0, 0.60, 52.5), true)
	k.call("bx", "qc.trav", Vector3(-23.2, -2.70, -17.75), Vector3(21.6, 0.60,  7.5), true)
	k.call("bx", "qc.trav", Vector3( 13.2, -2.70, -17.75), Vector3(41.6, 0.60,  7.5), true)

	# 2. Boundary Wall facing Geomancers (`z = -14.0`, with Parabolic Gatehouse Arch at `x = -10.0`!)
	k.call("wall", "qc.yuni.mud", Vector3(-34.0, -2.4, -14.0), Vector3(34.0, -2.4, -14.0), 6.2, 0.65, [
		{"s": 24.0, "w": 5.2, "h": 5.2, "y": 0.0},
	])
	k.call("parabolic_arch", "qc.yuni.mud", "qc.trenc.gold", Vector3(-10.0, 0.0, -13.6), 7.6, 5.4, 1.4, true)
	# Djenne *toron* timber spines & UNIV. Gate-Capital block relief plaque on north wall face
	for tx: float in [-28.0, -20.0, 2.0, 12.0, 22.0, 30.0]:
		for ty: float in [1.6, 2.9]:
			k.call("bx", "qc.toron", Vector3(tx, ty, -13.2), Vector3(0.22, 0.22, 1.15), false)
	for gi in 8:
		k.call("bx", "qc.trenc.cobalt", Vector3(4.0 + float(gi) * 0.65, 2.25, -13.62), Vector3(0.42, 0.56, 0.08), false)

	# 3. Central Qanat Water Basin (`x = -10.0, z = -46.0`) & Wavy Gaudi *Trencadis* Mosaic Benches!
	k.call("bx", "qc.trenc.teal",  Vector3(-10.0, -2.05, -46.0), Vector3(11.6, 0.70, 9.6), true)
	k.call("bx", "qc.water.qanat", Vector3(-10.0, -1.74, -46.0), Vector3(10.4, 0.10, 8.4), false)
	k.call("cyl","qc.trenc.gold",  Vector3(-10.0, -1.35, -46.0), 0.55, 0.90, 14, true)
	k.call("trencadis_bench", "qc.yuni.white", "qc.trenc.teal",   Vector3(-10.0, -2.4, -37.5), 8.4, true)
	k.call("trencadis_bench", "qc.yuni.white", "qc.trenc.gold",   Vector3(-10.0, -2.4, -54.5), 8.4, true)
	k.call("trencadis_bench", "qc.yuni.white", "qc.trenc.cobalt", Vector3(-19.5, -2.4, -46.0), 7.2, false)

	# 4. Yuni *A'yan* Syndic Bourse Loggia (`x:[+14..+34], z:[-74..-14], y = -2.4 m`, ceiling 9.0 m)
	k.call("wall", "qc.yuni.mud", Vector3(34.0, -2.4, -74.0), Vector3(34.0, -2.4, -14.0), 9.0, 0.70, [])
	k.call("wall", "qc.yuni.mud", Vector3(14.0, -2.4, -74.0), Vector3(34.0, -2.4, -74.0), 9.0, 0.70, [])
	k.call("bx",   "qc.yuni.mud", Vector3(24.0,  6.85, -44.0), Vector3(20.8, 0.50, 60.6), true)
	for pz: float in [-64.0, -52.0, -40.0, -28.0]:
		k.call("parabolic_arch", "qc.yuni.white", "qc.trenc.teal", Vector3(14.0, -2.4, pz), 8.6, 6.4, 0.85, false)

	# 5. THE THIRD CHAIR (`x = +27.5, z = -34.0.. -26.0`) — 3rd chair shimmed +0.16 m on a carved dais!
	for ci in 5:
		var cz := -34.0 + float(ci) * 2.0
		var is_third := (ci == 2)
		var lift := 0.16 if is_third else 0.0
		if is_third:
			k.call("bx", "qc.trenc.gold", Vector3(28.5, -2.32, cz), Vector3(1.15, 0.16, 1.15), true)
		k.call("bx", "qc.wood", Vector3(28.5, -2.14 + lift, cz), Vector3(0.72, 0.52, 0.72), true)
		k.call("bx", "qc.wood", Vector3(29.0, -1.62 + lift, cz), Vector3(0.14, 0.96, 0.72), false)

	# 6. Independent Yuni *A'yan* Bourse Counter (`x = +24.0, z = -54.0`) [E] TradeWindow!
	k.call("bx",  "qc.trav",       Vector3(24.0, -1.85, -54.0), Vector3(2.20, 1.10, 8.60), true)
	k.call("bx",  "qc.trenc.gold", Vector3(22.88,-1.85, -54.0), Vector3(0.08, 0.88, 8.40), false)
	k.call("cyl", "qc.brass",      Vector3(24.0, -1.10, -52.5), 0.28, 0.44, 12, false)
	k.call("bx",  "qc.iron",       Vector3(28.8, -1.95, -62.0), Vector3(1.50, 0.90, 1.10), true)

	z.call("lamp", Vector3(-10.0, 2.2, -46.0), Color(0.66, 0.92, 0.90), 2.2, 22.0, false)
	z.call("lamp", Vector3( 24.0, 2.6, -46.0), Color(1.00, 0.82, 0.46), 2.4, 20.0, false)
	z.call("u", "third_chair", Vector3(27.2, -1.4, -30.0), "Inspect the Five Syndic Chairs & Elevated Third Chair", func() -> void:
		host.call("note", "third_chair")
	)
	z.call("u", "yuni_bourse", Vector3(22.4, -1.2, -54.0), "Trade with Independent Yuni A'yan Syndic Bourse", func() -> void:
		host.call("open_yuni_trade")
	)
	z.call("u", "yuni_treaty_box", Vector3(27.8, -1.5, -62.0), "Open A'yan Syndic Strongbox", func() -> void:
		host.call("open_chest", "yuni_treaty_box")
	, "store")


static func build_yuni_school_bath(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# Shared `-2.4 m` Floor Slab (`x:[-82..-34], z:[-74..-14]`)
	k.call("bx", "qc.trav", Vector3(-58.0, -2.70, -44.0), Vector3(48.6, 0.60, 60.6), true)
	k.call("wall", "qc.yuni.mud", Vector3(-82.0, -2.4, -74.0), Vector3(-82.0, -2.4, -14.0), 7.4, 0.70, [])
	k.call("wall", "qc.yuni.mud", Vector3(-82.0, -2.4, -14.0), Vector3(-34.0, -2.4, -14.0), 7.4, 0.70, [])
	k.call("wall", "qc.yuni.mud", Vector3(-82.0, -2.4, -74.0), Vector3(-34.0, -2.4, -74.0), 7.4, 0.70, [])
	k.call("wall", "qc.yuni.white", Vector3(-34.0, -2.4, -74.0), Vector3(-34.0, -2.4, -14.0), 7.4, 0.60, [
		{"s": 16.0, "w": 2.6, "h": 3.0, "y": 0.0},
		{"s": 46.0, "w": 2.6, "h": 3.0, "y": 0.0},
	])
	k.call("wall", "qc.tadelakt", Vector3(-82.0, -2.4, -44.0), Vector3(-34.0, -2.4, -44.0), 7.2, 0.55, [
		{"s": 24.0, "w": 2.2, "h": 2.6, "y": 0.0},
	])
	k.call("bx", "qc.yuni.mud", Vector3(-58.0, 5.20, -29.0), Vector3(48.8, 0.48, 30.4), true)
	k.call("dome", "qc.tadelakt", Vector3(-58.0, 4.4, -59.0), 15.0, 1.4, 3.6, 18)

	# 1. Convocation Gate-Capital School (`z:[-44..-14]`) + Oil-Free Copper Dynamo Bench [E]
	k.call("bx", "qc.basalt.p",   Vector3(-74.0, -0.3, -29.0), Vector3(0.18, 2.20, 7.60), true)
	for gi in 9:
		k.call("bx", "qc.yuni.white", Vector3(-73.86, 0.1, -32.2 + float(gi) * 0.78), Vector3(0.05, 0.42, 0.48), false)
	for row_x: float in [-64.0, -56.0]:
		k.call("bx", "qc.wood", Vector3(row_x, -1.95, -29.0), Vector3(1.10, 0.90, 9.20), true)
	# Prototype Oil-Free Copper Dynamo & 3 Clear Arc-Bulbs (`x = -46.0, z = -22.0`)
	k.call("bx",  "qc.wood",     Vector3(-46.0, -1.88, -22.0), Vector3(3.40, 1.04, 1.40), true)
	k.call("cyl", "qc.copper",   Vector3(-46.8, -1.05, -22.0), 0.46, 0.95, 14, false)
	for bi in 3:
		k.call("cyl", "qc.glow.arc", Vector3(-45.4 + float(bi) * 0.55, -1.08, -22.0), 0.16, 0.34, 10, false)

	# 2. Steamy Tadelakt Bathhouse-Infirmary (`z:[-74..-44]`) — neutral burn clinic for Geomancer riggers!
	k.call("bx", "qc.tadelakt",    Vector3(-58.0, -2.05, -59.0), Vector3(10.6, 0.70, 8.6), true)
	k.call("bx", "qc.water.qanat", Vector3(-58.0, -1.74, -59.0), Vector3( 9.4, 0.10, 7.4), false)
	k.call("cyl","qc.copper",      Vector3(-46.0, -1.55, -66.0), 0.48, 1.70, 12, true)

	z.call("lamp", Vector3(-56.0, 2.6, -29.0), Color(0.82, 0.94, 1.00), 2.3, 18.0, false)
	z.call("lamp", Vector3(-58.0, 2.4, -59.0), Color(0.45, 0.90, 0.86), 2.1, 18.0, false)
	z.call("u", "stencil_primer", Vector3(-72.5, -1.0, -29.0), "Read Convocation 27-Letter UNIV. Gate-Capital Slate", func() -> void:
		host.call("note", "stencil_primer")
	)
	z.call("u", "oilfree_dynamo", Vector3(-46.0, -1.1, -23.1), "Crank Prototype Oil-Free Copper Dynamo Bench", func() -> void:
		host.call("action_crank_dynamo")
	)
	z.call("u", "qanat_steam_valve", Vector3(-46.0, -1.3, -64.8), "Open Bathhouse Qanat & Refinery Waste-Steam Valve", func() -> void:
		host.call("action_bath_steam")
	)


static func build_bell_tower(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# 22 m Sankore-Gaudi Helical Bell & Heliograph Tower (`x:[-18..+4], z:[-100..-74], y = -2.4 -> +17.6 m`)
	k.call("bx", "qc.trav", Vector3(-7.0, -2.70, -87.0), Vector3(22.4, 0.60, 26.4), true)
	k.call("wall", "qc.yuni.mud", Vector3(-18.0, -2.4, -74.0), Vector3(4.0, -2.4, -74.0), 20.0, 0.85, [
		{"s": 11.0, "w": 2.8, "h": 3.4, "y": 0.0},
	])
	k.call("wall", "qc.yuni.mud", Vector3(-18.0, -2.4, -100.0), Vector3(4.0, -2.4, -100.0), 20.0, 0.85, [])
	k.call("wall", "qc.yuni.mud", Vector3(-18.0, -2.4, -100.0), Vector3(-18.0, -2.4, -74.0), 20.0, 0.85, [])
	k.call("wall", "qc.yuni.mud", Vector3(  4.0, -2.4, -100.0), Vector3(  4.0, -2.4, -74.0), 20.0, 0.85, [])
	# Exterior Djenne *toron* timber bristles & mosaic quoins
	for ty: float in [2.0, 6.0, 10.0, 14.0]:
		for tx: float in [-14.0, -7.0, 0.0]:
			k.call("bx", "qc.toron", Vector3(tx, ty, -73.2), Vector3(0.24, 0.24, 1.40), false)
			k.call("bx", "qc.toron", Vector3(tx, ty, -100.8), Vector3(0.24, 0.24, 1.40), false)

	# 4 Non-Overlapping Helical Flights around the Perimeter (`East -> Far-North -> West -> Near-South -> Central Belfry`)
	# Flight 1 (East Bay: `-2.4 -> +2.6 m`, 31 risers)
	k.call("stair_flight", "qc.trav", Vector3(1.2, -2.4, -77.2), Vector3(1.2, 2.6, -93.4), 2.4, 31)
	k.call("bx", "qc.trav", Vector3(1.2, 2.35, -96.2), Vector3(4.4, 0.50, 5.6), true)
	# Flight 2 (Far-North Bay: `+2.6 -> +8.0 m`, 33 risers) -> NW Telemetry Study Platform!
	k.call("stair_flight", "qc.trav", Vector3(-1.0, 2.6, -96.2), Vector3(-12.2, 8.0, -96.2), 2.4, 33)
	k.call("bx", "qc.trav", Vector3(-14.6, 7.75, -93.0), Vector3(4.8, 0.50, 11.8), true)
	k.call("bx", "qc.wood", Vector3(-15.6, 8.48, -91.5), Vector3(1.10, 0.96, 2.40), true)
	# Flight 3 (West Bay: `+8.0 -> +12.8 m`, 30 risers)
	k.call("stair_flight", "qc.trav", Vector3(-14.6, 8.0, -87.1), Vector3(-14.6, 12.8, -77.8), 2.4, 30)
	k.call("bx", "qc.trav", Vector3(-14.6, 12.55, -76.2), Vector3(4.8, 0.50, 3.4), true)
	# Flight 4 (Near-South Bay: `+12.8 -> +17.6 m`, 30 risers) -> Central Open Belfry Deck (`+17.6 m`)!
	k.call("stair_flight", "qc.trav", Vector3(-12.2, 12.8, -76.5), Vector3(-2.6, 17.6, -76.5), 2.4, 30)
	k.call("bx", "qc.trav", Vector3(-6.8, 17.35, -86.5), Vector3(11.6, 0.50, 17.6), true)

	# Open Parabolic Belfry Crown (`+17.6 -> +23.2 m`), Bronze Convocation Bell & Heliograph [E]
	for corner: Vector2 in [Vector2(-12.0, -94.5), Vector2( -1.6, -94.5), Vector2(-12.0, -79.5), Vector2( -1.6, -79.5)]:
		k.call("bx", "qc.yuni.mud", Vector3(corner.x, 20.1, corner.y), Vector3(1.25, 5.0, 1.25), true)
	k.call("dome", "qc.trenc.gold", Vector3(-6.8, 22.4, -87.0), 6.2, 0.6, 2.8, 18)
	k.call("cone_frustum", "qc.brass", Vector3(-6.8, 20.8, -87.0), 0.95, 0.42, 1.35, 16, false)
	k.call("cyl", "qc.brass", Vector3(-2.8, 18.7, -86.5), 0.16, 1.40, 10, true)

	z.call("lamp", Vector3(-14.2, 10.2, -91.5), Color(1.00, 0.78, 0.42), 1.8, 14.0, false)
	z.call("lamp", Vector3( -6.8, 20.4, -87.0), Color(1.00, 0.84, 0.48), 2.4, 22.0, false)
	z.call("u", "telemetry_chart", Vector3(-14.8, 8.6, -91.5), "Read Legate's Secret Vault-Dimming Telemetry Log (+8.0 m)", func() -> void:
		host.call("note", "telemetry_chart")
	)
	z.call("u", "convocation_bell", Vector3(-6.8, 19.0, -87.0), "Ring the Bronze Convocation Bell (+18.0 m)", func() -> void:
		host.call("action_ring_bell")
	)
	z.call("u", "heliograph_view", Vector3(-2.8, 18.9, -86.5), "Sight Rainbow Temple & 12 Wells through Belfry Heliograph", func() -> void:
		host.call("note", "heliograph_view")
	)
