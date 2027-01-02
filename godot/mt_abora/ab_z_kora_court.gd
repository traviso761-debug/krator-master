extends RefCounted
## ZONE III: ab_kora_court — OPEN-AIR EIGHT-SPOKED PAN-PRISMARCHY KORA COURT (y = 0.0 m)!
## Houses:
##   - Unobstructed Clockwise Lowered-Eye Lotus-Flagstone Kora Ring (zero baffle/bench collisions!)
##   - 8 Distinct Color-Banded Prismarchy Spoke-Chortens (touching/circling grants event.abora_rim_witness!)
##   - Sculpted Broken-Wheel Meridian Sundial (Cross-Zone Link #1 — Erehwon meridian + 2.4689 h Station dial!)
##   - Clear North Tunnel Wayfinding Portals (pilasters, glowing beacon braziers & inlaid stone runners!)
## Split cleanly across BOTH x = 0.0 (Shot 19 N-S Cut) AND z = +3.0 (Shot 20 E-W Cut)!

const AbPlan := preload("res://mt_abora/ab_plan.gd")
const Parts := preload("res://mt_abora/ab_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var mats_ref: RefCounted = z.get("mats")

	# ---- 1. Continuous Kora Court Floor Slabs split cleanly in 4 quadrants across x = 0.0 AND z = +3.0!
	k.call("bx", "ab.andesite", Vector3(-12.0, -0.25, -6.5), Vector3(24.0, 0.50, 19.0), true)
	k.call("bx", "ab.andesite", Vector3( 12.0, -0.25, -6.5), Vector3(24.0, 0.50, 19.0), true)
	k.call("bx", "ab.andesite", Vector3(-12.0, -0.25, 13.5), Vector3(24.0, 0.50, 21.0), true)
	k.call("bx", "ab.andesite", Vector3( 12.0, -0.25, 13.5), Vector3(24.0, 0.50, 21.0), true)

	# Solid volcanic bedrock poché (-16.0..-0.46 m, buried +4 cm inside slab bottoms -> ZERO horizontal seams!)
	k.call("bx", "ab.poche", Vector3(-12.0, -8.23, -6.5), Vector3(23.80, 15.54, 18.80), false)
	k.call("bx", "ab.poche", Vector3( 12.0, -8.23, -6.5), Vector3(23.80, 15.54, 18.80), false)
	k.call("bx", "ab.poche", Vector3(-12.0, -8.23, 13.5), Vector3(23.80, 15.54, 20.80), false)
	k.call("bx", "ab.poche", Vector3( 12.0, -8.23, 13.5), Vector3(23.80, 15.54, 20.80), false)
	k.call("bx", "ab.poche", Vector3( -0.06,-8.23,  4.0), Vector3( 0.24, 15.54, 39.80), false)
	k.call("bx", "ab.poche", Vector3(  0.00,-8.23,  2.94), Vector3(47.80, 15.54,  0.24), false)
	# Staggered zero-coplanar cross-zone poché seam-sealers (seals Shot 20 x=+-24 & Shot 19 z=-16/+24 hairlines!)
	k.call("bx", "ab.poche", Vector3(  0.00,-8.23,  2.64), Vector3(49.40, 15.42,  0.22), false)
	k.call("bx", "ab.poche", Vector3( -0.34,-8.23,  4.00), Vector3( 0.22, 15.42, 41.20), false)

	# ---- 1b. CLOSE NW WEST PERIMETER WALL GAP (x = -24.0, z = -16.0..-12.0 between Refuge & Armillary Stair Tower!)
	# Completely eliminates the Shot 06 ground-level vertical sky-slit gap!
	k.call("wall", "ab.andesite", Vector3(-24.0, 0.0, -16.0), Vector3(-24.0, 0.0, -12.0), 3.92, 0.65, [])
	k.call("bx", "ab.tuff",     Vector3(-24.0, 3.98, -14.0), Vector3(0.76, 0.14, 4.10), false)
	k.call("bx", "ab.basalt.d", Vector3(-24.0, 1.98, -16.0), Vector3(0.86, 3.96, 0.86), true)

	# ---- 2. LOWERED-EYE PRECISION-MITERED TRAPEZOIDAL ASHLAR KORA RING (ZERO sawtooth overlap, ZERO clipping!)
	var kora_c := Vector3(0.0, 0.0, 3.0)
	var m_trav := mats_ref.call("mat", "ab.trav") as Material
	var m_sand := mats_ref.call("mat", "ab.sand") as Material
	var r_in := 13.32
	var r_out := 16.26
	var slab_n := 24
	for ri in slab_n:
		var a0 := (float(ri) + 0.03) * TAU / float(slab_n)
		var a1 := (float(ri + 1) - 0.03) * TAU / float(slab_n)
		var am := (a0 + a1) * 0.5
		var y_top := 0.028 if ri % 2 == 0 else 0.033
		var st_m := SurfaceTool.new()
		st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
		var p_i0 := kora_c + Vector3(sin(a0) * r_in,  y_top, cos(a0) * r_in)
		var p_o0 := kora_c + Vector3(sin(a0) * r_out, y_top, cos(a0) * r_out)
		var p_o1 := kora_c + Vector3(sin(a1) * r_out, y_top, cos(a1) * r_out)
		var p_i1 := kora_c + Vector3(sin(a1) * r_in,  y_top, cos(a1) * r_in)
		var b_i0 := Vector3(p_i0.x, 0.002, p_i0.z)
		var b_o0 := Vector3(p_o0.x, 0.002, p_o0.z)
		var b_o1 := Vector3(p_o1.x, 0.002, p_o1.z)
		var b_i1 := Vector3(p_i1.x, 0.002, p_i1.z)
		# Top trapezoidal ashlar face + 4 bevelled vertical mortar sides
		var add_q := func(q0: Vector3, q1: Vector3, q2: Vector3, q3: Vector3, uv_s: Vector2) -> void:
			st_m.set_uv(Vector2(0, 0)); st_m.add_vertex(q0)
			st_m.set_uv(Vector2(uv_s.x, 0)); st_m.add_vertex(q1)
			st_m.set_uv(uv_s); st_m.add_vertex(q2)
			st_m.set_uv(Vector2(0, 0)); st_m.add_vertex(q0)
			st_m.set_uv(uv_s); st_m.add_vertex(q2)
			st_m.set_uv(Vector2(0, uv_s.y)); st_m.add_vertex(q3)
		add_q.call(p_i0, p_i1, p_o1, p_o0, Vector2(1.4, 1.1))
		add_q.call(b_o0, b_o1, p_o1, p_o0, Vector2(1.4, 0.1))
		add_q.call(b_i1, b_i0, p_i0, p_i1, Vector2(1.4, 0.1))
		add_q.call(b_i0, b_o0, p_o0, p_i0, Vector2(1.1, 0.1))
		add_q.call(b_o1, b_i1, p_i1, p_o1, Vector2(1.1, 0.1))
		st_m.generate_normals()
		var smi := MeshInstance3D.new()
		smi.mesh = st_m.commit()
		smi.material_override = m_trav if ri % 2 == 0 else m_sand
		smi.layers = lmask
		z.add_child(smi)
		if ri % 3 == 0:
			var lot := MeshInstance3D.new()
			var lcm := CylinderMesh.new(); lcm.top_radius = 0.62; lcm.bottom_radius = 0.66; lcm.height = 0.024; lcm.radial_segments = 8
			lot.mesh = lcm; lot.material_override = mats_ref.call("mat", "ab.tuff" if ri % 2 == 0 else "ab.azure") as Material
			lot.position = kora_c + Vector3(sin(am) * 14.8, y_top + 0.016, cos(am) * 14.8); lot.layers = lmask
			z.add_child(lot)
	# 7 Radial Brass-Edged Spoke Rays radiating cleanly from Sundial plinth (r=3.3 m) to inner Kora ring (r=12.9 m)!
	# Live spoke_mat gleams burnished gold in Dormant Midday and ignites crystalline cyan during Sunlit Station Pass!
	var m_spoke := StandardMaterial3D.new()
	m_spoke.albedo_color = Color(0.88, 0.72, 0.34); m_spoke.metallic = 0.78; m_spoke.roughness = 0.28
	m_spoke.emission_enabled = true; m_spoke.emission = Color(0.18, 0.92, 0.98); m_spoke.emission_energy_multiplier = 0.0
	for spi in range(1, 8):
		var sa := float(spi) * TAU / 8.0 + PI
		var ray := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(0.62, 0.022, 9.50)
		ray.mesh = rbm; ray.material_override = mats_ref.call("mat", "ab.tuff") as Material
		ray.position = kora_c + Vector3(sin(sa) * 8.1, 0.022, cos(sa) * 8.1)
		ray.rotation.y = sa; ray.layers = lmask
		z.add_child(ray)
		var b_in := MeshInstance3D.new()
		var bbm := BoxMesh.new(); bbm.size = Vector3(0.18, 0.020, 9.30)
		b_in.mesh = bbm; b_in.material_override = m_spoke
		b_in.position = kora_c + Vector3(sin(sa) * 8.1, 0.044, cos(sa) * 8.1)
		b_in.rotation.y = sa; b_in.layers = lmask
		z.add_child(b_in)

	# ---- 3. DRESSED MANI WIND-BAFFLE WALLS WITH WHEEL MEDALLIONS & BUTTER-LAMP NICHES (+-67.5 / +-112.5 deg!)
	var m_glt := mats_ref.call("mat", "ab.gilt") as Material
	var m_az  := mats_ref.call("mat", "ab.azure") as Material
	var m_wax := mats_ref.call("mat", "ab.wax") as Material
	var m_flm := mats_ref.call("mat", "ab.glow.candle") as Material
	for wb_deg: float in [67.5, 112.5, -67.5, -112.5]:
		var wa := deg_to_rad(wb_deg)
		var wp := kora_c + Vector3(sin(wa) * 10.4, 0.0, cos(wa) * 10.4)
		var wsz := Vector3(3.10, 1.16, 0.54)
		var w_root := Node3D.new(); w_root.position = wp; w_root.rotation.y = wa; z.add_child(w_root)
		var bm := MeshInstance3D.new()
		var box := BoxMesh.new(); box.size = wsz
		bm.mesh = box; bm.material_override = mats_ref.call("mat", "ab.basalt.d") as Material
		bm.position = Vector3(0.0, wsz.y * 0.5 - 0.02, 0.0); bm.layers = lmask
		w_root.add_child(bm)
		var cap := MeshInstance3D.new()
		var cbx := BoxMesh.new(); cbx.size = Vector3(wsz.x + 0.14, 0.12, wsz.z + 0.14)
		cap.mesh = cbx; cap.material_override = mats_ref.call("mat", "ab.tuff") as Material
		cap.position = Vector3(0.0, wsz.y + 0.04, 0.0); cap.layers = lmask
		w_root.add_child(cap)
		for fz: float in [-0.29, 0.29]:
			for mx_m: float in [-0.85, 0.0, 0.85]:
				var med := MeshInstance3D.new()
				var mcm := CylinderMesh.new(); mcm.top_radius = 0.24; mcm.bottom_radius = 0.24; mcm.height = 0.04; mcm.radial_segments = 12
				med.mesh = mcm; med.material_override = m_glt if mx_m == 0.0 else m_az
				med.position = Vector3(mx_m, 0.62, fz); med.rotation.x = PI * 0.5; med.layers = lmask
				w_root.add_child(med)
		for lx_m: float in [-1.05, 1.05]:
			var cup := MeshInstance3D.new()
			var ccm := CylinderMesh.new(); ccm.top_radius = 0.09; ccm.bottom_radius = 0.07; ccm.height = 0.08; ccm.radial_segments = 10
			cup.mesh = ccm; cup.material_override = m_glt; cup.position = Vector3(lx_m, wsz.y + 0.13, 0.0); cup.layers = lmask
			w_root.add_child(cup)
			Parts.tapered_flame(w_root, Vector3(lx_m, wsz.y + 0.17, 0.0), 0.85, m_wax, m_flm, lmask, false)
		k.k.call("sol_cyl", wp + Vector3(0.0, 0.60, 0.0), 1.18, 1.25)

	# ---- 4. NORTH CREST FACADE ARTICULATION, STEPPED PARAPET MERLONS & "WAY ON" TUNNEL PORTAL GUIDANCE!
	for px_n: float in [-16.6, -11.4, -5.6, 5.6, 11.4, 16.6]:
		k.call("bx",  "ab.basalt.d", Vector3(px_n, 2.65, -15.48), Vector3(0.76, 5.30, 0.34), true)
		k.call("bx",  "ab.tuff",     Vector3(px_n, 5.34, -15.46), Vector3(0.92, 0.18, 0.44), false)
		k.call("bx",  "ab.tuff",     Vector3(px_n, 2.55, -15.44), Vector3(0.84, 0.14, 0.38), false)
		# Sculpted stepped monastery merlons & gilded flame finials breaking up the North skyline!
		k.call("bx",  "ab.basalt.d", Vector3(px_n, 5.82, -15.48), Vector3(0.82, 0.78, 0.44), false)
		k.call("bx",  "ab.tuff",     Vector3(px_n, 6.26, -15.48), Vector3(0.94, 0.14, 0.52), false)
		k.call("cyl", "ab.gilt",     Vector3(px_n, 6.54, -15.48), 0.16, 0.42, 10, false)
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "ab.trav",  Vector3(sx * 14.0, 0.014, -13.2), Vector3(2.40, 0.024, 5.20), false)
		k.call("bx", "ab.brass", Vector3(sx * 14.0, 0.030, -13.2), Vector3(0.24, 0.016, 4.80), false)
		k.call("bx", "ab.tuff",  Vector3(sx * 14.0, 3.22, -15.42), Vector3(4.20, 0.34, 0.48), false)
		k.call("bx", "ab.azure", Vector3(sx * 14.0, 3.58, -15.46), Vector3(3.40, 0.32, 0.32), false)
		Parts.bronze_brazier(k, z, Vector3(sx * 11.6, 0.0, -14.6), 0.96, lmask)

	# ---- 5. EIGHT COLOR-BANDED PAN-PRISMARCHY SPOKE-CHORTENS (Gadget #6 — clockwise circuit -> event.abora_rim_witness!)
	var chorten_wheels: Array[Node3D] = []
	for ch: Dictionary in AbPlan.CHORTEN_SPECS:
		var w_node := Parts.spoke_chorten(k, z, ch, lmask)
		chorten_wheels.append(w_node)
		var idx := int(ch["idx"])
		var ch_id := "kora_chorten_%d" % (idx + 1)
		var cname := str(ch["name"])
		var cp: Vector3 = ch["pos"]
		z.call("u", ch_id, cp + Vector3(0.0, 1.2, 0.0),
			"Touch Spoke-Chorten %d/8 — %s (Clockwise Kora)" % [idx + 1, cname],
			func() -> void: host.call("action_touch_chorten", idx), "use", {"reach": 4.2})
	z.set_meta("chorten_wheels", chorten_wheels)

	# Elevated fluttering 8-spoke prayer-ribbon canopy anchored FLUSH onto gilded chorten finial rings (y = 3.74 m!)
	for ci in AbPlan.CHORTEN_SPECS.size():
		var p0: Vector3 = (AbPlan.CHORTEN_SPECS[ci]["pos"] as Vector3) + Vector3(0.0, 3.74, 0.0)
		var p1: Vector3 = (AbPlan.CHORTEN_SPECS[(ci + 1) % 8]["pos"] as Vector3) + Vector3(0.0, 3.74, 0.0)
		Parts.prayer_ribbon_line(z, p0, p1, lmask)

	# ---- 6. SCULPTED BROKEN-WHEEL MERIDIAN SUNDIAL (Gadget #7, Cross-Zone Link #1!) at (0.0, 0.0, +3.0)!
	k.call("cyl", "ab.basalt.d", kora_c + Vector3(0.0, 0.16, 0.0), 3.20, 0.32, 24, true)
	k.call("cyl", "ab.trav",     kora_c + Vector3(0.0, 0.38, 0.0), 2.52, 0.16, 24, true)
	k.call("cyl", "ab.basalt",   kora_c + Vector3(0.0, 0.68, 0.0), 1.48, 0.46, 16, true)
	k.call("cyl", "ab.bronze.d", kora_c + Vector3(0.0, 0.94, 0.0), 1.56, 0.08, 24, false)
	k.call("cyl", "ab.azure",    kora_c + Vector3(0.0, 0.99, 0.0), 1.18, 0.04, 24, false)
	k.k.call("sol_cyl", kora_c + Vector3(0.0, 1.00, 0.0), 1.65, 2.00)
	var m_gnom := StandardMaterial3D.new()
	m_gnom.albedo_color = Color(0.88, 0.70, 0.28); m_gnom.metallic = 0.88; m_gnom.roughness = 0.24
	m_gnom.emission_enabled = true; m_gnom.emission = Color(0.24, 0.94, 0.98); m_gnom.emission_energy_multiplier = 0.10
	var gnom := MeshInstance3D.new()
	var gbm := BoxMesh.new(); gbm.size = Vector3(0.07, 1.62, 0.22)
	gnom.mesh = gbm; gnom.material_override = mats_ref.call("mat", "ab.bronze.d") as Material
	gnom.position = kora_c + Vector3(0.0, 1.62, -0.18); gnom.rotation.x = 0.46; gnom.layers = lmask
	z.add_child(gnom)
	var g_edge := MeshInstance3D.new()
	var geb := BoxMesh.new(); geb.size = Vector3(0.09, 1.72, 0.08)
	g_edge.mesh = geb; g_edge.material_override = m_gnom
	g_edge.position = kora_c + Vector3(0.0, 1.65, -0.06); g_edge.rotation.x = 0.46; g_edge.layers = lmask
	z.add_child(g_edge)
	var arc_mi := MeshInstance3D.new()
	var atm := TorusMesh.new(); atm.inner_radius = 1.04; atm.outer_radius = 1.14; atm.rings = 28
	arc_mi.mesh = atm; arc_mi.material_override = m_gnom
	arc_mi.position = kora_c + Vector3(0.0, 1.58, 0.0); arc_mi.rotation.z = PI * 0.5; arc_mi.layers = lmask
	z.add_child(arc_mi)
	var eq_ring := MeshInstance3D.new()
	var eqm := TorusMesh.new(); eqm.inner_radius = 0.86; eqm.outer_radius = 0.93; eqm.rings = 24
	eq_ring.mesh = eqm; eq_ring.material_override = mats_ref.call("mat", "ab.brass") as Material
	eq_ring.position = kora_c + Vector3(0.0, 1.58, 0.0); eq_ring.rotation.x = 0.52; eq_ring.layers = lmask
	z.add_child(eq_ring)
	# Sculpted brass cardinal compass diamonds & 12-part radial graduation ticks (ZERO modern UI fonts in 3D!)
	for gi_s in 12:
		var ga_s := float(gi_s) * TAU / 12.0
		var is_card := (gi_s % 3 == 0)
		var g_rad := 1.56 if is_card else 1.54
		k.call("bx", "ab.gilt" if is_card else "ab.brass",
			kora_c + Vector3(sin(ga_s) * g_rad, 0.99, cos(ga_s) * g_rad),
			Vector3(0.14 if is_card else 0.06, 0.05, 0.14 if is_card else 0.06), false)

	# Vertical celestial Station intake beam descending straight into the Armillary Moonglass Core (0, 8.46, -22.0) + vertical Sundial pillar (ZERO stray parapet-slicing cone in Shot 12!)
	var kora_beams: Array[MeshInstance3D] = []
	var kb_mat := Parts.volumetric_beam_mat(Color(0.20, 0.95, 1.00), 1.05, 12.0)
	var arm_beam := MeshInstance3D.new()
	var ab_cm := CylinderMesh.new()
	ab_cm.top_radius = 1.05; ab_cm.bottom_radius = 0.24
	ab_cm.height = 12.0; ab_cm.radial_segments = 20; ab_cm.cap_top = false; ab_cm.cap_bottom = false
	arm_beam.mesh = ab_cm; arm_beam.material_override = kb_mat
	arm_beam.position = Vector3(0.0, 14.40, -22.0)
	arm_beam.layers = lmask; arm_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; arm_beam.visible = false
	z.add_child(arm_beam)
	kora_beams.append(arm_beam)
	# Vertical shimmering cyan refraction pillar rising softly above the Sundial gnomon during active Station Pass!
	var sun_col_m := MeshInstance3D.new()
	var sc_cm := CylinderMesh.new(); sc_cm.top_radius = 1.35; sc_cm.bottom_radius = 1.95; sc_cm.height = 11.0; sc_cm.radial_segments = 20; sc_cm.cap_top = false; sc_cm.cap_bottom = false
	sun_col_m.mesh = sc_cm; sun_col_m.material_override = Parts.volumetric_beam_mat(Color(0.20, 0.95, 1.00), 1.35, 11.0)
	sun_col_m.position = kora_c + Vector3(0.0, 6.2, 0.0); sun_col_m.layers = lmask; sun_col_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sun_col_m.visible = false
	z.add_child(sun_col_m)
	kora_beams.append(sun_col_m)

	z.set_meta("sundial_rig", {"gnom_mat": m_gnom, "spoke_mat": m_spoke, "arc": arc_mi, "kora_beams": kora_beams, "kb_mat": kb_mat})

	# Carved Himalayan cedar pilgrim rest benches tucked cleanly in +-22.5 / +-157.5 deg mid-wedges (ZERO straddling!)
	for b_spec: Array in [
		[Vector3(-3.55, 0.0,  11.45), 2.4, false],
		[Vector3( 3.55, 0.0,  11.45), 2.4, false],
		[Vector3(-3.55, 0.0,  -5.45), 2.4, false],
		[Vector3( 3.55, 0.0,  -5.45), 2.4, false],
	]:
		Parts.legged_bench(k, b_spec[0] as Vector3, float(b_spec[1]), bool(b_spec[2]))
	# Sculpted bronze court braziers framing the Meridian Axis!
	for brp: Vector3 in [Vector3(-4.2, 0.0, 15.8), Vector3(4.2, 0.0, 15.8), Vector3(-4.2, 0.0, -9.8), Vector3(4.2, 0.0, -9.8)]:
		Parts.bronze_brazier(k, z, brp, 0.92, lmask)

	# ---- 7. Dusk/Vigil Butter-Lamp Accent Lights (2 active lamps within 26-lamp total budget!)
	var kl1: OmniLight3D = z.call("lamp", Vector3(0.0, 2.8,  16.0), Color(1.00, 0.72, 0.36), 1.9, 18.0, false)
	var kl2: OmniLight3D = z.call("lamp", Vector3(0.0, 2.8, -11.0), Color(1.00, 0.72, 0.36), 2.1, 18.0, false)
	z.call("lights_too", kl2, ["ab_wheel_tunnel", "ab_armillary_spire"])
	z.set_meta("kora_lamps", [kl1, kl2])

	# ---- 8. Central Sundial Prompt (Gadget #7)
	z.call("u", "meridian_sundial", kora_c + Vector3(0.0, 1.3, 0.0),
		"Sight Broken-Wheel Meridian Sundial & Station Transit Countdown",
		func() -> void: host.call("action_meridian_sundial"), "use", {"reach": 4.4})
