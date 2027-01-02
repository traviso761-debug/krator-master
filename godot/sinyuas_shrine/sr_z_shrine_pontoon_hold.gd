extends RefCounted
## ZONE VII: shrine_pontoon_hold (MOVING VESSEL, y = -0.85 m!) — UNDER-DECK BUOYANT CEDAR
## PONTOON BILGE, ANCHOR-STONE CRAWL, REED-BUNDLE LASHER, HIDDEN BLUE-LOTUS SEED ARK,
## AND UNDERWATER MOONGLASS VIEWING PORT!
## Tier 3 Dramatic Lighting: dark tarred cedar ribs lit from below by undulating aqua-teal
## Lake Erehwon caustics glowing through the central Reflection-Well shaft & floor moonglass port!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var by := SrPlan.BILGE_Y      # -0.85 m bilge deck
	var dy := SrPlan.DECK_Y       # +1.50 m main deck above

	# ---- 1. Watertight Oiled-Oak & Pitch-Caulked Cedar Keel Floor (y = -0.98 .. -0.85, split at x=0 & z=2.2!)
	# Rich oiled coopered-oak bilge floorboards (eliminates >4m pitch-black void in Shot 15!) + structural dark stringers!
	k.call("bx", "sr.timber", Vector3(-2.80, by - 0.08, -1.90), Vector3(5.60, 0.16, 8.20), true)
	k.call("bx", "sr.timber", Vector3( 2.30, by - 0.08, -1.90), Vector3(4.60, 0.16, 8.20), true)
	k.call("bx", "sr.timber", Vector3(-2.80, by - 0.08,  5.50), Vector3(5.60, 0.16, 6.60), true)
	k.call("bx", "sr.timber", Vector3( 2.30, by - 0.08,  5.50), Vector3(4.60, 0.16, 6.60), true)
	k.call("bx", "sr.timber", Vector3( 6.00, by - 0.08,  7.97), Vector3(2.80, 0.16, 2.26), true)
	# Section-cut poché strips inside the cedar keel along x = 0 & z = +2.2!
	k.call("bx", "sr.poche",  Vector3(-0.08, by - 0.08,  1.40), Vector3(0.12, 0.12, 14.4), false)
	k.call("bx", "sr.poche",  Vector3(-0.50, by - 0.08,  2.14), Vector3(9.80, 0.12, 0.10), false)

	# ---- 2. Watertight Warm-Cedar Hull Bulkheads (y = -0.85 .. +1.25 m -> LookAudit 0 holes & rich timber glow!)
	k.call("wall", "sr.cedar", Vector3(-5.60, by, -6.0), Vector3(-5.60, by,  8.8), 2.15, 0.32, [])
	k.call("wall", "sr.cedar", Vector3(-5.60, by, -6.0), Vector3( 4.60, by, -6.0), 2.15, 0.32, [])
	k.call("wall", "sr.cedar", Vector3(-5.60, by,  8.8), Vector3( 4.60, by,  8.8), 2.15, 0.32, [])
	# East bilge bulkhead at x = +4.60 with wide 2.1 m portal at z in [6.50, 8.60] connecting to Companionway Stair!
	k.call("wall", "sr.cedar", Vector3( 4.60, by, -6.0), Vector3( 4.60, by,  8.8), 2.15, 0.32, [
		{"u": 13.55, "w": 2.1, "y": 0.0, "h": 2.04},
	])
	# Dark tarred-cedar lower bilge waterproof chine wainscoting along interior walls (sunk 2 cm -> 0 coplanar!)
	k.call("bx", "sr.cedar.pitch", Vector3(-5.36, by + 0.16,  1.40), Vector3(0.14, 0.36, 14.4), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-0.50, by + 0.16,  8.56), Vector3(9.80, 0.36, 0.14), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-0.50, by + 0.16, -5.76), Vector3(9.80, 0.36, 0.14), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 4.36, by + 0.16,  0.10), Vector3(0.14, 0.36, 11.8), false)
	# Companionway Stairwell Outer Casing capped STRICTLY at y <= +1.47 m (NEVER pokes outside curved reed shell!)
	k.call("wall", "sr.cedar.pitch", Vector3(7.30, by, 2.0), Vector3(7.30, by, 9.0), 2.32, 0.28, [])
	k.call("wall", "sr.cedar.pitch", Vector3(4.60, by, 9.0), Vector3(7.36, by, 9.0), 2.32, 0.28, [])
	k.call("wall", "sr.cedar.pitch", Vector3(4.60, by, 2.0), Vector3(7.36, by, 2.0), 2.12, 0.28, [])
	# Outer companionway cheek capped flush below deck (+1.47 m); invisible upper collider keeps walkers inside curved ribs!
	k.call("bx", "sr.cedar.pitch", Vector3(6.72, by + 1.16, 4.42), Vector3(0.50, 2.32, 4.86), true)
	k.k.call("sol_box", 6.52, dy, 2.0, 7.52, dy + 3.0, 9.0)
	# 16-riser Cedar Companionway Stair descending 2.35 m (14.69 cm risers) flush from y=+1.50 at z=1.94 down to y=-0.85 at z=6.84!
	k.call("stair_flight", "sr.cedar", Vector3(5.68, dy, 1.94), Vector3(5.68, by, 6.84), 1.72, 16)

	# Warm Smooth-Planked Cedar Bilge Ceiling Soffit Sheathing (matches bulkheads -> ZERO grey corrugated moiré in Shot 15!)
	var cy_s := 1.21
	k.call("bx", "sr.cedar", Vector3(-0.50, cy_s,  6.15), Vector3(10.00, 0.06, 5.10), false)
	k.call("bx", "sr.cedar", Vector3(-0.50, cy_s, -2.55), Vector3(10.00, 0.06, 6.70), false)
	k.call("bx", "sr.cedar", Vector3(-3.45, cy_s,  2.20), Vector3( 4.10, 0.06, 2.80), false)
	k.call("bx", "sr.cedar", Vector3( 2.95, cy_s,  2.20), Vector3( 3.10, 0.06, 2.80), false)

	# Continuous Wall-to-Wall Oiled-Cedar Hull Beams with Matching Vertical Hull Knees on ALL 4 Bulkheads (dark oiled wood -> ZERO silver beam glare!)
	for rz: float in [-4.5, -2.0, 0.5, 4.0, 7.15]:
		k.call("bx", "sr.cedar.carv", Vector3(-0.50, by + 1.94, rz), Vector3(10.00, 0.22, 0.24), false)
		k.call("bx", "sr.cedar.carv", Vector3(-5.34, by + 1.00, rz), Vector3(0.24, 1.92, 0.24), true)
		k.call("bx", "sr.cedar.carv", Vector3( 4.34, by + 1.00, rz), Vector3(0.24, 1.92, 0.24), true)
		# Diagonal timber hull knees bracing ceiling beams cleanly above headroom into both bulkheads!
		k.call("rod", "sr.cedar.carv", Vector3(-5.32, by + 1.60, rz), Vector3(-4.72, by + 1.92, rz), 0.075, 0.075, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3( 4.32, by + 1.60, rz), Vector3( 3.72, by + 1.92, rz), 0.075, 0.075, 6, true)
	for rx_b: float in [-3.4, -0.5, 2.4]:
		k.call("bx",  "sr.cedar.carv", Vector3(rx_b, by + 1.00, 8.54), Vector3(0.24, 1.92, 0.24), true)
		k.call("rod", "sr.cedar.carv", Vector3(rx_b, by + 1.60, 8.52), Vector3(rx_b, by + 1.92, 7.92), 0.075, 0.075, 6, true)

	# Carved Cedar Architrave framing the REAL East Companionway Stair Portal (x = +4.60, z = 7.55) descending from the Nave!
	Parts.door_frame(k, Vector3(4.60, by, 7.55), 2.10, 2.02, false)
	# Nautical Spare Punting-Pole & Rigging-Tool Horizontal Rack mounted cleanly on the North Bulkhead (ZERO dead-end ceiling ladder in Shots 15 & 20!)
	for rpx: float in [-2.70, -1.10]:
		k.call("bx", "sr.cedar.carv", Vector3(rpx, by + 1.12, 8.52), Vector3(0.14, 1.24, 0.14), false)
		for rpy: float in [0.76, 1.12, 1.48]:
			k.call("bx", "sr.bronze", Vector3(rpx, by + rpy, 8.40), Vector3(0.08, 0.07, 0.22), false)
	for rpy_p: float in [0.80, 1.16, 1.52]:
		k.call("rod", "sr.reed.dry", Vector3(-3.20, by + rpy_p, 8.38), Vector3(-0.62, by + rpy_p, 8.38), 0.036, 0.032, 8, true)
	Parts.coiled_hawser(k, Vector3(-1.85, by, 8.05), 0.34)

	# ---- 3. Central Watertight Reflection-Well Aqua-Glass Aquarium Shaft plunging straight through the bilge!
	# Seated cleanly into carved octagonal cedar & bronze floor/ceiling collars with 4 bronze corner stanchions!
	k.call("cyl", "sr.cedar",  Vector3(0.0, by + 0.06, 2.20), 1.32, 0.16, 16, false)
	k.call("cyl", "sr.bronze", Vector3(0.0, by + 0.15, 2.20), 1.24, 0.08, 16, false)
	k.call("cyl", "sr.cedar",  Vector3(0.0, cy_s - 0.08, 2.20), 1.36, 0.20, 16, false)
	k.call("cyl", "sr.bronze", Vector3(0.0, cy_s - 0.21, 2.20), 1.24, 0.08, 16, false)
	var well_col_mat := StandardMaterial3D.new()
	well_col_mat.albedo_color = Color(0.05, 0.36, 0.44, 0.50)
	well_col_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	well_col_mat.roughness = 0.08
	well_col_mat.metallic = 0.14
	well_col_mat.emission_enabled = true
	well_col_mat.emission = Color(0.06, 0.48, 0.58)
	well_col_mat.emission_energy_multiplier = 0.34
	var well_col := MeshInstance3D.new()
	var wcm := CylinderMesh.new(); wcm.top_radius = 1.10; wcm.bottom_radius = 1.10; wcm.height = 1.76; wcm.radial_segments = 28
	well_col.mesh = wcm; well_col.material_override = well_col_mat
	well_col.position = Vector3(0.0, by + 1.04, 2.20); well_col.layers = lmask; well_col.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(well_col)
	k.k.call("sol_box", -1.30, by, 0.90, 1.30, by + 2.08, 3.50)
	# Visible golden & pearl koi swimming STRICTLY inside the glowing translucent aqua Reflection-Well column (r <= 0.65)!
	Parts.koi_fish(k, Vector3(-0.34, by + 0.72, 1.78),  0.4, true)
	Parts.koi_fish(k, Vector3( 0.36, by + 1.24, 2.55), -2.2, false)
	Parts.koi_fish(k, Vector3(-0.16, by + 0.46, 2.60),  1.1, true)
	# Chased bronze compression bands & 4 vertical corner stanchions framing the aquatic glass column!
	for hy: float in [by + 0.58, by + 1.06, by + 1.54]:
		var ring := PackedVector3Array()
		for ai in 29:
			var ang := float(ai) * TAU / 28.0
			ring.append(Vector3(cos(ang) * 1.15, hy, 2.20 + sin(ang) * 1.15))
		k.call("tube", "sr.bronze", ring, 0.045, 8, false)
	for st_i in 4:
		var sa := float(st_i) * PI * 0.5 + PI * 0.25
		k.call("cyl", "sr.bronze", Vector3(cos(sa) * 1.16, by + 1.04, 2.20 + sin(sa) * 1.16), 0.042, 1.76, 8, false)

	# ---- 4. HERO PROPS: Underwater Moonglass Viewing Port, WORKING Reed-Truss Lashing Rig, Seed Ark & Rich Bilge Works!
	# Brass-rimmed octagonal Underwater Moonglass Viewing Port inset cleanly inside a flush carved-cedar deck border (ZERO overhang!)
	var px_m := -2.95
	var pz_m :=  2.20
	k.call("bx", "sr.cedar.carv", Vector3(px_m, by + 0.008, pz_m), Vector3(2.44, 0.04, 2.44), false)
	var port_prof: Array[Vector2] = [Vector2(1.08, 0.0), Vector2(1.08, 0.07), Vector2(0.88, 0.09), Vector2(0.86, 0.0)]
	k.call("lathe_at", "sr.bronze", Vector2(px_m, pz_m), port_prof, 16, by + 0.02)
	var port_glass := MeshInstance3D.new()
	var pgm := CylinderMesh.new(); pgm.top_radius = 0.86; pgm.bottom_radius = 0.86; pgm.height = 0.04; pgm.radial_segments = 16
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.06, 0.42, 0.52)
	pmat.emission_enabled = true; pmat.emission = Color(0.08, 0.52, 0.62); pmat.emission_energy_multiplier = 0.95
	pmat.roughness = 0.12; pmat.metallic = 0.16
	port_glass.mesh = pgm; port_glass.material_override = pmat
	port_glass.position = Vector3(px_m, by + 0.055, pz_m); port_glass.layers = lmask; port_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(port_glass)
	# Xanadu 8-spoke bronze nautical wheel muntin + concentric inner ring echoing the Bow Wheel Oculus!
	for si in 4:
		var a := float(si) * PI / 4.0 + PI / 8.0
		var p0 := Vector3(px_m - cos(a) * 0.86, by + 0.082, pz_m - sin(a) * 0.86)
		var p1 := Vector3(px_m + cos(a) * 0.86, by + 0.082, pz_m + sin(a) * 0.86)
		k.call("rod", "sr.bronze", p0, p1, 0.020, 0.020, 6, true)
	var m_in_ring := PackedVector3Array()
	for mi_r in 17:
		var ma_r := float(mi_r) * TAU / 16.0
		m_in_ring.append(Vector3(px_m + cos(ma_r) * 0.44, by + 0.082, pz_m + sin(ma_r) * 0.44))
	k.call("tube", "sr.bronze", m_in_ring, 0.022, 6, false)
	k.call("lathe_at", "sr.bronze", Vector2(px_m, pz_m), [Vector2(0.14, 0.0), Vector2(0.14, 0.03), Vector2(0.08, 0.03)], 12, by + 0.068)
	Parts.koi_fish(k, Vector3(px_m - 0.26, by + 0.052, pz_m + 0.26),  0.85, true)
	Parts.koi_fish(k, Vector3(px_m + 0.28, by + 0.052, pz_m - 0.24), -2.10, false)

	# WORKING Reed-Truss Lashing-Press Trestle (overhead clamping yoke, tension lever-arm, hanging twine reels & wooden caulking mallet!)
	k.call("bx", "sr.cedar", Vector3(-4.05, by + 0.07, 5.85), Vector3(1.56, 0.18, 2.86), true)
	for cz_c: float in [4.75, 5.85, 6.95]:
		k.call("bx", "sr.cedar.carv", Vector3(-4.05, by + 0.20, cz_c), Vector3(1.60, 0.12, 0.18), false)
	for cx_post: float in [-4.78, -3.32]:
		for cz_post: float in [4.75, 6.95]:
			k.call("cyl", "sr.cedar", Vector3(cx_post, by + 0.86, cz_post), 0.065, 1.56, 8, true)
	# Overhead timber clamping yoke & long cedar tensioning windlass lever pressing the fresh reed truss tight!
	k.call("bx",  "sr.cedar.carv", Vector3(-4.05, by + 1.56, 4.75), Vector3(1.72, 0.14, 0.18), false)
	k.call("bx",  "sr.cedar.carv", Vector3(-4.05, by + 1.56, 6.95), Vector3(1.72, 0.14, 0.18), false)
	k.call("rod", "sr.cedar.carv", Vector3(-3.32, by + 1.46, 5.85), Vector3(-3.16, by + 1.12, 5.30), 0.045, 0.036, 8, true)
	k.call("cyl", "sr.bronze",     Vector3(-4.05, by + 1.48, 5.85), 0.08, 0.36, 8, false)
	k.call("rod", "sr.rope",       Vector3(-4.05, by + 1.54, 4.75), Vector3(-4.05, by + 1.54, 6.95), 0.025, 0.025, 6, true)
	# Hanging spare hemp lashing spools + wooden caulking mallet on the press frame!
	k.call("cyl", "sr.rope", Vector3(-3.32, by + 1.18, 4.55), 0.14, 0.22, 10, false)
	k.call("cyl", "sr.lash.ind", Vector3(-3.32, by + 0.90, 4.55), 0.13, 0.20, 10, false)
	Parts.reed_truss_bundle(k, Vector3(-4.35, by + 0.50, 5.85), 0.0,  2.7, 0.30)
	Parts.reed_truss_bundle(k, Vector3(-3.72, by + 0.48, 5.85), 0.02, 2.6, 0.28)
	Parts.reed_truss_bundle(k, Vector3(-4.05, by + 0.98, 5.85), -0.02, 2.5, 0.28)

	# Rich Authentic Maritime Bilge Clutter (ZERO misplaced mossy rope donuts! Bilge pump, grounded pitch cauldron, caulking tools, ballast & casks!)
	Parts.barrel_cask(k, Vector3( 3.25, by,  1.25), 0.35, 0.80)
	Parts.barrel_cask(k, Vector3( 3.35, by,  2.15), 0.32, 0.74)
	Parts.barrel_cask(k, Vector3( 2.85, by,  4.20), 0.34, 0.78)
	# Visible Hand-Operated Cedar & Bronze Bilge Pump + Drain Trough placed cleanly in mid-left view (Shot 15)!
	k.call("cyl", "sr.cedar.carv", Vector3( 1.85, by + 0.62,  3.75), 0.15, 1.24, 10, true)
	k.call("cyl", "sr.bronze",     Vector3( 1.85, by + 1.20,  3.75), 0.18, 0.10, 10, false)
	k.call("rod", "sr.iron",       Vector3( 1.85, by + 1.08,  3.75), Vector3( 1.05, by + 1.38, 3.75), 0.032, 0.026, 6, true)
	k.call("rod", "sr.bronze",     Vector3( 1.85, by + 0.76,  3.75), Vector3( 2.38, by + 0.62, 3.75), 0.045, 0.040, 6, true)
	k.call("bx",  "sr.timber",     Vector3( 2.38, by + 0.16,  3.75), Vector3(0.68, 0.34, 0.56), true)
	# Tarred Caulking-Pitch Cauldron SOLIDLY GROUNDED in a Forged Bronze-and-Iron Tripod Ring Cradle on a Stone Hearth Pad (Shot 15)!
	Parts.wooden_crate(k, Vector3( 1.95, by, 0.15), Vector3(0.88, 0.54, 0.74), 0.0)
	k.call("cyl", "sr.cedar.carv", Vector3( 1.95, by + 0.64, 0.15), 0.09, 0.18, 8, false)
	k.call("rod", "sr.cedar",      Vector3( 1.95, by + 0.64, 0.15), Vector3( 2.28, by + 0.62, 0.22), 0.026, 0.024, 6, true)
	var cx_p := 1.05
	var cz_p := -0.35
	k.call("bx",  "sr.stone.ghat", Vector3(cx_p, by + 0.02, cz_p), Vector3(0.86, 0.04, 0.86), false)
	k.call("cyl", "sr.ember",      Vector3(cx_p, by + 0.06, cz_p), 0.22, 0.05, 10, false)
	# Forged bronze tripod ring cradle + 3 flared legs bolted cleanly to the stone hearth pad!
	var cr_ring := PackedVector3Array()
	for ci_r in 15:
		var ca_r := float(ci_r) * TAU / 14.0
		cr_ring.append(Vector3(cx_p + cos(ca_r) * 0.29, by + 0.22, cz_p + sin(ca_r) * 0.29))
	k.call("tube", "sr.bronze", cr_ring, 0.028, 8, false)
	for li_c in 3:
		var la_c := float(li_c) * TAU / 3.0 + 0.45
		var top_l := Vector3(cx_p + cos(la_c) * 0.29, by + 0.24, cz_p + sin(la_c) * 0.29)
		var bot_l := Vector3(cx_p + cos(la_c) * 0.36, by + 0.03, cz_p + sin(la_c) * 0.36)
		k.call("rod", "sr.bronze", bot_l, top_l, 0.032, 0.026, 6, true)
		k.call("cyl", "sr.iron",   bot_l + Vector3(0, 0.015, 0), 0.052, 0.03, 8, false)
	k.call("lathe_at", "sr.iron", Vector2(cx_p, cz_p), [Vector2(0.14, 0.0), Vector2(0.28, 0.10), Vector2(0.30, 0.32), Vector2(0.25, 0.36)], 12, by + 0.15)
	k.call("lathe_at", "sr.bronze", Vector2(cx_p, cz_p), [Vector2(0.28, 0.0), Vector2(0.32, 0.03), Vector2(0.27, 0.05)], 12, by + 0.46)
	k.call("cyl", "sr.lacq.blk", Vector3(cx_p, by + 0.48, cz_p), 0.24, 0.04, 10, false)
	k.call("rod", "sr.cedar",    Vector3(cx_p, by + 0.44, cz_p), Vector3(cx_p + 0.33, by + 1.32, cz_p + 0.25), 0.026, 0.022, 6, true)
	k.k.call("sol_cyl", Vector3(cx_p, by + 0.28, cz_p), 0.42, 0.56)
	# Stacked Carved Basalt Hull-Ballast Blocks racked neatly aft along Port bulkhead (clear of Moonglass Port border!)
	for bi_s in 3:
		k.call("bx", "sr.stone.wet", Vector3(-4.95, by + 0.16, -3.70 + float(bi_s) * 0.72), Vector3(0.62, 0.32, 0.56), false)
	k.call("bx", "sr.stone.wet", Vector3(-4.95, by + 0.46, -3.34), Vector3(0.56, 0.28, 0.52), false)
	k.k.call("sol_box", -5.34, by, -4.04, -4.58, by + 0.68, -1.92)
	Parts.wooden_bucket(k, Vector3(-3.05, by,  3.75), 1.05)
	Parts.wooden_bucket(k, Vector3( 2.45, by,  6.70), 1.10)
	Parts.wooden_bucket(k, Vector3( 0.85, by,  0.48), 1.00)
	# Heavy Carved Wet-Basalt Anchor-Stones wrapped in Coiled Hemp Hawsers (tucked cleanly clear of Shot 15 camera corner!)
	Parts.anchor_stone(k, Vector3(-4.5, by, -4.8))
	Parts.anchor_stone(k, Vector3( 3.2, by, -4.6))
	Parts.anchor_stone(k, Vector3( 1.4, by, -4.8))
	# Bespoke Hero Reliquary: The Sealed Blue-Lotus Seed Ark + Glazed Celadon Wax-Sealed Rhizome Amphorae!
	var seed_ark := Parts.seed_ark_hero(k, z, Vector3(2.8, by, -2.0), lmask)
	for jz: float in [-3.15, -0.85]:
		k.call("bx", "sr.cedar", Vector3(3.55, by + 0.07, jz), Vector3(0.56, 0.18, 0.56), true)
		k.call("lathe_at", "sr.celadon", Vector2(3.55, jz),
			[Vector2(0.14, 0.0), Vector2(0.24, 0.24), Vector2(0.20, 0.48), Vector2(0.10, 0.58), Vector2(0.14, 0.64)], 14, by + 0.16)
		k.call("cyl", "sr.wax.gold", Vector3(3.55, by + 0.82, jz), 0.11, 0.06, 10, false)
		k.k.call("sol_cyl", Vector3(3.55, by + 0.44, jz), 0.28, 0.88)

	# ---- 5. Zone VII Lighting (2 lamps within 24-lamp budget: Low Marine Aqua Caustic Uplight + Warm Cedar Bilge Lantern!)
	# Compact overhead brass bulkhead lanterns tucked cleanly above non-walkable fixtures (ZERO head-clipping!)
	Parts.hanging_wax_lantern(k, z, Vector3(-3.95, by + 1.84,  5.60), false, lmask, 0.14)
	Parts.hanging_wax_lantern(k, z, Vector3( 2.85, by + 1.84,  4.20), false, lmask, 0.14)
	Parts.hanging_wax_lantern(k, z, Vector3( 3.25, by + 1.84,  1.25), false, lmask, 0.14)
	Parts.hanging_wax_lantern(k, z, Vector3( 3.65, by + 1.84, -3.15), false, lmask, 0.14)
	# Positioned low right over the Moonglass Port (y = by + 0.34 -> 1.51 m below ceiling beams -> ZERO cyan beam-underside glare!)
	z.call("lamp", Vector3(px_m, by + 0.34, pz_m), Color(0.14, 0.72, 0.84),  2.2, 14.0, false)
	z.call("lamp", Vector3( 1.2, by + 1.52, 1.8), Color(1.00, 0.76, 0.38), 10.5, 25.0, false)

	z.set_meta("hold_rig", {"port_mat": pmat})

	# ---- 6. Interactive Prompts ([E] & [Alt])
	z.call("u", "reed_truss_lasher", Vector3(-3.8, by + 0.8, 5.6), "Lash a Fresh Buoyancy Reed Truss", func() -> void:
		host.call("action_lash_reed_truss")
	, "use")
	z.call("u", "seed_ark", Vector3(2.8, by + 0.8, -2.0), "Inspect the Sealed Blue-Lotus Seed Ark", func() -> void:
		host.call("action_open_seed_ark")
	, "store", {"shapes": [seed_ark]})
	z.call("u", "moonglass_port", Vector3(px_m, by + 0.5, pz_m), "Peer Through the Underwater Moonglass Port", func() -> void:
		host.call("action_peer_moonglass_port")
	, "look", {"shapes": [port_glass]})
