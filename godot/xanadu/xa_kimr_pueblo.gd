extends RefCounted
## Procedural hero builder for Shel-Hīru's Great Round Pueblo (`y Rawnd-Haws`, `ll.shel-hirw`).
##
## Descended from Kimr champions who marched east during the Great Lizardman Invasion (LORE.md §6.13, §6.24):
##   - 3-tier rounded kaolin-whitewashed earthen pueblo built on snapped 24-gon radial rings around a
##     circular inner courtyard (`r_in = 14.5 m`, `r_out = 25.0 m`), anchored into a level hero pad (`-2.5 m` skirt)
##   - Dressed-stone lakeside north entry stair flight (`-z`) into a timber-vaulted gateway passage (5 tangential
##     cedar cross-lintels on masonry corbel piers + plank soffit flush with Tier 2)
##   - Shaded radial courtyard colonnade arcade (`r = 12.3 m` posts supporting a continuous cedar ring architrave
##     and covered gallery roof tied into Tier 1), deeply recessed cedar doorways, turquoise courtyard alcoves,
##     Kimr adobe windows across all 3 tiers, rooftop chimney pots, horn-capped vigas, 7 wall-seated lashed ladders,
##     and a walkable curved adobe stair rising onto Tier 1's circular roof terrace
##   - Central circular glyptodont-shell kiva / council pavilion (`r = 5.4 m`, cedar ring lintel + radial eaves
##     brackets supporting a closed, non-Z-fighting ribbed carapace dome + Xanadu trim)
##   - Furnished in Xanadu style via `XaFurnish` (low council firepit, carpets, divans, carved low tables, floor
##     cushions, prayer wheels, chests, lamps, planters, and inward-facing outer `xanadu_trade_glyptodont_stall`s)
##   - 100% Godot 4 clockwise (CW) front-face winding, world-metre triplanar PBR (`XaPbrMaterials`), and tight
##     `XaShapeBody` box colliders (0 ConcavePolygonShape3D trimeshes).

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")

const SEG_N := 24
const GATE_SEG_A := 17   # lakeside (-z) gateway spans segments 17..18 (~7.5 m wide opening)
const GATE_SEG_B := 18
const TIER1_H := 4.2
const TIER2_H := 3.8
const TIER3_H := 3.6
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


static func _add_ring_wedge(st: SurfaceTool, a0: float, a1: float, r_in: float, r_out: float, y0: float, y1: float,
		cap_start: bool = false, cap_end: bool = false) -> void:
	var c0 := cos(a0)
	var s0 := sin(a0)
	var c1 := cos(a1)
	var s1 := sin(a1)
	var i00 := Vector3(c0 * r_in, y0, s0 * r_in)
	var i10 := Vector3(c1 * r_in, y0, s1 * r_in)
	var i01 := Vector3(c0 * r_in, y1, s0 * r_in)
	var i11 := Vector3(c1 * r_in, y1, s1 * r_in)
	var o00 := Vector3(c0 * r_out, y0, s0 * r_out)
	var o10 := Vector3(c1 * r_out, y0, s1 * r_out)
	var o01 := Vector3(c0 * r_out, y1, s0 * r_out)
	var o11 := Vector3(c1 * r_out, y1, s1 * r_out)
	# Outer wall (facing +radial)
	_quad(st, o10, o00, o01, o11)
	# Inner courtyard wall (facing -radial)
	_quad(st, i00, i10, i11, i01)
	# Top terrace deck (+Y)
	_quad(st, o01, i01, i11, o11)
	# Underside (-Y)
	_quad(st, i00, o00, o10, i10)
	if cap_start:
		_quad(st, o00, i00, i01, o01)
	if cap_end:
		_quad(st, i10, o10, o11, i11)


static func _add_disc(st: SurfaceTool, r: float, y0: float, y1: float, segs: int = SEG_N) -> void:
	var c_top := Vector3(0.0, y1, 0.0)
	var c_bot := Vector3(0.0, y0, 0.0)
	for i in range(segs):
		var a0 := float(i) * TAU / float(segs)
		var a1 := float(i + 1) * TAU / float(segs)
		var p0t := Vector3(cos(a0) * r, y1, sin(a0) * r)
		var p1t := Vector3(cos(a1) * r, y1, sin(a1) * r)
		var p0b := Vector3(cos(a0) * r, y0, sin(a0) * r)
		var p1b := Vector3(cos(a1) * r, y0, sin(a1) * r)
		# Top cap: CW from +Y => (c_top, p0t, p1t)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(c_top)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(p0t)
		st.set_uv(Vector2(0.0, 1.0))
		st.add_vertex(p1t)
		# Bottom cap: CW from -Y => (c_bot, p1b, p0b)
		st.set_uv(Vector2(0.5, 0.5))
		st.add_vertex(c_bot)
		st.set_uv(Vector2(0.0, 1.0))
		st.add_vertex(p1b)
		st.set_uv(Vector2(1.0, 1.0))
		st.add_vertex(p0b)
		# Perimeter wall (+radial)
		_quad(st, p1b, p0b, p0t, p1t)


static func _add_shell_dome(st_shell: SurfaceTool, st_rib: SurfaceTool, r_base: float, y_base: float, dome_h: float, segs: int = 16) -> void:
	# Closed-apex ribbed carapace dome with separate inset interior ceiling (-0.16 m radial, -0.12 m Y)
	# and +0.04 m proud bronze osteoderm rib rings -> zero Z-fighting and zero apex hole.
	var rings := 6
	for ri in range(rings):
		var t0 := float(ri) / float(rings)
		var t1 := float(ri + 1) / float(rings)
		var ph0 := t0 * PI * 0.5
		var ph1 := t1 * PI * 0.5
		var r0 := r_base * cos(ph0)
		var r1 := maxf(0.02, r_base * cos(ph1))
		var y0 := y_base + dome_h * sin(ph0)
		var y1 := y_base + dome_h * sin(ph1)
		# Inner ceiling shell offset inward cleanly
		var ri0 := maxf(0.02, (r_base - 0.16) * cos(ph0))
		var ri1 := maxf(0.02, (r_base - 0.16) * cos(ph1))
		var yi0 := (y_base - 0.12) + (dome_h - 0.14) * sin(ph0)
		var yi1 := (y_base - 0.12) + (dome_h - 0.14) * sin(ph1)
		var is_rib := (ri == 0 or ri == 2 or ri == 4)
		var rr0 := r0 + 0.045
		var rr1 := r1 + 0.045
		for si in range(segs):
			var a0 := float(si) * TAU / float(segs)
			var a1 := float(si + 1) * TAU / float(segs)
			var c0 := cos(a0)
			var s0 := sin(a0)
			var c1 := cos(a1)
			var s1 := sin(a1)
			# Outer carapace shell (+outward)
			var p00 := Vector3(c0 * r0, y0, s0 * r0)
			var p10 := Vector3(c1 * r0, y0, s1 * r0)
			var p01 := Vector3(c0 * r1, y1, s0 * r1)
			var p11 := Vector3(c1 * r1, y1, s1 * r1)
			_quad(st_shell, p10, p00, p01, p11)
			# Proud bronze osteoderm rib band (+0.045 m proud, zero coplanar overlap)
			if is_rib:
				var q00 := Vector3(c0 * rr0, y0 + 0.01, s0 * rr0)
				var q10 := Vector3(c1 * rr0, y0 + 0.01, s1 * rr0)
				var q01 := Vector3(c0 * rr1, y1 - 0.01, s0 * rr1)
				var q11 := Vector3(c1 * rr1, y1 - 0.01, s1 * rr1)
				_quad(st_rib, q10, q00, q01, q11)
			# Separate inset inner ceiling shell (facing inward/downward)
			var n00 := Vector3(c0 * ri0, yi0, s0 * ri0)
			var n10 := Vector3(c1 * ri0, yi0, s1 * ri0)
			var n01 := Vector3(c0 * ri1, yi1, s0 * ri1)
			var n11 := Vector3(c1 * ri1, yi1, s1 * ri1)
			_quad(st_shell, n00, n10, n11, n01)
		# Rim fascia closing the 0.16 m shell thickness along the base eave
		if ri == 0:
			for si in range(segs):
				var a0 := float(si) * TAU / float(segs)
				var a1 := float(si + 1) * TAU / float(segs)
				var o0 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
				var o1 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
				var i0 := Vector3(cos(a0) * ri0, yi0, sin(a0) * ri0)
				var i1 := Vector3(cos(a1) * ri0, yi0, sin(a1) * ri0)
				_quad(st_rib, i0, o0, o1, i1)


static func _add_opening(st_frame: SurfaceTool, st_recess: SurfaceTool, st_trim: SurfaceTool,
		ang: float, r_face: float, y_bot: float, w: float, h: float, face_inward: bool,
		with_threshold: bool = false, is_alcove: bool = false) -> void:
	# Recessed doorway, Kimr adobe window, or turquoise courtyard alcove seated cleanly proud/inset of wall face.
	var radial_sign := -1.0 if face_inward else 1.0
	var dir_n := Vector3(cos(ang) * radial_sign, 0.0, sin(ang) * radial_sign)
	var rot := atan2(dir_n.x, dir_n.z)
	var ctr := Vector3(cos(ang) * r_face, y_bot + h * 0.5, sin(ang) * r_face)
	var xf := Transform3D(Basis(Vector3.UP, rot), ctr)
	# Deep shadow recess plate (+0.035 m proud of wall face so zero Z-fighting against 24-gon chord)
	_box(st_recess, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.045)), Vector3(w - 0.16, h - 0.14, 0.07))
	# Carved cedar jambs & projecting adobe lintel / sill
	var frame_d := 0.22
	_box(st_frame, xf * Transform3D(Basis.IDENTITY, Vector3(-w * 0.5 + 0.08, 0.0, frame_d * 0.5)), Vector3(0.16, h, frame_d))
	_box(st_frame, xf * Transform3D(Basis.IDENTITY, Vector3(w * 0.5 - 0.08, 0.0, frame_d * 0.5)), Vector3(0.16, h, frame_d))
	_box(st_frame, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, h * 0.5 + 0.09, frame_d * 0.55)), Vector3(w + 0.36, 0.20, frame_d + 0.06))
	if with_threshold:
		_box(st_trim, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, -h * 0.5 + 0.06, frame_d * 0.65)), Vector3(w + 0.24, 0.12, frame_d + 0.18))
	else:
		_box(st_frame, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, -h * 0.5 - 0.06, frame_d * 0.55)), Vector3(w + 0.20, 0.14, frame_d + 0.06))
	if is_alcove:
		# Gold/turquoise brow molding above courtyard niche
		_box(st_trim, xf * Transform3D(Basis.IDENTITY, Vector3(0.0, h * 0.5 + 0.22, frame_d * 0.55)), Vector3(w + 0.22, 0.10, frame_d))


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


static func _queue_split_arc_colliders(body: StaticBody3D, seg_from: int, seg_to: int, skip_a: int, skip_b: int,
		r_in: float, r_out: float, y0: float, y1: float) -> void:
	# Split each radial ring into inner + outer tangent boxes so colliders never overhang into courtyard
	# nor leave outer gaps between 24-gon segments.
	var r_mid := 0.5 * (r_in + r_out)
	var h := maxf(0.3, y1 - y0)
	var seg_a := TAU / float(SEG_N)
	var bands: Array = [
		[r_in, r_mid],
		[r_mid, r_out],
	]
	for b_v: Variant in bands:
		var b: Array = b_v
		var rb0 := float(b[0])
		var rb1 := float(b[1])
		var rc := 0.5 * (rb0 + rb1)
		var rad_d := maxf(0.35, rb1 - rb0)
		var arc_w := 2.0 * rb0 * sin(seg_a * 0.5) * 1.02
		var bs := BoxShape3D.new()
		bs.size = Vector3(arc_w, h, rad_d)
		for i in range(seg_from, seg_to):
			var si := posmod(i, SEG_N)
			if si == skip_a or si == skip_b:
				continue
			var am := (float(si) + 0.5) * seg_a
			var pos := Vector3(cos(am) * rc, 0.5 * (y0 + y1), sin(am) * rc)
			var rot := atan2(cos(am), sin(am))
			body.call("queue_shape", bs, Transform3D(Basis(Vector3.UP, rot), pos))


static func _add_ladder(st_wood: SurfaceTool, st_horn: SurfaceTool, wall_pos: Vector3, dir_out: Vector3, h: float) -> void:
	# Seat ladder top cleanly onto the terrace wall lip (`wall_pos` is on the wall face) and foot out `1.15 m` on floor.
	var up := Vector3.UP
	var right := dir_out.cross(up).normalized()
	var p_bot := wall_pos + dir_out * 1.15
	var p_top := wall_pos - dir_out * 0.14 + Vector3(0.0, h + 0.90, 0.0)
	var axis := (p_top - p_bot).normalized()
	var rail_len := p_bot.distance_to(p_top)
	var fwd := right.cross(axis).normalized()
	var basis := Basis(right, axis, fwd)
	var mid := 0.5 * (p_bot + p_top)
	for sx: float in [-0.34, 0.34]:
		_box(st_wood, Transform3D(basis, mid + right * sx), Vector3(0.09, rail_len, 0.09))
		# Horn-capped Kimr ladder pole tips
		_box(st_horn, Transform3D(basis, p_top + right * sx + axis * 0.08), Vector3(0.11, 0.22, 0.11))
	var n_rungs := int(floor(h / 0.36))
	for ri in range(1, n_rungs):
		var f := float(ri) / float(n_rungs)
		var rp := p_bot.lerp(p_top - axis * 0.90, f)
		_box(st_wood, Transform3D(basis, rp), Vector3(0.76, 0.06, 0.06))


static func build(parent: Node3D, spec: Dictionary, h_fn: Callable) -> Dictionary:
	var px := float(spec.get("x", 0.0))
	var pz := float(spec.get("z", 98.0))
	var ry_root := float(spec.get("ry", 0.0))
	var r_out := float(spec.get("r_out", 25.0))
	var r_in := float(spec.get("r_in", 14.5))
	var base_y := float(h_fn.call(px, pz)) if h_fn.is_valid() else float(spec.get("y", 0.0))

	var pal := XaPbrMaterials.get_palette()
	var root := Node3D.new()
	root.name = "KimrPueblo"
	root.position = Vector3(px, base_y, pz)
	root.rotation.y = ry_root
	parent.add_child(root)

	var body: StaticBody3D = XaShapeBody.new()
	body.name = "KimrPuebloColliders"
	root.add_child(body)

	var st_white := _st_new()
	var st_plinth := _st_new()
	var st_flag := _st_new()
	var st_wood := _st_new()
	var st_carved := _st_new()
	var st_bronze := _st_new()
	var st_gold := _st_new()
	var st_teal := _st_new()
	var st_shell := _st_new()
	var st_rug := _st_new()
	var st_dark := _st_new()

	var seg_a := TAU / float(SEG_N)
	var r_col := r_in - 2.2       # 12.3 m shaded gallery arcade radius
	var r_in2 := r_in + 3.3       # 17.8 m Tier 2 inner radius
	var r_in3 := r_in2 + 2.6      # 20.4 m Tier 3 Council Arc inner radius
	var y2_0 := TIER1_H
	var y2_1 := TIER1_H + TIER2_H
	var y3_0 := y2_1
	var y3_1 := y2_1 + TIER3_H

	# 1. Ground circular flagstone courtyard deck & outer apron skirt
	_add_disc(st_flag, r_in + 0.6, -SKIRT_D, 0.05, SEG_N)
	_add_disc(st_plinth, r_out + 1.4, -SKIRT_D, 0.0, SEG_N)
	# Three rotated hexagonal-footprint floor slabs (top y = 0.05, zero corners protruding beyond r_out + 1.4)
	var floor_bs := BoxShape3D.new()
	floor_bs.size = Vector3((r_out + 0.8) * 2.0, 0.40, (r_out + 0.8) * 0.86)
	for fi in range(3):
		body.call("queue_shape", floor_bs, Transform3D(Basis(Vector3.UP, float(fi) * PI / 3.0), Vector3(0.0, -0.15, 0.0)))

	# 2. North Lakeside Entry Stair Apron (-z) so transition off the level pad is 100% smoothly walkable
	var gate_mid_a := (float(GATE_SEG_A) + 1.0) * seg_a  # 1.5*PI (-z)
	var gate_dir := Vector3(cos(gate_mid_a), 0.0, sin(gate_mid_a))
	var gate_rot := atan2(gate_dir.x, gate_dir.z)
	var stair_w := 7.6
	for si in range(5):
		var step_h := 0.18
		var step_d := 0.42
		var top_y := 0.04 - float(si) * step_h
		var r_s := r_out + 1.35 + float(si) * step_d
		var sp := Vector3(cos(gate_mid_a) * r_s, top_y - 0.50, sin(gate_mid_a) * r_s)
		_box(st_plinth, Transform3D(Basis(Vector3.UP, gate_rot), sp), Vector3(stair_w + float(si) * 0.24, 1.00, step_d + 0.06))
	# Smooth sloped ramp collider matching the 5 entry steps
	var ramp_bs := BoxShape3D.new()
	ramp_bs.size = Vector3(stair_w + 0.6, 0.28, 2.55)
	var ramp_pos := Vector3(cos(gate_mid_a) * (r_out + 2.2), -0.44, sin(gate_mid_a) * (r_out + 2.2))
	var ramp_basis := Basis(Vector3.UP, gate_rot) * Basis(Vector3.RIGHT, 0.38)
	body.call("queue_shape", ramp_bs, Transform3D(ramp_basis, ramp_pos))

	# 3. Vaulted Timber Lakeside Gateway (5 tangential cedar cross-lintels + corbel piers + flush Tier-2 soffit)
	var a_g0 := float(GATE_SEG_A) * seg_a
	var a_g1 := float(GATE_SEG_B + 1) * seg_a
	for r_beam: float in [r_in + 0.6, r_in + 3.0, r_in + 5.4, r_in + 7.8, r_out - 0.5]:
		var pL := Vector3(cos(a_g0) * r_beam, TIER1_H - 0.26, sin(a_g0) * r_beam)
		var pR := Vector3(cos(a_g1) * r_beam, TIER1_H - 0.26, sin(a_g1) * r_beam)
		var span := pL.distance_to(pR)
		var mid := 0.5 * (pL + pR)
		_box(st_wood, Transform3D(Basis(Vector3.UP, gate_rot), mid), Vector3(span + 0.70, 0.48, 0.46))
		# Carved cedar side corbels anchoring each lintel into the stone jamb walls
		var tan_v := (pR - pL).normalized()
		_box(st_carved, Transform3D(Basis(Vector3.UP, gate_rot), pL + tan_v * 0.42 + Vector3(0.0, -0.34, 0.0)), Vector3(0.84, 0.28, 0.38))
		_box(st_carved, Transform3D(Basis(Vector3.UP, gate_rot), pR - tan_v * 0.42 + Vector3(0.0, -0.34, 0.0)), Vector3(0.84, 0.28, 0.38))
	# Continuous timber soffit deck bridging under Tier 2 across the gateway (`r_in2..r_out`, flush at `TIER1_H`)
	_add_ring_wedge(st_wood, a_g0, a_g1, r_in2 - 0.2, r_out, TIER1_H - 0.18, TIER1_H, true, true)
	# Dressed stone gateway threshold & flanking bronze-capped jamb piers
	_add_ring_wedge(st_flag, a_g0, a_g1, r_in - 0.1, r_out + 1.35, -0.25, 0.05, true, true)
	for gj_a: float in [a_g0, a_g1]:
		var jp := Vector3(cos(gj_a) * (r_out + 0.35), 2.1, sin(gj_a) * (r_out + 0.35))
		_box(st_plinth, Transform3D(Basis(Vector3.UP, gate_rot), jp), Vector3(0.85, 4.2, 0.95))
		_box(st_gold, Transform3D(Basis(Vector3.UP, gate_rot), Vector3(jp.x, 4.28, jp.z)), Vector3(0.95, 0.18, 1.05))

	# 4. Tier 1: battered stone plinth, whitewashed ring, covered courtyard arcade, openings & vigas
	var ladder_t1 := [3, 9, 14, 21]
	var post_col := BoxShape3D.new()
	post_col.size = Vector3(0.36, TIER1_H, 0.36)
	var para1_col := BoxShape3D.new()
	para1_col.size = Vector3(3.4, 0.85, 0.58)
	for i in range(SEG_N):
		var a0 := float(i) * seg_a
		var a1 := float(i + 1) * seg_a
		var am := 0.5 * (a0 + a1)
		if i == GATE_SEG_A or i == GATE_SEG_B:
			continue
		var cap_s := (i == posmod(GATE_SEG_B + 1, SEG_N))
		var cap_e := (i == posmod(GATE_SEG_A - 1, SEG_N))
		_add_ring_wedge(st_plinth, a0, a1, r_in - 0.15, r_out + 0.35, -SKIRT_D, 0.85, cap_s, cap_e)
		_add_ring_wedge(st_white, a0, a1, r_in, r_out, 0.85, TIER1_H, cap_s, cap_e)

		# Covered shaded courtyard gallery arcade: posts at r_col = 12.3 m carrying continuous ring architrave + porch roof!
		var p_col := Vector3(cos(a0) * r_col, 1.80, sin(a0) * r_col)
		_box(st_carved, Transform3D(Basis.IDENTITY, p_col), Vector3(0.32, 3.60, 0.32))
		_box(st_plinth, Transform3D(Basis.IDENTITY, Vector3(p_col.x, 0.16, p_col.z)), Vector3(0.46, 0.24, 0.46))
		_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(p_col.x, 3.48, p_col.z)), Vector3(0.46, 0.22, 0.46))
		body.call("queue_shape", post_col, Transform3D(Basis.IDENTITY, p_col))
		if cap_e:
			# Close arcade colonnade with end post at a1 on the west edge of the gateway
			var p_end := Vector3(cos(a1) * r_col, 1.80, sin(a1) * r_col)
			_box(st_carved, Transform3D(Basis.IDENTITY, p_end), Vector3(0.32, 3.60, 0.32))
			_box(st_plinth, Transform3D(Basis.IDENTITY, Vector3(p_end.x, 0.16, p_end.z)), Vector3(0.46, 0.24, 0.46))
			_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(p_end.x, 3.48, p_end.z)), Vector3(0.46, 0.22, 0.46))
			body.call("queue_shape", post_col, Transform3D(Basis.IDENTITY, p_end))
		# Continuous cedar architrave lintel & gallery porch roof spanning r_col..r_in
		_add_ring_wedge(st_carved, a0, a1, r_col - 0.18, r_col + 0.18, 3.58, 3.92, cap_s, cap_e)
		_add_ring_wedge(st_wood, a0, a1, r_col - 0.35, r_in + 0.05, 3.92, 4.10, cap_s, cap_e)
		_add_ring_wedge(st_white, a0, a1, r_col - 0.30, r_in + 0.05, 4.10, TIER1_H, cap_s, cap_e)
		# Tier 1 circular terrace parapet along outer gallery rim (notched open at ladder segments & stair landing)
		if not (i in ladder_t1) and i != 20:
			_add_ring_wedge(st_white, a0, a1, r_col - 0.26, r_col + 0.24, TIER1_H, TIER1_H + 0.80, cap_s, cap_e)
			var p1_pos := Vector3(cos(am) * r_col, TIER1_H + 0.40, sin(am) * r_col)
			body.call("queue_shape", para1_col, Transform3D(Basis(Vector3.UP, atan2(cos(am), sin(am))), p1_pos))

		# Habitable openings: alternating recessed cedar doorways & turquoise display alcoves on inner courtyard wall
		if i != 20 and i != 21:
			if i % 2 == 0:
				_add_opening(st_carved, st_dark, st_plinth, am, (r_in - 0.16) * cos(seg_a * 0.5), 0.06, 1.25, 2.25, true, true, false)
			else:
				_add_opening(st_carved, st_teal, st_gold, am, r_in * cos(seg_a * 0.5), 1.05, 1.15, 1.45, true, false, true)
		# Deeply recessed Kimr adobe windows on Tier 1 exterior
		if i % 2 == 1:
			_add_opening(st_wood, st_dark, st_plinth, am, r_out * cos(seg_a * 0.5), 1.95, 0.82, 0.96, false, false, false)

		# Projecting horn-capped timber vigas around outer face
		for vf: float in [0.33, 0.67]:
			var av := lerpf(a0, a1, vf)
			var vr := atan2(cos(av), sin(av))
			var v_out := Vector3(cos(av) * (r_out + 0.35), TIER1_H - 0.45, sin(av) * (r_out + 0.35))
			_box(st_wood, Transform3D(Basis(Vector3.UP, vr), v_out), Vector3(0.18, 0.18, 1.0))
			_box(st_bronze, Transform3D(Basis(Vector3.UP, vr), v_out + Vector3(cos(av) * 0.52, 0.0, sin(av) * 0.52)), Vector3(0.20, 0.20, 0.16))

	# 5. Walkable Curved Adobe Courtyard Stair (segments 20..21) so players can ascend onto Tier 1's circular terrace!
	var n_t1_steps := 18
	for st_i in range(n_t1_steps):
		var frac := float(st_i) / float(n_t1_steps)
		var sa := lerpf(19.6 * seg_a, 21.35 * seg_a, frac)
		var sy := (float(st_i) + 1.0) * (TIER1_H / float(n_t1_steps))
		var sr := r_col + 1.05
		var srot := atan2(cos(sa), sin(sa))
		_box(st_white, Transform3D(Basis(Vector3.UP, srot), Vector3(cos(sa) * sr, sy * 0.5, sin(sa) * sr)), Vector3(0.55, sy, 1.40))
		_box(st_plinth, Transform3D(Basis(Vector3.UP, srot), Vector3(cos(sa) * sr, sy - 0.04, sin(sa) * sr)), Vector3(0.58, 0.08, 1.44))
		var s_col := BoxShape3D.new()
		s_col.size = Vector3(0.60, sy, 1.44)
		body.call("queue_shape", s_col, Transform3D(Basis(Vector3.UP, srot), Vector3(cos(sa) * sr, sy * 0.5, sin(sa) * sr)))

	# 6. Tier 2: stepped circular whitewashed upper storey bridging over the lakeside gate
	var ladder_t2 := [4, 8]
	for i in range(SEG_N):
		var a0 := float(i) * seg_a
		var a1 := float(i + 1) * seg_a
		var am := 0.5 * (a0 + a1)
		_add_ring_wedge(st_white, a0, a1, r_in2, r_out, y2_0, y2_1)
		if not (i in ladder_t2):
			_add_ring_wedge(st_white, a0, a1, r_in2, r_in2 + 0.50, y2_1, y2_1 + 0.78)
		# Guard outer parapet against Tier 3 segments 2..9 -> zero coplanar intersection!
		if i < 2 or i > 9:
			_add_ring_wedge(st_white, a0, a1, r_out - 0.50, r_out, y2_1, y2_1 + 0.78)
		# Xanadu turquoise-tile frieze inlay wrapping the upper cornice
		_add_ring_wedge(st_teal, a0, a1, r_out - 0.02, r_out + 0.10, y2_1 - 0.34, y2_1 + 0.06)
		# Tier 2 terrace doorways & exterior windows
		if i % 3 == 0 and not (i in ladder_t2):
			_add_opening(st_carved, st_dark, st_plinth, am, r_in2 * cos(seg_a * 0.5), y2_0 + 0.04, 1.15, 2.10, true, true, false)
		elif i % 3 == 1:
			_add_opening(st_wood, st_dark, st_plinth, am, r_in2 * cos(seg_a * 0.5), y2_0 + 1.35, 0.76, 0.88, true, false, false)
		if i % 2 == 0:
			_add_opening(st_wood, st_dark, st_plinth, am, r_out * cos(seg_a * 0.5), y2_0 + 1.35, 0.80, 0.94, false, false, false)
		# Tier 2 horn-capped vigas
		var av := 0.5 * (a0 + a1)
		var vr := atan2(cos(av), sin(av))
		var v_out := Vector3(cos(av) * (r_out + 0.32), y2_1 - 0.52, sin(av) * (r_out + 0.32))
		_box(st_wood, Transform3D(Basis(Vector3.UP, vr), v_out), Vector3(0.16, 0.16, 0.90))
		_box(st_bronze, Transform3D(Basis(Vector3.UP, vr), v_out + Vector3(cos(av) * 0.48, 0.0, sin(av) * 0.48)), Vector3(0.18, 0.18, 0.14))
		# Rooftop adobe chimney pots around Tier-2 non-Council rim
		if i in [11, 14, 19, 22]:
			var cp := Vector3(cos(am) * (r_out - 1.3), y2_1 + 0.55, sin(am) * (r_out - 1.3))
			_box(st_white, Transform3D(Basis(Vector3.UP, vr), cp), Vector3(0.54, 1.10, 0.54))
			_box(st_plinth, Transform3D(Basis(Vector3.UP, vr), cp + Vector3(0.0, 0.58, 0.0)), Vector3(0.64, 0.10, 0.64))

	# 7. Tier 3: rear Hero's Council Arc (+z inland crest, segments 2..9 opposite lakeside gate)
	for i in range(2, 10):
		var a0 := float(i) * seg_a
		var a1 := float(i + 1) * seg_a
		var am := 0.5 * (a0 + a1)
		_add_ring_wedge(st_white, a0, a1, r_in3, r_out, y3_0, y3_1, i == 2, i == 9)
		_add_ring_wedge(st_white, a0, a1, r_in3, r_in3 + 0.48, y3_1, y3_1 + 0.75, i == 2, i == 9)
		_add_ring_wedge(st_gold, a0, a1, r_in3 - 0.04, r_in3 + 0.52, y3_1 + 0.75, y3_1 + 0.92, i == 2, i == 9)
		# Three tall gilded-lintel council doorways + flanking clerestory windows
		if i in [3, 6, 8]:
			_add_opening(st_carved, st_dark, st_gold, am, r_in3 * cos(seg_a * 0.5), y3_0 + 0.04, 1.38, 2.38, true, true, true)
		else:
			_add_opening(st_wood, st_dark, st_gold, am, r_in3 * cos(seg_a * 0.5), y3_0 + 1.40, 0.78, 0.95, true, false, false)
		if i % 2 == 1:
			_add_opening(st_wood, st_dark, st_plinth, am, r_out * cos(seg_a * 0.5), y3_0 + 1.35, 0.80, 0.92, false, false, false)
		if i in [2, 9]:
			var cp3 := Vector3(cos(am) * (r_out - 1.1), y3_1 + 0.55, sin(am) * (r_out - 1.1))
			_box(st_white, Transform3D(Basis.IDENTITY, cp3), Vector3(0.56, 1.10, 0.56))
			_box(st_gold, Transform3D(Basis.IDENTITY, cp3 + Vector3(0.0, 0.58, 0.0)), Vector3(0.66, 0.12, 0.66))

	# 8. Seven Wall-Seated Kimr Lashed Timber Ladders (ground->T1 gallery rim, T1->T2, and T2->T3 Council Arc)
	for li: int in ladder_t1:
		var al := (float(li) + 0.5) * seg_a
		var dir_in := Vector3(-cos(al), 0.0, -sin(al))
		_add_ladder(st_wood, st_bronze, Vector3(cos(al) * (r_col - 0.18), 0.05, sin(al) * (r_col - 0.18)), dir_in, TIER1_H + 0.15)
	for li2: int in ladder_t2:
		var al2 := (float(li2) + 0.5) * seg_a
		var dir_in2 := Vector3(-cos(al2), 0.0, -sin(al2))
		_add_ladder(st_wood, st_bronze, Vector3(cos(al2) * r_in2, y2_0 + 0.02, sin(al2) * r_in2), dir_in2, TIER2_H + 0.15)
	var al3 := 5.5 * seg_a
	_add_ladder(st_wood, st_bronze, Vector3(cos(al3) * r_in3, y3_0 + 0.02, sin(al3) * r_in3), Vector3(-cos(al3), 0.0, -sin(al3)), TIER3_H + 0.15)

	# 9. Central Circular Glyptodont-Shell Kiva & Xanadu Council Pavilion (r = 5.4 m)
	var r_kiva := 5.4
	var r_kpost := r_kiva - 0.45   # 4.95 m
	var k_post_h := 3.4
	_add_disc(st_plinth, r_kiva + 0.6, -0.20, 0.35, 16)
	_add_disc(st_rug, r_kiva - 0.5, 0.35, 0.42, 16)
	# Walkable kiva dais colliders (2 rotated octagon-approximating slabs, top y = 0.42)
	var dais_bs := BoxShape3D.new()
	dais_bs.size = Vector3(r_kiva * 1.54, 0.42, r_kiva * 1.54)
	body.call("queue_shape", dais_bs, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.21, 0.0)))
	body.call("queue_shape", dais_bs, Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(0.0, 0.21, 0.0)))
	var kiva_col := BoxShape3D.new()
	kiva_col.size = Vector3(0.36, k_post_h, 0.36)
	for ki in range(8):
		var ak := float(ki) * TAU / 8.0
		var ak_next := float(ki + 1) * TAU / 8.0
		var kp := Vector3(cos(ak) * r_kpost, 0.35 + k_post_h * 0.5, sin(ak) * r_kpost)
		_box(st_carved, Transform3D(Basis.IDENTITY, kp), Vector3(0.30, k_post_h, 0.30))
		_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(kp.x, 0.35 + k_post_h - 0.14, kp.z)), Vector3(0.46, 0.24, 0.46))
		body.call("queue_shape", kiva_col, Transform3D(Basis.IDENTITY, kp))
		# Continuous 8-segment cedar ring lintel beam resting squarely on the 8 capitals
		var b0 := Vector3(cos(ak) * r_kpost, 0.35 + k_post_h + 0.16, sin(ak) * r_kpost)
		var b1 := Vector3(cos(ak_next) * r_kpost, 0.35 + k_post_h + 0.16, sin(ak_next) * r_kpost)
		var bm := 0.5 * (b0 + b1)
		var brot := atan2(b1.x - b0.x, b1.z - b0.z)
		_box(st_carved, Transform3D(Basis(Vector3.UP, brot), bm), Vector3(0.32, 0.34, b0.distance_to(b1) + 0.24))
		# Radial eaves bracket tying column capital out to dome rim (r = 5.55 m)
		var krot := atan2(cos(ak), sin(ak))
		var br_p := Vector3(cos(ak) * (r_kpost + 0.28), 0.35 + k_post_h + 0.18, sin(ak) * (r_kpost + 0.28))
		_box(st_wood, Transform3D(Basis(Vector3.UP, krot), br_p), Vector3(0.22, 0.26, 1.05))
	# Closed-apex ribbed glyptodont-shell dome seated directly on the ring lintel & brackets
	var y_dome := 0.35 + k_post_h + 0.24
	_add_shell_dome(st_shell, st_bronze, r_kiva + 0.20, y_dome, 3.05, 16)
	# Octagonal beaten-gold apex collar & finial sealing the dome crown
	_add_disc(st_gold, 0.62, y_dome + 2.94, y_dome + 3.16, 8)
	_box(st_gold, Transform3D(Basis.IDENTITY, Vector3(0.0, y_dome + 3.55, 0.0)), Vector3(0.36, 0.85, 0.36))

	# 10. Split Radial Ring Box Colliders (0 ConcavePolygonShape3D, 0 inner overhang, 0 outer gaps)
	_queue_split_arc_colliders(body, 0, SEG_N, GATE_SEG_A, GATE_SEG_B, r_in, r_out, 0.0, TIER1_H)
	_queue_split_arc_colliders(body, 0, SEG_N, -1, -1, r_in2, r_out, y2_0, y2_1)
	_queue_split_arc_colliders(body, 2, 10, -1, -1, r_in3, r_out, y3_0, y3_1)

	# Commit meshes using 100% world-metre triplanar PBR materials
	_commit_mesh(root, "PuebloWhiteWalls", st_white, pal.get("white_stucco") as Material)
	_commit_mesh(root, "PuebloStonePlinth", st_plinth, pal.get("ashlar_plinth") as Material)
	_commit_mesh(root, "CourtyardFlagstone", st_flag, pal.get("flagstone") as Material, false)
	_commit_mesh(root, "PuebloTimberVigas", st_wood, pal.get("raw_beam") as Material)
	_commit_mesh(root, "PuebloCarvedPosts", st_carved, pal.get("carved_wood") as Material)
	_commit_mesh(root, "PuebloBronzeCaps", st_bronze, pal.get("bronze_trim") as Material)
	_commit_mesh(root, "PuebloGoldTrim", st_gold, pal.get("gold_trim") as Material)
	_commit_mesh(root, "PuebloTealFrieze", st_teal, pal.get("teal_tile") as Material)
	_commit_mesh(root, "KivaShellDome", st_shell, pal.get("terrace_stone") as Material)
	_commit_mesh(root, "KivaCarpetDais", st_rug, pal.get("crimson_carpet") as Material, false)
	_commit_mesh(root, "PuebloOpeningRecess", st_dark, pal.get("slate_wall") as Material, false)

	# 11. Xanadu-style furnishings inside the circular inner courtyard & outer glyptodont approach (0 overlaps)
	var furn_recs: Array = []
	# Central council kiva: low open council firepit (`xanadu_common_fire` h=0.97m) instead of 1.9m wall chimney
	furn_recs.append({"key": "xanadu_court_carpet", "x": 0.0, "y": 0.43, "z": 0.0, "ry": 0.0, "room": "kiva"})
	furn_recs.append({"key": "xanadu_common_fire", "x": 0.0, "y": 0.43, "z": 0.0, "ry": 0.0, "room": "kiva"})
	furn_recs.append({"key": "xanadu_court_low_table", "x": 0.0, "y": 0.43, "z": 2.05, "ry": 0.0, "room": "kiva"})
	furn_recs.append({"key": "xanadu_court_divan", "x": -3.05, "y": 0.43, "z": 1.15, "ry": 1.18, "room": "kiva"})
	furn_recs.append({"key": "xanadu_court_divan", "x": 3.05, "y": 0.43, "z": 1.15, "ry": -1.18, "room": "kiva"})
	for ca: float in [0.58, 2.56, -0.78, -2.36]:
		furn_recs.append({"key": "xanadu_court_floor_cushions", "x": cos(ca) * 2.05, "y": 0.43, "z": sin(ca) * 2.05, "ry": atan2(-cos(ca), -sin(ca)), "room": "kiva"})

	# Shaded courtyard gallery seating & devotional bays (skipping lakeside gate, ladder landings & adobe stair)
	var ladder_angles: Array = []
	for li: int in ladder_t1:
		ladder_angles.append((float(li) + 0.5) * seg_a)
	for si in range(0, 12):
		var ang := float(si) * TAU / 12.0
		# Skip lakeside entry corridor (-z) and adobe stair arc (segments 19.5..21.5)
		if ang > 4.25 and ang < 5.75:
			continue
		var too_near_ladder := false
		for la_v: Variant in ladder_angles:
			var da := absf(wrapf(ang - float(la_v), -PI, PI))
			if da < 0.24:
				too_near_ladder = true
				break
		if too_near_ladder:
			continue
		var rc := r_col - 1.35  # 10.95 m cleanly clear of arcade posts (12.3 m) & kiva dais (6.0 m)
		var cx := cos(ang) * rc
		var cz := sin(ang) * rc
		var ry := atan2(-cos(ang), -sin(ang))
		if si % 2 == 0:
			furn_recs.append({"key": "xanadu_common_rug", "x": cx, "y": 0.06, "z": cz, "ry": ry, "room": "court"})
			furn_recs.append({"key": "xanadu_common_low_table", "x": cx, "y": 0.06, "z": cz, "ry": ry, "room": "court"})
			furn_recs.append({"key": "xanadu_common_stool", "x": cos(ang + 0.14) * (rc - 0.85), "y": 0.06, "z": sin(ang + 0.14) * (rc - 0.85), "ry": ry, "room": "court"})
			furn_recs.append({"key": "xanadu_court_lamp", "x": cos(ang - 0.15) * (rc + 0.35), "y": 0.06, "z": sin(ang - 0.15) * (rc + 0.35), "ry": ry, "room": "court"})
		else:
			furn_recs.append({"key": "xanadu_common_prayer_wheels", "x": cos(ang) * (r_col + 0.85), "y": 0.06, "z": sin(ang) * (r_col + 0.85), "ry": ry, "room": "court"})
			furn_recs.append({"key": "xanadu_common_chest", "x": cos(ang + 0.13) * (r_col + 0.85), "y": 0.06, "z": sin(ang + 0.13) * (r_col + 0.85), "ry": ry, "room": "court"})
			furn_recs.append({"key": "xanadu_common_planter", "x": cos(ang - 0.13) * (rc - 0.65), "y": 0.06, "z": sin(ang - 0.13) * (rc - 0.65), "ry": ry, "room": "court"})

	# Outer pack-glyptodont stalls flanking the lakeside approach apron, turned inward toward the arrival road
	for sx_s: float in [-11.5, 11.5]:
		var sy_s := (float(h_fn.call(px + sx_s, pz - r_out - 3.6)) - base_y) if h_fn.is_valid() else 0.0
		var ry_s := PI * 0.5 if sx_s < 0.0 else -PI * 0.5
		furn_recs.append({"key": "xanadu_trade_glyptodont_stall", "x": sx_s, "y": sy_s, "z": -r_out - 3.6, "ry": ry_s, "room": "apron"})

	var furn := XaFurnish.new()
	var fn_node := furn.draw(root, furn_recs, "PuebloXanaduFurniture", true, 90.0)
	var pcs := int((furn.stats as Dictionary).get("pieces", 0)) if fn_node != null else 0
	return {"node": root, "furniture_pieces": pcs, "colliders": body.shape_count}
