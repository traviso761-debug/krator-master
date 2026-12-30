extends RefCounted
## LOOKING-GLASSES THAT HANG CROOKED: each in a plane of its own, on a wall or on a leaf that turns (bn_glass.gd is for those that share one plane, and one picture).
## A few of them have a picture at once, those one sees most of: the first of them anew in every frame and cut to what of it one has in sight, the others by turns. Whatever is
## too small or too far for one of its own is lent its neighbour's. Off with --fx-off=bn_glass, as the others.
##   hang(z, name, sizes, o) -> {pane, panes}
##     sizes: Array[Vector2], how wide and how high each is
##     o: slots (how many pictures: 4), px (Vector2i, of one of them: 384 x 868), far (how deep the room is: 22), from (how far away it still works: 20), tint, bend, age,
##        also (Callable(i) -> int: render layers that the i-th sees and the visitor does not), clear (Array: those that one can be made to see through, by `gone`),
##        askew (Callable(i, t) -> Basis: what the picture of the i-th is turned by, beyond what an honest glass would do)
##     pane.call(i) -> MeshInstance3D: the i-th, its foot's middle at the origin, looking to +z

const Glass := preload("res://black_ninth/bn_glass.gd")
const DIR := "res://black_ninth/shaders/"
const APART := 3.7                       # (no two of them have the same spots)


static func hang(z: Node3D, name: String, sizes: Array, o := {}) -> Dictionary:
	var host: Node = z.get("host")
	var px: Vector2i = o.get("px", Vector2i(384, 868))
	var far: float = o.get("far", 22.0)
	var from: float = o.get("from", 20.0)
	var clear: Array = o.get("clear", [])
	var n := sizes.size()
	var panes: Array = []
	panes.resize(n)
	var mats: Array = []
	for i in n:
		var mat := ShaderMaterial.new()
		mat.shader = load(DIR + ("bn_crooked.gdshader" if clear.has(i) else "bn_glass.gdshader"))
		for q: String in ["tint", "bend", "age"]:
			if o.has(q):
				mat.set_shader_parameter(q, o[q])
		mats.append(mat)
	var out := {"panes": panes}
	out["pane"] = func(i: int) -> MeshInstance3D:
		var r: Vector2 = sizes[i]
		var hw := r.x * 0.5
		var u := APART * i
		var arr: Array = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-hw, 0, 0), Vector3(-hw, r.y, 0), Vector3(hw, r.y, 0), Vector3(hw, 0, 0)])
		arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
		arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(u - hw, 0), Vector2(u - hw, r.y), Vector2(u + hw, r.y), Vector2(u + hw, 0)])
		arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, mats[i])
		var mi := MeshInstance3D.new()
		mi.name = "%s%d" % [name, i]
		mi.mesh = m
		mi.layers = z.call("layers")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		panes[i] = mi
		return mi
	if not KFxSwitch.on("bn_glass"):
		for m: ShaderMaterial in mats:
			m.set_shader_parameter("on", 0.0)
		return out
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.ssao_enabled = false
	env.glow_enabled = false
	var slots: Array = []
	for s in int(o.get("slots", 4)):
		var sv := SubViewport.new()
		sv.name = "%sView%d" % [name, s]
		sv.size = px
		sv.use_hdr_2d = true
		sv.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
		sv.positional_shadow_atlas_size = 512
		sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
		var cam := Camera3D.new()
		cam.name = "Behind"
		cam.environment = env
		sv.add_child(cam)
		z.add_child(sv)
		slots.append({"sv": sv, "cam": cam, "of": -1, "new": false, "rect": Rect2()})
	var st := {"t": 0.0, "n": 0}
	var also: Callable = o.get("also", Callable())
	var askew: Callable = o.get("askew", Callable())
	var base := int(z.call("layers")) | (1 << 19) | Glass.LAMPS      # (a lamp is seen by whoever sees the first layer: without it the glass showed the room with every lamp out)
	z.call("tick", func(dt: float) -> void:
		st["t"] = float(st["t"]) + dt
		var c: Camera3D = host.get("cam")
		var seen: Array = []
		if c != null and c.is_inside_tree() and z.is_visible_in_tree():
			for i in n:
				var mi: MeshInstance3D = panes[i]
				if mi == null or not mi.is_visible_in_tree():
					continue
				var g := mi.global_transform
				var e := g.affine_inverse() * c.global_position
				var size: Vector2 = sizes[i]
				var d := (g * Vector3(0, size.y * 0.5, 0)).distance_to(c.global_position)
				if e.z < 0.04 or d > from:
					continue
				var q := Rect2(-size.x * 0.5, 0.0, size.x, size.y)
				if Glass._in_sight(c, g, q):
					seen.append([e.z / maxf(d, 0.3) * size.x * size.y / maxf(d * d, 0.09), i, g, e, q])
		if seen.is_empty():
			for s: Dictionary in slots:
				(s["sv"] as SubViewport).render_target_update_mode = SubViewport.UPDATE_DISABLED
			return
		seen.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
		# who has a picture: those one sees most of. Whoever has one already keeps it
		var want := {}
		for j in mini(seen.size(), slots.size()):
			want[int(seen[j][1])] = seen[j]
		var free: Array = []
		for s: Dictionary in slots:
			if want.has(int(s["of"])):
				want[int(s["of"])] = [s, want[int(s["of"])]]
			else:
				s["of"] = -1
				free.append(s)
		for i: int in want:
			if (want[i] as Array).size() == 2:
				continue
			var s: Dictionary = free.pop_back()
			s["of"] = i
			s["new"] = true
			want[i] = [s, want[i]]
		var first := int(seen[0][1])
		var turn := (int(st["n"]) / 2) % maxi(1, want.size() - 1)
		var odd := int(st["n"]) % 2 == 0
		st["n"] = int(st["n"]) + 1
		var he: Environment = (host.get("sky") as Object).get("env")
		env.ambient_light_color = he.ambient_light_color
		env.ambient_light_energy = he.ambient_light_energy
		var j := 0
		for i: int in want:
			var s: Dictionary = want[i][0]
			var live := i == first or bool(s["new"]) or (odd and j == turn)
			if i != first:
				j += 1
			(s["sv"] as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE if live else SubViewport.UPDATE_DISABLED
			if not live:
				continue
			s["new"] = false
			var a: Array = want[i][1]
			var g: Transform3D = a[2]
			var e: Vector3 = a[3]
			var q: Rect2 = a[4]
			var r := Glass._fit(Glass._clip(c, g, q) if i == first else q, float(px.x) / float(px.y))
			var near := maxf(e.z, 0.05)
			var f := 1.0
			if askew.is_valid():      # (the picture is turned about the middle of the pane, and so is the hole one sees it through: a little of the wall would stand in it)
				var b: Basis = askew.call(i, st["t"])
				if not b.is_equal_approx(Basis.IDENTITY):
					var mid := Vector3(0, q.size.y * 0.5, 0)
					g = g * Transform3D(b, mid - b * mid)
					f = (near + 0.08) / near
			var cam: Camera3D = s["cam"]
			cam.cull_mask = base | (int(also.call(i)) if also.is_valid() else 0)
			cam.global_transform = Transform3D(g.basis * Glass.PLANE, g * Vector3(e.x, e.y, -e.z))
			var m := r.get_center()
			cam.set_frustum(r.size.y * f, Vector2(e.x - m.x, m.y - e.y) * f, near * f, far + e.z)
			s["rect"] = r
		# whoever has none looks into the nearest one's
		for a: Array in seen:
			var i: int = a[1]
			var s: Dictionary = want[i][0] if want.has(i) else {}
			if s.is_empty():
				for q: Dictionary in slots:
					if int(q["of"]) >= 0 and (s.is_empty() or absi(int(q["of"]) - i) < absi(int(s["of"]) - i)):
						s = q
			var r: Rect2 = s["rect"]
			var u := APART * i
			(mats[i] as ShaderMaterial).set_shader_parameter("seen", (s["sv"] as SubViewport).get_texture())
			(mats[i] as ShaderMaterial).set_shader_parameter("rect", Vector4(u + r.position.x, r.position.y, u + r.end.x, r.end.y)))
	return out
