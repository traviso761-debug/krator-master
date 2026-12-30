extends RefCounted
## ZONE III: reformation_clinic — Compressed Basalt Dromos -> 13.5 m Glazed Celadon Grafting Rotunda,
## Amber Recovery Ward, Glassed Reagent Drum & +7.5 m Ceremonial Observation Gallery.
## Grounded biogel riser pipes (y=0.40..11.50), progressive radial dome ribs, cylindrical crystal
## Vat-Couch biogel column, and clean split floor/ceiling/dome slabs across x=-19 for Shot 18!

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Smooth 3-Step Basalt Entry Porch (y: 0.0 -> +0.40 m) & Recovery->Gene-Garden exit (+0.40 -> 0.0)
	k.call("stair_flight", "td.andesite.d", Vector3(-19.0, 0.0, 10.6), Vector3(-19.0, 0.40, 12.1), 2.30, 3)
	k.call("stair_flight", "td.andesite.d", Vector3(-4.05, 0.40, 26.0), Vector3(-1.90, 0.02, 26.0), 2.00, 3)

	# ---- 2. Continuous Structural Slab Floor at y = +0.40 m (split cleanly at x=-19.01/-18.99 for N-S cut!)
	k.call("bx", "td.celadon", Vector3(-26.505, 0.15, 25.0), Vector3(14.99, 0.50, 26.0), true)
	k.call("bx", "td.celadon", Vector3(-11.495, 0.15, 25.0), Vector3(14.99, 0.50, 26.0), true)
	k.call("bx", "td.andesite.d", Vector3(-21.31, 0.414, 15.0), Vector3(4.58, 0.028, 5.4), false)
	k.call("bx", "td.andesite.d", Vector3(-16.69, 0.414, 15.0), Vector3(4.58, 0.028, 5.4), false)

	# ---- 3. Exterior & Perimeter Walls (y = +0.40 .. heights per room; doors y = -0.02, orders = 1)
	k.call("wall", "td.shumar",   Vector3(-34.0, 0.4, 12.0), Vector3(-24.0, 0.4, 12.0), 11.4, 0.65, [])
	k.call("wall", "td.andesite", Vector3(-24.0, 0.4, 12.0), Vector3(-8.0,  0.4, 12.0),  4.2, 0.65, [
		{"u": 5.0, "w": 1.80, "y": -0.02, "h": 2.42, "orders": 1, "head": "flat"},  # x = -19.0 dromos entry
	])
	k.call("bx", "td.carved", Vector3(-19.0, 3.25, 11.62), Vector3(3.60, 0.56, 0.45), false)
	Parts.rayed_eye(k, Vector3(-19.0, 3.92, 11.60), "z", 0.62, false, -1.0)

	# Compressed Basalt Dromos ceiling & roof (extended to z=18.2 so ZERO Shot 18 wall-cavity slit!)
	k.call("bx", "td.andesite.d", Vector3(-21.455, 3.20, 15.1), Vector3(4.89, 0.42, 6.20), true)
	k.call("bx", "td.andesite.d", Vector3(-16.545, 3.20, 15.1), Vector3(4.89, 0.42, 6.20), true)
	k.call("bx", "td.shumar.d",   Vector3(-21.505, 4.72, 15.1), Vector3(4.99, 0.36, 6.28), true)
	k.call("bx", "td.shumar.d",   Vector3(-13.495, 4.72, 15.1), Vector3(10.99, 0.36, 6.28), true)
	k.call("bx", "td.andesite.d", Vector3(-19.00,  3.56, 15.1), Vector3(0.40, 0.16, 6.20), false)  # LookAudit seam cap!
	k.call("bx", "td.poche",      Vector3(-22.51, -2.10, 13.0), Vector3(6.98, 4.30, 2.50), false)
	k.call("bx", "td.poche",      Vector3(-15.49, -2.10, 13.0), Vector3(6.98, 4.30, 2.50), false)
	for rz: float in [13.2, 15.0, 16.8]:
		for sx: float in [-21.4, -16.6]:
			k.call("bx", "td.andesite", Vector3(sx, 1.72, rz), Vector3(0.42, 2.54, 0.42), true)
			k.call("bx", "td.copper",   Vector3(sx, 2.20, rz), Vector3(0.48, 0.14, 0.48), false)
		k.call("bx", "td.andesite", Vector3(-20.31, 2.86, rz), Vector3(2.58, 0.24, 0.38), false)
		k.call("bx", "td.andesite", Vector3(-17.69, 2.86, rz), Vector3(2.58, 0.24, 0.38), false)
	for sx: float in [-21.1, -16.9]:
		k.call("cyl", "td.glow.god", Vector3(sx, 1.90, 15.0), 0.08, 0.38, 8, false)
	k.call("wall", "td.andesite", Vector3(-24.0, 0.4, 12.0), Vector3(-24.0, 0.4, 18.0), 11.4, 0.50, [])
	k.call("wall", "td.andesite", Vector3(-14.0, 0.4, 12.4), Vector3(-14.0, 0.4, 18.0),  4.2, 0.45, [
		{"u": 2.6, "w": 1.50, "y": -0.02, "h": 2.37, "orders": 1, "head": "flat"},  # z = 15.0 -> reagent_drum
	])
	k.call("wall", "td.andesite", Vector3(-8.0,  0.4, 12.0), Vector3(-8.0,  0.4, 22.0),  4.2, 0.45, [
		{"u": 3.0, "w": 1.35, "y": -0.02, "h": 2.27, "orders": 1, "head": "flat"},  # z = 15.0 -> backstage reagent_stair!
	])
	k.call("wall", "td.andesite", Vector3(-14.0, 0.4, 18.0), Vector3(-8.0,  0.4, 18.0),  4.2, 0.45, [])

	# ---- 4. THE 13.5 m GLAZED CELADON GRAFTING ROTUNDA (x in [-30, -10], z in [18, 38], y = +0.4..+13.9!)
	k.call("wall", "td.celadon", Vector3(-30.0, 0.4, 18.0), Vector3(-10.0, 0.4, 18.0), 13.5, 0.60, [
		{"u": 11.0, "w": 2.20, "y": -0.02, "h": 2.47, "orders": 1, "head": "point", "n": 36, "even": true},
		{"u":  4.8, "w": 1.60, "y": -0.02, "h": 2.42, "orders": 1, "head": "flat"},
	])
	k.call("wall", "td.celadon", Vector3(-30.0, 0.4, 38.0), Vector3(-10.0, 0.4, 38.0), 13.5, 0.65, [])
	# Solid wall-core section-cut plugs behind x=-19.0 cut plane (Shot 18: z=12, z=18, z=38 -> ZERO sky slits!)
	k.call("bx", "td.poche", Vector3(-19.08, 3.71, 12.0), Vector3(0.14,  1.72, 0.51), false)
	k.call("bx", "td.poche", Vector3(-19.08, 8.38, 18.0), Vector3(0.14, 10.94, 0.46), false)
	k.call("bx", "td.poche", Vector3(-19.08, 7.15, 38.0), Vector3(0.14, 13.40, 0.51), false)
	k.call("wall", "td.celadon", Vector3(-10.0, 0.4, 18.0), Vector3(-10.0, 0.4, 38.0), 13.5, 0.55, [
		{"u": 11.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point", "n": 36, "even": true},
	])
	k.call("wall", "td.celadon", Vector3(-30.0, 0.4, 18.0), Vector3(-30.0, 0.4, 38.0), 13.5, 0.55, [
		{"u":  5.0, "w": 3.20, "y": 7.90, "h": 2.80, "orders": 1, "head": "point", "n": 36, "even": true},
		{"u": 10.0, "w": 3.20, "y": 7.90, "h": 2.80, "orders": 1, "head": "point", "n": 36, "even": true},
		{"u": 15.0, "w": 3.20, "y": 7.90, "h": 2.80, "orders": 1, "head": "point", "n": 36, "even": true},
	])
	for gz: float in [23.0, 28.0, 33.0]:
		k.call("bx", "td.andesite.d", Vector3(-30.0, 7.95, gz), Vector3(0.46, 0.90, 3.16), true)
		k.call("bx", "td.copper",     Vector3(-30.0, 8.44, gz), Vector3(0.52, 0.08, 3.18), false)
		for mi in 4:
			k.call("bx", "td.copper", Vector3(-29.92, 9.55, gz - 1.15 + float(mi) * 0.76), Vector3(0.06, 2.18, 0.06), false)

	# 4 Stepped Octagonal Corner Squinch Buttresses giving the 13.5 m Grafting Rotunda a genuine octagonal drum!
	var r_cx := -20.0; var r_cz := 28.0
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var cx_sq := r_cx + sx * 8.65
			var cz_sq := r_cz + sz * 8.65
			k.call("bx", "td.celadon.d",  Vector3(cx_sq, 6.20, cz_sq), Vector3(2.10, 11.40, 2.10), true)
			k.call("bx", "td.andesite.d", Vector3(cx_sq - sx * 0.35, 1.05, cz_sq - sz * 0.35), Vector3(2.10, 1.25, 2.10), true)
			k.call("bx", "td.copper",     Vector3(cx_sq - sx * 0.42, 6.15, cz_sq - sz * 0.42), Vector3(1.56, 0.22, 1.56), false)
			k.call("bx", "td.copper",     Vector3(cx_sq - sx * 0.42, 11.20, cz_sq - sz * 0.42), Vector3(1.68, 0.28, 1.68), false)

	# 8 Sculpted Battered Stone Pilasters, GROUNDED Glowing Biogel Risers & Sleek Radial Dome Ribs!
	for i in 8:
		var a := float(i) * PI * 0.25 + PI * 0.125
		var px := r_cx + cos(a) * 9.0
		var pz := r_cz + sin(a) * 9.0
		k.call("bx", "td.andesite.d", Vector3(px, 1.00, pz), Vector3(1.22, 1.20, 1.22), true)
		k.call("bx", "td.celadon.d",  Vector3(px, 6.45, pz), Vector3(0.86, 9.80, 0.86), true)
		k.call("bx", "td.copper",     Vector3(px, 11.45, pz), Vector3(1.12, 0.36, 1.12), false)
		# GROUNDED vertical glowing emerald biogel riser pipes (y=0.40 -> 11.50 m, bolted copper floor flange!)
		if i % 2 == 0:
			var gx := r_cx + cos(a) * 8.28
			var gz := r_cz + sin(a) * 8.28
			k.call("cyl", "td.copper",      Vector3(gx, 0.48, gz), 0.24, 0.16, 12, true)   # bolted floor flange!
			k.call("cyl", "td.glow.biogel", Vector3(gx, 5.95, gz), 0.12, 11.10, 12, false) # floor 0.40 -> capital 11.50!
			for ry: float in [1.6, 4.4, 7.2, 10.0]:
				k.call("cyl", "td.copper", Vector3(gx, ry, gz), 0.17, 0.14, 12, false)
		# Clean horizontal stone-and-copper ceiling tie-brackets spanning from pilaster capitals to the oculus drum!
	# Continuous coffered ceiling cross-beams framing the circular copper oculus (split safely off x=-19.0!)
	for cz: float in [22.2, 33.8]:
		k.call("bx", "td.celadon.d", Vector3(-24.42, 11.62, cz), Vector3(10.60, 0.44, 0.56), false)
		k.call("bx", "td.celadon.d", Vector3(-14.58, 11.62, cz), Vector3( 8.60, 0.44, 0.56), false)
		k.call("bx", "td.copper",    Vector3(-24.42, 11.36, cz), Vector3(10.60, 0.08, 0.42), false)
		k.call("bx", "td.copper",    Vector3(-14.58, 11.36, cz), Vector3( 8.60, 0.08, 0.42), false)
	for cx: float in [-25.6, -14.4]:
		k.call("bx", "td.celadon.d", Vector3(cx, 11.62, r_cz), Vector3(0.56, 0.44, 19.2), false)
		k.call("bx", "td.copper",    Vector3(cx, 11.36, r_cz), Vector3(0.42, 0.08, 19.2), false)
	# Concentric floor inlay ring & four radial copper floor channels
	k.call("cyl", "td.copper",  Vector3(r_cx, 0.415, r_cz), 6.20, 0.020, 28, false)
	k.call("cyl", "td.celadon", Vector3(r_cx, 0.436, r_cz), 5.85, 0.016, 28, false)
	for s: float in [-1.0, 1.0]:
		k.call("bx", "td.copper", Vector3(r_cx + s * 7.55, 0.418, r_cz), Vector3(2.60, 0.020, 0.36), false)
		k.call("bx", "td.copper", Vector3(r_cx, 0.418, r_cz + s * 7.55), Vector3(0.36, 0.020, 2.60), false)
	# South-wall grand Radiating Eye bronze frieze & twin surgical credenzas
	k.call("bx", "td.andesite.d", Vector3(r_cx, 4.40, 37.55), Vector3(6.40, 5.20, 0.32), false)
	Parts.rayed_eye(k, Vector3(r_cx, 5.20, 37.30), "z", 1.35, false, -1.0)
	for sx: float in [-25.8, -14.2]:
		k.call("bx", "td.andesite.d", Vector3(sx, 0.92, 35.6), Vector3(3.20, 1.02, 0.96), true)
		k.call("bx", "td.glaze",      Vector3(sx, 1.48, 35.6), Vector3(3.32, 0.12, 1.04), false)
		for vi in 4:
			var vx := sx - 1.05 + float(vi) * 0.70
			k.call("cyl", "td.glow.biogel" if vi % 2 == 0 else "td.glow.god", Vector3(vx, 1.88, 35.6), 0.14, 0.66, 10, false)
			k.call("cyl", "td.copper", Vector3(vx, 2.24, 35.6), 0.17, 0.08, 10, false)

	# Split Rotunda ceiling drum, roof & exterior stepped dome cupola cleanly across x=-19.01/-18.99 (solid Shot 18!)
	# West half: [-29.8, -19.01] (cx=-24.405, sx=10.79); East half: [-18.99, -10.2] (cx=-14.595, sx=8.79)
	k.call("bx", "td.celadon.d", Vector3(-24.405, 12.18, r_cz), Vector3(10.79, 0.56, 19.6), true)
	k.call("bx", "td.celadon.d", Vector3(-14.595, 12.18, r_cz), Vector3( 8.79, 0.56, 19.6), true)
	k.call("bx", "td.celadon.d", Vector3(-19.00,  12.66, r_cz), Vector3( 0.50, 0.20, 19.6), false) # LookAudit seam cap!
	k.call("cyl", "td.copper",   Vector3(r_cx, 12.03, r_cz), 5.30, 0.36, 24, false)
	k.call("cyl", "td.anc.white",Vector3(r_cx, 12.92, r_cz), 4.55, 1.05, 24, false)
	k.call("cyl", "td.glow.god", Vector3(r_cx, 12.36, r_cz), 3.45, 0.18, 24, false)
	# Outer roof slab & stepped celadon-and-copper cupola split cleanly across x=-19.02/-18.98!
	k.call("bx", "td.shumar.d",  Vector3(-24.71, 14.22, r_cz), Vector3(11.38, 0.60, 20.8), true)
	k.call("bx", "td.shumar.d",  Vector3(-14.29, 14.22, r_cz), Vector3( 9.38, 0.60, 20.8), true)
	k.call("bx", "td.celadon.d", Vector3(-23.21, 15.08, r_cz), Vector3( 8.38, 1.10, 14.2), false)
	k.call("bx", "td.celadon.d", Vector3(-15.79, 15.08, r_cz), Vector3( 6.38, 1.10, 14.2), false)
	k.call("bx", "td.copper",    Vector3(-21.71, 16.05, r_cz), Vector3( 5.38, 0.84,  8.6), false)
	k.call("bx", "td.copper",    Vector3(-17.29, 16.05, r_cz), Vector3( 3.38, 0.84,  8.6), false)
	# Sculpted stepped copper cupola lantern & tapered gilt spire finial (strictly west of x=-19.0 cut!)
	var finial_prof: Array[Vector2] = [
		Vector2(0.88, 0.00), Vector2(0.82, 0.34), Vector2(0.56, 0.56),
		Vector2(0.32, 0.96), Vector2(0.42, 1.16), Vector2(0.18, 1.48), Vector2(0.03, 2.08),
	]
	k.call("lathe_at", "td.gilt", Vector2(r_cx, r_cz), finial_prof, 16, 16.48)
	k.call("cyl", "td.copper", Vector3(r_cx, 16.58, r_cz), 0.96, 0.24, 16, false)

	# CENTERPIECE: Sculpted Flesh-Shaper's Vat-Couch Rig (wired to KMods!)
	Parts.vat_couch_rig(k, Vector3(r_cx, 0.40, r_cz))

	# ---- 5. Amber Recovery Ward (x in [-10, -4], z in [22, 38], y = +0.40, h = 4.4)
	k.call("wall", "td.shumar", Vector3(-4.0,  0.4, 22.0), Vector3(-4.0, 0.4, 38.0), 4.4, 0.55, [
		{"u": 4.0, "w": 1.70, "y": -0.02, "h": 2.47, "orders": 1, "head": "flat"},
	])
	k.call("wall", "td.shumar", Vector3(-10.0, 0.4, 38.0), Vector3(-4.0, 0.4, 38.0), 4.4, 0.55, [])
	k.call("wall", "td.shumar", Vector3(-10.0, 0.4, 22.0), Vector3(-4.0, 0.4, 22.0), 4.4, 0.55, [])
	k.call("bx", "td.cedar",    Vector3(-6.85, 4.76, 30.0), Vector3(5.90, 0.22, 16.2), true)
	k.call("bx", "td.shumar.d", Vector3(-6.85, 5.12, 30.0), Vector3(6.10, 0.42, 16.6), true)
	k.call("bx", "td.rug",      Vector3(-7.2, 0.415, 29.0), Vector3(2.4, 0.024, 9.6), false)
	for cz: float in [26.5, 31.5]:
		k.call("bx", "td.cedar", Vector3(-5.5, 0.72, cz), Vector3(1.15, 0.58, 2.20), true)
		k.call("bx", "td.linen", Vector3(-5.5, 1.08, cz), Vector3(1.06, 0.14, 2.10), false)
	k.call("bx", "td.iron", Vector3(-7.4, 0.42, 35.4), Vector3(1.10, 0.04, 0.56), false)

	# ---- 6. Glassed Reagent Drum Bay (open copper flute cage around glowing biogel drum — ZERO opaque glass box!)
	var dx := -10.8; var dz := 14.8
	k.call("cyl", "td.andesite.d", Vector3(dx, 0.68, dz), 1.32, 0.56, 14, true)
	k.call("cyl", "td.glow.biogel",Vector3(dx, 2.10, dz), 0.88, 2.25, 16, true)
	k.call("cyl", "td.copper",     Vector3(dx, 3.32, dz), 1.24, 0.22, 14, false)
	for fi in 8:
		var a := float(fi) * TAU / 8.0
		k.call("cyl", "td.bronze.d", Vector3(dx + cos(a) * 1.08, 2.10, dz + sin(a) * 1.08), 0.045, 2.38, 6, false)
	for hy: float in [1.45, 2.15, 2.85]:
		k.call("cyl", "td.copper", Vector3(dx, hy, dz), 1.12, 0.07, 16, false)

	# ---- 7. Priests' Upper Switchback Stairwell & Observation Gallery
	k.call("wall", "td.shumar", Vector3(-34.0, 0.4, 12.0), Vector3(-34.0, 0.4, 38.0), 11.4, 0.65, [])
	k.call("wall", "td.shumar", Vector3(-34.0, 0.4, 38.0), Vector3(-30.0, 0.4, 38.0), 11.4, 0.65, [])
	k.call("wall", "td.shumar", Vector3(-34.0, 0.4, 18.0), Vector3(-30.0, 0.4, 18.0), 11.4, 0.50, [
		{"u": 2.0, "w": 1.60, "y": 7.08, "h": 2.47, "orders": 1, "head": "flat"},
	])
	k.call("bx", "td.celadon",    Vector3(-32.0,  7.25, 28.0), Vector3(4.2, 0.50, 20.0), true)
	k.call("bx", "td.shumar.d",   Vector3(-32.0, 11.95, 25.0), Vector3(4.8, 0.50, 26.8), true)
	k.call("bx", "td.shumar.d",   Vector3(-26.7, 11.95, 14.90),Vector3(5.8, 0.50,  6.6), true)
	# Solid corner pier sealing the x=-24.0, z=12.0 stair-wing wall-end against Shot 18's east-to-west cut!
	k.call("bx", "td.andesite.d", Vector3(-24.0,  6.12, 12.00),Vector3(0.68, 11.44, 0.74), true)
	k.call("stair_flight", "td.andesite", Vector3(-26.0, 0.40, 16.3), Vector3(-31.6, 3.95, 16.3), 2.10, 22)
	k.call("bx", "td.andesite.d", Vector3(-32.6, 1.97, 15.0), Vector3(2.20, 3.92, 5.40), true)
	k.call("stair_flight", "td.andesite", Vector3(-31.6, 3.95, 13.6), Vector3(-26.0, 7.50, 13.6), 2.10, 22)
	k.call("bx", "td.andesite",   Vector3(-25.1, 7.35, 15.0), Vector3(1.90, 0.30, 5.40), true)
	k.call("bx", "td.andesite.d", Vector3(-24.8, 3.80, 13.5), Vector3(0.85, 7.00, 1.50), true)
	k.call("bx", "td.andesite",   Vector3(-29.2, 7.35, 16.69),Vector3(8.60, 0.30, 2.58), true)
	Parts.sun_bench(k, Vector3(-32.4, 7.50, 28.0), 3.6, false)

	# ---- 8. Strict Tier 3 vs Tier 1 Lighting!
	z.call("lamp", Vector3(-19.0, 2.4, 15.0), Color(0.55, 0.78, 0.74), 1.2,  8.5, false)
	z.call("lamp", Vector3(r_cx, 11.4, r_cz), Color(0.45, 0.94, 0.96), 4.8, 22.0, false)
	z.call("lamp", Vector3(r_cx,  3.8, r_cz), Color(0.32, 0.94, 0.60), 3.4, 14.5, false)
	z.call("lamp", Vector3(r_cx,  5.4, r_cz - 6.0), Color(0.42, 0.88, 0.90), 2.0, 14.0, false)
	z.call("lamp", Vector3(r_cx,  5.4, r_cz + 6.0), Color(0.42, 0.88, 0.90), 2.0, 14.0, false)
	Parts.hanging_lamp(k, Vector3(-6.6, 3.4, 29.0), 4.65, "td.glow.fire")
	z.call("lamp", Vector3(-6.6, 3.0, 29.0), Color(1.00, 0.62, 0.24), 2.8,  6.8, false)
	z.call("lamp", Vector3(dx,   2.8, dz),   Color(0.30, 0.90, 0.46), 2.6, 10.5, false)
	z.call("lamp", Vector3(-32.0, 10.4, 28.0), Color(0.45, 0.86, 0.88), 1.8, 13.0, false)

	# ---- 9. Interactive Prompts (including LIVE Flesh-Shaper Grafting Interface!)
	z.call("u", "clinic_dromos_note", Vector3(-19.0, 1.5, 14.6), "Observe the compressed basalt dromos", func() -> void:
		host.call("note", "clinic_dromos_note")
	)
	z.call("u", "vat_couch_rig", Vector3(r_cx, 1.65, r_cz - 0.10), "Use Flesh-Shaper's Vat-Couch Rig (Install Bio-Grafts)", func() -> void:
		host.call("open_flesh_shaper")
	)
	z.call("u", "reagent_sightglass", Vector3(dx, 1.6, dz + 1.4), "Inspect the Glassed Reagent Drum Sight-Glass", func() -> void:
		host.call("action_check_reagent_drum")
	)
	z.call("u", "recovery_vent", Vector3(-7.4, 0.9, 34.8), "Kneel beside the Recovery Ward floor vent", func() -> void:
		host.call("note", "recovery_vent")
	)
	z.call("u", "obs_gallery_screen", Vector3(-30.8, 8.8, 28.0), "Peer down from the Ceremonial Observation Gallery", func() -> void:
		host.call("note", "obs_gallery_screen")
	)
