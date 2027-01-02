extends RefCounted
## ZONE 4: bm_heads_house — TOWN HEAD'S HOUSE, PEACE-ACCORD ARCHIVE & UPPER LOOKOUT PORCH (0.0 / +3.6 m).
##   - Ground floor (0.0 m): Town Head's Hearth Parlor (peat hearth, hospitality table, horn-helmet rack)
##     + Rear Peace-Accord Tally Room (10% Blaktol tally box, Rising-8 warnings, Deeds Wall!)
##   - East Wing (X[+14..+28]): Town Granary packed with frostoat grain sacks & switchback timber stair
##     climbing cleanly from 0.0 m up to +3.6 m Upper Lookout Porch!
##   - Upper +3.6 m Lookout Porch: open timber balustrade facing South (+Z) commanding the entire Truce Square!
##   - Sliced cleanly across X=0.0 for Shot 20 N-S Cross Section!
##   - 3 active lamps (Parlor peat hearth, Peace-Accord lamp, Granary/Stair lantern).

const Parts := preload("res://blakhed_meeting/bm_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Ground Floors (y = 0.0, split across X = 0.0 for Shot 20 N-S Section!) & Poché
	for qx: Array in [[-14.0, -0.02], [0.02, 14.0]]:
		var cx := (float(qx[0]) + float(qx[1])) * 0.5
		var sx := float(qx[1]) - float(qx[0])
		k.call("bx", "bm.slate", Vector3(cx, -0.25, -52.0), Vector3(sx, 0.50, 32.0), true)
		k.call("bx", "bm.poche", Vector3(cx, -2.65, -52.0), Vector3(sx - 0.08, 4.24, 31.8), false)
	k.call("bx", "bm.slate", Vector3(0.0, -0.25, -52.0), Vector3(0.12, 0.50, 31.9), true)
	# East Granary & Stair Wing X[+14..+28], Z[-56..-36]
	k.call("bx", "bm.flag",  Vector3(21.0, -0.25, -46.0), Vector3(14.0, 0.50, 20.0), true)
	k.call("bx", "bm.poche", Vector3(21.0, -2.65, -46.0), Vector3(13.8, 4.24, 19.8), false)

	# ---- 2. Drystone Walls & Openings
	# South Front Facade onto Truce Square (z = -36.0; stops at 3.55 m cleanly under +3.60 m timber porch deck!)
	k.call("wall", "bm.drystone", Vector3(-14.0, 0.0, -36.0), Vector3(14.0, 0.0, -36.0), 3.55, 0.72, [
		{"u": 14.0, "w": 3.6, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(0.0, 3.01, -36.0), Vector3(4.8, 0.36, 0.88), false)
	# Tall sloped battered exterior drystone masonry flanking the Truce Square front facade!
	k.call("battered_plinth", "bm.drystone", Vector3(-13.5, 0.0, -35.64), Vector3(-2.1, 0.0, -35.64), Vector3(0, 0, 1), 2.65, 0.62, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(  2.1, 0.0, -35.64), Vector3(13.5, 0.0, -35.64), Vector3(0, 0, 1), 2.65, 0.62, 0.08)
	k.call("wall", "bm.drystone", Vector3(14.0, 0.0, -36.0), Vector3(28.0, 0.0, -36.0), 6.8, 0.72, [
		{"u": 7.0, "w": 3.2, "y": -0.02, "h": 3.02, "orders": 1, "head": "flat"},
	])
	k.call("battered_plinth", "bm.drystone", Vector3(14.5, 0.0, -35.64), Vector3(19.0, 0.0, -35.64), Vector3(0, 0, 1), 2.65, 0.62, 0.08)
	k.call("battered_plinth", "bm.drystone", Vector3(23.0, 0.0, -35.64), Vector3(27.5, 0.0, -35.64), Vector3(0, 0, 1), 2.65, 0.62, 0.08)
	# Framed shuttered casement windows on South Parlor facade (both interior & exterior faces -> warm daylight feel!)
	for wx_h: float in [-8.2, 8.2]:
		for wside: float in [-35.56, -36.44]:
			k.call("bx", "bm.timber.smoke", Vector3(wx_h, 1.78, wside), Vector3(1.86, 1.34, 0.14), false)
			k.call("bx", "bm.parch",        Vector3(wx_h, 1.78, wside + (0.04 if wside > -36.0 else -0.04)), Vector3(1.48, 1.02, 0.05), false)
			k.call("bx", "bm.timber",       Vector3(wx_h, 1.78, wside + (0.07 if wside > -36.0 else -0.07)), Vector3(0.08, 1.06, 0.04), false)
			k.call("bx", "bm.timber",       Vector3(wx_h, 1.78, wside + (0.07 if wside > -36.0 else -0.07)), Vector3(1.52, 0.08, 0.04), false)
			k.call("bx", "bm.oak",          Vector3(wx_h - 1.20, 1.78, wside + (0.03 if wside > -36.0 else -0.03)), Vector3(0.52, 1.30, 0.08), false)
			k.call("bx", "bm.oak",          Vector3(wx_h + 1.20, 1.78, wside + (0.03 if wside > -36.0 else -0.03)), Vector3(0.52, 1.30, 0.08), false)
	# Parlor-to-Archive Divider (z = -52.0, X[-14..+14], wide 4.6 m framed arch revealing the 10% Blaktol Compact Wall clearly in Shot 10!)
	k.call("wall", "bm.drystone", Vector3(-14.0, 0.0, -52.0), Vector3(14.0, 0.0, -52.0), 7.0, 0.68, [
		{"u": 14.0, "w": 4.6, "y": -0.02, "h": 2.92, "orders": 1, "head": "flat"},
	])
	k.call("bx", "bm.rail.steel", Vector3(0.0, 3.08, -52.0), Vector3(5.6, 0.28, 0.84), false)
	k.call("bx", "bm.slate.d",    Vector3(-2.46, 1.46, -52.0), Vector3(0.36, 2.92, 0.78), true)
	k.call("bx", "bm.slate.d",    Vector3( 2.46, 1.46, -52.0), Vector3(0.36, 2.92, 0.78), true)
	# Parlor/Porch to East Granary/Stair Divider (x = +14.0, Z[-56..-36], openings at y=0.0 AND y=+3.6!)
	k.call("wall", "bm.drystone", Vector3(14.0, 0.0, -56.0), Vector3(14.0, 0.0, -36.0), 6.8, 0.66, [
		{"u": 12.0, "w": 2.8, "y": -0.02, "h": 2.82, "orders": 1, "head": "flat"},
		{"u": 12.0, "w": 2.6, "y":  3.56, "h": 2.86, "orders": 1, "head": "flat"},
	])
	# Outer Perimeter Walls of Head's House, Archive & Granary
	k.call("wall", "bm.drystone", Vector3(-14.0, 0.0, -68.0), Vector3(-14.0, 0.0, -36.0), 7.0, 0.74)
	k.call("wall", "bm.drystone", Vector3(-14.0, 0.0, -68.0), Vector3( 14.0, 0.0, -68.0), 4.4, 0.74)
	k.call("wall", "bm.drystone", Vector3( 14.0, 0.0, -68.0), Vector3( 14.0, 0.0, -56.0), 4.4, 0.72)
	k.call("wall", "bm.drystone", Vector3( 14.0, 0.0, -56.0), Vector3( 28.0, 0.0, -56.0), 6.8, 0.72)
	k.call("wall", "bm.drystone", Vector3( 28.0, 0.0, -56.0), Vector3( 28.0, 0.0, -36.0), 6.8, 0.74)
	# Section poché core inside z=-68 north wall (solid in Shot 20!)
	k.call("bx", "bm.poche", Vector3(0.14, 2.20, -68.0), Vector3(0.24, 4.30, 0.54), false)

	# ---- 3. Upper +3.6 m Lookout Porch Deck Slab (y = 3.10..3.60 m, 0.50 m slab, split at X=0.0!)
	for qx: Array in [[-14.0, -0.02], [0.02, 14.0]]:
		var cx := (float(qx[0]) + float(qx[1])) * 0.5
		var sx := float(qx[1]) - float(qx[0])
		k.call("bx", "bm.timber.smoke", Vector3(cx, 3.35, -44.0), Vector3(sx, 0.50, 16.0), true)
	k.call("bx", "bm.timber.smoke", Vector3(0.0, 3.35, -44.0), Vector3(0.12, 0.50, 15.9), true)
	# Open South Lookout Timber Balustrade & Porch Posts overlooking Truce Square!
	k.call("bx", "bm.timber", Vector3(0.0, 4.14, -36.20), Vector3(27.4, 1.08, 0.24), true)
	k.call("bx", "bm.oak",    Vector3(0.0, 4.70, -36.20), Vector3(27.6, 0.14, 0.36), false)
	for px: float in [-13.4, -6.8, 0.0, 6.8, 13.4]:
		k.call("bx", "bm.timber.smoke", Vector3(px, 5.30, -36.20), Vector3(0.32, 3.40, 0.32), true)
		if px != 0.0:
			k.call("rod", "bm.timber", Vector3(px, 6.10, -36.20), Vector3(px + (0.85 if px < 0 else -0.85), 6.88, -36.20), 0.09, 0.09, 6, true)
	# Upper Lookout Porch (+3.6 m) Lived-in Watch Furnishings (visible cleanly in Shot 20 N-S Section!)
	k.call("bx", "bm.oak", Vector3(-6.0, 4.06, -40.0), Vector3(3.4, 0.14, 0.62), true)
	k.call("bx", "bm.drystone", Vector3(-7.2, 3.82, -40.0), Vector3(0.32, 0.48, 0.54), true)
	k.call("bx", "bm.drystone", Vector3(-4.8, 3.82, -40.0), Vector3(0.32, 0.48, 0.54), true)
	# Watch-Captain's map table, lookout brazier tripod, wool rug & stacked signal banners on Upper Porch!
	k.call("bx",  "bm.wool.red",     Vector3( 3.6, 3.62, -43.2), Vector3(5.4, 0.03, 4.2), false)
	k.call("bx",  "bm.oak",          Vector3( 3.6, 4.44, -43.2), Vector3(2.8, 0.12, 1.35), true)
	k.call("bx",  "bm.timber.smoke", Vector3( 2.4, 4.00, -43.2), Vector3(0.22, 0.82, 1.05), true)
	k.call("bx",  "bm.timber.smoke", Vector3( 4.8, 4.00, -43.2), Vector3(0.22, 0.82, 1.05), true)
	k.call("bx",  "bm.parch",        Vector3( 3.6, 4.53, -43.2), Vector3(1.15, 0.04, 0.76), false)
	k.call("cyl", "bm.bronze",       Vector3( 4.5, 4.66, -43.0), 0.14, 0.30, 10, false)
	k.call("cyl", "bm.iron.dark",    Vector3( 4.8, 4.16, -39.2), 0.38, 1.10, 10, true)
	k.call("cyl", "bm.peat.coal",    Vector3( 4.8, 4.72, -39.2), 0.30, 0.12, 8, false)
	k.call("bx",  "bm.timber",       Vector3( 3.2, 4.10, -49.8), Vector3(4.2, 1.00, 1.10), true)
	k.call("bx",  "bm.wool.ochre",   Vector3( 2.2, 4.82, -49.8), Vector3(1.2, 0.42, 0.82), false)
	k.call("bx",  "bm.wool.teal",    Vector3( 4.2, 4.82, -49.8), Vector3(1.2, 0.42, 0.82), false)
	Parts.pictogram_raised_palms(k, Vector3(0.0, 5.90, -36.05), Vector3(0, 0, 1), 1.05)

	# Clean 19-degree Switchback Timber Stair inside East Granary climbing 0.0 m -> +3.6 m onto Lookout Porch + Handrails!
	k.call("stair_flight", "bm.oak", Vector3(20.6, 0.00, -54.2), Vector3(20.6, 1.80, -49.05), 2.4, 11)
	k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(19.22, 0.00, -54.2), Vector3(19.22, 1.80, -49.05), 0.96, 4)
	k.call("bx", "bm.timber.smoke", Vector3(20.7, 1.62, -45.9), Vector3(2.6, 0.36, 6.2), true)
	k.call("bx", "bm.drystone",     Vector3(20.7, 0.78, -45.9), Vector3(2.0, 1.56, 5.4), true)
	k.call("stair_flight", "bm.oak", Vector3(19.38, 1.80, -44.0), Vector3(14.36, 3.58, -44.0), 2.2, 11)
	k.call("stair_rail", "bm.timber.smoke", "bm.oak", Vector3(19.38, 1.80, -42.72), Vector3(14.36, 3.58, -42.72), 0.96, 4)
	k.call("bx", "bm.timber.smoke", Vector3(13.98, 3.42, -44.0), Vector3(0.72, 0.36, 2.5), true)
	k.call("bx", "bm.timber.smoke", Vector3(17.0, 1.25, -42.3), Vector3(4.2, 2.50, 0.34), true)

	# ---- 4. Boulder-Weighted Turf Gable Roofs (gale-cables strictly on TRUE EXTERIOR walls -> 0 cables in Parlor/Porch!)
	k.call("gable_turf_roof", "bm.turf.moss", "bm.timber.smoke", "bm.drystone",
		-14.0, 14.0, -52.0, -36.0, 6.95, 9.20, false, 0.85, false, 0, 0.0, 0, true)
	k.call("gable_turf_roof", "bm.turf", "bm.timber.smoke", "bm.drystone",
		-14.0, 14.0, -68.0, -52.0, 4.35, 6.35, false, 0.0,  true, 3, 0.0, 1, true)
	k.call("gable_turf_roof", "bm.turf", "bm.timber.smoke", "bm.drystone",
		 14.0, 28.0, -56.0, -36.0, 6.75, 8.60, true,  0.0,  true, 3, 0.0, 2, false)

	# ---- 5. Interiors: Richly Coffered Hearth Parlor, Recessed Stone Fireplace, Hanging Wrought-Iron Council Lanterns & 10% Blaktol Archive!
	# Exposed heavy peat-smoked timber coffered ceiling beams, longitudinal joists & diagonal knee-braces (ZERO flat plank box!)
	for bxz: float in [-49.2, -45.6, -42.0, -38.4]:
		k.call("bx", "bm.timber.smoke", Vector3(0.0, 2.94, bxz), Vector3(26.8, 0.28, 0.30), false)
		k.call("bx", "bm.timber.smoke", Vector3(13.45, 1.50, bxz), Vector3(0.28, 3.00, 0.28), true)
		k.call("rod", "bm.timber",      Vector3(13.38, 2.15, bxz), Vector3(12.25, 2.92, bxz), 0.085, 0.085, 6, true)
	for bxx: float in [-9.6, -4.8, 0.0, 4.8, 9.6]:
		k.call("bx", "bm.timber", Vector3(bxx, 3.02, -44.0), Vector3(0.20, 0.18, 15.6), false)
	# Visible suspended wrought-iron glowing tallow council ring-lanterns motivating the warm Parlor & Blaktol Archive lighting!
	for lpos_h: Vector3 in [Vector3(-4.6, 2.40, -44.0), Vector3(0.0, 2.44, -48.6), Vector3(0.0, 3.10, -56.4)]:
		var top_lh := 3.05 if lpos_h.z > -52.0 else 4.25
		k.call("rod", "bm.iron.dark", Vector3(lpos_h.x, top_lh, lpos_h.z), lpos_h + Vector3(0, 0.32, 0), 0.022, 0.022, 6, true)
		k.call("cyl", "bm.iron.dark", lpos_h + Vector3(0, 0.28, 0), 0.36, 0.06, 12, false)
		k.call("cyl", "bm.bronze",    lpos_h + Vector3(0, 0.14, 0), 0.38, 0.05, 12, false)
		k.call("cyl", "bm.tallow",    lpos_h + Vector3(0, 0.08, 0), 0.16, 0.28, 10, false)
		k.call("cyl", "bm.iron.dark", lpos_h + Vector3(0, -0.08, 0), 0.24, 0.06, 10, false)
		for lsi in 4:
			var la_h := float(lsi) * PI * 0.5
			var loff := Vector3(cos(la_h) * 0.32, 0.0, sin(la_h) * 0.32)
			k.call("rod", "bm.iron.dark", lpos_h + loff + Vector3(0, 0.16, 0), lpos_h + Vector3(0, 0.34, 0), 0.015, 0.015, 5, true)
	# TRUE RECESSED BATTERED DRYSTONE FIREPLACE, IRON KETTLE CRANE & RISING STONE CHIMNEY STACK (West Wall x = -12.9, z = -44.0!)
	k.call("bx", "bm.slate.d",  Vector3(-13.42, 1.05, -44.0), Vector3(0.40, 2.10, 2.80), true)  # Soot-blackened fireback
	k.call("bx", "bm.drystone", Vector3(-12.62, 1.02, -45.82), Vector3(1.90, 2.04, 1.05), true)  # North stone jamb pier
	k.call("bx", "bm.drystone", Vector3(-12.62, 1.02, -42.18), Vector3(1.90, 2.04, 1.05), true)  # South stone jamb pier
	k.call("bx", "bm.kerb",     Vector3(-12.15, 0.16, -44.0), Vector3(2.35, 0.26, 4.70), true)   # Stepped hearth stone (bottom +0.03 -> 0 coplanar!)
	k.call("bx", "bm.oak",      Vector3(-11.88, 2.02, -44.0), Vector3(0.56, 0.22, 4.86), false)  # Heavy oak mantel beam
	# Tapered drystone chimney breast rising cleanly through the Parlor ceiling & exterior turf roof!
	k.call("bx", "bm.drystone", Vector3(-12.82, 2.60, -44.0), Vector3(1.62, 1.16, 3.60), true)
	k.call("bx", "bm.drystone", Vector3(-12.92, 6.90, -44.0), Vector3(1.42, 6.80, 2.40), true)   # Chimney breast up through Porch & roof!
	k.call("bx", "bm.kerb",     Vector3(-12.92, 10.42, -44.0), Vector3(1.68, 0.24, 2.68), false) # Slate chimney cap above roof ridge!
	# Mantel shelf decor: pewter candlesticks, bronze jug & carved wooden bowl
	k.call("cyl", "bm.tin",    Vector3(-11.85, 2.26, -45.6), 0.08, 0.26, 8, false)
	k.call("cyl", "bm.bronze", Vector3(-11.85, 2.30, -42.4), 0.12, 0.34, 10, false)
	k.call("cyl", "bm.oak",    Vector3(-11.85, 2.20, -44.0), 0.24, 0.14, 10, false)
	# Glowing recessed peat fire & forged iron swinging hearth crane holding a copper broth kettle!
	Parts.peat_fire_cluster(k, Vector3(-12.40, 0.28, -44.0), 0.84)
	k.call("rod", "bm.iron.dark", Vector3(-13.10, 1.52, -45.10), Vector3(-12.32, 1.52, -44.15), 0.032, 0.026, 6, true)
	k.call("rod", "bm.iron.dark", Vector3(-12.32, 1.52, -44.15), Vector3(-12.32, 1.02, -44.15), 0.022, 0.022, 5, true)
	k.call("cyl", "bm.copper",    Vector3(-12.32, 0.90, -44.15), 0.24, 0.28, 12, false)
	# Stacked peat fuel box beside fireplace & hanging iron poker rack
	k.call("bx",  "bm.timber",     Vector3(-12.2, 0.36, -47.4), Vector3(1.00, 0.72, 1.32), true)
	k.call("bx",  "bm.peat.brick", Vector3(-12.2, 0.80, -47.4), Vector3(0.76, 0.26, 0.98), false)
	# Woven red-wool council rug + central threshold runner linking Parlor to Archive arch (eliminates bare floor expanse!)
	k.call("bx", "bm.wool.red",   Vector3(-4.6, 0.025, -44.0), Vector3(8.4, 0.03, 5.8), false)
	k.call("bx", "bm.wool.ochre", Vector3(-4.6, 0.042, -44.0), Vector3(7.4, 0.015, 4.8), false)
	k.call("bx", "bm.wool.teal",  Vector3(-0.2, 0.024, -49.6), Vector3(2.8, 0.02, 4.8), false)
	k.call("bx", "bm.wool.ochre", Vector3(-0.2, 0.038, -49.6), Vector3(2.1, 0.015, 4.2), false)
	# Authentic 4-legged mortised oak council table with lower stretcher beam, carved Town Head's chair & council benches!
	k.call("bx", "bm.oak",          Vector3(-4.6, 0.80, -44.0), Vector3(3.8, 0.14, 1.56), true)
	k.call("bx", "bm.timber.smoke", Vector3(-4.6, 0.26, -44.0), Vector3(3.2, 0.12, 0.18), false)
	for cl_x: float in [-6.2, -3.0]:
		for cl_z: float in [-44.62, -43.38]:
			k.call("bx", "bm.timber.smoke", Vector3(cl_x, 0.39, cl_z), Vector3(0.18, 0.78, 0.18), true)
		k.call("bx", "bm.timber.smoke", Vector3(cl_x, 0.24, -44.0), Vector3(0.16, 0.12, 1.30), false)
	# High-back carved 4-legged Town Head's seat at West head of council table
	k.call("bx", "bm.timber.smoke", Vector3(-7.0, 0.46, -44.0), Vector3(0.66, 0.12, 0.68), true)
	for thx: float in [-7.26, -6.74]:
		for thz: float in [-44.26, -43.74]:
			k.call("bx", "bm.timber.smoke", Vector3(thx, 0.22, thz), Vector3(0.10, 0.44, 0.10), false)
	k.call("bx", "bm.timber.smoke", Vector3(-7.28, 0.96, -44.0), Vector3(0.14, 1.12, 0.66), true)
	k.call("bx", "bm.hide",         Vector3(-7.0, 0.54, -44.0), Vector3(0.56, 0.08, 0.58), false)
	# Tableware: bronze jugs, pewter cups, wax cheese wheel, birchbark tally sticks & wax-sealed parchment scroll!
	k.call("cyl", "bm.bronze",    Vector3(-5.4, 1.02, -44.2), 0.13, 0.32, 10, false)
	k.call("cyl", "bm.tin",       Vector3(-4.8, 0.96, -43.7), 0.075, 0.16, 8, false)
	k.call("cyl", "bm.tin",       Vector3(-3.5, 0.96, -43.8), 0.075, 0.16, 8, false)
	k.call("cyl", "bm.cheese",    Vector3(-3.8, 0.96, -44.3), 0.25, 0.18, 10, false)
	k.call("bx",  "bm.parch",     Vector3(-4.4, 0.89, -44.2), Vector3(0.72, 0.04, 0.52), false)
	k.call("cyl", "bm.chalk.red", Vector3(-4.2, 0.92, -44.0), 0.06, 0.03, 8, false)
	# 2 oak council benches flanking the council table (4 legs each!)
	for ch_z: float in [-45.5, -42.5]:
		k.call("bx", "bm.oak", Vector3(-4.6, 0.46, ch_z), Vector3(3.2, 0.12, 0.48), true)
		k.call("bx", "bm.timber.smoke", Vector3(-5.8, 0.22, ch_z), Vector3(0.20, 0.44, 0.42), true)
		k.call("bx", "bm.timber.smoke", Vector3(-3.4, 0.22, ch_z), Vector3(0.20, 0.44, 0.42), true)
	# Hospitality ale keg on timber cradle + carved round highland shield & peace-bound staves on North Parlor piers!
	k.call("bx",  "bm.timber.smoke", Vector3(-1.8, 0.22, -45.6), Vector3(0.92, 0.44, 0.72), true)
	k.call("rod", "bm.oak",          Vector3(-2.22, 0.62, -45.6), Vector3(-1.38, 0.62, -45.6), 0.28, 0.28, 12, true)
	k.call("cyl", "bm.bronze",       Vector3(-1.36, 0.54, -45.6), 0.04, 0.14, 8, false)
	for shx: float in [-3.4, 3.4]:
		k.call("cyl", "bm.timber.smoke", Vector3(shx, 1.98, -51.54), 0.44, 0.08, 12, false)
		k.call("cyl", "bm.bronze",       Vector3(shx, 1.98, -51.48), 0.14, 0.08, 10, false)
		k.call("rod", "bm.oak", Vector3(shx - 0.52, 1.56, -51.56), Vector3(shx + 0.52, 2.40, -51.56), 0.024, 0.024, 6, true)
		k.call("rod", "bm.oak", Vector3(shx + 0.52, 1.56, -51.56), Vector3(shx - 0.52, 2.40, -51.56), 0.024, 0.024, 6, true)
	# Lived-in East Parlor foreground dressing (woven teal runner, 4-legged oak reckoning desk, 4-legged reckoning chair & barrels!)
	k.call("bx",  "bm.wool.teal",  Vector3(4.6, 0.024, -44.2), Vector3(4.4, 0.02, 5.2), false)
	k.call("bx",  "bm.wool.ochre", Vector3(4.6, 0.040, -44.2), Vector3(3.4, 0.015, 4.2), false)
	k.call("bx",  "bm.oak",        Vector3(5.6, 0.84, -44.6), Vector3(2.2, 0.12, 1.16), true)
	for rdx: float in [4.7, 6.5]:
		for rdz: float in [-45.06, -44.14]:
			k.call("bx", "bm.timber.smoke", Vector3(rdx, 0.40, rdz), Vector3(0.14, 0.80, 0.14), true)
	k.call("bx",  "bm.parch",      Vector3(5.4, 0.92, -44.6), Vector3(0.84, 0.04, 0.62), false)
	k.call("cyl", "bm.bronze",     Vector3(6.2, 1.05, -44.4), 0.14, 0.30, 10, false)
	k.call("cyl", "bm.plank.pale", Vector3(4.8, 0.98, -44.7), 0.12, 0.34, 8, false)
	# Sculpted 4-legged oak reckoning chair with slatted backrest & red wool cushion (ZERO solid wooden cube!)
	k.call("bx",  "bm.oak",        Vector3(3.9, 0.46, -44.6), Vector3(0.56, 0.08, 0.54), true)
	k.call("bx",  "bm.wool.red",   Vector3(3.9, 0.52, -44.6), Vector3(0.46, 0.05, 0.44), false)
	for clx: float in [-0.22, 0.22]:
		for clz: float in [-0.22, 0.22]:
			k.call("bx", "bm.timber.smoke", Vector3(3.9 + clx, 0.22, -44.6 + clz), Vector3(0.08, 0.44, 0.08), false)
	k.call("bx",  "bm.timber.smoke", Vector3(3.64, 0.84, -44.82), Vector3(0.08, 0.72, 0.08), false)
	k.call("bx",  "bm.timber.smoke", Vector3(3.64, 0.84, -44.38), Vector3(0.08, 0.72, 0.08), false)
	k.call("bx",  "bm.oak",          Vector3(3.64, 1.04, -44.60), Vector3(0.07, 0.22, 0.52), false)
	k.call("cyl", "bm.oak",        Vector3(7.6, 0.45, -42.4), 0.38, 0.90, 10, true)
	k.call("cyl", "bm.iron.dark",  Vector3(7.6, 0.68, -42.4), 0.395, 0.06, 10, false)
	# Richly woven Fellgang clan wall tapestries with ochre borders & 3D pictograms flanking the North Parlor arch (ZERO blank red blocks!)
	for tx_p: float in [-7.2, 7.2]:
		var tmat := "bm.wool.red" if tx_p < 0 else "bm.wool.teal"
		k.call("bx", tmat,            Vector3(tx_p, 1.92, -51.58), Vector3(3.1, 1.96, 0.08), false)
		k.call("bx", "bm.wool.ochre", Vector3(tx_p, 2.74, -51.52), Vector3(2.9, 0.14, 0.04), false)
		k.call("bx", "bm.wool.ochre", Vector3(tx_p, 1.10, -51.52), Vector3(2.9, 0.14, 0.04), false)
		k.call("bx", "bm.timber",     Vector3(tx_p, 2.94, -51.52), Vector3(3.4, 0.14, 0.16), false)
		if tx_p < 0:
			Parts.pictogram_truce_ring(k, Vector3(tx_p, 1.88, -51.50), Vector3(0, 0, 1), 1.15)
		else:
			Parts.pictogram_raised_palms(k, Vector3(tx_p, 1.90, -51.50), Vector3(0, 0, 1), 0.96)
	# Authentic 4-legged oak hospitality sideboard with undershelf, copper kettles & folded wool cloths flanking doorway (ZERO legless cube!)
	k.call("bx",  "bm.oak",          Vector3(-7.2, 0.92, -50.6), Vector3(3.3, 0.12, 0.96), true)
	k.call("bx",  "bm.timber.smoke", Vector3(-7.2, 0.30, -50.6), Vector3(3.0, 0.08, 0.80), false)
	for sbx: float in [-8.66, -5.74]:
		for sbz: float in [-50.98, -50.22]:
			k.call("bx", "bm.timber.smoke", Vector3(sbx, 0.45, sbz), Vector3(0.14, 0.90, 0.14), true)
	k.call("cyl", "bm.copper",    Vector3(-8.0, 1.14, -50.6), 0.19, 0.32, 10, false)
	k.call("cyl", "bm.bronze",    Vector3(-6.4, 1.14, -50.6), 0.17, 0.28, 10, false)
	k.call("bx",  "bm.parch",     Vector3(-7.2, 1.02, -50.6), Vector3(0.70, 0.08, 0.48), false)
	k.call("bx",  "bm.wool.ochre",Vector3(-7.4, 0.44, -50.6), Vector3(1.10, 0.20, 0.62), false)
	# Horn-Helmet Stand & Iron-Banded Trade Ledger Chest on East side of Parlor
	k.call("cyl", "bm.timber",    Vector3(4.8, 0.86, -50.4), 0.12, 1.72, 8, true)
	k.call("cyl", "bm.iron.rust", Vector3(4.8, 1.76, -50.4), 0.23, 0.25, 10, false)
	k.call("rod", "bm.bone", Vector3(4.62, 1.78, -50.4), Vector3(4.26, 2.04, -50.4), 0.045, 0.018, 6, true)
	k.call("rod", "bm.bone", Vector3(4.98, 1.78, -50.4), Vector3(5.34, 2.04, -50.4), 0.045, 0.018, 6, true)
	k.call("bx",  "bm.oak",       Vector3(7.6, 0.44, -50.2), Vector3(1.8, 0.88, 0.98), true)
	k.call("bx",  "bm.iron.dark", Vector3(7.6, 0.44, -49.70), Vector3(1.84, 0.12, 0.08), false)

	# ---- HERO PEACE-ACCORD 10% BLAKTOL TALLY ROOM (Z[-68..-52]):
	# Authentic 4-legged oak reckoning table (ZERO legless cube!) framed cleanly through the wide 4.6 m North Parlor arch!
	k.call("bx", "bm.oak",          Vector3(0.0, 0.90, -56.4), Vector3(3.8, 0.12, 1.44), true)
	k.call("bx", "bm.timber.smoke", Vector3(0.0, 0.30, -56.4), Vector3(3.4, 0.08, 1.12), false)
	for atx: float in [-1.72, 1.72]:
		for atz: float in [-56.98, -55.82]:
			k.call("bx", "bm.timber.smoke", Vector3(atx, 0.45, atz), Vector3(0.16, 0.90, 0.16), true)
	k.call("bx", "bm.wool.ochre", Vector3(0.0, 0.98, -56.4), Vector3(2.0, 0.03, 1.48), false)
	k.call("bx", "bm.iron.dark",  Vector3(-0.35, 1.24, -56.4), Vector3(1.24, 0.48, 0.80), false)
	k.call("bx", "bm.bronze",     Vector3(-0.35, 1.50, -56.4), Vector3(1.28, 0.06, 0.84), false)
	k.call("bx", "bm.parch",      Vector3( 0.98, 1.02, -56.4), Vector3(0.86, 0.06, 0.62), false)
	k.call("cyl", "bm.chalk.red", Vector3( 1.15, 1.07, -56.2), 0.08, 0.04, 8, false)
	for sbi: float in [-1.45, 1.45]:
		k.call("cyl", "bm.plank.pale", Vector3(sbi, 1.08, -56.5), 0.15, 0.52, 8, false)
	# MONUMENTAL 10% BLAKTOL COMPACT SCREEN anchored on stone piers at z = -60.2 (bold 10-bar toll reckoning + crimson Rising-8 warning bars!)
	for p_bl: float in [-3.15, 3.15]:
		k.call("bx", "bm.drystone", Vector3(p_bl, 1.68, -60.30), Vector3(0.66, 3.36, 0.62), true)
	k.call("bx", "bm.timber.smoke", Vector3(0.0, 1.98, -60.28), Vector3(6.2, 2.38, 0.28), true)
	k.call("bx", "bm.slate.d",      Vector3(0.0, 1.98, -60.12), Vector3(5.6, 1.96, 0.10), false)
	k.call("bx", "bm.bronze",       Vector3(0.0, 3.04, -60.08), Vector3(5.8, 0.10, 0.14), false)
	k.call("bx", "bm.bronze",       Vector3(0.0, 0.92, -60.08), Vector3(5.8, 0.10, 0.14), false)
	for di in 10:
		var dx := -2.28 + float(di) * 0.49 + (0.14 if di == 9 else 0.0)
		var is_tenth := (di == 9)
		var dmat := "bm.chalk.red" if is_tenth else "bm.lime.white"
		if is_tenth:
			# Gold-ochre highlight frame boxing the single 1-of-10 Blaktol tenth-share bar!
			k.call("bx", "bm.lime.ochre", Vector3(dx, 1.98, -60.06), Vector3(0.42, 1.72, 0.06), false)
			k.call("bx", "bm.bronze",     Vector3(dx - 0.30, 1.98, -60.03), Vector3(0.06, 1.84, 0.08), false)
		k.call("bx", dmat, Vector3(dx, 1.98, -60.01), Vector3(0.24 if is_tenth else 0.20, 1.54, 0.10), false)
		for ni in 3:
			k.call("bx", "bm.lime.white" if is_tenth else "bm.lime.ochre", Vector3(dx, 1.52 + float(ni) * 0.44, -59.94), Vector3(0.24, 0.05, 0.04), false)
	# Rear archive shelving racks of split-oak tallies behind the screen & flanking West/East walls!
	for rx_a: float in [-8.5, 8.5]:
		k.call("bx", "bm.timber", Vector3(rx_a, 1.25, -62.0), Vector3(1.2, 2.50, 6.2), true)
		for sh_y: float in [0.75, 1.55, 2.25]:
			k.call("bx", "bm.plank.pale", Vector3(rx_a + (0.45 if rx_a < 0 else -0.45), sh_y, -62.0), Vector3(0.42, 0.18, 5.2), false)
	# Town Granary packed with stacked Nulab frostoat grain sacks & cheese racks (X[+22..+27])
	for gi in 5:
		var gz := -53.0 + float(gi) * 3.4
		k.call("bx",  "bm.timber", Vector3(25.4, 0.45, gz), Vector3(2.8, 0.90, 2.2), true)
		k.call("cyl", "bm.sack",   Vector3(24.8, 1.24, gz - 0.35), 0.36, 0.66, 10, false)
		k.call("cyl", "bm.sack",   Vector3(25.8, 1.24, gz + 0.35), 0.36, 0.66, 10, false)

	# ---- 6. 3 Active Lamps (bright hearth Parlor + richly lit 10% Blaktol Compact Screen directly through arch!)
	var l_parlor: OmniLight3D = z.call("lamp", Vector3(-6.2, 2.25, -44.0), Color(1.00, 0.66, 0.28), 13.5, 24.0, true)   # Parlor peat fireplace & council glow
	if l_parlor != null:
		l_parlor.light_specular = 0.14
	z.call("lamp", Vector3( 0.0, 2.95, -57.4), Color(1.00, 0.78, 0.42), 15.5, 22.0, false)  # Peace-Accord 10% Blaktol screen lamp!
	z.call("lamp", Vector3(21.0, 4.40, -46.0), Color(0.98, 0.84, 0.60),  8.5, 22.0, false)  # Granary & stair lantern

	# ---- 7. Interactive [E] Gadgets (#13 + #21 Blaktol Compact Wall) + Highlight Shapes
	var hl := {}
	var m_hl := StandardMaterial3D.new(); m_hl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_hl.albedo_color = Color(1, 1, 1, 0.0)
	hl["heads_accord_box"]   = [Parts.hl_box(z, Vector3(-0.35, 1.15, -56.4), Vector3(1.6, 0.9, 1.1), lmask, m_hl)]
	hl["blaktol_deeds_wall"] = [Parts.hl_box(z, Vector3( 0.0,  2.00, -60.2), Vector3(6.2, 2.3, 0.6), lmask, m_hl)]
	z.set_meta("hl_shapes", hl)

	z.call("u", "heads_accord_box",   Vector3(0.0, 1.25, -54.9), "Open Town Head's 10% Blaktol Accord Box", func() -> void: host.call("action_open_accord_box"), "store")
	z.call("u", "blaktol_deeds_wall", Vector3(0.0, 1.65, -58.9), "Read the ten-notch Blaktol compact wall", func() -> void: host.call("action_read_blaktol_wall"), "look")
