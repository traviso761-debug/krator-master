class_name KCavern
extends Node3D
## Reusable Krator cavern loader, Surface-Nets chunk renderer, and volumetric collider builder.
## Reads baked output from core/terrain/39-core-cavern.js (cavern.json + cavern.bin).
## Zero trimesh colliders: builds BoxShape3D / CylinderShape3D shells from export primitives.

const CAVERN_SHADER := preload("res://krator/kcavern.gdshader")

var doc: Dictionary = {}
var mat_cavern: ShaderMaterial = null
var collision_body: StaticBody3D = null
var stats: Dictionary = {"chunks": 0, "verts": 0, "tris": 0, "shapes": 0, "built": false}


func build_from_files(json_path: String, datum_shift_m := 235.83, rock_tex: Texture2D = null) -> bool:
	if not FileAccess.file_exists(json_path):
		push_warning("KCavern: missing json %s" % json_path)
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if not (parsed is Dictionary):
		push_warning("KCavern: invalid json %s" % json_path)
		return false
	doc = parsed as Dictionary
	var bin_path := json_path.get_base_dir() + "/" + str(doc.get("bin_file", "cavern.bin"))
	var f := FileAccess.open(bin_path, FileAccess.READ)
	if f == null:
		push_warning("KCavern: missing bin %s" % bin_path)
		return false

	mat_cavern = _make_material(datum_shift_m, rock_tex)

	var meshes_root := Node3D.new()
	meshes_root.name = "CavernChunks"
	add_child(meshes_root)

	var chunks_arr: Array = doc.get("chunks", []) as Array
	var n_chunks := 0
	var n_verts := 0
	var n_tris := 0
	for ch_v: Variant in chunks_arr:
		var ch: Dictionary = ch_v
		var nv := int(ch.get("nv", 0))
		var ni := int(ch.get("ni", 0))
		if nv <= 0 or ni <= 0:
			continue
		var off := int(ch.get("byte_offset", 0))
		f.seek(off)
		var pos_f := f.get_buffer(nv * 12).to_float32_array()
		var nrm_f := f.get_buffer(nv * 12).to_float32_array()
		var col_f := f.get_buffer(nv * 16).to_float32_array()
		var w_f := f.get_buffer(nv * 16).to_float32_array()
		var idx_i := f.get_buffer(ni * 4).to_int32_array()

		var V := PackedVector3Array()
		V.resize(nv)
		var N := PackedVector3Array()
		N.resize(nv)
		var C := PackedColorArray()
		C.resize(nv)
		for i in range(nv):
			V[i] = Vector3(pos_f[i * 3], pos_f[i * 3 + 1], pos_f[i * 3 + 2])
			N[i] = Vector3(nrm_f[i * 3], nrm_f[i * 3 + 1], nrm_f[i * 3 + 2]).normalized()
			C[i] = Color(col_f[i * 4], col_f[i * 4 + 1], col_f[i * 4 + 2], col_f[i * 4 + 3])

		var I := PackedInt32Array()
		I.resize(ni)
		for t in range(0, ni, 3):
			var a := idx_i[t]
			var b := idx_i[t + 1]
			var c := idx_i[t + 2]
			var nsum := N[a] + N[b] + N[c]
			if (V[b] - V[a]).cross(V[c] - V[a]).dot(nsum) > 0.0:
				var tmp := b
				b = c
				c = tmp
			I[t] = a
			I[t + 1] = b
			I[t + 2] = c

		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_COLOR] = C
		arr[Mesh.ARRAY_CUSTOM0] = w_f
		arr[Mesh.ARRAY_INDEX] = I

		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		var mi := MeshInstance3D.new()
		mi.name = "Chunk_" + str(ch.get("key", str(n_chunks))).replace(",", "_")
		mi.mesh = mesh
		mi.material_override = mat_cavern
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		meshes_root.add_child(mi)

		n_chunks += 1
		n_verts += nv
		n_tris += int(ni / 3)

	f.close()

	var ex: Dictionary = doc.get("export", {}) as Dictionary
	var n_shapes := _build_collision(ex)

	stats["chunks"] = n_chunks
	stats["verts"] = n_verts
	stats["tris"] = n_tris
	stats["shapes"] = n_shapes
	stats["built"] = n_chunks > 0
	return stats["built"]


func _make_material(datum_shift_m: float, rock_tex: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = CAVERN_SHADER
	m.set_shader_parameter("datum_shift_m", datum_shift_m)
	if rock_tex != null:
		m.set_shader_parameter("rock_tex", rock_tex)
		m.set_shader_parameter("has_rock_tex", 1.0)
	else:
		m.set_shader_parameter("has_rock_tex", 0.0)

	var works: Dictionary = doc.get("works", {}) as Dictionary
	var sky_w: Dictionary = works.get("skylight", {}) as Dictionary
	if not sky_w.is_empty():
		var sx := float(sky_w.get("x", 0.0))
		var sy := float(sky_w.get("y", 2758.7))
		var sz := float(sky_w.get("z", 0.0))
		var sr := float(sky_w.get("r", 8.0))
		var srim := float(sky_w.get("rim", 3.0))
		m.set_shader_parameter("skylight_hole", Vector3(sx, sz, sr + srim))
		m.set_shader_parameter("open_well", Vector4(sx, sy, sz, sr))

	var lamp_pts: Array = works.get("top_lamps", []) as Array
	var packed: Array[Vector3] = []
	for p_v: Variant in lamp_pts:
		var p: Array = p_v
		if p.size() >= 3:
			packed.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
	var count := mini(packed.size(), 12)
	while packed.size() < 12:
		packed.append(Vector3(0.0, -1e6, 0.0))
	m.set_shader_parameter("lamp_count", count)
	m.set_shader_parameter("lamps", packed)
	return m


func update_lighting(sky_node: Node, cam: Camera3D, surface_h: float) -> void:
	if mat_cavern == null:
		return
	if sky_node != null and sky_node.get("state") is Dictionary:
		var st: Dictionary = sky_node.get("state")
		if st.get("sunDir") is Vector3:
			mat_cavern.set_shader_parameter("sun_dir", (st["sunDir"] as Vector3).normalized())
		if st.get("sunColor") is Color:
			var sc: Color = st["sunColor"]
			mat_cavern.set_shader_parameter("sun_col", Vector3(sc.r, sc.g, sc.b))
	if sky_node != null and sky_node.get("sun") is DirectionalLight3D:
		var dlight: DirectionalLight3D = sky_node.get("sun")
		var c := dlight.light_color * clampf(dlight.light_energy, 0.1, 2.0)
		mat_cavern.set_shader_parameter("sun_col", Vector3(c.r, c.g, c.b))
	if cam != null:
		var cp := cam.global_position
		mat_cavern.set_shader_parameter("eye_pos", cp)
		mat_cavern.set_shader_parameter("headlamp", 1.0 if cp.y < surface_h - 2.0 else 0.0)


func _build_collision(ex: Dictionary) -> int:
	collision_body = StaticBody3D.new()
	collision_body.name = "CavernCollision"
	add_child(collision_body)
	var openings: Array = ex.get("openings", []) as Array
	var prims: Array = ex.get("prims", []) as Array
	var count := 0

	for P_v: Variant in prims:
		var P: Dictionary = P_v
		var kind := str(P.get("kind", ""))
		if kind == "tube":
			count += _collide_tube(P, openings)
		elif kind == "hall":
			count += _collide_hall(P, openings, prims)
		elif kind == "shaft":
			count += _collide_shaft(P)
		elif kind == "monolith":
			count += _collide_monolith(P)
	return count


func _add_box(c: Vector3, size: Vector3, basis_rot := Basis.IDENTITY) -> int:
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = size
	cs.shape = bx
	cs.transform = Transform3D(basis_rot, c)
	collision_body.add_child(cs)
	return 1


func _add_cyl(c: Vector3, radius: float, height: float) -> int:
	var cs := CollisionShape3D.new()
	var cy := CylinderShape3D.new()
	cy.radius = radius
	cy.height = height
	cs.shape = cy
	cs.transform = Transform3D(Basis.IDENTITY, c)
	collision_body.add_child(cs)
	return 1


func _overlaps_well(xz: Vector2, pad: float, openings: Array) -> bool:
	for q_v: Variant in openings:
		var Q: Dictionary = q_v
		if not (str(Q.get("kind", "")) in ["well", "door"]):
			continue
		var c: Array = Q.get("c", [0.0, 0.0]) as Array
		var r := float(Q.get("r", 8.0))
		if xz.distance_to(Vector2(float(c[0]), float(c[1]))) < r + pad:
			return true
	return false


func _overlaps_tube_mouth(xz: Vector2, prims: Array) -> bool:
	for p_v: Variant in prims:
		var P: Dictionary = p_v
		if str(P.get("kind", "")) != "tube":
			continue
		var pts: Array = P.get("pts", []) as Array
		var tw := float(P.get("w", 15.0)) * 0.55 + 5.5
		for i: int in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][2]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][2]))
			var ab := b - a
			var len2 := maxf(ab.length_squared(), 1e-5)
			var t := clampf((xz - a).dot(ab) / len2, 0.0, 1.0)
			if xz.distance_to(a + ab * t) < tw:
				return true
	return false


func _collide_tube(P: Dictionary, openings: Array) -> int:
	var pts: Array = P.get("pts", []) as Array
	if pts.size() < 2:
		return 0
	var w := float(P.get("w", 15.0))
	var h := float(P.get("h", 10.0))
	var added := 0
	for i in range(pts.size() - 1):
		var A := Vector3(float(pts[i][0]), float(pts[i][1]), float(pts[i][2]))
		var B := Vector3(float(pts[i + 1][0]), float(pts[i + 1][1]), float(pts[i + 1][2]))
		var delta := B - A
		var flat := Vector2(delta.x, delta.z)
		var seg_len := flat.length()
		if seg_len < 0.2:
			continue
		var mid := (A + B) * 0.5
		var fwd := delta.normalized()
		var right := Vector3(fwd.z, 0.0, -fwd.x).normalized()
		var up := right.cross(fwd).normalized()
		var rot := Basis(right, up, -fwd)
		# Floor slab
		added += _add_box(mid + Vector3(0.0, -0.75, 0.0), Vector3(w + 2.0, 1.5, delta.length() + 1.2), rot)
		# Side walls
		added += _add_box(mid + right * (w * 0.5 + 0.6) + Vector3(0.0, h * 0.48, 0.0), Vector3(1.6, h + 1.0, delta.length() + 1.2), rot)
		added += _add_box(mid - right * (w * 0.5 + 0.6) + Vector3(0.0, h * 0.48, 0.0), Vector3(1.6, h + 1.0, delta.length() + 1.2), rot)
		# Roof slab (skip if opening cuts this tube segment)
		if not _overlaps_well(Vector2(mid.x, mid.z), 2.0, openings):
			added += _add_box(mid + Vector3(0.0, h + 0.6, 0.0), Vector3(w + 2.0, 1.5, delta.length() + 1.2), rot)
	return added


func _collide_hall(P: Dictionary, openings: Array, prims: Array = []) -> int:
	var c_arr: Array = P.get("c", [0.0, 0.0, 0.0]) as Array
	var c := Vector3(float(c_arr[0]), float(c_arr[1]), float(c_arr[2]))
	var rx := float(P.get("rx", 70.0))
	var rz := float(P.get("rz", 45.0))
	var h := float(P.get("h", 22.0))
	var added := 0

	# Floor slab strips covering the elliptical plan
	var n_strips := 7
	var dz := (2.0 * rz) / float(n_strips)
	for i in range(n_strips):
		var lz := -rz + (float(i) + 0.5) * dz
		var k := sqrt(maxf(0.04, 1.0 - pow(lz / rz, 2.0)))
		var w_strip := 2.0 * rx * k + 2.0
		added += _add_box(Vector3(c.x, c.y - 0.85, c.z + lz), Vector3(w_strip, 1.7, dz + 0.6))

	# Elliptical perimeter walls (18 chords — leaving clean portals wherever a `tube` enters the hall!)
	var n_wall := 18
	for i in range(n_wall):
		var a0 := (float(i) / float(n_wall)) * TAU
		var a1 := (float(i + 1) / float(n_wall)) * TAU
		var p0 := Vector2(c.x + cos(a0) * (rx + 0.8), c.z + sin(a0) * (rz + 0.8))
		var p1 := Vector2(c.x + cos(a1) * (rx + 0.8), c.z + sin(a1) * (rz + 0.8))
		var mid_xz := (p0 + p1) * 0.5
		if _overlaps_tube_mouth(mid_xz, prims):
			continue
		var seg := p1 - p0
		var yaw := atan2(seg.x, seg.y)
		added += _add_box(Vector3(mid_xz.x, c.y + h * 0.46, mid_xz.y), Vector3(2.2, h, seg.length() + 1.0), Basis(Vector3.UP, yaw))

	# Roof grid skipping the skylight well opening (14x9 -> ~10 m panels, tight around shaft staves)
	var nx := 14
	var nz := 9
	var px_w := (2.0 * rx) / float(nx)
	var pz_w := (2.0 * rz) / float(nz)
	var pad := maxf(px_w, pz_w) * 0.45
	for ix in range(nx):
		var lx := -rx + (float(ix) + 0.5) * px_w
		for iz in range(nz):
			var lz := -rz + (float(iz) + 0.5) * pz_w
			var u := (lx / rx) * (lx / rx) + (lz / rz) * (lz / rz)
			if u > 1.05:
				continue
			var wx := c.x + lx
			var wz := c.z + lz
			if _overlaps_well(Vector2(wx, wz), pad, openings):
				continue
			var arch_y := c.y + h * sqrt(maxf(0.15, 1.0 - 0.65 * u))
			added += _add_box(Vector3(wx, arch_y, wz), Vector3(px_w + 0.5, 1.8, pz_w + 0.5))
	return added


func _collide_shaft(P: Dictionary) -> int:
	var c_arr: Array = P.get("c", [0.0, 0.0]) as Array
	var cx := float(c_arr[0])
	var cz := float(c_arr[1])
	var y0 := float(P.get("y0", 2735.0))
	var y1 := float(P.get("y1", 2765.0))
	var r0 := float(P.get("r0", 9.5))
	var r1 := float(P.get("r1", 8.0))
	var r_mid := (r0 + r1) * 0.5 + 1.0
	var sh_h := maxf(y1 - y0, 4.0)
	var yc := (y0 + y1) * 0.5
	var added := 0
	var n_staves := 14
	for i in range(n_staves):
		var a := (float(i) / float(n_staves)) * TAU
		var a_next := (float(i + 1) / float(n_staves)) * TAU
		var am := (a + a_next) * 0.5
		var chord := 2.0 * r_mid * sin(PI / float(n_staves))
		added += _add_box(
			Vector3(cx + cos(am) * r_mid, yc, cz + sin(am) * r_mid),
			Vector3(1.8, sh_h, chord + 0.8),
			Basis(Vector3.UP, -am)
		)
	return added


func _collide_monolith(P: Dictionary) -> int:
	var poly: Array = P.get("poly", []) as Array
	if poly.is_empty():
		return 0
	var sum_x := 0.0
	var sum_z := 0.0
	for p_v: Variant in poly:
		var p: Array = p_v
		sum_x += float(p[0])
		sum_z += float(p[1])
	var cx := sum_x / float(poly.size())
	var cz := sum_z / float(poly.size())
	var max_r := 1.0
	for p_v: Variant in poly:
		var p: Array = p_v
		max_r = maxf(max_r, Vector2(float(p[0]) - cx, float(p[1]) - cz).length())
	var y0 := float(P.get("y0", 2723.0))
	var y1 := float(P.get("y1", 2728.0))
	var cap := float(P.get("cap", 1.2))
	var taper := float(P.get("taper", 0.15))
	var top_y := y1 + cap * 0.65
	var cyl_h := maxf(top_y - y0, 1.0)
	return _add_cyl(Vector3(cx, y0 + cyl_h * 0.5, cz), maxf(max_r * (1.0 - taper * 0.45), 1.0), cyl_h)
