extends RefCounted
## ZONE 2: bm_double_hall — THE DOUBLE MEETING HALL (0.0 / +4.2 m).
##   - Battered dark-slate & drystone civic parliament (X[-74..-44], Z[-16..+16], ceiling 7.4 m!)
##   - Twin riveted mine-rail plate doors (2.4 x 2.8 m) through compressed 3.7 m Vestibule -> 2.0x release!
##   - Central 4-Hearth Peat Trench with overhead riveted steel smoke-hoods & blazing orange firelight!
##   - North Dais: Bigun's Horned Seat, Chained Iron-Bound Rulebook, Live Count Board & War-Drum!
##   - West Wall (x=-73.5): 72-Peg Fowlers' Rope Wall with chalk-circled Empty Peg #19 & pictogram header!
##   - East Wall (x=-50.5): 48-Slat Ice-Cutters' Tally Board with red-chalk Dalab 12% mark & pictogram header!
##   - Upper +4.2 m Cable-Tension & War-Drum Gallery overlooking the floor + boulder-weighted turf gable roof
##     lashed with braided Ancient steel gale-cables anchored to deadmen boulders along X=-76.5!
##   - 5 active lamps (4 fiery orange peat hearths + 1 warm timber truss bounce).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Solid Flagstone Floors (y=0.0, split across z=0.0 for Shot 19 E-W Section Cut!) & Bedrock Poché
	for qz: Array in [[-16.0, -0.02], [0.02, 16.0]]:
		var cz := (float(qz[0]) + float(qz[1])) * 0.5
		var sz := float(qz[1]) - float(qz[0])
		k.call("bx", "bm.slate", Vector3(-59.0, -0.25, cz), Vector3(30.0, 0.50, sz), true)
		k.call("bx", "bm.poche", Vector3(-59.0, -2.65, cz), Vector3(29.8, 4.24, sz - 0.08), false)
	k.call("bx", "bm.slate", Vector3(-59.0, -0.25, 0.0), Vector3(29.9, 0.50, 0.12), true)
	# Exterior deadman gravel apron west of the Double Hall (X[-78..-74])
	k.call("bx", "bm.fell.dirt", Vector3(-76.0, -0.26, 0.0), Vector3(4.0, 0.48, 36.0), false)

	# ---- 2. Outer Battered Drystone Walls + Salvaged Riveted Rail-Plate Lintels!
	# East Exterior Facade (x = -44.0, Z[-16..+16], h = 7.4 m) with twin-width 4.8 m plate-lintel portal centered at Z=0!
	k.call("wall", "bm.drystone", Vector3(-44.0, 0.0, -16.0), Vector3(-44.0, 0.0, 16.0), 7.4, 0.74, [
		{"u": 16.0, "w": 4.8, "y": -0.02, "h": 2.84, "orders": 1, "head": "flat"},
	])
	# Massive projecting stepped-corbeled riveted mine-rail portal over East doorway + deep chamfered slate jambs & slate drip-hood (Shot 03!)
	k.call("bx", "bm.rail.steel", Vector3(-43.76, 3.10, 0.0), Vector3(1.24, 0.44, 6.80), false)
	k.call("bx", "bm.iron.dark",  Vector3(-43.72, 3.44, 0.0), Vector3(1.32, 0.24, 7.16), false)
	k.call("bx", "bm.kerb",       Vector3(-43.58, 3.66, 0.0), Vector3(1.48, 0.18, 7.48), false)
	k.call("bx", "bm.bronze",     Vector3(-43.12, 3.10, 0.0), Vector3(0.08, 0.10, 6.40), false)
	for rv_z: float in [-2.8, -1.4, 0.0, 1.4, 2.8]:
		k.call("cyl", "bm.bolt", Vector3(-43.10, 3.10, rv_z), 0.06, 0.12, 6, false)
	for jz: float in [-2.68, 2.68]:
		var j_in := -1.0 if jz > 0.0 else 1.0
		k.call("bx", "bm.slate.d", Vector3(-43.58, 1.48, jz), Vector3(0.96, 2.96, 0.62), true)
		# Heavy stepped stone corbel shoulders visibly carrying the wide 4.8 m rail-plate lintel!
		k.call("bx", "bm.kerb",    Vector3(-43.52, 2.52, jz + j_in * 0.28), Vector3(1.06, 0.34, 0.56), false)
		k.call("bx", "bm.slate.d", Vector3(-43.48, 2.80, jz + j_in * 0.44), Vector3(1.12, 0.26, 0.66), false)
	k.call("bx", "bm.iron.rust",  Vector3(-44.62, 1.40, -2.52), Vector3(0.14, 2.76, 0.90), true)
	k.call("bx", "bm.iron.rust",  Vector3(-44.62, 1.40,  2.52), Vector3(0.14, 2.76, 0.90), true)
	Parts.pictogram_truce_ring(k, Vector3(-43.54, 4.92, 0.0), Vector3(1, 0, 0), 1.45)
	# Full-height visibly battered drystone masonry + bold tapered sloped stone buttresses, corner quoins & eaves corbel brackets (Shot 03!)
	k.call("battered_plinth", "bm.slate.d", Vector3(-43.64, 0.0, -15.6), Vector3(-43.64, 0.0, -3.1), Vector3(1, 0, 0), 2.85, 0.76, 0.14)
	k.call("battered_plinth", "bm.slate.d", Vector3(-43.64, 0.0,   3.1), Vector3(-43.64, 0.0, 15.6), Vector3(1, 0, 0), 2.85, 0.76, 0.14)
	for bz: float in [-15.2, -7.8, 7.8, 15.2]:
		# True sloped tapered drystone buttress piers projecting 1.15 m at base tapering to 0.26 m at eaves!
		k.call("battered_plinth", "bm.drystone", Vector3(-43.62, 0.0, bz - 0.58), Vector3(-43.62, 0.0, bz + 0.58), Vector3(1, 0, 0), 6.85, 1.18, 0.24)
		# Alternating dressed pale-slate corner quoin stones highlighting the battered masonry edges!
		for qi in 5:
			var qy := 0.85 + float(qi) * 1.25
			var qx_out := lerpf(-42.85, -43.38, float(qi) / 4.0)
			k.call("bx", "bm.kerb", Vector3(qx_out, qy, bz), Vector3(0.46, 0.42, 1.26 if qi % 2 == 0 else 1.06), false)
	# Projecting dark rim-slate eaves corbel band + angled smoked-timber eaves tie-brackets along East facade (breaks flat fascia in Shot 03!)
	k.call("bx", "bm.slate.d", Vector3(-43.46, 6.96, 0.0), Vector3(0.48, 0.30, 32.4), false)
	for eb_i in 13:
		var ebz := lerpf(-15.0, 15.0, float(eb_i) / 12.0)
		k.call("rod", "bm.timber.smoke", Vector3(-43.52, 6.18, ebz), Vector3(-42.78, 7.18, ebz), 0.11, 0.10, 6, true)
		k.call("bx",  "bm.iron.dark",    Vector3(-42.90, 7.26, ebz), Vector3(0.32, 0.14, 0.20), false)

	# Vestibule Divider Wall (x = -50.0, Z[-16..+16], y = 0.0..3.7 m — supports +4.2 m Upper Cable Gallery!)
	k.call("wall", "bm.drystone", Vector3(-50.0, 0.0, -16.0), Vector3(-50.0, 0.0, 16.0), 3.7, 0.64, [
		{"u": 16.0, "w": 4.8, "y": -0.02, "h": 2.84, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(-50.0, 3.07, 0.0), Vector3(0.84, 0.42, 5.80), false)

	# West, North & South Perimeter Walls (X=-74.0, Z=-16.0, Z=+16.0, h = 7.4 m!)
	k.call("wall", "bm.drystone", Vector3(-74.0, 0.0, -16.0), Vector3(-74.0, 0.0, 16.0), 7.4, 0.78)
	k.call("wall", "bm.drystone", Vector3(-74.0, 0.0, -16.0), Vector3(-44.0, 0.0, -16.0), 7.4, 0.76)
	k.call("wall", "bm.drystone", Vector3(-74.0, 0.0,  16.0), Vector3(-44.0, 0.0,  16.0), 7.4, 0.76)
	k.call("bx", "bm.poche", Vector3(-74.0, 3.70, -8.0), Vector3(0.54, 7.30, 15.6), false)

	# ---- 3. Upper +4.2 m Cable-Tension & War-Drum Gallery (OPEN balustrade; winches seated >= 0.90 m CLEAR of guardrail -> ZERO clipping!)
	for qz: Array in [[-16.0, -0.02], [0.02, 16.0]]:
		var cz := (float(qz[0]) + float(qz[1])) * 0.5
		var sz := float(qz[1]) - float(qz[0])
		k.call("bx", "bm.timber.smoke", Vector3(-47.0, 3.95, cz), Vector3(6.0, 0.50, sz), true)
	k.call("bx", "bm.timber.smoke", Vector3(-47.0, 3.95, 0.0), Vector3(5.9, 0.50, 0.12), true)
	# Open heavy timber gallery railing (low curb + spaced balusters + oak top rail -> 100% open sightlines to cable winches!)
	for rseg: Array in [[-15.6, 3.2], [6.6, 15.6]]:
		var za: float = rseg[0]; var zb: float = rseg[1]
		var zm := (za + zb) * 0.5; var zl := zb - za
		k.call("bx", "bm.timber.smoke", Vector3(-49.82, 4.30, zm), Vector3(0.24, 0.20, zl), true)
		k.call("bx", "bm.oak",          Vector3(-49.82, 5.24, zm), Vector3(0.32, 0.14, zl + 0.10), true)
		k.call("bx", "bm.timber",       Vector3(-49.82, 4.78, zm), Vector3(0.14, 0.10, zl), false)
		var nb := maxi(3, int(round(zl / 1.15)))
		for bi in nb:
			var bz_p := lerpf(za + 0.45, zb - 0.45, float(bi) / float(maxi(1, nb - 1)))
			k.call("bx", "bm.timber", Vector3(-49.82, 4.76, bz_p), Vector3(0.14, 0.88, 0.14), false)
	for gpz: float in [-14.0, -9.0, -4.0, 1.0, 8.2, 13.4]:
		k.call("bx", "bm.timber.smoke", Vector3(-49.82, 5.80, gpz), Vector3(0.28, 3.20, 0.28), true)
	# PROMINENT Roof Gale-Cable Tension Winch Capstans seated cleanly behind the -49.82 railing (ZERO guardrail clipping in Shot 06!)
	for wz: float in [-10.8, -6.4, -1.6, 9.6]:
		var wp := Vector3(-47.85, 4.20, wz)
		k.call("bx",  "bm.iron.dark",   wp + Vector3(0, 0.68, -0.74), Vector3(1.10, 1.36, 0.22), true)
		k.call("bx",  "bm.iron.dark",   wp + Vector3(0, 0.68,  0.74), Vector3(1.10, 1.36, 0.22), true)
		# Horizontal steel axle + thick braided cable drum elevated cleanly behind rail!
		k.call("rod", "bm.cable.steel", wp + Vector3(0, 1.08, -0.66), wp + Vector3(0, 1.08, 0.66), 0.38, 0.38, 12, true)
		k.call("rod", "bm.bronze",      wp + Vector3(0, 1.08, -0.88), wp + Vector3(0, 1.08, 0.88), 0.10, 0.10, 8, true)
		# Spoked iron & bronze capstan hand-wheel seated squarely on the winch frame (west rim at -48.72, 1.10 m CLEAR of -49.82 rail!)
		var w_c := wp + Vector3(-0.08, 1.18, -0.86)
		for si_w in 3:
			var wa := float(si_w) * PI / 3.0
			k.call("rod", "bm.bolt", w_c + Vector3(cos(wa) * 0.78, sin(wa) * 0.78, 0.0),
				w_c - Vector3(cos(wa) * 0.78, sin(wa) * 0.78, 0.0), 0.036, 0.036, 5, true)
		var rim_pts := PackedVector3Array()
		for ri_w in 13:
			var ra := float(ri_w) * TAU / 12.0
			rim_pts.append(w_c + Vector3(cos(ra) * 0.68, sin(ra) * 0.68, 0.0))
		k.call("tube", "bm.bronze", rim_pts, 0.042, 6, false)
		# Forged iron cable fairlead guide block bolted cleanly atop the oak guardrail cap where tension cable rises clear!
		k.call("bx",  "bm.iron.dark",   Vector3(-49.82, 5.38, wz), Vector3(0.30, 0.18, 0.42), false)
		k.call("rod", "bm.bronze",      Vector3(-49.82, 5.44, wz - 0.18), Vector3(-49.82, 5.44, wz + 0.18), 0.042, 0.042, 6, true)
		# Taut braided steel gale-cables rising diagonally from the winch drum up to the East eave & overhead roof truss!
		k.call("rod", "bm.cable.steel", wp + Vector3(0.0, 1.38, -0.26), Vector3(-44.6, 7.20, wz - 0.26), 0.052, 0.052, 6, true)
		k.call("rod", "bm.cable.steel", wp + Vector3(0.0, 1.38,  0.26), Vector3(-44.6, 7.20, wz + 0.26), 0.052, 0.052, 6, true)
		k.call("rod", "bm.cable.steel", wp + Vector3(-0.15, 1.38, 0.0), Vector3(-49.82, 5.46, wz),       0.044, 0.044, 6, true)
		k.call("rod", "bm.cable.steel", Vector3(-49.82, 5.46, wz),      Vector3(-56.2, 7.22, wz),       0.044, 0.044, 6, true)
	# Gallery War-Drum stationed overlooking the hall at Z = -3.8
	Parts.war_drum(k, Vector3(-47.8, 4.20, -3.8), 0.94)

	# Clean 19-degree Switchback Timber Stair climbing 0.0 m -> +4.2 m WITH HEAVY TIMBER STRINGERS & HANDRAILS!
	k.call("stair_flight", "bm.oak", Vector3(-54.2, 0.00, 6.2), Vector3(-54.2, 2.10, 12.15), 2.0, 13)
	k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(-55.28, 0.00, 6.2), Vector3(-55.28, 2.10, 12.15), 0.96, 5)
	k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(-53.12, 0.00, 6.2), Vector3(-53.12, 2.10, 12.15), 0.96, 4)
	k.call("bx", "bm.timber.smoke", Vector3(-53.0, 1.92, 13.7), Vector3(4.6, 0.36, 3.0), true)
	k.call("bx", "bm.drystone",     Vector3(-53.0, 0.88, 13.7), Vector3(4.0, 1.72, 2.4), true)
	k.call("stair_flight", "bm.oak", Vector3(-52.0, 2.10, 12.15), Vector3(-52.0, 4.18, 6.25), 2.0, 13)
	k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(-53.08, 2.10, 12.15), Vector3(-53.08, 4.18, 6.25), 0.96, 5)
	k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(-50.92, 2.10, 12.15), Vector3(-50.92, 4.18, 6.25), 0.96, 4)
	k.call("bx", "bm.timber.smoke", Vector3(-51.5, 4.02, 4.85), Vector3(2.96, 0.36, 2.70), true)
	k.call("bx", "bm.timber.smoke", Vector3(-52.8, 2.00, 4.85), Vector3(0.32, 3.96, 0.32), true)

	# ---- 4. Thick Boulder-Weighted Mossy Turf Gable Roof + Braided Steel Gale-Cables (skip_center_cable=true so doorway monolith is clear!)
	k.call("gable_turf_roof", "bm.turf.moss", "bm.timber.smoke", "bm.drystone",
		-74.0, -44.0, -16.0, 16.0, 7.35, 10.60, true, 1.05, true, 5, 0.0, 3, true)
	# Load-bearing structural oak arcade columns flanking the 4-hearth aisle + woven clan banners with 3D Fellgang heraldry!
	var bcols := ["bm.wool.red", "bm.wool.ochre", "bm.wool.teal"]
	for px: float in [-66.0, -56.0]:
		var side_in := 1.0 if px < -60.0 else -1.0
		for pi_c in 4:
			var pz: float = [-11.5, -4.5, 4.5, 11.5][pi_c]
			k.call("bx", "bm.kerb",         Vector3(px, 0.24, pz), Vector3(0.84, 0.48, 0.84), true)
			k.call("bx", "bm.timber.smoke", Vector3(px, 3.86, pz), Vector3(0.48, 6.90, 0.48), true)
			k.call("bx", "bm.oak",          Vector3(px, 7.08, pz), Vector3(0.82, 0.38, 0.82), false)
			# Angled timber arch knee-braces tying pillars cleanly into longitudinal arcade beam!
			k.call("rod", "bm.timber", Vector3(px, 5.75, pz), Vector3(px, 7.02, pz - 1.15), 0.11, 0.10, 6, true)
			k.call("rod", "bm.timber", Vector3(px, 5.75, pz), Vector3(px, 7.02, pz + 1.15), 0.11, 0.10, 6, true)
			# Woven wool clan pennant with bold non-literate Fellgang chevron / ring heraldry (ZERO blank rectangles!)
			var bface_z := pz + 0.27
			var bmat: String = bcols[(pi_c + (0 if px < -60.0 else 1)) % 3]
			k.call("bx", bmat,            Vector3(px, 4.52, bface_z), Vector3(0.76, 1.92, 0.06), false)
			k.call("bx", "bm.lime.ochre", Vector3(px, 5.26, bface_z + 0.03), Vector3(0.68, 0.10, 0.03), false)
			k.call("bx", "bm.lime.ochre", Vector3(px, 3.74, bface_z + 0.03), Vector3(0.68, 0.10, 0.03), false)
			# Bold non-literate highland mountain-peak chevron & peace-ring device facing the Shot 04 nave camera!
			k.call("rod", "bm.lime.white", Vector3(px - 0.24, 4.32, bface_z + 0.05), Vector3(px, 4.78, bface_z + 0.05), 0.028, 0.028, 5, true)
			k.call("rod", "bm.lime.white", Vector3(px + 0.24, 4.32, bface_z + 0.05), Vector3(px, 4.78, bface_z + 0.05), 0.028, 0.028, 5, true)
			k.call("rod", "bm.lime.ochre", Vector3(px - 0.20, 4.02, bface_z + 0.05), Vector3(px + 0.20, 4.02, bface_z + 0.05), 0.026, 0.026, 5, true)
			k.call("bx", "bm.timber",     Vector3(px, 5.54, bface_z), Vector3(0.94, 0.10, 0.12), false)
		k.call("bx", "bm.timber.smoke", Vector3(px, 7.22, 0.0), Vector3(0.50, 0.42, 31.4), false)

	# ---- 5. HERO INTERIORS: 4 Sunken Peat Hearths, Bigun's Seat & Rulebook, 72-Peg Rope Wall & 48-Slat Tally Wall!
	for hz: float in [-9.0, -3.0, 3.0, 9.0]:
		Parts.double_hall_peat_hearth(k, Vector3(-60.8, 0.0, hz), 10.2)
		# Stacked peat fuel basket, forged iron hearth poker & copper ale-kettle beside every sunken hearth!
		k.call("bx",  "bm.timber",     Vector3(-62.55, 0.28, hz + 0.92), Vector3(0.68, 0.56, 0.62), false)
		k.call("bx",  "bm.peat.brick", Vector3(-62.55, 0.60, hz + 0.92), Vector3(0.54, 0.18, 0.48), false)
		k.call("rod", "bm.iron.dark",  Vector3(-59.35, 0.14, hz - 1.15), Vector3(-59.52, 1.10, hz - 0.98), 0.020, 0.016, 5, true)
		k.call("cyl", "bm.copper",     Vector3(-59.15, 0.20, hz + 1.02), 0.18, 0.30, 10, false)
	# Bigun's Horned Seat, Chained Rulebook & Count Board on North Axial Dais (Z = -13.6) + flanking heraldic banners!
	Parts.biguns_seat_and_rulebook(k, Vector3(-60.8, 0.0, -13.6))
	for db_x: float in [-64.2, -57.4]:
		k.call("bx",  "bm.wool.red",   Vector3(db_x, 3.85, -15.48), Vector3(1.65, 2.80, 0.08), false)
		k.call("bx",  "bm.wool.ochre", Vector3(db_x, 5.06, -15.43), Vector3(1.50, 0.14, 0.04), false)
		k.call("bx",  "bm.wool.ochre", Vector3(db_x, 2.64, -15.43), Vector3(1.50, 0.14, 0.04), false)
		Parts.pictogram_truce_ring(k, Vector3(db_x, 3.86, -15.41), Vector3(0, 0, 1), 1.05)
		k.call("bx",  "bm.timber",     Vector3(db_x, 5.28, -15.46), Vector3(1.88, 0.12, 0.14), false)
	# Stretched-Hide War-Drum & Peat Bellows beside Hearth #2
	Parts.war_drum(k, Vector3(-58.2, 0.0, -5.8), 1.05)
	k.call("bx", "bm.hide.dark", Vector3(-58.3, 0.42, -3.2), Vector3(0.92, 0.48, 0.62), true)
	# WEST WALL (x=-73.5): Fowlers' 72-Peg Rope Wall with hand-scrawled chalk-circled Empty Peg #19!
	Parts.fowlers_72_peg_wall(k, -73.55, 0.0, 0.0)
	# EAST WALL (x=-50.4): Ice-Cutters' 48-Slat Tally Wall (north wing Z[-14.2..-3.6], visible in Shot 06 & 19!)
	Parts.icecutters_48_slat_wall(k, -50.38, -8.8, 0.0)

	# Heavy oak assembly benches with woven wool cushions + fair-night ale mugs, wooden bowls & peat creels!
	for bz: float in [-9.0, -3.0, 3.0, 9.0]:
		k.call("bx", "bm.oak",      Vector3(-68.2, 0.46, bz), Vector3(0.62, 0.14, 3.80), true)
		k.call("bx", "bm.wool.red", Vector3(-68.2, 0.55, bz), Vector3(0.50, 0.05, 3.40), false)
		k.call("bx", "bm.drystone", Vector3(-68.2, 0.22, bz - 1.4), Vector3(0.46, 0.44, 0.28), true)
		k.call("bx", "bm.drystone", Vector3(-68.2, 0.22, bz + 1.4), Vector3(0.46, 0.44, 0.28), true)
		k.call("cyl", "bm.tin",     Vector3(-67.6, 0.12, bz + 1.85), 0.08, 0.18, 8, false)
		k.call("cyl", "bm.hemp",    Vector3(-69.1, 0.22, bz - 1.65), 0.26, 0.36, 10, false)
		if bz < 4.0:
			k.call("bx", "bm.oak",       Vector3(-54.2, 0.46, bz), Vector3(0.62, 0.14, 3.60), true)
			k.call("bx", "bm.wool.teal", Vector3(-54.2, 0.55, bz), Vector3(0.50, 0.05, 3.20), false)
			k.call("bx", "bm.drystone",  Vector3(-54.2, 0.22, bz - 1.3), Vector3(0.46, 0.44, 0.28), true)
			k.call("bx", "bm.drystone",  Vector3(-54.2, 0.22, bz + 1.3), Vector3(0.46, 0.44, 0.28), true)
			k.call("cyl", "bm.tin",      Vector3(-54.8, 0.12, bz - 1.75), 0.08, 0.18, 8, false)
	# Foreground Double Hall fair-night hearthside ale bench, wicker basket & woven wool mat breaking up bare flagstones (Shot 04!)
	k.call("bx",  "bm.wool.ochre", Vector3(-60.8, 0.022, 12.2), Vector3(4.6, 0.02, 2.2), false)
	k.call("bx",  "bm.oak",        Vector3(-64.0, 0.44, 11.4), Vector3(1.4, 0.12, 0.64), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-64.5, 0.22, 11.4), Vector3(0.18, 0.44, 0.52), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-63.5, 0.22, 11.4), Vector3(0.18, 0.44, 0.52), true)
	k.call("cyl", "bm.bronze",     Vector3(-64.2, 0.64, 11.4), 0.12, 0.28, 10, false)
	k.call("cyl", "bm.cheese",     Vector3(-63.7, 0.58, 11.4), 0.18, 0.16, 10, false)
	k.call("cyl", "bm.oak",        Vector3(-57.6, 0.44, 10.6), 0.36, 0.88, 10, true)
	k.call("cyl", "bm.iron.dark",  Vector3(-57.6, 0.66, 10.6), 0.375, 0.06, 10, false)
	# Stacked peat fuel bunkers, hospitality ale barrels & Fowler baskets lining South & North walls (zero sterile corners!)
	for pi in 4:
		k.call("bx", "bm.peat.brick", Vector3(-63.5 + float(pi) * 1.15, 0.36, 14.5), Vector3(0.96, 0.72, 0.88), true)
		k.call("bx", "bm.peat.brick", Vector3(-63.5 + float(pi) * 1.15, 0.86, 14.5), Vector3(0.76, 0.30, 0.72), false)
	for barrel_p: Vector3 in [Vector3(-68.8, 0, 14.2), Vector3(-67.8, 0, 14.2), Vector3(-54.8, 0, -14.2), Vector3(-53.8, 0, -14.2)]:
		k.call("cyl", "bm.oak",       barrel_p + Vector3(0, 0.46, 0), 0.38, 0.92, 10, true)
		k.call("cyl", "bm.iron.dark", barrel_p + Vector3(0, 0.70, 0), 0.395, 0.06, 10, false)
	for ei in 3:
		k.call("bx", "bm.oak", Vector3(-71.8, 0.38, -14.2 + float(ei) * 1.25), Vector3(0.78, 0.76, 0.92), true)

	# ---- 6. 5 Active Lamps: Dramatic Orange 4-Hearth Firelight + Warm Gallery & Truss Bounce!
	var h1: OmniLight3D = z.call("lamp", Vector3(-60.8, 2.05, -9.0), Color(1.00, 0.54, 0.16), 9.5, 22.0, true)
	var h2: OmniLight3D = z.call("lamp", Vector3(-60.8, 2.05, -3.0), Color(1.00, 0.56, 0.18), 8.6, 20.0, false)
	var h3: OmniLight3D = z.call("lamp", Vector3(-60.8, 2.05,  3.0), Color(1.00, 0.54, 0.16), 8.6, 20.0, false)
	var h4: OmniLight3D = z.call("lamp", Vector3(-60.8, 2.05,  9.0), Color(1.00, 0.56, 0.18), 9.5, 22.0, true)
	var hi: OmniLight3D = z.call("lamp", Vector3(-52.5, 6.20, -4.0), Color(1.00, 0.72, 0.38), 9.2, 30.0, false)
	z.set_meta("double_hall_lights", [h1, h2, h3, h4, hi])

	# ---- 7. Interactive [E] Gadgets (#6-#9) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["fowlers_rope_wall"]    = [Parts.hl_box(z, Vector3(-73.2, 2.4,  0.0), Vector3(0.8, 3.8, 18.0), lmask, m_hl)]
	hl["ice_tally_board"]      = [Parts.hl_box(z, Vector3(-50.6, 2.2, -8.8), Vector3(0.8, 3.2, 10.2), lmask, m_hl)]
	hl["biguns_seat_rulebook"] = [Parts.hl_box(z, Vector3(-60.8, 1.5,-13.6), Vector3(5.2, 2.8,  2.8), lmask, m_hl)]
	hl["double_hall_drum"]     = [Parts.hl_box(z, Vector3(-58.2, 0.9, -5.8), Vector3(1.5, 1.6,  1.5), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "fowlers_rope_wall",    Vector3(-72.0, 1.55, -1.5), "Inspect Fowlers' 72-Peg Rope Wall and Empty Peg 19", func() -> void: host.call("action_inspect_rope_wall"), "use")
	z.call("u", "ice_tally_board",      Vector3(-51.6, 1.55, -8.8), "Flip Ice-Cutters' 48-Slat Tally Board", func() -> void: host.call("action_flip_ice_tally"), "use")
	z.call("u", "biguns_seat_rulebook", Vector3(-59.2, 1.45,-12.2), "Read Chained Rulebook and Count Board", func() -> void: host.call("action_read_rulebook"), "read")
	z.call("u", "double_hall_drum",     Vector3(-58.2, 1.25, -4.6), "Strike Double Hall War-Drum and Peat Bellows", func() -> void: host.call("action_strike_hall_drum"), "use")
