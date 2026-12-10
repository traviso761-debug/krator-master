extends SceneTree
## Physical 3D walkability audit of Weaver mounted on the drawn open world (2026-12-09):
##   & <godot> --headless --path godot --script res://tests/xs_lake_weaver_walk_test.gd
## Drives CharacterBody3D walkers configured identically to esper.gd (CapsuleShape3D r=0.36 h=1.74, floor_max_angle=54 deg,
## floor_snap_length=0.55, 0.42 m step-up assist, 6.0 m/s, 2.2 m headroom requirement) on the real HeightMapShape3D terrain
## collision + mounted LakeTown_weaver (TownColliders + PlinthColliders):
##   1. ALL 19 WAYS: every street, contour row, canyon lane, bench lane and terrace stair/track walked end-to-end (climbing
##      uphill), staying on the ground, within carriageway tolerance, with >= 2.2 m vertical headroom;
##   2. HUB-TO-LANDMARK ROUTES: continuous street-network walks from the Ghat/Landing to the Market Square, Governor's House,
##      Temple, and all three Bench Wayside Shrines;
##   3. ELEVATED TERRACE ACCESS: every one of Weaver's 25 stepped terrace runs and every elevated non-Atitlan solo terrace
##      (governor, shops, temple, loom houses, solo cottages) is physically climbable from surrounding ground onto its terrace
##      deck (either via a stone access stair or an at-grade ground threshold) with >= 2.2 m headroom;
##   4. ALONG-ROW TERRACE TRAVERSAL: every multi-bay terrace run (t0..t24) is walkable end-to-end along its front terrace ledge
##      across all stepped house bays and intermediate gap bays without falling off or getting blocked by step risers;
##   5. SOLID BUILDING COLLIDERS & NEGATIVE PAIRS: building walls block walkers; fault-injected ground, plinth, headroom, and
##      wall-collider checks each fail as expected.

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const XsLakePlinths := preload("res://xsphere/xs_lake_plinths.gd")

const LAKE_LVL := -520.0
const WALK_SPD := 6.0
const SUBSTEPS := 14
const HEADROOM_M := 2.20
const FALL_TOL := 0.58
const FLOAT_TOL := 1.55
const DECK_Y_TOL := 0.45
const GOAL_TOL := 1.45

var region: RefCounted = null
var anchor: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var mount: RefCounted = null
var town_rec: Dictionary = {}
var town_node: Node3D = null
var xf: Transform3D = Transform3D.IDENTITY

var passes := 0
var fails := 0
var phys_tick := 0
var running := false
var audit_done := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  (", detail, ")")


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("FAIL  no drawn ground (godot/data/xanadu-drawn)")
		quit(1)
		return
	anchor = Node3D.new()
	anchor.name = "SceneAnchor"
	root.add_child(anchor)
	terrain_root = Node3D.new()
	terrain_root.name = "TerrainRoot"
	anchor.add_child(terrain_root)
	water_root = Node3D.new()
	water_root.name = "WaterRoot"
	anchor.add_child(water_root)

	region.set("anchor", anchor)
	region.call("build", terrain_root, water_root)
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

	mount = XsLakeTownsMount.new()
	mount.call("setup", region, anchor, table, "drawn")
	town_rec = mount.call("town_of", "weaver")
	if town_rec.is_empty():
		print("FAIL  weaver not found in drawn mount table")
		quit(1)
		return

	var pin: Vector2 = town_rec["pin"]
	xf = town_rec["xf"]
	# Center the 1024 m x 1024 m HeightMapShape3D patch on Weaver's actual [x=-200..204, z=-3..560] centroid (2, 260)
	var col_mid := xf * Vector3(2.0, 0.0, 260.0)
	region.call("rebase_to", col_mid.x, col_mid.z)
	region.call("collide_now", Vector3(col_mid.x, 0.0, col_mid.z))
	var mounted := int(mount.call("mount_now", "weaver"))
	town_node = mount.call("node_of", "weaver")
	ok("weaver mounted with real HeightMapShape3D terrain collision", mounted == 1 and town_node != null)
	if town_node == null:
		quit(1)


func _physics_process(_dt: float) -> bool:
	if audit_done:
		quit(0 if fails == 0 else 1)
		return true
	phys_tick += 1
	# Allow 8 physics ticks for PhysicsServer3D broadphase to register GroundCollision, TownColliders and PlinthColliders
	if phys_tick < 8 or running:
		return false
	running = true
	_run_audit()
	return false


func _town_to_global(p_town: Vector3) -> Vector3:
	return anchor.to_global(xf * p_town)


func _global_to_town(p_glob: Vector3) -> Vector3:
	return xf.affine_inverse() * anchor.to_local(p_glob)


func _town_h(x: float, z: float) -> float:
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


func _make_walker(pos_global: Vector3) -> CharacterBody3D:
	var w := CharacterBody3D.new()
	w.collision_layer = 0
	w.collision_mask = 1
	w.floor_max_angle = deg_to_rad(54.0)
	w.floor_snap_length = 0.55
	w.floor_constant_speed = true
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	col.shape = cap
	col.position = Vector3(0.0, 0.87, 0.0)
	w.add_child(col)
	root.add_child(w)
	w.global_position = pos_global
	return w


## Exact esper.gd single physics tick (60 Hz) for a walker heading horizontally toward `target_glob`
func _step_esper(w: CharacterBody3D, state: Dictionary, target_glob: Vector3, dt: float) -> void:
	var to_t := Vector3(target_glob.x - w.global_position.x, 0.0, target_glob.z - w.global_position.z)
	var wish := to_t.normalized() if to_t.length_squared() > 1e-4 else Vector3.ZERO
	var vel_y := float(state["vel_y"])
	if w.is_on_floor():
		vel_y = -0.5
	else:
		vel_y = maxf(vel_y - 20.0 * dt, -42.0)
	var horiz := wish * WALK_SPD * dt
	if w.is_on_floor() and horiz.length_squared() > 1e-6:
		var kc: KinematicCollision3D = w.move_and_collide(horiz, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf: Transform3D = w.global_transform.translated(Vector3(0.0, 0.65, 0.0))
			if not w.test_move(up_xf, horiz):
				w.global_position.y += 0.42
				state["step_ups"] = int(state["step_ups"]) + 1
	w.velocity = Vector3(wish.x * WALK_SPD, vel_y, wish.z * WALK_SPD)
	w.move_and_slide()
	state["vel_y"] = vel_y


## Drive a batch of jobs in parallel across physics frames.
## Each job: {name, waypoints: PackedVector3Array (global), start_y_glob: float, tol_xz: float, check_line: bool, max_off: float, min_y_glob: float}
func _drive_batch(jobs: Array) -> Array:
	if jobs.is_empty():
		return []
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var space := anchor.get_world_3d().direct_space_state
	var states: Array = []
	var max_budget := 0
	for J_v: Variant in jobs:
		var J: Dictionary = J_v
		var wps: PackedVector3Array = J["waypoints"]
		var p0 := wps[0]
		var w := _make_walker(Vector3(p0.x, float(J["start_y_glob"]) + 0.18, p0.z))
		var tot_len := 0.0
		for k in range(1, wps.size()):
			tot_len += Vector2(wps[k].x - wps[k - 1].x, wps[k].z - wps[k - 1].z).length()
			tot_len += absf(wps[k].y - wps[k - 1].y) * 1.5
		var budget := maxi(140, int(ceil(tot_len / WALK_SPD * 3.2 * 60.0)) + 160)
		max_budget = maxi(max_budget, budget)
		states.append({
			"job": J,
			"w": w,
			"wps": wps,
			"idx": mini(1, wps.size() - 1),
			"vel_y": 0.0,
			"step_ups": 0,
			"done": false,
			"reached": false,
			"budget": budget,
			"ticks": 0,
			"max_under": 0.0,
			"max_over": 0.0,
			"max_off": 0.0,
			"headroom_hits": 0,
			"headroom_at": "",
			"fell_off": false,
			"wp_y_ok": true,
			"wp_y_err": 0.0,
		})

	# Settle walkers onto floor for 18 ticks
	for _s in range(18):
		for S_v: Variant in states:
			var S: Dictionary = S_v
			var w: CharacterBody3D = S["w"]
			_step_esper(w, S, w.global_position, dt)

	var active := states.size()
	var outer_cap := int(ceil(float(max_budget) / float(SUBSTEPS))) + 4
	for _frame in range(outer_cap):
		if active <= 0:
			break
		await physics_frame
		for _sub in range(SUBSTEPS):
			if active <= 0:
				break
			for S_v: Variant in states:
				var S: Dictionary = S_v
				if bool(S["done"]):
					continue
				var J: Dictionary = S["job"]
				var w: CharacterBody3D = S["w"]
				var wps: PackedVector3Array = S["wps"]
				var idx := int(S["idx"])
				var tgt := wps[idx]
				_step_esper(w, S, tgt, dt)
				S["ticks"] = int(S["ticks"]) + 1

				var pos := w.global_position
				# Ground / collider support ray below feet
				var rq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 1.2, 0.0), pos - Vector3(0.0, 60.0, 0.0))
				var rhit := space.intersect_ray(rq)
				if not rhit.is_empty():
					var dy_sup := pos.y - float((rhit["position"] as Vector3).y)
					S["max_under"] = maxf(float(S["max_under"]), -dy_sup)
					S["max_over"] = maxf(float(S["max_over"]), dy_sup)
				else:
					var tp := _global_to_town(pos)
					var gh := _town_h(tp.x, tp.z)
					S["max_under"] = maxf(float(S["max_under"]), gh - pos.y)

				# Minimum Y guard (for along-terrace traversal so falling off the front wall is caught immediately)
				if J.has("min_y_glob") and pos.y < float(J["min_y_glob"]):
					S["fell_off"] = true

				# Headroom raycast (every 3 ticks: 0.30 m spacing at 6 m/s) from +0.40 m to +HEADROOM_M (2.20 m)
				if int(S["ticks"]) % 3 == 0:
					var hq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 0.40, 0.0), pos + Vector3(0.0, HEADROOM_M, 0.0))
					var hhit := space.intersect_ray(hq)
					if not hhit.is_empty():
						S["headroom_hits"] = int(S["headroom_hits"]) + 1
						if str(S["headroom_at"]) == "":
							var tp2 := _global_to_town(pos)
							S["headroom_at"] = "(%.1f, %.1f) hit y+%.2fm" % [tp2.x, tp2.z, float((hhit["position"] as Vector3).y) - pos.y]

				# Lateral drift from polyline
				if bool(J.get("check_line", false)):
					S["max_off"] = maxf(float(S["max_off"]), _dist_to_poly_xz(pos, wps))

				var tol := float(J.get("tol_xz", GOAL_TOL))
				var mid_tol := float(J.get("mid_tol_xz", 0.95))
				var dxz := Vector2(pos.x - tgt.x, pos.z - tgt.z).length()
				var tol_here := tol if idx == wps.size() - 1 else minf(tol, mid_tol)
				if dxz <= tol_here:
					if bool(J.get("check_wp_y", false)) and idx >= int(J.get("wp_y_from", 0)):
						var fmask: Array = J.get("flat_mask", [])
						if fmask.is_empty() or bool(fmask[idx]):
							var yerr := absf(pos.y - tgt.y)
							S["wp_y_err"] = maxf(float(S["wp_y_err"]), yerr)
							if yerr > float(J.get("wp_y_tol", DECK_Y_TOL)):
								S["wp_y_ok"] = false
					if idx + 1 < wps.size():
						S["idx"] = idx + 1
					else:
						S["reached"] = true
						S["done"] = true
						active -= 1
						continue

				if int(S["ticks"]) >= int(S["budget"]):
					S["done"] = true
					active -= 1

	var out: Array = []
	for S_v: Variant in states:
		var S: Dictionary = S_v
		var w: CharacterBody3D = S["w"]
		S["end_pos"] = w.global_position
		S["end_town"] = _global_to_town(w.global_position)
		w.free()
		S.erase("w")
		out.append(S)
	return out


static func _dist_to_poly_xz(p: Vector3, wps: PackedVector3Array) -> float:
	var q := Vector2(p.x, p.z)
	if wps.size() == 1:
		return q.distance_to(Vector2(wps[0].x, wps[0].z))
	var best := INF
	for i in range(1, wps.size()):
		var a := Vector2(wps[i - 1].x, wps[i - 1].z)
		var b := Vector2(wps[i].x, wps[i].z)
		best = minf(best, q.distance_to(Geometry2D.get_closest_point_to_segment(q, a, b)))
	return best


func _way_wps_global(pts: Array, uphill: bool) -> PackedVector3Array:
	var arr: Array = pts.duplicate()
	if arr.size() >= 2:
		var h0 := _town_h(float(arr[0][0]), float(arr[0][1]))
		var h1 := _town_h(float(arr[arr.size() - 1][0]), float(arr[arr.size() - 1][1]))
		if uphill and h0 > h1:
			arr.reverse()
		elif (not uphill) and h0 < h1:
			arr.reverse()
	var out := PackedVector3Array()
	for p_v: Variant in arr:
		var p: Array = p_v
		var tx := float(p[0])
		var tz := float(p[1])
		out.append(_town_to_global(Vector3(tx, _town_h(tx, tz), tz)))
	return out


## Build shortest-path waypoints on Weaver's exported ways graph from town point `a_xz` to `b_xz`
func _route_on_ways(ways: Array, a_xz: Vector2, b_xz: Vector2) -> PackedVector3Array:
	var nodes: Array[Vector2] = []
	var widths: Array[float] = []
	var adj: Array = []
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var pts: Array = w["pts"]
		var ww := float(w["w"])
		var prev := -1
		for p_v: Variant in pts:
			var p: Array = p_v
			var q := Vector2(float(p[0]), float(p[1]))
			var idx := nodes.size()
			nodes.append(q)
			widths.append(ww)
			adj.append([])
			if prev >= 0:
				var d := nodes[prev].distance_to(q)
				(adj[prev] as Array).append([idx, d])
				(adj[idx] as Array).append([prev, d])
			prev = idx
	# Stitch junctions between ways where vertices lie within (w_i + w_j)*0.5 + 8.0 m
	var nn := nodes.size()
	for i in range(nn):
		for j in range(i + 1, nn):
			var lim := (widths[i] + widths[j]) * 0.5 + 8.0
			var d := nodes[i].distance_to(nodes[j])
			if d <= lim:
				(adj[i] as Array).append([j, d])
				(adj[j] as Array).append([i, d])
	var s_idx := 0
	var g_idx := 0
	var ds := INF
	var dg := INF
	for i in range(nn):
		var da := nodes[i].distance_to(a_xz)
		if da < ds:
			ds = da
			s_idx = i
		var db := nodes[i].distance_to(b_xz)
		if db < dg:
			dg = db
			g_idx = i
	var dist := PackedFloat32Array()
	var par := PackedInt32Array()
	var used := PackedByteArray()
	dist.resize(nn); dist.fill(INF)
	par.resize(nn); par.fill(-1)
	used.resize(nn); used.fill(0)
	dist[s_idx] = 0.0
	for _step in range(nn):
		var u := -1
		var best := INF
		for i in range(nn):
			if used[i] == 0 and dist[i] < best:
				best = dist[i]
				u = i
		if u < 0 or u == g_idx:
			break
		used[u] = 1
		for e_v: Variant in (adj[u] as Array):
			var e: Array = e_v
			var v := int(e[0])
			var nd := dist[u] + float(e[1])
			if nd < dist[v]:
				dist[v] = nd
				par[v] = u
	var chain: Array[Vector2] = []
	var cur := g_idx
	while cur >= 0:
		chain.append(nodes[cur])
		cur = par[cur]
	chain.reverse()
	var out := PackedVector3Array()
	for q: Vector2 in chain:
		out.append(_town_to_global(Vector3(q.x, _town_h(q.x, q.y), q.y)))
	return out


func _run_audit() -> void:
	var t_data: Dictionary = town_rec["town"]
	var ways: Array = t_data.get("ways", [])
	var lots: Array = t_data.get("lots", [])

	# ------------------------------------------------------------------ 1. ALL 19 WAYS (both uphill and downhill = 38 walks)
	var way_jobs: Array = []
	for i in range(ways.size()):
		var w: Dictionary = ways[i]
		for up_flag: bool in [true, false]:
			var wps := _way_wps_global(w["pts"] as Array, up_flag)
			way_jobs.append({
				"name": "way %d %s (%s)" % [i, "up" if up_flag else "down", str(w.get("tag", "way"))],
				"waypoints": wps,
				"start_y_glob": wps[0].y,
				"tol_xz": GOAL_TOL,
				"check_line": true,
				"max_off": float(w["w"]) * 0.5 + 2.5,
			})
	var way_res := await _drive_batch(way_jobs)
	var way_bad: Array = []
	var way_head_bad: Array = []
	for R_v: Variant in way_res:
		var R: Dictionary = R_v
		var J: Dictionary = R["job"]
		if (not bool(R["reached"])) or float(R["max_under"]) > FALL_TOL or float(R["max_over"]) > FLOAT_TOL or float(R["max_off"]) > float(J["max_off"]):
			var et: Vector3 = R["end_town"]
			way_bad.append("%s [reached=%s under=%.2f over=%.2f off=%.2f/%.2f end=(%.1f,%.1f)]" % [
				str(J["name"]), str(R["reached"]), float(R["max_under"]), float(R["max_over"]),
				float(R["max_off"]), float(J["max_off"]), et.x, et.z])
		if int(R["headroom_hits"]) > 0:
			way_head_bad.append("%s (%d hits, first %s)" % [str(J["name"]), int(R["headroom_hits"]), str(R["headroom_at"])])
	ok("all %d Weaver ways physically walkable both directions (%d walks) on ground" % [ways.size(), way_jobs.size()], way_bad.is_empty(),
		"%d failed: %s" % [way_bad.size(), str(way_bad.slice(0, 4))])
	ok("all %d Weaver way walks keep >= %.1f m vertical headroom" % [way_jobs.size(), HEADROOM_M], way_head_bad.is_empty(),
		"%d failed: %s" % [way_head_bad.size(), str(way_head_bad.slice(0, 4))])

	# ------------------------------------------------------------------ 2. HUB-TO-LANDMARK ROUTES
	var hub := Vector2(-4.0, 18.0)
	var targets: Array = []
	var shrine_idx := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var bkey := str(L.get("key", "")).split("~")[0]
		var ry := float(L.get("ry", 0.0))
		var front_pt := Vector2(float(L["x"]) + sin(ry) * (float(L["d"]) * 0.5 + 4.0), float(L["z"]) + cos(ry) * (float(L["d"]) * 0.5 + 4.0))
		if bkey == "xa_ghat":
			hub = Vector2(float(L["x"]) - sin(ry) * (float(L["d"]) * 0.5 + 4.0), float(L["z"]) - cos(ry) * (float(L["d"]) * 0.5 + 4.0))
		elif bkey == "xa_shops":
			targets.append(["Central Square Market Hall", front_pt])
		elif bkey == "xa_governor":
			targets.append(["Governor's House front street", front_pt])
		elif bkey == "xa_temple":
			targets.append(["Temple front street", front_pt])
		elif bkey == "xa_wayside_shrine":
			shrine_idx += 1
			targets.append(["Wayside Shrine %d" % shrine_idx, front_pt])
	for W_v: Variant in ways:
		var W: Dictionary = W_v
		if str(W.get("tag", "")) == "bench lane 1":
			var pts_b: Array = W["pts"]
			var pb: Array = pts_b[pts_b.size() / 2]
			targets.append(["Upper Bench 2 lane", Vector2(float(pb[0]), float(pb[1]))])
			break
	var hub_jobs: Array = []
	for T_pair: Array in targets:
		var wps_h := _route_on_ways(ways, hub, T_pair[1] as Vector2)
		hub_jobs.append({
			"name": "Landing -> " + str(T_pair[0]),
			"waypoints": wps_h,
			"start_y_glob": wps_h[0].y,
			"tol_xz": 1.8,
			"check_line": true,
			"max_off": 6.5,
		})
	var hub_res := await _drive_batch(hub_jobs)
	var hub_bad: Array = []
	for R_v: Variant in hub_res:
		var R: Dictionary = R_v
		var J: Dictionary = R["job"]
		if (not bool(R["reached"])) or float(R["max_under"]) > FALL_TOL or int(R["headroom_hits"]) > 0:
			var et: Vector3 = R["end_town"]
			hub_bad.append("%s [reached=%s under=%.2f head=%d end=(%.1f,%.1f)]" % [
				str(J["name"]), str(R["reached"]), float(R["max_under"]), int(R["headroom_hits"]), et.x, et.z])
	ok("continuous walker reachability from Landing to all %d civic/bench landmarks" % targets.size(), hub_bad.is_empty(),
		"%d failed: %s" % [hub_bad.size(), str(hub_bad)])

	# ------------------------------------------------------------------ 3. ELEVATED TERRACE ACCESS FROM GROUND
	# Check metadata emitted by XsLakePlinths if available; otherwise construct direct ground -> front-deck probes for all 25 runs & elevated solos
	var tw_meta: Dictionary = town_node.get_meta("terrace_walk", {}) if town_node.has_meta("terrace_walk") else {}
	var access_jobs := _build_terrace_access_jobs(lots, tw_meta)
	var acc_res := await _drive_batch(access_jobs)
	var acc_bad: Array = []
	var acc_head_bad: Array = []
	for R_v: Variant in acc_res:
		var R: Dictionary = R_v
		var J: Dictionary = R["job"]
		var want_y := float(J["deck_y_glob"])
		var got_y := float((R["end_pos"] as Vector3).y)
		if (not bool(R["reached"])) or absf(got_y - want_y) > DECK_Y_TOL or float(R["max_under"]) > FALL_TOL:
			acc_bad.append("%s [reached=%s dy=%.2fm (got %.2f vs %.2f)]" % [
				str(J["name"]), str(R["reached"]), got_y - want_y, got_y, want_y])
		if int(R["headroom_hits"]) > 0:
			acc_head_bad.append("%s (%s)" % [str(J["name"]), str(R["headroom_at"])])
	ok("all %d elevated work/civic terrace runs and solo plinths reachable on foot from ground onto deck" % access_jobs.size(),
		access_jobs.size() >= 10 and acc_bad.is_empty(),
		"%d/%d unreachable, first: %s" % [acc_bad.size(), access_jobs.size(), str(acc_bad.slice(0, 6))])
	ok("all %d terrace access climbs keep >= %.1f m vertical headroom" % [access_jobs.size(), HEADROOM_M],
		access_jobs.size() >= 10 and acc_head_bad.is_empty(), "%d failed: %s" % [acc_head_bad.size(), str(acc_head_bad.slice(0, 4))])

	# ------------------------------------------------------------------ 3b. SLOPE-SUNK NON-ATITLAN HOUSES (downhill orientation, unburied doors & physical stair climbs onto doorstep)
	var slope_houses: Array = []
	var orient_bad: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("kind", "")) != "house" or str(L.get("key", "")).begins_with("xa_atl_"):
			continue
		slope_houses.append(L)
		var ry := float(L.get("ry", 0.0))
		var v := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var hd := float(L["d"]) * 0.5
		var gf := _town_h(c.x + v.x * hd, c.y + v.y * hd)
		var gb := _town_h(c.x - v.x * hd, c.y - v.y * hd)
		if (not L.has("base")) or L.has("terrace") or gf > gb + 0.6:
			orient_bad.append("%s (base=%s terr=%s gf=%.1f gb=%.1f)" % [str(L.get("id", "")), str(L.has("base")), str(L.has("terrace")), gf, gb])
	ok("all %d non-Atitlan houses sink into terrain facing downhill without terrace pedestals" % slope_houses.size(),
		slope_houses.size() >= 70 and orient_bad.is_empty(),
		"%d failed: %s" % [orient_bad.size(), str(orient_bad.slice(0, 5))])

	var door_jobs: Array = []
	var house_stair_n := 0
	for HR_v: Variant in (tw_meta.get("house_routes", []) as Array):
		var HR: Dictionary = HR_v
		if str(HR.get("kind", "")) == "stair":
			house_stair_n += 1
		var wps_d := PackedVector3Array()
		for p_v: Variant in (HR["waypoints"] as Array):
			wps_d.append(_town_to_global(p_v as Vector3))
		door_jobs.append({
			"name": "door " + str(HR["id"]) + " (" + str(HR.get("kind", "")) + ")",
			"waypoints": wps_d,
			"start_y_glob": wps_d[0].y,
			"deck_y_glob": _town_to_global(Vector3(0.0, float(HR["top_y"]), 0.0)).y,
			"tol_xz": 0.90,
		})
	var door_res := await _drive_batch(door_jobs)
	var door_bad: Array = []
	for R_v: Variant in door_res:
		var R: Dictionary = R_v
		var J: Dictionary = R["job"]
		var want_y := float(J["deck_y_glob"])
		var got_y := float((R["end_pos"] as Vector3).y)
		if (not bool(R["reached"])) or absf(got_y - want_y) > DECK_Y_TOL or float(R["max_under"]) > FALL_TOL or int(R["headroom_hits"]) > 0:
			door_bad.append("%s [reached=%s dy=%.2fm head=%d]" % [
				str(J["name"]), str(R["reached"]), got_y - want_y, int(R["headroom_hits"])])
	ok("all %d slope-sunk non-Atitlan house front doors (%d via exterior stone stairs) physically reachable on foot onto threshold with >= %.1f m headroom" % [door_jobs.size(), house_stair_n, HEADROOM_M],
		door_jobs.size() == slope_houses.size() and house_stair_n >= 15 and door_bad.is_empty(),
		"%d/%d failed, first: %s" % [door_bad.size(), door_jobs.size(), str(door_bad.slice(0, 6))])

	# ------------------------------------------------------------------ 4. ALONG-ROW TERRACE TRAVERSAL (work terrace runs both directions)
	var row_jobs := _build_row_traversal_jobs(lots, tw_meta)
	var row_res := await _drive_batch(row_jobs)
	var row_bad: Array = []
	for R_v: Variant in row_res:
		var R: Dictionary = R_v
		var J: Dictionary = R["job"]
		if (not bool(R["reached"])) or bool(R["fell_off"]) or (not bool(R["wp_y_ok"])) or int(R["headroom_hits"]) > 0:
			var et: Vector3 = R["end_town"]
			row_bad.append("%s [reached=%s fell=%s wp_y_ok=%s(err=%.2f) head=%d end=(%.1f,%.1f,y=%.1f)]" % [
				str(J["name"]), str(R["reached"]), str(R["fell_off"]), str(R["wp_y_ok"]), float(R["wp_y_err"]),
				int(R["headroom_hits"]), et.x, et.z, et.y - LAKE_LVL])
	ok("all %d stepped work terrace runs traversable both directions (%d walks) along their front walkway" % [row_jobs.size() / 2, row_jobs.size()],
		(row_jobs.is_empty() or row_bad.is_empty()),
		"%d/%d blocked or fell, first: %s" % [row_bad.size(), row_jobs.size(), str(row_bad.slice(0, 6))])

	# ------------------------------------------------------------------ 5. SOLID WALL STOP & PAIRED NEGATIVE CHECKS
	await _run_wall_and_negatives(ways, access_jobs)

	print("\n=== xs_lake_weaver_walk_test: %d passed, %d failed ===" % [passes, fails])
	audit_done = true


func _build_terrace_access_jobs(lots: Array, tw_meta: Dictionary) -> Array:
	var jobs: Array = []
	if tw_meta.has("access_routes"):
		for A_v: Variant in (tw_meta["access_routes"] as Array):
			var A: Dictionary = A_v
			var wps_t: Array = A["waypoints"]
			var wps := PackedVector3Array()
			for p_v: Variant in wps_t:
				wps.append(_town_to_global(p_v as Vector3))
			jobs.append({
				"name": str(A["id"]),
				"waypoints": wps,
				"start_y_glob": wps[0].y,
				"deck_y_glob": _town_to_global(Vector3(0.0, float(A["top_y"]), 0.0)).y,
				"tol_xz": 0.90,
			})
		return jobs

	# Fallback baseline probe (when no stair metadata exists yet): test climbing from 2.5 m downhill onto front ledge
	var runs := {}
	var solos: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)) or bool(L.get("ruin", false)) or str(L.get("kind", "")) == "stall":
			continue
		if L.has("terrace") and not L.has("base"):
			var tid := str(L["terrace"])
			if not runs.has(tid):
				runs[tid] = []
			(runs[tid] as Array).append(L)
		elif not L.has("base"):
			solos.append(L)
	for tid_v: Variant in runs.keys():
		var arr: Array = runs[tid_v]
		arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tord", 0)) < int(b.get("tord", 0)))
		var L0: Dictionary = arr[0]
		jobs.append(_fallback_lot_access_job("run " + str(tid_v), L0))
	for L_v: Variant in solos:
		var L: Dictionary = L_v
		var ry := float(L.get("pry", L.get("ry", 0.0)))
		var y := LAKE_LVL + float(L["y"])
		var g := XsLakePlinths.ground_min(Callable(self, "_town_h"), float(L["x"]), float(L["z"]), float(L["w"]), float(L["d"]), ry)
		if y - g >= 0.45:
			jobs.append(_fallback_lot_access_job("solo " + str(L.get("id", "")), L))
	return jobs


func _fallback_lot_access_job(label: String, L: Dictionary) -> Dictionary:
	var ry := float(L.get("pry", L.get("ry", 0.0)))
	var v := Vector2(sin(ry), cos(ry))
	var c := Vector2(float(L["x"]), float(L["z"]))
	var hd := float(L["d"]) * 0.5
	var top_y := LAKE_LVL + float(L["y"]) - 0.04
	var p_deck := c + v * (hd + 0.72)
	var p_foot := c + v * (hd + 3.2)
	var g_foot := _town_h(p_foot.x, p_foot.y)
	var wps := PackedVector3Array([
		_town_to_global(Vector3(p_foot.x, g_foot, p_foot.y)),
		_town_to_global(Vector3(p_deck.x, top_y, p_deck.y)),
	])
	return {
		"name": label,
		"waypoints": wps,
		"start_y_glob": wps[0].y,
		"deck_y_glob": _town_to_global(Vector3(p_deck.x, top_y, p_deck.y)).y,
		"tol_xz": 0.90,
	}


func _build_row_traversal_jobs(lots: Array, tw_meta: Dictionary) -> Array:
	var jobs: Array = []
	if tw_meta.has("run_walks"):
		for RW_v: Variant in (tw_meta["run_walks"] as Array):
			var RW: Dictionary = RW_v
			var wps_fwd := PackedVector3Array()
			var min_y := INF
			for p_v: Variant in (RW["waypoints"] as Array):
				var pg := _town_to_global(p_v as Vector3)
				wps_fwd.append(pg)
				min_y = minf(min_y, pg.y)
			var fmask_fwd: Array = (RW.get("flat_mask", []) as Array).duplicate()
			var wps_rev := wps_fwd.duplicate()
			wps_rev.reverse()
			var fmask_rev := fmask_fwd.duplicate()
			fmask_rev.reverse()
			for pair: Array in [["fwd", wps_fwd, fmask_fwd], ["rev", wps_rev, fmask_rev]]:
				var wps_use: PackedVector3Array = pair[1]
				jobs.append({
					"name": "row %s %s" % [str(RW["id"]), str(pair[0])],
					"waypoints": wps_use,
					"flat_mask": pair[2],
					"start_y_glob": wps_use[0].y,
					"tol_xz": 0.55,
					"mid_tol_xz": 0.44,
					"min_y_glob": min_y - 0.75,
					"check_wp_y": true,
					"wp_y_from": 0,
					"wp_y_tol": DECK_Y_TOL,
				})
		return jobs

	var runs := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if L.has("terrace") and not L.has("base"):
			var tid := str(L["terrace"])
			if not runs.has(tid):
				runs[tid] = []
			(runs[tid] as Array).append(L)
	var tids := runs.keys()
	tids.sort()
	for tid_v: Variant in tids:
		var arr: Array = runs[tid_v]
		if arr.size() < 2:
			continue
		arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("tord", 0)) < int(b.get("tord", 0)))
		var wps := PackedVector3Array()
		var min_y := INF
		for L_v2: Variant in arr:
			var L2: Dictionary = L_v2
			var ry := float(L2.get("pry", L2.get("ry", 0.0)))
			var v := Vector2(sin(ry), cos(ry))
			var c := Vector2(float(L2["x"]), float(L2["z"]))
			var p := c + v * (float(L2["d"]) * 0.5 + 0.72)
			var top_y := LAKE_LVL + float(L2["y"]) - 0.04
			var pg := _town_to_global(Vector3(p.x, top_y, p.y))
			wps.append(pg)
			min_y = minf(min_y, pg.y)
		jobs.append({
			"name": "row " + str(tid_v),
			"waypoints": wps,
			"start_y_glob": wps[0].y,
			"tol_xz": 0.85,
			"min_y_glob": min_y - 0.75,
			"check_wp_y": true,
			"wp_y_from": 0,
			"wp_y_tol": DECK_Y_TOL,
		})
	return jobs


func _run_wall_and_negatives(ways: Array, access_jobs: Array) -> void:
	# 5a. Building wall stop: try walking from front terrace/street straight through the centre of 8 buildings (including slope undercrofts)
	var t_data: Dictionary = town_rec["town"]
	var lots: Array = t_data["lots"]
	var wall_jobs: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("water", false)) or bool(L.get("ruin", false)) or str(L.get("kind", "")) == "stall":
			continue
		var has_terr := L.has("terrace")
		var is_slope_fixed := str(L.get("kind", "")) == "house" and (not str(L.get("key", "")).begins_with("xa_atl_")) and L.has("base")
		if (not has_terr) and (not is_slope_fixed):
			continue
		var ry := float(L.get("pry", L.get("ry", 0.0))) if has_terr else float(L.get("ry", 0.0))
		var v := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var p_start := c + v * (float(L["d"]) * 0.5 + (0.72 if has_terr else 1.15))
		var top_y := (LAKE_LVL + float(L["y"]) - 0.04) if has_terr else _town_h(p_start.x, p_start.y)
		wall_jobs.append({
			"name": "wall " + str(L["id"]),
			"waypoints": PackedVector3Array([
				_town_to_global(Vector3(p_start.x, top_y, p_start.y)),
				_town_to_global(Vector3(c.x, top_y, c.y)),
			]),
			"start_y_glob": _town_to_global(Vector3(p_start.x, top_y, p_start.y)).y,
			"tol_xz": 0.9,
		})
		if wall_jobs.size() >= 8:
			break
	var wall_res := await _drive_batch(wall_jobs)
	var penetrated := 0
	for R_v: Variant in wall_res:
		if bool((R_v as Dictionary)["reached"]):
			penetrated += 1
	ok("solid building walls (TownColliders) stop walkers outside all %d sampled houses" % wall_jobs.size(),
		penetrated == 0, "%d penetrated" % penetrated)

	# Negative 1: disabling TownColliders lets the walker walk right into the house centre
	var tc_body := town_node.get_node_or_null("TownColliders") as StaticBody3D
	if tc_body != null and not wall_jobs.is_empty():
		tc_body.collision_layer = 0
		await physics_frame
		await physics_frame
		var neg_wall := await _drive_batch([wall_jobs[0]])
		tc_body.collision_layer = 1
		await physics_frame
		await physics_frame
		ok("...its negative: disabling TownColliders allows wall penetration", bool((neg_wall[0] as Dictionary)["reached"]))

	# Negative 2: injecting a low 1.35 m lintel over a way segment is caught by the 2.2 m headroom audit
	var w0_pts: Array = (ways[0] as Dictionary)["pts"]
	for W_v2: Variant in ways:
		var pts_cand: Array = (W_v2 as Dictionary)["pts"]
		if pts_cand.size() >= 5:
			w0_pts = pts_cand
			break
	var p_a := Vector2(float(w0_pts[2][0]), float(w0_pts[2][1]))
	var p_b := Vector2(float(w0_pts[4][0]), float(w0_pts[4][1]))
	var p_mid := (p_a + p_b) * 0.5
	var lintel := StaticBody3D.new()
	var lcs := CollisionShape3D.new()
	var lbs := BoxShape3D.new()
	lbs.size = Vector3(12.0, 0.3, 12.0)
	lcs.shape = lbs
	lintel.add_child(lcs)
	root.add_child(lintel)
	lintel.global_position = _town_to_global(Vector3(p_mid.x, _town_h(p_mid.x, p_mid.y) + 1.45, p_mid.y))
	await physics_frame
	await physics_frame
	var head_wps := PackedVector3Array([
		_town_to_global(Vector3(p_a.x, _town_h(p_a.x, p_a.y), p_a.y)),
		_town_to_global(Vector3(p_b.x, _town_h(p_b.x, p_b.y), p_b.y)),
	])
	var neg_head := await _drive_batch([{
		"name": "neg_lintel",
		"waypoints": head_wps,
		"start_y_glob": head_wps[0].y,
		"tol_xz": 1.4,
	}])
	lintel.free()
	await physics_frame
	ok("...its negative: a 1.45 m low overhead obstruction is caught by the 2.2 m headroom check",
		int((neg_head[0] as Dictionary)["headroom_hits"]) > 0)

	# Negative 3: disabling PlinthColliders prevents an elevated terrace walker from standing on top of the terrace deck
	var pc_body := town_node.get_node_or_null("PlinthColliders") as StaticBody3D
	if pc_body != null and not access_jobs.is_empty():
		var pick: Dictionary = access_jobs[0]
		for AJ_v: Variant in access_jobs:
			var AJ: Dictionary = AJ_v
			if float(AJ["deck_y_glob"]) - float(AJ["start_y_glob"]) > 2.0:
				pick = AJ
				break
		pc_body.collision_layer = 0
		await physics_frame
		await physics_frame
		var neg_pl := await _drive_batch([pick])
		pc_body.collision_layer = 1
		await physics_frame
		var got_y := float(((neg_pl[0] as Dictionary)["end_pos"] as Vector3).y)
		ok("...its negative: disabling PlinthColliders drops elevated terrace access below deck height",
			absf(got_y - float(pick["deck_y_glob"])) > DECK_Y_TOL)

	# Negative 4: disabling GroundCollision makes a street walker fall through the terrain
	var gc_body := terrain_root.get_node_or_null("GroundCollision") as StaticBody3D
	if gc_body != null:
		gc_body.collision_layer = 0
		await physics_frame
		await physics_frame
		var neg_g := await _drive_batch([{
			"name": "neg_ground",
			"waypoints": head_wps,
			"start_y_glob": head_wps[0].y,
			"tol_xz": 1.4,
		}])
		gc_body.collision_layer = 1
		await physics_frame
		ok("...its negative: disabling GroundCollision drops street walker through the world",
			float((neg_g[0] as Dictionary)["max_under"]) > FALL_TOL)
