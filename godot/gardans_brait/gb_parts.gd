extends RefCounted
## BESPOKE SCULPTED ARCHITECTURAL, ASTRONOMICAL & BOTANICAL PROPS FOR GĀRDANS-BRĀIT (2026-12-30).
## Zero plain boxes: smooth lathe apricot/citrus trees, rotating copper prayer wheels,
## suspended 14 m Brass Meridian Ring, live Station-tracking Astrolabe, Water-Mirror Dish,
## pivoting Bronze Water-Weir Gate, Hammered-Bronze Parabolic Acoustic Baffle,
## Sub-Megalith Copper-Ceramic Inductive Roots, Xanadu Tea Samovar, and pure numeric degree plaques.
## INVARIANT: kit.cyl() is ALWAYS vertical Y-axis (horizontal bars/rods use kit.bx or oriented MeshInstance3D).

const MeshyProp := preload("res://xanadu/xa_meshy_prop.gd")

## Pure numeric/azimuth brass plaque (ONLY degree numbers "0", "90", "180", "270" or numerals — ZERO English prose!).
static func num_plaque(parent: Node3D, pos: Vector3, rot_deg: Vector3, txt: String, layer_mask: int, fg := Color(0.98, 0.88, 0.46), scale_k := 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation_degrees = rot_deg
	parent.add_child(root)
	var plate := MeshInstance3D.new()
	var pm := BoxMesh.new()
	var pw := (0.24 + 0.13 * float(txt.length())) * scale_k
	var ph := 0.24 * scale_k
	pm.size = Vector3(pw, ph, 0.028)
	plate.mesh = pm
	plate.layers = layer_mask
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.10, 0.12, 0.14)
	sm.metallic = 0.55
	sm.roughness = 0.40
	plate.material_override = sm
	root.add_child(plate)
	var rim := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(pw + 0.04, ph + 0.04, 0.018)
	rim.mesh = rm
	rim.position = Vector3(0.0, 0.0, -0.008)
	rim.layers = layer_mask
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.84, 0.64, 0.24)
	rmat.metallic = 0.85
	rmat.roughness = 0.28
	rim.material_override = rmat
	root.add_child(rim)
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = Vector3(0.0, 0.0, 0.020)
	lbl.pixel_size = 0.0040 * scale_k
	lbl.font_size = 42
	lbl.outline_size = 5
	lbl.modulate = fg
	lbl.outline_modulate = Color(0.05, 0.04, 0.03)
	lbl.shaded = false
	lbl.layers = layer_mask
	root.add_child(lbl)
	return root


## Sculpted Blossoming Apricot or Golden Citrus Orchard Tree (clean flared trunk crotch, ZERO floating branch stubs, lush blossoms & fruit!).
static func apricot_tree(k: RefCounted, pos: Vector3, scale_k := 1.0, is_citrus := false) -> void:
	var trunk_prof: Array[Vector2] = [
		Vector2(0.34 * scale_k, 0.00),
		Vector2(0.24 * scale_k, 0.34 * scale_k),
		Vector2(0.18 * scale_k, 0.96 * scale_k),
		Vector2(0.16 * scale_k, 1.54 * scale_k),
		Vector2(0.26 * scale_k, 1.96 * scale_k),
		Vector2(0.18 * scale_k, 2.24 * scale_k),
	]
	k.call("lathe_at", "gb.bark", Vector2(pos.x, pos.z), trunk_prof, 12, pos.y)
	k.call("cyl", "gb.bark", pos + Vector3(0, 1.02 * scale_k, 0), 0.17 * scale_k, 1.90 * scale_k, 8, true)
	# Multi-tier asymmetric emerald & olive leafy canopy with visible golden apricots & soft blossoms!
	var leaf_m := "gb.leaf.d" if is_citrus else "gb.leaf"
	var fruit_m := "gb.citrus" if is_citrus else "gb.apricot"
	var domes := [
		[Vector3( 0.00, 2.75,  0.00), 1.38, 1.24, leaf_m],
		[Vector3( 0.94, 2.38,  0.32), 1.02, 0.92, "gb.leaf.d"],
		[Vector3(-0.90, 2.46, -0.34), 1.08, 0.96, "gb.leaf"],
		[Vector3( 0.30, 2.42, -0.88), 0.96, 0.88, "gb.leaf.d"],
		[Vector3(-0.34, 2.44,  0.86), 1.00, 0.90, "gb.leaf"],
		[Vector3( 0.44, 3.22,  0.22), 0.86, 0.84, "gb.leaf"],
		[Vector3(-0.42, 3.18, -0.26), 0.82, 0.82, "gb.leaf.d"],
		[Vector3( 0.04, 3.62,  0.02), 0.68, 0.68, "gb.leaf"],
	]
	for d: Array in domes:
		var off: Vector3 = (d[0] as Vector3) * scale_k
		var r: float = float(d[1]) * scale_k
		var h: float = float(d[2]) * scale_k
		var prof: Array[Vector2] = [
			Vector2(r * 0.24, 0.00), Vector2(r * 0.76, h * 0.18), Vector2(r * 1.00, h * 0.44),
			Vector2(r * 0.92, h * 0.70), Vector2(r * 0.64, h * 0.89), Vector2(r * 0.28, h * 0.97),
			Vector2(r * 0.05, h),
		]
		k.call("lathe_at", str(d[3]), Vector2(pos.x + off.x, pos.z + off.z), prof, 12, pos.y + off.y - h * 0.32)
	# Visible bright golden-orange apricots / citrus & clustered pink-white apricot blossoms dotting the sunlit outer crown!
	for fi in 12:
		var fa := float(fi) * TAU / 12.0 + 0.18
		var fr := (1.16 + 0.26 * float(fi % 2)) * scale_k
		var fy := (2.28 + 0.38 * float(fi % 3)) * scale_k
		var fp := pos + Vector3(cos(fa) * fr, fy, sin(fa) * fr)
		var fprof: Array[Vector2] = [
			Vector2(0.03 * scale_k, 0.0), Vector2(0.13 * scale_k, 0.09 * scale_k),
			Vector2(0.13 * scale_k, 0.18 * scale_k), Vector2(0.03 * scale_k, 0.24 * scale_k),
		]
		k.call("lathe_at", fruit_m, Vector2(fp.x, fp.z), fprof, 8, fp.y)
		if not is_citrus and fi % 2 == 0:
			var bp := pos + Vector3(cos(fa + 0.28) * (fr * 0.96), fy + 0.46 * scale_k, sin(fa + 0.28) * (fr * 0.96))
			var bprof: Array[Vector2] = [
				Vector2(0.05 * scale_k, 0.0), Vector2(0.28 * scale_k, 0.12 * scale_k),
				Vector2(0.22 * scale_k, 0.26 * scale_k), Vector2(0.04 * scale_k, 0.32 * scale_k),
			]
			k.call("lathe_at", "gb.blossom", Vector2(bp.x, bp.z), bprof, 8, bp.y)


## Harvest Basket heaped with Sun-Warmed Gārdans Apricots & Citrus (scalable for tabletop vs floor!).
static func harvest_basket(k: RefCounted, pos: Vector3, scale_k := 1.0) -> void:
	var b_prof: Array[Vector2] = [
		Vector2(0.26 * scale_k, 0.00), Vector2(0.34 * scale_k, 0.22 * scale_k),
		Vector2(0.40 * scale_k, 0.46 * scale_k), Vector2(0.36 * scale_k, 0.50 * scale_k),
	]
	k.call("lathe_at", "gb.reed", Vector2(pos.x, pos.z), b_prof, 14, pos.y)
	k.call("cyl", "gb.reed", pos + Vector3(0, 0.26 * scale_k, 0), 0.28 * scale_k, 0.42 * scale_k, 8, true)
	k.call("cyl", "gb.apricot", pos + Vector3(0, 0.50 * scale_k, 0), 0.32 * scale_k, 0.09 * scale_k, 12, false)
	for i in 5:
		var a := float(i) * TAU / 5.0
		var fp := pos + Vector3(cos(a) * 0.15 * scale_k, 0.54 * scale_k, sin(a) * 0.15 * scale_k)
		k.call("cyl", "gb.apricot" if i % 2 == 0 else "gb.citrus", fp, 0.08 * scale_k, 0.10 * scale_k, 8, false)


## Zone-Authentic Non-Shadow-Casting Pendant Fixtures ("palace" lotus lantern | "iron" rustic forge cage | "acoustic" brass ring chandelier!).
static func hanging_lamp(z: Node3D, pos: Vector3, ceil_y: float, glow_mat := "gb.glow.fire", style := "palace") -> void:
	var mats_ref: RefCounted = z.get("mats")
	var lmask := int(z.call("layers"))
	var root := Node3D.new()
	root.name = "HangingLamp_" + style
	root.position = pos
	z.add_child(root)
	var add_c := func(mkey: String, off: Vector3, r_top: float, r_bot: float, h: float, segs := 12) -> void:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h; cm.radial_segments = segs
		mi.mesh = cm; mi.position = off; mi.layers = lmask
		mi.material_override = mats_ref.call("mat", mkey) as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	var rod_h := maxf(0.25, ceil_y - (pos.y + 0.36))
	if style == "iron":
		# Rustic wrought-iron cage lantern for Weir Gatehouse, Honey-Milk Dairy & Resonator Crypt!
		add_c.call("gb.iron", Vector3(0.0, 0.34 + rod_h * 0.5, 0.0), 0.022, 0.022, rod_h, 8)
		add_c.call("gb.iron", Vector3(0.0, ceil_y - pos.y - 0.04, 0.0), 0.11, 0.12, 0.08, 10)
		add_c.call("gb.iron", Vector3(0.0, 0.24, 0.0), 0.07, 0.24, 0.14, 8)
		add_c.call(glow_mat,  Vector3(0.0, 0.00, 0.0), 0.14, 0.12, 0.30, 10)
		for ri in 6:
			var ra := float(ri) * TAU / 6.0
			add_c.call("gb.iron", Vector3(cos(ra) * 0.17, 0.0, sin(ra) * 0.17), 0.014, 0.014, 0.36, 6)
		add_c.call("gb.iron", Vector3(0.0, -0.19, 0.0), 0.20, 0.14, 0.06, 8)
	elif style == "acoustic":
		# Grand suspended brass concentric acoustic chandelier ring with 6 glowing tallow candles for Singers' Amphitheater!
		add_c.call("gb.bronze.d", Vector3(0.0, 0.32 + rod_h * 0.5, 0.0), 0.032, 0.032, rod_h, 8)
		add_c.call("gb.gilt",     Vector3(0.0, ceil_y - pos.y - 0.05, 0.0), 0.20, 0.22, 0.10, 12)
		var r_mi := MeshInstance3D.new()
		var tm := TorusMesh.new(); tm.inner_radius = 0.88; tm.outer_radius = 0.98; tm.rings = 28
		r_mi.mesh = tm; r_mi.layers = lmask; r_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		r_mi.material_override = mats_ref.call("mat", "gb.gilt") as Material
		root.add_child(r_mi)
		for ci in 6:
			var ca := float(ci) * TAU / 6.0
			var cx := cos(ca) * 0.93; var cz := sin(ca) * 0.93
			add_c.call("gb.bronze.d", Vector3(cx, 0.04, cz), 0.08, 0.06, 0.05, 10)
			add_c.call("gb.linen",    Vector3(cx, 0.16, cz), 0.032, 0.034, 0.20, 8)
			add_c.call(glow_mat,      Vector3(cx, 0.30, cz), 0.014, 0.032, 0.10, 8)
			var spoke := MeshInstance3D.new()
			var sbm := BoxMesh.new(); sbm.size = Vector3(0.92, 0.03, 0.03)
			spoke.mesh = sbm; spoke.position = Vector3(cos(ca) * 0.46, 0.0, sin(ca) * 0.46); spoke.rotation.y = -ca
			spoke.layers = lmask; spoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			spoke.material_override = mats_ref.call("mat", "gb.bronze") as Material
			root.add_child(spoke)
		add_c.call("gb.gilt", Vector3(0.0, 0.0, 0.0), 0.14, 0.10, 0.22, 12)
	else:
		# Classic pierced-brass Xanadu pendant lotus lantern
		add_c.call("gb.bronze.d", Vector3(0.0, 0.36 + rod_h * 0.5, 0.0), 0.030, 0.030, rod_h, 8)
		add_c.call("gb.gilt",     Vector3(0.0, ceil_y - pos.y - 0.05, 0.0), 0.16, 0.18, 0.10, 12)
		add_c.call("gb.bronze.d", Vector3(0.0, 0.34, 0.0), 0.06, 0.16, 0.16, 14)
		add_c.call("gb.bronze.d", Vector3(0.0, 0.22, 0.0), 0.16, 0.29, 0.10, 14)
		add_c.call("gb.gilt",     Vector3(0.0, 0.17, 0.0), 0.28, 0.28, 0.035, 14)
		add_c.call(glow_mat,      Vector3(0.0, 0.00, 0.0), 0.175, 0.165, 0.34, 14)
		for ri in 4:
			var ra := float(ri) * TAU * 0.25 + PI * 0.25
			add_c.call("gb.bronze.d", Vector3(cos(ra) * 0.19, 0.0, sin(ra) * 0.19), 0.017, 0.017, 0.37, 6)
		add_c.call("gb.bronze.d", Vector3(0.0, -0.20, 0.0), 0.24, 0.18, 0.07, 14)
		add_c.call("gb.gilt",     Vector3(0.0, -0.29, 0.0), 0.075, 0.055, 0.12, 10)
		add_c.call("gb.bronze.d", Vector3(0.0, -0.39, 0.0), 0.035, 0.012, 0.10, 8)


## Carved Travertine & Walnut Sanctuary Bench (solid backrest stiles + clean under-seat leg space!).
static func garden_bench(k: RefCounted, pos: Vector3, length := 2.8, facing_dir := "n") -> void:
	var along_x := (facing_dir == "n" or facing_dir == "s")
	var back_sgn := 1.0 if (facing_dir == "n" or facing_dir == "w") else -1.0
	if along_x:
		for sx: float in [-length * 0.42, length * 0.42]:
			k.call("bx", "gb.trav.d", pos + Vector3(sx, 0.23, 0), Vector3(0.24, 0.46, 0.62), true)
		k.call("bx", "gb.cedar",  pos + Vector3(0, 0.48, 0), Vector3(length, 0.08, 0.66), true)
		var bz := back_sgn * 0.28
		var back_z := back_sgn * 0.355
		k.call("bx", "gb.carv.w", pos + Vector3(0, 0.86, bz), Vector3(length, 0.42, 0.08), false)
		for px: float in [-length * 0.42, 0.0, length * 0.42]:
			k.call("bx", "gb.walnut", pos + Vector3(px, 0.68, back_z), Vector3(0.11, 0.82, 0.075), false)
			k.call("bx", "gb.walnut", pos + Vector3(px, 0.58, bz), Vector3(0.12, 0.14, 0.10), false)
	else:
		for sz: float in [-length * 0.42, length * 0.42]:
			k.call("bx", "gb.trav.d", pos + Vector3(0, 0.23, sz), Vector3(0.62, 0.46, 0.24), true)
		k.call("bx", "gb.cedar",  pos + Vector3(0, 0.48, 0), Vector3(0.66, 0.08, length), true)
		var bx := back_sgn * 0.28
		var back_x := back_sgn * 0.355
		k.call("bx", "gb.carv.w", pos + Vector3(bx, 0.86, 0), Vector3(0.08, 0.42, length), false)
		for pz: float in [-length * 0.42, 0.0, length * 0.42]:
			k.call("bx", "gb.walnut", pos + Vector3(back_x, 0.68, pz), Vector3(0.075, 0.82, 0.11), false)
			k.call("bx", "gb.walnut", pos + Vector3(bx, 0.58, pz), Vector3(0.10, 0.14, 0.12), false)


## Carved Grammarians' Writing Desk with Real Under-Table Knee Space & Indigo Ephemeris Volumes.
static func writing_desk(k: RefCounted, pos: Vector3, length := 2.6) -> void:
	for sx: float in [-length * 0.44, length * 0.44]:
		for sz: float in [-0.36, 0.36]:
			k.call("bx", "gb.walnut", pos + Vector3(sx, 0.38, sz), Vector3(0.10, 0.76, 0.10), false)
	k.call("bx", "gb.cedar",   pos + Vector3(0, 0.79, 0), Vector3(length, 0.08, 0.92), true)
	k.call("bx", "gb.brass",   pos + Vector3(0, 0.79, 0), Vector3(length + 0.04, 0.03, 0.96), false)
	k.call("bx", "gb.parch",   pos + Vector3(-0.35, 0.85, 0.04), Vector3(0.54, 0.03, 0.38), false)
	k.call("bx", "gb.indigo.c",pos + Vector3( 0.48, 0.87, -0.06), Vector3(0.42, 0.08, 0.32), false)
	k.call("cyl", "gb.brass",  pos + Vector3( 0.92, 0.92, -0.22), 0.055, 0.16, 10, false)


## Low Seated Bench Stool (for Grammarians' Study & Villa Tea Pavilion — zero backrest interference!).
static func low_stool(k: RefCounted, pos: Vector3, width := 1.25, cushion_mat := "gb.saffron.c") -> void:
	for sx: float in [-width * 0.40, width * 0.40]:
		k.call("bx", "gb.walnut", pos + Vector3(sx, 0.21, 0), Vector3(0.12, 0.42, 0.44), true)
	k.call("bx", "gb.cedar",     pos + Vector3(0, 0.44, 0), Vector3(width, 0.07, 0.48), true)
	k.call("bx", cushion_mat,    pos + Vector3(0, 0.50, 0), Vector3(width - 0.08, 0.07, 0.42), false)


## Rotating Copper Kora Prayer-Wheel Bank (returns live Node3D drum pivots for real-time RPM!).
static func prayer_wheel_bank(k: RefCounted, parent: Node3D, pos: Vector3, along_x: bool, count: int, layer_mask: int) -> Array[Node3D]:
	var span := float(count) * 0.56 + 0.36
	var sz := Vector3(span, 0.24, 0.62) if along_x else Vector3(0.62, 0.24, span)
	k.call("bx", "gb.trav.d", pos + Vector3(0, 0.12, 0), sz, true)
	var shelf_sz := Vector3(span, 0.10, 0.52) if along_x else Vector3(0.52, 0.10, span)
	k.call("bx", "gb.walnut", pos + Vector3(0, 0.72, 0), shelf_sz, true)
	k.call("bx", "gb.walnut", pos + Vector3(0, 1.56, 0), shelf_sz, false)
	k.call("bx", "gb.kashi",  pos + Vector3(0, 1.66, 0), Vector3(span + 0.08, 0.10, 0.58) if along_x else Vector3(0.58, 0.10, span + 0.08), false)
	# Vertical frame posts at ends and midpoint (strictly between plinth & shelves, zero coplanar overlaps!)
	for f: float in [-0.5, 0.0, 0.5]:
		var off_lo := Vector3(f * (span - 0.18), 0.45, 0) if along_x else Vector3(0, 0.45, f * (span - 0.18))
		var off_hi := Vector3(f * (span - 0.18), 1.14, 0) if along_x else Vector3(0, 1.14, f * (span - 0.18))
		k.call("bx", "gb.carv.w", pos + off_lo, Vector3(0.12, 0.41, 0.44) if along_x else Vector3(0.44, 0.41, 0.12), false)
		k.call("bx", "gb.carv.w", pos + off_hi, Vector3(0.12, 0.73, 0.44) if along_x else Vector3(0.44, 0.73, 0.12), false)

	var drums: Array[Node3D] = []
	var m_cop := StandardMaterial3D.new()
	m_cop.albedo_color = Color(0.76, 0.34, 0.16); m_cop.metallic = 0.88; m_cop.roughness = 0.24
	var m_gilt := StandardMaterial3D.new()
	m_gilt.albedo_color = Color(0.84, 0.62, 0.24); m_gilt.metallic = 0.88; m_gilt.roughness = 0.26
	var m_band := StandardMaterial3D.new()
	m_band.albedo_color = Color(0.22, 0.36, 0.34); m_band.metallic = 0.72; m_band.roughness = 0.34
	var m_iron := StandardMaterial3D.new()
	m_iron.albedo_color = Color(0.22, 0.20, 0.18); m_iron.metallic = 0.82; m_iron.roughness = 0.42

	var cm_drum := CylinderMesh.new()
	cm_drum.top_radius = 0.175; cm_drum.bottom_radius = 0.175; cm_drum.height = 0.56; cm_drum.radial_segments = 16
	var cm_rim := CylinderMesh.new()
	cm_rim.top_radius = 0.192; cm_rim.bottom_radius = 0.192; cm_rim.height = 0.055; cm_rim.radial_segments = 16
	var cm_scr := CylinderMesh.new()
	cm_scr.top_radius = 0.183; cm_scr.bottom_radius = 0.183; cm_scr.height = 0.14; cm_scr.radial_segments = 16
	var cm_ax := CylinderMesh.new()
	cm_ax.top_radius = 0.022; cm_ax.bottom_radius = 0.022; cm_ax.height = 0.84; cm_ax.radial_segments = 8
	var bm_fin := BoxMesh.new()
	bm_fin.size = Vector3(0.024, 0.44, 0.38)

	var start_u := -0.5 * float(count - 1) * 0.56
	for i in count:
		var u := start_u + float(i) * 0.56
		var pivot := Node3D.new()
		pivot.position = pos + (Vector3(u, 1.14, 0.0) if along_x else Vector3(0.0, 1.14, u))
		parent.add_child(pivot)
		for part_spec: Array in [
			[cm_drum, m_cop, Vector3.ZERO],
			[cm_rim,  m_gilt, Vector3(0,  0.26, 0)],
			[cm_rim,  m_gilt, Vector3(0, -0.26, 0)],
			[cm_scr,  m_band, Vector3.ZERO],
			[cm_ax,   m_iron, Vector3.ZERO],
			[bm_fin,  m_gilt, Vector3.ZERO],
		]:
			var mi := MeshInstance3D.new()
			mi.mesh = part_spec[0] as Mesh
			mi.material_override = part_spec[1] as Material
			mi.position = part_spec[2] as Vector3
			mi.layers = layer_mask
			pivot.add_child(mi)
		drums.append(pivot)
	return drums


## Gilded Great Kora Prayer Wheel in SE Cloister Alcove (h = 2.6 m, spinning live!).
static func great_kora_wheel(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> Node3D:
	k.call("cyl", "gb.trav.d", pos + Vector3(0, 0.16, 0), 1.38, 0.32, 18, true)
	k.call("cyl", "gb.kashi",  pos + Vector3(0, 0.36, 0), 1.18, 0.10, 18, true)
	for sx: float in [-1.12, 1.12]:
		k.call("bx", "gb.walnut", pos + Vector3(sx, 1.56, 0), Vector3(0.22, 2.48, 0.28), true)
	k.call("bx", "gb.walnut", pos + Vector3(0, 2.86, 0), Vector3(2.60, 0.24, 0.42), false)
	k.call("bx", "gb.gilt",   pos + Vector3(0, 3.02, 0), Vector3(2.40, 0.08, 0.36), false)

	var pivot := Node3D.new()
	pivot.position = pos + Vector3(0, 1.60, 0)
	parent.add_child(pivot)
	var m_gilt := StandardMaterial3D.new()
	m_gilt.albedo_color = Color(0.94, 0.74, 0.26); m_gilt.metallic = 0.88; m_gilt.roughness = 0.26
	var m_cob := StandardMaterial3D.new()
	m_cob.albedo_color = Color(0.14, 0.34, 0.68); m_cob.metallic = 0.28; m_cob.roughness = 0.36
	var cm := CylinderMesh.new(); cm.top_radius = 0.76; cm.bottom_radius = 0.76; cm.height = 1.76; cm.radial_segments = 24
	var mi := MeshInstance3D.new(); mi.mesh = cm; mi.material_override = m_gilt; mi.layers = layer_mask; pivot.add_child(mi)
	for by: float in [-0.46, 0.0, 0.46]:
		var cb := CylinderMesh.new(); cb.top_radius = 0.785; cb.bottom_radius = 0.785; cb.height = 0.22; cb.radial_segments = 24
		var mb := MeshInstance3D.new(); mb.mesh = cb; mb.material_override = m_cob; mb.position.y = by; mb.layers = layer_mask; pivot.add_child(mb)
	for ri in 6:
		var a := float(ri) * TAU / 6.0
		var rib := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(0.08, 1.72, 0.08)
		rib.mesh = bm; rib.material_override = m_gilt; rib.position = Vector3(cos(a) * 0.78, 0, sin(a) * 0.78); rib.layers = layer_mask
		pivot.add_child(rib)
	return pivot


## Sunken Black-Basalt Water-Mirror Dish (d = 4.2 m) with Crisp Stepped Stone Coping & Dynamic Mirror Water!
static func water_mirror_dish(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> Dictionary:
	# Multi-stepped architectural honed-basalt & carved sandstone coping (crisp bevels — ZERO rubber-tire bulge!)
	var base_step: Array[Vector2] = [
		Vector2(2.86, 0.00), Vector2(2.86, 0.34), Vector2(2.58, 0.34), Vector2(2.58, 0.00),
	]
	k.call("lathe_at", "gb.trav.d", Vector2(pos.x, pos.z), base_step, 16, pos.y - 0.18)
	var curb_prof: Array[Vector2] = [
		Vector2(2.56, 0.00), Vector2(2.56, 0.56), Vector2(2.44, 0.62),
		Vector2(2.14, 0.62), Vector2(2.08, 0.56), Vector2(2.08, 0.24),
	]
	k.call("lathe_at", "gb.basalt", Vector2(pos.x, pos.z), curb_prof, 16, pos.y - 0.20)
	k.call("cyl", "gb.basalt.d", pos + Vector3(0, 0.08, 0), 2.06, 0.08, 24, true)
	# Outer inlaid brass azimuth compass ring + radial degree ticks + cardinal degree plaques (0/90/180/270)
	var ring_prof: Array[Vector2] = [Vector2(2.88, 0.00), Vector2(2.88, 0.295), Vector2(3.12, 0.295), Vector2(3.12, 0.00)]
	k.call("lathe_at", "gb.brass", Vector2(pos.x, pos.z), ring_prof, 36, pos.y - 0.24)
	for di in 12:
		var a := float(di) * TAU / 12.0
		var tx := pos.x + cos(a) * 3.36
		var tz := pos.z + sin(a) * 3.36
		k.call("cyl", "gb.gilt" if di % 3 == 0 else "gb.brass", Vector3(tx, pos.y + 0.024, tz), 0.15 if di % 3 == 0 else 0.08, 0.03, 10, false)
	num_plaque(parent, pos + Vector3( 0.00, 0.44, -2.52), Vector3(-65.0,   0.0, 0.0), "0",   layer_mask, Color(0.98, 0.88, 0.44), 0.90)
	num_plaque(parent, pos + Vector3( 2.52, 0.44,  0.00), Vector3(-65.0, -90.0, 0.0), "90",  layer_mask, Color(0.98, 0.88, 0.44), 0.90)
	num_plaque(parent, pos + Vector3( 0.00, 0.44,  2.52), Vector3(-65.0, 180.0, 0.0), "180", layer_mask, Color(0.98, 0.88, 0.44), 0.90)
	num_plaque(parent, pos + Vector3(-2.52, 0.44,  0.00), Vector3(-65.0,  90.0, 0.0), "270", layer_mask, Color(0.98, 0.88, 0.44), 0.90)

	# Forged inlaid brass coping lip (also passed to [Alt] KHighlight for crisp teal outline!)
	var rim_mi := MeshInstance3D.new()
	rim_mi.name = "WaterMirrorBrassRim"
	var rtm := TorusMesh.new(); rtm.inner_radius = 2.16; rtm.outer_radius = 2.38; rtm.rings = 32; rtm.ring_segments = 10
	rim_mi.mesh = rtm
	rim_mi.position = pos + Vector3(0, 0.41, 0)
	rim_mi.scale = Vector3(1.0, 0.28, 1.0)
	rim_mi.layers = layer_mask
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.82, 0.64, 0.28); rmat.metallic = 0.86; rmat.roughness = 0.28
	rim_mi.material_override = rmat
	parent.add_child(rim_mi)

	# Dynamic Reflective Water-Mirror Surface (height & luminous sky/Station reflection updated live!)
	var wmi := MeshInstance3D.new()
	wmi.name = "WaterMirrorSurface"
	var wcm := CylinderMesh.new()
	wcm.top_radius = 2.06; wcm.bottom_radius = 2.06; wcm.height = 0.05; wcm.radial_segments = 32
	wmi.mesh = wcm
	wmi.position = pos + Vector3(0, 0.30, 0)
	wmi.layers = layer_mask
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.05, 0.14, 0.20)
	wmat.metallic = 0.78
	wmat.roughness = 0.06
	wmat.emission_enabled = true
	wmat.emission = Color(0.08, 0.38, 0.48)
	wmat.emission_energy_multiplier = 0.28
	wmi.material_override = wmat
	parent.add_child(wmi)
	return {"mesh": wmi, "rim": rim_mi, "mat": wmat, "base_y": pos.y}


## Suspended 14 m Forged-Bronze & Gilt Celestial Meridian Sight-Ring over the Open-Sky Triplet Sanctum!
## Smooth 48-segment twin astronomical bands anchored cleanly into the 8 octagonal pier capitals (ZERO dangling brackets!).
static func meridian_sky_ring(k: RefCounted, parent: Node3D, center: Vector3, ring_r: float, y: float, layer_mask: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "MeridianSkyRing"
	root.position = Vector3(center.x, y, center.z)
	parent.add_child(root)

	var m_bronze := StandardMaterial3D.new()
	m_bronze.albedo_color = Color(0.46, 0.36, 0.22); m_bronze.metallic = 0.86; m_bronze.roughness = 0.32
	var m_gilt := StandardMaterial3D.new()
	m_gilt.albedo_color = Color(0.92, 0.76, 0.32); m_gilt.metallic = 0.90; m_gilt.roughness = 0.24
	var m_glow := StandardMaterial3D.new()
	m_glow.albedo_color = Color(0.16, 0.42, 0.48); m_glow.metallic = 0.30; m_glow.roughness = 0.25
	m_glow.emission_enabled = true; m_glow.emission = Color(0.24, 0.94, 0.98); m_glow.emission_energy_multiplier = 0.15

	# Smooth 48-segment double-hoop Forged Bronze Astronomical Sight-Ring with delicate gilt meridian flanges!
	var segs := 48
	var chord := 2.0 * ring_r * tan(PI / float(segs)) + 0.04
	var bm_main := BoxMesh.new(); bm_main.size = Vector3(chord, 0.22, 0.18)
	var bm_fl := BoxMesh.new(); bm_fl.size = Vector3(chord, 0.055, 0.28)
	var bm_gl := BoxMesh.new(); bm_gl.size = Vector3(chord * 0.94, 0.06, 0.06)
	for i in segs:
		var a := (float(i) + 0.5) * TAU / float(segs)
		var ry := -a + PI * 0.5
		var seg := MeshInstance3D.new()
		seg.mesh = bm_main; seg.material_override = m_bronze; seg.layers = layer_mask
		seg.position = Vector3(cos(a) * ring_r, 0.0, sin(a) * ring_r); seg.rotation.y = ry
		root.add_child(seg)
		for fy: float in [-0.125, 0.125]:
			var fl := MeshInstance3D.new()
			fl.mesh = bm_fl; fl.material_override = m_gilt; fl.layers = layer_mask
			fl.position = Vector3(cos(a) * ring_r, fy, sin(a) * ring_r); fl.rotation.y = ry
			root.add_child(fl)
		var gs := MeshInstance3D.new()
		gs.mesh = bm_gl; gs.material_override = m_glow; gs.layers = layer_mask
		gs.position = Vector3(cos(a) * (ring_r - 0.11), 0.0, sin(a) * (ring_r - 0.11)); gs.rotation.y = ry
		root.add_child(gs)

	# 8 Forged-Bronze Structural Cantilever Beams + Solid Pier Console Haunches anchoring ring_r=7.0 m cleanly into pier capitals!
	for pi in 8:
		var a := float(pi) * TAU / 8.0 + PI / 8.0
		var r_end := 11.42
		var span := r_end - ring_r + 0.14
		var r_mid := (ring_r + r_end) * 0.5
		var strut := MeshInstance3D.new()
		var sm := BoxMesh.new(); sm.size = Vector3(span, 0.22, 0.20)
		strut.mesh = sm; strut.material_override = m_bronze; strut.layers = layer_mask
		strut.position = Vector3(cos(a) * r_mid, 0.0, sin(a) * r_mid); strut.rotation.y = -a
		root.add_child(strut)
		var top_cap := MeshInstance3D.new()
		var tcm := BoxMesh.new(); tcm.size = Vector3(span, 0.05, 0.26)
		top_cap.mesh = tcm; top_cap.material_override = m_gilt; top_cap.layers = layer_mask
		top_cap.position = Vector3(cos(a) * r_mid, 0.13, sin(a) * r_mid); top_cap.rotation.y = -a
		root.add_child(top_cap)
		# Stepped forged-bronze console bracket nested solidly into pier capital (ZERO dangling foreshortened sticks!)
		var haunch := MeshInstance3D.new()
		var hm := BoxMesh.new(); hm.size = Vector3(1.15, 0.34, 0.28)
		haunch.mesh = hm; haunch.material_override = m_bronze; haunch.layers = layer_mask
		haunch.position = Vector3(cos(a) * 10.65, -0.24, sin(a) * 10.65); haunch.rotation.y = -a
		root.add_child(haunch)
		var corbel := MeshInstance3D.new()
		var cbm := BoxMesh.new(); cbm.size = Vector3(0.65, 0.36, 0.24)
		corbel.mesh = cbm; corbel.material_override = m_gilt; corbel.layers = layer_mask
		corbel.position = Vector3(cos(a) * 10.92, -0.54, sin(a) * 10.92); corbel.rotation.y = -a
		root.add_child(corbel)

	# 3 Radial Forged-Bronze Harmonic Collector Brackets projecting inward toward each Megalith azimuth (with clean +0.55 m air-gap!)
	for mi_a: float in [-PI * 0.5, atan2(3.10, -5.37), atan2(3.10, 5.37)]:
		var vane := MeshInstance3D.new()
		var vbm := BoxMesh.new(); vbm.size = Vector3(1.10, 0.16, 0.18)
		vane.mesh = vbm; vane.material_override = m_bronze; vane.layers = layer_mask
		vane.position = Vector3(cos(mi_a) * (ring_r - 0.55), 0.0, sin(mi_a) * (ring_r - 0.55)); vane.rotation.y = -mi_a
		root.add_child(vane)
		var tip := MeshInstance3D.new()
		var tpm := SphereMesh.new(); tpm.radius = 0.14; tpm.height = 0.28
		tip.mesh = tpm; tip.material_override = m_glow; tip.layers = layer_mask
		tip.position = Vector3(cos(mi_a) * (ring_r - 1.12), 0.0, sin(mi_a) * (ring_r - 1.12))
		root.add_child(tip)

	# Live Rotating Celestial Sighting Pointer locked to sky.state["station"]["dir"]!
	var pointer := Node3D.new()
	pointer.name = "StationPointer"
	root.add_child(pointer)
	var bar := MeshInstance3D.new()
	var barm := BoxMesh.new(); barm.size = Vector3(0.11, 0.11, ring_r * 2.02)
	bar.mesh = barm; bar.material_override = m_gilt; bar.layers = layer_mask
	pointer.add_child(bar)
	var reticle := MeshInstance3D.new()
	var retm := TorusMesh.new(); retm.inner_radius = 0.54; retm.outer_radius = 0.66; retm.rings = 28
	reticle.mesh = retm; reticle.material_override = m_glow; reticle.layers = layer_mask
	pointer.add_child(reticle)

	return {"root": root, "pointer": pointer, "glow_mat": m_glow}


## Shadow-Pass Choir Brazier (carved plinth + hammered-bronze cauldron inside b_root + layered glowing 5-tongue fire!).
static func choir_brazier(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int, ember_mat: StandardMaterial3D) -> Dictionary:
	k.call("cyl", "gb.trav.d",  pos + Vector3(0, 0.34, 0), 0.36, 0.72, 12, true)
	k.call("cyl", "gb.trav",    pos + Vector3(0, 0.08, 0), 0.44, 0.18, 12, false)

	var b_root := Node3D.new()
	b_root.position = pos
	parent.add_child(b_root)
	var m_br := StandardMaterial3D.new(); m_br.albedo_color = Color(0.28, 0.22, 0.16); m_br.metallic = 0.84; m_br.roughness = 0.36
	var m_gl := StandardMaterial3D.new(); m_gl.albedo_color = Color(0.90, 0.72, 0.28); m_gl.metallic = 0.88; m_gl.roughness = 0.24
	var m_core := StandardMaterial3D.new()
	m_core.albedo_color = Color(1.00, 0.90, 0.54, 0.88)
	m_core.emission_enabled = true; m_core.emission = Color(1.00, 0.78, 0.26); m_core.emission_energy_multiplier = 2.6
	m_core.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Hammered-bronze cauldron bowl + gilded rim directly in b_root (so [Alt] outlines the whole brazier cauldron!)
	var bowl_mi := MeshInstance3D.new()
	var bcm := CylinderMesh.new(); bcm.top_radius = 0.47; bcm.bottom_radius = 0.26; bcm.height = 0.34; bcm.radial_segments = 16
	bowl_mi.mesh = bcm; bowl_mi.material_override = m_br; bowl_mi.position = Vector3(0, 0.84, 0); bowl_mi.layers = layer_mask
	b_root.add_child(bowl_mi)
	var rim_mi := MeshInstance3D.new()
	var rtm := TorusMesh.new(); rtm.inner_radius = 0.41; rtm.outer_radius = 0.49; rtm.rings = 18
	rim_mi.mesh = rtm; rim_mi.material_override = m_gl; rim_mi.position = Vector3(0, 1.00, 0); rim_mi.scale = Vector3(1, 0.38, 1); rim_mi.layers = layer_mask
	b_root.add_child(rim_mi)
	# Glowing recessed coal bed inside cauldron rim
	var em := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 0.38; cm.bottom_radius = 0.36; cm.height = 0.08; cm.radial_segments = 12
	em.mesh = cm; em.material_override = ember_mat; em.position = Vector3(0, 0.96, 0); em.layers = layer_mask
	b_root.add_child(em)
	# Layered organic 5-tongue glowing fire cluster (translucent warm inner core + deep amber outer lick!)
	var flame_piv := Node3D.new()
	flame_piv.position = Vector3(0, 0.98, 0)
	b_root.add_child(flame_piv)
	for fi in 5:
		var fa := float(fi) * TAU / 5.0 + 0.25
		var fl := MeshInstance3D.new()
		var fcm := SphereMesh.new()
		fcm.radius = 0.13 if fi == 0 else 0.085
		fcm.height = 0.44 if fi == 0 else 0.30
		fcm.radial_segments = 10; fcm.rings = 6
		fl.mesh = fcm; fl.material_override = m_core if fi == 0 else ember_mat
		fl.position = Vector3(0.0, 0.18, 0.0) if fi == 0 else Vector3(cos(fa) * 0.13, 0.12, sin(fa) * 0.13)
		fl.rotation = Vector3(0.0, 0.0, 0.0) if fi == 0 else Vector3(sin(fa) * 0.22, 0.0, -cos(fa) * 0.22)
		fl.layers = layer_mask; fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame_piv.add_child(fl)
	return {"root": b_root, "flames": flame_piv}


## Hero Interactive Live Station-Tracking Brass Astrolabe on the +6.8 m Meridian Deck!
## Raised cleanly onto a sculpted cast-bronze U-cradle & graduated horizon ring (ZERO tabletop ring clipping!).
static func station_astrolabe(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> Dictionary:
	k.call("cyl", "gb.trav.d", pos + Vector3(0, 0.44, 0), 1.24, 0.88, 16, true)
	k.call("cyl", "gb.kashi",  pos + Vector3(0, 0.92, 0), 1.14, 0.12, 16, true)
	k.call("cyl", "gb.brass",  pos + Vector3(0, 1.02, 0), 1.06, 0.10, 24, false)
	var has_astrolabe_glb := MeshyProp.place(parent, "res://data/gardans_brait/props/gb_station_armillary_astrolabe.glb", pos + Vector3(0.0, 1.07, 0.0), 0.0, 1.76, layer_mask, {"max_span": 1.82}) != null
	if not has_astrolabe_glb:
		# Turned bronze pedestal column + stepped collar supporting the cradle cleanly above tabletop
		var col_prof: Array[Vector2] = [
			Vector2(0.32, 0.00), Vector2(0.24, 0.10), Vector2(0.16, 0.26), Vector2(0.22, 0.36), Vector2(0.14, 0.44),
		]
		k.call("lathe_at", "gb.bronze.d", Vector2(pos.x, pos.z), col_prof, 14, pos.y + 1.06)

	var rig := Node3D.new()
	rig.position = pos + Vector3(0, 2.08, 0)   # Center at +2.08 -> bottom of r=0.72 rings is +1.36 (> 1.07 tabletop!)
	parent.add_child(rig)
	var m_bronze := StandardMaterial3D.new()
	m_bronze.albedo_color = Color(0.50, 0.38, 0.22); m_bronze.metallic = 0.86; m_bronze.roughness = 0.30
	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color(0.92, 0.74, 0.30); m_brass.metallic = 0.88; m_brass.roughness = 0.24
	var m_teal := StandardMaterial3D.new()
	m_teal.albedo_color = Color(0.20, 0.78, 0.84); m_teal.metallic = 0.35; m_teal.roughness = 0.24
	m_teal.emission_enabled = true; m_teal.emission = Color(0.24, 0.94, 0.98); m_teal.emission_energy_multiplier = 0.65

	if not has_astrolabe_glb:
		# Cast-bronze graduated horizontal Horizon Ring supported by 4 scrolled cradle struts down to the brass table!
		var hor := MeshInstance3D.new()
		var htm := TorusMesh.new(); htm.inner_radius = 0.76; htm.outer_radius = 0.88; htm.rings = 32
		hor.mesh = htm; hor.material_override = m_bronze; hor.scale = Vector3(1.0, 0.35, 1.0); hor.layers = layer_mask
		rig.add_child(hor)
		for si in 4:
			var sa := float(si) * TAU * 0.25 + PI * 0.25
			var p_top := Vector3(cos(sa) * 0.82, -0.04, sin(sa) * 0.82)
			var p_bot := Vector3(cos(sa) * 0.48, -1.00, sin(sa) * 0.48)
			var dv := p_top - p_bot
			var leg := MeshInstance3D.new()
			var lbm := BoxMesh.new(); lbm.size = Vector3(0.065, 0.065, dv.length())
			leg.mesh = lbm; leg.material_override = m_bronze; leg.layers = layer_mask
			leg.transform = Transform3D(Basis.looking_at(dv.normalized(), Vector3.UP), (p_top + p_bot) * 0.5)
			rig.add_child(leg)
		# Twin brass gimbal trunnion pins anchoring the vertical meridian ring inside the horizon ring!
		for ts: float in [-1.0, 1.0]:
			var pin := MeshInstance3D.new()
			var pcm := BoxMesh.new(); pcm.size = Vector3(0.14, 0.06, 0.06)
			pin.mesh = pcm; pin.material_override = m_brass; pin.position = Vector3(ts * 0.74, 0.0, 0.0); pin.layers = layer_mask
			rig.add_child(pin)

		# Concentric brass equatorial, ecliptic & meridian armillary rings (r = 0.66..0.72 -> 100% clear of pedestal!)
		for rot_v: Vector3 in [Vector3(0, 0, 0), Vector3(PI * 0.5, 0, 0), Vector3(PI * 0.5, PI * 0.5, 0), Vector3(0.41, 0.0, 0.0)]:
			var tm := TorusMesh.new(); tm.inner_radius = 0.64; tm.outer_radius = 0.71; tm.rings = 32
			var mi := MeshInstance3D.new(); mi.mesh = tm; mi.material_override = m_brass; mi.rotation = rot_v; mi.layers = layer_mask
			rig.add_child(mi)
	# Live motorized azimuth + elevation sighting alidade tracking sky.state["station"]["dir"]!
	var az_piv := Node3D.new(); rig.add_child(az_piv)
	var el_piv := Node3D.new(); az_piv.add_child(el_piv)
	var tube := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 0.036; cm.bottom_radius = 0.048; cm.height = 1.48; cm.radial_segments = 12
	tube.mesh = cm; tube.material_override = m_brass; tube.rotation.x = PI * 0.5; tube.layers = layer_mask
	el_piv.add_child(tube)
	var orb := MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 0.14; sm.height = 0.28
	orb.mesh = sm; orb.material_override = m_teal; orb.layers = layer_mask
	el_piv.add_child(orb)
	return {"az": az_piv, "el": el_piv, "orb_mat": m_teal, "root": rig}


## Hero Mastercrafted Bronze Spring-Head Rill Water-Weir Sluice Mechanism (Cross-Zone Link #2!)
## Features recessed wet stone sluice bed, riveted bronze paddle, arched cast-bronze yoke bridge & 6-spoked brass handwheel!
static func weir_gate_rig(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> Dictionary:
	# Stepped carved travertine & dark basalt hydraulic sluice tank with recessed wet channel bed!
	k.call("bx", "gb.trav.d",     pos + Vector3(0, 0.28, 0), Vector3(4.40, 0.64, 3.60), true)
	k.call("bx", "gb.basalt.d",   pos + Vector3(0, 0.62, 0), Vector3(3.40, 0.12, 2.70), true)
	k.call("bx", "gb.water.deep", pos + Vector3(0, 0.70, 0), Vector3(2.40, 0.05, 2.62), false)
	# Twin stepped stone sluice cheeks with moulded travertine coping caps & recessed bronze guide rails!
	for sx: float in [-1.45, 1.45]:
		k.call("bx", "gb.trav",     pos + Vector3(sx, 1.04, 0), Vector3(0.52, 0.88, 2.86), true)
		k.call("bx", "gb.trav.d",   pos + Vector3(sx, 1.51, 0), Vector3(0.62, 0.10, 2.96), false)
		k.call("bx", "gb.bronze.d", pos + Vector3(sx * 0.81, 1.04, 0), Vector3(0.08, 0.82, 0.26), false)
	# Arched cast-bronze hydraulic screw-yoke bridge spanning the two stone cheeks!
	for sx2: float in [-1.45, 1.45]:
		k.call("bx", "gb.bronze.d", pos + Vector3(sx2, 1.78, 0), Vector3(0.28, 0.48, 0.34), false)
	k.call("bx",  "gb.bronze.d", pos + Vector3(0, 2.02, 0), Vector3(3.30, 0.20, 0.36), false)
	k.call("bx",  "gb.brass",    pos + Vector3(0, 2.16, 0), Vector3(1.60, 0.10, 0.28), false)
	k.call("cyl", "gb.bronze.d", pos + Vector3(0, 2.22, 0), 0.22, 0.24, 12, false)  # screw gearbox collar!

	var pivot := Node3D.new()
	pivot.position = pos + Vector3(0, 1.12, 0)
	parent.add_child(pivot)
	var m_br := StandardMaterial3D.new()
	m_br.albedo_color = Color(0.66, 0.48, 0.24); m_br.metallic = 0.86; m_br.roughness = 0.30
	var m_gilt := StandardMaterial3D.new()
	m_gilt.albedo_color = Color(0.90, 0.72, 0.30); m_gilt.metallic = 0.90; m_gilt.roughness = 0.24
	var m_dark := StandardMaterial3D.new()
	m_dark.albedo_color = Color(0.26, 0.24, 0.20); m_dark.metallic = 0.84; m_dark.roughness = 0.38

	# Heavy riveted bronze sluice diverter gate blade with top/bottom/center stiffening ribs!
	var blade := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(0.14, 0.82, 1.78)
	blade.mesh = bm; blade.material_override = m_br; blade.layers = layer_mask
	pivot.add_child(blade)
	for ry: float in [-0.30, 0.0, 0.30]:
		var rib := MeshInstance3D.new()
		var rbm := BoxMesh.new(); rbm.size = Vector3(0.20, 0.07, 1.82)
		rib.mesh = rbm; rib.material_override = m_dark; rib.position.y = ry; rib.layers = layer_mask
		pivot.add_child(rib)
	# Central vertical threaded bronze torque shaft rising straight through gearbox collar!
	var shaft := MeshInstance3D.new()
	var sm := CylinderMesh.new(); sm.top_radius = 0.055; sm.bottom_radius = 0.055; sm.height = 1.66; sm.radial_segments = 12
	shaft.mesh = sm; shaft.material_override = m_gilt; shaft.position = Vector3(0, 0.76, 0); shaft.layers = layer_mask
	pivot.add_child(shaft)
	# 6-Spoked Brass Hydraulic Handwheel crowning the weir gate!
	var wh_piv := Node3D.new(); wh_piv.position = Vector3(0, 1.56, 0); pivot.add_child(wh_piv)
	var wheel := MeshInstance3D.new()
	var wm := TorusMesh.new(); wm.inner_radius = 0.34; wm.outer_radius = 0.42; wm.rings = 24
	wheel.mesh = wm; wheel.material_override = m_gilt; wheel.layers = layer_mask
	wh_piv.add_child(wheel)
	for sp_i in 3:
		var spoke := MeshInstance3D.new()
		var spm := BoxMesh.new(); spm.size = Vector3(0.76, 0.045, 0.045)
		spoke.mesh = spm; spoke.material_override = m_br; spoke.rotation.y = float(sp_i) * PI / 3.0; spoke.layers = layer_mask
		wh_piv.add_child(spoke)
	var boss := MeshInstance3D.new()
	var bsm := CylinderMesh.new(); bsm.top_radius = 0.09; bsm.bottom_radius = 0.10; bsm.height = 0.12; bsm.radial_segments = 12
	boss.mesh = bsm; boss.material_override = m_dark; boss.layers = layer_mask
	wh_piv.add_child(boss)
	# Bold Gilded-Bronze 3-Way Channel Pointer Arrow rotating with pivot right above the yoke bridge (instant state affordance in 02->03!)
	var ptr := MeshInstance3D.new()
	var pbm := BoxMesh.new(); pbm.size = Vector3(0.10, 0.06, 0.86)
	ptr.mesh = pbm; ptr.material_override = m_gilt; ptr.position = Vector3(0, 1.24, 0.28); ptr.layers = layer_mask
	pivot.add_child(ptr)
	var head := MeshInstance3D.new()
	var hcm := CylinderMesh.new(); hcm.top_radius = 0.01; hcm.bottom_radius = 0.13; hcm.height = 0.24; hcm.radial_segments = 4
	head.mesh = hcm; head.material_override = m_gilt; head.position = Vector3(0, 1.24, 0.78); head.rotation.x = PI * 0.5; head.layers = layer_mask
	pivot.add_child(head)
	return {"pivot": pivot}


## Hero Hammered-Bronze Parabolic Acoustic Focus Baffle in Zone V (Cross-Zone Link #3!)
## Forged bronze gimbal trunnion pedestals spaced cleanly OUTSIDE dish rim (sz = ±1.76 -> ZERO pillars slicing the dish!).
static func parabolic_baffle(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> Dictionary:
	k.call("cyl", "gb.trav.d", pos + Vector3(0, 0.24, 0), 1.85, 0.48, 18, true)
	k.call("cyl", "gb.bronze", pos + Vector3(0, 0.54, 0), 1.65, 0.14, 18, true)
	# Twin carved bronze-capped trunnion standards standing strictly OUTSIDE the r=1.52 dish (sz = ±1.74)!
	for sz: float in [-1.74, 1.74]:
		k.call("bx", "gb.walnut",   pos + Vector3(0, 1.46, sz), Vector3(0.28, 1.82, 0.26), true)
		k.call("bx", "gb.bronze.d", pos + Vector3(0, 2.38, sz), Vector3(0.34, 0.22, 0.34), false)
		k.call("bx", "gb.gilt",     pos + Vector3(0, 2.15, sz * 0.89), Vector3(0.14, 0.14, 0.34), false)

	var dish_piv := Node3D.new()
	dish_piv.position = pos + Vector3(0.18, 2.15, 0.0)
	parent.add_child(dish_piv)
	if MeshyProp.place(dish_piv, "res://data/gardans_brait/props/gb_parabolic_bronze_baffle.glb", Vector3(-0.18, -1.54, 0.0), PI * 0.5, 2.65, layer_mask, {"max_span": 2.95}) != null:
		return {"pivot": dish_piv}
	var m_br := StandardMaterial3D.new()
	m_br.albedo_color = Color(0.84, 0.60, 0.26); m_br.metallic = 0.86; m_br.roughness = 0.28
	var m_gilt := StandardMaterial3D.new()
	m_gilt.albedo_color = Color(0.96, 0.80, 0.34); m_gilt.metallic = 0.92; m_gilt.roughness = 0.22
	# Concentric stepped hammered-bronze parabolic shell facing +X east toward the Three Megaliths!
	var rings := [[0.0, 0.42, 0.14], [0.16, 0.86, 0.12], [0.34, 1.24, 0.10], [0.54, 1.50, 0.09]]
	for rspec: Array in rings:
		var rm := MeshInstance3D.new()
		var tm := TorusMesh.new(); tm.inner_radius = maxf(0.08, float(rspec[1]) - 0.28); tm.outer_radius = float(rspec[1]); tm.rings = 28
		rm.mesh = tm; rm.material_override = m_br; rm.position.x = float(rspec[0]); rm.rotation.z = PI * 0.5; rm.layers = layer_mask
		dish_piv.add_child(rm)
	var back_plate := MeshInstance3D.new()
	var cm := CylinderMesh.new(); cm.top_radius = 1.46; cm.bottom_radius = 0.42; cm.height = 0.46; cm.radial_segments = 24
	back_plate.mesh = cm; back_plate.material_override = m_br; back_plate.position.x = 0.20; back_plate.rotation.z = -PI * 0.5; back_plate.layers = layer_mask
	dish_piv.add_child(back_plate)
	var horn := MeshInstance3D.new()
	var hm := CylinderMesh.new(); hm.top_radius = 0.18; hm.bottom_radius = 0.06; hm.height = 0.92; hm.radial_segments = 14
	horn.mesh = hm; horn.material_override = m_gilt; horn.position.x = 0.56; horn.rotation.z = -PI * 0.5; horn.layers = layer_mask
	dish_piv.add_child(horn)
	return {"pivot": dish_piv}


## Sub-Megalith Pre-Cataclysm Hexagonal Copper-Ceramic Inductive Root (exact plumb alignment under Megalith!).
## Solid r=1.32 m core shaft + embedded ceramic bells & glowing rings -> 100% SOLID continuous turbine in BOTH 3D & sections 19/20!
static func inductive_root_column(k: RefCounted, parent: Node3D, xz: Vector2, floor_y: float, ceil_y: float, layer_mask: int, pulse_mat: StandardMaterial3D) -> void:
	var h := ceil_y - floor_y
	var cx := xz.x; var cz := xz.y
	pulse_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	# Excavated basalt foundation ring + deep double-sided Pre-Cataclysm alloy shaft (r = 1.32 -> ZERO air-gap behind rings!)
	k.call("cyl", "gb.basalt.d",  Vector3(cx, floor_y + 0.14, cz), 1.94, 0.36, 12, true)
	k.call("cyl", "gb.bronze.d",  Vector3(cx, floor_y + 0.36, cz), 1.62, 0.16, 12, false)
	k.call("cyl", "gb.anc.metal", Vector3(cx, floor_y + h * 0.5 - 0.02, cz), 1.32, h - 0.08, 16, true)
	# Solid full-width recessed inner copper-alloy cores filling full diameter inside shaft so N-S & E-W cuts render 100% SOLID!
	k.call("bx",  "gb.copper",    Vector3(cx - 0.56, floor_y + h * 0.5 - 0.02, cz), Vector3(1.06, h - 0.12, 2.38), false)
	k.call("bx",  "gb.copper",    Vector3(cx, floor_y + h * 0.5 - 0.02, cz - 0.56), Vector3(2.38, h - 0.12, 1.06), false)
	# Six vertical hammered-copper primary electromagnetic busbar pipes clamped flush onto shaft!
	for bi in 6:
		var ba := float(bi) * TAU / 6.0 + PI / 6.0
		k.call("cyl", "gb.copper", Vector3(cx + cos(ba) * 1.34, floor_y + h * 0.5 - 0.02, cz + sin(ba) * 1.34), 0.095, h - 0.24, 8, false)
	# Upper ceiling penetration collar showing stone piercing directly down from the Megalith pedestal above!
	k.call("cyl", "gb.basalt.d",  Vector3(cx, ceil_y - 0.24, cz), 1.78, 0.34, 12, false)
	# Five Ribbed White-Ceramic Insulator Bells + Hammered-Copper Coil Windings + Solidly Embedded Glowing Harmonic Rings!
	for ci in 5:
		var ry := floor_y + 0.72 + float(ci) * 0.84
		k.call("cyl", "gb.anc.ceram", Vector3(cx, ry, cz), 1.48, 0.18, 16, false)
		k.call("cyl", "gb.copper",    Vector3(cx, ry + 0.20, cz), 1.42, 0.16, 16, false)
		k.call("cyl", "gb.bronze.d",  Vector3(cx, ry - 0.12, cz), 1.38, 0.08, 16, false)
		var ring := MeshInstance3D.new()
		var rcm := CylinderMesh.new(); rcm.top_radius = 1.44; rcm.bottom_radius = 1.44; rcm.height = 0.09; rcm.radial_segments = 24
		ring.mesh = rcm; ring.material_override = pulse_mat; ring.position = Vector3(cx, ry + 0.38, cz); ring.layers = layer_mask
		parent.add_child(ring)


## Merchant Summer-Villa Low Marble Tea Table + Gilded Xanadu Tea Samovar & Sealed Letter!
static func villa_samovar_table(k: RefCounted, pos: Vector3, parent: Node3D = null, layer_mask := 1) -> void:
	for sx: float in [-1.18, 1.18]:
		for sz: float in [-0.52, 0.52]:
			k.call("bx", "gb.walnut", pos + Vector3(sx, 0.34, sz), Vector3(0.12, 0.68, 0.12), false)
	k.call("bx", "gb.marble", pos + Vector3(0, 0.72, 0), Vector3(2.68, 0.10, 1.32), true)
	k.call("bx", "gb.gilt",   pos + Vector3(0, 0.72, 0), Vector3(2.74, 0.04, 1.38), false)
	if parent == null or MeshyProp.place(parent, "res://data/gardans_brait/props/gb_gilded_tea_samovar.glb", pos + Vector3(-0.12, 0.77, 0.0), 0.0, 0.78, layer_mask, {"max_span": 1.22}) == null:
		var sam_prof: Array[Vector2] = [
			Vector2(0.18, 0.00), Vector2(0.12, 0.12), Vector2(0.24, 0.26),
			Vector2(0.26, 0.44), Vector2(0.16, 0.60), Vector2(0.20, 0.68), Vector2(0.08, 0.78),
		]
		k.call("lathe_at", "gb.gilt", Vector2(pos.x, pos.z), sam_prof, 18, pos.y + 0.77)
		for cx: float in [-0.72, 0.72]:
			k.call("cyl", "gb.milk", pos + Vector3(cx, 0.84, 0.22), 0.075, 0.12, 10, false)
			k.call("cyl", "gb.milk", pos + Vector3(cx, 0.84, -0.22), 0.075, 0.12, 10, false)
		k.call("cyl", "gb.celadon", pos + Vector3(-0.62, 0.81, -0.02), 0.22, 0.06, 12, false)
		k.call("cyl", "gb.apricot", pos + Vector3(-0.62, 0.88, -0.02), 0.14, 0.08, 10, false)
	k.call("bx",  "gb.parch",   pos + Vector3( 0.68, 0.79,  0.02), Vector3(0.32, 0.025, 0.22), false)
	k.call("cyl", "gb.celadon", pos + Vector3( 0.68, 0.81,  0.02), 0.045, 0.02, 8, false)


## Articulated 3-Stage Brass Observatory Refractor Spyglass on Turned Walnut & Brass Pedestal (aimed straight East out lakeside arch!).
static func brass_spyglass(k: RefCounted, parent: Node3D, pos: Vector3, layer_mask: int) -> void:
	# Flared carved walnut & brass observatory pedestal
	var ped_prof: Array[Vector2] = [
		Vector2(0.38, 0.00), Vector2(0.32, 0.12), Vector2(0.18, 0.26),
		Vector2(0.14, 0.88), Vector2(0.22, 0.98), Vector2(0.16, 1.08),
	]
	k.call("lathe_at", "gb.walnut", Vector2(pos.x, pos.z), ped_prof, 14, pos.y)
	k.call("cyl", "gb.brass", pos + Vector3(0, 1.12, 0), 0.16, 0.08, 14, true)

	var scope := Node3D.new()
	scope.position = pos + Vector3(0.0, 1.42, 0.0)
	parent.add_child(scope)
	var m_br := StandardMaterial3D.new(); m_br.albedo_color = Color(0.90, 0.72, 0.28); m_br.metallic = 0.88; m_br.roughness = 0.22
	var m_dk := StandardMaterial3D.new(); m_dk.albedo_color = Color(0.36, 0.28, 0.18); m_dk.metallic = 0.82; m_dk.roughness = 0.34
	# Brass U-yoke fork cradling the refractor tube
	for ys: float in [-0.12, 0.12]:
		var arm := MeshInstance3D.new()
		var abm := BoxMesh.new(); abm.size = Vector3(0.05, 0.28, 0.04)
		arm.mesh = abm; arm.material_override = m_dk; arm.position = Vector3(0, -0.11, ys); arm.layers = layer_mask
		scope.add_child(arm)
	var base_y := MeshInstance3D.new()
	var bbm := BoxMesh.new(); bbm.size = Vector3(0.06, 0.05, 0.28)
	base_y.mesh = bbm; base_y.material_override = m_dk; base_y.position = Vector3(0, -0.24, 0); base_y.layers = layer_mask
	scope.add_child(base_y)

	# 3-Stage stepped refractor barrel aimed level EAST (+X, -3 deg down) straight out the Lakeside Arch toward Erehwon's Golden Dome!
	var barrel := Node3D.new()
	barrel.rotation = Vector3(0.0, 0.0, -PI * 0.5 - 0.05)
	scope.add_child(barrel)
	for st_spec: Array in [
		[0.105, 0.095, 0.34,  0.48, m_dk],   # objective dew-shield hood (east end pointing out arch!)
		[0.092, 0.072, 0.62,  0.04, m_br],   # main tapered brass optical barrel
		[0.068, 0.050, 0.36, -0.42, m_br],   # sliding focus draw-tube
		[0.054, 0.036, 0.10, -0.63, m_dk],   # brass eyepiece cup (west end!)
	]:
		var seg := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = float(st_spec[0]); cm.bottom_radius = float(st_spec[1])
		cm.height = float(st_spec[2]); cm.radial_segments = 16
		seg.mesh = cm; seg.material_override = st_spec[4] as Material
		seg.position.y = float(st_spec[3]); seg.layers = layer_mask
		barrel.add_child(seg)


## Honey-Milk Sacramental Altar Table (Zone II SW Cloister Alms Niche!).
static func honey_milk_altar(k: RefCounted, pos: Vector3) -> void:
	k.call("bx", "gb.trav.d", pos + Vector3(0, 0.42, 0), Vector3(2.80, 0.84, 1.04), true)
	k.call("bx", "gb.marble", pos + Vector3(0, 0.88, 0), Vector3(2.96, 0.10, 1.16), false)
	k.call("bx", "gb.kashi",  pos + Vector3(0, 0.42, 0.54), Vector3(2.40, 0.56, 0.06), false)
	var ewer_prof: Array[Vector2] = [
		Vector2(0.12, 0.00), Vector2(0.20, 0.16), Vector2(0.18, 0.34),
		Vector2(0.09, 0.48), Vector2(0.13, 0.58),
	]
	k.call("lathe_at", "gb.gilt",   Vector2(pos.x - 0.58, pos.z), ewer_prof, 14, pos.y + 0.93)
	k.call("lathe_at", "gb.copper", Vector2(pos.x + 0.58, pos.z), ewer_prof, 14, pos.y + 0.93)
	k.call("cyl", "gb.honey", pos + Vector3(-0.12, 1.04, 0.12), 0.16, 0.22, 12, false)
	k.call("cyl", "gb.milk",  pos + Vector3( 0.20, 1.04, 0.12), 0.14, 0.22, 12, false)
	for ci in 4:
		k.call("cyl", "gb.brass", pos + Vector3(-0.98 + float(ci) * 0.65, 1.00, 0.36), 0.065, 0.14, 10, false)


## Ornate Iron-Bound Wooden Archival Chest (used for Singers' Locker & Historian's Field Chest!).
static func archival_chest(k: RefCounted, pos: Vector3, mat_body := "gb.walnut", mat_band := "gb.brass") -> void:
	k.call("bx", mat_body, pos + Vector3(0, 0.34, 0), Vector3(1.24, 0.68, 0.74), true)
	k.call("bx", mat_band, pos + Vector3(0, 0.66, 0), Vector3(1.30, 0.08, 0.80), false)
	k.call("bx", mat_band, pos + Vector3(0, 0.10, 0), Vector3(1.30, 0.08, 0.80), false)
	for sx: float in [-0.42, 0.42]:
		k.call("bx", mat_band, pos + Vector3(sx, 0.38, 0.39), Vector3(0.08, 0.54, 0.04), false)
	k.call("bx", "gb.gilt", pos + Vector3(0, 0.48, 0.40), Vector3(0.18, 0.16, 0.05), false)


## Carved Walnut Archival Pigeonhole Bookcase with Individual Rolled Scrolls & Leather-Bound Codices!
## Replaces ALL solid-bar shelf placeholders in Study, Vestry & Guest Cells!
static func scroll_shelf(k: RefCounted, pos: Vector3, width := 3.8, along_x := true, flip := false) -> void:
	var depth := 0.52
	var height := 2.72
	var dir_s := -1.0 if flip else 1.0
	# Solid back panel, moulded cornice crown & side cheeks
	var back_sz := Vector3(width, height, 0.10) if along_x else Vector3(0.10, height, width)
	var back_off := Vector3(0, height * 0.5, -depth * 0.44 * dir_s) if along_x else Vector3(-depth * 0.44 * dir_s, height * 0.5, 0)
	k.call("bx", "gb.walnut", pos + back_off, back_sz, true)
	var top_sz := Vector3(width + 0.16, 0.12, depth + 0.10) if along_x else Vector3(depth + 0.10, 0.12, width + 0.16)
	k.call("bx", "gb.walnut", pos + Vector3(0, height + 0.04, 0), top_sz, false)
	k.call("bx", "gb.gilt",   pos + Vector3(0, height + 0.12, 0), top_sz - Vector3(0.04, 0.07, 0.04), false)
	# Solid collidable plinth base (prevents walkers/LookAudit from stepping inside bookcase bays!)
	var plinth_sz := Vector3(width - 0.14, 0.30, depth - 0.04) if along_x else Vector3(depth - 0.04, 0.30, width - 0.14)
	k.call("bx", "gb.walnut", pos + Vector3(0, 0.15, 0), plinth_sz, true)
	# Vertical pigeonhole stiles dividing bookcase into 4 real compartments
	for vi in 5:
		var u := -width * 0.48 + float(vi) * (width * 0.96 / 4.0)
		var v_off := Vector3(u, height * 0.5, 0) if along_x else Vector3(0, height * 0.5, u)
		var v_sz := Vector3(0.08, height, depth) if along_x else Vector3(depth, height, 0.08)
		k.call("bx", "gb.walnut", pos + v_off, v_sz, vi == 0 or vi == 4)
	# Four cedar shelves cleanly inset inside outer walnut cheeks (ZERO coplanar overlap!) populated with codices & scrolls!
	var book_mats := ["gb.indigo.c", "gb.lacquer", "gb.saffron.c", "gb.parch", "gb.brocade"]
	for si in 4:
		var sy := 0.34 + float(si) * 0.62
		var sh_sz := Vector3(width - 0.18, 0.06, depth - 0.08) if along_x else Vector3(depth - 0.08, 0.06, width - 0.18)
		k.call("bx", "gb.cedar", pos + Vector3(0, sy, 0), sh_sz, true)
		for bay in 4:
			var bu := -width * 0.36 + float(bay) * (width * 0.24)
			if (si + bay) % 2 == 0:
				# Row of 4 upright individually-colored leather-bound codices of varying heights!
				for bi in 4:
					var bo := bu - 0.18 + float(bi) * 0.12
					var bh := 0.30 + float((si * 3 + bi + bay) % 3) * 0.06
					var bpos := pos + (Vector3(bo, sy + 0.03 + bh * 0.5, 0.04 * dir_s) if along_x else Vector3(0.04 * dir_s, sy + 0.03 + bh * 0.5, bo))
					var bsz := Vector3(0.085, bh, 0.30) if along_x else Vector3(0.30, bh, 0.085)
					k.call("bx", book_mats[(si + bay + bi) % book_mats.size()], bpos, bsz, false)
			else:
				# Pyramid cluster of 3 rolled parchment scrolls with gilt finial caps!
				for ri in 3:
					var ro := bu - 0.12 + float(ri) * 0.12
					var ry := sy + 0.10 + (0.09 if ri == 1 else 0.0)
					var rpos := pos + (Vector3(ro, ry, 0.06 * dir_s) if along_x else Vector3(0.06 * dir_s, ry, ro))
					var rsz := Vector3(0.085, 0.085, 0.38) if along_x else Vector3(0.38, 0.085, 0.085)
					k.call("bx", "gb.parch", rpos, rsz, false)
					var cpos := pos + (Vector3(ro, ry, 0.25 * dir_s) if along_x else Vector3(0.25 * dir_s, ry, ro))
					k.call("bx", "gb.gilt" if ri == 1 else "gb.copper", cpos, Vector3(0.055, 0.055, 0.03) if along_x else Vector3(0.03, 0.055, 0.055), false)


## Ornate Low Octagonal Conspiracy Parley Table with Unrolled Lake Erehwon Chart, Seals & Glowing Candle!
static func parley_table(k: RefCounted, pos: Vector3) -> void:
	var ped_p: Array[Vector2] = [Vector2(0.58, 0.00), Vector2(0.42, 0.14), Vector2(0.32, 0.62), Vector2(0.54, 0.72)]
	k.call("lathe_at", "gb.walnut", Vector2(pos.x, pos.z), ped_p, 8, pos.y)
	k.call("cyl", "gb.walnut", pos + Vector3(0, 0.74, 0), 1.32, 0.10, 8, true)
	k.call("cyl", "gb.gilt",   pos + Vector3(0, 0.75, 0), 1.35, 0.04, 8, false)
	k.call("cyl", "gb.marble", pos + Vector3(0, 0.80, 0), 1.18, 0.04, 8, false)
	# Unrolled Lake Erehwon maritime chart held down by bronze weights + sealed court dispatches!
	k.call("bx",  "gb.parch",     pos + Vector3(-0.08, 0.835, 0.04), Vector3(1.18, 0.02, 0.82), false)
	k.call("bx",  "gb.cobalt",    pos + Vector3( 0.08, 0.848, 0.04), Vector3(0.52, 0.01, 0.56), false)
	k.call("cyl", "gb.brass",     pos + Vector3(-0.56, 0.88, -0.28), 0.06, 0.08, 10, false)
	k.call("cyl", "gb.brass",     pos + Vector3( 0.44, 0.88,  0.34), 0.06, 0.08, 10, false)
	k.call("bx",  "gb.lacquer",   pos + Vector3(-0.34, 0.855, 0.24), Vector3(0.24, 0.03, 0.16), false)
	# Tall brass candlestick with warm glowing candle flame in table center + gilt tea goblets!
	k.call("cyl", "gb.brass",     pos + Vector3( 0.36, 0.96, -0.26), 0.08, 0.28, 10, false)
	k.call("cyl", "gb.milk",      pos + Vector3( 0.36, 1.16, -0.26), 0.035, 0.18, 8, false)
	k.call("cyl", "gb.glow.fire", pos + Vector3( 0.36, 1.28, -0.26), 0.028, 0.09, 8, false)
	for gi in 3:
		var ga := float(gi) * TAU / 3.0 + 0.5
		k.call("cyl", "gb.gilt", pos + Vector3(cos(ga) * 0.82, 0.89, sin(ga) * 0.82), 0.055, 0.14, 10, false)


## Carved Walnut & Brass Celestial Globe Stand (Transit Chart Room & Study!).
static func celestial_globe(k: RefCounted, pos: Vector3) -> void:
	k.call("cyl", "gb.walnut", pos + Vector3(0, 0.38, 0), 0.42, 0.08, 12, true)
	for li in 3:
		var la := float(li) * TAU / 3.0
		k.call("cyl", "gb.walnut", pos + Vector3(cos(la) * 0.34, 0.44, sin(la) * 0.34), 0.045, 0.88, 8, false)
	k.call("cyl", "gb.brass", pos + Vector3(0, 0.88, 0), 0.52, 0.06, 18, false)
	var gprof: Array[Vector2] = [
		Vector2(0.04, 0.00), Vector2(0.24, 0.08), Vector2(0.38, 0.24), Vector2(0.42, 0.42),
		Vector2(0.38, 0.60), Vector2(0.24, 0.76), Vector2(0.04, 0.84),
	]
	k.call("lathe_at", "gb.cobalt", Vector2(pos.x, pos.z), gprof, 16, pos.y + 0.48)
	k.call("cyl", "gb.gilt", pos + Vector3(0, 0.90, 0), 0.44, 0.04, 18, false)


## Lathed Tapered Copper or Terracotta Dairy Milk Churn with Flared Collar & Domed Lid!
static func dairy_churn(k: RefCounted, pos: Vector3, mat_body := "gb.copper") -> void:
	var cprof: Array[Vector2] = [
		Vector2(0.26, 0.00), Vector2(0.28, 0.12), Vector2(0.26, 0.52),
		Vector2(0.16, 0.68), Vector2(0.15, 0.78), Vector2(0.20, 0.84), Vector2(0.17, 0.86),
	]
	k.call("lathe_at", mat_body, Vector2(pos.x, pos.z), cprof, 14, pos.y)
	k.call("cyl", "gb.brass",  pos + Vector3(0, 0.26, 0), 0.275, 0.04, 14, false)
	k.call("cyl", "gb.brass",  pos + Vector3(0, 0.50, 0), 0.268, 0.04, 14, false)
	k.call("cyl", "gb.walnut", pos + Vector3(0, 0.88, 0), 0.16,  0.07, 12, true)

