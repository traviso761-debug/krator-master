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

	# ---- 1. Multi-Layer Buoyant Totora-Reed Flotation Perimeter Bundles & Sealed Bow Pontoon Hull (ZERO stone, ZERO gaps/voids!)
	# Solid tapered cedar-and-wet-reed bow hull foundation beneath the bow porch (y = -0.55..+1.26 -> ZERO under-porch water gap in Shot 17!)
	k.call("bx", "sr.cedar.pitch", Vector3( 0.0, 0.34, 10.85), Vector3(9.40, 1.82, 4.10), false)
	k.call("bx", "sr.reed.wet",    Vector3(-5.80, 0.40, 9.65), Vector3(2.80, 1.60, 2.20), false)
	k.call("bx", "sr.reed.wet",    Vector3( 5.80, 0.40, 9.65), Vector3(2.80, 1.60, 2.20), false)
	# Layered wet-reed lower bundles tapering gracefully forward into upturned golden totora bow prow horns!
	for sx: float in [-1.0, 1.0]:
		var xb := sx * 7.62
		k.call("tube", "sr.reed.wet",  PackedVector3Array([Vector3(xb, -0.08, -13.8), Vector3(xb, -0.08, 0.0), Vector3(sx * 7.36, 0.02, 11.2), Vector3(sx * 5.60, 0.36, 12.8)]), [0.52, 0.56, 0.46, 0.24], 10, true)
		k.call("tube", "sr.reed.wet",  PackedVector3Array([Vector3(sx * 7.82, 0.48, -13.6), Vector3(sx * 7.82, 0.48, 0.0), Vector3(sx * 7.42, 0.58, 11.2), Vector3(sx * 5.48, 0.78, 12.8)]), [0.48, 0.52, 0.42, 0.22], 10, true)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(sx * 7.68, 1.06, -13.4), Vector3(sx * 7.68, 1.06, 0.0), Vector3(sx * 7.22, 1.16, 11.2), Vector3(sx * 5.25, 1.05, 12.7)]), [0.44, 0.48, 0.38, 0.22], 10, true)
		# Layered rounded golden totora-reed shoulder fairing closing the nave-to-porch flank seamlessly (ZERO blocky box corner in Shot 17!)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(sx * 7.15, 1.56, 8.95), Vector3(sx * 5.95, 1.52, 10.60), Vector3(sx * 4.80, 1.48, 12.40)]), [0.46, 0.42, 0.32], 10, true)
		k.call("tube", "sr.reed.gold", PackedVector3Array([Vector3(sx * 6.50, 1.88, 9.00), Vector3(sx * 5.55, 1.82, 10.25), Vector3(sx * 4.65, 1.76, 11.45)]), [0.42, 0.36, 0.28], 10, true)
		k.call("tube", "sr.reed.rib",  PackedVector3Array([Vector3(sx * 5.95, 1.38, 9.15), Vector3(sx * 5.20, 1.36, 10.50), Vector3(sx * 4.55, 1.34, 11.85)]), [0.40, 0.36, 0.30], 10, true)
		# Indigo lashing collar wrapping the forward tapered transition (strictly tangent & proud -> ZERO z-fighting!)
		var t_tr := (Vector3(sx * 5.25, 1.05, 12.7) - Vector3(sx * 7.22, 1.16, 11.2)).normalized()
		var p_tr := Vector3(sx * 6.28, 1.11, 11.92)
		k.call("tube", "sr.lash.ind", PackedVector3Array([p_tr - t_tr * 0.14, p_tr, p_tr + t_tr * 0.14]), [0.38, 0.41, 0.38], 12, true)
		# Upturned Andean-Uros style golden totora bow prow horns framing the gangplank!
		var prow_pts := PackedVector3Array([
			Vector3(sx * 5.2, 0.70, 12.4),
			Vector3(sx * 4.8, 1.75, 13.6),
			Vector3(sx * 4.4, 3.35, 14.3),
			Vector3(sx * 4.1, 4.55, 14.1),
		])
		var prow_rads: Array[float] = [0.44, 0.36, 0.24, 0.12]
		k.call("tube", "sr.reed.gold", prow_pts, prow_rads, 12, true)
		for li in 3:
			var lp := prow_pts[li].lerp(prow_pts[li + 1], 0.5)
			var tang := (prow_pts[li + 1] - prow_pts[li]).normalized()
			var r_h := lerpf(prow_rads[li], prow_rads[li + 1], 0.5) + 0.044
			k.call("tube", "sr.lash.ind", PackedVector3Array([lp - tang * 0.09, lp, lp + tang * 0.09]), [r_h - 0.012, r_h, r_h - 0.012], 12, true)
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
	# Bespoke Carved-Cedar Framed Bow Balustrades seated strictly INSIDE the curved porch arch ribs (x in [1.30, 3.55] -> ZERO rib clipping!)
	for bsgn: float in [-1.0, 1.0]:
		k.call("bx",  "sr.cedar.carv", Vector3(bsgn * 2.42, dy + 0.34, 12.92), Vector3(2.26, 0.68, 0.18), true)
		k.call("bx",  "sr.band",       Vector3(bsgn * 2.42, dy + 0.42, 13.02), Vector3(1.94, 0.16, 0.03), false)
		k.call("bx",  "sr.cedar.carv", Vector3(bsgn * 2.42, dy + 0.98, 12.92), Vector3(2.38, 0.10, 0.24), false)
		k.call("rod", "sr.lash.ind",   Vector3(bsgn * 1.32, dy + 0.78, 12.92), Vector3(bsgn * 3.52, dy + 0.78, 12.92), 0.032, 0.032, 6, true)
		k.call("cyl", "sr.cedar.carv", Vector3(bsgn * 3.55, dy + 0.56, 12.92), 0.10, 1.12, 8, true)
		# Invisible outer bow safety collider sealing x in [3.5, 4.7] cleanly under the porch curve (0 leaks!)
		k.k.call("sol_box", minf(bsgn * 3.50, bsgn * 4.70), dy, 12.76, maxf(bsgn * 3.50, bsgn * 4.70), dy + 1.10, 13.08)
		# Twin bronze-collared bow deck mooring bollards mounted right on the bow apron (bollard-to-bollard hawser anchor!)
		k.call("cyl", "sr.cedar.pitch", Vector3(bsgn * 2.40, dy + 0.48, 12.88), 0.16, 1.00, 10, true)
		k.call("cyl", "sr.bronze",      Vector3(bsgn * 2.40, dy + 0.98, 12.88), 0.19, 0.08, 10, false)
		k.call("cyl", "sr.rope",        Vector3(bsgn * 2.40, dy + 0.68, 12.88), 0.19, 0.22, 10, false)
	# Inner bow mooring bollard & coiled hawser (bow_mooring_bollard prompt)
	k.call("cyl", "sr.cedar.pitch", Vector3(-2.6, dy + 0.47, 11.7), 0.20, 0.98, 12, true)
	k.call("cyl", "sr.rope",        Vector3(-2.6, dy + 0.62, 11.7), 0.24, 0.26, 12, false)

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
	# Continuous airtight double-sided woven reed-thatch parabolic vault shell (ZERO sky leaks in Shots 14 & 19!)
	k.call("parabolic_vault_bay", "sr.reed.thatch",  3.4,  9.0, dy - 0.05, 7.42, 9.28, 0.00, 20)
	k.call("parabolic_vault_bay", "sr.reed.thatch",  1.0,  3.4, dy - 0.05, 7.42, 9.28, 0.00, 20)
	k.call("parabolic_vault_bay", "sr.reed.thatch", -2.2,  1.0, dy - 0.05, 7.42, 9.28, 0.00, 20)
	k.call("parabolic_vault_bay", "sr.reed.thatch", -4.2, -2.2, dy - 0.05, 7.42, 9.28, 0.00, 20)
	k.call("parabolic_vault_bay", "sr.reed.thatch", -5.5, -4.2, dy - 0.05, 7.42, 9.28, 0.00, 20)
	# Continuous braided golden-reed & indigo-lashed structural ridge-roll capping the entire Mudhif crown!
	k.call("tube", "sr.reed.rib", PackedVector3Array([Vector3(0.0, dy + 9.26, -5.62), Vector3(0.0, dy + 9.26, 1.8), Vector3(0.0, dy + 9.26, 9.08)]), 0.30, 12, true)
	for rz_r: float in [-4.5, -2.7, -0.9, 0.9, 2.7, 4.5, 6.3, 8.1]:
		k.call("tube", "sr.lash.ind", PackedVector3Array([Vector3(0.0, dy + 9.26, rz_r - 0.12), Vector3(0.0, dy + 9.26, rz_r + 0.12)]), 0.33, 12, true)
	# Stern reed end-screen closing the vault behind the last rib (z = -5.62): solid above the choir-loft canopy
	# (y >= +8.50) and down to +6.30 beside it, so the loft still opens onto the nave and the landing keeps its headroom.
	k.call("vault_end_screen", "sr.reed.gold", "sr.reed.rib", -5.62, dy - 0.05, 7.42, 9.28, 4.85, 8.50, 6.30, 0.24, 32)
	# Carved cedar & backlit warm-parchment zenith lantern frames tucked inside the vault crown above Reflection Well & Sanctum!
	for oc_z: Array in [[1.0, 3.4, 1.18], [-4.2, -2.2, 1.06]]:
		var ocy := dy + 8.88
		var ox := float(oc_z[2])
		var zm := (float(oc_z[0]) + float(oc_z[1])) * 0.5
		var zl := float(oc_z[1]) - float(oc_z[0])
		k.call("rod", "sr.lacq.teal", Vector3(-ox, ocy, float(oc_z[0])), Vector3(ox, ocy, float(oc_z[0])), 0.09, 0.09, 8, true)
		k.call("rod", "sr.lacq.teal", Vector3(-ox, ocy, float(oc_z[1])), Vector3(ox, ocy, float(oc_z[1])), 0.09, 0.09, 8, true)
		k.call("bx",  "sr.wax.gold",    Vector3(0.0, ocy + 0.08, zm), Vector3(ox * 1.7, 0.06, zl - 0.22), false)

	# Pure Curved Parabolic Flanks: invisible hull containment colliders keeping walkers strictly inside
	# the curved parabolic headroom (ZERO square boxes protruding outside the reed cathedral shell!)
	k.k.call("sol_box", -7.52, dy, -5.5, -6.58, dy + 3.0, 9.0)
	k.k.call("sol_box",  6.52, dy, -5.5,  7.52, dy + 3.0, 9.0)
	# Smooth Curved Parabolic Mudhif Bow Tympanum & Articulated Bundled-Reed Lattice + Deeply Recessed Wave-Wheel Oculus!
	k.call("parabolic_gable", "sr.reed.gold", 9.0, dy, 7.28, 9.10, 0.28, 3.40, 2.65, 28)
	# Proud horizontal braided-reed cross-ties & vertical jamb mullions breaking up the bow tympanum into authentic mudhif lattice panels!
	k.call("rod", "sr.reed.rib", Vector3(-5.45, dy + 3.65, 9.22), Vector3( 5.45, dy + 3.65, 9.22), 0.15, 0.15, 8, true)
	k.call("rod", "sr.reed.rib", Vector3(-4.22, dy + 5.75, 9.22), Vector3(-1.58, dy + 5.75, 9.22), 0.12, 0.12, 8, true)
	k.call("rod", "sr.reed.rib", Vector3( 1.58, dy + 5.75, 9.22), Vector3( 4.22, dy + 5.75, 9.22), 0.12, 0.12, 8, true)
	k.call("rod", "sr.reed.rib", Vector3(-2.90, dy + 7.48, 9.22), Vector3( 2.90, dy + 7.48, 9.22), 0.12, 0.12, 8, true)
	for mx_t: float in [-1.62, 1.62]:
		k.call("rod", "sr.reed.rib", Vector3(mx_t, dy + 3.65, 9.22), Vector3(mx_t, dy + 7.48, 9.22), 0.11, 0.11, 8, true)
		for my_k: float in [3.65, 5.75, 7.48]:
			k.call("bx", "sr.lash.ind", Vector3(mx_t, dy + my_k, 9.24), Vector3(0.28, 0.24, 0.26), false)
	for lx_t: float in [-3.65, 0.0, 3.65]:
		k.call("bx", "sr.lash.ind", Vector3(lx_t, dy + 3.65, 9.24), Vector3(0.18, 0.34, 0.32), false)
	# Deeply recessed molded cedar-and-gilt circular oculus casing + 8 radial brass rim bosses (echoing the 8-spoke wheel!)
	var oc_ring_out := PackedVector3Array()
	var oc_ring_in  := PackedVector3Array()
	for oi in 25:
		var oa := float(oi) * TAU / 24.0
		oc_ring_out.append(Vector3(cos(oa) * 1.50, dy + 5.75 + sin(oa) * 1.50, 9.27))
		oc_ring_in.append(Vector3(cos(oa) * 1.38, dy + 5.75 + sin(oa) * 1.38, 9.31))
	k.call("tube", "sr.cedar.carv", oc_ring_out, 0.11, 8, false)
	k.call("tube", "sr.gilt",       oc_ring_in,  0.055, 8, false)
	for bi_o in 8:
		var ba := float(bi_o) * TAU / 8.0 + PI / 8.0
		k.call("cyl", "sr.gilt", Vector3(cos(ba) * 1.52, dy + 5.75 + sin(ba) * 1.52, 9.34), 0.085, 0.09, 8, false)
	# Backlit Oiled-Parchment Bow Wheel Oculus Pane behind the 8-spoke Wave-Wheel Rose (glows warmly from within during Shot 17 Night Vigil!)
	var oculus_mat := StandardMaterial3D.new()
	oculus_mat.albedo_color = Color(0.95, 0.72, 0.30)
	oculus_mat.roughness = 0.42
	oculus_mat.emission_enabled = true
	oculus_mat.emission = Color(1.00, 0.66, 0.18)
	oculus_mat.emission_energy_multiplier = 0.22
	oculus_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for oz_p: float in [9.165, 8.835]:
		var oc_mi := MeshInstance3D.new()
		var oc_cm := CylinderMesh.new(); oc_cm.top_radius = 1.38; oc_cm.bottom_radius = 1.38; oc_cm.height = 0.024; oc_cm.radial_segments = 24
		oc_mi.mesh = oc_cm; oc_mi.material_override = oculus_mat
		oc_mi.position = Vector3(0.0, dy + 5.75, oz_p); oc_mi.rotation.x = PI * 0.5
		oc_mi.layers = lmask; oc_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; oc_mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		z.add_child(oc_mi)

	# ---- 5. Braided Horseshoe Bow Compression Porch (z: [+9.0, +13.0], low 3.30 m H -> ~2.8x release!)
	for pz: float in [10.2, 11.5, 12.7]:
		k.call("parabolic_rib", "sr.reed.rib", "sr.lash.ind", pz, dy - 0.04, 4.55, 3.30, 0.24, 0.16, 16)
	k.call("parabolic_vault_bay", "sr.reed.thatch", 9.0, 12.8, dy - 0.04, 4.62, 3.38, 0.0, 16)
	# Low curved-inset porch knee-walls & braided pilgrim benches strictly INSIDE the curved porch ribs (ZERO box corners poking out!)
	k.call("bx", "sr.cedar.carv", Vector3(-4.26, dy + 0.30, 10.90), Vector3(0.20, 0.60, 3.68), true)
	k.call("bx", "sr.cedar.carv", Vector3( 4.26, dy + 0.30, 10.90), Vector3(0.20, 0.60, 3.68), true)
	k.k.call("sol_box", -4.60, dy, 9.0, -4.10, dy + 1.15, 12.8)
	k.k.call("sol_box",  4.10, dy, 9.0,  4.60, dy + 1.15, 12.8)
	k.call("bx", "sr.cedar.carv", Vector3(-3.46, dy + 0.38, 10.85), Vector3(1.42, 0.76, 3.56), true)
	k.call("bx", "sr.cedar.carv", Vector3( 3.46, dy + 0.38, 10.85), Vector3(1.42, 0.76, 3.56), true)
	k.call("bx", "sr.reed.check", Vector3(-3.46, dy + 0.785, 10.85), Vector3(1.34, 0.05, 3.46), false)
	k.call("bx", "sr.reed.check", Vector3( 3.46, dy + 0.785, 10.85), Vector3(1.34, 0.05, 3.46), false)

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
	# Airtight dark tarred-cedar inner vertical well casing sealing y = 1.05..1.50 cleanly!
	k.call("bx", "sr.cedar.pitch", Vector3( 0.00, 1.32, 3.55), Vector3(2.80, 0.48, 0.10), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 0.00, 1.32, 0.85), Vector3(2.80, 0.48, 0.10), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-1.35, 1.32, 2.20), Vector3(0.10, 0.48, 2.60), false)
	k.call("bx", "sr.cedar.pitch", Vector3( 1.35, 1.32, 2.20), Vector3(0.10, 0.48, 2.60), false)
	# Rippled translucent Lake-Water Reflection Well surface at y = +1.20 m + centered bronze pouring basin & inlaid gilt rim bars for full-well [Alt] highlight!
	var well_sh := Shader.new()
	well_sh.code = """shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform float time_s = 0.0;
uniform float glow_k = 0.32;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 c = (UV - vec2(0.5)) * 2.0;
	float r = length(c);
	float ring = 0.5 + 0.5 * sin(r * 14.0 - time_s * 2.2);
	float n1 = vn(UV * 6.0 + vec2(time_s * 0.25, -time_s * 0.18));
	float n2 = vn(UV * 14.0 + vec2(-time_s * 0.32, time_s * 0.28));
	float rip = n1 * 0.55 + n2 * 0.30 + ring * 0.15;
	vec3 deep_c = vec3(0.02, 0.18, 0.26);
	vec3 mid_c  = vec3(0.06, 0.42, 0.52);
	vec3 col = mix(mid_c, deep_c, clamp(r * 0.78, 0.0, 1.0));
	col += vec3(0.05, 0.14, 0.16) * (rip - 0.45);
	ALBEDO = col;
	EMISSION = vec3(0.04, 0.34, 0.44) * glow_k * (0.75 + 0.35 * rip);
	ROUGHNESS = 0.08 + 0.06 * n2;
	METALLIC = 0.18;
	SPECULAR = 0.88;
	NORMAL_MAP = vec3(0.5 + (n1 - 0.5) * 0.22, 0.5 + (n2 - 0.5) * 0.22, 1.0);
}
"""
	var well_mat := ShaderMaterial.new()
	well_mat.shader = well_sh
	var well_water := MeshInstance3D.new()
	var wbm := PlaneMesh.new(); wbm.size = Vector2(2.68, 2.68)
	well_water.mesh = wbm; well_water.material_override = well_mat
	well_water.position = Vector3(0.0, 1.20, 2.20); well_water.layers = lmask; well_water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	z.add_child(well_water)
	# Compact chased bronze pouring basin centered strictly INSIDE the 32 cm turquoise curb (ZERO inner-edge overhang!) + gilt curb trim rails for full-curb [Alt] highlight!
	var well_hl := MeshInstance3D.new()
	var w_bm := CylinderMesh.new(); w_bm.top_radius = 0.155; w_bm.bottom_radius = 0.11; w_bm.height = 0.12; w_bm.radial_segments = 14
	var w_bmat := StandardMaterial3D.new(); w_bmat.albedo_color = Color(0.76, 0.58, 0.24); w_bmat.metallic = 0.84; w_bmat.roughness = 0.30
	well_hl.mesh = w_bm; well_hl.material_override = w_bmat; well_hl.position = Vector3(0.0, dy + 0.55, 3.66); well_hl.layers = lmask
	z.add_child(well_hl)
	var well_rim_hl := Node3D.new(); well_rim_hl.name = "WellRimInlay"; z.add_child(well_rim_hl)
	for rspec: Array in [
		[Vector3( 0.00, dy + 0.502, 3.66), Vector3(3.12, 0.024, 0.07)],
		[Vector3( 0.00, dy + 0.502, 0.74), Vector3(3.12, 0.024, 0.07)],
		[Vector3(-1.46, dy + 0.502, 2.20), Vector3(0.07, 0.024, 2.86)],
		[Vector3( 1.46, dy + 0.502, 2.20), Vector3(0.07, 0.024, 2.86)],
	]:
		var rmi := MeshInstance3D.new(); var rbm := BoxMesh.new(); rbm.size = rspec[1] as Vector3
		rmi.mesh = rbm; rmi.material_override = w_bmat; rmi.position = rspec[0] as Vector3
		rmi.layers = lmask; rmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		well_rim_hl.add_child(rmi)
	Parts.koi_fish(k, Vector3(-0.56, 1.24, 2.62),  0.7, true)
	Parts.koi_fish(k, Vector3( 0.58, 1.24, 1.78), -1.6, false)
	Parts.koi_fish(k, Vector3( 0.08, 1.23, 2.34),  2.3, true)
	Parts.lotus_cluster(k, Vector3(0.0, 1.21, 2.20), 4, 0.88, 77)
	# Flanking Honey & Milk Sacramental Altars + carved wooden offering ladles!
	Parts.honey_milk_altar(k, Vector3(-3.25, dy, 2.20), false)
	Parts.honey_milk_altar(k, Vector3( 3.25, dy, 2.20), true)
	k.call("rod", "sr.cedar.carv", Vector3(-3.00, dy + 1.48, 2.25), Vector3(-2.68, dy + 1.16, 2.48), 0.022, 0.032, 6, true)
	k.call("rod", "sr.cedar.carv", Vector3( 3.00, dy + 1.48, 2.25), Vector3( 2.68, dy + 1.16, 2.48), 0.022, 0.032, 6, true)
	Parts.coiled_hawser(k, Vector3(-1.95, dy, 10.65), 0.34)
	# Twin warm glowing brass bow-horn sanctuary lanterns hanging cleanly from carved hooks on the Shrine's twin bow horns (glows warmly in Shot 17!)
	for hsx: float in [-1.0, 1.0]:
		k.call("rod", "sr.cedar.carv", Vector3(hsx * 4.55, dy + 2.45, 12.65), Vector3(hsx * 3.85, dy + 2.38, 12.65), 0.045, 0.036, 6, true)
		Parts.hanging_wax_lantern(k, z, Vector3(hsx * 3.85, dy + 1.98, 12.65), false, lmask, 0.28)

	# ---- 7. WOVEN INNER SANCTUM, DAMSEL OF THE RILLS NICHE & ROLE-GATED CURTAIN (z = -1.0 .. -5.5!)
	# Carved colonnade posts + gilt capitals + knee-braces + CONTINUOUS longitudinal carved-cedar nave arcade beams + hanging woven pennants!
	for px: float in [-4.55, 4.55]:
		for pz: float in [6.0, 2.2, -1.0, -5.2]:
			k.call("cyl", "sr.cedar", Vector3(px, dy + 1.82, pz), 0.145, 3.64, 10, true)
			if px < 0.0:
				k.k.call("sol_box", px - 0.22, dy, pz - 0.22, px + 0.22, dy + 3.64, pz + 0.22)
			k.call("cyl", "sr.gilt",  Vector3(px, dy + 3.58, pz), 0.19,  0.12, 10, false)
			k.call("cyl", "sr.cedar.pitch", Vector3(px, dy + 0.09, pz), 0.21, 0.22, 10, false)
			# Carved timber knee-braces tying every nave colonnade column cleanly up into the longitudinal tie-beam!
			if pz < 5.5:
				k.call("rod", "sr.cedar.carv", Vector3(px, dy + 2.86, pz), Vector3(px, dy + 3.62, pz + 0.68), 0.055, 0.050, 6, true)
			if pz > -4.8:
				k.call("rod", "sr.cedar.carv", Vector3(px, dy + 2.86, pz), Vector3(px, dy + 3.62, pz - 0.68), 0.055, 0.050, 6, true)
		# Continuous longitudinal arcade tie-beam uniting bow tympanum (z=+8.9) -> all 4 columns -> stern Choir Loft (z=-5.5)!
		k.call("bx", "sr.cedar", Vector3(px, dy + 3.74, 1.70), Vector3(0.32, 0.24, 14.40), false)
		k.call("bx", "sr.gilt",  Vector3(px, dy + 3.60, 1.70), Vector3(0.14, 0.05, 14.20), false)
		# Delicate woven saffron & indigo temple bannerets hanging cleanly from the arcade beam!
		for bz_p: float in [4.1, 0.6]:
			var bmat := "sr.curt.ochre" if (px < 0.0) == (bz_p > 2.0) else "sr.curt.ind"
			k.call("bx", bmat,      Vector3(px, dy + 3.05, bz_p), Vector3(0.06, 1.05, 0.56), false)
			k.call("bx", "sr.gilt", Vector3(px, dy + 2.52, bz_p), Vector3(0.08, 0.05, 0.60), false)
	# Solid carved cedar curtain-plinth wings flanking the 5.8 m central Inner Sanctum portal (prevents LookAudit insides!)
	k.call("bx", "sr.cedar.carv", Vector3(-3.72, dy + 0.47, -1.0), Vector3(1.66, 0.98, 0.46), true)
	k.call("bx", "sr.cedar.carv", Vector3( 3.72, dy + 0.47, -1.0), Vector3(1.66, 0.98, 0.46), true)
	k.call("bx", "sr.lacq.teal",  Vector3(-3.72, dy + 0.98, -1.0), Vector3(1.70, 0.06, 0.50), false)
	k.call("bx", "sr.lacq.teal",  Vector3( 3.72, dy + 0.98, -1.0), Vector3(1.70, 0.06, 0.50), false)
	# Continuous Deeply-Pleated Woven Inner Sanctum Brocade Drapery (overlapping waves, ZERO gapped cylinders or floating bars!)
	var curt_l := Node3D.new(); curt_l.name = "InnerSanctumCurtainL"; curt_l.position = Vector3(-3.68, dy, -1.0); z.add_child(curt_l)
	var curt_r := Node3D.new(); curt_r.name = "InnerSanctumCurtainR"; curt_r.position = Vector3( 3.68, dy, -1.0); z.add_child(curt_r)
	var m_co := StandardMaterial3D.new(); m_co.albedo_color = Color(0.76, 0.48, 0.14); m_co.roughness = 0.86; m_co.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_ci := StandardMaterial3D.new(); m_ci.albedo_color = Color(0.14, 0.28, 0.62); m_ci.roughness = 0.86; m_ci.cull_mode = BaseMaterial3D.CULL_DISABLED
	var m_cg := StandardMaterial3D.new(); m_cg.albedo_color = Color(0.88, 0.68, 0.24); m_cg.metallic = 0.84; m_cg.roughness = 0.30
	for pair_c: Array in [[curt_l, m_co, -1.0], [curt_r, m_ci, 1.0]]:
		var cn: Node3D = pair_c[0]
		var sgn := float(pair_c[2])
		# Continuous sculpted pleated cloth curtain mesh (SurfaceTool wavy draped sheet pinched softly toward outer post!)
		var st_c := SurfaceTool.new()
		st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
		var nx := 16; var ny := 10
		var grid: Array = []
		for iy in ny + 1:
			var v := float(iy) / float(ny)   # 0 = hem (y=1.02), 1 = lintel rod (y=3.54)
			var y_c := lerpf(1.02, 3.54, v)
			# Gentle hourglass cinch pulled toward outer cedar colonnade post (sgn * 0.85) at waist v ~ 0.44!
			var waist := exp(-pow((v - 0.44) / 0.26, 2.0))
			var row: Array[Vector3] = []
			for ix in nx + 1:
				var u := float(ix) / float(nx)   # 0..1 across curtain width
				var x0 := lerpf(-0.74, 0.74, u)
				var x_c := lerpf(x0, sgn * 0.42 + x0 * 0.44, waist * 0.88)
				var z_c := sin(u * PI * 7.0) * (0.11 - 0.04 * waist)
				row.append(Vector3(x_c, y_c, z_c))
			grid.append(row)
		for iy in ny:
			var r0: Array = grid[iy]; var r1: Array = grid[iy + 1]
			for ix in nx:
				st_c.add_vertex(r0[ix]); st_c.add_vertex(r1[ix]); st_c.add_vertex(r1[ix + 1])
				st_c.add_vertex(r0[ix]); st_c.add_vertex(r1[ix + 1]); st_c.add_vertex(r0[ix + 1])
		st_c.generate_normals()
		var cmi := MeshInstance3D.new()
		cmi.mesh = st_c.commit(); cmi.material_override = pair_c[1] as Material
		cmi.layers = lmask; cmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		cn.add_child(cmi)
		# Brass curtain rings riding on the overhead cedar lintel rod (y = 3.60)
		for ri in 6:
			var rx_r := lerpf(-0.68, 0.68, float(ri) / 5.0)
			var rg := MeshInstance3D.new(); var rgm := TorusMesh.new(); rgm.inner_radius = 0.075; rgm.outer_radius = 0.105; rgm.rings = 10; rgm.ring_segments = 6
			rg.mesh = rgm; rg.material_override = m_cg; rg.position = Vector3(rx_r, 3.60, 0.0); rg.rotation.y = PI * 0.5
			rg.layers = lmask; rg.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			cn.add_child(rg)
		# Sculpted gilt tie-back cord wrapping snugly around waist cinch AND anchoring directly into the outer colonnade post!
		var tie := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.28; tm.outer_radius = 0.34; tm.rings = 14; tm.ring_segments = 8
		tie.mesh = tm; tie.material_override = m_cg; tie.position = Vector3(sgn * 0.40, 2.13, 0.0); tie.scale = Vector3(1.0, 0.85, 0.44)
		tie.layers = lmask; tie.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		cn.add_child(tie)
		var cord := MeshInstance3D.new(); var cm_t := CylinderMesh.new(); cm_t.top_radius = 0.025; cm_t.bottom_radius = 0.025; cm_t.height = 0.48; cm_t.radial_segments = 6
		cord.mesh = cm_t; cord.material_override = m_cg; cord.position = Vector3(sgn * 0.68, 2.13, 0.0); cord.rotation.z = PI * 0.5
		cord.layers = lmask; cord.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		cn.add_child(cord)
	# Carved cedar lintel bar carrying the curtains at y = dy + 3.62 m!
	k.call("rod", "sr.cedar.carv", Vector3(-4.55, dy + 3.62, -1.0), Vector3(4.55, dy + 3.62, -1.0), 0.09, 0.09, 10, true)
	# Floating Damsel of the Rills Gilt & Celadon Sanctuary Niche at the axial climax (0.0, dy, -4.45)!
	var damsel := Parts.damsel_rills_niche(k, z, Vector3(0.0, dy, -4.45), lmask)
	# Twin chased bronze tripod floor incense braziers + low woven offering cushions flanking the sanctuary runner!
	for ix_b: float in [-2.15, 2.15]:
		Parts.brazier_tripod(k, Vector3(ix_b, dy, -3.55), false)
		k.call("bx", "sr.curt.ochre", Vector3(ix_b * 0.84, dy + 0.05, -2.25), Vector3(0.68, 0.10, 0.68), false)

	# ---- 8. Keeper's Floating Tea-Hearth & Guest Sleepers (West Aisle) + East Offering Gallery (STRICTLY INSIDE PARABOLIC SHELL!)
	# Carved paneled cedar tea-hearth stand (warm wood joinery, corner pilasters, terracotta tile surround, dark recessed ash tray & glowing deep-orange charcoal — ZERO pitch-black cube / white top!)
	k.call("bx", "sr.cedar",      Vector3(-5.9, dy + 0.22, 2.0), Vector3(1.22, 0.44, 1.22), true)
	for hx_p: float in [-0.58, 0.58]:
		for hz_p: float in [-0.58, 0.58]:
			k.call("bx", "sr.cedar.carv", Vector3(-5.9 + hx_p, dy + 0.24, 2.0 + hz_p), Vector3(0.12, 0.48, 0.12), false)
	k.call("bx", "sr.band",       Vector3(-5.9, dy + 0.22, 2.62), Vector3(0.86, 0.24, 0.03), false)
	k.call("bx", "sr.band",       Vector3(-5.28, dy + 0.22, 2.0), Vector3(0.03, 0.24, 0.86), false)
	k.call("bx", "sr.terra",      Vector3(-5.9, dy + 0.46, 2.0), Vector3(1.28, 0.08, 1.28), false)
	k.call("bx", "sr.lacq.blk",   Vector3(-5.9, dy + 0.51, 2.0), Vector3(0.92, 0.03, 0.92), false)
	k.call("lathe_at", "sr.bronze", Vector2(-5.9, 2.0), [Vector2(0.32, 0.0), Vector2(0.40, 0.12), Vector2(0.34, 0.14), Vector2(0.28, 0.06)], 14, dy + 0.52)
	k.call("cyl", "sr.lacq.blk",  Vector3(-5.9, dy + 0.58, 2.0), 0.27, 0.04, 10, false)
	for ci_t in 5:
		var ca_t := float(ci_t) * TAU / 5.0
		var cr_t := 0.04 if ci_t == 0 else 0.13
		k.call("cyl", "sr.ember" if ci_t % 2 == 0 else "sr.bark", Vector3(-5.9 + cos(ca_t) * cr_t, dy + 0.62, 2.0 + sin(ca_t) * cr_t), 0.075, 0.06, 7, false)
	for ti in 3:
		var a := float(ti) * TAU / 3.0 + 0.4
		k.call("rod", "sr.iron", Vector3(-5.9 + cos(a) * 0.44, dy + 0.50, 2.0 + sin(a) * 0.44), Vector3(-5.9, dy + 1.34, 2.0), 0.024, 0.020, 6, true)
	k.call("rod", "sr.iron", Vector3(-5.9, dy + 1.34, 2.0), Vector3(-5.9, dy + 1.04, 2.0), 0.016, 0.016, 6, true)
	k.call("lathe_at", "sr.copper", Vector2(-5.9, 2.0), [Vector2(0.14, 0.0), Vector2(0.24, 0.12), Vector2(0.20, 0.26), Vector2(0.10, 0.32)], 12, dy + 0.74)
	# Curved copper kettle spout & framed 4-legged side tea-tray with celadon cups & tea caddy!
	k.call("rod", "sr.copper", Vector3(-5.70, dy + 0.88, 2.0), Vector3(-5.52, dy + 1.02, 2.0), 0.026, 0.016, 6, true)
	for tlx: float in [-0.22, 0.22]:
		for tlz: float in [-0.30, 0.30]:
			k.call("bx", "sr.cedar.carv", Vector3(-5.25 + tlx, dy + 0.17, 1.30 + tlz), Vector3(0.06, 0.34, 0.06), false)
	k.call("bx", "sr.cedar", Vector3(-5.25, dy + 0.35, 1.30), Vector3(0.56, 0.06, 0.74), false)
	k.k.call("sol_box", -5.54, dy, 0.92, -4.96, dy + 0.48, 1.68)
	k.call("lathe_at", "sr.celadon", Vector2(-5.25, 1.12), [Vector2(0.04, 0.0), Vector2(0.075, 0.08), Vector2(0.085, 0.12)], 10, dy + 0.38)
	k.call("lathe_at", "sr.celadon", Vector2(-5.25, 1.34), [Vector2(0.04, 0.0), Vector2(0.075, 0.08), Vector2(0.085, 0.12)], 10, dy + 0.38)
	k.call("lathe_at", "sr.terra",   Vector2(-5.25, 1.54), [Vector2(0.07, 0.0), Vector2(0.11, 0.09), Vector2(0.08, 0.18)], 10, dy + 0.38)
	# Tea kettle highlight proxy for crisp [Alt] discovery
	var tea_hl := MeshInstance3D.new()
	var t_sm := SphereMesh.new(); t_sm.radius = 0.25; t_sm.height = 0.32
	var t_mat := StandardMaterial3D.new(); t_mat.albedo_color = Color(0.84, 0.48, 0.24); t_mat.metallic = 0.84; t_mat.roughness = 0.32
	tea_hl.mesh = t_sm; tea_hl.material_override = t_mat; tea_hl.position = Vector3(-5.9, dy + 0.90, 2.0); tea_hl.layers = lmask; z.add_child(tea_hl)
	# Framed carved cedar tea-hearth stools (4 legs + brocade cushions; top = dy + 0.50 -> seated Keeper boots touch floor cleanly!)
	for tz: float in [0.4, 3.6]:
		for slx: float in [-0.30, 0.30]:
			for slz: float in [-0.28, 0.28]:
				k.call("bx", "sr.cedar.carv", Vector3(-5.9 + slx, dy + 0.21, tz + slz), Vector3(0.09, 0.42, 0.09), false)
		k.call("bx", "sr.cedar",      Vector3(-5.9, dy + 0.42, tz), Vector3(0.76, 0.08, 0.72), false)
		k.call("bx", "sr.curt.ochre", Vector3(-5.9, dy + 0.48, tz), Vector3(0.72, 0.08, 0.68), false)
		k.k.call("sol_box", -6.28, dy, tz - 0.36, -5.52, dy + 0.52, tz + 0.36)
	# Woven-reed Guest Sleeper Pallets richly dressed with indigo blankets, folded ochre quilts, travel packs, water pitchers, brass oil-lamps & reed slippers!
	for sz_s: float in [6.4, -1.2, -3.6]:
		k.call("bx", "sr.reed.check", Vector3(-5.92, dy + 0.10, sz_s), Vector3(1.22, 0.18, 2.02), true)
		k.call("bx", "sr.curt.ind",   Vector3(-5.88, dy + 0.22, sz_s + 0.24), Vector3(1.12, 0.08, 1.34), false)
		k.call("bx", "sr.curt.ochre", Vector3(-5.88, dy + 0.28, sz_s + 0.62), Vector3(1.04, 0.09, 0.48), false)
		k.call("rod", "sr.curt.ochre", Vector3(-6.34, dy + 0.27, sz_s - 0.62), Vector3(-5.48, dy + 0.27, sz_s - 0.62), 0.11, 0.11, 10, true)
		# Carved cedar bedside nightstand tucked cleanly at pallet head + brass oil-lamp, ceramic pitcher, pilgrim pack & slippers!
		k.call("bx", "sr.cedar.carv", Vector3(-6.12, dy + 0.24, sz_s - 1.18), Vector3(0.46, 0.48, 0.36), true)
		k.call("cyl", "sr.brass",     Vector3(-6.22, dy + 0.55, sz_s - 1.18), 0.08, 0.14, 8, false)
		k.call("cyl", "sr.glow.lantern", Vector3(-6.22, dy + 0.65, sz_s - 1.18), 0.05, 0.10, 8, false)
		k.call("lathe_at", "sr.terra", Vector2(-5.98, sz_s - 1.18), [Vector2(0.06, 0.0), Vector2(0.095, 0.10), Vector2(0.06, 0.22), Vector2(0.08, 0.26)], 9, dy + 0.48)
		k.call("bx", "sr.reed.gold",  Vector3(-6.22, dy + 0.18, sz_s + 1.18), Vector3(0.44, 0.34, 0.30), false)
		k.call("bx", "sr.lash.ind",   Vector3(-6.22, dy + 0.19, sz_s + 1.18), Vector3(0.46, 0.06, 0.32), false)
		k.k.call("sol_box", -6.46, dy, sz_s + 1.00, -5.98, dy + 0.50, sz_s + 1.36)
		k.call("bx", "sr.reed.gold",  Vector3(-5.18, dy + 0.025, sz_s + 0.15), Vector3(0.24, 0.03, 0.10), false)
		k.call("bx", "sr.reed.gold",  Vector3(-5.18, dy + 0.025, sz_s + 0.30), Vector3(0.24, 0.03, 0.10), false)
	# East Offering Gallery: inset cleanly INSIDE parabolic reed curve (x_max = 6.50, y_top = +2.32 vs arch x_inner = 6.96 -> 46 cm margin!)
	k.call("bx", "sr.cedar",     Vector3(6.08, dy + 0.38, -1.74), Vector3(0.84, 0.80, 7.28), true)
	k.call("bx", "sr.lacq.teal", Vector3(6.08, dy + 0.805, -1.74), Vector3(0.88, 0.05, 7.32), false)
	Parts.reed_truss_bundle(k, Vector3(6.06, dy + 1.06, -2.0), 0.0, 3.2, 0.21)
	# Offering bowls, woven prayer rolls & celadon vessels arrayed along East Gallery tithe bench
	for oz: float in [0.4, -3.9, -4.7]:
		k.call("lathe_at", "sr.celadon", Vector2(6.04, oz), [Vector2(0.08, 0.0), Vector2(0.16, 0.12), Vector2(0.12, 0.24)], 10, dy + 0.83)
	k.call("bx", "sr.reed.check", Vector3(6.04, dy + 0.88, 1.25), Vector3(0.46, 0.12, 0.72), false)
	# Safety guardrails framing the East Hold Companionway cutout (x=4.65, z:[3.8, 9.0])!
	k.call("bx", "sr.cedar", Vector3(4.65, dy + 0.52, 6.4), Vector3(0.18, 1.04, 5.2), true)

	# ---- 9. Zone V Lighting (4 lamps: 2 grand rib-hung Wheel Chandeliers, 1 turquoise water-well caustic uplight, 1 hearth glow!)
	Parts.nave_chandelier_wheel(k, z, Vector3(0.0, dy + 4.85,  5.4), dy + 9.08, lmask)
	Parts.nave_chandelier_wheel(k, z, Vector3(0.0, dy + 4.85, -1.8), dy + 9.08, lmask)
	# West aisle lantern cleanly bracketed off the West arcade tie-beam (x = -4.95 -> ZERO arch-rib clipping!)
	k.call("rod", "sr.cedar.carv", Vector3(-4.55, dy + 3.55, 2.0), Vector3(-5.05, dy + 3.35, 2.0), 0.04, 0.035, 6, true)
	Parts.hanging_wax_lantern(k, z, Vector3(-5.02, dy + 2.95, 2.0), false, lmask, 0.30)
	var l_n1: OmniLight3D = z.call("lamp", Vector3( 0.0, dy + 4.6,  5.4), Color(1.00, 0.78, 0.40), 3.6, 20.0, false)
	var l_n2: OmniLight3D = z.call("lamp", Vector3( 0.0, dy + 4.6, -1.8), Color(1.00, 0.76, 0.38), 3.6, 20.0, false)
	var l_well: OmniLight3D = z.call("lamp", Vector3(0.0, 1.45, 2.2), Color(0.16, 0.84, 0.94), 4.0, 16.0, false)
	var l_tea: OmniLight3D = z.call("lamp", Vector3(-5.4, dy + 2.2, 2.0), Color(1.00, 0.66, 0.28), 2.6, 13.0, false)
	z.call("lights_too", l_n1, ["shrine_rudder_deck", "knoll_ghat", "rill_mouth_berths"])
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
	float wob = sin(UV.y * 18.0 + time_s * 1.4) * 0.12 + sin(UV.y * 7.0) * 0.08;
	float u_w = clamp(UV.x + wob, 0.0, 1.0);
	float across = 1.0 - abs(u_w * 2.0 - 1.0);
	float along = pow(sin(UV.y * 3.14159), 0.75);
	vec2 p1 = vec2(u_w * 6.0, UV.y * 28.0 + time_s * 0.6);
	vec2 i1 = floor(p1); vec2 f1 = fract(p1); f1 = f1 * f1 * (3.0 - 2.0 * f1);
	float n = mix(mix(h21(i1), h21(i1 + vec2(1.0, 0.0)), f1.x), mix(h21(i1 + vec2(0.0, 1.0)), h21(i1 + vec2(1.0, 1.0)), f1.x), f1.y);
	float lace = smoothstep(0.24, 0.78, n * 0.75 + across * 0.45);
	ALBEDO = mix(vec3(0.46, 0.76, 0.84), vec3(0.92, 0.97, 0.99), lace);
	ALPHA = clamp(pow(smoothstep(0.0, 0.85, across), 1.35) * along * (0.28 + 0.52 * lace), 0.0, 0.68);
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
		"nave_lights": [l_n1, l_n2],
		"oculus_mat": oculus_mat,
		"curt_l": curt_l,
		"curt_r": curt_r,
	})

	# ---- 10. Interactive Prompts ([E] & [Alt])
	z.call("u", "bow_mooring_bollard", Vector3(-2.6, dy + 1.0, 11.7), "Ride the Next Pole-Warden Berth Shift", func() -> void:
		host.call("action_ride_next_berth")
	, "use")
	z.call("u", "reflection_well", Vector3(0.0, dy + 0.9, 3.6), "Pour Honey-Milk into the Lake-Water Reflection Well", func() -> void:
		host.call("action_pour_honey_milk_well")
	, "use", {"shapes": [well_hl, well_rim_hl]})
	z.call("u", "damsel_niche", Vector3(0.0, dy + 1.6, -4.0), "Offer Reverence at the Damsel of the Rills Niche", func() -> void:
		host.call("action_revere_damsel")
	, "look", {"shapes": [damsel]})
	z.call("u", "keeper_tea_hearth", Vector3(-5.8, dy + 1.0, 2.0), "Pour Steeped Marsh-Reed Tea", func() -> void:
		host.call("action_drink_keeper_tea")
	, "use", {"shapes": [tea_hl]})
