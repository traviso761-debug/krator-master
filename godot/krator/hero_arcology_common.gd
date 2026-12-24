extends RefCounted
## Shared helpers for the 5 Dedicated Hero Native Godot 4.7.2 Arcology Scenes:
##   - Sky-coupled zero-night-glow atmosphere (`volumetric_fog_emission_energy = 0.0`) + `[T]` / `[` / `]` / `[N]` clock controls,
##   - `[1..6]` camera/walk preset hotkeys,
##   - Clock-coupled night interior window & palace lantern emission modulation,
##   - Polygon ear-clipping for `water_still.gdshader` moats & basins, parabolic `water_fall.gdshader` curtains & soft radial mist puffs,
##   - Volumetric `BoxShape3D` / `CylinderShape3D` / `ConvexPolygonShape3D` builders (`0` `ConcavePolygonShape3D` trimesh!).

const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")
const FALL_SHADER := preload("res://shaders/water_fall.gdshader")


static func enforce_zero_night_glow(sky: Node3D) -> void:
	if sky == null:
		return
	var env_v: Variant = sky.get("env")
	if env_v is Environment:
		var env := env_v as Environment
		env.volumetric_fog_emission_energy = 0.0
		env.volumetric_fog_emission = Color(0.0, 0.0, 0.0)


static func night_factor_for_hour(hour_24: float) -> float:
	var h := fposmod(hour_24, 24.0)
	if h >= 7.2 and h <= 17.2:
		return 0.0
	if h > 17.2 and h < 19.6:
		return smoothstep(17.2, 19.6, h)
	if h > 4.8 and h < 7.2:
		return 1.0 - smoothstep(4.8, 7.2, h)
	return 1.0


static func collect_night_glow_targets(root: Node, warm_color := Color(1.0, 0.72, 0.34)) -> Array:
	var out: Array = []
	var seen := {}
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var mats_here: Array = []
		if n is GeometryInstance3D and (n as GeometryInstance3D).material_override != null:
			mats_here.append([(n as GeometryInstance3D).material_override, (n as Node).name])
		var mesh: Mesh = null
		if n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
		elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
			mesh = (n as MultiMeshInstance3D).multimesh.mesh
		if mesh != null:
			for s in range(mesh.get_surface_count()):
				var sm := mesh.surface_get_material(s)
				if sm != null:
					mats_here.append([sm, (n as Node).name + " " + mesh.surface_get_name(s) + " " + sm.resource_name])
		for pair_v: Variant in mats_here:
			var pair: Array = pair_v
			var m: Material = pair[0]
			if seen.has(m):
				continue
			seen[m] = true
			var tag := (str(pair[1]) + " " + m.resource_name).to_lower()
			if m is BaseMaterial3D:
				var bm := m as BaseMaterial3D
				var is_win := tag.contains("glass") or tag.contains("glaze") or tag.contains("lit") or tag.contains("lamp") or tag.contains("lantern") or tag.contains("alab") or bm.emission_enabled
				if is_win:
					var base_e := bm.emission_energy_multiplier if bm.emission_enabled else 0.0
					var base_c := bm.emission if (bm.emission_enabled and bm.emission.get_luminance() > 0.01) else warm_color
					out.append({"mat": bm, "kind": "std", "base_e": base_e, "col": base_c, "glass": tag.contains("glass") or tag.contains("glaze")})
			elif m is ShaderMaterial:
				var shm := m as ShaderMaterial
				if shm.shader != null and shm.shader.code.contains("uniform float glow_strength"):
					out.append({"mat": shm, "kind": "moonglass", "base_e": 0.42})
		for c in n.get_children():
			stack.append(c)
	return out


static func update_night_glow(targets: Array, hour_24: float, sky: Node3D = null) -> float:
	enforce_zero_night_glow(sky)
	var nk := night_factor_for_hour(hour_24)
	for rec_v: Variant in targets:
		var rec: Dictionary = rec_v
		var k := str(rec["kind"])
		if k == "std":
			var bm := rec["mat"] as BaseMaterial3D
			if bm == null:
				continue
			var base_e := float(rec["base_e"])
			var is_glass := bool(rec.get("glass", false))
			var day_e := base_e * (0.18 if is_glass else 0.45)
			var night_e := maxf(base_e * 1.65, 1.35 if is_glass else 1.85)
			var e := lerpf(day_e, night_e, nk)
			bm.emission_enabled = e > 0.01
			bm.emission = rec["col"] as Color
			bm.emission_energy_multiplier = e
		elif k == "moonglass":
			var shm := rec["mat"] as ShaderMaterial
			if shm != null:
				shm.set_shader_parameter("glow_strength", lerpf(0.35, 1.45, nk))
	return nk


static func handle_hero_keys(host: Node3D, ev: InputEvent, pois: Array) -> bool:
	if not (ev is InputEventKey):
		return false
	var kev := ev as InputEventKey
	if not kev.pressed or kev.echo:
		return false
	var kc := kev.keycode
	var sky: Node3D = host.get("sky")
	if kc == KEY_F2:
		KratorGalleryNav.return_to_gallery(host.get_tree())
		return true
	if kc == KEY_BRACKETLEFT and sky != null:
		sky.set("hour", fposmod(float(sky.get("hour")) - 1.0, 24.0))
		sky.call("_update")
		enforce_zero_night_glow(sky)
		return true
	if kc == KEY_BRACKETRIGHT and sky != null:
		sky.set("hour", fposmod(float(sky.get("hour")) + 1.0, 24.0))
		sky.call("_update")
		enforce_zero_night_glow(sky)
		return true
	if kc == KEY_T and sky != null:
		# Cycle solar phases cleanly (Morning -> Golden Dusk -> Deep Night -> Dawn) or toggle clock
		var cur_h := float(sky.get("hour"))
		var phases: Array[float] = [10.4, 18.2, 22.8, 6.1]
		var best_next := phases[0]
		for pi in range(phases.size()):
			if cur_h < phases[pi] - 0.3:
				best_next = phases[pi]
				break
		if cur_h >= phases[phases.size() - 1] - 0.3:
			best_next = phases[0]
		sky.set("hour", best_next)
		sky.call("_update")
		enforce_zero_night_glow(sky)
		return true
	if kc == KEY_N and sky != null:
		var h_now := float(sky.get("hour"))
		var is_night := night_factor_for_hour(h_now) > 0.5
		sky.set("hour", 10.4 if is_night else 22.6)
		sky.call("_update")
		enforce_zero_night_glow(sky)
		return true
	if kc >= KEY_1 and kc <= KEY_6:
		var idx := int(kc - KEY_1)
		if idx >= 0 and idx < pois.size():
			apply_poi(host, pois[idx] as Dictionary)
			return true
	return false


static func apply_poi(host: Node3D, pd: Dictionary) -> void:
	if bool(pd.get("walk", false)):
		var wp: Vector3 = pd["walk_pos"]
		host.set("walk_mode", true)
		host.call("_place_walker", wp.x, wp.z, wp.y)
		host.set("yaw", deg_to_rad(float(pd.get("yaw_deg", 0.0))))
		host.set("pitch", deg_to_rad(float(pd.get("pitch_deg", -3.0))))
	elif pd.has("eye") and pd.has("target"):
		host.set("walk_mode", false)
		host.call("_look_from", pd["eye"], pd["target"])


static func _pt_in_tri_2d(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var d1 := (p.x - b.x) * (a.y - b.y) - (a.x - b.x) * (p.y - b.y)
	var d2 := (p.x - c.x) * (b.y - c.y) - (b.x - c.x) * (p.y - c.y)
	var d3 := (p.x - a.x) * (c.y - a.y) - (c.x - a.x) * (p.y - a.y)
	var has_neg := (d1 < -1e-6) or (d2 < -1e-6) or (d3 < -1e-6)
	var has_pos := (d1 > 1e-6) or (d2 > 1e-6) or (d3 > 1e-6)
	return not (has_neg and has_pos)


## Ear-clipping triangulator for simple 2D polygons (supports slit-connected moat rings!).
static func ear_clip_2d(pts: PackedVector2Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	var n := pts.size()
	if n < 3:
		return out
	var area2 := 0.0
	for i in range(n):
		var a := pts[i]
		var b := pts[(i + 1) % n]
		area2 += a.x * b.y - b.x * a.y
	var ccw := area2 > 0.0
	var idx: Array[int] = []
	for i in range(n):
		idx.append(i)
	var guard := 0
	while idx.size() > 3 and guard < n * n + 16:
		guard += 1
		var m := idx.size()
		var clipped := false
		for k in range(m):
			var i0 := idx[(k + m - 1) % m]
			var i1 := idx[k]
			var i2 := idx[(k + 1) % m]
			var a := pts[i0]
			var b := pts[i1]
			var c := pts[i2]
			var cross := (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
			if (cross <= 1e-6) if ccw else (cross >= -1e-6):
				continue
			var hit := false
			for j in range(m):
				var ij := idx[j]
				if ij == i0 or ij == i1 or ij == i2:
					continue
				var p := pts[ij]
				if p.distance_squared_to(a) < 1e-5 or p.distance_squared_to(b) < 1e-5 or p.distance_squared_to(c) < 1e-5:
					continue
				if _pt_in_tri_2d(p, a, b, c):
					hit = true
					break
			if not hit:
				out.append(i0)
				out.append(i1)
				out.append(i2)
				idx.remove_at(k)
				clipped = true
				break
		if not clipped:
			var a0 := idx[0]
			var b0 := idx[1]
			var c0 := idx[2]
			out.append(a0)
			out.append(b0)
			out.append(c0)
			idx.remove_at(1)
	if idx.size() == 3:
		out.append(idx[0])
		out.append(idx[1])
		out.append(idx[2])
	return out


## Builds a slit-connected polygon ring `[outer..., hole reversed...]` as a `water_still.gdshader` `MeshInstance3D`.
static func build_moat_ring_water(parent: Node3D, nm: String, outer_arr: Array, hole_arr: Array, level_y: float, col: Vector3, roughness := 0.06) -> MeshInstance3D:
	var n_o := outer_arr.size()
	var n_h := hole_arr.size()
	if n_o < 3:
		return null
	var poly := PackedVector2Array()
	if n_h < 3:
		for p_v: Variant in outer_arr:
			var p: Array = p_v
			poly.append(Vector2(float(p[0]), float(p[1])))
	else:
		var o0 := Vector2(float((outer_arr[0] as Array)[0]), float((outer_arr[0] as Array)[1]))
		var o1 := Vector2(float((outer_arr[1] as Array)[0]), float((outer_arr[1] as Array)[1]))
		var on_last := Vector2(float((outer_arr[n_o - 1] as Array)[0]), float((outer_arr[n_o - 1] as Array)[1]))
		var h0 := Vector2(float((hole_arr[0] as Array)[0]), float((hole_arr[0] as Array)[1]))
		var h1 := Vector2(float((hole_arr[1] as Array)[0]), float((hole_arr[1] as Array)[1]))
		var hn_last := Vector2(float((hole_arr[n_h - 1] as Array)[0]), float((hole_arr[n_h - 1] as Array)[1]))
		poly.append(o0.lerp(o1, 0.002))
		for i in range(1, n_o):
			var po: Array = outer_arr[i]
			poly.append(Vector2(float(po[0]), float(po[1])))
		poly.append(o0.lerp(on_last, 0.002))
		poly.append(h0.lerp(hn_last, 0.002))
		for i in range(n_h - 1, 0, -1):
			var ph: Array = hole_arr[i]
			poly.append(Vector2(float(ph[0]), float(ph[1])))
		poly.append(h0.lerp(h1, 0.002))

	var tris := ear_clip_2d(poly)
	if tris.size() < 3:
		return null
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var I := PackedInt32Array()
	V.resize(poly.size())
	N.resize(poly.size())
	for i in range(poly.size()):
		V[i] = Vector3(poly[i].x, level_y, poly[i].y)
		N[i] = Vector3.UP
	for t in range(0, tris.size(), 3):
		var i0 := tris[t]
		var i1 := tris[t + 1]
		var i2 := tris[t + 2]
		var cr := (V[i1] - V[i0]).cross(V[i2] - V[i0])
		if cr.y > 0.0:
			I.append_array([i0, i2, i1])
		else:
			I.append_array([i0, i1, i2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var wmat := ShaderMaterial.new()
	wmat.shader = STILL_SHADER
	wmat.set_shader_parameter("colour", col)
	wmat.set_shader_parameter("roughness", roughness)
	wmat.set_shader_parameter("vary_k", 0.65)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = wmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Builds a parabolic falling waterfall curtain `MeshInstance3D` driven by `res://shaders/water_fall.gdshader`.
static func build_waterfall_curtain(parent: Node3D, nm: String, lip_a: Vector3, lip_b: Vector3, dir_xz: Vector2, drop_m: float, speed_mps: float = 2.8, fall_k: float = 1.35) -> MeshInstance3D:
	var rows := 28
	var cols := 10
	var fwd := dir_xz.normalized() if dir_xz.length_squared() > 1e-5 else Vector2(0.0, -1.0)
	var lip_w := lip_a.distance_to(lip_b)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var I := PackedInt32Array()
	for r in range(rows + 1):
		var f := float(r) / float(rows)
		var y_drop := f * f * drop_m
		var out_d := f * speed_mps * sqrt(maxf(0.1, 2.0 * drop_m / 9.81)) * 0.52
		var spread := 1.0 + 0.16 * f
		var mid := (lip_a + lip_b) * 0.5
		for c in range(cols + 1):
			var u := float(c) / float(cols)
			var base_p := mid + (lip_a.lerp(lip_b, u) - mid) * spread
			var p := Vector3(base_p.x + fwd.x * out_d, base_p.y - y_drop, base_p.z + fwd.y * out_d)
			V.append(p)
			N.append(Vector3(fwd.x, 0.25, fwd.y).normalized())
			UV0.append(Vector2(u, f))
	var stride := cols + 1
	for r in range(rows):
		for c in range(cols):
			var a := r * stride + c
			var b := a + 1
			var d := a + stride
			var e := d + 1
			I.append_array([a, b, d, b, e, d])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var fmat := ShaderMaterial.new()
	fmat.shader = FALL_SHADER
	fmat.set_shader_parameter("colour", Vector3(0.56, 0.74, 0.78))
	fmat.set_shader_parameter("opacity", 0.94)
	fmat.set_shader_parameter("lip_w", maxf(1.0, lip_w))
	fmat.set_shader_parameter("lip_k", 0.88)
	fmat.set_shader_parameter("foot_k", 0.84)
	fmat.set_shader_parameter("fall_k", fall_k)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = fmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Builds a soft radial gradient puff texture for cataract spray / mist (`0` blocky particle quads!).
static func make_soft_mist_particles(parent: Node3D, nm: String, pos: Vector3, box_extents: Vector3, amount := 42) -> CPUParticles3D:
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in range(sz):
		for x in range(sz):
			var uv := (Vector2(float(x) + 0.5, float(y) + 0.5) / float(sz)) * 2.0 - Vector2.ONE
			var r := uv.length()
			var a := pow(clampf(1.0 - r, 0.0, 1.0), 2.2) * 0.42
			img.set_pixel(x, y, Color(0.92, 0.96, 0.98, a))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)

	var pmat := StandardMaterial3D.new()
	pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pmat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	pmat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pmat.billboard_keep_scale = true
	pmat.vertex_color_use_as_albedo = true
	pmat.albedo_texture = tex
	pmat.roughness = 0.92

	var qm := QuadMesh.new()
	qm.size = Vector2(7.5, 7.5)
	qm.material = pmat

	var cp := CPUParticles3D.new()
	cp.name = nm
	cp.position = pos
	cp.mesh = qm
	cp.amount = amount
	cp.lifetime = 3.2
	cp.preprocess = 1.5
	cp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	cp.emission_box_extents = box_extents
	cp.direction = Vector3(0.0, 1.0, -0.25)
	cp.spread = 38.0
	cp.gravity = Vector3(0.0, 0.45, 0.0)
	cp.initial_velocity_min = 1.4
	cp.initial_velocity_max = 3.4
	cp.scale_amount_min = 0.85
	cp.scale_amount_max = 2.15
	cp.color = Color(0.90, 0.95, 0.97, 0.52)
	parent.add_child(cp)
	return cp


## Volumetric star-polygon collider: decomposes star `[p_0..p_{m-1}]` around `(cx, cz)` into `m` exact convex triangular prisms (`0` trimesh!).
static func add_star_prism_colliders(body: StaticBody3D, cx: float, cz: float, pts_arr: Array, y0: float, y1: float) -> int:
	if body == null or pts_arr.size() < 3 or y1 <= y0 + 0.05:
		return 0
	var m := pts_arr.size()
	var added := 0
	for i in range(m):
		var pa: Array = pts_arr[i]
		var pb: Array = pts_arr[(i + 1) % m]
		var ax := float(pa[0])
		var az := float(pa[1])
		var bx := float(pb[0])
		var bz := float(pb[1])
		var area2 := absf((ax - cx) * (bz - cz) - (az - cz) * (bx - cx))
		if area2 < 0.05:
			continue
		var cs := CollisionShape3D.new()
		var hull := ConvexPolygonShape3D.new()
		hull.points = PackedVector3Array([
			Vector3(cx, y0, cz), Vector3(ax, y0, az), Vector3(bx, y0, bz),
			Vector3(cx, y1, cz), Vector3(ax, y1, az), Vector3(bx, y1, bz),
		])
		cs.shape = hull
		body.add_child(cs)
		added += 1
	return added


## Volumetric convex polygon prism collider for a convex 2D polygon (`hexagons`, `islands`, `courts`).
static func add_convex_prism_collider(body: StaticBody3D, pts_arr: Array, y0: float, y1: float) -> bool:
	if body == null or pts_arr.size() < 3 or y1 <= y0 + 0.05:
		return false
	var pv := PackedVector3Array()
	for p_v: Variant in pts_arr:
		var p: Array = p_v
		var px := float(p[0])
		var pz := float(p[1])
		pv.append(Vector3(px, y0, pz))
		pv.append(Vector3(px, y1, pz))
	var cs := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	hull.points = pv
	cs.shape = hull
	body.add_child(cs)
	return true


## Volumetric walkable ramp/stair wedge collider between `p0` and `p1` of width `w` down to `y_base`.
static func add_ramp_collider(body: StaticBody3D, p0: Vector3, p1: Vector3, w: float, y_base: float) -> bool:
	if body == null:
		return false
	var d := Vector3(p1.x - p0.x, 0.0, p1.z - p0.z)
	if d.length() < 0.05:
		return false
	var s := Vector3(-d.z, 0.0, d.x).normalized() * (w * 0.5)
	var cs := CollisionShape3D.new()
	var hull := ConvexPolygonShape3D.new()
	hull.points = PackedVector3Array([
		p0 - s, p0 + s, p1 - s, p1 + s,
		Vector3(p0.x - s.x, y_base, p0.z - s.z),
		Vector3(p0.x + s.x, y_base, p0.z + s.z),
		Vector3(p1.x - s.x, y_base, p1.z - s.z),
		Vector3(p1.x + s.x, y_base, p1.z + s.z),
	])
	cs.shape = hull
	body.add_child(cs)
	return true


## Volumetric box segment collider along 2D endpoints `a -> b`.
static func add_segment_box_collider(body: StaticBody3D, a: Vector2, b: Vector2, y0: float, y1: float, thickness: float) -> bool:
	if body == null or y1 <= y0 + 0.05:
		return false
	var d := b - a
	var L := d.length()
	if L < 0.05:
		return false
	var yaw := atan2(-d.y, d.x)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(L, y1 - y0, maxf(0.2, thickness))
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3((a.x + b.x) * 0.5, (y0 + y1) * 0.5, (a.y + b.y) * 0.5))
	body.add_child(cs)
	return true


## Volumetric gatehouse arch colliders: left pier + right pier + upper lintel so the central archway stays genuinely walkable!
static func add_gate_arch_colliders(body: StaticBody3D, pos: Vector3, yaw: float, total_w: float, depth: float, total_h: float, arch_w: float, arch_h: float) -> int:
	if body == null:
		return 0
	var pier_w := maxf(1.0, (total_w - arch_w) * 0.5)
	var b := Basis(Vector3.UP, yaw)
	var added := 0
	for sx: float in [-1.0, 1.0]:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(pier_w, total_h, depth)
		cs.shape = bs
		var off := b * Vector3(sx * (arch_w * 0.5 + pier_w * 0.5), total_h * 0.5, 0.0)
		cs.transform = Transform3D(b, pos + off)
		body.add_child(cs)
		added += 1
	if total_h > arch_h + 0.4:
		var lh := total_h - arch_h
		var cs_l := CollisionShape3D.new()
		var bs_l := BoxShape3D.new()
		bs_l.size = Vector3(arch_w, lh, depth)
		cs_l.shape = bs_l
		cs_l.transform = Transform3D(b, pos + Vector3(0.0, arch_h + lh * 0.5, 0.0))
		body.add_child(cs_l)
		added += 1
	return added
