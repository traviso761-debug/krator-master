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

	# ---- 1. Stair Foot Bazaar Plaza Floor (-10.20 m) split cleanly at x = 0.0 for N-S section cut!
	k.call("bx", "lw.stone",  Vector3(-14.0, -10.45, 26.0), Vector3(28.0, 0.50, 12.0), true)
	k.call("bx", "lw.stone",  Vector3( 14.0, -10.45, 26.0), Vector3(28.0, 0.50, 12.0), true)
	# Dressed-salvage steel boundary rail strip inlaid flush (+1.5 cm proud) marking Bench vs Wall border!
	k.call("bx", "lw.rail.steel", Vector3(-13.8, -10.185, 21.6), Vector3(27.2, 0.03, 0.34), false)
	k.call("bx", "lw.rail.steel", Vector3( 13.8, -10.185, 21.6), Vector3(27.2, 0.03, 0.34), false)
	# Solid bedrock poché under Plaza & Switchback (-13.21 .. -10.71 m, flush split at x = 0.0 -> zero seam in section 19!)
	k.call("bx", "lw.poche", Vector3(-14.00, -11.96, 19.0), Vector3(28.00, 2.50, 26.4), false)
	k.call("bx", "lw.poche", Vector3( 14.00, -11.96, 19.0), Vector3(28.00, 2.50, 26.4), false)

	# South, West & East Bazaar Parapets overlooking Sinter Lake Cove (solid -> WalkAudit leaks=0!)
	k.call("bx", "lw.whitewash", Vector3(-14.0, -9.62, 31.85), Vector3(28.0, 1.16, 0.56), true)
	k.call("bx", "lw.whitewash", Vector3( 14.0, -9.62, 31.85), Vector3(28.0, 1.16, 0.56), true)
	k.call("bx", "lw.purple",    Vector3(-14.0, -8.98, 31.85), Vector3(28.0, 0.20, 0.64), false)
	k.call("bx", "lw.purple",    Vector3( 14.0, -8.98, 31.85), Vector3(28.0, 0.20, 0.64), false)
	k.call("bx", "lw.whitewash", Vector3(-27.85, -9.62, 26.0), Vector3(0.56, 1.16, 11.4), true)
	k.call("bx", "lw.whitewash", Vector3( 27.85, -9.62, 26.0), Vector3(0.56, 1.16, 11.4), true)
	# Twin carved stone entry bollards & frost-willow shrubs framing the southern ferry approach
	for sx: float in [-12.0, -4.0, 4.0, 12.0]:
		k.call("bx", "lw.stone.d", Vector3(sx, -9.22, 31.70), Vector3(0.84, 2.04, 0.84), true)
		k.call("bx", "lw.gilt",    Vector3(sx, -8.14, 31.70), Vector3(0.92, 0.14, 0.92), false)
	Parts.frost_willow(k, Vector3(-24.8, -10.20, 29.0), 1.15)
	Parts.frost_willow(k, Vector3( 24.8, -10.20, 29.0), 1.10)

	# ---- 2. West & East Cusped Bazaar Arcades (X[-28..-10] & X[+10..+28], Z[12..20], y = -10.2, h = 5.4 m)
	for side: float in [-1.0, 1.0]:
		var cx := side * 19.0
		k.call("bx", "lw.stone.d", Vector3(cx, -10.45, 16.0), Vector3(18.0, 0.50, 8.0), true)
		# Solid Band 0 cliff retaining wall behind arcade (z = 12.0) & outer side wall (x = ±28.0)
		k.call("wall", "lw.cliff",     Vector3(cx - 9.0, -10.2, 12.0), Vector3(cx + 9.0, -10.2, 12.0), 5.4, 0.70, [])
		k.call("wall", "lw.whitewash", Vector3(side * 28.0, -10.2, 12.0), Vector3(side * 28.0, -10.2, 20.0), 5.4, 0.65, [])
		# Front cusped colonnade facing south plaza (z = 20.0) with wide 6 m arched entrance!
		k.call("wall", "lw.whitewash", Vector3(cx - 9.0, -10.2, 20.0), Vector3(cx + 9.0, -10.2, 20.0), 5.4, 0.60, [
			{"u": 9.0, "w": 6.0, "y": -0.02, "h": 3.80, "orders": 1, "head": "point"},
			{"u": 3.2, "w": 2.4, "y": 0.90,  "h": 2.50, "orders": 1, "head": "point"},
			{"u": 14.8,"w": 2.4, "y": 0.90,  "h": 2.50, "orders": 1, "head": "point"},
		])
		Parts.cusped_portal(k, Vector3(cx, -10.2, 20.0), 6.0, 3.80, 0.60, true)
		Parts.cholet_frieze(k, Vector3(cx - 8.6, -10.2, 20.32), Vector3(cx + 8.6, -10.2, 20.32), 4.45, Vector3(0, 0, 1))
		# Stepped Potala Band 0 arcade roof deck (-4.80 m) stepping back cleanly to a battered terrace wall & purple coping!
		k.call("bx", "lw.cliff.d",   Vector3(cx, -4.64, 16.0), Vector3(18.2, 0.36, 8.2), true)
		k.call("bx", "lw.purple",    Vector3(cx, -4.96, 20.35), Vector3(18.0, 0.44, 0.24), false)
		k.call("bx", "lw.gilt",      Vector3(cx, -4.70, 20.38), Vector3(18.2, 0.08, 0.28), false)
		# Recessed stepped upper Band 0 retaining tier (pulled back to z[8.2..13.8] with purple band & cholet frieze!)
		k.call("bx", "lw.whitewash", Vector3(cx, -2.50, 11.2), Vector3(17.8, 3.92, 6.2), false)
		k.call("bx", "lw.purple",    Vector3(cx, -0.82, 14.36), Vector3(18.0, 0.42, 0.22), false)
		Parts.cholet_frieze(k, Vector3(cx - 8.4, -4.5, 14.36), Vector3(cx + 8.4, -4.5, 14.36), 2.55, Vector3(0, 0, 1))
		Parts.frost_willow(k, Vector3(cx - side * 5.8, -4.46, 17.8), 0.78)
		# Interior carved cedar beams, warm merchant shelves, celadon amphorae & striped market stalls!
		for bx_m: float in [cx - 5.5, cx, cx + 5.5]:
			k.call("bx", "lw.cedar", Vector3(bx_m, -5.08, 16.0), Vector3(0.28, 0.28, 7.2), false)
		k.call("bx", "lw.walnut", Vector3(cx, -8.85, 12.68), Vector3(14.0, 0.12, 0.56), false)
		for sj in 5:
			var sx_j := cx - 5.0 + float(sj) * 2.5
			k.call("cyl", "lw.celadon" if sj % 2 == 0 else "lw.brass", Vector3(sx_j, -8.52, 12.68), 0.18, 0.48, 10, false)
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
	# Ground apron at stair foot (z ∈ [18.0, 20.0], x ∈ [-10, +10], y = -10.20 m, split at x = 0!)
	k.call("bx", "lw.stone", Vector3(-5.0, -10.45, 19.0), Vector3(10.0, 0.50, 2.0), true)
	k.call("bx", "lw.stone", Vector3( 5.0, -10.45, 19.0), Vector3(10.0, 0.50, 2.0), true)
	# STEPPED DESCENDING POTALA FLANK WALLS (x = ±10.0) matching the 4 ascending cliff flights —
	# eliminates both the giant blank bunker face AND the stray upper protruding fin in 01/04/19!
	for fx_w: float in [-10.0, 10.0]:
		var side_in := -1.0 if fx_w > 0.0 else 1.0
		# Upper tier (z[6.0..11.4], top +0.40 m flush with Band 1!)
		k.call("bx", "lw.whitewash", Vector3(fx_w, -4.90,  8.70), Vector3(0.68, 10.60, 5.40), true)
		k.call("bx", "lw.purple",    Vector3(fx_w,  0.56,  8.70), Vector3(0.78,  0.34, 5.52), false)
		k.call("bx", "lw.gilt",      Vector3(fx_w,  0.77,  8.70), Vector3(0.84,  0.08, 5.58), false)
		# Middle tier (z[11.4..15.4], top -2.10 m matching Landings 2 & 3!)
		k.call("bx", "lw.whitewash", Vector3(fx_w, -6.15, 13.40), Vector3(0.68,  8.10, 4.00), true)
		k.call("bx", "lw.purple",    Vector3(fx_w, -1.94, 13.40), Vector3(0.78,  0.34, 4.10), false)
		k.call("bx", "lw.gilt",      Vector3(fx_w, -1.73, 13.40), Vector3(0.84,  0.08, 4.16), false)
		# Lower tier (z[15.4..20.0], top -4.80 m flush with Band 0 Bazaar Arcade cornice!)
		k.call("bx", "lw.whitewash", Vector3(fx_w, -7.50, 17.70), Vector3(0.68,  5.40, 4.60), true)
		k.call("bx", "lw.purple",    Vector3(fx_w, -4.64, 17.70), Vector3(0.78,  0.34, 4.70), false)
		k.call("bx", "lw.gilt",      Vector3(fx_w, -4.43, 17.70), Vector3(0.84,  0.08, 4.76), false)
		# Decorative stepped cholet relief panels & carved stone pilasters breaking up the flank masonry!
		k.call("bx", "lw.stone.d",   Vector3(fx_w + side_in * 0.36, -6.40, 15.40), Vector3(0.14, 7.50, 0.42), false)
		k.call("bx", "lw.stone.d",   Vector3(fx_w + side_in * 0.36, -5.00, 11.40), Vector3(0.14, 10.2, 0.42), false)
		Parts.cholet_frieze(k, Vector3(fx_w + side_in * 0.36, -10.2, 19.6), Vector3(fx_w + side_in * 0.36, -10.2, 15.8), 4.20, Vector3(side_in, 0, 0))
	# Solid cliff retaining core strictly BELOW each flight's foot (flush at x = 0.0!)
	k.call("bx", "lw.whitewash", Vector3(-3.15, -9.00, 14.2), Vector3(6.30, 2.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 3.15, -9.00, 14.2), Vector3(6.30, 2.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3(-3.15, -7.75, 11.4), Vector3(6.30, 4.90, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 3.15, -7.75, 11.4), Vector3(6.30, 4.90, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3(-3.15, -6.50,  8.6), Vector3(6.30, 7.40, 2.5), true)
	k.call("bx", "lw.whitewash", Vector3( 3.15, -6.50,  8.6), Vector3(6.30, 7.40, 2.5), true)
	# Solid spandrel fill strictly BELOW Flight 1's upper east steps (x[0.70..2.60], top -8.70 < flight -8.58!)
	k.call("bx", "lw.whitewash", Vector3( 1.65, -9.45, 17.0), Vector3(1.90, 1.50, 2.3), true)
	# Solid north backing wall under Band 1 landing (z = 6.2, y = -10.70 .. -0.34, flush at x = 0.0!)
	k.call("bx", "lw.poche", Vector3(-5.00, -5.52, 6.6), Vector3(10.00, 10.36, 1.3), false)
	k.call("bx", "lw.poche", Vector3( 5.00, -5.52, 6.6), Vector3(10.00, 10.36, 1.3), false)

	# Helper: stepped whitewashed Potala stair spandrel + stepped alecap-purple coping (flush 1.30 m -> ZERO vertical slits!)
	var add_stepped_balustrade := func(z_bal: float, y_lo: float, y_hi: float, w_to_e: bool) -> void:
		for si in 4:
			var t := (float(si) + 0.5) / 4.0
			var sx := lerpf(-2.6, 2.6, t) if w_to_e else lerpf(2.6, -2.6, t)
			var y_top := lerpf(y_lo, y_hi, t) + 0.88
			var y_bot := maxf(-10.18, y_lo - 2.30)
			var h_seg := maxf(1.25, y_top - y_bot)
			k.call("bx", "lw.whitewash", Vector3(sx, y_bot + h_seg * 0.5, z_bal), Vector3(1.30, h_seg, 0.22), true)
			k.call("bx", "lw.purple",    Vector3(sx, y_top + 0.11, z_bal),        Vector3(1.32, 0.20, 0.28), false)
			k.call("bx", "lw.gilt",      Vector3(sx, y_top + 0.23, z_bal),        Vector3(1.32, 0.05, 0.30), false)

	# Foot west turn-landing (y = -10.20, x[-6.4..-2.6], z[15.8..18.3])
	k.call("bx", "lw.stone", Vector3(-4.5, -10.45, 17.0), Vector3(3.8, 0.50, 2.5), true)
	# Flight 1 (W -> E, 16 risers @ 15.94 cm, tread 32.5 cm): (-2.6, -10.20, 17.0) -> (+2.6, -7.65, 17.0)
	k.call("stair_flight", "lw.stone", Vector3(-2.6, -10.20, 17.0), Vector3(2.6, -7.65, 17.0), 2.4, 16)
	add_stepped_balustrade.call(18.34, -10.20, -7.65, true)
	# Landing 1 (East, y = -7.65): x[+2.6..+6.4], z[13.0..18.2]
	k.call("bx", "lw.stone",     Vector3(4.5, -7.90, 15.6), Vector3(3.8, 0.50, 5.2), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -9.15, 15.6), Vector3(3.7, 2.00, 5.1), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -7.18, 18.34), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(4.5, -6.62, 18.34), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(6.48,-7.18, 15.6), Vector3(0.24, 0.94, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(6.48,-6.62, 15.6), Vector3(0.30, 0.18, 5.3), false)

	# Flight 2 (E -> W, 16 risers): (+2.6, -7.65, 14.2) -> (-2.6, -5.10, 14.2)
	k.call("stair_flight", "lw.stone", Vector3(2.6, -7.65, 14.2), Vector3(-2.6, -5.10, 14.2), 2.4, 16)
	add_stepped_balustrade.call(15.54, -7.65, -5.10, false)
	# Landing 2 (West Mid-Cliff Ledge, y = -5.10): x[-6.4..-2.6], z[10.2..15.4]
	k.call("bx", "lw.stone",     Vector3(-4.5, -5.35, 12.8), Vector3(3.8, 0.50, 5.2), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5, -7.90, 12.8), Vector3(3.7, 4.60, 5.1), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5, -4.62, 15.54), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(-4.5, -4.06, 15.54), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(-6.48,-4.62, 12.8), Vector3(0.24, 0.94, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(-6.48,-4.06, 12.8), Vector3(0.30, 0.18, 5.3), false)
	# Cholet color frieze accentuating Landing 2 & Landing 3 fronts so the ascent reads richly Tibetan-Xanadu!
	Parts.cholet_frieze(k, Vector3(-6.2, -5.1, 15.66), Vector3(-2.8, -5.1, 15.66), -1.15, Vector3(0, 0, 1))

	# Flight 3 (W -> E, 16 risers): (-2.6, -5.10, 11.4) -> (+2.6, -2.55, 11.4)
	k.call("stair_flight", "lw.stone", Vector3(-2.6, -5.10, 11.4), Vector3(2.6, -2.55, 11.4), 2.4, 16)
	add_stepped_balustrade.call(12.74, -5.10, -2.55, true)
	# Landing 3 (East Upper Switchback, y = -2.55): x[+2.6..+6.4], z[7.4..12.6]
	k.call("bx", "lw.stone",     Vector3(4.5, -2.80, 10.0), Vector3(3.8, 0.50, 5.2), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -6.62, 10.0), Vector3(3.7, 7.14, 5.1), true)
	k.call("bx", "lw.whitewash", Vector3(4.5, -2.06, 12.74), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(4.5, -1.50, 12.74), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(6.48,-2.06, 10.0), Vector3(0.24, 0.94, 5.2), true)
	k.call("bx", "lw.purple",    Vector3(6.48,-1.50, 10.0), Vector3(0.30, 0.18, 5.3), false)
	Parts.cholet_frieze(k, Vector3(2.8, -2.55, 12.86), Vector3(6.2, -2.55, 12.86), -1.15, Vector3(0, 0, 1))

	# Flight 4 (E -> W, 16 risers): (+2.6, -2.55, 8.6) -> (-2.6, 0.00, 8.6)
	k.call("stair_flight", "lw.stone", Vector3(2.6, -2.55, 8.6), Vector3(-2.6, 0.00, 8.6), 2.4, 16)
	add_stepped_balustrade.call(9.94, -2.55, 0.00, false)
	# Top Landing (West, y = 0.00, meets band1_landing cleanly at z = 6.0!): x[-6.4..-2.6], z[6.0..9.8]
	k.call("bx", "lw.stone",     Vector3(-4.5, -0.25, 7.9), Vector3(3.8, 0.50, 3.8), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5, -5.35, 7.9), Vector3(3.7, 9.70, 3.7), true)
	k.call("bx", "lw.whitewash", Vector3(-4.5,  0.48, 9.94), Vector3(3.9, 0.94, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(-4.5,  1.04, 9.94), Vector3(4.0, 0.18, 0.28), false)
	k.call("bx", "lw.whitewash", Vector3(-6.48, 0.48, 7.9), Vector3(0.24, 0.94, 3.7), true)
	k.call("bx", "lw.purple",    Vector3(-6.48, 1.04, 7.9), Vector3(0.30, 0.18, 3.8), false)
	# Guard rail along north side of Flight 4 so nobody drops off between x=-2.6..+2.6 into the stair void!
	k.call("bx", "lw.whitewash", Vector3(0.0, -0.72, 7.34), Vector3(5.2, 1.32, 0.22), true)
	k.call("bx", "lw.purple",    Vector3(0.0,  0.04, 7.34), Vector3(5.3, 0.18, 0.28), false)
	# Guard plinths flanking the foot of switchback (widened cleanly to x=±6.30 -> seals corner slit in shot 02!)
	for gx_p: float in [-8.08, 8.08]:
		k.call("bx", "lw.whitewash", Vector3(gx_p, -9.20, 17.6), Vector3(3.54, 1.98, 4.8), true)
		k.call("bx", "lw.purple",    Vector3(gx_p, -8.12, 17.6), Vector3(3.62, 0.18, 4.9), false)
		k.call("bx", "lw.gilt",      Vector3(gx_p, -7.99, 17.6), Vector3(3.66, 0.06, 4.94), false)
	# Warm glowing amber stone stair lanterns perched on the switchback landings (illuminates dusk facade 04!)
	for lp_s: Vector3 in [Vector3(-8.0, -7.65, 19.3), Vector3(8.0, -7.65, 19.3), Vector3(5.8, -6.10, 18.2), Vector3(-5.8, -3.55, 15.4), Vector3(5.8, -1.00, 12.6)]:
		k.call("bx", "lw.bronze.d",  lp_s + Vector3(0, -0.18, 0), Vector3(0.24, 0.26, 0.24), false)
		k.call("bx", "lw.lamp.amber",lp_s + Vector3(0,  0.10, 0), Vector3(0.20, 0.30, 0.20), false)
		k.call("bx", "lw.bronze",    lp_s + Vector3(0,  0.30, 0), Vector3(0.32, 0.08, 0.32), false)

	# ---- 5. SCULPTED EXTERIOR SCENERY: SINTER LAKE COVE, WATERFRONT TOWN, LAYERED HIGHLAND PEAKS
	# & 4-BAND OPAL FAULT CLIFF MASSIFS WRAPPING THE TEMPLE (hidden cleanly during orthographic section cuts!)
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
	var add_peak := func(mkey: String, p: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var pm := PrismMesh.new(); pm.size = sz; pm.left_to_right = 0.5
		mi.mesh = pm; mi.position = p; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sc.add_child(mi)

	# Shimmering Sinter Lake Cove stretching south & east from Stair Foot Plaza to the distant peaks!
	add_sc.call("lw.lake", Vector3(0.0, -15.6, 225.0), Vector3(960.0, 0.6, 360.0))
	# Highland Bench apron & terraced waterfront ferry quay descending from Stair Foot Plaza to Sinter Lake!
	add_sc.call("lw.turf",    Vector3(0.0, -12.9, 46.0), Vector3(260.0, 4.2, 28.0))
	add_sc.call("lw.stone.d", Vector3(0.0, -13.6, 61.0), Vector3(110.0, 3.2, 12.0))
	# Wooden Sinter Lake ferry jetties jutting onto the cove water!
	for jx: float in [-22.0, 0.0, 22.0]:
		add_sc.call("lw.walnut", Vector3(jx, -14.8, 76.0), Vector3(4.2, 0.45, 22.0))
		add_sc.call("lw.lamp.amber", Vector3(jx, -13.4, 85.5), Vector3(0.42, 0.65, 0.42))
	# Sunlit lower Xanadui Bench rooftops flanking Stair Foot Plaza & waterfront!
	for rx: float in [-56.0, -41.0, 41.0, 56.0, -28.0, 28.0]:
		var rz_h := 38.0 if absf(rx) > 35.0 else 53.0
		var ry_h := -8.0 if absf(rx) > 35.0 else -10.8
		add_sc.call("lw.whitewash", Vector3(rx, ry_h,       rz_h),       Vector3(11.0, 5.4, 9.0))
		add_sc.call("lw.purple",    Vector3(rx, ry_h + 3.0, rz_h),       Vector3(11.6, 0.56, 9.6))
		add_sc.call("lw.cholet.r",  Vector3(rx, ry_h + 1.9, rz_h + 4.6), Vector3(10.6, 0.55, 0.14))
		add_sc.call("lw.moonglass.w", Vector3(rx - 2.4, ry_h + 0.5, rz_h + 4.58), Vector3(1.4, 1.5, 0.12))
		add_sc.call("lw.moonglass.w", Vector3(rx + 2.4, ry_h + 0.5, rz_h + 4.58), Vector3(1.4, 1.5, 0.12))

	# SCULPTED 4-BAND OPAL FAULT CLIFF ESCARPMENT WRAPPING INTIMATELY AROUND WEST, EAST & CROWN OF THE TEMPLE!
	for side_s: float in [-1.0, 1.0]:
		# Band 0 & 1 craggy cliff shoulders immediately flanking the Temple wings (x = ±42..±105)
		add_sc.call("lw.cliff.d",   Vector3(side_s * 54.0, -3.2, -14.0), Vector3(36.0, 15.0, 44.0), Vector3(0, side_s * 0.08, 0))
		add_sc.call("lw.cliff",     Vector3(side_s * 58.0,  7.2, -26.0), Vector3(44.0, 13.5, 38.0), Vector3(0, side_s * -0.06, 0))
		add_peak.call("lw.cliff.d", Vector3(side_s * 50.0, 17.5, -24.0), Vector3(32.0, 18.0, 34.0), Vector3(0, side_s * 0.18, 0))
		add_sc.call("lw.opal.seam", Vector3(side_s * 47.0,  2.8,  -5.5), Vector3(18.0, 0.52, 0.30))
		add_sc.call("lw.cliff",     Vector3(side_s * 72.0, 18.5, -40.0), Vector3(52.0, 15.0, 36.0))
		add_peak.call("lw.basalt.d",Vector3(side_s * 86.0, 29.4 if side_s < 0.0 else 28.6, -52.0), Vector3(58.0, 28.0, 42.0), Vector3(0, side_s * 0.12, 0))
		# Flank Potala-style Band 1 & Band 2 cliff-town houses hugging the stepped cliff benches!
		for tier_i in 2:
			var tx := side_s * (44.0 + float(tier_i) * 9.0)
			var ty := 3.4 + float(tier_i) * 9.8
			var tz := -0.5 - float(tier_i) * 11.5
			add_sc.call("lw.whitewash",   Vector3(tx, ty,       tz),        Vector3(10.8, 7.6, 8.8))
			add_sc.call("lw.purple",      Vector3(tx, ty + 4.1, tz),        Vector3(11.4, 0.72, 9.4))
			add_sc.call("lw.gilt",        Vector3(tx, ty + 4.5, tz + 4.6),  Vector3(11.6, 0.14, 0.18))
			add_sc.call("lw.cholet.t" if tier_i == 0 else "lw.cholet.r", Vector3(tx, ty + 2.6, tz + 4.46), Vector3(10.4, 0.52, 0.12))
			for wx_o: float in [-2.6, 2.6]:
				add_sc.call("lw.moonglass.w", Vector3(tx + wx_o, ty + 0.8, tz + 4.48), Vector3(1.4, 1.8, 0.12))
	# Band 3 & Band 4 Sculpted Opal-Cliff Crown Crags rising dramatically BEHIND the Temple (+18..+48 m, staggered bases -> 0 coplanar!)
	add_peak.call("lw.cliff",    Vector3(-28.0, 24.3, -56.0), Vector3(48.0, 24.0, 34.0), Vector3(0,  0.14, 0))
	add_peak.call("lw.cliff.d",  Vector3(  4.0, 28.4, -64.0), Vector3(58.0, 30.0, 38.0), Vector3(0, -0.08, 0))
	add_peak.call("lw.cliff",    Vector3( 36.0, 25.1, -58.0), Vector3(50.0, 25.0, 34.0), Vector3(0, -0.16, 0))
	add_peak.call("lw.basalt.d", Vector3(-16.0, 35.4, -92.0), Vector3(96.0, 42.0, 48.0), Vector3(0,  0.06, 0))
	add_peak.call("lw.basalt.d", Vector3( 42.0, 34.9, -96.0), Vector3(92.0, 38.0, 46.0), Vector3(0, -0.10, 0))

	# SCULPTED LAYERED HIGHLAND MOUNTAIN PEAKS ACROSS SINTER LAKE COVE (staggered bases -> 0 coplanar!)
	var south_peaks := [
		[-260.0,  16.2, 350.0, 180.0, 68.0, 90.0,  0.14, "lw.cliff.d"],
		[-145.0,  22.5, 385.0, 210.0, 82.0, 95.0, -0.10, "lw.hill"],
		[ -30.0,  14.7, 365.0, 190.0, 62.0, 85.0,  0.08, "lw.cliff"],
		[  95.0,  25.3, 405.0, 230.0, 92.0, 98.0, -0.12, "lw.hill"],
		[ 220.0,  18.9, 370.0, 200.0, 74.0, 88.0,  0.16, "lw.cliff.d"],
		[ 330.0,  13.4, 340.0, 170.0, 60.0, 80.0, -0.08, "lw.cliff"],
		[-340.0,   9.6, 290.0, 150.0, 52.0, 76.0,  0.22, "lw.cliff"],
		[ 370.0,  12.6, 270.0, 155.0, 56.0, 78.0, -0.20, "lw.cliff.d"],
	]
	for pk: Array in south_peaks:
		add_peak.call(str(pk[7]), Vector3(float(pk[0]), float(pk[1]), float(pk[2])), Vector3(float(pk[3]), float(pk[4]), float(pk[5])), Vector3(0, float(pk[6]), 0))
	# Lower misty headland shoreline across Sinter Lake Cove (keeps water/mountain junction crisp!)
	add_sc.call("lw.turf", Vector3(0.0, -14.2, 330.0), Vector3(760.0, 5.0, 60.0))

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
