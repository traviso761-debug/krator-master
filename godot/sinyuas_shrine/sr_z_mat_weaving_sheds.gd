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
	# Overhead slatted reed shade pergola along boardwalk
	for pz: float in [12.0, 18.0, 24.0, 30.0]:
		k.call("cyl", "sr.timber", Vector3(-28.6, py + 1.85, pz), 0.12, 3.70, 8, true)
		k.call("bx", "sr.cedar", Vector3(-32.0, py + 3.65, pz), Vector3(7.4, 0.18, 0.20), false)
	k.call("bx", "sr.reed.thatch", Vector3(-32.0, py + 3.88, 21.0), Vector3(7.8, 0.16, 19.5), false)
	# Gentle 20 cm timber entry ramps bridging boardwalk (+0.90) -> Loom Hall & Dye Workshop (+1.10)!
	k.call("sloped_ramp", "sr.timber", Vector3(-34.6, py, 20.0), Vector3(-36.1, sy, 20.0), 3.0, 0.18, 5)
	k.call("sloped_ramp", "sr.timber", Vector3(-34.6, py, 11.5), Vector3(-36.1, sy, 11.5), 2.6, 0.18, 5)

	# ---- 2. Great Reed-Mat Vertical Loom Hall (X in [-54, -36], Z in [14, 26], y = +1.10 m, h = 4.86 m!)
	k.call("bx", "sr.timber", Vector3(-45.0, sy - 0.14, 20.0), Vector3(18.0, 0.28, 12.0), true)
	for px: float in [-53.2, -48.0, -42.0, -36.8]:
		for pz: float in [14.8, 20.0, 25.2]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.68, pz), 0.20, 3.45, 8, false)
	# Solid timber & woven-reed perimeter walls tucked cleanly UP inside the roof slab (h = 4.86 -> ZERO sky slits!)
	k.call("wall", "sr.reed.gold", Vector3(-36.0, sy - 0.08, 14.0), Vector3(-36.0, sy - 0.08, 26.0), 4.94, 0.36, [
		{"u": 6.0, "w": 3.2, "y": 0.0, "h": 3.28},
	])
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
	# Dividing wall between Loom Hall (z>=14) and Dye/Wax Workshop (z<=14) with 3.4 m wide archway at x=-45!
	k.call("wall", "sr.cedar", Vector3(-54.0, sy - 0.08, 14.0), Vector3(-36.0, sy - 0.08, 14.0), 4.94, 0.34, [
		{"u": 9.0, "w": 3.4, "y": 0.0, "h": 3.38},
	])
	# North wall between Loom Hall and split-level Curing Loft (z = 26.0) with 2.8 m wide stair opening at x = -40!
	k.call("wall", "sr.cedar", Vector3(-54.0, sy - 0.08, 26.0), Vector3(-36.0, sy - 0.08, 26.0), 6.22, 0.36, [
		{"u": 14.0, "w": 2.8, "y": 0.0, "h": 4.48},
	])
	# Solid cedar corner piers capping the wall end-junctions along x = -36.0 & interior baseboards!
	k.call("bx", "sr.cedar", Vector3(-36.0, sy + 3.05, 26.0), Vector3(0.50, 6.20, 0.50), true)
	k.call("bx", "sr.cedar", Vector3(-36.0, sy + 2.44, 14.0), Vector3(0.50, 4.96, 0.50), true)
	k.call("bx", "sr.cedar", Vector3(-36.0, sy + 2.44,  4.0), Vector3(0.50, 4.96, 0.50), true)
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, sy + 0.09, 20.0), Vector3(0.16, 0.18, 11.4), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-47.80, sy + 0.09, 25.72), Vector3(11.6, 0.18, 0.16), false)
	# Warm cedar ceiling trusses with angled knee-braces + airtight ceiling slab + seated pitched woven-thatch roof!
	for tx: float in [-51.5, -47.0, -42.5, -38.0]:
		k.call("bx", "sr.cedar", Vector3(tx, sy + 4.48, 20.0), Vector3(0.28, 0.32, 11.6), false)
		k.call("rod", "sr.cedar.carv", Vector3(tx, sy + 3.55, 14.25), Vector3(tx, sy + 4.44, 15.25), 0.07, 0.07, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(tx, sy + 3.55, 25.75), Vector3(tx, sy + 4.44, 24.75), 0.07, 0.07, 6, true)
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, sy + 4.78, 20.0), Vector3(18.8, 0.28, 12.0), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar", Vector3(-45.0, sy + 4.86, 20.0), 19.2, 12.2, 2.30, true)

	# Four tall Vertical Ochre-and-Indigo Mat-Weaving Looms (with warp cords, clay weights & weaver stools!)
	Parts.vertical_mat_loom(k, Vector3(-49.2, sy, 17.4), 0.0)
	Parts.vertical_mat_loom(k, Vector3(-49.2, sy, 22.4), 0.0)
	Parts.vertical_mat_loom(k, Vector3(-43.6, sy, 17.4), 0.0)
	Parts.vertical_mat_loom(k, Vector3(-43.6, sy, 22.4), 0.0)
	# Wall-hung finished ochre-and-indigo woven prayer mats displayed on cedar wall pegs along West & North walls!
	for mx_w: float in [-50.8, -46.8, -43.4]:
		k.call("rod", "sr.cedar.carv", Vector3(mx_w - 0.85, sy + 3.45, 25.68), Vector3(mx_w + 0.85, sy + 3.45, 25.68), 0.045, 0.045, 8, true)
		k.call("bx", "sr.reed.check" if int(absf(mx_w)) % 2 == 0 else "sr.reed.indmat", Vector3(mx_w, sy + 2.35, 25.70), Vector3(1.42, 2.05, 0.06), false)
		k.call("bx", "sr.gilt", Vector3(mx_w, sy + 1.32, 25.70), Vector3(1.46, 0.06, 0.08), false)
	# Woven yarn/reed dye baskets & rolled finished prayer-mat supply stacks beside Loom Hall walls!
	for bk_p: Vector3 in [Vector3(-52.8, sy, 19.9), Vector3(-52.8, sy, 15.2), Vector3(-37.8, sy, 15.2)]:
		k.call("lathe_at", "sr.reed.gold", Vector2(bk_p.x, bk_p.z),
			[Vector2(0.26, 0.0), Vector2(0.38, 0.28), Vector2(0.42, 0.52), Vector2(0.36, 0.54)], 12, sy)
		k.call("lathe_at", "sr.reed.indmat" if bk_p.z > 18.0 else "sr.reed.check", Vector2(bk_p.x, bk_p.z),
			[Vector2(0.08, 0.0), Vector2(0.30, 0.14), Vector2(0.18, 0.26)], 10, sy + 0.48)
		k.k.call("sol_cyl", Vector3(bk_p.x, sy + 0.36, bk_p.z), 0.42, 0.72)
	Parts.reed_truss_bundle(k, Vector3(-38.0, sy + 0.32, 16.4), 0.0, 2.2, 0.30)
	Parts.reed_truss_bundle(k, Vector3(-38.0, sy + 0.32, 23.6), 0.0, 2.2, 0.30)

	# ---- 3. Reed Dye Vats & Wax-Lantern Dipping Workshop (X in [-54, -36], Z in [4, 14], y = +1.10 m!)
	# Split cleanly at z = 11.7 for E-W orthographic section cut (Shot 20) with poché core!
	k.call("bx", "sr.timber", Vector3(-45.0, sy - 0.14,  7.85), Vector3(18.0, 0.28, 7.70), true)
	k.call("bx", "sr.timber", Vector3(-45.0, sy - 0.14, 12.85), Vector3(18.0, 0.28, 2.30), true)
	k.call("bx", "sr.poche",  Vector3(-45.0, sy - 0.14, 11.62), Vector3(17.6, 0.22, 0.12), false)
	for px: float in [-53.2, -47.0, -41.0, -36.8]:
		for pz: float in [4.8, 9.5]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.68, pz), 0.20, 3.45, 8, false)
	# Perimeter walls of Dye & Wax Workshop raised cleanly to h=4.94 (ZERO eave sky slit in Shot 08!)
	k.call("wall", "sr.reed.gold", Vector3(-36.0, sy - 0.08, 4.0), Vector3(-36.0, sy - 0.08, 14.0), 4.94, 0.36, [
		{"u": 7.5, "w": 2.8, "y": 0.0, "h": 3.28},
	])
	k.call("wall", "sr.reed.gold", Vector3(-54.0, sy - 0.08, 4.0), Vector3(-54.0, sy - 0.08, 14.0), 4.94, 0.36, [
		{"u": 5.0, "w": 2.4, "y": 1.38, "h": 1.6},
	])
	for dz_w: float in [-0.6, 0.0, 0.6]:
		k.call("cyl", "sr.cedar", Vector3(-54.0, sy + 2.10, 9.0 + dz_w), 0.04, 1.62, 6, false)
	k.call("bx", "sr.cedar", Vector3(-54.0, sy + 1.28, 9.0), Vector3(0.46, 0.09, 2.52), false)
	k.call("bx", "sr.cedar", Vector3(-54.0, sy + 2.92, 9.0), Vector3(0.46, 0.10, 2.52), false)
	k.call("wall", "sr.cedar", Vector3(-54.0, sy - 0.08, 4.0), Vector3(-36.0, sy - 0.08, 4.0), 4.94, 0.36, [
		{"u": 9.0, "w": 2.8, "y": 0.0, "h": 3.28},
	])
	k.call("bx", "sr.cedar.pitch", Vector3(-53.72, sy + 0.09, 9.0), Vector3(0.16, 0.18, 9.4), false)
	# Sloped exit ramp south from Dye Workshop (+1.10) down to Blue-Lotus Causeway (+0.90)
	k.call("sloped_ramp", "sr.timber", Vector3(-45.0, sy, 4.1), Vector3(-45.0, py, 2.8), 2.6, 0.18, 4)
	# Closed thatched roof split at z = 11.7 + full-depth seated pitched thatch roof (spans z=3.7..14.3 -> ZERO gap!)
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, sy + 4.78,  7.85), Vector3(18.8, 0.28, 7.90), false)
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, sy + 4.78, 12.85), Vector3(18.8, 0.28, 2.50), false)
	k.call("bx", "sr.poche",       Vector3(-45.0, sy + 4.78, 11.62), Vector3(18.2, 0.20, 0.12), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar", Vector3(-45.0, sy + 4.86, 9.0), 19.2, 10.6, 2.05, true)
	# Exposed cedar cross-beams overhead in Dye Workshop supporting the hanging lantern dipping pole!
	for tx_d: float in [-50.8, -45.0, -39.2]:
		k.call("bx", "sr.cedar", Vector3(tx_d, sy + 4.50, 9.0), Vector3(0.24, 0.28, 9.6), false)

	# Three Open Brimming Coopered Vats: Glossy Indigo Dye, Mud-Ochre Dye & Heated Glowing Molten Beeswax!
	Parts.dye_or_wax_vat(k, Vector3(-49.6, sy, 7.2), "sr.dye.indigo", 1.05, false)
	Parts.dye_or_wax_vat(k, Vector3(-45.2, sy, 7.2), "sr.dye.ochre",  1.05, false)
	Parts.dye_or_wax_vat(k, Vector3(-40.6, sy, 7.2), "sr.wax.molten", 0.96, true)
	# Overhead wax-lantern drying pole cleanly suspended by vertical timber hangers from ceiling trusses (ZERO floating rod!)
	k.call("rod", "sr.cedar", Vector3(-51.2, sy + 3.25, 10.6), Vector3(-38.8, sy + 3.25, 10.6), 0.06, 0.06, 8, true)
	for hx_p: float in [-50.8, -45.0, -39.2]:
		k.call("cyl", "sr.cedar", Vector3(hx_p, sy + 3.90, 10.6), 0.055, 1.32, 8, false)
	for di in 6:
		Parts.hanging_wax_lantern(k, z, Vector3(-50.0 + float(di) * 2.0, sy + 2.85, 10.6), di % 3 == 0, lmask)
	# Beeswax cake & dipping workbench along South-East wall + A-frame dyed-skein drying rack along West wall!
	k.call("bx", "sr.cedar", Vector3(-38.8, sy + 0.44, 5.2), Vector3(2.4, 0.88, 0.96), true)
	for wi in 3:
		k.call("bx", "sr.wax.gold", Vector3(-39.4 + float(wi) * 0.56, sy + 0.95, 5.2), Vector3(0.38, 0.14, 0.28), false)
	# A-frame dripping indigo & ochre dyed reed-skein rack against West wall (-52.6, z in [5.5, 11.5])
	for rz_r: float in [6.0, 11.2]:
		k.call("cyl", "sr.cedar", Vector3(-52.5, sy + 1.05, rz_r), 0.06, 2.10, 8, true)
	k.call("rod", "sr.cedar", Vector3(-52.5, sy + 2.04, 5.8), Vector3(-52.5, sy + 2.04, 11.4), 0.05, 0.05, 8, true)
	for ski in 5:
		var skz := 6.6 + float(ski) * 1.0
		k.call("bx", "sr.curt.ind" if ski % 2 == 0 else "sr.curt.ochre", Vector3(-52.5, sy + 1.42, skz), Vector3(0.14, 1.15, 0.44), false)

	# ---- 4. Split-Level Elevated Reed-Curing & Bale Loft (X in [-54, -36], Z in [26, 34], y = +2.70 m!)
	k.call("bx", "sr.timber", Vector3(-45.0, ly - 0.14, 30.0), Vector3(18.0, 0.28, 8.0), true)
	# Under-loft timber skirt grounded cleanly down to y = -2.35 m into silt bed!
	k.call("bx", "sr.timber.wet", Vector3(-45.0, 0.10, 30.0), Vector3(17.8, 4.90, 7.8), false)
	# 10-riser cedar stair climbing 1.60 m (16.0 cm risers) from Loom Hall (+1.10) up to Curing Loft (+2.70)!
	k.call("stair_flight", "sr.cedar", Vector3(-40.0, sy, 23.0), Vector3(-40.0, ly, 26.0), 2.3, 10)
	# Carved cedar safety balustrade framing the Curing Loft stair opening!
	k.call("pier_rail", Vector3(-41.35, ly, 26.25), Vector3(-41.35, ly, 28.4), 0.96)
	# Solid timber walls tucked cleanly UP inside roof slab (h=4.54 -> ZERO sky slit!)
	k.call("wall", "sr.reed.gold", Vector3(-54.0, ly - 0.08, 26.0), Vector3(-54.0, ly - 0.08, 34.0), 4.54, 0.36, [])
	k.call("wall", "sr.reed.gold", Vector3(-36.0, ly - 0.08, 26.0), Vector3(-36.0, ly - 0.08, 34.0), 4.54, 0.36, [
		{"u": 4.0, "w": 2.4, "y": 1.28, "h": 1.6},
	])
	k.call("wall", "sr.reed.gold", Vector3(-54.0, ly - 0.08, 34.0), Vector3(-36.0, ly - 0.08, 34.0), 4.54, 0.36, [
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
	# Exposed cedar ceiling trusses & overhead slatted drying racks laden with golden totora sheaves!
	for tx_c: float in [-51.0, -46.5, -42.0, -37.8]:
		k.call("bx", "sr.cedar", Vector3(tx_c, ly + 4.10, 30.0), Vector3(0.24, 0.26, 7.6), false)
	# Two elevated suspended slatted cedar drying racks loaded with curing golden reed bundles overhead!
	for rz_o: float in [28.4, 31.4]:
		k.call("bx", "sr.cedar.carv", Vector3(-48.4, ly + 2.65, rz_o), Vector3(7.4, 0.12, 1.30), false)
		for hx_o: float in [-51.6, -45.2]:
			k.call("cyl", "sr.rope", Vector3(hx_o, ly + 3.35, rz_o), 0.025, 1.42, 6, false)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(-51.4, ly + 2.94, rz_o), Vector3(-48.4, ly + 2.96, rz_o), Vector3(-45.4, ly + 2.94, rz_o)]), 0.22, 10, true)
	k.call("bx", "sr.reed.thatch", Vector3(-45.0, ly + 4.38, 30.0), Vector3(18.8, 0.28, 8.6), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar", Vector3(-45.0, ly + 4.46, 30.0), 19.2, 8.8, 1.85, true)
	# Stacked golden curing reed-sheaf racks, reed-trimming workbench & Weavers' Guild Mat-Bale Chest!
	for rx: float in [-50.8, -46.2]:
		Parts.reed_truss_bundle(k, Vector3(rx, ly + 0.34, 31.6), 0.0, 2.8, 0.34)
		Parts.reed_truss_bundle(k, Vector3(rx, ly + 0.92, 31.6), 0.04, 2.6, 0.30)
	# Reed-trimming & twine-spool workbench along South loft wall!
	k.call("bx", "sr.cedar", Vector3(-48.2, ly + 0.44, 27.1), Vector3(3.2, 0.88, 1.04), true)
	for spx: float in [-49.2, -48.4, -47.6]:
		k.call("cyl", "sr.rope", Vector3(spx, ly + 1.04, 27.1), 0.14, 0.30, 10, false)
	k.call("bx", "sr.reed.check", Vector3(-46.8, ly + 0.96, 27.1), Vector3(0.75, 0.16, 0.56), false)
	Parts.woven_chest(k, Vector3(-42.5, ly, 32.2), 0.0, false)

	# ---- 5. Zone II Lighting (3 warm workshop lanterns — strictly within 24-lamp total budget!)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, sy + 3.7, 20.0), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-49.2, sy + 3.7, 20.0), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3(-45.0, ly + 3.4, 30.0), false, lmask)
	z.call("lamp", Vector3(-45.0, sy + 3.4, 20.0), Color(1.0, 0.80, 0.46), 3.2, 18.0, false)
	z.call("lamp", Vector3(-45.0, sy + 3.4,  9.2), Color(0.95, 0.78, 0.52), 3.2, 16.0, false)
	z.call("lamp", Vector3(-45.0, ly + 3.0, 30.0), Color(1.0, 0.82, 0.48), 2.8, 15.0, false)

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
