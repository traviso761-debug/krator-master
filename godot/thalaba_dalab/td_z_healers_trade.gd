extends RefCounted
## ZONE II: healers_trade — Healers' Hall, Highland Herb Store & Great Caravan Counting-House.
## Human-scale doors (2.45 m H x 1.80 m W — physically bars 3.8 m Giants!).
## Tier 1 Lighting: Rich warm amber cedar firelight on travertine herb tables & tithe scales,
## full-height framed partition walls, organic hanging herb bunches, strapped tithe crates,
## and 4-quadrant split slabs/poche for rock-solid N-S (x=-19) & E-W (z=-24) section cuts!

const Parts := preload("res://thalaba_dalab/td_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")

	# ---- 1. Seamless 4-Quadrant Interior Floor & Solid Earth Poche (split across x=-19.01/-18.99 & z=-24.01/-23.99!)
	# Floor spans x:[-33.9..-4.1], z:[-35.9..-12.1], y:[-0.38..+0.02]
	var f_quads := [
		[Vector3(-26.455, -0.18, -18.045), Vector3(14.89, 0.40, 11.89)],
		[Vector3(-11.545, -0.18, -18.045), Vector3(14.89, 0.40, 11.89)],
		[Vector3(-26.455, -0.18, -29.955), Vector3(14.89, 0.40, 11.89)],
		[Vector3(-11.545, -0.18, -29.955), Vector3(14.89, 0.40, 11.89)],
	]
	for fq: Array in f_quads:
		k.call("bx", "td.trav", fq[0], fq[1], true)
	# 4-quadrant solid earth poche flush right under floor (top = -0.39, south flush to -11.98 for zero Shot 18 slit!)
	var p_quads := [
		[Vector3(-26.46, -2.39, -17.99), Vector3(14.88, 4.00, 12.02)],
		[Vector3(-11.54, -2.39, -17.99), Vector3(14.88, 4.00, 12.02)],
		[Vector3(-26.46, -2.39, -29.96), Vector3(14.88, 4.00, 11.88)],
		[Vector3(-11.54, -2.39, -29.96), Vector3(14.88, 4.00, 11.88)],
	]
	for pq: Array in p_quads:
		k.call("bx", "td.poche", pq[0], pq[1], false)
	k.call("bx", "td.andesite.d", Vector3(-26.0, 0.015, -12.0), Vector3(2.20, 0.03, 0.90), true)
	k.call("bx", "td.andesite.d", Vector3(-11.0, 0.015, -12.0), Vector3(2.20, 0.03, 0.90), true)

	# ---- 2. Outer Cyclopean Shumar Stone Walls (thick 0.65 m walls, doors use y=-0.02, orders=1!)
	k.call("wall", "td.shumar", Vector3(-34.0, 0.0, -12.0), Vector3(-4.0, 0.0, -12.0), 6.40, 0.65, [
		{"u": 8.0,  "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point", "n": 36, "even": true},
		{"u": 23.0, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point", "n": 36, "even": true},
		{"u": 3.5,  "w": 1.80, "y": 3.70,  "h": 1.40, "orders": 1, "head": "flat"},
		{"u": 14.0, "w": 2.40, "y": 3.70,  "h": 1.40, "orders": 1, "head": "flat"},
		{"u": 27.0, "w": 1.80, "y": 3.70,  "h": 1.40, "orders": 1, "head": "flat"},
	])
	# Warm oiled-hide translucent clerestory screens & cedar mullions (zero cold blue sky wash!)
	for cx: float in [-30.5, -20.0, -7.0]:
		var cw := 2.40 if absf(cx + 20.0) < 0.5 else 1.80
		k.call("bx", "td.hide.roof", Vector3(cx, 4.40, -12.0), Vector3(cw - 0.10, 1.32, 0.05), false)
		for mi in 3:
			var mx := cx - cw * 0.34 + float(mi) * cw * 0.34
			k.call("bx", "td.cedar", Vector3(mx, 4.40, -12.0), Vector3(0.08, 1.36, 0.16), false)
		k.call("bx", "td.cedar", Vector3(cx, 4.12, -12.0), Vector3(cw - 0.06, 0.08, 0.16), false)
		k.call("bx", "td.cedar", Vector3(cx, 4.68, -12.0), Vector3(cw - 0.06, 0.08, 0.16), false)

	k.call("wall", "td.shumar", Vector3(-34.0, 0.0, -36.0), Vector3(-4.0, 0.0, -36.0), 6.40, 0.65, [])
	k.call("wall", "td.shumar", Vector3(-34.0, 0.0, -36.0), Vector3(-34.0, 0.0, -12.0), 6.40, 0.65, [])
	k.call("wall", "td.shumar", Vector3(-4.0,  0.0, -36.0), Vector3(-4.0,  0.0, -12.0), 6.40, 0.65, [])

	# Interior divider walls — BOTH raised full 6.20 m height cleanly to the cedar ceiling!
	k.call("wall", "td.adobe", Vector3(-18.0, 0.0, -35.6), Vector3(-18.0, 0.0, -12.4), 6.20, 0.45, [
		{"u": 15.6, "w": 1.80, "y": -0.02, "h": 2.47, "orders": 1, "head": "point", "n": 36, "even": true},  # z = -20.0
	])
	k.call("wall", "td.adobe", Vector3(-33.6, 0.0, -28.0), Vector3(-18.25, 0.0, -28.0), 6.20, 0.42, [
		{"u": 7.6, "w": 1.60, "y": -0.02, "h": 2.44, "orders": 1, "head": "flat"},  # x = -26.0
	])
	# Solid wall-core section-cut plugs behind x=-19.0 (Shot 18) and z=-24.0 (Shot 19) -> ZERO hollow-wall sky slits!
	k.call("bx", "td.poche", Vector3(-19.08, 1.85, -12.0), Vector3(0.14, 3.66, 0.51), false)
	k.call("bx", "td.poche", Vector3(-19.08, 5.75, -12.0), Vector3(0.14, 1.24, 0.51), false)
	k.call("bx", "td.poche", Vector3(-19.08, 3.10, -28.0), Vector3(0.14, 6.14, 0.30), false)
	k.call("bx", "td.poche", Vector3(-19.08, 3.20, -36.0), Vector3(0.14, 6.34, 0.51), false)
	k.call("bx", "td.poche", Vector3(-34.0,  3.20, -24.08), Vector3(0.51, 6.34, 0.14), false)
	k.call("bx", "td.poche", Vector3(-18.0,  3.10, -24.08), Vector3(0.33, 6.14, 0.14), false)
	k.call("bx", "td.poche", Vector3( -4.0,  3.20, -24.08), Vector3(0.51, 6.34, 0.14), false)
	# Framed dark cedar jambs, carved stone lintel & threshold on Herb Store doorway (x=-26.0, z=-28.0)!
	for jx: float in [-26.86, -25.14]:
		k.call("bx", "td.beam", Vector3(jx, 1.24, -28.0), Vector3(0.16, 2.48, 0.56), false)
	k.call("bx", "td.andesite",   Vector3(-26.0, 2.58, -28.0), Vector3(2.14, 0.28, 0.58), false)
	k.call("bx", "td.copper",     Vector3(-26.0, 2.78, -27.72), Vector3(1.88, 0.08, 0.08), false)
	k.call("bx", "td.andesite.d", Vector3(-26.0, 0.030, -28.0), Vector3(1.86, 0.024, 0.58), false)

	# ---- 3. Exterior Battered Pilasters, Tiwanaku Copper Frieze & 4-Quadrant Coffered Cedar Roof (sealed!)
	for px: float in [-33.8, -28.8, -23.2, -18.0, -13.8, -8.2, -4.2]:
		k.call("bx", "td.andesite", Vector3(px, 3.15, -11.58), Vector3(0.76, 6.30, 0.42), true)
		k.call("bx", "td.carved",   Vector3(px, 6.35, -11.52), Vector3(0.92, 0.36, 0.56), false)
	k.call("bx", "td.copper", Vector3(-19.0, 5.88, -11.58), Vector3(30.4, 0.28, 0.16), false)
	Parts.rayed_eye(k, Vector3(-26.0, 3.25, -11.62), "z", 0.58, false, 1.0)
	Parts.rayed_eye(k, Vector3(-11.0, 3.25, -11.62), "z", 0.58, false, 1.0)

	# 4-quadrant split ceiling, roof & turf cap across x=-19.02/-18.98 & z=-24.02/-23.98 (ZERO section cut voids!)
	var r_quads := [
		[Vector3(-26.46, 0.0, -18.04), Vector3(14.88, 0.0, 11.88)],
		[Vector3(-11.54, 0.0, -18.04), Vector3(14.88, 0.0, 11.88)],
		[Vector3(-26.46, 0.0, -29.96), Vector3(14.88, 0.0, 11.88)],
		[Vector3(-11.54, 0.0, -29.96), Vector3(14.88, 0.0, 11.88)],
	]
	for rq: Array in r_quads:
		var rp: Vector3 = rq[0]; var rs: Vector3 = rq[1]
		k.call("bx", "td.cedar",    Vector3(rp.x, 6.30, rp.z), Vector3(rs.x, 0.22, rs.z), true)
		k.call("bx", "td.shumar.d", Vector3(rp.x, 6.72, rp.z), Vector3(rs.x, 0.58, rs.z), true)
		k.call("bx", "td.turf",     Vector3(rp.x, 7.14, rp.z), Vector3(rs.x, 0.24, rs.z), false)
	k.call("bx", "td.cedar", Vector3(-26.46, 6.46, -24.0), Vector3(14.88, 0.14, 0.44), false) # LookAudit seam cap!
	k.call("bx", "td.cedar", Vector3(-11.54, 6.46, -24.0), Vector3(14.88, 0.14, 0.44), false)
	# Outer stone cornice band flush with wall-to-roof transition on north & south facades (split on x=-19.02/-18.98!)
	for cx_c: Array in [[-26.61, 15.18], [-11.39, 15.18]]:
		k.call("bx", "td.shumar.d", Vector3(float(cx_c[0]), 6.46, -11.62), Vector3(float(cx_c[1]), 0.34, 0.42), false)
		k.call("bx", "td.shumar.d", Vector3(float(cx_c[0]), 6.46, -36.02), Vector3(float(cx_c[1]), 0.34, 0.58), false)
	for bz: float in [-33.0, -28.0, -23.0, -18.0, -14.5]:
		k.call("bx", "td.beam", Vector3(-26.0, 6.02, bz), Vector3(15.2, 0.34, 0.32), false)
		k.call("bx", "td.beam", Vector3(-11.0, 6.02, bz), Vector3(13.2, 0.34, 0.32), false)

	# ---- 4. Healers' Hall Furnishings (x in [-34, -18], z in [-28, -12])
	# Sculpted warm roaring highland hearth on west wall (x = -33.0, z = -22.5): iron grate, charred logs, glowing embers!
	k.call("bx", "td.andesite",   Vector3(-33.1, 1.35, -22.5), Vector3(1.10, 2.70, 3.60), true)
	k.call("bx", "td.andesite.d", Vector3(-32.56, 0.22, -22.5), Vector3(0.76, 0.42, 2.40), true)   # hearth apron
	k.call("bx", "td.shumar.d",   Vector3(-33.2, 4.45, -22.5), Vector3(0.95, 3.55, 2.20), true)
	# Dark cast-iron fireback & grate basket framing a rich glowing red-orange ember bed & crisscrossed charred logs!
	k.call("bx", "td.andesite.d", Vector3(-32.52, 1.15, -22.5), Vector3(0.08, 1.50, 2.10), false)
	k.call("bx", "td.iron",       Vector3(-32.28, 0.54, -22.5), Vector3(0.07, 0.24, 1.98), false)
	for gi in 7:
		var gz := -23.38 + float(gi) * 0.293
		k.call("bx", "td.iron", Vector3(-32.36, 0.56, gz), Vector3(0.24, 0.26, 0.055), false)
	k.call("bx", "td.ember",      Vector3(-32.42, 0.56, -22.5), Vector3(0.28, 0.20, 1.82), false)
	# Crisscrossed charred cedar hearth logs resting across the glowing iron grate
	k.call("bx", "td.beam", Vector3(-32.42, 0.72, -22.92), Vector3(0.18, 0.16, 0.92), false)
	k.call("bx", "td.beam", Vector3(-32.40, 0.72, -22.08), Vector3(0.18, 0.16, 0.92), false)
	k.call("bx", "td.beam", Vector3(-32.38, 0.86, -22.50), Vector3(0.16, 0.15, 1.24), false)
	# Asymmetric layered organic ember-and-flame tongues rising naturally from the crisscrossed hearth logs!
	var flame_specs := [
		[-32.39, -23.08, 0.12, 0.34, 0.84],
		[-32.42, -22.74, 0.15, 0.50, 0.84],
		[-32.38, -22.44, 0.14, 0.44, 0.86],
		[-32.41, -22.14, 0.13, 0.38, 0.84],
		[-32.39, -21.86, 0.10, 0.28, 0.82],
	]
	for fs: Array in flame_specs:
		var fx: float = float(fs[0]); var fz: float = float(fs[1])
		var fr: float = float(fs[2]); var fh: float = float(fs[3]); var fy: float = float(fs[4])
		var fp: Array[Vector2] = [
			Vector2(fr * 0.92, 0.00), Vector2(fr, fh * 0.24), Vector2(fr * 0.64, fh * 0.60), Vector2(fr * 0.18, fh),
		]
		k.call("lathe_at", "td.ember", Vector2(fx, fz), fp, 10, fy)
		var ip: Array[Vector2] = [
			Vector2(fr * 0.44, 0.00), Vector2(fr * 0.38, fh * 0.36), Vector2(fr * 0.10, fh * 0.66),
		]
		k.call("lathe_at", "td.glow.fire", Vector2(fx + 0.03, fz), ip, 8, fy + 0.02)
	k.call("bx", "td.copper",   Vector3(-32.45, 2.55, -22.5), Vector3(0.32, 0.24, 3.40), false)
	k.call("bx", "td.beam",     Vector3(-32.8,  0.34, -25.6), Vector3(0.85, 0.64, 1.50), true)
	# Woven highland temple rug + central cedar herb-tea table & copper samovar (0.64 m tall -> walker routes cleanly around!)
	k.call("bx", "td.rug", Vector3(-26.0, 0.032, -20.5), Vector3(7.60, 0.024, 8.80), false)
	k.call("bx",  "td.cedar",  Vector3(-25.8, 0.62, -19.8), Vector3(1.50, 0.08, 1.00), true)
	for tx_l: float in [-26.42, -25.18]:
		for tz_l: float in [-20.20, -19.40]:
			k.call("bx", "td.beam", Vector3(tx_l, 0.30, tz_l), Vector3(0.10, 0.56, 0.10), true)
	k.call("cyl", "td.copper", Vector3(-26.05, 0.78, -19.80), 0.18, 0.24, 12, false)
	k.call("cyl", "td.celadon",Vector3(-25.45, 0.73, -19.70), 0.07, 0.14, 10, false)
	k.call("cyl", "td.celadon",Vector3(-25.45, 0.73, -19.95), 0.07, 0.14, 10, false)
	for wz: float in [-26.0, -21.0, -16.0]:
		k.call("bx", "td.beam", Vector3(-33.52, 3.10, wz), Vector3(0.28, 6.16, 0.34), false)
		k.call("bx", "td.carv.w", Vector3(-33.36, 5.88, wz), Vector3(0.46, 0.34, 0.44), false)
		k.call("bx", "td.beam", Vector3(-18.38, 3.10, wz), Vector3(0.26, 6.16, 0.34), false)
		k.call("bx", "td.carv.w", Vector3(-18.52, 5.88, wz), Vector3(0.42, 0.34, 0.44), false)
	Parts.wall_apothecary_shelf(k, Vector3(-30.0, 0.02, -27.4), false)
	Parts.wall_apothecary_shelf(k, Vector3(-21.6, 0.02, -27.4), false)
	Parts.wall_apothecary_shelf(k, Vector3(-18.6, 0.02, -15.6), true)
	# All 3 waiting benches cleanly oriented facing +Z south into the warm hall (backrest behind seated patients!)
	Parts.sun_bench(k, Vector3(-29.8, 0.02, -18.2), 2.4, true)
	Parts.sun_bench(k, Vector3(-29.8, 0.02, -25.2), 2.4, true)
	Parts.sun_bench(k, Vector3(-21.6, 0.02, -20.2), 2.4, true)
	# Travertine apothecary prep table & Public Patient Discharge Ledger [E] — positioned off-axis (x=-21.8, z=-24.6)
	# leaving a wide, completely unobstructed axial corridor straight into the x=-26.0 Herb Store doorway!
	for lx: float in [-0.95, 0.95]:
		for lz: float in [-0.42, 0.42]:
			k.call("bx", "td.beam", Vector3(-21.8 + lx, 0.44, -24.6 + lz), Vector3(0.12, 0.84, 0.12), false)
	k.call("bx",  "td.trav",       Vector3(-21.8, 0.90, -24.6), Vector3(2.15, 0.12, 1.06), true)
	k.call("bx",  "td.banner.eye", Vector3(-21.8, 0.99, -24.6), Vector3(0.56, 0.06, 0.42), false)
	k.call("cyl", "td.celadon",    Vector3(-22.5, 1.10, -24.8), 0.10, 0.28, 10, false)
	k.call("cyl", "td.copper",     Vector3(-21.1, 1.06, -24.5), 0.12, 0.20, 10, false)
	k.call("cyl", "td.terra",      Vector3(-22.2, 1.06, -24.3), 0.08, 0.18, 8, false)
	# Organic tapered hanging dried highland herb bunches hung from the z=-23.0 beam by bold copper twine & hooks!
	var bunch_prof: Array[Vector2] = [
		Vector2(0.02, 0.00), Vector2(0.15, 0.12), Vector2(0.12, 0.34), Vector2(0.05, 0.56), Vector2(0.02, 0.66),
	]
	for hi in 5:
		var hx := -29.2 + float(hi) * 1.65
		var drop_y := 4.86 if hi % 2 == 0 else 5.00
		var cord_top := 5.88
		var cord_bot := drop_y + 0.56
		k.call("cyl", "td.copper", Vector3(hx, cord_top, -23.0), 0.055, 0.09, 8, false)
		k.call("cyl", "td.copper", Vector3(hx, (cord_top + cord_bot) * 0.5, -23.0), 0.028, cord_top - cord_bot, 8, false)
		k.call("lathe_at", "td.leaf" if hi % 2 == 0 else "td.leaf.ember", Vector2(hx, -23.0), bunch_prof, 10, drop_y)
	Parts.coldchain_chest(k, Vector3(-19.5, 0.02, -26.4), false)

	# ---- 5. Highland Herb & Root Store (x in [-34, -18], z in [-36, -28])
	Parts.amphora_rack(k, Vector3(-31.2, 0.02, -32.2), true, false)
	Parts.amphora_rack(k, Vector3(-20.8, 0.02, -32.2), true, false)
	k.call("bx", "td.cedar", Vector3(-26.0, 0.46, -34.5), Vector3(4.60, 0.88, 1.10), true)

	# ---- 6. Great Caravan Counting-House (x in [-18, -4], z in [-36, -12])
	k.call("bx", "td.rug", Vector3(-11.0, 0.032, -27.8), Vector3(6.80, 0.024, 7.60), false)
	for cz: float in [-33.0, -27.5, -22.0, -16.5]:
		k.call("bx", "td.beam",   Vector3(-17.62, 3.10, cz), Vector3(0.26, 6.16, 0.34), false)
		k.call("bx", "td.beam",   Vector3( -4.48, 3.10, cz), Vector3(0.28, 6.16, 0.34), false)
		k.call("bx", "td.carv.w", Vector3( -4.62, 5.88, cz), Vector3(0.42, 0.34, 0.44), false)
	# Woven Rayed-Eye wall hanging & caravan tally plaque dressing the Counting-House east ashlar wall!
	k.call("bx", "td.banner.eye", Vector3(-4.42, 3.35, -25.0), Vector3(0.08, 2.75, 1.55), false)
	k.call("bx", "td.gilt",       Vector3(-4.46, 4.78, -25.0), Vector3(0.12, 0.10, 1.72), false)
	k.call("bx", "td.banner.eye", Vector3(-4.42, 3.35, -30.2), Vector3(0.08, 2.75, 1.55), false)
	k.call("bx", "td.gilt",       Vector3(-4.46, 4.78, -30.2), Vector3(0.12, 0.10, 1.72), false)
	Parts.wall_apothecary_shelf(k, Vector3(-17.1, 0.02, -27.5), true)
	Parts.wall_apothecary_shelf(k, Vector3(-17.1, 0.02, -32.5), true)
	Parts.wall_apothecary_shelf(k, Vector3( -7.5, 0.02, -35.2), false)
	Parts.wall_apothecary_shelf(k, Vector3(-14.5, 0.02, -35.2), false)
	Parts.tithe_table(k, Vector3(-11.0, 0.02, -27.8))
	for sx: float in [-11.8, -10.2]:
		for sz: float in [-29.35, -26.25]:
			k.call("bx", "td.cedar", Vector3(sx, 0.39, sz), Vector3(0.54, 0.07, 0.54), true)
			for lx: float in [-0.19, 0.19]:
				for lz: float in [-0.19, 0.19]:
					k.call("bx", "td.beam", Vector3(sx + lx, 0.19, sz + lz), Vector3(0.08, 0.36, 0.08), false)
	Parts.coldchain_chest(k, Vector3(-6.2, 0.02, -28.0), false)
	Parts.coldchain_chest(k, Vector3(-6.2, 0.02, -25.8), false)
	k.call("cyl", "td.copper", Vector3(-6.6, 0.56, -31.8), 0.36, 0.72, 12, true)
	k.call("cyl", "td.ember",  Vector3(-6.6, 0.96, -31.8), 0.26, 0.10, 10, false)
	# Iron-strapped Sultan's tithe crates & wax-sealed coopered casks (replaces plain yellow wax cube!)
	k.call("bx",  "td.cedar",  Vector3(-6.4, 0.40, -21.6), Vector3(1.18, 0.76, 1.48), true)
	k.call("bx",  "td.iron",   Vector3(-6.4, 0.40, -21.6), Vector3(1.22, 0.10, 1.52), false)
	k.call("bx",  "td.iron",   Vector3(-6.4, 0.72, -21.6), Vector3(1.22, 0.08, 1.52), false)
	k.call("bx",  "td.wax",    Vector3(-6.4, 0.92, -21.8), Vector3(0.46, 0.24, 0.40), false)
	k.call("bx",  "td.wax",    Vector3(-6.4, 0.92, -21.2), Vector3(0.46, 0.24, 0.40), false)
	k.call("bx",  "td.copper", Vector3(-6.4, 1.06, -21.5), Vector3(0.28, 0.05, 0.28), false)
	# Coopered timber hearth-wax casks with bronze hoops
	var cask_prof: Array[Vector2] = [
		Vector2(0.32, 0.00), Vector2(0.42, 0.26), Vector2(0.44, 0.52), Vector2(0.40, 0.78), Vector2(0.32, 0.96),
	]
	for cz_k: float in [-17.4, -16.2]:
		k.call("lathe_at", "td.beam", Vector2(-6.4, cz_k), cask_prof, 12, 0.02)
		k.call("cyl", "td.copper", Vector3(-6.4, 0.26, cz_k), 0.43, 0.06, 12, false)
		k.call("cyl", "td.copper", Vector3(-6.4, 0.76, cz_k), 0.42, 0.06, 12, false)
		k.call("cyl", "td.wax",    Vector3(-6.4, 1.00, cz_k), 0.26, 0.06, 10, false)
	k.call("bx", "td.copper", Vector3(-11.0, 3.30, -35.58), Vector3(4.20, 1.80, 0.08), false)
	Parts.rayed_eye(k, Vector3(-11.0, 3.30, -35.50), "z", 0.72, false, 1.0)

	# ---- 7. Rich Warm Amber Tier-1 Firelight (shadowed south lamps & clamped north ranges -> ZERO exterior cornice bleed!)
	var south_lamps := [Vector3(-26.0, 4.30, -19.0), Vector3(-11.0, 4.30, -18.5)]
	for lp: Vector3 in south_lamps:
		Parts.hanging_lamp(k, lp, 6.18, "td.glow.fire")
		z.call("lamp", lp + Vector3(0, -0.45, 0), Color(1.00, 0.62, 0.22), 4.0, 12.5, true)
	var north_lamps := [Vector3(-26.0, 4.30, -25.0), Vector3(-11.0, 4.30, -27.8)]
	for lp: Vector3 in north_lamps:
		Parts.hanging_lamp(k, lp, 6.18, "td.glow.fire")
		z.call("lamp", lp + Vector3(0, -0.45, 0), Color(1.00, 0.62, 0.22), 4.0, 11.2, false)
	z.call("lamp", Vector3(-31.2, 1.45, -22.5), Color(1.00, 0.46, 0.12), 5.2,  9.5, false)  # roaring hearth glow!
	z.call("lamp", Vector3(-21.8, 2.30, -24.6), Color(1.00, 0.64, 0.24), 2.4,  9.5, false)  # warm ledger pool
	z.call("lamp", Vector3(-11.0, 2.40, -27.8), Color(1.00, 0.64, 0.24), 2.6, 10.0, false)  # warm tithe scales pool
	z.call("lamp", Vector3(-26.0, 3.40, -32.2), Color(1.00, 0.64, 0.26), 2.8, 11.5, false)

	# ---- 8. Interactive Prompts & Loot Chests
	z.call("u", "healers_hearth", Vector3(-31.8, 1.3, -22.5), "Warm hands by the Healers' Hall hearth", func() -> void:
		host.call("note", "healers_hearth")
	)
	z.call("u", "discharge_ledger", Vector3(-21.8, 1.2, -23.8), "Read the Public Patient Discharge Ledger", func() -> void:
		host.call("note", "discharge_ledger")
	)
	z.call("u", "tithe_scales", Vector3(-11.0, 1.3, -27.0), "Weigh & stamp Sultan's 10%/20% Haul Tithe", func() -> void:
		host.call("action_stamp_tithe")
	)
	z.call("u", "herb_racks", Vector3(-26.0, 1.3, -33.6), "Inspect the Highland Herb & Root Store", func() -> void:
		host.call("note", "herb_racks")
	)
	z.call("u", "chest_healers", Vector3(-19.5, 0.8, -25.6), "Open Apothecary Supply Chest", func() -> void:
		host.call("open_chest", "healers_chest")
	)
	z.call("u", "chest_counting", Vector3(-6.2, 0.8, -27.3), "Open Great Caravan Tally Strongbox", func() -> void:
		host.call("open_chest", "counting_chest")
	)
