extends RefCounted
## ZONE IV: white_lily_annex — Order of the White Lily Sulfurous Cure Pool (raised celadon curb
## with visible submerged marble entry steps, framed pointed-arch lancet relief niches, timber
## corbels & illuminated herbarium lectern!) and Alabaster-Clad Herbal Infusion Dispensary
## (lathed apothecary flasks, prominent brass balance scale & layered hanging herb bundles!).

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. FLOOR SLABS AT y = +2.40 m (tight 4 mm split across Z = -5.02 -> seamless in 07, solid in 20!)
	k.call("bx", "mb.alabaster", Vector3(23.01, 1.90, -9.511), Vector3(21.98, 1.00, 8.978), true)   # North [-14.000,-5.022]
	k.call("bx", "mb.alabaster", Vector3(23.01, 1.90, -1.509), Vector3(21.98, 1.00, 7.018), true)   # South [-5.018,+2.000]
	k.call("bx", "mb.poche",     Vector3(23.01, 1.17, -9.515), Vector3(21.98, 0.44, 8.97), false)
	k.call("bx", "mb.poche",     Vector3(23.01, 1.17, -1.505), Vector3(21.98, 0.44, 7.01), false)
	k.call("bx", "mb.alabaster", Vector3(20.01, 1.90, -18.0),  Vector3(15.98, 1.00, 8.0), true)
	k.call("bx", "mb.poche",     Vector3(20.01, -2.51, -18.0), Vector3(15.98, 7.80, 8.0), false)
	k.call("bx", "mb.sinter",    Vector3(31.0,  0.95,  15.6), Vector3(6.0, 0.50, 20.8), true)
	k.call("bx", "mb.poche",     Vector3(31.0, -2.51,  14.0), Vector3(6.0, 6.40, 24.0), false)
	k.call("stair_flight", "mb.alabaster", Vector3(31.0, 1.20, 5.2), Vector3(31.0, 2.40, 2.1), 3.60, 8)
	k.call("bx", "mb.alabaster", Vector3(31.0,  2.15,   1.6), Vector3(5.8, 0.50,  1.2), true)

	# ---- 2. PERIMETER & INTERIOR WALLS (with smooth curved Timurid pointed arches!)
	k.call("wall", "mb.alabaster", Vector3(12.34, 2.4,  2.0), Vector3(28.0, 2.4, 2.0), 6.2, 0.55, [])
	k.call("wall", "mb.alabaster", Vector3(28.0, 2.4,  2.0), Vector3(34.0, 2.4, 2.0), 4.8, 0.55, [
		{"u": 3.0, "w": 1.80, "y": -0.02, "h": 2.62, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.alabaster", Vector3(12.34, 2.4, -14.0), Vector3(28.0, 2.4, -14.0), 6.2, 0.50, [
		{"u": 7.66, "w": 2.40, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.alabaster", Vector3(12.34, 2.4, -22.0), Vector3(28.0, 2.4, -22.0), 4.8, 0.60, [])
	k.call("wall", "mb.alabaster", Vector3(28.0, 2.4, -14.0), Vector3(34.0, 2.4, -14.0), 4.8, 0.55, [])
	k.call("wall", "mb.alabaster", Vector3(28.0, 2.4, -22.0), Vector3(28.0, 2.4, 2.0), 6.2, 0.50, [
		{"u":  4.0, "w": 1.50, "y": -0.02, "h": 2.37, "orders": 1, "head": "flat"},
		{"u": 16.0, "w": 1.80, "y": -0.02, "h": 2.57, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.sandstone", Vector3(33.85, 2.4, -14.0), Vector3(33.85, 2.4,  2.0), 4.8, 0.34, [])
	k.call("wall", "mb.sandstone", Vector3(33.85, 1.2,   2.0), Vector3(33.85, 1.2, 26.0), 6.0, 0.34, [])
	# Full-thickness section-cut poché plugs strictly behind Z = -5.02!
	k.call("bx", "mb.poche", Vector3(28.00, 6.75, -5.08), Vector3(0.46, 3.60, 0.14), false)
	k.call("bx", "mb.poche", Vector3(33.85, 4.80, -5.08), Vector3(0.32, 4.72, 0.14), false)

	# Split Ceilings & Celadon Roofs STRICTLY INSET AT x0 = +12.34 & Z = -5.03/-5.01!
	k.call("bx", "mb.alabaster", Vector3(20.17, 8.66, -9.515), Vector3(15.66, 0.44, 8.97), true)
	k.call("bx", "mb.alabaster", Vector3(20.17, 8.66, -1.505), Vector3(15.66, 0.44, 7.01), true)
	k.call("bx", "mb.poche",     Vector3(20.17, 8.95, -9.520), Vector3(15.56, 0.08, 8.90), false)
	k.call("bx", "mb.poche",     Vector3(20.17, 8.95, -1.500), Vector3(15.56, 0.08, 6.94), false)
	k.call("bx", "mb.celadon",   Vector3(20.17, 9.20, -9.515), Vector3(15.66, 0.36, 8.97), false)
	k.call("bx", "mb.celadon",   Vector3(20.17, 9.20, -1.505), Vector3(15.66, 0.36, 7.01), false)
	k.call("bx", "mb.alabaster", Vector3(31.00, 7.26, -9.515), Vector3( 6.00, 0.44, 8.97), true)
	k.call("bx", "mb.alabaster", Vector3(31.00, 7.26, -1.505), Vector3( 6.00, 0.44, 7.01), true)
	k.call("bx", "mb.poche",     Vector3(31.00, 7.53, -9.520), Vector3( 5.90, 0.08, 8.90), false)
	k.call("bx", "mb.celadon",   Vector3(31.00, 7.72, -9.515), Vector3( 6.00, 0.28, 8.97), false)
	k.call("bx", "mb.celadon",   Vector3(31.00, 7.72, -1.505), Vector3( 6.00, 0.28, 7.01), false)
	k.call("bx", "mb.alabaster", Vector3(20.17, 7.26, -18.0),  Vector3(15.66, 0.44, 8.20), true)
	k.call("bx", "mb.celadon",   Vector3(20.17, 7.66, -18.0),  Vector3(15.66, 0.36, 8.40), false)
	for pz: float in [6.0, 11.5, 17.5, 23.0]:
		k.call("cyl", "mb.sandstone", Vector3(28.0, 3.30, pz), 0.22, 4.20, 10, true)
	k.call("bx", "mb.cedar",   Vector3(30.80, 5.55, 14.0), Vector3(5.58, 0.32, 23.9), false)
	k.call("bx", "mb.celadon", Vector3(30.80, 5.84, 14.0), Vector3(5.72, 0.22, 24.3), false)

	# ---- 3. WHITE LILY SULFUROUS CURE POOL (tall raised celadon curb y=2.96 m + 3 clearly visible submerged marble steps!)
	k.call("bx", "mb.celadon", Vector3(20.00, 2.68, -10.10), Vector3(7.40, 0.56, 0.44), true)
	k.call("bx", "mb.celadon", Vector3(20.00, 2.68,  -1.90), Vector3(7.40, 0.56, 0.44), true)
	for side_x: float in [16.52, 23.48]:
		k.call("bx", "mb.celadon", Vector3(side_x, 2.68, -7.45), Vector3(0.44, 0.56, 4.84), true)
		k.call("bx", "mb.celadon", Vector3(side_x, 2.68, -3.55), Vector3(0.44, 0.56, 2.86), true)
	# Crisp white marble coping cap crowning the celadon curbs (y = 2.98 m -> 22 cm ABOVE recessed water!)
	k.call("bx", "mb.marble", Vector3(20.00, 2.98, -10.10), Vector3(7.48, 0.06, 0.50), false)
	k.call("bx", "mb.marble", Vector3(20.00, 2.98,  -1.90), Vector3(7.48, 0.06, 0.50), false)
	for side_x: float in [16.52, 23.48]:
		k.call("bx", "mb.marble", Vector3(side_x, 2.98, -7.45), Vector3(0.50, 0.06, 4.84), false)
		k.call("bx", "mb.marble", Vector3(side_x, 2.98, -3.55), Vector3(0.50, 0.06, 2.86), false)
	# Deep recessed tiled basin floor + 3 crisp stepped white marble entry stairs descending INTO translucent cure water!
	k.call("bx", "mb.celadon",    Vector3(20.00, 2.45, -7.45), Vector3(6.52, 0.06, 4.84), false)
	k.call("bx", "mb.celadon",    Vector3(20.00, 2.45, -3.55), Vector3(6.52, 0.06, 2.88), false)
	k.call("bx", "mb.marble",     Vector3(17.04, 2.80, -3.40), Vector3(0.54, 0.14, 2.10), false)  # step 1 breaking surface!
	k.call("bx", "mb.marble",     Vector3(17.54, 2.66, -3.40), Vector3(0.50, 0.14, 2.10), false)  # step 2 submerged
	k.call("bx", "mb.marble",     Vector3(18.02, 2.53, -3.40), Vector3(0.46, 0.10, 2.10), false)  # step 3 submerged
	k.call("bx", "mb.water.cure", Vector3(20.00, 2.75, -7.446), Vector3(6.52, 0.06, 4.848), false)
	k.call("bx", "mb.water.cure", Vector3(20.00, 2.75, -3.569), Vector3(6.52, 0.06, 2.898), false)

	# Carved celadon dado (interrupted cleanly around north archway x=[18.7,21.3] -> ZERO Z-fighting specks!)
	k.call("bx", "mb.celadon", Vector3(15.60, 3.05, -13.68), Vector3(6.10, 1.26, 0.08), false)
	k.call("bx", "mb.celadon", Vector3(24.40, 3.05, -13.68), Vector3(6.10, 1.26, 0.08), false)
	k.call("bx", "mb.celadon", Vector3(20.04, 3.05,   1.66), Vector3(14.8, 1.26, 0.08), false)
	# Framed pointed-arch alabaster & celadon surround framing the north Cloister archway cleanly!
	for jx_n: float in [18.66, 21.34]:
		k.call("bx", "mb.celadon", Vector3(jx_n, 4.00, -13.66), Vector3(0.24, 3.16, 0.14), false)
	k.call("vault_arch", "mb.celadon", Vector3(18.66, 0.0, -13.66), Vector3(21.34, 0.0, -13.66), 4.78, 5.42, 0.14, 8)
	# Continuous perimeter cedar wall-plate beam & matching dark cedar corbels (ZERO jutting white blocks!)
	k.call("bx", "mb.cedar", Vector3(20.04, 8.30, -13.62), Vector3(15.36, 0.28, 0.24), false)
	k.call("bx", "mb.cedar", Vector3(20.04, 8.30,   1.62), Vector3(15.36, 0.28, 0.24), false)
	k.call("bx", "mb.cedar", Vector3(12.48, 8.30,  -9.38), Vector3( 0.24, 0.28, 8.68), false)
	k.call("bx", "mb.cedar", Vector3(12.48, 8.30,  -1.66), Vector3( 0.24, 0.28, 6.68), false)
	k.call("bx", "mb.cedar", Vector3(27.62, 8.30,  -9.38), Vector3( 0.24, 0.28, 8.68), false)
	k.call("bx", "mb.cedar", Vector3(27.62, 8.30,  -1.66), Vector3( 0.24, 0.28, 6.68), false)
	for cz_b: float in [-10.8, -6.0, -1.2]:
		k.call("bx", "mb.cedar", Vector3(20.04, 8.32, cz_b), Vector3(15.40, 0.28, 0.34), false)
		k.call("bx", "mb.cedar", Vector3(12.56, 8.06, cz_b), Vector3( 0.34, 0.28, 0.32), false)
		k.call("bx", "mb.cedar", Vector3(27.52, 8.06, cz_b), Vector3( 0.34, 0.28, 0.32), false)
	# 4 Alabaster columns + FRAMED POINTED-ARCH LANCET RELIEF NICHES on north wall (replaces flat grey rectangles!)
	for bx_l: float in [15.0, 25.0]:
		k.call("cyl", "mb.alabaster", Vector3(bx_l, 5.40, -10.8), 0.28, 6.00, 12, true)
		k.call("cyl", "mb.alabaster", Vector3(bx_l, 5.40,  -1.2), 0.28, 6.00, 12, true)
		k.call("cyl", "mb.celadon",   Vector3(bx_l, 8.10, -10.8), 0.38, 0.26, 12, false)
		k.call("cyl", "mb.celadon",   Vector3(bx_l, 8.10,  -1.2), 0.38, 0.26, 12, false)
		k.call("bx",  "mb.cedar",     Vector3(bx_l, 8.20, -9.38), Vector3(0.32, 0.24, 8.68), false)
		k.call("bx",  "mb.cedar",     Vector3(bx_l, 8.20, -1.66), Vector3(0.32, 0.24, 6.68), false)
		# Ornate framed White Lily pointed-arch alabaster relief niche with glowing ivory core & lotus sill!
		k.call("bx",  "mb.celadon",   Vector3(bx_l, 5.85, -13.64), Vector3(1.58, 3.20, 0.10), false)
		k.call("bx",  "mb.glow.lily", Vector3(bx_l, 5.85, -13.56), Vector3(1.16, 2.66, 0.05), false)
		k.call("vault_arch", "mb.celadon", Vector3(bx_l - 0.60, 0.0, -13.52), Vector3(bx_l + 0.60, 0.0, -13.52), 6.55, 7.12, 0.10, 6)
		k.call("bx",  "mb.gilt",      Vector3(bx_l, 5.85, -13.52), Vector3(0.05, 2.64, 0.04), false)
		k.call("bx",  "mb.gilt",      Vector3(bx_l, 5.85, -13.52), Vector3(1.14, 0.05, 0.04), false)
	Parts.wall_sconce(k, Vector3(12.38, 5.4,  -3.2), Vector3( 1, 0, 0), "mb.glow.lily")
	Parts.wall_sconce(k, Vector3(12.38, 5.4,  -9.2), Vector3( 1, 0, 0), "mb.glow.lily")
	Parts.wall_sconce(k, Vector3(27.68, 5.4,  -9.2), Vector3(-1, 0, 0), "mb.glow.lily")
	Parts.wall_sconce(k, Vector3(27.68, 5.4,  -2.8), Vector3(-1, 0, 0), "mb.glow.lily")
	# Sculpted Pedestal Herbarium Lectern with open cream illuminated scroll, gilded clasps & red wax seal!
	k.call("bx",  "mb.sandstone", Vector3(15.0, 2.52, -2.5), Vector3(0.92, 0.24, 0.82), true)
	k.call("cyl", "mb.cedar",     Vector3(15.0, 3.04, -2.5), 0.22, 0.86, 10, true)
	k.call("bx",  "mb.rosewood",  Vector3(15.0, 3.54, -2.5), Vector3(0.88, 0.14, 0.68), false)
	k.call("bx",  "mb.gilt",      Vector3(15.0, 3.63, -2.5), Vector3(0.76, 0.04, 0.56), false)   # gilded scroll border
	k.call("bx",  "mb.linen",     Vector3(15.0, 3.67, -2.5), Vector3(0.68, 0.04, 0.48), false)   # open cream parchment pages!
	k.call("bx",  "mb.rosewood",  Vector3(15.0, 3.70, -2.5), Vector3(0.04, 0.03, 0.48), false)   # central book spine
	k.call("cyl", "mb.silk.red",  Vector3(15.20, 3.70, -2.36), 0.055, 0.025, 10, false)          # scarlet wax petition seal!
	k.call("cyl", "mb.brass",     Vector3(15.36, 3.68, -2.72), 0.06, 0.14, 8, false)             # inkwell

	# ---- 4. ALABASTER-CLAD APOTHECARY DISPENSARY (x:[28,34], z:[-14,2] — Shot 08 Showcase!)
	Parts.herbal_alembic(k, Vector3(31.8, 2.40, -10.2), z, lmask)
	# Exterior celadon blind-arch frieze panels enriching the broad white south alabaster facade (Shots 03 & 04!)
	for sx_e: float in [16.2, 20.0, 23.8]:
		k.call("bx", "mb.celadon", Vector3(sx_e, 5.10, 2.30), Vector3(2.50, 3.60, 0.08), false)
		k.call("bx", "mb.alabaster", Vector3(sx_e, 5.10, 2.35), Vector3(2.04, 3.12, 0.05), false)
		k.call("vault_arch", "mb.celadon", Vector3(sx_e - 1.08, 0.0, 2.38), Vector3(sx_e + 1.08, 0.0, 2.38), 5.85, 6.60, 0.08, 6)
	# Tight 4 mm split white alabaster interior cladding on east wall (0 beige gap above cabinet in Shot 08!)
	k.call("bx", "mb.alabaster", Vector3(33.62, 4.74, -9.511), Vector3(0.08, 4.66, 8.978), false)
	k.call("bx", "mb.alabaster", Vector3(33.62, 4.74, -1.509), Vector3(0.08, 4.66, 7.018), false)
	k.call("bx", "mb.celadon",   Vector3(33.54, 3.05, -6.00),  Vector3(0.06, 1.26, 14.8), false)
	k.call("bx", "mb.celadon",   Vector3(28.32, 3.05, -10.20), Vector3(0.08, 1.26, 6.4), false)
	# Continuous dark-cedar perimeter wall-plate cornice beams framing Apothecary ceiling-wall junction cleanly!
	k.call("bx", "mb.cedar", Vector3(28.36, 6.92, -9.511), Vector3(0.24, 0.24, 8.96), false)
	k.call("bx", "mb.cedar", Vector3(28.36, 6.92, -1.509), Vector3(0.24, 0.24, 6.96), false)
	k.call("bx", "mb.cedar", Vector3(33.46, 6.92, -9.511), Vector3(0.24, 0.24, 8.96), false)
	k.call("bx", "mb.cedar", Vector3(33.46, 6.92, -1.509), Vector3(0.24, 0.24, 6.96), false)
	k.call("bx", "mb.cedar", Vector3(30.91, 6.92, -13.62), Vector3(5.30, 0.24, 0.24), false)
	# Overhead dark cedar crossbeams supported on BOTH walls by carved wall corbel brackets + 12 botanical bundles!
	for az_b: float in [-12.0, -8.6, -4.4, -1.0]:
		k.call("bx", "mb.cedar", Vector3(30.91, 6.92, az_b), Vector3(5.34, 0.24, 0.26), false)
		k.call("bx", "mb.cedar", Vector3(28.48, 6.68, az_b), Vector3(0.38, 0.26, 0.28), false)   # west wall corbel
		k.call("bx", "mb.cedar", Vector3(33.34, 6.68, az_b), Vector3(0.38, 0.26, 0.28), false)   # east wall corbel
		if az_b <= -6.0:
			for hx_off: float in [-1.38, 0.0, 1.38]:
				k.call("cyl", "mb.copper", Vector3(30.91 + hx_off, 6.56, az_b), 0.022, 0.48, 6, false)
				var hmat := "mb.leaf" if int(absf(hx_off * 10.0) + absf(az_b)) % 2 == 0 else "mb.silk.gold"
				var herb_p: Array[Vector2] = [Vector2(0.04, 0.0), Vector2(0.18, 0.14), Vector2(0.12, 0.26), Vector2(0.15, 0.38), Vector2(0.04, 0.50)]
				k.call("lathe_at", hmat, Vector2(30.91 + hx_off, az_b), herb_p, 8, 5.92)
				k.call("cyl", "mb.canvas", Vector3(30.91 + hx_off, 6.38, az_b), 0.055, 0.05, 8, false)
	# Tall Compartmentalized East-Wall Apothecary Cabinet with LATHED NECKED APOTHECARY FLASKS & JARS!
	# Recessed backing panel (x=33.32, sx=0.40 -> front at 33.12) leaves full open shelf alcoves for ALL 27 lathed flasks!
	k.call("bx", "mb.cedar", Vector3(33.32, 4.10, -3.70), Vector3(0.40, 3.40, 6.20), true)
	k.call("bx", "mb.cedar", Vector3(32.94, 2.90, -3.70), Vector3(0.54, 1.00, 6.12), true)   # lower drawer carcass
	for sh_y: float in [3.42, 4.28, 5.14]:
		k.call("bx", "mb.rosewood", Vector3(32.88, sh_y, -3.70), Vector3(0.64, 0.08, 6.04), false)
	for dv_z: float in [-6.70, -4.70, -2.70, -0.70]:
		k.call("bx", "mb.rosewood", Vector3(32.88, 4.10, dv_z), Vector3(0.68, 3.36, 0.10), false)
	for dr_i in 6:
		var dz := -6.20 + float(dr_i) * 0.98
		k.call("bx",  "mb.mahogany", Vector3(32.64, 2.92, dz), Vector3(0.08, 0.52, 0.80), false)
		k.call("cyl", "mb.brass",    Vector3(32.56, 2.92, dz), 0.045, 0.06, 8, false)
	var jar_mats: Array[String] = ["mb.celadon", "mb.jade", "mb.brass", "mb.copper", "mb.terra", "mb.alabaster"]
	var flask_p: Array[Vector2] = [Vector2(0.08, 0.0), Vector2(0.13, 0.12), Vector2(0.11, 0.24), Vector2(0.048, 0.31), Vector2(0.06, 0.38)]
	var amphora_p: Array[Vector2] = [Vector2(0.075, 0.0), Vector2(0.14, 0.16), Vector2(0.115, 0.30), Vector2(0.052, 0.39), Vector2(0.068, 0.46)]
	for ji in 11:
		var jz := -6.30 + float(ji) * 0.52
		var m1: String = jar_mats[ji % jar_mats.size()]
		var m2: String = jar_mats[(ji + 2) % jar_mats.size()]
		var m3: String = jar_mats[(ji + 4) % jar_mats.size()]
		k.call("lathe_at", m1, Vector2(32.80, jz), flask_p if ji % 2 == 0 else amphora_p, 10, 3.46)
		k.call("lathe_at", m2, Vector2(32.80, jz), amphora_p if ji % 2 == 0 else flask_p, 10, 4.32)
		if ji % 2 == 0:
			k.call("lathe_at", m3, Vector2(32.80, jz), amphora_p, 10, 5.18)
	# Expanded Compounding Bench with Prominent Sculpted Brass Apothecary Balance Scale & Mortars!
	k.call("bx",  "mb.cedar",     Vector3(29.2, 2.86, -9.2), Vector3(1.18, 0.92, 2.60), true)
	k.call("bx",  "mb.marble",    Vector3(29.2, 3.36, -9.2), Vector3(1.26, 0.08, 2.68), false)
	k.call("cyl", "mb.alabaster", Vector3(29.2, 3.52, -8.2), 0.17, 0.24, 10, false)
	k.call("cyl", "mb.rosewood",  Vector3(29.26, 3.68, -8.18), 0.035, 0.28, 6, false)
	k.call("cyl", "mb.celadon",   Vector3(29.2, 3.54, -10.1), 0.15, 0.26, 10, false)
	k.call("cyl", "mb.silk.gold", Vector3(29.2, 3.68, -10.1), 0.11, 0.05, 8, false)
	# Large Prominent Brass Balance Scale silhouetted cleanly on compounding bench!
	k.call("cyl", "mb.brass", Vector3(29.2, 3.46, -9.15), 0.18, 0.10, 12, false)
	k.call("cyl", "mb.brass", Vector3(29.2, 3.92, -9.15), 0.038, 0.88, 10, false)
	k.call("bx",  "mb.gilt",  Vector3(29.2, 4.32, -9.15), Vector3(0.05, 0.05, 0.86), false)
	for sz_sc: float in [-0.38, 0.38]:
		k.call("cyl", "mb.brass", Vector3(29.2, 4.06, -9.15 + sz_sc), 0.015, 0.48, 6, false)
		k.call("cyl", "mb.gilt",  Vector3(29.2, 3.80, -9.15 + sz_sc), 0.14, 0.05, 12, false)
	k.call("bx", "mb.linen", Vector3(29.3, 3.43, -8.62), Vector3(0.46, 0.04, 0.34), false)
	Parts.wall_sconce(k, Vector3(31.0, 5.2, -13.66), Vector3(0, 0, 1), "mb.glow.lily")
	Parts.wall_sconce(k, Vector3(28.32, 5.2, -9.20), Vector3(1, 0, 0), "mb.glow.lily")
	k.call("bx", "mb.cedar",   Vector3(29.8, 2.74, -12.4), Vector3(1.24, 0.66, 0.74), true)
	k.call("bx", "mb.brass",   Vector3(29.8, 3.10, -12.4), Vector3(1.28, 0.06, 0.78), false)

	# ---- 5. QUIET CONSULTATION CLOISTER (x:[12,28], z:[-22,-14])
	Parts.cushioned_bench(k, Vector3(16.5, 2.40, -17.5), 2.5, "x", "mb.linen", -1.0)
	Parts.cushioned_bench(k, Vector3(20.0, 2.40, -17.5), 2.5, "x", "mb.linen", -1.0)
	Parts.cushioned_bench(k, Vector3(23.5, 2.40, -17.5), 2.5, "x", "mb.linen", -1.0)
	Parts.hanging_lantern(k, Vector3(20.0, 6.4, -6.0),  8.44, "mb.glow.lily")
	Parts.hanging_lantern(k, Vector3(15.5, 6.4, -6.0),  8.44, "mb.glow.lily")
	Parts.hanging_lantern(k, Vector3(24.5, 6.4, -6.0),  8.44, "mb.glow.lily")
	Parts.hanging_lantern(k, Vector3(20.0, 5.6,-18.0),  7.04, "mb.glow.lily")
	Parts.hanging_lantern(k, Vector3(31.0, 5.6, -6.0),  7.04, "mb.glow.lily")

	# ---- 6. Calm Cool-White Alabaster & Pale-Sage Lighting (6 lamps <= budget!)
	z.call("lamp", Vector3(20.0, 6.2, -6.0),  Color(0.88, 0.96, 0.91), 2.6, 18.0, false)
	z.call("lamp", Vector3(20.0, 3.6, -6.0),  Color(0.56, 0.90, 0.74), 2.4, 13.0, false)
	z.call("lamp", Vector3(30.8, 5.4, -5.8),  Color(0.95, 0.92, 0.84), 2.4, 13.0, false)
	z.call("lamp", Vector3(31.0, 3.8, -10.2), Color(1.00, 0.62, 0.24), 1.8,  8.5, false)
	z.call("lamp", Vector3(20.0, 5.4,-18.0),  Color(0.90, 0.94, 0.90), 2.3, 14.0, false)
	z.call("lamp", Vector3(31.0, 4.4, 14.0),  Color(0.96, 0.92, 0.80), 2.0, 14.0, false)

	# ---- 7. Interactive Prompts (Gadgets #9 & #10 + Chest #2)
	z.call("u", "cure_pool_petition", Vector3(15.2, 3.7, -2.5), "Read White Lily Cure Pool & Formal Petition Scroll", func() -> void:
		host.call("action_cure_petition")
	)
	z.call("u", "herbal_alembic", Vector3(31.0, 3.6, -10.2), "Distill Sky-Poppy & Camomile Cure Salts at Alembic", func() -> void:
		host.call("action_herbal_alembic")
	)
	z.call("u", "chest_dispensary", Vector3(29.8, 3.2, -11.6), "Open White Lily Apothecary Chest", func() -> void:
		host.call("open_chest", "chest_dispensary")
	, "store")
