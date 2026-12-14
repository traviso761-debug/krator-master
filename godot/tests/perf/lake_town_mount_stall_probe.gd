extends SceneTree
## A lake town mounted while the eye looks at it, frame by frame: the worst frame and the main thread's share of it from the
## moment the eye reaches the town's mount_r to well after the town stands (xsphere/xs_lake_towns_mount.gd). The mount is set
## up as xanadu_open.gd sets it up (the shared city: lazy lights and doors, chunked MultiMeshes, mesh LODs). GPU only, on the
## RTX lane (frame times from a headless run mean nothing):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/perf/lake_town_mount_stall_probe.gd \
##     -- --town=boatyard [--after=600] [--out=<file.json>]
## Prints one JSON line "STALL {...}": warm_ms (the pack parse), build_ms (the town's worker build), the worst frame before
## the town is added, the worst frame from the add on, the frames over 33 and 100 ms, the longest mount.update() call.
const XaRegion := preload("res://krator/xa_region_ground.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")

var region: RefCounted = null
var holder: Node3D = null
var mount: RefCounted = null
var cam: Camera3D = null
var T: Dictionary = {}
var town_key := "boatyard"
var after := 600
var out_path := ""
var phase := 0
var t_prev := 0
var t_phase := 0
var frames: Array = []          # [ms, update_us, added] from the eye's arrival
var added_at := -1
var warm_ms := 0
var settled_at := -1
var warm_frames: Array = []     # [ms, from the warm's start] while the pack parses


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town_key = a.substr(7)
		elif a.begins_with("--after="):
			after = int(a.substr(8))
		elif a.begins_with("--out="):
			out_path = a.substr(6)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("STALL {\"error\": \"no drawn ground (godot/data/xanadu-drawn)\"}")
		quit(1)
		return
	holder = Node3D.new()
	holder.name = "SceneAnchor"
	root.add_child(holder)
	var table: Array = []
	var TT: Dictionary = KData.read_json("res://data/xanadu-sphere/towns.json")
	for r_v: Variant in (TT["towns"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		var p: Vector2 = region.call("drawn_point", str(r["id"]))
		if p.x == INF:
			continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		table.append(r)
	mount = XsLakeTownsMount.new()
	mount.call("setup", region, holder, table, "drawn")
	var lots: Array = []
	for U_v: Variant in (mount.get("towns") as Array):
		lots.append_array(((U_v as Dictionary)["town"] as Dictionary).get("lots", []) as Array)
	XsLakeTownBuild.set_shared_city(XsLakeTownBuild.kit_dir(), lots)   # as xanadu_open.gd registers it
	T = mount.call("town_of", town_key)
	if T.is_empty():
		print("STALL {\"error\": \"no town %s\"}" % town_key)
		quit(1)
		return
	# only this town builds: the others within the eye's mount_r would build after it and blur its measure
	for U_v: Variant in (mount.get("towns") as Array):
		if (U_v as Dictionary) != T:
			(U_v as Dictionary)["failed"] = true
	mount.set("auto", true)
	# the eye: 140 m off the town's middle, 70 m up, looking at it; a sun with shadows and a sky
	var pin: Vector2 = T["pin"]
	var g := float(region.call("height_at", pin.x, pin.y))
	var c := Vector3(pin.x, maxf(g, -520.0), pin.y)
	cam = Camera3D.new()
	cam.far = 6000.0
	holder.add_child(cam)
	cam.look_at_from_position(c + Vector3(0.0, 70.0, 140.0), c, Vector3.UP)
	cam.current = true
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	holder.add_child(sun)
	sun.look_at_from_position(Vector3.ZERO, Vector3(-0.4, -0.8, -0.3), Vector3.UP)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	env.environment.sky = Sky.new()
	env.environment.sky.sky_material = ProceduralSkyMaterial.new()
	env.environment.tonemap_mode = Environment.TONE_MAPPER_AGX
	holder.add_child(env)
	t_phase = Time.get_ticks_msec()
	print("INFO  renderer: %s  town %s (%d lots)" % [RenderingServer.get_video_adapter_name(), town_key, ((T["town"] as Dictionary).get("lots", []) as Array).size()])


func _process(_dt: float) -> bool:
	var now := Time.get_ticks_usec()
	var ms := (now - t_prev) / 1000.0 if t_prev > 0 else 0.0
	t_prev = now
	if T.is_empty():
		return false
	var pin: Vector2 = T["pin"]
	var centre := Vector3(pin.x, -520.0, pin.y)
	match phase:
		0:
			# the pack warmed first (its own measure, not the stall's): the eye past mount_r, inside the warm radius
			mount.call("update", holder.to_global(centre + Vector3(0.0, float(T["mount_r"]) + 200.0, 0.0)))
			warm_frames.append([ms, Time.get_ticks_msec() - t_phase])
			if bool(mount.call("is_busy")) or int((mount.get("stats") as Dictionary).get("warm_ms", -1)) < 0:
				return false
			warm_ms = int((mount.get("stats") as Dictionary).get("warm_ms", -1))
			print("INFO  the pack warmed in %d ms (city %d ms)" % [warm_ms, int((mount.get("stats") as Dictionary).get("city_ms", -1))])
			phase = 1
			t_phase = Time.get_ticks_msec()
		1:
			# a few quiet frames, then the eye arrives
			if Time.get_ticks_msec() - t_phase < 3000:
				return false
			phase = 2
			t_phase = Time.get_ticks_msec()
		2:
			var t0 := Time.get_ticks_usec()
			mount.call("update", holder.to_global(centre))
			var up := Time.get_ticks_usec() - t0
			var nd: Variant = T["node"]
			var settled := nd != null and not bool(mount.call("is_busy"))
			if nd != null and added_at < 0:
				added_at = frames.size()
			if settled and settled_at < 0:
				settled_at = frames.size()
			frames.append([ms, up / 1000.0, nd != null, Time.get_ticks_msec() - t_phase])
			if settled_at >= 0 and frames.size() - settled_at >= after:
				_report()
				return true
			if Time.get_ticks_msec() - t_phase > 900000:
				print("STALL {\"error\": \"the town did not settle in 15 min\"}")
				quit(1)
				return true
	return false


func _report() -> void:
	var worst_before := 0.0
	var worst_after := 0.0
	var upd_max := 0.0
	var over33 := 0
	var over100 := 0
	var after_ms: Array = []
	for i in frames.size():
		var f: Array = frames[i]
		var ms := float(f[0])
		upd_max = maxf(upd_max, float(f[1]))
		if added_at >= 0 and i >= added_at - 1:   # the frame that adds the town, and on
			worst_after = maxf(worst_after, ms)
			after_ms.append(ms)
			if ms > 33.3:
				over33 += 1
			if ms > 100.0:
				over100 += 1
		else:
			worst_before = maxf(worst_before, ms)
	after_ms.sort()
	var st: Dictionary = mount.get("stats")
	var wsorted := warm_frames.duplicate()
	wsorted.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var w100 := 0
	for wf: Array in warm_frames:
		if float(wf[0]) > 100.0:
			w100 += 1
	var rep := {"warm_frames": warm_frames.size(), "warm_over_100ms": w100, "warm_worst5": wsorted.slice(0, 5),"town": town_key, "renderer": RenderingServer.get_video_adapter_name(), "warm_ms": warm_ms,
		"build_ms": int((st.get("build_ms", {}) as Dictionary).get(town_key, -1)), "add_ms": (st.get("add_ms", {}) as Dictionary).get(town_key, null),
		"frames": frames.size(), "added_at": added_at, "settled_at": settled_at,
		"worst_before_ms": snappedf(worst_before, 0.1), "worst_from_add_ms": snappedf(worst_after, 0.1),
		"p50_from_add_ms": snappedf(float(after_ms[after_ms.size() / 2]) if not after_ms.is_empty() else 0.0, 0.1),
		"over_33ms": over33, "over_100ms": over100, "update_max_ms": snappedf(upd_max, 0.1),
		"worst10_from_add": _worst(added_at), "worst5_before": _worst_before(added_at), "add_frame_ms": snappedf(float(frames[mini(added_at + 1, frames.size() - 1)][0]), 0.1) if added_at >= 0 else -1.0,
		"add_update_ms": snappedf(float(frames[added_at][1]), 0.1) if added_at >= 0 else -1.0,
		"physics": str(ProjectSettings.get_setting("physics/3d/physics_engine", "")), "stage": (st.get("stage", {}) as Dictionary).get(town_key, null), "built": (st.get("built", {}) as Dictionary).get(town_key, {})}
	print("STALL ", JSON.stringify(rep))
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(rep, "  ") + "\n")
	quit(0)


func _worst(from: int) -> Array:
	var idx: Array = []
	for i in range(maxi(0, from - 1), frames.size()):
		idx.append(i)
	idx.sort_custom(func(a: int, b: int) -> bool: return float(frames[a][0]) > float(frames[b][0]))
	var out: Array = []
	for i: int in idx.slice(0, 10):
		out.append([i - from, snappedf(float(frames[i][0]), 0.1), snappedf(float(frames[i][1]), 0.1)])
	return out


## the worst frames before the add: [frame from the eye's arrival, ms, update ms]
func _worst_before(upto: int) -> Array:
	var idx: Array = []
	for i in range(0, upto if upto >= 0 else frames.size()):
		idx.append(i)
	idx.sort_custom(func(a: int, b: int) -> bool: return float(frames[a][0]) > float(frames[b][0]))
	var out: Array = []
	for i: int in idx.slice(0, 5):
		out.append([i, snappedf(float(frames[i][0]), 0.1), snappedf(float(frames[i][1]), 0.1), int(frames[i][3])])
	return out
