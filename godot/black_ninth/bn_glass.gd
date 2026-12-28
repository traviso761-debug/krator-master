extends RefCounted
## LOOKING-GLASSES THAT LOOK. All the panes that hang in one plane share one picture: a second camera stands as far behind the wall as the visitor stands before it,
## looks straight out of the wall, and sees through a frustum that is cut to the panes one has in sight (Camera3D's own off-axis kind, its near plane the plane of the glass, so that
## nothing behind the wall is ever in the way). The nearer one goes, the smaller the piece, and the sharper. Off with --fx-off=bn_glass: they are black then.
##   hang(z, name, xf, panes, o) -> {mat, pane}
##     xf: the plane in the zone's axes (x along it, y up, z out of the glass, toward whoever looks); panes: Array[Rect2] in the plane (x, y from the foot, w, h)
##     o: px (Vector2i, 1024 x 512), far (how deep the room is: 24), from (how far away it still works: 22), tint, bend, age,
##        also (render layers that it sees and the visitor does not)
##     pane.call(i) -> MeshInstance3D: the i-th pane, its foot's middle at the origin, looking to +z: to be hung in the zone, or on a leaf that turns
## An eye that sees itself in it sees nothing: whoever walks here has no body in the first person. The house says that they are hung crooked, for that very purpose

const PLANE := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))


static func hang(z: Node3D, name: String, xf: Transform3D, panes: Array, o := {}) -> Dictionary:
	var host: Node = z.get("host")
	var px: Vector2i = o.get("px", Vector2i(1024, 512))
	var far: float = o.get("far", 24.0)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://black_ninth/shaders/bn_glass.gdshader")
	for q: String in ["tint", "bend", "age"]:
		if o.has(q):
			mat.set_shader_parameter(q, o[q])
	var out := {"mat": mat}
	out["pane"] = func(i: int) -> MeshInstance3D:
		var r: Rect2 = panes[i]
		var mi := MeshInstance3D.new()
		mi.name = "%s%d" % [name, i]
		var hw := r.size.x * 0.5
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-hw, 0, 0), Vector3(-hw, r.size.y, 0), Vector3(hw, r.size.y, 0), Vector3(hw, 0, 0)])
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
		arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(r.position.x, r.position.y), Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y), Vector2(r.end.x, r.position.y)])
		arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, mat)
		mi.mesh = m
		mi.layers = z.call("layers")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		return mi
	if not KFxSwitch.on("bn_glass"):
		mat.set_shader_parameter("on", 0.0)
		return out
	var sv := SubViewport.new()
	sv.name = name + "View"
	sv.size = px
	sv.use_hdr_2d = true
	sv.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	sv.positional_shadow_atlas_size = 2048
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.ssao_enabled = false
	env.glow_enabled = false
	var cam := Camera3D.new()
	cam.name = "Behind"
	cam.environment = env
	cam.cull_mask = int(z.call("layers")) | (1 << 19) | int(o.get("also", 0))
	sv.add_child(cam)
	z.add_child(sv)
	mat.set_shader_parameter("seen", sv.get_texture())
	z.call("tick", func(_dt: float) -> void:
		var c: Camera3D = host.get("cam")
		if c == null or not c.is_inside_tree() or not z.is_visible_in_tree():
			sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
			return
		var g := z.global_transform * xf
		var e := g.affine_inverse() * c.global_position
		var r := Rect2()
		var any := false
		if e.z > 0.04 and e.z < float(o.get("from", 22.0)):
			for q: Rect2 in panes:
				if _in_sight(c, g, q):
					r = q if not any else r.merge(q)
					any = true
		if not any:
			sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
			return
		r = _fit(_clip(c, g, r), float(px.x) / float(px.y))
		cam.global_transform = Transform3D(g.basis * PLANE, g * Vector3(e.x, e.y, -e.z))
		var m := r.get_center()
		cam.set_frustum(r.size.y, Vector2(e.x - m.x, m.y - e.y), maxf(e.z, 0.05), far + e.z)
		mat.set_shader_parameter("rect", Vector4(r.position.x, r.position.y, r.end.x, r.end.y))
		var he: Environment = (host.get("sky") as Object).get("env")
		env.ambient_light_color = he.ambient_light_color
		env.ambient_light_energy = he.ambient_light_energy
		sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS)
	return out


static func _in_sight(c: Camera3D, g: Transform3D, q: Rect2) -> bool:
	for u: Vector2 in [Vector2(0.5, 0.5), Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0.5, 0), Vector2(0.5, 1), Vector2(0, 0.5), Vector2(1, 0.5), Vector2(0.5, 0.25), Vector2(0.5, 0.75)]:
		var p := q.position + q.size * u
		if c.is_position_in_frustum(g * Vector3(p.x, p.y, 0)):
			return true
	var hit: Variant = Plane(g.basis.z.normalized(), g.origin).intersects_ray(c.global_position, -c.global_basis.z)      # (so near that no point of it is in the picture)
	if hit == null:
		return false
	var l := g.affine_inverse() * (hit as Vector3)
	return q.has_point(Vector2(l.x, l.y))


## of a piece of the plane, what the camera's four corners leave
static func _clip(c: Camera3D, g: Transform3D, r: Rect2) -> Rect2:
	var sz := c.get_viewport().get_visible_rect().size
	var plane := Plane(g.basis.z.normalized(), g.origin)
	var inv := g.affine_inverse()
	var seen := Rect2()
	for j in 4:
		var s := Vector2(sz.x * float(j % 2), sz.y * float(j / 2))
		var hit: Variant = plane.intersects_ray(c.project_ray_origin(s), c.project_ray_normal(s))
		if hit == null:
			return r
		var l := inv * (hit as Vector3)
		seen = Rect2(l.x, l.y, 0, 0) if j == 0 else seen.expand(Vector2(l.x, l.y))
	var q := r.intersection(seen.grow(0.05))
	return q if q.size.x > 0.05 and q.size.y > 0.05 else r


static func _fit(r: Rect2, aspect: float) -> Rect2:
	var w := maxf(r.size.x, r.size.y * aspect)
	var h := w / aspect
	return Rect2(r.get_center() - Vector2(w, h) * 0.5, Vector2(w, h))
