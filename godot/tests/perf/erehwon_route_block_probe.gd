extends SceneTree
## Probe: what colliders block the Erehwon walk routes (Walk 2 / 5 / 7 / 1c) after the terrace rework
##   & godot --headless --path godot --script res://tests/perf/erehwon_route_block_probe.gd

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaErehwonCityMount := preload("res://xanadu/xa_erehwon_city_mount.gd")

var region: RefCounted = null
var anchor: Node3D = null
var er_mount: RefCounted = null
var tick := 0
var done := false


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	region.call("load_data")
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	root.add_child(anchor)
	var tr := Node3D.new()
	anchor.add_child(tr)
	var wr := Node3D.new()
	anchor.add_child(wr)
	region.set("anchor", anchor)
	region.call("build", tr, wr)
	region.call("carve_rivers")
	var table: Array = []
	var Tdoc: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	for r_v: Variant in (Tdoc["towns"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		var p: Vector2 = region.call("drawn_point", str(r["id"]))
		if p.x == INF:
			continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		table.append(r)
	er_mount = XaErehwonCityMount.new()
	er_mount.call("setup", region, anchor, table)
	var ec: Dictionary = er_mount.get("cut_record")
	region.call("set_town_cuts", [ec] if not ec.is_empty() else [])


func _step(w: CharacterBody3D, state: Dictionary, target_glob: Vector3) -> void:
	var dt := 1.0 / 60.0
	var to_t := Vector3(target_glob.x - w.global_position.x, 0.0, target_glob.z - w.global_position.z)
	var wish := to_t.normalized() if to_t.length_squared() > 1e-4 else Vector3.ZERO
	var vel_y := float(state["vel_y"])
	if w.is_on_floor():
		vel_y = -0.5
	else:
		vel_y = maxf(vel_y - 20.0 * dt, -42.0)
	var horiz := wish * 6.0 * dt
	if w.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc: KinematicCollision3D = w.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf: Transform3D = w.global_transform.translated(Vector3(0.0, 0.65, 0.0))
			if not w.test_move(up_xf, horiz):
				w.global_position.y += 0.42
				state["ups"] = int(state.get("ups", 0)) + 1
	w.velocity = Vector3(wish.x * 6.0, vel_y, wish.z * 6.0)
	w.move_and_slide()
	state["vel_y"] = vel_y


func _path_of(o: Object) -> String:
	if o is Node:
		var n := o as Node
		var s := str(n.name)
		var p := n.get_parent()
		var k := 0
		while p != null and k < 4:
			s = str(p.name) + "/" + s
			p = p.get_parent()
			k += 1
		return s
	return str(o)


func _physics_process(_dt: float) -> bool:
	tick += 1
	if done or tick < 5:
		return false
	done = true
	_probe()
	return false


func _probe() -> void:
	region.call("rebase_to", 0.0, 200.0)
	er_mount.call("mount_now")
	var er_xf: Transform3D = er_mount.get("xf")
	await physics_frame
	await physics_frame
	var space := anchor.get_world_3d().direct_space_state
	for R_v: Variant in [[[185, 120], [214, 120]], [[-150, 140], [-150, 171.3]]]:
		var R: Array = R_v
		var a: Array = R[0]
		var b: Array = R[1]
		var sa := er_xf * Vector3(float(a[0]), 0.0, float(a[1]))
		var sb := er_xf * Vector3(float(b[0]), 0.0, float(b[1]))
		region.call("collide_now", Vector3(sa.x, 0.0, sa.z))
		await physics_frame
		await physics_frame
		var ga := anchor.to_global(Vector3(sa.x, float(region.call("height_at", sa.x, sa.z)), sa.z))
		var gb := anchor.to_global(Vector3(sb.x, float(region.call("height_at", sb.x, sb.z)), sb.z))
		var rq := PhysicsRayQueryParameters3D.create(ga + Vector3(0, 12, 0), ga - Vector3(0, 12, 0))
		var rh := space.intersect_ray(rq)
		var y0 := float((rh["position"] as Vector3).y) if not rh.is_empty() else ga.y
		print("PROBE start ", a, " ground=", ga.y, " ray=", (str(anchor.to_local(rh["position"]).y) + " " + _path_of(rh["collider"])) if not rh.is_empty() else "MISS")
		var w := CharacterBody3D.new()
		w.collision_layer = 0
		w.collision_mask = 1
		w.floor_max_angle = deg_to_rad(54.0)
		w.floor_snap_length = 0.55
		var col := CollisionShape3D.new()
		var cap2 := CapsuleShape3D.new()
		cap2.radius = 0.36
		cap2.height = 1.74
		col.shape = cap2
		col.position = Vector3(0.0, 0.87, 0.0)
		w.add_child(col)
		root.add_child(w)
		w.global_position = Vector3(ga.x, y0 + 0.22, ga.z)
		w.floor_constant_speed = true
		var st := {"vel_y": 0.0}
		for _s in range(14):
			_step(w, st, w.global_position)
		var tk := 0
		for f in range(40):
			await physics_frame
			for _sub in range(14):
				_step(w, st, gb)
				tk += 1
			var lp := anchor.to_local(w.global_position)
			var cols: Array = []
			for c in range(w.get_slide_collision_count()):
				var kc := w.get_slide_collision(c)
				cols.append("%s n=%s" % [_path_of(kc.get_collider()).get_file(), str(kc.get_normal().snapped(Vector3(0.01, 0.01, 0.01)))])
			print("PROBE   tk=%d pos=%s ground=%.2f floor=%s ups=%d cols=%s" % [tk, str(lp.snapped(Vector3(0.01, 0.01, 0.01))), float(region.call("height_at", lp.x, lp.z)), str(w.is_on_floor()), int(st.get("ups", 0)), str(cols)])
		w.free()
	print("PROBE DONE")
	quit(0)
