extends RefCounted
## ZONE VI: moonglass_glassworks — GLORYHOLE KILN, ANNEALING GALLERY, WET MOONGLASS GANGSAW,
## CRYSTAL OPAL LAPIDARY & SILVERED SEEING-MIRROR WORKSHOP (y = 0.0 m, h = 7.2 m, AMBER Lamp Code)!
## Houses ALL 4 Animated Workshop Glazier Hero Rigs Side-by-Side:
##   1. lw_crystal_opal_lens_lapidary_rig (Vestibule — gated by lightwall.prism_lens_apprenticeship!)
##   2. lw_cullet_glassblowing_gloryhole_rig + Brick Annealing Arch (Gloryhole Bay!)
##   3. lw_potch_moonglass_wet_gangsaw_rig + Milky Silica Wet Slurry Drain Channel (Object Met Three Times #1!)
##   4. lw_seeing_mirror_silvering_tilt_rig (CROSS-ZONE LINK #3 -> Bounces mountain sunlight down West Adit!)
##   Plus the Opal Goggles & Clean Wet Dust-Mask Safety Pegboard against prism-lung silicosis!

const Parts := preload("res://lightwall_temple/lw_parts.gd")


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))

	# ---- 1. Continuous Basalt Workshop Floors (y = 0.00 m) + Solid Cliff Poché Underneath
	# glassworks_vestibule X[-34..-16], Z[-7..+2]
	k.call("bx", "lw.basalt", Vector3(-25.0, -0.25,  -2.5), Vector3(18.0, 0.50, 9.0), true)
	# glassworks_gloryhole_bay X[-34..-10], Z[-14..-7] & mirror_silvering_hall X[-34..-10], Z[-22..-14]
	k.call("bx", "lw.basalt", Vector3(-22.0, -0.25, -10.5), Vector3(24.0, 0.50, 7.0), true)
	k.call("bx", "lw.basalt", Vector3(-22.0, -0.25, -18.0), Vector3(24.0, 0.50, 8.0), true)
	k.call("bx", "lw.poche",  Vector3(-25.0, -6.86,  -2.5), Vector3(18.0, 12.70,  9.0), false)
	k.call("bx", "lw.poche",  Vector3(-22.0, -6.86, -14.5), Vector3(24.0, 12.70, 15.0), false)

	# ---- 2. Potala South Cliff Facade (z = +2.0, X[-34..-16]), West Cliff Wall & North Adit Portal Wall!
	k.call("wall", "lw.whitewash", Vector3(-34.0, 0.0, 2.0), Vector3(-16.0, 0.0, 2.0), 7.2, 0.64, [
		{"u": 10.0, "w": 3.2, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
	])
	Parts.cusped_portal(k, Vector3(-24.0, 0.0, 2.0), 3.2, 3.42, 0.64, true)
	Parts.cholet_frieze(k, Vector3(-33.5, 0.0, 2.38), Vector3(-16.5, 0.0, 2.38), 5.65, Vector3(0, 0, 1))
	k.call("bx", "lw.purple", Vector3(-25.0, 6.76, 2.40), Vector3(18.2, 0.96, 0.28), false)
	k.call("bx", "lw.gilt",   Vector3(-25.0, 7.30, 2.44), Vector3(18.4, 0.10, 0.34), false)
	# Twin glowing trapezoid moonglass workshop windows overlooking Band 1 Click-Wheel Walk!
	for wx: float in [-30.0, -19.2]:
		Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 3.30, 2.38), 2.10, 2.30, true, lmask)
		Parts.trapezoid_moonglass_window(k, z, Vector3(wx, 3.30, 1.62), 2.10, 2.30, true, lmask)

	# West solid opal-cliff & kiln brick wall (x = -34.0, Z[-22..+2])
	k.call("wall", "lw.cliff.d", Vector3(-34.0, 0.0, -22.0), Vector3(-34.0, 0.0, 2.0), 7.2, 0.70, [])
	# North wall (z = -22.0, X[-34..-10]) with 3.4 m Green-Lamp Adit Portal at x = -19.0!
	k.call("wall", "lw.cliff.d", Vector3(-34.0, 0.0, -22.0), Vector3(-10.0, 0.0, -22.0), 7.2, 0.68, [
		{"u": 15.0, "w": 3.4, "y": -0.02, "h": 3.30, "orders": 1, "head": "point"},
	])
	# Dressed-salvage steel arch framing the Green-Lamp Adit mouth!
	k.call("bx", "lw.rail.steel", Vector3(-20.85, 1.65, -21.62), Vector3(0.26, 3.30, 0.22), false)
	k.call("bx", "lw.rail.steel", Vector3(-17.15, 1.65, -21.62), Vector3(0.26, 3.30, 0.22), false)
	k.call("bx", "lw.rail.steel", Vector3(-19.00, 3.42, -21.62), Vector3(4.00, 0.28, 0.26), false)

	# Solid Vaulted Workshop Ceiling (y = +7.20 m -> 3.00 m cliff rock cover under Band 2 West Terrace!)
	k.call("bx", "lw.cliff.d", Vector3(-25.0, 7.36,  -2.5), Vector3(18.6, 0.32,  9.6), true)
	k.call("bx", "lw.cliff.d", Vector3(-22.0, 7.36, -14.5), Vector3(24.6, 0.32, 15.6), true)
	# Heavy dressed-salvage steel & cedar roof trusses spanning the Glassworks bays (zero overlap!)
	for bz: float in [-4.0, -7.2, -13.8, -19.5]:
		var cx := -25.0 if bz > -6.0 else -22.0
		var sp := 17.4 if bz > -6.0 else 23.2
		k.call("bx", "lw.walnut",     Vector3(cx, 6.86, bz), Vector3(sp, 0.38, 0.38), false)
		k.call("bx", "lw.rail.steel", Vector3(cx, 6.64, bz), Vector3(sp, 0.08, 0.42), false)
	# Sculpted brick bay piers demarcating the Vestibule / Gloryhole / Silvering zones cleanly!
	for px: float in [-33.2, -10.8]:
		for pz: float in [-7.2, -13.8]:
			k.call("bx", "lw.kiln.brick", Vector3(px, 3.30, pz), Vector3(0.84, 6.60, 0.84), true)

	# ---- 3. SILENT PRISM-LUNG CARE: Sculpted Opal Goggles & Wet Dust-Mask Pegboard + Safety Locker!
	Parts.goggles_pegboard(k, z, Vector3(-27.2, 1.75, 1.56), lmask, -1.0)
	Parts.archival_chest(k, Vector3(-27.2, 0.00, 0.85), "lw.birch", "lw.brass")
	# Artisan craft bench along West Vestibule wall holding celadon trays, prism blanks & tools!
	Parts.desk(k, Vector3(-32.4, 0.00, -3.8), 3.40, 0.96, true)
	for vz_b: float in [-4.8, -3.8, -2.8]:
		k.call("cyl", "lw.celadon", Vector3(-32.4, 0.98, vz_b), 0.16, 0.28, 10, false)
		k.call("bx",  "lw.moonglass.w", Vector3(-32.2, 0.92, vz_b + 0.38), Vector3(0.30, 0.18, 0.22), false)

	# ---- 4. ALL FOUR ANIMATED WORKSHOP GLAZIER HERO STATIONS!
	# (A) Crystal & Opal Lens Lapidary Rig (Vestibule West, x = -28.0, z = -4.2) — lightwall.prism_lens_apprenticeship!
	var lap_rig := Parts.rig_opal_lens_lapidary(k, z, Vector3(-28.0, 0.00, -4.2), 0.20, lmask)

	# (B) Cullet Glassblowing Gloryhole Rig + Multi-Chamber Brick Annealing Arch + Full Brick Chimney Hood (-28.2, -10.5)!
	var gl_rig := Parts.rig_cullet_gloryhole(k, z, Vector3(-28.2, 0.00, -10.5), PI * 0.5, lmask)
	k.call("bx", "lw.kiln.brick", Vector3(-32.5, 1.45, -10.5), Vector3(2.20, 2.90, 4.60), true)
	k.call("bx", "lw.whitewash",  Vector3(-32.5, 3.15, -10.5), Vector3(2.36, 0.52, 4.76), false)
	k.call("bx", "lw.gilt",       Vector3(-32.5, 3.46, -10.5), Vector3(2.44, 0.08, 4.86), false)
	# Brick exhaust chimney flue hood rising squarely from Annealing Arch into ceiling!
	k.call("bx", "lw.kiln.brick", Vector3(-32.5, 5.30, -10.5), Vector3(1.55, 3.60, 2.20), false)
	for az: float in [-11.8, -10.5, -9.2]:
		k.call("bx", "lw.molten", Vector3(-31.36, 1.25, az), Vector3(0.08, 0.68, 0.72), false)
		k.call("bx", "lw.iron",   Vector3(-31.32, 1.66, az), Vector3(0.14, 0.10, 0.86), false)
	# Forge clutter: iron blowpipe rack, water-quench trough & stacked cullet glass crates beside Gloryhole!
	k.call("bx",  "lw.iron",      Vector3(-25.8, 0.85, -8.1), Vector3(0.92, 0.08, 0.42), false)
	for bpx: float in [-26.1, -25.8, -25.5]:
		k.call("cyl", "lw.brass", Vector3(bpx, 0.92, -8.1), 0.024, 1.78, 8, false)
	k.call("bx",  "lw.basalt.d",  Vector3(-25.6, 0.36, -12.6), Vector3(1.15, 0.72, 0.68), true)
	k.call("bx",  "lw.slurry",    Vector3(-25.6, 0.73, -12.6), Vector3(0.96, 0.04, 0.50), false)

	# (C) Potch Moonglass Wet Gang-Saw Rig (x = -16.0, z = -10.5) — OBJECT MET THREE TIMES #1!
	var gs_rig := Parts.rig_potch_wet_gangsaw(k, z, Vector3(-16.0, 0.00, -10.5), 0.0, lmask)
	# Wet Milky Silica Slurry Drainage Trough running East right under the Temple toward the Tea Hall grating!
	k.call("bx", "lw.slurry",     Vector3(-12.40, 0.012, -10.5), Vector3(4.0, 0.022, 0.48), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.40, 0.028, -10.78),Vector3(4.0, 0.030, 0.08), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.40, 0.028, -10.22),Vector3(4.0, 0.030, 0.08), false)
	# Grounded wooden moonglass shipping crates & cullet storage barrels (eliminates floating-block illusion in shot 12!)
	k.call("bx",  "lw.oak",        Vector3(-24.4, 0.42, -15.8), Vector3(1.55, 0.84, 1.15), true)
	k.call("bx",  "lw.celadon",    Vector3(-24.4, 0.90, -15.8), Vector3(1.30, 0.14, 0.88), false)
	k.call("bx",  "lw.oak",        Vector3(-31.6, 0.46, -18.5), Vector3(1.40, 0.90, 1.20), true)
	k.call("cyl", "lw.oak",        Vector3(-31.4, 0.48, -16.4), 0.36, 0.96, 12, true)
	k.call("cyl", "lw.celadon",    Vector3(-30.4, 0.38, -16.8), 0.28, 0.76, 12, false)
	# East silvering prep shelf holding silver-nitrate celadon flasks & polishing cloths!
	Parts.desk(k, Vector3(-12.0, 0.00, -16.2), 2.80, 0.90, true)
	for sz_s: float in [-17.0, -16.2, -15.4]:
		k.call("cyl", "lw.celadon", Vector3(-12.0, 0.98, sz_s), 0.14, 0.32, 10, false)

	# (D) Seeing-Mirror Silvering Tilt Rig (x = -19.0, z = -18.2) — CROSS-ZONE LINK #3!
	# TRUE P0-4 OPTICS: Glowing ceiling skylight oculus -> steep INCOMING sunlight cone straight onto mirror center
	# -> crisp reflected OUTGOING sunbeam shooting strictly FROM mirror center (-19.0, 1.48, -18.2) down West Adit!
	k.call("cyl", "lw.gilt",        Vector3(-19.0, 7.12, -18.2), 0.82, 0.14, 16, false)
	k.call("cyl", "lw.moonglass.w", Vector3(-19.0, 7.06, -18.2), 0.68, 0.08, 16, false)
	var mir_rig := Parts.rig_seeing_mirror_tilt(k, z, Vector3(-19.0, 0.00, -18.2), 0.0, lmask)

	var beam_m := Node3D.new()
	beam_m.name = "SeeingMirrorSunbeam"
	var p_sky := Vector3(-19.0, 7.04, -18.2)
	var p_mir := Vector3(-19.0, 1.48, -18.2)
	var p_adit := Vector3(-19.0, -0.70, -28.8)

	# 1. Incoming vertical mountain sunbeam descending from ceiling oculus straight onto the silvered mirror disc!
	var in_n := Node3D.new()
	in_n.position = (p_sky + p_mir) * 0.5
	beam_m.add_child(in_n)
	for li_in in 2:
		var im := MeshInstance3D.new()
		var icm := CylinderMesh.new()
		icm.top_radius = 0.42 if li_in == 0 else 0.62
		icm.bottom_radius = 0.30 if li_in == 0 else 0.48
		icm.height = p_sky.distance_to(p_mir)
		icm.radial_segments = 16; icm.cap_top = false; icm.cap_bottom = false
		im.mesh = icm
		var imat := StandardMaterial3D.new()
		imat.albedo_color = Color(1.00, 0.94, 0.78, 0.18 if li_in == 0 else 0.08)
		imat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		imat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		imat.cull_mode = BaseMaterial3D.CULL_DISABLED
		imat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		imat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		im.material_override = imat; im.layers = lmask
		im.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		in_n.add_child(im)

	# 2. Bright reflection glint flare right on the mirror surface at p_mir!
	var flare := MeshInstance3D.new()
	var fsm := SphereMesh.new(); fsm.radius = 0.34; fsm.height = 0.68; fsm.radial_segments = 12; fsm.rings = 6
	flare.mesh = fsm; flare.position = p_mir
	var flmat := StandardMaterial3D.new()
	flmat.albedo_color = Color(1.00, 0.97, 0.88, 0.42)
	flmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flmat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	flmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flare.material_override = flmat; flare.layers = lmask
	flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_m.add_child(flare)

	# 3. Reflected outgoing beam oriented strictly FROM p_mir -> p_adit (NEVER emerging from pedestal!)
	var out_n := Node3D.new()
	out_n.look_at_from_position((p_mir + p_adit) * 0.5, p_adit, Vector3.UP)
	beam_m.add_child(out_n)
	var shaft_sh := Shader.new()
	shaft_sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(0.95, 0.96, 1.0, 1.0);\nuniform float strength = 0.5;\nvoid fragment() {\n\tfloat facing = abs(dot(normalize(NORMAL), normalize(VIEW)));\n\tfloat core = pow(facing, 2.6);\n\tfloat along = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.55, UV.y);\n\tALBEDO = tint.rgb * core * along * strength;\n}\n"
	for li_out in 2:
		var om := MeshInstance3D.new()
		var ocm := CylinderMesh.new()
		ocm.top_radius = 0.24 if li_out == 0 else 0.40
		ocm.bottom_radius = 0.40 if li_out == 0 else 0.70
		ocm.height = p_mir.distance_to(p_adit)
		ocm.radial_segments = 20; ocm.rings = 1; ocm.cap_top = false; ocm.cap_bottom = false
		om.mesh = ocm
		om.rotation = Vector3(PI * 0.5, 0.0, 0.0)
		var omat := ShaderMaterial.new()
		omat.shader = shaft_sh
		omat.set_shader_parameter("strength", 0.42 if li_out == 0 else 0.16)
		om.material_override = omat; om.layers = lmask
		om.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		out_n.add_child(om)

	beam_m.visible = false
	z.add_child(beam_m)

	z.set_meta("glassworks_rigs", {
		"lapidary": lap_rig,
		"gloryhole": gl_rig,
		"gangsaw": gs_rig,
		"mirror": mir_rig,
		"beam": beam_m,
	})

	# ---- 5. Blazing Molten Gloryhole & Warm AMBER Craft Lighting (4 lamps within budget!)
	var gw_l1: OmniLight3D = z.call("lamp", Vector3(-26.4, 2.2, -10.5), Color(1.00, 0.46, 0.12), 17.5, 24.0, true)
	z.call("lights_too", gw_l1, ["count_wall_temple"])
	z.call("lamp", Vector3(-16.0, 4.4, -10.5), Color(1.00, 0.74, 0.34), 8.4, 19.0, false)
	z.call("lamp", Vector3(-24.5, 4.2,  -4.0), Color(1.00, 0.68, 0.28), 8.8, 18.0, false)
	var mir_l: OmniLight3D = z.call("lamp", Vector3(-19.0, 4.4, -18.2), Color(0.96, 0.94, 0.86), 4.4, 16.0, false)
	z.call("lights_too", mir_l, ["potch_vein_gallery"])
	z.set_meta("mirror_light", mir_l)
	# AMBER craft Lamp-Code lanterns overhead + GREEN way-lamp above the North Adit mouth!
	Parts.lamp_code_lantern(z, Vector3(-24.0, 5.4,  -3.5), 7.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(-22.0, 5.4, -10.5), 7.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(-19.0, 4.6, -20.8), 7.18, "green")

	# ---- 6. Interactive Prompts ([E] & [Alt]) — Gadgets #13, #14, #15, #16, #17 + Safety Locker!
	z.call("u", "gloryhole_furnace", Vector3(-28.0, 1.35, -10.5), "Stoke the Cholet-Brick Cullet Gloryhole Furnace", func() -> void:
		host.call("action_stoke_gloryhole")
	)
	z.call("u", "wet_gangsaw", Vector3(-16.0, 1.35, -10.5), "Run the Wet Potch Moonglass Gang-Saw", func() -> void:
		host.call("action_run_wet_gangsaw")
	)
	z.call("u", "opal_lapidary", Vector3(-28.0, 1.25, -4.2), "Grind & Polish a Crystal-Opal Optical Lens", func() -> void:
		host.call("action_grind_opal_lens")
	)
	z.call("u", "silvering_tilt_mirror", Vector3(-19.0, 1.50, -18.2), "Tilt the Silvered Seeing-Mirror to Bounce Sun Down the Adit", func() -> void:
		host.call("action_tilt_seeing_mirror")
	)
	z.call("u", "opal_goggles_pegboard", Vector3(-27.2, 1.75, 1.45), "Inspect the Opal Goggles & Prism-Lung Dust-Mask Board", func() -> void:
		host.call("note", "opal_goggles_pegboard")
	)
	z.call("u", "glassworks_goggle_locker", Vector3(-27.2, 0.90, 0.85), "Open the Prism-Lung Safety & Goggle Locker", func() -> void:
		host.call("action_open_goggle_locker")
	, "loot")
