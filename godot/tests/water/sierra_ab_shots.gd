# THE SIERRA PASS, A/B (2026-12-21; KWaterBake.sierra_material, lib/water_sierra.gdshaderinc): GPU shots and GPU frame time of
# the water's mirrored shore (ssr_k), the sun's glitter (glint_k) and the lakes' baked waves (waves_k) in the drawn open world,
# at a river and a lake, each at noon and at dusk. It loads xanadu_open.tscn (its own arguments after `--` read as usual: give
# it --drawn), places the camera through the scene's own batch-job code ("river": [id, fraction, aside, back, up]; the lake: the
# drawn lake nearest the river view whose box is 0.15-6 km2, seen across from a bank), and for each view flips the three layers
# on every water material in the same run, ON OFF OFF ON (a steady drift cancels). --sw-only=ssr|glint|waves flips one layer.
# Shots shots/sierra-ab/<--sw-out>/<view>-<hour>-{on,off}.png, report.json beside them.
# Never headless; on the RTX lane:
#   python tools/harness.py lock --desc "..." --priority --lane rtx --stall 90 -- <godot> --path godot --resolution 1600x900
#     --script res://tests/water/sierra_ab_shots.gd -- --drawn --sw-out=run1
extends SceneTree

const KEYS := ["ssr_k", "glint_k", "waves_k"]

var args := {}
var out_dir := ""
var scene: Node = null
var frame := 0
var phase := "load"
var jobs: Array = []      # {name, hour, river | lake}
var ji := 0
var step := 0
var sub := 0
var acc: Array = []
var seq := [true, false, false, true]
var gpu := {}
var on_vals := {}         # material instance id -> {key: value} as KWaterBake set it
var mats: Array = []
var report := {"views": []}
var settle := 0


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--sw-") and a.contains("="):
			args[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/sierra-ab/" + str(args.get("--sw-out", "run"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	var river: Array = JSON.parse_string(str(args.get("--sw-river", "[\"xd.river.17\", 0.62, 10, 38, 3.5]")))
	var hours: PackedFloat64Array = str(args.get("--sw-hours", "12,17.6")).split_floats(",")
	for h in hours:
		jobs.append({"name": "river", "hour": h, "river": river})
	for h in hours:
		jobs.append({"name": "lake", "hour": h, "lake": true})
	# the same lake's shallows seen from its bank, looking down: where the baked waves' caustics show
	jobs.append({"name": "shore", "hour": hours[0], "lake": true, "shore": true})
	# --sw-views=lake,shore: only those views (the lake views still find their lake from the river's place)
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


## the lake nearest the river view (its box 0.15 to 6 km2, not dry), and a bank on it where the ground stands just over the
## level with the water deep beyond: the eye 3 m over the water a few metres out, looking across to the far shore
func _lake_job(j: Dictionary, near: Vector2) -> bool:
	var R := _region()
	var dry: Array = R.get("lakes_dry")
	var cands: Array = []   # [distance, lake]
	for L_v: Variant in (R.get("region_lakes") as Array):
		var L: Dictionary = L_v
		if dry.has(L) or dry.has(str(L.get("id", ""))):
			continue
		var b: Array = L["box"]
		var area := (float(b[2]) - float(b[0])) * (float(b[3]) - float(b[1]))
		if area < 150000.0 or area > 20000000.0:
			continue
		var c := Vector2((float(b[0]) + float(b[2])) * 0.5, (float(b[1]) + float(b[3])) * 0.5)
		cands.append([c.distance_to(near), L])
	if cands.is_empty():
		print("SIERRA-AB: no lake found")
		return false
	cands.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	# the view must look over open water, not along a cove (run 1 stood in a 30 m arm): for each of the 12 nearest lakes,
	# from the box's centre out along 32 bearings to where the ground comes up through the level (the run), and the water's
	# width across that run at its middle; the bearing scored by the lesser of the two
	var best_score := -1.0
	var best: Dictionary = {}
	var bank := Vector2.ZERO
	var inward := Vector2.ZERO
	var run_m := 0.0
	for ci in mini(12, cands.size()):
		var L: Dictionary = cands[ci][1]
		var b2: Array = L["box"]
		var lv := float(L["level"])
		var c2 := Vector2((float(b2[0]) + float(b2[2])) * 0.5, (float(b2[1]) + float(b2[3])) * 0.5)
		if float(R.call("height_at", c2.x, c2.y)) >= lv - 0.3:
			continue
		for k in 32:
			var dir := Vector2.from_angle(TAU * float(k) / 32.0)
			var run := _wet_run(R, c2, dir, lv, 2500.0)
			if run < 150.0:
				continue
			var mid := c2 + dir * (run * 0.5)
			var side := Vector2(-dir.y, dir.x)
			var width := _wet_run(R, mid, side, lv, 1200.0) + _wet_run(R, mid, -side, lv, 1200.0)
			var score := minf(run, width)
			if score > best_score:
				best_score = score
				best = L
				bank = c2 + dir * run
				inward = -dir
				run_m = run
	if best.is_empty():
		print("SIERRA-AB: no open lake water found near the river")
		return false
	var lv2 := float(best["level"])
	var eye := bank + inward * 6.0
	var at := bank + inward * run_m
	j["eye"] = [eye.x, lv2 + 3.0, eye.y]
	j["at"] = [at.x, lv2 + 1.0, at.y]
	if j.has("shore"):
		var e2 := bank - inward * 3.0
		var a2 := bank + inward * 14.0
		j["eye"] = [e2.x, maxf(lv2, float(R.call("height_at", e2.x, e2.y))) + 2.2, e2.y]
		j["at"] = [a2.x, lv2 - 1.5, a2.y]
		j.erase("shore")
	j["lake_id"] = str(best.get("id", ""))
	print("SIERRA-AB: lake %s level %.1f, open water %.0f m (run %.0f m), eye %s, at %s" % [j["lake_id"], lv2, best_score, run_m, j["eye"], j["at"]])
	return true


## metres from p along dir while the ground stays under the level (8 m steps), up to cap
func _wet_run(R: Object, p: Vector2, dir: Vector2, lv: float, cap: float) -> float:
	var d := 0.0
	while d < cap:
		var q := p + dir * (d + 8.0)
		if float(R.call("height_at", q.x, q.y)) >= lv - 0.3:
			break
		d += 8.0
	return d


func _place() -> void:
	if ji >= jobs.size():
		_write()
		phase = "done"
		return
	var j: Dictionary = (jobs[ji] as Dictionary).duplicate(true)
	if j.has("lake"):
		var near: Vector2 = report.get("river_at", Vector2.ZERO)
		if args.has("--sw-near"):   # x,z: where to look for the lake when the river view is left out
			var nf := str(args["--sw-near"]).split_floats(",")
			near = Vector2(nf[0], nf[1])
		if not _lake_job(j, near):
			ji += 1
			return
		j.erase("lake")
	j["wait"] = 1
	j["hide_ui"] = true
	scene.set("_batch_jobs", [j])
	scene.set("_batch_i", -1)
	scene.call("_next_batch_job")
	scene.set("_batch_i", 1 << 30)   # out of the batch: the scene neither captures nor quits
	var cam := root.get_viewport().get_camera_3d()
	if j.has("river") and not report.has("river_at"):
		var o: Vector2 = _region().get("origin")
		report["river_at"] = Vector2(cam.global_position.x + o.x, cam.global_position.z + o.y)
	print("SIERRA-AB: %s at hour %.1f, camera %s" % [j["name"], float(j["hour"]), cam.global_position])
	settle = int(args.get("--sw-settle", "420"))
	gpu.clear()
	phase = "settle"


func _scan() -> void:
	mats.clear()
	for c in root.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var m := mi.material_override as ShaderMaterial
		if m == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			m = mi.mesh.surface_get_material(0) as ShaderMaterial
		if m == null or m.shader == null:
			continue
		var p := m.shader.resource_path
		if not (p.ends_with("water_still.gdshader") or p.ends_with("water_flow.gdshader")):
			continue
		var id := m.get_instance_id()
		if not on_vals.has(id):
			var v := {}
			for k: String in KEYS:
				var x: Variant = m.get_shader_parameter(k)
				v[k] = float(x) if x != null else 0.0
			on_vals[id] = v
		mats.append(m)


func _flip(on: bool) -> void:
	_scan()
	var only := str(args.get("--sw-only", ""))
	for m: ShaderMaterial in mats:
		var v: Dictionary = on_vals[m.get_instance_id()]
		for k: String in KEYS:
			if only != "" and not k.begins_with(only):
				continue
			m.set_shader_parameter(k, float(v[k]) if on else 0.0)


func _run_step() -> void:
	var j: Dictionary = jobs[ji]
	var tag := "%s-%02d" % [j["name"], int(round(float(j["hour"]) * 10.0))]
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
	if sub == 30 and step < 2:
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
			var with_on := 0
			for m: ShaderMaterial in mats:
				if float((on_vals[m.get_instance_id()] as Dictionary)["ssr_k"]) > 0.0:
					with_on += 1
			var rec := {"view": tag, "hour": j["hour"], "lake_id": j.get("lake_id", ""), "gpu_on_ms_p50": snappedf(gon, 0.001),
				"gpu_off_ms_p50": snappedf(goff, 0.001), "gpu_delta_ms": snappedf(gon - goff, 0.001), "gpu_runs": gpu.duplicate(true),
				"water_mats": mats.size(), "mats_with_sierra": with_on}
			report["views"].append(rec)
			print("SIERRA-AB %s: GPU p50 on %.3f ms, off %.3f ms, delta %+.3f ms (%d water materials, %d with the pass)" % [tag, gon, goff, gon - goff, mats.size(), with_on])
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
	if report.get("river_at") is Vector2:
		var ra: Vector2 = report["river_at"]
		report["river_at"] = [ra.x, ra.y]
	var f := FileAccess.open(out_dir + "/report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("SIERRA-AB report: " + out_dir + "/report.json")
