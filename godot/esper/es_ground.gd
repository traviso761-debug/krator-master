extends RefCounted
## Esper's ground (settlements/esper/PLAN.md stage E1): the baked site heights (godot/data/esper/ground.json, near.bin, mid.bin,
## made once by settlements/esper/tools/bake_ground.py and read by core/city in node too), drawn in chunks, three rings:
##   near  4 m cells, +-1,200 m  (the town, the leat's last reach)       collision: HeightMapShape3D
##   mid  32 m cells, +-6,400 m  (the valley, the weir, the tracks out)  collision: HeightMapShape3D
##   far   2 km cells, +-80 km   (the region's own height.png)            no collision
## Each ring skips the cells the finer ring covers and hangs an 8 m skirt round its own edge, so the seams never open.
## The river (the Bruk cedra) and the leat are ribbons on res://shaders/water_flow.gdshader with the current in CUSTOM0.
## The frame: metres east (x) and south (z) of the pin (px 1037,1085), y metres above sea level. Godot's -Z is north.

const DATA := "res://data/esper/"
const REGION := "res://data/catch-bowl/"
const GROUND_SHADER := preload("res://esper/es_ground.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")
const LAYERS := "res://data/ground_layers/catch-bowl/"
const CHUNK := 60                     # cells a chunk side (near and mid)
const FAR_HALF_KM := 80.0

var meta: Dictionary = {}
var near := PackedFloat32Array()
var mid := PackedFloat32Array()
var near_wet := PackedByteArray()
var mid_wet := PackedByteArray()
var n_near := 0
var n_mid := 0
var c_near := 4.0
var c_mid := 32.0
var h_near := 1200.0
var h_mid := 6400.0
var far_img: Image = null
var far_box := [913, 1042]
var far_lo := 0.0
var far_hi := 1.0
var leat: Array = []
var river: Array = []
## the site's data folder (Solta's ground runs on this module: settlements/solta/PLAN.md section 3); Esper's by default
var data_dir := DATA
## the far land's region and the ground's texture set: ground.json may name its own (`region`: a godot/data folder with
## height.png and meta.json; `layers`: {dir, slots: {layer name: shader slot}}), so a site off the catch-bowl's box (the
## eastern highlands' Guari) runs on this module unchanged; Esper, Solta and Mantis name none and keep these
var region_dir := REGION
var layers_dir := LAYERS
var layer_slots := {"reg_gravel": "tex_base", "sand_dune": "tex_sand", "slickrock": "tex_rock", "scree": "tex_scree"}
var site_px := Vector2(1037.0, 1085.0)   # the frame's origin on the scale model, read from ground.json's px
var near_crust := PackedByteArray()      # the salt crust (0..255), when the site has one (Solta's sabkha)
var mid_crust := PackedByteArray()
var mat_ground: ShaderMaterial = null
var skirts := true
var stats := {"ground_chunks": 0, "ground_tris": 0, "water_ribbons": 0}


func load_data() -> bool:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_dir + "ground.json"))
	if not (doc is Dictionary):
		push_error("esper: ground.json will not load")
		return false
	meta = doc as Dictionary
	var nm: Dictionary = meta["near"]
	var mm: Dictionary = meta["mid"]
	n_near = int(nm["n"])
	c_near = float(nm["cell"])
	h_near = float(nm["half"])
	n_mid = int(mm["n"])
	c_mid = float(mm["cell"])
	h_mid = float(mm["half"])
	near = FileAccess.get_file_as_bytes(data_dir + str(nm["file"])).to_float32_array()
	mid = FileAccess.get_file_as_bytes(data_dir + str(mm["file"])).to_float32_array()
	if nm.has("wet"):
		near_wet = FileAccess.get_file_as_bytes(data_dir + str(nm["wet"]))
	if mm.has("wet"):
		mid_wet = FileAccess.get_file_as_bytes(data_dir + str(mm["wet"]))
	if nm.has("crust"):
		near_crust = FileAccess.get_file_as_bytes(data_dir + str(nm["crust"]))
	if mm.has("crust"):
		mid_crust = FileAccess.get_file_as_bytes(data_dir + str(mm["crust"]))
	if meta.get("px") is Array:
		site_px = Vector2(float((meta["px"] as Array)[0]), float((meta["px"] as Array)[1]))
	leat = (meta["leat"] as Dictionary)["pts"] as Array if meta.has("leat") else []
	river = (meta["river"] as Dictionary)["pts"] as Array if meta.has("river") else []
	if meta.get("region") is String:
		region_dir = str(meta["region"])
	if meta.get("layers") is Dictionary:
		var ly: Dictionary = meta["layers"]
		layers_dir = str(ly.get("dir", LAYERS))
		if ly.get("slots") is Dictionary:
			layer_slots = (ly["slots"] as Dictionary).duplicate()
	var rmeta: Variant = JSON.parse_string(FileAccess.get_file_as_string(region_dir + "meta.json"))
	if rmeta is Dictionary:
		var bp: Array = (rmeta as Dictionary)["box_px"]
		far_box = [int(bp[0]), int(bp[1])]
		far_lo = float(((rmeta as Dictionary)["height"] as Dictionary)["lo"])
		far_hi = float(((rmeta as Dictionary)["height"] as Dictionary)["hi"])
		far_img = Image.new()
		if far_img.load(region_dir + "height.png") != OK:
			far_img = null
	return near.size() == n_near * n_near and mid.size() == n_mid * n_mid


func _grid(a: PackedFloat32Array, n: int, cell: float, half: float, x: float, z: float) -> float:
	var fx: float = (x + half) / cell
	var fz: float = (z + half) / cell
	var i: int = clampi(int(floor(fx)), 0, n - 2)
	var j: int = clampi(int(floor(fz)), 0, n - 2)
	var tx: float = clampf(fx - i, 0.0, 1.0)
	var tz: float = clampf(fz - j, 0.0, 1.0)
	var a0: float = a[j * n + i]
	var b0: float = a[j * n + i + 1]
	var c0: float = a[(j + 1) * n + i]
	var d0: float = a[(j + 1) * n + i + 1]
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


func far_at(x: float, z: float) -> float:
	if far_img == null:
		return float(meta.get("datum_m", 763.0))
	var px: float = site_px.x + x / 2000.0 - float(far_box[0])
	var py: float = site_px.y + z / 2000.0 - float(far_box[1])
	var w: int = far_img.get_width()
	var hh: int = far_img.get_height()
	var i: int = clampi(int(floor(px)), 0, w - 2)
	var j: int = clampi(int(floor(py)), 0, hh - 2)
	var tx: float = clampf(px - i, 0.0, 1.0)
	var tz: float = clampf(py - j, 0.0, 1.0)
	var f := func(ii: int, jj: int) -> float: return far_lo + far_img.get_pixel(ii, jj).r * (far_hi - far_lo)
	var a0: float = f.call(i, j)
	var b0: float = f.call(i + 1, j)
	var c0: float = f.call(i, j + 1)
	var d0: float = f.call(i + 1, j + 1)
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


## how wet the ground is (0..1), from the bake's grids (within 70 m of the river or 9 m of the leat), nearest cell
func wet_at(x: float, z: float) -> float:
	if not near_wet.is_empty() and absf(x) < h_near and absf(z) < h_near:
		return near_wet[clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)] / 255.0
	if not mid_wet.is_empty() and absf(x) < h_mid and absf(z) < h_mid:
		return mid_wet[clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)] / 255.0
	return 0.0


## the salt crust (0..1) from the bake's grids, nearest cell; 0 where the site has none (Esper)
func crust_at(x: float, z: float) -> float:
	if not near_crust.is_empty() and absf(x) < h_near and absf(z) < h_near:
		return near_crust[clampi(int(round((z + h_near) / c_near)), 0, n_near - 1) * n_near + clampi(int(round((x + h_near) / c_near)), 0, n_near - 1)] / 255.0
	if not mid_crust.is_empty() and absf(x) < h_mid and absf(z) < h_mid:
		return mid_crust[clampi(int(round((z + h_mid) / c_mid)), 0, n_mid - 1) * n_mid + clampi(int(round((x + h_mid) / c_mid)), 0, n_mid - 1)] / 255.0
	return 0.0


## the ground's height anywhere: near, then mid, then the region's far land
func height_at(x: float, z: float) -> float:
	if absf(x) < h_near - c_near and absf(z) < h_near - c_near:
		return _grid(near, n_near, c_near, h_near, x, z)
	if absf(x) < h_mid - c_mid and absf(z) < h_mid - c_mid:
		return _grid(mid, n_mid, c_mid, h_mid, x, z)
	return far_at(x, z)


func _nearest_on(line: Array, x: float, z: float) -> Vector2:
	## (distance, value) of the nearest point on a polyline of [x, z, v]
	var best := 1e18
	var val := 0.0
	for i in range(line.size() - 1):
		var a: Array = line[i]
		var b: Array = line[i + 1]
		var dx: float = float(b[0]) - float(a[0])
		var dz: float = float(b[1]) - float(a[1])
		var l2: float = maxf(dx * dx + dz * dz, 1e-9)
		var t: float = clampf(((x - float(a[0])) * dx + (z - float(a[1])) * dz) / l2, 0.0, 1.0)
		var d: float = Vector2(x - float(a[0]) - t * dx, z - float(a[1]) - t * dz).length()
		if d < best:
			best = d
			val = float(a[2]) + (float(b[2]) - float(a[2])) * t
	return Vector2(best, val)


func _layers_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = GROUND_SHADER
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(layers_dir + "layers.json"))
	var want := layer_slots.duplicate()
	if not near_crust.is_empty():
		want["salt_crust"] = "tex_salt"   # only a site with a crust loads it (Esper's material is unchanged)
	if doc is Dictionary:
		for L_v: Variant in ((doc as Dictionary)["layers"] as Array):
			var L: Dictionary = L_v
			var slot: String = str(want.get(str(L["name"]), ""))
			if slot == "":
				continue
			var alb := _webp(layers_dir + str(L["albedo"]))
			var nr := _webp(layers_dir + str(L["normal_rough"]))
			if alb != null:
				m.set_shader_parameter(slot + "_albedo", alb)
			if nr != null:
				m.set_shader_parameter(slot + "_nr", nr)
			m.set_shader_parameter(slot + "_tile", float(L["tile_m"]))
	return m


func _webp(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	if KratorCook.enabled():
		var ct: Texture2D = KratorCook.texture_file(ProjectSettings.globalize_path(path), "data" if path.contains(".nr.") else "albedo")
		if ct != null:
			return ct
	var img := Image.new()
	if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## one ring's chunks: cells of size `cell` over +-half, skipping the cells wholly inside `hole` (the finer ring), each chunk
## with a skirt where it meets the hole or its own outer edge. COLOR: r = wet (near the river or the leat), g = sand (gentle
## dry ground), b = the ring (0 near, .5 mid, 1 far: the shader fades detail with it)
func _build_ring(parent: Node3D, name: String, sampler: Callable, cell: float, half: float, hole: float, ring_k: float) -> void:
	var cells: int = int(round(2.0 * half / cell))
	var nch: int = int(ceil(float(cells) / CHUNK))
	for cj in range(nch):
		for ci in range(nch):
			var i0: int = ci * CHUNK
			var j0: int = cj * CHUNK
			var i1: int = mini(i0 + CHUNK, cells)
			var j1: int = mini(j0 + CHUNK, cells)
			var x0: float = -half + i0 * cell
			var z0: float = -half + j0 * cell
			var x1: float = -half + i1 * cell
			var z1: float = -half + j1 * cell
			if hole > 0.0 and x0 >= -hole and x1 <= hole and z0 >= -hole and z1 <= hole:
				continue
			var mesh := _chunk_mesh(sampler, i0, j0, i1, j1, cell, half, hole, ring_k)
			if mesh == null:
				continue
			var mi := MeshInstance3D.new()
			mi.name = "%s_%d_%d" % [name, ci, cj]
			mi.mesh = mesh
			mi.material_override = mat_ground
			# a coarser ring sits a little under a finer one where their edges overlap, so the finer is the one seen
			mi.position.y = 0.0 if ring_k < 0.25 else (-0.3 if ring_k < 0.75 else -6.0)
			# only the near ring's chunks within 300 m of the town cast (the river banks and the valley walls by it): the sun's
			# cascades reach 220 m (esper.gd), and a far chunk in them costs a draw for a shadow nobody sees (perf gate, E5)
			var cc := Vector2((i0 + i1) * 0.5 * cell - half, (j0 + j1) * 0.5 * cell - half)
			var casts: bool = ring_k < 0.25 and cc.length() < 300.0
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if casts else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			parent.add_child(mi)
			stats["ground_chunks"] += 1


func _chunk_mesh(sampler: Callable, i0: int, j0: int, i1: int, j1: int, cell: float, half: float, hole: float, ring_k: float) -> ArrayMesh:
	var nx: int = i1 - i0 + 1
	var nz: int = j1 - j0 + 1
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	V.resize(nx * nz)
	N.resize(nx * nz)
	C.resize(nx * nz)
	var H := PackedFloat32Array()
	H.resize((nx + 2) * (nz + 2))
	for jj in range(-1, nz + 1):
		for ii in range(-1, nx + 1):
			var x: float = -half + (i0 + ii) * cell
			var z: float = -half + (j0 + jj) * cell
			H[(jj + 1) * (nx + 2) + ii + 1] = sampler.call(x, z)
	for jj in range(nz):
		for ii in range(nx):
			var x: float = -half + (i0 + ii) * cell
			var z: float = -half + (j0 + jj) * cell
			var h: float = H[(jj + 1) * (nx + 2) + ii + 1]
			var hl: float = H[(jj + 1) * (nx + 2) + ii]
			var hr: float = H[(jj + 1) * (nx + 2) + ii + 2]
			var hu: float = H[jj * (nx + 2) + ii + 1]
			var hd: float = H[(jj + 2) * (nx + 2) + ii + 1]
			var nrm := Vector3(hl - hr, 2.0 * cell, hu - hd).normalized()
			var k: int = jj * nx + ii
			V[k] = Vector3(x, h, z)
			N[k] = nrm
			var wet: float = wet_at(x, z) if ring_k < 0.9 else 0.0
			var sand: float = clampf((nrm.y - 0.95) / 0.045, 0.0, 1.0)
			# alpha: 1 - the salt crust (Esper's 1.0, so its ground is unchanged)
			C[k] = Color(wet, sand, ring_k, 1.0 - (crust_at(x, z) if ring_k < 0.9 else 0.0))
	for jj in range(nz - 1):
		for ii in range(nx - 1):
			var xa: float = -half + (i0 + ii) * cell
			var za: float = -half + (j0 + jj) * cell
			if hole > 0.0 and xa >= -hole and xa + cell <= hole and za >= -hole and za + cell <= hole:
				continue
			var a: int = jj * nx + ii
			var b: int = a + 1
			var c: int = a + nx
			var d: int = c + 1
			I.append_array([a, b, c, b, d, c])
	if I.is_empty():
		return null
	# the skirt: every edge vertex of the chunk duplicated 8 m down (closes the seam with a coarser or finer ring)
	if not skirts:
		var arr0 := []
		arr0.resize(Mesh.ARRAY_MAX)
		arr0[Mesh.ARRAY_VERTEX] = V
		arr0[Mesh.ARRAY_NORMAL] = N
		arr0[Mesh.ARRAY_COLOR] = C
		arr0[Mesh.ARRAY_INDEX] = I
		var m0 := ArrayMesh.new()
		m0.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr0)
		stats["ground_tris"] += I.size() / 3
		return m0
	var base: int = V.size()
	var edge := PackedInt32Array()
	for ii in range(nx):
		edge.append(ii)
	for jj in range(1, nz):
		edge.append(jj * nx + nx - 1)
	for ii in range(nx - 2, -1, -1):
		edge.append((nz - 1) * nx + ii)
	for jj in range(nz - 2, 0, -1):
		edge.append(jj * nx)
	for e in edge:
		V.append(V[e] - Vector3(0, 8.0, 0))
		N.append(N[e])
		C.append(C[e])
	for k in range(edge.size()):
		var t0: int = edge[k]
		var t1: int = edge[(k + 1) % edge.size()]
		var s0: int = base + k
		var s1: int = base + (k + 1) % edge.size()
		I.append_array([t0, s0, t1, t1, s0, s1, t0, t1, s0, t1, s1, s0])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	stats["ground_tris"] += I.size() / 3
	return m


func _heightmap_body(parent: Node3D, name: String, a: PackedFloat32Array, n: int, cell: float) -> void:
	var body := StaticBody3D.new()
	body.name = name
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = n
	hm.map_depth = n
	# a heightmap's samples are 1 unit apart, so it must be scaled to the cell; physics takes only a UNIFORM scale on a shape
	# (a (cell, 1, cell) scale snags a walker on the triangle edges), so the heights go in divided by the cell and scale back up
	var scaled := PackedFloat32Array()
	scaled.resize(a.size())
	for i in range(a.size()):
		scaled[i] = a[i] / cell
	hm.map_data = scaled
	cs.shape = hm
	cs.scale = Vector3(cell, cell, cell)
	body.add_child(cs)
	parent.add_child(body)


## a flowing ribbon along a polyline of [x, z, level]: `width` across, its surface `lift` over the line's level, CUSTOM0 the
## current (vx, vz, slope, bank) water_flow.gdshader reads
func _ribbon(parent: Node3D, name: String, line: Array, width: float, lift: float, shallow: Color, deep: Color) -> void:
	if line.size() < 2:
		return
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var CU := PackedFloat32Array()
	var I := PackedInt32Array()
	var speed: float = 1.2
	for i in range(line.size()):
		var p: Array = line[i]
		var q: Array = line[mini(i + 1, line.size() - 1)]
		var o: Array = line[maxi(i - 1, 0)]
		var dir := Vector2(float(q[0]) - float(o[0]), float(q[1]) - float(o[1]))
		if dir.length() < 1e-6:
			dir = Vector2(1, 0)
		dir = dir.normalized()
		var nrm := Vector2(-dir.y, dir.x)
		var y: float = float(p[2]) + lift
		var run: float = maxf(Vector2(float(q[0]) - float(o[0]), float(q[1]) - float(o[1])).length(), 1.0)
		var slope: float = clampf((float(o[2]) - float(q[2])) / run, 0.0, 0.2)
		for s in [-1.0, 1.0]:
			V.append(Vector3(float(p[0]) + nrm.x * width * 0.5 * s, y, float(p[1]) + nrm.y * width * 0.5 * s))
			N.append(Vector3.UP)
			CU.append_array([dir.x * speed, dir.y * speed, slope, 1.0 if absf(s) > 0.5 else 0.0])
	for i in range(line.size() - 1):
		var a: int = i * 2
		I.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_CUSTOM0] = CU
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var mat := ShaderMaterial.new()
	mat.shader = FLOW_SHADER
	mat.set_shader_parameter("shallow", Vector3(shallow.r, shallow.g, shallow.b))
	mat.set_shader_parameter("deep", Vector3(deep.r, deep.g, deep.b))
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	stats["water_ribbons"] += 1


func build(terrain_root: Node3D, water_root: Node3D) -> void:
	mat_ground = _layers_material()
	_build_ring(terrain_root, "Near", Callable(self, "_near_at"), c_near, h_near, 0.0, 0.0)
	_build_ring(terrain_root, "Mid", Callable(self, "_mid_at"), c_mid, h_mid, h_near - c_mid, 0.5)
	_build_ring(terrain_root, "Far", Callable(self, "far_at"), 2000.0, FAR_HALF_KM * 1000.0, h_mid - 2000.0, 1.0)
	# collision: the near and the mid rings (the far land is out of reach)
	var near_body := Node3D.new()
	near_body.name = "GroundCollision"
	terrain_root.add_child(near_body)
	_heightmap_body(near_body, "NearHeightMap", near, n_near, c_near)
	_heightmap_body(near_body, "MidHeightMap", mid, n_mid, c_mid)
	# the mid map sits under the near one where both cover: lower it a hand so the near map is the one walked on
	(near_body.get_node("MidHeightMap") as Node3D).position.y = -0.35
	# the water: the Bruk cedra (its bed + 1.9 m, 16 m across) and the leat (its level, 2.6 m across), where the site has them
	if not river.is_empty():
		var riv_line: Array = []
		for p_v: Variant in river:
			var p: Array = p_v
			riv_line.append([float(p[0]), float(p[1]), float(p[2]) + 1.9])
		_ribbon(water_root, "BrukCedra", riv_line, 16.0, 0.0, Color(0.13, 0.27, 0.22), Color(0.012, 0.05, 0.052))
	if not leat.is_empty():
		_ribbon(water_root, "Leat", leat, 2.6, -0.12, Color(0.16, 0.30, 0.26), Color(0.03, 0.08, 0.07))


func _near_at(x: float, z: float) -> float:
	return _grid(near, n_near, c_near, h_near, x, z)


func _mid_at(x: float, z: float) -> float:
	if absf(x) <= h_mid and absf(z) <= h_mid:
		return _grid(mid, n_mid, c_mid, h_mid, x, z)
	return far_at(x, z)
