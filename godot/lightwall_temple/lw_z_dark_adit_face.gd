extends RefCounted
## ZONE VIII: dark_adit_face — BACKSTAGE: THE UNSHORED DARK ADIT (gz-dark-adit) & STEWARD'S VIGIL (-3.60 m)!
## Deepest heart of the Opal Fault Cliff (>= 10.4 m rock overburden above ceiling -0.20 m!):
##   - Twin 12-riser rock-cut descent stairs around the Steward's Vigil Pillar (-1.80 -> -3.60 m)
##   - Rough cedar shoring timbers & total mountain dark broken ONLY by ONE Hooded White Danger Lantern!
##   - Unshuttering the Hooded White Danger Lantern [E] unveils a giant pulsing rainbow fire-opal pocket
##     with an untouched pre-Cataclysm rusted-gilt steel railway signal head protruding from living opal crystal —
##     the EXACT unmapped heading the Count-Wall Assembly is voting on tonight!

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Subterranean Dark Adit Floors (y = -3.60 m, split cleanly at x = -0.02 for N-S section cut 19!)
	# dark_adit_stair X[-10..+2], Z[-44..-40] & dark_adit_heading X[-14..+6], Z[-48..-44]
	k.call("bx", "lw.basalt.d", Vector3(-5.01, -3.85, -42.0), Vector3( 9.98, 0.50, 4.0), true)
	k.call("bx", "lw.basalt.d", Vector3( 0.99, -3.85, -42.0), Vector3( 2.02, 0.50, 4.0), true)
	k.call("bx", "lw.slate", Vector3(-7.01, -3.85, -46.0), Vector3(13.98, 0.50, 4.0), true)
	k.call("bx", "lw.slate", Vector3( 2.99, -3.85, -46.0), Vector3( 6.02, 0.50, 4.0), true)
	# Continuous solid bedrock poché under Dark Adit & deep backing cliff (Z[-54..-40], Y[-13.21..-4.11], split at x = -0.02!)
	k.call("bx", "lw.poche", Vector3(-7.01, -8.66, -47.0), Vector3(13.98, 9.10, 14.0), false)
	k.call("bx", "lw.poche", Vector3( 2.99, -8.66, -47.0), Vector3( 6.02, 9.10, 14.0), false)

	# ---- 2. Twin 12-Riser Descent Stair (-1.80 -> -3.60 m, 15.0 cm rise, 29.0 cm tread) & Steward's Vigil Pillar!
	k.call("wall", "lw.cliff.d", Vector3(-10.0, -3.6, -44.0), Vector3(-10.0, -3.6, -40.0), 5.4, 0.65, [])
	k.call("wall", "lw.cliff.d", Vector3(  2.0, -3.6, -44.0), Vector3(  2.0, -3.6, -40.0), 5.4, 0.65, [])
	k.call("bx", "lw.cliff.d",   Vector3(-5.18,  1.98, -42.0), Vector3(10.24, 0.34, 4.00), true)
	k.call("bx", "lw.cliff.d",   Vector3( 1.12,  1.98, -42.0), Vector3( 2.36, 0.34, 4.00), true)
	k.call("bx", "lw.poche",     Vector3(-0.14,  1.98, -42.0), Vector3( 0.24, 0.36, 4.02), false)
	# Central carved bedrock Vigil Pillar separating West & East descents (seals flush into z=-40.0 wall base!)
	k.call("bx", "lw.cliff", Vector3(-4.0, -0.90, -41.90), Vector3(3.16, 5.40, 4.30), true)
	k.call("stair_flight", "lw.basalt", Vector3(-7.0, -1.80, -39.96), Vector3(-7.0, -3.62, -43.96), 2.4, 12)
	k.call("stair_flight", "lw.basalt", Vector3(-1.0, -1.80, -39.96), Vector3(-1.0, -3.62, -43.96), 2.4, 12)
	# Side curbs preventing gaps beside stairs
	k.call("bx", "lw.cliff", Vector3(-9.1, -2.55, -42.0), Vector3(1.5, 2.10, 3.6), true)
	k.call("bx", "lw.cliff", Vector3( 1.1, -2.55, -42.0), Vector3(1.5, 2.10, 3.6), true)

	# ---- 3. Unshored Dark Adit Heading Enclosure (X[-14..+6], Z[-48..-44], y = -3.60, h = 3.40 m -> ceil -0.20 m!)
	# South wall z = -44.0 (twin portals at x = -7.0 & x = -1.0!) — textured lw.cliff interior for Section 19 chamber clarity!
	k.call("wall", "lw.cliff", Vector3(-14.0, -3.6, -44.0), Vector3(6.0, -3.6, -44.0), 3.4, 0.65, [
		{"u":  7.0, "w": 2.4, "y": -0.02, "h": 2.80, "orders": 1, "head": "flat"},
		{"u": 13.0, "w": 2.4, "y": -0.02, "h": 2.80, "orders": 1, "head": "flat"},
	])
	k.call("wall", "lw.cliff.d", Vector3(-14.0, -3.6, -48.0), Vector3( 6.0, -3.6, -48.0), 3.4, 0.72, [])
	k.call("wall", "lw.cliff",   Vector3(-14.0, -3.6, -48.0), Vector3(-14.0, -3.6, -44.0), 3.4, 0.70, [])
	k.call("wall", "lw.cliff",   Vector3(  6.0, -3.6, -48.0), Vector3(  6.0, -3.6, -44.0), 3.4, 0.70, [])
	k.call("bx", "lw.poche", Vector3(-0.14, -1.70, -48.05), Vector3(0.26, 4.20, 0.96), false)
	# Solid rock ceiling (-0.20 m) trimmed flush to Z[-48..-44] & sealed with poché cap (ZERO overhang or sky seam in Section 19!)
	k.call("bx", "lw.cliff.d", Vector3(-7.18, -0.05, -46.0), Vector3(14.24, 0.30, 4.00), true)
	k.call("bx", "lw.cliff.d", Vector3( 3.12, -0.05, -46.0), Vector3( 6.36, 0.30, 4.00), true)
	k.call("bx", "lw.poche",   Vector3(-0.14, -0.05, -46.0), Vector3( 0.24, 0.34, 4.02), false)
	# Continuous 2D smooth-domed Himalayan mountainside poché across X[-36.5..+31.0], Z[-54.2..-40.0] joining potch_vein_gallery seamlessly!
	Parts.sculpted_mountain_poche(z, -36.5, -0.02, -54.2, -40.0, 2.155, lmask, true,  true,  true,  false)
	Parts.sculpted_mountain_poche(z, -0.02,  31.0, -54.2, -40.0, 2.155, lmask, false, true,  true,  false)
	# Lower solid poché collar filling strictly Z[-48.36..-44.02], y = +0.11..+2.15 directly above Dark Adit heading ceiling!
	k.call("bx", "lw.poche", Vector3(-7.01, 1.13, -46.19), Vector3(13.92, 2.04, 4.34), false)
	k.call("bx", "lw.poche", Vector3( 2.99, 1.13, -46.19), Vector3( 5.92, 2.04, 4.34), false)
	# Unbroken monolithic back cliff core behind heading wall from y = -4.16 ALL THE WAY to +2.15 (overlaps lower collar by 2 cm -> 0 corner pinholes in Section 19!)
	k.call("bx", "lw.poche", Vector3(-7.01, -1.005, -51.26), Vector3(13.98, 6.31, 5.84), false)
	k.call("bx", "lw.poche", Vector3( 2.99, -1.005, -51.26), Vector3( 6.02, 6.31, 5.84), false)
	k.call("bx", "lw.poche", Vector3(-0.14, -3.86,  -48.05), Vector3( 0.26, 0.62, 0.96), false)

	# UNSHORED HEADING STORYTELLING: Intact oak portal threshold frame + snapped fallen shoring beam tucked deeper into left rubble + rough basalt crags!
	for px_e: float in [-8.35, 0.35]:
		k.call("bx", "lw.oak", Vector3(px_e, -1.95, -44.38), Vector3(0.28, 3.26, 0.28), true)
	k.call("bx", "lw.oak", Vector3(-4.0, -0.36, -44.38), Vector3(9.00, 0.26, 0.28), false)
	# Rough hewn dark basalt rock buttresses dressing the East margin (kills smooth bright grey panel on right edge of 16!)
	var mats_ref: RefCounted = z.get("mats")
	var m_oak: Material = mats_ref.call("mat", "lw.oak") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_wh: Material = mats_ref.call("mat", "lw.lamp.white") as Material
	var m_cld: Material = mats_ref.call("mat", "lw.cliff.d") as Material
	for er_i in 3:
		var b_sc := Vector3(0.68, 1.15 + float(er_i % 2) * 0.36, 0.56)
		var b_p := Vector3(1.55 + float(er_i) * 0.92, -2.55 + float(er_i % 2) * 0.24, -47.42)
		var crg := Parts.faceted_ore_boulder(z, b_p, b_sc, m_cld, lmask, 41 + er_i, Vector3(0.06, -0.24 * float(er_i + 1), -0.05))
		var csb := StaticBody3D.new(); var ccs := CollisionShape3D.new(); var cbs := BoxShape3D.new()
		cbs.size = b_sc * 1.65; ccs.shape = cbs; csb.add_child(ccs); crg.add_child(csb)
	# Snapped fallen cedar shoring timber resting deeper in far-West rockfall rubble (completely clear of Shot 16 bottom-left foreground!)
	var snap_m := MeshInstance3D.new()
	var sbm := BoxMesh.new(); sbm.size = Vector3(0.24, 1.95, 0.24)
	snap_m.mesh = sbm; snap_m.position = Vector3(-7.65, -3.28, -47.15); snap_m.rotation = Vector3(0.18, -0.35, -1.16)
	snap_m.material_override = m_oak; snap_m.layers = lmask; z.add_child(snap_m)
	var snap_sb := StaticBody3D.new(); var snap_cs := CollisionShape3D.new(); var snap_bs := BoxShape3D.new()
	snap_bs.size = Vector3(0.32, 2.00, 0.32); snap_cs.shape = snap_bs; snap_sb.add_child(snap_cs); snap_m.add_child(snap_sb)
	k.call("bx", "lw.cliff.d", Vector3(-11.4, -3.15, -46.6), Vector3(1.65, 0.90, 1.45), true)
	k.call("bx", "lw.cliff.d", Vector3(  4.5, -3.18, -45.8), Vector3(1.40, 0.84, 1.30), true)

	# ---- 4. HERO BACKSTAGE REVEAL: Embedded Fire-Opal Mineral Veins & Pre-Cataclysm Railway Semaphore Mast!
	var pocket := Parts.buried_signal_rail_pocket(k, z, Vector3(-4.0, -3.60, -47.45), lmask)
	Parts.archival_chest(k, Vector3(2.8, -3.60, -46.6), "lw.walnut", "lw.brass")
	# Abandoned surveyor field-crate & brass sample canister resting on flat floor well CLEAR of rockfall boulders & rails!
	k.call("bx",  "lw.oak",   Vector3(-2.62, -3.38, -45.45), Vector3(0.64, 0.44, 0.48), true)
	k.call("bx",  "lw.brass", Vector3(-2.62, -3.14, -45.45), Vector3(0.66, 0.04, 0.50), false)
	k.call("cyl", "lw.brass", Vector3(-2.55, -3.00, -45.42), 0.075, 0.24, 8, false)

	# CLEAN 3-LEGGED FORGED-IRON SURVEYOR TRIPOD SUPPORTING THE HOODED WHITE DANGER LANTERN
	# Legs converge strictly INWARD into top iron collar (y=1.24) — ZERO outward rabbit-ear struts!
	var trip := Node3D.new(); trip.name = "HoodedWhiteDangerTripod"
	trip.position = Vector3(-5.55, -3.60, -45.95)
	trip.rotation.y = -0.78
	z.add_child(trip)
	for li in 3:
		var la := float(li) * TAU / 3.0 + 0.52
		var leg := MeshInstance3D.new()
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.022; lcm.bottom_radius = 0.018; lcm.height = 1.28; lcm.radial_segments = 8
		leg.mesh = lcm; leg.position = Vector3(cos(la) * 0.19, 0.62, sin(la) * 0.19)
		leg.rotation = Vector3(-sin(la) * 0.25, 0.0, cos(la) * 0.25)
		leg.material_override = m_iron; leg.layers = lmask; trip.add_child(leg)
	var col_m := MeshInstance3D.new(); var ccm := CylinderMesh.new(); ccm.top_radius = 0.12; ccm.bottom_radius = 0.14; ccm.height = 0.10; ccm.radial_segments = 10
	col_m.mesh = ccm; col_m.position = Vector3(0, 1.25, 0); col_m.material_override = m_iron; col_m.layers = lmask; trip.add_child(col_m)
	var glb := MeshInstance3D.new(); var gcm := CylinderMesh.new(); gcm.top_radius = 0.095; gcm.bottom_radius = 0.095; gcm.height = 0.26; gcm.radial_segments = 10
	glb.mesh = gcm; glb.position = Vector3(0, 1.43, -0.02); glb.material_override = m_wh; glb.layers = lmask; glb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trip.add_child(glb)
	var cap := MeshInstance3D.new(); var capm := CylinderMesh.new(); capm.top_radius = 0.04; capm.bottom_radius = 0.18; capm.height = 0.14; capm.radial_segments = 10
	cap.mesh = capm; cap.position = Vector3(0, 1.62, 0); cap.material_override = m_brz; cap.layers = lmask; trip.add_child(cap)
	var cowl := MeshInstance3D.new(); var cwbm := BoxMesh.new(); cwbm.size = Vector3(0.24, 0.30, 0.05)
	cowl.mesh = cwbm; cowl.position = Vector3(0, 1.43, 0.10); cowl.material_override = m_brz; cowl.layers = lmask; trip.add_child(cowl)
	for side_c: float in [-0.12, 0.12]:
		var wing := MeshInstance3D.new(); var wbm := BoxMesh.new(); wbm.size = Vector3(0.04, 0.30, 0.16)
		wing.mesh = wbm; wing.position = Vector3(side_c, 1.43, 0.04); wing.material_override = m_brz; wing.layers = lmask; trip.add_child(wing)
	var tsb := StaticBody3D.new(); var tcs := CollisionShape3D.new(); var tbs := CylinderShape3D.new(); tbs.radius = 0.32; tbs.height = 1.70
	tcs.shape = tbs; tcs.position = Vector3(0, 0.85, 0); tsb.add_child(tcs); trip.add_child(tsb)

	# ---- 5. TENSE DARK ADIT LIGHTING: Cool-White Hooded Danger Lantern Spotlight + Warm Subterranean Rock-Rim Fill (EXACTLY 2 lamps!)
	var white_spot := SpotLight3D.new()
	white_spot.name = "HoodedWhiteDangerSpot"
	white_spot.position = Vector3(-5.36, -2.14, -46.06)
	white_spot.look_at_from_position(white_spot.position, Vector3(-3.60, -2.15, -47.25), Vector3.UP)
	white_spot.light_color = Color(0.92, 0.97, 1.00)
	white_spot.light_energy = 3.6   # Jumps to 12.5 when unshuttered!
	white_spot.spot_range = 16.0
	white_spot.spot_attenuation = 0.42
	white_spot.spot_angle = 52.0
	white_spot.spot_angle_attenuation = 0.72
	white_spot.shadow_enabled = true
	white_spot.light_cull_mask = lmask | (1 << 19)
	white_spot.shadow_caster_mask = lmask | (1 << 19)
	z.add_child(white_spot)

	# Delicate translucent cool-white volumetric slit-beam emerging directly from the hooded white danger lantern aperture onto fissure & semaphore!
	var wb_n := Node3D.new(); wb_n.name = "HoodedWhiteDangerBeam"
	var p_wb0 := Vector3(-5.42, -2.16, -46.02)
	var p_wb1 := Vector3(-3.65, -2.12, -47.38)
	wb_n.look_at_from_position((p_wb0 + p_wb1) * 0.5, p_wb1, Vector3.UP)
	var wb_mi := MeshInstance3D.new()
	var wb_cm := CylinderMesh.new()
	wb_cm.bottom_radius = 0.08; wb_cm.top_radius = 0.48; wb_cm.height = p_wb0.distance_to(p_wb1)
	wb_cm.radial_segments = 20; wb_cm.rings = 1; wb_cm.cap_top = false; wb_cm.cap_bottom = false
	wb_mi.mesh = wb_cm; wb_mi.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
	var wb_sh := Shader.new()
	wb_sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(0.90, 0.96, 1.0, 1.0);\nvoid fragment() {\n\tfloat facing = abs(dot(normalize(NORMAL), normalize(VIEW)));\n\tfloat core = pow(facing, 4.2);\n\tfloat along = smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.14, UV.y);\n\tALBEDO = tint.rgb * core * along * 0.08;\n}\n"
	var wb_mat := ShaderMaterial.new(); wb_mat.shader = wb_sh
	wb_mi.material_override = wb_mat; wb_mi.layers = lmask; wb_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wb_n.add_child(wb_mi); wb_n.visible = false; z.add_child(wb_n)

	# Warm amber-opal cavern fill lamp (#2 of 2) illuminating textured basalt rock ledges, timber shoring, steel rails & semaphore plinth (kills >3m black void!)
	var opal_l: OmniLight3D = z.call("lamp", Vector3(-3.6, -1.10, -45.35), Color(0.96, 0.78, 0.62), 5.2, 16.0, false)
	opal_l.omni_attenuation = 1.05

	z.set_meta("dark_adit_rig", {
		"white_spot": white_spot,
		"white_beam": wb_n,
		"opal_light": opal_l,
		"opal_mat": pocket["opal_mat"],
	})
	z.set_meta("hl_shapes", {"dark_adit_lantern": [trip]})

	# ---- 6. Interactive Prompts ([E] & [Alt]) — Gadget #19 + Steward's Vigil Box!
	z.call("u", "dark_adit_lantern", Vector3(-5.55, -2.35, -45.95), "Unshutter the Hooded White Danger Lantern", func() -> void:
		host.call("action_unshutter_dark_adit")
	)
	z.call("u", "dark_adit_survey_box", Vector3(2.8, -2.85, -46.6), "Open the Steward's Dark Adit Vigil Box", func() -> void:
		host.call("action_open_dark_adit_box")
	, "loot")
