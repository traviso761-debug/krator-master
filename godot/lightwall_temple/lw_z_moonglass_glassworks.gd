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

	# ---- 1. Continuous Basalt Workshop Floors (y = 0.00 m) + Solid Cliff Poché Split Cleanly at z = -10.52!
	# glassworks_vestibule X[-34..-16], Z[-7..+2]
	k.call("bx", "lw.basalt", Vector3(-25.0, -0.25,  -2.50), Vector3(18.0, 0.50,  9.00), true)
	# glassworks_gloryhole_bay & mirror_silvering_hall X[-34..-10], Z[-22..-7] (split cleanly at z = -10.52!)
	k.call("bx", "lw.basalt", Vector3(-22.0, -0.25,  -8.76), Vector3(24.0, 0.50,  3.52), true)
	k.call("bx", "lw.basalt", Vector3(-22.0, -0.25, -16.26), Vector3(24.0, 0.50, 11.48), true)
	k.call("bx", "lw.poche",  Vector3(-25.0, -6.86,  -2.50), Vector3(18.0, 12.70,  9.00), false)
	k.call("bx", "lw.poche",  Vector3(-22.0, -6.86,  -8.76), Vector3(24.0, 12.70,  3.52), false)
	k.call("bx", "lw.poche",  Vector3(-22.0, -6.86, -16.26), Vector3(24.0, 12.70, 11.48), false)

	# ---- 2. Potala South Cliff Facade (z = +2.0, X[-34..-16]), West Cliff Wall & North Adit Portal Wall!
	k.call("wall", "lw.whitewash", Vector3(-34.0, 0.0, 2.0), Vector3(-16.0, 0.0, 2.0), 7.2, 0.64, [
		{"u": 10.0, "w": 3.20, "y": -0.02, "h": 3.42, "orders": 1, "head": "point"},
		{"u":  4.0, "w": 1.72, "y":  2.22, "h": 2.16, "orders": 0, "head": "flat"},
		{"u": 14.8, "w": 1.72, "y":  2.22, "h": 2.16, "orders": 0, "head": "flat"},
	])
	Parts.cusped_portal(k, Vector3(-24.0, 0.0, 2.0), 3.2, 3.42, 0.64, true)
	Parts.cholet_frieze(k, Vector3(-33.5, 0.0, 2.38), Vector3(-16.5, 0.0, 2.38), 5.65, Vector3(0, 0, 1))
	k.call("bx", "lw.purple", Vector3(-25.0, 6.76, 2.40), Vector3(18.2, 0.96, 0.28), false)
	k.call("bx", "lw.gilt",   Vector3(-25.0, 7.30, 2.44), Vector3(18.4, 0.10, 0.34), false)
	# Twin REAL open-glazed trapezoid moonglass workshop windows (translucent leaded sky/mountain sheen by day in Shot 13, warm glowing amber at dusk in Shot 04!)
	var gw_glass_mat := StandardMaterial3D.new()
	gw_glass_mat.albedo_color = Color(0.68, 0.84, 0.94, 0.38)
	gw_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gw_glass_mat.roughness = 0.05
	gw_glass_mat.metallic = 0.42
	gw_glass_mat.clearcoat_enabled = true
	gw_glass_mat.clearcoat = 1.0
	gw_glass_mat.emission_enabled = true
	gw_glass_mat.emission = Color(0.56, 0.74, 0.88)
	gw_glass_mat.emission_energy_multiplier = 0.24
	for wx: float in [-30.0, -19.2]:
		# Clean full-depth rectangular architectural window reveal matching the 1.72 x 2.16 wall cutout EXACTLY (ZERO angled trim clipping into opening in Shots 03 & 13!)
		# Full-depth vertical walnut jamb liners (z = 1.66..2.34) + interior/exterior projecting stone sills & purple eyebrow hoods strictly OUTSIDE the opening!
		k.call("bx", "lw.walnut",  Vector3(wx - 0.80, 3.30, 2.00), Vector3(0.14, 2.16, 0.72), false)
		k.call("bx", "lw.walnut",  Vector3(wx + 0.80, 3.30, 2.00), Vector3(0.14, 2.16, 0.72), false)
		k.call("bx", "lw.walnut",  Vector3(wx,        4.34, 2.00), Vector3(1.74, 0.14, 0.72), false)
		k.call("bx", "lw.walnut",  Vector3(wx,        2.26, 2.00), Vector3(1.74, 0.12, 0.72), false)
		# Crisp cedar cross-mullions, thin iron lead-came glazing bars & centered translucent moonglass pane!
		k.call("bx", "lw.cedar",   Vector3(wx,        3.30, 2.00), Vector3(0.07, 1.98, 0.12), false)
		k.call("bx", "lw.cedar",   Vector3(wx,        3.62, 2.00), Vector3(1.48, 0.07, 0.12), false)
		k.call("bx", "lw.cedar",   Vector3(wx,        2.96, 2.00), Vector3(1.48, 0.07, 0.12), false)
		for lc_x: float in [-0.36, 0.36]:
			k.call("bx", "lw.iron", Vector3(wx + lc_x, 3.30, 2.00), Vector3(0.025, 1.96, 0.06), false)
		var g_pane := MeshInstance3D.new()
		var g_bm := BoxMesh.new(); g_bm.size = Vector3(1.48, 1.96, 0.04)
		g_pane.mesh = g_bm; g_pane.position = Vector3(wx, 3.30, 2.00)
		g_pane.material_override = gw_glass_mat; g_pane.layers = lmask
		g_pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(g_pane)
		# Projecting stone sills, exterior battered trim jamb pilasters strictly OUTSIDE |dx| >= 0.88, & stepped Tibetan purple eyebrow lintel!
		k.call("bx", "lw.stone.d", Vector3(wx, 2.12, 2.00), Vector3(2.26, 0.16, 0.90), false)
		k.call("bx", "lw.purple",  Vector3(wx, 4.54, 2.00), Vector3(2.38, 0.24, 0.92), false)
		k.call("bx", "lw.gilt",    Vector3(wx, 4.70, 2.00), Vector3(2.48, 0.08, 0.98), false)
		for sx_e: float in [-0.94, 0.94]:
			k.call("bx", "lw.purple",  Vector3(wx + sx_e, 3.30, 2.36), Vector3(0.14, 2.26, 0.12), false)
			k.call("bx", "lw.stone.d", Vector3(wx + sx_e, 3.30, 1.64), Vector3(0.14, 2.20, 0.10), false)
	z.set_meta("gw_moonglass_mat", gw_glass_mat)

	# West solid opal-cliff & kiln brick wall (x = -34.0, Z[-22..+2]) in textured lw.cliff (ZERO pitch-black rock void in 12/13/14!)
	k.call("wall", "lw.cliff", Vector3(-34.0, 0.0, -22.0), Vector3(-34.0, 0.0, 2.0), 7.2, 0.72, [])
	# North wall (z = -22.0, X[-34..-10]) with clean SQUARE 3.4 m Green-Lamp Adit Mine Collar at x = -19.0 (NO mismatched double arch!)
	k.call("wall", "lw.cliff", Vector3(-34.0, 0.0, -22.0), Vector3(-10.0, 0.0, -22.0), 7.2, 0.72, [
		{"u": 15.0, "w": 3.4, "y": -0.02, "h": 3.32, "orders": 1, "head": "flat"},
	])
	# Solid Corner Rock Piers sealing EVERY exterior wall corner cleanly (ZERO bright light seam pinholes in 12 & 14!)
	for cr_p: Vector2 in [Vector2(-33.58, 1.58), Vector2(-33.58, -21.58), Vector2(-10.42, -21.58), Vector2(-10.42, -7.42), Vector2(-16.42, 1.58)]:
		k.call("bx", "lw.cliff", Vector3(cr_p.x, 3.60, cr_p.y), Vector3(0.92, 7.16, 0.92), true)
	# Flush dressed-salvage steel & carved stone mine-adit portal collar (aligned 100% square with opening — ZERO stepped corner offset!)
	k.call("bx", "lw.stone.d",    Vector3(-20.92, 1.72, -21.54), Vector3(0.46, 3.44, 0.42), true)
	k.call("bx", "lw.stone.d",    Vector3(-17.08, 1.72, -21.54), Vector3(0.46, 3.44, 0.42), true)
	k.call("bx", "lw.stone.d",    Vector3(-19.00, 3.60, -21.54), Vector3(4.30, 0.36, 0.44), false)
	k.call("bx", "lw.rail.steel", Vector3(-20.72, 1.66, -21.44), Vector3(0.16, 3.32, 0.24), false)
	k.call("bx", "lw.rail.steel", Vector3(-17.28, 1.66, -21.44), Vector3(0.16, 3.32, 0.24), false)
	k.call("bx", "lw.rail.steel", Vector3(-19.00, 3.40, -21.44), Vector3(3.60, 0.24, 0.28), false)

	# Solid Timber-Decked Vaulted Workshop Ceiling with closely spaced transverse cedar roof joists (ZERO impossible flat horizontal brick ceiling in 12/13/14!)
	k.call("bx", "lw.walnut", Vector3(-25.0, 7.36,  -2.35), Vector3(18.0, 0.32,  9.30), true)
	k.call("bx", "lw.walnut", Vector3(-22.0, 7.36,  -8.76), Vector3(24.0, 0.32,  3.52), true)
	k.call("bx", "lw.walnut", Vector3(-22.0, 7.36, -16.36), Vector3(24.0, 0.32, 11.68), true)
	# Transverse cedar ceiling joists every ~1.55 m spanning between main load-bearing trusses (authentic timber roof framing!)
	for jz_v: float in [-0.8, -2.3, -5.5]:
		k.call("bx", "lw.cedar", Vector3(-25.0, 7.08, jz_v), Vector3(17.2, 0.22, 0.22), false)
	for jz_g: float in [-8.9, -10.5, -12.1, -15.5, -18.9, -20.5]:
		k.call("bx", "lw.cedar", Vector3(-22.0, 7.08, jz_g), Vector3(23.2, 0.22, 0.22), false)
	# Symmetric West Cliff-Shoulder Poché welded flush behind x = -34.0 (ZERO vertical gap in Section 20!)
	k.call("bx", "lw.poche", Vector3(-35.24,  0.40, -16.40), Vector3(2.44, 14.40, 11.60), false)
	k.call("bx", "lw.poche", Vector3(-35.24, -6.86, -16.40), Vector3(2.44, 12.70, 11.60), false)
	# Wall-to-wall Load-Bearing Walnut & Bronze Corbel Ceiling Trusses + FULL-HEIGHT KILN-BRICK WALL & INTERMEDIATE ARCH PIERS!
	Parts.corbel_beam(k, Vector3(-33.65, 0.0, -3.8),  Vector3(-16.35, 0.0, -3.8),  7.20, 0.40, 0.44, "lw.walnut", "lw.stone.d", "lw.bronze.d")
	for bz_g: float in [-7.2, -13.8, -17.2]:
		Parts.corbel_beam(k, Vector3(-33.65, 0.0, bz_g), Vector3(-10.35, 0.0, bz_g), 7.20, 0.44, 0.46, "lw.walnut", "lw.stone.d", "lw.bronze.d")
	# Full-height Kiln-Brick Wall Pilasters directly beneath Vestibule (-3.8) & Silvering Alcove (-17.2) corbels on BOTH walls (ZERO floating corbel in 13 or 14!)
	for vz_p: Array in [[-33.34, -3.8], [-33.34, -17.2], [-10.76, -17.2]]:
		var vpx: float = float(vz_p[0]); var vpz: float = float(vz_p[1])
		k.call("bx", "lw.stone.d",    Vector3(vpx, 0.24, vpz), Vector3(0.84, 0.48, 0.84), true)
		k.call("bx", "lw.kiln.brick", Vector3(vpx, 3.43, vpz), Vector3(0.68, 5.90, 0.68), true)
		k.call("bx", "lw.stone.d",    Vector3(vpx, 6.53, vpz), Vector3(0.82, 0.30, 0.82), false)
	# Full-height dressed stone masonry lining across the ENTIRE East Workshop Wall (Z[-21.2..-7.2]) — 100% cohesive stone masonry in Shot 14!
	k.call("bx", "lw.cliff",      Vector3(-10.40, 3.60, -10.5), Vector3(0.18, 7.12, 6.40), false)
	k.call("bx", "lw.cliff",      Vector3(-10.40, 3.60, -15.6), Vector3(0.18, 7.12, 3.10), false)
	k.call("bx", "lw.cliff",      Vector3(-10.40, 5.20, -19.5), Vector3(0.18, 3.92, 3.80), false)
	k.call("bx", "lw.kiln.brick", Vector3(-10.52, 0.72, -15.5), Vector3(0.22, 1.44, 2.74), true)
	k.call("bx", "lw.walnut",     Vector3(-10.58, 1.48, -15.5), Vector3(0.32, 0.10, 2.80), false)
	k.call("bx", "lw.walnut",     Vector3(-10.52, 4.92, -15.5), Vector3(0.18, 0.16, 2.76), false)
	k.call("bx", "lw.walnut",     Vector3(-10.56, 2.48, -15.5), Vector3(0.26, 0.08, 2.40), false)
	for br_e: float in [-16.5, -15.5, -14.5]:
		k.call("bx", "lw.walnut", Vector3(-10.58, 2.34, br_e), Vector3(0.22, 0.22, 0.09), false)
	for ri_e in 5:
		var rz_e := -16.40 + float(ri_e) * 0.45
		var m_re: String = ["lw.celadon", "lw.brass", "lw.copper", "lw.pane.raw", "lw.order.blue"][ri_e]
		k.call("cyl", m_re, Vector3(-10.58, 2.66 + float(ri_e % 2) * 0.04, rz_e), 0.09, 0.28 + float(ri_e % 2) * 0.06, 10, false)
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("assay"), 0.88, 0.62, Vector3(-10.50, 3.68, -15.5), Vector3(0, -PI * 0.5, 0), lmask, (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material)
	# Full-height Load-Bearing Kiln-Brick Wall & Intermediate Nave Piers with Stepped Stone Plinths, Capitals & Primary N-S Tie-Girder (Shot 12!)
	for px: float in [-33.24, -22.20, -10.76]:
		for pz: float in [-7.2, -13.8]:
			k.call("bx", "lw.stone.d",    Vector3(px, 0.24, pz), Vector3(1.06, 0.48, 1.06), true)
			k.call("bx", "lw.kiln.brick", Vector3(px, 3.43, pz), Vector3(0.86, 5.90, 0.86), true)
			k.call("bx", "lw.stone.d",    Vector3(px, 6.53, pz), Vector3(1.04, 0.30, 1.04), false)
			if px == -22.20:
				# Stepped masonry haunch corbels oriented BOTH E-W and N-S cradling the intersecting primary ceiling girders cleanly!
				k.call("bx", "lw.stone.d", Vector3(px, 6.32, pz), Vector3(1.68, 0.42, 0.64), false)
				k.call("bx", "lw.stone.d", Vector3(px, 6.64, pz), Vector3(2.40, 0.34, 0.56), false)
				k.call("bx", "lw.stone.d", Vector3(px, 6.32, pz), Vector3(0.64, 0.42, 1.68), false)
				k.call("bx", "lw.stone.d", Vector3(px, 6.64, pz), Vector3(0.56, 0.34, 2.30), false)
	# Heavy Primary N-S Timber Tie-Girder spanning continuously from South wall (z=+1.65) across BOTH freestanding brick columns (-7.2 & -13.8) to North wall (z=-21.65) carrying all intermediate E-W roof joists!
	k.call("bx", "lw.walnut",   Vector3(-22.20, 6.92, -10.00), Vector3(0.52, 0.56, 23.36), false)
	k.call("bx", "lw.bronze.d", Vector3(-22.20, 6.62, -10.00), Vector3(0.58, 0.06, 23.36), false)
	k.call("bx", "lw.stone.d",  Vector3(-22.20, 6.38,   1.48), Vector3(0.76, 0.60, 0.48), false)
	k.call("bx", "lw.stone.d",  Vector3(-22.20, 6.38, -21.48), Vector3(0.76, 0.60, 0.48), false)
	for st_z: float in [-3.8, -7.2, -10.5, -13.8, -17.2]:
		k.call("bx", "lw.iron", Vector3(-22.20, 6.92, st_z), Vector3(0.58, 0.60, 0.14), false)

	# ---- 3. SILENT PRISM-LUNG CARE & DENSELY PACKED VESTIBULE OPTICAL CRAFT WALL (Shot 13!)
	# Full-height kiln-brick & dressed-stone South-West corner transition pier + 1.18 m tall dressed-stone dado wainscot & walnut chair-rail along South plaster wall (eliminates bare unweathered white plaster & harsh corner slam in Shot 13!)
	k.call("bx", "lw.stone.d",    Vector3(-33.24, 0.24, 1.54), Vector3(0.96, 0.48, 0.88), true)
	k.call("bx", "lw.kiln.brick", Vector3(-33.24, 3.43, 1.54), Vector3(0.76, 5.90, 0.72), true)
	k.call("bx", "lw.stone.d",    Vector3(-33.24, 6.53, 1.54), Vector3(0.92, 0.30, 0.86), false)
	k.call("bx", "lw.stone.d",    Vector3(-29.75, 0.58, 1.62), Vector3(7.60, 1.16, 0.16), false)
	k.call("bx", "lw.walnut",     Vector3(-29.75, 1.20, 1.58), Vector3(7.68, 0.10, 0.22), false)
	k.call("bx", "lw.gilt",       Vector3(-29.75, 1.26, 1.56), Vector3(7.68, 0.03, 0.20), false)
	k.call("bx", "lw.stone.d",    Vector3(-19.25, 0.58, 1.62), Vector3(5.80, 1.16, 0.16), false)
	k.call("bx", "lw.walnut",     Vector3(-19.25, 1.20, 1.58), Vector3(5.88, 0.10, 0.22), false)
	k.call("bx", "lw.gilt",       Vector3(-19.25, 1.26, 1.56), Vector3(5.88, 0.03, 0.20), false)
	# Interior South-wall carved cedar & cholet frieze beam + warm wall sconce + framed Guild optical gauge plaque (breaks up upper white wall in Shot 13!)
	Parts.cholet_frieze(k, Vector3(-32.8, 0.0, 1.64), Vector3(-16.8, 0.0, 1.64), 5.82, Vector3(0, 0, -1))
	Parts.caged_lantern(z, Vector3(-27.2, 3.68, 1.44), lmask, "lw.lamp.amber", Vector3(0, 0, 1))
	Parts.enamel_quad(z, Parts.glazier_enamel_mat("assay"), 0.88, 0.62, Vector3(-31.85, 2.75, 1.64), Vector3(0.0, PI, 0.0), lmask, (z.get("mats") as RefCounted).call("mat", "lw.gilt") as Material)
	# Grounded walnut-framed woven reed workshop entry threshold mat inside South doorway (replaces blurry additive floor blob in Shot 13!)
	k.call("bx", "lw.walnut", Vector3(-24.0, 0.010, 0.40), Vector3(2.68, 0.020, 1.72), false)
	k.call("bx", "lw.reed",   Vector3(-24.0, 0.016, 0.40), Vector3(2.44, 0.018, 1.48), false)
	Parts.goggles_pegboard(k, z, Vector3(-27.2, 2.02, 1.56), lmask, -1.0)
	Parts.archival_chest(k, Vector3(-27.2, 0.00, 0.85), "lw.birch", "lw.brass", z, lmask, PI)
	# Artisan craft bench along West Vestibule wall packed with grinding-paste jars, prism blanks, brass calipers & optical tools!
	Parts.desk(k, Vector3(-32.4, 0.00, -3.8), 3.60, 0.96, true)
	for vi_b in 7:
		var vz_b := -5.15 + float(vi_b) * 0.44
		var m_vb: String = ["lw.celadon", "lw.brass", "lw.pane.raw", "lw.copper"][vi_b % 4]
		if vi_b % 2 == 0:
			Parts.sculpted_jar(k, Vector3(-32.42, 0.83, vz_b), 0.28 + float(vi_b % 2) * 0.06, 0.11, m_vb, "lw.brass", false)
		else:
			k.call("bx",  m_vb, Vector3(-32.22, 0.92, vz_b), Vector3(0.28, 0.16, 0.22), false)
	# Double-tier bracketed oak glass-craft shelf + brass tool rail densely packed along West Vestibule wall (eliminates bare dark wall in 13!)
	for sy_v: float in [1.85, 2.65]:
		k.call("bx", "lw.walnut", Vector3(-33.42, sy_v, -3.8), Vector3(0.34, 0.09, 3.60), false)
		for sz_br: float in [-5.2, -3.8, -2.4]:
			k.call("bx", "lw.walnut", Vector3(-33.46, sy_v - 0.14, sz_br), Vector3(0.28, 0.24, 0.11), false)
			k.call("bx", "lw.brass",  Vector3(-33.34, sy_v - 0.08, sz_br), Vector3(0.06, 0.06, 0.12), false)
		for si_w in 9:
			var sz_w := -5.28 + float(si_w) * 0.37
			var m_sw: String = ["lw.celadon", "lw.pane.raw", "lw.brass", "lw.copper", "lw.order.blue"][(si_w + int(sy_v)) % 5]
			if si_w % 3 == 1:
				k.call("bx", m_sw, Vector3(-33.38, sy_v + 0.16, sz_w), Vector3(0.20, 0.22, 0.24), false)
			else:
				Parts.sculpted_jar(k, Vector3(-33.38, sy_v + 0.04, sz_w), 0.28 + float(si_w % 2) * 0.07, 0.095, m_sw, "lw.brass", false)
	Parts.caged_lantern(z, Vector3(-33.24, 3.55, -5.2), lmask, "lw.lamp.amber", Vector3(-1, 0, 0))
	Parts.caged_lantern(z, Vector3(-33.24, 3.55, -1.8), lmask, "lw.lamp.amber", Vector3(-1, 0, 0))
	# Rich Vestibule foreground clutter: SCULPTED FACETED RAW POTCH & BASALT ORE BOULDERS + slatted oak duckboard mats & grinding swarf bucket (Shot 13!)
	var mats_gw: RefCounted = z.get("mats")
	var m_cl_gw: Material = mats_gw.call("mat", "lw.cliff") as Material
	var m_po_gw: Material = mats_gw.call("mat", "lw.potch") as Material
	var m_os_gw: Material = mats_gw.call("mat", "lw.opal.seam") as Material
	# Slatted oiled-oak workshop duckboard mats under lapidary & potch-sorting zone + copper swarf rinse bucket + scattered potch chips!
	for dm_p: Vector3 in [Vector3(-28.1, 0.014, -2.55), Vector3(-25.9, 0.014, -4.20)]:
		for slat_i in 5:
			k.call("bx", "lw.oak", dm_p + Vector3(-0.60 + float(slat_i) * 0.30, 0.0, 0.0), Vector3(0.22, 0.028, 1.38), false)
	k.call("cyl", "lw.copper", Vector3(-26.6, 0.20, -3.15), 0.19, 0.40, 12, true)
	k.call("cyl", "lw.slurry", Vector3(-26.6, 0.41, -3.15), 0.16, 0.02, 12, false)
	k.call("bx",  "lw.oak",        Vector3(-25.2, 0.08, -1.6), Vector3(1.30, 0.16, 1.00), true)
	Parts.faceted_ore_boulder(z, Vector3(-25.45, 0.34, -1.62), Vector3(0.32, 0.24, 0.28), m_cl_gw, lmask, 21, Vector3(0.2, 0.5, 0.1))
	Parts.faceted_ore_boulder(z, Vector3(-24.88, 0.32, -1.52), Vector3(0.28, 0.22, 0.26), m_po_gw, lmask, 22, Vector3(-0.1, 1.2, 0.2))
	Parts.faceted_ore_boulder(z, Vector3(-25.15, 0.26, -1.88), Vector3(0.18, 0.14, 0.18), m_os_gw, lmask, 23, Vector3(0.3, 0.4, -0.2))
	# Scattered raw potch chipping debris & dust sweep beside the ore pallet
	for ch_p: Array in [[Vector3(-24.3, 0.05, -2.05), 0.09, 31], [Vector3(-24.5, 0.04, -1.12), 0.07, 32], [Vector3(-25.9, 0.05, -2.18), 0.08, 33]]:
		var csc: float = float(ch_p[1])
		Parts.faceted_ore_boulder(z, ch_p[0] as Vector3, Vector3(csc, csc * 0.6, csc), m_po_gw, lmask, int(ch_p[2]), Vector3(0.2, 0.7, 0.1))
	k.call("cyl", "lw.oak",        Vector3(-21.8, 0.42, -1.0), 0.34, 0.84, 12, true)
	k.call("cyl", "lw.pane.raw",   Vector3(-21.8, 0.86, -1.0), 0.28, 0.06, 12, false)
	# Sculpted four-legged turned-birch lapidary work stool with bronze footrest ring & whetstone (replaces dark cube in Shot 13!)
	k.call("cyl", "lw.birch",      Vector3(-26.2, 0.54, -5.8), 0.24, 0.06, 14, true)
	k.call("cyl", "lw.bronze.d",   Vector3(-26.2, 0.22, -5.8), 0.19, 0.03, 14, false)
	for sl_x: float in [-0.15, 0.15]:
		for sl_z: float in [-0.15, 0.15]:
			k.call("cyl", "lw.walnut", Vector3(-26.2 + sl_x, 0.26, -5.8 + sl_z), 0.032, 0.52, 8, false)
	k.call("bx",  "lw.stone.d",    Vector3(-25.6, 0.09, -5.9), Vector3(0.36, 0.18, 0.22), false)
	k.call("bx",  "lw.pane.raw",   Vector3(-25.6, 0.20, -5.9), Vector3(0.24, 0.04, 0.16), false)
	# Open-framed cedar A-frame opalescent sea-glass trestle helper (NO blown-out matte white drywall sheets!)
	var m_ced_gw: Material = mats_gw.call("mat", "lw.cedar") as Material
	var m_oak_gw: Material = mats_gw.call("mat", "lw.oak") as Material
	var m_pane_gw: Material = mats_gw.call("mat", "lw.pane.raw") as Material
	var add_glass_trestle := func(tp: Vector3, yaw_t: float, len_t: float) -> void:
		var tr := Node3D.new(); tr.position = tp; tr.rotation.y = yaw_t; z.add_child(tr)
		var mk_b := func(mat: Material, p_l: Vector3, sz_l: Vector3, rot_l := Vector3.ZERO, cast_s := true) -> void:
			var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz_l
			mi.mesh = bm; mi.position = p_l; mi.rotation = rot_l; mi.layers = lmask
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_s else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			tr.add_child(mi)
		mk_b.call(m_oak_gw, Vector3(0.0, 0.06, 0.0), Vector3(len_t, 0.12, 0.78))
		mk_b.call(m_ced_gw, Vector3(0.0, 1.36, 0.0), Vector3(len_t - 0.06, 0.08, 0.10))
		for ex: float in [-len_t * 0.42, len_t * 0.42]:
			mk_b.call(m_ced_gw, Vector3(ex, 0.72,  0.19), Vector3(0.09, 1.34, 0.09), Vector3(-0.20, 0.0, 0.0))
			mk_b.call(m_ced_gw, Vector3(ex, 0.72, -0.19), Vector3(0.09, 1.34, 0.09), Vector3( 0.20, 0.0, 0.0))
			mk_b.call(m_oak_gw, Vector3(ex, 0.50,  0.00), Vector3(0.07, 0.07, 0.54))
		# Framed opalescent sea-glass moonglass panes with cedar divider battens on both faces!
		for sgn_p: float in [-1.0, 1.0]:
			mk_b.call(m_pane_gw, Vector3(0.0, 0.74, sgn_p * 0.24), Vector3(len_t * 0.84, 1.12, 0.04), Vector3(-sgn_p * 0.19, 0.0, 0.0), false)
			mk_b.call(m_ced_gw,  Vector3(0.0, 0.20, sgn_p * 0.34), Vector3(len_t * 0.90, 0.06, 0.06))
			mk_b.call(m_ced_gw,  Vector3(0.0, 0.74, sgn_p * 0.27), Vector3(0.05, 1.12, 0.03), Vector3(-sgn_p * 0.19, 0.0, 0.0), false)
		var tsb := StaticBody3D.new(); var tcs := CollisionShape3D.new(); var tbs := BoxShape3D.new()
		tbs.size = Vector3(len_t + 0.06, 1.44, 0.82); tcs.shape = tbs; tcs.position = Vector3(0.0, 0.72, 0.0)
		tsb.add_child(tcs); tr.add_child(tsb)

	# Open A-frame raw sliced-moonglass drying trestle in South-West Vestibule corner (-32.0, 0.0, -0.3)
	add_glass_trestle.call(Vector3(-32.0, 0.0, -0.3), PI * 0.5, 1.30)
	k.call("bx", "lw.oak",        Vector3(-20.4, 0.38, -5.8), Vector3(1.24, 0.76, 0.94), true)
	k.call("bx", "lw.celadon",    Vector3(-20.4, 0.86, -5.8), Vector3(0.92, 0.20, 0.68), false)

	# ---- 4. ALL FOUR ANIMATED WORKSHOP GLAZIER HERO STATIONS + GROUNDED WORKING CLUTTER!
	var lap_rig := Parts.rig_opal_lens_lapidary(k, z, Vector3(-28.0, 0.00, -4.2), 0.20, lmask)

	# (B) Cullet Glassblowing Gloryhole Rig + Grated Fiery Brick Annealing Arch + Full Brick Chimney Hood (-28.2, -10.5)!
	var gl_rig := Parts.rig_cullet_gloryhole(k, z, Vector3(-28.2, 0.00, -10.5), PI * 0.5, lmask)
	k.call("bx", "lw.kiln.brick", Vector3(-32.5, 1.45, -10.5), Vector3(2.20, 2.90, 4.60), true)
	# Warm smoked dressed-stone chimney breast cornice (replaces stark white horizontal strip in Shot 12!)
	k.call("bx", "lw.stone.d",    Vector3(-32.5, 3.15, -10.5), Vector3(2.36, 0.52, 4.76), false)
	k.call("bx", "lw.bronze.d",   Vector3(-32.5, 3.46, -10.5), Vector3(2.44, 0.08, 4.86), false)
	k.call("bx", "lw.kiln.brick", Vector3(-32.5, 5.30, -10.5), Vector3(1.55, 3.60, 2.20), false)
	# Soot-darkened firebrick hearth apron & ash-dust sweep beneath Gloryhole foundry floor (bottoms sunk distinctly below y=0 -> 0 coplanar!)
	k.call("bx", "lw.kiln.brick", Vector3(-28.1,  0.004, -10.5), Vector3(4.80, 0.048, 4.40), false)
	k.call("bx", "lw.scree",      Vector3(-25.8, -0.008, -10.5), Vector3(1.90, 0.048, 3.20), false)
	# Deep orange-red coal fireboxes behind forged-iron oven grate bars (ZERO flat blown-out white squares in 12!)
	for az: float in [-11.8, -10.5, -9.2]:
		k.call("bx", "lw.brazier.coal", Vector3(-31.36, 1.25, az), Vector3(0.08, 0.68, 0.72), false)
		k.call("bx", "lw.iron",         Vector3(-31.32, 1.66, az), Vector3(0.14, 0.10, 0.86), false)
		k.call("bx", "lw.iron",         Vector3(-31.32, 0.90, az), Vector3(0.14, 0.08, 0.86), false)
		for gz_f: float in [-0.20, 0.0, 0.20]:
			k.call("bx", "lw.iron", Vector3(-31.30, 1.25, az + gz_f), Vector3(0.04, 0.68, 0.04), false)
	# Glowing forge hearth ember tray + FULL-LEGGED iron blowpipe/pontil rack + shattered cullet piles + water-quench trough!
	k.call("bx",  "lw.basalt.d",    Vector3(-27.2, 0.05, -10.5), Vector3(0.90, 0.10, 1.40), false)
	k.call("bx",  "lw.brazier.coal",Vector3(-27.2, 0.11, -10.5), Vector3(0.58, 0.03, 0.88), false)
	# Rich Gloryhole mid-floor foundry clutter: iron cullet crucible bin, overflowing shattered glass cullet heaps, brass tongs/calipers stand & annealing tray (Shot 12!)
	k.call("bx",  "lw.iron",        Vector3(-25.3, 0.30, -10.9), Vector3(0.86, 0.60, 0.68), true)
	k.call("bx",  "lw.pane.raw",    Vector3(-25.3, 0.63, -10.9), Vector3(0.72, 0.08, 0.54), false)
	# Glistening shattered sea-glass & emerald-amber cullet shard heaps spilled around the crucible bin & furnace apron!
	var m_cul_g := Parts._std_mat(Color(0.28, 0.68, 0.62), 0.06, 0.45, Color(0.14, 0.36, 0.34), 0.16)
	var m_cul_a := Parts._std_mat(Color(0.74, 0.44, 0.12), 0.06, 0.40, Color(0.32, 0.16, 0.03), 0.14)
	for cul_s: Array in [
		[Vector3(-24.75, 0.06, -11.35), 0.13, m_cul_g, 51], [Vector3(-24.55, 0.05, -11.15), 0.10, m_cul_a, 52],
		[Vector3(-25.85, 0.06, -11.42), 0.11, m_cul_g, 53], [Vector3(-25.10, 0.68, -10.85), 0.14, m_cul_g, 54],
		[Vector3(-25.48, 0.67, -10.95), 0.12, m_cul_a, 55], [Vector3(-23.85, 0.05, -10.25), 0.10, m_cul_g, 56],
		[Vector3(-22.40, 0.05, -10.80), 0.09, m_cul_a, 57], [Vector3(-21.65, 0.05,  -9.85), 0.11, m_cul_g, 58],
	]:
		var csz: float = float(cul_s[1])
		Parts.faceted_ore_boulder(z, cul_s[0] as Vector3, Vector3(csz, csz * 0.65, csz), cul_s[2] as Material, lmask, int(cul_s[3]), Vector3(0.2, float(cul_s[3]), 0.1))
	k.call("cyl", "lw.iron",        Vector3(-24.3, 0.48,  -9.7), 0.16, 0.96, 10, true)
	k.call("cyl", "lw.brass",       Vector3(-24.3, 0.98,  -9.7), 0.22, 0.06, 10, false)
	k.call("bx",  "lw.iron",        Vector3(-24.3, 0.58,  -9.58), Vector3(0.04, 0.78, 0.04), false)
	k.call("bx",  "lw.brass",       Vector3(-24.42, 0.58, -9.82), Vector3(0.04, 0.74, 0.04), false)
	k.call("bx",  "lw.basalt.d",    Vector3(-23.2, 0.32, -11.4), Vector3(1.10, 0.64, 0.74), true)
	k.call("bx",  "lw.brazier.coal",Vector3(-23.2, 0.66, -11.4), Vector3(0.86, 0.04, 0.52), false)
	for rx_bp: float in [-26.22, -25.38]:
		k.call("bx", "lw.iron", Vector3(rx_bp, 0.48, -8.0), Vector3(0.08, 0.96, 0.44), true)
	k.call("bx",  "lw.iron",      Vector3(-25.8, 0.92, -8.0), Vector3(0.96, 0.08, 0.42), false)
	k.call("bx",  "lw.iron",      Vector3(-25.8, 0.32, -8.0), Vector3(0.96, 0.06, 0.38), false)
	for bpx: float in [-26.10, -25.80, -25.50]:
		k.call("cyl", "lw.brass", Vector3(bpx, 0.92, -8.0), 0.026, 1.82, 8, false)
	# Raw silica sand, teal cullet glass & ash barrels + stone water-quench trough + raw potch block pallet!
	for cb: Array in [[-24.2, -8.1, "lw.slurry"], [-23.2, -8.2, "lw.pane.raw"], [-29.6, -12.9, "lw.basalt.d"], [-18.4, -12.8, "lw.slurry"]]:
		k.call("cyl", "lw.oak",  Vector3(float(cb[0]), 0.44, float(cb[1])), 0.36, 0.88, 12, true)
		k.call("cyl", str(cb[2]),Vector3(float(cb[0]), 0.90, float(cb[1])), 0.31, 0.06, 12, false)
	k.call("bx",  "lw.basalt.d",  Vector3(-25.6, 0.36, -12.7), Vector3(1.18, 0.72, 0.68), true)
	k.call("bx",  "lw.slurry",    Vector3(-25.6, 0.73, -12.7), Vector3(0.98, 0.04, 0.50), false)
	# Raw Band-1 Potch boulders awaiting gang-sawing on an oak pallet between Gang-Saw & Gloryhole (collided envelope -> LookAudit insides=0!)
	k.call("bx",  "lw.oak",       Vector3(-19.8, 0.08, -9.2), Vector3(1.30, 0.16, 1.05), true)
	var pal_sb := StaticBody3D.new(); var pal_cs := CollisionShape3D.new(); var pal_bs := BoxShape3D.new()
	pal_bs.size = Vector3(1.42, 0.72, 1.16); pal_cs.shape = pal_bs; pal_cs.position = Vector3(-19.8, 0.36, -9.2)
	pal_sb.add_child(pal_cs); z.add_child(pal_sb)
	Parts.faceted_ore_boulder(z, Vector3(-20.0, 0.36, -9.12), Vector3(0.32, 0.25, 0.28), m_cl_gw, lmask, 24, Vector3(0.1, 0.4, -0.2))
	Parts.faceted_ore_boulder(z, Vector3(-19.42, 0.32, -9.28), Vector3(0.28, 0.22, 0.26), m_po_gw, lmask, 25, Vector3(-0.2, 1.1, 0.1))
	Parts.faceted_ore_boulder(z, Vector3(-19.55, 0.46, -9.18), Vector3(0.16, 0.12, 0.16), m_os_gw, lmask, 26, Vector3(0.3, 0.2, 0.4))
	# Open-framed cedar A-frame opalescent sea-glass trestle between Gloryhole & Gang-Saw (-21.4, 0.0, -12.8)
	add_glass_trestle.call(Vector3(-21.4, 0.0, -12.8), 0.0, 1.48)
	Parts.desk(k, Vector3(-11.6, 0.00, -12.4), 2.40, 0.88, true)
	Parts.sculpted_jar(k, Vector3(-11.6, 0.83, -12.9), 0.34, 0.14, "lw.celadon", "lw.brass", false)
	k.call("bx",  "lw.pane.raw",  Vector3(-11.6, 0.92, -11.9), Vector3(0.42, 0.14, 0.48), false)

	# (C) Potch Moonglass Wet Gang-Saw Rig (x = -16.0, z = -10.5) — OBJECT MET THREE TIMES #1!
	var gs_rig := Parts.rig_potch_wet_gangsaw(k, z, Vector3(-16.0, 0.00, -10.5), 0.0, lmask)
	# WET WORKSHOP RUNOFF: Iron slotted drainage grate channel + glossy wet milky-silica slurry puddles + overflow catch bucket + leaning squeegee (kills bone-dry floor under active wet saw in Shot 12!)
	k.call("bx", "lw.slurry",     Vector3(-12.40, 0.012, -10.5), Vector3(4.0, 0.022, 0.56), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.40, 0.028, -10.82),Vector3(4.0, 0.030, 0.08), false)
	k.call("bx", "lw.rail.steel", Vector3(-12.40, 0.028, -10.18),Vector3(4.0, 0.030, 0.08), false)
	for gr_i in 10:
		k.call("bx", "lw.iron", Vector3(-14.20 + float(gr_i) * 0.40, 0.026, -10.5), Vector3(0.06, 0.018, 0.56), false)
	var pud_sh := Shader.new()
	pud_sh.code = "shader_type spatial;\nrender_mode blend_mix, depth_draw_never;\nvoid fragment() {\n\tvec2 p = UV * 2.0 - 1.0;\n\tfloat a = atan(p.y, p.x);\n\tfloat wob = 0.14 * sin(a * 3.0 + 0.7) + 0.08 * cos(a * 5.0 - 1.2) + 0.05 * sin(a * 7.0);\n\tfloat r = length(p) + wob;\n\tfloat edge = smoothstep(0.96, 0.24, r);\n\tfloat core = smoothstep(0.66, 0.08, r);\n\tfloat grain = 0.5 + 0.5 * sin(p.x * 19.0 + p.y * 13.0) * cos(p.y * 17.0 - p.x * 11.0);\n\tvec3 dark_wet = vec3(0.04, 0.06, 0.08);\n\tvec3 milky_rim = vec3(0.16, 0.22, 0.25);\n\tALBEDO = mix(dark_wet, milky_rim, core * 0.34);\n\tROUGHNESS = 0.16 + grain * 0.10;\n\tMETALLIC = 0.12;\n\tCLEARCOAT = 0.42;\n\tCLEARCOAT_ROUGHNESS = 0.14;\n\tALPHA = edge * 0.44;\n}\n"
	var m_puddle := ShaderMaterial.new()
	m_puddle.shader = pud_sh
	var pud_specs := [
		[Vector3(-16.1, 0.008, -9.20), 2.30, 1.55, 0.22],
		[Vector3(-17.6, 0.013, -9.95), 1.75, 1.85, -0.45],
		[Vector3(-15.2, 0.018, -11.95), 1.95, 1.45, 0.60],
		[Vector3(-13.9, 0.023, -9.70), 1.55, 1.20, -0.18],
	]
	for pud: Array in pud_specs:
		var pm := MeshInstance3D.new(); var ppm := PlaneMesh.new()
		ppm.size = Vector2(float(pud[1]), float(pud[2]))
		pm.mesh = ppm; pm.position = pud[0] as Vector3; pm.rotation.y = float(pud[3])
		pm.material_override = m_puddle; pm.layers = lmask; pm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		z.add_child(pm)
	# Overflow wooden slurry catch-bucket & leaning timber squeegee beside the wet gang-saw!
	k.call("cyl", "lw.oak",    Vector3(-17.95, 0.22, -9.25), 0.22, 0.44, 12, true)
	k.call("cyl", "lw.slurry", Vector3(-17.95, 0.45, -9.25), 0.19, 0.02, 12, false)
	var sq_h := MeshInstance3D.new(); var sq_cm := CylinderMesh.new(); sq_cm.top_radius = 0.02; sq_cm.bottom_radius = 0.02; sq_cm.height = 1.32; sq_cm.radial_segments = 8
	sq_h.mesh = sq_cm; sq_h.position = Vector3(-17.42, 0.62, -9.52); sq_h.rotation = Vector3(0.18, 0.0, -0.24)
	sq_h.material_override = m_oak_gw; sq_h.layers = lmask; z.add_child(sq_h)
	k.call("bx", "lw.walnut",  Vector3(-17.26, 0.05, -9.40), Vector3(0.10, 0.09, 0.46), false)

	# DENSELY STOCKED SILVERING ALCOVE WORKBENCH, TWO-TIER SHELVES & WALL SCONCES (rich craft density in Shots 12 & 14!)
	Parts.desk(k, Vector3(-24.4, 0.00, -20.6), 3.80, 0.96, false)
	k.call("bx",  "lw.slate",      Vector3(-25.3, 0.88, -20.6), Vector3(0.96, 0.06, 0.64), false)
	k.call("bx",  "lw.pane.raw",   Vector3(-25.3, 0.93, -20.6), Vector3(0.78, 0.03, 0.50), false)
	for vi_s in 6:
		var sx_d := -24.45 + float(vi_s) * 0.34
		var m_sd: String = ["lw.brass", "lw.celadon", "lw.copper", "lw.celadon", "lw.linen", "lw.order.blue"][vi_s]
		Parts.sculpted_jar(k, Vector3(sx_d, 0.83, -20.42 - float(vi_s % 2) * 0.24), 0.28 + float(vi_s % 3) * 0.06, 0.10, m_sd, "lw.brass", false)
	# Two-tier bracketed oak silvering shelves densely packed with 10 varied reagent jars, gilt frames, oxide canisters & glass squares!
	for sy_a: float in [1.86, 2.58]:
		k.call("bx",  "lw.walnut", Vector3(-24.4, sy_a, -21.46), Vector3(3.70, 0.09, 0.34), false)
		for bx_sh: float in [-25.8, -24.4, -23.0]:
			k.call("bx", "lw.walnut", Vector3(bx_sh, sy_a - 0.14, -21.50), Vector3(0.11, 0.24, 0.28), false)
			k.call("bx", "lw.brass",  Vector3(bx_sh, sy_a - 0.08, -21.38), Vector3(0.12, 0.06, 0.06), false)
		for si_a in 10:
			var ax_s := -25.95 + float(si_a) * 0.345
			var m_as: String = ["lw.celadon", "lw.brass", "lw.pane.raw", "lw.copper", "lw.order.blue", "lw.gilt"][(si_a + int(sy_a * 2.0)) % 6]
			if si_a % 3 == 2:
				k.call("bx",  m_as, Vector3(ax_s, sy_a + 0.17, -21.44), Vector3(0.24, 0.24, 0.18), false)
			else:
				Parts.sculpted_jar(k, Vector3(ax_s, sy_a + 0.04, -21.44), 0.26 + float(si_a % 3) * 0.05, 0.09, m_as, "lw.brass", false)
	Parts.caged_lantern(z, Vector3(-25.8, 3.35, -21.30), lmask, "lw.lamp.amber", Vector3(0, 0, -1))
	Parts.caged_lantern(z, Vector3(-22.4, 3.35, -21.30), lmask, "lw.lamp.amber", Vector3(0, 0, -1))
	# Grounded silvering-salt barrels, spare octagonal gilt mirror frame & celadon carboy crate on left foreground floor!
	k.call("cyl", "lw.oak",        Vector3(-23.6, 0.44, -18.4), 0.34, 0.88, 12, true)
	k.call("cyl", "lw.slurry",     Vector3(-23.6, 0.90, -18.4), 0.29, 0.05, 12, false)
	k.call("bx",  "lw.oak",        Vector3(-24.8, 0.34, -17.6), Vector3(1.12, 0.68, 0.82), true)
	k.call("bx",  "lw.gilt",       Vector3(-24.8, 0.76, -17.6), Vector3(0.84, 0.14, 0.56), false)
	k.call("bx",  "lw.oak",        Vector3(-24.4, 0.42, -15.8), Vector3(1.55, 0.84, 1.15), true)
	k.call("bx",  "lw.celadon",    Vector3(-24.4, 0.90, -15.8), Vector3(1.30, 0.14, 0.88), false)
	Parts.desk(k, Vector3(-32.2, 0.00, -18.8), 4.20, 1.10, true)
	k.call("bx",  "lw.slate",      Vector3(-32.2, 0.90, -19.6), Vector3(0.82, 0.08, 1.18), false)
	k.call("bx",  "lw.pane.raw",   Vector3(-32.2, 0.95, -19.6), Vector3(0.68, 0.03, 0.98), false)
	Parts.sculpted_jar(k, Vector3(-32.2, 0.83, -17.6), 0.42, 0.20, "lw.celadon", "lw.brass", false)
	k.call("cyl", "lw.oak",        Vector3(-31.4, 0.48, -15.8), 0.36, 0.96, 12, true)
	Parts.sculpted_jar(k, Vector3(-30.3, 0.00, -16.1), 0.76, 0.26, "lw.celadon", "lw.brass", true)
	# Leaning framed opalescent sea-glass mirror blanks drying against North-West Mirror Hall wall (NO blown-out white drywall!)
	for mx_b: float in [-28.2, -26.8]:
		k.call("bx", "lw.walnut",     Vector3(mx_b, 0.92, -21.26), Vector3(1.16, 1.76, 0.12), true)
		k.call("bx", "lw.pane.raw",   Vector3(mx_b, 0.92, -21.18), Vector3(0.96, 1.54, 0.04), false)
	Parts.desk(k, Vector3(-12.0, 0.00, -16.2), 2.80, 0.90, true)
	for sz_s: float in [-17.0, -16.2, -15.4]:
		Parts.sculpted_jar(k, Vector3(-12.0, 0.83, sz_s), 0.36, 0.14, "lw.celadon", "lw.brass", false)

	# (D) Seeing-Mirror Silvering Tilt Rig (x = -19.0, z = -18.2) — CROSS-ZONE LINK #3!
	# Sculpted Riveted-Bronze & Brass Ceiling Heliostat Optical Collector Chute seated inside a dressed-stone sky-well shaft sleeve!
	k.call("cyl", "lw.stone.d",     Vector3(-19.0, 7.12, -18.2), 0.92, 0.24, 16, false)
	k.call("cyl", "lw.gilt",        Vector3(-19.0, 6.96, -18.2), 0.62, 0.12, 16, false)
	k.call("cyl", "lw.bronze.d",    Vector3(-19.0, 5.42, -18.2), 0.28, 3.52, 16, false)
	for hz_c: float in [4.15, 5.20, 6.25]:
		k.call("cyl", "lw.brass",   Vector3(-19.0, hz_c, -18.2), 0.34, 0.10, 16, false)
	# Flared bronze & gilt optical condenser bell (y = 3.24..3.72 m) with glowing sunlit crystal sky-aperture lens inside its mouth!
	k.call("cyl", "lw.bronze.d",    Vector3(-19.0, 3.54, -18.2), 0.38, 0.34, 16, false)
	k.call("cyl", "lw.gilt",        Vector3(-19.0, 3.32, -18.2), 0.44, 0.12, 16, false)
	k.call("cyl", "lw.lamp.white",  Vector3(-19.0, 3.27, -18.2), 0.32, 0.05, 16, false)
	# Four forged-iron ceiling stabilizer tie-rods anchoring the optical condenser bell solidly to the timber trusses
	var mats_ch_gw: RefCounted = z.get("mats")
	var m_ir_gw: Material = mats_ch_gw.call("mat", "lw.iron") as Material
	for ti_h in 4:
		var ha := float(ti_h) * TAU * 0.25 + PI * 0.25
		var rod := CylinderMesh.new(); rod.top_radius = 0.022; rod.bottom_radius = 0.022; rod.height = 3.90; rod.radial_segments = 8
		Parts._add_m(z, rod, m_ir_gw, Vector3(-19.0 + cos(ha) * 0.72, 5.38, -18.2 + sin(ha) * 0.72), Vector3(sin(ha) * 0.24, 0.0, -cos(ha) * 0.24), lmask, false)
	var mir_rig := Parts.rig_seeing_mirror_tilt(k, z, Vector3(-19.0, 0.00, -18.2), 0.0, lmask)

	var beam_m := Node3D.new()
	beam_m.name = "SeeingMirrorSunbeam"
	var p_sky := Vector3(-19.0, 3.26, -18.2)
	var p_mir := Vector3(-19.0, 1.48, -18.24)
	var p_adit := Vector3(-19.0, 0.40, -30.6)

	var in_sh := Shader.new()
	in_sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(1.0, 0.96, 0.84, 1.0);\nuniform float strength = 0.16;\nvoid fragment() {\n\tfloat facing = abs(dot(normalize(NORMAL), normalize(VIEW)));\n\tfloat core = pow(facing, 3.8);\n\tfloat along = smoothstep(0.0, 0.10, UV.y) * smoothstep(1.0, 0.88, UV.y);\n\tALBEDO = tint.rgb * core * along * strength;\n}\n"

	var in_n := Node3D.new()
	in_n.position = (p_sky + p_mir) * 0.5
	beam_m.add_child(in_n)
	for li_in in 2:
		var im := MeshInstance3D.new()
		var icm := CylinderMesh.new()
		icm.top_radius = 0.16 if li_in == 0 else 0.24
		icm.bottom_radius = 0.14 if li_in == 0 else 0.22
		icm.height = p_sky.distance_to(p_mir)
		icm.radial_segments = 20; icm.rings = 1; icm.cap_top = false; icm.cap_bottom = false
		im.mesh = icm
		var imat := ShaderMaterial.new()
		imat.shader = in_sh
		imat.set_shader_parameter("strength", 0.16 if li_in == 0 else 0.05)
		im.material_override = imat; im.layers = lmask
		im.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		in_n.add_child(im)

	var flare := MeshInstance3D.new()
	var fsm := SphereMesh.new(); fsm.radius = 0.14; fsm.height = 0.28; fsm.radial_segments = 14; fsm.rings = 8
	flare.mesh = fsm; flare.position = Vector3(-19.0, 1.48, -18.24)
	var fl_sh := Shader.new()
	fl_sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(1.0, 0.98, 0.90, 1.0);\nvoid fragment() {\n\tfloat f = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 3.4);\n\tALBEDO = tint.rgb * f * 0.42;\n}\n"
	var flmat := ShaderMaterial.new(); flmat.shader = fl_sh
	flare.material_override = flmat; flare.layers = lmask
	flare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam_m.add_child(flare)

	# Delicate feathered reflected optical sunbeam bouncing softly off the tilted silvered mirror face straight through the Adit portal!
	var p_out0 := Vector3(-19.0, 1.48, -18.26)
	var out_n := Node3D.new()
	out_n.look_at_from_position((p_out0 + p_adit) * 0.5, p_adit, Vector3.UP)
	beam_m.add_child(out_n)
	var shaft_sh := Shader.new()
	shaft_sh.code = "shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;\nuniform vec4 tint : source_color = vec4(0.94, 0.98, 1.0, 1.0);\nuniform float strength = 0.11;\nvoid fragment() {\n\tfloat facing = abs(dot(normalize(NORMAL), normalize(VIEW)));\n\tfloat core = pow(facing, 6.4);\n\tfloat along = smoothstep(0.0, 0.08, UV.y) * smoothstep(1.0, 0.30, UV.y);\n\tALBEDO = tint.rgb * core * along * strength;\n}\n"
	for li_out in 2:
		var om := MeshInstance3D.new()
		var ocm := CylinderMesh.new()
		ocm.bottom_radius = 0.16 if li_out == 0 else 0.30
		ocm.top_radius = 0.38 if li_out == 0 else 0.62
		ocm.height = p_out0.distance_to(p_adit)
		ocm.radial_segments = 24; ocm.rings = 1; ocm.cap_top = false; ocm.cap_bottom = false
		om.mesh = ocm
		om.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
		var omat := ShaderMaterial.new()
		omat.shader = shaft_sh
		omat.set_shader_parameter("strength", 0.11 if li_out == 0 else 0.032)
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

	# ---- 5. Blazing Molten Gloryhole Orange & Focused Seeing-Mirror Adit SpotLight3D (EXACTLY 4 lamps in Zone VI!)
	var gw_l1: OmniLight3D = z.call("lamp", Vector3(-26.4, 2.4, -10.5), Color(1.00, 0.46, 0.12), 25.0, 28.0, true)
	z.call("lights_too", gw_l1, ["count_wall_temple"])
	z.call("lamp", Vector3(-18.5, 4.6, -15.5), Color(1.00, 0.72, 0.36), 11.5, 25.0, false)
	z.call("lamp", Vector3(-28.4, 2.8,  -4.0), Color(1.00, 0.62, 0.24),  9.2, 20.0, false)
	# Focused reflected sunlight SpotLight3D positioned just in front of the mirror aimed strictly through the Adit collar & stone tunnel ribs!
	var mir_spot := SpotLight3D.new()
	mir_spot.name = "MirrorAditBeamSpot"
	mir_spot.position = Vector3(-19.0, 1.50, -19.15)
	mir_spot.look_at_from_position(mir_spot.position, Vector3(-19.0, 0.45, -29.0), Vector3.UP)
	mir_spot.light_color = Color(0.95, 0.98, 1.00)
	mir_spot.light_energy = 1.6
	mir_spot.spot_range = 28.0
	mir_spot.spot_attenuation = 0.38
	mir_spot.spot_angle = 26.0
	mir_spot.spot_angle_attenuation = 1.25
	mir_spot.shadow_enabled = false
	mir_spot.light_cull_mask = lmask | (1 << 19)
	z.add_child(mir_spot)
	z.call("lights_too", mir_spot, ["potch_vein_gallery"])
	z.set_meta("mirror_light", mir_spot)
	# AMBER craft Lamp-Code lanterns suspended at prominent workshop height + GREEN way-lamp above the North Adit mouth!
	Parts.lamp_code_lantern(z, Vector3(-24.0, 4.65,  -3.5), 7.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(-22.0, 4.75, -10.5), 7.18, "amber")
	Parts.lamp_code_lantern(z, Vector3(-19.0, 4.45, -20.8), 7.18, "green")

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
