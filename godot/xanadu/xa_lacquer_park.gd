extends RefCounted
## Procedural hero builder for Krimsan-Grōbh's Public Lacquer-Panel Park (`ll.timbar`).
##
## A formal 52 x 42 m marble-and-flagstone garden esplanade sitting on a flat cut pad between the
## lakeside garden gate (`xa_garden_gate`) and Krimsan-Grōbh's elaborate Temple of the Decree (`xa_temple_palopo`):
##   - Low whitewashed lime-plaster & dressed-ashlar garden walls (zero corner overlap) with four open cardinal
##     portals flanked by capped stone piers and 5-step dressed stone entry stair flights + ramp colliders
##   - Central reflective turquoise-coped water basin (`14 x 10.6 m`, `wave_mosaic` floor, curbs split cleanly
##     at both bridge portals) spanned by twin stone footbridges (with approach ramps & column-clearing gold rails)
##     onto an octagonal gilded Lacquer Viewing Pavilion (`r = 4.4 m`, 8 crimson columns, properly seated coffer
##     ceiling above capitals, swept double-eave `azure_roof`, `gold_trim` drum & spire, full walkable dais colliders)
##   - Sixteen freestanding Exquisite Lacquer Screen Panels (two 6-panel promenades + 4 grand 4.6 m corner
##     triptych screen pavilions): seated artwork boards (0 daylight gaps), UV-mapped glossy clearcoat lacquer
##     murals via `XaPbrMaterials.make_uv_material`, carved cedar corbel brackets supporting true 4-slope pitched
##     glazed tiled rain-hood canopies
##   - Unobstructed Xanadu park furnishings via `XaFurnish` (pavilion tea carpets/cushions/low table, benches facing
##     panels, planters tucked between screens, prayer wheels flanking E/W portals, corner lamps & lanterns)
##   - 100% Godot 4 clockwise (CW) front-face winding, PBR materials, and `XaShapeBody` box colliders.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")

const SKIRT_D := 2.5


static func _st_new() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	# Godot 4 clockwise (CW) outward front-face winding: (a, c, b) and (a, d, c),
	# so Godot's outward normal (v2 - v0).cross(v1 - v0) == (b - a).cross(c - a).
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(a)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(c)
	st.set_uv(Vector2(1.0, 0.0))
	st.add_vertex(b)
	st.set_uv(Vector2(0.0, 0.0))
	st.add_vertex(a)
	st.set_uv(Vector2(0.0, 1.0))
	st.add_vertex(d)
	st.set_uv(Vector2(1.0, 1.0))
	st.add_vertex(c)


static func _box(st: SurfaceTool, xf: Transform3D, sz: Vector3) -> void:
	var hx := sz.x * 0.5
	var hy := sz.y * 0.5
	var hz := sz.z * 0.5
	var p000 := xf * Vector3(-hx, -hy, -hz)
	var p100 := xf * Vector3(hx, -hy, -hz)
	var p110 := xf * Vector3(hx, hy, -hz)
	var p010 := xf * Vector3(-hx, hy, -hz)
	var p001 := xf * Vector3(-hx, -hy, hz)
	var p101 := xf * Vector3(hx, -hy, hz)
	var p111 := xf * Vector3(hx, hy, hz)
	var p011 := xf * Vector3(-hx, hy, hz)
	_quad(st, p001, p101, p111, p011) # +Z
	_quad(st, p100, p000, p010, p110) # -Z
	_quad(st, p101, p100, p110, p111) # +X
	_quad(st, p000, p001, p011, p010) # -X
	_quad(st, p011, p111, p110, p010) # +Y
	_quad(st, p000, p100, p101, p001) # -Y


static func _add_hipped_hood(st: SurfaceTool, xf: Transform3D, w_bot: float, d_bot: float, w_top: float, d_top: float, y0: float, y1: float) -> void:
	# True 4-slope pitched glazed tiled rain-hood canopy (frustum) with CW outward winding.
	var hb_x := w_bot * 0.5
	var hb_z := d_bot * 0.5
	var ht_x := w_top * 0.5
	var ht_z := d_top * 0.5
	var b00 := xf * Vector3(-hb_x, y0, -hb_z)
	var b10 := xf * Vector3(hb_x, y0, -hb_z)
	var b11 := xf * Vector3(hb_x, y0, hb_z)
	var b01 := xf * Vector3(-hb_x, y0, hb_z)
	var t00 := xf * Vector3(-ht_x, y1, -ht_z)
	var t10 := xf * Vector3(ht_x, y1, -ht_z)
	var t11 := xf * Vector3(ht_x, y1, ht_z)
	var t01 := xf * Vector3(-ht_x, y1, ht_z)
	_quad(st, b01, b11, t11, t01) # +Z slope
	_quad(st, b10, b00, t00, t10) # -Z slope
	_quad(st, b11, b10, t10, t11) # +X hip
	_quad(st, b00, b01, t01, t00) # -X hip
	_quad(st, t01, t11, t10, t00) # top crest (+Y)
	_quad(st, b00, b10, b11, b01) # underside soffit (-Y)


static func _add_oct_prism(st: SurfaceTool, ctr: Vector3, r_bot: float, r_top: float, h: float) -> void:
	var segs := 8
	var y0 := ctr.y
	var y1 := ctr.y + h
	var ct := Vector3(ctr.x, y1, ctr.z)
	var cb := Vector3(ctr.x, y0, ctr.z)
	for i in range(segs):
		var a0 := float(i) * TAU / float(segs) + PI / 8.0
		var a1 := float(i + 1) * TAU / float(segs) + PI / 8.0
		var b0 := Vector3(ctr.x + cos(a0) * r_bot, y0, ctr.z + sin(a0) * r_bot)
		var b1 := Vector3(ctr.x + cos(a1) * r_bot, y0, ctr.z + sin(a1) * r_bot)
		var t0 := Vector3(ctr.x + cos(a0) * r_top, y1, ctr.z + sin(a0) * r_top)
		var t1 := Vector3(ctr.x + cos(a1) * r_top, y1, ctr.z + sin(a1) * r_top)
		_quad(st, b1, b0, t0, t1)
		# Top cap: CW from +Y => (ct, t0, t1)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(ct)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(t0)
		st.set_uv(Vector2(0.0, 1.0))
		st.add_vertex(t1)
		# Bottom cap: CW from -Y => (cb, b1, b0)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(cb)
		st.set_uv(Vector2(0.0, 1.0))
		st.add_vertex(b1)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(b0)


static func _commit_mesh(parent: Node3D, node_name: String, st: SurfaceTool, mat: Material, cast_shadow: bool = true) -> MeshInstance3D:
	st.generate_normals()
	var am := st.commit()
	if am == null or am.get_surface_count() == 0:
		return null
	if mat != null:
		am.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func _make_lacquer_art_mat(hlp: RefCounted, fam: String, tint: Color) -> Material:
	if hlp == null:
		return null
	var m: StandardMaterial3D = hlp.call("make_uv_material", fam, Vector2(1.0, 1.0), tint) as StandardMaterial3D
	if m != null:
		m.roughness = 0.16
		m.metallic = 0.08
		m.clearcoat_enabled = true
		m.clearcoat = 0.82
		m.clearcoat_roughness = 0.10
	return m


static func _add_lacquer_panel(pos: Vector3, ry: float, panel_st: SurfaceTool, roof_st: SurfaceTool,
		st_plinth: SurfaceTool, st_carved: SurfaceTool, st_gold: SurfaceTool, body: StaticBody3D,
		triptych: bool = false) -> void:
	var xf := Transform3D(Basis(Vector3.UP, ry), pos)
	var pw := 4.60 if triptych else 3.60
	var stile_x := pw * 0.5 - 0.22
	var art_w := pw - 0.56
	# Dressed stone lion-block plinth
	_box(st_plinth, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.34, 0.0)), Vector3(pw, 0.68, 0.96))
	# Carved cedar frame stiles, rails & (for corner triptychs) inner cedar mullions
	_box(st_carved, xf * Transform3D(Basis.IDENTITY, Vector3(-stile_x, 2.02, 0.0)), Vector3(0.24, 2.72, 0.28))
	_box(st_carved, xf * Transform3D(Basis.IDENTITY, Vector3(stile_x, 2.02, 0.0)), Vector3(0.24, 2.72, 0.28))
	_box(st_carved, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.78, 0.0)), Vector3(pw - 0.18, 0.20, 0.28))
	_box(st_carved, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 3.30, 0.0)), Vector3(pw - 0.06, 0.22, 0.34))
	if triptych:
		for mx: float in [-0.92, 0.92]:
			_box(st_carved, xf * Transform3D(Basis.IDENTITY, Vector3(mx, 2.04, 0.0)), Vector3(0.14, 2.38, 0.24))
			_box(st_gold, xf * Transform3D(Basis.IDENTITY, Vector3(mx, 2.04, 0.0)), Vector3(0.06, 2.34, 0.26))
	# Beaten-gold corner clasps & continuous cornice beam (zero gap to brackets)
	for sx: float in [-stile_x + 0.12, stile_x - 0.12]:
		for sy: float in [0.94, 3.12]:
			_box(st_gold, xf * Transform3D(Basis.IDENTITY, Vector3(sx, sy, 0.0)), Vector3(0.14, 0.14, 0.30))
	_box(st_gold, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 3.45, 0.0)), Vector3(pw + 0.08, 0.10, 0.36))
	# Carved cedar corbel brackets structurally carrying the rain-hood eaves (y = 3.32..3.54, zero floating gap!)
	var n_br := 4 if triptych else 3
	for bi in range(n_br):
		var bx := lerpf(-stile_x + 0.15, stile_x - 0.15, float(bi) / float(n_br - 1))
		_box(st_carved, xf * Transform3D(Basis.IDENTITY, Vector3(bx, 3.44, 0.0)), Vector3(0.16, 0.24, 1.18))
	# Double-sided UV-mapped glossy lacquer artwork board seated snugly inside the rabbet (0 daylight gap!)
	_box(panel_st, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 2.04, 0.0)), Vector3(art_w, 2.38, 0.16))
	# True 4-slope pitched glazed tiled rain-hood canopy seated directly onto the brackets (y = 3.50..4.20)
	_add_hipped_hood(roof_st, xf, pw + 0.72, 1.62, pw - 0.24, 0.24, 3.50, 4.18)
	# Gold ridge beam & upturned corner end-caps flush on the crest
	_box(st_gold, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 4.21, 0.0)), Vector3(pw - 0.14, 0.12, 0.18))
	for rx: float in [-(pw - 0.12) * 0.5, (pw - 0.12) * 0.5]:
		_box(st_gold, xf * Transform3D(Basis.IDENTITY, Vector3(rx, 4.29, 0.0)), Vector3(0.16, 0.18, 0.22))
	# Solid box collider for the screen plinth + frame
	var col := BoxShape3D.new()
	col.size = Vector3(pw, 3.6, 0.96)
	body.call("queue_shape", col, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 1.80, 0.0)))


static func _add_portal_stairs(st_plinth: SurfaceTool, st_gold: SurfaceTool, body: StaticBody3D,
		pos: Vector3, rot_y: float, stair_w: float) -> void:
	var xf := Transform3D(Basis(Vector3.UP, rot_y), pos)
	# Flanking stone portal piers with gold finial caps
	for sx: float in [-(stair_w * 0.5 + 0.45), stair_w * 0.5 + 0.45]:
		_box(st_plinth, xf * Transform3D(Basis.IDENTITY, Vector3(sx, 0.78, -0.20)), Vector3(0.84, 1.65, 0.84))
		_box(st_gold, xf * Transform3D(Basis.IDENTITY, Vector3(sx, 1.68, -0.20)), Vector3(0.44, 0.32, 0.44))
	# 5 dressed stone steps descending cleanly from esplanade deck (y = 0.12) down to -0.78 m
	for si in range(5):
		var top_y := 0.12 - float(si) * 0.18
		var dz := 0.20 + float(si) * 0.40
		_box(st_plinth, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, top_y - 0.48, dz)), Vector3(stair_w + float(si) * 0.20, 0.96, 0.44))
	# Smooth sloped walkable ramp collider
	var ramp_col := BoxShape3D.new()
	ramp_col.size = Vector3(stair_w + 0.4, 0.26, 2.35)
	var r_xf := xf * Transform3D(Basis(Vector3.RIGHT, 0.40), Vector3(0.0, -0.36, 1.05))
	body.call("queue_shape", ramp_col, r_xf)


static func build(parent: Node3D, spec: Dictionary, h_fn: Callable) -> Dictionary:
	var px := float(spec.get("x", 0.0))
	var pz := float(spec.get("z", 96.0))
	var ry_root := float(spec.get("ry", 0.0))
	var park_w := float(spec.get("w", 52.0))
	var park_d := float(spec.get("d", 42.0))
	var base_y := float(h_fn.call(px, pz)) if h_fn.is_valid() else float(spec.get("y", 0.0))

	var pal := XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var root := Node3D.new()
	root.name = "LacquerPanelPark"
	root.position = Vector3(px, base_y, pz)
	root.rotation.y = ry_root
	parent.add_child(root)

	var body: StaticBody3D = XaShapeBody.new()
	body.name = "LacquerParkColliders"
	root.add_child(body)

	var st_plinth := _st_new()
	var st_flag := _st_new()
	var st_marble := _st_new()
	var st_white := _st_new()
	var st_carved := _st_new()
	var st_gold := _st_new()
	var st_teal := _st_new()
	var st_wave := _st_new()
	var st_crimson := _st_new()
	var st_azure_roof := _st_new()
	var st_celadon_roof := _st_new()
	var st_coffer := _st_new()
	# Five distinct glossy UV-mapped lacquer artwork groups
	var st_art_temple := _st_new()
	var st_art_dream := _st_new()
	var st_art_crimson := _st_new()
	var st_art_turq := _st_new()
	var st_art_mandala := _st_new()
	var art_sts: Array = [st_art_temple, st_art_crimson, st_art_dream, st_art_turq, st_art_mandala]

	# 1. Stepped stone esplanade terrace & central marble plaza
	_box(st_plinth, Transform3D(Basis.IDENTITY, Vector3(0.0, -SKIRT_D * 0.5, 0.0)), Vector3(park_w, SKIRT_D, park_d))
	_box(st_flag, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.06, 0.0)), Vector3(park_w - 0.8, 0.12, park_d - 0.8))
	_box(st_marble, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.14, 0.0)), Vector3(24.0, 0.08, 18.0))
	var deck_col := BoxShape3D.new()
	deck_col.size = Vector3(park_w, 0.40, park_d)
	body.call("queue_shape", deck_col, Transform3D(Basis.IDENTITY, Vector3(0.0, -0.08, 0.0)))

	# 2. Low limewashed garden perimeter balustrades (E/W trimmed short of corners -> 0 coplanar Z-fighting)
	var hw := park_w * 0.5 - 0.6
	var hd := park_d * 0.5 - 0.6
	var portal_half := 4.4
	var seg_x := hw - portal_half
	var seg_z := hd - portal_half - 0.56
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var wx := sx * (portal_half + seg_x * 0.5)
			var wz := sz * hd
			_box(st_white, Transform3D(Basis.IDENTITY, Vector3(wx, 0.65, wz)), Vector3(seg_x, 1.10, 0.55))
			_box(st_plinth, Transform3D(Basis.IDENTITY, Vector3(wx, 1.27, wz)), Vector3(seg_x + 0.06, 0.14, 0.72))
			var col_x := BoxShape3D.new()
			col_x.size = Vector3(seg_x, 1.34, 0.72)
			body.call("queue_shape", col_x, Transform3D(Basis.IDENTITY, Vector3(wx, 0.67, wz)))

			var ex := sx * hw
			var ez := sz * (portal_half + seg_z * 0.5)
			_box(st_white, Transform3D(Basis.IDENTITY, Vector3(ex, 0.65, ez)), Vector3(0.55, 1.10, seg_z))
			_box(st_plinth, Transform3D(Basis.IDENTITY, Vector3(ex, 1.27, ez)), Vector3(0.72, 0.14, seg_z))
			var col_z := BoxShape3D.new()
			col_z.size = Vector3(0.72, 1.34, seg_z)
			body.call("queue_shape", col_z, Transform3D(Basis.IDENTITY, Vector3(ex, 0.67, ez)))

	# Four dressed-stone cardinal portal stair flights + ramp colliders
	_add_portal_stairs(st_plinth, st_gold, body, Vector3(0.0, 0.0, -park_d * 0.5), PI, 8.2)
	_add_portal_stairs(st_plinth, st_gold, body, Vector3(0.0, 0.0, park_d * 0.5), 0.0, 8.2)
	_add_portal_stairs(st_plinth, st_gold, body, Vector3(-park_w * 0.5, 0.0, 0.0), -PI * 0.5, 8.2)
	_add_portal_stairs(st_plinth, st_gold, body, Vector3(park_w * 0.5, 0.0, 0.0), PI * 0.5, 8.2)

	# 3. Reflective turquoise-coped basin (curbs split cleanly at bridges -> 0 Z-fighting) + walkable twin footbridges
	_box(st_wave, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.16, 0.0)), Vector3(14.0, 0.08, 10.6))
	var curb_seg_w := 5.80
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var cx_c := sx * (1.65 + curb_seg_w * 0.5)
			var cz_c := sz * 5.5
			_box(st_teal, Transform3D(Basis.IDENTITY, Vector3(cx_c, 0.34, cz_c)), Vector3(curb_seg_w, 0.38, 0.55))
			var c_ns := BoxShape3D.new()
			c_ns.size = Vector3(curb_seg_w, 0.42, 0.58)
			body.call("queue_shape", c_ns, Transform3D(Basis.IDENTITY, Vector3(cx_c, 0.34, cz_c)))
	for sx: float in [-1.0, 1.0]:
		_box(st_teal, Transform3D(Basis.IDENTITY, Vector3(sx * 7.2, 0.34, 0.0)), Vector3(0.55, 0.38, 10.45))
		var c_ew := BoxShape3D.new()
		c_ew.size = Vector3(0.58, 0.42, 10.50)
		body.call("queue_shape", c_ew, Transform3D(Basis.IDENTITY, Vector3(sx * 7.2, 0.34, 0.0)))
	# Twin cardinal bridges + approach steps/ramps + column-clearing gold railings (`x = ±1.68, z = ±4.25..6.05`)
	var br_col := BoxShape3D.new()
	br_col.size = Vector3(3.2, 0.24, 2.55)
	var rail_col := BoxShape3D.new()
	rail_col.size = Vector3(0.18, 0.62, 1.85)
	var app_ramp := BoxShape3D.new()
	app_ramp.size = Vector3(3.2, 0.20, 1.45)
	for s_b: float in [-1.0, 1.0]:
		var bz := s_b * 5.05
		_box(st_marble, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.48, bz)), Vector3(3.2, 0.24, 2.55))
		body.call("queue_shape", br_col, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.48, bz)))
		# Stepped outer marble apron ascending smoothly from plaza (0.18 m) to bridge top (0.60 m)
		_box(st_marble, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.36, s_b * 6.60)), Vector3(3.2, 0.24, 0.60))
		_box(st_marble, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.24, s_b * 7.15)), Vector3(3.2, 0.16, 0.55))
		var tilt := -0.28 * s_b
		body.call("queue_shape", app_ramp, Transform3D(Basis(Vector3.RIGHT, tilt), Vector3(0.0, 0.34, s_b * 6.80)))
		# Gold railings clear of pavilion entry columns (columns sit at x=+-1.55, z=+-3.74; rails start at |z|=4.22)
		for rx_r: float in [-1.66, 1.66]:
			_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(rx_r, 0.86, s_b * 5.15)), Vector3(0.14, 0.56, 1.84))
			body.call("queue_shape", rail_col, Transform3D(Basis.IDENTITY, Vector3(rx_r, 0.86, s_b * 5.15)))

	# 4. Central Octagonal Gilded Lacquer Viewing Pavilion (protected silhouette & palette; fixed coffer + dais colliders!)
	var r_pav := 4.4
	_add_oct_prism(st_marble, Vector3(0.0, 0.16, 0.0), r_pav + 0.55, r_pav + 0.35, 0.48)
	var pav_y := 0.64
	# Walkable octagonal pavilion dais colliders (top y = 0.64)
	var dais_col := BoxShape3D.new()
	dais_col.size = Vector3(6.8, 0.48, 6.8)
	body.call("queue_shape", dais_col, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.40, 0.0)))
	body.call("queue_shape", dais_col, Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0.0, 0.40, 0.0)))
	var col_h := 3.8
	var col_shape := BoxShape3D.new()
	col_shape.size = Vector3(0.36, col_h, 0.36)
	for oi in range(8):
		var oa := float(oi) * TAU / 8.0 + PI / 8.0
		var cp := Vector3(cos(oa) * (r_pav - 0.35), pav_y + col_h * 0.5, sin(oa) * (r_pav - 0.35))
		_box(st_crimson, Transform3D(Basis.IDENTITY, cp), Vector3(0.32, col_h, 0.32))
		_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(cp.x, pav_y + 0.12, cp.z)), Vector3(0.44, 0.24, 0.44))
		_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(cp.x, pav_y + col_h - 0.12, cp.z)), Vector3(0.44, 0.24, 0.44))
		body.call("queue_shape", col_shape, Transform3D(Basis.IDENTITY, cp))
	# Coffered inner ceiling cleanly seated ABOVE column capitals (`y = pav_y + col_h = 4.44..4.66 m`, zero clipping!)
	var roof_y := pav_y + col_h
	_add_oct_prism(st_coffer, Vector3(0.0, roof_y, 0.0), r_pav + 0.22, r_pav + 0.22, 0.22)
	_add_oct_prism(st_azure_roof, Vector3(0.0, roof_y + 0.22, 0.0), r_pav + 1.45, r_pav * 0.66, 1.55)
	_add_oct_prism(st_gold, Vector3(0.0, roof_y + 1.77, 0.0), r_pav * 0.68, r_pav * 0.68, 0.42)
	_add_oct_prism(st_azure_roof, Vector3(0.0, roof_y + 2.19, 0.0), r_pav * 0.92, 0.35, 1.85)
	_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(0.0, roof_y + 4.56, 0.0)), Vector3(0.34, 1.25, 0.34))

	# 5. Sixteen Exquisite Freestanding Lacquer Panels (12 promenade panels + 4 grand 4.6 m corner triptychs)
	var panel_idx := 0
	for side_x: float in [-16.0, 16.0]:
		var ry_p := PI * 0.5 if side_x < 0.0 else -PI * 0.5
		for zi in range(6):
			var pz_p := -13.5 + float(zi) * 5.4
			var pst: SurfaceTool = art_sts[panel_idx % art_sts.size()] as SurfaceTool
			var rst := st_azure_roof if (panel_idx % 2 == 0) else st_celadon_roof
			_add_lacquer_panel(Vector3(side_x, 0.12, pz_p), ry_p, pst, rst, st_plinth, st_carved, st_gold, body, false)
			panel_idx += 1
	for cx: float in [-10.0, 10.0]:
		for cz: float in [-15.8, 15.8]:
			var ry_c := 0.0 if cz < 0.0 else PI
			var pst: SurfaceTool = art_sts[panel_idx % art_sts.size()] as SurfaceTool
			var rst := st_celadon_roof if (panel_idx % 2 == 0) else st_azure_roof
			_add_lacquer_panel(Vector3(cx, 0.12, cz), ry_c, pst, rst, st_plinth, st_carved, st_gold, body, true)
			panel_idx += 1

	# Commit architectural meshes using world-metre triplanar PBR & glossy UV-mapped clearcoat lacquer panels
	_commit_mesh(root, "ParkStonePlinth", st_plinth, pal.get("ashlar_plinth") as Material)
	_commit_mesh(root, "ParkFlagstone", st_flag, pal.get("flagstone") as Material, false)
	_commit_mesh(root, "ParkMarblePlaza", st_marble, pal.get("marble_floor") as Material, false)
	_commit_mesh(root, "ParkBalustrade", st_white, pal.get("white_stucco") as Material)
	_commit_mesh(root, "ParkCarvedFrames", st_carved, pal.get("carved_wood") as Material)
	_commit_mesh(root, "ParkGoldTrim", st_gold, pal.get("gold_trim") as Material)
	_commit_mesh(root, "ParkTealCoping", st_teal, pal.get("teal_tile") as Material)
	_commit_mesh(root, "ParkWaterBasin", st_wave, pal.get("wave_mosaic") as Material, false)
	_commit_mesh(root, "ParkCrimsonCols", st_crimson, pal.get("temple_tile_crimson") as Material)
	_commit_mesh(root, "ParkAzureRoofs", st_azure_roof, pal.get("azure_roof") as Material)
	_commit_mesh(root, "ParkCeladonRoofs", st_celadon_roof, pal.get("celadon_roof") as Material)
	_commit_mesh(root, "ParkCofferCeiling", st_coffer, pal.get("temple_coffer") as Material)
	_commit_mesh(root, "LacquerPanelsTemple", st_art_temple, _make_lacquer_art_mat(hlp, "wall.mural.temple", Color(0.92, 0.78, 0.50)))
	_commit_mesh(root, "LacquerPanelsDream", st_art_dream, _make_lacquer_art_mat(hlp, "wall.mural.dream", Color(0.28, 0.44, 0.72)))
	_commit_mesh(root, "LacquerPanelsCrimson", st_art_crimson, _make_lacquer_art_mat(hlp, "patterns/xanadu/temple-tile-prismatic", Color(0.56, 0.08, 0.07)))
	_commit_mesh(root, "LacquerPanelsTurquoise", st_art_turq, _make_lacquer_art_mat(hlp, "patterns/xanadu/temple-tile-prismatic", Color(0.10, 0.50, 0.52)))
	_commit_mesh(root, "LacquerPanelsMandala", st_art_mandala, _make_lacquer_art_mat(hlp, "ceiling.coffer.mandala", Color(0.86, 0.64, 0.24)))

	# 6. Unobstructed Xanadu garden & pavilion furnishings via XaFurnish
	var furn_recs: Array = []
	# Viewing pavilion interior (uncluttered tea circle; tall lamps moved to basin corners)
	furn_recs.append({"key": "xanadu_court_carpet", "x": 0.0, "y": pav_y + 0.02, "z": 0.0, "ry": 0.0, "room": "pavilion"})
	furn_recs.append({"key": "xanadu_court_low_table", "x": 0.0, "y": pav_y + 0.02, "z": 0.0, "ry": 0.0, "room": "pavilion"})
	for ci in range(4):
		var ca := float(ci) * PI * 0.5 + 0.35
		furn_recs.append({"key": "xanadu_court_floor_cushions", "x": cos(ca) * 1.75, "y": pav_y + 0.02, "z": sin(ca) * 1.75, "ry": -ca, "room": "pavilion"})
	for bx_l: float in [-7.1, 7.1]:
		for bz_l: float in [-5.4, 5.4]:
			furn_recs.append({"key": "xanadu_court_lamp", "x": bx_l, "y": 0.53, "z": bz_l, "ry": 0.0, "room": "basin"})

	# Promenade benches facing panels (`x = ±11.0`, leaving `3.8 m` completely clear panel-viewing aisle!)
	for bx: float in [-11.0, 11.0]:
		var ry_b := -PI * 0.5 if bx < 0.0 else PI * 0.5
		for bz_p: float in [-10.8, -3.6, 3.6, 10.8]:
			furn_recs.append({"key": "xanadu_common_bench", "x": bx, "y": 0.13, "z": bz_p, "ry": ry_b, "room": "park"})
	# Planters tucked cleanly inline between panel ends & outer garden bays (zero aisle obstructions!)
	for px_p: float in [-16.0, 16.0]:
		for pz_p: float in [-16.4, 16.4]:
			furn_recs.append({"key": "xanadu_common_planter", "x": px_p, "y": 0.13, "z": pz_p, "ry": 0.0, "room": "park"})
	for px_o: float in [-21.4, 21.4]:
		for pz_o: float in [-12.0, 12.0]:
			furn_recs.append({"key": "xanadu_common_planter", "x": px_o, "y": 0.13, "z": pz_o, "ry": 0.0, "room": "park"})
	# Prayer wheels flanking East & West portals (keeping the central N/S temple vista completely wide open!)
	for px_w: float in [-21.2, 21.2]:
		var ry_w := PI * 0.5 if px_w < 0.0 else -PI * 0.5
		for pz_w: float in [-6.6, 6.6]:
			furn_recs.append({"key": "xanadu_common_prayer_wheels", "x": px_w, "y": 0.13, "z": pz_w, "ry": ry_w, "room": "park"})
	for lx: float in [-22.0, 22.0]:
		for lz: float in [-17.2, 17.2]:
			furn_recs.append({"key": "xanadu_lantern_post", "x": lx, "y": 0.13, "z": lz, "ry": 0.0, "room": "park"})

	var furn := XaFurnish.new()
	var fn_node := furn.draw(root, furn_recs, "LacquerParkFurniture", true, 90.0)
	var pcs := int((furn.stats as Dictionary).get("pieces", 0)) if fn_node != null else 0
	return {"node": root, "panels": panel_idx, "furniture_pieces": pcs, "colliders": body.shape_count}
