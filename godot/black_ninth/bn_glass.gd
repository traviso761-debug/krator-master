extends RefCounted
## LOOKING-GLASSES THAT LOOK. All the panes that hang in one plane share one picture: a second camera stands as far behind the wall as the visitor stands before it,
## looks straight out of the wall, and sees through a frustum that is cut to the panes one has in sight (Camera3D's own off-axis kind, its near plane the plane of the glass, so that
## nothing behind the wall is ever in the way). The nearer one goes, the smaller the piece, and the sharper. Off with --fx-off=bn_glass: they are black then.
##   hang(z, name, xf, panes, o) -> {mat, pane}
##     xf: the plane in the zone's axes (x along it, y up, z out of the glass, toward whoever looks); panes: Array[Rect2] in the plane (x, y from the foot, w, h)
##     o: px (Vector2i, 1024 x 512), far (how deep the room is: 24), from (how far away it still works: 22), tint, bend, age,
##        also (render layers that it sees and the visitor does not), zones (ids of others it looks into), when (a Callable: only while this says so),
##        fades (its shader's `on` goes to 0 while no picture is drawn for it: water is then what it is everywhere else)
##     pane.call(i) -> MeshInstance3D: the i-th pane, its foot's middle at the origin, looking to +z: to be hung in the zone, or on a leaf that turns
## Whoever looks sees somebody: the host draws a pilgrim on the layer HIM, for the glasses' cameras alone, in every zone whose meta `glass` says so (black_ninth.gd, _tick_own)
##   dome(z, name, xf, half, R, o) -> MeshInstance3D: a round glass that stands out, and shows whatever is before it, small (the giant's face; bn_face.gdshader)

const HIM := 1 << 20
const LAMPS := 1               # (a lamp is a thing on a layer too, whatever it lights: every lamp here is on the first. A glass whose camera did not ask for that one showed its room with all
                               # the lamps out, and for a whole draft we took it for a dark room)
const PLANE := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))


static func hang(z: Node3D, name: String, xf: Transform3D, panes: Array, o := {}) -> Dictionary:
	var host: Node = z.get("host")
	var px: Vector2i = o.get("px", Vector2i(1024, 512))
	var far: float = o.get("far", 24.0)
	var mat := ShaderMaterial.new()
	mat.shader = load(str(o.get("shader", "res://black_ninth/shaders/bn_glass.gdshader")))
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
	cam.cull_mask = int(z.call("layers")) | (1 << 19) | LAMPS | int(o.get("also", 0))
	sv.add_child(cam)
	z.add_child(sv)
	mat.set_shader_parameter("seen", sv.get_texture())
	var fades: bool = o.get("fades", false)
	z.call("tick", func(_dt: float) -> void:
		var c: Camera3D = host.get("cam")
		if c == null or not c.is_inside_tree() or not z.is_visible_in_tree() or (o.has("when") and not bool((o["when"] as Callable).call())):
			sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
			if fades:
				mat.set_shader_parameter("on", 0.0)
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
		if fades:
			mat.set_shader_parameter("on", 1.0)
		if o.has("zones"):
			var bits: int = int(z.call("layers")) | (1 << 19) | LAMPS | int(o.get("also", 0))
			for id: String in o["zones"]:
				if (host.get("zones") as Dictionary).has(id):
					bits |= int(((host.get("zones") as Dictionary)[id] as Node3D).call("layers"))
			cam.cull_mask = bits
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


## of a piece of the plane, what is in the camera's picture: the piece is cut by the picture's four sides one after another (its corners alone say nothing once one of them looks over the
## horizon of a water, and all of it was drawn for the sake of a corner)
static func _clip(c: Camera3D, g: Transform3D, r: Rect2) -> Rect2:
	var sz := c.get_viewport().get_visible_rect().size
	var o := c.global_position
	var ahead := -c.global_basis.z.normalized()
	var ray: Array[Vector3] = []
	for s: Vector2 in [Vector2.ZERO, Vector2(sz.x, 0), sz, Vector2(0, sz.y)]:
		ray.append(c.project_ray_normal(s))
	var cuts: Array[Plane] = [Plane(ahead, o + ahead * 0.03)]
	for j in 4:
		var n := ray[j].cross(ray[(j + 1) % 4]).normalized()
		cuts.append(Plane(n if n.dot(ahead) > 0.0 else -n, o))
	var poly: Array[Vector3] = []
	for q: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		poly.append(g * Vector3(q.x, q.y, 0.0))
	for cut: Plane in cuts:
		var left: Array[Vector3] = []
		for j in poly.size():
			var a := poly[j]
			var b := poly[(j + 1) % poly.size()]
			var da := cut.distance_to(a)
			var db := cut.distance_to(b)
			if da >= 0.0:
				left.append(a)
			if (da >= 0.0) != (db >= 0.0):
				left.append(a.lerp(b, da / (da - db)))
		poly = left
		if poly.is_empty():
			return r
	var inv := g.affine_inverse()
	var seen := Rect2()
	for j in poly.size():
		var l := inv * poly[j]
		seen = Rect2(l.x, l.y, 0, 0) if j == 0 else seen.expand(Vector2(l.x, l.y))
	var q := r.intersection(seen.grow(0.05))
	return q if q.size.x > 0.05 and q.size.y > 0.05 else r


static func _fit(r: Rect2, aspect: float) -> Rect2:
	var w := maxf(r.size.x, r.size.y * aspect)
	var h := w / aspect
	return Rect2(r.get_center() - Vector2(w, h) * 0.5, Vector2(w, h))


## A DOME of glass over an oval. xf: its middle, x across, y up, z out of it (the zone's axes); half: half its width and height; R: of what ball it is a piece.
## o: look (where the camera in it looks, in the zone's axes: out of the glass), fov (92), px (512), reach (how far off most of what it shows stands: 7.5), far (26),
##    from (how far away it still works: 46), near (from where on it is drawn in every frame: 16; farther off in every third),
##    also (more layers), when (Callable(eye in the zone's axes) -> bool: can it be seen from there), and the shader's tint, bend, chalk
static func dome(z: Node3D, name: String, xf: Transform3D, half: Vector2, R: float, o := {}) -> MeshInstance3D:
	var host: Node = z.get("host")
	var mat := ShaderMaterial.new()
	mat.shader = load("res://black_ninth/shaders/bn_face.gdshader")
	for q: String in ["tint", "bend", "chalk", "reach"]:
		if o.has(q):
			mat.set_shader_parameter(q, o[q])
	var gl: Array = o.get("glints", [])      # (lamps it is to show from however far: [place in the zone's axes, radians wide])
	if not gl.is_empty():
		var at := PackedVector4Array()
		for q: Array in gl:
			var p: Vector3 = (z.transform as Transform3D) * (q[0] as Vector3)
			at.append(Vector4(p.x, p.y, p.z, float(q[1])))
		at.resize(24)
		mat.set_shader_parameter("glint", at)
		mat.set_shader_parameter("glints", mini(gl.size(), 24))
	var v := PackedVector3Array([Vector3.ZERO])
	var n := PackedVector3Array([Vector3.BACK])
	var u := PackedVector2Array([Vector2.ZERO])
	var ix := PackedInt32Array()
	const SEG := 48
	const RINGS := 8
	for r in RINGS:
		var f := float(r + 1) / RINGS
		for j in SEG:
			var a := TAU * j / SEG
			var p := Vector2(cos(a) * half.x, sin(a) * half.y) * f
			v.append(Vector3(p.x, p.y, -p.length_squared() / (2.0 * R)))
			n.append(Vector3(p.x / R, p.y / R, 1.0).normalized())
			u.append(Vector2(cos(a), sin(a)) * f)
			var j1 := (j + 1) % SEG
			if r == 0:
				ix.append_array([0, 1 + j1, 1 + j])
			else:
				var i0 := 1 + (r - 1) * SEG
				var i1 := 1 + r * SEG
				ix.append_array([i0 + j, i0 + j1, i1 + j1, i0 + j, i1 + j1, i1 + j])
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = u
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = m
	mi.transform = xf
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	if not KFxSwitch.on("bn_glass"):
		mat.set_shader_parameter("on", 0.0)
		return mi
	var px: int = o.get("px", 512)
	var sv := SubViewport.new()
	sv.name = name + "View"
	sv.size = Vector2i(px, px)
	sv.use_hdr_2d = true
	sv.positional_shadow_atlas_size = 1024
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var cam := Camera3D.new()
	cam.name = "Within"
	cam.environment = env
	cam.fov = o.get("fov", 92.0)
	cam.near = 0.10
	cam.far = o.get("far", 26.0)
	sv.add_child(cam)
	z.add_child(sv)
	mat.set_shader_parameter("seen", sv.get_texture())
	mat.set_shader_parameter("half_tan", tan(deg_to_rad(cam.fov) * 0.5))
	var look: Vector3 = o["look"]
	var st := {"n": 0}
	z.call("tick", func(_dt: float) -> void:
		var c: Camera3D = host.get("cam")
		st["n"] = int(st["n"]) + 1
		var on := c != null and c.is_inside_tree() and z.is_visible_in_tree()
		var g := z.global_transform * xf
		var e := Vector3.ZERO
		if on:
			e = g.affine_inverse() * c.global_position
			on = e.z > 0.05 and e.length() < float(o.get("from", 46.0)) and (not o.has("when") or bool((o["when"] as Callable).call(z.global_transform.affine_inverse() * c.global_position)))
		if on:
			on = false
			for q: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				if c.is_position_in_frustum(g * Vector3(q.x * half.x, q.y * half.y, 0.0)):
					on = true
					break
		if not on:
			sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
			return
		if e.length() > float(o.get("near", 16.0)):
			if int(st["n"]) % 3 != 0:
				return      # (what it last drew is still in it)
			sv.render_target_update_mode = SubViewport.UPDATE_ONCE
		else:
			sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		var see := (z.global_basis * look).normalized()
		cam.global_transform = Transform3D(Basis.looking_at(see, Vector3.UP), g.origin + see * 0.06)
		var bits: int = int(z.call("layers")) | (1 << 19) | LAMPS | HIM | int(o.get("also", 0))
		for id: String in o.get("zones", []):
			if (host.get("zones") as Dictionary).has(id):
				bits |= int(((host.get("zones") as Dictionary)[id] as Node3D).call("layers"))
		cam.cull_mask = bits
		mat.set_shader_parameter("eye", cam.global_position)
		mat.set_shader_parameter("turned", cam.global_basis.inverse())
		var he: Environment = (host.get("sky") as Object).get("env")
		env.ambient_light_color = he.ambient_light_color
		env.ambient_light_energy = he.ambient_light_energy)
	return mi
