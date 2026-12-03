extends SceneTree
## The plateau kits' headless test (biomes/ehighlands/PLAN-PLATEAU.md G2): every Guari and Hill Talei builder
## (guari/gu_arch.gd, hill_talei/ht_arch.gd, on krator/kbuild.gd) drawn on a sloping test ground, then checked:
##   built        meshes and a body with volumetric shapes (no trimesh), no Label3D anywhere (rule 4: no English in the world)
##   winding      every emitted triangle's front face is clockwise against its normal (rule 3)
##   seated       the footing reaches the lowest ground under the piece (nothing floats) and the floor stands on the highest
##                ground at its centre (nothing buried)
##   walkable     a capsule walker (esper.gd's: r 0.36, 1.74 m, move_and_slide) climbs the huaca's ramps to its top and the
##                shrine, and walks in at the door of every house, the hall, the baserri, the nuraghe, the txabola, the
##                sanctuary's cella, the forge and a rock-cut tomb
##   & <godot> --headless --path godot --script res://tests/plateau_kit_test.gd
## Every check prints PASS or FAIL; any FAIL exits 1.

const GuArch := preload("res://guari/gu_arch.gd")
const GuMaterials := preload("res://guari/gu_materials.gd")
const HtArch := preload("res://hill_talei/ht_arch.gd")
const HtMaterials := preload("res://hill_talei/ht_materials.gd")

const HALF := 260
var world: Node3D = null
var pieces: Array = []          # [kind, root, kit]
var walker: CharacterBody3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


## the test ground: a 3.5 % fall to -x, 2 % to +z, and a swell of 0.6 m over 140 m
static func gh(x: float, z: float) -> float:
	return 0.035 * x - 0.02 * z + 0.6 * sin(x * 0.045) * cos(z * 0.038)


func _initialize() -> void:
	var repo := ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	world = Node3D.new()
	world.name = "World"
	root.add_child(world)
	# the ground's body: a heightfield at 1 m
	var hm := HeightMapShape3D.new()
	var n := 2 * HALF + 1
	hm.map_width = n
	hm.map_depth = n
	var data := PackedFloat32Array()
	data.resize(n * n)
	for j in range(n):
		for i in range(n):
			data[j * n + i] = gh(float(i - HALF), float(j - HALF))
	hm.map_data = data
	var gb := StaticBody3D.new()
	gb.name = "Ground"
	var gc := CollisionShape3D.new()
	gc.shape = hm
	gb.add_child(gc)
	world.add_child(gb)
	var ground := func(x: float, z: float) -> float: return gh(x, z)
	var t0 := Time.get_ticks_msec()
	var gm: Dictionary = GuMaterials.new().build(repo)
	var hmats: Dictionary = HtMaterials.new().build(repo)
	print("materials in ", Time.get_ticks_msec() - t0, " ms")
	ok("the Guari kit's materials are built", gm.has("lime_white") and gm.has("frieze_wave") and gm.has("water"), str(gm.size()))
	ok("the Hill Talei kit's materials are built", hmats.has("timber_red") and hmats.has("cyclopean") and hmats.has("water"), str(hmats.size()))
	var specs := [
		["gu", "platform", {"panel": "qori apu"}], ["gu", "house", {}], ["gu", "hall", {}], ["gu", "terraces", {}], ["gu", "canal", {}],
		["ht", "baserri", {"name": "uintara"}], ["ht", "nuraghe", {}], ["ht", "nuraghe", {"ruined": true}], ["ht", "txabola", {}],
		["ht", "sanctuary", {}], ["ht", "forge", {}], ["ht", "tombs", {}], ["ht", "circle", {}],
	]
	var t1 := Time.get_ticks_msec()
	for i in range(specs.size()):
		var S: Array = specs[i]
		var rec: Dictionary = (S[2] as Dictionary).duplicate()
		rec["x"] = (float(i % 4) - 1.5) * 110.0
		rec["z"] = (float(i / 4) - 1.5) * 110.0
		rec["yaw"] = 0.45 * float(i)
		var r: Node3D = GuArch.build(S[1], rec, gm, world, ground) if S[0] == "gu" else HtArch.build(S[1], rec, hmats, world, ground)
		pieces.append([str(S[1]) + (" (ruined)" if rec.get("ruined", false) else ""), r, S[0]])
	print("13 pieces in ", Time.get_ticks_msec() - t1, " ms")


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_static()
		_walks = _walk_list()
		_next_walk()
	if frame > 3 and _wi < _walks.size():
		_step_walk(_dt)
	if frame > 3 and _wi >= _walks.size():
		_finish()
		return true
	if frame > 40000:
		ok("the walks finish", false, "frame budget")
		_finish()
		return true
	return false


# ------------------------------------------------------------------------------------------------------------ static checks
func _check_static() -> void:
	var labels := _count_class(world, "Label3D")
	ok("no Label3D in the kits' pieces", labels == 0, str(labels))
	for P: Array in pieces:
		var nm: String = P[0]
		var r: Node3D = P[1]
		if r == null:
			ok(nm + " is built", false)
			continue
		var st: Dictionary = r.get_meta("stats", {})
		var meshes := 0
		var bad := 0
		var tris := 0
		var lo := INF
		for c: Node in r.find_children("*", "MeshInstance3D", true, false):
			var mi := c as MeshInstance3D
			if not (mi.mesh is ArrayMesh):
				continue
			meshes += 1
			var a: Array = (mi.mesh as ArrayMesh).surface_get_arrays(0)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			var xf := mi.global_transform
			for k in range(0, v.size(), 3):
				tris += 1
				var nm3 := nn[k] + nn[k + 1] + nn[k + 2]
				if (v[k + 1] - v[k]).cross(v[k + 2] - v[k]).dot(nm3) > 1e-9:
					bad += 1
				lo = minf(lo, (xf * v[k]).y)
		var body := r.get_node_or_null("Body") as StaticBody3D
		var shapes := 0
		var trimesh := 0
		if body != null:
			for cs: Node in body.get_children():
				if cs is CollisionShape3D:
					shapes += 1
					if (cs as CollisionShape3D).shape is ConcavePolygonShape3D:
						trimesh += 1
		ok("%s is built: meshes, a body of volumetric shapes" % nm, meshes > 0 and shapes > 0 and trimesh == 0,
			"%d meshes, %d tris, %d shapes, %d trimesh, %d turned by the winding check" % [meshes, tris, shapes, trimesh, int(st.get("inverted", 0))])
		ok("%s: every face clockwise against its normal" % nm, bad == 0, "%d of %d" % [bad, tris])
		var bare: Array = []
		for c2: Node in r.find_children("*", "MeshInstance3D", true, false):
			var m3 := c2 as MeshInstance3D
			if m3.material_override == null and (m3.mesh == null or m3.mesh.surface_get_material(0) == null):
				bare.append(str(m3.name))
		ok("%s: every surface has its kit's material" % nm, bare.is_empty(), ", ".join(bare))
		# seated: the lowest ground under the keep-out box (5 x 5) against the mesh's lowest point; the floor over the centre
		var ko: Array = r.get_meta("keep_out", [])
		if ko.size() == 5:
			var span := KBuildRef.ground_span(func(x: float, z: float) -> float: return gh(x, z), float(ko[0]), float(ko[1]), float(ko[4]), float(ko[2]) * 0.8, float(ko[3]) * 0.8)
			ok("%s: the footing reaches the lowest ground under it (nothing floats)" % nm, lo <= span.x + 0.05, "mesh low %.2f, ground low %.2f" % [lo, span.x])
		var floored := not (nm in ["terraces", "canal", "circle"])
		if floored:
			var gc := gh(r.global_position.x, r.global_position.z)
			ok("%s: its floor stands over the ground at its centre (nothing buried)" % nm, r.global_position.y >= gc - 0.01, "floor %.2f, ground %.2f" % [r.global_position.y, gc])


const KBuildRef := preload("res://krator/kbuild.gd")


func _count_class(n: Node, cls: String) -> int:
	var c := 1 if n.is_class(cls) else 0
	for ch: Node in n.get_children():
		c += _count_class(ch, cls)
	return c


# ------------------------------------------------------------------------------------------------------------ the walks
var _walks: Array = []          # {name, pts: Array[Vector3 world], min_y}
var _wi := -1
var _pi := 0
var _wf := 0
var _vy := 0.0
var _best := INF
var _since_best := 0


func _piece(kind: String) -> Node3D:
	for P: Array in pieces:
		if P[0] == kind:
			return P[1]
	return null


func _walk_list() -> Array:
	var L := {
		"house": [Vector2(-1.1, 12.6), Vector2(-1.1, 3.4), Vector2(-1.1, 0.0)],
		"hall": [Vector2(0.0, 18.6), Vector2(0.0, 6.0), Vector2(0.0, 0.0)],
		"baserri": [Vector2(18.0, 0.0), Vector2(7.8, 0.0), Vector2(0.0, 0.0)],
		"nuraghe": [Vector2(0.0, 17.2), Vector2(0.0, 8.0), Vector2(0.0, 2.0), Vector2(0.0, 0.0)],
		"txabola": [Vector2(0.0, 11.0), Vector2(0.0, 3.4), Vector2(0.0, 0.0)],
		"forge": [Vector2(-1.3, 13.5), Vector2(-1.3, 4.3), Vector2(-1.3, 0.0)],
		"tombs": [Vector2(0.0, 15.0), Vector2(0.0, 5.6), Vector2(0.0, 1.9)],
	}
	var out := []
	var plat := _piece("platform")
	if plat != null:
		out.append({"name": "the walker climbs the huaca's ramps to its top and into the shrine", "pts": _to_world(plat, plat.get_meta("climb")), "min_y": float(plat.get_meta("top_y")) - 0.3})
	var san := _piece("sanctuary")
	if san != null:
		out.append({"name": "the walker climbs the sanctuary's stair, crosses the porch and enters the cella", "pts": _to_world(san, san.get_meta("walk")), "min_y": san.global_position.y + 1.3})
	for k: String in L.keys():
		var r := _piece(k)
		if r != null:
			out.append({"name": "the walker walks in at the %s's door" % k, "pts": _to_world(r, L[k]), "min_y": r.global_position.y - 0.3})
	return out


func _to_world(r: Node3D, pts: Array) -> Array:
	var out := []
	for p: Vector2 in pts:
		out.append(r.global_transform * Vector3(p.x, 0.0, p.y))
	return out


func _next_walk() -> void:
	_wi += 1
	if _wi >= _walks.size():
		return
	if walker == null:
		walker = CharacterBody3D.new()
		walker.name = "Walker"
		walker.floor_max_angle = deg_to_rad(54.0)
		walker.floor_snap_length = 0.55
		walker.floor_constant_speed = true
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.36
		cap.height = 1.74
		col.shape = cap
		col.position = Vector3(0.0, 0.87, 0.0)
		walker.add_child(col)
		world.add_child(walker)
	var p0: Vector3 = (_walks[_wi] as Dictionary)["pts"][0]
	walker.global_position = Vector3(p0.x, gh(p0.x, p0.z) + 0.3, p0.z)
	walker.velocity = Vector3.ZERO
	_vy = 0.0
	_pi = 1
	_wf = 0
	_best = INF
	_since_best = 0


func _step_walk(dt: float) -> void:
	var W: Dictionary = _walks[_wi]
	var pts: Array = W["pts"]
	_wf += 1
	var tgt: Vector3 = pts[_pi]
	var p := walker.global_position
	var d2 := Vector2(tgt.x - p.x, tgt.z - p.z)
	var dist := d2.length()
	if dist < 0.6:
		_pi += 1
		_best = INF
		_since_best = 0
		if _pi >= pts.size():
			ok(str(W["name"]), p.y >= float(W["min_y"]), "%d frames, reached y %.2f (wanted %.2f)" % [_wf, p.y, float(W["min_y"])])
			_next_walk()
		return
	if dist < _best - 0.05:
		_best = dist
		_since_best = 0
	else:
		_since_best += 1
	if _since_best > 240:
		var hit := ""
		for ci in range(walker.get_slide_collision_count()):
			var kc := walker.get_slide_collision(ci)
			var cn := kc.get_collider() as Node
			hit += " | %s at %s n %s" % [str(cn.get_parent().name) if cn != null and cn.get_parent() != null else "?", str(kc.get_position()), str(kc.get_normal())]
		ok(str(W["name"]), false, "stuck at %s (waypoint %d of %d, %s)%s" % [str(p), _pi, pts.size() - 1, str(tgt), hit])
		_next_walk()
		return
	var dir := d2 / dist
	_vy = 0.0 if walker.is_on_floor() else _vy - 9.8 * dt
	walker.velocity = Vector3(dir.x * 4.0, _vy, dir.y * 4.0)
	walker.move_and_slide()


func _finish() -> void:
	print("plateau_kit_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
