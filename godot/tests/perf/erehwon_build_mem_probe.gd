extends SceneTree
## Erehwon City build: memory, time and node cost of each phase (headless; CPU-side memory only, the GPU's is not counted):
##   godot --headless --path godot --script res://tests/perf/erehwon_build_mem_probe.gd
const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")

var _m0 := 0.0
var _t0 := 0
var holder: Node3D


func _mb() -> float:
	return Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0


func _count(n: Node) -> Dictionary:
	var c := {"nodes": 0, "mi": 0, "mmi": 0, "shapes": 0, "lights": 0}
	var st: Array = [n]
	while not st.is_empty():
		var x: Node = st.pop_back()
		c["nodes"] += 1
		if x is MultiMeshInstance3D:
			c["mmi"] += 1
		elif x is MeshInstance3D:
			c["mi"] += 1
		elif x is CollisionShape3D:
			c["shapes"] += 1
		elif x is Light3D:
			c["lights"] += 1
		for ch: Node in x.get_children():
			st.append(ch)
	return c


func _mark(label: String, node: Node = null) -> void:
	var m := _mb()
	var line := "%-26s +%7.1f MB (total %7.1f MB)  %6d ms" % [label, m - _m0, m, Time.get_ticks_msec() - _t0]
	if node != null:
		line += "  " + JSON.stringify(_count(node))
	print(line)
	_m0 = m
	_t0 = Time.get_ticks_msec()


func _initialize() -> void:
	holder = Node3D.new()
	root.add_child(holder)
	_m0 = _mb()
	_t0 = Time.get_ticks_msec()
	print("start: %.1f MB" % _m0)
	var T := XaErehwonCityTown.new()
	T.load_data()
	_mark("load_data")
	if OS.get_cmdline_user_args().has("--shared"):
		XsLakeTownBuild.set_shared_city(XsLakeTownBuild.kit_dir(), T.all_proto_lots())
	var city: KratorMultikitCity = T.new_city()
	_mark("kits (new_city)")
	print("   keep_arrays=%s protos indexed: %d  prune: %s" % [str(city.keep_arrays), city.protos.size(), JSON.stringify(city.prune_stats)])
	var surf_n := 0
	var vtx := 0
	for p_v: Variant in city.protos.values():
		for s_v: Variant in ((p_v as Dictionary)["surfaces"] as Array):
			surf_n += 1
			var arr: Array = (s_v as Dictionary)["arrays"]
			if arr.size() > Mesh.ARRAY_VERTEX and arr[Mesh.ARRAY_VERTEX] is PackedVector3Array:
				vtx += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	print("   surfaces: %d  vertices held CPU-side: %d" % [surf_n, vtx])
	var sp := T.split_lots()
	var bldg: Array = sp["buildings"]
	var h_fn := Callable(T, "height_at")
	var n_plan := Node3D.new()
	holder.add_child(n_plan)
	var plan := city.build_plan({"lots": bldg}, {})
	n_plan.add_child(plan)
	_mark("build_plan (buildings)", plan)
	var rep: Dictionary = plan.get_meta("report", {})
	print("   report: lit=%d fixtures=%d doors=%d mm_nodes=%d" % [int(rep.get("lit_buildings", 0)), int(rep.get("light_fixtures", 0)), int(rep.get("doors", 0)), int(rep.get("multimesh_nodes", 0))])
	var doors_n := plan.get_node_or_null("Doors")
	if doors_n != null:
		print("   Doors subtree: %s" % JSON.stringify(_count(doors_n)))
		var drig: Dictionary = plan.get_meta("door_rig", {})
		if bool(drig.get("lazy", false)):
			var nst := KratorKitDoors.stream(drig, Vector3(0, 30, 200), 60.0)
			_mark("doors streamed near centre (%d)" % nst, doors_n)
	var lights_n := plan.get_node_or_null("Lights")
	if lights_n != null:
		print("   Lights subtree: %s" % JSON.stringify(_count(lights_n)))
		var lrig: Dictionary = plan.get_meta("lighting_rig", {})
		if bool(lrig.get("lazy", false)):
			var ur := KratorKitLighting.update_rig(lrig, Vector3(0, 30, 200), -0.3, "auto", 0.0)
			_mark("lights materialized near centre %s" % JSON.stringify(ur), lights_n)
	var body := StaticBody3D.new()
	holder.add_child(body)
	var nhol := 0
	for L_v: Variant in bldg:
		if XaRooms.add_colliders(L_v, body) > 0:
			nhol += 1
	_mark("hollow colliders (%d lots)" % nhol, body)
	var recs: Array = []
	for L_v: Variant in bldg:
		var Lf: Dictionary = L_v
		if bool(Lf.get("bridge", false)) or bool(Lf.get("gate", false)) or bool(Lf.get("garden", false)) or bool(Lf.get("walk_through", false)):
			continue
		recs.append_array(XaFurnish.plan_lot(Lf)["records"])
	_mark("furniture plan (%d pieces)" % recs.size())
	var fz := XaFurnish.new()
	var fn := Node3D.new()
	holder.add_child(fn)
	fz.draw(fn, recs, "TownFurniture", false, 58.0)
	_mark("furniture draw", fn)
	var g_par := Node3D.new()
	holder.add_child(g_par)
	T.call("_build_garden_tiles", g_par, sp["gardens"], city, h_fn)
	_mark("gardens", g_par)
	var s_par := Node3D.new()
	holder.add_child(s_par)
	T.call("_build_stations", s_par, h_fn)
	_mark("hero stations", s_par)
	var sp_par := Node3D.new()
	holder.add_child(sp_par)
	T.call("_build_setpieces", sp_par, h_fn)
	_mark("setpieces", sp_par)
	var w_par := Node3D.new()
	holder.add_child(w_par)
	XsLakeTownBuild.build_ways(w_par, T.laid.get("ways", []), h_fn, bldg)
	_mark("ways", w_par)
	print("total nodes under holder: %s" % JSON.stringify(_count(holder)))
	print("texture share: %s" % JSON.stringify(load("res://krator/glb_tex_share.gd").stats))
	quit(0)
