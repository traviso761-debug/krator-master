extends RefCounted
## ZONE V: shrine_mudhif_nave (MOVING VESSEL!) — THE FLOATING BUNDLED-REED CATHEDRAL!
## Zero cut stone on the floating vessel:
##   - Multi-layer buoyant totora-reed flotation flanks & lashed cedar cross-pontoons
##   - Articulated Hinged Cedar Bow Gangplank landing flush (+/- 0.00 cm) onto Berths A/B/C/D!
##   - Low braided horseshoe reed compression porch (2.55 m H) releasing into the soaring
##     9.20 m Parabolic Bent-Reed Mudhif Cathedral Nave (9 swept bent-reed arch ribs + indigo
##     hemp lashings + double-sided reed-thatch vault bays with dual open skylight oculi!)
##   - Sunken Central Lake-Water Reflection Well (2.8 x 2.8 m) cutting straight through the raft
##     to glowing turquoise water & koi below, casting live aquatic light UP onto the reed vault!
##   - Woven Inner Sanctum (role-gated curtain via sinyuas.sect_inner_liturgy) with the gilt &
##     celadon Damsel of the Rills niche, flanking Honey & Milk Sacramental Altars,
##     Keeper's Floating Tea-Hearth & Guest Sleepers (West aisle) & East Offering Gallery!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var dy := SrPlan.DECK_Y       # +1.50 m main woven reed deck
	var py := SrPlan.PIER_Y       # +0.90 m docked shore pier elevation

	# ---- 1. Multi-Layer Buoyant Totora-Reed Flotation Perimeter Bundles (ZERO stone on the raft!)
	# Layered wet-reed lower bundles tapering gracefully forward into upturned golden totora bow prow horns!
	for sx: float in [-1.0, 1.0]:
		var xb := sx * 7.62
		k.call("tube", "sr.reed.wet",  PackedVector3Array([Vector3(xb, -0.08, -13.8), Vector3(xb, -0.08, 0.0), Vector3(sx * 7.36, 0.02, 11.2), Vector3(sx * 5.60, 0.36, 12.8)]), [0.52, 0.56, 0.46, 0.24], 10, true)
		k.call("tube", "sr.reed.wet",  PackedVector3Array([Vector3(sx * 7.82, 0.48, -13.6), Vector3(sx * 7.82, 0.48, 0.0), Vector3(sx * 7.42, 0.58, 11.2), Vector3(sx * 5.48, 0.78, 12.8)]), [0.48, 0.52, 0.42, 0.22], 10, true)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(sx * 7.68, 1.06, -13.4), Vector3(sx * 7.68, 1.06, 0.0), Vector3(sx * 7.22, 1.16, 11.2), Vector3(sx * 5.25, 1.05, 12.7)]), [0.44, 0.48, 0.38, 0.22], 10, true)
		# Indigo lashing collar wrapping the forward tapered transition
		k.call("tube", "sr.lash.ind", PackedVector3Array([Vector3(sx * 6.45, 1.08, 11.88), Vector3(sx * 6.28, 1.09, 12.02), Vector3(sx * 6.10, 1.10, 12.16)]), [0.34, 0.36, 0.34], 10, true)
		# Upturned Andean-Uros style golden totora bow prow horns framing the gangplank!
		var prow_pts := PackedVector3Array([
			Vector3(sx * 5.2, 0.70, 12.4),
			Vector3(sx * 4.8, 1.75, 13.6),
			Vector3(sx * 4.4, 3.35, 14.3),
			Vector3(sx * 4.1, 4.55, 14.1),
		])
		k.call("tube", "sr.reed.gold", prow_pts, [0.44, 0.36, 0.24, 0.12], 10, true)
		for li in 3:
			var lp := prow_pts[li].lerp(prow_pts[li + 1], 0.5)
			k.call("tube", "sr.lash.ind", PackedVector3Array([lp - Vector3(0, 0.08, 0.04), lp, lp + Vector3(0, 0.08, 0.04)]), [0.36 - float(li) * 0.07, 0.39 - float(li) * 0.07, 0.36 - float(li) * 0.07], 10, true)
	# Bow & flank cross-bundling reed apron beneath the bow porch
	k.call("tube", "sr.reed.wet",  PackedVector3Array([Vector3(-6.2, 0.18, 12.95), Vector3(0.0, 0.15, 13.35), Vector3(6.2, 0.18, 12.95)]), [0.36, 0.48, 0.36], 10, true)
	k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(-5.8, 0.92, 12.92), Vector3(0.0, 0.92, 13.28), Vector3(5.8, 0.92, 12.92)]), [0.32, 0.40, 0.32], 10, true)

	# ---- 2. Hinged Cedar Bow Gangplank (z_local = +13.0 down to +16.50, flush onto Berths A/B/C/D!)
	# Walkable solid ramp collider (9.5 deg gentle slope + horizontal pier toe-plate at y = +0.91 m!)
	k.call("sloped_ramp", "sr.cedar", Vector3(0.0, dy, 13.0), Vector3(0.0, py + 0.012, 16.45), 2.40, 0.18, 9)
	k.call("bx", "sr.cedar", Vector3(0.0, py - 0.06, 16.58), Vector3(2.40, 0.144, 0.36), true)
	# Articulated visual gangplank rope rails & bow winch davits (plus liftable visual twin when sailing!)
	for sx: float in [-1.18, 1.18]:
		k.call("cyl", "sr.cedar.carv", Vector3(sx, dy + 0.62, 13.05), 0.09, 1.24, 8, true)
		k.call("cyl", "sr.cedar.carv", Vector3(sx, py + 0.56, 16.25), 0.08, 1.10, 8, true)
		k.call("rod", "sr.rope", Vector3(sx, dy + 1.08, 13.05), Vector3(sx, py + 0.98, 16.25), 0.042, 0.042, 8, true)
		k.call("rod", "sr.rope", Vector3(sx, dy + 0.64, 13.05), Vector3(sx, py + 0.54, 16.25), 0.032, 0.032, 8, true)
	# Bow guardrails flanking the gangplank opening (x in [-7.4, -1.3] and [+1.3, +7.4] at z = 12.95)
	k.call("bx", "sr.cedar", Vector3(-3.0, dy + 0.52, 12.92), Vector3(3.3, 1.04, 0.22), true)
	k.call("bx", "sr.cedar", Vector3( 3.0, dy + 0.52, 12.92), Vector3(3.3, 1.04, 0.22), true)
	# Bow mooring bollard & hemp hawser coil
	k.call("cyl", "sr.cedar.pitch", Vector3(-2.6, dy + 0.48, 11.9), 0.22, 0.96, 12, true)
	k.call("cyl", "sr.rope",        Vector3(-2.6, dy + 0.62, 11.9), 0.26, 0.28, 12, false)

	# ---- 3. Solid 0.25 m Lashed Cedar & Woven-Reed Main Deck Slab (y = +1.25 .. +1.50 m!)
	# Cleanly partitioned edge-to-edge around Cutout #1 (Reflection Well x:[-1.4,1.4], z:[0.8,3.6])
	# AND Cutout #2 (Hold Companionway x:[4.6,7.4], z:[2.0,9.0]), split at x=0 & z=2.2 for section cuts!
	var sy := 1.375
	var st := 0.25
	# Bow Porch Deck (z: [9.0, 13.0], x: [-4.6, +4.6])
	k.call("bx", "sr.reed.mat", Vector3(-2.30, sy, 11.00), Vector3(4.60, st, 4.00), true)
	k.call("bx", "sr.reed.mat", Vector3( 2.30, sy, 11.00), Vector3(4.60, st, 4.00), true)
	# Nave South of Reflection Well (z: [3.6, 9.0], x: [-4.6, +4.6])
	k.call("bx", "sr.reed.mat", Vector3(-2.30, sy,  6.30), Vector3(4.60, st, 5.40), true)
	k.call("bx", "sr.reed.mat", Vector3( 2.30, sy,  6.30), Vector3(4.60, st, 5.40), true)
	# Nave Flanking Reflection Well (z: [0.8, 3.6], West [-4.6,-1.4] & East [+1.4,+4.6], split at z=2.2!)
	k.call("bx", "sr.reed.mat", Vector3(-3.00, sy,  1.50), Vector3(3.20, st, 1.40), true)
	k.call("bx", "sr.reed.mat", Vector3(-3.00, sy,  2.90), Vector3(3.20, st, 1.40), true)
	k.call("bx", "sr.reed.mat", Vector3( 3.00, sy,  1.50), Vector3(3.20, st, 1.40), true)
	k.call("bx", "sr.reed.mat", Vector3( 3.00, sy,  2.90), Vector3(3.20, st, 1.40), true)
	# Nave North of Well + Woven Inner Sanctum (z: [-5.5, 0.8], x: [-4.6, +4.6])
	k.call("bx", "sr.reed.mat", Vector3(-2.30, sy, -2.35), Vector3(4.60, st, 6.30), true)
	k.call("bx", "sr.reed.mat", Vector3( 2.30, sy, -2.35), Vector3(4.60, st, 6.30), true)
	# West Keeper's Tea-Hearth & Guest Sleepers Aisle (x: [-7.4, -4.6], z: [-5.5, +9.0], split at z=2.2!)
	k.call("bx", "sr.cedar",    Vector3(-6.00, sy, -1.65), Vector3(2.80, st, 7.70), true)
	k.call("bx", "sr.cedar",    Vector3(-6.00, sy,  5.60), Vector3(2.80, st, 6.80), true)
	# East Offering Gallery Aisle (x: [+4.6, +7.4], z: [-5.5, +2.0] — stops cleanly at Hold Companionway!)
	k.call("bx", "sr.cedar",    Vector3( 6.00, sy, -1.75), Vector3(2.80, st, 7.50), true)
	# Section-cut poché strips embedded inside main deck slab along x=0 & z=2.2!
	k.call("bx", "sr.poche",    Vector3(-0.08, sy,  8.30), Vector3(0.12, 0.18, 9.20), false)
	k.call("bx", "sr.poche",    Vector3(-0.08, sy, -2.35), Vector3(0.12, 0.18, 6.10), false)
	k.call("bx", "sr.poche",    Vector3(-4.40, sy,  2.14), Vector3(5.80, 0.18, 0.10), false)
	k.call("bx", "sr.poche",    Vector3( 3.00, sy,  2.14), Vector3(3.00, 0.18, 0.10), false)

	# Woven Ochre-and-Indigo Prayer-Mat Axial Runner (raised 1.8 cm -> ZERO coplanar!)
	k.call("bx", "sr.reed.check", Vector3(0.0, dy + 0.018,  6.2), Vector3(2.10, 0.018, 4.4), false)
	k.call("bx", "sr.reed.indmat",Vector3(0.0, dy + 0.018, -2.2), Vector3(2.40, 0.018, 3.8), false)

	# ---- 4. NINE GIANT PARABOLIC BENT-REED MUDHIF CATHEDRAL ARCH RIBS & VAULT SHELL!
	# Arches span full vessel beam (half_span = 7.35 m, apex_h = 9.20 m -> peak y = +10.70 m!)
	var rib_zs := [9.0, 7.2, 5.4, 3.6, 1.8, 0.0, -1.8, -3.6, -5.4]
	for ri in rib_zs.size():
		k.call("parabolic_rib", "sr.reed.rib", "sr.lash.ind" if ri % 2 == 0 else "sr.rope",
			float(rib_zs[ri]), dy - 0.05, 7.35, 9.20, 0.42, 0.24, 24)
	# Longitudinal braided-reed purlins tying all 9 parabolic arches into a true structural grid!
	for u_p: float in [-0.88, -0.64, -0.38, 0.38, 0.64, 0.88]:
		var px := u_p * 7.35
		var py_p := dy - 0.05 + 9.20 * (1.0 - u_p * u_p)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(px, py_p, -5.5), Vector3(px, py_p, 1.8), Vector3(px, py_p, 9.0)]), 0.14, 8, true)
	# Double-sided woven reed-thatch parabolic vault bays WITH TWO OPEN SKYLIGHT OCULI:
	#   Oculus #1 (z: +1.0..+3.4) directly above the Central Lake-Water Reflection Well!
	#   Oculus #2 (z: -4.2..-2.2) directly above the Woven Inner Sanctum & Damsel Niche!
	k.call("parabolic_vault_bay", "sr.reed.thatch",  3.4,  9.0, dy - 0.05, 7.42, 9.28, 0.00, 20)
	k.call("parabolic_vault_bay", "sr.reed.thatch",  1.0,  3.4, dy - 0.05, 7.42, 9.28, 0.18, 20)  # Reflection-Well Skylight Oculus!
	k.call("parabolic_vault_bay", "sr.reed.thatch", -2.2,  1.0, dy - 0.05, 7.42, 9.28, 0.00, 20)
	k.call("parabolic_vault_bay", "sr.reed.thatch", -4.2, -2.2, dy - 0.05, 7.42, 9.28, 0.16, 20)  # Water-Mirror Inner Oculus!
	k.call("parabolic_vault_bay", "sr.reed.thatch", -5.5, -4.2, dy - 0.05, 7.42, 9.28, 0.00, 20)
	# Stern reed end-screen closing the vault behind the last rib (z = -5.62): solid above the choir-loft canopy
	# (y >= +8.50) and down to +6.30 beside it, so the loft still opens onto the nave and the landing keeps its headroom.
	k.call("vault_end_screen", "sr.reed.gold", "sr.reed.rib", -5.62, dy - 0.05, 7.42, 9.28, 4.85, 8.50, 6.30, 0.24, 32)
	# Braided golden reed curb framing both skylight oculi!
	for oc_z: Array in [[1.0, 3.4, 1.32], [-4.2, -2.2, 1.18]]:
		var ocy := dy + 9.00
		var ox := float(oc_z[2])
		k.call("rod", "sr.lacq.teal", Vector3(-ox, ocy, float(oc_z[0])), Vector3(ox, ocy, float(oc_z[0])), 0.10, 0.10, 8, true)
		k.call("rod", "sr.lacq.teal", Vector3(-ox, ocy, float(oc_z[1])), Vector3(ox, ocy, float(oc_z[1])), 0.10, 0.10, 8, true)

	# Pure Curved Parabolic Flanks: invisible hull containment colliders keeping walkers strictly inside
	# the curved parabolic headroom (ZERO square boxes protruding outside the reed cathedral shell!)
	k.k.call("sol_box", -7.52, dy, -5.5, -6.58, dy + 3.0, 9.0)
	k.k.call("sol_box",  6.52, dy, -5.5,  7.52, dy + 3.0, 9.0)
	# Smooth Curved Parabolic Mudhif Bow Tympanum & Wave-Wheel Sunburst Rose at z = +9.0 (ZERO stepped blocks!)
	k.call("parabolic_gable", "sr.reed.gold", 9.0, dy, 7.28, 9.10, 0.28, 3.40, 2.65, 28)

	# ---- 5. Braided Horseshoe Bow Compression Porch (z: [+9.0, +13.0], low 3.30 m H -> ~2.8x release!)
	for pz: float in [10.2, 11.5, 12.7]:
		k.call("parabolic_rib", "sr.reed.rib", "sr.lash.ind", pz, dy - 0.04, 4.55, 3.30, 0.24, 0.16, 16)
	k.call("parabolic_vault_bay", "sr.reed.thatch", 9.0, 12.8, dy - 0.04, 4.62, 3.38, 0.0, 16)
	# Porch side guardrails + solid braided-reed pilgrim/mooring benches under the low curved eaves (prevents head-clipping!)
	k.call("bx", "sr.cedar",      Vector3(-4.52, dy + 0.52, 11.0), Vector3(0.22, 1.04, 4.0), true)
	k.call("bx", "sr.cedar",      Vector3( 4.52, dy + 0.52, 11.0), Vector3(0.22, 1.04, 4.0), true)
	k.call("bx", "sr.cedar.carv", Vector3(-3.66, dy + 0.47, 11.0), Vector3(1.72, 0.98, 3.84), true)
	k.call("bx", "sr.cedar.carv", Vector3( 3.66, dy + 0.47, 11.0), Vector3(1.72, 0.98, 3.84), true)
	k.call("bx", "sr.reed.check", Vector3(-3.66, dy + 0.975, 11.0), Vector3(1.64, 0.05, 3.74), false)
	k.call("bx", "sr.reed.check", Vector3( 3.66, dy + 0.975, 11.0), Vector3(1.64, 0.05, 3.74), false)

	# ---- 6. SUNKEN CENTRAL LAKE-WATER REFLECTION WELL (2.8 x 2.8 m @ (0.0, dy, +2.2)!)
	# Carved cedar & woven-reed curb (+0.44 m tall, solid = true) + airtight wet-cedar inner shaft lining (ZERO black corner gap!)
	k.call("bx", "sr.cedar.carv", Vector3( 0.00, dy + 0.22, 3.66), Vector3(3.16, 0.44, 0.28), true)
	k.call("bx", "sr.cedar.carv", Vector3( 0.00, dy + 0.22, 0.74), Vector3(3.16, 0.44, 0.28), true)
	k.call("bx", "sr.cedar.carv", Vector3(-1.46, dy + 0.22, 2.20), Vector3(0.28, 0.44, 2.64), true)
	k.call("bx", "sr.cedar.carv", Vector3( 1.46, dy + 0.22, 2.20), Vector3(0.28, 0.44, 2.64), true)
	k.call("bx", "sr.lacq.teal",  Vector3( 0.00, dy + 0.46, 3.66), Vector3(3.24, 0.06, 0.32), false)
	k.call("bx", "sr.lacq.teal",  Vector3( 0.00, dy + 0.46, 0.74), Vector3(3.24, 0.06, 0.32), false)
	k.call("bx", "sr.lacq.teal",  Vector3(-1.46, dy + 0.46, 2.20), Vector3(0.32, 0.06, 2.60), false)
	k.call("bx", "sr.lacq.teal",  Vector3( 1.46, dy + 0.46, 2.20), Vector3(0.32, 0.06, 2.60), false)
	# Airtight dark tarred-cedar inner vertical well casing sealing y = 0.84..1.50 completely!
	k.call("bx", "sr.cedar.pitch", Vector3( 0.00, 1.18, 3.55), Vector3(2.80, 0.68, 0.10), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 0.00, 1.18, 0.85), Vector3(2.80, 0.68, 0.10), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-1.35, 1.18, 2.20), Vector3(0.10, 0.68, 2.60), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 1.35, 1.18, 2.20), Vector3(0.10, 0.68, 2.60), false)
	# Glowing crystalline turquoise water surface visible inside the Reflection Well (y = +0.88 m, with koi!)
	var well_mat := StandardMaterial3D.new()
	well_mat.albedo_color = Color(0.08, 0.68, 0.80, 0.92)
	well_mat.emission_enabled = true
	well_mat.emission = Color(0.10, 0.74, 0.86)
	well_mat.emission_energy_multiplier = 1.35
	well_mat.roughness = 0.08
	well_mat.metallic = 0.22
	var well_water := MeshInstance3D.new()
	var wbm := BoxMesh.new(); wbm.size = Vector3(2.68, 0.08, 2.68)
	well_water.mesh = wbm; well_water.material_override = well_mat
	well_water.position = Vector3(0.0, 0.88, 2.20); well_water.layers = lmask; well_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(well_water)
	Parts.koi_fish(k, Vector3(-0.52, 0.95, 2.55),  0.7, true)
	Parts.koi_fish(k, Vector3( 0.52, 0.95, 1.85), -1.6, false)
	Parts.koi_fish(k, Vector3( 0.06, 0.94, 2.25),  2.3, true)
	# Flanking Honey & Milk Sacramental Altars!
	Parts.honey_milk_altar(k, Vector3(-3.25, dy, 2.20), false)
	Parts.honey_milk_altar(k, Vector3( 3.25, dy, 2.20), true)

	# ---- 7. WOVEN INNER SANCTUM, DAMSEL OF THE RILLS NICHE & ROLE-GATED CURTAIN (z = -1.0 .. -5.5!)
	# Carved colonnade posts + gilt capitals + CONTINUOUS longitudinal carved-cedar nave arcade beams (ZERO dead-end columns!)
	for px: float in [-4.55, 4.55]:
		for pz: float in [6.0, 2.2, -1.0, -5.2]:
			k.call("cyl", "sr.cedar", Vector3(px, dy + 1.82, pz), 0.145, 3.64, 10, true)
			k.call("cyl", "sr.gilt",  Vector3(px, dy + 3.58, pz), 0.19,  0.12, 10, false)
		# Continuous longitudinal arcade tie-beam uniting bow tympanum (z=+8.9) -> all 4 columns -> stern Choir Loft (z=-5.5)!
		k.call("bx", "sr.cedar.carv", Vector3(px, dy + 3.74, 1.70), Vector3(0.32, 0.24, 14.40), false)
		k.call("bx", "sr.gilt",       Vector3(px, dy + 3.60, 1.70), Vector3(0.14, 0.05, 14.20), false)
	# Solid carved cedar curtain-plinth wings flanking the 5.8 m central Inner Sanctum portal (prevents LookAudit insides!)
	k.call("bx", "sr.cedar.carv", Vector3(-3.72, dy + 0.47, -1.0), Vector3(1.66, 0.98, 0.46), true)
	k.call("bx", "sr.cedar.carv", Vector3( 3.72, dy + 0.47, -1.0), Vector3(1.66, 0.98, 0.46), true)
	k.call("bx", "sr.lacq.teal",  Vector3(-3.72, dy + 0.98, -1.0), Vector3(1.70, 0.06, 0.50), false)
	k.call("bx", "sr.lacq.teal",  Vector3( 3.72, dy + 0.98, -1.0), Vector3(1.70, 0.06, 0.50), false)
	# Articulated Pleated Woven Inner Sanctum Brocade Curtains (`inner_reed_sanctum_curtain` — draws back when sinyuas.sect_inner_liturgy active!)
	var curt_l := Node3D.new(); curt_l.name = "InnerSanctumCurtainL"; curt_l.position = Vector3(-3.68, dy, -1.0); z.add_child(curt_l)
	var curt_r := Node3D.new(); curt_r.name = "InnerSanctumCurtainR"; curt_r.position = Vector3( 3.68, dy, -1.0); z.add_child(curt_r)
	var m_co := StandardMaterial3D.new(); m_co.albedo_color = Color(0.80, 0.52, 0.16); m_co.roughness = 0.82
	var m_ci := StandardMaterial3D.new(); m_ci.albedo_color = Color(0.14, 0.26, 0.60); m_ci.roughness = 0.82
	var m_cg := StandardMaterial3D.new(); m_cg.albedo_color = Color(0.92, 0.74, 0.26); m_cg.metallic = 0.84; m_cg.roughness = 0.28
	for pair_c: Array in [[curt_l, m_co], [curt_r, m_ci]]:
		var cn: Node3D = pair_c[0]
		# 5 Sculpted vertical pleated fabric folds + gilded trim bands!
		for fi in 5:
			var fx := -0.54 + float(fi) * 0.27
			var fold := MeshInstance3D.new()
			var fm := CylinderMesh.new(); fm.top_radius = 0.145; fm.bottom_radius = 0.165; fm.height = 2.54; fm.radial_segments = 10
			fold.mesh = fm; fold.material_override = pair_c[1] as Material
			fold.position = Vector3(fx, 2.28, 0.025 if fi % 2 == 0 else -0.025)
			fold.layers = lmask; fold.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			cn.add_child(fold)
		for hy: float in [1.06, 2.28, 3.50]:
			var trim := MeshInstance3D.new(); var tbm := BoxMesh.new(); tbm.size = Vector3(1.38, 0.09, 0.30)
			trim.mesh = tbm; trim.material_override = m_cg
			trim.position = Vector3(0.0, hy, 0.0); trim.layers = lmask; trim.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			cn.add_child(trim)
	# Carved cedar lintel bar carrying the curtains at y = dy + 3.62 m!
	k.call("rod", "sr.cedar.carv", Vector3(-4.55, dy + 3.62, -1.0), Vector3(4.55, dy + 3.62, -1.0), 0.09, 0.09, 10, true)
	# Floating Damsel of the Rills Gilt & Celadon Sanctuary Niche at the axial climax (0.0, dy, -4.45)!
	var damsel := Parts.damsel_rills_niche(k, z, Vector3(0.0, dy, -4.45), lmask)

	# ---- 8. Keeper's Floating Tea-Hearth & Guest Sleepers (West Aisle) + East Offering Gallery (STRICTLY INSIDE PARABOLIC SHELL!)
	# Clay-and-sand insulated floating tea-hearth box + wrought-iron tripod + hanging copper tea kettle + 2 seats (v_tea_1/2)
	k.call("bx", "sr.terra", Vector3(-5.9, dy + 0.24, 2.0), Vector3(1.12, 0.48, 1.12), true)
	k.call("cyl", "sr.ember", Vector3(-5.9, dy + 0.50, 2.0), 0.34, 0.06, 10, false)
	for ti in 3:
		var a := float(ti) * TAU / 3.0 + 0.4
		k.call("rod", "sr.iron", Vector3(-5.9 + cos(a) * 0.40, dy + 0.48, 2.0 + sin(a) * 0.40), Vector3(-5.9, dy + 1.24, 2.0), 0.024, 0.020, 6, true)
	k.call("rod", "sr.iron", Vector3(-5.9, dy + 1.24, 2.0), Vector3(-5.9, dy + 0.92, 2.0), 0.016, 0.016, 6, true)
	k.call("lathe_at", "sr.copper", Vector2(-5.9, 2.0), [Vector2(0.14, 0.0), Vector2(0.24, 0.12), Vector2(0.20, 0.26), Vector2(0.10, 0.32)], 12, dy + 0.62)
	# Tea kettle highlight proxy for crisp [Alt] discovery
	var tea_hl := MeshInstance3D.new()
	var t_sm := SphereMesh.new(); t_sm.radius = 0.25; t_sm.height = 0.32
	var t_mat := StandardMaterial3D.new(); t_mat.albedo_color = Color(0.84, 0.48, 0.24); t_mat.metallic = 0.84; t_mat.roughness = 0.32
	tea_hl.mesh = t_sm; tea_hl.material_override = t_mat; tea_hl.position = Vector3(-5.9, dy + 0.78, 2.0); tea_hl.layers = lmask; z.add_child(tea_hl)
	for tz: float in [0.4, 3.6]:
		k.call("bx", "sr.curt.ochre", Vector3(-5.9, dy + 0.12, tz), Vector3(0.84, 0.22, 0.84), true)
	# Woven-reed Guest Sleeper Pallets dressed with folded indigo blankets & rolled ochre bolsters strictly inside West curved eaves!
	for sz_s: float in [6.4, -1.2, -3.6]:
		k.call("bx", "sr.reed.check", Vector3(-5.92, dy + 0.10, sz_s), Vector3(1.22, 0.18, 2.02), true)
		k.call("bx", "sr.curt.ind",   Vector3(-5.88, dy + 0.22, sz_s + 0.24), Vector3(1.12, 0.08, 1.34), false)
		k.call("rod", "sr.curt.ochre", Vector3(-6.34, dy + 0.27, sz_s - 0.62), Vector3(-5.48, dy + 0.27, sz_s - 0.62), 0.11, 0.11, 10, true)
	# East Offering Gallery: inset cleanly INSIDE parabolic reed curve (x_max = 6.50, y_top = +2.32 vs arch x_inner = 6.96 -> 46 cm margin!)
	k.call("bx", "sr.cedar",     Vector3(6.08, dy + 0.39, -1.74), Vector3(0.84, 0.78, 7.28), true)
	k.call("bx", "sr.lacq.teal", Vector3(6.08, dy + 0.805, -1.74), Vector3(0.88, 0.05, 7.32), false)
	Parts.reed_truss_bundle(k, Vector3(6.06, dy + 1.06, -2.0), 0.0, 3.2, 0.21)
	# Offering bowls & celadon vessels arrayed along East Gallery tithe bench
	for oz: float in [0.4, -3.9, -4.7]:
		k.call("lathe_at", "sr.celadon", Vector2(6.04, oz), [Vector2(0.08, 0.0), Vector2(0.16, 0.12), Vector2(0.12, 0.24)], 10, dy + 0.83)
	# Safety guardrails framing the East Hold Companionway cutout (x=4.65, z:[3.8, 9.0])!
	k.call("bx", "sr.cedar", Vector3(4.65, dy + 0.52, 6.4), Vector3(0.18, 1.04, 5.2), true)

	# ---- 9. Zone V Lighting (4 lamps: 2 warm nave beeswax pendants, 1 turquoise water-well caustic uplight, 1 hearth glow!)
	Parts.hanging_wax_lantern(k, z, Vector3( 0.0, dy + 4.4,  5.8), false, lmask)
	Parts.hanging_wax_lantern(k, z, Vector3( 0.0, dy + 4.4, -2.6), false, lmask)
	# West aisle lantern cleanly bracketed off the West arcade tie-beam (x = -4.95 -> ZERO arch-rib clipping!)
	k.call("rod", "sr.cedar.carv", Vector3(-4.55, dy + 3.55, 2.0), Vector3(-5.05, dy + 3.35, 2.0), 0.04, 0.035, 6, true)
	Parts.hanging_wax_lantern(k, z, Vector3(-5.02, dy + 2.95, 2.0), false, lmask)
	var l_n1: OmniLight3D = z.call("lamp", Vector3( 0.0, dy + 4.0,  5.8), Color(1.00, 0.78, 0.40), 3.2, 18.0, false)
	var l_n2: OmniLight3D = z.call("lamp", Vector3( 0.0, dy + 4.0, -2.6), Color(1.00, 0.76, 0.38), 3.2, 18.0, false)
	var l_well: OmniLight3D = z.call("lamp", Vector3(0.0, 1.05, 2.2), Color(0.16, 0.84, 0.94), 3.8, 16.0, false)
	var l_tea: OmniLight3D = z.call("lamp", Vector3(-5.4, dy + 2.2, 2.0), Color(1.00, 0.66, 0.28), 2.4, 12.0, false)
	z.call("lights_too", l_n1, ["shrine_rudder_deck"])
	z.call("lights_too", l_n2, ["shrine_rudder_deck"])
	z.call("lights_too", l_well, ["shrine_pontoon_hold"])

	# Transit wake (shown only while the shrine sails): a bow wave either side of the porch, two diverging foam trails
	# from the stern quarters and churned water behind each wave-wheel; flat strips that never overlap one another.
	var wake := Node3D.new(); wake.name = "TransitWake"; wake.visible = false; z.add_child(wake)
	var foam_sh := Shader.new()
	foam_sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled;
uniform float time_s = 0.0;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
void fragment() {
	float across = 1.0 - abs(UV.x * 2.0 - 1.0);
	float along = sin(UV.y * 3.14159);
	vec2 c = floor(vec2(UV.x * 7.0, UV.y * 46.0 + time_s * 0.6));
	float n = mix(h21(c), h21(c + vec2(1.0, 0.0)), fract(UV.x * 7.0));
	ALBEDO = vec3(0.90, 0.96, 0.98);
	ALPHA = clamp(smoothstep(0.0, 0.7, across) * along * (0.55 + 0.45 * n), 0.0, 0.92);
}
"""
	var m_foam := ShaderMaterial.new(); m_foam.shader = foam_sh
	for sxw: float in [-1.0, 1.0]:
		# [start, end, width] in the vessel's own axes; y = +0.12 just over the lagoon ripples
		for seg: Array in [
			[Vector3(sxw * 4.9, 0.12, 13.4), Vector3(sxw * 9.4, 0.12, 9.4), 0.55],
			[Vector3(sxw * 7.6, 0.12, -14.6), Vector3(sxw * 12.8, 0.12, -30.0), 1.10],
			[Vector3(sxw * 13.4, 0.12, -31.6), Vector3(sxw * 17.0, 0.12, -44.0), 1.60],
			[Vector3(sxw * 9.8, 0.12, -12.4), Vector3(sxw * 10.8, 0.12, -20.0), 0.70],
			[Vector3(sxw * 2.2, 0.12, -16.4), Vector3(sxw * 3.4, 0.12, -26.0), 0.80],
		]:
			var p0: Vector3 = seg[0]
			var p1: Vector3 = seg[1]
			var strip := MeshInstance3D.new()
			var sm := PlaneMesh.new(); sm.size = Vector2(float(seg[2]) * 1.6, p0.distance_to(p1))
			strip.mesh = sm; strip.material_override = m_foam
			strip.position = (p0 + p1) * 0.5
			strip.rotation.y = atan2(p1.x - p0.x, p1.z - p0.z)
			strip.layers = lmask; strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			wake.add_child(strip)
	z.set_meta("transit_wake", wake)

	z.set_meta("nave_rig", {
		"well_mat": well_mat,
		"well_light": l_well,
		"curt_l": curt_l,
		"curt_r": curt_r,
	})

	# ---- 10. Interactive Prompts ([E] & [Alt])
	z.call("u", "bow_mooring_bollard", Vector3(-2.6, dy + 1.0, 11.7), "Ride the Next Pole-Warden Berth Shift", func() -> void:
		host.call("action_ride_next_berth")
	, "use")
	z.call("u", "reflection_well", Vector3(0.0, dy + 0.9, 3.6), "Pour Honey-Milk into the Lake-Water Reflection Well", func() -> void:
		host.call("action_pour_honey_milk_well")
	, "use", {"shapes": [well_water]})
	z.call("u", "damsel_niche", Vector3(0.0, dy + 1.6, -4.0), "Offer Reverence at the Damsel of the Rills Niche", func() -> void:
		host.call("action_revere_damsel")
	, "look", {"shapes": [damsel]})
	z.call("u", "keeper_tea_hearth", Vector3(-5.8, dy + 1.0, 2.0), "Pour Steeped Marsh-Reed Tea", func() -> void:
		host.call("action_drink_keeper_tea")
	, "use", {"shapes": [tea_hl]})
