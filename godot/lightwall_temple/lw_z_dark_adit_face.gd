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

	# ---- 1. Subterranean Dark Adit Floors (y = -3.60 m, split cleanly at x = 0.0 for N-S section cut!)
	# dark_adit_stair X[-10..+2], Z[-44..-40] & dark_adit_heading X[-14..+6], Z[-48..-44]
	k.call("bx", "lw.basalt.d", Vector3(-5.0, -3.85, -42.0), Vector3(10.0, 0.50, 4.0), true)
	k.call("bx", "lw.basalt.d", Vector3( 1.0, -3.85, -42.0), Vector3( 2.0, 0.50, 4.0), true)
	k.call("bx", "lw.basalt.d", Vector3(-7.0, -3.85, -46.0), Vector3(14.0, 0.50, 4.0), true)
	k.call("bx", "lw.basalt.d", Vector3( 3.0, -3.85, -46.0), Vector3( 6.0, 0.50, 4.0), true)
	# Solid bedrock poché under Dark Adit (-13.21 .. -4.11 m, flush split at x = 0.0!)
	k.call("bx", "lw.poche", Vector3(-7.00, -8.66, -44.0), Vector3(14.00, 9.10, 8.0), false)
	k.call("bx", "lw.poche", Vector3( 3.00, -8.66, -44.0), Vector3( 6.00, 9.10, 8.0), false)

	# ---- 2. Twin 12-Riser Descent Stair (-1.80 -> -3.60 m, 15.0 cm rise, 29.0 cm tread) & Steward's Vigil Pillar!
	k.call("wall", "lw.cliff.d", Vector3(-10.0, -3.6, -44.0), Vector3(-10.0, -3.6, -40.0), 5.4, 0.65, [])
	k.call("wall", "lw.cliff.d", Vector3(  2.0, -3.6, -44.0), Vector3(  2.0, -3.6, -40.0), 5.4, 0.65, [])
	k.call("bx", "lw.cliff.d",   Vector3( -5.0,  1.95, -42.0), Vector3(10.6, 0.30, 4.6), true)
	k.call("bx", "lw.cliff.d",   Vector3(  1.0,  1.95, -42.0), Vector3( 2.6, 0.30, 4.6), true)
	# Central carved bedrock Vigil Pillar separating West & East descents
	k.call("bx", "lw.cliff", Vector3(-4.0, -0.90, -42.0), Vector3(2.80, 5.40, 3.80), true)
	k.call("stair_flight", "lw.basalt", Vector3(-7.0, -1.80, -39.96), Vector3(-7.0, -3.62, -43.96), 2.4, 12)
	k.call("stair_flight", "lw.basalt", Vector3(-1.0, -1.80, -39.96), Vector3(-1.0, -3.62, -43.96), 2.4, 12)
	# Side curbs preventing gaps beside stairs
	k.call("bx", "lw.cliff", Vector3(-9.1, -2.55, -42.0), Vector3(1.5, 2.10, 3.6), true)
	k.call("bx", "lw.cliff", Vector3( 1.1, -2.55, -42.0), Vector3(1.5, 2.10, 3.6), true)

	# ---- 3. Unshored Dark Adit Heading Enclosure (X[-14..+6], Z[-48..-44], y = -3.60, h = 3.40 m -> ceil -0.20 m!)
	# South wall z = -44.0 (twin portals at x = -7.0 & x = -1.0!)
	k.call("wall", "lw.cliff.d", Vector3(-14.0, -3.6, -44.0), Vector3(6.0, -3.6, -44.0), 3.4, 0.65, [
		{"u":  7.0, "w": 2.4, "y": -0.02, "h": 2.80, "orders": 1, "head": "flat"},
		{"u": 13.0, "w": 2.4, "y": -0.02, "h": 2.80, "orders": 1, "head": "flat"},
	])
	k.call("wall", "lw.cliff.d", Vector3(-14.0, -3.6, -48.0), Vector3( 6.0, -3.6, -48.0), 3.4, 0.72, [])
	k.call("wall", "lw.cliff.d", Vector3(-14.0, -3.6, -48.0), Vector3(-14.0, -3.6, -44.0), 3.4, 0.70, [])
	k.call("wall", "lw.cliff.d", Vector3(  6.0, -3.6, -48.0), Vector3(  6.0, -3.6, -44.0), 3.4, 0.70, [])
	k.call("bx", "lw.poche", Vector3(-0.08, -1.90, -48.0), Vector3(0.14, 3.30, 0.50), false)
	# Solid rock ceiling (-0.20 m), colossal Opal Cliff overhead & SOLID NORTH BEDROCK MASS sealing Section 19 right edge!
	k.call("bx", "lw.cliff.d", Vector3(-7.0, -0.05, -46.0), Vector3(14.6, 0.30, 4.6), true)
	k.call("bx", "lw.cliff.d", Vector3( 3.0, -0.05, -46.0), Vector3( 6.6, 0.30, 4.6), true)
	k.call("bx", "lw.poche",   Vector3(-7.00, 10.20, -44.0), Vector3(14.00, 20.10, 8.0), false)
	k.call("bx", "lw.poche",   Vector3( 3.00, 10.20, -44.0), Vector3( 6.00, 20.10, 8.0), false)
	# Deep solid bedrock backing behind Dark Adit heading (z[-51.6..-48.38], y[-13.21..+20.25], flush split at x = 0.0!)
	k.call("bx", "lw.poche",   Vector3(-7.00,  3.52, -50.0), Vector3(14.00, 33.46, 3.24), false)
	k.call("bx", "lw.poche",   Vector3( 3.00,  3.52, -50.0), Vector3( 6.00, 33.46, 3.24), false)

	# UNSHORED HEADING STORYTELLING: Only ONE intact portal threshold timber frame at the entry + ONE snapped fallen beam & rubble!
	for px_e: float in [-8.35, 0.35]:
		k.call("bx", "lw.oak", Vector3(px_e, -1.95, -44.42), Vector3(0.28, 3.26, 0.28), true)
	k.call("bx", "lw.oak", Vector3(-4.0, -0.36, -44.42), Vector3(9.00, 0.26, 0.28), false)
	# Snapped diagonal cedar shoring timber propped against the east unshored rock wall + jagged fallen basalt rubble!
	var mats_ref: RefCounted = z.get("mats")
	var m_oak: Material = mats_ref.call("mat", "lw.oak") as Material
	var m_iron: Material = mats_ref.call("mat", "lw.iron") as Material
	var m_brz: Material = mats_ref.call("mat", "lw.bronze.d") as Material
	var m_wh: Material = mats_ref.call("mat", "lw.lamp.white") as Material
	var snap_m := MeshInstance3D.new()
	var sbm := BoxMesh.new(); sbm.size = Vector3(0.24, 2.35, 0.24)
	snap_m.mesh = sbm; snap_m.position = Vector3(1.65, -2.75, -46.15); snap_m.rotation = Vector3(0.24, 0.18, 0.62)
	snap_m.material_override = m_oak; snap_m.layers = lmask; z.add_child(snap_m)
	var snap_sb := StaticBody3D.new(); var snap_cs := CollisionShape3D.new(); var snap_bs := BoxShape3D.new()
	snap_bs.size = Vector3(0.32, 2.40, 0.32); snap_cs.shape = snap_bs; snap_sb.add_child(snap_cs); snap_m.add_child(snap_sb)
	k.call("bx", "lw.cliff.d", Vector3(-11.4, -3.15, -46.6), Vector3(1.65, 0.90, 1.45), true)
	k.call("bx", "lw.cliff.d", Vector3(  4.5, -3.18, -45.8), Vector3(1.40, 0.84, 1.30), true)

	# ---- 4. HERO BACKSTAGE REVEAL: Fiery Fire-Opal Collapse Pocket & Corroded Pre-Cataclysm Railway Semaphore Mast!
	var pocket := Parts.buried_signal_rail_pocket(k, z, Vector3(-4.0, -3.60, -47.45), lmask)
	Parts.archival_chest(k, Vector3(2.8, -3.60, -46.6), "lw.walnut", "lw.brass")

	# CLEAN 3-LEGGED FORGED-IRON SURVEYOR TRIPOD SUPPORTING THE STANDALONE HOODED WHITE DANGER LANTERN!
	# (Zero ceiling rod impaling it from above, zero clunky side block!)
	var trip := Node3D.new(); trip.name = "HoodedWhiteDangerTripod"; trip.position = Vector3(-4.0, -3.60, -45.18); z.add_child(trip)
	for li in 3:
		var la := float(li) * TAU / 3.0 + 0.52
		var leg := MeshInstance3D.new()
		var lcm := CylinderMesh.new(); lcm.top_radius = 0.024; lcm.bottom_radius = 0.018; lcm.height = 1.34; lcm.radial_segments = 8
		leg.mesh = lcm; leg.position = Vector3(cos(la) * 0.20, 0.64, sin(la) * 0.20)
		leg.rotation = Vector3(sin(la) * 0.26, 0.0, -cos(la) * 0.26)
		leg.material_override = m_iron; leg.layers = lmask; trip.add_child(leg)
	# Tripod iron collar + compact brass-caged White Danger Lantern + curved dark-bronze rear cowl shielding South (+Z)!
	var col_m := MeshInstance3D.new(); var ccm := CylinderMesh.new(); ccm.top_radius = 0.12; ccm.bottom_radius = 0.14; ccm.height = 0.10; ccm.radial_segments = 10
	col_m.mesh = ccm; col_m.position = Vector3(0, 1.26, 0); col_m.material_override = m_iron; col_m.layers = lmask; trip.add_child(col_m)
	var glb := MeshInstance3D.new(); var gcm := CylinderMesh.new(); gcm.top_radius = 0.095; gcm.bottom_radius = 0.095; gcm.height = 0.26; gcm.radial_segments = 10
	glb.mesh = gcm; glb.position = Vector3(0, 1.44, -0.02); glb.material_override = m_wh; glb.layers = lmask; glb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trip.add_child(glb)
	var cap := MeshInstance3D.new(); var capm := CylinderMesh.new(); capm.top_radius = 0.04; capm.bottom_radius = 0.18; capm.height = 0.14; capm.radial_segments = 10
	cap.mesh = capm; cap.position = Vector3(0, 1.63, 0); cap.material_override = m_brz; cap.layers = lmask; trip.add_child(cap)
	# Rear curved bronze cowl shielding the viewer's eyes (+Z) while aiming the harsh beam dead North (-Z)!
	var cowl := MeshInstance3D.new(); var cwbm := BoxMesh.new(); cwbm.size = Vector3(0.24, 0.30, 0.05)
	cowl.mesh = cwbm; cowl.position = Vector3(0, 1.44, 0.10); cowl.material_override = m_brz; cowl.layers = lmask; trip.add_child(cowl)
	for side_c: float in [-0.12, 0.12]:
		var wing := MeshInstance3D.new(); var wbm := BoxMesh.new(); wbm.size = Vector3(0.04, 0.30, 0.16)
		wing.mesh = wbm; wing.position = Vector3(side_c, 1.44, 0.04); wing.material_override = m_brz; wing.layers = lmask; trip.add_child(wing)
	# Physics collider around tripod
	var tsb := StaticBody3D.new(); var tcs := CollisionShape3D.new(); var tbs := CylinderShape3D.new(); tbs.radius = 0.32; tbs.height = 1.70
	tcs.shape = tbs; tcs.position = Vector3(0, 0.85, 0); tsb.add_child(tcs); trip.add_child(tsb)

	# ---- 5. TENSE DARK ADIT LIGHTING: ONE Hooded White Danger Lantern (Spot) + Fiery Amber-Opal Shimmer (2 lamps!)
	var white_spot := SpotLight3D.new()
	white_spot.name = "HoodedWhiteDangerSpot"
	white_spot.position = Vector3(-4.0, -2.14, -45.28)
	white_spot.look_at_from_position(white_spot.position, Vector3(-4.0, -2.25, -47.6), Vector3.UP)
	white_spot.light_color = Color(0.98, 0.99, 1.00)
	white_spot.light_energy = 5.4   # Jumps to 12.2 when unshuttered!
	white_spot.spot_range = 10.5
	white_spot.spot_angle = 48.0
	white_spot.shadow_enabled = true
	white_spot.light_cull_mask = lmask | (1 << 19)
	white_spot.shadow_caster_mask = lmask | (1 << 19)
	z.add_child(white_spot)

	var opal_l: OmniLight3D = z.call("lamp", Vector3(-4.0, -2.25, -46.75), Color(1.00, 0.44, 0.14), 4.2, 11.5, false)

	z.set_meta("dark_adit_rig", {
		"white_spot": white_spot,
		"opal_light": opal_l,
		"opal_mat": pocket["opal_mat"],
	})

	# ---- 6. Interactive Prompts ([E] & [Alt]) — Gadget #19 + Steward's Vigil Box!
	z.call("u", "dark_adit_lantern", Vector3(-4.0, -2.35, -45.2), "Unshutter the Hooded White Danger Lantern", func() -> void:
		host.call("action_unshutter_dark_adit")
	)
	z.call("u", "dark_adit_survey_box", Vector3(2.8, -2.85, -46.6), "Open the Steward's Dark Adit Vigil Box", func() -> void:
		host.call("action_open_dark_adit_box")
	, "loot")
