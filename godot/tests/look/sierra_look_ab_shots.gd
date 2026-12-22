# SIERRA ITEMS 4-9, A/B (2026-12-22; godot/ADDON-EVAL-SIERRA-WATER.md's shortlist 4, 5, 7, 8 and 9): GPU shots and GPU
# frame time of
#   shafts  the veil's anisotropy by the sun's height and the air near the ground (xanadu/xa_look.gd _shafts)
#   lum     the ground's luminance-keyed layer edges (es_ground lum_blend_k)
#   fol     the foliage's distance terms (foliage.gdshader fol_dist_k)
#   ao      the rocks' and boulders' contact shade (krator/rock_contact_ao.gd ao_k)
#   lace    the rivers' foam lace (water_flow lace_k)
# in the drawn open world, each flipped ON OFF OFF ON in the same run (a steady drift cancels); --sw-only=shafts|lum|fol|ao|lace
# flips one. The views:
#   river-120   the river view of the water A/B (xd.river.17 0.62): banks, trees, meadow, at noon
#   sun-176     the same eye at dusk, turned toward the sun: shafts through the trees
#   rapids-120  beside the largest rock of --sw-rapids (xd.river.18): the foam's lace and the rocks' shade on the bed
#   boulder-120 beside the nearest of xa_flora's boulders: its contact shade and the ground's edges
# Shots shots/sierra-look/<--sw-out>/<view>-{on,off}.png, report.json beside them. Never headless; on the RTX lane:
#   python tools/harness.py lock --desc "..." --priority --lane rtx --stall 90 -- <godot> --path godot --resolution 1600x900
#     --script res://tests/look/sierra_look_ab_shots.gd -- --drawn --sw-out=run1
extends SceneTree

const FEATURES := {
	"lum": {"shader": "es_ground.gdshader", "key": "lum_blend_k"},
	"fol": {"shader": "foliage.gdshader", "key": "fol_dist_k"},
	"ao": {"shader": "rock_contact_ao.gdshader", "key": "ao_k"},
	"lace": {"shader": "water_flow.gdshader", "key": "lace_k"},
}

var args := {}
var out_dir := ""
var scene: Node = null
var frame := 0
var phase := "load"
var jobs: Array = []
var ji := 0
var step := 0
var sub := 0
var acc: Array = []
var seq := [true, false, false, true]
var gpu := {}
var on_vals := {}         # material instance id -> the value its feature's key had as the game set it
var mats: Array = []      # [material, feature]
var report := {"views": []}
var settle := 0
var resun := false


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--sw-") and a.contains("="):
			args[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/sierra-look/" + str(args.get("--sw-out", "run"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	var river: Array = JSON.parse_string(str(args.get("--sw-river", "[\"xd.river.17\", 0.62, 10, 38, 3.5]")))
	jobs.append({"name": "river-120", "hour": 12.0, "river": river})
	jobs.append({"name": "sun-176", "hour": 17.6, "river": river, "sun_look": true})
	jobs.append({"name": "boulder-120", "hour": 12.0, "boulder": true})
	jobs.append({"name": "rapids-120", "hour": 12.0, "rapids": str(args.get("--sw-rapids", "xd.river.18"))})
	var views := str(args.get("--sw-views", ""))
	if views != "":
		var keep := views.split(",")
		jobs = jobs.filter(func(jj: Dictionary) -> bool: return keep.has(str(jj["name"])))
	var ps := load("res://xanadu_open.tscn") as PackedScene
	scene = ps.instantiate()
	root.add_child.call_deferred(scene)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)


func _process(_dt: float) -> bool:
	frame += 1
	match phase:
		"load":
			if frame > int(args.get("--sw-wait", "900")) and scene.get("region") != null:
				phase = "place"
		"place":
			_place()
		"settle":
			settle -= 1
			var fl: Variant = scene.get("flora")
			if resun and settle == int(args.get("--sw-settle", "420")) - 30:
				_turn_to_sun()
			if settle <= 0 and not (fl != null and bool((fl as Object).call("stale"))):
				phase = "run"
				step = 0
				sub = 0
		"run":
			_run_step()
		"done":
			return true
	return false


func _region() -> Object:
	return scene.get("region") as Object


func _origin() -> Vector2:
	return _region().get("origin")


## the largest rock of a river with its top over the water, seen from 7 m off its side, 2.5 m over it
func _rapids_job(j: Dictionary) -> bool:
	var R := _region()
	var rocks: PackedFloat32Array = R.get("rocks")
	var mine: Variant = (R.get("rock_of") as Dictionary).get(str(j["rapids"]))
	if mine == null or (mine as PackedInt32Array).is_empty():
		print("SIERRA-LOOK: no rocks on %s" % j["rapids"])
		return false
	var stride := 8   # xa_region_ground ROCK_STRIDE (a const: get() cannot read it)
	var best := -1
	var best_r := 0.0
	for i in (mine as PackedInt32Array):
		var r := rocks[i * stride + 2]
		if r > best_r:
			best_r = r
			best = i
	var o := best * stride
	var p := Vector2(rocks[o], rocks[o + 1])
	var top := rocks[o + 5]
	var e := p + Vector2(7.0, 4.0)
	var eg := float(R.call("height_at", e.x, e.y))
	j["eye"] = [e.x, maxf(eg + 1.7, top + 2.5), e.y]
	j["at"] = [p.x, top - 0.8, p.y]
	print("SIERRA-LOOK: rapids %s rock %d r %.2f at %s, top %.1f" % [j["rapids"], best, best_r, p, top])
	return true


## the nearest of the flora's boulders to the camera (its contact-shade node's first instance), seen from 6 m, 2 m up
func _boulder_job(j: Dictionary) -> bool:
	var fl: Variant = scene.get("flora")
	if fl == null:
		return false
	var cam := root.get_viewport().get_camera_3d()
	var best := Vector3.ZERO
	var best_d := INF
	for c in (fl as Node).get_children():
		if not (c is MultiMeshInstance3D) or not str(c.name).begins_with("FloraAO_"):
			continue
		var mm := (c as MultiMeshInstance3D).multimesh
		for k in mini(mm.instance_count, 64):
			var t := (c as MultiMeshInstance3D).global_transform * mm.get_instance_transform(k)
			var d := t.origin.distance_to(cam.global_position)
			if d < best_d and d > 8.0:
				best_d = d
				best = t.origin
	if not is_finite(best_d):
		print("SIERRA-LOOK: no boulder near the camera")
		return false
	var o := _origin()
	var sp := Vector3(best.x + o.x, best.y, best.z + o.y)
	var e := Vector2(sp.x + 5.0, sp.z + 3.0)
	var eg := float(_region().call("height_at", e.x, e.y))
	j["eye"] = [e.x, eg + 2.0, e.y]
	j["at"] = [sp.x, sp.y + 0.3, sp.z]
	print("SIERRA-LOOK: boulder at %s (%.0f m from the camera)" % [sp, best_d])
	return true


func _place() -> void:
	if ji >= jobs.size():
		_write()
		phase = "done"
		return
	var j: Dictionary = (jobs[ji] as Dictionary).duplicate(true)
	if j.has("rapids"):
		if not _rapids_job(j):
			ji += 1
			return
		j.erase("rapids")
	if j.has("boulder"):
		if not _boulder_job(j):
			ji += 1
			return
		j.erase("boulder")
	resun = bool(j.get("sun_look", false))
	j.erase("sun_look")
	j["wait"] = 1
	j["hide_ui"] = true
	_issue(j)
	report["job_%d" % ji] = j
	settle = int(args.get("--sw-settle", "420"))
	gpu.clear()
	phase = "settle"


func _issue(j: Dictionary) -> void:
	scene.set("_batch_jobs", [j])
	scene.set("_batch_i", -1)
	scene.call("_next_batch_job")
	scene.set("_batch_i", 1 << 30)   # out of the batch: the scene neither captures nor quits
	var cam := root.get_viewport().get_camera_3d()
	print("SIERRA-LOOK: %s at hour %.1f, camera %s" % [j["name"], float(j["hour"]), cam.global_position])


## the dusk view: the same eye turned to the sun's bearing, a little up (the shafts stand between the eye and the sun)
func _turn_to_sun() -> void:
	resun = false
	var sky: Variant = scene.get("sky")
	var sun: DirectionalLight3D = (sky as Object).get("sun") if sky != null else null
	if sun == null:
		return
	var sd := sun.global_transform.basis.z   # toward the sun (sky.gd aims the light down -sunDir)
	var h := Vector2(sd.x, sd.z).normalized()
	var cam := root.get_viewport().get_camera_3d()
	var o := _origin()
	var e := Vector3(cam.global_position.x + o.x, cam.global_position.y, cam.global_position.z + o.y)
	var j: Dictionary = (report["job_%d" % ji] as Dictionary).duplicate(true)
	j.erase("river")
	j["eye"] = [e.x, e.y, e.z]
	j["at"] = [e.x + h.x * 60.0, e.y + 4.0, e.z + h.y * 60.0]
	_issue(j)
	report["job_%d" % ji] = j


func _mat_of(gi: GeometryInstance3D) -> Array:
	var out: Array = []
	if gi.material_override is ShaderMaterial:
		out.append(gi.material_override)
	var mesh: Mesh = null
	if gi is MeshInstance3D:
		mesh = (gi as MeshInstance3D).mesh
		for s in (gi as MeshInstance3D).get_surface_override_material_count():
			var so := (gi as MeshInstance3D).get_surface_override_material(s)
			if so is ShaderMaterial:
				out.append(so)
	elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null:
		mesh = (gi as MultiMeshInstance3D).multimesh.mesh
	if mesh != null:
		for s in mesh.get_surface_count():
			var sm := mesh.surface_get_material(s)
			if sm is ShaderMaterial:
				out.append(sm)
	return out


func _scan() -> void:
	mats.clear()
	var seen := {}
	for c in root.find_children("*", "GeometryInstance3D", true, false):
		for m_v: Variant in _mat_of(c as GeometryInstance3D):
			var m := m_v as ShaderMaterial
			if m.shader == null or seen.has(m.get_instance_id()):
				continue
			seen[m.get_instance_id()] = true
			var p := m.shader.resource_path
			for f: String in FEATURES.keys():
				if p.ends_with(str(FEATURES[f]["shader"])):
					var id := m.get_instance_id()
					if not on_vals.has(id):
						var x: Variant = m.get_shader_parameter(str(FEATURES[f]["key"]))
						on_vals[id] = float(x) if x != null else 0.0
					mats.append([m, f])


func _want(f: String) -> bool:
	var only := str(args.get("--sw-only", ""))
	return only == "" or only == f


func _flip(on: bool) -> void:
	_scan()
	for e: Array in mats:
		var m: ShaderMaterial = e[0]
		var f: String = e[1]
		if _want(f):
			m.set_shader_parameter(str(FEATURES[f]["key"]), float(on_vals[m.get_instance_id()]) if on else 0.0)
	if _want("shafts") and scene.get("xlook") != null:
		var xl: Object = scene.get("xlook")
		xl.set("_shafts_off", not on)
		var gf: Variant = xl.get("_ground_fog")
		if gf != null:
			(gf as FogVolume).visible = on
		if not on:
			var sky: Variant = scene.get("sky")
			var env: Environment = (sky as Object).get("env") if sky != null else null
			var sp: Dictionary = xl.get("spec")
			if env != null and sp.has("vfog_anisotropy"):
				env.volumetric_fog_anisotropy = float(sp["vfog_anisotropy"])


## the veil and the air near the ground as drawn (after the last ON): whether the FogVolume is in the tree and its amounts
func _air() -> Dictionary:
	var out := {}
	var sky: Variant = scene.get("sky")
	var env: Environment = (sky as Object).get("env") if sky != null else null
	if env != null:
		out["vfog"] = [env.volumetric_fog_enabled, env.volumetric_fog_density, env.volumetric_fog_length, env.volumetric_fog_anisotropy]
	var xl: Variant = scene.get("xlook")
	var gf: Variant = (xl as Object).get("_ground_fog") if xl != null else null
	if gf != null:
		var f := gf as FogVolume
		var m := f.material as ShaderMaterial
		out["ground"] = [f.is_inside_tree(), f.is_visible_in_tree(), m.get_shader_parameter("dens_a"), m.get_shader_parameter("dens_b"),
			m.get_shader_parameter("floor_y"), root.get_viewport().get_camera_3d().global_position.y]
	else:
		out["ground"] = "none"
	return out


func _counts() -> Dictionary:
	var n := {}
	for e: Array in mats:
		var f: String = e[1]
		var on := float(on_vals[(e[0] as ShaderMaterial).get_instance_id()]) > 0.0
		var c: Array = n.get(f, [0, 0])
		c[0] += 1
		c[1] += 1 if on else 0
		n[f] = c
	return n


func _run_step() -> void:
	var j: Dictionary = jobs[ji]
	var tag := str(j["name"])
	var on: bool = seq[step]
	if sub == 0:
		_flip(on)
		acc = []
		if step == 0:
			gpu = {"on": [], "off": []}
	sub += 1
	if sub > 30:
		var rid := root.get_viewport_rid()
		acc.append([RenderingServer.viewport_get_measured_render_time_gpu(rid), RenderingServer.viewport_get_measured_render_time_cpu(rid)])
	# the shots: the first OFF and the last ON (run 2's first ON, taken straight after the settle, had the meadow's flower beds
	# still streaming in)
	if sub == 30 and (step == 1 or step == seq.size() - 1):
		root.get_texture().get_image().save_png("%s/%s-%s.png" % [out_dir, tag, "on" if on else "off"])
	if sub >= 150:
		var g: Array = []
		for a: Array in acc:
			g.append(float(a[0]))
		g.sort()
		(gpu["on" if on else "off"] as Array).append(g[g.size() / 2])
		sub = 0
		step += 1
		if step >= seq.size():
			var gon := _mean(gpu["on"])
			var goff := _mean(gpu["off"])
			var cn := _counts()
			var rec := {"view": tag, "hour": j["hour"], "gpu_on_ms_p50": snappedf(gon, 0.001), "gpu_off_ms_p50": snappedf(goff, 0.001),
				"gpu_delta_ms": snappedf(gon - goff, 0.001), "gpu_runs": gpu.duplicate(true), "materials": cn}
			report["views"].append(rec)
			print("SIERRA-LOOK %s: GPU p50 on %.3f ms, off %.3f ms, delta %+.3f ms; materials (all, on) %s" % [tag, gon, goff, gon - goff, cn])
			print("SIERRA-LOOK %s: the air %s" % [tag, _air()])
			_flip(true)
			ji += 1
			phase = "place"


func _mean(a: Array) -> float:
	var s := 0.0
	for x in a:
		s += float(x)
	return s / maxf(1.0, float(a.size()))


func _write() -> void:
	report["args"] = args
	var f := FileAccess.open(out_dir + "/report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("SIERRA-LOOK report: " + out_dir + "/report.json")
