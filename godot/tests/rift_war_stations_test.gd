extends SceneTree
## Rift war stations (settlements/marches/RIFT-WAR-PROPS-SCOPE.md section 3.3, 2026-12-07): every station builds from its
## .glb with its pivots driven in the right modes, its colliders and sockets, steps without error, and the placed field guns
## stand in the Marches' forts and Strongwall on their floor (no wheel or trail shoe floating) and clear of every other
## collider; each post's barded cataphracts stand on their picket line, on the ground and clear of every collider.
##   godot --headless --path godot -s res://tests/rift_war_stations_test.gd

## sid: {pivot name: expected mode}
const STATIONS := {
	"xw_bronze_field_gun_carriage": {"Pivot_BarrelElevation": "lever_osc_x_tiny", "Pivot_Recoil": "slide_z", "Pivot_Rammer": "lever_osc_x"},
}
const SOCKETS := {"xw_bronze_field_gun_carriage": ["Socket_Limber", "Socket_Muzzle"]}
## the gun's three ground contacts (both tyres, the trail shoe) in its local frame
const GUN_FEET := [Vector3(-0.80, 0.0, 0.0), Vector3(0.80, 0.0, 0.0), Vector3(0.0, 0.0, -2.62)]
## how many guns each post carries: Strongwall three (the gorge wall's platform and the Qiblai Gate), the two watch forts one
const GUNS_PER_POST := {"march-west": 1, "march-south": 1, "strongwall": 3}
## the barded cataphracts on each post's picket line (xanadu_march_post.gd CATAPHRACTS)
const CATAPHRACTS_PER_POST := {"march-west": 4, "march-south": 4, "strongwall": 6}
## a horse's body in its root frame (fauna_rigged.glb's horse with the barding: 0.72 x 2.04 x 2.46 m), and its hooves
const HORSE_BOX := [Vector3(0.0, 1.15, 0.11), Vector3(0.62, 1.5, 2.3)]
const HOOVES := [Vector3(-0.2, 0.0, -0.85), Vector3(0.2, 0.0, -0.85), Vector3(-0.2, 0.0, 0.95), Vector3(0.2, 0.0, 0.95)]

var fails := 0
var frame := 0
var scene: Node3D = null
var posts: Array = []


func _check(ok: bool, msg: String) -> void:
	if not ok:
		fails += 1
		printerr("FAIL: ", msg)
	else:
		print("ok   ", msg)


func _initialize() -> void:
	for sid_v: Variant in STATIONS.keys():
		var sid := str(sid_v)
		var want: Dictionary = STATIONS[sid]
		_check(KratorHeroStationRig.STATION_SPECS.has(sid), "%s: in STATION_SPECS" % sid)
		var rig: Node3D = KratorHeroStationRig.make(sid)
		_check(rig != null, "%s: builds" % sid)
		if rig == null:
			continue
		root.add_child(rig)
		var n_piv := rig.find_children("Pivot_*", "Node3D", true, false).size()
		_check(n_piv == want.size(), "%s: %d pivots (want %d)" % [sid, n_piv, want.size()])
		var pivs: Array = rig.get("_pivots") as Array
		_check(pivs.size() == n_piv, "%s: rig drives %d of %d pivots" % [sid, pivs.size(), n_piv])
		for pv_v: Variant in pivs:
			var pv: Dictionary = pv_v
			var nm := str(pv["name"])
			_check(want.has(nm) and str(want[nm]) == str(pv["mode"]), "%s: %s drives as %s" % [sid, nm, str(pv["mode"])])
		for sk: String in SOCKETS.get(sid, []):
			_check(rig.find_child(sk, true, false) != null, "%s: has %s" % [sid, sk])
		var shapes := rig.find_children("*", "CollisionShape3D", true, false).size()
		_check(shapes >= 1, "%s: %d collision shapes" % [sid, shapes])
		_check(rig.find_children("*", "Label3D", true, false).is_empty(), "%s: no Label3D" % sid)
		# grounded: the lowest vertex of the drawn piece (every vertex, not the loose AABB) sits on its floor
		var lo := 1e9
		var lo_name := ""
		for mi_n: Node in rig.find_children("*", "MeshInstance3D", true, false):
			var mi := mi_n as MeshInstance3D
			if mi.mesh != null:
				var y := 1e9
				for si in range(mi.mesh.get_surface_count()):
					var verts: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
					for v: Vector3 in verts:
						y = minf(y, (_xf_to(rig, mi) * v).y)
				if y < lo:
					lo = y
					lo_name = str(rig.get_path_to(mi))
		_check(absf(lo) <= 0.01, "%s: grounded (lowest point %.3f m, %s)" % [sid, lo, lo_name])
		var moved := false
		for i in range(40):
			rig.call("step_station", 0.05)
		rig.call("trigger_interaction")
		for i in range(20):
			rig.call("step_station", 0.05)
		for pv_v: Variant in pivs:
			var pv: Dictionary = pv_v
			var n3 := pv["node"] as Node3D
			if n3.position.distance_to(pv["base_pos"] as Vector3) > 1e-4 or n3.rotation.distance_to(pv["base_rot"] as Vector3) > 1e-4:
				moved = true
		_check(moved, "%s: pivots move when worked" % sid)
		rig.free()
	_check(load("res://xanadu_march_post.gd") != null, "parses res://xanadu_march_post.gd")
	posts = GUNS_PER_POST.keys()
	scene = (load("res://xanadu_march_post.tscn") as PackedScene).instantiate() as Node3D
	scene.set("enable_crowd", false)
	root.add_child(scene)


func _xf_to(top: Node3D, n: Node3D) -> Transform3D:
	## n's transform in top's frame, composed by hand (in _initialize the root is not in the tree yet: no global_transform)
	var xf := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != top:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _floor_under(rig: Node3D, wp: Vector3) -> float:
	## the highest surface under wp (from 3 m above), skipping the gun itself: kit colliders or the terrain
	var own: Array[RID] = []
	for b: Node in rig.find_children("*", "CollisionObject3D", true, false):
		own.append((b as CollisionObject3D).get_rid())
	var q := PhysicsRayQueryParameters3D.create(wp + Vector3(0.0, 3.0, 0.0), wp + Vector3(0.0, -6.0, 0.0))
	q.exclude = own
	var hit: Dictionary = rig.get_world_3d().direct_space_state.intersect_ray(q)
	var ground: float = float(scene.call("height_at", wp.x, wp.z))
	if hit.is_empty():
		return ground
	return maxf(ground, (hit["position"] as Vector3).y)


func _check_post(key: String) -> void:
	var guns: Array = []
	for n: Node in scene.find_children("Station_*", "Node3D", true, false):
		if str(n.get("station_id")) == "xw_bronze_field_gun_carriage":
			guns.append(n)
	var want := int(GUNS_PER_POST[key])
	_check(guns.size() == want, "%s: %d field guns placed (want %d)" % [key, guns.size(), want])
	for g_v: Variant in guns:
		var rig := g_v as Node3D
		var xf := rig.global_transform
		var lo := 1e9
		var hi := -1e9
		for f: Vector3 in GUN_FEET:
			var wp := xf * f
			var d := _floor_under(rig, wp) - wp.y
			lo = minf(lo, d)
			hi = maxf(hi, d)
		# d < 0: the floor is below the wheel (it floats); d > 0: the wheel is sunk into the floor
		_check(lo >= -0.06 and hi <= 0.12, "%s: %s on its floor (floor-to-feet %.2f .. %.2f m)" % [key, rig.name, lo, hi])
		var own: Array[RID] = []
		for b: Node in rig.find_children("*", "CollisionObject3D", true, false):
			own.append((b as CollisionObject3D).get_rid())
		var q := PhysicsShapeQueryParameters3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.9, 1.2, 3.6)
		q.shape = bs
		q.transform = Transform3D(xf.basis, xf * Vector3(0.0, 1.0, -0.9))
		q.exclude = own
		q.collide_with_areas = false
		var hits: Array = rig.get_world_3d().direct_space_state.intersect_shape(q, 16)
		var names: Array = []
		for h_v: Variant in hits:
			var co: Object = (h_v as Dictionary).get("collider")
			names.append(str((co as Node).name) if co is Node else "?")
		_check(hits.is_empty(), "%s: %s clear of other colliders %s" % [key, rig.name, str(names)])
	_check_cataphracts(key)


func _check_cataphracts(key: String) -> void:
	var horses: Array = scene.find_children("Cataphract_*", "Node3D", true, false)
	var want := int(CATAPHRACTS_PER_POST[key])
	_check(horses.size() == want, "%s: %d barded cataphracts on the picket line (want %d)" % [key, horses.size(), want])
	var ss := scene.get_world_3d().direct_space_state
	var prev: Array = []
	for h_v: Variant in horses:
		var h := h_v as Node3D
		var slot := h.find_child("Slot_Tack_XanaduCataphract", true, false) as Node3D
		var others := 0
		for n: Node in h.find_children("Slot_*", "Node3D", true, false):
			if n != slot and (n as Node3D).visible:
				others += 1
		_check(slot != null and slot.is_visible_in_tree() and others == 0, "%s: %s wears the cataphract's barding, and only it" % [key, h.name])
		var xf := h.global_transform
		var lo := 1e9
		var hi := -1e9
		for f: Vector3 in HOOVES:
			var wp := xf * f
			var d := float(scene.call("height_at", wp.x, wp.z)) - wp.y
			lo = minf(lo, d)
			hi = maxf(hi, d)
		_check(lo >= -0.05 and hi <= 0.10, "%s: %s stands on the ground (ground-to-hooves %.2f .. %.2f m)" % [key, h.name, lo, hi])
		var q := PhysicsShapeQueryParameters3D.new()
		var bs := BoxShape3D.new()
		bs.size = HORSE_BOX[1] as Vector3
		q.shape = bs
		q.transform = Transform3D(xf.basis, xf * (HORSE_BOX[0] as Vector3))
		q.collide_with_areas = false
		var hits: Array = ss.intersect_shape(q, 8)
		var names: Array = []
		for hh: Variant in hits:
			var co: Object = (hh as Dictionary).get("collider")
			names.append(str((co as Node).name) if co is Node else "?")
		_check(hits.is_empty(), "%s: %s clear of every collider %s" % [key, h.name, str(names)])
		for p_v: Variant in prev:
			var pp := p_v as Vector3
			_check(Vector2(pp.x - xf.origin.x, pp.z - xf.origin.z).length() >= 1.4, "%s: %s keeps its room on the line" % [key, h.name])
		prev.append(xf.origin)
	var line := scene.find_child("CataphractPicketLine", true, false)
	_check(line != null and line.find_child("PicketRope", true, false) != null and line.find_children("PicketPost*", "", true, false).size() == 2,
		"%s: the picket line has its two posts and its rope" % key)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if posts.is_empty():
		return false
	if frame == 6:
		scene.call("load_post", str(posts[0]))
		return false
	if frame < 12:
		return false
	_check_post(str(posts[0]))
	posts.pop_front()
	frame = 0
	if posts.is_empty():
		print("RIFT_WAR_STATIONS ", "PASS" if fails == 0 else "FAIL (%d)" % fails)
		quit(1 if fails > 0 else 0)
		return true
	return false
