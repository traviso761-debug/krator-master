extends RefCounted
## ZONE III: fair_oval — THE LOWER FAIR SQUARE OVAL & GRAND EXHIBITION ARENA (+5.20 m)!
##   - Monumental 18-riser Grand Stair rising from shaded Customs Arcade (+2.40 -> +5.20 m, 6.25x release!)
##   - Twin 10-riser Patrons' Tea-Box Stairs (+5.20 -> +6.80 m) + East Terrace Stair (+2.40 -> +5.20 m)
##   - Grand Exhibition Show-Ring flanked by Tiered Timber-and-Stone Spectator Bleachers (8 live seats!)
##   - Ancient Carved Wayside Shrine [E], Fair-Day Bell & Price Board [E], Ringmaster's Podium
##   - ALL 32 Canon Collapsible Striped Fair Stalls (12 West + 12 East + 8 North) surging on T.fairDays=[3,6]!
##   - Municipal Electric Streetlamp Network (105 globes here + 10 on Quays = EXACT 115 Electric Globes!)
##     toggled live by Cross-Zone Link #2 (Dynamo Main Knife-Switch)!
##   - Fairground Roast-Pit Tavern & Cacao-Tea Court [E] with glowing brick hearth & trestle tables!
## All floors cleanly split across BOTH x = 0.0 & z = 0.0 for airtight N-S & E-W section poché!

const Parts := preload("res://pher_fairground/pf_parts.gd")
const Dress := preload("res://pher_fairground/pf_dress.gd")


static func build(z: Node3D) -> void:
	Dress.dress_fair(z)   # working clutter (pf_dress.gd)
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Walkable Fair Square Flagstone Decks at y = +5.20 m (split cleanly across x = 0.0 & z = +11.2!)
	# exhibition_arena [-16..+16] x [-14..+12] -> 4 quadrants meeting cleanly at x = 0.0, z = +11.2!
	k.call("bx", "pf.trav",   Vector3( -8.0, 4.95, -1.40), Vector3(16.0, 0.50, 25.20), true)
	k.call("bx", "pf.trav",   Vector3(  8.0, 4.95, -1.40), Vector3(16.0, 0.50, 25.20), true)
	k.call("bx", "pf.trav",   Vector3( -8.0, 4.95, 11.60), Vector3(16.0, 0.50,  0.80), true)
	k.call("bx", "pf.trav",   Vector3(  8.0, 4.95, 11.60), Vector3(16.0, 0.50,  0.80), true)
	# bazaar_west_arcade [-28..-16] x [-14..+12] (split at z = +11.2!)
	k.call("bx", "pf.trav.d", Vector3(-22.0, 4.95, -1.40), Vector3(12.0, 0.50, 25.20), true)
	k.call("bx", "pf.trav.d", Vector3(-22.0, 4.95, 11.60), Vector3(12.0, 0.50,  0.80), true)
	# bazaar_east_arcade [+16..+28] x [-14..+12] (split at z = +11.2!)
	k.call("bx", "pf.trav.d", Vector3( 22.0, 4.95, -1.40), Vector3(12.0, 0.50, 25.20), true)
	k.call("bx", "pf.trav.d", Vector3( 22.0, 4.95, 11.60), Vector3(12.0, 0.50,  0.80), true)
	# fair_north_promenade [-28..+28] x [-22..-14] (split at x = 0.0!)
	k.call("bx", "pf.trav",   Vector3(-14.0, 4.95, -18.0), Vector3(28.0, 0.50, 8.0), true)
	k.call("bx", "pf.trav",   Vector3( 14.0, 4.95, -18.0), Vector3(28.0, 0.50, 8.0), true)
	# roast_tavern_court [-30..-14] x [+12..+18]
	k.call("bx", "pf.basalt", Vector3(-22.0, 4.95,  15.0), Vector3(16.0, 0.50, 6.0), true)
	# Threshold foot pad under oval_ascent_stair at +2.40 m (strictly z=17.5..18.2 so ZERO buried horizontal stripe shows in N-S section!)
	k.call("bx", "pf.trav.d", Vector3( -4.0, 2.15,  17.85), Vector3( 8.0, 0.50, 0.70), true)
	k.call("bx", "pf.trav.d", Vector3(  4.0, 2.15,  17.85), Vector3( 8.0, 0.50, 0.70), true)
	k.call("bx", "pf.trav.d", Vector3( 21.0, 2.15,  15.0), Vector3(14.0, 0.50, 6.0), true)
	# Floor decks for patron_stair_west [-14..-8] & patron_stair_east [+8..+14] at +5.20 m
	k.call("bx", "pf.trav",   Vector3(-11.0, 4.95,  15.0), Vector3( 6.0, 0.50, 6.0), true)
	k.call("bx", "pf.trav",   Vector3( 11.0, 4.95,  15.0), Vector3( 6.0, 0.50, 6.0), true)

	# ---- 2. FOUR MONUMENTAL STAIRS UNITING CUSTOMS, FAIR OVAL, PATRONS' TEA-BOX & TWO HORNS!
	# (a) Grand 18-riser Customs-to-Fair Oval Ceremonial Stair (+2.40 -> +5.20 m, z = 18.10 -> 11.88!)
	k.call("stair_flight", "pf.trav", Vector3(0.0, 2.40, 18.10), Vector3(0.0, 5.20, 11.88), 6.20, 18)
	# Solid masonry cheek walls separating oval_ascent_stair from patron_stair_west & patron_stair_east + guarded south slab parapet!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "pf.trav.d", Vector3(sx * 3.95, 4.20, 15.0), Vector3(1.10, 3.60, 6.20), true)
		k.call("bx", "pf.kashi",  Vector3(sx * 3.95, 6.04, 15.0), Vector3(1.16, 0.08, 6.24), false)
		# Continuous guarded stone parapet along the exposed south lip (z = 12.16) bridging stair cheeks to Patron stairs (ZERO unguarded drop-off!)
		k.call("bx", "pf.trav.d", Vector3(sx * 6.50, 5.66, 12.16), Vector3(4.20, 0.92, 0.44), true)
		k.call("bx", "pf.kashi",  Vector3(sx * 6.50, 6.16, 12.16), Vector3(4.26, 0.08, 0.50), false)
	# Continuous 18-step solid sloped poché wedge directly beneath oval_ascent_stair soffit down to bedrock (airtight N-S cut!)
	for spi in 18:
		var t_s := (float(spi) + 0.5) / 18.0
		var sz_p := lerpf(17.45, 11.95, t_s)
		var top_y := 2.52 + t_s * 2.66 - 0.14
		var h_p := maxf(0.20, top_y - 1.90)
		for sx2: float in [-1.0, 1.0]:
			k.call("bx", "pf.poche", Vector3(sx2 * 1.54, 1.90 + h_p * 0.5, sz_p), Vector3(3.04, h_p, 0.34), false)

	# (b) Twin 10-Riser Patrons' Tea-Box Stairs (+5.20 -> +6.80 m, z = 13.6 -> 17.4 + bridge to z = 18.15!)
	k.call("stair_flight", "pf.trav", Vector3(-11.0, 5.20, 13.6), Vector3(-11.0, 6.80, 17.4), 3.40, 10)
	k.call("bx", "pf.trav",   Vector3(-11.0, 6.00, 17.75), Vector3(3.60, 1.60, 0.90), true)
	k.call("bx", "pf.trav.d", Vector3( -8.6, 6.10, 15.6), Vector3(0.50, 1.80, 4.80), true)
	k.call("stair_flight", "pf.trav", Vector3( 11.0, 5.20, 13.6), Vector3( 11.0, 6.80, 17.4), 3.40, 10)
	k.call("bx", "pf.trav",   Vector3( 11.0, 6.00, 17.75), Vector3(3.60, 1.60, 0.90), true)
	k.call("bx", "pf.trav.d", Vector3(  8.6, 6.10, 15.6), Vector3(0.50, 1.80, 4.80), true)
	k.call("bx", "pf.trav.d", Vector3( 13.8, 6.10, 15.6), Vector3(0.50, 1.80, 4.80), true)

	# (c) East Terrace 18-Riser Stone Stair rising +2.40 -> +5.18 m from Two Horns Factor House up to East Bazaar!
	k.call("stair_flight", "pf.trav", Vector3(21.0, 2.40, 18.10), Vector3(21.0, 5.18, 11.88), 4.40, 18)
	k.call("bx", "pf.trav.d", Vector3(16.2, 4.00, 15.0), Vector3(3.8, 3.20, 5.80), true)
	k.call("bx", "pf.trav.d", Vector3(25.8, 4.00, 15.0), Vector3(3.8, 3.20, 5.80), true)

	# ---- 3. GRAND EXHIBITION OVAL SHOW-RING, TIERED BLEACHERS, WAYSIDE SHRINE & RINGMASTER'S PODIUM!
	# Chamfered Octagonal-Oval packed-sand arena (split cleanly at x = 0.0 -> ZERO protruding corners!)
	k.call("bx", "pf.sand",   Vector3(-3.65, 5.218, -2.50), Vector3(7.30, 0.032, 13.50), false)
	k.call("bx", "pf.sand",   Vector3( 3.65, 5.218, -2.50), Vector3(7.30, 0.032, 13.50), false)
	k.call("bx", "pf.sand",   Vector3(-8.22, 5.214, -2.50), Vector3(1.90, 0.028, 10.30), false)
	k.call("bx", "pf.sand",   Vector3( 8.22, 5.214, -2.50), Vector3(1.90, 0.028, 10.30), false)
	# Straight E/W sandstone perimeter kerbs & cedar hitching rails (z = -7.65..+2.65)
	for sx3: float in [-9.34, 9.34]:
		k.call("bx", "pf.trav.d", Vector3(sx3, 5.37, -2.50), Vector3(0.42, 0.38, 10.40), true)
		k.call("bx", "pf.cedar",  Vector3(sx3, 6.08, -2.50), Vector3(0.14, 0.14, 10.40), false)
		for p_z: float in [-7.65, -5.05, -2.50, 0.05, 2.65]:
			k.call("bx", "pf.walnut", Vector3(sx3, 5.78, p_z), Vector3(0.20, 0.84, 0.20), false)
			k.call("cyl", "pf.gilt",  Vector3(sx3, 6.26, p_z), 0.11, 0.12, 10, false)
	# Straight N/S end kerbs framing 5.4 m ceremonial entries (x = ±2.80..±7.35)
	for ez_k: float in [-9.36, 4.36]:
		for sx_e: float in [-1.0, 1.0]:
			k.call("bx", "pf.trav.d", Vector3(sx_e * 5.08, 5.38, ez_k), Vector3(4.64, 0.36, 0.42), true)
			k.call("bx", "pf.cedar",  Vector3(sx_e * 5.08, 6.08, ez_k), Vector3(4.56, 0.14, 0.14), false)
			k.call("bx", "pf.walnut", Vector3(sx_e * 2.85, 5.78, ez_k), Vector3(0.22, 0.86, 0.22), false)
			k.call("cyl", "pf.gilt",  Vector3(sx_e * 2.85, 6.28, ez_k), 0.12, 0.14, 10, false)
			k.call("bx", "pf.walnut", Vector3(sx_e * 7.35, 5.78, ez_k), Vector3(0.20, 0.84, 0.20), false)
			k.call("cyl", "pf.gilt",  Vector3(sx_e * 7.35, 6.26, ez_k), 0.11, 0.12, 10, false)
	# Four 45-degree Chamfered Oval Corner Kerbs, Bevel Rails, Corner Sand Wedges & Ceremonial Banner Poles!
	for csx: float in [-1.0, 1.0]:
		for csz: float in [-1.0, 1.0]:
			var cx_c := csx * 8.34
			var cz_c := -2.50 + csz * 6.01
			var cyaw := -csx * csz * 0.69
			var kb_mi := MeshInstance3D.new()
			var kb_bm := BoxMesh.new(); kb_bm.size = Vector3(2.68, 0.34, 0.40)
			kb_mi.mesh = kb_bm; kb_mi.position = Vector3(cx_c, 5.37, cz_c); kb_mi.rotation.y = cyaw; kb_mi.layers = lmask
			kb_mi.material_override = mats_ref.call("mat", "pf.trav.d") as Material
			z.add_child(kb_mi)
			var rl_mi := MeshInstance3D.new()
			var rl_bm := BoxMesh.new(); rl_bm.size = Vector3(2.68, 0.13, 0.13)
			rl_mi.mesh = rl_bm; rl_mi.position = Vector3(cx_c, 6.08, cz_c); rl_mi.rotation.y = cyaw; rl_mi.layers = lmask
			rl_mi.material_override = mats_ref.call("mat", "pf.cedar") as Material
			z.add_child(rl_mi)
			var sw_mi := MeshInstance3D.new()
			var sw_bm := BoxMesh.new(); sw_bm.size = Vector3(2.40, 0.024, 1.32)
			sw_mi.mesh = sw_bm; sw_mi.position = Vector3(csx * 7.82, 5.210, -2.50 + csz * 5.56); sw_mi.rotation.y = cyaw; sw_mi.layers = lmask
			sw_mi.material_override = mats_ref.call("mat", "pf.sand") as Material
			z.add_child(sw_mi)
			k.call("cyl", "pf.walnut", Vector3(cx_c, 7.60, cz_c), 0.09, 4.80, 10, false)
			k.call("cyl", "pf.gilt",   Vector3(cx_c, 10.10, cz_c), 0.16, 0.24, 10, false)
			k.call("bx",  "pf.saffron.c" if csx < 0 else "pf.azure.c", Vector3(cx_c - csx * 0.42, 9.10, cz_c), Vector3(0.76, 1.30, 0.05), false)
	# LIVE FAIR-DAY GRAND EXHIBITION SPECTACLE (toggled ON during Vensḍē/Sa'arḍē Fair Days, clears to swept sand on Off-Days!)
	var show_node := Node3D.new()
	show_node.name = "FairExhibitionShow"
	z.add_child(show_node)
	var add_sb := func(mkey: String, p: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = p; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		show_node.add_child(mi)
	var add_sc := func(mkey: String, p: Vector3, rt: float, rb: float, h: float, segs := 12) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = p; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		show_node.add_child(mi)
	# Ceremonial crimson-and-saffron exhibition auction plinth displaying prized silk bolts, gilded cacao chests & brass auction balance!
	add_sb.call("pf.trav.d",    Vector3(0.0, 5.36, -2.50), Vector3(3.80, 0.32, 2.80))
	add_sb.call("pf.gilt",      Vector3(0.0, 5.54, -2.50), Vector3(3.56, 0.04, 2.56))
	add_sb.call("pf.rug",       Vector3(0.0, 5.58, -2.50), Vector3(3.32, 0.04, 2.32))
	add_sb.call("pf.carv.w",    Vector3(-1.05, 5.90, -2.50), Vector3(0.95, 0.60, 0.72))   # gilded cacao exhibition chest
	add_sb.call("pf.gilt",      Vector3(-1.05, 6.22, -2.50), Vector3(0.98, 0.06, 0.76))
	add_sb.call("pf.velvet",    Vector3( 1.02, 5.76, -2.25), Vector3(0.86, 0.30, 0.56))   # prized crimson & saffron silk bolts
	add_sb.call("pf.saffron.c", Vector3( 1.02, 6.02, -2.25), Vector3(0.76, 0.24, 0.48))
	add_sb.call("pf.azure.c",   Vector3( 0.98, 5.76, -2.88), Vector3(0.82, 0.28, 0.52))
	if Parts.KMeshyProps.place(show_node, "meshy_xanadu_fifth_assay_scale", Vector3(0.0, 5.60, -2.50), 0.0, 1.15, true, false, lmask) == null:
		add_sc.call("pf.brass",     Vector3( 0.00, 6.24, -2.50), 0.05, 0.08, 1.28)            # tall brass merchant auction balance
		add_sb.call("pf.brass",     Vector3( 0.00, 6.82, -2.50), Vector3(1.18, 0.06, 0.06))
		for pan_s: float in [-0.52, 0.52]:
			add_sc.call("pf.gilt",  Vector3(pan_s, 6.38, -2.50), 0.24, 0.14, 0.10)
			add_sb.call("pf.brass", Vector3(pan_s, 6.60, -2.50), Vector3(0.03, 0.44, 0.03))
	# Two Caparisoned Prize Pack-Glyptodonts & Highland Show Mule parading inside the ring on Fair Days!
	Parts.sculpted_glyptodont(show_node, Vector3(-4.2, 5.23, -2.6),  72.0, lmask, mats_ref, 1.04)
	Parts.sculpted_glyptodont(show_node, Vector3( 4.2, 5.23, -2.4), -72.0, lmask, mats_ref, 1.02)
	Parts.sculpted_pack_mule(show_node,  Vector3(-3.2, 5.23,  1.2),  35.0, lmask, mats_ref, 1.00)
	# Ceremonial crimson & saffron caparison saddle cloths draped over the prize glyptodonts!
	add_sb.call("pf.saffron.c", Vector3(-4.2, 6.22, -2.6), Vector3(1.18, 0.18, 1.56), Vector3(0.0, deg_to_rad(72.0), 0.0))
	add_sb.call("pf.velvet",    Vector3( 4.2, 6.20, -2.4), Vector3(1.16, 0.18, 1.52), Vector3(0.0, deg_to_rad(-72.0), 0.0))
	z.set_meta("fair_exhibition_show", show_node)
	# Ringmaster's Carved Ceremonial Podium on the North edge of the Exhibition Ring (0, 5.20, -10.8)!
	k.call("bx", "pf.trav.d", Vector3(0.0, 5.42, -10.8), Vector3(3.40, 0.44, 2.10), true)
	k.call("bx", "pf.rug",    Vector3(0.0, 5.66, -10.8), Vector3(3.00, 0.04, 1.76), false)
	if Parts.KMeshyProps.place(z, "meshy_pher_ringmaster_podium", Vector3(0.0, 5.64, -10.12), 0.0, 1.65, true, true, lmask) == null:
		k.call("bx", "pf.carv.w", Vector3(0.0, 6.12, -9.96), Vector3(1.10, 0.96, 0.50), true)
		k.call("bx", "pf.gilt",   Vector3(0.0, 6.62, -9.96), Vector3(1.18, 0.08, 0.56), false)
	Parts.xanadu_sign(z, Vector3(0.0, 6.16, -9.68), Vector3(0, 0, 0), "EXHIBITION", "RINGMASTER", lmask, Color(0.46, 0.10, 0.12), 1.00, 0.46)

	# TIERED TIMBER-AND-STONE SPECTATOR BLEACHERS flanking West (x = -12.7..-15.2) & East (x = +12.7..+15.2)!
	# Continuous stepped masonry risers & 0.74 m wide cedar seating benches (0.50 m rise -> grounded boots & ZERO floating spectators!)
	for side_sgn: float in [-1.0, 1.0]:
		var bx0 := side_sgn * 12.70
		var bx1 := side_sgn * 13.80
		var bx2 := side_sgn * 14.90
		# Solid stepped travertine cheek walls supporting both ends & center of bleachers
		for cz: float in [-8.2, -2.0, 4.2]:
			k.call("bx", "pf.trav.d", Vector3(side_sgn * 13.80, 5.44, cz), Vector3(3.16, 0.52, 0.48), true)
			k.call("bx", "pf.trav.d", Vector3(side_sgn * 14.35, 5.94, cz), Vector3(2.06, 0.50, 0.48), true)
			k.call("bx", "pf.trav.d", Vector3(side_sgn * 14.90, 6.44, cz), Vector3(0.96, 0.50, 0.48), true)
		# Continuous stepped stone under-riser plinths closing gaps beneath all 3 bench tiers (sunk 2 cm -> 0 coplanar!)
		k.call("bx", "pf.trav.d", Vector3(side_sgn * 13.85, 5.37, -2.0), Vector3(2.90, 0.38, 12.2), true)
		k.call("bx", "pf.trav.d", Vector3(side_sgn * 14.40, 5.83, -2.0), Vector3(1.80, 0.46, 12.2), true)
		k.call("bx", "pf.trav.d", Vector3(side_sgn * 14.95, 6.33, -2.0), Vector3(0.70, 0.46, 12.2), true)
		# Three wide tiered cedar seating benches (top y = 5.64 / 6.14 / 6.64 matching SEATS bleach_w1..4 & bleach_e1..4!)
		k.call("bx", "pf.cedar",   Vector3(bx0, 5.60, -2.0), Vector3(0.74, 0.08, 12.8), true)
		k.call("bx", "pf.cedar",   Vector3(bx1, 6.10, -2.0), Vector3(0.74, 0.08, 12.8), true)
		k.call("bx", "pf.cedar",   Vector3(bx2, 6.60, -2.0), Vector3(0.74, 0.08, 12.8), true)
		# Carved warm timber rear backrest screen + gilt cap rail & braced striped shade canopy!
		k.call("bx", "pf.carv.w",  Vector3(side_sgn * 15.28, 7.55, -2.0), Vector3(0.16, 1.80, 13.0), true)
		k.call("bx", "pf.gilt",    Vector3(side_sgn * 15.28, 8.50, -2.0), Vector3(0.22, 0.08, 13.1), false)
		k.call("bx", "pf.walnut",  Vector3(side_sgn * 15.28, 10.62, -2.0), Vector3(0.26, 0.26, 13.2), false)
		k.call("bx", "pf.walnut",  Vector3(side_sgn * 12.45, 9.96, -2.0), Vector3(0.18, 0.18, 13.2), false)
		for pz: float in [-8.2, -4.0, 0.0, 4.2]:
			k.call("bx", "pf.walnut", Vector3(side_sgn * 15.28, 8.35, pz), Vector3(0.24, 6.30, 0.24), true)
			k.call("cyl", "pf.gilt",  Vector3(side_sgn * 15.28, 11.58, pz), 0.14, 0.20, 10, false)
			# Real cantilevered cedar roof rafter & diagonal walnut knee-brace supporting every canopy bay!
			var raf := MeshInstance3D.new()
			var rbm := BoxMesh.new(); rbm.size = Vector3(3.55, 0.16, 0.16)
			raf.mesh = rbm; raf.position = Vector3(side_sgn * 13.95, 10.22, pz)
			raf.rotation.z = side_sgn * 0.22; raf.layers = lmask
			raf.material_override = mats_ref.call("mat", "pf.cedar") as Material
			z.add_child(raf)
			var kbr := MeshInstance3D.new()
			var kbm := BoxMesh.new(); kbm.size = Vector3(2.15, 0.14, 0.14)
			kbr.mesh = kbm; kbr.position = Vector3(side_sgn * 14.32, 9.48, pz)
			kbr.rotation.z = side_sgn * -0.78; kbr.layers = lmask
			kbr.material_override = mats_ref.call("mat", "pf.walnut") as Material
			z.add_child(kbr)
		var b_can := MeshInstance3D.new()
		var b_bm := BoxMesh.new(); b_bm.size = Vector3(3.60, 0.08, 13.2)
		b_can.mesh = b_bm; b_can.position = Vector3(side_sgn * 13.95, 10.35, -2.0)
		b_can.rotation.z = side_sgn * 0.22; b_can.layers = lmask
		b_can.material_override = mats_ref.call("mat", "pf.awning.saf" if side_sgn < 0 else "pf.awning.ind") as Material
		z.add_child(b_can)

	# ANCIENT CARVED WAYSIDE SHRINE at (-5.6, 5.20, +8.2) symmetrically balancing FAIR-DAY BELL (+6.2, 5.20, +8.4) -> unobstructed central stair sightline!
	k.call("bx", "pf.basalt",   Vector3(-5.6, 5.44, 8.2), Vector3(2.60, 0.48, 2.60), true)
	k.call("bx", "pf.trav",     Vector3(-5.6, 5.84, 8.2), Vector3(2.10, 0.32, 2.10), true)
	for sx4: float in [-0.78, 0.78]:
		for sz4: float in [-0.78, 0.78]:
			k.call("bx", "pf.basalt.d", Vector3(-5.6 + sx4, 7.12, 8.2 + sz4), Vector3(0.26, 2.28, 0.26), true)
	k.call("bx", "pf.kashi",    Vector3(-5.6, 8.38, 8.2), Vector3(2.28, 0.24, 2.28), false)
	k.call("bx", "pf.celadon",  Vector3(-5.6, 8.76, 8.2), Vector3(1.58, 0.52, 1.58), false)
	k.call("cyl", "pf.gilt",    Vector3(-5.6, 9.42, 8.2), 0.12, 0.85, 10, false)
	# Incense bowl & glowing charcoal ember inside the Wayside Shrine
	k.call("cyl", "pf.bronze",  Vector3(-5.6, 6.32, 8.2), 0.34, 0.64, 14, true)
	k.call("cyl", "pf.ember",   Vector3(-5.6, 6.66, 8.2), 0.24, 0.06, 12, false)
	# Fair-Day Bronze Bell [E: use] solidly hung from carved walnut headstock yoke & forged wrought-iron straps into lintel (fixes P0-1!)
	for bpx: float in [5.4, 7.0]:
		k.call("bx", "pf.walnut", Vector3(bpx, 6.80, 8.4), Vector3(0.22, 3.20, 0.22), true)
	k.call("bx", "pf.cedar",     Vector3(6.2, 8.46, 8.4), Vector3(2.20, 0.26, 0.32), false)
	k.call("bx", "pf.roof.tile", Vector3(6.2, 8.72, 8.4), Vector3(2.40, 0.18, 0.86), false)
	# Heavy carved headstock yoke beam + twin iron suspension straps + vertical iron crown rod + clapper & hemp pull-rope!
	k.call("bx",  "pf.walnut", Vector3(6.2, 8.16, 8.4), Vector3(1.56, 0.16, 0.22), false)
	for st_x: float in [5.92, 6.48]:
		k.call("bx", "pf.iron", Vector3(st_x, 8.32, 8.4), Vector3(0.07, 0.42, 0.28), false)
	k.call("cyl", "pf.iron",   Vector3(6.2, 8.22, 8.4), 0.06, 0.56, 10, false)     # bolted crown suspension spindle (7.94..8.50!)
	k.call("cyl", "pf.bronze", Vector3(6.2, 7.42, 8.4), 0.07, 0.16, 10, false)     # hanging bronze clapper ball!
	k.call("cyl", "pf.reed",   Vector3(6.48, 7.56, 8.4), 0.022, 1.12, 8, false)    # braided bell-pull rope!
	var bprof: Array[Vector2] = [Vector2(0.08, 0.64), Vector2(0.20, 0.44), Vector2(0.32, 0.12), Vector2(0.38, 0.0)]
	k.call("lathe_at", "pf.brass", Vector2(6.2, 8.4), bprof, 16, 7.44)
	Parts.xanadu_sign(z, Vector3(6.2, 6.45, 8.41), Vector3(0, 0, 0), "GREAT_FAIR", "VENSDE_SAARDE", lmask, Color(0.14, 0.12, 0.24), 1.40, 0.72)
	k.call("bx", "pf.walnut", Vector3(6.2, 6.45, 8.36), Vector3(1.64, 0.94, 0.08), false)   # kit-merged frame proud around plaque -> green [Alt] 'read' outline!
	Parts.archival_chest(k, Vector3(3.3, 5.20, 8.20), "pf.carv.w", "pf.gilt")              # Fair-Master's Brass Coin Coffer -> blue [Alt] 'store' outline!

	# ---- 4. ALL 32 CANON COLLAPSIBLE STRIPED FAIR STALLS (12 West + 12 East + 8 North = 32 EXACT!)
	# Returns live stall_awnings array so host toggles Fair-Day (Vensḍē/Sa'arḍē) vs Off-Day fold!
	var stall_awnings: Array[Node3D] = []
	var wares_cycle := ["silk", "spice", "cacao", "salt", "lacquer", "wax"]
	var awning_cycle := ["pf.awning.saf", "pf.awning.ind", "pf.awning.crim"]
	var st_i := 0
	# 12 West Bazaar Stalls (6 outer x=-25.8 facing East + 6 inner x=-17.8 facing West; >= 3.3 m pitch, z=0 portal clear!)
	for sz: float in [-12.0, -8.5, -5.0, 3.6, 7.0, 10.4]:
		stall_awnings.append(Parts.fair_stall(k, z, Vector3(-25.8, 5.20, sz),  90.0, awning_cycle[st_i % 3], wares_cycle[st_i % 6], lmask, mats_ref))
		st_i += 1
		stall_awnings.append(Parts.fair_stall(k, z, Vector3(-17.8, 5.20, sz), -90.0, awning_cycle[st_i % 3], wares_cycle[st_i % 6], lmask, mats_ref))
		st_i += 1
	# 12 East Bazaar Stalls (6 outer x=+25.8 skipping Cacao doors at z=-8.0 & z=+5.0 + 6 inner x=+17.8 at 4.0 m pitch!)
	for sz_eo: float in [-12.0, -4.5, -1.3, 1.9, 8.2, 11.4]:
		stall_awnings.append(Parts.fair_stall(k, z, Vector3( 25.8, 5.20, sz_eo), -90.0, awning_cycle[st_i % 3], wares_cycle[st_i % 6], lmask, mats_ref))
		st_i += 1
	for sz_ei: float in [-11.8, -7.8, -3.8, 0.2, 4.2, 8.2]:
		stall_awnings.append(Parts.fair_stall(k, z, Vector3( 17.8, 5.20, sz_ei),  90.0, awning_cycle[st_i % 3], wares_cycle[st_i % 6], lmask, mats_ref))
		st_i += 1
	# 8 North Fair Promenade Stalls (4 West [-24..-10] + 4 East [+10..+24], facing South yaw = 0, leaving central 14 m Caravan approach wide open!)
	for nx_s: float in [-24.0, -20.2, -16.4, -12.6, 12.6, 16.4, 20.2, 24.0]:
		stall_awnings.append(Parts.fair_stall(k, z, Vector3(nx_s, 5.20, -15.4), 0.0, awning_cycle[st_i % 3], wares_cycle[st_i % 6], lmask, mats_ref))
		st_i += 1
	z.set_meta("stall_awnings", stall_awnings)

	# Overhead Festive Pennant Lines strung cleanly ABOVE bleacher posts (y=11.35) & toggled off on Off-Days!
	var pen_node := Node3D.new()
	pen_node.name = "FairPennants"
	z.add_child(pen_node)
	for fz: float in [-8.2, -2.0, 4.2]:
		var lmi := MeshInstance3D.new()
		var lbm := BoxMesh.new(); lbm.size = Vector3(30.4, 0.04, 0.04)
		lmi.mesh = lbm; lmi.position = Vector3(0.0, 11.35, fz); lmi.layers = lmask
		lmi.material_override = mats_ref.call("mat", "pf.copper") as Material
		pen_node.add_child(lmi)
		for fi in 13:
			var fx := -13.2 + float(fi) * 2.2
			var pm := "pf.saffron.c" if fi % 3 == 0 else ("pf.azure.c" if fi % 3 == 1 else "pf.lacquer")
			var pmi := MeshInstance3D.new()
			var pbm := BoxMesh.new(); pbm.size = Vector3(0.56, 0.62, 0.03)
			pmi.mesh = pbm; pmi.position = Vector3(fx, 11.02, fz); pmi.layers = lmask
			pmi.material_override = mats_ref.call("mat", pm) as Material
			pen_node.add_child(pmi)
	z.set_meta("fair_pennants", pen_node)

	# ---- 5. FAIRGROUND ROAST-PIT TAVERN & CACAO-TEA COURT (X[-30..-14], Z[+12..+18], y = +5.20 m!)
	# Shaded timber pergola with blazing sunken brick roast-pit hearth, turning iron spit, realistic copper samovar & seated trestle tables!
	for tx: float in [-29.2, -22.0, -14.8]:
		for tz: float in [12.5, 17.5]:
			k.call("bx", "pf.trav.d", Vector3(tx, 5.60, tz), Vector3(0.54, 0.80, 0.54), true)
			k.call("bx", "pf.walnut", Vector3(tx, 7.65, tz), Vector3(0.28, 3.30, 0.28), true)
	k.call("bx", "pf.walnut",      Vector3(-22.0, 9.40, 15.0), Vector3(15.6, 0.26, 6.0), false)
	k.call("bx", "pf.awning.crim", Vector3(-22.0, 9.62, 15.0), Vector3(15.4, 0.10, 5.8), false)
	for rx_t: float in [-27.0, -24.5, -19.5, -17.0]:
		k.call("bx", "pf.cedar", Vector3(rx_t, 9.16, 15.0), Vector3(0.18, 0.22, 5.6), false)
	# South retaining balustrade along z = +17.75 overlooking the Fair Warehouse roof below!
	k.call("bx", "pf.trav.d", Vector3(-22.0, 5.75, 17.75), Vector3(15.4, 1.10, 0.42), true)
	# Blazing Brick Roast-Pit Hearth at (-18.6, 5.20, 16.1) with recessed coal bed, golden turning skewers, cauldron & firewood!
	k.call("bx",  "pf.basalt.d", Vector3(-18.6, 5.30, 16.1), Vector3(2.80, 0.20, 1.85), true)
	k.call("bx",  "pf.brick.d",  Vector3(-18.6, 5.68, 16.1), Vector3(2.50, 0.64, 1.56), true)
	k.call("bx",  "pf.trav.d",   Vector3(-18.6, 6.04, 15.40), Vector3(2.56, 0.10, 0.22), false)
	k.call("bx",  "pf.trav.d",   Vector3(-18.6, 6.04, 16.80), Vector3(2.56, 0.10, 0.22), false)
	k.call("bx",  "pf.ember",    Vector3(-18.6, 6.08, 16.10), Vector3(2.05, 0.16, 1.12), false)
	k.call("bx",  "pf.iron",     Vector3(-18.6, 6.66, 16.10), Vector3(2.35, 0.06, 0.06), false)
	for sx_r: float in [-19.72, -17.48]:
		k.call("bx", "pf.iron", Vector3(sx_r, 6.36, 16.10), Vector3(0.09, 0.72, 0.09), false)
	# Twin golden-glazed turning roast cuts on the iron spit + simmering copper tea cauldron + split firewood logs!
	for r_off: float in [-0.42, 0.36]:
		var rmi := MeshInstance3D.new()
		var rcm := CylinderMesh.new(); rcm.top_radius = 0.17; rcm.bottom_radius = 0.19; rcm.height = 0.56; rcm.radial_segments = 12
		rmi.mesh = rcm; rmi.position = Vector3(-18.6 + r_off, 6.66, 16.10); rmi.rotation.z = PI * 0.5; rmi.layers = lmask
		rmi.material_override = mats_ref.call("mat", "pf.terra") as Material
		z.add_child(rmi)
	k.call("cyl", "pf.copper",  Vector3(-19.45, 6.30, 16.35), 0.26, 0.42, 12, false)
	k.call("cyl", "pf.iron",    Vector3(-17.80, 6.26, 16.35), 0.24, 0.34, 12, false)
	for fwi in 3:
		var fw_mi := MeshInstance3D.new()
		var fw_cm := CylinderMesh.new(); fw_cm.top_radius = 0.09; fw_cm.bottom_radius = 0.10; fw_cm.height = 0.85; fw_cm.radial_segments = 8
		fw_mi.mesh = fw_cm; fw_mi.position = Vector3(-16.95, 5.30 + float(fwi) * 0.16, 16.2 + float(fwi % 2) * 0.12)
		fw_mi.rotation.x = PI * 0.5; fw_mi.layers = lmask
		fw_mi.material_override = mats_ref.call("mat", "pf.bark") as Material
		z.add_child(fw_mi)
	Parts.hanging_lamp(z, Vector3(-22.0, 8.25, 15.2), 9.25, "pf.glow.fire", "iron")
	# Carved Tavern Trestle Table with wide leg clearance & benches matching SEATS tavern_1..4 (ZERO clipping!)
	Parts.writing_desk(k, Vector3(-24.0, 5.20, 15.30), 3.40)
	Parts.tea_samovar(k, Vector3(-24.0, 6.04, 15.30), z, lmask)
	Parts.low_stool(k, Vector3(-24.0, 5.20, 13.68), 2.90, "pf.saffron.c")
	Parts.low_stool(k, Vector3(-24.0, 5.20, 16.92), 2.90, "pf.saffron.c")
	Parts.xanadu_sign(z, Vector3(-22.0, 8.85, 12.40), Vector3(0, 180, 0), "ROAST_COURT", "CACAO_TEA", lmask, Color(0.40, 0.14, 0.10), 2.20, 0.66)

	# ---- 6. 105 MUNICIPAL ELECTRIC STREETLAMP GLOBES HERE (+ 10 on Quays = EXACT 115 ELECTRIC GLOBES!)
	# All globes share host.get_electric_bulb_mat() -> Dynamo Knife-Switch toggles ALL 115 LIVE!
	var bulb_mat: Material = host.call("get_electric_bulb_mat") as Material
	var globe_count := 10  # 10 already built on Zone I Quays
	var posts_3: Array[Vector3] = [
		# Framing the Exhibition Ring & Grand Stair (12 triple-globe standards = 36 globes; south pair widened to ±8.6 clearing shrine & bell!)
		Vector3(-10.4, 5.20, 10.6), Vector3(10.4, 5.20, 10.6),
		Vector3(-10.4, 5.20,  4.8), Vector3(10.4, 5.20,  4.8),
		Vector3(-10.4, 5.20, -2.0), Vector3(10.4, 5.20, -2.0),
		Vector3(-10.4, 5.20, -9.8), Vector3(10.4, 5.20, -9.8),
		Vector3(-8.6, 5.20,  11.4), Vector3( 8.6, 5.20,  11.4),
		Vector3(-6.8, 5.20, -13.6), Vector3( 6.8, 5.20, -13.6),
		# West & East Bazaar Malls (12 triple-globe standards = 36 globes)
		Vector3(-21.8, 5.20,  9.2), Vector3(-21.8, 5.20,  3.2), Vector3(-21.8, 5.20, -2.8), Vector3(-21.8, 5.20, -8.8),
		Vector3(-21.8, 5.20, -13.6), Vector3(-21.8, 5.20, -19.8),
		Vector3( 21.8, 5.20,  9.2), Vector3( 21.8, 5.20,  3.2), Vector3( 21.8, 5.20, -2.8), Vector3( 21.8, 5.20, -8.8),
		Vector3( 21.8, 5.20, -13.6), Vector3( 21.8, 5.20, -19.8),
		# North Promenade & Caravan Apron (9 triple-globe standards = 27 globes)
		Vector3(-15.0, 5.20, -20.6), Vector3(-9.0, 5.20, -20.6), Vector3(-3.0, 5.20, -20.6),
		Vector3(  3.0, 5.20, -20.6), Vector3( 9.0, 5.20, -20.6), Vector3(15.0, 5.20, -20.6),
		Vector3(-26.8, 5.20,  11.4), Vector3(26.8, 5.20,  11.4), Vector3( 0.0, 5.20, -13.6),
	]
	for pp: Vector3 in posts_3:
		globe_count += Parts.electric_lamp_post(k, z, pp, lmask, bulb_mat, 3, 4.5)
	# Plus 2 triple-globe standards flanking Roast-Pit Tavern & East Terrace Stair (+6 = EXACT 115 GLOBES!)
	globe_count += Parts.electric_lamp_post(k, z, Vector3(-15.0, 5.20, 11.4), lmask, bulb_mat, 3, 4.4)
	globe_count += Parts.electric_lamp_post(k, z, Vector3( 15.0, 5.20, 11.4), lmask, bulb_mat, 3, 4.4)
	z.set_meta("electric_globe_count", globe_count)

	# Pooled Warm Golden-Amber Electric OmniLights (5 lights within budget -> blaze dramatically at Dusk!)
	var oval_lights: Array[OmniLight3D] = []
	oval_lights.append(z.call("lamp", Vector3(  0.0, 8.6, -2.0), Color(1.00, 0.78, 0.36), 6.2, 36.0, false))
	oval_lights.append(z.call("lamp", Vector3(-21.0, 8.4,  0.0), Color(1.00, 0.76, 0.34), 5.2, 32.0, false))
	oval_lights.append(z.call("lamp", Vector3( 21.0, 8.4,  0.0), Color(1.00, 0.76, 0.34), 5.2, 32.0, false))
	oval_lights.append(z.call("lamp", Vector3(  0.0, 8.4, -17.0), Color(1.00, 0.76, 0.34), 5.0, 32.0, false))
	# Roast-Pit Tavern blazing orange hearth firelight (stays lit even when Dynamo is off!)
	z.call("lamp", Vector3(-19.8, 7.2, 15.8), Color(1.00, 0.48, 0.12), 8.6, 16.0, true)
	z.set_meta("oval_electric_lights", oval_lights)

	# ---- 7. Interactive Prompts ([E] & [Alt]) — splits 'use' (yellow) vs 'read' (green) cleanly!
	z.call("u", "fair_bell", Vector3(6.2, 7.5, 8.4), "Ring the Twice-Weekly Great Fair Bronze Bell", func() -> void:
		host.call("action_ring_fair_bell")
	)
	z.call("u", "fair_price_board", Vector3(6.2, 6.4, 8.6), "Read the Fairground Tariff & Schedule Board", func() -> void:
		host.call("note", "fair_price_board")
	, "read")
	z.call("u", "fair_tally_coffer", Vector3(3.3, 6.0, 8.2), "Open the Fair-Master's Brass Ticket & Coin Coffer", func() -> void:
		host.call("open_chest", "quays_tally_basket")
	, "store")
	z.call("u", "wayside_shrine", Vector3(-5.6, 6.5, 8.2), "Light Juniper Incense at the Wayside Shrine", func() -> void:
		host.call("action_shrine_incense")
	)
	z.call("u", "ringmaster_podium", Vector3(0.0, 6.5, -10.0), "Step to the Exhibition Ringmaster's Podium", func() -> void:
		host.call("action_ringmaster_podium")
	)
	z.call("u", "roast_pit", Vector3(-18.6, 6.4, 15.5), "Warm Hands & Sample Cacao-Tea at the Roast-Pit Court", func() -> void:
		host.call("action_roast_pit")
	)
