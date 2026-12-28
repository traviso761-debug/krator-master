extends RefCounted
## Longsong-Grade Godot Interior Architecture, Bookcases & Articulated Jimjam Furniture (`godot/skywatch/sw_interiors.gd`).
## Upgrades all walkable Skywatch Priory & Caravan Town interiors to match Longsong's Godot standard:
## - Carved teak wainscoting, molded cornices, exposed ceiling beams, articulated marble columns & bordered `rug.*` carpets
## - Longsong `books.*` PBR spine bookcases (`87-ls-interiors.js:378-382` 4-shelf-per-tile formula) + rolling wooden ladders
## - Authentic Jimjam furniture (`kits/catalog/krator-master-furniture-jimjam.js`): palm-leaf almanac racks, 3-wheel count stands,
##   turned-leg reading tables with open star-chart folios & armillary spheres, carved chairs, cane `mora` stools, turquoise-canopied
##   teak beds, `takht` divans with silk bolsters, `almirah` wardrobes, banded-brick Tudor hearths, 5-wick brass `diya` lamps,
##   and suspended gilt-bronze chandeliers!

const SkywatchBeds := preload("res://skywatch/sw_beds.gd")

var mat_lib: RefCounted = null


func setup(p_mats: RefCounted) -> void:
	mat_lib = p_mats


# ---------------------------------------------------------------------------
# Basic Local Primitives (Strict Static Typing)
# ---------------------------------------------------------------------------
func _box(parent: Node3D, pos: Vector3, sz: Vector3, mat_k: String, col_body: bool = false, rot_euler: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.position = pos
	mi.rotation = rot_euler
	mi.material_override = mat_lib.get_mat(mat_k)
	parent.add_child(mi)
	if col_body:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		sb.add_child(cs)
		mi.add_child(sb)
	return mi


func _cyl(parent: Node3D, pos: Vector3, top_r: float, bot_r: float, h: float, segs: int, mat_k: String, rot_euler: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top_r
	cm.bottom_radius = bot_r
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.position = pos
	mi.rotation = rot_euler
	mi.material_override = mat_lib.get_mat(mat_k)
	parent.add_child(mi)
	return mi


func _sphere(parent: Node3D, pos: Vector3, rad: float, mat_k: String, scale_v: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = rad
	sm.height = rad * 2.0
	sm.radial_segments = 14
	sm.rings = 8
	var mi := MeshInstance3D.new()
	mi.mesh = sm
	mi.position = pos
	mi.scale = scale_v
	mi.material_override = mat_lib.get_mat(mat_k)
	parent.add_child(mi)
	return mi


func _torus(parent: Node3D, pos: Vector3, in_r: float, out_r: float, mat_k: String, rot_euler: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var tm := TorusMesh.new()
	tm.inner_radius = in_r
	tm.outer_radius = out_r
	tm.rings = 20
	tm.ring_segments = 8
	var mi := MeshInstance3D.new()
	mi.mesh = tm
	mi.position = pos
	mi.rotation = rot_euler
	mi.material_override = mat_lib.get_mat(mat_k)
	parent.add_child(mi)
	return mi


func _bolster(parent: Node3D, pos: Vector3, length_m: float, rad: float, yaw_r: float, mat_k: String) -> Node3D:
	var b := Node3D.new()
	b.position = pos
	b.rotation.y = yaw_r
	parent.add_child(b)
	_cyl(b, Vector3.ZERO, rad, rad, length_m, 12, mat_k, Vector3(0.0, 0.0, PI * 0.5))
	_sphere(b, Vector3(-length_m * 0.5, 0.0, 0.0), rad * 0.96, mat_k)
	_sphere(b, Vector3(length_m * 0.5, 0.0, 0.0), rad * 0.96, mat_k)
	_torus(b, Vector3(-length_m * 0.36, 0.0, 0.0), rad * 0.92, rad * 1.05, "brass", Vector3(0.0, 0.0, PI * 0.5))
	_torus(b, Vector3(length_m * 0.36, 0.0, 0.0), rad * 0.92, rad * 1.05, "brass", Vector3(0.0, 0.0, PI * 0.5))
	return b


# ---------------------------------------------------------------------------
# Architectural Room Finishes: Bordered Rugs, Wainscoting, Cornices, Beams & Columns
# ---------------------------------------------------------------------------
func add_uv_disc(parent: Node3D, pos: Vector3, rad: float, segs: int, mat_key: String) -> MeshInstance3D:
	# Circular horizontal disc with true radial 0..1 UVs so `sunray_disc` & `mandala_floor` center without CylinderMesh cap offset!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in range(segs):
		var a0: float = float(i) / float(segs) * TAU
		var a1: float = float(i + 1) / float(segs) * TAU
		var p0 := Vector3.ZERO
		var p1 := Vector3(sin(a0) * rad, 0.0, cos(a0) * rad)
		var p2 := Vector3(sin(a1) * rad, 0.0, cos(a1) * rad)
		# CW upward-facing winding in Godot Vulkan: [p0, p2, p1] -> ((p2-p0)x(p1-p0)).y < 0? Wait:
		# Let's check: p1=(0,0,r), p2=(eps,0,r): (p2-p0)x(p1-p0) = (eps,0,r)x(0,0,r) = (0, -eps*r, 0), dot((0,1,0)) < 0 -> CW!
		var uv0 := Vector2(0.5, 0.5)
		var uv1 := Vector2(0.5 + 0.5 * sin(a0), 0.5 + 0.5 * cos(a0))
		var uv2 := Vector2(0.5 + 0.5 * sin(a1), 0.5 + 0.5 * cos(a1))
		for pair: Array in [[p0, uv0], [p2, uv2], [p1, uv1]]:
			st.set_normal(Vector3.UP)
			st.set_uv(pair[1] as Vector2)
			st.add_vertex(pair[0] as Vector3)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.position = pos
	mi.material_override = mat_lib.get_mat(mat_key)
	parent.add_child(mi)
	return mi


func add_bordered_rug(parent: Node3D, pos: Vector3, w: float, d: float, yaw_r: float, rug_mat_key: String = "rug_crimson") -> Node3D:
	# Exact Longsong `ownPiece` rug (`87-ls-interiors.js:377`): UV 0..1 across full top quad so ornate borders frame all 4 edges!
	var holder := Node3D.new()
	holder.position = pos
	holder.rotation.y = yaw_r
	parent.add_child(holder)

	_box(holder, Vector3(0.0, 0.012, 0.0), Vector3(w + 0.08, 0.020, d + 0.08), "cotton_cream")
	var pm := PlaneMesh.new()
	pm.size = Vector2(w, d)
	var pmi := MeshInstance3D.new()
	pmi.mesh = pm
	pmi.position = Vector3(0.0, 0.030, 0.0)
	pmi.material_override = mat_lib.get_mat(rug_mat_key)
	holder.add_child(pmi)
	return holder


func add_room_shell_trim(
	parent: Node3D,
	w: float,
	d: float,
	h: float,
	wt: float,
	front_open_w: float,
	back_open_w: float,
	beam_count_z: int,
	sacred_frieze: bool = false
) -> void:
	var in_w: float = w - wt * 2.0
	var in_d: float = d - wt * 2.0
	var y_floor: float = 0.185
	var dado_h: float = 1.18
	var frieze_k: String = "mosaic_band" if sacred_frieze else "redwash"

	# Left (`-X`) & Right (`+X`) interior wainscoting dado + molded chair-rail + upper cornice frieze (offset 6 mm clear of wall!)
	for sx: float in [-1.0, 1.0]:
		var wx: float = sx * (in_w * 0.5 - 0.046)
		_box(parent, Vector3(wx, y_floor + dado_h * 0.5, 0.0), Vector3(0.08, dado_h, in_d - 0.18), "timber_teak")
		_box(parent, Vector3(wx - sx * 0.03, y_floor + dado_h + 0.04, 0.0), Vector3(0.14, 0.08, in_d - 0.18), "timber_dark")
		_box(parent, Vector3(wx, h - 0.42, 0.0), Vector3(0.07, 0.46, in_d - 0.18), frieze_k)
		_box(parent, Vector3(wx - sx * 0.04, h - 0.14, 0.0), Vector3(0.16, 0.16, in_d - 0.18), "timber_dark")

	# Back (`-Z`) & Front (`+Z`) wainscoting split cleanly around portals!
	var z_specs: Array = [
		[-1.0, back_open_w],
		[1.0, front_open_w],
	]
	for zs_v: Variant in z_specs:
		var zs: Array = zs_v as Array
		var sz_f: float = float(zs[0])
		var open_w: float = float(zs[1])
		var wz: float = sz_f * (in_d * 0.5 - 0.046)
		if open_w <= 0.05:
			_box(parent, Vector3(0.0, y_floor + dado_h * 0.5, wz), Vector3(in_w, dado_h, 0.08), "timber_teak")
			_box(parent, Vector3(0.0, y_floor + dado_h + 0.04, wz - sz_f * 0.03), Vector3(in_w, 0.08, 0.14), "timber_dark")
		else:
			var side_span: float = (in_w - open_w) * 0.5 - 0.12
			if side_span > 0.3:
				for sgn_x: float in [-1.0, 1.0]:
					var cx: float = sgn_x * (open_w * 0.5 + 0.12 + side_span * 0.5)
					_box(parent, Vector3(cx, y_floor + dado_h * 0.5, wz), Vector3(side_span, dado_h, 0.08), "timber_teak")
					_box(parent, Vector3(cx, y_floor + dado_h + 0.04, wz - sz_f * 0.03), Vector3(side_span, 0.08, 0.14), "timber_dark")
			# Carved rosewood doorway jambs & molded lintel architrave
			var portal_h: float = 4.2
			for sgn_j: float in [-1.0, 1.0]:
				_box(parent, Vector3(sgn_j * (open_w * 0.5 + 0.08), y_floor + portal_h * 0.5, sz_f * (d * 0.5 - wt * 0.5)), Vector3(0.18, portal_h, wt + 0.14), "timber_dark")
			_box(parent, Vector3(0.0, y_floor + portal_h + 0.12, sz_f * (d * 0.5 - wt * 0.5)), Vector3(open_w + 0.56, 0.26, wt + 0.20), "timber_dark")
		_box(parent, Vector3(0.0, h - 0.42, wz), Vector3(in_w, 0.46, 0.07), frieze_k)

	# Exposed Carved Ceiling Coffer Beams & Wall Corbels
	var plaster_ceil: MeshInstance3D = _box(parent, Vector3(0.0, h - 0.04, 0.0), Vector3(in_w, 0.08, in_d), "plaster_cream")
	var _kc := plaster_ceil
	for bi: int in range(beam_count_z):
		var bz: float = lerpf(-in_d * 0.40, in_d * 0.40, float(bi) / float(maxi(1, beam_count_z - 1)))
		_box(parent, Vector3(0.0, h - 0.22, bz), Vector3(in_w, 0.30, 0.26), "timber_dark")
		for sx2: float in [-1.0, 1.0]:
			_box(parent, Vector3(sx2 * (in_w * 0.5 - 0.28), h - 0.46, bz), Vector3(0.56, 0.24, 0.30), "timber_teak")
	for lx: float in [-in_w * 0.26, in_w * 0.26]:
		_box(parent, Vector3(lx, h - 0.16, 0.0), Vector3(0.20, 0.20, in_d), "timber_dark")


func add_articulated_column(parent: Node3D, pos: Vector3, rad: float, total_h: float, col_mat_k: String = "marble", collide: bool = true) -> Node3D:
	var col := Node3D.new()
	col.position = pos
	parent.add_child(col)

	var base_h: float = 0.34
	var cap_h: float = 0.44
	var shaft_h: float = maxf(0.8, total_h - base_h - cap_h)

	_box(col, Vector3(0.0, base_h * 0.38, 0.0), Vector3(rad * 2.8, base_h * 0.76, rad * 2.8), "interior_ashlar", collide)
	_cyl(col, Vector3(0.0, base_h * 0.88, 0.0), rad * 1.18, rad * 1.32, base_h * 0.28, 16, "marble_warm")
	_torus(col, Vector3(0.0, base_h + 0.02, 0.0), rad * 0.94, rad * 1.14, "brass")

	var shaft: MeshInstance3D = _cyl(col, Vector3(0.0, base_h + shaft_h * 0.5, 0.0), rad * 0.92, rad * 1.04, shaft_h, 18, col_mat_k)
	if collide:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var cyl_s := CylinderShape3D.new()
		cyl_s.radius = rad * 1.02
		cyl_s.height = total_h
		cs.shape = cyl_s
		sb.add_child(cs)
		shaft.add_child(sb)

	_torus(col, Vector3(0.0, base_h + shaft_h - 0.04, 0.0), rad * 0.88, rad * 1.08, "brass")
	_cyl(col, Vector3(0.0, base_h + shaft_h + cap_h * 0.36, 0.0), rad * 1.42, rad * 0.95, cap_h * 0.58, 16, "marble_warm")
	_box(col, Vector3(0.0, total_h - cap_h * 0.20, 0.0), Vector3(rad * 3.1, cap_h * 0.40, rad * 2.4), "timber_dark")
	return col


# ---------------------------------------------------------------------------
# Longsong-Grade Bookcases (`books.*` PBR Spine Texture + Shelves + Rolling Ladder!)
# ---------------------------------------------------------------------------
func build_longsong_bookcase(
	parent: Node3D,
	pos: Vector3,
	yaw_r: float,
	w: float,
	h: float,
	d: float,
	with_ladder: bool = false,
	ladder_x_frac: float = 0.25,
	collide: bool = true
) -> Node3D:
	# Exact Longsong `ownPiece` formula (`settlements/longsong/src/87-ls-interiors.js:378-382`):
	# 4 rows of book spines per UV V-tile (`tw = 4 * gap`), recessed 5.5 cm inside carved wooden carcass + physical shelf planks!
	var bc := Node3D.new()
	bc.position = pos
	bc.rotation.y = yaw_r
	parent.add_child(bc)

	var plinth_h: float = 0.12
	var crown_h: float = 0.16
	var inner_h: float = maxf(0.8, h - plinth_h - crown_h)
	var n_shelves: int = maxi(2, int(round(inner_h / 0.41)))
	var gap: float = inner_h / float(n_shelves)
	var tw: float = 4.0 * gap
	var inner_w: float = maxf(0.5, w - 0.14)

	# Carved dark-rosewood carcass: back panel, plinth, side cheeks & stepped crown cornice
	_box(bc, Vector3(0.0, h * 0.5, -d * 0.5 + 0.025), Vector3(w, h, 0.05), "timber_dark", collide)
	_box(bc, Vector3(0.0, plinth_h * 0.5, 0.0), Vector3(w + 0.04, plinth_h, d + 0.04), "timber_dark")
	for sx: float in [-1.0, 1.0]:
		_box(bc, Vector3(sx * (w * 0.5 - 0.035), h * 0.5, 0.0), Vector3(0.07, h, d), "timber_dark")
	_box(bc, Vector3(0.0, h - crown_h * 0.5, 0.02), Vector3(w + 0.10, crown_h * 0.65, d + 0.10), "timber_dark")
	_box(bc, Vector3(0.0, h - crown_h * 0.12, 0.04), Vector3(w + 0.18, crown_h * 0.35, d + 0.16), "timber_teak")
	_box(bc, Vector3(0.0, h - crown_h + 0.015, d * 0.5 + 0.025), Vector3(w + 0.06, 0.025, 0.02), "brass")

	# Physical horizontal teak shelf planks at every `gap` pitch + vertical bay mullions!
	for si: int in range(1, n_shelves):
		var sy: float = plinth_h + float(si) * gap
		_box(bc, Vector3(0.0, sy, 0.01), Vector3(inner_w, 0.032, d - 0.04), "timber_teak")

	var n_bays: int = maxi(1, int(round(inner_w / 1.35)))
	for bi: int in range(1, n_bays):
		var bx: float = -inner_w * 0.5 + float(bi) * (inner_w / float(n_bays))
		_box(bc, Vector3(bx, plinth_h + inner_h * 0.5, 0.015), Vector3(0.045, inner_h, d - 0.04), "timber_teak")

	# Recessed Longsong `books.albedo/normal/rough.webp` spine panel (`+Z` face)!
	var qm := QuadMesh.new()
	qm.size = Vector2(inner_w, inner_h)
	var qmi := MeshInstance3D.new()
	qmi.mesh = qm
	qmi.position = Vector3(0.0, plinth_h + inner_h * 0.5, d * 0.5 - 0.055)
	var u_off: float = fposmod(absf(pos.x * 0.37 + pos.z * 0.23), 1.0)
	qmi.material_override = mat_lib.get_books_mat(Vector2(inner_w / tw, inner_h / tw), Vector2(u_off, 0.0))
	bc.add_child(qmi)

	# Optional Rolling Wooden Library Ladder on Brass Rail (`order_library_ladder` style)
	if with_ladder and h >= 2.8:
		var rail_y: float = h - crown_h - 0.08
		_cyl(bc, Vector3(0.0, rail_y, d * 0.5 + 0.06), 0.016, 0.016, w - 0.12, 10, "brass", Vector3(0.0, 0.0, PI * 0.5))
		var lad := Node3D.new()
		var lx: float = clampf(ladder_x_frac, -0.35, 0.35) * w
		lad.position = Vector3(lx, 0.0, d * 0.5 + 0.42)
		lad.rotation.x = -0.21
		bc.add_child(lad)
		var lad_len: float = rail_y / cos(0.21)
		for lsx: float in [-0.21, 0.21]:
			_box(lad, Vector3(lsx, lad_len * 0.5, 0.0), Vector3(0.04, lad_len, 0.065), "timber_warm")
			_torus(lad, Vector3(lsx, lad_len - 0.04, -0.04), 0.022, 0.036, "brass", Vector3(0.0, PI * 0.5, 0.0))
		var n_rungs: int = maxi(5, int(lad_len / 0.30))
		for ri: int in range(1, n_rungs):
			var ry: float = float(ri) * (lad_len / float(n_rungs))
			_cyl(lad, Vector3(0.0, ry, 0.0), 0.016, 0.016, 0.40, 8, "timber_teak", Vector3(0.0, 0.0, PI * 0.5))

	return bc


# ---------------------------------------------------------------------------
# Authentic Jimjam Furniture Catalog Pieces (`krator-master-furniture-jimjam.js`)
# ---------------------------------------------------------------------------
func build_palm_almanac_shelf(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_common_almanac_shelf`: carved teak rack holding palm-leaf almanac bundles tied in red cord
	var sh := Node3D.new()
	sh.position = pos
	sh.rotation.y = yaw_r
	parent.add_child(sh)

	for sx: float in [-0.68, 0.68]:
		_box(sh, Vector3(sx, 0.92, 0.0), Vector3(0.07, 1.84, 0.38), "timber_teak", true)
	_box(sh, Vector3(0.0, 0.92, -0.175), Vector3(1.30, 1.76, 0.03), "timber_warm")
	_box(sh, Vector3(0.0, 1.81, 0.0), Vector3(1.46, 0.07, 0.42), "timber_dark")

	for sy: float in [0.10, 0.52, 0.94, 1.36]:
		_box(sh, Vector3(0.0, sy, 0.0), Vector3(1.30, 0.038, 0.36), "timber_teak")
		for bi: int in range(7):
			var bx: float = -0.51 + float(bi) * 0.17
			var stack_n: int = 2 + ((bi + int(sy * 10.0)) % 2)
			for ki: int in range(stack_n):
				var by_k: float = sy + 0.045 + float(ki) * 0.075
				_box(sh, Vector3(bx, by_k, 0.01), Vector3(0.135, 0.048, 0.28), "palm_paper")
				_box(sh, Vector3(bx, by_k + 0.028, 0.01), Vector3(0.142, 0.012, 0.29), "timber_dark" if ki % 2 == 0 else "timber_warm")
				_box(sh, Vector3(bx, by_k, 0.02), Vector3(0.146, 0.062, 0.018), "robe_crimson")
	return sh


func build_count_wheels_stand(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_common_count_wheels`: The Day-Keeper's Three Interlocking Brass Wheels (Week 7, Thirteen 13, Sun 8)
	var cw := Node3D.new()
	cw.position = pos
	cw.rotation.y = yaw_r
	parent.add_child(cw)

	_box(cw, Vector3(0.0, 0.06, 0.0), Vector3(1.18, 0.12, 0.52), "timber_teak", true)
	for sx: float in [-0.52, 0.52]:
		_box(cw, Vector3(sx, 0.72, -0.04), Vector3(0.08, 1.24, 0.09), "timber_dark")
	_box(cw, Vector3(0.0, 1.34, -0.04), Vector3(1.22, 0.08, 0.12), "timber_dark")

	var centres: Array = [
		[0.0, 1.02, 0.25, 7],
		[-0.23, 0.65, 0.25, 13],
		[0.23, 0.65, 0.25, 8],
	]
	for k: int in range(3):
		var cspec: Array = centres[k] as Array
		var cx: float = float(cspec[0])
		var cy: float = float(cspec[1])
		var rad: float = float(cspec[2])
		var n_sp: int = int(cspec[3])
		var wz: float = -0.03 + float(k) * 0.028
		_torus(cw, Vector3(cx, cy, wz), rad - 0.015, rad + 0.015, "brass", Vector3(PI * 0.5, 0.0, 0.0))
		_cyl(cw, Vector3(cx, cy, wz), 0.028, 0.028, 0.06, 10, "gilt_bronze", Vector3(PI * 0.5, 0.0, 0.0))
		for s: int in range(n_sp):
			var a: float = float(s) * TAU / float(n_sp)
			var spk := Node3D.new()
			spk.position = Vector3(cx, cy, wz)
			spk.rotation.z = a
			cw.add_child(spk)
			_box(spk, Vector3(rad * 0.5, 0.0, 0.0), Vector3(rad, 0.012, 0.012), "brass")
			_box(spk, Vector3(rad + 0.026, 0.0, 0.0), Vector3(0.026, 0.022, 0.014), "robe_crimson" if s == 0 else "iron_rail")

	# Open palm-leaf almanac resting on the base plinth
	_box(cw, Vector3(0.0, 0.135, 0.12), Vector3(0.68, 0.03, 0.24), "palm_paper")
	return cw


func build_scholar_reading_table(parent: Node3D, pos: Vector3, yaw_r: float, w: float, d: float, seed_i: int) -> Node3D:
	var tb := Node3D.new()
	tb.position = pos
	tb.rotation.y = yaw_r
	parent.add_child(tb)

	var top_y: float = 0.78
	# Overhanging beveled honey-teak tabletop + molded rosewood apron + 4 turned legs + H-stretcher
	_box(tb, Vector3(0.0, top_y, 0.0), Vector3(w, 0.058, d), "timber_warm", true)
	_box(tb, Vector3(0.0, top_y - 0.075, 0.0), Vector3(w - 0.18, 0.10, d - 0.18), "timber_dark")

	var lx_off: float = w * 0.5 - 0.18
	var lz_off: float = d * 0.5 - 0.18
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var lp := Vector3(sx * lx_off, 0.0, sz * lz_off)
			_box(tb, lp + Vector3(0.0, 0.05, 0.0), Vector3(0.11, 0.10, 0.11), "timber_dark")
			_cyl(tb, lp + Vector3(0.0, 0.39, 0.0), 0.044, 0.052, 0.66, 12, "timber_teak")
			_sphere(tb, lp + Vector3(0.0, 0.42, 0.0), 0.064, "timber_warm")
			_torus(tb, lp + Vector3(0.0, 0.22, 0.0), 0.040, 0.056, "brass")
		_box(tb, Vector3(sx * lx_off, 0.18, 0.0), Vector3(0.055, 0.055, lz_off * 2.0), "timber_dark")
	_box(tb, Vector3(0.0, 0.18, 0.0), Vector3(lx_off * 2.0, 0.055, 0.065), "timber_dark")

	# Tabletop Props: 2 Open Star-Chart Folios on Lectern Wedges, Armillary Sphere, Closed Tomes, Inkpot & Diya Lamp!
	for fx: float in [-w * 0.27, w * 0.27]:
		var fz_s: float = -0.22 if fx < 0.0 else 0.22
		var folio := Node3D.new()
		folio.position = Vector3(fx, top_y + 0.04, fz_s)
		folio.rotation.y = (0.08 if fx < 0.0 else (PI - 0.08))
		folio.rotation.x = 0.14
		tb.add_child(folio)
		_box(folio, Vector3(0.0, 0.015, 0.0), Vector3(0.62, 0.022, 0.44), "timber_dark")
		_box(folio, Vector3(-0.145, 0.032, 0.0), Vector3(0.27, 0.014, 0.40), "palm_paper", false, Vector3(0.0, 0.0, -0.06))
		_box(folio, Vector3(0.145, 0.032, 0.0), Vector3(0.27, 0.014, 0.40), "palm_paper", false, Vector3(0.0, 0.0, 0.06))
		_torus(folio, Vector3(-0.14, 0.044, 0.0), 0.065, 0.078, "brass")
		_box(folio, Vector3(0.0, 0.038, 0.14), Vector3(0.018, 0.008, 0.24), "robe_crimson")
		# Brass inkpot beside folio
		_cyl(tb, Vector3(fx + 0.40, top_y + 0.06, fz_s - 0.12), 0.032, 0.042, 0.065, 10, "brass")

	# Central Articulated Brass Armillary Celestial Globe on Lathe Stand (connected spindle + gimbal trunnions!)
	var glb_root := Node3D.new()
	glb_root.position = Vector3(0.0, top_y + 0.03, 0.0)
	tb.add_child(glb_root)
	_cyl(glb_root, Vector3(0.0, 0.03, 0.0), 0.18, 0.22, 0.06, 14, "timber_dark")
	_cyl(glb_root, Vector3(0.0, 0.125, 0.0), 0.034, 0.058, 0.14, 12, "brass_dark")
	_cyl(glb_root, Vector3(0.0, 0.20, 0.0), 0.044, 0.038, 0.035, 12, "gilt_bronze")
	var arm_frame := Node3D.new()
	arm_frame.position = Vector3(0.0, 0.52, 0.0)
	arm_frame.rotation.y = 0.30
	glb_root.add_child(arm_frame)
	# Outer vertical meridian ring (`r = 0.31..0.34` -> poles at `y_rel = ±0.325`)
	_torus(arm_frame, Vector3.ZERO, 0.31, 0.34, "brass", Vector3(0.0, 0.0, PI * 0.5))
	# Continuous polar axis spindle through South Pole, central globe, and North Pole finial
	_cyl(arm_frame, Vector3(0.0, 0.02, 0.0), 0.013, 0.015, 0.70, 10, "brass_dark")
	_sphere(arm_frame, Vector3(0.0, 0.375, 0.0), 0.024, "gilt_bronze")
	# Tilted ecliptic ring (`r = 0.265..0.295`) + opposing brass trunnion pins bridging solidly to the meridian ring!
	var eq_sub := Node3D.new()
	eq_sub.rotation.z = 0.38
	arm_frame.add_child(eq_sub)
	_torus(eq_sub, Vector3.ZERO, 0.265, 0.295, "brass_dark")
	_cyl(eq_sub, Vector3(0.0, 0.0, 0.0), 0.011, 0.011, 0.65, 8, "gilt_bronze", Vector3(PI * 0.5, 0.0, 0.0))
	_sphere(arm_frame, Vector3.ZERO, 0.22, "orrery_giant" if seed_i % 2 == 0 else "gilt_bronze")
	_cyl(arm_frame, Vector3(0.0, 0.225, 0.0), 0.032, 0.042, 0.024, 10, "gilt_bronze")
	_cyl(arm_frame, Vector3(0.0, -0.225, 0.0), 0.042, 0.032, 0.024, 10, "gilt_bronze")

	# Stacked leather-bound reference books + glowing brass oil lamp at table corners
	_box(tb, Vector3(-w * 0.38, top_y + 0.06, 0.32), Vector3(0.28, 0.06, 0.22), "robe_crimson", false, Vector3(0.0, 0.18, 0.0))
	_box(tb, Vector3(-w * 0.38, top_y + 0.115, 0.32), Vector3(0.25, 0.05, 0.20), "robe_indigo", false, Vector3(0.0, -0.12, 0.0))
	_cyl(tb, Vector3(w * 0.36, top_y + 0.11, -0.28), 0.07, 0.09, 0.16, 12, "brass")
	_cyl(tb, Vector3(w * 0.36, top_y + 0.22, -0.28), 0.002, 0.022, 0.08, 8, "lamp_flame")

	# 4 Carved Scholar Chairs + 2 Cane Mora Stools arranged naturally around the table
	var seat_mat: String = "robe_crimson" if seed_i % 2 == 0 else "robe_indigo"
	for cx_s: float in [-w * 0.26, w * 0.26]:
		build_scholar_chair(tb, Vector3(cx_s, 0.0, -d * 0.5 - 0.36), 0.0, seat_mat)
		build_scholar_chair(tb, Vector3(cx_s, 0.0, d * 0.5 + 0.36), PI, seat_mat)
	build_cane_mora(tb, Vector3(-w * 0.5 - 0.38, 0.0, 0.0))
	build_cane_mora(tb, Vector3(w * 0.5 + 0.38, 0.0, 0.0))
	return tb


func build_scholar_chair(parent: Node3D, pos: Vector3, yaw_r: float, cushion_mat: String = "robe_crimson") -> Node3D:
	var ch := Node3D.new()
	ch.position = pos
	ch.rotation.y = yaw_r
	parent.add_child(ch)

	var sw: float = 0.52
	var sd: float = 0.48
	var sh_y: float = 0.45
	# Front legs + full-height rear back stiles
	for sx: float in [-1.0, 1.0]:
		_cyl(ch, Vector3(sx * 0.22, sh_y * 0.5, 0.20), 0.026, 0.022, sh_y, 8, "timber_teak")
		_box(ch, Vector3(sx * 0.22, 0.52, -0.21), Vector3(0.048, 1.04, 0.048), "timber_dark")
		_box(ch, Vector3(sx * 0.22, 0.20, 0.0), Vector3(0.032, 0.032, 0.40), "timber_dark")
		# Armrests
		_box(ch, Vector3(sx * 0.23, 0.66, -0.02), Vector3(0.05, 0.038, 0.42), "timber_warm")
		_cyl(ch, Vector3(sx * 0.23, 0.55, 0.16), 0.020, 0.020, 0.20, 8, "timber_teak")

	_box(ch, Vector3(0.0, sh_y, 0.0), Vector3(sw, 0.048, sd), "timber_teak")
	_box(ch, Vector3(0.0, sh_y + 0.042, 0.01), Vector3(sw - 0.05, 0.052, sd - 0.05), cushion_mat)
	# Carved crest rail & pierced `jali` backrest splat
	_box(ch, Vector3(0.0, 0.99, -0.21), Vector3(sw + 0.02, 0.09, 0.045), "timber_warm")
	_box(ch, Vector3(0.0, 0.74, -0.21), Vector3(0.22, 0.36, 0.028), "timber_teak")
	_sphere(ch, Vector3(0.0, 0.99, -0.20), 0.032, "brass")
	return ch


func build_cane_mora(parent: Node3D, pos: Vector3) -> Node3D:
	# `jimjam_poor_mora`: waisted double-frustum woven reed stool with cushioned top
	var mr := Node3D.new()
	mr.position = pos
	parent.add_child(mr)
	_cyl(mr, Vector3(0.0, 0.11, 0.0), 0.13, 0.22, 0.22, 12, "cane_wicker")
	_cyl(mr, Vector3(0.0, 0.32, 0.0), 0.21, 0.13, 0.20, 12, "cane_wicker")
	_torus(mr, Vector3(0.0, 0.22, 0.0), 0.12, 0.145, "robe_crimson")
	_cyl(mr, Vector3(0.0, 0.44, 0.0), 0.215, 0.215, 0.05, 14, "terracotta_pot")
	return mr


func build_canopy_bed(parent: Node3D, pos: Vector3, yaw_r: float, quilt_mat: String = "silk_rose", canopy_mat: String = "silk_turquoise") -> Node3D:
	# `jimjam_common_bed`: Four-poster turned teak bed with turquoise silk canopy & bolsters!
	var bd := Node3D.new()
	bd.position = pos
	bd.rotation.y = yaw_r
	parent.add_child(bd)

	for sx: float in [-0.70, 0.70]:
		for sz: float in [-0.98, 0.98]:
			_cyl(bd, Vector3(sx, 1.08, sz), 0.044, 0.048, 2.16, 12, "timber_teak")
			for ky: float in [0.32, 1.05, 1.78, 2.18]:
				_sphere(bd, Vector3(sx, ky, sz), 0.062, "brass" if ky > 2.0 else "timber_warm")
		_box(bd, Vector3(sx, 0.34, 0.0), Vector3(0.07, 0.14, 1.92), "timber_dark")

	_box(bd, Vector3(0.0, 0.36, 0.0), Vector3(1.42, 0.12, 1.98), "timber_teak", true)
	# Carved headboard (`-Z`) & low footboard (`+Z`)
	_box(bd, Vector3(0.0, 0.74, -0.98), Vector3(1.38, 0.68, 0.06), "timber_warm")
	_box(bd, Vector3(0.0, 1.09, -0.98), Vector3(1.44, 0.07, 0.09), "timber_dark")
	_box(bd, Vector3(0.0, 0.52, 0.98), Vector3(1.38, 0.24, 0.05), "timber_warm")

	# Cotton mattress, folded silk razai quilt & cylindrical bolster
	_box(bd, Vector3(0.0, 0.50, 0.0), Vector3(1.34, 0.16, 1.88), "cotton_cream")
	_box(bd, Vector3(0.0, 0.60, 0.26), Vector3(1.35, 0.06, 1.24), quilt_mat)
	_bolster(bd, Vector3(0.0, 0.66, -0.70), 1.12, 0.095, 0.0, "cotton_cream")

	# Overhead teak canopy frame + turquoise silk tester & looped side valances
	_box(bd, Vector3(0.0, 2.12, 0.0), Vector3(1.48, 0.06, 2.04), "timber_dark")
	_box(bd, Vector3(0.0, 2.07, 0.0), Vector3(1.38, 0.025, 1.94), canopy_mat)
	for sx2: float in [-0.68, 0.68]:
		_box(bd, Vector3(sx2, 1.88, 0.0), Vector3(0.025, 0.36, 1.92), canopy_mat)
	for sz2: float in [-0.97, 0.97]:
		_box(bd, Vector3(0.0, 1.92, sz2), Vector3(1.38, 0.28, 0.025), canopy_mat)
	return bd


func build_charpoy_bunk(parent: Node3D, pos: Vector3, yaw_r: float, quilt_lo: String = "robe_saffron", quilt_hi: String = "robe_indigo") -> Node3D:
	# `jimjam_dorm_bunk`: two string-woven charpoys one above the other on four teak posts, a ladder at the foot and a
	# guard rail along the upper's sides (a dormitory's bunk: 2.0 x 0.9 m, the upper's mattress at 1.60 m; the sleeper
	# spots are `sw_beds.gd`'s LOW_SPOT and HIGH_SPOT)
	var bk := Node3D.new()
	bk.position = pos
	bk.rotation.y = yaw_r
	parent.add_child(bk)
	# the quilts are the library's quilted cloth in the named robe's dye, the gadda its coarse cotton
	var q_lo: String = "quilt_" + quilt_lo.get_slice("_", 1)
	var q_hi: String = "quilt_" + quilt_hi.get_slice("_", 1)
	var hw: float = 0.45
	var hl: float = 1.0
	for sx: float in [-hw + 0.035, hw - 0.035]:
		for sz: float in [-hl + 0.035, hl - 0.035]:
			_box(bk, Vector3(sx, 1.025, sz), Vector3(0.07, 2.05, 0.07), "timber_teak", true)
			_sphere(bk, Vector3(sx, 2.08, sz), 0.05, "timber_warm")
	for deck_y: float in [0.36, 1.44]:
		# the frame: side rails and end rails, the woven string bed, a cotton gadda and a folded quilt and bolster
		for sx2: float in [-hw + 0.035, hw - 0.035]:
			_box(bk, Vector3(sx2, deck_y, 0.0), Vector3(0.06, 0.09, BUNK_FRAME_L), "timber_dark")
		for sz2: float in [-hl + 0.035, hl - 0.035]:
			_box(bk, Vector3(0.0, deck_y, sz2), Vector3(BUNK_FRAME_W, 0.09, 0.06), "timber_dark")
		_box(bk, Vector3(0.0, deck_y + 0.02, 0.0), Vector3(0.80, 0.03, 1.90), "gadda_cotton", true)
		_box(bk, Vector3(0.0, deck_y + 0.09, 0.0), Vector3(0.78, 0.10, 1.86), "gadda_cotton")
		_box(bk, Vector3(0.0, deck_y + 0.155, 0.30), Vector3(0.79, 0.04, 1.10), q_lo if deck_y < 1.0 else q_hi)
		_bolster(bk, Vector3(0.0, deck_y + 0.20, -0.74), 0.66, 0.075, 0.0, "gadda_cotton")
	# head and foot boards, the upper's guard rails (open at the ladder) and the ladder's rungs at the foot
	_box(bk, Vector3(0.0, 0.66, -hl + 0.035), Vector3(0.80, 0.50, 0.04), "timber_warm")
	_box(bk, Vector3(0.0, 1.80, -hl + 0.035), Vector3(0.80, 0.36, 0.04), "timber_warm")
	# the guard rails run from the head post into a stanchion standing on the upper frame where the ladder opens
	var px: float = hw - 0.035
	var g_end: float = 0.52
	for sx3: float in [-px, px]:
		var g0: float = -hl + 0.035
		_box(bk, Vector3(sx3, 1.84, (g0 + g_end) * 0.5), Vector3(0.05, 0.05, g_end - g0), "timber_dark")
		_box(bk, Vector3(sx3, 1.665, g_end), Vector3(0.05, 0.40, 0.05), "timber_teak")
	# the ladder: a stile from the floor to the upper frame, its rungs running from the stile into the foot post
	var st_x: float = SkywatchBeds.LADDER["x0"]
	var lz: float = SkywatchBeds.LADDER["z"]
	_box(bk, Vector3(st_x, 0.95, lz), Vector3(0.05, 1.90, 0.05), "timber_teak")
	for ry: float in (SkywatchBeds.LADDER["rungs"] as Array) + [SkywatchBeds.LADDER["last"]]:
		_box(bk, Vector3((st_x + px) * 0.5, ry, lz), Vector3(px - st_x, SkywatchBeds.LADDER["thick"], 0.045), "timber_teak")
	return bk


const BUNK_FRAME_L := 1.93
const BUNK_FRAME_W := 0.83


func build_takht_divan(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_common_takht`: Carved teak divan with white cotton gadda & indigo/saffron silk bolsters
	var tk := Node3D.new()
	tk.position = pos
	tk.rotation.y = yaw_r
	parent.add_child(tk)

	for sx: float in [-0.86, 0.86]:
		for sz: float in [-0.46, 0.46]:
			_cyl(tk, Vector3(sx, 0.16, sz), 0.05, 0.045, 0.32, 10, "timber_teak")
			_sphere(tk, Vector3(sx, 0.14, sz), 0.068, "timber_warm")
	_box(tk, Vector3(0.0, 0.34, 0.0), Vector3(1.92, 0.09, 1.10), "timber_teak", true)
	_box(tk, Vector3(0.0, 0.34, 0.555), Vector3(1.90, 0.06, 0.015), "brass")
	_box(tk, Vector3(0.0, 0.43, 0.0), Vector3(1.84, 0.09, 1.02), "cotton_cream")
	_bolster(tk, Vector3(0.0, 0.57, -0.36), 1.66, 0.125, 0.0, "robe_indigo")
	_bolster(tk, Vector3(-0.76, 0.54, 0.06), 0.68, 0.095, PI * 0.5, "robe_saffron")
	_bolster(tk, Vector3(0.76, 0.54, 0.06), 0.68, 0.095, PI * 0.5, "robe_saffron")
	return tk


func build_teak_almirah(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_common_almirah`: Double-door carved teak wardrobe with marble top & brass strap hinges
	var al := Node3D.new()
	al.position = pos
	al.rotation.y = yaw_r
	parent.add_child(al)

	_box(al, Vector3(0.0, 0.06, 0.0), Vector3(1.24, 0.12, 0.56), "timber_dark", true)
	_box(al, Vector3(0.0, 0.98, -0.01), Vector3(1.16, 1.72, 0.52), "timber_teak", true)
	_box(al, Vector3(0.0, 1.87, 0.0), Vector3(1.26, 0.06, 0.58), "marble")
	_box(al, Vector3(0.0, 1.95, -0.02), Vector3(1.02, 0.11, 0.42), "timber_dark")

	for sx: float in [-0.28, 0.28]:
		_box(al, Vector3(sx, 0.98, 0.258), Vector3(0.51, 1.58, 0.024), "timber_warm")
		_box(al, Vector3(sx, 1.36, 0.272), Vector3(0.38, 0.56, 0.014), "timber_teak")
		_box(al, Vector3(sx, 0.60, 0.272), Vector3(0.38, 0.56, 0.014), "timber_teak")
		var sgn: float = -1.0 if sx < 0.0 else 1.0
		for hy: float in [0.36, 1.60]:
			_box(al, Vector3(sgn * 0.52, hy, 0.272), Vector3(0.05, 0.11, 0.014), "brass")
		_sphere(al, Vector3(sgn * 0.055, 1.00, 0.282), 0.022, "brass")
	_box(al, Vector3(0.0, 1.00, 0.274), Vector3(0.08, 0.14, 0.010), "brass")
	return al


func build_carved_jali_screen(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_common_carved_screen`: Three-fold pierced rosewood & teak jali room divider
	var sc := Node3D.new()
	sc.position = pos
	sc.rotation.y = yaw_r
	parent.add_child(sc)

	for pi: int in range(3):
		var pan := Node3D.new()
		pan.position = Vector3(-0.58 + float(pi) * 0.58, 0.0, 0.0)
		pan.rotation.y = float(pi - 1) * 0.22
		sc.add_child(pan)
		_box(pan, Vector3(0.0, 0.94, 0.0), Vector3(0.56, 1.84, 0.045), "timber_teak")
		_box(pan, Vector3(0.0, 1.88, 0.0), Vector3(0.60, 0.06, 0.065), "timber_dark")
		for r: int in range(5):
			for c: int in range(3):
				_box(pan, Vector3(float(c - 1) * 0.14, 0.52 + float(r) * 0.24, 0.0), Vector3(0.09, 0.15, 0.062), "timber_dark")
	return sc


func build_banded_brick_hearth(parent: Node3D, pos: Vector3, yaw_r: float, total_h: float, dynamic_lights: Array) -> Node3D:
	# `jimjam_common_chimney_hearth`: Banded-brick Tudor fireplace, marble lintel, Three-Wheels lozenge & glowing fire!
	var hr := Node3D.new()
	hr.position = pos
	hr.rotation.y = yaw_r
	parent.add_child(hr)

	for sx: float in [-0.62, 0.62]:
		_box(hr, Vector3(sx, 0.52, 0.0), Vector3(0.46, 1.04, 0.56), "band_brick", true)
	_box(hr, Vector3(0.0, 0.52, -0.22), Vector3(0.84, 1.04, 0.12), "brick_dark")
	_box(hr, Vector3(0.0, 0.05, 0.02), Vector3(1.86, 0.10, 0.78), "marble")
	_box(hr, Vector3(0.0, 1.12, 0.02), Vector3(1.78, 0.16, 0.64), "marble")
	_box(hr, Vector3(0.0, 1.24, 0.06), Vector3(1.86, 0.07, 0.72), "marble_warm")

	var breast_h: float = maxf(1.4, total_h - 1.28)
	_box(hr, Vector3(0.0, 1.28 + breast_h * 0.5, -0.06), Vector3(1.42, breast_h, 0.44), "band_brick")
	# Carved marble lozenge bearing Jimjam's Three Gold Wheels!
	_box(hr, Vector3(0.0, 2.05, 0.17), Vector3(0.52, 0.52, 0.04), "marble")
	for wi: int in range(3):
		var wa: float = -PI * 0.5 + float(wi) * TAU / 3.0
		_torus(hr, Vector3(cos(wa) * 0.08, 2.05 + sin(wa) * 0.08, 0.195), 0.068, 0.085, "gilt_bronze", Vector3(PI * 0.5, 0.0, 0.0))

	# Logs, glowing embers, flames & brass lota vessel on mantel
	for li: int in range(3):
		_cyl(hr, Vector3(0.0, 0.14 + float(li) * 0.04, -0.04 + float(li - 1) * 0.08), 0.042, 0.045, 0.54, 8, "timber_dark", Vector3(0.0, 0.18 * float(li - 1), PI * 0.5))
	_box(hr, Vector3(0.0, 0.11, -0.04), Vector3(0.62, 0.06, 0.34), "ember_glow")
	_cyl(hr, Vector3(-0.08, 0.28, -0.04), 0.01, 0.16, 0.32, 10, "lamp_flame")
	_cyl(hr, Vector3(0.12, 0.24, -0.02), 0.01, 0.11, 0.24, 10, "ember_glow")
	_cyl(hr, Vector3(0.58, 1.38, 0.08), 0.065, 0.095, 0.22, 12, "brass")

	var fl := OmniLight3D.new()
	fl.position = Vector3(0.0, 0.48, 0.35)
	fl.light_color = Color(1.0, 0.58, 0.22)
	fl.omni_range = 10.5
	fl.light_energy = 1.65
	hr.add_child(fl)
	dynamic_lights.append({"light": fl, "base_energy": 1.65, "phase": pos.x * 0.3 + pos.z * 0.2, "always_on": true})
	return hr


func build_water_jars_stand(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_poor_water_jars`: Twin terracotta matka cooling jars on a carved teak stand
	var wj := Node3D.new()
	wj.position = pos
	wj.rotation.y = yaw_r
	parent.add_child(wj)

	for sx: float in [-0.44, 0.44]:
		for sz: float in [-0.19, 0.19]:
			_box(wj, Vector3(sx, 0.18, sz), Vector3(0.06, 0.36, 0.06), "timber_teak")
	_box(wj, Vector3(0.0, 0.38, 0.0), Vector3(1.02, 0.05, 0.48), "timber_warm", true)
	for jx: float in [-0.26, 0.26]:
		_sphere(wj, Vector3(jx, 0.62, 0.0), 0.21, "terracotta_pot", Vector3(1.0, 1.12, 1.0))
		_cyl(wj, Vector3(jx, 0.85, 0.0), 0.095, 0.080, 0.09, 12, "terracotta_pot")
		_cyl(wj, Vector3(jx, 0.91, 0.0), 0.11, 0.11, 0.025, 12, "brass" if jx > 0.0 else "timber_dark")
	return wj


func build_refectory_trestle_table(parent: Node3D, pos: Vector3, yaw_r: float, w: float, d: float) -> Node3D:
	var rt := Node3D.new()
	rt.position = pos
	rt.rotation.y = yaw_r
	parent.add_child(rt)

	var top_y: float = 0.76
	_box(rt, Vector3(0.0, top_y, 0.0), Vector3(w, 0.06, d), "timber_warm", true)
	_box(rt, Vector3(0.0, top_y - 0.07, 0.0), Vector3(w - 0.24, 0.09, d - 0.24), "timber_dark")
	for tx: float in [-w * 0.36, 0.0, w * 0.36]:
		_box(rt, Vector3(tx, 0.05, 0.0), Vector3(0.14, 0.09, d * 0.82), "timber_dark")
		_cyl(rt, Vector3(tx, 0.39, 0.0), 0.065, 0.085, 0.64, 12, "timber_teak")
	_box(rt, Vector3(0.0, 0.24, 0.0), Vector3(w * 0.80, 0.065, 0.08), "timber_dark")

	# Brass chai samovar, spice bowls, ceramic cups & diya lamp along the table
	_cyl(rt, Vector3(0.0, top_y + 0.19, 0.0), 0.11, 0.14, 0.32, 14, "brass")
	_sphere(rt, Vector3(0.0, top_y + 0.37, 0.0), 0.09, "gilt_bronze")
	for px: float in [-w * 0.28, w * 0.28]:
		_cyl(rt, Vector3(px, top_y + 0.045, -0.24), 0.13, 0.09, 0.04, 12, "marble")
		_cyl(rt, Vector3(px + 0.18, top_y + 0.06, 0.22), 0.04, 0.032, 0.08, 10, "terracotta_pot")

	# Flanking carved timber benches with silk cushions
	for sz: float in [-1.0, 1.0]:
		var bz: float = sz * (d * 0.5 + 0.34)
		_box(rt, Vector3(0.0, 0.44, bz), Vector3(w - 0.30, 0.048, 0.36), "timber_teak")
		_box(rt, Vector3(0.0, 0.48, bz), Vector3(w - 0.38, 0.036, 0.30), "robe_saffron")
		for bx: float in [-w * 0.36, 0.0, w * 0.36]:
			_box(rt, Vector3(bx, 0.22, bz), Vector3(0.07, 0.42, 0.32), "timber_dark")
	return rt


# ---------------------------------------------------------------------------
# Court & Sacred Sanctuary Pieces: Sunray Table, Gilded Gaddi, New Fire Bowl, Banners, Lamps & Chandeliers
# ---------------------------------------------------------------------------
func build_sunray_table(parent: Node3D, pos: Vector3) -> Node3D:
	# `jimjam_court_sunray_table`: Round white marble table with radial red/gold sunray inlay & gilt rim!
	var st := Node3D.new()
	st.position = pos
	parent.add_child(st)

	_cyl(st, Vector3(0.0, 0.04, 0.0), 0.34, 0.38, 0.08, 16, "timber_dark")
	_cyl(st, Vector3(0.0, 0.39, 0.0), 0.08, 0.13, 0.62, 14, "gilt_bronze")
	_sphere(st, Vector3(0.0, 0.42, 0.0), 0.12, "gilt_bronze")
	_cyl(st, Vector3(0.0, 0.74, 0.0), 0.64, 0.62, 0.06, 24, "marble")
	add_uv_disc(st, Vector3(0.0, 0.775, 0.0), 0.59, 28, "sunray_disc")
	_torus(st, Vector3(0.0, 0.76, 0.0), 0.61, 0.65, "gilt_bronze")
	return st


func build_gilded_gaddi(parent: Node3D, pos: Vector3, yaw_r: float) -> Node3D:
	# `jimjam_court_gaddi`: High-Priest's Gilded Gaddi Throne on Inlaid Marble Dais!
	var gd := Node3D.new()
	gd.position = pos
	gd.rotation.y = yaw_r
	parent.add_child(gd)

	_box(gd, Vector3(0.0, 0.12, 0.0), Vector3(2.10, 0.24, 1.45), "marble", true)
	_box(gd, Vector3(0.0, 0.34, -0.04), Vector3(1.76, 0.20, 1.14), "timber_dark")
	_box(gd, Vector3(0.0, 0.50, -0.04), Vector3(1.68, 0.14, 1.06), "silk_rose")
	_box(gd, Vector3(0.0, 1.02, -0.58), Vector3(1.82, 1.24, 0.10), "gilt_bronze")
	var qm := QuadMesh.new()
	qm.size = Vector2(0.76, 0.96)
	var qmi := MeshInstance3D.new()
	qmi.mesh = qm
	qmi.position = Vector3(0.0, 1.08, -0.52)
	qmi.material_override = mat_lib.get_mat("banner_three_wheels")
	gd.add_child(qmi)

	for ci: int in range(5):
		var ca: float = PI * (0.16 + float(ci) * 0.17)
		_sphere(gd, Vector3(cos(ca) * 0.72, 1.62 + sin(ca) * 0.18, -0.58), 0.065, "gilt_bronze")
	_bolster(gd, Vector3(0.0, 0.66, -0.40), 1.48, 0.135, 0.0, "robe_saffron")
	_bolster(gd, Vector3(-0.70, 0.63, 0.08), 0.72, 0.10, PI * 0.5, "robe_indigo")
	_bolster(gd, Vector3(0.70, 0.63, 0.08), 0.72, 0.10, PI * 0.5, "robe_indigo")
	return gd


func build_new_fire_bowl(parent: Node3D, pos: Vector3) -> Node3D:
	# `jimjam_court_new_fire_bowl`: Ceremonial Marble & Brass Bowl of the New Fire!
	var nf := Node3D.new()
	nf.position = pos
	parent.add_child(nf)

	_box(nf, Vector3(0.0, 0.06, 0.0), Vector3(0.92, 0.12, 0.92), "marble", true)
	_cyl(nf, Vector3(0.0, 0.48, 0.0), 0.18, 0.28, 0.72, 16, "marble_warm")
	for bi: int in range(3):
		_torus(nf, Vector3(0.0, 0.30 + float(bi) * 0.18, 0.0), 0.19, 0.23, "brick_ochre" if bi % 2 == 1 else "brick")
	_cyl(nf, Vector3(0.0, 0.98, 0.0), 0.48, 0.18, 0.28, 20, "brass")
	_torus(nf, Vector3(0.0, 1.12, 0.0), 0.45, 0.50, "gilt_bronze")
	_cyl(nf, Vector3(0.0, 1.10, 0.0), 0.42, 0.40, 0.04, 16, "ember_glow")
	_cyl(nf, Vector3(0.0, 1.32, 0.0), 0.02, 0.24, 0.44, 12, "lamp_flame")
	return nf


func build_three_wheels_banner(parent: Node3D, pos: Vector3, yaw_r: float, scale_k: float = 1.0) -> Node3D:
	# `jimjam_court_banner`: Hanging Crimson & Gold Silk Banner of the Three Interlocking Wheels!
	var bn := Node3D.new()
	bn.position = pos
	bn.rotation.y = yaw_r
	bn.scale = Vector3.ONE * scale_k
	parent.add_child(bn)

	_cyl(bn, Vector3(0.0, 2.14, 0.0), 0.026, 0.026, 1.24, 10, "timber_dark", Vector3(0.0, 0.0, PI * 0.5))
	for sx: float in [-0.64, 0.64]:
		_sphere(bn, Vector3(sx, 2.14, 0.0), 0.042, "gilt_bronze")

	var qm := QuadMesh.new()
	qm.size = Vector2(1.06, 1.84)
	var qmi := MeshInstance3D.new()
	qmi.mesh = qm
	qmi.position = Vector3(0.0, 1.20, 0.015)
	qmi.material_override = mat_lib.get_mat("banner_three_wheels")
	bn.add_child(qmi)

	for di: int in range(5):
		var dx: float = -0.40 + float(di) * 0.20
		_box(bn, Vector3(dx, 0.20, 0.012), Vector3(0.12, 0.16, 0.012), "robe_crimson")
		_sphere(bn, Vector3(dx, 0.11, 0.012), 0.024, "gilt_bronze")
	return bn


func build_five_wick_brass_lamp(parent: Node3D, pos: Vector3) -> Node3D:
	# `jimjam_common_brass_lamp`: Standing 1.4m lathe-turned 5-wick brass `diya` lamp with peacock crest!
	var lm := Node3D.new()
	lm.position = pos
	parent.add_child(lm)

	_cyl(lm, Vector3(0.0, 0.04, 0.0), 0.18, 0.24, 0.08, 14, "brass_dark")
	_cyl(lm, Vector3(0.0, 0.58, 0.0), 0.036, 0.052, 1.02, 12, "brass")
	_sphere(lm, Vector3(0.0, 0.62, 0.0), 0.068, "gilt_bronze")
	_cyl(lm, Vector3(0.0, 1.12, 0.0), 0.19, 0.08, 0.08, 16, "brass")
	for wi: int in range(5):
		var wa: float = float(wi) * TAU / 5.0
		_cyl(lm, Vector3(cos(wa) * 0.17, 1.20, sin(wa) * 0.17), 0.004, 0.022, 0.09, 8, "lamp_flame")
	_cyl(lm, Vector3(0.0, 1.24, 0.0), 0.014, 0.018, 0.18, 8, "brass")
	_sphere(lm, Vector3(0.0, 1.36, 0.0), 0.048, "gilt_bronze", Vector3(0.85, 1.35, 0.45))
	return lm


var _chain_link_mesh: TorusMesh = null


func _ensure_chain_link_mesh() -> TorusMesh:
	if _chain_link_mesh == null:
		_chain_link_mesh = TorusMesh.new()
		_chain_link_mesh.inner_radius = 0.036
		_chain_link_mesh.outer_radius = 0.064
		_chain_link_mesh.rings = 10
		_chain_link_mesh.ring_segments = 6
	return _chain_link_mesh


func _add_chain_strand(parent: Node3D, p0: Vector3, p1: Vector3, link_pitch: float = 0.18, link_scale: float = 1.0) -> void:
	var diff: Vector3 = p1 - p0
	var total_len: float = diff.length()
	if total_len < 0.05:
		return
	var holder := Node3D.new()
	var y_ax: Vector3 = diff / total_len
	var x_ax: Vector3 = Vector3.UP.cross(y_ax)
	if x_ax.length_squared() < 1e-4:
		x_ax = Vector3.RIGHT
	else:
		x_ax = x_ax.normalized()
	var z_ax: Vector3 = x_ax.cross(y_ax).normalized()
	holder.transform = Transform3D(Basis(x_ax, y_ax, z_ax), p0)
	parent.add_child(holder)

	# Central core tension rod + alternating 90°-turned wrought-brass chain links!
	_cyl(holder, Vector3(0.0, total_len * 0.5, 0.0), 0.014 * link_scale, 0.014 * link_scale, total_len, 6, "brass_dark")
	var lmesh: TorusMesh = _ensure_chain_link_mesh()
	var bmat: Material = mat_lib.get_mat("brass")
	var n_links: int = clampi(int(round(total_len / maxf(0.08, link_pitch))), 2, 96)
	var step_y: float = total_len / float(n_links)
	for li: int in range(n_links):
		var ly: float = (float(li) + 0.5) * step_y
		var lmi := MeshInstance3D.new()
		lmi.mesh = lmesh
		lmi.position = Vector3(0.0, ly, 0.0)
		lmi.rotation = Vector3(PI * 0.5, (PI * 0.5) if (li % 2 == 1) else 0.0, 0.0)
		lmi.scale = Vector3(0.82 * link_scale, 1.0 * link_scale, 1.55 * link_scale)
		lmi.material_override = bmat
		lmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(lmi)


func build_brass_chandelier(
	parent: Node3D,
	pos: Vector3,
	drop_len: float,
	ring_rad: float,
	interior_lights: Array,
	energy: float = 2.0,
	with_shadow: bool = false
) -> Node3D:
	# Suspended gilt-bronze ring chandelier hanging ALL THE WAY from a gilded ceiling rose on real interlocking brass chains!
	var ch := Node3D.new()
	ch.position = pos
	parent.add_child(ch)

	# Molded ceiling rose & anchor hook embedded flush against ceiling (`y = 0`)
	_cyl(ch, Vector3(0.0, -0.05, 0.0), 0.24, 0.16, 0.10, 14, "gilt_bronze")
	_torus(ch, Vector3(0.0, -0.14, 0.0), 0.05, 0.085, "brass", Vector3(PI * 0.5, 0.0, 0.0))

	var ring_y: float = -drop_len
	var spreader_h: float = minf(maxf(ring_rad * 1.65, 1.15), drop_len * 0.65)
	var spreader_y: float = ring_y + spreader_h
	var chain_sc: float = 1.35 if drop_len > 6.0 else 1.0

	# Main heavy vertical wrought-brass chain from ceiling rose (`y = -0.14`) down to spreader boss (`spreader_y`)!
	if spreader_y < -0.22:
		_add_chain_strand(ch, Vector3(0.0, -0.14, 0.0), Vector3(0.0, spreader_y + 0.10, 0.0), 0.20 * chain_sc, chain_sc)
		if drop_len > 6.0:
			var mid_boss_y: float = (-0.14 + spreader_y) * 0.5
			_sphere(ch, Vector3(0.0, mid_boss_y, 0.0), 0.14, "gilt_bronze")
			_torus(ch, Vector3(0.0, mid_boss_y, 0.0), 0.16, 0.20, "brass")

	# Ornate Spreader Crown (`spreader_y`) + central drop finial + 4 angled chain-link strands to the main lamp ring!
	_sphere(ch, Vector3(0.0, spreader_y, 0.0), 0.13 * chain_sc, "gilt_bronze")
	_torus(ch, Vector3(0.0, spreader_y, 0.0), 0.16 * chain_sc, 0.20 * chain_sc, "brass")
	_cyl(ch, Vector3(0.0, (spreader_y + ring_y) * 0.5, 0.0), 0.018, 0.018, spreader_h, 8, "brass_dark")
	_sphere(ch, Vector3(0.0, ring_y - 0.08, 0.0), 0.13, "gilt_bronze")
	_torus(ch, Vector3(0.0, ring_y, 0.0), ring_rad - 0.045, ring_rad + 0.045, "gilt_bronze")

	for ci: int in range(4):
		var ca: float = PI * 0.25 + float(ci) * PI * 0.5
		var p_top := Vector3(cos(ca) * 0.17 * chain_sc, spreader_y - 0.02, sin(ca) * 0.17 * chain_sc)
		var p_bot := Vector3(cos(ca) * ring_rad, ring_y + 0.03, sin(ca) * ring_rad)
		_add_chain_strand(ch, p_top, p_bot, 0.16, 0.85 * chain_sc)

	var n_cups: int = 8
	for li: int in range(n_cups):
		var la: float = float(li) * TAU / float(n_cups)
		var cp := Vector3(cos(la) * ring_rad, ring_y + 0.05, sin(la) * ring_rad)
		_cyl(ch, cp, 0.065, 0.040, 0.06, 10, "brass")
		_cyl(ch, cp + Vector3(0.0, 0.07, 0.0), 0.004, 0.024, 0.09, 8, "lamp_flame")

	var ol := OmniLight3D.new()
	ol.position = Vector3(0.0, ring_y - 0.22, 0.0)
	ol.light_color = Color(1.0, 0.78, 0.44)
	ol.omni_range = 20.0
	ol.omni_attenuation = 1.15
	ol.light_energy = energy
	ol.shadow_enabled = false
	ol.distance_fade_enabled = true
	ol.distance_fade_begin = 65.0
	ol.distance_fade_length = 25.0
	var _unused_sh := with_shadow
	ch.add_child(ol)
	interior_lights.append({"light": ol, "base_energy": energy})
	return ch


func build_choir_stall_and_lectern(parent: Node3D, pos: Vector3, yaw_r: float, length_m: float) -> Node3D:
	var cs := Node3D.new()
	cs.position = pos
	cs.rotation.y = yaw_r
	parent.add_child(cs)

	# Carved high-back priestly bench (`-X` back, facing `+X` toward center aisle)
	_box(cs, Vector3(-0.32, 0.44, 0.0), Vector3(0.52, 0.055, length_m), "timber_teak", true)
	_box(cs, Vector3(-0.30, 0.49, 0.0), Vector3(0.46, 0.045, length_m - 0.10), "robe_crimson")
	_box(cs, Vector3(-0.56, 0.82, 0.0), Vector3(0.06, 1.24, length_m), "timber_dark")
	_box(cs, Vector3(-0.54, 1.46, 0.0), Vector3(0.12, 0.08, length_m + 0.12), "timber_warm")
	for sz: float in [-length_m * 0.46, 0.0, length_m * 0.46]:
		_box(cs, Vector3(-0.32, 0.34, sz), Vector3(0.56, 0.68, 0.07), "timber_dark")

	# Slanted prayer desk / lectern rail in front (`+X`) with open illuminated lunar liturgy codices!
	_box(cs, Vector3(0.42, 0.50, 0.0), Vector3(0.07, 0.96, length_m), "timber_teak", true)
	_box(cs, Vector3(0.44, 1.00, 0.0), Vector3(0.36, 0.045, length_m + 0.08), "timber_warm", false, Vector3(0.0, 0.0, -0.24))
	for bz: float in [-length_m * 0.30, 0.0, length_m * 0.30]:
		_box(cs, Vector3(0.45, 1.04, bz), Vector3(0.28, 0.024, 0.38), "palm_paper", false, Vector3(0.0, 0.0, -0.24))
	return cs
