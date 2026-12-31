extends RefCounted
## ZONE IV: ephemeris_gallery — Elevated Horseshoe Watch Balcony (+6.8 m),
## Twin Switchback Stairs (+2.4 -> +6.8 m, 28 risers w/ intermediate landing),
## Live Station-Tracking Brass Meridian Astrolabe (Cross-Zone Link #1!),
## Celestial Meridian Sight-Alidade, Transit Chart Room & Lake Erehwon Overlook Loggia + Spyglass!
## Split cleanly across x = 0.0 (Meridian Deck) AND z = +3.10 (West Walk & Transit Chart Room)!

const Parts := preload("res://gardans_brait/gb_parts.gd")


static func _build_watch_stair_clean(k: RefCounted, side: float) -> void:
	# side = -1 (west X[-23..-18]) or +1 (east X[+18..+23]), Z in [+4..+14].
	# Bottom door from Cloister is at z = 9.0, y = 2.4 -> walk into outer lane (z=9.0..12.2) ->
	# Flight 1 climbs SOUTH->NORTH along outer lane (z = 11.8 -> 6.6, y = 2.4 -> 4.6) ->
	# Mid landing at north end (z = 4.3..6.7, y = 4.6, supported on solid stone piers!) ->
	# Flight 2 climbs NORTH->SOUTH along inner lane (z = 6.6 -> 10.6? Wait: 4.0 m run for 14 risers = 28.6 cm tread!) ->
	# Top landing at z = 10.6..13.6, y = 6.8 -> steps STRAIGHT out upper door at z = 11.8 into upper gallery!
	# WAIT: check gb_plan.gd LINKS: west_watch_stair <-> west_overlook_walk at z = 9.0!
	# Even better: Flight 1 climbs NORTH->SOUTH along outer lane (z = 7.4 -> 11.8, y = 2.4 -> 4.6, 14 risers @ 31 cm tread!),
	# Mid landing at SOUTH end (z = 11.8..13.7, y = 4.6, supported on solid piers),
	# Flight 2 climbs SOUTH->NORTH along inner lane (z = 11.8 -> 7.6, y = 4.6 -> 6.8, 14 risers @ 30 cm tread!) ->
	# Top landing at z = 4.4..7.6, y = 6.8 -> opens straight into upper gallery at z = 6.0 (or wrap z = 7.6..9.6)!
	# Let's place bottom door at z = 8.4 (u=4.4, w=2.2) and top door at z = 6.2 (u=2.2, w=2.2) — both inside Z[+4..+14] and west_overlook_walk/transit_chart_room Z[-14..+12]!
	var x_in := side * 18.0
	var x_out := side * 23.0
	var x_mid := side * 20.5
	var x_f1 := x_in + side * 3.55   # outer lane (width 2.0 m)
	var x_f2 := x_in + side * 1.35   # inner lane (width 2.0 m)

	# Ground floor at y = 2.40 + bedrock poché beneath
	k.call("bx", "gb.trav.d", Vector3(x_mid, 2.15, 9.0), Vector3(5.0, 0.50, 10.0), true)
	k.call("bx", "gb.poche",  Vector3(x_mid, -2.50, 9.0), Vector3(5.0, 8.78, 10.0), false)
	# Outer & end stair tower walls (h = 8.4 m -> top +10.8 m)
	k.call("wall", "gb.trav", Vector3(x_out, 2.4,  4.0), Vector3(x_out, 2.4, 14.0), 8.4, 0.60, [])
	k.call("wall", "gb.trav", Vector3(minf(x_in, x_out), 2.4,  4.0), Vector3(maxf(x_in, x_out), 2.4,  4.0), 8.4, 0.60, [])
	k.call("wall", "gb.trav", Vector3(minf(x_in, x_out), 2.4, 14.0), Vector3(maxf(x_in, x_out), 2.4, 14.0), 8.4, 0.60, [])
	# Upper inner wall above Cloister (+6.8 -> +10.8 m) with upper exit doorway at z = 6.2 (u = 2.2, w = 2.4, h = 3.0)!
	k.call("wall", "gb.trav", Vector3(x_in, 6.8, 4.0), Vector3(x_in, 6.8, 14.0), 4.0, 0.55, [
		{"u": 2.2, "w": 2.4, "y": -0.02, "h": 3.02, "orders": 1, "head": "point"},
	])
	# Roof cap over stair tower (y = 10.8 m, generous eaves projecting past outer wall!)
	k.call("bx", "gb.walnut", Vector3(x_mid, 10.92, 9.0), Vector3(5.84, 0.28, 10.84), true)
	k.call("bx", "gb.kashi",  Vector3(x_mid, 11.12, 9.0), Vector3(5.10, 0.14, 10.10), false)

	# Bottom entry walk (z = 4.3..9.8 -> open floor at y = 2.4, door from Cloister at z = 9.0 enters cleanly under Flight 2's headroom!)
	# Wait: check headroom under Flight 2 at z = 9.0! At z = 9.0, Flight 2 is at y = 4.6 + (11.8 - 9.0)/(11.8 - 7.6) * 2.2 = 6.07 m!
	# 6.07 - 2.40 = 3.67 m CLEAR HEADROOM right through the z = 9.0 Cloister doorway!! Zero head-bonking!!
	k.call("stair_flight", "gb.trav", Vector3(x_f1, 2.40, 7.2), Vector3(x_f1, 4.60, 11.6), 2.05, 14)
	# South intermediate landing at y = 4.60 m (z = 11.6..13.7), braced cleanly on solid stone piers!
	k.call("bx", "gb.trav.d", Vector3(x_mid, 4.46, 12.65), Vector3(4.5, 0.28, 2.15), true)
	k.call("bx", "gb.trav.d", Vector3(x_f1,  3.38, 12.65), Vector3(0.55, 2.00, 0.55), true)
	k.call("bx", "gb.trav.d", Vector3(x_f2,  3.38, 12.65), Vector3(0.55, 2.00, 0.55), true)
	# Flight 2 climbing south->north along inner lane to y = 6.80 m!
	k.call("stair_flight", "gb.trav", Vector3(x_f2, 4.60, 11.6), Vector3(x_f2, 6.80, 7.4), 2.05, 14)
	# North top landing at y = 6.80 m (z = 4.3..7.4) stepping straight out the z = 6.2 upper arch!
	k.call("bx", "gb.trav.d", Vector3(x_f2, 6.66, 5.85), Vector3(2.35, 0.28, 3.15), true)
	k.call("bx", "gb.trav.d", Vector3(x_f2, 4.50, 4.65), Vector3(0.50, 4.24, 0.50), true)
	# Center stair divider parapet wall (embedded solidly into flights)
	k.call("bx", "gb.trav", Vector3(x_in + side * 2.45, 5.10, 9.4), Vector3(0.18, 4.80, 4.60), true)


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Twin Switchback Watch Stairs (+2.4 -> +6.8 m)
	_build_watch_stair_clean(k, -1.0)
	_build_watch_stair_clean(k,  1.0)

	# ---- 2. Open-Sky Brass Meridian Sight-Ring Deck (X[-18..+18], Z[+12..+20], y = +6.80 m!)
	# Slab thickness +6.54..+6.80 m resting cleanly above Cloister ceiling (+6.30..+6.54 m)!
	# Split cleanly across x = -0.01 / +0.01 for solid Shot 18 N-S section cut!
	k.call("bx", "gb.trav", Vector3(-9.005, 6.67, 16.0), Vector3(17.99, 0.26, 8.0), true)
	k.call("bx", "gb.trav", Vector3( 9.005, 6.67, 16.0), Vector3(17.99, 0.26, 8.0), true)
	# Carved Travertine & Brass Balustrade Parapets framing Meridian Deck (with proud bronze meridian sight-plaque sealing x=0 seam!)
	k.call("bx", "gb.trav.d", Vector3(-6.005, 7.27, 12.21), Vector3(11.99, 0.98, 0.36), true)
	k.call("bx", "gb.trav.d", Vector3( 6.005, 7.27, 12.21), Vector3(11.99, 0.98, 0.36), true)
	k.call("bx", "gb.brass",  Vector3(-6.005, 7.80, 12.21), Vector3(11.99, 0.08, 0.42), false)
	k.call("bx", "gb.brass",  Vector3( 6.005, 7.80, 12.21), Vector3(11.99, 0.08, 0.42), false)
	k.call("bx",  "gb.bronze", Vector3( 0.00,  7.28, 12.21), Vector3( 0.46, 1.02, 0.44), false)
	k.call("bx",  "gb.gilt",   Vector3( 0.00,  7.84, 12.21), Vector3( 0.56, 0.10, 0.52), false)
	k.call("cyl", "gb.gilt",   Vector3( 0.00,  8.02, 12.21), 0.10, 0.26, 10, false)
	# South rim parapet (z = +19.79, overlooking Apricot Orchard Forecourt, split across x = -0.01/+0.01!)
	k.call("bx", "gb.trav.d", Vector3(-9.005, 7.27, 19.79), Vector3(17.99, 0.98, 0.36), true)
	k.call("bx", "gb.trav.d", Vector3( 9.005, 7.27, 19.79), Vector3(17.99, 0.98, 0.36), true)
	k.call("bx", "gb.kashi",  Vector3(-9.005, 7.30, 19.99), Vector3(17.60, 0.54, 0.06), false)
	k.call("bx", "gb.kashi",  Vector3( 9.005, 7.30, 19.99), Vector3(17.60, 0.54, 0.06), false)
	# West & East end parapets of Meridian Deck (z = 12..20)
	k.call("bx", "gb.trav.d", Vector3(-17.79, 7.27, 16.0), Vector3(0.36, 0.98, 7.52), true)
	k.call("bx", "gb.trav.d", Vector3( 17.79, 7.27, 16.0), Vector3(0.36, 0.98, 7.52), true)
	# Carved corner newel piers, brass meridian lantern stanchions & scholar benches along Meridian Deck!
	for nx: float in [-12.0, -6.0, 6.0, 12.0]:
		k.call("bx",  "gb.trav", Vector3(nx, 7.50, 12.21), Vector3(0.62, 1.48, 0.62), true)
		k.call("bx",  "gb.gilt", Vector3(nx, 8.28, 12.21), Vector3(0.46, 0.10, 0.46), false)
		k.call("cyl", "gb.bronze.d",  Vector3(nx, 8.76, 12.21), 0.055, 0.86, 8, false)
		k.call("cyl", "gb.glow.fire", Vector3(nx, 9.28, 12.21), 0.13,  0.24, 10, false)
		k.call("cyl", "gb.bronze.d",  Vector3(nx, 9.46, 12.21), 0.19,  0.07, 10, false)
	Parts.garden_bench(k, Vector3(-3.6, 6.80, 18.85), 2.40, "n")
	Parts.garden_bench(k, Vector3( 3.6, 6.80, 18.85), 2.40, "n")
	# Carved walnut scholar's ephemeris logbook stand beside the Astrolabe
	k.call("bx",  "gb.walnut", Vector3(2.8, 7.36, 16.0), Vector3(0.68, 1.12, 0.56), true)
	k.call("bx",  "gb.parch",  Vector3(2.8, 7.96, 16.0), Vector3(0.56, 0.05, 0.42), false)

	# ---- 3. West Upper Kora Overlook Walk (X[-18..-12], Z[-14..+12], y = +6.80 m, split across z = +3.10!)
	k.call("bx", "gb.trav", Vector3(-15.0, 6.67, -5.455), Vector3(6.0, 0.26, 17.09), true)
	k.call("bx", "gb.trav", Vector3(-15.0, 6.67,  7.555), Vector3(6.0, 0.26,  8.89), true)
	k.call("bx", "gb.trav.d", Vector3(-12.21, 7.27, -5.455), Vector3(0.36, 0.98, 17.09), true)
	k.call("bx", "gb.trav.d", Vector3(-12.21, 7.27,  7.555), Vector3(0.36, 0.98,  8.89), true)
	k.call("bx", "gb.trav.d", Vector3(-17.79, 7.27, -5.455), Vector3(0.36, 0.98, 17.09), true)
	k.call("bx", "gb.trav.d", Vector3(-17.79, 7.27,  3.55),  Vector3(0.36, 0.98,  0.88), true)
	k.call("bx", "gb.trav.d", Vector3(-15.0,  7.27, -13.79), Vector3(5.54, 0.98,  0.36), true)

	# ---- 4. DOMED Transit Chart Room & Lake Erehwon Overlook Loggia (X[+12..+18], Z[-14..+12], y = +6.80 m, h = 4.2 m!)
	k.call("bx", "gb.trav", Vector3(15.0, 6.67, -5.455), Vector3(6.0, 0.26, 17.09), true)
	k.call("bx", "gb.trav", Vector3(15.0, 6.67,  7.555), Vector3(6.0, 0.26,  8.89), true)
	k.call("wall", "gb.trav", Vector3(12.0, 6.8, 12.0), Vector3(18.0, 6.8, 12.0), 4.2, 0.55, [
		{"u": 3.0, "w": 3.2, "y": -0.02, "h": 3.22, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(12.0, 6.8, -14.0), Vector3(18.0, 6.8, -14.0), 4.2, 0.55, [])
	k.call("wall", "gb.trav", Vector3(12.0, 6.8, -14.0), Vector3(12.0, 6.8, 12.0), 4.2, 0.55, [
		{"u":  5.0, "w": 3.6, "y": 0.95, "h": 2.45, "orders": 1, "head": "point"},
		{"u": 13.0, "w": 4.2, "y": 0.95, "h": 2.55, "orders": 1, "head": "point"},
		{"u": 21.0, "w": 3.6, "y": 0.95, "h": 2.45, "orders": 1, "head": "point"},
	])
	k.call("wall", "gb.trav", Vector3(18.0, 6.8, -14.0), Vector3(18.0, 6.8, 12.0), 4.2, 0.55, [
		{"u":  5.0, "w": 3.6, "y": 0.95, "h": 2.45, "orders": 1, "head": "point"},
		{"u": 13.5, "w": 4.8, "y": 0.90, "h": 2.65, "orders": 1, "head": "point"},   # Wide Lake Erehwon & Golden Dome Arch!
		{"u": 20.2, "w": 2.4, "y": -0.02,"h": 3.02, "orders": 1, "head": "point"},   # Door to East Watch Stair (z=6.2)!
	])
	for qx: float in [12.0, 18.0]:
		for qz: float in [-14.0, 12.0]:
			k.call("bx", "gb.trav.d", Vector3(qx, 8.87, qz), Vector3(0.68, 4.14, 0.68), true)
	k.call("bx", "gb.poche", Vector3(12.0, 8.92, 3.02), Vector3(0.38, 4.28, 0.14), false)
	k.call("bx", "gb.poche", Vector3(18.0, 8.92, 3.02), Vector3(0.38, 4.28, 0.14), false)

	# REAL OPEN INTERIOR OBSERVATORY DOME BAY centered at (15.0, z = -0.6) directly over the Lake Erehwon Spyglass!
	# Flat roof slabs STOP cleanly at z = -2.98 (north bay) & z = +1.78 (south bay), opening a 4.76 m x 4.76 m square inside the drum!
	k.call("bx", "gb.walnut", Vector3(15.0, 11.08, -8.59), Vector3(6.6, 0.28, 11.22), true)
	k.call("bx", "gb.walnut", Vector3(15.0, 11.08,  2.44), Vector3(6.6, 0.28,  1.32), true)
	k.call("bx", "gb.walnut", Vector3(15.0, 11.08,  7.66), Vector3(6.6, 0.28,  9.08), true)
	k.call("bx", "gb.kashi",  Vector3(15.0, 11.27, -8.49), Vector3(6.0, 0.14, 11.02), false)
	k.call("bx", "gb.kashi",  Vector3(15.0, 11.27,  2.44), Vector3(6.0, 0.14,  1.28), false)
	k.call("bx", "gb.kashi",  Vector3(15.0, 11.27,  7.56), Vector3(6.0, 0.14,  8.88), false)
	k.call("bx", "gb.walnut", Vector3(15.0, 11.26,  3.10), Vector3(6.6, 0.08,  0.42), false)
	# Flanking west/east ceiling curbs + 4 classical Persian diagonal corner squinches sealing square-to-circle airtight!
	for dxs: float in [12.16, 17.84]:
		k.call("bx", "gb.walnut", Vector3(dxs, 11.08, -0.60), Vector3(0.92, 0.28, 4.76), true)
		k.call("bx", "gb.kashi",  Vector3(dxs, 11.27, -0.60), Vector3(0.62, 0.14, 4.76), false)
	# TRUE HOLLOW DOUBLE-SIDED RIBBED OBSERVATORY DOME (visible INSIDE Shot 09 & honestly open INSIDE Cross-Section Shot 20!)
	var dome_c := Vector3(15.0, 11.15, -0.60)
	var mats_ref: RefCounted = z.get("mats")
	var m_ext: Material = mats_ref.call("mat", "gb.kashi.both") as Material
	var m_int: Material = mats_ref.call("mat", "gb.dome.in") as Material
	var m_trv: Material = mats_ref.call("mat", "gb.trav.d") as Material
	var m_glt: Material = mats_ref.call("mat", "gb.gilt") as Material
	for sq_i in 4:
		var sa := (float(sq_i) + 0.5) * PI * 0.5
		var sq := MeshInstance3D.new()
		var sqm := BoxMesh.new(); sqm.size = Vector3(2.26, 0.30, 1.32)
		sq.mesh = sqm; sq.material_override = m_trv; sq.layers = lmask
		sq.position = Vector3(dome_c.x + cos(sa) * 2.76, 11.12, dome_c.z + sin(sa) * 2.76)
		sq.rotation.y = -sa + PI * 0.5
		z.add_child(sq)
	# 16-sided masonry drum wall (hollow open ring!) + gilded inner cornice ring
	var drum_r := 2.48
	var segs_d := 16
	var chord_d := 2.0 * drum_r * tan(PI / float(segs_d)) + 0.06
	for di in segs_d:
		var a := (float(di) + 0.5) * TAU / float(segs_d)
		var ry := -a + PI * 0.5
		var dw := MeshInstance3D.new()
		var dwm := BoxMesh.new(); dwm.size = Vector3(chord_d, 0.96, 0.28)
		dw.mesh = dwm; dw.material_override = m_trv; dw.layers = lmask
		dw.position = dome_c + Vector3(cos(a) * drum_r, 0.48, sin(a) * drum_r); dw.rotation.y = ry
		z.add_child(dw)
	# Stepped hollow double-sided hemispherical cupola rings (5 tiers ascending to y = 14.35 m + gilt zenith oculus!)
	var tiers := [
		[0.92, 2.46, 2.28, 0.52],
		[1.42, 2.26, 1.94, 0.52],
		[1.90, 1.92, 1.48, 0.48],
		[2.34, 1.46, 0.92, 0.46],
		[2.74, 0.90, 0.26, 0.42],
	]
	for tr_i in tiers.size():
		var ts: Array = tiers[tr_i]
		var r_mid := (float(ts[1]) + float(ts[2])) * 0.5
		var dr := float(ts[1]) - float(ts[2])
		var dh := float(ts[3])
		var tilt := atan2(dr, dh)
		var seg_h := Vector2(dr, dh).length() + 0.06
		var ch := 2.0 * float(ts[1]) * tan(PI / float(segs_d)) + 0.06
		for di in segs_d:
			var a := (float(di) + 0.5) * TAU / float(segs_d)
			var ry := -a + PI * 0.5
			var ext_p := MeshInstance3D.new()
			var ebm := BoxMesh.new(); ebm.size = Vector3(ch, seg_h, 0.14)
			ext_p.mesh = ebm; ext_p.material_override = m_ext; ext_p.layers = lmask
			ext_p.position = dome_c + Vector3(cos(a) * (r_mid + 0.08), float(ts[0]) + dh * 0.5, sin(a) * (r_mid + 0.08))
			ext_p.rotation = Vector3(0.0, ry, 0.0)
			ext_p.rotate_object_local(Vector3.RIGHT, -tilt)
			z.add_child(ext_p)
			var int_p := MeshInstance3D.new()
			var ibm := BoxMesh.new(); ibm.size = Vector3(ch * 0.95, seg_h, 0.06)
			int_p.mesh = ibm; int_p.material_override = m_int; int_p.layers = lmask
			int_p.position = dome_c + Vector3(cos(a) * (r_mid - 0.04), float(ts[0]) + dh * 0.5, sin(a) * (r_mid - 0.04))
			int_p.rotation = ext_p.rotation
			z.add_child(int_p)
	# 8 Sculpted Gilt Interior Meridian Ribs arching gracefully up the inside of the cobalt dome to the zenith oculus!
	for ri in 8:
		var ra := float(ri) * TAU / 8.0
		var ry := -ra + PI * 0.5
		for tr_i in tiers.size():
			var ts: Array = tiers[tr_i]
			var r_mid := (float(ts[1]) + float(ts[2])) * 0.5 - 0.10
			var dr := float(ts[1]) - float(ts[2])
			var dh := float(ts[3])
			var tilt := atan2(dr, dh)
			var seg_h := Vector2(dr, dh).length() + 0.04
			var rib := MeshInstance3D.new()
			var rbm := BoxMesh.new(); rbm.size = Vector3(0.09, seg_h, 0.09)
			rib.mesh = rbm; rib.material_override = m_glt; rib.layers = lmask
			rib.position = dome_c + Vector3(cos(ra) * r_mid, float(ts[0]) + dh * 0.5, sin(ra) * r_mid)
			rib.rotation = Vector3(0.0, ry, 0.0)
			rib.rotate_object_local(Vector3.RIGHT, -tilt)
			z.add_child(rib)
	# Gilded inner drum cornice ring, glowing zenith oculus cap & exterior golden dome finial spire!
	var corn_mi := MeshInstance3D.new()
	var ctm := TorusMesh.new(); ctm.inner_radius = 2.26; ctm.outer_radius = 2.40; ctm.rings = 28
	corn_mi.mesh = ctm; corn_mi.material_override = m_glt; corn_mi.position = dome_c + Vector3(0, 0.04, 0); corn_mi.scale = Vector3(1, 0.45, 1); corn_mi.layers = lmask
	z.add_child(corn_mi)
	k.call("cyl", "gb.gilt", dome_c + Vector3(0, 3.24, 0), 0.34, 0.18, 12, false)
	k.call("cyl", "gb.gilt", dome_c + Vector3(0, 3.92, 0), 0.08, 1.18, 10, false)
	k.call("cyl", "gb.gilt", dome_c + Vector3(0, 3.68, 0), 0.24, 0.24, 10, false)

	# Structural Walnut & Cedar Beams framing the North & South flat bays (strictly OUTSIDE the open dome bay!)
	for bz: float in [-11.0, -7.2, -3.4, 2.2, 6.4, 9.8]:
		k.call("bx", "gb.beam",   Vector3(15.0, 10.76, bz), Vector3(5.36, 0.26, 0.30), false)
		k.call("bx", "gb.walnut", Vector3(12.52, 10.54, bz), Vector3(0.42, 0.22, 0.26), false)
		k.call("bx", "gb.walnut", Vector3(17.48, 10.54, bz), Vector3(0.42, 0.22, 0.26), false)
	k.call("bx", "gb.rug", Vector3(15.0, 6.816, -2.5), Vector3(2.8, 0.020, 18.0), false)
	# Ornate Framed Brass & Cobalt Celestial Precession Chart with Concentric Orbital Rings on East Pier!
	k.call("bx", "gb.walnut", Vector3(17.64, 8.85, -4.8), Vector3(0.10, 1.92, 2.38), false)
	k.call("bx", "gb.cobalt", Vector3(17.57, 8.85, -4.8), Vector3(0.06, 1.66, 2.12), false)
	k.call("bx", "gb.gilt",   Vector3(17.52, 8.85, -4.8), Vector3(0.04, 0.05, 1.88), false)
	k.call("bx", "gb.gilt",   Vector3(17.52, 8.85, -4.8), Vector3(0.04, 1.48, 0.05), false)
	for cr: Array in [[0.62, 0.68], [0.34, 0.40]]:
		var cm_ring := MeshInstance3D.new()
		var rtm := TorusMesh.new(); rtm.inner_radius = float(cr[0]); rtm.outer_radius = float(cr[1]); rtm.rings = 28
		cm_ring.mesh = rtm
		var gmat := StandardMaterial3D.new(); gmat.albedo_color = Color(0.94, 0.78, 0.32); gmat.metallic = 0.88; gmat.roughness = 0.24
		cm_ring.material_override = gmat
		cm_ring.position = Vector3(17.50, 8.85, -4.8); cm_ring.rotation.z = PI * 0.5; cm_ring.layers = lmask
		z.add_child(cm_ring)
	# Carved Walnut Celestial Globe & Chart Chest neatly flanking the West Wall (keeping crimson aisle 100% open!)
	Parts.celestial_globe(k, Vector3(13.2, 6.80, -2.2))
	Parts.archival_chest(k, Vector3(13.2, 6.80, -10.8), "gb.walnut", "gb.brass")

	# ---- 5. HERO ASTRONOMICAL INSTRUMENTS (Astrolabe Link #1, Meridian Alidade, Transit Chart Table, Lakeside Spyglass!)
	var astro_rig: Dictionary = Parts.station_astrolabe(k, z, Vector3(0.0, 6.8, 16.2), lmask)
	z.set_meta("astrolabe_rig", astro_rig)

	k.call("cyl", "gb.trav.d", Vector3(-6.5, 7.27, 16.2), 0.68, 0.98, 14, true)
	k.call("cyl", "gb.brass",  Vector3(-6.5, 7.82, 16.2), 0.62, 0.08, 16, false)
	k.call("bx",  "gb.bronze", Vector3(-6.5, 8.22, 16.2), Vector3(0.14, 0.72, 0.88), false)
	k.call("bx",  "gb.gilt",   Vector3(-6.5, 8.46, 15.80), Vector3(0.32, 0.32, 0.06), false)
	k.call("bx",  "gb.gilt",   Vector3(-6.5, 8.46, 16.60), Vector3(0.32, 0.32, 0.06), false)

	# Spyglass centered directly inside the wide East Lakeside Arch aimed straight out across Lake Erehwon at Erehwon's Golden Dome!
	Parts.brass_spyglass(k, z, Vector3(17.05, 6.8, -0.5), lmask)
	Parts.writing_desk(k, Vector3(13.7, 6.8, -7.2), 2.8)
	k.call("cyl", "gb.brass", Vector3(13.7, 7.72, -7.2), 0.36, 0.04, 18, false)
	Parts.hanging_lamp(z, Vector3(15.0, 10.15, -7.5), 10.94, "gb.glow.fire")
	Parts.hanging_lamp(z, Vector3(15.0, 10.65, -0.6), 14.30, "gb.glow.fire")

	# ---- 6. Warm Chiaroscuro Observatory Lamps (3 lamps within budget; open dome glow + Transit Room shadowed pool!)
	z.call("lamp", Vector3( 15.0, 9.95, -7.5), Color(1.00, 0.70, 0.30), 4.6, 16.5, true)
	z.call("lamp", Vector3( 15.0, 11.4, -0.6), Color(1.00, 0.78, 0.42), 5.2, 16.5, false)
	z.call("lamp", Vector3(  0.0, 8.8,  16.2), Color(0.96, 0.84, 0.56), 2.0, 16.0, false)

	# ---- 7. Interactive Prompts ([E] & [Alt])
	z.call("u", "astrolabe", Vector3(0.0, 8.2, 16.2), "Sight & meditate on the Live Station-Tracking Brass Astrolabe", func() -> void:
		host.call("action_use_astrolabe")
	, "use", {"shapes": [astro_rig["root"]]})
	z.call("u", "meridian_alidade", Vector3(-6.5, 8.2, 16.2), "Peer through the Celestial Meridian Sight-Alidade", func() -> void:
		host.call("action_use_alidade")
	)
	z.call("u", "erehwon_spyglass", Vector3(16.6, 8.1, -0.5), "Look 10 km east through the Erehwon Skyline Spyglass", func() -> void:
		host.call("note", "erehwon_spyglass")
	)
	z.call("u", "transit_charts", Vector3(14.8, 7.9, -7.8), "Examine the Nodal Precession Transit Charts", func() -> void:
		host.call("action_read_transit_charts")
	)
