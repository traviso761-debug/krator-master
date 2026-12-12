extends SceneTree
## Physical 3D walkability audit of all 7 North-Shore lake towns mounted on the drawn open world (2026-12-10):
##   & <godot> --headless --path godot --script res://tests/xs_north_shore_towns_walk_test.gd
## Drives CharacterBody3D walkers configured identically to esper.gd (CapsuleShape3D r=0.36 h=1.74, floor_max_angle=54 deg,
## floor_snap_length=0.55, 0.42 m step-up assist, 6.0 m/s, 2.2 m headroom requirement) on the real HeightMapShape3D terrain
## collision + mounted LakeTown_<key> (TownColliders + PlinthColliders) across:
##   hive (Hani-Dyu), mulberry (Phloting-Her), cocoa (Milk-Paradais), net (Wening-Mun),
##   mouth (Romantik-Kazam), old-thalaba (Ansestral-Bhois), dyer (Dalsimar).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")

const NORTH_KEYS := ["hive", "mulberry", "cocoa", "net", "mouth", "old-thalaba", "dyer"]
const LAKE_LVL := -520.0
const WALK_SPD := 6.0
const SUBSTEPS := 14
const HEADROOM_M := 2.20
const FALL_TOL := 0.58
const FLOAT_TOL := 1.55
const DECK_Y_TOL := 0.48
const GOAL_TOL := 1.55

var region: RefCounted = null
var anchor: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var mount: RefCounted = null
var town_rec: Dictionary = {}
var town_node: Node3D = null
var xf: Transform3D = Transform3D.IDENTITY
var active_bridges: Array = []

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
	for key: String in NORTH_KEYS:
		var tr: Dictionary = mount.call("town_of", key)
		ok("%s present in drawn mount table" % key, not tr.is_empty())
	if fails > 0:
		quit(1)


func _physics_process(_dt: float) -> bool:
	if audit_done:
		quit(0 if fails == 0 else 1)
		return true
	phys_tick += 1
	if phys_tick < 6 or running:
		return false
	running = true
	_run_all_audits()
	return false


func _town_to_global(p_town: Vector3) -> Vector3:
	return anchor.to_global(xf * p_town)


func _global_to_town(p_glob: Vector3) -> Vector3:
	return xf.affine_inverse() * anchor.to_local(p_glob)


func _town_h(x: float, z: float) -> float:
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


func _town_walk_h(x: float, z: float) -> float:
	var h0 := _town_h(x, z)
	var p := Vector2(x, z)
	for B_v: Variant in active_bridges:
		var B: Dictionary = B_v
		var d := p - (B["c"] as Vector2)
		var du := absf(d.dot(B["u"] as Vector2))
		var dv := absf(d.dot(B["v"] as Vector2))
		var hd := float(B["hd"])
		if du <= float(B["hw"]) and dv <= hd + 2.2:
			var k := clampf((hd + 2.2 - dv) / 2.2, 0.0, 1.0)
			h0 = maxf(h0, lerpf(h0, float(B["y"]), k))
	return h0


func _cache_bridges(lots: Array) -> void:
	active_bridges.clear()
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("bridge", false)):
			var widths := [6.0, 10.0, 13.0]
			var bw := float(widths[clampi(int(L.get("v", 1)), 0, 2)])
			var ry := float(L.get("ry", 0.0))
			active_bridges.append({
				"c": Vector2(float(L["x"]), float(L["z"])),
				"u": Vector2(cos(ry), -sin(ry)),
				"v": Vector2(sin(ry), cos(ry)),
				"hw": bw * 0.5 + 0.6,
				"hd": float(L["d"]) * 0.5,
				"y": LAKE_LVL + float(L["y"]) + 0.02,
			})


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
		})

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

				if int(S["ticks"]) % 3 == 0:
					var hq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 0.40, 0.0), pos + Vector3(0.0, HEADROOM_M, 0.0))
					var hhit := space.intersect_ray(hq)
					if not hhit.is_empty():
						S["headroom_hits"] = int(S["headroom_hits"]) + 1
						if str(S["headroom_at"]) == "":
							var tp2 := _global_to_town(pos)
							S["headroom_at"] = "(%.1f, %.1f) hit y+%.2fm" % [tp2.x, tp2.z, float((hhit["position"] as Vector3).y) - pos.y]

				if bool(J.get("check_line", false)):
					S["max_off"] = maxf(float(S["max_off"]), _dist_to_poly_xz(pos, wps))

				var tol := float(J.get("tol_xz", GOAL_TOL))
				var mid_tol := float(J.get("mid_tol_xz", 1.05))
				var dxz := Vector2(pos.x - tgt.x, pos.z - tgt.z).length()
				var tol_here := tol if idx == wps.size() - 1 else minf(tol, mid_tol)
				if dxz <= tol_here:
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
		var h0 := _town_walk_h(float(arr[0][0]), float(arr[0][1]))
		var h1 := _town_walk_h(float(arr[arr.size() - 1][0]), float(arr[arr.size() - 1][1]))
		if uphill and h0 > h1:
			arr.reverse()
		elif (not uphill) and h0 < h1:
			arr.reverse()
	var out := PackedVector3Array()
	for p_v: Variant in arr:
		var p: Array = p_v
		var tx := float(p[0])
		var tz := float(p[1])
		out.append(_town_to_global(Vector3(tx, _town_walk_h(tx, tz), tz)))
	return out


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
	var nn := nodes.size()
	for i in range(nn):
		for j in range(i + 1, nn):
			var lim := (widths[i] + widths[j]) * 0.5 + 8.5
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
		out.append(_town_to_global(Vector3(q.x, _town_walk_h(q.x, q.y), q.y)))
	return out


func _town_centroid(t_data: Dictionary) -> Vector2:
	var x0 := INF; var x1 := -INF
	var z0 := INF; var z1 := -INF
	for L_v: Variant in (t_data.get("lots", []) as Array):
		var L: Dictionary = L_v
		x0 = minf(x0, float(L["x"])); x1 = maxf(x1, float(L["x"]))
		z0 = minf(z0, float(L["z"])); z1 = maxf(z1, float(L["z"]))
	for W_v: Variant in (t_data.get("ways", []) as Array):
		for p_v: Variant in ((W_v as Dictionary)["pts"] as Array):
			var p: Array = p_v
			x0 = minf(x0, float(p[0])); x1 = maxf(x1, float(p[0]))
			z0 = minf(z0, float(p[1])); z1 = maxf(z1, float(p[1]))
	if x0 == INF:
		return Vector2.ZERO
	return Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)


func _run_all_audits() -> void:
	for idx in range(NORTH_KEYS.size()):
		var key: String = NORTH_KEYS[idx]
		await _audit_town(key, idx == NORTH_KEYS.size() - 1)
	print("\n=== xs_north_shore_towns_walk_test: %d passed, %d failed ===" % [passes, fails])
	audit_done = true


func _audit_town(key: String, run_negatives: bool) -> void:
	town_rec = mount.call("town_of", key)
	var t_data: Dictionary = town_rec["town"]
	var ways: Array = t_data.get("ways", [])
	var lots: Array = t_data.get("lots", [])
	xf = town_rec["xf"]
	_cache_bridges(lots)

	var mid := _town_centroid(t_data)
	var col_mid := xf * Vector3(mid.x, 0.0, mid.y)
	region.call("rebase_to", col_mid.x, col_mid.z)
	region.call("collide_now", Vector3(col_mid.x, 0.0, col_mid.z))
	var mounted := int(mount.call("mount_now", key))
	town_node = mount.call("node_of", key)
	ok("%s: mounted with real HeightMapShape3D terrain collision" % key, mounted == 1 and town_node != null)
	if town_node == null:
		return

	for _f in range(8):
		await physics_frame

	# 1. ALL WAYS (both uphill and downhill)
	var way_jobs: Array = []
	for i in range(ways.size()):
		var w: Dictionary = ways[i]
		for up_flag: bool in [true, false]:
			var wps := _way_wps_global(w["pts"] as Array, up_flag)
			way_jobs.append({
				"name": "%s way %d %s (%s)" % [key, i, "up" if up_flag else "down", str(w.get("tag", "way"))],
				"waypoints": wps,
				"start_y_glob": wps[0].y,
				"tol_xz": GOAL_TOL,
				"check_line": true,
				"max_off": float(w["w"]) * 0.5 + 3.2,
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
	ok("%s: all %d ways physically walkable both directions (%d walks) on ground" % [key, ways.size(), way_jobs.size()], way_bad.is_empty(),
		"%d failed: %s" % [way_bad.size(), str(way_bad.slice(0, 4))])
	ok("%s: all %d way walks keep >= %.1f m vertical headroom" % [key, way_jobs.size(), HEADROOM_M], way_head_bad.is_empty(),
		"%d failed: %s" % [way_head_bad.size(), str(way_head_bad.slice(0, 4))])

	# 2. HUB-TO-LANDMARK ROUTES ON STREET GRAPH
	var hub := Vector2(0.0, 20.0)
	var targets: Array = []
	var seen_tags := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var bkey := str(L.get("key", "")).split("~")[0]
		var ry := float(L.get("ry", 0.0))
		var front_pt := Vector2(float(L["x"]) + sin(ry) * (float(L["d"]) * 0.5 + 4.0), float(L["z"]) + cos(ry) * (float(L["d"]) * 0.5 + 4.0))
		if bkey == "xa_ghat":
			hub = Vector2(float(L["x"]) - sin(ry) * (float(L["d"]) * 0.5 + 4.0), float(L["z"]) - cos(ry) * (float(L["d"]) * 0.5 + 4.0))
		elif bkey in ["xa_shops", "xa_governor", "xa_temple", "xa_temple_chapel", "xa_caravanserai", "xa_bridge", "xa_river_span", "xa_serai_ruin"]:
			if not seen_tags.has(bkey):
				seen_tags[bkey] = true
				targets.append([bkey, Vector2(float(L["x"]), float(L["z"])) if bool(L.get("bridge", false)) else front_pt])
	for W_v: Variant in ways:
		var W: Dictionary = W_v
		var wtag := str(W.get("tag", ""))
		if wtag in ["bench lane 0", "bench lane 1", "ruined upper terrace"] and not seen_tags.has(wtag):
			seen_tags[wtag] = true
			var pts_b: Array = W["pts"]
			var pb: Array = pts_b[pts_b.size() / 2]
			targets.append([wtag, Vector2(float(pb[0]), float(pb[1]))])

	var hub_jobs: Array = []
	for T_pair: Array in targets:
		var wps_h := _route_on_ways(ways, hub, T_pair[1] as Vector2)
		if wps_h.size() < 2:
			hub_jobs.append({
				"name": "%s Landing -> %s (disconnected)" % [key, str(T_pair[0])],
				"waypoints": PackedVector3Array([_town_to_global(Vector3(hub.x, _town_walk_h(hub.x, hub.y), hub.y)), _town_to_global(Vector3(9999.0, 0.0, 9999.0))]),
				"start_y_glob": _town_to_global(Vector3(hub.x, _town_walk_h(hub.x, hub.y), hub.y)).y,
				"tol_xz": 1.8,
			})
		else:
			hub_jobs.append({
				"name": "%s Landing -> %s" % [key, str(T_pair[0])],
				"waypoints": wps_h,
				"start_y_glob": wps_h[0].y,
				"tol_xz": 2.0,
				"check_line": true,
				"max_off": 7.5,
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
	ok("%s: continuous walker reachability from Landing to all %d civic/trade/bench landmarks" % [key, targets.size()],
		targets.size() >= 3 and hub_bad.is_empty(),
		"%d failed: %s" % [hub_bad.size(), str(hub_bad)])

	# 3. ELEVATED TERRACE ACCESS FROM GROUND
	var tw_meta: Dictionary = town_node.get_meta("terrace_walk", {}) if town_node.has_meta("terrace_walk") else {}
	var access_jobs: Array = []
	for A_v: Variant in (tw_meta.get("access_routes", []) as Array):
		var A: Dictionary = A_v
		var wps := PackedVector3Array()
		for p_v: Variant in (A["waypoints"] as Array):
			wps.append(_town_to_global(p_v as Vector3))
		access_jobs.append({
			"name": "%s access %s" % [key, str(A["id"])],
			"waypoints": wps,
			"start_y_glob": wps[0].y,
			"deck_y_glob": _town_to_global(Vector3(0.0, float(A["top_y"]), 0.0)).y,
			"tol_xz": 0.95,
		})
	var acc_res := await _drive_batch(access_jobs)
	var acc_bad: Array = []
	for R_v: Variant in acc_res:
		var R: Dictionary = R_v
		var J: Dictionary = R["job"]
		var want_y := float(J["deck_y_glob"])
		var got_y := float((R["end_pos"] as Vector3).y)
		if (not bool(R["reached"])) or absf(got_y - want_y) > DECK_Y_TOL or float(R["max_under"]) > FALL_TOL or int(R["headroom_hits"]) > 0:
			acc_bad.append("%s [reached=%s dy=%.2fm head=%d]" % [
				str(J["name"]), str(R["reached"]), got_y - want_y, int(R["headroom_hits"])])
	ok("%s: all %d elevated civic/work terrace plinths reachable on foot from ground onto deck" % [key, access_jobs.size()],
		access_jobs.size() >= 2 and acc_bad.is_empty(),
		"%d/%d failed, first: %s" % [acc_bad.size(), access_jobs.size(), str(acc_bad.slice(0, 5))])

	# 4. SLOPE-SUNK NON-ATITLAN HOUSE DOORS
	var slope_houses := 0
	var orient_bad: Array = []
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("kind", "")) != "house" or bool(L.get("ruin", false)) or str(L.get("key", "")).begins_with("xa_atl_"):
			continue
		slope_houses += 1
		var ry := float(L.get("ry", 0.0))
		var v := Vector2(sin(ry), cos(ry))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var hd := float(L["d"]) * 0.5
		var gf := _town_h(c.x + v.x * hd, c.y + v.y * hd)
		var gb := _town_h(c.x - v.x * hd, c.y - v.y * hd)
		if (not L.has("base")) or L.has("terrace") or gf > gb + 0.65:
			orient_bad.append("%s (gf=%.1f gb=%.1f)" % [str(L.get("id", "")), gf, gb])
	ok("%s: all %d non-Atitlan live houses sink into terrain facing downhill" % [key, slope_houses],
		slope_houses >= 15 and orient_bad.is_empty(),
		"%d failed: %s" % [orient_bad.size(), str(orient_bad.slice(0, 5))])

	var door_jobs: Array = []
	for HR_v: Variant in (tw_meta.get("house_routes", []) as Array):
		var HR: Dictionary = HR_v
		var wps_d := PackedVector3Array()
		for p_v: Variant in (HR["waypoints"] as Array):
			wps_d.append(_town_to_global(p_v as Vector3))
		door_jobs.append({
			"name": "%s door %s" % [key, str(HR["id"])],
			"waypoints": wps_d,
			"start_y_glob": wps_d[0].y,
			"deck_y_glob": _town_to_global(Vector3(0.0, float(HR["top_y"]), 0.0)).y,
			"tol_xz": 0.95,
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
	ok("%s: all %d slope-sunk house front doors physically reachable onto threshold with >= %.1f m headroom" % [key, door_jobs.size(), HEADROOM_M],
		door_jobs.size() == slope_houses and door_bad.is_empty(),
		"%d/%d failed, first: %s" % [door_bad.size(), door_jobs.size(), str(door_bad.slice(0, 5))])

	if run_negatives:
		await _run_wall_and_negatives(key, lots, ways, access_jobs)

	# Unmount this town before moving collision patch to the next North-Shore town
	town_node.free()
	town_rec["node"] = null
	town_node = null
	await physics_frame


func _run_wall_and_negatives(key: String, lots: Array, ways: Array, access_jobs: Array) -> void:
	var wall_jobs: Array = []
	# First pick plinth-deck buildings (civic/work without `base`, standing on a flat PlinthColliders deck at L.y) so disabling TownColliders walks straight across the flat deck into `c`
	for pass_i in range(2):
		for L_v: Variant in lots:
			if wall_jobs.size() >= 6:
				break
			var L: Dictionary = L_v
			if bool(L.get("water", false)) or bool(L.get("ruin", false)) or bool(L.get("bridge", false)) or str(L.get("kind", "")) == "stall":
				continue
			var on_deck := not L.has("base")
			if pass_i == 0 and not on_deck:
				continue
			if pass_i == 1 and on_deck:
				continue
			if float(L.get("w", 0.0)) < 7.0 or float(L.get("d", 0.0)) < 7.0:
				continue
			var ry := float(L.get("pry", L.get("ry", 0.0))) if on_deck else float(L.get("ry", 0.0))
			var v := Vector2(sin(ry), cos(ry))
			var c := Vector2(float(L["x"]), float(L["z"]))
			var p_start := c + v * (float(L["d"]) * 0.5 + (0.72 if on_deck else 1.15))
			var top_y := (LAKE_LVL + float(L["y"]) - 0.04) if on_deck else _town_h(p_start.x, p_start.y)
			wall_jobs.append({
				"name": "wall " + str(L["id"]),
				"waypoints": PackedVector3Array([
					_town_to_global(Vector3(p_start.x, top_y, p_start.y)),
					_town_to_global(Vector3(c.x, top_y, c.y)),
				]),
				"start_y_glob": _town_to_global(Vector3(p_start.x, top_y, p_start.y)).y,
				"tol_xz": 0.9,
			})
	var wall_res := await _drive_batch(wall_jobs)
	var penetrated := 0
	for R_v: Variant in wall_res:
		if bool((R_v as Dictionary)["reached"]):
			penetrated += 1
	ok("%s: solid building walls (TownColliders) stop walkers outside all %d sampled houses" % [key, wall_jobs.size()],
		wall_jobs.size() >= 4 and penetrated == 0, "%d penetrated" % penetrated)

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

	var w0_pts: Array = (ways[0] as Dictionary)["pts"]
	for W_v2: Variant in ways:
		var pts_cand: Array = (W_v2 as Dictionary)["pts"]
		if pts_cand.size() >= 5:
			w0_pts = pts_cand
			break
	var p_a := Vector2(float(w0_pts[1][0]), float(w0_pts[1][1]))
	var p_b := Vector2(float(w0_pts[3][0]), float(w0_pts[3][1]))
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

	var pc_body := town_node.get_node_or_null("PlinthColliders") as StaticBody3D
	if pc_body != null and not access_jobs.is_empty():
		var pick: Dictionary = access_jobs[0]
		for AJ_v: Variant in access_jobs:
			var AJ: Dictionary = AJ_v
			if float(AJ["deck_y_glob"]) - float(AJ["start_y_glob"]) > 1.2:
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
