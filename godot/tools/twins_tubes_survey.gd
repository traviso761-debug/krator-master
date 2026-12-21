extends SceneTree
## Ground profile survey for the Twins' lava tubes on xanadu_open --drawn.
## Samples finished region.height_at(sx, sz) along Route A, traps, south feeder,
## and regional master tubes (nw_09, se_10), and dumps exact twins_sites coordinates.
## Run headless:
##   godot --headless --path godot --script res://tools/twins_tubes_survey.gd '--' --drawn --no-grass \
##     --no-lake-towns --no-erehwon --no-pher --no-thalaba --no-viridian --no-caves-of-ice --no-south-sites --no-oh \
##     --survey-in=<path> --survey-out=<path>

var scene: Node3D = null
var frame := 0
var in_path := ""
var out_path := ""
var step_m := 8.0

func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--survey-in="):
			in_path = a.trim_prefix("--survey-in=").trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--survey-out="):
			out_path = a.trim_prefix("--survey-out=").trim_prefix("\"").trim_suffix("\"")
		elif a.begins_with("--step="):
			step_m = float(a.trim_prefix("--step="))
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)

func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var ts: Node = scene.get("twins_sites")
	if (ts == null or (ts.get("records") as Array).is_empty()) and frame < 600:
		return false
	_run_survey(ts)
	print("SURVEY DONE -> ", out_path)
	quit(0)
	return true

func _h(region: RefCounted, sx: float, sz: float) -> float:
	var sc: Vector2 = region.call("sphere_to_scene", sx, sz)
	return float(region.call("height_at", sc.x, sc.y))

func _run_survey(ts: Node) -> void:
	var region: RefCounted = scene.get("region")
	var tw: RefCounted = scene.get("twins_relief")
	var off: Vector2 = region.get("off")
	var spec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(in_path))
	var lines_in: Dictionary = spec["lines"]
	var pts_in: Dictionary = spec["points"]

	var out_lines := {}
	for lid: String in lines_in.keys():
		var wps: Array = lines_in[lid]
		var samples: Array = []
		var s_acc := 0.0
		for k in range(wps.size() - 1):
			var a: Array = wps[k]
			var b: Array = wps[k + 1]
			var p0 := Vector2(float(a[2]), float(a[3]))
			var p1 := Vector2(float(b[2]), float(b[3]))
			var seg_len := p0.distance_to(p1)
			var n := maxi(1, int(ceil(seg_len / step_m)))
			var start_i := 0 if k == 0 else 1
			for i in range(start_i, n + 1):
				var u := float(i) / float(n)
				var sp := p0.lerp(p1, u)
				var sc: Vector2 = region.call("sphere_to_scene", sp.x, sp.y)
				var gy := float(region.call("height_at", sc.x, sc.y))
				var tw_off := float(tw.call("offset_at", sc.x, sc.y)) if tw != null else 0.0
				var px := lerpf(float(a[0]), float(b[0]), u)
				var py := lerpf(float(a[1]), float(b[1]), u)
				samples.append([
					snappedf(s_acc + seg_len * u, 0.01),
					snappedf(sc.x, 0.01),
					snappedf(sc.y, 0.01),
					snappedf(gy, 0.01),
					snappedf(tw_off, 0.01),
					snappedf(px, 0.001),
					snappedf(py, 0.001),
				])
			s_acc += seg_len
		# Also compute quick summary
		var gmin := INF
		var gmax := -INF
		for sm: Array in samples:
			gmin = minf(gmin, float(sm[3]))
			gmax = maxf(gmax, float(sm[3]))
		out_lines[lid] = {"length_m": snappedf(s_acc, 0.01), "g_min": snappedf(gmin, 0.01), "g_max": snappedf(gmax, 0.01), "samples": samples}
		print("SURVEY line=%s len=%.1f m g=[%.1f, %.1f] n=%d" % [lid, s_acc, gmin, gmax, samples.size()])

	var out_pts := {}
	for pid: String in pts_in.keys():
		var p: Array = pts_in[pid]
		var sc: Vector2 = region.call("sphere_to_scene", float(p[2]), float(p[3]))
		var gy := float(region.call("height_at", sc.x, sc.y))
		var tw_off := float(tw.call("offset_at", sc.x, sc.y)) if tw != null else 0.0
		out_pts[pid] = {
			"px": [float(p[0]), float(p[1])],
			"sphere": [float(p[2]), float(p[3])],
			"scene": [snappedf(sc.x, 0.01), snappedf(sc.y, 0.01)],
			"ground_y": snappedf(gy, 0.01),
			"twins_offset": snappedf(tw_off, 0.01),
		}
		print("SURVEY pt=%s px=(%.2f,%.2f) scene=(%.1f,%.1f) g=%.2f off=%.2f" % [pid, p[0], p[1], sc.x, sc.y, gy, tw_off])

	# Sample small 2D ground patches around each key opening/skylight/portal/cavern so KCAVERN.create({ground}) has real heights!
	var patches := {}
	var patch_specs := [
		["alph_headwater", pts_in["cav_alph_headwater"], 160.0, 8.0],
		["summit_skylight", pts_in["summit_skylight"], 160.0, 8.0],
		["tally_hall_a1", null, 120.0, 8.0],
		["choke_portal_a2", null, 140.0, 8.0],
		["red_cistern_l1", pts_in["trap_l1_red_cistern"], 160.0, 8.0],
		["crucible_l2", pts_in["trap_l2_crucible"], 160.0, 8.0],
		["erebus_ice_field", pts_in["cav_erebus_ice_field"], 180.0, 8.0],
		["bitta_spring", pts_in["cav_bitta_spring"], 140.0, 8.0],
		["lasso_spring", pts_in["cav_lasso_spring"], 140.0, 8.0],
		["tally_hall_a3", pts_in["tally_hall_plan"], 140.0, 8.0],
		["arch_plan", pts_in["arch_plan"], 140.0, 8.0],
	]
	var frames: Dictionary = ts.get("frames") if ts != null else {}
	var station_out := {}
	var target_sids := ["route-a-choke-portal", "route-a-first-breath", "route-a-tally-hall", "route-a-north-arch", "trap-red-cistern", "erebus-rime-twin"]
	if ts != null:
		var looks: Dictionary = ts.get("looks")
		var els: Array = ts.call("elements")
		for sid: String in target_sids:
			if not frames.has(sid):
				continue
			var F: Dictionary = frames[sid]
			var o: Vector2 = F["origin"]
			var dp: Vector2 = F["drawn_point"]
			var st_els := []
			for e: Array in els:
				if str(e[0]) != sid:
					continue
				var look: Node3D = e[3]
				var nd: Node3D = null
				for rn: String in ["TwinsTwoHornsGuidePathsPass", "CatchOasesAndCaravansPass"]:
					var r := look.get_node_or_null(rn)
					if r != null and r.get_node_or_null(str(e[1])) != null:
						nd = r.get_node(str(e[1])) as Node3D
						break
				if nd == null:
					continue
				var q: Vector3 = (ts as Node3D).to_local(nd.global_position)
				var gq := float(region.call("height_at", q.x, q.z))
				st_els.append({
					"name": str(e[1]),
					"local_pos": [snappedf((e[2] as Vector3).x, 0.01), snappedf((e[2] as Vector3).y, 0.01), snappedf((e[2] as Vector3).z, 0.01)],
					"scene_pos": [snappedf(q.x, 0.01), snappedf(q.y, 0.01), snappedf(q.z, 0.01)],
					"ground_y": snappedf(gq, 0.01),
					"depth_below_g": snappedf(gq - q.y, 0.01),
				})
			station_out[sid] = {
				"px": F["px"],
				"origin_scene": [snappedf(o.x, 0.01), snappedf(o.y, 0.01)],
				"drawn_point_scene": [snappedf(dp.x, 0.01), snappedf(dp.y, 0.01)],
				"dy": snappedf(float(F["dy"]), 0.01),
				"ground_at_dp": snappedf(float(region.call("height_at", dp.x, dp.y)), 0.01),
				"elements": st_els,
			}
			print("SURVEY station=%s dy=%.2f dp=(%.1f,%.1f) g=%.2f els=%d" % [sid, F["dy"], dp.x, dp.y, float(region.call("height_at", dp.x, dp.y)), st_els.size()])

	# Fill tally_hall_a1 and choke_portal_a2 patch centers from placed stations
	for ps: Array in patch_specs:
		var pname: String = ps[0]
		var half: float = ps[2]
		var cell: float = ps[3]
		var c := Vector2.ZERO
		if ps[1] != null:
			var sc: Vector2 = region.call("sphere_to_scene", float(ps[1][2]), float(ps[1][3]))
			c = sc
		elif pname == "tally_hall_a1" and station_out.has("route-a-tally-hall"):
			var el0: Dictionary = station_out["route-a-tally-hall"]["elements"][0]
			c = Vector2(float(el0["scene_pos"][0]), float(el0["scene_pos"][2]))
		elif pname == "choke_portal_a2" and station_out.has("route-a-choke-portal"):
			var el0: Dictionary = station_out["route-a-choke-portal"]["elements"][0]
			c = Vector2(float(el0["scene_pos"][0]), float(el0["scene_pos"][2]))
		else:
			continue
		var nx := int(round(2.0 * half / cell)) + 1
		var grid: Array = []
		for j in nx:
			var row: Array = []
			var gz := c.y - half + float(j) * cell
			for i in nx:
				var gx := c.x - half + float(i) * cell
				row.append(snappedf(float(region.call("height_at", gx, gz)), 0.01))
			grid.append(row)
		patches[pname] = {"x0": snappedf(c.x - half, 0.01), "z0": snappedf(c.y - half, 0.01), "cell": cell, "n": nx, "h": grid}

	var doc := {
		"off": [snappedf(off.x, 0.01), snappedf(off.y, 0.01)],
		"step_m": step_m,
		"lines": out_lines,
		"points": out_pts,
		"stations": station_out,
		"patches": patches,
	}
	var f := FileAccess.open(out_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(doc))
	f.close()
