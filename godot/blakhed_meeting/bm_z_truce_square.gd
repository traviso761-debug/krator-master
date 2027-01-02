extends RefCounted
## ZONE 1: bm_truce_square — MARKETPLACE TRUCE SANCTUARY & PEACE RING (0.0 m).
##   - 88 x 72 m flagged slate square (X[-44..+44], Z[-36..+36]), split cleanly across x=0 & z=0 for Sections 19 & 20!
##   - Inner Truce Sanctuary edged by a 0.62 m raised stone kerb, 4 cardinal 9.2 m dark-slate thresholds,
##     and EXACTLY 16 cable-bound 3.5 m Truce Monoliths (cardinals with braziers, bound-weapon rails & salt basins!)
##   - 7.4 m inlaid Peace Ring, Uncarved Cable-Bound Peace Stone (-1.8, 0, 0), Perpetual Hospitality Hearth (+3.4, 0, 0),
##     Timber-Framed Bronze Truce Bell (-4.4, 0, -4.6) [Cross-Zone Link #1!], and 8 richly stocked Autumn Fair Booths!
##   - 3 active lamps (Perpetual Hearth + North & South Cardinal Braziers).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")

## Canonical 16 Truce Monolith coordinates [pos, inward_facing_normal, is_cardinal, has_rail, has_basin]
const TRUCE_MONOLITHS: Array = [
	# North Edge (Monoliths #1-#4, flanking 9.2 m North Truce Threshold at x = ±5.4!)
	[Vector3(-24.0, 0.0, -29.5), Vector3(0, 0,  1), false, false, false],
	[Vector3( -5.4, 0.0, -29.5), Vector3(0, 0,  1), true,  true,  false],
	[Vector3(  5.4, 0.0, -29.5), Vector3(0, 0,  1), true,  false, true ],
	[Vector3( 24.0, 0.0, -29.5), Vector3(0, 0,  1), false, false, false],
	# East Edge (Monoliths #5-#8, flanking 9.2 m East Truce Threshold at z = ±5.4!)
	[Vector3( 37.5, 0.0, -18.5), Vector3(-1, 0, 0), false, false, false],
	[Vector3( 37.5, 0.0,  -5.4), Vector3(-1, 0, 0), true,  true,  false],
	[Vector3( 37.5, 0.0,   5.4), Vector3(-1, 0, 0), true,  false, true ],
	[Vector3( 37.5, 0.0,  18.5), Vector3(-1, 0, 0), false, false, false],
	# South Edge (Monoliths #9-#12, flanking 9.2 m South Truce Threshold at x = ±5.4!)
	[Vector3( 24.0, 0.0,  29.5), Vector3(0, 0, -1), false, false, false],
	[Vector3(  5.4, 0.0,  29.5), Vector3(0, 0, -1), true,  true,  false],
	[Vector3( -5.4, 0.0,  29.5), Vector3(0, 0, -1), true,  false, true ],
	[Vector3(-24.0, 0.0,  29.5), Vector3(0, 0, -1), false, false, false],
	# West Edge (Monoliths #13-#16, flanking 9.2 m West Truce Threshold at z = ±5.4!)
	[Vector3(-37.5, 0.0,  18.5), Vector3( 1, 0, 0), false, false, false],
	[Vector3(-37.5, 0.0,   5.4), Vector3( 1, 0, 0), true,  true,  false],
	[Vector3(-37.5, 0.0,  -5.4), Vector3( 1, 0, 0), true,  false, true ],
	[Vector3(-37.5, 0.0, -18.5), Vector3( 1, 0, 0), false, false, false],
]


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var mats: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))

	# ---- 1. Flagged Rim-Slate Square Floor (split cleanly across x=0 & z=0 for solid Sections 19 & 20!)
	for qx: Array in [[-44.0, -0.02], [0.02, 44.0]]:
		for qz: Array in [[-36.0, -0.02], [0.02, 36.0]]:
			var cx := (float(qx[0]) + float(qx[1])) * 0.5
			var sx := float(qx[1]) - float(qx[0])
			var cz := (float(qz[0]) + float(qz[1])) * 0.5
			var sz := float(qz[1]) - float(qz[0])
			k.call("bx", "bm.flag",  Vector3(cx, -0.25, cz), Vector3(sx, 0.50, sz), true)
			k.call("bx", "bm.poche", Vector3(cx, -2.65, cz), Vector3(sx + 0.04, 4.24, sz - 0.02), false)
	# Bridge narrow 4 cm visual seam strips just below floor level so walker never snags on cut seam
	k.call("bx", "bm.flag", Vector3(0.0, -0.25,  0.0), Vector3(0.12, 0.50, 71.90), true)
	k.call("bx", "bm.flag", Vector3(0.0, -0.25,  0.0), Vector3(87.90, 0.50, 0.12), true)

	# Four 9.2 m dark-slate cardinal Truce Threshold runners bordered cleanly by dressed stone road edgings (0 sharp texture seams!)
	k.call("bx", "bm.slate.d", Vector3( 0.0, 0.018, -23.0), Vector3( 9.2, 0.020, 25.6), false)
	k.call("bx", "bm.slate.d", Vector3( 0.0, 0.018,  23.0), Vector3( 9.2, 0.020, 25.6), false)
	k.call("bx", "bm.slate.d", Vector3(-26.0, 0.018,  0.0), Vector3(35.6, 0.020,  9.2), false)
	k.call("bx", "bm.slate.d", Vector3( 26.0, 0.018,  0.0), Vector3(35.6, 0.020,  9.2), false)
	for es: float in [-4.78, 4.78]:
		k.call("bx", "bm.kerb", Vector3(es, 0.032, -22.2), Vector3(0.32, 0.056, 26.2), false)
		k.call("bx", "bm.kerb", Vector3(es, 0.032,  22.2), Vector3(0.32, 0.056, 26.2), false)
		k.call("bx", "bm.kerb", Vector3(-25.4, 0.032, es), Vector3(35.2, 0.056, 0.32), false)
		k.call("bx", "bm.kerb", Vector3( 25.4, 0.032, es), Vector3(35.2, 0.056, 0.32), false)

	# Inner Truce Sanctuary 0.62 m raised stone kerb bounding X[-37.5..+37.5], Z[-29.5..+29.5] (leaving 9.2 m cardinal gates!)
	for ks: Array in [
		[Vector3(-21.6, 0.31, -29.5), Vector3(31.2, 0.62, 0.64)],
		[Vector3( 21.6, 0.31, -29.5), Vector3(31.2, 0.62, 0.64)],
		[Vector3(-21.6, 0.31,  29.5), Vector3(31.2, 0.62, 0.64)],
		[Vector3( 21.6, 0.31,  29.5), Vector3(31.2, 0.62, 0.64)],
		[Vector3(-37.5, 0.31, -17.6), Vector3(0.64, 0.62, 23.2)],
		[Vector3(-37.5, 0.31,  17.6), Vector3(0.64, 0.62, 23.2)],
		[Vector3( 37.5, 0.31, -17.6), Vector3(0.64, 0.62, 23.2)],
		[Vector3( 37.5, 0.31,  17.6), Vector3(0.64, 0.62, 23.2)],
	]:
		k.call("bx", "bm.kerb", ks[0] as Vector3, ks[1] as Vector3, true)

	# ---- 2. Outer Perimeter Drystone Boundary Walls Sealing All Non-Doorway Corners (0 WalkAudit Leaks!)
	# West edge X=-44 (leaving Z[-16..+16] for Double Hall!)
	k.call("wall", "bm.drystone", Vector3(-44.0, 0.0, -36.0), Vector3(-44.0, 0.0, -16.0), 2.8, 0.72)
	k.call("wall", "bm.drystone", Vector3(-44.0, 0.0,  16.0), Vector3(-44.0, 0.0,  36.0), 2.8, 0.72)
	# East edge X=+44 (leaving Z[-28..-12] for Smithy & Z[-12..+18] for Market Hall!)
	k.call("wall", "bm.drystone", Vector3( 44.0, 0.0, -36.0), Vector3( 44.0, 0.0, -28.0), 2.8, 0.72)
	k.call("wall", "bm.drystone", Vector3( 44.0, 0.0,  18.0), Vector3( 44.0, 0.0,  36.0), 2.8, 0.72)
	# North edge Z=-36 (leaving X[-14..+28] for Head's House & Granary!)
	k.call("wall", "bm.drystone", Vector3(-44.0, 0.0, -36.0), Vector3(-14.0, 0.0, -36.0), 3.2, 0.72)
	k.call("wall", "bm.drystone", Vector3( 28.0, 0.0, -36.0), Vector3( 44.0, 0.0, -36.0), 2.8, 0.72)
	# South edge Z=+36 (leaving X[-44..-18] for Halting, X[-18..+18] for Ice-House, X[+18..+32] for Cairn Approach!)
	k.call("wall", "bm.drystone", Vector3( 32.0, 0.0,  36.0), Vector3( 44.0, 0.0,  36.0), 2.8, 0.72)
	k.call("bx", "bm.slate.d", Vector3(32.0, 1.41, 36.0), Vector3(0.92, 2.84, 0.92), true)
	k.call("bx", "bm.slate.d", Vector3(44.0, 1.41, 36.0), Vector3(0.92, 2.84, 0.92), true)
	# Solid battered drystone plinths hugging the Truce Square boundary walls (zero flat cinderblock walls!)
	k.call("battered_plinth", "bm.slate.d", Vector3(-43.64, 0.0, -35.6), Vector3(-43.64, 0.0, -16.2), Vector3(1, 0, 0), 1.25, 0.44, 0.06)
	k.call("battered_plinth", "bm.slate.d", Vector3(-43.64, 0.0,  16.2), Vector3(-43.64, 0.0,  35.6), Vector3(1, 0, 0), 1.25, 0.44, 0.06)
	k.call("battered_plinth", "bm.slate.d", Vector3( 43.64, 0.0,  18.2), Vector3( 43.64, 0.0,  35.6), Vector3(-1, 0, 0), 1.25, 0.44, 0.06)
	k.call("battered_plinth", "bm.slate.d", Vector3(-43.60, 0.0, -35.64), Vector3(-14.20, 0.0, -35.64), Vector3(0, 0, 1), 1.30, 0.46, 0.06)
	k.call("battered_plinth", "bm.slate.d", Vector3( 28.20, 0.0, -35.64), Vector3( 43.60, 0.0, -35.64), Vector3(0, 0, 1), 1.25, 0.44, 0.06)
	# Decorative turf-capped NW Market Store gable massing behind the north-west wall (frames Square skyline!)
	k.call("bx", "bm.drystone", Vector3(-28.0, 2.4, -41.5), Vector3(24.0, 4.8, 10.2), false)
	k.call("gable_turf_roof", "bm.turf.moss", "bm.timber.smoke", "bm.drystone", -40.0, -16.0, -46.5, -36.5, 4.7, 6.8, false, 0.85, true, 3, 0.0, 1)

	# ---- 3. EXACTLY 16 Cable-Bound 3.5 m Truce Monoliths Ringing the Sanctuary!
	for mi in TRUCE_MONOLITHS.size():
		var ms: Array = TRUCE_MONOLITHS[mi]
		Parts.truce_monolith(k, ms[0] as Vector3, ms[1] as Vector3, bool(ms[2]), bool(ms[3]), bool(ms[4]), mi)

	# ---- 4. Central 7.4 m Peace Ring, Peace Stone (-1.8, 0), Perpetual Hearth (+3.4, 0) & Bronze Truce Bell!
	k.call("cyl", "bm.slate.pale", Vector3(0.0, 0.022, 0.0), 7.60, 0.024, 32, false)
	k.call("cyl", "bm.slate.d",    Vector3(0.0, 0.038, 0.0), 7.10, 0.024, 32, false)
	k.call("cyl", "bm.lime.white", Vector3(0.0, 0.054, 0.0), 6.45, 0.024, 32, false)
	k.call("cyl", "bm.flag",       Vector3(0.0, 0.070, 0.0), 6.12, 0.024, 32, false)
	Parts.peace_stone(k, Vector3(-1.8, 0.0, 0.0))
	Parts.perpetual_hearth(k, Vector3(3.4, 0.0, 0.0))
	var bell_rig := Parts.bronze_truce_bell(k, z, Vector3(-4.4, 0.0, -4.8), lmask)
	z.set_meta("truce_bell_rig", bell_rig)
	for bx_s: float in [-4.5, 4.5]:
		k.call("bx", "bm.oak", Vector3(bx_s, 0.46, 5.4), Vector3(2.8, 0.14, 0.56), true)
		k.call("bx", "bm.drystone", Vector3(bx_s - 1.0, 0.22, 5.4), Vector3(0.28, 0.44, 0.48), true)
		k.call("bx", "bm.drystone", Vector3(bx_s + 1.0, 0.22, 5.4), Vector3(0.28, 0.44, 0.48), true)

	# ---- 5. Twelve Richly Stocked Autumn Fair Booths Filling All 4 Plaza Quadrants + Lanternlobelia Posts & Festive Garlands!
	var booths := [
		[Vector3(-21.0, 0.0, -16.5), Vector3(0, 0,  1), "eggs",   "bm.wool.ochre"],
		[Vector3(-21.0, 0.0,  16.5), Vector3(0, 0, -1), "copper", "bm.wool.red"  ],
		[Vector3(-30.5, 0.0, -11.5), Vector3(1, 0,  0), "rope",   "bm.wool.teal" ],
		[Vector3(-30.5, 0.0,  11.5), Vector3(1, 0,  0), "wool",   "bm.wool.ochre"],
		[Vector3( 21.0, 0.0, -16.5), Vector3(0, 0,  1), "salt",   "bm.wool.teal" ],
		[Vector3( 21.0, 0.0,  16.5), Vector3(0, 0, -1), "cheese", "bm.wool.ochre"],
		[Vector3( 30.5, 0.0, -11.5), Vector3(-1, 0, 0), "grain",  "bm.wool.red"  ],
		[Vector3( 30.5, 0.0,  11.5), Vector3(-1, 0, 0), "curio",  "bm.wool.teal" ],
		# 8 Inner-Quadrant Autumn Fair Stalls filling all 4 plaza aprons cleanly (keeping 9.2 m cardinal lanes wide open!)
		[Vector3(-18.2, 0.0,  -9.6), Vector3(1, 0,  0), "copper", "bm.wool.red"  ],
		[Vector3( 18.2, 0.0,  -9.6), Vector3(-1, 0, 0), "eggs",   "bm.wool.ochre"],
		[Vector3( 18.2, 0.0,   9.6), Vector3(-1, 0, 0), "wool",   "bm.wool.teal" ],
		[Vector3(-18.2, 0.0,   9.6), Vector3(1, 0,  0), "salt",   "bm.wool.ochre"],
		[Vector3(-13.8, 0.0,  23.2), Vector3(0, 0, -1), "cheese", "bm.wool.ochre"],
		[Vector3( 13.8, 0.0,  23.2), Vector3(0, 0, -1), "copper", "bm.wool.red"  ],
		[Vector3(-13.8, 0.0, -23.2), Vector3(0, 0,  1), "wool",   "bm.wool.teal" ],
		[Vector3( 13.8, 0.0, -23.2), Vector3(0, 0,  1), "grain",  "bm.wool.red"  ],
	]
	for bt: Array in booths:
		Parts.fair_booth(k, bt[0] as Vector3, bt[1] as Vector3, str(bt[2]), str(bt[3]))

	# Lanternlobelia chill-lamp posts along the cardinal lanes + tall wind-angled festive clan banners!
	for lp: Array in [
		[Vector3(-11.5, 0.0, -18.0), Vector3( 1, 0, 0), "bm.wool.red"],
		[Vector3( 11.5, 0.0, -18.0), Vector3(-1, 0, 0), "bm.wool.ochre"],
		[Vector3(-11.5, 0.0,  18.0), Vector3( 1, 0, 0), "bm.wool.teal"],
		[Vector3( 11.5, 0.0,  18.0), Vector3(-1, 0, 0), "bm.wool.red"],
	]:
		var lpos: Vector3 = lp[0]
		Parts.lanternlobelia_post(k, lpos, lp[1] as Vector3)
		k.call("bx", str(lp[2]), lpos + Vector3(0, 2.55, 0) + (lp[1] as Vector3) * 0.44, Vector3(0.58, 0.96, 0.05), false)

	# Wind-swept tapered triangular woven cloth pennant garlands billowing coherently in the highland breeze (ZERO stiff wooden tiles!)
	var garlands := [
		[Vector3(-11.5, 3.65, -18.0), Vector3( 11.5, 3.65, -18.0), 13],
		[Vector3(-11.5, 3.65,  18.0), Vector3( 11.5, 3.65,  18.0), 13],
		[Vector3(-11.5, 3.65, -18.0), Vector3(-21.0, 2.95, -16.5),  6],
		[Vector3( 11.5, 3.65, -18.0), Vector3( 21.0, 2.95, -16.5),  6],
		[Vector3(-11.5, 3.65,  18.0), Vector3(-21.0, 2.95,  16.5),  6],
		[Vector3( 11.5, 3.65,  18.0), Vector3( 21.0, 2.95,  16.5),  6],
		[Vector3(-11.5, 3.65, -18.0), Vector3(-11.5, 3.65,  18.0), 13],
		[Vector3( 11.5, 3.65, -18.0), Vector3( 11.5, 3.65,  18.0), 13],
	]
	var pcols := ["bm.wool.red", "bm.wool.ochre", "bm.wool.teal"]
	var breeze := Vector3(0.24, 0.0, 0.16)
	for gd: Array in garlands:
		var pa: Vector3 = gd[0]; var pb: Vector3 = gd[1]; var np: int = int(gd[2])
		var mid := (pa + pb) * 0.5 - Vector3(0, 0.62, 0)
		var gpts := PackedVector3Array()
		for gi_g in 9:
			var tg := float(gi_g) / 8.0; var ug := 1.0 - tg
			gpts.append(pa * (ug * ug) + mid * (2.0 * ug * tg) + pb * (tg * tg))
		k.call("tube", "bm.hemp", gpts, 0.020, 5, true)
		var pdir := (pb - pa).normalized()
		var pnorm := Vector3(-pdir.z, 0.0, pdir.x).normalized()
		for pi in np:
			var t := float(pi + 1) / float(np + 1)
			var u := 1.0 - t
			var pt := pa * (u * u) + mid * (2.0 * u * t) + pb * (t * t)
			var v0 := pt - pdir * 0.22
			var v1 := pt + pdir * 0.22
			var flutter := breeze * (0.85 + 0.35 * sin(float(pi) * 1.7))
			var v_tip := pt + Vector3(0, -0.58, 0) + flutter
			var fmat: String = pcols[pi % 3]
			var pn_off := pnorm * 0.008
			k.call("face", fmat, PackedVector3Array([v0 - pn_off, v1 - pn_off, v_tip - pn_off]), -pnorm)
			k.call("face", fmat, PackedVector3Array([v1 + pn_off, v0 + pn_off, v_tip + pn_off]),  pnorm)

	# Bustling Autumn Fair Day 262 market clutter across ALL 4 plaza quadrants + hitched pack-cob near North threshold!
	k.call("bx", "bm.drystone", Vector3(-13.8, 0.36, 13.5), Vector3(2.4, 0.72, 1.1), true)
	k.call("bx", "bm.water",    Vector3(-13.8, 0.68, 13.5), Vector3(2.0, 0.14, 0.74), false)
	# Hitched Traveller bay pack-cob & saddle-pannier rack beside the NW entrance bollard (gives Shot 01 immediate frontier life!)
	Parts.make_sculpted_cob(z, Vector3(-8.8, 0.0, -24.4), 0.78, lmask, false)
	k.call("rod", "bm.hemp", Vector3(-9.6, 0.72, -27.8), Vector3(-8.2, 1.38, -23.7), 0.018, 0.018, 5, true)
	# Fairground oak resting benches & draped woven blanket display frames across all 4 quadrants!
	for qb: Array in [
		[Vector3(-11.4, 0.0,  -8.4), false], [Vector3( 11.4, 0.0,  -8.4), false],
		[Vector3(-11.4, 0.0,   8.4), false], [Vector3( 11.4, 0.0,   8.4), false],
		[Vector3(-24.2, 0.0,  -5.6), true],  [Vector3( 24.2, 0.0,   5.6), true],
		[Vector3( -6.8, 0.0, -13.6), true],  [Vector3(  6.8, 0.0, -13.6), true],
		[Vector3( -6.8, 0.0,  14.2), true],  [Vector3(  6.8, 0.0,  14.2), true],
	]:
		var bp_q: Vector3 = qb[0]; var rot_q := bool(qb[1])
		var bsz := Vector3(0.56, 0.14, 2.8) if rot_q else Vector3(2.8, 0.14, 0.56)
		k.call("bx", "bm.oak", bp_q + Vector3(0, 0.46, 0), bsz, true)
		var loff := Vector3(0, 0, 1.0) if rot_q else Vector3(1.0, 0, 0)
		k.call("bx", "bm.drystone", bp_q - loff + Vector3(0, 0.22, 0), Vector3(0.32, 0.44, 0.44), true)
		k.call("bx", "bm.drystone", bp_q + loff + Vector3(0, 0.22, 0), Vector3(0.32, 0.44, 0.44), true)
	# Quadrant woven Traveller blanket racks & iron peat-warmer braziers breaking up the open cobbles cleanly!
	for qr: Array in [
		[Vector3(-23.8, 0.0,  6.2), "bm.wool.red",   "bm.wool.ochre"],
		[Vector3( 24.2, 0.0, -6.2), "bm.wool.teal",  "bm.wool.ochre"],
		[Vector3( 13.8, 0.0, 16.5), "bm.wool.red",   "bm.wool.teal" ],
		[Vector3( -8.6, 0.0,  8.6), "bm.wool.ochre", "bm.wool.red"  ],
		[Vector3(  8.6, 0.0, -8.6), "bm.wool.teal",  "bm.wool.ochre"],
	]:
		var rp_q: Vector3 = qr[0]
		k.call("bx",  "bm.timber", rp_q + Vector3(-1.1, 1.05, 0), Vector3(0.14, 2.10, 0.14), true)
		k.call("bx",  "bm.timber", rp_q + Vector3( 1.1, 1.05, 0), Vector3(0.14, 2.10, 0.14), true)
		k.call("rod", "bm.oak",    rp_q + Vector3(-1.2, 1.98, 0), rp_q + Vector3(1.2, 1.98, 0), 0.045, 0.045, 6, true)
		k.call("bx",  str(qr[1]),  rp_q + Vector3(-0.48, 1.44, 0), Vector3(0.90, 1.02, 0.10), false)
		k.call("bx",  str(qr[2]),  rp_q + Vector3( 0.50, 1.44, 0), Vector3(0.88, 0.98, 0.10), false)
	for br_q: Vector3 in [
		Vector3(-12.2, 0.0, -14.8), Vector3(12.2, 0.0, -14.8), Vector3(-10.8, 0.0, 12.2), Vector3(12.2, 0.0, 14.2),
		Vector3(-6.2, 0.0, -19.2),  Vector3( 6.2, 0.0, -19.2), Vector3(-22.0, 0.0, -2.0), Vector3(22.0, 0.0, 2.0),
	]:
		k.call("cyl", "bm.iron.dark",  br_q + Vector3(0, 0.48, 0), 0.36, 0.96, 10, true)
		k.call("cyl", "bm.peat.coal",  br_q + Vector3(0, 0.98, 0), 0.32, 0.12, 10, false)
		k.call("bx",  "bm.peat.brick", br_q + Vector3(0.68, 0.24, 0.12), Vector3(0.56, 0.48, 0.46), true)
	for bi_w: Array in [
		[Vector3(-14.6, 0.0, -12.2), "bm.wool.red"],
		[Vector3( 14.6, 0.0,  12.4), "bm.wool.ochre"],
		[Vector3(-14.8, 0.0,   7.8), "bm.wool.teal"],
		[Vector3( 14.8, 0.0,  -6.5), "bm.wool.red"],
		[Vector3(-25.8, 0.0,  16.2), "bm.wool.ochre"],
		[Vector3( 25.8, 0.0, -16.2), "bm.wool.teal"],
		[Vector3( -7.8, 0.0, -10.4), "bm.wool.ochre"],
		[Vector3(  7.8, 0.0,  10.4), "bm.wool.red"],
		[Vector3(-19.5, 0.0,  19.8), "bm.wool.teal"],
		[Vector3( 19.5, 0.0, -19.8), "bm.wool.ochre"],
	]:
		var bp: Vector3 = bi_w[0]
		k.call("cyl", "bm.oak",  bp + Vector3(0, 0.46, 0), 0.38, 0.92, 10, true)
		k.call("cyl", "bm.iron.dark", bp + Vector3(0, 0.68, 0), 0.395, 0.06, 10, false)
		k.call("cyl", "bm.oak",  bp + Vector3(0.84, 0.46, 0.25), 0.36, 0.92, 10, true)
		k.call("bx",  str(bi_w[1]), bp + Vector3(0.42, 0.96, 0.12), Vector3(0.94, 0.28, 0.76), false)
		k.call("cyl", "bm.sack", bp + Vector3(-0.66, 0.34, 0.42), 0.30, 0.66, 10, true)
	# Stacked grain sacks, copper kettles, wool rolls & salt trestles flanking the North & South entrance lanes (frames Shots 01, 02 & 18!)
	for ns_side: float in [-1.0, 1.0]:
		var sp_n := Vector3(ns_side * 7.6, 0.0, -22.2)
		k.call("bx",  "bm.timber", sp_n + Vector3(0, 0.38, 0), Vector3(1.5, 0.76, 1.1), true)
		k.call("cyl", "bm.sack",   sp_n + Vector3(-0.35, 1.02, 0.0), 0.30, 0.56, 10, false)
		k.call("cyl", "bm.sack",   sp_n + Vector3( 0.35, 1.02, 0.0), 0.30, 0.56, 10, false)
		k.call("cyl", "bm.copper", sp_n + Vector3(0.0, 0.26, 0.95), 0.24, 0.42, 10, false)
		var sp_m := Vector3(ns_side * 10.2, 0.0, -14.2)
		k.call("bx",  "bm.oak",    sp_m + Vector3(0, 0.46, 0), Vector3(2.4, 0.92, 1.05), true)
		k.call("bx",  "bm.wool.ochre" if ns_side < 0 else "bm.wool.teal", sp_m + Vector3(0, 0.95, 0), Vector3(1.9, 0.04, 1.10), false)
		k.call("cyl", "bm.cheese" if ns_side < 0 else "bm.copper", sp_m + Vector3(-0.45, 1.14, 0), 0.24, 0.34, 10, false)
		k.call("bx",  "bm.salt",   sp_m + Vector3( 0.48, 1.12, 0), Vector3(0.56, 0.30, 0.48), false)
		# Additional South-apron trade trestle breaking up the SW/SE plaza slabs in Shot 02 & 18!
		var sp_s := Vector3(ns_side * 9.8, 0.0, 17.6)
		k.call("bx",  "bm.oak",    sp_s + Vector3(0, 0.46, 0), Vector3(2.6, 0.92, 1.05), true)
		k.call("bx",  "bm.wool.red" if ns_side < 0 else "bm.wool.ochre", sp_s + Vector3(0, 0.95, 0), Vector3(2.1, 0.04, 1.10), false)
		k.call("cyl", "bm.hemp",   sp_s + Vector3(-0.52, 1.12, 0), 0.28, 0.32, 12, false)
		k.call("cyl", "bm.copper", sp_s + Vector3( 0.46, 1.12, 0), 0.22, 0.32, 10, false)
	for ci in 3:
		k.call("bx", "bm.oak",  Vector3(14.5 + float(ci) * 0.92, 0.42, -11.5), Vector3(0.84, 0.84, 0.84), true)
		k.call("bx", "bm.salt", Vector3(14.5 + float(ci) * 0.92, 0.98, -11.5), Vector3(0.56, 0.30, 0.50), false)
	# Merchant two-wheel fair handcarts, iron-ringed stone hitching bollards & crisp frosted kerb snowdrifts (3,653 m Dsb +3 C!)
	for hc: Array in [
		[Vector3(-8.2, 0.0, -17.2), "bm.salt"],
		[Vector3( 8.6, 0.0, -17.6), "bm.cheese"],
		[Vector3(-9.6, 0.0,  22.8), "bm.wool.red"],
		[Vector3( 9.6, 0.0,  22.8), "bm.sack"],
		[Vector3(-25.6, 0.0,  -2.2), "bm.copper"],
		[Vector3( 25.6, 0.0,   2.2), "bm.salt"],
	]:
		var hp: Vector3 = hc[0]
		k.call("bx",  "bm.timber.smoke", hp + Vector3(0, 0.56, 0), Vector3(2.10, 0.14, 1.32), true)
		k.call("bx",  "bm.oak",          hp + Vector3(0, 0.84, -0.60), Vector3(2.10, 0.48, 0.10), false)
		k.call("bx",  "bm.oak",          hp + Vector3(0, 0.84,  0.60), Vector3(2.10, 0.48, 0.10), false)
		k.call("bx",  "bm.oak",          hp + Vector3(-1.00, 0.84, 0), Vector3(0.10, 0.48, 1.24), false)
		k.call("rod", "bm.oak",          hp + Vector3(1.05, 0.56, -0.46), hp + Vector3(2.25, 0.50, -0.46), 0.04, 0.035, 6, true)
		k.call("rod", "bm.oak",          hp + Vector3(1.05, 0.56,  0.46), hp + Vector3(2.25, 0.50,  0.46), 0.04, 0.035, 6, true)
		k.call("cyl", "bm.iron.dark",    hp + Vector3(-0.15, 0.48, -0.74), 0.48, 0.10, 12, false)
		k.call("cyl", "bm.iron.dark",    hp + Vector3(-0.15, 0.48,  0.74), 0.48, 0.10, 12, false)
		k.call("bx",  str(hc[1]),        hp + Vector3(-0.35, 0.86, 0.0), Vector3(0.86, 0.48, 0.82), false)
		k.call("cyl", "bm.oak",          hp + Vector3( 0.55, 0.92, 0.0), 0.30, 0.56, 10, false)
	for bol_p: Vector3 in [
		Vector3(-9.6, 0, -27.8), Vector3(9.6, 0, -27.8), Vector3(-15.5, 0, -8.8), Vector3(15.5, 0, -8.8),
		Vector3(-15.5, 0,  8.8), Vector3(15.5, 0,  8.8), Vector3(-9.6, 0, 27.8), Vector3(9.6, 0, 27.8),
	]:
		k.call("cyl", "bm.kerb",      bol_p + Vector3(0, 0.44, 0), 0.24, 0.88, 10, true)
		k.call("cyl", "bm.iron.dark", bol_p + Vector3(0, 0.72, 0), 0.26, 0.08, 10, false)
	for sn_p: Array in [
		[Vector3(-34.6, 0.0, -26.8), 2.4, 0.32], [Vector3( 34.6, 0.0, -26.8), 2.2, 0.30],
		[Vector3(-34.6, 0.0,  26.8), 2.3, 0.30], [Vector3( 34.6, 0.0,  26.8), 2.1, 0.28],
		[Vector3(-18.2, 0.0, -28.4), 1.9, 0.26], [Vector3( 18.2, 0.0, -28.4), 1.8, 0.26],
	]:
		k.call("boulder", "bm.snow.drift", (sn_p[0] as Vector3) + Vector3(0, float(sn_p[2]) * 0.32, 0), float(sn_p[1]), float(sn_p[2]), int(absf((sn_p[0] as Vector3).x)), false)

	# Distant Sculpted 360-Deg West Rift Rim Highland Horizon & Outer Town Roofs (toggled hidden during section cuts!)
	var horizon := Parts.build_rim_horizon(z, mats, lmask)
	z.set_meta("exterior_scenery", horizon)
	# Crisp Solid Matte-Black Architectural Section Cut-Plane Poché Overlays (hidden normally, toggled ON in _set_cut!)
	var poche := Parts.build_section_poche(z, lmask)
	z.set_meta("section_poche", poche)

	# ---- 6. 3 Active Zone Lamps (within <= 26/32 cap!)
	z.call("lamp", Vector3( 3.4, 2.25,   0.0), Color(1.00, 0.56, 0.18), 6.2, 18.0, true)   # Perpetual Hearth firelight
	z.call("lamp", Vector3( 0.0, 4.45, -28.0), Color(1.00, 0.62, 0.22), 3.8, 16.0, false)  # North Cardinal Monolith braziers
	z.call("lamp", Vector3( 0.0, 4.45,  28.0), Color(1.00, 0.62, 0.22), 3.8, 16.0, false)  # South Cardinal Monolith braziers

	# ---- 7. Interactive [E] Gadgets (#1-#5) + Highlight Nodes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["truce_weapon_rail"] = [Parts.hl_box(z, Vector3(-6.7, 1.0, -29.2), Vector3(1.6, 1.8, 0.8), lmask, m_hl)]
	hl["truce_salt_basin"]  = [Parts.hl_box(z, Vector3( 6.6, 0.7, -29.2), Vector3(1.2, 1.2, 1.2), lmask, m_hl)]
	hl["peace_stone"]       = [Parts.hl_box(z, Vector3(-1.8, 1.2,   0.0), Vector3(1.6, 2.4, 1.3), lmask, m_hl)]
	hl["perpetual_hearth"]  = [Parts.hl_box(z, Vector3( 3.4, 1.2,   0.0), Vector3(2.4, 2.4, 2.4), lmask, m_hl)]
	hl["truce_bell"]        = [Parts.hl_box(z, Vector3(-4.4, 2.2,  -4.8), Vector3(2.92, 4.2, 2.16), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "truce_weapon_rail", Vector3(-6.7, 1.15, -28.6), "Bind weapon with hemp peace cord", func() -> void: host.call("action_bind_weapon"), "use")
	z.call("u", "truce_salt_basin",  Vector3( 6.6, 1.05, -28.6), "Drink hospitality water and salt", func() -> void: host.call("action_drink_water_salt"), "use")
	z.call("u", "peace_stone",       Vector3(-1.8, 1.35,  1.25), "Lay palm on Peace Stone and swear truce", func() -> void: host.call("action_swear_peace_stone"), "use")
	z.call("u", "perpetual_hearth",  Vector3( 3.4, 1.25,  1.65), "Ladle hot Perpetual Hearth broth", func() -> void: host.call("action_ladle_broth"), "use")
	z.call("u", "truce_bell",        Vector3(-4.4, 1.45, -3.45), "Toll the Bronze Truce Bell", func() -> void: host.call("action_toll_truce_bell"), "use")
	z.call("u", "market_salt_crate", Vector3(15.4, 0.90, -10.5), "Open Market Salt and Cheese Crate", func() -> void: host.call("action_open_market_crate"), "store")
