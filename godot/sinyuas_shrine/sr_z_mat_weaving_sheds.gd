extends RefCounted
## ZONE II: mat_weaving_sheds — WEST STILT BOARDWALK, GREAT REED-MAT LOOM HALL,
## REED DYE & WAX-LANTERN DIPPING WORKSHOP, AND SPLIT-LEVEL REED-CURING LOFT!
## Architectural story: sun-slatted golden thatch over vertical ochre-and-indigo reed looms,
## steaming indigo/ochre dye vats, molten beeswax lantern-dipping racks & stacked totora sheaves.

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var py := SrPlan.PIER_Y       # +0.90 m boardwalk
	var sy := 1.10                # +1.10 m shed interior floor
	var ly := 2.70                # +2.70 m split-level reed-curing loft

	# ---- 1. West Timber Stilt Boardwalk (X in [-36, -28], Z in [10, 34], y = +0.90 m!)
	k.call("bx", "sr.timber", Vector3(-32.0, py - 0.14, 22.0), Vector3(8.0, 0.28, 24.0), true)
	for pz: float in [11.0, 16.5, 22.0, 27.5, 33.0]:
		for px: float in [-35.4, -28.6]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.82, pz), 0.20, 2.80, 8, false)
	# Open nautical post-and-rail cedar boardwalk balustrades along lagoon side!
	k.call("pier_rail", Vector3(-28.15, py, 10.0), Vector3(-28.15, py, 26.0), 1.02)
	k.call("pier_rail", Vector3(-35.85, py, 33.85), Vector3(-28.15, py, 33.85), 1.02)
	# Overhead slatted reed shade pergola along Loom Hall & Dye Workshop boardwalk (braced in BOTH X & Z, stops cleanly at z=25.6!)
	for pz: float in [11.0, 15.8, 20.6, 25.4]:
		k.call("cyl", "sr.timber", Vector3(-28.6, py + 1.85, pz), 0.12, 3.70, 8, true)
		k.call("bx",  "sr.cedar",  Vector3(-32.0, py + 3.65, pz), Vector3(7.4, 0.18, 0.20), false)
		k.call("rod", "sr.cedar.carv", Vector3(-28.6, py + 2.95, pz), Vector3(-29.35, py + 3.60, pz), 0.055, 0.050, 6, true)
		if pz < 25.0:
			k.call("rod", "sr.cedar.carv", Vector3(-28.6, py + 2.95, pz), Vector3(-28.6, py + 3.62, pz + 0.72), 0.050, 0.048, 6, true)
		if pz > 11.5:
			k.call("rod", "sr.cedar.carv", Vector3(-28.6, py + 2.95, pz), Vector3(-28.6, py + 3.62, pz - 0.72), 0.050, 0.048, 6, true)
	k.call("bx", "sr.cedar.carv",  Vector3(-28.5, py + 3.72, 18.2), Vector3(0.22, 0.24, 15.2), false)
	k.call("bx", "sr.reed.thatch", Vector3(-32.0, py + 3.92, 18.2), Vector3(7.8, 0.16, 15.6), false)
	# Boardwalk waterfront clutter: stacked reed sheaves, rolled mats, hooped dye casks, coiled ropes & wooden buckets
	Parts.coiled_hawser(k, Vector3(-29.1, py, 24.4), 0.32)
	Parts.wooden_bucket(k, Vector3(-29.1, py, 14.2), 1.0)
	Parts.mat_roll_stack(k, Vector3(-29.6, py, 28.4), PI * 0.5)
	Parts.barrel_cask(k, Vector3(-29.4, py, 31.8), 0.34, 0.76)
	Parts.barrel_cask(k, Vector3(-30.2, py, 32.2), 0.30, 0.68)
	# Gentle 20 cm timber entry ramps bridging boardwalk (+0.90) -> Loom Hall & Dye Workshop (+1.10)!
	k.call("sloped_ramp", "sr.timber", Vector3(-34.6, py, 20.0), Vector3(-36.1, sy, 20.0), 3.0, 0.18, 5)
	k.call("sloped_ramp", "sr.timber", Vector3(-34.6, py, 11.5), Vector3(-36.1, sy, 11.5), 2.6, 0.18, 5)

	# ---- 2. Great Reed-Mat Vertical Loom Hall (X in [-54, -36], Z in [14, 26], y = +1.10 m, h = 4.86 m!)
	k.call("bx", "sr.timber", Vector3(-45.0, sy - 0.14, 20.0), Vector3(18.0, 0.28, 12.0), true)
	# Multi-banded patterned ochre-and-indigo woven axial aisle runner (3 staggered layers -> rich weave & 0 coplanar!)
	k.call("bx", "sr.reed.indmat", Vector3(-45.2, sy + 0.016, 20.0), Vector3(13.4, 0.016, 2.34), false)
	k.call("bx", "sr.band",        Vector3(-45.2, sy + 0.028, 20.0), Vector3(12.8, 0.012, 1.88), false)
	k.call("bx", "sr.reed.check",  Vector3(-45.2, sy + 0.038, 20.0), Vector3(12.3, 0.010, 1.44), false)
	for px: float in [-53.2, -48.0, -42.0, -36.8]:
		for pz: float in [14.8, 20.0, 25.2]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.68, pz), 0.20, 3.45, 8, false)
	# Solid timber & woven-reed perimeter walls tucked cleanly UP inside the roof slab (h = 4.86 -> ZERO sky slits!)
	k.call("wall", "sr.reed.gold", Vector3(-36.0, sy - 0.08, 14.0), Vector3(-36.0, sy - 0.08, 26.0), 4.94, 0.36, [
		{"u": 6.0, "w": 3.2, "y": 0.0, "h": 3.28},
	])
	Parts.door_frame(k, Vector3(-36.0, sy, 20.0), 3.2, 3.20, false)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, sy - 0.08, 14.0), Vector3(-54.0, sy - 0.08, 26.0), 4.94, 0.36, [
		{"u": 3.2, "w": 2.2, "y": 1.48, "h": 1.6},
		{"u": 8.8, "w": 2.2, "y": 1.48, "h": 1.6},
	])
	# Cedar window mullions framing West Loom Hall windows (ZERO bare rectangular hole cutouts!)
	for wz: float in [17.2, 22.8]:
		for dz: float in [-0.55, 0.0, 0.55]:
			k.call("cyl", "sr.cedar", Vector3(-54.0, sy + 2.20, wz + dz), 0.04, 1.62, 6, false)
		k.call("bx", "sr.cedar", Vector3(-54.0, sy + 1.38, wz), Vector3(0.46, 0.09, 2.34), false)
		k.call("bx", "sr.cedar", Vector3(-54.0, sy + 3.02, wz), Vector3(0.46, 0.10, 2.34), false)
	# Dividing wall between Loom Hall (z>=14) and Dye/Wax Workshop (z<=14) with framed 3.4 m archway at x=-45!
	k.call("wall", "sr.cedar", Vector3(-54.0, sy - 0.08, 14.0), Vector3(-36.0, sy - 0.08, 14.0), 4.94, 0.34, [
		{"u": 9.0, "w": 3.4, "y": 0.0, "h": 3.38},
	])
	Parts.door_frame(k, Vector3(-45.0, sy, 14.0), 3.4, 3.30, true)
	# North wall between Loom Hall and split-level Curing Loft (z = 26.0) with 2.8 m wide stair opening at x = -40!
	k.call("wall", "sr.cedar", Vector3(-54.0, sy - 0.08, 26.0), Vector3(-36.0, sy - 0.08, 26.0), 6.22, 0.36, [
		{"u": 14.0, "w": 2.8, "y": 0.0, "h": 4.48},
	])
	# Solid cedar corner piers capping the wall end-junctions along x = -36.0 & exterior timber pilasters + eaves!
	k.call("bx", "sr.cedar", Vector3(-36.0, sy + 3.05, 26.0), Vector3(0.50, 6.20, 0.50), true)
	k.call("bx", "sr.cedar", Vector3(-36.0, sy + 2.44, 14.0), Vector3(0.50, 4.96, 0.50), true)
	k.call("bx", "sr.cedar", Vector3(-36.0, sy + 2.44,  4.0), Vector3(0.50, 4.96, 0.50), true)
	for ez_p: float in [15.5, 24.5, 26.6, 33.4]:
		k.call("bx", "sr.cedar.carv", Vector3(-35.76, sy + 2.38, ez_p), Vector3(0.20, 4.80, 0.24), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, sy + 0.09, 20.0), Vector3(0.16, 0.18, 11.4), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-47.80, sy + 0.09, 25.72), Vector3(11.6, 0.18, 0.16), false)
	# Vertical interior wall pilasters & angled knee-braces aligned cleanly to Loom Hall's 4 open king-post trusses!
	for tx: float in [-50.42, -46.81, -43.19, -39.58]:
		k.call("rod", "sr.cedar.carv", Vector3(tx, sy + 3.62, 14.22), Vector3(tx, sy + 4.54, 15.22), 0.07, 0.07, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(tx, sy + 3.62, 25.78), Vector3(tx, sy + 4.54, 24.78), 0.07, 0.07, 6, true)
		if tx != -39.58:
			k.call("bx", "sr.cedar.carv", Vector3(tx, sy + 2.30, 25.76), Vector3(0.26, 4.60, 0.16), false)
		if tx != -46.81 and tx != -43.19:
			k.call("bx", "sr.cedar.carv", Vector3(tx, sy + 2.30, 14.24), Vector3(0.26, 4.60, 0.16), false)
	# Soaring Open-Truss Pitched Reed-Thatch Roof over Loom Hall (eliminates flat box ceiling!)
	k.call("pitched_open_roof", "sr.reed.thatch", "sr.cedar.carv", Vector3(-45.0, sy + 4.90, 20.0), 19.2, 12.0, 2.35, true, 4)

	# Four tall Vertical Ochre-and-Indigo Mat-Weaving Looms (with warp cords, clay weights & weaver stools!)
	Parts.vertical_mat_loom(k, Vector3(-49.2, sy, 17.4), 0.0)
	Parts.vertical_mat_loom(k, Vector3(-49.2, sy, 22.4), 0.0)
	Parts.vertical_mat_loom(k, Vector3(-43.6, sy, 17.4), 0.0)
	Parts.vertical_mat_loom(k, Vector3(-43.6, sy, 22.4), 0.0)
	# Patterned multi-banded woven prayer tapestries hung on cedar rods along North wall & West rear wall bay (ZERO bare rear wall in Shot 05!)
	Parts.woven_tapestry(k, Vector3(-50.4, sy + 2.38, 25.68), 1.56, 2.05, true, false)
	Parts.woven_tapestry(k, Vector3(-46.8, sy + 2.38, 25.68), 1.56, 2.05, true, true)
	Parts.woven_tapestry(k, Vector3(-43.4, sy + 2.38, 25.68), 1.56, 2.05, true, false)
	Parts.woven_tapestry(k, Vector3(-53.66, sy + 2.65, 20.0), 1.72, 2.05, false, true)
	k.call("bx", "sr.cedar.carv", Vector3(-53.56, sy + 1.24, 20.0), Vector3(0.36, 0.08, 2.10), false)
	for bkz_l: float in [19.25, 20.75]:
		k.call("rod", "sr.cedar.carv", Vector3(-53.72, sy + 0.90, bkz_l), Vector3(-53.44, sy + 1.22, bkz_l), 0.036, 0.036, 6, true)
	for bsi in 5:
		var bsz := 19.20 + float(bsi) * 0.40
		k.call("cyl", "sr.curt.ind" if bsi % 2 == 0 else "sr.curt.ochre", Vector3(-53.52, sy + 1.40, bsz), 0.095, 0.24, 9, false)
	# Rich Lived-In Loom Hall Floor Clutter: wooden reed-soaking trough, yarn-spool bench, supply crates, rolled mats & bobbin baskets!
	k.call("bx", "sr.cedar.carv", Vector3(-46.4, sy + 0.30, 24.45), Vector3(2.20, 0.60, 0.86), true)
	k.call("bx", "sr.water.pond", Vector3(-46.4, sy + 0.54, 24.45), Vector3(1.96, 0.08, 0.66), false)
	k.call("rod", "sr.reed.green", Vector3(-47.2, sy + 0.62, 24.40), Vector3(-45.6, sy + 0.64, 24.52), 0.06, 0.05, 6, true)
	# Framed yarn-spool & woven-shuttle sorting bench beside the Loom Hall entrance aisle!
	k.call("bx", "sr.cedar.carv", Vector3(-41.2, sy + 0.38, 24.45), Vector3(1.68, 0.76, 0.72), true)
	for sy_sp: float in [-41.7, -41.2, -40.7]:
		k.call("cyl", "sr.curt.ind" if sy_sp < -41.3 else "sr.curt.ochre", Vector3(sy_sp, sy + 0.88, 24.45), 0.11, 0.24, 9, false)
	Parts.wooden_crate(k, Vector3(-49.6, sy, 15.15), Vector3(0.84, 0.54, 0.62), 0.0)
	Parts.wooden_crate(k, Vector3(-39.6, sy, 15.15), Vector3(0.76, 0.48, 0.58), 0.0)
	Parts.mat_roll_stack(k, Vector3(-41.2, sy, 15.15), 0.0)
	Parts.mat_roll_stack(k, Vector3(-49.6, sy, 24.65), 0.0)
	Parts.wooden_bucket(k, Vector3(-41.4, sy, 22.0), 0.95)
	Parts.wooden_bucket(k, Vector3(-47.2, sy, 18.2), 0.95)
	# Woven yarn/reed dye baskets & rolled finished prayer-mat supply stacks beside Loom Hall walls!
	for bk_p: Vector3 in [Vector3(-52.8, sy, 19.9), Vector3(-52.8, sy, 15.2), Vector3(-52.8, sy, 24.4), Vector3(-37.8, sy, 15.2), Vector3(-46.4, sy, 15.2)]:
		k.call("lathe_at", "sr.reed.gold", Vector2(bk_p.x, bk_p.z),
			[Vector2(0.26, 0.0), Vector2(0.38, 0.28), Vector2(0.42, 0.52), Vector2(0.36, 0.54)], 12, sy)
		k.call("lathe_at", "sr.reed.indmat" if bk_p.z > 18.0 else "sr.reed.check", Vector2(bk_p.x, bk_p.z),
			[Vector2(0.08, 0.0), Vector2(0.30, 0.14), Vector2(0.18, 0.26)], 10, sy + 0.48)
		k.k.call("sol_cyl", Vector3(bk_p.x, sy + 0.36, bk_p.z), 0.42, 0.72)
	# Timber dunnage skids grounding the raw reed supply bundles cleanly on the Loom Hall floor!
	for bz_r: float in [16.4, 23.6]:
		k.call("bx", "sr.cedar.pitch", Vector3(-38.0, sy + 0.05, bz_r), Vector3(0.86, 0.14, 2.0), true)
		Parts.reed_truss_bundle(k, Vector3(-38.0, sy + 0.40, bz_r), 0.0, 2.2, 0.30)

	# ---- 3. Reed Dye Vats & Wax-Lantern Dipping Workshop (X in [-54, -36], Z in [4, 14], y = +1.10 m!)
	# Split cleanly at z = 11.7 for E-W orthographic section cut (Shot 20) with poché core!
	k.call("bx", "sr.timber", Vector3(-45.0, sy - 0.14,  7.85), Vector3(18.0, 0.28, 7.70), true)
	k.call("bx", "sr.timber", Vector3(-45.0, sy - 0.14, 12.85), Vector3(18.0, 0.28, 2.30), true)
	k.call("bx", "sr.poche",  Vector3(-45.0, sy - 0.14, 11.62), Vector3(17.6, 0.22, 0.12), false)
	for px: float in [-53.2, -47.0, -41.0, -36.8]:
		for pz: float in [4.8, 9.5]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.68, pz), 0.20, 3.45, 8, false)
	# Perimeter walls of Dye & Wax Workshop sealed cleanly into open pitched roof thickness (South wall h=5.10 for 50 cm overhang!)
	k.call("wall", "sr.reed.gold", Vector3(-36.0, sy - 0.08, 4.0), Vector3(-36.0, sy - 0.08, 14.0), 4.94, 0.36, [
		{"u": 7.5, "w": 2.8, "y": 0.0, "h": 3.28},
	])
	Parts.door_frame(k, Vector3(-36.0, sy, 11.5), 2.8, 3.20, false)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, sy - 0.08, 4.0), Vector3(-54.0, sy - 0.08, 14.0), 4.94, 0.36, [
		{"u": 5.0, "w": 2.4, "y": 1.38, "h": 1.6},
	])
	for dz_w: float in [-0.6, 0.0, 0.6]:
		k.call("cyl", "sr.cedar", Vector3(-54.0, sy + 2.10, 9.0 + dz_w), 0.04, 1.62, 6, false)
	k.call("bx", "sr.cedar", Vector3(-54.0, sy + 1.28, 9.0), Vector3(0.46, 0.09, 2.52), false)
	k.call("bx", "sr.cedar", Vector3(-54.0, sy + 2.92, 9.0), Vector3(0.46, 0.10, 2.52), false)
	k.call("wall", "sr.cedar", Vector3(-54.0, sy - 0.08, 4.0), Vector3(-36.0, sy - 0.08, 4.0), 5.10, 0.36, [
		{"u": 9.0, "w": 2.8, "y": 0.0, "h": 3.28},
	])
	Parts.door_frame(k, Vector3(-45.0, sy, 4.0), 2.8, 3.20, true)
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, sy + 0.09, 9.0), Vector3(0.16, 0.18, 9.4), false)
	# Dressed South Exterior Facade facing Blue-Lotus Ponds (Shot 08!): cedar pilasters, exposed eave rafter tails, tapestries & clustered vessel vignettes!
	for ex_p: float in [-53.2, -48.2, -41.8, -36.8]:
		k.call("bx", "sr.cedar.carv", Vector3(ex_p, sy + 2.46, 3.76), Vector3(0.28, 4.92, 0.22), false)
	k.call("bx", "sr.cedar.carv", Vector3(-45.0, sy + 4.76, 3.68), Vector3(18.6, 0.22, 0.42), false)
	for er_x: float in [-52.6, -50.2, -47.8, -45.0, -42.2, -39.8, -37.4]:
		k.call("bx", "sr.cedar", Vector3(er_x, sy + 4.62, 3.60), Vector3(0.14, 0.16, 0.56), false)
	k.call("bx", "sr.band",       Vector3(-45.0, sy + 3.48, 3.78), Vector3(17.4, 0.16, 0.08), false)
	Parts.woven_tapestry(k, Vector3(-50.6, sy + 2.08, 3.66), 1.95, 1.85, true, false)
	Parts.woven_tapestry(k, Vector3(-39.4, sy + 2.08, 3.66), 1.95, 1.85, true, true)
	# Clustered vessel-and-crate courtyard vignettes flanking South doorway (ZERO lone orphan terracotta vase in Shot 08!)
	for jx_e: float in [-47.1, -42.9]:
		k.call("lathe_at", "sr.terra", Vector2(jx_e, 3.42), [Vector2(0.16, 0.0), Vector2(0.28, 0.26), Vector2(0.22, 0.56), Vector2(0.14, 0.68)], 12, py)
		k.k.call("sol_cyl", Vector3(jx_e, py + 0.34, 3.42), 0.28, 0.68)
		var ox_g := -0.62 if jx_e < -45.0 else 0.62
		k.call("lathe_at", "sr.celadon", Vector2(jx_e + ox_g, 3.48), [Vector2(0.12, 0.0), Vector2(0.20, 0.20), Vector2(0.16, 0.42), Vector2(0.11, 0.50)], 10, py)
		k.k.call("sol_cyl", Vector3(jx_e + ox_g, py + 0.25, 3.48), 0.22, 0.50)
	Parts.wooden_crate(k, Vector3(-48.4, py, 3.46), Vector3(0.74, 0.48, 0.52), 0.0)
	Parts.lotus_bouquet_basket(k, Vector3(-41.6, py, 3.46))
	# Sloped exit ramp south from Dye Workshop (+1.10) down to Blue-Lotus Causeway (+0.90)
	k.call("sloped_ramp", "sr.timber", Vector3(-45.0, sy, 4.1), Vector3(-45.0, py, 2.8), 2.6, 0.18, 4)
	# Soaring Open-Truss Pitched Reed-Thatch Roof over Dye Workshop (reveals genuine timber trusses in Shot 06 & Shot 20!)
	k.call("pitched_open_roof", "sr.reed.thatch", "sr.cedar.carv", Vector3(-45.0, sy + 4.90, 8.75), 19.2, 10.50, 2.05, true, 3)
	# Interior wall pilasters & angled knee-braces aligned cleanly to the 3 open trusses (-49.52, -45.00, -40.48)!
	for tx_d: float in [-49.52, -45.00, -40.48]:
		k.call("rod", "sr.cedar.carv", Vector3(tx_d, sy + 3.68, 4.22), Vector3(tx_d, sy + 4.54, 5.10), 0.065, 0.060, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(tx_d, sy + 3.68, 13.78),Vector3(tx_d, sy + 4.54, 12.90),0.065, 0.060, 6, true)
		if tx_d != -45.00:
			k.call("bx", "sr.cedar.carv", Vector3(tx_d, sy + 2.30, 4.24),  Vector3(0.24, 4.60, 0.16), false)
			k.call("bx", "sr.cedar.carv", Vector3(tx_d, sy + 2.30, 13.76), Vector3(0.24, 4.60, 0.16), false)

	# Three Open Brimming Coopered Vats grounded on weathered travertine stone hearth pads + subtle spilled indigo/ochre patina stains!
	for vx_d: float in [-49.6, -45.2, -40.6]:
		k.call("bx", "sr.stone.wet",  Vector3(vx_d, sy + 0.025, 7.2), Vector3(2.42, 0.05, 2.42), false)
		k.call("bx", "sr.stone.ghat", Vector3(vx_d, sy + 0.052, 7.2), Vector3(2.16, 0.03, 2.16), false)
	k.call("cyl", "sr.dye.indigo", Vector3(-48.8, sy + 0.072, 7.85), 0.36, 0.012, 10, false)
	k.call("cyl", "sr.dye.ochre",  Vector3(-44.4, sy + 0.072, 7.75), 0.32, 0.012, 10, false)
	Parts.dye_or_wax_vat(k, Vector3(-49.6, sy + 0.06, 7.2), "sr.dye.indigo", 1.05, false)
	Parts.dye_or_wax_vat(k, Vector3(-45.2, sy + 0.06, 7.2), "sr.dye.ochre",  1.05, false)
	Parts.dye_or_wax_vat(k, Vector3(-40.6, sy + 0.06, 7.2), "sr.wax.molten", 0.96, true)
	# Overhead wax-lantern drying pole cleanly suspended by vertical timber hangers from the 3 open truss tie-beams!
	k.call("rod", "sr.cedar", Vector3(-51.2, sy + 3.25, 10.6), Vector3(-38.8, sy + 3.25, 10.6), 0.06, 0.06, 8, true)
	for hx_p: float in [-49.52, -45.00, -40.48]:
		k.call("cyl", "sr.cedar", Vector3(hx_p, sy + 3.92, 10.6), 0.055, 1.38, 8, false)
	for di in 6:
		Parts.hanging_wax_lantern(k, z, Vector3(-50.0 + float(di) * 2.0, sy + 2.85, 10.6), di % 3 == 0, lmask, 0.24)
	# Beeswax cake & pigment-jar dipping workbench along South-East wall + bracketed pigment shelf packed with jars & molds!
	k.call("bx", "sr.cedar", Vector3(-38.8, sy + 0.43, 5.2), Vector3(2.5, 0.90, 0.96), true)
	for wi in 4:
		k.call("bx", "sr.wax.gold", Vector3(-39.7 + float(wi) * 0.56, sy + 0.95, 5.2), Vector3(0.38, 0.14, 0.28), false)
	k.call("bx", "sr.cedar.carv", Vector3(-38.8, sy + 1.92, 4.34), Vector3(2.8, 0.08, 0.38), false)
	for bkx: float in [-39.9, -38.8, -37.7]:
		k.call("rod", "sr.cedar.carv", Vector3(bkx, sy + 1.56, 4.20), Vector3(bkx, sy + 1.90, 4.48), 0.04, 0.04, 6, true)
	for pi_j in 6:
		var jmat_d := "sr.celadon" if pi_j % 3 == 0 else ("sr.terra" if pi_j % 3 == 1 else "sr.brass")
		k.call("lathe_at", jmat_d, Vector2(-40.0 + float(pi_j) * 0.46, 4.34),
			[Vector2(0.07, 0.0), Vector2(0.12, 0.14), Vector2(0.09, 0.26)], 10, sy + 1.96)
	# Rich Lived-In Dye & Wax Workshop Floor Clutter (ZERO misplaced indoor rope coil in Shot 06!):
	for fx_e: float in [-42.50, -41.10]:
		k.call("bx",  "sr.cedar.carv", Vector3(fx_e, sy + 0.05, 12.82), Vector3(0.14, 0.14, 0.72), true)
		k.call("cyl", "sr.cedar",      Vector3(fx_e, sy + 0.34, 12.52), 0.045, 0.62, 6, false)
		k.call("cyl", "sr.cedar",      Vector3(fx_e, sy + 0.34, 13.12), 0.045, 0.62, 6, false)
	for fwi in 5:
		var row_f := fwi / 3
		var col_f := fwi % 3
		k.call("rod", "sr.bark" if fwi % 2 == 0 else "sr.cedar",
			Vector3(-42.58, sy + 0.20 + float(row_f) * 0.16, 12.64 + float(col_f) * 0.18 + float(row_f) * 0.09),
			Vector3(-41.02, sy + 0.20 + float(row_f) * 0.16, 12.64 + float(col_f) * 0.18 + float(row_f) * 0.09), 0.085, 0.080, 7, true)
	k.k.call("sol_box", -42.62, sy, 12.46, -40.98, sy + 0.66, 13.18)
	# Lantern-frame assembly workbench on left-center floor (-49.2, 12.35) with wicker molds, brass dipping tongs & wax cakes!
	k.call("bx", "sr.cedar", Vector3(-49.2, sy + 0.42, 12.35), Vector3(2.8, 0.88, 0.96), true)
	k.call("bx", "sr.reed.check", Vector3(-50.0, sy + 0.90, 12.35), Vector3(0.70, 0.08, 0.56), false)
	for lfi in 2:
		var lfx := -48.9 + float(lfi) * 0.72
		k.call("cyl", "sr.reed.gold", Vector3(lfx, sy + 1.06, 12.35), 0.16, 0.36, 6, false)
		k.call("cyl", "sr.bronze",    Vector3(lfx, sy + 1.24, 12.35), 0.18, 0.04, 6, false)
	k.call("rod", "sr.iron", Vector3(-48.4, sy + 0.88, 12.05), Vector3(-48.0, sy + 0.90, 12.55), 0.018, 0.014, 6, true)
	Parts.wooden_crate(k, Vector3(-43.6, sy, 10.65), Vector3(0.78, 0.52, 0.60), 0.0)
	Parts.barrel_cask(k, Vector3(-47.4, sy, 12.25), 0.34, 0.78)
	Parts.barrel_cask(k, Vector3(-46.6, sy, 12.60), 0.32, 0.74)
	Parts.pole_rack(k, Vector3(-52.4, sy, 12.60), 0.0)
	Parts.wooden_bucket(k, Vector3(-42.5, sy, 5.0), 1.0)
	Parts.wooden_bucket(k, Vector3(-47.4, sy, 5.0), 1.0)
	Parts.wooden_bucket(k, Vector3(-42.6, sy, 9.6), 1.05)
	# A-frame dripping indigo & ochre dyed reed-skein rack against West wall with varied-length hanging reed strands & drip trough!
	for rz_r: float in [6.0, 11.2]:
		k.call("cyl", "sr.cedar", Vector3(-52.5, sy + 1.05, rz_r), 0.06, 2.10, 8, true)
	k.call("rod", "sr.cedar", Vector3(-52.5, sy + 2.04, 5.8), Vector3(-52.5, sy + 2.04, 11.4), 0.05, 0.05, 8, true)
	k.call("bx", "sr.stone.wet", Vector3(-52.5, sy + 0.05, 8.6), Vector3(0.56, 0.10, 5.0), false)
	for ski in 5:
		var skz := 6.6 + float(ski) * 1.0
		var sk_mat := "sr.curt.ind" if ski % 2 == 0 else "sr.curt.ochre"
		var sk_len := 1.02 + float(ski % 3) * 0.18
		for st_i in 3:
			var dz_s := (float(st_i) - 1.0) * 0.14
			var len_j := sk_len - float(abs(st_i - 1)) * 0.10
			k.call("tube", sk_mat, PackedVector3Array([
				Vector3(-52.52, sy + 2.02, skz + dz_s),
				Vector3(-52.45 + float(st_i - 1) * 0.03, sy + 2.02 - len_j * 0.5, skz + dz_s),
				Vector3(-52.50, sy + 2.02 - len_j, skz + dz_s * 1.15),
			]), [0.052, 0.044, 0.022], 6, true)
	k.k.call("sol_box", -53.85, sy, 5.8, -52.20, sy + 2.25, 11.4)

	# ---- 4. Split-Level Elevated Reed-Curing & Bale Loft (X in [-54, -36], Z in [26, 34], y = +2.70 m!)
	k.call("bx", "sr.timber", Vector3(-45.0, ly - 0.14, 30.0), Vector3(18.0, 0.28, 8.0), true)
	# Under-loft timber skirt grounded cleanly down to y = -2.35 m into silt bed!
	k.call("bx", "sr.timber.wet", Vector3(-45.0, 0.10, 30.0), Vector3(17.8, 4.90, 7.8), false)
	# 10-riser cedar stair climbing 1.60 m (16.0 cm risers) from Loom Hall (+1.10) up to Curing Loft (+2.70) + carved handrails!
	k.call("stair_flight", "sr.cedar", Vector3(-40.0, sy, 23.0), Vector3(-40.0, ly, 26.0), 2.3, 10)
	for srx: float in [-41.18, -38.82]:
		k.call("rod", "sr.cedar.carv", Vector3(srx, sy + 0.90, 23.0), Vector3(srx, ly + 0.90, 26.0), 0.048, 0.048, 8, true)
		k.call("cyl", "sr.cedar", Vector3(srx, sy + 0.45, 23.05), 0.055, 0.94, 8, false)
		k.call("cyl", "sr.cedar", Vector3(srx, ly + 0.45, 26.02), 0.055, 0.94, 8, false)
	# Carved cedar stair-head portal frame & landing newel caps cleanly marking the stairwell descent into Loom Hall (ZERO flat-floor rail!)
	Parts.door_frame(k, Vector3(-40.0, ly, 26.0), 2.8, 2.80, true)
	for nwx: float in [-41.18, -38.82]:
		k.call("bx", "sr.cedar.carv", Vector3(nwx, ly + 0.96, 26.02), Vector3(0.18, 0.10, 0.18), false)
	# Framed 4-legged reed-sheaf grading & twine-lashing bench tucked neatly along South loft wall (Shot 07 foreground-right!)
	k.call("bx", "sr.cedar.carv", Vector3(-43.0, ly + 0.72, 26.78), Vector3(2.10, 0.08, 0.76), false)
	k.call("bx", "sr.cedar",      Vector3(-43.0, ly + 0.24, 26.78), Vector3(1.86, 0.06, 0.56), false)
	for blx: float in [-43.92, -42.08]:
		for blz: float in [26.48, 27.08]:
			k.call("bx", "sr.cedar.carv", Vector3(blx, ly + 0.36, blz), Vector3(0.09, 0.72, 0.09), false)
	k.k.call("sol_box", -44.08, ly, 26.36, -41.92, ly + 0.80, 27.20)
	k.call("cyl", "sr.lash.ind", Vector3(-43.55, ly + 0.86, 26.78), 0.11, 0.20, 10, false)
	k.call("cyl", "sr.rope",     Vector3(-43.20, ly + 0.86, 26.78), 0.11, 0.20, 10, false)
	k.call("rod", "sr.reed.gold", Vector3(-42.85, ly + 0.82, 26.62), Vector3(-42.15, ly + 0.82, 26.92), 0.09, 0.07, 8, true)
	# Solid timber walls sealed cleanly UP inside open pitched roof thickness (North wall h=4.76 for 50 cm exterior overhang!)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, ly - 0.08, 26.0), Vector3(-54.0, ly - 0.08, 34.0), 4.62, 0.36, [])
	k.call("wall", "sr.reed.gold", Vector3(-36.0, ly - 0.08, 26.0), Vector3(-36.0, ly - 0.08, 34.0), 4.62, 0.36, [
		{"u": 4.0, "w": 2.4, "y": 1.28, "h": 1.6},
	])
	# Mullions, hinged timber shutters & slanted reed rain-hood dressing the Curing Loft's East window (crisp architectural craft in Shot 04!)
	for dz_e: float in [-0.6, 0.0, 0.6]:
		k.call("cyl", "sr.cedar", Vector3(-36.0, ly + 2.00, 30.0 + dz_e), 0.04, 1.62, 6, false)
	k.call("bx", "sr.cedar", Vector3(-36.0, ly + 1.18, 30.0), Vector3(0.46, 0.09, 2.52), false)
	k.call("bx", "sr.cedar", Vector3(-36.0, ly + 2.82, 30.0), Vector3(0.46, 0.10, 2.52), false)
	for sh_s: float in [-1.52, 1.52]:
		k.call("bx", "sr.cedar.carv", Vector3(-35.76, ly + 2.00, 30.0 + sh_s), Vector3(0.08, 1.62, 0.52), false)
	k.call("bx", "sr.reed.thatch", Vector3(-35.48, ly + 3.02, 30.0), Vector3(0.92, 0.12, 2.90), false)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, ly - 0.08, 34.0), Vector3(-36.0, ly - 0.08, 34.0), 4.76, 0.36, [
		{"u": 5.0, "w": 3.0, "y": 1.28, "h": 1.5},
		{"u": 13.0, "w": 3.0, "y": 1.28, "h": 1.5},
	])
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, ly + 0.09, 30.0), Vector3(0.16, 0.18, 7.5), false)
	# Louvered cedar drying mullions across Curing Loft windows!
	for wx_l: float in [-49.0, -41.0]:
		for dx_l: float in [-0.9, -0.3, 0.3, 0.9]:
			k.call("cyl", "sr.cedar", Vector3(wx_l + dx_l, ly + 1.95, 34.0), 0.04, 1.52, 6, false)
		k.call("bx", "sr.cedar", Vector3(wx_l, ly + 1.18, 34.0), Vector3(3.14, 0.09, 0.46), false)
		k.call("bx", "sr.cedar", Vector3(wx_l, ly + 2.72, 34.0), Vector3(3.14, 0.10, 0.46), false)
	# Soaring Open-Truss Pitched Reed-Thatch Roof over Curing Loft (eliminates flat box ceiling in Shot 07!)
	k.call("pitched_open_roof", "sr.reed.thatch", "sr.cedar.carv", Vector3(-45.0, ly + 4.56, 30.25), 19.2, 8.50, 1.90, true, 4)
	# Vertical wall pilasters & grounded knee-braces aligned cleanly to the 4 open trusses!
	for tx_c: float in [-50.42, -46.81, -43.19, -39.58]:
		k.call("bx",  "sr.cedar.carv", Vector3(tx_c, ly + 2.13, 26.20), Vector3(0.22, 4.26, 0.16), false)
		k.call("bx",  "sr.cedar.carv", Vector3(tx_c, ly + 2.13, 33.80), Vector3(0.22, 4.26, 0.16), false)
		k.call("rod", "sr.cedar.carv", Vector3(tx_c, ly + 3.36, 26.16), Vector3(tx_c, ly + 4.22, 27.08), 0.06, 0.06, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(tx_c, ly + 3.36, 33.84), Vector3(tx_c, ly + 4.22, 32.92), 0.06, 0.06, 6, true)
	# Two elevated suspended slatted cedar drying trays slung by 4-CORNER HEMP ROPE SLINGS anchored directly into trusses (-50.42, -46.81)!
	# BOTH trays generously stocked with twin bundled golden reed logs & dark indigo cord lashings so both read full in Shot 07!
	for rz_o: float in [28.4, 31.4]:
		k.call("bx", "sr.cedar.carv", Vector3(-48.62, ly + 2.65, rz_o), Vector3(5.6, 0.12, 1.24), false)
		for hx_o: float in [-50.42, -46.81]:
			for hz_s: float in [-0.54, 0.54]:
				k.call("cyl", "sr.rope",   Vector3(hx_o, ly + 3.44, rz_o + hz_s), 0.024, 1.54, 6, false)
				k.call("cyl", "sr.bronze", Vector3(hx_o, ly + 4.16, rz_o + hz_s), 0.044, 0.06, 8, false)
		for dz_b: float in [-0.28, 0.28]:
			k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(-51.1, ly + 2.94, rz_o + dz_b), Vector3(-48.62, ly + 2.97, rz_o + dz_b), Vector3(-46.1, ly + 2.94, rz_o + dz_b)]), 0.22, 10, true)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(-50.85, ly + 3.24, rz_o), Vector3(-48.62, ly + 3.27, rz_o), Vector3(-46.35, ly + 3.24, rz_o)]), 0.20, 10, true)
		for lx_b: float in [-50.2, -48.62, -47.0]:
			k.call("bx", "sr.lash.ind", Vector3(lx_b, ly + 3.06, rz_o), Vector3(0.08, 0.56, 0.96), false)
	# Rich Lived-In Curing Loft Clutter: tapered cinched-waist upside-down golden reed sheaves + woven reed aisle runner!
	k.call("bx", "sr.reed.check", Vector3(-45.8, ly + 0.018, 29.4), Vector3(11.2, 0.02, 2.35), false)
	k.call("rod", "sr.cedar.carv", Vector3(-53.45, ly + 3.25, 27.2), Vector3(-53.45, ly + 3.25, 32.8), 0.045, 0.045, 8, true)
	for shz: float in [27.9, 29.1, 30.3, 31.5, 32.4]:
		Parts.tapered_reed_sheaf(k, Vector3(-53.32, ly + 2.98, shz), 1.48)
	k.call("rod", "sr.cedar.carv", Vector3(-50.6, ly + 3.25, 26.42), Vector3(-43.2, ly + 3.25, 26.42), 0.045, 0.045, 8, true)
	for shx: float in [-49.8, -48.4, -47.0, -45.6, -44.2]:
		Parts.tapered_reed_sheaf(k, Vector3(shx, ly + 2.98, 26.52), 1.42)
	# Stacked golden curing reed-sheaf racks grounded on carved timber dunnage skids + rolled mat stacks, crates & baskets!
	for rx: float in [-50.8, -46.2]:
		k.call("bx", "sr.cedar.pitch", Vector3(rx, ly + 0.05, 31.6), Vector3(1.10, 0.14, 2.50), true)
		Parts.reed_truss_bundle(k, Vector3(rx, ly + 0.42, 31.6), 0.0, 2.8, 0.34)
		Parts.reed_truss_bundle(k, Vector3(rx, ly + 1.00, 31.6), 0.04, 2.6, 0.30)
	Parts.mat_roll_stack(k, Vector3(-43.6, ly, 29.8), PI * 0.5)
	Parts.barrel_cask(k, Vector3(-52.4, ly, 27.6), 0.34, 0.76)
	Parts.wooden_crate(k, Vector3(-45.4, ly, 27.45), Vector3(0.84, 0.54, 0.62), 0.0)
	Parts.wooden_crate(k, Vector3(-40.2, ly, 31.85), Vector3(0.88, 0.58, 0.64), 0.0)
	Parts.wooden_bucket(k, Vector3(-52.4, ly, 29.0), 1.05)
	# Foreground harvest basket & bound reed spool beside the grading bench (Shot 07 foreground polish!)
	Parts.lotus_bouquet_basket(k, Vector3(-40.8, ly, 30.25))
	Parts.wooden_bucket(k, Vector3(-41.55, ly, 27.55), 0.92)
	# Reed-trimming & twine-spool workbench along South loft wall + woven basket!
	k.call("bx", "sr.cedar", Vector3(-48.2, ly + 0.43, 27.1), Vector3(3.2, 0.90, 1.04), true)
	for spx: float in [-49.2, -48.4, -47.6]:
		k.call("cyl", "sr.rope", Vector3(spx, ly + 1.04, 27.1), 0.14, 0.30, 10, false)
	k.call("bx", "sr.reed.check", Vector3(-46.8, ly + 0.96, 27.1), Vector3(0.75, 0.16, 0.56), false)
	Parts.woven_chest(k, Vector3(-42.5, ly, 32.2), 0.0, false)

	# ---- 5. Zone II Lighting (3 warm workshop lanterns — ALL hung directly from open truss tie-beams with exact cord lengths!)
	Parts.hanging_wax_lantern(k, z, Vector3(-43.19, sy + 3.72, 20.0), false, lmask, 0.76)
	Parts.hanging_wax_lantern(k, z, Vector3(-46.81, sy + 3.72, 20.0), false, lmask, 0.76)
	Parts.hanging_wax_lantern(k, z, Vector3(-46.81, ly + 3.45, 30.0), false, lmask, 0.72)
	z.call("lamp", Vector3(-45.0, sy + 3.4, 20.0), Color(1.0, 0.80, 0.46), 3.6, 19.0, false)
	z.call("lamp", Vector3(-45.0, sy + 3.4,  9.2), Color(0.95, 0.78, 0.52), 3.8, 19.0, false)
	z.call("lamp", Vector3(-46.0, ly + 3.0, 30.0), Color(1.0, 0.82, 0.48), 3.4, 17.0, false)

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "mat_loom", Vector3(-43.6, sy + 1.5, 17.6), "Weave a Sinuous-Rill Prayer Mat", func() -> void:
		host.call("action_weave_mat")
	, "use")
	z.call("u", "dye_wax_vat", Vector3(-45.2, sy + 1.1, 7.6), "Dip Fresh Reeds & Beeswax Lanterns", func() -> void:
		host.call("action_dip_reeds_wax")
	, "use")
	z.call("u", "mat_bale_chest", Vector3(-42.5, ly + 0.8, 32.0), "Open the Weavers' Guild Mat-Bale Chest", func() -> void:
		host.call("action_open_mat_chest")
	, "store")
