extends SceneTree
## The pieces of every station as the game builds them, with the ground they stand on, for openworld/xanadu-sphere/tools/stand_solids.py. The land's
## low humps (krator/land_shape.gd) run through a station's square: its builder seats a tree or a stone on the land as it finds it, but a deck, a
## ruin or a sheet of water does not bend. Run once on the land without the humps and once with them, and the script finds the pieces whose
## underside left the ground: the stands' "solids", which hold the humps off, and the stations' "waters".
##   python tools/harness.py lock --lane auto --stall 60 --desc pieces -- godot --headless --path godot --script res://tools/stand_pieces.gd -- --drawn --no-flora --no-grass --no-life --soils --out=<dir> [--no-land-shape] [--scene=res://se_basins_open.tscn]
## <dir>/pieces.json: {"off", "looks": [{"name", "square": its own, "grid": [x0, z0, n, m], "at": where its ground lies in ground.f32}], "pieces": [{"look", "path", "v", "nv", "i", "ni"}],
## "small": [[look, path, x, y, z of its lowest point, its highest, x0, z0, x1, z1 it covers]], "many": [[look, path, how many, how large one is, the box they
## all lie in]]}, verts.f32 (x y z of the scene) and index.i32

const Stands := preload("res://tools/xanadu_stands.gd")
const LEAST := 3.0                # metres: of a smaller piece only its lowest point is kept
const CELL := 4.0                 # the drawn ground's own posts
const MOST := 1200                # posts a side of a station's ground (4.8 km: the longest, a glacier's tongue and a scarp, are some two)

var scene: Node3D = null
var frame := 0
var out := ""
var looks: Array = []
var pieces: Array = []
var small: Array = []
var many: Array = []
var fv: FileAccess
var fi: FileAccess
var nv := 0
var ni := 0


func _initialize() -> void:
	var from := "res://xanadu_open.tscn"
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.substr(6)
		elif a.begins_with("--scene="):
			from = a.substr(8)
	scene = (load(from) as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if scene.get("west_sites") != null or "west_sites" in scene:
		if not Stands.ready_of(scene, frame):
			return false
	elif frame < 60:
		return false
	var t0 := Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(out)
	fv = FileAccess.open(out + "/verts.f32", FileAccess.WRITE)
	fi = FileAccess.open(out + "/index.i32", FileAccess.WRITE)
	var region: RefCounted = scene.get("region")
	var anchor: Node3D = scene.get("anchor")
	var inv := anchor.global_transform.affine_inverse()
	for r: Node in anchor.get_children():
		if not (r is Node3D) or not (String(r.name).ends_with("Sites") or String(r.name).ends_with("Stations")):
			continue
		for c: Node in r.get_children():
			if c is Node3D:
				_look(String(r.name) + "/" + String(c.name), c as Node3D, inv)
	fv.close()
	fi.close()
	var t1 := Time.get_ticks_msec()
	# the ground under each, at the drawn posts
	var fg := FileAccess.open(out + "/ground.f32", FileAccess.WRITE)
	var at := 0
	for l: Dictionary in looks:
		var b: Rect2 = l["box"]
		var x0 := floorf(b.position.x / CELL) * CELL - CELL
		var z0 := floorf(b.position.y / CELL) * CELL - CELL
		var n := mini(ceili((b.end.x - x0) / CELL) + 2, MOST)
		var m := mini(ceili((b.end.y - z0) / CELL) + 2, MOST)
		if b.end.x > x0 + (n - 1) * CELL or b.end.y > z0 + (m - 1) * CELL:      # (a piece far off, and the station itself may lie outside)
			print("TOO WIDE: %s is %.0f m by %.0f m, and its ground is looked at for %.0f m only" % [l["name"], b.size.x, b.size.y, (MOST - 1) * CELL])
		var H := PackedFloat32Array()
		H.resize(n * m)
		var id := WorkerThreadPool.add_group_task(_row.bind(region, H, x0, z0, n), m, 3)
		WorkerThreadPool.wait_for_group_task_completion(id)
		fg.store_buffer(H.to_byte_array())
		l["grid"] = [x0, z0, n, m]
		l["at"] = at
		l.erase("box")
		at += n * m
	fg.close()
	var off: Vector2 = region.get("off")
	var f := FileAccess.open(out + "/pieces.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"off": [off.x, off.y], "looks": looks, "pieces": pieces, "small": small, "many": many}))
	f.close()
	print("pieces: %d of %d stations, %d vertices, %d triangles, and %d small ones; %d + %d ms" % [pieces.size(), looks.size(), nv, ni / 3, small.size(), t1 - t0, Time.get_ticks_msec() - t1])
	quit()
	return true


func _row(j: int, region: RefCounted, H: PackedFloat32Array, x0: float, z0: float, n: int) -> void:
	for i in n:
		H[j * n + i] = float(region.call("height_at", x0 + i * CELL, z0 + j * CELL))


## a small piece's lowest point (its mesh's corners are kept: the same crate stands a hundred times)
var _hulls := {}


func _small(k: int, path: String, mi: MeshInstance3D, xf: Transform3D) -> void:
	var id := mi.mesh.get_instance_id()
	if not _hulls.has(id):
		var P := PackedVector3Array()
		for s in mi.mesh.get_surface_count():
			var A := mi.mesh.surface_get_arrays(s)
			if not A.is_empty() and A[Mesh.ARRAY_VERTEX] != null:
				P.append_array(A[Mesh.ARRAY_VERTEX])
		_hulls[id] = P
	var V: PackedVector3Array = xf * (_hulls[id] as PackedVector3Array)
	if V.is_empty():
		return
	var lo := V[0]
	var hi := V[0].y
	var a := Vector2(INF, INF)
	var b := -a
	for v in V:
		if v.y < lo.y:
			lo = v
		hi = maxf(hi, v.y)
		a = a.min(Vector2(v.x, v.z))
		b = b.max(Vector2(v.x, v.z))
	small.append([k, path, snappedf(lo.x, 0.001), snappedf(lo.y, 0.001), snappedf(lo.z, 0.001), snappedf(hi, 0.001),
		snappedf(a.x, 0.01), snappedf(a.y, 0.01), snappedf(b.x, 0.01), snappedf(b.y, 0.01)])


## the meshes of a station that stand where its builder set them, in the tree's order: not what walks, which is at one place of its way as it is
## looked at and at another the next time (its caravans, whose drovers walk ahead of them, and its animals)
func _standing(n: Node, meshes: Array, crowds: Array) -> void:
	for c: Node in n.get_children():
		if c is KratorCaravanSpawner or String(c.name).begins_with("Caravaneer_") or String(c.name).begins_with("Fauna_"):
			continue
		if c is MeshInstance3D:
			meshes.append(c)
		elif c is MultiMeshInstance3D:
			crowds.append(c)
		_standing(c, meshes, crowds)


func _look(name_: String, look: Node3D, inv: Transform3D) -> void:
	var box := Rect2()
	var first := true
	var k := looks.size()
	var L: Array = []
	var M: Array = []
	if look is MeshInstance3D:
		L.append(look)
	_standing(look, L, M)
	for q: Node in L:
		var mi := q as MeshInstance3D
		if mi.mesh == null:
			continue
		var xf := inv * mi.global_transform
		var bb := xf * mi.get_aabb()
		var r := Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z)
		if maxf(bb.size.x, bb.size.z) < LEAST:
			_small(k, String(look.get_path_to(mi)), mi, xf)
			box = r if first else box.merge(r)
			first = false
			continue
		for s in mi.mesh.get_surface_count():
			var A := mi.mesh.surface_get_arrays(s)
			if A.is_empty() or A[Mesh.ARRAY_VERTEX] == null or (mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES):
				continue
			var V: PackedVector3Array = xf * (A[Mesh.ARRAY_VERTEX] as PackedVector3Array)
			if V.is_empty():
				continue
			var I := PackedInt32Array()
			if A[Mesh.ARRAY_INDEX] != null:
				I = A[Mesh.ARRAY_INDEX]
			var m: Material = mi.get_active_material(s)
			var look_ := ""
			if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
				look_ = (m as ShaderMaterial).shader.resource_path.get_file()
			fv.store_buffer(V.to_byte_array())
			fi.store_buffer(I.to_byte_array())
			pieces.append({"look": k, "path": String(look.get_path_to(mi)) + "#%d" % s, "v": nv, "nv": V.size(), "i": ni, "ni": I.size(), "mat": look_, "shown": mi.is_visible_in_tree()})
			nv += V.size()
			ni += I.size()
		box = r if first else box.merge(r)
		first = false
	for q: Node in M:
		var mm := (q as MultiMeshInstance3D).multimesh
		if mm != null and mm.mesh != null:
			var one := mm.mesh.get_aabb().size
			var all := inv * (q as Node3D).global_transform * (q as MultiMeshInstance3D).get_aabb()
			many.append([k, String(look.get_path_to(q)), mm.instance_count, [one.x, one.y, one.z], [all.position.x, all.position.y, all.position.z, all.size.x, all.size.y, all.size.z]])
	var square := box
	if look.has_meta("gate_box"):      # (its own square, as xanadu_open.gd station_keep_rects has it)
		var g: Vector4 = look.get_meta("gate_box")
		var a := inv * look.global_transform * Vector3(g.x, 0.0, g.y)
		square = Rect2(Vector2(a.x, a.z), Vector2.ZERO)
		for c: Vector2 in [Vector2(g.z, g.y), Vector2(g.z, g.w), Vector2(g.x, g.w)]:
			var b := inv * look.global_transform * Vector3(c.x, 0.0, c.y)
			square = square.expand(Vector2(b.x, b.z))
		box = square if first else box      # (nothing but plants and stones in it)
		first = false
	if not first:
		looks.append({"name": name_, "box": box, "gate": look.has_meta("gate_box"),
			"square": [snappedf(square.position.x, 0.1), snappedf(square.position.y, 0.1), snappedf(square.end.x, 0.1), snappedf(square.end.y, 0.1)]})
