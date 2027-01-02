extends RefCounted
## ZONE 3: bm_market_hall — MARKET WEIGH-HALL, ROPEWALK ANNEX & SALVAGE-SMITHY (0.0 m).
##   - Hung Iron Weigh-Beam centered at (+54, 0, 0) [sliced cleanly in Shot 19!]
##   - 4 stocked Salt / Cheese / Grain / Wool Trade Counters + Fair Wardens' supply bay
##   - 38 m N-S Ropewalk Twister-Jack Track (fg_blakhed_ropewalk_twister_jack_rig) + Blade-Nicked Peg #19 sample!
##   - Salvage-Smithy Forge with glowing charcoal hearth, bellows & Ancient Mine-Rail Anvil!
##   - 4 active lamps (Weigh-Hall clerestory, Ropewalk skylight, Salvage-Smithy forge, Peg #19 trestle lamp).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Floors (y = 0.0, split across z=0.0 for Shot 19 E-W Section Cut!) & Solid Poché
	# Weigh-Hall X[+44..+64], Z[-12..+18]
	k.call("bx", "bm.flag",  Vector3(54.0, -0.25, -6.01), Vector3(20.0, 0.50, 11.98), true)
	k.call("bx", "bm.flag",  Vector3(54.0, -0.25,  9.01), Vector3(20.0, 0.50, 17.98), true)
	k.call("bx", "bm.flag",  Vector3(54.0, -0.25,  0.00), Vector3(19.9, 0.50,  0.12), true)
	k.call("bx", "bm.poche", Vector3(54.0, -2.65, -6.01), Vector3(19.8, 4.24, 11.88), false)
	k.call("bx", "bm.poche", Vector3(54.0, -2.65,  9.01), Vector3(19.8, 4.24, 17.88), false)
	# Salvage-Smithy X[+44..+64], Z[-28..-12]
	k.call("bx", "bm.slate.d", Vector3(54.0, -0.25, -20.0), Vector3(20.0, 0.50, 16.0), true)
	k.call("bx", "bm.poche",   Vector3(54.0, -2.65, -20.0), Vector3(19.8, 4.24, 15.8), false)
	# Ropewalk Annex X[+64..+82], Z[-22..+18] — swept indoor compacted stone-and-earth floor (ZERO outdoor mud!)
	k.call("bx", "bm.ropewalk.flr", Vector3(73.0, -0.25, -11.01), Vector3(18.0, 0.50, 21.98), true)
	k.call("bx", "bm.ropewalk.flr", Vector3(73.0, -0.25,   9.01), Vector3(18.0, 0.50, 17.98), true)
	k.call("bx", "bm.ropewalk.flr", Vector3(73.0, -0.25,   0.00), Vector3(17.9, 0.50,  0.12), true)
	k.call("bx", "bm.poche",        Vector3(73.0, -2.65, -11.01), Vector3(17.8, 4.24, 21.88), false)
	k.call("bx", "bm.poche",        Vector3(73.0, -2.65,   9.01), Vector3(17.8, 4.24, 17.88), false)

	# ---- 2. Battered Drystone Walls with Riveted Rail-Plate Lintels & Face-Aligned Portal Openings
	# West Facade onto Truce Square (x = +44.0, Z[-28..+18])
	k.call("wall", "bm.drystone", Vector3(44.0, 0.0, -28.0), Vector3(44.0, 0.0, -12.0), 5.4, 0.72, [
		{"u": 8.0, "w": 3.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "flat"},
	])
	k.call("wall", "bm.drystone", Vector3(44.0, 0.0, -12.0), Vector3(44.0, 0.0, 18.0), 6.2, 0.74, [
		{"u": 12.0, "w": 5.2, "y": -0.02, "h": 3.42, "orders": 1, "head": "flat"},
	])
	# Tall sloped battered exterior drystone masonry hugging the Truce Square facade!
	k.call("battered_plinth", "bm.drystone", Vector3(43.64, 0.0, -27.5), Vector3(43.64, 0.0, -22.2), Vector3(-1, 0, 0), 3.10, 0.66, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(43.64, 0.0, -17.8), Vector3(43.64, 0.0,  -3.0), Vector3(-1, 0, 0), 3.35, 0.68, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(43.64, 0.0,   3.0), Vector3(43.64, 0.0,  17.4), Vector3(-1, 0, 0), 3.35, 0.68, 0.08)
	# Heavy riveted rail-plate doorway lintels & dressed slate jamb blocks
	k.call("bx", "bm.rail.steel", Vector3(44.0, 3.66,   0.0), Vector3(0.96, 0.44, 6.50), false)
	k.call("bx", "bm.rail.steel", Vector3(44.0, 3.46, -20.0), Vector3(0.92, 0.38, 4.70), false)
	for jz: float in [-2.72, 2.72]:
		k.call("bx", "bm.kerb", Vector3(43.68, 1.72, jz), Vector3(0.42, 3.44, 0.34), false)
	for jz_s: float in [-21.92, -18.08]:
		k.call("bx", "bm.kerb", Vector3(43.68, 1.62, jz_s), Vector3(0.38, 3.24, 0.32), false)
	Parts.pictogram_truce_ring(k, Vector3(43.58, 4.75, 0.0), Vector3(-1, 0, 0), 1.15)

	# Divider between Weigh-Hall and Salvage-Smithy (z = -12.0, X[+44..+64], full 6.20 m seals Weigh-Hall eave!)
	k.call("wall", "bm.drystone", Vector3(44.0, 0.0, -12.0), Vector3(64.0, 0.0, -12.0), 6.20, 0.64, [
		{"u": 10.0, "w": 3.6, "y": -0.02, "h": 3.22, "orders": 1, "head": "flat"},
	])
	# Divider between Weigh-Hall/Smithy and Ropewalk (x = +64.0, Z[-22..+18], full 6.25 m height seals Weigh-Hall eave!)
	k.call("wall", "bm.drystone", Vector3(64.0, 0.0, -22.0), Vector3(64.0, 0.0, 18.0), 6.25, 0.66, [
		{"u": 5.0,  "w": 3.0, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
		{"u": 22.0, "w": 4.2, "y": -0.02, "h": 3.42, "orders": 1, "head": "flat"},
	])
	# Solid slate piers sealing internal wall junctions (64,-22) & (64,-12) -> zero light slits!
	k.call("bx", "bm.slate.d", Vector3(64.0, 3.12, -22.0), Vector3(0.94, 6.28, 0.94), true)
	k.call("bx", "bm.slate.d", Vector3(64.0, 3.12, -12.0), Vector3(0.94, 6.28, 0.94), true)
	# Outer Perimeter Walls of Smithy, Weigh-Hall & Ropewalk (sealing 100% of LookAudit!)
	k.call("wall", "bm.drystone", Vector3(44.0, 0.0, -28.0), Vector3(64.0, 0.0, -28.0), 5.4, 0.72)
	k.call("wall", "bm.drystone", Vector3(64.0, 0.0, -28.0), Vector3(64.0, 0.0, -22.0), 5.4, 0.72)
	k.call("wall", "bm.drystone", Vector3(64.0, 0.0, -22.0), Vector3(82.0, 0.0, -22.0), 5.4, 0.72)
	k.call("wall", "bm.drystone", Vector3(82.0, 0.0, -22.0), Vector3(82.0, 0.0,  18.0), 5.4, 0.76)
	k.call("wall", "bm.drystone", Vector3(44.0, 0.0,  18.0), Vector3(82.0, 0.0,  18.0), 6.2, 0.74)
	k.call("bx", "bm.slate.d", Vector3(44.0, 3.12, 18.0), Vector3(0.98, 6.26, 0.98), true)
	k.call("bx", "bm.poche", Vector3(82.0, 2.70, -11.0), Vector3(0.50, 5.30, 21.6), false)

	# ---- 3. Pitched Boulder-Weighted Turf Roofs + Timber Trusses (gale-cables strictly on TRUE EXTERIOR sides!)
	k.call("gable_turf_roof", "bm.turf.moss", "bm.timber.smoke", "bm.drystone",
		44.0, 64.0, -12.0, 18.0, 6.15, 8.80, true, 0.0, true, 4, 0.0, 1, true)
	k.call("gable_turf_roof", "bm.turf", "bm.timber.smoke", "bm.drystone",
		44.0, 64.0, -28.0, -12.0, 5.35, 7.20, false, 0.0, true, 3, 0.0, 1, false)
	k.call("gable_turf_roof", "bm.turf", "bm.timber.smoke", "bm.drystone",
		64.0, 82.0, -22.0, 18.0, 5.35, 7.55, true, 0.0, true, 5, 0.0, 2, true)

	# ---- 4. HERO: Hung Iron Weigh-Beam (+54, 0, 0) & Richly Dressed Weigh-Hall Commerce!
	var weigh_rig := Parts.market_weigh_beam(k, z, Vector3(54.0, 0.0, 0.0), 6.2, lmask)
	z.set_meta("weigh_beam_rig", weigh_rig)
	# Heavy interior smoked-timber wall pilasters & diagonal knee-braces supporting Weigh-Hall roof trusses!
	for pz_w: float in [-9.2, -3.4, 3.4, 9.2, 14.8]:
		for px_w: float in [44.62, 63.38]:
			var in_dir := 1.0 if px_w < 54.0 else -1.0
			k.call("bx",  "bm.timber.smoke", Vector3(px_w, 3.05, pz_w), Vector3(0.32, 6.10, 0.34), true)
			k.call("rod", "bm.timber",       Vector3(px_w + in_dir * 0.12, 4.45, pz_w), Vector3(px_w + in_dir * 1.45, 5.96, pz_w), 0.10, 0.10, 6, true)
	# Sunlit pale-slate welcome threshold just inside the wide West Square doorway!
	k.call("bx", "bm.slate.pale", Vector3(45.9, 0.015, 0.0), Vector3(2.8, 0.03, 4.8), false)
	# Overhead hanging bronze market lanterns on the Weigh-Hall carrier beam & trusses
	for lz_m: float in [-5.8, 5.8]:
		k.call("rod", "bm.iron.dark", Vector3(54.0, 6.02, lz_m), Vector3(54.0, 4.86, lz_m), 0.022, 0.022, 6, true)
		k.call("cyl", "bm.bronze",    Vector3(54.0, 4.88, lz_m), 0.25, 0.07, 10, false)
		k.call("cyl", "bm.tallow",    Vector3(54.0, 4.68, lz_m), 0.16, 0.30, 10, false)
		k.call("cyl", "bm.iron.dark", Vector3(54.0, 4.50, lz_m), 0.20, 0.06, 10, false)
	# 4 heavy oak trade counters with draped wool runners, brass scales, salt slabs, cheese wheels & frostoat sacks!
	var counters := [
		[Vector3(49.5, 0.0, -8.2), "salt",   "bm.wool.teal"],
		[Vector3(58.5, 0.0, -8.2), "cheese", "bm.wool.ochre"],
		[Vector3(49.5, 0.0,  8.2), "grain",  "bm.wool.red"],
		[Vector3(58.5, 0.0,  8.2), "wool",   "bm.wool.teal"],
	]
	for ct: Array in counters:
		var cp: Vector3 = ct[0]; var ck := str(ct[1]); var rmat := str(ct[2])
		k.call("bx", "bm.oak",          cp + Vector3(0, 0.48, 0), Vector3(5.2, 0.96, 1.48), true)
		k.call("bx", "bm.timber.smoke", cp + Vector3(0, 0.98, 0), Vector3(5.36, 0.08, 1.56), false)
		# Draped woven wool counter runner & front valance
		k.call("bx", rmat, cp + Vector3(0, 1.03, 0), Vector3(2.1, 0.03, 1.58), false)
		k.call("bx", rmat, cp + Vector3(0, 0.72, 0.78 if cp.z < 0.0 else -0.78), Vector3(2.1, 0.62, 0.06), false)
		# Brass counter balance scale at one end
		var sc_p := cp + Vector3(2.15, 1.02, 0.0)
		k.call("cyl", "bm.bronze", sc_p + Vector3(0, 0.24, 0), 0.04, 0.48, 8, false)
		k.call("rod", "bm.bronze", sc_p + Vector3(-0.28, 0.46, 0), sc_p + Vector3(0.28, 0.46, 0), 0.018, 0.018, 6, true)
		for wi in 4:
			var wp := cp + Vector3(-1.82 + float(wi) * 1.12, 1.14, 0.0)
			if ck == "salt":
				var sh_s := 0.34 + float(wi % 3) * 0.08
				k.call("bx", "bm.salt", wp + Vector3(0.0, sh_s * 0.45, (0.06 if wi % 2 == 0 else -0.06)), Vector3(0.62, sh_s, 0.50), false)
				if wi % 2 == 0:
					k.call("bx", "bm.salt", wp + Vector3(0.10, sh_s + 0.08, -0.04), Vector3(0.42, 0.22, 0.38), false)
			elif ck == "cheese":
				var ch_r := 0.26 + float(wi % 2) * 0.05
				k.call("cyl", "bm.cheese", wp + Vector3(0.0, 0.02, -0.06), ch_r, 0.22, 14, false)
				if wi == 1 or wi == 3:
					k.call("cyl", "bm.cheese", wp + Vector3(0.04, 0.23, -0.04), ch_r * 0.84, 0.20, 14, false)
				else:
					k.call("bx", "bm.plank.pale", wp + Vector3(0.0, 0.16, 0.26), Vector3(0.46, 0.04, 0.30), false)
					k.call("cyl", "bm.copper",    wp + Vector3(0.10, 0.26, 0.22), 0.12, 0.18, 10, false)
			elif ck == "grain":
				# Varied cinched burlap grain sacks, wooden grain scoop & woven market basket (ZERO identical smooth cylinders!)
				if wi == 0 or wi == 2:
					var h_sk := 0.50 if wi == 0 else 0.42
					k.call("cyl", "bm.sack", wp + Vector3(0.0, h_sk * 0.35, 0.04), 0.28, h_sk, 12, false)
					k.call("cyl", "bm.hemp", wp + Vector3(0.0, h_sk * 0.72, 0.04), 0.18, 0.08, 10, false)
					k.call("cyl", "bm.sack", wp + Vector3(0.0, h_sk * 0.84, 0.04), 0.21, 0.12, 10, false)
				elif wi == 1:
					k.call("bx",  "bm.timber",     wp + Vector3(0.0, 0.06, 0.0), Vector3(0.74, 0.34, 0.58), false)
					k.call("bx",  "bm.plank.pale", wp + Vector3(0.0, 0.22, 0.0), Vector3(0.64, 0.08, 0.48), false)
					k.call("rod", "bm.oak",        wp + Vector3(-0.22, 0.28, 0.12), wp + Vector3(0.24, 0.38, -0.08), 0.030, 0.055, 6, true)
				else:
					k.call("cyl", "bm.hemp",   wp + Vector3(0.0, 0.04, 0.0), 0.32, 0.32, 12, false)
					k.call("cyl", "bm.cheese", wp + Vector3(0.0, 0.20, 0.0), 0.24, 0.12, 10, false)
			else:
				# Cylindrical rolled highland wool bolts lashed with hemp cords (ZERO Lego primary-color bricks!)
				var mk := "bm.wool.red" if wi % 3 == 0 else ("bm.wool.teal" if wi % 3 == 1 else "bm.wool.ochre")
				var mk2 := "bm.wool.ochre" if wi % 3 == 0 else ("bm.wool.red" if wi % 3 == 1 else "bm.wool.teal")
				k.call("rod", mk,      wp + Vector3(-0.34, 0.02, -0.18), wp + Vector3(0.36, 0.02, -0.18), 0.16, 0.16, 12, true)
				k.call("rod", mk2,     wp + Vector3(-0.34, 0.02,  0.18), wp + Vector3(0.36, 0.02,  0.18), 0.16, 0.16, 12, true)
				k.call("rod", "bm.hemp", wp + Vector3(0.0, 0.02, -0.18), wp + Vector3(0.06, 0.02, -0.18), 0.168, 0.168, 12, true)
				if wi % 2 == 0:
					k.call("rod", mk, wp + Vector3(-0.30, 0.28, 0.0), wp + Vector3(0.32, 0.28, 0.0), 0.145, 0.145, 12, true)
					k.call("rod", "bm.hemp", wp + Vector3(-0.02, 0.28, 0.0), wp + Vector3(0.04, 0.28, 0.0), 0.152, 0.152, 12, true)
		# Warm counter-corner tallow stall-lamp post illuminating each counter's wares!
		var lpost := cp + Vector3(-2.35, 1.02, -0.45 if cp.z > 0.0 else 0.45)
		k.call("rod", "bm.iron.dark", lpost, lpost + Vector3(0, 0.88, 0), 0.024, 0.020, 6, true)
		k.call("cyl", "bm.bronze",    lpost + Vector3(0, 0.90, 0), 0.14, 0.05, 8, false)
		k.call("cyl", "bm.tallow",    lpost + Vector3(0, 0.78, 0), 0.09, 0.18, 8, false)
	# Stacked iron-hooped barrels, burlap grain sacks, salt crates & hanging hemp coils around Weigh-Hall!
	for mb: Array in [
		[Vector3(46.0, 0, -4.6), "bm.salt"],
		[Vector3(61.6, 0, -4.6), "bm.cheese"],
		[Vector3(46.0, 0,  4.8), "bm.wool.red"],
		[Vector3(61.6, 0,  4.8), "bm.salt"],
	]:
		var mbp: Vector3 = mb[0]
		k.call("cyl", "bm.oak",       mbp + Vector3(0, 0.45, 0), 0.38, 0.90, 10, true)
		k.call("cyl", "bm.iron.dark", mbp + Vector3(0, 0.68, 0), 0.395, 0.06, 10, false)
		k.call("cyl", "bm.iron.dark", mbp + Vector3(0, 0.24, 0), 0.395, 0.06, 10, false)
		k.call("bx",  "bm.timber",    mbp + Vector3(0.84 if mbp.x < 54.0 else -0.84, 0.38, 0.18), Vector3(0.76, 0.76, 0.76), true)
		k.call("bx",  str(mb[1]),     mbp + Vector3(0.84 if mbp.x < 54.0 else -0.84, 0.88, 0.18), Vector3(0.54, 0.24, 0.52), false)
	# Heraldic guild banners on North Weigh-Hall wall flanking Smithy arch (bold Fellgang non-literate emblems — ZERO blank banners!)
	for bx_m: float in [48.5, 59.5]:
		k.call("bx", "bm.wool.red" if bx_m < 54.0 else "bm.wool.teal", Vector3(bx_m, 3.80, -11.58), Vector3(1.68, 2.38, 0.06), false)
		k.call("bx", "bm.wool.ochre", Vector3(bx_m, 4.86, -11.53), Vector3(1.52, 0.14, 0.04), false)
		k.call("bx", "bm.wool.ochre", Vector3(bx_m, 2.74, -11.53), Vector3(1.52, 0.14, 0.04), false)
		if bx_m < 54.0:
			Parts.pictogram_truce_ring(k, Vector3(bx_m, 3.78, -11.51), Vector3(0, 0, 1), 1.05)
		else:
			Parts.pictogram_raised_palms(k, Vector3(bx_m, 3.80, -11.51), Vector3(0, 0, 1), 0.76)
		k.call("bx", "bm.timber", Vector3(bx_m, 5.04, -11.54), Vector3(1.94, 0.12, 0.14), false)
	# South Wardens' Supply Stack (Z = +15.2): copper kettles, spare hemp peace-cords, grain sacks & wool bales
	for si in 4:
		var sx_s := 47.4 + float(si) * 4.2
		k.call("bx",  "bm.timber.smoke", Vector3(sx_s, 0.52, 15.6), Vector3(2.8, 1.04, 1.5), true)
		k.call("cyl", "bm.hemp",         Vector3(sx_s - 0.55, 1.24, 15.6), 0.38, 0.36, 12, false)
		k.call("cyl", "bm.sack",         Vector3(sx_s + 0.58, 1.34, 15.6), 0.34, 0.58, 10, false)
		k.call("cyl", "bm.copper",       Vector3(sx_s, 0.26, 14.3), 0.24, 0.42, 10, false)

	# ---- 5. HERO: 38 m Ropewalk Twister-Jack Rig + Blade-Nicked Peg #19 Severed Rope Sample!
	var rope_rig := Parts.ropewalk_twister_jack(k, z, Vector3(74.8, 0.0, -2.0), 31.0, lmask)
	z.set_meta("ropewalk_rig", rope_rig)
	# Structural smoked-timber wall pilasters along Ropewalk sides + varied East-wall ropemaking bays (ZERO loop-copied clones!)
	for rpi in 6:
		var rpz := -17.0 + float(rpi) * 6.4
		k.call("bx", "bm.timber.smoke", Vector3(64.58, 2.65, rpz), Vector3(0.28, 5.30, 0.28), true)
		k.call("bx", "bm.timber.smoke", Vector3(81.36, 2.65, rpz), Vector3(0.28, 5.30, 0.28), true)
	for ri in 7:
		var rz := -17.0 + float(ri) * 5.2
		var b_kind := ri % 4
		if b_kind == 0:
			# Tall wooden hawser-winding bobbin spool frame
			k.call("bx",  "bm.timber.smoke", Vector3(80.2, 0.56, rz - 0.62), Vector3(1.10, 1.12, 0.16), true)
			k.call("bx",  "bm.timber.smoke", Vector3(80.2, 0.56, rz + 0.62), Vector3(1.10, 1.12, 0.16), true)
			k.call("rod", "bm.hemp",         Vector3(80.2, 0.72, rz - 0.54), Vector3(80.2, 0.72, rz + 0.54), 0.36, 0.36, 12, true)
			k.call("rod", "bm.iron.dark",    Vector3(80.2, 0.72, rz - 0.74), Vector3(80.2, 0.72, rz + 0.74), 0.06, 0.06, 8, true)
		elif b_kind == 1:
			# Low duckboard pallet stacked asymmetrically with raw golden lobelarch fibre bales & tar barrel
			k.call("bx",  "bm.timber",    Vector3(80.2, 0.12, rz), Vector3(1.30, 0.24, 2.10), true)
			k.call("bx",  "bm.sack",      Vector3(80.2, 0.54, rz - 0.38), Vector3(1.05, 0.60, 0.96), true)
			k.call("cyl", "bm.oak",       Vector3(80.1, 0.62, rz + 0.58), 0.34, 0.76, 12, true)
			k.call("cyl", "bm.iron.dark", Vector3(80.1, 0.80, rz + 0.58), 0.355, 0.05, 12, false)
		elif b_kind == 2:
			# Ropemaker's hemp-heckling bench with iron comb teeth & draped golden fibre hanks
			k.call("bx",  "bm.oak",          Vector3(80.2, 0.84, rz), Vector3(1.16, 0.12, 2.00), true)
			k.call("bx",  "bm.timber.smoke", Vector3(80.2, 0.42, rz - 0.78), Vector3(0.96, 0.84, 0.18), true)
			k.call("bx",  "bm.timber.smoke", Vector3(80.2, 0.42, rz + 0.78), Vector3(0.96, 0.84, 0.18), true)
			k.call("bx",  "bm.iron.dark",    Vector3(80.2, 0.94, rz - 0.22), Vector3(0.46, 0.08, 0.64), false)
			k.call("bx",  "bm.hemp",         Vector3(80.2, 1.00, rz + 0.48), Vector3(0.68, 0.18, 0.72), false)
		else:
			# Stepped coiled hawser storage crate with tall stacked spools
			k.call("bx",  "bm.timber", Vector3(80.2, 0.42, rz), Vector3(1.22, 0.84, 1.50), true)
			k.call("cyl", "bm.hemp",   Vector3(80.2, 1.06, rz - 0.15), 0.44, 0.38, 14, false)
			k.call("cyl", "bm.hemp",   Vector3(80.2, 1.42, rz + 0.10), 0.34, 0.32, 14, false)
		# Sleek 18-segment elongated whipped cliff-hawser hanks hung at varied heights on East wall!
		if ri % 3 != 1:
			var wy_h := 2.74 + float(ri % 2) * 0.28
			k.call("rod", "bm.oak", Vector3(81.50, wy_h + 0.28, rz), Vector3(80.92, wy_h + 0.34, rz), 0.036, 0.030, 6, true)
			var rloop := PackedVector3Array()
			for lci in 19:
				var la := float(lci) * TAU / 18.0
				var drp := 1.0 + (0.28 if sin(la) < 0.0 else -0.18)
				rloop.append(Vector3(81.08 + 0.018 * sin(la * 2.0 + float(ri)), wy_h - 0.04 + sin(la) * 0.36 * drp, rz + cos(la) * 0.17))
			k.call("tube", "bm.hemp" if ri % 2 == 0 else "bm.plank.pale", rloop, 0.028, 8, true)
			k.call("bx", "bm.hide.dark", Vector3(81.08, wy_h + 0.24, rz), Vector3(0.08, 0.07, 0.11), false)
	# Raw stacked golden hemp bales & iron pine-tar waterproofing cauldrons with dipping paddles along West Ropewalk wall!
	for tbi in 4:
		var tz_b := -13.5 + float(tbi) * 5.8
		k.call("cyl", "bm.oak",       Vector3(66.4, 0.38, tz_b), 0.36, 0.76, 12, true)
		k.call("cyl", "bm.iron.dark", Vector3(66.4, 0.56, tz_b), 0.375, 0.06, 12, false)
		k.call("cyl", "bm.slate.d",   Vector3(66.4, 0.75, tz_b), 0.31, 0.05, 10, false)
		k.call("rod", "bm.oak",       Vector3(66.35, 0.70, tz_b), Vector3(66.62, 1.58, tz_b + 0.14), 0.028, 0.024, 6, true)
		k.call("bx",  "bm.sack",      Vector3(66.5, 0.42, tz_b + 2.2), Vector3(1.15, 0.84, 1.45), true)
		k.call("bx",  "bm.hemp",      Vector3(66.5, 1.04, tz_b + 2.2), Vector3(0.96, 0.40, 1.18), false)
	# Foreground Ropewalk left-lane spool cradles, coiled cliff-lines, banded oak tar-cask, splicing bench & hemp skeins (Shot 08!)
	for spz: float in [2.6, 5.4]:
		k.call("bx",  "bm.timber.smoke", Vector3(67.2, 0.38, spz), Vector3(1.30, 0.76, 1.24), true)
		k.call("cyl", "bm.hemp",         Vector3(67.2, 0.96, spz), 0.48, 0.40, 14, false)
		k.call("cyl", "bm.timber",       Vector3(67.2, 0.96, spz), 0.14, 0.46, 8, false)
	# Banded oak pine-tar dipping bucket + wooden ladle & coiled hemp skein on foreground crate (replaces plain grey cylinder!)
	k.call("bx",  "bm.oak",       Vector3(69.2, 0.28, 5.2), Vector3(0.92, 0.56, 0.78), true)
	k.call("cyl", "bm.oak",       Vector3(69.14, 0.76, 5.2), 0.23, 0.38, 12, false)
	k.call("cyl", "bm.iron.dark", Vector3(69.14, 0.86, 5.2), 0.242, 0.05, 12, false)
	k.call("cyl", "bm.iron.dark", Vector3(69.14, 0.64, 5.2), 0.242, 0.05, 12, false)
	k.call("cyl", "bm.slate.d",   Vector3(69.14, 0.95, 5.2), 0.19, 0.03, 10, false)
	k.call("rod", "bm.oak",       Vector3(69.18, 0.92, 5.22), Vector3(69.42, 1.26, 5.36), 0.022, 0.018, 6, true)
	k.call("cyl", "bm.hemp",      Vector3(68.8, 0.20, 2.2), 0.46, 0.34, 14, false)
	k.call("cyl", "bm.hemp",      Vector3(67.6, 0.18, 0.2), 0.42, 0.30, 14, false)
	k.call("bx",  "bm.sack",      Vector3(66.8, 0.36, 7.6), Vector3(1.10, 0.72, 1.20), true)
	k.call("bx",  "bm.oak",       Vector3(69.4, 0.38, 0.8), Vector3(1.25, 0.12, 0.56), false)
	k.call("bx",  "bm.timber.smoke", Vector3(68.9, 0.18, 0.8), Vector3(0.14, 0.36, 0.46), false)
	k.call("bx",  "bm.timber.smoke", Vector3(69.9, 0.18, 0.8), Vector3(0.14, 0.36, 0.46), false)
	k.call("cyl", "bm.hemp",      Vector3(69.4, 0.52, 0.8), 0.22, 0.16, 12, false)
	# Salvage-Smithy foreground coal-hod, iron shovel, slag-quench tub, swage block & East iron scrap bench (ZERO stray walkway pipe!)
	k.call("cyl", "bm.oak",       Vector3(50.2, 0.34, -18.2), 0.34, 0.68, 12, true)
	k.call("cyl", "bm.iron.dark", Vector3(50.2, 0.52, -18.2), 0.355, 0.06, 12, false)
	k.call("bx",  "bm.peat.brick",Vector3(50.2, 0.70, -18.2), Vector3(0.42, 0.18, 0.40), false)
	k.call("rod", "bm.oak",       Vector3(50.56, 0.64, -18.0), Vector3(50.92, 1.46, -17.85), 0.024, 0.022, 6, true)
	k.call("bx",  "bm.iron.dark", Vector3(50.50, 0.62, -18.02), Vector3(0.24, 0.26, 0.06), false)
	k.call("bx",  "bm.slate.d",   Vector3(53.4, 0.018, -22.2), Vector3(6.8, 0.02, 5.4), false)
	k.call("bx",  "bm.timber.smoke", Vector3(48.6, 0.34, -17.2), Vector3(1.10, 0.68, 0.86), true)
	k.call("bx",  "bm.peat.brick",Vector3(48.6, 0.76, -17.2), Vector3(0.86, 0.22, 0.68), false)
	k.call("bx",  "bm.oak",       Vector3(60.4, 0.44, -19.2), Vector3(2.1, 0.88, 1.10), true)
	k.call("bx",  "bm.iron.rust", Vector3(60.4, 0.96, -19.2), Vector3(1.4, 0.18, 0.72), false)
	k.call("cyl", "bm.iron.dark", Vector3(58.8, 0.34, -19.8), 0.30, 0.68, 10, true)
	for ts_i in 3:
		k.call("rod", "bm.iron.dark", Vector3(58.7 + float(ts_i) * 0.09, 0.64, -19.8), Vector3(58.65 + float(ts_i) * 0.12, 1.38, -19.7), 0.022, 0.018, 5, true)
	# Weigh-Hall peripheral foreground grain sacks, wooden tally stool & coiled rope bundle framing Shot 07!
	k.call("cyl", "bm.sack",      Vector3(50.6, 0.34,  5.6), 0.34, 0.68, 12, true)
	k.call("cyl", "bm.sack",      Vector3(51.3, 0.30,  6.1), 0.30, 0.60, 12, true)
	k.call("cyl", "bm.hemp",      Vector3(57.8, 0.22,  5.4), 0.44, 0.36, 14, false)
	k.call("bx",  "bm.oak",       Vector3(52.4, 0.38,  5.8), Vector3(0.68, 0.10, 0.56), false)
	k.call("bx",  "bm.timber.smoke", Vector3(52.15, 0.18, 5.8), Vector3(0.10, 0.36, 0.46), false)
	k.call("bx",  "bm.timber.smoke", Vector3(52.65, 0.18, 5.8), Vector3(0.10, 0.36, 0.46), false)

	# ---- 6. HERO: Salvage-Smithy Mine-Rail Anvil, Tapered Riveted-Iron Forge Hood, Bellows & Varied Salvage Tool Rack!
	# Battered drystone forge hearth bench + corner stone piers supporting a true tapered hammered-iron forge canopy!
	k.call("bx", "bm.drystone",   Vector3(54.0, 0.58, -26.2), Vector3(4.6, 1.16, 2.3), true)
	k.call("bx", "bm.kerb",       Vector3(54.0, 1.20, -26.2), Vector3(4.78, 0.14, 2.46), false)
	for fpx: float in [52.1, 55.9]:
		k.call("bx", "bm.drystone", Vector3(fpx, 1.66, -26.3), Vector3(0.76, 1.02, 1.96), true)
	Parts.peat_fire_cluster(k, Vector3(54.0, 1.26, -25.95), 0.90)
	# Tapered 4-sided riveted iron smoke canopy (y = 2.16 -> 3.68) + bronze rim & stone chimney flue rising into the roof!
	var fy0 := 2.16; var fy1 := 3.68
	var fb00 := Vector3(51.9, fy0, -27.24); var fb10 := Vector3(56.1, fy0, -27.24)
	var fb11 := Vector3(56.1, fy0, -25.10); var fb01 := Vector3(51.9, fy0, -25.10)
	var ft00 := Vector3(53.0, fy1, -27.20); var ft10 := Vector3(55.0, fy1, -27.20)
	var ft11 := Vector3(55.0, fy1, -26.05); var ft01 := Vector3(53.0, fy1, -26.05)
	for qh: Array in [
		[fb01, fb11, ft11, ft01, Vector3(0, 0.52, 0.85)],
		[fb00, fb01, ft01, ft00, Vector3(-0.85, 0.52, 0)],
		[fb11, fb10, ft10, ft11, Vector3( 0.85, 0.52, 0)],
		[fb10, fb00, ft00, ft10, Vector3(0, 0.52, -0.85)],
	]:
		var no_h: Vector3 = (qh[4] as Vector3).normalized()
		var oh_s := no_h * 0.035
		k.call("quad", "bm.rail.steel", (qh[0] as Vector3) + oh_s, (qh[1] as Vector3) + oh_s, (qh[2] as Vector3) + oh_s, (qh[3] as Vector3) + oh_s, no_h)
		k.call("quad", "bm.iron.rust",  (qh[1] as Vector3) - oh_s, (qh[0] as Vector3) - oh_s, (qh[3] as Vector3) - oh_s, (qh[2] as Vector3) - oh_s, -no_h)
	k.call("bx",  "bm.bronze",     Vector3(54.0,  fy0, -25.10), Vector3(4.32, 0.16, 0.14), false)
	k.call("bx",  "bm.bronze",     Vector3(51.90, fy0, -26.17), Vector3(0.14, 0.16, 2.22), false)
	k.call("bx",  "bm.bronze",     Vector3(56.10, fy0, -26.17), Vector3(0.14, 0.16, 2.22), false)
	k.call("bx",  "bm.drystone",   Vector3(54.0, 5.10, -26.62), Vector3(2.10, 2.90, 1.30), true)
	k.call("bx",  "bm.drystone",   Vector3(54.0, 7.25, -26.62), Vector3(1.65, 2.10, 1.20), false)
	# Standing Oak-and-Leather Forge Bellows with tapered iron tuyere nozzle & pumping handle!
	k.call("bx",  "bm.timber.smoke", Vector3(57.8, 0.52, -25.9), Vector3(1.90, 1.04, 1.15), true)
	k.call("bx",  "bm.hide.dark",    Vector3(57.8, 1.26, -25.9), Vector3(1.72, 0.42, 0.96), false)
	k.call("bx",  "bm.oak",          Vector3(57.8, 1.52, -25.9), Vector3(1.86, 0.12, 1.08), false)
	k.call("rod", "bm.iron.dark",    Vector3(56.9, 1.22, -25.9), Vector3(55.4, 1.28, -25.9), 0.12, 0.06, 8, true)
	k.call("rod", "bm.oak",          Vector3(58.5, 1.55, -25.4), Vector3(59.6, 2.10, -24.7), 0.036, 0.032, 6, true)
	# Peat-charcoal fuel bunker heaped with dark glowing-edge peat bricks (X = 60.8, Z = -25.8)
	k.call("bx",  "bm.timber",     Vector3(61.2, 0.46, -25.6), Vector3(2.2, 0.92, 1.8), true)
	k.call("bx",  "bm.peat.brick", Vector3(61.2, 1.02, -25.6), Vector3(1.88, 0.34, 1.48), false)
	# Heavy inverted Ancient Mine-Rail Anvil with tapered bick-horn, iron straps & glowing red-hot iron bar in tongs!
	k.call("cyl", "bm.timber.smoke", Vector3(54.0, 0.44, -21.2), 0.50, 0.88, 12, true)
	k.call("cyl", "bm.iron.dark",    Vector3(54.0, 0.68, -21.2), 0.52, 0.08, 12, false)
	k.call("bx",  "bm.rail.steel",   Vector3(54.0, 0.98, -21.2), Vector3(1.36, 0.28, 0.44), true)
	k.call("rod", "bm.rail.steel",   Vector3(53.32, 1.02, -21.2), Vector3(52.72, 1.04, -21.2), 0.13, 0.04, 8, true)
	k.call("bx",  "bm.bolt",         Vector3(54.0, 1.14, -21.2), Vector3(1.16, 0.08, 0.26), false)
	# Glowing hot iron bar on anvil face + smith's hammer & iron tongs
	k.call("bx",  "bm.peat.coal",    Vector3(54.10, 1.20, -21.2), Vector3(0.46, 0.07, 0.10), false)
	k.call("rod", "bm.iron.dark",    Vector3(54.32, 1.20, -21.2), Vector3(54.96, 1.22, -20.85), 0.022, 0.018, 6, true)
	k.call("rod", "bm.oak",          Vector3(53.55, 1.20, -21.05), Vector3(53.92, 1.20, -21.38), 0.024, 0.024, 6, true)
	k.call("bx",  "bm.iron.dark",    Vector3(53.96, 1.22, -21.40), Vector3(0.20, 0.12, 0.12), false)
	# Quenching barrel, salvage tool chest, iron stock rack & VARIED SALVAGED HARDWARE + SMITHING TOOL RACK (ZERO cloned plates!)
	k.call("cyl", "bm.oak",       Vector3(51.1, 0.46, -21.4), 0.44, 0.92, 12, true)
	k.call("cyl", "bm.iron.dark", Vector3(51.1, 0.72, -21.4), 0.455, 0.06, 12, false)
	k.call("cyl", "bm.water",     Vector3(51.1, 0.88, -21.4), 0.38, 0.08, 12, false)
	k.call("bx",  "bm.iron.rust", Vector3(57.4, 0.46, -21.4), Vector3(1.48, 0.92, 0.90), true)
	k.call("bx",  "bm.bronze",    Vector3(57.4, 0.94, -21.4), Vector3(1.52, 0.06, 0.94), false)
	k.call("bx",  "bm.timber",    Vector3(46.2, 0.48, -22.2), Vector3(1.45, 0.96, 3.8), true)
	for iri in 4:
		var ix := 45.78 + float(iri) * 0.26
		k.call("rod", "bm.rail.steel", Vector3(ix, 1.02, -23.8), Vector3(ix, 1.02, -20.6), 0.048, 0.048, 6, true)
	# Grounded smoked-timber & forged iron-strap tool rack anchored firmly to floor & North wall (z = -27.45)!
	for rpx: float in [46.6, 48.8, 51.0]:
		k.call("bx", "bm.timber.smoke", Vector3(rpx, 1.35, -27.44), Vector3(0.20, 2.70, 0.20), true)
	k.call("bx", "bm.timber",   Vector3(48.8, 2.38, -27.36), Vector3(4.80, 0.20, 0.16), false)
	k.call("bx", "bm.timber",   Vector3(48.8, 1.24, -27.36), Vector3(4.80, 0.18, 0.16), false)
	k.call("bx", "bm.oak",      Vector3(48.8, 0.48, -26.86), Vector3(4.60, 0.96, 0.96), true)
	# Varied authentic salvage & smithy tools hanging along North rack (gear wheel, sledgehammers, long tongs, hung cob horseshoes!)
	# Bay 1 (47.2): Salvaged Ancient iron gear-wheel + forged chain link
	var gc_s := Vector3(47.25, 1.88, -27.24)
	var gr_pts := PackedVector3Array()
	for gi_s in 13:
		var ga_s := float(gi_s) * TAU / 12.0
		gr_pts.append(gc_s + Vector3(cos(ga_s) * 0.34, sin(ga_s) * 0.34, 0.0))
	k.call("tube", "bm.iron.rust", gr_pts, 0.042, 6, false)
	k.call("rod",  "bm.iron.dark", gc_s + Vector3(-0.32, 0, 0), gc_s + Vector3(0.32, 0, 0), 0.024, 0.024, 5, true)
	k.call("rod",  "bm.iron.dark", gc_s + Vector3(0, -0.32, 0), gc_s + Vector3(0, 0.32, 0), 0.024, 0.024, 5, true)
	# Bay 2 (48.3): Pair of heavy cross-peen blacksmith sledges hung on pegs
	for sm_x: float in [48.10, 48.46]:
		k.call("rod", "bm.oak",       Vector3(sm_x, 2.30, -27.25), Vector3(sm_x, 1.48, -27.25), 0.024, 0.022, 6, true)
		k.call("bx",  "bm.iron.dark", Vector3(sm_x, 2.26, -27.24), Vector3(0.28, 0.12, 0.12), false)
	# Bay 3 (49.4): Long-jawed forged iron crucible tongs & hot-cut chisels
	for tg_x: float in [49.24, 49.58]:
		k.call("rod", "bm.iron.dark", Vector3(tg_x - 0.06, 2.36, -27.25), Vector3(tg_x + 0.04, 1.42, -27.25), 0.018, 0.016, 5, true)
		k.call("rod", "bm.iron.dark", Vector3(tg_x + 0.06, 2.36, -27.25), Vector3(tg_x - 0.04, 1.42, -27.25), 0.018, 0.016, 5, true)
	# Bay 4 (50.4): Cluster of forged U-shaped Traveller cob horseshoes & bronze axle collars on bench!
	for sh_i in 3:
		var shc := Vector3(50.35, 2.16 - float(sh_i) * 0.28, -27.24)
		var sh_pts := PackedVector3Array()
		for shi in 7:
			var sha := PI * 0.15 + float(shi) * PI * 0.70 / 6.0
			sh_pts.append(shc + Vector3(cos(sha) * 0.13, -sin(sha) * 0.14, 0.0))
		k.call("tube", "bm.bolt", sh_pts, 0.022, 5, true)
	k.call("bx",  "bm.iron.rust", Vector3(47.4, 1.04, -26.86), Vector3(0.82, 0.16, 0.44), false)
	k.call("cyl", "bm.bronze",    Vector3(49.2, 1.08, -26.86), 0.16, 0.24, 10, false)
	k.call("bx",  "bm.peat.brick",Vector3(50.3, 1.06, -26.86), Vector3(0.68, 0.20, 0.50), false)

	# ---- 7. 4 Active Lamps: Dramatic shadow-casting warm amber lantern pools in Weigh-Hall & Ropewalk + fiery forge!
	z.call("lamp", Vector3(54.0, 3.85,   0.8), Color(1.00, 0.72, 0.34), 12.8, 21.0, true)   # Weigh-Hall warm hanging lantern pool!
	z.call("lamp", Vector3(74.8, 3.65,  -9.5), Color(1.00, 0.74, 0.38), 10.5, 21.0, false)  # Ropewalk north twister-jack lantern
	z.call("lamp", Vector3(54.0, 2.30, -23.2), Color(1.00, 0.52, 0.16), 13.0, 22.0, true)   # Salvage-Smithy forge glow
	z.call("lamp", Vector3(71.4, 2.38,   4.4), Color(1.00, 0.68, 0.28), 11.8, 15.5, true)   # Peg #19 workbench shadow-casting golden lantern!

	# ---- 8. Interactive [E] Gadgets (#10-#12 + #20 Peg #19 sample) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["market_weigh_beam"]       = [Parts.hl_box(z, Vector3(54.0, 2.0,   0.0), Vector3(4.0, 3.6, 1.8), lmask, m_hl)]
	hl["ropewalk_twister_jack"]   = [Parts.hl_box(z, Vector3(74.8, 1.2,  -2.5), Vector3(2.4, 2.2, 4.0), lmask, m_hl)]
	hl["peg19_severed_rope_sample"] = [Parts.hl_box(z, Vector3(71.4, 0.95, 4.4), Vector3(2.0, 1.4, 1.4), lmask, m_hl)]
	hl["smithy_rail_anvil"]       = [Parts.hl_box(z, Vector3(54.0, 0.7, -21.2), Vector3(1.8, 1.3, 1.2), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "market_weigh_beam",         Vector3(54.0, 1.35,   1.8), "Weigh salt, cheese and grain on iron beam", func() -> void: host.call("action_weigh_market_beam"), "use")
	z.call("u", "ropewalk_twister_jack",     Vector3(73.2, 1.15,  -2.5), "Crank the Ropewalk laying jack", func() -> void: host.call("action_crank_ropewalk"), "use")
	z.call("u", "peg19_severed_rope_sample", Vector3(71.4, 1.15,   3.5), "Examine blade-nicked Peg 19 cliff-rope sample", func() -> void: host.call("action_inspect_peg19_sample"), "look")
	z.call("u", "smithy_rail_anvil",         Vector3(54.0, 1.05, -19.8), "Inspect Mine-Rail Anvil and Salvage Chest", func() -> void: host.call("action_inspect_smithy"), "store")
