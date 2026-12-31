extends RefCounted
## ZONE III: grand_hammam — 14.5 m Octagonal Grand Public Hammam with TRUE OPEN DOUBLE-SHELL
## COFFERED GOLDEN INTERIOR DOME VAULT (y = 14.5..22.9 m), Back-Illuminated Clerestory Lancets,
## Fluted Travertine Columns with Stepped Muqarnas Capitals, Carved Cream Marble Pool Coping Ring
## Enclosing Recessed Translucent Emerald Water & Truly Submerged Backlit Under-Pool Glass Eye,
## Articulated Blind-Arched Timurid Exterior Facades, Recessed Wall Iwans, Prominent Kurna Basins,
## Hot Caldarium, Cold Plunge, and Tepidarium!

const Parts := preload("res://maiti_bathhouse/mb_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var h_cx := 0.0; var h_cz := -8.0

	# ---- 1. FOUR-QUADRANT SPLIT FLOOR SLABS AT y = +2.40 m (strictly clear of X=0.0 AND Z=-5.02!)
	for sx: Array in [[-6.0025, 11.995], [6.0025, 11.995]]:
		for sz: Array in [[-11.5125, 12.975], [-1.5075, 7.015]]:
			k.call("bx", "mb.marble", Vector3(float(sx[0]), 1.90, float(sz[0])), Vector3(float(sx[1]), 1.00, float(sz[1])), true)
			k.call("bx", "mb.poche",  Vector3(float(sx[0]), 1.27, float(sz[0])), Vector3(float(sx[1]), 0.24, float(sz[1])), false)

	# ---- 1B. P0-2 FIX: CARVED CREAM MARBLE RAISED COPING CURB RING (y=2.40..2.94 m) ENCLOSING
	#          RECESSED TRANSLUCENT EMERALD MINERAL POOL (y=2.76 m) & SUBMERGED BACKLIT GLASS EYE (y=2.48 m)!
	# Open 24-sided carved cream travertine & marble pool coping curb (r_out=5.76, r_in=5.20, height 0.54 m -> y=2.94!)
	var curb_prof: Array[Vector2] = [
		Vector2(5.78, 0.00), Vector2(5.78, 0.46), Vector2(5.84, 0.52),
		Vector2(5.20, 0.54), Vector2(5.16, 0.46), Vector2(5.16, 0.02),
	]
	k.call("lathe_at", "mb.trav", Vector2(h_cx, h_cz), curb_prof, 24, 2.40, false, false)
	# Invisible solid cylinder collider matching the raised coping outer rim so walkers stay on dry floor (insides=0!)
	k.call("sol_cyl", Vector3(h_cx, 2.74, h_cz), 5.84, 0.70)
	# Deep turquoise kashi tiled basin floor strictly inside the curb (y=2.445..2.495) + submerged travertine wading step!
	k.call("cyl", "mb.kashi",      Vector3(h_cx, 2.47, h_cz), 5.18, 0.05, 24, false)
	k.call("cyl", "mb.trav",       Vector3(h_cx, 2.54, h_cz), 3.96, 0.08, 24, false)
	# TRULY SUBMERGED Backlit Turquoise Under-Pool Glass Eye recessed ON THE POOL FLOOR (y = 2.49..2.55 < water 2.76 m!)
	k.call("cyl", "mb.brass",      Vector3(h_cx, 2.51, h_cz + 3.95), 1.06, 0.06, 18, false)
	k.call("cyl", "mb.glow.eye",   Vector3(h_cx, 2.53, h_cz + 3.95), 0.88, 0.05, 18, false)
	# Translucent Glossy Emerald Mineral Water surface recessed 18 cm BELOW the carved marble coping rim!
	k.call("cyl", "mb.water.pool", Vector3(h_cx, 2.76, h_cz), 5.20, 0.05, 24, false)
	# CENTERPIECE: Heated Gold-Veined Travertine *Göbek Taşı* Navel-Stone!
	Parts.gobek_tasi(k, Vector3(h_cx, 2.40, h_cz))

	# ---- 2. PERIMETER WALLS OF THE 14.5 m GRAND OCTAGONAL HAMMAM (with smooth curved Timurid pointed arches!)
	k.call("wall", "mb.turq", Vector3(-12.0, 2.4, 2.0), Vector3(12.0, 2.4, 2.0), 14.5, 0.65, [
		{"u":  3.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point"},
		{"u": 12.0, "w": 2.60, "y": -0.02, "h": 2.57, "orders": 1, "head": "point"},
		{"u": 21.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.turq", Vector3(-12.0, 2.4, -18.0), Vector3(12.0, 2.4, -18.0), 14.5, 0.65, [
		{"u": 12.0, "w": 2.60, "y": -0.02, "h": 2.82, "orders": 1, "head": "point"},
	])
	k.call("wall", "mb.turq", Vector3(-12.0, 2.4, -18.0), Vector3(-12.0, 2.4, 2.0), 14.5, 0.65, [])
	k.call("wall", "mb.turq", Vector3( 12.0, 2.4, -18.0), Vector3( 12.0, 2.4, 2.0), 14.5, 0.65, [
		{"u": 12.0, "w": 2.40, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	# Full-thickness wall-core section-cut poché plugs behind BOTH X=0.0 (Shot 19) AND Z=-5.02 (Shot 20)!
	k.call("bx", "mb.poche", Vector3(-0.10, 10.95,   2.0), Vector3(0.14, 11.75, 0.62), false)
	k.call("bx", "mb.poche", Vector3(-0.10, 11.10, -18.0), Vector3(0.14, 11.50, 0.62), false)
	k.call("bx", "mb.poche", Vector3(-12.0,  9.65,  -5.12), Vector3(0.62, 14.36, 0.14), false)
	k.call("bx", "mb.poche", Vector3( 12.0, 11.30,  -5.12), Vector3(0.62, 11.10, 0.14), false)

	# ---- 2B. MONUMENTAL ARTICULATED BLIND-ARCHED TIMURID EXTERIOR FACADES & CORNER TURRETS!
	k.call("bx", "mb.sandstone", Vector3(-12.00, 10.00, -18.00), Vector3(0.92, 15.20, 0.92), false)
	k.call("bx", "mb.sandstone", Vector3( 12.00, 10.00, -18.00), Vector3(0.92, 15.20, 0.92), false)
	k.call("bx", "mb.sandstone", Vector3(-11.88, 15.10,   2.04), Vector3(0.88,  4.90, 0.88), false)
	k.call("bx", "mb.sandstone", Vector3( 12.00, 12.60,   2.00), Vector3(0.92, 10.00, 0.92), false)
	# Crown all 4 corner quoin piers with slender octagonal turquoise & gilt corner turret pinnacles (breaks boxy skyline!)
	for cx_t: float in [-12.0, 12.0]:
		for cz_t: float in [-18.0, 2.0]:
			k.call("cyl", "mb.sandstone", Vector3(cx_t, 18.05, cz_t), 0.56, 1.40, 8, false)
			k.call("cyl", "mb.verdigris", Vector3(cx_t, 19.05, cz_t), 0.48, 0.68, 8, false)
			k.call("cyl", "mb.gilt",      Vector3(cx_t, 19.64, cz_t), 0.08, 0.54, 8, false)
	# Exterior sandstone vertical pilasters + CURVED POINTED BLIND ARCHES between EVERY bay on South/North/West/East!
	for px_e: float in [-8.0, -4.0, 4.0, 8.0]:
		k.call("bx", "mb.sandstone", Vector3(px_e, 12.40,   2.44), Vector3(0.72, 9.60, 0.24), false)
		k.call("bx", "mb.gilt",      Vector3(px_e, 17.05,   2.48), Vector3(0.86, 0.22, 0.30), false)
		k.call("bx", "mb.sandstone", Vector3(px_e, 12.40, -18.44), Vector3(0.72, 9.60, 0.24), false)
		k.call("bx", "mb.gilt",      Vector3(px_e, 17.05, -18.48), Vector3(0.86, 0.22, 0.30), false)
	# Sculpted pointed blind arches crowning each exterior facade bay on South (+Z) & West (-X, Shot 14!)
	for bay_s: Array in [[-11.6, -8.3], [-7.7, -4.3], [-3.7, 3.7], [4.3, 7.7], [8.3, 11.6]]:
		k.call("vault_arch", "mb.sandstone", Vector3(float(bay_s[0]), 0.0, 2.44), Vector3(float(bay_s[1]), 0.0, 2.44), 15.05, 16.65, 0.22, 8)
		k.call("vault_arch", "mb.sandstone", Vector3(float(bay_s[0]), 0.0, -18.44), Vector3(float(bay_s[1]), 0.0, -18.44), 15.05, 16.65, 0.22, 8)
	for pz_e: float in [-14.0, -10.0, -6.0, -2.0]:
		k.call("bx", "mb.sandstone", Vector3(-12.42, 15.00, pz_e), Vector3(0.24, 4.40, 0.72), false)
		k.call("bx", "mb.gilt",      Vector3(-12.46, 17.05, pz_e), Vector3(0.30, 0.22, 0.86), false)
		k.call("bx", "mb.sandstone", Vector3( 12.42, 13.40, pz_e), Vector3(0.24, 7.60, 0.72), false)
		k.call("bx", "mb.gilt",      Vector3( 12.46, 17.05, pz_e), Vector3(0.30, 0.22, 0.86), false)
	for bay_w: Array in [[-17.6, -14.3], [-13.7, -10.3], [-9.7, -6.3], [-5.7, -2.3], [-1.7, 1.6]]:
		k.call("vault_arch", "mb.sandstone", Vector3(-12.42, 0.0, float(bay_w[0])), Vector3(-12.42, 0.0, float(bay_w[1])), 15.10, 16.65, 0.22, 8)
		k.call("vault_arch", "mb.sandstone", Vector3( 12.42, 0.0, float(bay_w[0])), Vector3( 12.42, 0.0, float(bay_w[1])), 15.10, 16.65, 0.22, 8)
	for sx_c: Array in [[-6.01, 11.98], [6.01, 11.98]]:
		k.call("bx", "mb.sandstone", Vector3(float(sx_c[0]), 12.85,   2.40), Vector3(float(sx_c[1]), 0.32, 0.20), false)
		k.call("bx", "mb.gilt",      Vector3(float(sx_c[0]), 17.30,   2.22), Vector3(float(sx_c[1]), 0.26, 0.28), false)
		k.call("bx", "mb.gilt",      Vector3(float(sx_c[0]), 17.30, -18.22), Vector3(float(sx_c[1]), 0.26, 0.28), false)
	for sz_c: Array in [[-11.52, 12.96], [-1.50, 7.00]]:
		k.call("bx", "mb.gilt",      Vector3(-12.22, 17.30, float(sz_c[0])), Vector3(0.28, 0.26, float(sz_c[1])), false)
		k.call("bx", "mb.gilt",      Vector3( 12.22, 17.30, float(sz_c[0])), Vector3(0.28, 0.26, float(sz_c[1])), false)
	for mx_i in range(-10, 11, 2):
		if mx_i == 0:
			continue
		k.call("bx", "mb.sandstone", Vector3(float(mx_i), 17.64,   2.16), Vector3(0.92, 0.52, 0.38), false)
		k.call("bx", "mb.turq",      Vector3(float(mx_i), 17.98,   2.16), Vector3(0.54, 0.24, 0.32), false)
		k.call("bx", "mb.sandstone", Vector3(float(mx_i), 17.64, -18.16), Vector3(0.92, 0.52, 0.38), false)
		k.call("bx", "mb.turq",      Vector3(float(mx_i), 17.98, -18.16), Vector3(0.54, 0.24, 0.32), false)
	for mz_i in range(-16, 1, 2):
		if mz_i == -6 or mz_i == -4:
			continue
		k.call("bx", "mb.sandstone", Vector3(-12.16, 17.64, float(mz_i)), Vector3(0.38, 0.52, 0.92), false)
		k.call("bx", "mb.turq",      Vector3(-12.16, 17.98, float(mz_i)), Vector3(0.32, 0.24, 0.54), false)
		k.call("bx", "mb.sandstone", Vector3( 12.16, 17.64, float(mz_i)), Vector3(0.38, 0.52, 0.92), false)
		k.call("bx", "mb.turq",      Vector3( 12.16, 17.98, float(mz_i)), Vector3(0.32, 0.24, 0.54), false)

	# ---- 3. INTERIOR ARTICULATION: CARVED MARBLE DADO, BLIND IWAN ARCHES, FLUTED COLUMNS & MUQARNAS CAPITALS!
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var qx := h_cx + sx * 10.95; var qz := h_cz + sz * 8.95
			k.call("bx", "mb.marble.d",  Vector3(qx, 3.10, qz), Vector3(1.50, 1.40, 1.50), true)
			k.call("bx", "mb.sandstone", Vector3(qx, 9.20, qz), Vector3(1.36, 10.80, 1.36), true)
			k.call("bx", "mb.gilt",      Vector3(qx - sx * 0.12, 8.60, qz - sz * 0.12), Vector3(1.48, 0.24, 1.48), false)
			k.call("bx", "mb.gilt",      Vector3(qx - sx * 0.12, 14.35, qz - sz * 0.12), Vector3(1.62, 0.30, 1.62), false)
	# Interior carved cream travertine dado wainscot (y0=2.42 -> 0 coplanar with corner pier!) & blind iwan pilasters!
	for nx_p: float in [-6.0, 6.0]:
		k.call("bx", "mb.trav", Vector3(nx_p, 3.11, -17.62), Vector3(7.6, 1.38, 0.12), false)
		k.call("bx", "mb.gilt", Vector3(nx_p, 3.84, -17.60), Vector3(7.6, 0.08, 0.16), false)
	for nz_p: Array in [[-10.55, 10.96], [-1.95, 5.20]]:
		k.call("bx", "mb.trav", Vector3(-11.62, 3.11, float(nz_p[0])), Vector3(0.12, 1.38, float(nz_p[1])), false)
		k.call("bx", "mb.gilt", Vector3(-11.60, 3.84, float(nz_p[0])), Vector3(0.16, 0.08, float(nz_p[1])), false)
	# Pointed carved sandstone blind *iwan* arcade bays articulated across north, west & east interior walls!
	for ix_b: float in [-6.8, -2.4, 2.4, 6.8]:
		k.call("bx", "mb.trav", Vector3(ix_b, 8.60, -17.56), Vector3(0.46, 11.4, 0.22), false)
		k.call("bx", "mb.gilt", Vector3(ix_b, 14.20, -17.54), Vector3(0.58, 0.22, 0.28), false)
	k.call("vault_arch", "mb.trav", Vector3(-6.8, 0.0, -17.56), Vector3(-2.4, 0.0, -17.56), 11.4, 13.6, 0.22, 8)
	k.call("vault_arch", "mb.trav", Vector3( 2.4, 0.0, -17.56), Vector3( 6.8, 0.0, -17.56), 11.4, 13.6, 0.22, 8)
	for iz_b: float in [-14.2, -9.8, -6.2, -1.8]:
		k.call("bx", "mb.trav", Vector3(-11.56, 8.60, iz_b), Vector3(0.22, 11.4, 0.46), false)
		k.call("bx", "mb.trav", Vector3( 11.56, 8.60, iz_b), Vector3(0.22, 11.4, 0.46), false)
	k.call("vault_arch", "mb.trav", Vector3(-11.56, 0.0, -14.2), Vector3(-11.56, 0.0, -9.8), 11.4, 13.6, 0.22, 8)
	k.call("vault_arch", "mb.trav", Vector3(-11.56, 0.0,  -6.2), Vector3(-11.56, 0.0, -1.8), 11.4, 13.6, 0.22, 8)
	k.call("vault_arch", "mb.trav", Vector3( 11.56, 0.0, -14.2), Vector3( 11.56, 0.0, -9.8), 11.4, 13.6, 0.22, 8)
	for sx_i: Array in [[-6.01, 11.40], [6.01, 11.40]]:
		k.call("bx", "mb.gilt", Vector3(float(sx_i[0]), 14.42,   1.64), Vector3(float(sx_i[1]), 0.24, 0.18), false)
		k.call("bx", "mb.gilt", Vector3(float(sx_i[0]), 14.42, -17.64), Vector3(float(sx_i[1]), 0.24, 0.18), false)
	for sz_i: Array in [[-11.52, 12.60], [-1.50, 6.60]]:
		k.call("bx", "mb.gilt", Vector3(-11.64, 14.42, float(sz_i[0])), Vector3(0.18, 0.24, float(sz_i[1])), false)
		k.call("bx", "mb.gilt", Vector3( 11.64, 14.42, float(sz_i[0])), Vector3(0.18, 0.24, float(sz_i[1])), false)

	# 8 Sculpted FLUTED Marble Columns with Vertical Stone Ribs & 4-Tier Stepped Muqarnas Capitals!
	for i in 8:
		var a := float(i) * PI * 0.25 + PI * 0.125
		var px := h_cx + cos(a) * 9.85; var pz := h_cz + sin(a) * 8.45
		k.call("cyl", "mb.marble.d", Vector3(px, 3.00, pz), 0.56, 1.20, 10, true)
		k.call("cyl", "mb.gilt",     Vector3(px, 3.64, pz), 0.50, 0.10, 12, false)
		k.call("cyl", "mb.trav",     Vector3(px, 8.65, pz), 0.42, 9.90, 12, true)
		# 6 vertical carved stone fluting ribs wrapping each column shaft!
		for fi in 6:
			var fa := TAU * float(fi) / 6.0
			k.call("bx", "mb.marble", Vector3(px + cos(fa) * 0.42, 8.65, pz + sin(fa) * 0.42), Vector3(0.08, 9.76, 0.08), false)
		# 4-tier expanding stepped stalactite / muqarnas capital!
		k.call("cyl", "mb.sandstone",Vector3(px, 13.68, pz), 0.50, 0.22, 12, false)
		k.call("cyl", "mb.gilt",     Vector3(px, 13.92, pz), 0.58, 0.22, 8, false)
		k.call("cyl", "mb.sandstone",Vector3(px, 14.16, pz), 0.68, 0.22, 8, false)
		k.call("cyl", "mb.gilt",     Vector3(px, 14.40, pz), 0.78, 0.22, 8, false)

	# ---- 3B. TRUE OPEN DOUBLE-SHELL COFFERED GOLDEN DOME VAULT (y = 14.5..22.9 m) WITH GLOWING CLERESTORY!
	for sx_p: Array in [[-8.65, 6.70], [8.65, 6.70]]:
		for sz_p: Array in [[-11.5125, 12.975], [-1.5075, 7.015]]:
			k.call("bx", "mb.bannai",    Vector3(float(sx_p[0]), 14.92, float(sz_p[0])), Vector3(float(sx_p[1]), 0.64, float(sz_p[1])), true)
			k.call("bx", "mb.poche",     Vector3(float(sx_p[0]), 15.96, float(sz_p[0])), Vector3(float(sx_p[1]), 1.40, float(sz_p[1])), false)
			k.call("bx", "mb.sandstone", Vector3(float(sx_p[0]), 16.96, float(sz_p[0])), Vector3(float(sx_p[1]), 0.56, float(sz_p[1])), true)
	for sx_n: Array in [[-2.6525, 5.295], [2.6525, 5.295]]:
		for sz_n: Array in [[-15.65, 4.70], [-0.35, 4.70]]:
			k.call("bx", "mb.bannai",    Vector3(float(sx_n[0]), 14.92, float(sz_n[0])), Vector3(float(sx_n[1]), 0.64, float(sz_n[1])), true)
			k.call("bx", "mb.poche",     Vector3(float(sx_n[0]), 15.96, float(sz_n[0])), Vector3(float(sx_n[1]), 1.40, float(sz_n[1])), false)
			k.call("bx", "mb.sandstone", Vector3(float(sx_n[0]), 16.96, float(sz_n[0])), Vector3(float(sx_n[1]), 0.56, float(sz_n[1])), true)
	for sx_a: Array in [[-2.66, 5.28], [2.66, 5.28]]:
		k.call("bx", "mb.gilt", Vector3(float(sx_a[0]), 14.56, -13.24), Vector3(float(sx_a[1]), 0.34, 0.34), false)
		k.call("bx", "mb.gilt", Vector3(float(sx_a[0]), 14.56,  -2.76), Vector3(float(sx_a[1]), 0.34, 0.34), false)
		# Back-illuminated clerestory frieze glowing softly along the square atrium drum walls (KILLS pitch-black recesses in 06!)
		k.call("bx", "mb.glow.sun", Vector3(float(sx_a[0]), 15.92, -13.18), Vector3(float(sx_a[1]) - 0.5, 1.15, 0.08), false)
		k.call("bx", "mb.glow.sun", Vector3(float(sx_a[0]), 15.92,  -2.82), Vector3(float(sx_a[1]) - 0.5, 1.15, 0.08), false)
	for sz_a: Array in [[-9.16, 8.26], [-3.88, 2.24]]:
		k.call("bx", "mb.gilt", Vector3(-5.24, 14.56, float(sz_a[0])), Vector3(0.34, 0.34, float(sz_a[1])), false)
		k.call("bx", "mb.gilt", Vector3( 5.24, 14.56, float(sz_a[0])), Vector3(0.34, 0.34, float(sz_a[1])), false)
		k.call("bx", "mb.glow.sun", Vector3(-5.18, 15.92, float(sz_a[0])), Vector3(0.08, 1.15, float(sz_a[1]) - 0.4), false)
		k.call("bx", "mb.glow.sun", Vector3( 5.18, 15.92, float(sz_a[0])), Vector3(0.08, 1.15, float(sz_a[1]) - 0.4), false)

	var in_drum_prof: Array[Vector2] = [
		Vector2(7.80, 0.00), Vector2(7.80, 1.55), Vector2(7.65, 2.80), Vector2(7.72, 3.15),
	]
	k.call("lathe_at", "mb.bannai", Vector2(h_cx, h_cz), in_drum_prof, 24, 14.52, false, false)
	var in_dome_prof: Array[Vector2] = [
		Vector2(7.70, 0.00), Vector2(7.42, 1.05), Vector2(6.68, 2.15),
		Vector2(5.48, 3.25), Vector2(3.92, 4.20), Vector2(2.18, 4.92),
		Vector2(0.85, 5.24), Vector2(0.06, 5.32),
	]
	k.call("lathe_at", "mb.bannai", Vector2(h_cx, h_cz), in_dome_prof, 24, 17.64, false, true)
	var gilt_ring_prof: Array[Vector2] = [Vector2(7.64, 0.0), Vector2(7.64, 0.24)]
	k.call("lathe_at", "mb.gilt", Vector2(h_cx, h_cz), gilt_ring_prof, 24, 17.44, false, false)
	k.call("cyl", "mb.gilt",     Vector3(h_cx, 22.64, h_cz), 1.92, 0.20, 20, false)
	k.call("cyl", "mb.glow.sun", Vector3(h_cx, 22.62, h_cz), 1.55, 0.14, 16, false)
	# 12 gilded radial ribs & 24 octagonal gilt-framed star-oculi rosettes (no bare floating pucks!)
	for oi in 12:
		var a := TAU * float(oi) / 12.0 + 0.13
		k.call("bx",  "mb.glow.sun", Vector3(h_cx + cos(a) * 7.42, 16.25, h_cz + sin(a) * 7.42), Vector3(0.42, 1.10, 0.42), false)
		var p_lo := Vector3(h_cx + cos(a) * 6.22, 19.75, h_cz + sin(a) * 6.22)
		var p_hi := Vector3(h_cx + cos(a + 0.26) * 3.72, 21.58, h_cz + sin(a + 0.26) * 3.72)
		k.call("cyl", "mb.gilt",     p_lo, 0.44, 0.18, 8, false)
		k.call("cyl", "mb.glow.sun", p_lo - Vector3(0, 0.04, 0), 0.30, 0.14, 8, false)
		k.call("cyl", "mb.gilt",     p_hi, 0.38, 0.18, 8, false)
		k.call("cyl", "mb.glow.sun", p_hi - Vector3(0, 0.04, 0), 0.26, 0.14, 8, false)
		for ri in 4:
			var rf := float(ri) / 3.0
			var rr := lerpf(7.30, 2.20, rf)
			var ry := lerpf(18.10, 22.25, rf)
			k.call("bx", "mb.gilt", Vector3(h_cx + cos(a) * rr, ry, h_cz + sin(a) * rr), Vector3(0.20, 0.55, 0.20), false)

	var drum_prof: Array[Vector2] = [
		Vector2(8.75, 0.00), Vector2(8.62, 1.48), Vector2(8.88, 1.68), Vector2(8.30, 1.84),
	]
	k.call("lathe_at", "mb.turq", Vector2(h_cx, h_cz), drum_prof, 24, 17.24, false, false)
	for di in 12:
		var da := TAU * float(di) / 12.0 + 0.13
		k.call("bx", "mb.gilt", Vector3(h_cx + cos(da) * 8.76, 18.02, h_cz + sin(da) * 8.76), Vector3(0.24, 1.38, 0.24), false)
	var dome_prof: Array[Vector2] = [
		Vector2(8.26, 0.00), Vector2(8.42, 0.90), Vector2(7.92, 2.02),
		Vector2(6.72, 3.24), Vector2(4.96, 4.35), Vector2(2.92, 5.20),
		Vector2(1.18, 5.75), Vector2(0.26, 6.08),
	]
	k.call("lathe_at", "mb.turq", Vector2(h_cx, h_cz), dome_prof, 24, 19.04, false, true)
	var ext_ring_prof: Array[Vector2] = [Vector2(8.44, 0.0), Vector2(8.44, 0.28)]
	k.call("lathe_at", "mb.gilt", Vector2(h_cx, h_cz), ext_ring_prof, 24, 18.92, false, false)
	var fin_prof: Array[Vector2] = [
		Vector2(1.15, 0.0), Vector2(0.95, 0.42), Vector2(0.46, 0.96),
		Vector2(0.58, 1.28), Vector2(0.18, 1.88), Vector2(0.28, 2.15), Vector2(0.05, 2.85),
	]
	k.call("lathe_at", "mb.gilt", Vector2(h_cx, h_cz), fin_prof, 16, 25.00)

	# ---- 4. SIX CARVED MARBLE *KURNA* WALL BASINS, HEATED BENCHES & WALL SCONCES!
	Parts.kurna_basin(k, Vector3(-10.8, 2.40,  -4.0), "x",  1.0)
	Parts.kurna_basin(k, Vector3(-10.8, 2.40, -12.0), "x",  1.0)
	Parts.kurna_basin(k, Vector3( 10.8, 2.40,  -1.5), "x", -1.0)
	Parts.kurna_basin(k, Vector3( 10.8, 2.40, -13.0), "x", -1.0)
	# Two prominent north-wall Kurnas visible directly in Shot 06!
	Parts.kurna_basin(k, Vector3(-4.6, 2.40, -16.9), "z", 1.0)
	Parts.kurna_basin(k, Vector3( 4.6, 2.40, -16.9), "z", 1.0)
	# Physical pierced brass wall sconces mounted visibly on ALL walls (no unfixtured wall glows!)
	Parts.wall_sconce(k, Vector3(-11.62, 5.4,  -4.0), Vector3( 1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(-11.62, 5.4, -12.0), Vector3( 1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3( 11.62, 5.4,  -1.5), Vector3(-1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3( 11.62, 5.4, -13.0), Vector3(-1, 0, 0), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3( -4.60, 5.4, -17.56), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.wall_sconce(k, Vector3(  4.60, 5.4, -17.56), Vector3(0, 0, 1), "mb.glow.amber")
	Parts.cushioned_bench(k, Vector3(-7.7, 2.40,  -5.5), 2.6, "z", "mb.trav", -1.0)
	Parts.cushioned_bench(k, Vector3(-7.7, 2.40, -10.5), 2.6, "z", "mb.trav", -1.0)
	Parts.cushioned_bench(k, Vector3( 7.7, 2.40,  -5.5), 2.6, "z", "mb.trav",  1.0)
	Parts.cushioned_bench(k, Vector3( 7.7, 2.40, -10.5), 2.6, "z", "mb.trav",  1.0)
	Parts.num_medallion(z, Vector3(-11.55, 5.20, -8.0), Vector3(0,  90, 0), "46", lmask, Color(0.98, 0.88, 0.48), 1.05)
	Parts.fountain_emblem(k, Vector3(0.0, 6.40, -17.56), "z", 1.25, 1.0)

	# ---- 5. HOT DRY *CALDARIUM* (x:[-12,-6], z:[2,8]) & COLD LAKE-FED PLUNGE (x:[6,12], z:[2,8])
	k.call("bx", "mb.trav",   Vector3(-9.0, 2.15, 5.0), Vector3(6.0, 0.50, 6.0), true)
	k.call("bx", "mb.marble", Vector3( 9.0, 2.15, 5.0), Vector3(6.0, 0.50, 6.0), true)
	k.call("bx", "mb.poche",  Vector3(-9.0, -2.61, 5.0), Vector3(6.0, 9.00, 6.0), false)
	k.call("bx", "mb.poche",  Vector3( 9.0, -2.61, 5.0), Vector3(6.0, 9.00, 6.0), false)
	# Warm sandstone plinth cladding south face of Caldarium & Cold Plunge foundations above +1.20 m court (kills black strip in 03/04!)
	k.call("bx", "mb.sandstone", Vector3(-9.0, 1.62, 8.14), Vector3(6.04, 0.86, 0.24), false)
	k.call("bx", "mb.sandstone", Vector3( 9.0, 1.62, 8.14), Vector3(6.04, 0.86, 0.24), false)
	k.call("wall", "mb.sandstone", Vector3(-12.0, 2.4, 8.0), Vector3(-6.0, 2.4, 8.0), 4.8, 0.60, [])
	k.call("wall", "mb.sandstone", Vector3(-12.0, 2.4, 2.0), Vector3(-12.0, 2.4, 8.0), 4.8, 0.60, [])
	k.call("wall", "mb.sandstone", Vector3( -6.0, 5.2, 2.0), Vector3( -6.0, 5.2, 8.0), 2.0, 0.45, [])
	k.call("wall", "mb.sandstone", Vector3(  6.0, 2.4, 8.0), Vector3( 12.0, 2.4, 8.0), 4.8, 0.60, [])
	k.call("wall", "mb.sandstone", Vector3( 12.0, 2.4, 2.0), Vector3( 12.0, 2.4, 8.0), 4.8, 0.60, [])
	k.call("wall", "mb.sandstone", Vector3(  6.0, 5.2, 2.0), Vector3(  6.0, 5.2, 8.0), 2.0, 0.45, [])
	k.call("bx", "mb.bannai",    Vector3(-9.0, 7.10, 5.0), Vector3(6.4, 0.44, 6.4), true)
	k.call("bx", "mb.bannai",    Vector3( 9.0, 7.10, 5.0), Vector3(6.4, 0.44, 6.4), true)
	k.call("bx", "mb.verdigris", Vector3(-9.0, 7.52, 5.0), Vector3(6.6, 0.36, 6.6), false)
	k.call("bx", "mb.verdigris", Vector3( 9.0, 7.52, 5.0), Vector3(6.6, 0.36, 6.6), false)
	k.call("cyl", "mb.basalt.d",  Vector3(-10.2, 3.00, 6.4), 0.92, 1.20, 12, true)
	k.call("cyl", "mb.glow.flue", Vector3(-10.2, 3.66, 6.4), 0.72, 0.14, 12, false)
	k.call("bx",  "mb.trav",      Vector3(-10.8, 2.74, 4.0), Vector3(1.15, 0.68, 2.80), true)
	Parts.num_medallion(z, Vector3(-11.58, 4.50, 5.0), Vector3(0, 90, 0), "62", lmask, Color(1.0, 0.78, 0.40), 0.85)
	# Cold Lake-Fed Plunge Pool (proper raised marble coping curbs enclosing recessed sapphire water!)
	k.call("bx", "mb.marble",    Vector3( 9.4, 2.68, 4.46), Vector3(3.60, 0.56, 0.28), true)
	k.call("bx", "mb.marble",    Vector3( 9.4, 2.68, 7.14), Vector3(3.60, 0.56, 0.28), true)
	k.call("bx", "mb.marble",    Vector3( 7.74, 2.68, 5.80), Vector3(0.28, 0.56, 2.40), true)
	k.call("bx", "mb.marble",    Vector3(11.06, 2.68, 5.80), Vector3(0.28, 0.56, 2.40), true)
	k.call("bx", "mb.kashi",     Vector3( 9.4, 2.46, 5.80), Vector3(3.04, 0.06, 2.40), false)
	k.call("bx", "mb.water.cold",Vector3( 9.4, 2.80, 5.80), Vector3(3.04, 0.06, 2.40), false)

	# ---- 6. TEPIDARIUM & BARBER / CEDAR-SAFFRON OIL-RUB CLOISTER (x:[-12,+12], z:[-22,-18], y=+2.4, h=4.4!)
	k.call("bx", "mb.trav",   Vector3(-6.0025, 1.90, -20.0), Vector3(11.995, 1.00, 4.0), true)
	k.call("bx", "mb.trav",   Vector3( 6.0025, 1.90, -20.0), Vector3(11.995, 1.00, 4.0), true)
	k.call("bx", "mb.poche",  Vector3(-6.0025, 1.27, -20.0), Vector3(11.995, 0.24, 4.0), false)
	k.call("bx", "mb.poche",  Vector3( 6.0025, 1.27, -20.0), Vector3(11.995, 0.24, 4.0), false)
	k.call("wall", "mb.turq", Vector3(-12.0, 2.4, -22.0), Vector3(12.0, 2.4, -22.0), 4.4, 0.60, [])
	k.call("wall", "mb.turq", Vector3(-12.0, 2.4, -22.0), Vector3(-12.0, 2.4, -18.0), 4.4, 0.60, [])
	k.call("wall", "mb.turq", Vector3( 12.0, 2.4, -22.0), Vector3( 12.0, 2.4, -18.0), 4.4, 0.60, [
		{"u": 2.0, "w": 1.80, "y": -0.02, "h": 2.57, "orders": 1, "head": "flat"},
	])
	k.call("bx", "mb.poche",  Vector3(-0.08, 4.60, -22.0), Vector3(0.14, 4.30, 0.56), false)
	k.call("bx", "mb.bannai", Vector3(-6.0025, 6.72, -20.0), Vector3(11.995, 0.44, 4.2), true)
	k.call("bx", "mb.bannai", Vector3( 6.0025, 6.72, -20.0), Vector3(11.995, 0.44, 4.2), true)
	k.call("bx", "mb.bannai", Vector3( 0.000,  7.04, -20.0), Vector3( 0.46,  0.16, 4.2), false)
	k.call("bx",  "mb.marble.d", Vector3(-7.6, 2.84, -20.6), Vector3(2.40, 0.88, 1.05), true)
	k.call("bx",  "mb.trav",     Vector3(-7.6, 3.32, -20.6), Vector3(2.50, 0.10, 1.15), false)
	k.call("bx",  "mb.cedar",    Vector3(-10.8, 3.30, -20.2), Vector3(0.65, 1.80, 2.60), true)
	for oi in 4:
		k.call("cyl", "mb.gilt" if oi % 2 == 0 else "mb.copper", Vector3(-10.6, 3.55, -21.0 + float(oi) * 0.52), 0.10, 0.30, 8, false)
	Parts.hanging_lantern(k, Vector3(-6.2, 6.8, -3.5), 14.58, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3( 6.2, 6.8, -3.5), 14.58, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-6.2, 6.8,-12.5), 14.58, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3( 6.2, 6.8,-12.5), 14.58, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3(-5.0, 5.4,-20.0),  6.50, "mb.glow.amber")
	Parts.hanging_lantern(k, Vector3( 5.0, 5.4,-20.0),  6.50, "mb.glow.amber")

	# ---- 7. TIER-2 SCULPTED DOME-OCULUS GOD-RAYS + WARM LANTERNS + EMERALD POOL UPLIGHT (8 lamps!)
	var sun_dome: Light3D = z.call("lamp", Vector3(h_cx, 18.8, h_cz), Color(1.00, 0.90, 0.68), 5.2, 32.0, false)
	z.call("fall", "HammamOculusCenter", Vector3(h_cx, 2.82, h_cz), Vector2(0.0, 3.2), Vector2(18.6, 1.8), sun_dome, {"k": 0.011, "e": 0.64, "dust": 0.48})
	for si in 4:
		var a := float(si) * PI * 0.5 + PI * 0.25
		var xf := Transform3D(Basis.from_euler(Vector3(sin(a) * 0.14, 0.0, -cos(a) * 0.14)), Vector3(h_cx + cos(a) * 3.8, 2.82, h_cz + sin(a) * 3.8))
		z.call("fall", "HammamStarRay_%d" % si, Vector3.ZERO, Vector2(0.0, 0.65), Vector2(16.8, 0.34), sun_dome, {"xf": xf, "k": 0.012, "e": 0.52, "dust": 0.44})
	z.call("lamp", Vector3(h_cx, 3.8, h_cz), Color(0.22, 0.90, 0.84), 3.4, 16.0, false)
	z.call("lamp", Vector3(-5.4, 6.6, -4.0), Color(1.00, 0.66, 0.28), 2.2, 14.0, false)
	z.call("lamp", Vector3( 5.4, 6.6,-12.0), Color(1.00, 0.66, 0.28), 2.2, 14.0, false)
	z.call("lamp", Vector3(-9.0, 5.2,  5.0), Color(1.00, 0.50, 0.18), 2.4,  9.5, false)
	z.call("lamp", Vector3( 9.0, 5.2,  5.0), Color(0.38, 0.78, 1.00), 2.2,  9.5, false)
	z.call("lamp", Vector3(-5.0, 5.3,-20.0), Color(1.00, 0.66, 0.28), 2.0, 12.0, false)
	z.call("lamp", Vector3( 5.0, 5.3,-20.0), Color(1.00, 0.68, 0.32), 1.8, 12.0, false)

	# ---- 8. Interactive Prompts (Gadgets #6, #7, #8)
	z.call("u", "gobek_tasi", Vector3(0.0, 3.5, -4.2), "Recline on the Heated Marble Göbek Taşı", func() -> void:
		host.call("action_gobek_tasi")
	)
	z.call("u", "kurna_taps", Vector3(-10.0, 3.4, -4.0), "Mix Hot Spring & Cold Lake Water at Copper Kurna", func() -> void:
		host.call("action_kurna_taps")
	)
	z.call("u", "oil_rub_bench", Vector3(-7.6, 3.5, -19.5), "Buy Cedar-Saffron Massage Oil (18 qud)", func() -> void:
		host.call("action_oil_rub")
	)
