extends RefCounted
## Skyroost's ground: the layout's height drawn as chunked meshes (5 m cells inside the build area, 20 m in the far
## field, every chunk skirted so the two never show a crack), one HeightMapShape3D over the build area, and the
## triplanar ground shader (rock by slope, so steep faces never stretch; grass, earth, river sand and fields by the
## layout's masks in the vertex colour).
##
##   var g := SkGround.new(layout)
##   g.build(parent)                 # meshes + collision
##   g.height_at(x, z)               # the drawn surface (bilinear on the same 5 m grid the mesh uses)

const MyMesh := preload("res://mycelia/my_mesh.gd")
const SkLayout := preload("res://skyroost/sk_layout.gd")

const CELL := 5.0
const CELL_FAR := 20.0
const INNER := 1150.0      # half-side of the 5 m grid (past the ring's crest)
const CHUNK := 100.0
const SKIRT := 30.0

var L: SkLayout
var _n := 0                # samples a side on the inner grid
var _h := PackedFloat32Array()
var _m := PackedColorArray()
var material: ShaderMaterial
var chunks := 0
var tris := 0


func _init(layout: SkLayout) -> void:
	L = layout


## The inner grid's heights (once; the meshes, collision and height_at all read it).
func sample() -> void:
	if _n > 0:
		return
	_n = int(round(INNER * 2.0 / CELL)) + 1
	_h.resize(_n * _n)
	_m.resize(_n * _n)
	for j in _n:
		var z := -INNER + float(j) * CELL
		for i in _n:
			var x := -INNER + float(i) * CELL
			_h[j * _n + i] = L.height(x, z)
			_m[j * _n + i] = L.masks(x, z)


## The drawn surface at (x, z): bilinear on the 5 m grid inside, the layout's own height outside it.
func height_at(x: float, z: float) -> float:
	sample()
	var fx := (x + INNER) / CELL
	var fz := (z + INNER) / CELL
	if fx < 0.0 or fz < 0.0 or fx >= float(_n - 1) or fz >= float(_n - 1):
		return L.height(x, z)
	var i := int(fx)
	var j := int(fz)
	var tx := fx - float(i)
	var tz := fz - float(j)
	var h00 := _h[j * _n + i]
	var h10 := _h[j * _n + i + 1]
	var h01 := _h[(j + 1) * _n + i]
	var h11 := _h[(j + 1) * _n + i + 1]
	# the same diagonal split the mesh and HeightMapShape3D use (10-01), so this is the drawn triangle
	if tx + tz <= 1.0:
		return h00 + (h10 - h00) * tx + (h01 - h00) * tz
	return h11 + (h01 - h11) * (1.0 - tx) + (h10 - h11) * (1.0 - tz)


func normal_at(x: float, z: float) -> Vector3:
	var e := CELL * 0.5
	return Vector3(height_at(x - e, z) - height_at(x + e, z), 2.0 * e, height_at(x, z - e) - height_at(x, z + e)).normalized()


func build(parent: Node3D) -> void:
	sample()
	material = make_material()
	var root := Node3D.new()
	root.name = "Ground"
	parent.add_child(root)
	var nc := int(round(SkLayout.FAR * 2.0 / CHUNK))
	for cj in nc:
		for ci in nc:
			var x0 := -SkLayout.FAR + float(ci) * CHUNK
			var z0 := -SkLayout.FAR + float(cj) * CHUNK
			var inner := x0 >= -INNER - 1.0 and z0 >= -INNER - 1.0 and x0 + CHUNK <= INNER + 1.0 and z0 + CHUNK <= INNER + 1.0
			var mi := MeshInstance3D.new()
			mi.name = "G_%d_%d" % [ci, cj]
			mi.mesh = _chunk_mesh(x0, z0, CELL if inner else CELL_FAR, inner)
			mi.material_override = material
			if not inner:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mi)
			chunks += 1
	_build_collision(parent)


func _chunk_mesh(x0: float, z0: float, cell: float, inner: bool) -> ArrayMesh:
	var n := int(round(CHUNK / cell)) + 1
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	V.resize(n * n)
	N.resize(n * n)
	C.resize(n * n)
	for j in n:
		for i in n:
			var x := x0 + float(i) * cell
			var z := z0 + float(j) * cell
			var k := j * n + i
			if inner:
				# inner chunks lie on the 5 m grid: read its samples directly
				var gi := int(round((x + INNER) / CELL))
				var gj := int(round((z + INNER) / CELL))
				var g := gj * _n + gi
				V[k] = Vector3(x, _h[g], z)
				var hl := _h[g - 1] if gi > 0 else _h[g]
				var hr := _h[g + 1] if gi < _n - 1 else _h[g]
				var hu := _h[g - _n] if gj > 0 else _h[g]
				var hd := _h[g + _n] if gj < _n - 1 else _h[g]
				N[k] = Vector3(hl - hr, 2.0 * CELL, hu - hd).normalized()
				C[k] = _m[g]
			else:
				V[k] = Vector3(x, L.height(x, z), z)
				N[k] = L.normal(x, z, cell * 0.5)
				C[k] = Color(0, 0, 0, 1)
	for j in n - 1:
		for i in n - 1:
			var a := j * n + i
			var b := a + 1
			var c := a + n
			var d := c + 1
			# split on the b-c diagonal, as HeightMapShape3D does, so the collider is the drawn surface; clockwise from
			# above (Godot's front face): a, b, c and b, d, c
			I.append_array([a, b, c, b, d, c])
	# skirts: each edge's vertices copied SKIRT m down, so a coarser neighbour never opens a crack
	var edges := [[], [], [], []]
	for t in n:
		edges[0].append(t)                    # north row, west to east
		edges[1].append(t * n + n - 1)        # east column, north to south
		edges[2].append((n - 1) * n + (n - 1 - t))   # south row, east to west
		edges[3].append((n - 1 - t) * n)      # west column, south to north
	for e: Array in edges:
		var base := V.size()
		for k: int in e:
			V.append(V[k] - Vector3(0, SKIRT, 0))
			N.append(N[k])
			C.append(C[k])
		for t in e.size() - 1:
			var top0: int = e[t]
			var top1: int = e[t + 1]
			var bot0 := base + t
			var bot1 := base + t + 1
			# the skirt faces outward; walking the edge clockwise round the chunk, outward is to the left
			I.append_array([top0, bot1, top1, top0, bot0, bot1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	tris += I.size() / 3
	return m


func _build_collision(parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = "GroundBody"
	var shape := HeightMapShape3D.new()
	shape.map_width = _n
	shape.map_depth = _n
	var scaled := PackedFloat32Array()
	scaled.resize(_h.size())
	for k in _h.size():
		scaled[k] = _h[k] / CELL
	shape.map_data = scaled
	var cs := CollisionShape3D.new()
	cs.shape = shape
	# HeightMapShape3D is centred on its node, one unit a sample: a uniform scale by CELL (heights divided by it above;
	# physics engines do not take non-uniform scale on shapes)
	cs.scale = Vector3(CELL, CELL, CELL)
	body.add_child(cs)
	parent.add_child(body)


static func make_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://skyroost/sk_ground.gdshader")
	var sets := {
		"t_grass": "ground.grass.lush", "t_grass2": "ground.leafy_grass", "t_dirt": "ground.dirt",
		"t_sand": "ground.coast_sand_rocks_02", "t_field": "ground.tilled", "t_rock": "rock.granite.tor",
		"t_rock2": "rock.wet.dark",
	}
	for u: String in sets:
		m.set_shader_parameter(u, MyMesh.tex(sets[u], "albedo"))
		m.set_shader_parameter(u + "_n", MyMesh.tex(sets[u], "normal"))
	return m
