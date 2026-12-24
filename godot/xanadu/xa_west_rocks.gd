extends Node3D
## THE WEST EXPANSION'S ROCKS (openworld/xanadu-sphere/PLAN-WEST-EXPANSION.md section 2). The open world's rock stream
## (krator/rocks/krock_stream.gd) places the owner's licensed rock packs and stays idle where they are not checked out; this
## is the west regions' own scatter, of rocks made here (three lumpy blocks, the material library's rock sets on them,
## triplanar), so the Rift, its rims, the Labyrinth, the Copper Glacier and Firebliss have boulders on every machine.
## WHERE: by region (xanadu/xa_west.gd's mask) and by the ground's slope: talus on the slopes under the faces (12 to 34
## deg), a thin scatter of erratics on the gentle ground, none on a face steeper than MAX_SLOPE (rock does not rest
## there), none in water, none in a station's box (its own builder places its rock: rule 8) or a town's footprint.
## SEATED: each rock's bottom at the lowest ground under its footprint (centre and four corners), sunk SINK of its height
## (the stations' felsenmeer rule, catch_twins_bowl/sw_mountain_relief.gd), so none floats on a slope.
## Laid by 96 m cells round the eye, a few cells a frame; a cell's rocks come from a hash of (seed, cell, index), never from
## draw order. Each cell's MultiMeshInstance3D keeps its transforms as meta "xforms" (a headless run's dummy renderer keeps
## none) and its seat inputs as meta "rocks", for tests/xanadu_west_test.gd.
##   setup(region, {keep_rects: Array[Rect2], keep_discs: Array[[x, z, r]]})   under the open world's anchor (scene frame)
##   settle_at(scene_xz)   lays every cell of the ring round a point now (a shot, a test)

const KRand := preload("res://tests/rand/krand.gd")
const XaWest := preload("res://xanadu/xa_west.gd")
const CELL := 96.0
const RING := 5                    # cells each way round the eye: 480 m
const PER_FRAME := 3
const TRIES := 22                  # candidates a cell
const MAX_SLOPE := 34.0            # degrees: no rock rests on a steeper face
const SINK := 0.22
const SEED := 0x57455354

## a region's rock: [library set, tint (sRGB, over the set's albedo), talus share, erratic share, size range m]
const KINDS := {
	XaWest.RIFT: ["rock.basalt.vesicular", Color(0.62, 0.60, 0.58), 0.55, 0.10, Vector2(0.5, 3.2)],
	XaWest.RIM: ["rock.granite.tor", Color(0.74, 0.72, 0.70), 0.60, 0.16, Vector2(0.5, 3.6)],
	XaWest.LABYRINTH: ["ground.slickrock", Color(0.86, 0.52, 0.36), 0.62, 0.12, Vector2(0.6, 4.2)],
	XaWest.COPPER: ["rock.granite.tor", Color(0.80, 0.84, 0.82), 0.50, 0.30, Vector2(0.5, 4.6)],
	XaWest.FIREBLISS: ["rock.basalt.oxidised", Color(0.58, 0.44, 0.40), 0.58, 0.14, Vector2(0.5, 3.4)],
}

var region: RefCounted = null
var keep_rects: Array = []
var keep_discs: Array = []
var cells := {}                    # Vector2i -> MultiMeshInstance3D (or null: an empty cell)
var stats := {"cells": 0, "rocks": 0, "rejected_steep": 0, "rejected_wet": 0, "rejected_keep": 0}
var _meshes: Array = []
var _mats := {}
var _queue: Array = []
var _last := Vector2i(1 << 30, 0)


func setup(p_region: RefCounted, opts: Dictionary = {}) -> bool:
	region = p_region
	keep_rects = opts.get("keep_rects", [])
	keep_discs = opts.get("keep_discs", [])
	if not (region.get("idx") is Dictionary) or not XaWest.load_mask(region.get("idx")):
		set_process(false)
		return false
	for k: int in 3:
		_meshes.append(_rock_mesh(k))
	set_process(true)
	return true


## a lumpy block: a subdivided octahedron pushed out by value noise, flattened; unit size (about 1 m across, 0.7 m high)
static func _rock_mesh(k: int) -> ArrayMesh:
	var n := FastNoiseLite.new()
	n.seed = 9100 + k * 17
	n.frequency = 1.15
	n.fractal_octaves = 3
	var verts := PackedVector3Array()
	var idx := PackedInt32Array()
	var seg := 10
	for j in seg + 1:
		var v := float(j) / float(seg)
		var phi := v * PI
		for i in seg * 2 + 1:
			var u := float(i) / float(seg * 2)
			var th := u * TAU
			var d := Vector3(sin(phi) * cos(th), cos(phi), sin(phi) * sin(th))
			var r := 0.5 * (1.0 + 0.34 * n.get_noise_3dv(d * 1.6) + 0.10 * n.get_noise_3dv(d * 5.0))
			# flat-bottomed and squat: the facets of a block, by snapping the direction toward a few planes
			var p := d * r
			p.y *= 0.72 if k != 2 else 0.9
			p.x *= 1.0 + 0.25 * float(k == 1)
			verts.append(p)
	var w := seg * 2 + 1
	for j in seg:
		for i in seg * 2:
			var a := j * w + i
			idx.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in idx:
		st.add_vertex(verts[q])
	st.generate_normals()
	st.index()
	var m := st.commit()
	# the winding Godot draws as front: flip if the normals point inward
	var arr := m.surface_get_arrays(0)
	var vn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var out_n := 0
	for q2 in vv.size():
		out_n += 1 if vn[q2].dot(vv[q2]) > 0.0 else -1
	if out_n < 0:
		var ii: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for t in range(0, ii.size(), 3):
			var sw := ii[t + 1]
			ii[t + 1] = ii[t + 2]
			ii[t + 2] = sw
		for q3 in vn.size():
			vn[q3] = -vn[q3]
		arr[Mesh.ARRAY_INDEX] = ii
		arr[Mesh.ARRAY_NORMAL] = vn
		var m2 := ArrayMesh.new()
		m2.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m2
	return m


func _mat(code: int) -> Material:
	if _mats.has(code):
		return _mats[code]
	var K: Array = KINDS[code]
	var m := StandardMaterial3D.new()
	var tint: Color = K[1]
	m.albedo_color = tint.srgb_to_linear()
	m.roughness = 0.94
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3(0.6, 0.6, 0.6)
	var lib := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/") + "/core/materials/library/" + str(K[0]) + "/"
	var a := _img_tex(lib + "albedo.jpg")
	if a != null:
		m.albedo_texture = a
	else:
		# no texture on disk (an LFS pointer): the tint alone, darker
		m.albedo_color = (tint * 0.55).srgb_to_linear()
	var nm := _img_tex(lib + "normal.jpg")
	if nm != null:
		m.normal_enabled = true
		m.normal_texture = nm
		m.normal_scale = 1.2
	_mats[code] = m
	return m


static func _img_tex(path: String) -> Texture2D:
	if not FileAccess.file_exists(path) or FileAccess.get_file_as_bytes(path).size() < 1024:
		return null
	var img := Image.new()
	if img.load(path) != OK:
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _eye_cell() -> Vector2i:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return Vector2i(1 << 30, 0)
	var p := to_local(cam.global_position)
	return Vector2i(floori(p.x / CELL), floori(p.z / CELL))


func _process(_dt: float) -> void:
	var ec := _eye_cell()
	if ec.x == (1 << 30):
		return
	if ec != _last:
		_last = ec
		_plan(ec)
	for _k in PER_FRAME:
		if _queue.is_empty():
			break
		var c: Vector2i = _queue.pop_front()
		if not cells.has(c):
			_lay(c)


func _plan(ec: Vector2i) -> void:
	for c_v: Variant in cells.keys():
		var c: Vector2i = c_v
		if absi(c.x - ec.x) > RING + 2 or absi(c.y - ec.y) > RING + 2:
			var n: Variant = cells[c]
			if n is Node:
				(n as Node).queue_free()
			cells.erase(c)
	var want: Array = []
	for dj in range(-RING, RING + 1):
		for di in range(-RING, RING + 1):
			var c2 := Vector2i(ec.x + di, ec.y + dj)
			if not cells.has(c2):
				want.append(c2)
	want.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - ec).length_squared() < (b - ec).length_squared())
	_queue = want


## every cell of the ring round a scene point, now
func settle_at(at: Vector2) -> void:
	var ec := Vector2i(floori(at.x / CELL), floori(at.y / CELL))
	_last = ec
	_plan(ec)
	while not _queue.is_empty():
		var c: Vector2i = _queue.pop_front()
		if not cells.has(c):
			_lay(c)


func _kept(x: float, z: float, r: float) -> bool:
	for rc_v: Variant in keep_rects:
		if (rc_v as Rect2).grow(r + 12.0).has_point(Vector2(x, z)):
			return true
	for d_v: Variant in keep_discs:
		var d: Array = d_v
		if Vector2(x - float(d[0]), z - float(d[1])).length() < float(d[2]) + r:
			return true
	return false


func _h(x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


## one cell's rocks: [G data] rows {x, z, y, s (Vector3), yaw, v (mesh), bottom, lo, slope} then the MultiMesh drawn from them
func rocks_for(c: Vector2i) -> Array:
	var out: Array = []
	var cx := (float(c.x) + 0.5) * CELL
	var cz := (float(c.y) + 0.5) * CELL
	var sp: Vector2 = region.call("scene_to_sphere", cx, cz)
	var code := XaWest.code_at(sp.x, sp.y)
	if not KINDS.has(code):
		return out
	var K: Array = KINDS[code]
	var srng: Vector2 = K[4]
	for q in TRIES:
		var hsh := KRand.cell(SEED + q * 7919, c.x, c.y)
		var x := (float(c.x) + KRand.unit(hsh)) * CELL
		var z := (float(c.y) + KRand.unit(KRand.mix32(hsh + 1))) * CELL
		var u := KRand.unit(KRand.mix32(hsh + 2))
		var su := KRand.unit(KRand.mix32(hsh + 3))
		var g := _h(x, z)
		if not is_finite(g):
			continue
		var e := 3.0
		var gx := (_h(x + e, z) - _h(x - e, z)) / (2.0 * e)
		var gz := (_h(x, z + e) - _h(x, z - e)) / (2.0 * e)
		var sl := rad_to_deg(atan(sqrt(gx * gx + gz * gz)))
		if sl > MAX_SLOPE:
			stats["rejected_steep"] += 1
			continue
		# talus where the ground slopes (12 deg and more), erratics on the gentle ground
		var spq: Vector2 = region.call("scene_to_sphere", x, z)
		if XaWest.lava_at(spq.x, spq.y).r > 0.03:
			stats["rejected_lava"] = int(stats.get("rejected_lava", 0)) + 1
			continue
		var share: float = float(K[2]) * smoothstep(8.0, 16.0, sl) + float(K[3]) * (1.0 - smoothstep(8.0, 16.0, sl))
		if u > share:
			continue
		if not (region.call("lake_at", x, z) as Dictionary).is_empty() or float(region.call("wet_at", x, z)) > 0.5:
			stats["rejected_wet"] += 1
			continue
		# sizes: many small, few large (a cube law)
		var sz := lerpf(srng.x, srng.y, su * su * su)
		var sv := Vector3(sz * lerpf(0.85, 1.25, KRand.unit(KRand.mix32(hsh + 4))), sz * lerpf(0.7, 1.05, KRand.unit(KRand.mix32(hsh + 5))), sz * lerpf(0.85, 1.25, KRand.unit(KRand.mix32(hsh + 6))))
		var r := maxf(sv.x, sv.z) * 0.5
		if _kept(x, z, r):
			stats["rejected_keep"] += 1
			continue
		var lo := g
		for co: Vector2 in [Vector2(-r, -r), Vector2(r, -r), Vector2(-r, r), Vector2(r, r)]:
			lo = minf(lo, _h(x + co.x, z + co.y))
		var v := posmod(int(KRand.mix32(hsh + 7)), 3)
		var ab: AABB = (_meshes[v] as Mesh).get_aabb()
		var hgt := ab.size.y * sv.y
		var bottom := lo - SINK * hgt
		var y := bottom - ab.position.y * sv.y
		out.append({"x": x, "z": z, "y": y, "s": sv, "yaw": KRand.unit(KRand.mix32(hsh + 8)) * TAU, "v": v, "bottom": bottom,
			"top": bottom + hgt, "lo": lo, "g": g, "r": r, "slope": sl, "code": code})
	return out


func _lay(c: Vector2i) -> void:
	var rows := rocks_for(c)
	stats["cells"] += 1
	if rows.is_empty():
		cells[c] = null
		return
	var holder := Node3D.new()
	holder.name = "WestRocks_%d_%d" % [c.x, c.y]
	var code := int((rows[0] as Dictionary)["code"])
	for v in 3:
		var xfs: Array = []
		var recs: Array = []
		for r_v: Variant in rows:
			var R: Dictionary = r_v
			if int(R["v"]) != v:
				continue
			var b := Basis(Vector3.UP, float(R["yaw"])).scaled_local(R["s"])
			xfs.append(Transform3D(b, Vector3(float(R["x"]), float(R["y"]), float(R["z"]))))
			recs.append(R)
		if xfs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _meshes[v]
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "WestRockMM_%d" % v
		mmi.multimesh = mm
		mmi.material_override = _mat(code)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visibility_range_end = CELL * float(RING + 2)
		mmi.set_meta("xforms", xfs)
		mmi.set_meta("rocks", recs)
		holder.add_child(mmi)
		stats["rocks"] += xfs.size()
	add_child(holder)
	cells[c] = holder
