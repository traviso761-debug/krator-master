extends RefCounted
## ZONE 5: bm_icehouse — EARTH-BERMED DUGOUT ICE-HOUSE (-3.2 / 0.0 m).
##   - STRICT ZERO-FLAME LAW: ZERO peat fire, ZERO torches, ZERO warm orange lights!
##   - Lit EXCLUSIVELY by cold-blue bioluminescent lanternlobelia hanging baskets (Color(0.24, 0.78, 1.00))
##     glistening off stacked translucent glacier-blue pond-ice blocks & golden pine sawdust!
##   - Ground level (0.0 m): Nulab Ice-Sledge Loading Bay with 2 loaded tyre-runner ice sledges & timber double doors!
##   - Double-Door Frost Airlock: 20-riser 2.6 m wide smooth sawdust descent stair (0.0 -> -3.2 m)!
##   - Subterranean Vault (-3.2 m): buried beneath a thick insulated earth-and-turf berm, split cleanly at X=0.0
##     so Shot 20 N-S Section reveals the entire cold-blue ice pit underground!
##   - 3 active lamps — ALL strictly cold-blue lanternlobelia!

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Ground Loading Bay Floor (y = 0.0, X[-18..+18], Z[+36..+44], split at X=0.0!)
	for qx: Array in [[-18.0, -0.02], [0.02, 18.0]]:
		var cx := (float(qx[0]) + float(qx[1])) * 0.5
		var sx := float(qx[1]) - float(qx[0])
		k.call("bx", "bm.flag",  Vector3(cx, -0.25, 40.0), Vector3(sx, 0.50, 8.0), true)
		k.call("bx", "bm.poche", Vector3(cx, -2.65, 40.0), Vector3(sx - 0.08, 4.24, 7.88), false)
	k.call("bx", "bm.flag", Vector3(0.0, -0.25, 40.0), Vector3(0.12, 0.50, 7.90), true)

	# ---- 2. Deep Underground Blue-Ice Vault Floor (y = -3.20 m, X[-16..+16], Z[+50..+64]) + Airlock Pit Floor (X[-8..+8], Z[+44..+50])
	# Split cleanly at X=0.0 for Shot 20 N-S Section Cut!
	for qx: Array in [[-16.0, -0.02], [0.02, 16.0]]:
		var cx := (float(qx[0]) + float(qx[1])) * 0.5
		var sx := float(qx[1]) - float(qx[0])
		k.call("bx", "bm.slate.d", Vector3(cx, -3.45, 57.0), Vector3(sx, 0.50, 14.0), true)
		k.call("bx", "bm.poche",   Vector3(cx, -5.20, 57.0), Vector3(sx - 0.08, 2.94, 13.88), false)
	k.call("bx", "bm.slate.d", Vector3(0.0, -3.45, 57.0), Vector3(0.12, 0.50, 13.90), true)
	# Airlock sub-floor beneath descent ramp (Z[+44..+50])
	k.call("bx", "bm.slate.d", Vector3(-4.01, -3.45, 47.0), Vector3(7.98, 0.50, 6.0), true)
	k.call("bx", "bm.slate.d", Vector3( 4.01, -3.45, 47.0), Vector3(7.98, 0.50, 6.0), true)
	k.call("bx", "bm.poche",   Vector3(-4.01, -5.20, 47.0), Vector3(7.90, 2.94, 5.9), false)
	k.call("bx", "bm.poche",   Vector3( 4.01, -5.20, 47.0), Vector3(7.90, 2.94, 5.9), false)
	# Smooth 20-riser 2.6 m wide sawdust-packed frost descent stair from 0.0 m (Z=+44.0) down to -3.14 m (Z=+49.88)!
	k.call("stair_flight", "bm.timber.smoke", Vector3(0.0, 0.00, 44.0), Vector3(0.0, -3.14, 49.88), 2.8, 20)
	# Solid dark-slate pit north retaining wall sealing under the z=44.0 threshold so zero LookAudit ray leaks under top treads!
	k.call("bx", "bm.slate.d", Vector3(0.0, -1.65, 43.86), Vector3(4.2, 3.24, 0.36), false)
	# Flanking insulated sawdust & stone walls framing the 2.8 m ramp cleanly inside X[-8..+8]
	k.call("bx", "bm.drystone", Vector3(-4.75, -0.30, 47.0), Vector3(6.30, 5.80, 5.80), true)
	k.call("bx", "bm.drystone", Vector3( 4.75, -0.30, 47.0), Vector3(6.30, 5.80, 5.80), true)

	# ---- 3. Airtight Frost-Airlock & Underground Vault Walls (y = -3.2 .. +1.2 / +4.8 m)
	# North Berm Portal Wall (z = +44.0, X[-18..+18], h = 4.80 m so portico rafters at y=4.54 seat physically into masonry!)
	k.call("wall", "bm.drystone", Vector3(-18.0, 0.0, 44.0), Vector3(18.0, 0.0, 44.0), 4.80, 0.82, [
		{"u": 18.0, "w": 2.8, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	# Solid slate corner quoins sealing the exposed West (-18,44) and East (+18,44) berm wall ends cleanly!
	k.call("bx", "bm.slate.d", Vector3(-18.0, 2.40, 44.0), Vector3(1.04, 4.84, 1.04), true)
	k.call("bx", "bm.slate.d", Vector3( 18.0, 2.40, 44.0), Vector3(1.04, 4.84, 1.04), true)
	k.call("bx", "bm.rail.steel", Vector3(0.0, 3.00, 44.0), Vector3(4.2, 0.36, 0.98), false)
	# Continuous timber wall ledger beam bolting portico rafters physically into the 4.80 m North drystone berm wall!
	k.call("bx", "bm.timber.smoke", Vector3(-7.62, 4.46, 43.52), Vector3(15.2, 0.30, 0.28), false)
	k.call("bx", "bm.timber.smoke", Vector3( 7.62, 4.46, 43.52), Vector3(15.2, 0.30, 0.28), false)
	# Full-height steep battered drystone wing masonry framing the North Dugout Portal!
	k.call("battered_plinth", "bm.drystone", Vector3(-17.4, 0.0, 43.58), Vector3(-2.4, 0.0, 43.58), Vector3(0, 0, -1), 2.75, 0.72, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(  2.4, 0.0, 43.58), Vector3(17.4, 0.0, 43.58), Vector3(0, 0, -1), 2.75, 0.72, 0.08)
	# Heavy insulated smoked-oak & iron-strapped outer airlock double doors swung open outward (~75 deg, clear of 2.8 m portal!)
	for dside: float in [-1.0, 1.0]:
		var dx := dside * 1.62
		k.call("bx", "bm.timber.smoke", Vector3(dx, 1.38, 42.90), Vector3(0.22, 2.76, 1.36), true)
		k.call("bx", "bm.hide.dark",    Vector3(dx - dside * 0.12, 1.38, 42.90), Vector3(0.04, 2.66, 1.24), false)
		for hy: float in [0.58, 1.38, 2.18]:
			k.call("bx", "bm.iron.dark", Vector3(dx + dside * 0.13, hy, 42.95), Vector3(0.05, 0.14, 1.26), false)
	# Carved Ice-Saw Pictogram over the Ice-House portal (ZERO English!)
	Parts.pictogram_ice_saw(k, Vector3(0.0, 3.65, 43.50), Vector3(0, 0, -1), 0.90)
	# Inner Frost Airlock Divider Wall (z = +50.0, X[-16..+16], y = -3.2 .. +1.2 m, doorway 2.8 m W x 2.8 m H at X=0!)
	k.call("wall", "bm.drystone", Vector3(-16.0, -3.2, 50.0), Vector3(16.0, -3.2, 50.0), 4.4, 0.72, [
		{"u": 16.0, "w": 2.8, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(0.0, -0.20, 50.0), Vector3(4.0, 0.34, 0.86), false)
	# Inner frost-gasket double oak doors swung open into the -3.2 m vault (clear of 2.8 m doorway!)
	for dside_i: float in [-1.0, 1.0]:
		var dxi := dside_i * 1.62
		k.call("bx", "bm.timber.smoke", Vector3(dxi, -1.82, 51.05), Vector3(0.22, 2.74, 1.28), true)
		for hy_i: float in [-2.60, -1.82, -1.04]:
			k.call("bx", "bm.iron.dark", Vector3(dxi - dside_i * 0.12, hy_i, 51.05), Vector3(0.04, 0.12, 1.18), false)
	# Vault Perimeter Walls (West X=-16, East X=+16, South Z=+64, y = -3.2 .. +1.2 m)
	k.call("wall", "bm.drystone", Vector3(-16.0, -3.2, 50.0), Vector3(-16.0, -3.2, 64.0), 4.4, 0.82)
	k.call("wall", "bm.drystone", Vector3( 16.0, -3.2, 50.0), Vector3( 16.0, -3.2, 64.0), 4.4, 0.82)
	k.call("wall", "bm.drystone", Vector3(-16.0, -3.2, 64.0), Vector3( 16.0, -3.2, 64.0), 4.4, 0.88)
	# Section poché core inside z=+64 wall & earth fill Z[+64..+68] tucked cleanly beneath sloped south turf embankment!
	k.call("bx", "bm.earth.berm", Vector3(-9.01, -1.00, 66.0), Vector3(17.98, 3.60, 4.0), true)
	k.call("bx", "bm.earth.berm", Vector3( 9.01, -1.00, 66.0), Vector3(17.98, 3.60, 4.0), true)
	k.call("bx", "bm.poche",      Vector3( 9.01, -4.60, 66.0), Vector3(17.90, 3.40, 3.92), false)
	k.call("bx", "bm.poche",      Vector3(-9.01, -4.60, 66.0), Vector3(17.90, 3.40, 3.92), false)
	k.call("bx", "bm.poche",      Vector3( 0.16, -1.00, 64.0), Vector3( 0.24, 4.20, 0.56), false)

	# ---- 4. Heavy Timber Vault Ceiling & TRUE SLOPED EARTH-AND-TURF BARROW (split cleanly at X=0.0 for Shot 20!)
	for qx: Array in [[-16.4, -0.02], [0.02, 16.4]]:
		var cx := (float(qx[0]) + float(qx[1])) * 0.5
		var sx := float(qx[1]) - float(qx[0])
		# Inner peat-smoked timber ceiling sealing vault cleanly at y = +1.00..+1.36 m
		k.call("bx", "bm.timber.smoke", Vector3(cx, 1.18, 57.0), Vector3(sx, 0.36, 14.6), true)
		# Solid lower insulating core (y = 1.38..3.10)
		k.call("bx", "bm.earth.berm",   Vector3(cx, 2.24, 57.0), Vector3(sx + 0.6, 1.72, 15.0), true)
	k.call("bx", "bm.timber.smoke", Vector3(0.0, 1.18, 57.0), Vector3(0.14, 0.34, 14.4), true)
	# Smooth sloped mossy-turf dugout barrow shell rising cleanly behind the 4.80 m North berm wall up to crest y = 5.05 m (split at X=0.0!)
	for side_b: float in [-1.0, 1.0]:
		var x_in := 0.02 * side_b
		var x_mid := 10.6 * side_b
		var x_out := 17.8 * side_b
		var add_barrow_q := func(mat_k: String, pa: Vector3, pb: Vector3, pc: Vector3, pd: Vector3) -> void:
			var nrm := (pb - pa).cross(pd - pa).normalized()
			if nrm.y < 0.0:
				nrm = -nrm
			var bo := nrm * 0.16
			k.call("quad", mat_k, pa, pd, pc, pb, nrm)
			k.call("quad", "bm.earth.berm", pa - bo, pb - bo, pc - bo, pd - bo, -nrm)
		# Arched grassy barrow crown sloping organically from North parapet Z=44.2 (y=5.05) over Z=55.0 (y=4.55) to Z=65.2 (y=3.20)!
		add_barrow_q.call("bm.turf.moss",
			Vector3(x_in,  5.05, 44.2), Vector3(x_mid, 4.72, 44.2),
			Vector3(x_mid, 3.95, 55.0), Vector3(x_in,  4.55, 55.0))
		add_barrow_q.call("bm.turf.moss",
			Vector3(x_in,  4.55, 55.0), Vector3(x_mid, 3.95, 55.0),
			Vector3(x_mid, 2.75, 65.2), Vector3(x_in,  3.20, 65.2))
		# Outer sloped earthen shoulders dropping down to y = 2.60/1.65 m at X = ±17.8!
		add_barrow_q.call("bm.turf",
			Vector3(x_mid, 4.72, 44.2), Vector3(x_out, 4.20, 44.2),
			Vector3(x_out, 2.75, 55.0), Vector3(x_mid, 3.95, 55.0))
		add_barrow_q.call("bm.turf",
			Vector3(x_mid, 3.95, 55.0), Vector3(x_out, 2.75, 55.0),
			Vector3(x_out, 1.65, 65.2), Vector3(x_mid, 2.75, 65.2))
		# Sloped South embankment closing cleanly onto Fairfell terrace (+0.6 m at Z=68.0)
		add_barrow_q.call("bm.turf.moss",
			Vector3(x_in,  3.20, 65.2), Vector3(x_mid, 2.75, 65.2),
			Vector3(x_mid, 0.72, 68.0), Vector3(x_in,  0.72, 68.0))
		add_barrow_q.call("bm.turf",
			Vector3(x_mid, 2.75, 65.2), Vector3(x_out, 1.65, 65.2),
			Vector3(x_out, 0.72, 68.0), Vector3(x_mid, 0.72, 68.0))
		# Solid drystone vertical retaining flanks sealing West (-17.8) & East (+17.8) barrow shoulders down to grade (0 LookAudit backs!)
		var n_flank := Vector3(side_b, 0.0, 0.0)
		k.call("quad", "bm.drystone",
			Vector3(x_out, -0.04, 44.2), Vector3(x_out, -0.04, 55.0),
			Vector3(x_out,  2.75, 55.0), Vector3(x_out,  4.20, 44.2), n_flank)
		k.call("quad", "bm.drystone",
			Vector3(x_out, -0.04, 55.0), Vector3(x_out, -0.04, 65.2),
			Vector3(x_out,  1.65, 65.2), Vector3(x_out,  2.75, 55.0), n_flank)
		k.call("quad", "bm.drystone",
			Vector3(x_out, -0.04, 65.2), Vector3(x_out, -0.04, 68.0),
			Vector3(x_out,  0.72, 68.0), Vector3(x_out,  1.65, 65.2), n_flank)
	# Airlock ceiling cap (Z[+44..+50], y = +3.35 .. +3.65 m, split at X=0.0)
	for qx_a: Array in [[-8.4, -0.02], [0.02, 8.4]]:
		var cx := (float(qx_a[0]) + float(qx_a[1])) * 0.5
		var sx := float(qx_a[1]) - float(qx_a[0])
		k.call("bx", "bm.timber.smoke", Vector3(cx, 3.46, 47.0), Vector3(sx, 0.36, 6.4), true)
	# Heavy structural timber posts, transverse vault girders & hung forged ice-tools inside the -3.2 m Blue-Ice Pit!
	for px: float in [-7.5, 7.5]:
		for pz: float in [53.2, 57.5, 61.6]:
			k.call("bx", "bm.timber.smoke", Vector3(px, -1.10, pz), Vector3(0.42, 4.20, 0.42), true)
			var in_x := 0.24 if px < 0.0 else -0.24
			# Forged iron ice-tongs & spare two-man frame saws racked on the timber columns!
			k.call("bx",  "bm.tin",       Vector3(px + in_x, -1.55, pz), Vector3(0.04, 1.12, 0.20), false)
			k.call("rod", "bm.oak",       Vector3(px + in_x, -0.98, pz - 0.22), Vector3(px + in_x, -0.98, pz + 0.22), 0.028, 0.028, 6, true)
	for pz_b: float in [53.2, 57.5, 61.6]:
		k.call("bx", "bm.timber.smoke", Vector3(-8.01, 0.84, pz_b), Vector3(15.9, 0.34, 0.34), false)
		k.call("bx", "bm.timber.smoke", Vector3( 8.01, 0.84, pz_b), Vector3(15.9, 0.34, 0.34), false)
	# Irregular sculpted highland rim boulders weighting the sloped grassy dugout barrow!
	var b_idx := 0
	for bx_r: float in [-13.2, -8.2, -3.4, 3.4, 8.2, 13.2]:
		b_idx += 1
		var by_n := 4.86 if absf(bx_r) < 6.0 else (4.48 if absf(bx_r) < 10.5 else 3.80)
		k.call("boulder", "bm.boulder", Vector3(bx_r, by_n, 48.2), 0.68, 0.56, b_idx, false)
		k.call("boulder", "bm.boulder", Vector3(bx_r, by_n - 1.15, 60.8), 0.72, 0.58, b_idx + 5, false)

	# ---- 5. HERO INTERIORS: Roofed Loading Bay Portico, Fully Bolted Iron Ice-Hoist, Glacier-Blue Vault & Cold Lanternlobelia Lamps!
	# Ground-level Loading Bay: 2 packed Nulab Ice-Sledges + pale sawdust chests + overhead timber-and-turf shelter roof!
	Parts.ice_sledge(k, Vector3(-8.5, 0.0, 39.8), false)
	Parts.ice_sledge(k, Vector3( 8.5, 0.0, 39.8), false)
	k.call("bx", "bm.oak",     Vector3(-13.8, 0.50, 41.8), Vector3(2.4, 1.00, 1.3), true)
	k.call("bx", "bm.sawdust", Vector3(-13.8, 1.04, 41.8), Vector3(2.1, 0.14, 1.0), false)
	k.call("bx", "bm.oak",     Vector3( 13.8, 0.50, 41.8), Vector3(2.4, 1.00, 1.3), true)
	k.call("bx", "bm.sawdust", Vector3( 13.8, 1.04, 41.8), Vector3(2.1, 0.14, 1.0), false)
	# ROOFED TIMBER-AND-TURF LOADING PORTICO connecting front posts (z=36.8) cleanly back into the 4.80 m berm wall (z=44.0)!
	for lpx: float in [-14.0, -4.6, 4.6, 14.0]:
		k.call("bx",  "bm.timber.smoke", Vector3(lpx, 1.90, 36.8), Vector3(0.34, 3.80, 0.34), true)
		k.call("rod", "bm.timber",       Vector3(lpx, 2.95, 36.8), Vector3(lpx, 3.78, 37.85), 0.10, 0.10, 6, true)
		if absf(lpx) > 5.0:
			var kd := -1.0 if lpx > 0.0 else 1.0
			k.call("rod", "bm.timber", Vector3(lpx, 2.95, 36.8), Vector3(lpx + kd * 1.10, 3.78, 36.8), 0.10, 0.10, 6, true)
	k.call("bx", "bm.timber", Vector3(-7.45, 3.82, 36.8), Vector3(14.8, 0.32, 0.42), false)
	k.call("bx", "bm.timber", Vector3( 7.45, 3.82, 36.8), Vector3(14.8, 0.32, 0.42), false)
	# Sloped rafters tying front portico beam (z=36.4, y=3.88) back into North berm wall ledger (z=44.0, y=4.54)
	for rax: float in [-14.0, -9.3, -4.6, -0.45, 0.45, 4.6, 9.3, 14.0]:
		k.call("rod", "bm.timber.smoke", Vector3(rax, 3.88, 36.4), Vector3(rax, 4.54, 44.1), 0.12, 0.12, 6, true)
	# Central X=0.0 ridge seam rafter hermetically sealing the 4 cm Shot-20 roof split against LookAudit rays!
	k.call("rod", "bm.timber.smoke", Vector3(0.0, 4.02, 36.2), Vector3(0.0, 4.70, 44.2), 0.16, 0.16, 6, true)
	# Thick mossy-turf sloped shed roof over Loading Bay (split cleanly at X=0.0 for Shot 20!) + weighting eave boulders!
	var rt := 0.36
	for qx_p: Array in [[-15.2, -0.02], [0.02, 15.2]]:
		var xa := float(qx_p[0]); var xb := float(qx_p[1])
		var p0 := Vector3(xa, 3.92, 36.2); var p1 := Vector3(xb, 3.92, 36.2)
		var p2 := Vector3(xb, 4.60, 44.2); var p3 := Vector3(xa, 4.60, 44.2)
		var n_up := (p3 - p0).cross(p1 - p0).normalized()
		if n_up.y < 0.0:
			n_up = -n_up
		var off := n_up * rt
		k.call("quad", "bm.turf.moss",    p0 + off, p3 + off, p2 + off, p1 + off, n_up)
		k.call("quad", "bm.timber.smoke", p0, p1, p2, p3, -n_up)
		k.call("quad", "bm.timber",       p0, p0 + off, p1 + off, p1, Vector3(0, 0, -1))
		k.call("quad", "bm.timber",       p3 + off, p3, p2, p2 + off, Vector3(0, 0, 1))
		if xa < -1.0:
			k.call("quad", "bm.timber", p0, p3, p3 + off, p0 + off, Vector3(-1, 0, 0))
		else:
			k.call("quad", "bm.timber", p1, p1 + off, p2 + off, p2, Vector3(1, 0, 0))
	for rbi: float in [-12.5, -7.0, -2.5, 2.5, 7.0, 12.5]:
		k.call("boulder", "bm.boulder", Vector3(rbi, 4.44, 37.2), 0.44, 0.36, int(absf(rbi)), false)
	# FIXES SHOT 12 P0 #2: Fully Supported Forged-Iron Ice-Block Hoist Gantry bolted to side tie-girders, wall corbels & rafters!
	# Twin longitudinal carrier tie-beams spanning front posts (z=36.8) directly back into stone wall corbels (z=43.55) at x=±4.60!
	for hx_s: float in [-4.60, 4.60]:
		k.call("bx",  "bm.timber.smoke", Vector3(hx_s, 3.84, 40.2), Vector3(0.28, 0.30, 6.8), false)
		k.call("bx",  "bm.slate.d",      Vector3(hx_s, 3.68, 43.38), Vector3(0.46, 0.62, 0.56), false)
		k.call("rod", "bm.timber",       Vector3(hx_s, 3.12, 43.52), Vector3(hx_s, 3.80, 42.55), 0.09, 0.09, 6, true)
	# Heavy riveted steel hoist I-beam spanning X[-4.82..+4.82] seated solidly across BOTH longitudinal carrier beams!
	k.call("bx",  "bm.rail.steel", Vector3(0.0, 3.82, 40.4), Vector3(9.64, 0.24, 0.28), false)
	# Four forged-iron vertical suspension hanger straps & bolted saddle yokes tying the I-beam rigidly UP to the portico rafters!
	for shx: float in [-4.60, -0.45, 0.45, 4.60]:
		k.call("bx", "bm.iron.dark", Vector3(shx, 4.06, 40.4), Vector3(0.14, 0.56, 0.34), false)
		k.call("bx", "bm.bolt",      Vector3(shx, 3.82, 40.4), Vector3(0.20, 0.30, 0.34), false)
	# Diagonal iron sway braces stiffening the central hoist trolley directly to the overhead roof rafters!
	k.call("rod", "bm.iron.dark", Vector3(-1.40, 3.88, 40.4), Vector3(-0.45, 4.30, 40.4), 0.032, 0.032, 6, true)
	k.call("rod", "bm.iron.dark", Vector3( 1.40, 3.88, 40.4), Vector3( 0.45, 4.30, 40.4), 0.032, 0.032, 6, true)
	k.call("cyl", "bm.bronze",     Vector3(0.0, 3.60, 40.4), 0.22, 0.14, 10, false)
	k.call("rod", "bm.iron.dark",  Vector3(0.0, 3.55, 40.4), Vector3(0.0, 2.45, 40.4), 0.028, 0.026, 6, true)
	k.call("rod", "bm.iron.dark",  Vector3(0.0, 2.45, 40.4), Vector3(-0.34, 2.02, 40.4), 0.026, 0.020, 6, true)
	k.call("rod", "bm.iron.dark",  Vector3(0.0, 2.45, 40.4), Vector3( 0.34, 2.02, 40.4), 0.026, 0.020, 6, true)

	# Subterranean -3.2 m Blue-Ice Vault: oak duckboard walkways, smoked-timber sawdust cribbing & glossy cyan ice blocks!
	# Slatted oak duckboard floor walks flanking a dark-slate center meltwater drain (y = -3.14 m -> rich floor rhythm!)
	for dz_w: float in [52.8, 59.6]:
		for dx_w: float in [-3.8, 3.8]:
			k.call("bx", "bm.timber", Vector3(dx_w, -3.16, dz_w), Vector3(4.6, 0.07, 2.4), false)
	k.call("bx", "bm.timber.smoke", Vector3(0.0, -3.17, 52.6), Vector3(2.4, 0.05, 4.2), false)
	for sx: float in [-1.0, 1.0]:
		var ix := sx * 12.2
		# Smoked-timber retaining cribbing curb bordering the pale pine-sawdust bed (bottom -3.15 -> 0 coplanar!)
		var curb_x := sx * 9.22
		k.call("bx", "bm.timber.smoke", Vector3(curb_x, -2.86, 57.0), Vector3(0.24, 0.58, 11.7), true)
		for st_z: float in [51.6, 54.4, 57.0, 59.6, 62.4]:
			k.call("bx", "bm.timber", Vector3(curb_x - sx * 0.16, -2.82, st_z), Vector3(0.18, 0.68, 0.18), false)
		# Pale warm-tan pine sawdust insulation bed (0.56 m curb > WalkAudit lift=0.36!)
		k.call("bx", "bm.sawdust", Vector3(ix, -2.92, 57.0), Vector3(5.8, 0.56, 11.4), true)
		# Lower course of glossy crystalline translucent glacier-blue pond-ice blocks (6 massive blocks per side!)
		for bi in 5:
			var bz := 52.6 + float(bi) * 2.18
			var mkey := "bm.ice.blue" if bi % 2 == 0 else "bm.ice.deep"
			k.call("bx", mkey, Vector3(ix + sx * 0.4, -2.02, bz), Vector3(3.4, 1.24, 1.92), true)
			if bi >= 1 and bi <= 3:
				var mkey2 := "bm.ice.deep" if bi % 2 == 0 else "bm.ice.blue"
				k.call("bx", mkey2, Vector3(ix + sx * 0.9, -0.88, bz), Vector3(2.4, 1.04, 1.72), true)
	# South back wall towering ice stack (Z = +62.0) with smoked-timber cribbing curb!
	k.call("bx", "bm.timber.smoke", Vector3(0.0, -2.86, 60.62), Vector3(14.3, 0.58, 0.24), true)
	k.call("bx", "bm.sawdust",      Vector3(0.0, -2.92, 62.1),  Vector3(14.0, 0.56, 2.8), true)
	k.call("bx", "bm.ice.blue",     Vector3(-3.8, -1.96, 62.1), Vector3(3.6, 1.36, 2.1), true)
	k.call("bx", "bm.ice.deep",     Vector3( 0.0, -1.96, 62.1), Vector3(3.6, 1.36, 2.1), true)
	k.call("bx", "bm.ice.blue",     Vector3( 3.8, -1.96, 62.1), Vector3(3.6, 1.36, 2.1), true)
	k.call("bx", "bm.ice.deep",     Vector3(-1.8, -0.76, 62.3), Vector3(3.2, 1.06, 1.7), true)
	k.call("bx", "bm.ice.blue",     Vector3( 1.8, -0.76, 62.3), Vector3(3.2, 1.06, 1.7), true)

	# Central HERO Ice-Sawing Block (fellgang_common_icehouse_saw_block) at (0, -3.2, +56.5) + working sawdust sacks, ice-hooks & hemp coils!
	Parts.icehouse_saw_block(k, Vector3(0.0, -3.2, 56.5))
	# Loading Bay & Vault secondary packing clutter: spilled golden pine sawdust, burlap insulation sacks, coiled lashing rope & leaning ice-hooks!
	for bay_x: float in [-5.6, 5.6]:
		k.call("cyl", "bm.sack",    Vector3(bay_x, 0.34, 42.4), 0.32, 0.68, 12, true)
		k.call("cyl", "bm.hemp",    Vector3(bay_x + (0.85 if bay_x < 0 else -0.85), 0.16, 42.1), 0.36, 0.28, 12, false)
		k.call("cyl", "bm.sawdust", Vector3(bay_x * 0.72, 0.032, 40.8), 1.05, 0.04, 12, false)
		k.call("rod", "bm.oak",     Vector3(bay_x * 0.45, 0.12, 43.30), Vector3(bay_x * 0.45 + 0.22, 1.85, 43.52), 0.028, 0.024, 6, true)
		k.call("rod", "bm.iron.dark", Vector3(bay_x * 0.45 + 0.22, 1.85, 43.52), Vector3(bay_x * 0.45 + 0.44, 1.66, 43.46), 0.026, 0.016, 5, true)
	for vx_s: float in [-5.4, 5.4]:
		k.call("bx",  "bm.timber",  Vector3(vx_s, -2.86, 58.6), Vector3(1.15, 0.68, 0.92), true)
		k.call("bx",  "bm.sawdust", Vector3(vx_s, -2.48, 58.6), Vector3(0.92, 0.14, 0.72), false)
		k.call("cyl", "bm.hemp",    Vector3(vx_s + (0.95 if vx_s < 0 else -0.95), -3.02, 57.6), 0.34, 0.26, 12, false)

	# 7 Hanging Cold-Blue Bioluminescent Lanternlobelia Chill-Lamps (ZERO FLAME!)
	Parts.lanternlobelia_lamp(k, Vector3( 0.0,  2.85, 42.2), 4.32)  # Portico entrance chill-lamp
	Parts.lanternlobelia_lamp(k, Vector3( 0.0,  1.65, 47.0), 3.30)  # Frost airlock chill-lamp
	Parts.lanternlobelia_lamp(k, Vector3( 0.0, -0.45, 56.5), 1.00)  # Directly over Ice-Sawing Block!
	Parts.lanternlobelia_lamp(k, Vector3(-5.8, -0.45, 53.5), 1.00)
	Parts.lanternlobelia_lamp(k, Vector3( 5.8, -0.45, 53.5), 1.00)
	Parts.lanternlobelia_lamp(k, Vector3(-5.8, -0.45, 60.0), 1.00)
	Parts.lanternlobelia_lamp(k, Vector3( 5.8, -0.45, 60.0), 1.00)

	# ---- 6. 3 Active Lamps — STRICTLY COLD-BLUE LANTERNLABOLIA ONLY (ZERO FLAME / ZERO WARM COLOR; low specular kills glare orbs!)
	var l_air: OmniLight3D = z.call("lamp", Vector3( 0.0,  1.55, 46.8), Color(0.24, 0.78, 1.00), 5.6, 14.0, false)  # Airlock cold-blue chill-lamp
	var l_vw:  OmniLight3D = z.call("lamp", Vector3(-3.8, -0.60, 56.5), Color(0.22, 0.76, 1.00), 8.6, 20.0, true)   # West ice-vault cold-blue shadowed lamp
	var l_ve:  OmniLight3D = z.call("lamp", Vector3( 4.2, -0.60, 57.5), Color(0.26, 0.82, 1.00), 7.2, 19.0, false)  # East ice-vault cold-blue bounce lamp
	for il: OmniLight3D in [l_air, l_vw, l_ve]:
		if il != null:
			il.light_specular = 0.06

	# ---- 7. Interactive [E] Gadgets (#14 Saw-Block + #25 Monorail Ice-Sled) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["icehouse_saw_block"]     = [Parts.hl_box(z, Vector3( 0.0, -2.35, 56.5), Vector3(2.4, 1.8, 1.5), lmask, m_hl)]
	hl["icehouse_monorail_sled"] = [Parts.hl_box(z, Vector3( 8.5,  0.65, 39.8), Vector3(3.0, 1.3, 1.7), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "icehouse_saw_block",     Vector3(0.0, -2.05, 54.9), "Saw blue pond-ice slab beneath lanternlobelia lamps", func() -> void: host.call("action_saw_pond_ice"), "use")
	z.call("u", "icehouse_monorail_sled", Vector3(6.8,  1.15, 39.8), "Inspect monorail ice-tongs and lashed glacier sled", func() -> void: host.call("action_inspect_ice_sled"), "look")
