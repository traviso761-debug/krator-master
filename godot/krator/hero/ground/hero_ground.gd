extends Node3D
# The hero rim: the lip of the Oidong Valley above the Vale of Xanadu, a kilometre of it drawn close (tools/hero_ground
# bakes it from the shipped heights; data/hero/ground holds the result). Local metres, x east, z south, the origin at
# region oidong-highrift ORIGIN.
#
#   const HeroGround := preload("res://krator/hero/ground/hero_ground.gd")
#   var g := HeroGround.new(); add_child(g); g.build()
#   g.height_at(x, z)     # the drawn ground a foot stands on
#   g.path_points()       # the rim path, a point a metre, south to north
#
# build() options: grass (bool, true), rocks (bool, true), plants (bool, true), far (bool, true), wall (bool, true), camera (Camera3D: what the
# grid and the grass follow; the viewport's own by default).

const DIR := "res://data/hero/ground/"
const ORIGIN := Vector3(-609984.0, 1500.0, -53200.0)
const CELLS := 128                       # a ring is this many cells across, its hole half as many
const FINEST := 0.0625
const RINGS := 10
const CRAG := 4.6                        # metres a repeat of the slab picture covers (ground_rim.gdshader)
const SOIL := ["turf", "thatch", "path", "gravel", "moss", "fines"]
const ROCK := ["blocks", "gneiss", "crag"]
const GROUND_SHADER := preload("res://shaders/hero/ground_rim.gdshader")
const WALL_SHADER := preload("res://shaders/hero/rock_wall.gdshader")
const SCAN_SHADER := preload("res://shaders/hero/rock_scan.gdshader")
const GRASS_SHADER := preload("res://shaders/hero/grass_blades.gdshader")
# the grass's levels: tile (m), clumps along a tile's side, blades in a clump, joints up a blade, seed stalks, how far (m)
const GRASS := [[4.0, 34, 14, 4, 1, 11.0], [12.0, 44, 11, 3, 1, 38.0], [32.0, 56, 8, 2, 2, 120.0]]
const SCANS := {"a": 3, "b": 4}         # scan sets (tools/hero_ground/bake_rocks.py SETS) and how many layers each holds
const PLANT_SHADER := preload("res://shaders/hero/grass_plant.gdshader")
const WOOD_SHADER := preload("res://shaders/hero/grass_wood.gdshader")
const PEBBLE_SHADER := preload("res://shaders/hero/rock_pebble.gdshader")
# a tree's levels: share of its tufts, how much larger they are drawn, metres it is seen from and to
const TREE_LODS := [[1.0, 1.0, 0.0, 26.0], [0.42, 1.38, 26.0, 75.0], [0.15, 2.05, 75.0, 1600.0]]
const SMALL_LODS := {"cushion": [0.0, 30.0, 62.0, 150.0], "heath": [0.0, 30.0, 70.0, 220.0], "poppy": [0.0, 26.0, 48.0, 95.0]}
const FAR_SHADER := preload("res://shaders/hero/ground_far.gdshader")

var ground_mat: ShaderMaterial
var wall_mat: ShaderMaterial
var far_mat: ShaderMaterial
var grass_mat: ShaderMaterial
var materials: Array[ShaderMaterial] = []      # every material the light is bound to (hero_light.gd)
var counts := {}
var camera: Camera3D
var built := false

var _core := {}
var _outer := {}
var _soil_relief := []                         # path, gravel and slab relief at 512, for the stones a foot meets
var _path := PackedVector3Array()
var _rock_c: Texture2DArray
var _rock_n: Texture2DArray
var _grass: Array[Dictionary] = []
var _seers: Array[ShaderMaterial] = []         # materials that keep a leaf a pixel wide: they are told where the eye is
var _rings: Array[MeshInstance3D] = []
var _ring_mesh: Array[ArrayMesh] = []


# ---------------------------------------------------------------------------------------------------- the baked files
# A file is "KHG1", the header's length, a JSON header, then deflated arrays (tools/hero_ground/pack.py)
static func blob(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("hero_ground: no %s (tools/hero_ground bakes it)" % path)
		return {}
	if f.get_buffer(4).get_string_from_ascii() != "KHG1":
		push_error("hero_ground: %s is not a baked file (a Git LFS pointer?)" % path)
		return {}
	var n := f.get_32()
	var head: Dictionary = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
	return {"head": head, "bytes": f.get_buffer(f.get_length() - f.get_position())}


static func part(b: Dictionary, name: String) -> PackedByteArray:
	var a: Dictionary = b["head"]["arrays"].get(name, {})
	if a.is_empty() or int(a["raw"]) == 0:
		return PackedByteArray()
	var z: PackedByteArray = (b["bytes"] as PackedByteArray).slice(int(a["at"]), int(a["at"]) + int(a["z"]))
	return z.decompress(int(a["raw"]), FileAccess.COMPRESSION_DEFLATE)


# the surfaces of a baked mesh file as meshes, made on the worker pool
static func meshes(b: Dictionary, prefix := "") -> Array[ArrayMesh]:
	var S: Array = b["head"]["surfaces"]
	var raw := []
	raw.resize(S.size())
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void:
		var s: Dictionary = S[i]
		var bb: Array = s["aabb"]
		raw[i] = {"primitive": Mesh.PRIMITIVE_TRIANGLES, "format": int(s["format"]), "vertex_count": int(s["n"]), "index_count": int(s["i"]),
			"vertex_data": part(b, "%s%dv" % [prefix, i]), "attribute_data": part(b, "%s%da" % [prefix, i]), "index_data": part(b, "%s%di" % [prefix, i]),
			"aabb": AABB(Vector3(bb[0], bb[1], bb[2]), Vector3(bb[3], bb[4], bb[5])), "uv_scale": Vector4()}
		if s.has("lods"):                      # coarser index lists over the same vertices: [error in metres, indices, ...]
			var flat := []
			for j in (s["lods"] as Array).size():
				flat.append(float(s["lods"][j]["edge"]))
				flat.append(part(b, "%s%dl%d" % [prefix, i, j]))
			raw[i]["lods"] = flat, S.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	var out: Array[ArrayMesh] = []
	for d in raw:
		var m := ArrayMesh.new()
		m.set("_surfaces", [d])
		out.append(m)
	return out


static func images(paths: Array, role: String) -> Array[Image]:
	var out: Array[Image] = []
	out.resize(paths.size())
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void: out[i] = KratorCook.image_file(paths[i], role, true), paths.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	return out


static func texture_array(names: Array, kind: String) -> Texture2DArray:
	var p := names.map(func(n: String) -> String: return DIR + "tex/%s_%s.webp" % [n, kind])
	var t := Texture2DArray.new()
	t.create_from_images(images(p, "albedo" if kind == "c" else "data"))
	return t


# ------------------------------------------------------------------------------------------------------------- building
func build(opts := {}) -> void:
	var t0 := Time.get_ticks_msec()
	camera = opts.get("camera", null)
	if is_inside_tree():
		get_viewport().anisotropic_filtering_level = Viewport.ANISOTROPY_16X      # a path seen along its length
	var b := blob(DIR + "maps.bin")
	if b.is_empty():
		return
	ground_mat = _mat(GROUND_SHADER)
	_core = _window(b, "core")
	_outer = _window(b, "outer")
	for p: Array in b["head"]["path"]:
		_path.append(Vector3(p[0], 0.0, p[1]))
	for m in [ground_mat]:
		bind_maps(m)
	var soil_c := texture_array(SOIL, "c")
	var soil_n := texture_array(SOIL, "n")
	ground_mat.set_shader_parameter("soil_c", soil_c)
	ground_mat.set_shader_parameter("soil_n", soil_n)
	_rock_c = texture_array(ROCK, "c")
	_rock_n = texture_array(ROCK, "n")
	ground_mat.set_shader_parameter("rock_c", _rock_c)
	ground_mat.set_shader_parameter("rock_n", _rock_n)
	for q: Array in [[soil_c, 2], [soil_c, 3], [_rock_c, 2]]:
		var im := (q[0] as Texture2DArray).get_layer_data(q[1])
		if im != null:
			if im.is_compressed():
				im.decompress()
			im.clear_mipmaps()
			im.resize(512, 512, Image.INTERPOLATE_BILINEAR)
			_soil_relief.append(im)
	for i in _path.size():
		_path[i].y = height_at(_path[i].x, _path[i].z)
	_make_rings()
	print("hero_ground: maps and ground %d ms" % (Time.get_ticks_msec() - t0))
	if opts.get("wall", true) or opts.get("far", true) or opts.get("rocks", true):
		wall_mat = _mat(WALL_SHADER)
		far_mat = _mat(FAR_SHADER)
		for m: ShaderMaterial in [wall_mat, far_mat]:
			m.set_shader_parameter("rock_c", _rock_c)
			m.set_shader_parameter("rock_n", _rock_n)
			m.set_shader_parameter("soil_c", soil_c)
			m.set_shader_parameter("soil_n", soil_n)
		if opts.get("wall", true):
			_mount("Wall", meshes(blob(DIR + "wall.bin")), wall_mat, true)
		if opts.get("far", true):
			_mount("Far", meshes(blob(DIR + "far.bin")), far_mat, false)
	if opts.get("rocks", true):
		_make_rocks(soil_c, soil_n)
	if opts.get("grass", true):
		_make_grass()
	else:
		ground_mat.set_shader_parameter("blades", 0.0)
	if opts.get("plants", true):
		_make_plants()
	if opts.get("rocks", true):
		_make_pebbles(soil_c, soil_n)
	built = true
	print("hero_ground: built in %d ms" % (Time.get_ticks_msec() - t0))


func _mat(s: Shader) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = s
	materials.append(m)
	return m


func _mount(n: String, ms: Array[ArrayMesh], mat: ShaderMaterial, shadow: bool) -> Node3D:
	var root := Node3D.new()
	root.name = n
	add_child(root)
	var tris := 0
	for m in ms:
		var i := MeshInstance3D.new()
		i.mesh = m
		i.material_override = mat
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		root.add_child(i)
		tris += m.surface_get_array_index_len(0) / 3
	counts[n] = {"chunks": ms.size(), "triangles": tris}
	return root


# the scans, each placed many times: a MultiMesh for every model in every 64 m square
func _make_rocks(soil_c: Texture2DArray, soil_n: Texture2DArray) -> void:
	var b := blob(DIR + "rocks.bin")
	if b.is_empty():
		return
	var ms := meshes(b)
	var mats := {}
	for k: String in SCANS:
		var m := _mat(SCAN_SHADER)
		bind_maps(m)
		var names := range(SCANS[k]).map(func(i: int) -> String: return "scan_%s%d" % [k, i])
		m.set_shader_parameter("scan_c", texture_array(names, "c"))
		m.set_shader_parameter("scan_n", texture_array(names, "n"))
		m.set_shader_parameter("soil_c", soil_c)
		m.set_shader_parameter("soil_n", soil_n)
		m.set_shader_parameter("rock_c", _rock_c)
		m.set_shader_parameter("rock_n", _rock_n)
		mats[k] = m
	var root := Node3D.new()
	root.name = "Rocks"
	add_child(root)
	var at := part(b, "at")
	var n := 0; var tris := 0
	for g: Array in b["head"]["groups"]:
		var s: Dictionary = b["head"]["surfaces"][int(g[0])]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = ms[int(g[0])]
		mm.instance_count = int(g[2])
		mm.buffer = at.slice(int(g[1]) * 64, (int(g[1]) + int(g[2])) * 64).to_float32_array()
		var i := MultiMeshInstance3D.new()
		i.multimesh = mm
		i.material_override = mats[s["set"]]
		i.set_instance_shader_parameter("layer", float(s["layer"]))
		i.position = Vector3(g[3], g[4], g[5])
		i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		root.add_child(i)
		n += int(g[2])
		tris += int(g[2]) * int(s["i"]) / 3
	counts["Rocks"] = {"chunks": root.get_child_count(), "instances": n, "triangles at full detail": tris}


# the pines and shrubs (wood and a list of tufts each), and the small plants in 32 m squares
func _make_plants() -> void:
	var b := blob(DIR + "plants.bin")
	if b.is_empty():
		return
	var ms := meshes(b)
	var by := {}
	for i in ms.size():
		by[b["head"]["surfaces"][i]["name"]] = ms[i]
	var leaf := {}
	for t: int in [0, 1]:
		leaf[t] = _mat(PLANT_SHADER)
		leaf[t].set_shader_parameter("tufts", float(t))
		_seers.append(leaf[t])
	var wood := _mat(WOOD_SHADER)
	wood.set_shader_parameter("wood_c", texture_array(["wood_0", "wood_1", "wood_2"], "c"))
	wood.set_shader_parameter("wood_n", texture_array(["wood_0", "wood_1", "wood_2"], "n"))
	var root := Node3D.new()
	root.name = "Plants"
	add_child(root)
	var tufts := {}
	for k: String in b["head"]["kinds"]:
		var K: Dictionary = b["head"]["kinds"][k]
		var at := part(b, "at_" + k)
		var L := []
		for l in TREE_LODS.size():
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = by["%s.%d" % [K["tuft"], l]]
			mm.instance_count = int(int(K["n"]) * float(TREE_LODS[l][0]))
			mm.buffer = at.slice(0, mm.instance_count * 64).to_float32_array()
			L.append(mm)
		tufts[k] = L
	var tris := 0
	for q: Array in b["head"]["trees"]:
		var n := Node3D.new()
		n.name = "%s_%d" % [q[0], root.get_child_count()]
		root.add_child(n)
		var size := float(q[5])
		n.transform = Transform3D((Basis(Vector3(0, 0, 1), -deg_to_rad(float(q[6]))) * Basis(Vector3.UP, deg_to_rad(float(q[4])))).scaled(Vector3.ONE * size), Vector3(q[1], q[2], q[3]))
		var w := MeshInstance3D.new()
		w.mesh = by[q[0]]
		w.material_override = wood
		w.set_instance_shader_parameter("layer", float(b["head"]["kinds"][q[0]]["layer"]))
		w.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		w.visibility_range_end = 700.0 if str(q[0]).begins_with("pine") else 130.0
		n.add_child(w)
		for l in TREE_LODS.size():
			var i := MultiMeshInstance3D.new()
			i.multimesh = tufts[q[0]][l]
			i.material_override = leaf[1]
			i.set_instance_shader_parameter("swell", float(TREE_LODS[l][1]))
			i.visibility_range_begin = float(TREE_LODS[l][2])
			i.visibility_range_end = float(TREE_LODS[l][3])
			i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			n.add_child(i)
		tris += (tufts[q[0]][0] as MultiMesh).instance_count * int((tufts[q[0]][0].mesh as ArrayMesh).surface_get_array_index_len(0) / 3.0)
	counts["Trees"] = {"count": b["head"]["trees"].size(), "triangles at full detail": tris}
	var at := part(b, "at")
	var many := 0
	for g: Array in b["head"]["groups"]:
		var r: Array = SMALL_LODS[str(g[0]).left(-1)]
		var buf := at.slice(int(g[1]) * 64, (int(g[1]) + int(g[2])) * 64).to_float32_array()
		many += int(g[2])
		for l in 3:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = by["%s.%d" % [g[0], l]]
			mm.instance_count = int(g[2])
			mm.buffer = buf
			var i := MultiMeshInstance3D.new()
			i.multimesh = mm
			i.material_override = leaf[0]
			i.position = Vector3(g[3], g[4], g[5])
			i.visibility_range_begin = float(r[l])
			i.visibility_range_end = float(r[l + 1])
			i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if l == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			root.add_child(i)
	counts["Small plants"] = {"instances": many, "groups": b["head"]["groups"].size()}


# loose pebbles on the path and between the slabs, in squares that move with the camera as the grass's do
func _make_pebbles(soil_c: Texture2DArray, soil_n: Texture2DArray) -> void:
	var m := _mat(PEBBLE_SHADER)
	bind_maps(m)
	m.set_shader_parameter("soil_c", soil_c)
	m.set_shader_parameter("soil_n", soil_n)
	m.set_shader_parameter("rock_c", _rock_c)
	m.set_shader_parameter("rock_n", _rock_n)
	_seers.append(m)
	var root := Node3D.new()
	root.name = "Pebbles"
	add_child(root)
	for v in 2:
		var rng := RandomNumberGenerator.new()
		rng.seed = 7200 + v
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _pebble(rng)
		mm.instance_count = 420
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, rng.randf_range(-0.3, 0.3))), Vector3(rng.randf() * 2.5, 0, rng.randf() * 2.5)))
		_field(root, mm, m, 2.5, 9.0, 0.0, true, "Pebbles%d" % v)


# a stone broken by flat faces: a ball cut by planes
static func _pebble(rng: RandomNumberGenerator) -> ArrayMesh:
	var P: Array[Plane] = []
	for i in 9:
		P.append(Plane(Vector3(rng.randfn(), rng.randfn(), rng.randfn()).normalized(), rng.randf_range(0.56, 0.86)))
	var V := PackedVector3Array(); var I := PackedInt32Array()
	var rows := 6; var cols := 9
	for i in rows + 1:
		for j in cols:
			var th := PI * i / rows; var a := TAU * (j + 0.5 * (i % 2)) / cols
			var d := Vector3(sin(th) * cos(a), cos(th), sin(th) * sin(a))
			var r := 1.0
			for p in P:
				var q := d.dot(p.normal)
				if q > 0.05:
					r = minf(r, p.d / q)
			V.append(d * r)
	for i in rows:
		for j in cols:
			var a := i * cols + j; var c := i * cols + (j + 1) % cols
			I.append_array([a, a + cols, c, c, a + cols, c + cols])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in I.size() / 3:
		var a := V[I[i * 3]]; var b := V[I[i * 3 + 1]]; var c := V[I[i * 3 + 2]]
		if (b - a).cross(c - a).length() < 1e-5:
			continue
		for q in [a, b, c]:
			st.set_smooth_group(0)
			st.add_vertex(q)
	st.index()
	st.generate_normals()
	return st.commit()


# a square of instances repeated round the camera, `far` metres out; the material's vertex stage drops it on the land
func _field(root: Node3D, mm: MultiMesh, mat: ShaderMaterial, size: float, far: float, near: float, shadow: bool, name_: String, set_up := Callable()) -> void:
	var span := int(ceilf(far / size)) * 2 + 1
	var tiles: Array[MultiMeshInstance3D] = []
	for i in span * span:
		var t := MultiMeshInstance3D.new()
		t.multimesh = mm
		t.material_override = mat
		t.custom_aabb = AABB(Vector3(-0.5, -12, -0.5), Vector3(size + 1.0, 26, size + 1.0))
		t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		t.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		if set_up.is_valid():
			set_up.call(t)
		t.visible = false
		root.add_child(t)
		tiles.append(t)
	_grass.append({"size": size, "span": span, "near": near, "far": far, "tiles": tiles, "at": Vector2i(1 << 20, 0)})
	var tris: int = (mm.mesh as ArrayMesh).surface_get_array_index_len(0) / 3 * mm.instance_count
	counts[name_] = {"tiles": tiles.size(), "instances a tile": mm.instance_count, "triangles a tile": tris}


func _window(b: Dictionary, k: String) -> Dictionary:
	var w: Dictionary = b["head"]["windows"][k]
	var img := Image.new()
	img.load_webp_from_buffer(part(b, k + "_h"))
	img.convert(Image.FORMAT_RG8)
	var nx := int(w["nx"]); var nz := int(w["nz"])
	var raw := img.get_data()
	var h := Image.create_from_data(nx, nz, false, Image.FORMAT_R16, raw)
	var names: Array = b["head"]["layers"]
	var L: Array[Image] = []
	L.resize(names.size())
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void:
		var q := Image.new()
		q.load_webp_from_buffer(part(b, "%s_%s" % [k, names[i]]))
		q.convert(Image.FORMAT_R8)
		L[i] = q, names.size())
	WorkerThreadPool.wait_for_group_task_completion(task)
	var cover := Texture2DArray.new()
	cover.create_from_images(L)
	return {"x0": float(w["x0"]), "z0": float(w["z0"]), "step": float(w["step"]), "nx": nx, "nz": nz, "y0": float(w["y0"]), "scale": 1.0 / float(w["per_metre"]),
		"raw": raw, "tex": ImageTexture.create_from_image(h), "cover": cover, "layers": L, "names": names}


# the maps on a material that includes ground_maps.gdshaderinc
func bind_maps(m: ShaderMaterial) -> void:
	for q in [["core", _core], ["outer", _outer]]:
		var w: Dictionary = q[1]
		m.set_shader_parameter("h_" + q[0], w["tex"])
		m.set_shader_parameter("cover_" + q[0], w["cover"])
		m.set_shader_parameter(q[0] + "_win", Vector4(w["x0"], w["z0"], w["nx"] * w["step"], w["nz"] * w["step"]))
		m.set_shader_parameter(q[0] + "_y", Vector4(w["y0"], 65535.0 * w["scale"], w["step"], 0.0))


# ------------------------------------------------------------------------------------------------- the grid that follows
func _make_rings() -> void:
	# one full grid, then rings with their hole at each of the four places the finer grid can snap to
	_ring_mesh = [_grid(-1, -1), _grid(0, 0), _grid(1, 0), _grid(0, 1), _grid(1, 1)]
	var root := Node3D.new()
	root.name = "Ground"
	add_child(root)
	for i in RINGS:
		var c := FINEST * pow(2.0, i)
		var n := MeshInstance3D.new()
		n.name = "Ring%d" % i
		n.mesh = _ring_mesh[0 if i == 0 else 1]
		n.material_override = ground_mat
		n.scale = Vector3(c, 1.0, c)
		n.custom_aabb = AABB(Vector3(-66, -60, -66), Vector3(132, 220, 132))
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.set_instance_shader_parameter("cell", c)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if c <= 4.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(n)
		_rings.append(n)
	counts["Ground"] = {"chunks": RINGS, "triangles": CELLS * CELLS * 2 + (RINGS - 1) * CELLS * CELLS * 3 / 2}
	follow(_path[0] if not _path.is_empty() else Vector3.ZERO)


static func _grid(ox: int, oz: int) -> ArrayMesh:
	var h := CELLS / 2
	var v := PackedVector3Array()
	v.resize((CELLS + 1) * (CELLS + 1))
	for j in CELLS + 1:
		for i in CELLS + 1:
			v[j * (CELLS + 1) + i] = Vector3(i - h, 0, j - h)
	var idx := PackedInt32Array()
	var hole := ox >= 0
	var q := CELLS / 4
	for j in CELLS:
		for i in CELLS:
			var a := i - h; var b := j - h
			if hole and a >= ox - q and a < ox + q and b >= oz - q and b < oz + q:
				continue
			var k := j * (CELLS + 1) + i
			idx.append_array([k, k + 1, k + CELLS + 2, k, k + CELLS + 2, k + CELLS + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# ---------------------------------------------------------------------------------------------------------- the grass
func _make_grass() -> void:
	grass_mat = _mat(GRASS_SHADER)
	bind_maps(grass_mat)
	ground_mat.set_shader_parameter("blade_reach", float(GRASS[2][5]))
	var root := Node3D.new()
	root.name = "Grass"
	add_child(root)
	var from := 0.0
	_seers.append(grass_mat)
	for l in GRASS.size():
		var q: Array = GRASS[l]
		var size: float = q[0]; var n: int = q[1]; var far: float = q[5]
		var rng := RandomNumberGenerator.new()
		rng.seed = 7100 + l
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _clump(l, q[2], q[3], q[4], rng)
		mm.instance_count = n * n
		for i in n * n:
			var x := (i % n + rng.randf()) / n * size
			var z := (i / n + rng.randf()) / n * size
			mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(x, 0, z)))
		var reach := Vector4(from * 0.72, from, far * 0.72, far) if l > 0 else Vector4(-2, -1, far * 0.72, far)
		_field(root, mm, grass_mat, size, far, from * 0.72, l == 0, "Grass%d" % l, func(t: GeometryInstance3D) -> void:
			t.set_instance_shader_parameter("reach", reach)
			t.set_instance_shader_parameter("level", float(l)))
		from = far


# one clump: blades fanned out from a tight foot, some seed stalks standing above them
static func _clump(level: int, blades: int, joints: int, stalks: int, rng: RandomNumberGenerator) -> ArrayMesh:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var R := PackedVector2Array(); var I := PackedInt32Array()
	var wide: float = [1.0, 1.7, 3.2][level]
	var foot: float = [0.085, 0.16, 0.30][level]
	for b in blades + stalks:
		var stalk := b >= blades
		var a := rng.randf() * TAU
		var root := Vector2.from_angle(rng.randf() * TAU) * foot * sqrt(rng.randf())
		var out := (Vector2.from_angle(a) + root / foot * 0.9).normalized()
		var h := (1.18 + 0.32 * rng.randf()) if stalk else (0.38 + 0.62 * pow(rng.randf(), 0.7))
		var bend := (0.05 + 0.10 * rng.randf()) if stalk else (0.04 + 0.16 * rng.randf() * rng.randf() + 0.03) * (1.0 + 0.5 * level)
		var hw := (0.0007 if stalk else 0.0016 + 0.0017 * rng.randf()) * wide
		var side := Vector3(-out.y, 0, out.x).rotated(Vector3.UP, rng.randf_range(-0.9, 0.9))
		var id := rng.randf(); var stiff := rng.randf(); var deep := 1.0 - root.length() / foot
		var k0 := V.size()
		var n := joints + 1
		for j in n:
			var t := float(j) / joints
			var c := Vector3(root.x + out.x * bend * t * t, h * (t - 0.10 * t * t * (0.0 if stalk else 1.0)), root.y + out.y * bend * t * t)
			var w := hw * (1.0 if stalk else (1.0 - pow(t, 2.6)) * (0.62 + 0.75 * t))
			if j == joints and not stalk:
				V.append(c); R.append(root); N.append(side); U.append(Vector2(0, 1)); C.append(Color(id, 0, stiff, deep))
			else:
				for s: float in [-1.0, 1.0]:
					V.append(c); R.append(root); N.append(side); U.append(Vector2(s * maxf(w, 0.0002), t)); C.append(Color(id, 1.0 if stalk else 0.0, stiff, deep))
		for j in joints:
			var q := k0 + j * 2
			if j == joints - 1 and not stalk:
				I.append_array([q, q + 1, q + 2])
			else:
				I.append_array([q, q + 1, q + 3, q, q + 3, q + 2])
		if stalk:
			# the head: a loose spike of short glumes round the last fifth of the stalk
			for g in [9, 4, 2][level]:
				var u: float = (g + 0.5) / [9, 4, 2][level]
				var t2 := lerpf(0.78, 1.04, u)
				var c := Vector3(root.x + out.x * bend * t2 * t2, h * t2, root.y + out.y * bend * t2 * t2)
				var dir := (Vector3(cos(g * 2.4), 1.6, sin(g * 2.4))).normalized() * (0.020 + 0.022 * (1.0 - u)) / 0.42
				var sd := Vector3(-sin(g * 2.4), 0, cos(g * 2.4))
				var k := V.size()
				var gw: float = 0.0023 * wide
				var foot3 := c; var tip := c + Vector3(dir.x * 0.42, dir.y, dir.z * 0.42)
				for s: float in [-1.0, 1.0]:
					V.append(foot3.lerp(tip, 0.45)); R.append(root); N.append(sd); U.append(Vector2(s * gw, 1.0)); C.append(Color(id, 1, stiff, 0))
				V.append(foot3); R.append(root); N.append(sd); U.append(Vector2(0, 1.0)); C.append(Color(id, 1, stiff, 0))
				V.append(tip); R.append(root); N.append(sd); U.append(Vector2(0, 1.0)); C.append(Color(id, 1, stiff, 0))
				I.append_array([k + 2, k, k + 1, k, k + 3, k + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_TEX_UV] = U; arr[Mesh.ARRAY_TEX_UV2] = R; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _follow_fields(eye: Vector3) -> void:
	var c := camera if is_instance_valid(camera) else (get_viewport().get_camera_3d() if is_inside_tree() else null)
	var px := 2.0 * tan(deg_to_rad(c.fov) * 0.5) / maxf(get_viewport().get_visible_rect().size.y, 1.0) if c != null else 0.0013
	for m in _seers:
		m.set_shader_parameter("eye_pos", eye)
		m.set_shader_parameter("px_angle", px)
	for q in _grass:
		var size: float = q["size"]; var span: int = q["span"]
		var o := Vector2i(floori(eye.x / size), floori(eye.z / size))
		if o == q["at"]:
			continue
		q["at"] = o
		var e := Vector2(eye.x, eye.z)
		for i in span * span:
			var t: MultiMeshInstance3D = q["tiles"][i]
			var a := Vector2(o.x + i % span - span / 2, o.y + i / span - span / 2) * size
			var near := e.clamp(a, a + Vector2(size, size)).distance_to(e)
			var far := maxf(maxf(e.distance_to(a), e.distance_to(a + Vector2(size, size))), maxf(e.distance_to(a + Vector2(size, 0)), e.distance_to(a + Vector2(0, size))))
			# a tile may be a tile's width off before the next move
			t.visible = near < float(q["far"]) * 1.1 + size and far > float(q["near"]) - size * 1.5 and _grassy(a, size)
			if t.visible:
				t.position = Vector3(a.x, base_at(a.x + size * 0.5, a.y + size * 0.5), a.y)


# is there any land under a tile (past the lip there is none)
func _grassy(a: Vector2, size: float) -> bool:
	for v: Vector2 in [Vector2(1, 0), Vector2(1, 1), Vector2(1, 0.5)]:
		if cover_at("lip", a.x + size * v.x, a.y + size * v.y) > 0.5:
			return true
	return false


# move the grid under a point (the camera's, every frame)
func follow(eye: Vector3) -> void:
	if ground_mat == null:
		return
	if not _seers.is_empty():
		_follow_fields(eye)
	ground_mat.set_shader_parameter("eye_xz", Vector2(eye.x, eye.z))
	var finer := Vector2.ZERO
	for i in _rings.size():
		var c := FINEST * pow(2.0, i)
		var s := 2.0 * c
		var o := Vector2(floorf(eye.x / s) * s, floorf(eye.z / s) * s)
		if i > 0:
			var k := (finer - o) / c
			_rings[i].mesh = _ring_mesh[1 + int(roundf(k.x)) + 2 * int(roundf(k.y))]
		_rings[i].position = Vector3(o.x, 0.0, o.y)
		finer = o


func _process(_dt: float) -> void:
	if not built:
		return
	var c := camera if is_instance_valid(camera) else get_viewport().get_camera_3d()
	if c != null:
		follow(to_local(c.global_position))


# ------------------------------------------------------------------------------------------------------ the ground, asked
static func _bil(w: Dictionary, x: float, z: float) -> float:
	var u := clampf((x - float(w["x0"])) / float(w["step"]), 0.0, int(w["nx"]) - 1.001)
	var v := clampf((z - float(w["z0"])) / float(w["step"]), 0.0, int(w["nz"]) - 1.001)
	var i := int(u); var j := int(v)
	var fu := u - i; var fv := v - j
	var r: PackedByteArray = w["raw"]
	var n := int(w["nx"])
	var k := (j * n + i) * 2
	var a := lerpf(r.decode_u16(k), r.decode_u16(k + 2), fu)
	var b := lerpf(r.decode_u16(k + n * 2), r.decode_u16(k + n * 2 + 2), fu)
	return float(w["y0"]) + lerpf(a, b, fv) * float(w["scale"])


func _core_weight(x: float, z: float) -> float:
	var a := x - float(_core["x0"]); var b := z - float(_core["z0"])
	var c := int(_core["nx"]) * float(_core["step"]) - a; var d := int(_core["nz"]) * float(_core["step"]) - b
	return smoothstep(2.0, 18.0, minf(minf(a, b), minf(c, d)))


# the turf and earth alone, without the stones the finest rings raise
func base_at(x: float, z: float) -> float:
	if _core.is_empty():
		return 0.0
	var k := _core_weight(x, z)
	if k <= 0.0:
		return _bil(_outer, x, z)
	if k >= 1.0:
		return _bil(_core, x, z)
	return lerpf(_bil(_outer, x, z), _bil(_core, x, z), k)


## the drawn ground a foot stands on, local metres
func height_at(x: float, z: float) -> float:
	return base_at(x, z) + _relief(x, z)


func normal_at(x: float, z: float) -> Vector3:
	var s := 0.2
	return Vector3(base_at(x - s, z) - base_at(x + s, z), 2.0 * s, base_at(x, z - s) - base_at(x, z + s)).normalized()


func path_points() -> PackedVector3Array:
	return _path


# a cover layer (ground_maps.gdshaderinc lists them) at a point, 0..1
func cover_at(layer: String, x: float, z: float) -> float:
	var w := _core if _core_weight(x, z) > 0.5 else _outer
	var L: Image = w["layers"][(w["names"] as Array).find(layer)]
	var u := clampf((x - float(w["x0"])) / float(w["step"]), 0.0, int(w["nx"]) - 1.001)
	var v := clampf((z - float(w["z0"])) / float(w["step"]), 0.0, int(w["nz"]) - 1.001)
	var i := int(u); var j := int(v)
	return lerpf(lerpf(L.get_pixel(i, j).r, L.get_pixel(i + 1, j).r, u - i), lerpf(L.get_pixel(i, j + 1).r, L.get_pixel(i + 1, j + 1).r, u - i), v - j)


# ground_rim.gdshader relief(): stones in the path, crumbs of earth
func _relief(x: float, z: float) -> float:
	if _soil_relief.size() < 3 or _core_weight(x, z) <= 0.0:
		return 0.0
	var path := cover_at("path", x, z); var stone := cover_at("stone", x, z); var bare := cover_at("bare", x, z)
	var a := _wrap_a(_soil_relief[0], x * 0.47, z * 0.47)
	var b := _wrap_a(_soil_relief[1], x * 0.43 + 0.3, z * 0.43 + 0.3)
	var slab := cover_at("slab", x, z)
	var r := _wrap_a(_soil_relief[2], x / CRAG, z / CRAG)
	return ((a - 0.40) * 0.030 * maxf(path, bare * 0.8) + (b - 0.45) * 0.045 * stone * (1.0 - path * 0.6)) * (1.0 - slab) + (r - 0.5) * 0.16 * slab


static func _wrap_a(im: Image, u: float, v: float) -> float:
	var n := im.get_width()
	var x := fposmod(u, 1.0) * n - 0.5; var y := fposmod(v, 1.0) * n - 0.5
	var i := floori(x); var j := floori(y)
	var f := x - i; var g := y - j
	var p := func(a: int, b: int) -> float: return im.get_pixel(posmod(a, n), posmod(b, n)).a
	return lerpf(lerpf(p.call(i, j), p.call(i + 1, j), f), lerpf(p.call(i, j + 1), p.call(i + 1, j + 1), f), g)
