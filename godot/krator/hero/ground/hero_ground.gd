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
const CELLS := 192                       # a ring is this many cells across, its hole half as many
const FINEST := 0.03125
const RINGS := 10
const SHADE_CELLS := 96                  # the coarser grid that throws the land's shadows in its place, its finest cell, its rings
const SHADE_FINEST := 0.25
const SHADE_RINGS := 6
const SHADOWS_ONLY := GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
const CRAG := 4.6                        # metres a repeat of the slab picture covers (ground_rim.gdshader)
const RELIEF_PX := 96                    # what the finest ring's posts see of a picture
const SOIL := ["turf", "thatch", "path", "gravel", "moss", "fines"]
const ROCK := ["blocks", "gneiss", "crag"]
const GROUND_SHADER := preload("res://shaders/hero/ground_rim.gdshader")
const WALL_SHADER := preload("res://shaders/hero/rock_wall.gdshader")
const SCAN_SHADER := preload("res://shaders/hero/rock_scan.gdshader")
const DARK_SHADER := preload("res://shaders/hero/rock_shade.gdshader")
const GRASS_SHADER := preload("res://shaders/hero/grass_blades.gdshader")
const GRASS_CELL := 0.36                 # metres a tussock has to itself, and a square of the short growth between
const FILL_CELL := 0.28                  # (GR_CELL and GR_FILL in ground_scatter.gdshaderinc)
# the tussocks' levels: cells along a tile's side, blades in one, joints up a blade, seed stalks, how far (m), shapes, how much
# wider its blades are. Each level has about two in five of the blades of the one before it (grass_blades.gdshader `many`)
const GRASS := [[6, 96, 4, 3, 4.6, 2, 1.0], [9, 44, 2, 2, 10.5, 2, 1.5], [15, 17, 2, 1, 22.0, 1, 2.2], [26, 8, 1, 0, 44.0, 1, 4.0], [48, 4, 1, 0, 74.0, 1, 6.5]]
# the short growth's: squares along a tile's side, blades in one, joints, how far, how much wider
const FILL := [[7, 58, 3, 4.6, 1.0], [12, 24, 2, 10.5, 1.6], [21, 13, 1, 24.0, 2.6], [40, 4, 1, 52.0, 5.0]]
const GRASS_SHADE := [6, 26, 2, 1, 6.0, 1, 2.2]     # the tussocks that throw the shadows: fewer blades, broader ones
# the loose stones: which of the three sizes, cells along a tile's side, level of the scan, from and to how far (m), shapes of
# the five; the ground draws their shade
const PEBBLE_CELL := [0.30, 0.125, 0.055]    # metres of a cell for each size (PB_CELL there)
const PEBBLES := [[0, 5, 0, -1.0, 2.4, 3], [0, 10, 1, 2.4, 6.0, 3], [0, 14, 2, 6.0, 14.0, 3], [1, 12, 1, -1.0, 1.7, 3], [1, 18, 2, 1.7, 6.0, 3], [2, 26, 3, -1.0, 3.0, 3]]
const SCANS := {"a": 3, "b": 4}         # scan sets (tools/hero_ground/bake_rocks.py SETS) and how many layers each holds
const ROCK_FAR := Vector2(2.5, 420.0)      # a rock narrower than this (m) is drawn to so many times its width
const PLANT_SHADER := preload("res://shaders/hero/grass_plant.gdshader")
const WOOD_SHADER := preload("res://shaders/hero/grass_wood.gdshader")
const PEBBLE_SHADER := preload("res://shaders/hero/rock_pebble.gdshader")
# a tree's levels: share of its tufts, how much larger they are drawn, metres it is seen from and to
const TREE_LODS := [[1.0, 1.0, 0.0, 18.0], [0.42, 1.38, 18.0, 45.0], [0.15, 2.05, 45.0, 150.0], [0.045, 3.5, 150.0, 2600.0]]
const TREE_SHADE := 2                    # the level that throws a tree's shadow from near
# metres each level of a small plant is seen from and to; scrub stands past the path's own plants, clusters of leaves only: what
# stands within 150 m of the path is a "bush", a node each, that takes its own level by its size and distance
const SMALL_LODS := {"cushion": [0.0, 8.0, 24.0, 90.0], "heath": [0.0, 10.0, 32.0, 160.0], "poppy": [0.0, 9.0, 24.0, 70.0], "scrub": [0.0, 230.0, 1500.0]}
const SMALL_SHADE := ["cushion", "heath"]    # those whose second level throws the shadow of the first
const FAR_SHADER := preload("res://shaders/hero/ground_far.gdshader")
# how eagerly these take their coarser levels (GeometryInstance3D.lod_bias); a rock's shadow is thrown by a coarser one still
const COARSE := {"Wall": 0.40, "Far": 0.4, "Rocks": 0.42, "Rock shade": 0.14}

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
var _soil_relief: Array[Image] = []            # path, gravel and slab relief, for the stones a foot meets
var _path := PackedVector3Array()
var _rock_c: Texture2DArray
var _rock_n: Texture2DArray
var _scans := {}                               # scan set -> [colour, normal]
var _grass: Array[Dictionary] = []
var _seers: Array[ShaderMaterial] = []         # materials that keep a leaf a pixel wide: they are told where the eye is
var _rings: Array[Dictionary] = []             # a clipmap each: {rings, meshes, finest}
var _stones := {}                              # tiles of loose stones that hold any
var _spans := {}                               # tiles: their lowest and highest ground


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


# the surfaces of a baked mesh file as meshes, made on the worker pool; `skip` leaves out that many of the finest levels
static func meshes(b: Dictionary, prefix := "", skip := 0) -> Array[ArrayMesh]:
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
			var L: Array = s["lods"]
			var from := mini(skip, L.size())
			if from > 0:
				raw[i]["index_count"] = int(L[from - 1]["n"])
				raw[i]["index_data"] = part(b, "%s%dl%d" % [prefix, i, from - 1])
			for j in range(from, L.size()):
				flat.append(float(L[j]["edge"]))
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


static func pictures(names: Array, kind: String) -> Array[Image]:
	return images(names.map(func(n: String) -> String: return DIR + "tex/%s_%s.webp" % [n, kind]), "albedo" if kind == "c" else "data")


static func texture_array(names: Array, kind: String) -> Texture2DArray:
	return _array(pictures(names, kind))


static func _array(im: Array[Image]) -> Texture2DArray:
	var t := Texture2DArray.new()
	t.create_from_images(im)
	return t


# a picture's relief as small as the finest ring reads it (ground_rim.gdshader relief: a post every 3 cm)
static func _small(im: Image) -> Image:
	var q: Image = im.duplicate()
	if q.is_compressed():
		q.decompress()
	q.resize(RELIEF_PX, RELIEF_PX, Image.INTERPOLATE_TRILINEAR)
	q.clear_mipmaps()
	return q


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
	var soil := pictures(SOIL, "c")
	var rock := pictures(ROCK, "c")
	_soil_relief = [_small(soil[2]), _small(soil[3]), _small(rock[2])]
	var soil_c := _array(soil)
	var soil_n := texture_array(SOIL, "n")
	ground_mat.set_shader_parameter("soil_c", soil_c)
	ground_mat.set_shader_parameter("soil_n", soil_n)
	_rock_c = _array(rock)
	_rock_n = texture_array(ROCK, "n")
	ground_mat.set_shader_parameter("rock_c", _rock_c)
	ground_mat.set_shader_parameter("rock_n", _rock_n)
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
			var b2 := blob(DIR + "far.bin")
			_mount("Far", meshes(b2), far_mat, false)
			var rift := images(["n", "h", "w"].map(func(k: String) -> String: return DIR + "tex/rift_%s.webp" % k), "data")
			for i in 3:
				far_mat.set_shader_parameter("rf_" + str(["n", "h", "w"][i]), ImageTexture.create_from_image(rift[i]))
			var w: Array = b2["head"]["rift"]
			far_mat.set_shader_parameter("rf_win", Vector4(w[0], w[1], w[2], w[3]))
	if opts.get("rocks", true):
		_make_rocks(soil_c, soil_n)
	else:
		ground_mat.set_shader_parameter("stones", 0.0)
	if opts.get("grass", true):
		_make_grass()
	else:
		ground_mat.set_shader_parameter("blades", 0.0)
	if opts.get("plants", true):
		_make_plants()
	built = true
	print("hero_ground: built in %d ms" % (Time.get_ticks_msec() - t0))


## show or hide a kind of thing, to compare: grass, rocks (loose stones too), plants, wall, far. The ground stops drawing its
## shade with it
func show_part(kind: String, on: bool) -> void:
	for n: String in {"grass": ["Grass"], "rocks": ["Rocks", "Rock shade", "Pebbles"], "plants": ["Plants"], "wall": ["Wall"], "far": ["Far"]}.get(kind, []):
		var r := get_node_or_null(n) as Node3D
		if r != null:
			r.visible = on
	if kind == "grass" or kind == "rocks":
		ground_mat.set_shader_parameter("blades" if kind == "grass" else "stones", 1.0 if on else 0.0)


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
		i.lod_bias = COARSE.get(n, 1.0)
		root.add_child(i)
		tris += m.surface_get_array_index_len(0) / 3
	counts[n] = {"chunks": ms.size(), "triangles": tris}
	return root


# the scans, each placed many times, and every one a node of its own: it takes the level that its own size and distance ask for,
# and the engine draws those alike together (in a MultiMesh the whole square would take the nearest one's level)
func _make_rocks(soil_c: Texture2DArray, soil_n: Texture2DArray) -> void:
	var b := blob(DIR + "rocks.bin")
	if b.is_empty():
		return
	var ms := meshes(b)
	var dark := meshes(b, "", 1)
	for k: String in SCANS:
		var names := range(SCANS[k]).map(func(i: int) -> String: return "scan_%s%d" % [k, i])
		_scans[k] = [texture_array(names, "c"), texture_array(names, "n")]
	_make_pebbles(soil_c, soil_n, ms, b["head"]["surfaces"])
	var root := Node3D.new()
	root.name = "Rocks"
	add_child(root)
	var shades := Node3D.new()
	shades.name = "Rock shade"
	add_child(shades)
	var at := part(b, "at").to_float32_array()
	var mats := {}
	var darks := {}
	var near := {}                                        # squares a small stone's shadow is seen in from the path
	for p in _path:
		for a in 9:
			near[Vector2i(floori(p.x / 6.0) + a % 3 - 1, floori(p.z / 6.0) + a / 3 - 1)] = true
	var tris := 0
	for g: Array in b["head"]["groups"]:
		var q := int(g[0])
		var s: Dictionary = b["head"]["surfaces"][q]
		var box: Array = s["aabb"]
		var wide := maxf(maxf(box[3], box[4]), box[5])
		if not mats.has(q):
			var m := _mat(SCAN_SHADER)
			bind_maps(m)
			for t: Array in [["scan_c", _scans[s["set"]][0]], ["scan_n", _scans[s["set"]][1]], ["soil_c", soil_c], ["soil_n", soil_n], ["rock_c", _rock_c], ["rock_n", _rock_n],
					["layer", float(s["layer"])], ["extent", Vector3(box[3], box[4], box[5])]]:
				m.set_shader_parameter(t[0], t[1])
			mats[q] = m
			if int(s["i"]) > 6000:                       # the small stones are cheap enough to throw their own
				darks[q] = ShaderMaterial.new()
				darks[q].shader = DARK_SHADER
				darks[q].set_shader_parameter("coarse", COARSE["Rock shade"])
				darks[q].set_shader_parameter("most", 0.035 * wide)
				_seers.append(darks[q])
		for i in range(int(g[1]) * 16, (int(g[1]) + int(g[2])) * 16, 16):
			var n := _one(ms[q], mats[q], at, i, Vector3(g[3], g[4], g[5]))
			var size := wide * n.transform.basis.x.length()
			if size < ROCK_FAR.x:
				n.visibility_range_end = maxf(size * ROCK_FAR.y, 60.0)
			var small: bool = size < 0.35 and not near.has(Vector2i(floori(n.position.x / 6.0), floori(n.position.z / 6.0)))
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if small else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			n.lod_bias = COARSE["Rocks"]
			root.add_child(n)
			if darks.has(q) and not small:
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var d := _one(dark[q], darks[q], at, i, Vector3(g[3], g[4], g[5]))
				d.cast_shadow = SHADOWS_ONLY
				d.lod_bias = COARSE["Rock shade"]
				d.visibility_range_end = n.visibility_range_end
				shades.add_child(d)
		tris += int(g[2]) * int(s["i"]) / 3
	counts["Rocks"] = {"pieces": root.get_child_count(), "shadows of their own": shades.get_child_count(), "models": mats.size(), "triangles at full detail": tris}


# one thing as a node of its own, placed by a row of a baked list (three rows of a transform, from the group's middle)
func _one(mesh: Mesh, mat: Material, at: PackedFloat32Array, i: int, middle: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.transform = Transform3D(Vector3(at[i], at[i + 4], at[i + 8]), Vector3(at[i + 1], at[i + 5], at[i + 9]), Vector3(at[i + 2], at[i + 6], at[i + 10]),
		middle + Vector3(at[i + 3], at[i + 7], at[i + 11]))
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	return n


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
			mm.mesh = by["%s.%d" % [K["tuft"], mini(l, 2)]]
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
			i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if l < TREE_SHADE else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			n.add_child(i)
		var sh: MultiMeshInstance3D = n.get_child(1 + TREE_SHADE).duplicate()
		sh.visibility_range_begin = 0.0
		sh.visibility_range_end = float(TREE_LODS[TREE_SHADE][2])
		sh.cast_shadow = SHADOWS_ONLY
		n.add_child(sh)
		tris += (tufts[q[0]][0] as MultiMesh).instance_count * int((tufts[q[0]][0].mesh as ArrayMesh).surface_get_array_index_len(0) / 3.0)
	counts["Trees"] = {"count": b["head"]["trees"].size(), "triangles at full detail": tris}
	var at := part(b, "at")
	var many := 0
	var lone := _mat(PLANT_SHADER)
	lone.set_shader_parameter("lone", 1.0)
	_seers.append(lone)
	for g: Array in b["head"]["groups"]:
		var buf := at.slice(int(g[1]) * 64, (int(g[1]) + int(g[2])) * 64).to_float32_array()
		many += int(g[2])
		var kind := str(g[0]).left(-1)
		if kind == "bush":
			for j in range(0, buf.size(), 16):
				var n := _one(by[g[0]], lone, buf, j, Vector3(g[3], g[4], g[5]))
				n.name = "Bush%d" % root.get_child_count()
				root.add_child(n)
			continue
		var r: Array = SMALL_LODS[kind]
		for l in r.size() - 1:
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
			i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if kind == "scrub" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			i.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			root.add_child(i)
			if l == 1 and SMALL_SHADE.has(kind):
				var sh: MultiMeshInstance3D = i.duplicate()
				sh.visibility_range_begin = 0.0
				sh.visibility_range_end = float(r[1])
				sh.cast_shadow = SHADOWS_ONLY
				root.add_child(sh)
	counts["Small plants"] = {"instances": many, "groups": b["head"]["groups"].size()}


# loose stones on the path and between the slabs: a cell of the land each, in squares that move with the camera
func _make_pebbles(soil_c: Texture2DArray, soil_n: Texture2DArray, ms: Array[ArrayMesh], surfaces: Array) -> void:
	var m := _mat(PEBBLE_SHADER)
	bind_maps(m)
	m.set_shader_parameter("scan_c", _scans["b"][0])
	m.set_shader_parameter("scan_n", _scans["b"][1])
	m.set_shader_parameter("soil_c", soil_c)
	m.set_shader_parameter("soil_n", soil_n)
	m.set_shader_parameter("rock_c", _rock_c)
	m.set_shader_parameter("rock_n", _rock_n)
	_seers.append(m)
	var by := {}
	for i in surfaces.size():
		by[str(surfaces[i]["name"])] = ms[i]
	var root := Node3D.new()
	root.name = "Pebbles"
	add_child(root)
	for q: Array in PEBBLES:
		var cell: float = PEBBLE_CELL[q[0]]
		for v in int(q[5]):
			_field(root, _cells(by["pebble%d.%d" % [v, q[2]]], cell, q[1], q[5], v), m, cell * int(q[1]), q[4], maxf(q[3], 0.0), 0, "Pebbles%d.%d.%d" % [q[0], q[2], v],
				func(t: GeometryInstance3D) -> void:
					t.set_instance_shader_parameter("octave", float(q[0]))
					t.set_instance_shader_parameter("reach", Vector3(q[3], q[4], 1.0 if q[2] == [2, 2, 3][q[0]] else 0.0)), _stony)


# an instance at the middle of every cell of a tile that this shape draws: `shapes` of them share the cells out between them
static func _cells(mesh: ArrayMesh, cell: float, n: int, shapes: int, shape: int) -> MultiMesh:
	var P := PackedVector3Array()
	for j in n:
		for i in n:
			if (i + j * 2) % shapes == shape:
				P.append(Vector3((i + 0.5) * cell, 0.0, (j + 0.5) * cell))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = P.size()
	for i in P.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, P[i]))
	return mm


# a square of instances repeated round the camera, `far` metres out; the material's vertex stage drops it on the land
func _field(root: Node3D, mm: MultiMesh, mat: ShaderMaterial, size: float, far: float, near: float, shadow: int, name_: String, set_up := Callable(), wanted := Callable()) -> void:
	var span := int(ceilf(far / size)) * 2 + 1
	var tiles: Array[MultiMeshInstance3D] = []
	for i in span * span:
		var t := MultiMeshInstance3D.new()
		t.multimesh = mm
		t.material_override = mat
		t.cast_shadow = shadow as GeometryInstance3D.ShadowCastingSetting
		t.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		if set_up.is_valid():
			set_up.call(t)
		t.visible = false
		root.add_child(t)
		tiles.append(t)
	_grass.append({"size": size, "span": span, "near": near, "far": far, "tiles": tiles, "at": Vector2i(1 << 20, 0), "eye": Vector2(INF, INF), "wanted": wanted})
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
	_clipmap("Ground", CELLS, FINEST, RINGS, 0, 0.0)
	_clipmap("Ground shade", SHADE_CELLS, SHADE_FINEST, SHADE_RINGS, SHADOWS_ONLY, 0.03)
	follow(_path[0] if not _path.is_empty() else Vector3.ZERO)


# one full grid, then rings with their hole at each of the four places the finer grid can snap to; every one in blocks, so that
# what lies behind the eye is not drawn
func _clipmap(name_: String, cells: int, finest: float, rings: int, shadow: int, sink: float) -> void:
	var ms := [clip_grid(cells, -1, -1), clip_grid(cells, 0, 0), clip_grid(cells, 1, 0), clip_grid(cells, 0, 1), clip_grid(cells, 1, 1)]
	var root := Node3D.new()
	root.name = name_
	add_child(root)
	var L: Array[Node3D] = []
	var tris := 0
	for i in rings:
		var c := finest * pow(2.0, i)
		var r := Node3D.new()
		r.name = "Ring%d" % i
		r.scale = Vector3(c, 1.0, c)
		root.add_child(r)
		for m: ArrayMesh in ms[mini(i, 1)]:
			var n := MeshInstance3D.new()
			n.mesh = m
			n.material_override = ground_mat
			n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			n.set_instance_shader_parameter("cell", c)
			n.set_instance_shader_parameter("half_", cells * 0.5)
			n.set_instance_shader_parameter("sink", sink)
			n.cast_shadow = shadow as GeometryInstance3D.ShadowCastingSetting
			r.add_child(n)
			tris += m.surface_get_array_index_len(0) / 3
		L.append(r)
	_rings.append({"rings": L, "meshes": ms, "finest": finest, "cells": cells, "holes": PackedInt32Array(range(rings).map(func(i: int) -> int: return mini(i, 1)))})
	counts[name_] = {"rings": rings, "triangles": tris}


# a grid of cells round the origin, less a hole half as wide that lies ox, oz off the middle (-1: none), in blocks a quarter
# as wide as the whole
static func clip_grid(cells: int, ox: int, oz: int) -> Array[ArrayMesh]:
	var h := cells / 2; var q := cells / 4
	var out: Array[ArrayMesh] = []
	for bz in 4:
		for bx in 4:
			if ox >= 0 and bx in [1, 2] and bz in [1, 2]:
				continue
			# a hole that has moved a cell leaves a strip behind it: the blocks before it take that, its corner once
			var x0 := bx * q - h; var z0 := bz * q - h; var x1 := x0 + q; var z1 := z0 + q
			if ox == 1 and bx == 0 and bz in [1, 2]:
				x1 += 1
			if oz == 1 and bz == 0 and bx in [1, 2]:
				z1 += 1
			var w := x1 - x0 + 1
			var v := PackedVector3Array()
			for b in range(z0, z1 + 1):
				for a in range(x0, x1 + 1):
					v.append(Vector3(a, 0, b))
			var idx := PackedInt32Array()
			for b in range(z0, z1):
				for a in range(x0, x1):
					if ox >= 0 and a >= ox - q and a < ox + q and b >= oz - q and b < oz + q:
						continue
					if ox == 1 and oz == 1 and bz == 0 and a == -q and b == -q:
						continue
					var k := (b - z0) * w + a - x0
					idx.append_array([k, k + 1, k + w + 1, k, k + w + 1, k + w])
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = v
			arr[Mesh.ARRAY_INDEX] = idx
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			m.custom_aabb = AABB(Vector3(x0 - 2, -60, z0 - 2), Vector3(x1 - x0 + 4, 220, z1 - z0 + 4))
			out.append(m)
	return out


# ---------------------------------------------------------------------------------------------------------- the grass
func _make_grass() -> void:
	grass_mat = _mat(GRASS_SHADER)
	bind_maps(grass_mat)
	ground_mat.set_shader_parameter("blade_reach", float(GRASS[-1][4]))
	ground_mat.set_shader_parameter("tuft_shadow", float(GRASS_SHADE[4]))
	var root := Node3D.new()
	root.name = "Grass"
	add_child(root)
	_seers.append(grass_mat)
	var from := -1.0
	for l in GRASS.size():
		var q: Array = GRASS[l]
		for v in int(q[5]):
			_field(root, _cells(_tussock(q, 7100 + l * 10 + v), GRASS_CELL, q[0], q[5], v), grass_mat, GRASS_CELL * int(q[0]), q[4], maxf(from, 0.0), 0, "Grass%d.%d" % [l, v],
				_level.bind(from, float(q[4]), float(l), l == GRASS.size() - 1))
		from = float(q[4])
	_field(root, _cells(_tussock(GRASS_SHADE, 7300), GRASS_CELL, GRASS_SHADE[0], 1, 0), grass_mat, GRASS_CELL * int(GRASS_SHADE[0]), GRASS_SHADE[4], 0.0, SHADOWS_ONLY, "Grass shade",
		_level.bind(-1.0, float(GRASS_SHADE[4]), 0.0, false))
	from = -1.0
	for l in FILL.size():
		var q: Array = FILL[l]
		_field(root, _cells(_sward(q, 7177 + l), FILL_CELL, q[0], 1, 0), grass_mat, FILL_CELL * int(q[0]), q[3], maxf(from, 0.0), 0, "Grass fill%d" % l, _level.bind(from, float(q[3]), -1.0 - l, l == FILL.size() - 1))
		from = float(q[3])


static func _level(t: GeometryInstance3D, from: float, to: float, level: float, last: bool) -> void:
	t.set_instance_shader_parameter("reach", Vector2(from, to))
	t.set_instance_shader_parameter("level", level)
	t.set_instance_shader_parameter("last", 1.0 if last else 0.0)


## whoever walks through the grass: blades part round these feet (local metres), `wide` metres out
func set_walker(feet: Vector3, wide := 0.42) -> void:
	if grass_mat != null:
		grass_mat.set_shader_parameter("walker", Vector4(feet.x, feet.y, feet.z, wide))


# blades gathered into one mesh, each its own shape about its foot (what the arrays hold: grass_blades.gdshader)
class Sheaf:
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var R := PackedVector2Array()
	var C := PackedColorArray(); var I := PackedInt32Array()

	func point(p: Vector3, side: Vector3, w: float, up: float, foot: Vector2, col: Color) -> void:
		V.append(p); N.append(side); U.append(Vector2(w, up)); R.append(foot); C.append(col)

	# a blade leaves its foot `th` off the upright toward `az` and has bent by `bend` more at its tip; `whole`: as wide at the end
	func blade(foot: Vector2, az: float, th: float, bend: float, length: float, hw: float, twist: float, joints: int, col: Color, whole := false) -> PackedVector3Array:
		var out := Vector2.from_angle(az)
		var side := Vector3(-out.y, 0, out.x).rotated(Vector3.UP, twist)
		var P := PackedVector3Array(); var p := Vector3.ZERO
		var k := V.size()
		for j in joints + 1:
			P.append(p)
			var a := th + bend * pow((j + 0.5) / joints, 1.35)
			p += Vector3(out.x * sin(a), cos(a), out.y * sin(a)) * (length / joints)
			var t := float(j) / joints
			var w := maxf(hw * (1.0 if whole else (1.0 - pow(t, 2.4)) * (0.70 + 0.60 * t)), 0.0002)
			if j == joints and not whole:
				point(P[j], side, 0.0, t, foot, col)
			else:
				point(P[j], side, -w, t, foot, col)
				point(P[j], side, w, t, foot, col)
		for j in joints:
			var q := k + j * 2
			I.append_array([q, q + 1, q + 2] if j == joints - 1 and not whole else [q, q + 1, q + 3, q, q + 3, q + 2])
		return P

	# the seed head over the last quarter of a stalk: short glumes close against it, longest at the foot
	func head(P: PackedVector3Array, many: int, foot: Vector2, hw: float, col: Color) -> void:
		var n := P.size() - 1
		for g in many:
			var f := (g + 0.5) / many
			var x := lerpf(n * 0.72, float(n), f)
			var i := mini(int(x), n - 1)
			var c := P[i].lerp(P[i + 1], x - i); var up := (P[i + 1] - P[i]).normalized()
			var out := up.cross(Vector3(cos(g * 2.4), 0.0, sin(g * 2.4))).normalized()
			var tip := c + (up * 0.90 + out * 0.36).normalized() * lerpf(0.13, 0.07, f) * (1.0 if many > 4 else 1.7)
			var side := out.cross(up)
			var k := V.size()
			point(c.lerp(tip, 0.4), side, -hw, x / n, foot, col); point(c.lerp(tip, 0.4), side, hw, x / n, foot, col)
			point(c, side, 0.0, x / n, foot, col); point(tip, side, 0.0, x / n, foot, col)
			I.append_array([k + 2, k, k + 1, k, k + 3, k + 1])

	func mesh() -> ArrayMesh:
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_NORMAL] = N; arr[Mesh.ARRAY_TEX_UV] = U; arr[Mesh.ARRAY_TEX_UV2] = R; arr[Mesh.ARRAY_COLOR] = C; arr[Mesh.ARRAY_INDEX] = I
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m


# one tussock, a metre tall: blades from a tight foot, upright in the middle and arching over outside, more of them to the
# lee (+x); seed stalks standing clear. q: a row of GRASS
static func _tussock(q: Array, seed_: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var S := Sheaf.new()
	for b in int(q[1]):
		var u := pow(rng.randf(), 0.62)                    # 0 in the middle, 1 outside
		var az := rng.randf() * TAU if rng.randf() < 0.55 else rng.randfn(0.0, 0.75)
		var th := deg_to_rad(lerpf(2.0, 40.0, u) + rng.randfn(0.0, 7.0))
		var bend := deg_to_rad(lerpf(14.0, 105.0, pow(rng.randf(), 0.9)) * (0.45 + 0.75 * u))
		S.blade(Vector2.from_angle(az) * 0.15 * u + Vector2(rng.randfn(0.0, 0.02), rng.randfn(0.0, 0.02)), az, th, bend, lerpf(1.12, 0.84, u) * rng.randf_range(0.62, 1.20),
			(0.0007 + 0.0012 * rng.randf()) * float(q[6]), rng.randf_range(-0.8, 0.8), int(q[2]), Color(rng.randf(), 0.0, rng.randf(), u))
	for b in int(q[3]):
		var foot := Vector2.from_angle(rng.randf() * TAU) * 0.05
		var id := rng.randf(); var limp := rng.randf()
		var P := S.blade(foot, rng.randfn(0.0, 0.9), deg_to_rad(rng.randf_range(2.0, 15.0)), deg_to_rad(rng.randf_range(14.0, 42.0)), rng.randf_range(1.35, 1.80), 0.0006 * float(q[6]), 0.0,
			maxi(int(q[2]), 2), Color(id, 0.5, limp, 0.5), true)
		S.head(P, clampi(int(q[1]) / 11, 1, 11), foot, 0.0013 * float(q[6]), Color(id, 1.0, limp, 0.5))
	return S.mesh()


# a square of the short growth: blades all over it, most laid the way the wind blows, one in six a fallen straw. q: a row of
# FILL; the feet are in squares, the blades at height 1
static func _sward(q: Array, seed_: int) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var S := Sheaf.new()
	for b in int(q[1]):
		var foot := Vector2(fmod(0.5 + b * 0.7548776662, 1.0) - 0.5 + rng.randfn(0.0, 0.05), fmod(0.5 + b * 0.5698402910, 1.0) - 0.5 + rng.randfn(0.0, 0.05))
		var hw := (0.0007 + 0.0011 * rng.randf()) * float(q[4])
		if b % 6 == 5:
			S.blade(foot, rng.randf() * TAU, deg_to_rad(80.0), deg_to_rad(8.0), rng.randf_range(1.4, 3.0), hw, 0.0, int(q[2]), Color(rng.randf(), 0.0, rng.randf(), 1.0))
		else:
			S.blade(foot, rng.randfn(0.0, 0.95), deg_to_rad(rng.randf_range(3.0, 38.0)), deg_to_rad(rng.randf_range(20.0, 100.0)), rng.randf_range(0.60, 1.35), hw, rng.randf_range(-0.8, 0.8), int(q[2]),
				Color(rng.randf(), 0.0, rng.randf(), rng.randf_range(0.2, 0.75)))
	return S.mesh()


func _follow_fields(eye: Vector3) -> void:
	var c := camera if is_instance_valid(camera) else (get_viewport().get_camera_3d() if is_inside_tree() else null)
	var px := 2.0 * tan(deg_to_rad(c.fov) * 0.5) / maxf(get_viewport().get_visible_rect().size.y, 1.0) if c != null else 0.0013
	for m in _seers:
		m.set_shader_parameter("eye_pos", eye)
		m.set_shader_parameter("px_angle", px)
	for q in _grass:
		var size: float = q["size"]; var span: int = q["span"]
		var o := Vector2i(floori(eye.x / size), floori(eye.z / size))
		var e := Vector2(eye.x, eye.z)
		var slack := size * 0.3                              # looked at again each time the eye has moved this far
		if o == q["at"] and e.distance_squared_to(q["eye"]) < slack * slack:
			continue
		q["at"] = o
		q["eye"] = e
		for i in span * span:
			var t: MultiMeshInstance3D = q["tiles"][i]
			var a := Vector2(o.x + i % span - span / 2, o.y + i / span - span / 2) * size
			var near := e.clamp(a, a + Vector2(size, size)).distance_to(e)
			var far := maxf(maxf(e.distance_to(a), e.distance_to(a + Vector2(size, size))), maxf(e.distance_to(a + Vector2(size, 0)), e.distance_to(a + Vector2(0, size))))
			t.visible = near < float(q["far"]) * 1.07 + slack and far > float(q["near"]) * 0.94 - slack and _grassy(a, size)
			if t.visible and (q["wanted"] as Callable).is_valid():
				t.visible = q["wanted"].call(a, size)
			if t.visible:
				var y := _span(a, size)
				t.position = Vector3(a.x, y.x, a.y)
				t.custom_aabb = AABB(Vector3(-0.5, -0.3, -0.5), Vector3(size + 1.0, y.y - y.x + 1.6, size + 1.0))


# the lowest and the highest ground on a tile, so that its box is no taller than what grows there and one that lies under the
# frame is not drawn: asked once for each
func _span(a: Vector2, size: float) -> Vector2:
	var k := Vector3(a.x, a.y, size)
	if not _spans.has(k):
		var n := 3 if size < 6.0 else 5
		var y := Vector2(INF, -INF)
		for i in n * n:
			var h := base_at(a.x + size * (i % n) / (n - 1.0), a.y + size * (i / n) / (n - 1.0))
			y = Vector2(minf(y.x, h), maxf(y.y, h))
		_spans[k] = y + Vector2(-0.06, 0.06) * size
	return _spans[k]


# is there any land under a tile (past the lip there is none)
func _grassy(a: Vector2, size: float) -> bool:
	for v: Vector2 in [Vector2(1, 0), Vector2(1, 1), Vector2(1, 0.5)]:
		if cover_at("lip", a.x + size * v.x, a.y + size * v.y) > 0.5:
			return true
	return false


# are there loose stones on a tile (ground_scatter pb_many): asked once for each
func _stony(a: Vector2, size: float) -> bool:
	var k := Vector3(a.x, a.y, size)
	if not _stones.has(k):
		var yes := false
		for i in 25:
			var x := a.x + size * (i % 5) * 0.25; var z := a.y + size * (i / 5) * 0.25
			for l: String in ["path", "stone", "slab", "bare"]:
				yes = yes or cover_at(l, x, z) > 0.04
			if yes:
				break
		_stones[k] = yes
	return _stones[k]


# move the grid under a point (the camera's, every frame)
func follow(eye: Vector3) -> void:
	if ground_mat == null:
		return
	if not _seers.is_empty():
		_follow_fields(eye)
	ground_mat.set_shader_parameter("eye_xz", Vector2(eye.x, eye.z))
	for q in _rings:
		var finer := Vector2.ZERO
		for i in (q["rings"] as Array).size():
			var n: Node3D = q["rings"][i]
			var c: float = float(q["finest"]) * pow(2.0, i)
			var s := 2.0 * c
			var o := Vector2(floorf(eye.x / s) * s, floorf(eye.z / s) * s)
			if i > 0:
				var k := (finer - o) / c
				var v := 1 + int(roundf(k.x)) + 2 * int(roundf(k.y))
				if v != q["holes"][i]:
					q["holes"][i] = v
					for j in n.get_child_count():
						(n.get_child(j) as MeshInstance3D).mesh = q["meshes"][v][j]
			var to := Vector3(o.x, 0.0, o.y)
			if n.position != to:
				n.position = to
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
	var a := _wrap_a(_soil_relief[0], (x + 6.2) / 2.15, (z + 6.2) / 2.15)
	var b := _wrap_a(_soil_relief[1], (x + 9.3) / 1.7, (z + 9.3) / 1.7)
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
