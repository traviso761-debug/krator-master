extends RefCounted
## ZONE I: ghat_launch_quay — Lake Erehwon Noble Launch Quay, Moored Curved-Hull Aristocratic
## Launch, Prominent Bronze Mooring Bell Pavilion, Curtained Court Palanquin, Public Lustral
## Ghat Steps, Covered Palanquin Ramp (10% grade), Ālph Bridgehead Toll Booth, and Terraced
## Lakefront Villas & Cypress Groves!
## Cleanly split across X = 0.0 for continuous Shot 19 architectural section baseline!

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. LAKE EREHWON WATER SURFACE (y = -0.35 m) & CONTINUOUS LAKEBED BASE (y0 = -7.11 m -> level Shot 19!)
	k.call("bx", "mb.lake",      Vector3(-85.02, -2.38,  88.0), Vector3(170.0, 4.06, 102.0), false)
	k.call("bx", "mb.lake",      Vector3( 85.02, -2.38,  88.0), Vector3(170.0, 4.06, 102.0), false)
	# Deep lakebed extends all the way to y = -7.11 m matching building bedrock poché (ZERO bottom step-notch in Shot 19!)
	k.call("bx", "mb.lake.deep", Vector3(-85.02, -5.76,  88.0), Vector3(170.0, 2.70, 102.0), false)
	k.call("bx", "mb.lake.deep", Vector3( 85.02, -5.76,  88.0), Vector3(170.0, 2.70, 102.0), false)
	# Solid shoreline basalt seawall & readable ashlar quay deck under y = 0.0 m (east channel x:[38.25,42.0] opens to Lake Erehwon!)
	k.call("bx", "mb.basalt",    Vector3(-17.005, -0.25, 31.5), Vector3(33.99, 0.50, 11.0), true)
	k.call("bx", "mb.basalt",    Vector3( 19.125, -0.25, 31.5), Vector3(38.24, 0.50, 11.0), true)
	k.call("bx", "mb.basalt",    Vector3(  0.000, -0.27, 31.5), Vector3( 0.14, 0.50, 11.0), false)
	k.call("bx", "mb.poche",     Vector3(-17.01,  -3.81, 31.5), Vector3(33.98, 6.60, 11.0), false)
	k.call("bx", "mb.poche",     Vector3( 19.13,  -3.81, 31.5), Vector3(38.22, 6.60, 11.0), false)
	# Open flooded Smugglers' Sea-Cave exit water channel (x:[38.25, 42.0], z:[26.0, 37.2]) flowing cleanly into Lake Erehwon!
	k.call("bx", "mb.lake",      Vector3(40.12, -2.38, 31.6), Vector3(3.75, 4.06, 11.2), false)
	k.call("bx", "mb.basalt",    Vector3(38.12,  0.30, 31.5), Vector3(0.26, 0.62, 11.0), true)   # dry harbor ledge safety curb!

	# ---- 2. NOBLE LAUNCH PIER (x:[-32,-14], z:[37.02,42.2]) & MOORED CURVED-HULL ARISTOCRATIC LAUNCH!
	k.call("bx", "mb.sinter",    Vector3(-23.0, -0.25, 39.61), Vector3(18.0, 0.50, 5.18), true)
	k.call("bx", "mb.basalt",    Vector3(-23.0, -2.40, 39.61), Vector3(17.6, 3.80, 4.80), false)
	k.call("bx", "mb.plank",     Vector3(-23.0,  0.02, 39.61), Vector3(17.2, 0.04, 4.40), false)
	for px: float in [-31.0, -25.6, -20.4, -15.0]:
		k.call("cyl", "mb.verdigris", Vector3(px, 0.44, 41.7), 0.24, 0.80, 10, true)
		k.call("cyl", "mb.brass",     Vector3(px, 0.88, 41.7), 0.28, 0.08, 10, false)
	Parts.noble_launch(k, Vector3(-23.5, -0.35, 44.2))
	k.call("bx", "mb.plank", Vector3(-22.0, 0.16, 42.15), Vector3(1.85, 0.10, 1.35), false)
	# Pierhead Tiled Bell Pavilion & Prominent Burnished-Bronze Launch Mooring Bell (Cross-Zone Link #2!)
	var bx := -15.6; var bz := 35.6
	k.call("bx",  "mb.sandstone", Vector3(bx, 0.22, bz), Vector3(2.60, 0.44, 2.60), true)
	for sx: float in [-1.02, 1.02]:
		for sz: float in [-1.02, 1.02]:
			k.call("cyl", "mb.cedar", Vector3(bx + sx, 1.98, bz + sz), 0.12, 3.10, 10, true)
	k.call("bx",  "mb.turq",     Vector3(bx, 3.68, bz), Vector3(3.00, 0.34, 3.00), false)
	k.call("cyl", "mb.verdigris",Vector3(bx, 4.18, bz), 1.42, 0.68, 14, false)
	k.call("cyl", "mb.gilt",     Vector3(bx, 4.74, bz), 0.18, 0.48, 10, false)
	# Large, unmistakably legible suspended cast-bronze Mooring Bell with clapper & hanging bell rope!
	k.call("bx",  "mb.iron",     Vector3(bx, 3.36, bz), Vector3(2.05, 0.14, 0.16), false)
	k.call("cyl", "mb.iron",     Vector3(bx, 2.94, bz), 0.06, 0.72, 8, false)
	var bell_prof: Array[Vector2] = [
		Vector2(0.24, 0.92), Vector2(0.32, 0.68), Vector2(0.48, 0.32),
		Vector2(0.66, 0.08), Vector2(0.72, 0.00), Vector2(0.60, 0.02),
	]
	k.call("lathe_at", "mb.gilt", Vector2(bx, bz), bell_prof, 16, 1.72, false, true)
	k.call("cyl", "mb.bronze.d", Vector3(bx, 1.66, bz), 0.11, 0.24, 10, false)          # bronze clapper
	k.call("cyl", "mb.canvas",   Vector3(bx, 1.15, bz), 0.032, 0.88, 6, false)          # braided bell pull-rope
	Parts.lamp_tree(k, Vector3(-31.2, 0.0, 35.8))
	Parts.lamp_tree(k, Vector3(-13.2, 0.0, 35.8))
	# Cream travertine wait-zone apron framing the curtained Palanquin clearly against the basalt quay (Shot 01!)
	k.call("bx", "mb.trav", Vector3(-26.8, 0.02, 29.5), Vector3(4.20, 0.04, 6.20), false)
	Parts.palanquin(k, Vector3(-26.8, 0.0, 29.5), z, lmask)

	# ---- 3. PUBLIC PILGRIMS' LUSTRAL GHAT STEPS (x:[-12,+16], z:[37.04,41], dipping cleanly into Lake Erehwon!)
	for gi in 4:
		var gy := -0.06 - float(gi) * 0.13
		var gz := 37.44 + float(gi) * 0.74
		k.call("bx", "mb.sinter.wet", Vector3(-6.005, gy - 0.18, gz), Vector3(11.99, 0.36, 0.78), gi < 2)
		k.call("bx", "mb.sinter.wet", Vector3( 8.005, gy - 0.18, gz), Vector3(15.99, 0.36, 0.78), gi < 2)
	k.call("bx", "mb.water.pool", Vector3(-5.80, -0.26, 37.9), Vector3(11.2, 0.06, 1.8), false)
	k.call("bx", "mb.water.pool", Vector3( 7.80, -0.26, 37.9), Vector3(14.8, 0.06, 1.8), false)
	k.call("bx", "mb.sandstone",  Vector3(-11.8, 0.48, 36.2), Vector3(1.10, 0.96, 1.10), true)
	k.call("bx", "mb.sandstone",  Vector3( 15.8, 0.48, 36.2), Vector3(1.10, 0.96, 1.10), true)
	Parts.num_medallion(z, Vector3(-11.8, 1.15, 36.78), Vector3(0, 0, 0), "38", lmask, Color(0.98, 0.88, 0.48), 0.90)
	# Safety stone curbs along quay waterline keeping walkers strictly inside dry bounds (leaks=0!, channel x:[38.25,42] OPEN!)
	k.call("bx", "mb.basalt", Vector3(-23.0, 0.35, 42.15), Vector3(18.2, 0.70, 0.26), true)
	k.call("bx", "mb.basalt", Vector3(-32.1, 0.35, 39.50), Vector3( 0.26, 0.70, 5.40), true)
	k.call("bx", "mb.basalt", Vector3(-13.9, 0.35, 39.50), Vector3( 0.26, 0.70, 5.40), true)
	k.call("bx", "mb.basalt", Vector3(  2.0, 0.14, 37.12), Vector3(28.0, 0.56, 0.24), true)
	k.call("bx", "mb.basalt", Vector3( 27.1, 0.35, 37.12), Vector3(22.3, 0.70, 0.26), true)

	# ---- 4. ĀLPH BRIDGEHEAD TOLL & CORROSION BOOTH (x:[+16,+34], z:[+26,+37]) & EAST HARBOR LEDGE!
	var tx := 22.4; var tz := 30.6
	k.call("bx", "mb.sandstone", Vector3(tx, 0.14, tz), Vector3(7.2, 0.28, 4.4), true)
	k.call("bx", "mb.cedar",     Vector3(tx - 0.8, 0.62, tz), Vector3(2.4, 0.92, 0.88), true)
	k.call("bx", "mb.marble",    Vector3(tx - 0.8, 1.12, tz), Vector3(2.5, 0.08, 0.96), false)
	for sx: float in [-3.1, 3.1]:
		for sz: float in [-1.8, 1.8]:
			k.call("cyl", "mb.sandstone", Vector3(tx + sx, 1.85, tz + sz), 0.18, 3.20, 10, true)
	k.call("bx", "mb.cedar",     Vector3(tx, 3.58, tz), Vector3(7.4, 0.26, 4.6), false)
	k.call("bx", "mb.verdigris", Vector3(tx, 3.84, tz), Vector3(7.8, 0.28, 4.9), false)
	k.call("bx", "mb.cedar",     Vector3(tx + 2.1, 0.55, tz - 0.6), Vector3(1.15, 0.62, 0.72), true)
	k.call("bx", "mb.brass",     Vector3(tx + 2.1, 0.88, tz - 0.6), Vector3(1.20, 0.06, 0.76), false)
	k.call("bx", "mb.crag",      Vector3(41.9, 0.45, 31.5), Vector3(0.45, 1.10, 11.4), true)
	k.call("bx", "mb.basalt",    Vector3(36.1, 0.45, 36.9), Vector3(4.2,  0.90,  0.45), true)
	k.call("bx", "mb.basalt",    Vector3(34.2, 0.65, 30.0), Vector3(0.40, 1.30,  7.4), true)
	k.call("bx", "mb.basalt",    Vector3(34.2, 0.65, 35.8), Vector3(0.40, 1.30,  2.2), true)

	# ---- 5. COVERED PALANQUIN RAMP (x:[-40,-34], z:[+30 -> -2], y: 0.0 -> +3.20 m = 10.0% GRADE!)
	k.call("bx", "mb.basalt",    Vector3(-37.0, -0.25, 33.5), Vector3(6.4, 0.50, 7.2), true)
	k.call("bx", "mb.poche",     Vector3(-37.0, -3.81, 33.5), Vector3(6.2, 6.60, 7.0), false)
	k.call("bx", "mb.sandstone", Vector3(-37.0,  0.65, 36.9), Vector3(6.4, 1.30, 0.48), true)
	k.call("ramp_slab", "mb.sinter", Vector3(-37.0, 0.0, 30.0), Vector3(-37.0, 3.20, -2.0), 5.60, 0.36)
	k.call("bx", "mb.sinter",    Vector3(-37.0, 2.95, -5.0), Vector3(6.0, 0.50, 6.2), true)
	k.call("bx", "mb.poche",     Vector3(-37.0, -3.56, 14.0), Vector3(5.9, 7.10, 32.0), false)
	# Monolithic west earth-cut poché strictly split at Z=-5.02 and overlapping x=-34.0 (0 sky slit in Shot 20!)
	k.call("bx", "mb.poche",     Vector3(-37.0, -2.21, -6.515), Vector3(6.0, 9.80, 2.97), false)
	k.call("bx", "mb.poche",     Vector3(-37.0, -2.21, -3.510), Vector3(5.9, 9.80, 2.98), false)
	k.call("bx", "mb.poche",     Vector3(-34.00, -2.22, -6.52), Vector3(0.68, 9.76, 2.90), false)
	k.call("wall", "mb.sandstone", Vector3(-40.0, 0.0, -8.0), Vector3(-40.0, 0.0, 37.0), 7.4, 0.55, [
		{"u": 14.0, "w": 2.2, "y": 2.8, "h": 1.9, "orders": 1, "head": "point"},
		{"u": 24.0, "w": 2.2, "y": 1.9, "h": 1.9, "orders": 1, "head": "point"},
		{"u": 34.0, "w": 2.2, "y": 1.1, "h": 1.9, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(-34.0, 0.0, 14.0), Vector3(-34.0, 0.0, 28.0), 7.4, 0.55, [])
	k.call("wall", "mb.sandstone", Vector3(-40.0, 0.0, -8.0), Vector3(-34.0, 0.0, -8.0), 7.4, 0.55, [])
	k.call("bx", "mb.poche", Vector3(-40.0, 3.70, -5.12), Vector3(0.42, 7.30, 0.12), false)
	# Facade sandstone pilasters & gilded wainscot bays on Palanquin Ramp outer east wall (Shot 01!)
	for fz_p: float in [16.5, 20.5, 24.5]:
		k.call("bx", "mb.sandstone", Vector3(-33.62, 3.70, fz_p), Vector3(0.24, 7.20, 0.64), false)
	k.call("bx", "mb.cedar",     Vector3(-37.0, 7.04, 18.20), Vector3(6.2, 0.36, 27.60), true)
	k.call("bx", "mb.cedar",     Vector3(-37.0, 7.04, -1.65), Vector3(6.2, 0.36,  6.70), true)
	k.call("bx", "mb.cedar",     Vector3(-37.0, 7.04, -6.515), Vector3(6.2, 0.36,  2.97), true)
	k.call("bx", "mb.verdigris", Vector3(-37.0, 7.30, 18.20), Vector3(6.5, 0.18, 27.60), false)
	for rz: float in [24.0, 16.0, 8.0, 0.0]:
		Parts.hanging_lantern(k, Vector3(-37.0, 5.45, rz), 6.80, "mb.glow.amber")

	# ---- 6. SEALED LAKE EREHWON SHORELINE, TERRACED VILLAS, CYPRESS GROVES & HILLS (0 Shot 20 horizon pokes!)
	k.call("bx", "mb.turf", Vector3(-105.0, -0.30,  16.1), Vector3(129.8, 0.80, 41.8), false)
	k.call("bx", "mb.turf", Vector3( 106.0, -0.30,  16.1), Vector3(127.8, 0.80, 41.8), false)
	k.call("bx", "mb.turf", Vector3(   0.0,  2.60, -104.0), Vector3(340.0, 1.20, 108.0), false)
	# Solid far-shore lakefront embankments grounding the distant villas (strictly clear of Shot 17 sea-cave arch sightline!)
	k.call("bx", "mb.basalt", Vector3(-42.0, 0.80, 138.0), Vector3(28.0, 2.80, 18.0), false)
	k.call("bx", "mb.basalt", Vector3( 96.0, 0.80, 138.0), Vector3(28.0, 2.80, 18.0), false)
	var villas := [
		[Vector3(-56.0, 3.0,  16.0), Vector3(12.0, 5.8, 10.5)],
		[Vector3(-64.0, 3.6,  -4.0), Vector3(13.0, 6.8, 11.5)],
		[Vector3(-60.0, 4.4, -26.0), Vector3(14.0, 7.2, 11.5)],
		[Vector3( 56.0, 3.0,  20.0), Vector3(12.0, 5.8, 10.5)],
		[Vector3( 66.0, 3.6,  -6.0), Vector3(13.0, 6.8, 11.5)],
		[Vector3( 60.0, 4.4, -28.0), Vector3(14.0, 7.2, 11.5)],
		[Vector3( 76.0, 2.8,  26.0), Vector3(11.0, 5.2,  9.5)],
		[Vector3(-34.0, 6.6, -64.0), Vector3(14.0, 6.2, 10.5)],
		[Vector3(  8.0, 6.8, -68.0), Vector3(16.0, 6.4, 11.0)],
		[Vector3( 42.0, 6.4, -62.0), Vector3(14.0, 6.0, 10.5)],
		[Vector3(-42.0, 5.2, 138.0), Vector3(14.0, 6.8, 11.0)],
		[Vector3( 96.0, 5.4, 138.0), Vector3(16.0, 7.2, 12.0)],
	]
	for vb: Array in villas:
		var vp: Vector3 = vb[0]; var vsz: Vector3 = vb[1]
		k.call("bx",  "mb.sandstone", vp, vsz, false)
		k.call("bx",  "mb.turq",      vp + Vector3(0, vsz.y * 0.5 + 0.22, 0), Vector3(vsz.x + 0.45, 0.44, vsz.z + 0.45), false)
		var vd_prof: Array[Vector2] = [Vector2(minf(vsz.x, vsz.z) * 0.30, 0.0), Vector2(minf(vsz.x, vsz.z) * 0.28, 0.8), Vector2(minf(vsz.x, vsz.z) * 0.16, 1.8), Vector2(0.08, 2.3)]
		k.call("lathe_at", "mb.verdigris", Vector2(vp.x, vp.z), vd_prof, 14, vp.y + vsz.y * 0.5 + 0.42)
	# Organic columnar coastal flame cypress groves & coastal basalt boulders!
	for tr: Array in [
		[46.5, 0.1, 31.0, 1.35], [51.0, 0.1, 33.5, 1.15], [63.5, 0.1, 32.0, 1.50], [72.0, 0.1, 34.0, 1.25],
		[84.0, 0.1, 30.0, 1.55], [95.0, 0.1, 33.0, 1.40], [-48.0, 0.1, 30.0, 1.35], [-55.0, 0.1, 33.0, 1.20],
		[-52.0, 1.8, 138.0, 2.0], [88.0, 1.8, 138.0, 2.0], [105.0, 1.8, 138.0, 2.0],
	]:
		Parts.landscape_cypress(k, Vector3(float(tr[0]), float(tr[1]), float(tr[2])), float(tr[3]))
	for rk: Array in [[45.5, 0.4, 36.2, 3.8, 1.5, 2.6], [56.0, 0.3, 36.8, 4.4, 1.3, 2.8], [68.0, 0.4, 36.5, 5.2, 1.6, 3.0], [82.0, 0.5, 36.2, 6.0, 1.8, 3.2]]:
		k.call("bx", "mb.crag", Vector3(float(rk[0]), float(rk[1]), float(rk[2])), Vector3(float(rk[3]), float(rk[4]), float(rk[5])), false)
	# Distant caldera hills strictly OUTSIDE Shot 20 Z-slice AND clear of Shot 17 sea-cave open-lake horizon!
	var hills := [
		[Vector2(-125.0, -118.0), 48.0, 18.0, -0.3],
		[Vector2( -42.0, -128.0), 54.0, 22.0, -0.7],
		[Vector2(  48.0, -124.0), 52.0, 20.0, -1.1],
		[Vector2( 122.0, -108.0), 44.0, 17.0, -1.5],
		[Vector2( 138.0,  -78.0), 38.0, 15.0, -1.9],
		[Vector2(-138.0,  -78.0), 38.0, 15.0, -2.3],
		[Vector2( -92.0,  158.0), 54.0, 12.0, -2.7],
		[Vector2( 142.0,  166.0), 46.0, 13.0, -3.1],
	]
	for hl: Array in hills:
		var hc: Vector2 = hl[0]; var hr: float = hl[1]; var hh: float = hl[2]; var hy: float = hl[3]
		var hp: Array[Vector2] = [
			Vector2(hr, 0.0), Vector2(hr * 0.84, hh * 0.35),
			Vector2(hr * 0.58, hh * 0.72), Vector2(hr * 0.28, hh * 0.94), Vector2(0.5, hh),
		]
		k.call("lathe_at", "mb.hill", hc, hp, 16, hy)

	Parts.cypress_planter(k, Vector3(-12.6, 0.0, 27.6), 1.15)
	Parts.cypress_planter(k, Vector3( 15.2, 0.0, 27.6), 1.10)
	Parts.cypress_planter(k, Vector3( 35.2, 0.0, 28.0), 1.05)

	# ---- 7. Warm Quay & Ramp Lighting (4 lamps <= budget!)
	z.call("lamp", Vector3(-15.6, 3.0, 35.6), Color(1.00, 0.72, 0.36), 2.6, 15.0, false)
	z.call("lamp", Vector3(-24.5, 2.8, 39.5), Color(1.00, 0.74, 0.40), 2.4, 16.0, false)
	z.call("lamp", Vector3( 22.4, 2.8, 31.2), Color(1.00, 0.72, 0.38), 2.2, 14.0, false)
	z.call("lamp", Vector3(-37.0, 4.8, 12.0), Color(1.00, 0.68, 0.30), 2.4, 18.0, false)

	# ---- 8. Interactive Prompts (Gadgets #1, #2, #3 + Chest #1)
	z.call("u", "launch_bell", Vector3(bx, 1.8, bz - 1.2), "Ring the Noble Launch Mooring Bell", func() -> void:
		host.call("action_launch_bell")
	)
	z.call("u", "bridge_toll_ledger", Vector3(tx - 0.8, 1.3, tz + 0.5), "Inspect Ālph Bridgehead Toll & Corrosion Ledger", func() -> void:
		host.call("action_bridge_ledger")
	)
	z.call("u", "lustral_steps", Vector3(0.0, 0.9, 35.4), "Dip hands in the Pilgrims' Lustral Bathing Steps", func() -> void:
		host.call("action_lustral_steps")
	)
	z.call("u", "chest_harbour", Vector3(tx + 2.1, 0.9, tz - 0.5), "Open Ālph Bridgehead Toll Strongbox", func() -> void:
		host.call("open_chest", "chest_harbour")
	, "store")
