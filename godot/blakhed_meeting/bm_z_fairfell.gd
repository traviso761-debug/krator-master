extends RefCounted
## ZONE 8: bm_fairfell — FAIRFELL JUDGES' TERRACE, COB-TROTTING OVAL & WINTERINGS EDGE (+0.6 / +2.4 m).
##   - Elevated Fair Judges' Stand (+2.4 m dais at X[-10..+10], Z[+69..+77], twin 12-riser stairs from +0.6 m)
##     with Bigun's Fair Seat, Judges' War-Drum & Tally Slate [Cross-Zone Link #3!], Raised-Palms Banner & Cairn!
##   - Hurdle-Ringed Cob-Trotting Oval (rx=29 m, rz=14 m centered at (0, +97), 4.2 m hurdle gates,
##     5-notch Traveller shepherds' score posts, and 4 animated sculpted trotting Cobs!)
##   - Winterings Traveller Vardo Wagon Edge (X[-76..-36]): 3 painted bow-top vardos, 2 arched canvas bender tents,
##     iron-tripod campfires, copper kettles, wool drying racks & fair trade chest!
##   - Fairfell Livestock Pens (X[+36..+76]): oak hurdle pens with 5-notch shepherds' score posts,
##     resting Traveller cobs/ponies, unnamed rim-herd fodder folds, and 2 canonical 2.4 m Dalab pack-lizards!
##   - Split cleanly at X=0.0 for Shot 20 N-S Cross Section!
##   - 2 active lamps (Judges' Stand brazier + Winterings Traveller campfire).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Fairfell Elevated Turf Terrace Floor (y = +0.60 m, X[-76..+76], Z[+68..+116], split at X=0.0!)
	for qx: Array in [[-76.0, -0.02], [0.02, 76.0]]:
		var cx := (float(qx[0]) + float(qx[1])) * 0.5
		var sx := float(qx[1]) - float(qx[0])
		k.call("bx", "bm.turf",  Vector3(cx,  0.35, 92.0), Vector3(sx, 0.50, 48.0), true)
		k.call("bx", "bm.poche", Vector3(cx, -2.20, 92.0), Vector3(sx - 0.12, 4.54, 47.8), false)
	k.call("bx", "bm.turf", Vector3(0.0, 0.35, 92.0), Vector3(0.14, 0.50, 47.9), true)

	# ---- 2. Solid Perimeter Low Drystone & Oak Hurdle Boundary (inset 0.05 m -> 0 coplanar with turf terrace!)
	k.call("bx", "bm.drystone", Vector3(-75.52, 1.34,  92.0), Vector3(0.80, 1.44, 47.8), true)
	k.call("bx", "bm.drystone", Vector3( 75.52, 1.34,  92.0), Vector3(0.80, 1.44, 47.8), true)
	k.call("bx", "bm.drystone", Vector3(-37.96, 1.34, 115.52), Vector3(75.7, 1.44, 0.80), true)
	k.call("bx", "bm.drystone", Vector3( 37.96, 1.34, 115.52), Vector3(75.7, 1.44, 0.80), true)
	# North corner returns sealing X[-76..-68] & X[+64..+76] along Z=+68
	k.call("bx", "bm.drystone", Vector3(-71.95, 1.34, 68.42), Vector3(7.9, 1.44, 0.72), true)
	k.call("bx", "bm.drystone", Vector3( 69.95, 1.34, 68.42), Vector3(11.9, 1.44, 0.72), true)

	# ---- 3. HERO: Fairfell Judges' Stand (+2.40 m dais at X[-10..+10], Z[+69..+77], split at X=0.0!)
	for qx_j: Array in [[-10.0, -0.02], [0.02, 10.0]]:
		var cx := (float(qx_j[0]) + float(qx_j[1])) * 0.5
		var sx := float(qx_j[1]) - float(qx_j[0])
		k.call("bx", "bm.drystone", Vector3(cx, 1.50, 73.0), Vector3(sx, 1.80, 8.0), true)
	k.call("bx", "bm.slate", Vector3(0.0, 2.38, 73.0), Vector3(0.16, 0.08, 7.9), true)
	# Twin 12-riser dark rim-slate stairs climbing cleanly from +0.60 m up to +2.38 m WITH stepped drystone masonry cheek stringers & handrails!
	k.call("stair_flight", "bm.slate", Vector3(-13.8, 0.60, 73.0), Vector3(-10.04, 2.38, 73.0), 3.6, 12)
	k.call("stair_flight", "bm.slate", Vector3( 13.8, 0.60, 73.0), Vector3( 10.04, 2.38, 73.0), 3.6, 12)
	for jside: float in [-1.0, 1.0]:
		var x_bot := jside * 13.95
		var x_top := jside * 10.04
		for z_ch: float in [70.92, 75.08]:
			# Stepped drystone stair cheek masonry walls supporting both sides of each flight (zero untextured floating slab!)
			for ci_s in 3:
				var f0 := float(ci_s) / 3.0; var f1 := float(ci_s + 1) / 3.0
				var sx_c := absf(x_top - x_bot) / 3.0 + 0.04
				var cx_c := lerpf(x_bot, x_top, (f0 + f1) * 0.5)
				var ch_c := 0.85 + float(ci_s) * 0.62
				k.call("bx", "bm.drystone", Vector3(cx_c, 0.60 + ch_c * 0.5, z_ch), Vector3(sx_c, ch_c, 0.44), true)
				k.call("bx", "bm.kerb",     Vector3(cx_c, 0.60 + ch_c + 0.06, z_ch), Vector3(sx_c + 0.06, 0.12, 0.52), false)
			k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(x_bot, 0.60, z_ch), Vector3(x_top, 2.38, z_ch), 1.08, 4)
	# Judges' Stand Timber Balcony Rail, Canopy Posts, Turf Roof & Raised-Palms Pictogram Banner!
	k.call("bx", "bm.timber", Vector3(-5.01, 2.94, 76.75), Vector3(9.8, 1.08, 0.24), true)
	k.call("bx", "bm.timber", Vector3( 5.01, 2.94, 76.75), Vector3(9.8, 1.08, 0.24), true)
	k.call("bx", "bm.timber", Vector3( 0.00, 2.94, 69.25), Vector3(19.6, 1.08, 0.24), true)
	for jpx: float in [-9.4, -3.2, 3.2, 9.4]:
		for jpz: float in [69.4, 76.6]:
			k.call("bx",  "bm.timber.smoke", Vector3(jpx, 4.40, jpz), Vector3(0.34, 4.00, 0.34), true)
			var kdz := -1.0 if jpz > 73.0 else 1.0
			k.call("rod", "bm.timber", Vector3(jpx, 5.45, jpz), Vector3(jpx, 6.32, jpz + kdz * 0.95), 0.10, 0.10, 6, true)
		# Exposed A-frame king-post truss spanning North-South at each Judges' Stand bay!
		k.call("bx",  "bm.timber.smoke", Vector3(jpx, 6.32, 73.0), Vector3(0.28, 0.28, 8.6), false)
		k.call("bx",  "bm.timber.smoke", Vector3(jpx, 7.08, 73.0), Vector3(0.24, 1.48, 0.24), false)
		k.call("rod", "bm.timber", Vector3(jpx, 6.45, 68.4), Vector3(jpx, 7.82, 73.0), 0.13, 0.13, 6, true)
		k.call("rod", "bm.timber", Vector3(jpx, 6.45, 77.6), Vector3(jpx, 7.82, 73.0), 0.13, 0.13, 6, true)
	# TRUE PITCHED GABLED MOSSY-TURF PAVILION ROOF over Judges' Stand (eave 6.45 -> ridge 7.85, split cleanly at X=0.0!)
	var jrt := 0.42
	for qx_c: Array in [[-10.8, -0.02], [0.02, 10.8]]:
		var xa := float(qx_c[0]); var xb := float(qx_c[1])
		for slp: Array in [
			[Vector3(xa, 6.45, 68.4), Vector3(xa, 7.85, 73.0), Vector3(xb, 7.85, 73.0), Vector3(xb, 6.45, 68.4), Vector3(0, 0, -1)],
			[Vector3(xa, 7.85, 73.0), Vector3(xa, 6.45, 77.6), Vector3(xb, 6.45, 77.6), Vector3(xb, 7.85, 73.0), Vector3(0, 0,  1)],
		]:
			var pa: Vector3 = slp[0]; var pb: Vector3 = slp[1]; var pc: Vector3 = slp[2]; var pd: Vector3 = slp[3]; var en: Vector3 = slp[4]
			var nu := (pb - pa).cross(pd - pa).normalized()
			if nu.y < 0.0:
				nu = -nu
			var off := nu * jrt
			k.call("quad", "bm.turf.moss",    pa + off, pd + off, pc + off, pb + off, nu)
			k.call("quad", "bm.timber.smoke", pa, pb, pc, pd, -nu)
			k.call("quad", "bm.timber",       pa, pa + off, pb + off, pb, Vector3(-1, 0, 0))
			k.call("quad", "bm.timber",       pd + off, pd, pc, pc + off, Vector3(1, 0, 0))
			if en.z < 0.0:
				k.call("quad", "bm.timber", pa, pd, pd + off, pa + off, en)
			else:
				k.call("quad", "bm.timber", pb, pb + off, pc + off, pc, en)
	# Ridge beam & sculpted eave boulders + festive clan pennants along the South Judges' Stand fascia!
	k.call("bx", "bm.timber.smoke", Vector3(-5.42, 7.88, 73.0), Vector3(10.7, 0.24, 0.28), false)
	k.call("bx", "bm.timber.smoke", Vector3( 5.42, 7.88, 73.0), Vector3(10.7, 0.24, 0.28), false)
	for jbx: float in [-9.2, -5.2, -1.8, 1.8, 5.2, 9.2]:
		k.call("boulder", "bm.boulder", Vector3(jbx, 6.96, 76.9), 0.38, 0.30, int(absf(jbx)), false)
		k.call("boulder", "bm.boulder", Vector3(jbx, 6.96, 69.1), 0.38, 0.30, int(absf(jbx)) + 3, false)
	var jp_cols := ["bm.wool.red", "bm.wool.ochre", "bm.wool.teal"]
	for jpi in 12:
		var jpx_f := -9.6 + float(jpi) * 1.74
		k.call("bx", jp_cols[jpi % 3], Vector3(jpx_f, 6.08, 77.66), Vector3(0.56, 0.62, 0.06), false)
	# Bigun's Fair Seat, War-Drum, Notched Tally Slate, Judges' Brazier & Raised-Palms Banner!
	k.call("bx", "bm.rail.steel", Vector3(0.0, 2.86, 71.2), Vector3(1.4, 0.92, 0.92), true)
	k.call("bx", "bm.rail.steel", Vector3(0.0, 3.72, 70.8), Vector3(1.4, 1.25, 0.20), true)
	k.call("bx", "bm.wool.red",   Vector3(0.0, 3.38, 71.2), Vector3(1.16, 0.10, 0.72), false)
	Parts.war_drum(k, Vector3(-3.8, 2.40, 74.2), 1.0)
	# Tally Slate on timber easel east of seat
	k.call("bx", "bm.timber", Vector3(3.8, 3.25, 74.0), Vector3(1.45, 1.55, 0.24), true)
	k.call("bx", "bm.tablet", Vector3(3.8, 3.45, 74.16), Vector3(1.22, 1.08, 0.08), false)
	Parts.shepherds_score_marks(k, Vector3(3.5, 3.45, 74.22), Vector3(0, 0, 1), 2)
	Parts.pictogram_raised_palms(k, Vector3(0.0, 5.45, 76.82), Vector3(0, 0, 1), 1.25)
	# Judges' Iron Brazier on East terrace corner (sculpted peat flame!) & Fair Judges' Cairn relocated clear of Shot 17 edge!
	k.call("cyl", "bm.iron.dark", Vector3(7.6, 2.95, 74.8), 0.42, 1.10, 10, true)
	Parts.peat_fire_cluster(k, Vector3(7.6, 3.46, 74.8), 0.56)
	k.call("boulder", "bm.boulder",    Vector3(-26.5, 1.25, 72.8), 1.40, 1.30, 1, true)
	k.call("boulder", "bm.boulder",    Vector3(-26.5, 2.25, 72.8), 0.92, 0.86, 2, false)
	k.call("boulder", "bm.slate.pale", Vector3(-26.5, 2.92, 72.8), 0.54, 0.58, 3, false)

	# ---- 4. HERO: Hurdle-Ringed Cob-Trotting Oval (center (0, +97), rx=29 m, rz=14 m, 4.2 m gates!)
	var oc := Vector3(0.0, 0.60, 97.0)
	# Packed beaten-earth racing oval track + mossy inner grass oval (staggered 0.02 m -> 0 coplanar!)
	for si in 32:
		var a0 := float(si) * TAU / 32.0
		var a1 := float(si + 1) * TAU / 32.0
		var am := (a0 + a1) * 0.5
		var p_in0  := oc + Vector3(cos(a0) * 23.0, 0.02, sin(a0) * 9.5)
		var p_in1  := oc + Vector3(cos(a1) * 23.0, 0.02, sin(a1) * 9.5)
		var p_out0 := oc + Vector3(cos(a0) * 30.0, 0.02, sin(a0) * 15.2)
		var p_out1 := oc + Vector3(cos(a1) * 30.0, 0.02, sin(a1) * 15.2)
		k.call("quad", "bm.fell.dirt", p_in0, p_out0, p_out1, p_in1, Vector3.UP)
		# Outer oak hurdle rail segments (leaving 4.2 m wide cob gates at North, South, East & West!)
		var is_gate := (absf(cos(am)) > 0.96) or (absf(sin(am)) > 0.96)
		if not is_gate:
			var hp0 := oc + Vector3(cos(a0) * 30.6, 0.0, sin(a0) * 15.8)
			var hp1 := oc + Vector3(cos(a1) * 30.6, 0.0, sin(a1) * 15.8)
			k.call("bx", "bm.oak", hp0 + Vector3(0, 0.62, 0), Vector3(0.18, 1.24, 0.18), true)
			k.call("rod", "bm.oak", hp0 + Vector3(0, 0.96, 0), hp1 + Vector3(0, 0.96, 0), 0.055, 0.055, 6, true)
			k.call("rod", "bm.oak", hp0 + Vector3(0, 0.52, 0), hp1 + Vector3(0, 0.52, 0), 0.050, 0.050, 6, true)
			if si % 4 == 0:
				var out_n := Vector3(cos(am), 0.0, sin(am))
				Parts.shepherds_score_marks(k, hp0 + Vector3(0, 0.72, 0), out_n, 1)
	# Inner oval natural turf variation: low stacked highland turning-stone cairn & weathered boulder markers (ZERO bright green slab!)
	k.call("boulder", "bm.boulder",    Vector3( 0.0, 0.86, 97.0), 1.05, 0.72, 1, false)
	k.call("boulder", "bm.slate.pale", Vector3( 0.0, 1.38, 97.0), 0.62, 0.50, 4, false)
	k.call("boulder", "bm.boulder",    Vector3(-7.5, 0.76, 97.0), 0.62, 0.44, 2, false)
	k.call("boulder", "bm.boulder",    Vector3( 7.5, 0.76, 97.0), 0.62, 0.44, 3, false)
	k.call("bx", "bm.fell.dirt", Vector3(0.0, 0.618, 79.4), Vector3(24.0, 0.02, 2.8), false)
	# HERO FOREGROUND FAIRFELL PRIZE-BEAST JUDGING CORRAL & DALAB PACK-LIZARD BARTER RAIL (X[-28.5..-19.5], Z[+78.5..+85.5]!)
	# Organic multi-lobed trodden warm-earth & mossy peat bedding (staggered >= 14 mm in Y -> ZERO bright pale discs or coplanar faces!)
	k.call("cyl", "bm.fell.dirt",  Vector3(-24.4, 0.614, 81.8), 3.65, 0.020, 18, false)
	k.call("cyl", "bm.earth.berm", Vector3(-21.8, 0.628, 80.6), 2.55, 0.018, 16, false)
	k.call("cyl", "bm.earth.berm", Vector3(-26.4, 0.642, 82.8), 2.35, 0.018, 16, false)
	k.call("bx",  "bm.hemp",       Vector3(-20.6, 0.82,  79.0), Vector3(0.95, 0.44, 0.62), false)
	k.call("bx",  "bm.hemp",       Vector3(-27.6, 0.82,  79.2), Vector3(0.88, 0.42, 0.58), false)
	for jseg: Array in [
		[Vector3(-28.4, 0.60, 78.2), Vector3(-19.8, 0.60, 78.2)],
		[Vector3(-19.8, 0.60, 78.2), Vector3(-19.8, 0.60, 84.8)],
		[Vector3(-28.4, 0.60, 78.2), Vector3(-28.4, 0.60, 84.8)],
	]:
		var ja: Vector3 = jseg[0]; var jb: Vector3 = jseg[1]
		k.call("bx",  "bm.oak", ja + Vector3(0, 0.56, 0), Vector3(0.18, 1.12, 0.18), true)
		k.call("bx",  "bm.oak", jb + Vector3(0, 0.56, 0), Vector3(0.18, 1.12, 0.18), true)
		k.call("rod", "bm.oak", ja + Vector3(0, 0.92, 0), jb + Vector3(0, 0.92, 0), 0.052, 0.052, 6, true)
		k.call("rod", "bm.oak", ja + Vector3(0, 0.48, 0), jb + Vector3(0, 0.48, 0), 0.048, 0.048, 6, true)
		k.call("rod", "bm.timber.smoke", ja + Vector3(0, 0.10, 0), jb + Vector3(0, 0.10, 0), 0.075, 0.075, 6, true)
	for kst: Vector3 in [Vector3(-28.6, 0.68, 84.2), Vector3(-20.2, 0.68, 84.6), Vector3(-24.0, 0.66, 85.2)]:
		k.call("boulder", "bm.boulder", kst, 0.34, 0.24, int(absf(kst.x)), false)
	Parts.shepherds_score_marks(k, Vector3(-28.4, 1.28, 84.8), Vector3(-1, 0, 0), 2)
	# Hero 2.4 m Striped Dalab Pack-Lizard (tended by canonical green-skin Dalab factor!) + 2 Shaggy Horned Unnamed Rim-Herd Beasts!
	Parts.dalab_pack_lizard(k, Vector3(-24.6, 0.60, 83.2), 0.72)
	Parts.unnamed_rim_herd_beast(k, Vector3(-22.2, 0.60, 79.8), 2.38, 1.08)
	Parts.unnamed_rim_herd_beast(k, Vector3(-26.0, 0.60, 79.6), 1.52, 0.98)
	k.call("bx", "bm.salt",    Vector3(-23.8, 0.90, 81.2), Vector3(0.68, 0.58, 0.58), true)
	k.call("bx", "bm.sawdust", Vector3(-21.2, 0.84, 83.0), Vector3(1.60, 0.46, 0.95), true)
	# 4 Visible Fairfell Wooden Cob-Trial Hurdles across the racing oval (white-lime jump rails!)
	for ha: float in [-2.18, -0.96, 0.96, 2.18]:
		var h_in  := oc + Vector3(cos(ha) * 23.6, 0.0, sin(ha) * 9.9)
		var h_out := oc + Vector3(cos(ha) * 29.4, 0.0, sin(ha) * 14.8)
		k.call("bx",  "bm.timber",     h_in  + Vector3(0, 0.45, 0), Vector3(0.18, 0.90, 0.18), false)
		k.call("bx",  "bm.timber",     h_out + Vector3(0, 0.45, 0), Vector3(0.18, 0.90, 0.18), false)
		k.call("rod", "bm.lime.white", h_in  + Vector3(0, 0.74, 0), h_out + Vector3(0, 0.74, 0), 0.052, 0.052, 6, true)
		k.call("rod", "bm.oak",        h_in  + Vector3(0, 0.42, 0), h_out + Vector3(0, 0.42, 0), 0.044, 0.044, 6, true)
	# White-lime Start/Finish line across the North straightaway directly facing the Judges' Stand + festive pennant poles!
	k.call("bx", "bm.lime.white", Vector3(0.0, 0.64, 84.8), Vector3(0.36, 0.04, 6.2), false)
	for spx: float in [-2.6, 2.6]:
		k.call("bx", "bm.timber.smoke", Vector3(spx, 1.95, 81.2), Vector3(0.16, 2.70, 0.16), true)
		k.call("bx", "bm.wool.ochre" if spx < 0.0 else "bm.wool.red", Vector3(spx + (0.38 if spx < 0 else -0.38), 2.80, 81.2), Vector3(0.74, 0.96, 0.08), false)
	for fl_x: float in [-18.0, 18.0]:
		k.call("bx", "bm.timber.smoke", Vector3(fl_x, 1.95, 83.2), Vector3(0.16, 2.70, 0.16), true)
		k.call("bx", "bm.wool.teal", Vector3(fl_x + 0.36, 2.80, 83.2), Vector3(0.70, 0.92, 0.08), false)
	# Strung pennant bunting linking Judges' Stand corners to start-gate & east rail poles!
	for gar_f: Array in [
		[Vector3(-9.4, 5.4, 76.6), Vector3(-18.0, 3.2, 83.2)],
		[Vector3( 9.4, 5.4, 76.6), Vector3( 18.0, 3.2, 83.2)],
	]:
		var ga: Vector3 = gar_f[0]; var gb: Vector3 = gar_f[1]
		var gmid := (ga + gb) * 0.5 - Vector3(0, 0.85, 0)
		var gpts := PackedVector3Array()
		for gi_f in 9:
			var t := float(gi_f) / 8.0; var u := 1.0 - t
			gpts.append(ga * (u * u) + gmid * (2.0 * u * t) + gb * (t * t))
		k.call("tube", "bm.hemp", gpts, 0.022, 6, true)
		for pi_f in 6:
			var t := (float(pi_f) + 0.5) / 6.0; var u := 1.0 - t
			var pt := ga * (u * u) + gmid * (2.0 * u * t) + gb * (t * t)
			k.call("bx", jp_cols[pi_f % 3], pt - Vector3(0, 0.28, 0), Vector3(0.42, 0.52, 0.05), false)

	# 4 Animated Sculpted Traveller Cobs racing across the near North & East curve in full Shot 17 view!
	var cob_starts: Array[float] = [-1.96, -1.42, -0.82, -0.18]
	var race_cobs: Array = []
	for ci in 4:
		var ang := cob_starts[ci]
		var cpos := oc + Vector3(cos(ang) * 26.5, 0.0, sin(ang) * 12.4)
		var tx := -sin(ang) * 26.5
		var tz :=  cos(ang) * 12.4
		var cob := Parts.make_sculpted_cob(z, cpos, atan2(tx, tz), lmask, ci % 2 == 0)
		cob["ang"] = ang
		cob["speed"] = 0.24 + float(ci) * 0.03
		race_cobs.append(cob)
	z.set_meta("fairfell_cobs", race_cobs)

	# ---- 5. HERO: Winterings Traveller Vardo Wagon Edge (X[-76..-36], Z[+68..+116])!
	# Organic trodden dirt wagon-rut lane, woven Traveller camp rugs, stepping stones, water trough & firewood stacks!
	k.call("bx", "bm.fell.dirt",  Vector3(-56.5, 0.612, 88.5), Vector3(18.0, 0.02, 5.2), false)
	k.call("bx", "bm.wool.teal",  Vector3(-47.5, 0.625, 88.2), Vector3(3.4, 0.02, 2.6), false)
	k.call("bx", "bm.wool.ochre", Vector3(-56.2, 0.625, 94.0), Vector3(3.2, 0.02, 2.2), false)
	for st_w: Vector3 in [Vector3(-45.5, 0.620, 84.5), Vector3(-50.2, 0.620, 87.2), Vector3(-53.5, 0.620, 89.8), Vector3(-58.8, 0.620, 86.2)]:
		k.call("cyl", "bm.slate", st_w, 0.58, 0.03, 8, false)
	# Oak cob water trough, stacked hay bales, split-wood pile & rim boulders breaking up the Winterings turf!
	k.call("bx",  "bm.oak",        Vector3(-44.6, 0.94, 83.2), Vector3(2.2, 0.68, 0.88), true)
	k.call("bx",  "bm.water",      Vector3(-44.6, 1.27, 83.2), Vector3(1.9, 0.08, 0.64), false)
	k.call("bx",  "bm.hemp",       Vector3(-49.2, 0.96, 80.2), Vector3(1.4, 0.72, 1.10), true)
	k.call("bx",  "bm.hemp",       Vector3(-50.6, 0.92, 81.2), Vector3(1.2, 0.64, 0.96), true)
	k.call("bx",  "bm.timber",     Vector3(-42.5, 0.86, 89.6), Vector3(1.5, 0.52, 0.85), true)
	k.call("boulder", "bm.boulder",Vector3(-40.5, 0.88, 86.5), 0.72, 0.56, 7, false)
	k.call("boulder", "bm.boulder",Vector3(-61.5, 0.88, 90.2), 0.64, 0.48, 9, false)
	Parts.winterings_vardo_wagon(k, Vector3(-63.0, 0.60, 82.0),  0.42, "bm.vardo.green")
	Parts.winterings_vardo_wagon(k, Vector3(-65.5, 0.60, 96.5),  0.14, "bm.vardo.red")
	Parts.winterings_vardo_wagon(k, Vector3(-56.0, 0.60, 108.0), -0.45, "bm.vardo.green")
	Parts.traveller_bender_tent(k, Vector3(-47.5, 0.60, 86.0), true)
	Parts.traveller_bender_tent(k, Vector3(-46.5, 0.60, 102.5), false)
	# Wooden Traveller wool-drying & blanket display frames!
	for df_z: float in [89.0, 98.8]:
		k.call("bx",  "bm.timber",     Vector3(-58.2, 1.48, df_z - 1.3), Vector3(0.14, 1.76, 0.14), true)
		k.call("bx",  "bm.timber",     Vector3(-58.2, 1.48, df_z + 1.3), Vector3(0.14, 1.76, 0.14), true)
		k.call("rod", "bm.oak",        Vector3(-58.2, 2.28, df_z - 1.4), Vector3(-58.2, 2.28, df_z + 1.4), 0.045, 0.045, 6, true)
		k.call("bx",  "bm.wool.red" if df_z < 94.0 else "bm.wool.teal",  Vector3(-58.2, 1.74, df_z - 0.55), Vector3(0.12, 1.04, 1.02), false)
		k.call("bx",  "bm.wool.ochre",                                   Vector3(-58.2, 1.74, df_z + 0.60), Vector3(0.12, 0.98, 0.96), false)
	# Winterings Trade Board, Woven Camp Rug, Wool Fleece Stacks & Cob Hitching Rail with Tether Ropes!
	k.call("bx", "bm.wool.red",   Vector3(-52.5, 0.635, 93.0), Vector3(5.6, 0.02, 4.2), false)
	k.call("bx", "bm.oak",        Vector3(-52.5, 1.08, 93.0), Vector3(3.4, 0.96, 1.25), true)
	k.call("bx", "bm.wool.red",   Vector3(-53.4, 1.72, 93.0), Vector3(0.88, 0.36, 0.72), false)
	k.call("bx", "bm.wool.ochre", Vector3(-52.2, 1.72, 93.0), Vector3(0.88, 0.36, 0.72), false)
	k.call("cyl", "bm.copper",    Vector3(-51.2, 1.72, 93.0), 0.22, 0.34, 10, false)
	k.call("bx", "bm.iron.dark",  Vector3(-52.5, 0.96, 94.6), Vector3(1.25, 0.72, 0.78), true)
	# Cob hitching rail with 2 organically sculpted Traveller cobs tied with sagging catenary braided hemp lead-ropes!
	k.call("bx",  "bm.oak",  Vector3(-44.6, 1.18, 77.6), Vector3(0.18, 1.16, 0.18), true)
	k.call("bx",  "bm.oak",  Vector3(-44.6, 1.18, 82.6), Vector3(0.18, 1.16, 0.18), true)
	k.call("rod", "bm.oak",  Vector3(-44.6, 1.62, 77.6), Vector3(-44.6, 1.62, 82.6), 0.055, 0.055, 6, true)
	Parts.make_sculpted_cob(z, Vector3(-46.8, 0.60, 79.3),  1.45, lmask, true)
	Parts.make_sculpted_cob(z, Vector3(-46.8, 0.60, 81.4),  1.62, lmask, false)
	for cz_t: float in [79.3, 81.4]:
		var t_rail := Vector3(-44.6, 1.62, cz_t)
		var t_halt := Vector3(-45.70, 2.04, cz_t + (0.08 if cz_t < 80.0 else -0.04))
		var tpts := PackedVector3Array()
		for ti_r in 7:
			var t := float(ti_r) / 6.0
			var sag := 0.28 * 4.0 * t * (1.0 - t)
			tpts.append(t_rail.lerp(t_halt, t) - Vector3(0.0, sag, 0.0))
		k.call("tube", "bm.hemp", tpts, 0.018, 6, true)
	# Rich 3,653 m Alpine Highland Juniper, Autumn Heather Scrub & Scree Flora breaking up Fairfell & Winterings meadows (Shots 11 & 17)!
	var flora_spots := [
		# Fairfell Cob-Oval Infield (visible prominently in Shot 17!)
		[Vector3(-12.5, 0.60,  94.5), 1.35,  1], [Vector3( -6.2, 0.60,  92.2), 1.15,  2],
		[Vector3( -3.4, 0.60,  99.4), 1.45,  3], [Vector3(  4.8, 0.60,  94.8), 1.25,  4],
		[Vector3( 11.4, 0.60,  96.2), 1.40,  5], [Vector3( 15.8, 0.60,  93.5), 1.10,  6],
		[Vector3(  8.6, 0.60, 100.8), 1.20,  7], [Vector3(-16.2, 0.60,  98.2), 1.30,  8],
		# Judges' Stand Flanks & Fairfell North Apron
		[Vector3(-17.8, 0.60,  73.5), 1.35,  9], [Vector3(-22.4, 0.60,  76.2), 1.15, 10],
		[Vector3( 17.5, 0.60,  72.8), 1.30, 11], [Vector3( 22.8, 0.60,  75.4), 1.25, 12],
		[Vector3( 28.5, 0.60,  73.8), 1.45, 13], [Vector3( 33.4, 0.60,  76.8), 1.20, 14],
		[Vector3( 31.8, 0.60, 104.5), 1.30, 15], [Vector3( 20.5, 0.60, 111.8), 1.40, 16],
		[Vector3( -8.5, 0.60, 112.4), 1.35, 17], [Vector3(-24.0, 0.60, 111.2), 1.25, 18],
		# Winterings Traveller Camp Meadow Edges (visible in Shot 11!)
		[Vector3(-41.2, 0.60,  82.5), 1.25, 19], [Vector3(-42.0, 0.60,  87.2), 1.35, 20],
		[Vector3(-54.8, 0.60,  81.6), 1.40, 21], [Vector3(-60.4, 0.60,  88.4), 1.30, 22],
		[Vector3(-68.5, 0.60,  89.2), 1.45, 23], [Vector3(-59.5, 0.60, 102.0), 1.35, 24],
		[Vector3(-43.8, 0.60,  96.8), 1.20, 25], [Vector3(-71.2, 0.60, 104.5), 1.50, 26],
	]
	for fl_s: Array in flora_spots:
		Parts.alpine_flora_tuft(k, fl_s[0] as Vector3, float(fl_s[1]), int(fl_s[2]))

	# ---- 6. HERO: Close-In Fairfell Livestock Pens (2 Canonical 2.4 m Dalab Pack-Lizards, 4 Unnamed Rim-Herd Beasts & Cobs!)
	# Snugged cleanly beside the East oval curve (X[+37.5..+55.5]) so BOTH Dalab pack-lizards & rim herds read clearly in Shot 17!
	for p_spec: Array in [
		[Vector3(46.5, 0.60, 79.0), 18.0, 10.0],   # North Pen: Dalab Pack-Lizard Caravan Rest Yard!
		[Vector3(46.5, 0.60, 93.0), 18.0, 11.5],   # Middle Pen: Rim Herd Fold (canonically unnamed: fodder & salt-licks!)
		[Vector3(46.5, 0.60, 107.5), 18.0, 10.0],  # South Pen: Traveller Cob Paddock
	]:
		var pc: Vector3 = p_spec[0]; var pw: float = p_spec[1]; var pd: float = p_spec[2]
		var hw := pw * 0.5; var hd := pd * 0.5
		k.call("bx", "bm.fell.dirt", pc + Vector3(-0.6, 0.015, 0.0), Vector3(pw - 1.4, 0.02, pd - 1.4), false)
		for seg: Array in [
			[pc + Vector3(-hw, 0, -hd), pc + Vector3( hw, 0, -hd)],
			[pc + Vector3( hw, 0, -hd), pc + Vector3( hw, 0,  hd)],
			[pc + Vector3( hw, 0,  hd), pc + Vector3(-hw, 0,  hd)],
		]:
			var a: Vector3 = seg[0]; var b: Vector3 = seg[1]
			k.call("bx", "bm.oak", a + Vector3(0, 0.65, 0), Vector3(0.20, 1.30, 0.20), true)
			k.call("bx", "bm.oak", b + Vector3(0, 0.65, 0), Vector3(0.20, 1.30, 0.20), true)
			k.call("rod", "bm.oak", a + Vector3(0, 1.05, 0), b + Vector3(0, 1.05, 0), 0.055, 0.055, 6, true)
			k.call("rod", "bm.oak", a + Vector3(0, 0.56, 0), b + Vector3(0, 0.56, 0), 0.050, 0.050, 6, true)
		Parts.shepherds_score_marks(k, pc + Vector3(-hw, 0.85, -hd), Vector3(-1, 0, 0), 2)
		k.call("bx", "bm.drystone", pc + Vector3(-5.2, 0.36, -2.6), Vector3(1.1, 0.72, 2.8), true)
		k.call("bx", "bm.water",    pc + Vector3(-5.2, 0.68, -2.6), Vector3(0.76, 0.12, 2.4), false)
	# North Pen: 2 Canonical 2.4 m Striped Dalab Pack-Lizards prominently framed in Shot 17!
	Parts.dalab_pack_lizard(k, Vector3(41.5, 0.60, 77.8), -0.85)
	Parts.dalab_pack_lizard(k, Vector3(46.8, 0.60, 80.6), -1.35)
	# Middle Pen (canonically unnamed rim herds): 4 sculpted shaggy highland fell-beasts + salt-lick + pitched turf byre!
	Parts.unnamed_rim_herd_beast(k, Vector3(41.4, 0.60, 90.2), -1.20, 1.05)
	Parts.unnamed_rim_herd_beast(k, Vector3(45.2, 0.60, 92.4), -0.65, 0.96)
	Parts.unnamed_rim_herd_beast(k, Vector3(42.2, 0.60, 95.4), -1.65, 1.02)
	Parts.unnamed_rim_herd_beast(k, Vector3(46.8, 0.60, 95.6), -2.10, 0.92)
	k.call("bx", "bm.salt",    Vector3(43.8, 0.92, 91.0), Vector3(0.72, 0.64, 0.64), true)
	k.call("bx", "bm.sawdust", Vector3(44.2, 0.92, 96.4), Vector3(2.4, 0.64, 1.3), true)
	# Pitched timber-and-turf herd shelter byre along the back of the middle pen (ZERO flat block roof!)
	for bpx: float in [50.4, 54.4]:
		for bpz: float in [89.4, 96.6]:
			k.call("bx", "bm.timber.smoke", Vector3(bpx, 1.95, bpz), Vector3(0.28, 2.70, 0.28), true)
	k.call("bx", "bm.drystone", Vector3(54.4, 1.90, 93.0), Vector3(0.56, 2.60, 7.6), true)
	k.call("quad", "bm.turf.moss",
		Vector3(49.8, 3.60, 88.8), Vector3(49.8, 3.60, 97.2),
		Vector3(55.2, 4.40, 97.2), Vector3(55.2, 4.40, 88.8), Vector3(-0.15, 0.99, 0.0))
	k.call("quad", "bm.timber.smoke",
		Vector3(49.8, 3.30, 88.8), Vector3(55.2, 4.10, 88.8),
		Vector3(55.2, 4.10, 97.2), Vector3(49.8, 3.30, 97.2), Vector3(0.15, -0.99, 0.0))
	# South Pen: 2 grazing Traveller cobs
	Parts.make_sculpted_cob(z, Vector3(43.5, 0.60, 106.5), -0.8, lmask, false)
	Parts.make_sculpted_cob(z, Vector3(49.2, 0.60, 109.2),  2.1, lmask, true)

	# ---- 7. 3 Active Lamps (Judges' Stand Canopy #26 [<=26/32 cap!], Judges' Brazier & Winterings Campfire!)
	z.call("lamp", Vector3(  0.0, 5.45, 73.6), Color(1.00, 0.78, 0.44), 8.2, 15.0, false)  # Judges' Stand Bigun Seat/Drum/Slate lamp (#26!)
	z.call("lamp", Vector3(  7.6, 4.40, 74.8), Color(1.00, 0.58, 0.18), 5.6, 18.0, false)  # Fair Judges' Stand brazier
	z.call("lamp", Vector3(-47.5, 2.40, 89.2), Color(1.00, 0.54, 0.16), 6.2, 19.0, true)   # Winterings Traveller campfire

	# ---- 8. Interactive [E] Gadgets (#18-#19 + #22 Fairfell Caravan & Rim Herd Pens) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["fairfell_judges_drum"]   = [Parts.hl_box(z, Vector3(-3.8, 3.3, 74.2), Vector3(1.8, 1.8, 1.8), lmask, m_hl)]
	hl["winterings_vardo_board"] = [Parts.hl_box(z, Vector3(-52.5, 1.4, 93.4), Vector3(3.6, 1.8, 2.4), lmask, m_hl)]
	hl["fairfell_caravan_pens"]  = [Parts.hl_box(z, Vector3(41.5, 1.4, 86.0), Vector3(5.6, 2.0, 14.0), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "fairfell_judges_drum",   Vector3(-2.6, 3.45, 74.2), "Strike Fair Judges' Drum and launch cob heat", func() -> void: host.call("action_launch_cob_heat"), "use")
	z.call("u", "winterings_vardo_board", Vector3(-50.5, 1.55, 93.5), "Trade Traveller tack, wool and fair curios", func() -> void: host.call("action_trade_winterings"), "store")
	z.call("u", "fairfell_caravan_pens",  Vector3(38.2, 1.45, 86.0), "Inspect Dalab pack-lizards and rim herd pens", func() -> void: host.call("action_inspect_fairfell_pens"), "look")
