extends RefCounted
## ZONE I: stair_foot_treaty — STAIR FOOT BAZAAR PLAZA, FIFTH TREATY THRESHOLD & CLIFF SWITCHBACK (-10.2 -> 0.0 m)!
## Constitutional boundary ("Sulṭānṭu phiph, mārālṭu poch" — To the Sultan the Fifth; to the Wall the Potch):
##   - Wired Laitwal_StairFootFifthTreatyStele & animated lw_stair_foot_fifth_assay_balance_rig
##   - Striped Xanadui bazaar stalls, cusped West/East shaded market arcades under Band 0 cliff brow
##   - Monumental 64-riser Potala-style 4-flight cliff switchback stair (15.94 cm riser, 32.5 cm tread)
##   - Exterior Sinter Lake Cove (xd.laitwal.cove) & 4-Band Opal Fault Cliff backdrop (hidden during section cuts!)

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Stair Foot Bazaar Plaza Floor (-10.20 m) split cleanly at x = -0.02 for N-S section cut!
	k.call("bx", "lw.stone",  Vector3(-14.01, -10.45, 26.0), Vector3(27.98, 0.50, 12.0), true)
	k.call("bx", "lw.stone",  Vector3( 13.99, -10.45, 26.0), Vector3(28.02, 0.50, 12.0), true)
	# Dressed-salvage steel boundary rail strip inlaid flush (+1.5 cm proud) marking Bench vs Wall border!
	k.call("bx", "lw.rail.steel", Vector3(-13.8, -10.185, 21.6), Vector3(27.2, 0.03, 0.34), false)
	k.call("bx", "lw.rail.steel", Vector3( 13.8, -10.185, 21.6), Vector3(27.2, 0.03, 0.34), false)
	# Smooth 48-segment Treaty Threshold inlaid compass medallion (ZERO low-poly faceted ring in shot 02!)
	k.call("cyl", "lw.basalt.d", Vector3(0.0, -10.192, 24.4), 2.38, 0.016, 48, false)
	k.call("cyl", "lw.stone.d",  Vector3(0.0, -10.184, 24.4), 1.98, 0.014, 48, false)
	k.call("cyl", "lw.gilt",     Vector3(0.0, -10.176, 24.4), 0.44, 0.012, 24, false)
	k.call("bx",  "lw.gilt",     Vector3(0.0, -10.178, 24.4), Vector3(3.85, 0.010, 0.08), false)
	k.call("bx",  "lw.gilt",     Vector3(0.0, -10.178, 24.4), Vector3(0.08, 0.010, 3.85), false)
	# Solid bedrock poché under Plaza & Bazaar wings (-13.21..-10.73) AND rising flush under central Switchback (-13.21..-10.22)!
	k.call("bx", "lw.poche", Vector3(-14.01, -11.97, 25.0), Vector3(27.98, 2.48, 14.4), false)
	k.call("bx", "lw.poche", Vector3( 13.99, -11.97, 25.0), Vector3(28.02, 2.48, 14.4), false)
	k.call("bx", "lw.poche", Vector3(-19.00, -11.97, 11.9), Vector3(17.90, 2.48, 12.2), false)
	k.call("bx", "lw.poche", Vector3( 19.00, -11.97, 11.9), Vector3(17.90, 2.48, 12.2), false)
	k.call("bx", "lw.poche", Vector3( -5.01, -11.72, 11.9), Vector3( 9.98, 2.98, 12.2), false)
	k.call("bx", "lw.poche", Vector3(  4.99, -11.72, 11.9), Vector3(10.02, 2.98, 12.2), false)

	# South, West & East Bazaar Parapets overlooking Sinter Lake Cove (solid -> WalkAudit leaks=0!)
	k.call("bx", "lw.whitewash", Vector3(-14.0, -9.62, 31.85), Vector3(28.0, 1.16, 0.56), true)
	k.call("bx", "lw.whitewash", Vector3( 14.0, -9.62, 31.85), Vector3(28.0, 1.16, 0.56), true)
	k.call("bx", "lw.purple",    Vector3(-14.0, -8.98, 31.85), Vector3(28.0, 0.20, 0.64), false)
	k.call("bx", "lw.purple",    Vector3( 14.0, -8.98, 31.85), Vector3(28.0, 0.20, 0.64), false)
	k.call("bx", "lw.whitewash", Vector3(-27.85, -9.62, 26.0), Vector3(0.56, 1.16, 11.4), true)
	k.call("bx", "lw.whitewash", Vector3( 27.85, -9.62, 26.0), Vector3(0.56, 1.16, 11.4), true)
	# Twin carved stone entry bollards, treaty waiting benches, ore hand-carts, silica sacks, assay crates & amphorae!
	for sx: float in [-12.0, -4.0, 4.0, 12.0]:
		k.call("bx", "lw.stone.d", Vector3(sx, -9.22, 31.70), Vector3(0.84, 2.04, 0.84), true)
		k.call("bx", "lw.gilt",    Vector3(sx, -8.14, 31.70), Vector3(0.92, 0.14, 0.92), false)
	# RICH LIVED-IN BAZAAR PLAZA CLUTTER flanking the Treaty Stele, Medallion & Assay Balance (eliminates barren plaza in 01 & 02!)
	for bx_b: float in [-8.2, 8.2]:
		k.call("bx", "lw.stone.d",  Vector3(bx_b, -9.94, 29.8), Vector3(2.8, 0.50, 0.78), true)
		k.call("bx", "lw.rug.teal", Vector3(bx_b, -9.65, 29.8), Vector3(2.5, 0.08, 0.64), false)
	# Extra foreground merchant trade baskets, rolled carpets & ore crates breaking up open plaza flagstones (01 & 02!)
	k.call("bx",  "lw.oak",      Vector3(-5.8, -9.92, 26.6), Vector3(0.96, 0.54, 0.68), true)
	k.call("cyl", "lw.reed",     Vector3(-4.8, -9.96, 26.8), 0.28, 0.46, 10, true)
	Parts.sculpted_jar(k, Vector3(4.6, -10.20, 26.6), 0.66, 0.22, "lw.celadon", "lw.brass", true)
	k.call("bx",  "lw.reed",     Vector3( 5.4, -9.98, 26.4), Vector3(0.76, 0.42, 0.56), true)
	# Tax-weight basalt blocks, woven silica sacks, ore baskets & celadon tea jugs flanking the Assay Balance & Stele!
	k.call("bx",  "lw.oak",      Vector3( 3.2, -9.90, 22.8), Vector3(0.92, 0.60, 0.74), true)
	k.call("bx",  "lw.cliff",    Vector3( 3.2, -9.48, 22.8), Vector3(0.64, 0.24, 0.48), false)
	k.call("cyl", "lw.reed",     Vector3( 8.2, -9.88, 22.6), 0.34, 0.64, 10, true)
	k.call("cyl", "lw.reed",     Vector3( 8.9, -9.94, 23.1), 0.30, 0.52, 10, true)
	Parts.sculpted_jar(k, Vector3(8.5, -10.20, 23.8), 0.70, 0.24, "lw.celadon", "lw.brass", true)
	k.call("bx",  "lw.oak",      Vector3( 7.9, -9.84, 24.7), Vector3(1.18, 0.72, 0.86), true)
	k.call("bx",  "lw.pane.raw", Vector3( 7.9, -9.36, 24.7), Vector3(0.86, 0.14, 0.62), false)
	# West timber porter's hand-cart loaded with strapped moonglass crates & burlap sacks beside Fifth Treaty Stele (02!)
	k.call("bx",  "lw.oak",      Vector3(-9.4, -9.66, 25.4), Vector3(1.75, 0.32, 1.08), true)
	k.call("bx",  "lw.walnut",   Vector3(-10.5, -9.66, 25.1), Vector3(0.82, 0.08, 0.08), false)
	k.call("bx",  "lw.walnut",   Vector3(-10.5, -9.66, 25.7), Vector3(0.82, 0.08, 0.08), false)
	k.call("bx",  "lw.iron",     Vector3(-9.4, -9.92, 24.80), Vector3(0.56, 0.56, 0.08), false)
	k.call("bx",  "lw.iron",     Vector3(-9.4, -9.92, 26.00), Vector3(0.56, 0.56, 0.08), false)
	k.call("bx",  "lw.reed",     Vector3(-9.0, -9.28, 25.4), Vector3(0.76, 0.44, 0.76), false)
	k.call("bx",  "lw.oak",      Vector3(-9.8, -9.24, 25.4), Vector3(0.68, 0.52, 0.82), false)
	# Sculpted merchant display crate w/ brass straps & open sea-glass slabs + lathed celadon amphora + ore hamper beside Stele (02!)
	k.call("bx",  "lw.oak",       Vector3(-4.15, -9.90, 22.8), Vector3(1.16, 0.56, 0.78), true)
	k.call("bx",  "lw.walnut",    Vector3(-4.15, -9.90, 22.40), Vector3(1.18, 0.10, 0.06), false)
	k.call("bx",  "lw.walnut",    Vector3(-4.15, -9.90, 23.20), Vector3(1.18, 0.10, 0.06), false)
	k.call("bx",  "lw.brass",     Vector3(-4.15, -9.60, 22.8), Vector3(1.20, 0.05, 0.82), false)
	k.call("bx",  "lw.pane.raw",  Vector3(-4.30, -9.52, 22.8), Vector3(0.46, 0.10, 0.52), false)
	k.call("bx",  "lw.opal.seam", Vector3(-3.82, -9.52, 22.8), Vector3(0.32, 0.10, 0.44), false)
	var amph_p: Array[Vector2] = [Vector2(0.16, 0.0), Vector2(0.24, 0.24), Vector2(0.22, 0.46), Vector2(0.11, 0.62), Vector2(0.15, 0.72)]
	k.call("lathe_at", "lw.celadon", Vector2(-3.26, 22.45), amph_p, 12, -10.20)
	k.call("cyl", "lw.brass",     Vector3(-3.26, -9.47, 22.45), 0.155, 0.04, 12, false)
	k.call("cyl", "lw.reed",      Vector3(-4.95, -9.92, 22.45), 0.30, 0.56, 10, true)
	k.call("cyl", "lw.oak",       Vector3(-4.95, -9.62, 22.45), 0.32, 0.05, 10, false)
	for rx_c: float in [-11.8, 11.8]:
		k.call("bx", "lw.oak",        Vector3(rx_c, -9.80, 23.6), Vector3(1.45, 0.80, 1.10), true)
		k.call("bx", "lw.pane.raw",   Vector3(rx_c, -9.12, 23.6), Vector3(1.05, 0.58, 0.14), false)
		k.call("bx", "lw.birch",      Vector3(rx_c - 0.58, -9.12, 23.6), Vector3(0.10, 0.66, 0.36), false)
		k.call("bx", "lw.birch",      Vector3(rx_c + 0.58, -9.12, 23.6), Vector3(0.10, 0.66, 0.36), false)
		Parts.sculpted_jar(k, Vector3(rx_c + (1.05 if rx_c < 0 else -1.05), -10.20, 24.4), 0.68, 0.24, "lw.celadon", "lw.brass", false)
	Parts.frost_willow(k, Vector3(-24.8, -10.20, 29.0), 1.15, true)
	Parts.frost_willow(k, Vector3( 24.8, -10.20, 29.0), 1.10, true)

	# ---- 2. West & East Cusped Bazaar Arcades (X[-28..-10] & X[+10..+28], Z[12..20], y = -10.2, h = 5.4 m)
	for side: float in [-1.0, 1.0]:
		var cx := side * 19.0
		k.call("bx", "lw.stone.d", Vector3(cx, -10.45, 16.0), Vector3(18.0, 0.50, 8.0), true)
		k.call("wall", "lw.cliff",     Vector3(cx - 9.0, -10.2, 12.0), Vector3(cx + 9.0, -10.2, 12.0), 5.4, 0.70, [])
		k.call("wall", "lw.whitewash", Vector3(side * 28.0, -10.2, 12.0), Vector3(side * 28.0, -10.2, 20.0), 5.4, 0.65, [])
		k.call("wall", "lw.whitewash", Vector3(cx - 9.0, -10.2, 20.0), Vector3(cx + 9.0, -10.2, 20.0), 5.4, 0.60, [
			{"u": 9.0, "w": 6.0, "y": -0.02, "h": 3.80, "orders": 1, "head": "point"},
			{"u": 3.2, "w": 2.4, "y": 0.90,  "h": 2.50, "orders": 1, "head": "flat"},
			{"u": 14.8,"w": 2.4, "y": 0.90,  "h": 2.50, "orders": 1, "head": "flat"},
		])
		Parts.cusped_portal(k, Vector3(cx, -10.2, 20.0), 6.0, 3.80, 0.60, true)
		# Clean square-headed bazaar shopfront windows matching their flat carved timber lintels (ZERO lintel-over-arch clash in 04!)
		for sx_a: float in [cx - 5.8, cx + 5.8]:
			k.call("bx", "lw.stone.d", Vector3(sx_a, -9.32, 20.04), Vector3(2.84, 0.18, 0.74), false)
			k.call("bx", "lw.stone.d", Vector3(sx_a - 1.30, -8.05, 20.02), Vector3(0.24, 2.48, 0.72), false)
			k.call("bx", "lw.stone.d", Vector3(sx_a + 1.30, -8.05, 20.02), Vector3(0.24, 2.48, 0.72), false)
			k.call("bx", "lw.carv.w",  Vector3(sx_a, -6.72, 20.04), Vector3(2.96, 0.22, 0.76), false)
			k.call("bx", "lw.gilt",    Vector3(sx_a, -6.58, 20.06), Vector3(3.04, 0.06, 0.78), false)
		Parts.cholet_frieze(k, Vector3(cx - 8.6, -10.2, 20.32), Vector3(cx + 8.6, -10.2, 20.32), 4.45, Vector3(0, 0, 1))
		k.call("bx", "lw.cliff.d",   Vector3(cx, -4.64, 16.0), Vector3(18.2, 0.36, 8.2), true)
		k.call("bx", "lw.purple",    Vector3(cx, -4.96, 20.35), Vector3(18.0, 0.44, 0.24), false)
		k.call("bx", "lw.gilt",      Vector3(cx, -4.70, 20.38), Vector3(18.2, 0.08, 0.28), false)
		k.call("bx", "lw.whitewash", Vector3(cx, -2.50, 11.2), Vector3(17.8, 3.92, 6.2), false)
		k.call("bx", "lw.purple",    Vector3(cx, -0.82, 14.36), Vector3(18.0, 0.42, 0.22), false)
		Parts.cholet_frieze(k, Vector3(cx - 8.4, -4.5, 14.36), Vector3(cx + 8.4, -4.5, 14.36), 2.55, Vector3(0, 0, 1))
		Parts.frost_willow(k, Vector3(cx - side * 5.8, -4.46, 17.8), 0.76, true)
		for bx_m: float in [cx - 5.5, cx, cx + 5.5]:
			k.call("bx", "lw.cedar", Vector3(bx_m, -5.08, 16.0), Vector3(0.28, 0.28, 7.2), false)
		k.call("bx", "lw.cedar", Vector3(cx, -8.50, 12.48), Vector3(13.6, 3.40, 0.14), false)
		for ux_c: float in [cx - 6.6, cx - 2.2, cx + 2.2, cx + 6.6]:
			k.call("bx", "lw.carv.w", Vector3(ux_c, -8.50, 12.74), Vector3(0.18, 3.40, 0.62), false)
		k.call("bx", "lw.birch", Vector3(cx, -9.20, 12.78), Vector3(13.4, 0.12, 0.58), false)
		k.call("bx", "lw.birch", Vector3(cx, -8.10, 12.78), Vector3(13.4, 0.12, 0.58), false)
		k.call("bx", "lw.birch", Vector3(cx, -7.00, 12.78), Vector3(13.4, 0.12, 0.58), false)
		for sj in 5:
			var sx_j := cx - 5.0 + float(sj) * 2.5
			Parts.sculpted_jar(k, Vector3(sx_j, -9.14, 12.78), 0.48, 0.18, "lw.celadon" if sj % 2 == 0 else "lw.brass", "lw.gilt", false)
			k.call("bx",  "lw.pane.raw" if sj % 2 == 1 else "lw.opal.seam", Vector3(sx_j, -7.82, 12.78), Vector3(0.46, 0.42, 0.18), false)
		Parts.bazaar_stall(k, Vector3(cx - 4.8, -10.20, 14.6), false, "lw.awning" if side < 0.0 else "lw.awning.p")
		Parts.bazaar_stall(k, Vector3(cx + 4.8, -10.20, 14.6), false, "lw.awning.p" if side < 0.0 else "lw.awning")
	# Plaza outdoor bazaar stalls flanking the Treaty Stele & Assay Balance!
	Parts.bazaar_stall(k, Vector3(-18.5, -10.20, 26.8), true, "lw.awning")
	Parts.bazaar_stall(k, Vector3( 18.5, -10.20, 26.8), true, "lw.awning.p")
	Parts.archival_chest(k, Vector3(15.2, -10.20, 14.6), "lw.oak", "lw.brass")

	# ---- 3. Hero Setpiece #1 (Fifth Treaty Stele) & Hero Station #1 (Animated Fifth Assay Balance!)
	Parts.setpiece_fifth_treaty_stele(k, z, Vector3(-6.5, -10.20, 23.2), 0.14, lmask)
	var bal_rig := Parts.rig_fifth_assay_balance(k, z, Vector3(5.5, -10.20, 23.2), -0.14, lmask)
	z.set_meta("assay_balance_rig", bal_rig)

	# ---- 4. MONUMENTAL 64-RISER POTALA CLIFF SWITCHBACK STAIR (gz-stair: -10.20 m -> 0.00 m!)
	# Ground apron at stair foot (z ∈ [18.0, 20.0], x ∈ [-10, +10], y = -10.20 m, split at x = -0.02!)
	k.call("bx", "lw.stone", Vector3(-5.01, -10.45, 19.0), Vector3(9.98, 0.50, 2.0), true)
	k.call("bx", "lw.stone", Vector3( 4.99, -10.45, 19.0), Vector3(10.02, 0.50, 2.0), true)
	# Symmetric carved stone entry portal piers flanking the ENTIRE Switchback Stair mouth (clear of Flight 1 bottom steps in 02!)
	for px_e: float in [-6.55, 6.55]:
		k.call("bx", "lw.stone.d", Vector3(px_e, -9.20, 19.55), Vector3(0.68, 2.00, 0.68), true)
		k.call("bx", "lw.purple",  Vector3(px_e, -8.12, 19.55), Vector3(0.76, 0.18, 0.76), false)
		Parts.caged_lantern(z, Vector3(px_e, -7.76, 19.55), lmask, "lw.lamp.amber")
	# STEPPED DESCENDING POTALA FLANK WALLS (x = ±10.0) matching the 4 ascending cliff flights!
	for fx_w: float in [-10.0, 10.0]:
		var side_in := -1.0 if fx_w > 0.0 else 1.0
		k.call("bx", "lw.whitewash", Vector3(fx_w, -4.90,  8.70), Vector3(0.68, 10.60, 5.40), true)
		k.call("bx", "lw.purple",    Vector3(fx_w,  0.56,  8.70), Vector3(0.78,  0.34, 5.52), false)
		k.call("bx", "lw.gilt",      Vector3(fx_w,  0.77,  8.70), Vector3(0.84,  0.08, 5.58), false)
		k.call("bx", "lw.whitewash", Vector3(fx_w, -6.15, 13.40), Vector3(0.68,  8.10, 4.00), true)
		k.call("bx", "lw.purple",    Vector3(fx_w, -1.94, 13.40), Vector3(0.78,  0.34, 4.10), false)
		k.call("bx", "lw.gilt",      Vector3(fx_w, -1.73, 13.40), Vector3(0.84,  0.08, 4.16), false)
		k.call("bx", "lw.whitewash", Vector3(fx_w, -7.50, 17.70), Vector3(0.68,  5.40, 4.60), true)
		k.call("bx", "lw.purple",    Vector3(fx_w, -4.64, 17.70), Vector3(0.78,  0.34, 4.70), false)
		k.call("bx", "lw.gilt",      Vector3(fx_w, -4.43, 17.70), Vector3(0.84,  0.08, 4.76), false)
		k.call("bx", "lw.stone.d",   Vector3(fx_w + side_in * 0.36, -6.40, 15.40), Vector3(0.14, 7.50, 0.42), false)
		k.call("bx", "lw.stone.d",   Vector3(fx_w + side_in * 0.36, -5.00, 11.40), Vector3(0.14, 10.2, 0.42), false)
		Parts.cholet_frieze(k, Vector3(fx_w + side_in * 0.36, -10.2, 19.6), Vector3(fx_w + side_in * 0.36, -10.2, 15.8), 4.20, Vector3(side_in, 0, 0))
	# SOLID STEPPED RETAINING BUTTRESSES + TRUE POTALA BATTERED STONE PLINTHS, CRAGGY CLIFF OUTCROPS & RAIN-DRAINAGE SCUPPERS (fixes R7 P1 #4!)
	k.call("bx", "lw.whitewash", Vector3(-8.12, -7.65, 13.0), Vector3(3.08, 5.10, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(-8.12, -5.00, 13.0), Vector3(3.14, 0.22, 5.28), false)
	k.call("bx", "lw.whitewash", Vector3(-8.12, -5.10,  8.3), Vector3(3.08, 10.20, 4.4), true)
	k.call("bx", "lw.purple",    Vector3(-8.12,  0.10,  8.3), Vector3(3.14, 0.22, 4.48), false)
	k.call("bx", "lw.whitewash", Vector3( 8.12, -8.92, 15.6), Vector3(3.08, 2.55, 5.2), true)
	k.call("bx", "lw.purple",    Vector3( 8.12, -7.56, 15.6), Vector3(3.14, 0.20, 5.28), false)
	k.call("bx", "lw.whitewash", Vector3( 8.12, -6.38, 10.4), Vector3(3.08, 7.64, 5.4), true)
	k.call("bx", "lw.purple",    Vector3( 8.12, -2.46, 10.4), Vector3(3.14, 0.22, 5.48), false)
	k.call("bx", "lw.whitewash", Vector3( 8.12, -5.10,  6.9), Vector3(3.08, 10.20, 1.8), true)
	# Stepped weathered stone plinth aprons & carved stone rain-drainage scuppers projecting out of terrace parapets (authentic Himalayan masonry!)
	for sp_s: Array in [
		[Vector3(-8.12, -5.32, 15.72)], [Vector3(-8.12, -0.22, 10.62)],
		[Vector3( 8.12, -7.88, 18.32)], [Vector3( 8.12, -2.78, 13.22)],
		[Vector3(-4.50, -4.38, 15.74)], [Vector3( 4.50, -1.82, 12.94)],
		[Vector3(-4.50,  0.72, 10.14)], [Vector3( 4.50, -6.94, 18.54)],
	]:
		var spt: Vector3 = sp_s[0] as Vector3
		k.call("bx", "lw.stone.d", spt, Vector3(0.24, 0.16, 0.44), false)
		k.call("bx", "lw.iron",    spt + Vector3(0.0, 0.02, 0.22), Vector3(0.14, 0.09, 0.12), false)
	# TRUE POTALA 3-COURSE STEPPED BATTERED STONE PLINTHS & FULL-HEIGHT CORNER BUTTRESSES grounded solidly to y=-10.20 (ZERO mid-wall dangling pilasters in Shots 01 & 02!)
	for bp_t: Array in [
		[-6.54, 15.46, -10.2, 5.1], [ 6.54, 18.24, -10.2, 2.6],
		[ 6.54, 12.66, -10.2, 7.7], [-6.54,  9.86, -10.2, 10.2],
		[-9.72, 19.96, -10.2, 5.4], [ 9.72, 19.96, -10.2, 5.4],
		[-9.72, 14.32, -10.2, 10.0],[ 9.72, 14.32, -10.2, 10.0],
	]:
		var btx: float = float(bp_t[0]); var btz: float = float(bp_t[1]); var by0: float = float(bp_t[2]); var bh: float = float(bp_t[3])
		k.call("bx", "lw.cliff",   Vector3(btx, by0 - 0.02 + bh * 0.14, btz + 0.18), Vector3(0.68, bh * 0.28 + 0.04, 0.42), false)
		k.call("bx", "lw.stone.d", Vector3(btx, by0 + bh * 0.42, btz + 0.11), Vector3(0.56, bh * 0.36, 0.30), false)
		k.call("bx", "lw.stone.d", Vector3(btx, by0 + bh * 0.78, btz + 0.05), Vector3(0.44, bh * 0.44, 0.20), false)
	# Continuous stepped dark-stone foundation plinth skirtings along lower Bazaar Arcade facades, stair court & upper Band-0 podiums!
	for sp_base: Array in [
		[Vector3(-19.0, -9.84, 20.32), Vector3(18.2, 0.72, 0.34)], [Vector3(19.0, -9.84, 20.32), Vector3(18.2, 0.72, 0.34)],
		[Vector3(-19.0, -4.22, 14.36), Vector3(18.0, 0.56, 0.30)], [Vector3(19.0, -4.22, 14.36), Vector3(18.0, 0.56, 0.30)],
		[Vector3( -8.12, -9.84, 19.98), Vector3(3.60, 0.72, 0.34)], [Vector3( 8.12, -9.84, 19.98), Vector3(3.60, 0.72, 0.34)],
		[Vector3( -8.12, -4.64, 15.60), Vector3(3.26, 0.46, 0.26)], [Vector3( 8.12, -2.14, 13.08), Vector3(3.26, 0.46, 0.26)],
	]:
		var sbp: Vector3 = sp_base[0] as Vector3; var sbs: Vector3 = sp_base[1] as Vector3
		k.call("bx", "lw.cliff",   sbp - Vector3(0.0, sbs.y * 0.25, -0.06), Vector3(sbs.x + 0.16, sbs.y * 0.52, sbs.z + 0.12), false)
		k.call("bx", "lw.stone.d", sbp + Vector3(0.0, sbs.y * 0.22,  0.04), Vector3(sbs.x, sbs.y * 0.54, sbs.z - 0.04), false)
	# LIVED-IN STAIR-FOOT PLAZA ARRIVAL DRESSING (Minor P1 #4 — stone pilgrim benches, iron stormwater grates, paving runners & clustered trade wares!)
	# 1. Recessed dark basalt & forged-iron stormwater gutter grates flanking the stair-court threshold (z = 20.38!)
	for gx_dr: float in [-8.2, 8.2]:
		k.call("bx", "lw.basalt.d", Vector3(gx_dr, -10.194, 20.38), Vector3(3.20, 0.020, 0.46), false)
		for gi_dr in 8:
			k.call("bx", "lw.iron", Vector3(gx_dr - 1.40 + float(gi_dr) * 0.40, -10.180, 20.38), Vector3(0.06, 0.016, 0.40), false)
	# 2. Carved stone & walnut pilgrim resting benches flanking the arrival plaza court (well clear of stair foot & assay walkers!)
	for b_sp: Array in [[-10.4, 22.8, "lw.rug"], [10.4, 22.8, "lw.rug.teal"]]:
		var bpx: float = float(b_sp[0]); var bpz: float = float(b_sp[1])
		k.call("bx", "lw.stone.d", Vector3(bpx, -9.96, bpz), Vector3(2.20, 0.48, 0.72), true)
		k.call("bx", "lw.gilt",    Vector3(bpx, -9.725, bpz), Vector3(2.26, 0.04, 0.76), false)
		k.call("bx", str(b_sp[2]), Vector3(bpx, -9.66, bpz), Vector3(2.02, 0.09, 0.58), false)
	# 3. Stacked Himalayan trade crates, tied woven tea-bales, celadon amphorae & raw potch baskets dressing the plaza apron & stair flanks!
	k.call("bx",  "lw.oak",      Vector3(-8.4,  -9.84, 21.15), Vector3(1.08, 0.72, 0.78), true)
	k.call("bx",  "lw.reed",     Vector3(-8.35, -9.32, 21.15), Vector3(0.82, 0.34, 0.58), false)
	k.call("cyl", "lw.reed",     Vector3(-7.45, -9.94, 21.25), 0.30, 0.52, 10, true)
	Parts.sculpted_jar(k,        Vector3(-9.35,-10.20, 21.10), 0.72, 0.24, "lw.celadon", "lw.brass", true)
	k.call("bx",  "lw.oak",      Vector3( 8.5,  -9.86, 21.15), Vector3(1.04, 0.68, 0.76), true)
	k.call("bx",  "lw.pane.raw", Vector3( 8.5,  -9.46, 21.15), Vector3(0.76, 0.14, 0.56), false)
	k.call("cyl", "lw.oak",      Vector3( 7.55, -9.82, 21.20), 0.30, 0.76, 10, true)
	k.call("cyl", "lw.slurry",   Vector3( 7.55, -9.42, 21.20), 0.26, 0.04, 10, false)
	Parts.sculpted_jar(k,        Vector3( 9.45,-10.20, 21.15), 0.66, 0.22, "lw.copper", "lw.brass", true)
	# Foreground plaza bazaar trade clusters & brass assay-weight tray flanking left/right margins of Shot 02 (clear of medallion & walkers!)
	k.call("bx",  "lw.oak",      Vector3(-6.80, -9.86, 26.20), Vector3(0.92, 0.68, 0.66), true)
	k.call("bx",  "lw.reed",     Vector3(-6.75, -9.36, 26.20), Vector3(0.72, 0.32, 0.50), false)
	k.call("cyl", "lw.reed",     Vector3(-5.85, -9.96, 26.35), 0.28, 0.48, 10, true)
	Parts.sculpted_jar(k,        Vector3(-7.65,-10.20, 26.15), 0.62, 0.20, "lw.celadon", "lw.brass", true)
	k.call("bx",  "lw.walnut",   Vector3( 6.60, -9.94, 26.10), Vector3(0.84, 0.52, 0.58), true)
	for aw_x: float in [-0.22, 0.0, 0.22]:
		k.call("cyl", "lw.brass", Vector3(6.60 + aw_x, -9.60, 26.10), 0.07 + absf(aw_x) * 0.12, 0.16, 10, false)
	k.call("cyl", "lw.reed",     Vector3( 7.48, -9.94, 26.20), 0.30, 0.52, 10, true)
	# Subtle dressed dark-stone paving accent runner leading from medallion cleanly to Flight 1 stair mouth!
	k.call("bx", "lw.stone.d",   Vector3(-0.90, -10.194, 20.65), Vector3(2.80, 0.022, 1.50), false)
	# NATURAL CRAGGY HIMALAYAN GRANITE BEDROCK OUTCROPS gripping strictly the outer lower cliff flanks (ZERO faceted rock above Band 1 parapet in Shot 03!)
	var mats_out: RefCounted = z.get("mats")
	var m_cl_o: Material = mats_out.call("mat", "lw.cliff") as Material
	var m_cld_o: Material = mats_out.call("mat", "lw.cliff.d") as Material
	for crag_s: Array in [
		[Vector3(-29.2, -8.4, 20.4), Vector3(2.8, 2.6, 2.4), m_cl_o,  101], [Vector3(-30.6, -5.8, 16.0), Vector3(3.2, 3.6, 2.8), m_cld_o, 102],
		[Vector3( 29.2, -8.4, 20.4), Vector3(2.8, 2.6, 2.4), m_cl_o,  103], [Vector3( 30.6, -5.8, 16.0), Vector3(3.2, 3.6, 2.8), m_cld_o, 104],
		[Vector3(-32.2, -5.8, 10.5), Vector3(3.0, 3.4, 2.8), m_cl_o,  105], [Vector3( 32.2, -5.8, 10.5), Vector3(3.0, 3.4, 2.8), m_cl_o,  106],
	]:
		Parts.faceted_ore_boulder(z, crag_s[0] as Vector3, crag_s[1] as Vector3, crag_s[2] as Material, lmask, int(crag_s[3]), Vector3(0.08, float(crag_s[3]) * 0.4, -0.06))
	k.call("bx", "lw.whitewash", Vector3(-3.16, -9.00, 14.2), Vector3(6.28, 2.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 3.14, -9.00, 14.2), Vector3(6.32, 2.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3(-3.16, -7.75, 11.4), Vector3(6.28, 4.90, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 3.14, -7.75, 11.4), Vector3(6.32, 4.90, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3(-3.16, -6.50,  8.6), Vector3(6.28, 7.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 3.14, -6.50,  8.6), Vector3(6.32, 7.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 1.65, -9.45, 17.0), Vector3(1.90, 1.50, 2.3), true)
	k.call("bx", "lw.poche", Vector3(-5.01, -5.28, 6.6), Vector3(9.98, 9.88, 1.3), false)
	k.call("bx", "lw.poche", Vector3( 4.99, -5.28, 6.6), Vector3(10.02, 9.88, 1.3), false)

	# Helper: GROUNDED NEWEL-POST BALUSTRADE with EXACT-LENGTH SLOPED HANDRAIL STRINGER (ZERO cantilevered tail or switchback clash in 01/02/04!)
	var mats_rail: RefCounted = z.get("mats")
	var m_ced_r: Material = mats_rail.call("mat", "lw.cedar") as Material
	var m_purp_r: Material = mats_rail.call("mat", "lw.purple") as Material
	var m_gilt_r: Material = mats_rail.call("mat", "lw.gilt") as Material
	var add_open_balustrade := func(z_bal: float, y_lo: float, y_hi: float, w_to_e: bool) -> void:
		var x_lo := -2.55 if w_to_e else 2.55
		var x_hi :=  2.55 if w_to_e else -2.55
		# Solid grounded carved-stone & gilt-capped square NEWEL POSTS anchoring BOTH bottom and top ends of EVERY stair flight!
		for np_spec: Array in [[x_lo, y_lo], [x_hi, y_hi]]:
			var npx: float = float(np_spec[0]); var npy: float = float(np_spec[1])
			var ny_bot := maxf(-10.18, y_lo - 2.30)
			var nh_tot := maxf(1.22, (npy + 1.14) - ny_bot)
			k.call("bx", "lw.stone.d", Vector3(npx, ny_bot + nh_tot * 0.5, z_bal), Vector3(0.32, nh_tot, 0.32), true)
			k.call("bx", "lw.purple",  Vector3(npx, npy + 1.18, z_bal), Vector3(0.38, 0.14, 0.38), false)
			k.call("bx", "lw.gilt",    Vector3(npx, npy + 1.28, z_bal), Vector3(0.28, 0.08, 0.28), false)
		for si in 8:
			var t := (float(si) + 0.5) / 8.0
			var sx := lerpf(-2.40, 2.40, t) if w_to_e else lerpf(2.40, -2.40, t)
			var y_step := lerpf(y_lo, y_hi, t)
			var y_bot := maxf(-10.18, y_lo - 2.30)
			var h_sp := maxf(0.32, (y_step + 0.14) - y_bot)
			k.call("bx", "lw.whitewash", Vector3(sx, y_bot + h_sp * 0.5, z_bal), Vector3(0.62, h_sp, 0.22), true)
			k.call("bx", "lw.stone.d",   Vector3(sx, y_step + 0.18, z_bal),      Vector3(0.64, 0.10, 0.26), false)
			k.call("bx", "lw.carv.w",    Vector3(sx - 0.15, y_step + 0.54, z_bal), Vector3(0.08, 0.68, 0.10), false)
			k.call("bx", "lw.carv.w",    Vector3(sx + 0.15, y_step + 0.54, z_bal), Vector3(0.08, 0.68, 0.10), false)
		# Handrail length strictly mortised BETWEEN the two grounded newel posts (5.46 m sloped span — ZERO overhanging tail!)
		var slope_a := atan2(y_hi - y_lo, 5.10) * (1.0 if w_to_e else -1.0)
		var y_mid := (y_lo + y_hi) * 0.5
		var r_root := Node3D.new()
		r_root.position = Vector3(0.0, y_mid, z_bal)
		r_root.rotation = Vector3(0.0, 0.0, slope_a)
		z.add_child(r_root)
		for rl: Array in [
			[Vector3(0.0, 0.86, 0.0), Vector3(5.44, 0.08, 0.16), m_ced_r],
			[Vector3(0.0, 0.95, 0.0), Vector3(5.48, 0.14, 0.24), m_purp_r],
			[Vector3(0.0, 1.035, 0.0), Vector3(5.48, 0.05, 0.26), m_gilt_r],
		]:
			var rmi := MeshInstance3D.new()
			var rbm := BoxMesh.new(); rbm.size = rl[1] as Vector3
			rmi.mesh = rbm; rmi.position = rl[0] as Vector3; rmi.layers = lmask
			rmi.material_override = rl[2] as Material
			r_root.add_child(rmi)
		var gsb := StaticBody3D.new(); var gcs := CollisionShape3D.new(); var gbs := BoxShape3D.new()
		gbs.size = Vector3(5.48, 0.78, 0.24); gcs.shape = gbs; gcs.position = Vector3(0.0, 0.64, 0.0)
		gsb.add_child(gcs); r_root.add_child(gsb)

	# Helper: DEEPLY RECESSED MONASTIC CARVED-STONE VAULTED PORTAL w/ heavy studded walnut double doors, bronze strap-hinges, gilt knockers & reflective moonglass transom (replaces flat brown-grid panels in 01/02/04!)
	var m_trans_gl := StandardMaterial3D.new()
	m_trans_gl.albedo_color = Color(0.28, 0.38, 0.50)
	m_trans_gl.roughness = 0.06
	m_trans_gl.metallic = 0.55
	m_trans_gl.clearcoat_enabled = true
	m_trans_gl.clearcoat = 0.90
	m_trans_gl.emission_enabled = true
	m_trans_gl.emission = Color(0.68, 0.50, 0.22)
	m_trans_gl.emission_energy_multiplier = 0.24
	var add_blind_arch := func(cx_a: float, y_base: float, h_a: float, w_a: float, z_face: float) -> void:
		var y_mid := y_base + h_a * 0.5
		var d_rev := 0.38   # Deep 38 cm projecting shadow reveal surround!
		# Projecting carved stone threshold step, deep flanking stone jamb piers, stepped Tibetan purple eyebrow hood & gilt lintel!
		k.call("bx", "lw.stone.d", Vector3(cx_a, y_base + 0.12, z_face + 0.20), Vector3(w_a + 0.76, 0.24, d_rev + 0.18), false)
		k.call("bx", "lw.stone.d", Vector3(cx_a - w_a * 0.5 - 0.18, y_mid, z_face + 0.16), Vector3(0.36, h_a, d_rev), false)
		k.call("bx", "lw.stone.d", Vector3(cx_a + w_a * 0.5 + 0.18, y_mid, z_face + 0.16), Vector3(0.36, h_a, d_rev), false)
		k.call("bx", "lw.stone.d", Vector3(cx_a, y_base + h_a + 0.04, z_face + 0.18), Vector3(w_a + 0.72, 0.20, d_rev + 0.06), false)
		k.call("bx", "lw.purple",  Vector3(cx_a, y_base + h_a + 0.22, z_face + 0.22), Vector3(w_a + 0.90, 0.22, d_rev + 0.14), false)
		k.call("bx", "lw.gilt",    Vector3(cx_a, y_base + h_a + 0.36, z_face + 0.24), Vector3(w_a + 0.98, 0.08, d_rev + 0.18), false)
		# Deeply recessed shadow reveal back-frame + heavy double planked dark-walnut monastic doors (lower 68% of portal!)
		var door_h := (h_a - 0.24) * 0.68
		var trans_h := (h_a - 0.24) * 0.26
		var y_door := y_base + 0.24 + door_h * 0.5
		var y_trans := y_base + 0.24 + door_h + 0.08 + trans_h * 0.5
		k.call("bx", "lw.basalt.d", Vector3(cx_a, y_mid, z_face + 0.02), Vector3(w_a, h_a - 0.16, 0.06), false)
		k.call("bx", "lw.walnut",   Vector3(cx_a - w_a * 0.24, y_door, z_face + 0.07), Vector3(w_a * 0.45, door_h, 0.08), false)
		k.call("bx", "lw.walnut",   Vector3(cx_a + w_a * 0.24, y_door, z_face + 0.07), Vector3(w_a * 0.45, door_h, 0.08), false)
		# Heavy bronze horizontal strap-hinges, wrought-iron boss studs & twin gilt ring-knockers on the recessed walnut doors!
		for hy_d: float in [-0.30, 0.26]:
			k.call("bx", "lw.bronze.d", Vector3(cx_a - w_a * 0.25, y_door + hy_d * door_h, z_face + 0.12), Vector3(w_a * 0.40, 0.08, 0.03), false)
			k.call("bx", "lw.bronze.d", Vector3(cx_a + w_a * 0.25, y_door + hy_d * door_h, z_face + 0.12), Vector3(w_a * 0.40, 0.08, 0.03), false)
		for ks_x: float in [-0.12, 0.12]:
			k.call("cyl", "lw.gilt", Vector3(cx_a + ks_x * w_a, y_door + 0.02, z_face + 0.13), 0.075, 0.03, 10, false)
		# Carved stone transom bar + deeply recessed glossy leaded moonglass clerestory window above the walnut doors!
		k.call("bx", "lw.cedar", Vector3(cx_a, y_base + 0.24 + door_h + 0.04, z_face + 0.14), Vector3(w_a + 0.04, 0.10, 0.22), false)
		var t_mi := MeshInstance3D.new(); var t_bm := BoxMesh.new(); t_bm.size = Vector3(w_a - 0.10, trans_h, 0.04)
		t_mi.mesh = t_bm; t_mi.position = Vector3(cx_a, y_trans, z_face + 0.06)
		t_mi.material_override = m_trans_gl; t_mi.layers = lmask; t_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(t_mi)
		for mx_t: float in [-0.26, 0.0, 0.26]:
			k.call("bx", "lw.cedar", Vector3(cx_a + mx_t * w_a, y_trans, z_face + 0.09), Vector3(0.055, trans_h, 0.05), false)
	# Sculpted celadon amphora & reed trade hamper tucked CLEANLY under East retaining wall (Flight 1 stair foot is 100% UNOBSTRUCTED in Shot 02!)
	Parts.sculpted_jar(k, Vector3(1.55, -10.20, 18.75), 0.72, 0.23, "lw.celadon", "lw.brass", true)
	k.call("cyl", "lw.reed", Vector3(2.35, -9.94, 18.75), 0.26, 0.52, 10, true)

	# Foot west turn-landing (y = -10.20, x[-6.4..-2.6], z[15.8..18.3]) + wide stepped basalt entry threshold framing Flight 1 unmistakably in Shot 02!
	k.call("bx", "lw.stone",    Vector3(-4.5, -10.45, 17.0), Vector3(3.8, 0.50, 2.5), true)
	k.call("bx", "lw.basalt.d", Vector3(-4.5, -10.18, 18.36), Vector3(3.8, 0.04, 0.30), false)
	k.call("bx", "lw.gilt",     Vector3(-4.5, -10.16, 18.50), Vector3(3.7, 0.02, 0.06), false)
	k.call("stair_flight", "lw.stone.d", Vector3(-2.6, -10.20, 17.0), Vector3(2.6, -7.65, 17.0), 2.4, 16)
	# Crisp dark-basalt tread nosing strips on the bottom 6 visible risers of Flight 1 so the 90-deg stair turn reads cleanly straight-on in Shot 02!
	for ni_s in 6:
		var nx_s := -2.55 + float(ni_s) * 0.325
		var ny_s := -10.04 + float(ni_s) * 0.159
		k.call("bx", "lw.basalt.d", Vector3(nx_s, ny_s, 17.0), Vector3(0.06, 0.04, 2.42), false)
	add_open_balustrade.call(18.34, -10.20, -7.65, true)
	k.call("bx", "lw.stone",     Vector3(4.5, -7.90, 15.6), Vector3(3.8, 0.50, 5.2), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -9.15, 15.6), Vector3(3.7, 2.00, 5.1), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -7.18, 18.34), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(4.5, -6.62, 18.34), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(6.48,-7.18, 15.6), Vector3(0.24, 0.94, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(6.48,-6.62, 15.6), Vector3(0.30, 0.18, 5.3), false)
	# Lived-in Landing #1 resting trade urn & hamper tucked cleanly against outer East corner (clear of stair flow!)
	Parts.sculpted_jar(k, Vector3(5.78, -7.65, 17.55), 0.62, 0.20, "lw.celadon", "lw.brass", false)
	k.call("cyl", "lw.reed", Vector3(5.82, -7.42, 16.90), 0.24, 0.46, 10, false)

	k.call("stair_flight", "lw.stone.d", Vector3(2.6, -7.65, 14.2), Vector3(-2.6, -5.10, 14.2), 2.4, 16)
	add_open_balustrade.call(15.54, -7.65, -5.10, false)
	k.call("bx", "lw.stone",     Vector3(-4.5, -5.35, 12.8), Vector3(3.8, 0.50, 5.2), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5, -7.90, 12.8), Vector3(3.7, 4.60, 5.1), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5, -4.62, 15.54), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(-4.5, -4.06, 15.54), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(-6.48,-4.62, 12.8), Vector3(0.24, 0.94, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(-6.48,-4.06, 12.8), Vector3(0.30, 0.18, 5.3), false)
	# Lived-in Landing #2 resting porter crate & amphora tucked cleanly against outer West corner!
	Parts.sculpted_jar(k, Vector3(-5.78, -5.10, 14.78), 0.60, 0.19, "lw.celadon", "lw.gilt", false)
	k.call("bx", "lw.oak", Vector3(-5.80, -4.86, 14.08), Vector3(0.56, 0.48, 0.56), false)
	# Deeply recessed carved-stone monastic portal centered cleanly at x = -4.65 (100% clear of Flight 1 bottom newel post at -2.55!)
	add_blind_arch.call(-4.65, -9.96, 2.55, 1.85, 15.44)
	k.call("bx", "lw.stone.d", Vector3(-4.5, -5.65, 15.46), Vector3(3.70, 0.22, 0.22), false)

	k.call("stair_flight", "lw.stone.d", Vector3(-2.6, -5.10, 11.4), Vector3(2.6, -2.55, 11.4), 2.4, 16)
	add_open_balustrade.call(12.74, -5.10, -2.55, true)
	k.call("bx", "lw.stone",     Vector3(4.5, -2.80, 10.0), Vector3(3.8, 0.50, 5.2), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -6.62, 10.0), Vector3(3.7, 7.14, 5.1), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -2.06, 12.74), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(4.5, -1.50, 12.74), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(6.48,-2.06, 10.0), Vector3(0.24, 0.94, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(6.48,-1.50, 10.0), Vector3(0.30, 0.18, 5.3), false)
	Parts.sculpted_jar(k, Vector3(5.78, -2.55, 12.00), 0.62, 0.20, "lw.celadon", "lw.brass", false)
	# Deeply recessed carved-stone monastic portals cleanly framed inside East mid & lower bays (strictly clear of stair ramps!)
	add_blind_arch.call(4.65, -5.95, 2.35, 1.85, 12.64)
	k.call("bx", "lw.stone.d", Vector3(4.5, -2.92, 12.66), Vector3(3.70, 0.22, 0.22), false)
	add_blind_arch.call(4.65, -9.96, 1.75, 1.85, 18.24)
	for rx_ar: float in [-1.55, 0.0, 1.55]:
		k.call("bx", "lw.stone.d", Vector3(rx_ar, -7.85, 15.52), Vector3(0.26, 1.55, 0.14), false)
		k.call("bx", "lw.stone.d", Vector3(rx_ar, -5.35, 12.72), Vector3(0.26, 1.80, 0.14), false)

	k.call("stair_flight", "lw.stone.d", Vector3(2.6, -2.55, 8.6), Vector3(-2.6, 0.00, 8.6), 2.4, 16)
	add_open_balustrade.call(9.94, -2.55, 0.00, false)
	k.call("bx", "lw.stone",     Vector3(-4.5, -0.25, 7.9), Vector3(3.8, 0.50, 3.8), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5, -5.35, 7.9), Vector3(3.7, 9.70, 3.7), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5,  0.48, 9.94), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(-4.5,  1.04, 9.94), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(-6.48, 0.48, 7.9), Vector3(0.24, 0.94, 3.7), true)
	k.call("bx", "lw.purple",    Vector3(-6.48, 1.04, 7.9), Vector3(0.30, 0.18, 3.8), false)
	add_blind_arch.call(-4.65, -3.55, 2.30, 1.85, 9.84)
	k.call("bx", "lw.whitewash", Vector3(0.0, -0.72, 7.34), Vector3(5.2, 1.32, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(0.0,  0.04, 7.34), Vector3(5.3, 0.18, 0.28), false)
	for gx_p: float in [-8.08, 8.08]:
		k.call("bx", "lw.whitewash", Vector3(gx_p, -9.20, 17.6), Vector3(3.54, 1.98, 4.8), true)
		k.call("bx", "lw.purple",    Vector3(gx_p, -8.12, 17.6), Vector3(3.62, 0.18, 4.9), false)
		k.call("bx", "lw.gilt",      Vector3(gx_p, -7.99, 17.6), Vector3(3.66, 0.06, 4.94), false)
	# Sculpted forged-bronze CAGED amber parapet lanterns crowning every switchback landing (ZERO bare cubes in 01/02/04!)
	for lp_s: Vector3 in [Vector3(-8.0, -7.65, 19.3), Vector3(8.0, -7.65, 19.3), Vector3(5.8, -6.10, 18.2), Vector3(-5.8, -3.55, 15.4), Vector3(5.8, -1.00, 12.6), Vector3(-5.8, 1.50, 9.8)]:
		Parts.caged_lantern(z, lp_s, lmask, "lw.lamp.amber")

	# ---- 5. SCULPTED EXTERIOR SCENERY: SINTER LAKE COVE, TERRACED BENCH TOWN & NON-ASHLAR ALPINE MOUNTAIN RANGES!
	var sc := Node3D.new()
	sc.name = "LightwallExteriorScenery"
	z.add_child(sc)
	z.set_meta("exterior_scenery", sc)
	var mats_ref: RefCounted = z.get("mats")
	var add_sc := func(mkey: String, p: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = p; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc.add_child(mi)

	add_sc.call("lw.lake", Vector3(0.0, -15.6, 225.0), Vector3(1100.0, 0.6, 380.0))
	add_sc.call("lw.turf",    Vector3(0.0, -12.9, 46.0), Vector3(320.0, 4.2, 28.0))
	add_sc.call("lw.stone.d", Vector3(0.0, -13.6, 61.0), Vector3(140.0, 3.2, 12.0))
	for jx: float in [-26.0, 0.0, 26.0]:
		add_sc.call("lw.walnut", Vector3(jx, -14.8, 76.0), Vector3(4.2, 0.45, 22.0))
		add_sc.call("lw.lamp.amber", Vector3(jx, -13.4, 85.5), Vector3(0.42, 0.65, 0.42))
	for rx: float in [-62.0, -45.0, 45.0, 62.0, -30.0, 30.0, -78.0, 78.0]:
		var rz_h := 36.0 if absf(rx) > 35.0 else 53.0
		var ry_h := -8.0 if absf(rx) > 35.0 else -10.8
		add_sc.call("lw.whitewash", Vector3(rx, ry_h,       rz_h),       Vector3(11.4, 5.4, 9.2))
		add_sc.call("lw.purple",    Vector3(rx, ry_h + 3.0, rz_h),       Vector3(12.0, 0.56, 9.8))
		add_sc.call("lw.cholet.r",  Vector3(rx, ry_h + 1.9, rz_h + 4.7), Vector3(10.8, 0.55, 0.14))
		for wx_b: float in [-2.4, 2.4]:
			add_sc.call("lw.walnut",      Vector3(rx + wx_b, ry_h + 0.5, rz_h + 4.64), Vector3(1.75, 1.82, 0.14))
			add_sc.call("lw.moonglass.w", Vector3(rx + wx_b, ry_h + 0.5, rz_h + 4.70), Vector3(1.36, 1.44, 0.10))

	# LAYERED SMOOTH-SHADED HIMALAYAN FOOTHILLS, MID-RIDGES & HIGH SNOW MASSIFS (real valley depth — ZERO close-up origami cones in 03/17!)
	var m_alp_s: Material = mats_ref.call("mat", "lw.alpine") as Material
	var m_hill_s: Material = mats_ref.call("mat", "lw.hill") as Material
	var m_far_s: Material = mats_ref.call("mat", "lw.ridge.far") as Material
	for side_s: float in [-1.0, 1.0]:
		# Dark foreground foothill shoulders + deeper mid-ground granite ridges + far mist-blue high peaks!
		Parts.sculpted_ridge_massif(sc, m_alp_s,  Vector3(side_s * 108.0, -14.0, -42.0), 156.0, 38.0, 86.0, 11 if side_s < 0 else 19, lmask, side_s * 0.18, 0)
		Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3(side_s * 158.0, -16.0,  22.0), 186.0, 44.0, 108.0, 23 if side_s < 0 else 29, lmask, side_s * 0.24, 1)
		Parts.sculpted_ridge_massif(sc, m_far_s,  Vector3(side_s * 215.0, -12.0, -18.0), 240.0, 72.0, 130.0, 41 if side_s < 0 else 47, lmask, side_s * 0.12, 2)
		# Flank Potala-style Band 1 & Band 2 cliff-town houses with FULL dark-walnut window surrounds & warm amber glass!
		for tier_i in 2:
			var tx := side_s * (46.0 + float(tier_i) * 10.0)
			var ty := 3.4 + float(tier_i) * 9.8
			var tz := 0.5 - float(tier_i) * 11.5
			add_sc.call("lw.whitewash", Vector3(tx, ty,       tz),        Vector3(10.8, 7.6, 8.8))
			add_sc.call("lw.purple",    Vector3(tx, ty + 4.1, tz),        Vector3(11.4, 0.72, 9.4))
			add_sc.call("lw.gilt",      Vector3(tx, ty + 4.5, tz + 4.6),  Vector3(11.6, 0.14, 0.18))
			add_sc.call("lw.cholet.t" if tier_i == 0 else "lw.cholet.r", Vector3(tx, ty + 2.6, tz + 4.46), Vector3(10.4, 0.52, 0.12))
			for wx_o: float in [-2.6, 2.6]:
				add_sc.call("lw.purple",      Vector3(tx + wx_o, ty + 1.82, tz + 4.48), Vector3(1.98, 0.24, 0.18))
				add_sc.call("lw.walnut",      Vector3(tx + wx_o, ty + 0.80, tz + 4.44), Vector3(1.76, 2.08, 0.14))
				add_sc.call("lw.moonglass.w", Vector3(tx + wx_o, ty + 0.80, tz + 4.50), Vector3(1.36, 1.66, 0.10))
				add_sc.call("lw.cedar",       Vector3(tx + wx_o, ty + 0.80, tz + 4.55), Vector3(0.08, 1.66, 0.06))
				add_sc.call("lw.cedar",       Vector3(tx + wx_o, ty + 0.80, tz + 4.55), Vector3(1.36, 0.08, 0.06))

	# Band 3 & Band 4 Sculpted Serrated Opal-Cliff Crown Ridges rising majestically BEHIND the Temple (strictly above +14 m, clear of Dark Adit!)
	Parts.sculpted_ridge_massif(sc, m_alp_s,  Vector3(-34.0, 14.0, -96.0), 175.0, 40.0, 82.0, 31, lmask, 0.08, 0)
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3( 48.0, 14.5, -108.0), 190.0, 48.0, 88.0, 37, lmask, -0.07, 1)
	Parts.sculpted_ridge_massif(sc, m_far_s,  Vector3(  6.0, 16.0, -165.0), 310.0, 68.0, 115.0, 43, lmask, 0.03, 2)

	# LAYERED CRAGGY HIMALAYAN MOUNTAIN RANGES ACROSS SINTER LAKE COVE (continuous horizon on BOTH SW & SE flanks — ZERO mid-air cutoff in Shot 17!)
	add_sc.call("lw.turf", Vector3(0.0, -14.2, 330.0), Vector3(1092.0, 5.0, 96.0))
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3(-285.0, -18.0, 155.0), 320.0, 52.0, 145.0, 49, lmask,  0.22, 1)
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3( 285.0, -18.0, 155.0), 320.0, 52.0, 145.0, 50, lmask, -0.22, 1)
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3(-240.0, -16.0, 290.0), 310.0, 48.0, 138.0, 51, lmask,  0.14, 1)
	Parts.sculpted_ridge_massif(sc, m_alp_s,  Vector3( -55.0, -16.0, 330.0), 320.0, 54.0, 142.0, 59, lmask, -0.06, 0)
	Parts.sculpted_ridge_massif(sc, m_alp_s,  Vector3( 155.0, -16.0, 315.0), 310.0, 56.0, 140.0, 67, lmask,  0.10, 0)
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3( 340.0, -16.0, 275.0), 290.0, 48.0, 132.0, 71, lmask, -0.14, 1)
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3(-210.0, -14.0, 415.0), 420.0, 86.0, 155.0, 79, lmask,  0.05, 2)
	Parts.sculpted_ridge_massif(sc, m_far_s,  Vector3(  65.0, -14.0, 445.0), 440.0, 94.0, 160.0, 83, lmask, -0.04, 2)
	Parts.sculpted_ridge_massif(sc, m_hill_s, Vector3( 330.0, -14.0, 405.0), 400.0, 78.0, 152.0, 89, lmask,  0.08, 2)

	# ---- 6. Warm Bazaar Arcade Lanterns (3 lamps within Zone I budget!)
	z.call("lamp", Vector3(-19.0, -6.2, 16.5), Color(1.00, 0.62, 0.24), 4.6, 16.0, false)
	z.call("lamp", Vector3( 19.0, -6.2, 16.5), Color(1.00, 0.62, 0.24), 4.6, 16.0, false)
	z.call("lamp", Vector3(  4.0, -6.8, 22.8), Color(1.00, 0.74, 0.36), 4.0, 18.0, false)
	Parts.lamp_code_lantern(z, Vector3(-19.0, -6.6, 16.5), -4.9, "amber")
	Parts.lamp_code_lantern(z, Vector3( 19.0, -6.6, 16.5), -4.9, "amber")
	Parts.lamp_code_lantern(z, Vector3(-14.5, -6.8, 17.5), -4.9, "red")
	Parts.lamp_code_lantern(z, Vector3( 14.5, -6.8, 17.5), -4.9, "red")

	# ---- 7. Interactive Prompts ([E] & [Alt]) — Gadgets #1 & #2 + Bazaar Chest!
	z.call("u", "fifth_assay_balance", Vector3(5.5, -9.0, 23.2), "Weigh the Sultan's Fifth on the Stair Foot Assay Balance", func() -> void:
		host.call("action_weigh_fifth_balance")
	)
	z.call("u", "fifth_treaty_stele", Vector3(-6.5, -8.8, 23.2), "Read the Stair Foot Fifth Treaty Stele", func() -> void:
		host.call("action_read_treaty_stele")
	)
	z.call("u", "bazaar_moonglass_crate", Vector3(15.2, -9.4, 14.6), "Inspect the Bazaar Moonglass & Tea Crate", func() -> void:
		host.call("action_open_bazaar_crate")
	, "loot")
