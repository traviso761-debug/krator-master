extends RefCounted
## ZONE I: lake_quays — Lake Erehwon Stone Ferry Quays (+0.80 m), Wharf Timber Jib Crane [E],
## Ceremonial Xanadui Dragon-Boat Boathouse & Race Drum [E], West Fish-Tally Wharf [E],
## Harbour Ticket Gate & 10-Riser Customs Ascent Portico (+0.80 -> +2.40 m),
## PLUS the unified subterranean bedrock poché monolith, solid split Lake Erehwon water volume,
## and full north-shore panoramic scenery (Lake Erehwon, Grēṭ-Āil, Swīṭ Siṭrīm & Former Heir's Keep)!

const Parts := preload("res://pher_fairground/pf_parts.gd")
const Dress := preload("res://pher_fairground/pf_dress.gd")


static func build(z: Node3D) -> void:
	Dress.dress_quays(z)   # working clutter (pf_dress.gd)
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. UNIFIED CONTINUOUS BEDROCK & SEAWALL POCHÉ BASE + SOLID SPLIT LAKE EREHWON WATER!
	# Continuous bedrock foundation y = -5.40 .. -1.94 across entire precinct X[-50..+50] x Z[-45.2..+48.9],
	# cleanly split across BOTH x = 0.0 (N-S long cut) and z = +11.2 (E-W cross cut) for airtight poché!
	k.call("bx", "pf.poche", Vector3(-25.00, -3.68, -17.00), Vector3(50.00, 3.44, 56.40), false)
	k.call("bx", "pf.poche", Vector3( 25.00, -3.68, -17.00), Vector3(50.00, 3.44, 56.40), false)
	k.call("bx", "pf.poche", Vector3(-25.00, -3.68,  30.03), Vector3(50.00, 3.44, 37.66), false)
	k.call("bx", "pf.poche", Vector3( 25.00, -3.68,  30.03), Vector3(50.00, 3.44, 37.66), false)

	# Upper solid earth/basalt mass beneath the +5.20 m Fair Oval & Industrial Wings (Z[-45.2..+12], y = -1.96 .. +4.72)
	# Split cleanly into 4 quadrants across x = 0.0 & z = +11.2 so BOTH cuts show one solid dark poché monolith!
	k.call("bx", "pf.poche", Vector3(-25.00,  1.38, -17.00), Vector3(50.00, 6.64, 56.40), false)
	k.call("bx", "pf.poche", Vector3( 25.00,  1.38, -17.00), Vector3(50.00, 6.64, 56.40), false)
	k.call("bx", "pf.poche", Vector3(-25.00,  1.38,  11.60), Vector3(50.00, 6.64,  0.80), false)
	k.call("bx", "pf.poche", Vector3( 25.00,  1.38,  11.60), Vector3(50.00, 6.64,  0.80), false)
	# Solid earth beneath Zone I quay & stair core (cut cleanly around dragon-boat wet slip X[27.4..34.0] x Z[39.8..44.6]!)
	k.call("bx", "pf.poche", Vector3(-15.02, -0.84,  39.47), Vector3(29.88, 2.24, 18.82), false)
	k.call("bx", "pf.poche", Vector3( 13.72, -0.84,  39.47), Vector3(27.28, 2.24, 18.82), false)
	k.call("bx", "pf.poche", Vector3( 30.70, -0.84,  34.90), Vector3( 6.50, 2.24,  9.70), false)
	k.call("bx", "pf.poche", Vector3( 30.70, -0.84,  46.75), Vector3( 6.50, 2.24,  4.25), false)
	# Solid basalt seawall podium under Zone II East Wing & Zone VII SE terrace (X[14..46], Z[18..34], y = -1.96..+1.94)
	k.call("bx", "pf.poche", Vector3( 30.00, -0.02,  26.00), Vector3(31.88, 3.88, 15.88), false)
	# Solid retaining core under Z[12..18] flanking oval_ascent_stair (X[-50..-8] and X[+8..+50], y = -1.96..+4.72)
	k.call("bx", "pf.poche", Vector3(-29.00,  1.38,  15.00), Vector3(41.88, 6.64,  5.88), false)
	k.call("bx", "pf.poche", Vector3( 39.00,  1.38,  15.00), Vector3(21.88, 6.64,  5.88), false)
	k.call("bx", "pf.poche", Vector3( 11.00,  1.38,  15.00), Vector3( 5.88, 6.64,  5.88), false)
	k.call("bx", "pf.poche", Vector3( 21.00,  0.00,  15.00), Vector3(13.88, 3.92,  5.88), false)
	# Solid core under oval_ascent_stair (X[-8..+8], Z[12..18], y = -1.96..+1.94, split at x = 0.0!)
	k.call("bx", "pf.poche", Vector3( -4.02, -0.02,  15.00), Vector3( 7.90, 3.88,  5.88), false)
	k.call("bx", "pf.poche", Vector3(  4.02, -0.02,  15.00), Vector3( 7.90, 3.88,  5.88), false)
	# Solid Lake Erehwon Water Volume south of the stone seawall (Z[48.92..66], y = -3.80..0.00, split cleanly at x = 0.0!)
	k.call("bx", "pf.lake",  Vector3(-25.02, -1.90,  57.46), Vector3(49.92, 3.80, 17.08), false)
	k.call("bx", "pf.lake",  Vector3( 25.02, -1.90,  57.46), Vector3(49.92, 3.80, 17.08), false)
	k.call("bx", "pf.poche", Vector3(-25.02, -4.60,  57.46), Vector3(49.88, 1.56, 17.08), false)
	k.call("bx", "pf.poche", Vector3( 25.02, -4.60,  57.46), Vector3(49.88, 1.56, 17.08), false)

	# ---- 2. Walkable Basalt & Travertine Quay Decks at y = +0.80 m (split cleanly at x = 0.0!)
	# ferry_quay_center [-16..+16] x [+34..+48]
	k.call("bx", "pf.basalt", Vector3( -8.0, 0.55, 41.0), Vector3(16.0, 0.50, 14.0), true)
	k.call("bx", "pf.basalt", Vector3(  8.0, 0.55, 41.0), Vector3(16.0, 0.50, 14.0), true)
	# quay_entry_portico [-14..+14] x [+30..+34]
	k.call("bx", "pf.trav.d", Vector3( -7.0, 0.55, 32.0), Vector3(14.0, 0.50,  4.0), true)
	k.call("bx", "pf.trav.d", Vector3(  7.0, 0.55, 32.0), Vector3(14.0, 0.50,  4.0), true)
	# dragon_boathouse [+16..+34] x [+34..+48] wrapped cleanly around a REAL WET LAUNCH SLIPWAY CANAL (X[27.4..34.4] x Z[40.0..44.4], water y=0.0!)
	k.call("bx", "pf.basalt", Vector3( 21.7, 0.55, 41.0), Vector3(11.4, 0.50, 14.0), true)   # West dry floor (x=16.0..27.4)
	k.call("bx", "pf.basalt", Vector3( 30.7, 0.55, 37.0), Vector3( 6.6, 0.50,  6.0), true)   # North dry slip pier (x=27.4..34.0, z=34.0..40.0)
	k.call("bx", "pf.basalt", Vector3( 30.7, 0.55, 46.2), Vector3( 6.6, 0.50,  3.6), true)   # South dry slip pier (x=27.4..34.0, z=44.4..48.0)
	# Recessed Wet Launch Slipway Canal (basalt walls + canal bed + shimmering Lake Erehwon water opening straight through east water-gate!)
	k.call("bx", "pf.basalt.d", Vector3(30.9, -1.55, 42.2), Vector3(7.4, 0.40, 4.8), true)
	k.call("bx", "pf.basalt.d", Vector3(27.3, -0.45, 42.2), Vector3(0.32, 2.20, 4.8), true)
	k.call("bx", "pf.basalt.d", Vector3(30.8, -0.45, 39.92), Vector3(7.0, 2.20, 0.24), true)
	k.call("bx", "pf.basalt.d", Vector3(30.8, -0.45, 44.48), Vector3(7.0, 2.20, 0.24), true)
	k.call("bx", "pf.lake",     Vector3(31.2, -0.68, 42.2), Vector3(7.6, 1.36, 4.38), false)
	# Low dressed stone slipway mooring curbs framing the wet canal (0.36 m high -> WalkAudit leaks = 0 while revealing wet slip & water-gate!)
	k.call("bx", "pf.trav.d", Vector3(30.8, 0.98, 39.96), Vector3(6.8, 0.36, 0.28), true)
	k.call("bx", "pf.trav.d", Vector3(30.8, 0.98, 44.44), Vector3(6.8, 0.36, 0.28), true)
	k.call("bx", "pf.trav.d", Vector3(27.45, 0.96, 42.2), Vector3(0.32, 0.32, 4.24), true)
	# Warm oiled oak rear boatwright deck + SLOPED TIMBER LAUNCHING ROLLER SKIDS descending smoothly from y=+0.80 down into water (y=-0.10)!
	k.call("bx", "pf.oak", Vector3(22.9, 0.818, 42.2), Vector3(8.4, 0.032, 3.60), false)
	for skz: float in [41.15, 43.25]:
		var skid := MeshInstance3D.new()
		var sbm := BoxMesh.new(); sbm.size = Vector3(7.80, 0.16, 0.24)
		skid.mesh = sbm; skid.position = Vector3(30.8, 0.34, skz); skid.rotation.z = -0.115; skid.layers = lmask
		skid.material_override = mats_ref.call("mat", "pf.oak") as Material
		z.add_child(skid)
	for rli in 6:
		var rlx := 27.6 + float(rli) * 1.25
		var rly := 0.72 - float(rli) * 0.145
		k.call("bx", "pf.walnut", Vector3(rlx, rly, 42.2), Vector3(0.18, 0.14, 2.60), false)
	# Dressed travertine lower plinth cladding beneath Two Horns south wall inside Dragon-Boat Boathouse (hides dark poché!)
	k.call("bx", "pf.trav.d", Vector3( 17.0, 1.60, 34.18), Vector3( 5.80, 1.60, 0.34), false)
	k.call("bx", "pf.trav.d", Vector3( 26.2, 1.60, 34.18), Vector3( 4.10, 1.60, 0.34), false)
	# west_wharf_walk [-30..-16] x [+34..+48]
	k.call("bx", "pf.basalt", Vector3(-23.0, 0.55, 41.0), Vector3(14.0, 0.50, 14.0), true)
	# Battered basalt seawall facing south into Lake Erehwon (z = +48.02..+48.90, y = -2.0..+0.78 -> 0 coplanar!)
	k.call("bx", "pf.basalt.d", Vector3(-15.02, -0.61, 48.46), Vector3(29.92, 2.78, 0.88), false)
	k.call("bx", "pf.basalt.d", Vector3( 17.02, -0.61, 48.46), Vector3(33.92, 2.78, 0.88), false)
	# Continuous low carved stone seawall coping & mooring bollards along z = +47.82 (keeps WalkAudit leaks = 0 while preserving full lake view!)
	k.call("bx", "pf.trav.d", Vector3(-15.0, 1.24, 47.80), Vector3(30.0, 0.88, 0.42), true)
	k.call("bx", "pf.trav.d", Vector3( 17.0, 1.24, 47.80), Vector3(34.0, 0.88, 0.42), true)
	for bx_m: float in [-28.0, -21.0, -14.0, -7.0, 0.0, 7.0, 14.0, 22.0, 30.0]:
		k.call("cyl", "pf.basalt.d", Vector3(bx_m, 1.48, 47.80), 0.24, 0.60, 10, true)
		k.call("cyl", "pf.brass",    Vector3(bx_m, 1.80, 47.80), 0.27, 0.08, 10, false)
	# East Boathouse Wall with FULL-HEIGHT WATER-GATE ARCH (z=39.8..44.6, y=-0.02..+4.80 — ZERO blocking sill, dragon boat launches straight to Lake Erehwon!)
	k.call("wall", "pf.trav.d", Vector3( 34.0, -0.20, 34.0), Vector3( 34.0, -0.20, 48.0), 6.60, 0.65, [
		{"u": 8.2, "w": 4.6, "y": -0.02, "h": 4.82, "orders": 1, "head": "point"},
	])
	# Retaining wing wall closing gap between quay_entry_portico (x=-14) & west_wharf (z=34)
	k.call("wall", "pf.basalt", Vector3(-30.0, 0.80, 34.0), Vector3(-14.0, 0.80, 34.0), 5.4, 0.65, [])
	k.call("bx",   "pf.trav.d", Vector3(-14.0, 2.20, 32.0), Vector3(0.65, 4.40, 4.00), true)

	# ---- 3. Monumental Harbour Ticket Gate & 10-Riser Customs Ascent Stair (+0.80 -> +2.40 m!)
	k.call("stair_flight", "pf.trav", Vector3(0.0, 0.80, 33.8), Vector3(0.0, 2.40, 30.8), 6.20, 10)
	k.call("bx", "pf.trav", Vector3(-1.60, 1.60, 30.4), Vector3(3.20, 1.60, 0.90), true)
	k.call("bx", "pf.trav", Vector3( 1.60, 1.60, 30.4), Vector3(3.20, 1.60, 0.90), true)
	# Harbour Ticket Pishtaq Archway at z = 34.0 framing the arrival off the Erehwon ferry!
	k.call("wall", "pf.plaster", Vector3(-14.0, 0.80, 34.0), Vector3(14.0, 0.80, 34.0), 5.4, 0.70, [
		{"u": 14.0, "w": 6.4, "y": -0.02, "h": 4.22, "orders": 1, "head": "point"},
	])
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "pf.trav.d", Vector3(sx * 4.10, 3.60, 34.0), Vector3(1.50, 5.60, 1.15), true)
		k.call("bx", "pf.kashi",  Vector3(sx * 4.10, 3.55, 34.62), Vector3(0.96, 4.20, 0.08), false)
		k.call("bx", "pf.ochre",  Vector3(sx * 9.50, 3.40, 34.42), Vector3(7.40, 1.10, 0.14), false)
		# Dressed travertine coastal water-table base plinth along the plaster quay wall (grounds wall cleanly onto basalt pavers!)
		k.call("bx", "pf.trav.d", Vector3(sx * 9.50, 1.14, 34.42), Vector3(8.60, 0.68, 0.20), false)
		# Carved stone blind pilasters & timber cargo cornice breaking up the harbour plaster wings
		for px_w: float in [6.4, 9.6, 12.6]:
			k.call("bx", "pf.trav.d", Vector3(sx * px_w, 3.50, 34.44), Vector3(0.42, 5.30, 0.24), false)
		k.call("bx", "pf.cedar", Vector3(sx * 9.50, 5.95, 34.62), Vector3(8.00, 0.22, 0.56), false)
	# Carved Calligraphic Harbour Customs Sign above the Ticket Arch (ZERO English!)
	Parts.xanadu_sign(z, Vector3(0.0, 5.55, 34.50), Vector3(0, 0, 0), "PHER_PORT", "CUSTOMS_QUAY", lmask, Color(0.10, 0.22, 0.28), 3.60, 0.96)
	# Solid section poché plug inside arch spandrel right behind x = -0.08!
	k.call("bx", "pf.poche", Vector3(-0.08, 5.60, 34.0), Vector3(0.14, 1.12, 0.56), false)
	# Ceiling slab over quay_entry_portico (y = 6.20..6.78, split at x = 0.0!)
	k.call("bx", "pf.trav.d", Vector3(-7.0, 6.48, 32.0), Vector3(14.0, 0.56, 4.20), true)
	k.call("bx", "pf.trav.d", Vector3( 7.0, 6.48, 32.0), Vector3(14.0, 0.56, 4.20), true)

	# ---- 4. Ceremonial Xanadui Dragon-Boat Boathouse & Slip (X[+16..+34], Z[+34..+48], y = +0.80 m!)
	# Open-front timber-trussed boathouse roof on massive cedar piers + 10-riser stair up to Two Horns Factor House!
	for px: float in [16.5, 22.0, 28.0, 33.4]:
		k.call("bx", "pf.trav.d", Vector3(px, 1.25, 46.8), Vector3(0.68, 0.90, 0.68), true)
		k.call("bx", "pf.walnut", Vector3(px, 3.80, 46.8), Vector3(0.36, 4.40, 0.36), true)
		k.call("bx", "pf.carv.w", Vector3(px, 5.68, 46.8), Vector3(0.48, 0.32, 0.92), false)
	# Continuous longitudinal walnut lakeside plate beam uniting all 4 boathouse piers cleanly!
	k.call("bx", "pf.walnut", Vector3(25.0, 5.96, 46.8), Vector3(17.8, 0.34, 0.36), false)
	for rz: float in [36.5, 40.5, 44.5]:
		k.call("bx", "pf.walnut", Vector3(25.0, 5.96, rz), Vector3(18.0, 0.32, 0.32), false)
		k.call("bx", "pf.cedar",  Vector3(25.0, 6.32, rz), Vector3(17.4, 0.24, 0.24), false)
	# Tiered terracotta boathouse roof (ZERO open corner gaps!)
	k.call("bx", "pf.walnut",    Vector3(25.0, 6.56, 41.0), Vector3(18.8, 0.28, 14.8), true)
	k.call("bx", "pf.roof.tile", Vector3(25.0, 6.86, 41.0), Vector3(17.6, 0.28, 13.6), false)
	k.call("bx", "pf.roof.tile", Vector3(25.0, 7.14, 41.0), Vector3(13.2, 0.26, 9.6), false)
	k.call("bx", "pf.kashi",     Vector3(25.0, 7.36, 41.0), Vector3( 7.4, 0.18, 5.2), false)
	# 10-Riser Stone Stair rising +0.80 -> +2.40 m from Dragon-Boat Boathouse directly into Two Horns Factor House!
	k.call("stair_flight", "pf.trav", Vector3(22.0, 0.80, 37.2), Vector3(22.0, 2.40, 34.2), 3.20, 10)
	k.call("bx", "pf.trav.d", Vector3(20.15, 1.55, 35.6), Vector3(0.45, 1.50, 3.20), true)
	k.call("bx", "pf.trav.d", Vector3(23.85, 1.55, 35.6), Vector3(0.45, 1.50, 3.20), true)
	# Ceremonial Xanadui Dragon-Boat cradled on slipway skids pointed straight out the open wet water-gate + Championship Oars on flanking piers!
	Parts.dragon_boat(z, Vector3(25.5, 0.96, 42.2), 0.0, lmask, mats_ref)
	(k.get("k") as RefCounted).call("sol_box", 19.6, 0.80, 41.45, 27.22, 2.0, 42.95)   # the hull is solid: walkers go round it
	# Horizontal carved walnut cleat racks bolted strictly to north (z=35.0..38.8) & south (z=45.2..47.4) solid masonry piers!
	for cl_z: Array in [[36.9, 3.30], [46.3, 2.10]]:
		k.call("bx", "pf.walnut", Vector3(33.62, 2.35, float(cl_z[0])), Vector3(0.10, 0.14, float(cl_z[1])), false)
		k.call("bx", "pf.walnut", Vector3(33.62, 3.25, float(cl_z[0])), Vector3(0.10, 0.14, float(cl_z[1])), false)
	var oar_zs: Array[float] = [35.65, 36.85, 38.05, 45.55, 46.30, 47.05]
	for oi in oar_zs.size():
		var oz: float = oar_zs[oi]
		var oar_m := "pf.lacquer.b" if oi == 2 else "pf.lacquer"  # Oar #2 = Charred storm-salvaged Grēṭ-Āil oar!
		k.call("bx", oar_m, Vector3(33.54, 2.80, oz), Vector3(0.07, 2.24, 0.12), false)
		k.call("bx", "pf.gilt" if oi != 2 else "pf.basalt.d", Vector3(33.51, 3.68, oz), Vector3(0.09, 0.56, 0.22), false)
	Parts.xanadu_sign(z, Vector3(25.0, 5.45, 47.06), Vector3(0, 0, 0), "DRAGON_SLIP", "NORTH_SHORE", lmask, Color(0.42, 0.10, 0.10), 2.40, 0.72)

	# ---- 5. Wharf Timber Jib Crane [E], Moored Native Xanadui Boats, Gangplank & West Fish-Tally Wharf [E]!
	var crane_rig := Parts.wharf_jib_crane(k, z, Vector3(-7.4, 0.80, 45.8), 18.0, lmask, mats_ref)
	z.set_meta("crane_rig", crane_rig)
	# Native Lake Erehwon Cargo Ferry & Fishing Boat moored cleanly off the stone seawall (z = 51..54, y = 0.0 m!)
	Parts.xanadu_cargo_ferry(z, Vector3(-1.5, 0.00, 52.8), 4.0, lmask, mats_ref)
	Parts.xanadu_fishing_boat(z, Vector3(-21.0, 0.00, 51.8), -12.0, lmask, mats_ref)
	Parts.xanadu_fishing_boat(z, Vector3( 15.5, 0.00, 52.5),  14.0, lmask, mats_ref)
	# Cleated oak ferry boarding gangplank & twin braided hemp mooring hawsers tying cargo ferry cleanly to quay bollards!
	var gpl := MeshInstance3D.new()
	var gbm := BoxMesh.new(); gbm.size = Vector3(1.42, 0.10, 3.60)
	gpl.mesh = gbm; gpl.position = Vector3(1.60, 1.48, 49.45); gpl.rotation.x = 0.09; gpl.layers = lmask
	gpl.material_override = mats_ref.call("mat", "pf.oak") as Material
	z.add_child(gpl)
	for gcx: float in [0.95, 2.25]:
		var grl := MeshInstance3D.new()
		var grb := BoxMesh.new(); grb.size = Vector3(0.08, 0.14, 3.60)
		grl.mesh = grb; grl.position = Vector3(gcx, 1.56, 49.45); grl.rotation.x = 0.09; grl.layers = lmask
		grl.material_override = mats_ref.call("mat", "pf.walnut") as Material
		z.add_child(grl)
	for mh_cfg: Array in [[Vector3(0.0, 1.56, 49.85), Vector3(0.08, -0.30, 0.0)], [Vector3(-6.2, 1.56, 49.85), Vector3(0.08, 0.36, 0.0)]]:
		var mh_mi := MeshInstance3D.new()
		var mh_cm := CylinderMesh.new(); mh_cm.top_radius = 0.038; mh_cm.bottom_radius = 0.038; mh_cm.height = 4.20; mh_cm.radial_segments = 8
		mh_mi.mesh = mh_cm; mh_mi.position = mh_cfg[0] as Vector3; mh_mi.rotation = Vector3(PI * 0.5 + 0.08, (mh_cfg[1] as Vector3).y, 0.0); mh_mi.layers = lmask
		mh_mi.material_override = mats_ref.call("mat", "pf.reed") as Material
		z.add_child(mh_mi)
	# West Fish-Tally Wharf: wooden drying racks, woven perch baskets & stacked trade cargo bales!
	Parts.stacked_barrels_and_crates(k, Vector3(-19.2, 0.80, 36.6), "pf.sack")
	Parts.stacked_barrels_and_crates(k, Vector3( 10.6, 0.80, 36.8), "pf.wax")
	Parts.stacked_barrels_and_crates(k, Vector3(  6.8, 0.80, 36.2), "pf.cacao.dark")
	for bi in 3:
		k.call("cyl", "pf.reed", Vector3(-24.2 + float(bi) * 1.15, 1.16, 44.2), 0.42, 0.72, 12, true)
		k.call("cyl", "pf.sack", Vector3(-24.2 + float(bi) * 1.15, 1.54, 44.2), 0.34, 0.08, 12, false)
	# Lush Swīṭ Siṭrīm reed clumps flanking the west shore & quay trees
	Parts.reed_clump(k, Vector3(-29.2, 0.00, 48.6), 1.35, z, lmask, mats_ref)
	Parts.reed_clump(k, Vector3(-32.0, 0.00, 47.4), 1.45, z, lmask, mats_ref)
	Parts.lakeside_tree(k, Vector3(-13.4, 0.80, 37.8), 0.96)
	Parts.lakeside_tree(k, Vector3( 13.4, 0.80, 37.8), 0.96)

	# ---- 6. Municipal Electric Quay Streetlamps (shared electric globe material toggled by Dynamo!)
	var bulb_mat: Material = host.call("get_electric_bulb_mat") as Material
	var quay_lamps: Array[OmniLight3D] = []
	for lx: float in [-24.0, -14.0, -4.5, 4.5, 14.0]:
		Parts.electric_lamp_post(k, z, Vector3(lx, 0.80, 46.4), lmask, bulb_mat, 2, 4.2)
	Parts.hanging_lamp(z, Vector3(0.0, 4.85, 32.0), 6.18, "pf.glow.lamp", "electric")
	Parts.hanging_lamp(z, Vector3(25.0, 5.10, 41.0), 6.40, "pf.glow.fire", "iron")
	quay_lamps.append(z.call("lamp", Vector3( 0.0, 4.8, 41.5), Color(1.00, 0.86, 0.56), 5.2, 24.0, false))
	quay_lamps.append(z.call("lamp", Vector3(-21.0, 4.6, 41.5), Color(1.00, 0.84, 0.54), 4.2, 20.0, false))
	quay_lamps.append(z.call("lamp", Vector3( 25.0, 4.9, 41.0), Color(1.00, 0.78, 0.40), 6.4, 20.0, true))
	z.set_meta("quay_electric_lights", quay_lamps)

	# ---- 7. PANORAMIC NORTH-SHORE SCENERY (Lake Erehwon, Grēṭ-Āil, Terraced Escarpment & Former Heir's Keep!)
	# Hidden automatically during orthographic section cuts so sheets stay razor-clean!
	var scenery := Node3D.new()
	scenery.name = "ExteriorScenery"
	z.add_child(scenery)
	var add_sbox := func(mkey: String, pos: Vector3, sz: Vector3, rot := Vector3.ZERO) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = sz
		mi.mesh = bm; mi.position = pos; mi.rotation = rot; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(mi)
	var add_shill := func(mkey: String, pos: Vector3, rx: float, ry: float, rz: float) -> void:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 18; sm.rings = 8
		mi.mesh = sm; mi.position = pos; mi.scale = Vector3(rx, ry, rz); mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(mi)
	var add_scyl := func(mkey: String, pos: Vector3, rt: float, rb: float, h: float, segs := 10) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new(); cm.top_radius = rt; cm.bottom_radius = rb; cm.height = h; cm.radial_segments = segs; cm.cap_bottom = false
		mi.mesh = cm; mi.position = pos; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scenery.add_child(mi)
	var add_cypress := func(pos: Vector3, h: float, rad: float) -> void:
		add_scyl.call("pf.bark",   pos + Vector3(0, h * 0.14, 0), rad * 0.16, rad * 0.26, h * 0.30, 7)
		add_scyl.call("pf.leaf.d", pos + Vector3(0, h * 0.36, 0), rad * 0.88, rad * 0.96, h * 0.30, 8)
		add_scyl.call("pf.leaf",   pos + Vector3(0, h * 0.56, 0), rad * 0.68, rad * 0.92, h * 0.32, 8)
		add_scyl.call("pf.leaf.d", pos + Vector3(0, h * 0.74, 0), rad * 0.36, rad * 0.72, h * 0.28, 8)
		add_scyl.call("pf.leaf",   pos + Vector3(0, h * 0.90, 0), 0.08,       rad * 0.40, h * 0.24, 7)

	# Vast Lake Erehwon shimmering seamlessly south, west & east right up to the Dragon-Boat water-gate (x = +34.0)!
	add_sbox.call("pf.lake", Vector3(   0.0, -0.07, 296.05), Vector3(840.0, 0.14, 460.0))  # z = 66.05 .. 526.05!
	add_sbox.call("pf.lake", Vector3(-190.08, -0.07, 45.02), Vector3(280.0, 0.14,  42.0))  # West shore lake wing!
	add_sbox.call("pf.lake", Vector3( 190.08, -0.07, 45.02), Vector3(280.0, 0.14,  42.0))  # East shore lake wing!
	add_sbox.call("pf.lake", Vector3(  42.54, -0.07, 41.60), Vector3( 15.0, 0.14,  14.4))  # East boathouse launch basin (x=35.04..50.04, 0 coplanar!)

	# Distant Sacred Island of Grēṭ-Āil dead south across Lake Erehwon (rounded 18-seg coastal headland, battered stone quay skirt,
	# colonnaded monk cloisters, ribbed turquoise dome on arched octagonal drum, twin gallery minarets & misty far-shore ridge!)
	for rock: Array in [
		[ 26.0,  3.2, 218.0, 28.0, 56.0,  8.6, "pf.basalt"],
		[  2.0,  2.8, 224.0, 16.0, 34.0,  7.4, "pf.hill"],
		[ 52.0,  3.4, 222.0, 18.0, 38.0,  8.8, "pf.hill"],
		[ 26.0,  6.8, 220.0, 24.0, 44.0,  7.2, "pf.hill"],
	]:
		add_scyl.call(str(rock[6]), Vector3(float(rock[0]), float(rock[1]), float(rock[2])), float(rock[3]), float(rock[4]), float(rock[5]), 18)
	# Subtle misty southern lake-shore ridge far behind Grēṭ-Āil (breaks empty horizon gracefully!)
	for s_pk: Array in [[-140.0, 22.0, 430.0, 26.0, 140.0, 46.0], [18.0, 26.0, 450.0, 24.0, 165.0, 54.0], [185.0, 24.0, 435.0, 28.0, 150.0, 48.0]]:
		add_scyl.call("pf.hill.far", Vector3(float(s_pk[0]), float(s_pk[1]), float(s_pk[2])), float(s_pk[3]), float(s_pk[4]), float(s_pk[5]), 14)
	# Pilgrim stone landing jetty & twin harbor beacon pylons
	add_sbox.call("pf.trav.d", Vector3(26.0, 1.3, 186.0), Vector3(6.8, 2.6, 26.0))
	for jx: float in [23.2, 28.8]:
		add_scyl.call("pf.trav",   Vector3(jx, 4.2, 174.5), 0.55, 0.72, 3.6, 8)
		add_scyl.call("pf.gilt",   Vector3(jx, 6.2, 174.5), 0.35, 0.45, 0.7, 8)
	# Battered Sanctuary Citadel Podium & Twin Terracotta-Roofed Cloister Wings flanking a 5-Bay Arched Colonnade!
	add_sbox.call("pf.trav.d",    Vector3(26.0, 10.8, 214.0), Vector3(44.0, 5.2, 22.0))
	add_sbox.call("pf.plaster",   Vector3(26.0, 16.6, 214.0), Vector3(26.0, 6.6, 15.0))
	add_sbox.call("pf.kashi",     Vector3(26.0, 19.6, 206.3), Vector3(26.2, 0.9,  0.4))
	add_sbox.call("pf.roof.tile", Vector3(26.0, 20.4, 214.0), Vector3(27.6, 0.9, 16.4))
	for ar_x: float in [16.4, 21.2, 26.0, 30.8, 35.6]:
		add_sbox.call("pf.lacquer.b", Vector3(ar_x, 16.2, 206.3), Vector3(2.4, 4.2, 0.4))
		add_sbox.call("pf.trav",      Vector3(ar_x, 18.5, 206.2), Vector3(2.8, 0.5, 0.5))
	for wing_s: float in [-1.0, 1.0]:
		var wx_g := 26.0 + wing_s * 19.5
		add_sbox.call("pf.ochre",     Vector3(wx_g, 15.2, 215.5), Vector3(13.0, 4.8, 12.0))
		add_sbox.call("pf.roof.tile", Vector3(wx_g, 18.0, 215.5), Vector3(14.2, 0.8, 13.2))
		for wwin: float in [-3.4, 0.0, 3.4]:
			add_sbox.call("pf.lacquer.b", Vector3(wx_g + wwin, 15.4, 209.3), Vector3(1.5, 2.2, 0.3))
	# Octagonal Clerestory Drum, Ribbed Turquoise Dome & Gilt Spire + Twin Slender Gallery Minarets!
	add_scyl.call("pf.trav",    Vector3(26.0, 22.8, 214.0), 6.2, 6.6, 3.8, 8)
	add_scyl.call("pf.kashi",   Vector3(26.0, 24.4, 214.0), 6.5, 6.5, 0.9, 8)
	add_shill.call("pf.bannai", Vector3(26.0, 26.6, 214.0), 6.2, 5.8, 6.2)
	add_scyl.call("pf.gilt",    Vector3(26.0, 33.8, 214.0), 0.18, 0.40, 3.8, 8)
	for gmx: float in [12.5, 39.5]:
		add_scyl.call("pf.plaster", Vector3(gmx, 22.8, 209.0), 0.95, 1.40, 14.5, 10)
		add_scyl.call("pf.trav.d",  Vector3(gmx, 27.0, 209.0), 1.65, 1.35, 1.1, 10)
		add_scyl.call("pf.kashi",   Vector3(gmx, 30.2, 209.0), 1.50, 1.40, 1.5, 10)
		add_scyl.call("pf.gilt",    Vector3(gmx, 32.5, 209.0), 0.12, 1.30, 3.4, 10)
	for gtx: float in [-4.0, 1.5, 6.0, 45.5, 51.0, 56.5]:
		add_cypress.call(Vector3(gtx, 8.8, 206.0), 11.2, 2.2)

	# East & West Distant North-Shore Town Clusters (cleanly OUT of Dragon-Boat water-gate & clerestory sightlines!)
	for nx_c: Array in [[-116.0, -48.0], [-110.0, 44.0], [126.0, -48.0], [168.0, 58.0]]:
		var nx := float(nx_c[0]); var nz := float(nx_c[1])
		add_sbox.call("pf.trav.d",    Vector3(nx, 2.2, nz), Vector3(26.0, 5.2, 24.0))
		add_sbox.call("pf.plaster",   Vector3(nx, 8.2, nz), Vector3(14.0, 7.6, 12.0))
		add_sbox.call("pf.roof.tile", Vector3(nx, 12.4, nz), Vector3(15.0, 0.9, 13.0))
		add_sbox.call("pf.ochre",     Vector3(nx + signf(nx) * 6.2, 7.2, nz - 6.4), Vector3(10.0, 6.0, 10.0))

	# Continuous Wide North Highland Escarpment & Rolling Faceted Foothills extending far East & West (ZERO vertical stage-flat cutoffs!)
	add_sbox.call("pf.hill",      Vector3(  0.0,  7.5,  -88.0), Vector3(520.0, 15.0, 48.0))
	add_sbox.call("pf.trav.d",    Vector3(  0.0, 15.2,  -72.0), Vector3(420.0,  4.4,  4.2))
	add_sbox.call("pf.hill",      Vector3(  0.0, 19.5, -112.0), Vector3(540.0, 22.0, 52.0))
	add_sbox.call("pf.trav.d",    Vector3(  0.0, 28.8,  -94.0), Vector3(380.0,  4.6,  4.2))
	# Sculpted Faceted Mountain Peaks & East/West Sloping Foothill Spurs framing Former Heir's Keep naturally against the sky!
	for pk: Array in [
		[-126.0, 38.0, -172.0, 18.0, 118.0, 76.0, "pf.hill"],
		[ -42.0, 44.0, -186.0, 16.0, 126.0, 88.0, "pf.hill.far"],
		[  48.0, 40.0, -196.0, 14.0, 118.0, 80.0, "pf.hill.far"],
		[ 124.0, 34.0, -162.0, 20.0, 124.0, 68.0, "pf.hill"],
		[ 188.0, 28.0, -138.0, 22.0, 118.0, 56.0, "pf.hill"],
		[ 248.0, 24.0, -118.0, 20.0, 110.0, 48.0, "pf.hill.far"],
		[-210.0, 46.0, -230.0, 18.0, 146.0, 92.0, "pf.hill.far"],
		[   6.0, 54.0, -264.0, 20.0, 178.0, 108.0, "pf.hill.far"],
		[ 218.0, 42.0, -226.0, 18.0, 144.0, 84.0, "pf.hill.far"],
	]:
		add_scyl.call(str(pk[6]), Vector3(float(pk[0]), float(pk[1]), float(pk[2])), float(pk[3]), float(pk[4]), float(pk[5]), 9)
	# Articulated Terraced Upper-Town Xanadu Houses climbing the north bluff (extended cleanly east so 15's vista is richly populated!)
	var h_specs: Array = [
		[-56.0, 16.5, -76.0, 11.0, 6.4, "pf.plaster"], [-42.0, 16.5, -78.0, 9.8, 5.8, "pf.ochre"],
		[-26.0, 16.5, -75.0, 10.6, 6.2, "pf.plaster"], [ 24.0, 16.5, -75.0, 11.0, 6.2, "pf.ochre"],
		[ 40.0, 16.5, -77.0, 10.2, 6.0, "pf.plaster"], [ 56.0, 16.5, -76.0, 11.5, 6.6, "pf.plaster"],
		[ 72.0, 16.5, -78.0, 10.8, 6.2, "pf.ochre"],   [ 88.0, 16.5, -77.0, 11.2, 6.4, "pf.plaster"],
		[-44.5, 29.8, -98.0, 11.6, 7.0, "pf.ochre"],   [-30.0, 29.8, -96.0, 10.5, 6.6, "pf.plaster"],
		[ 16.0, 29.8, -97.0, 11.5, 6.8, "pf.plaster"], [ 34.0, 29.8, -98.0, 12.0, 7.2, "pf.ochre"],
		[ 50.0, 29.8, -99.0, 10.6, 6.4, "pf.plaster"], [ 68.0, 29.8, -98.0, 11.0, 6.6, "pf.plaster"],
		[-62.0, 29.8, -100.0, 11.0, 6.6, "pf.plaster"],
	]
	for hi in h_specs.size():
		var h_spec: Array = h_specs[hi]
		var hx := float(h_spec[0]); var hy := float(h_spec[1]); var hz := float(h_spec[2])
		var hw := float(h_spec[3]); var hh := float(h_spec[4]); var hm := str(h_spec[5])
		var fz := hz + 4.30
		add_sbox.call(hm,             Vector3(hx, hy + hh * 0.5, hz), Vector3(hw, hh, 8.5))
		add_sbox.call("pf.trav.d",    Vector3(hx, hy + 0.72, hz), Vector3(hw + 0.36, 1.44, 8.90))   # dressed plinth base (0 coplanar!)
		add_sbox.call("pf.walnut",    Vector3(hx, hy + hh * 0.52, fz), Vector3(hw + 0.24, 0.26, 0.22))      # mid-story timber tie-band
		add_sbox.call("pf.walnut",    Vector3(hx, hy + hh - 0.14, hz), Vector3(hw + 1.35, 0.34, 9.75))      # overhanging dark eaves
		add_sbox.call("pf.roof.tile", Vector3(hx, hy + hh + 0.42, hz), Vector3(hw + 1.10, 0.76, 9.45))      # pitched terracotta roof lower tier
		add_sbox.call("pf.roof.tile", Vector3(hx, hy + hh + 1.02, hz), Vector3(hw * 0.72, 0.58, 6.40))      # stepped upper roof hip
		# Three framed dark recessed upper windows with cedar lintels & stone sills + lower timber arched doorway!
		for w_off: float in [-hw * 0.30, 0.0, hw * 0.30]:
			add_sbox.call("pf.walnut",    Vector3(hx + w_off, hy + hh * 0.74, fz + 0.04), Vector3(1.56, 1.88, 0.18))
			add_sbox.call("pf.lacquer.b", Vector3(hx + w_off, hy + hh * 0.73, fz + 0.12), Vector3(1.16, 1.48, 0.12))
			add_sbox.call("pf.trav",      Vector3(hx + w_off, hy + hh * 0.73 - 0.96, fz + 0.12), Vector3(1.76, 0.22, 0.28))
		add_sbox.call("pf.walnut",    Vector3(hx, hy + 1.35, fz + 0.06), Vector3(2.10, 2.55, 0.22))
		add_sbox.call("pf.lacquer.b", Vector3(hx, hy + 1.25, fz + 0.14), Vector3(1.62, 2.25, 0.14))
		# Alternating rooftop wind-catcher chimney or timber balcony rail
		if hi % 2 == 0:
			add_sbox.call("pf.brick.d", Vector3(hx + hw * 0.28, hy + hh + 1.75, hz - 1.2), Vector3(1.35, 2.10, 1.35))
			add_sbox.call("pf.trav",    Vector3(hx + hw * 0.28, hy + hh + 2.86, hz - 1.2), Vector3(1.62, 0.24, 1.62))
		else:
			add_sbox.call("pf.cedar",   Vector3(hx, hy + hh * 0.56, fz + 0.42), Vector3(hw * 0.56, 0.78, 0.14))
			add_sbox.call("pf.kashi",   Vector3(hx, hy + hh * 0.92, fz + 0.06), Vector3(hw * 0.78, 0.34, 0.12))
	# 34 Slender Multi-Tier Tapered Mediterranean/Xanadui Spire Cypresses dotting the stone terraces across the full vista!
	for ci in 34:
		var cx_t := -92.0 + float(ci) * 6.8
		var cz_t := -68.0 - float((ci * 7) % 4) * 9.0
		var cy_t := 14.5 if cz_t > -84.0 else 28.0
		add_cypress.call(Vector3(cx_t, cy_t, cz_t), 9.5 + float(ci % 3) * 2.4, 1.55 + float(ci % 2) * 0.35)
	# Multi-tiered Former Heir's Keep perched high on the northern bluff (-Z) — articulated with recessed arch bays!
	add_sbox.call("pf.trav.d",    Vector3(-12.0, 36.5, -112.0), Vector3(46.0, 14.0, 22.0))
	add_sbox.call("pf.brick",     Vector3(-12.0, 45.2, -112.0), Vector3(36.0,  5.6, 18.0))
	add_sbox.call("pf.plaster",   Vector3(-12.0, 51.8, -112.0), Vector3(28.0,  8.8, 15.0))
	add_sbox.call("pf.kashi",     Vector3(-12.0, 55.6, -104.2), Vector3(20.0,  1.8,  0.4))
	for kaw: float in [-21.0, -16.5, -12.0, -7.5, -3.0]:
		add_sbox.call("pf.lacquer.b", Vector3(kaw, 51.2, -104.3), Vector3(2.2, 4.4, 0.4))
	add_scyl.call("pf.trav",      Vector3(-12.0, 57.6, -112.0),  7.6, 8.2, 3.4, 16)
	add_shill.call("pf.bannai",   Vector3(-12.0, 60.2, -112.0),  7.6, 6.8, 7.6)
	add_scyl.call("pf.gilt",      Vector3(-12.0, 68.4, -112.0),  0.22, 0.48, 3.8, 10)
	for kx: float in [-32.0, -20.5, -3.5, 8.0]:
		var kh := 22.0 if absf(kx + 12.0) > 14.0 else 17.0
		add_sbox.call("pf.ochre",   Vector3(kx, 37.0 + kh * 0.5, -105.0), Vector3(5.0, kh, 5.0))
		add_sbox.call("pf.lacquer.b", Vector3(kx, 37.0 + kh * 0.72, -102.3), Vector3(1.6, 3.4, 0.3))
		add_scyl.call("pf.plaster", Vector3(kx, 37.0 + kh + 1.8, -105.0), 1.8, 2.0, 3.6, 12)
		add_scyl.call("pf.gilt",    Vector3(kx, 37.0 + kh + 4.8, -105.0), 0.14, 1.9, 2.6, 10)
	z.set_meta("exterior_scenery", scenery)

	# ---- 8. Interactive Prompts ([E] & [Alt])
	z.call("u", "wharf_crane", Vector3(-6.4, 2.0, 45.2), "Crank the Wharf Timber Jib Crane Winch", func() -> void:
		host.call("action_crank_wharf_crane")
	)
	z.call("u", "dragon_boat", Vector3(28.5, 2.0, 42.2), "Strike the Ceremonial Dragon-Boat Prow Drum", func() -> void:
		host.call("action_strike_dragon_drum")
	)
	z.call("u", "fishing_basket", Vector3(-23.0, 1.8, 43.8), "Tally Lake Erehwon Catch & Take Smoked Perch", func() -> void:
		host.call("action_fishing_tally")
	, "loot")
