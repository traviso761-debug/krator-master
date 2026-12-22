extends Node3D
## THE COPPER-FISSURE VENT'S LAVA (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md; biomes/firebliss/PLAN.md sections 5 and 7:
## the range's one open vent, its other cones only degas). The bake's lava record (tools/bake_west_expansion.py lava_mask, read
## by xanadu/xa_west.gd) on the drawn ground, in the canonical lava shader (shaders/krator_lava.gdshader): the crater's small
## lake (mode 0, level) and the flow from the fissure on the flank down its own drainage (mode 2, a cooling lobe laid on the
## ground, thickest along its middle). The ground's shader draws the scorched bed under it and, past the meshes' reach, the
## cracks' glow (es_ground.gdshader west_lava), so nothing here stands off the ground from afar.
##   setup(region) under the open world's anchor (scene frame); stats {lake_cells, flow_cells, level, climb}

const LavaShader := preload("res://shaders/krator_lava.gdshader")
const XaWest := preload("res://xanadu/xa_west.gd")
const THICK := 3.2                  # metres the flow stands over the ground along its middle
const LIFT := 0.25
const REACH := 5200.0               # metres: past it the ground's own glow stands in
const CRATER := 330.0              # metres round the vent that are the crater's: the flow starts beyond (its fissure is 400 m out)
const COVER_LAKE_COOL := 0.14       # the bake writes 0.12 for the lake's cells

var region: RefCounted = null
var stats := {"lake_cells": 0, "flow_cells": 0}
var lake: MeshInstance3D = null
var flow: MeshInstance3D = null


func setup(p_region: RefCounted) -> bool:
	region = p_region
	if XaWest.lava == null:
		return false
	var im: Image = XaWest.lava
	var cell := float(XaWest.lava_rec["cell"])
	var off: Vector2 = region.get("off")
	var o := Vector2(float(XaWest.lava_rec["x0"]), float(XaWest.lava_rec["z0"])) - off
	var n := im.get_width()
	var v := Vector2(float((XaWest.lava_rec["vent"] as Array)[0]), float((XaWest.lava_rec["vent"] as Array)[1])) - off
	position = Vector3(v.x, 0.0, v.y)
	# the lake: level, over the crater's floor as it is drawn
	var lv := float(XaWest.lava_rec["level"])
	stats["level"] = lv
	var kl := PackedByteArray()
	var kf := PackedByteArray()
	kl.resize(n * n)
	kf.resize(n * n)
	for j in range(1, n - 1):
		for i in range(1, n - 1):
			var c := im.get_pixel(i, j)
			if c.r < 0.02:
				continue
			var x := o.x + (float(i) + 0.5) * cell
			var z := o.y + (float(j) + 0.5) * cell
			if Vector2(x, z).distance_to(v) < 420.0 and c.g < COVER_LAKE_COOL:
				kl[j * n + i] = 1
			elif Vector2(x, z).distance_to(v) > CRATER:          # (inside it: the lake's own soft edge, which is no flow)
				kf[j * n + i] = 1
	lake = _pond(kl, n, o - v, cell, lv)
	flow = _sheet(kf, n, o - v, cell, func(i: int, j: int) -> Array:
		var a := im.get_pixel(i - 1, j - 1).lerp(im.get_pixel(i, j - 1), 0.5).lerp(im.get_pixel(i - 1, j).lerp(im.get_pixel(i, j), 0.5), 0.5)
		var x := o.x + float(i) * cell
		var z := o.y + float(j) * cell
		var k := smoothstep(0.2, 1.0, a.r)
		var cool := minf(im.get_pixel(i, j).g, minf(im.get_pixel(i - 1, j).g, minf(im.get_pixel(i, j - 1).g, im.get_pixel(i - 1, j - 1).g)))
		return [float(region.call("height_at", x, z)) + LIFT + THICK * k, Color(1.0 - 0.85 * cool, clampf(a.r * 1.6, 0.0, 1.0), k, 0.35 + 0.65 * k)], 1)
	if lake != null:
		lake.name = "CraterLake"
		lake.material_override = _mat(0)
		stats["lake_cells"] = kl.count(1)
	if flow != null:
		flow.name = "FissureFlow"
		flow.material_override = _mat(2)
		stats["flow_cells"] = kf.count(1)
	return lake != null and flow != null


## the crater's lake as a round pond in its own spatter rampart. The drawn floor is one low node of a coarse ground, so its
## contour is a square on its corner: the shore keeps inside it, drawn in toward a circle, and the rampart stands on the floor
## the lake no longer covers. Rings of RAYS vertices: the middle, the open melt, the shore, the rampart's lip and its foot
const RAYS := 72


func _pond(k: PackedByteArray, n: int, o: Vector2, cell: float, lv: float) -> MeshInstance3D:
	var c := Vector2.ZERO
	var cnt := 0
	for j in n:
		for i in n:
			if k[j * n + i] != 0:
				c += Vector2(float(i) + 0.5, float(j) + 0.5)
				cnt += 1
	if cnt == 0:
		return null
	c = o + c / float(cnt) * cell
	var ext := PackedFloat32Array()          # metres to the shore's contour along each ray
	var r_in := INF
	for a in RAYS:
		var d := Vector2.from_angle(TAU * float(a) / float(RAYS))
		var r := cell
		while r < 400.0:
			var g := (c + d * r - o) / cell
			if k[clampi(int(g.y), 0, n - 1) * n + clampi(int(g.x), 0, n - 1)] == 0:
				break
			r += 2.0
		ext.append(r)
		r_in = minf(r_in, r)
	var shore := PackedFloat32Array()
	for a in RAYS:
		var t := TAU * float(a) / float(RAYS)
		shore.append(minf(ext[a], lerpf(r_in, ext[a], 0.10) * (0.97 + 0.045 * sin(3.0 * t + 0.7) + 0.03 * sin(7.0 * t + 2.1))) - 3.0)
	var V := PackedVector3Array()
	var C := PackedColorArray()
	var UV := PackedVector2Array()
	var I := PackedInt32Array()
	# [share of the shore's radius, metres past it, height over the lake (NAN: on the ground), open melt]
	var rings := [[0.25, 0.0, 0.0, 1.0], [0.5, 0.0, 0.0, 1.0], [0.75, 0.0, 0.0, 1.0], [0.92, 0.0, 0.0, 0.8], [1.0, 0.0, 0.0, 0.0],
		[1.0, 2.5, 1.8, 0.0], [1.0, 6.0, 1.5, 0.0], [1.0, 15.0, NAN, 0.0]]
	V.append(Vector3(c.x, lv, c.y))
	C.append(Color(1.0, 1.0, 0.0, 1.0))
	UV.append(c)
	for rg: Array in rings:
		for a in RAYS:
			var p := c + Vector2.from_angle(TAU * float(a) / float(RAYS)) * (shore[a] * float(rg[0]) + float(rg[1]))
			var y := lv + float(rg[2])
			if is_nan(y):
				y = float(region.call("height_at", p.x + position.x, p.y + position.z)) - 0.6
			elif float(rg[1]) > 0.0:
				y += 0.7 * sin(float(a) * 2.9) * sin(float(a) * 0.61)
			V.append(Vector3(p.x, y, p.y))
			C.append(Color(1.0 if float(rg[1]) == 0.0 else 0.05, float(rg[3]), 0.0, 1.0))
			UV.append(p)
	for a in RAYS:
		var b := (a + 1) % RAYS
		I.append_array([0, 1 + a, 1 + b])
		for q in rings.size() - 1:
			var p0 := 1 + q * RAYS
			var p1 := p0 + RAYS
			I.append_array([p0 + a, p1 + a, p1 + b, p0 + a, p1 + b, p0 + b])
	return _mesh_of(V, C, UV, I)


## the marked cells as one mesh; node(i, j) -> [height, colour] at a cell corner. Its frame is this node's (the vent's)
func _sheet(k: PackedByteArray, n: int, o: Vector2, cell: float, node: Callable, _pad: int) -> MeshInstance3D:
	var at := {}
	var V := PackedVector3Array()
	var C := PackedColorArray()
	var UV := PackedVector2Array()
	var I := PackedInt32Array()
	for j in range(1, n - 1):
		for i in range(1, n - 1):
			if k[j * n + i] == 0:
				continue
			var q := PackedInt32Array()
			for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var key := (j + d.y) * (n + 1) + i + d.x
				if not at.has(key):
					var r: Array = node.call(i + d.x, j + d.y)
					at[key] = V.size()
					V.append(Vector3(o.x + float(i + d.x) * cell, float(r[0]), o.y + float(j + d.y) * cell))
					C.append(r[1])
					UV.append(Vector2(float(i + d.x), float(j + d.y)) * cell)
				q.append(int(at[key]))
			# clockwise from above: Godot's front faces
			I.append_array([q[0], q[1], q[2], q[0], q[2], q[3]])
	return _mesh_of(V, C, UV, I) if not I.is_empty() else null


func _mesh_of(V: PackedVector3Array, C: PackedColorArray, UV: PackedVector2Array, I: PackedInt32Array) -> MeshInstance3D:
	var N := PackedVector3Array()
	N.resize(V.size())
	for t in range(0, I.size(), 3):
		var nr := (V[I[t + 2]] - V[I[t]]).cross(V[I[t + 1]] - V[I[t]])
		for e in 3:
			N[I[t + e]] += nr
	for e2 in N.size():
		N[e2] = N[e2].normalized()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = REACH
	add_child(mi)
	return mi


func _mat(mode: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = LavaShader
	m.set_shader_parameter("mode", mode)
	m.set_shader_parameter("scale_factor", 0.6)
	m.set_shader_parameter("erupt_k", 0.30 if mode == 0 else 0.20)
	m.set_shader_parameter("swell_amp", 0.5 if mode == 0 else 0.0)
	var none: Array[Vector4] = [Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO]
	m.set_shader_parameter("vent_domes", none)
	var L: Array = XaWest.lava_rec.get("line", [])
	if mode == 2 and L.size() > 1:
		var d := Vector2(float(L[-1][0]) - float(L[0][0]), float(L[-1][1]) - float(L[0][1])).normalized()
		m.set_shader_parameter("flow_vel", d * 0.12)
	var lib := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/") + "/core/materials/library/ground.lava.crust/"
	for t: Array in [["albedo.jpg", "albedo", "crust_albedo_tex", "has_crust_albedo"], ["normal.jpg", "normal", "crust_normal_tex", "has_crust_normal"],
			["roughness.png", "data", "crust_rough_tex", "has_crust_rough"]]:
		# (an LFS pointer is not an image: the shader's own basalt stands in)
		if FileAccess.file_exists(lib + str(t[0])) and FileAccess.get_file_as_bytes(lib + str(t[0])).size() > 1024:
			var tx := KratorCook.texture_file(lib + str(t[0]), str(t[1]))
			if tx != null:
				m.set_shader_parameter(str(t[2]), tx)
				m.set_shader_parameter(str(t[3]), true)
	return m
