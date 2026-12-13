extends SceneTree
## Erehwon frame-cost attribution probe (GPU, RTX lane, vsync off):
##   python tools/harness.py lock --lane rtx -- <godot> --resolution 1920x1080 --path godot --script res://tests/perf/erehwon_frame_probe.gd -- --drawn
## Boots Greater Xanadu at its default spawn (just south of Erehwon's seat, walk mode), waits for the ground, the plants, the
## sward and every settlement mount round the eye to settle, measures a baseline, then hides one subsystem at a time and
## measures again so each one's share of the frame is the difference. Also times the per-frame scripted passes directly.

const WARM := 20
const MEASURE := 120

var scene: Node3D = null
var phase := "boot"
var frames := 0
var times: Array = []
var t_prev := 0
var results: Array = []
var exps: Array = []
var exp_i := -1
var settle_t0 := 0
var hidden: Array = []
var _last_tl := -1


## every 5 s while booting: memory, frame time and each mount's state (which is building, what is mounted)
func _timeline(el: int) -> void:
	var m := {}
	for m_name: String in ["erehwon_mount", "lake_towns", "south_sites_mount", "pher_mount", "thalaba_mount", "caves_of_ice_mount"]:
		var mo: Variant = scene.get(m_name)
		if mo == null:
			continue
		var o := mo as Object
		var st := "busy" if int(o.get("_task")) >= 0 else "idle"
		var mounted := 0
		if o.get("towns") is Array:
			for T_v: Variant in (o.get("towns") as Array):
				if (T_v as Dictionary).get("node") != null:
					mounted += 1
		elif o.get("sites") is Array:
			for S_v: Variant in (o.get("sites") as Array):
				if (S_v as Dictionary).get("node") != null:
					mounted += 1
		elif o.get("node") != null:
			mounted = 1
		var job: Dictionary = o.get("_job") if o.get("_job") is Dictionary else {}
		m[m_name.trim_suffix("_mount")] = "%s%s m%d" % [st, "(warm)" if job.has("warm") else "", mounted]
	var sc: KratorMultikitCity = load("res://xsphere/xs_lake_town_build.gd").shared_city()
	print("t=%3ds  heap %5.0f MB  vram %5.0f MB  frame %5.1f ms  kits %s  %s" % [el, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		str(sc.loaded_kits.keys()) if sc != null else "-", JSON.stringify(m)])


func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	settle_t0 = Time.get_ticks_msec()


func _busy() -> bool:
	for m_name: String in ["lake_towns", "pher_mount", "thalaba_mount", "erehwon_mount", "caves_of_ice_mount", "south_sites_mount"]:
		var m: Variant = scene.get(m_name)
		if m != null and int((m as Object).get("_task")) >= 0:
			return true
	var fl: Object = scene.get("flora")
	if fl != null and bool(fl.call("stale")):
		return true
	var gr: Object = scene.get("grass")
	if gr != null and int(gr.get("_task_id")) >= 0:
		return true
	var region: Object = scene.get("region")
	return region == null or not bool(region.call("is_settled"))


func _anchor() -> Node3D:
	return scene.get("anchor") as Node3D


func _collect(pred: Callable) -> Array:
	var out: Array = []
	var stack: Array = [_anchor()]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null:
			continue
		if pred.call(n):
			out.append(n)
			continue
		for c: Node in n.get_children():
			stack.append(c)
	return out


func _census() -> Dictionary:
	var c := {"mmi": 0, "mmi_instances": 0, "mi": 0, "shapes": 0, "static_bodies": 0, "omni": 0, "omni_shadow": 0, "spot": 0,
		"omni_visible": 0, "door_rigs": 0, "doors": 0, "nodes": 0}
	var stack: Array = [scene]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		c["nodes"] += 1
		if n is MultiMeshInstance3D:
			c["mmi"] += 1
			var mm := (n as MultiMeshInstance3D).multimesh
			if mm != null:
				c["mmi_instances"] += mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		elif n is MeshInstance3D:
			c["mi"] += 1
		elif n is CollisionShape3D:
			c["shapes"] += 1
		elif n is StaticBody3D:
			c["static_bodies"] += 1
		elif n is OmniLight3D:
			c["omni"] += 1
			if (n as OmniLight3D).shadow_enabled:
				c["omni_shadow"] += 1
			if (n as OmniLight3D).is_visible_in_tree():
				c["omni_visible"] += 1
		elif n is SpotLight3D:
			c["spot"] += 1
		if n.has_meta("door_rig"):
			c["door_rigs"] += 1
			c["doors"] += ((n.get_meta("door_rig") as Dictionary).get("doors", []) as Array).size()
		for ch: Node in n.get_children():
			stack.append(ch)
	return c


func _timed_passes() -> Dictionary:
	var d := {}
	var t0 := Time.get_ticks_usec()
	var roots: Array = scene.call("_active_city_roots")
	d["us_active_city_roots"] = Time.get_ticks_usec() - t0
	d["n_city_roots"] = roots.size()
	var cam: Camera3D = scene.get("cam")
	t0 = Time.get_ticks_usec()
	for cr_v: Variant in roots:
		KratorMultikitCity.update_doors(cr_v as Node3D, 0.016)
	d["us_update_doors"] = Time.get_ticks_usec() - t0
	t0 = Time.get_ticks_usec()
	for cr_v: Variant in roots:
		KratorMultikitCity.update_lighting(cr_v as Node3D, cam.global_position, 0.6, "auto", Time.get_ticks_msec() / 1000.0)
	d["us_update_lighting_all"] = Time.get_ticks_usec() - t0
	var lods: Object = scene.get("town_lods")
	if lods != null:
		t0 = Time.get_ticks_usec()
		lods.call("update", cam.global_position, 0.016)
		d["us_town_lods"] = Time.get_ticks_usec() - t0
	t0 = Time.get_ticks_usec()
	for cr_v: Variant in roots:
		KratorMultikitCity.update_lighting(cr_v as Node3D, cam.global_position, 0.6, "auto", Time.get_ticks_msec() / 1000.0)
	d["us_update_lighting_again"] = Time.get_ticks_usec() - t0
	return d


func _per_settlement() -> Dictionary:
	var out := {}
	var cam: Camera3D = scene.get("cam")
	for top: Node in _anchor().get_children():
		if not (top is Node3D):
			continue
		var c := {"mmi": 0, "mi": 0, "shapes": 0, "furn_mmi": 0, "door_nodes": 0, "dist": snappedf(((top as Node3D).global_position - cam.global_position).length(), 1.0)}
		var stack: Array = [top]
		var total := 0
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			total += 1
			if n is MultiMeshInstance3D:
				c["mmi"] += 1
				if str(n.get_parent().name).ends_with("Furniture"):
					c["furn_mmi"] += 1
			elif n is MeshInstance3D:
				c["mi"] += 1
			elif n is CollisionShape3D:
				c["shapes"] += 1
			if str(n.name).begins_with("Door_"):
				c["door_nodes"] += 1
			for ch: Node in n.get_children():
				stack.append(ch)
		c["nodes"] = total
		if total > 50:
			out[str(top.name)] = c
	return out


func _make_exps() -> void:
	exps = [
		["baseline", func() -> Array: return []],
		["no_furniture", func() -> Array: return _collect(func(n: Node) -> bool: return n is Node3D and (str(n.name) == "TownFurniture" or str(n.name) == "XaFurniture"))],
		["no_grass", func() -> Array: return [scene.get("grass")] if scene.get("grass") != null else []],
		["no_flora", func() -> Array: return [scene.get("flora")] if scene.get("flora") != null else []],
		["no_town_lods", func() -> Array: return _collect(func(n: Node) -> bool: return n is Node3D and str(n.name).begins_with("BakedTownLOD"))],
		["no_buildings", func() -> Array: return _collect(func(n: Node) -> bool: return n is Node3D and str(n.name) == "Buildings")],
		["no_lights", func() -> Array: return _collect(func(n: Node) -> bool: return n is Light3D and not (n is DirectionalLight3D))],
		# the lights split: the window and doorway AreaLight3D portals (KitLighting) apart from the omni and spot fixtures
		["no_area_lights", func() -> Array: return _collect(func(n: Node) -> bool: return n is AreaLight3D)],
		["no_omni_spot", func() -> Array: return _collect(func(n: Node) -> bool: return n is OmniLight3D or n is SpotLight3D)],
		["no_interior_probes", func() -> Array: return _collect(func(n: Node) -> bool: return n is ReflectionProbe)],
		["no_settlements", func() -> Array: return _collect(func(n: Node) -> bool: return n is Node3D and (str(n.name).begins_with("LakeTown_") or str(n.name).begins_with("Erehwon") or str(n.name).begins_with("SouthSite") or str(n.name).begins_with("Pher") or str(n.name).begins_with("Thalaba") or str(n.name).begins_with("CavesOfIce")))],
		["baseline_again", func() -> Array: return []],
		["no_3d_render", func() -> Array: root.get_viewport().disable_3d = true; return []],
		["scripts_frozen", func() -> Array: scene.process_mode = Node.PROCESS_MODE_DISABLED; return []],
		["no_sun_shadows", func() -> Array: ((scene.get("sky") as Object).get("sun") as DirectionalLight3D).shadow_enabled = false; return []],
		["final_baseline", func() -> Array: return []],
	]


func _snap_perf() -> Dictionary:
	return {
		"process_ms": snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1),
		"physics_ms": snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.1),
		"render_cpu_ms": snappedf(RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()) + RenderingServer.get_frame_setup_time_cpu(), 0.1),
		"render_gpu_ms": snappedf(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()), 0.1),
		"draws": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		"prims": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		"objects_in_frame": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
		"phys_active": Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS),
		"phys_pairs": Performance.get_monitor(Performance.PHYSICS_3D_COLLISION_PAIRS),
		"phys_islands": Performance.get_monitor(Performance.PHYSICS_3D_ISLAND_COUNT),
		"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
		"node_count": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"mem_static_mb": snappedf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, 1.0),
		"vram_mb": snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 1.0),
		"vram_buf_mb": snappedf(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, 1.0),
	}


func _process(_dt: float) -> bool:
	frames += 1
	match phase:
		"boot":
			if scene.get("region") == null or frames < 10:
				return false
			var el := (Time.get_ticks_msec() - settle_t0) / 1000
			if el != _last_tl and el % 5 == 0:
				_last_tl = el
				_timeline(el)
			var em0: Object = scene.get("erehwon_mount")
			var er_up := em0 == null or em0.get("node") != null
			if (_busy() or not er_up) and Time.get_ticks_msec() - settle_t0 < 480000:
				return false
			print("settled in %d s  mem %s" % [(Time.get_ticks_msec() - settle_t0) / 1000, JSON.stringify(_snap_perf())])
			print("shared_city %s" % JSON.stringify((scene.get("metrics") as Dictionary).get("shared_city", {})))
			var em: Object = scene.get("erehwon_mount")
			print("erehwon mounted before force: %s" % str(em != null and em.get("node") != null))
			if em != null and em.get("node") == null:
				var tm := Time.get_ticks_msec()
				em.call("mount_now")
				print("forced erehwon mount_now in %d ms" % (Time.get_ticks_msec() - tm))
			phase = "settle2"
			frames = 0
		"settle2":
			if frames < 30:
				return false
			print("census %s" % JSON.stringify(_census()))
			print("per-settlement %s" % JSON.stringify(_per_settlement()))
			print("walk_mode=%s cam=%s" % [str(scene.get("walk_mode")), str((scene.get("cam") as Camera3D).global_position)])
			print("timed passes: %s" % JSON.stringify(_timed_passes()))
			_make_exps()
			phase = "run"
			_next_exp()
		"run":
			frames_run()
	return phase == "done"


func _next_exp() -> void:
	for n_v: Variant in hidden:
		if is_instance_valid(n_v):
			(n_v as Node3D).visible = true
	hidden = []
	root.get_viewport().disable_3d = false
	scene.process_mode = Node.PROCESS_MODE_INHERIT
	if scene.get("sky") != null and (scene.get("sky") as Object).get("sun") != null:
		((scene.get("sky") as Object).get("sun") as DirectionalLight3D).shadow_enabled = true
	exp_i += 1
	if exp_i >= exps.size():
		print("=== EREHWON FRAME PROBE ===")
		for r: Dictionary in results:
			print(JSON.stringify(r))
		phase = "done"
		quit(0)
		return
	var sel: Array = (exps[exp_i][1] as Callable).call()
	for n_v: Variant in sel:
		if n_v is Node3D and (n_v as Node3D).visible:
			(n_v as Node3D).visible = false
			hidden.append(n_v)
	frames = 0
	times = []


func frames_run() -> void:
	if frames <= WARM:
		t_prev = Time.get_ticks_usec()
		return
	var now := Time.get_ticks_usec()
	times.append(float(now - t_prev) / 1000.0)
	t_prev = now
	var spent := 0.0
	for t_v: Variant in times:
		spent += float(t_v)
	if times.size() < 20 or (times.size() < MEASURE and spent < 6000.0):
		return
	var s := times.duplicate()
	s.sort()
	var p50: float = s[s.size() / 2]
	var r := {"exp": exps[exp_i][0], "hidden": hidden.size(), "ms_p50": snappedf(p50, 0.01), "fps": snappedf(1000.0 / p50, 0.1),
		"ms_p95": snappedf(float(s[int(s.size() * 0.95)]), 0.01)}
	r.merge(_snap_perf())
	r["last_us"] = ((scene.get("metrics") as Dictionary).get("last_us", {}) as Dictionary).duplicate()
	results.append(r)
	print("RESULT " + JSON.stringify(r))
	print("%-16s %6.1f fps  p50 %7.2f ms  gpu %6.1f  rcpu %6.1f  proc %6.1f  phys %6.1f  draws %d  prims %d" % [str(r["exp"]), float(r["fps"]), p50,
		float(r["render_gpu_ms"]), float(r["render_cpu_ms"]), float(r["process_ms"]), float(r["physics_ms"]), int(r["draws"]), int(r["prims"])])
	_next_exp()
