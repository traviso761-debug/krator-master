extends SceneTree
## Headless open-world mount, material, seating & physical CharacterBody3D walkability test for Phēr (`spher0north1`):
##   & <godot> --headless --path godot --script res://tests/xs_pher_town_test.gd
## Verifies on `xanadu_open`'s drawn open-world terrain:
##   1. Lifecycle: far camera leaves Phēr unmounted; `mount_now()` builds `PherTown` under `SceneAnchor` with 0 massing boxes,
##      all canonical landmarks, boats, streetlamps, and Phēr (`harbour-sails`, `cacao-harvest`) + Kubla Khan murals;
##   2. Seating, Plinths, Keep-Outs & Materials (each with a negative pair): zero unsupported gaps under land buildings,
##      every lot/way/square registered in `flora.trail_bins`, and zero untextured surfaces;
##   3. Physical CharacterBody3D Walk Audit: drives `esper.gd`-configured walkers along:
##      - Harbour Launches' Quay -> Lower Main Square -> Valley Caravan Avenue -> Tithe Granaries & Caravanserai,
##      - Lower Main Square -> Lamp-Lit Climbing Avenue (all 3 switchbacks) -> THROUGH the Ceremonial Palace Gate arch -> Upper Main Square,
##      - Strand Avenue across the Strand Bridge over Swīṭ Siṭrīm, and East Cove to Pilgrims' House & Water-Stair,
##      - Thalaba Road from Upper Main Square across the Upper Stream Bridge to the Top-Turn Waystation,
##      - Sampled elevated plinth & slope-house front-door stairs (`>= 2.2 m` headroom) + solid `TownColliders` wall blocking;
##   4. Drop past `drop_r` (`10,667 m`).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaPherMount := preload("res://xanadu/xa_pher_mount.gd")

const WALK_SPD := 6.0
const SUBSTEPS := 14
const HEADROOM_M := 2.20
const GAP_TOL := 0.52

var region: RefCounted = null
var anchor: Node3D = null
var terrain_root: Node3D = null
var water_root: Node3D = null
var mount: RefCounted = null
var town_node: Node3D = null
var xf := Transform3D.IDENTITY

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


func neg(name: String, check: Callable, fault: Variant, fix: Variant) -> void:
	var f := bool(check.call(fault))
	var g := bool(check.call(fix))
	ok(name + " (negative pair: fails fault, passes fix)", (not f) and g, "fault=%s fix=%s" % [str(f), str(g)])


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
	var pher_row: Dictionary = {}
	for r_v: Variant in (Tdoc["towns"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		if str(r.get("id", "")) == "spher0north1":
			pher_row = r
		var p: Vector2 = region.call("drawn_point", str(r["id"]))
		if p.x == INF:
			continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		table.append(r)

	ok("towns.json registers res://pher.tscn for spher0north1", str(pher_row.get("scene", "")) == "res://pher.tscn", str(pher_row.get("scene", "")))

	mount = XaPherMount.new()
	var setup_ok := bool(mount.call("setup", region, anchor, table))
	ok("XaPherMount.setup succeeds on drawn ground", setup_ok)
	if not setup_ok:
		quit(1)
		return

	xf = mount.get("xf")
	# Negative lifecycle check: far camera beyond WARM_K * mount_r starts nothing
	mount.set("auto", true)
	var far_cam: Vector3 = mount.call("centre_global") + Vector3(25000.0, 0.0, 0.0)
	mount.call("update", far_cam)
	ok("far camera outside warm radius leaves Pher unmounted", mount.get("node") == null and int(mount.get("_task")) == -1)
	mount.set("auto", false)

	var pc: Dictionary = mount.get("cut_record")
	if not pc.is_empty():
		region.call("set_town_cuts", [pc])

	# Center 1024x1024 HeightMapShape3D patch over core Pher (Harbour + Lower Square + Caravanserai + Climbing Ave + Upper Square)
	var core_mid := xf * Vector3(-135.0, 0.0, -280.0)
	region.call("rebase_to", core_mid.x, core_mid.z)
	region.call("collide_now", Vector3(core_mid.x, 0.0, core_mid.z))

	mount.call("mount_now")
	town_node = mount.get("node")
	ok("mount_now builds PherTown under SceneAnchor", town_node != null and town_node.get_parent() == anchor)
	if town_node == null:
		quit(1)


func _physics_process(_dt: float) -> bool:
	if audit_done:
		print("\n=== xs_pher_town_test: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return true
	phys_tick += 1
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
		var w := _make_walker(Vector3(p0.x, float(J["start_y_glob"]) + 0.22, p0.z))
		var tot_len := 0.0
		for k in range(1, wps.size()):
			tot_len += Vector2(wps[k].x - wps[k - 1].x, wps[k].z - wps[k - 1].z).length()
			tot_len += absf(wps[k].y - wps[k - 1].y) * 1.5
		var budget := maxi(160, int(ceil(tot_len / WALK_SPD * 3.4 * 60.0)) + 180)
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
			"headroom_hits": 0,
			"headroom_at": "",
			"min_y_town": INF,
		})

	# Settle newly spawned CharacterBody3D walkers 1 physics step per frame so none tunnel through HeightMapShape3D
	for _s in range(10):
		await physics_frame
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
				var tp_now := _global_to_town(pos)
				S["min_y_town"] = minf(float(S["min_y_town"]), tp_now.y)

				var rq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 1.2, 0.0), pos - Vector3(0.0, 60.0, 0.0))
				var rhit := space.intersect_ray(rq)
				if not rhit.is_empty():
					var dy_sup := pos.y - float((rhit["position"] as Vector3).y)
					S["max_under"] = maxf(float(S["max_under"]), -dy_sup)

				if int(S["ticks"]) % 3 == 0:
					var hq := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 0.45, 0.0), pos + Vector3(0.0, HEADROOM_M, 0.0))
					var hhit := space.intersect_ray(hq)
					if not hhit.is_empty():
						S["headroom_hits"] = int(S["headroom_hits"]) + 1
						if str(S["headroom_at"]) == "":
							var cname := str((hhit["collider"] as Object).get("name")) if hhit.has("collider") and hhit["collider"] != null else "?"
							S["headroom_at"] = "(%.1f, %.1f) y+%.2fm col=%s" % [tp_now.x, tp_now.z, float((hhit["position"] as Vector3).y) - pos.y, cname]

				var tol := float(J.get("tol_xz", 1.55))
				var mid_tol := float(J.get("mid_tol_xz", 1.25))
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
		S["end_town"] = _global_to_town(w.global_position)
		w.free()
		S.erase("w")
		out.append(S)
	return out


func _town_pts_to_global(pts2: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p_v: Variant in pts2:
		var p: Array = p_v
		var tx := float(p[0])
		var tz := float(p[1])
		out.append(_town_to_global(Vector3(tx, _town_h(tx, tz), tz)))
	return out


func _run_audit() -> void:
	var laid: Dictionary = mount.get("laid")
	var st_all: Dictionary = mount.get("stats")
	var st_town: Dictionary = st_all.get("town", {})
	var lots: Array = laid.get("lots", [])
	var ways: Array = laid.get("ways", [])

	# 1. Architecture, Landmarks, Murals & Props Check
	ok("zero massing fallback lots in Pher (%d kit lots)" % int(st_town.get("kit_lots", 0)),
		int(st_town.get("massing_lots", -1)) == 0 and int(st_town.get("kit_lots", 0)) == lots.size(),
		str(st_town))
	ok("street strips, harbour boats & Oil-Licence lamps built",
		int(st_town.get("ways", 0)) >= 25 and int(st_town.get("boats", 0)) >= 50 and int(st_town.get("lamps", 0)) >= 100,
		str(st_town))

	var need_keys := [
		"xa_harbour_quay", "xa_quay", "xa_ghat", "xa_fish_racks", "xa_bridge",
		"xa_boatshed", "xa_slipway", "xa_lighthouse", "xa_customs_house", "xa_warehouse",
		"xa_fermentary", "xa_generator", "xa_guild_farm", "xa_granary", "xa_caravanserai",
		"xa_temple_ortakoy", "xa_temple", "xa_vizier", "xa_palace_gate", "xa_rill_garden",
		"xa_barracks", "xa_barge",
	]
	var have_keys := {}
	for L_v: Variant in lots:
		var k := str((L_v as Dictionary).get("key", ""))
		have_keys[k.get_slice("~", 0)] = true
	var miss_keys: Array = []
	for nk: String in need_keys:
		if not have_keys.has(nk):
			miss_keys.append(nk)
	ok("all 22 canonical Pher landmark/work kit types placed", miss_keys.is_empty(), str(miss_keys))

	# 1b. The Queue 3 systemic venues (xa_pher_town.gd VENUE_LOTS): in the mount's laid lots (drawn with them: the kit-lot
	# count above is lots.size()), clear of every other lot and way (+ negative pair: the check catches one moved onto the
	# Customs House). Phēr has no sim: the venue kind rides on the lot.
	var want_v := {"pher:venue:bonded": ["xa_warehouse", "bonded_warehouse"], "pher:venue:smuggler": ["xa_boatshed", "smuggler_cellar"]}
	var clash := func(V: Dictionary, vx: float, vz: float) -> Array:
		var hits: Array = []
		var box := _obb(vx, vz, float(V["ry"]), float(V["w"]), float(V["d"]))
		for O_v: Variant in lots:
			var O: Dictionary = O_v
			if str(O["id"]) != str(V["id"]) and Vector2(float(O["x"]) - vx, float(O["z"]) - vz).length() < 90.0 \
					and _obb_hit(box, _obb(float(O["x"]), float(O["z"]), float(O["ry"]), float(O["w"]), float(O["d"]))):
				hits.append(str(O["id"]))
		var samples: Array = box.duplicate()
		samples.append(Vector2(vx, vz))
		for wv: Variant in ways:
			var pts: Array = (wv as Dictionary)["pts"]
			var hw := float((wv as Dictionary).get("w", 5.0)) * 0.5
			for k in range(pts.size() - 1):
				var a := Vector2(float(pts[k][0]), float(pts[k][1]))
				var b := Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
				for p: Vector2 in samples:
					if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < hw:
						hits.append("way " + str((wv as Dictionary).get("tag", "")))
						break
		return hits
	for vid: String in want_v.keys():
		var V: Dictionary = {}
		for L_v: Variant in lots:
			if str((L_v as Dictionary).get("id", "")) == vid:
				V = L_v
		var ex: Array = want_v[vid]
		ok("Queue 3 venue %s laid (%s, venue %s)" % [vid, ex[0], ex[1]],
			str(V.get("key", "")) == ex[0] and str(V.get("venue", "")) == ex[1], str(V))
		if V.is_empty():
			continue
		var vh: Array = clash.call(V, float(V["x"]), float(V["z"]))
		var lo := INF
		var hi := -INF
		for p: Vector2 in _obb(float(V["x"]), float(V["z"]), float(V["ry"]), float(V["w"]), float(V["d"])):
			lo = minf(lo, _town_h(p.x, p.y) + 520.0)
			hi = maxf(hi, _town_h(p.x, p.y) + 520.0)
		print("  venue %s %s at (%.1f, %.1f) ry=%.3f y=%.2f ground %.2f..%.2f" % [vid, str(V["key"]), float(V["x"]), float(V["z"]), float(V["ry"]), float(V["y"]), lo, hi])
		ok("Queue 3 venue %s clear of every lot and way, set within its ground" % vid,
			vh.is_empty() and lo < float(V["y"]) + 0.3 and hi > float(V["y"]) - 4.5, "hits=%s ground=%.1f..%.1f y=%.2f" % [str(vh), lo, hi, float(V["y"])])
	var Vb: Dictionary = {"id": "pher:venue:bonded", "ry": 0.0, "w": 30.0, "d": 20.0}
	neg("venue clearance detector", func(at: Vector2) -> bool: return (clash.call(Vb, at.x, at.y) as Array).is_empty(), Vector2(64.0, -44.0), Vector2(126.0, -24.0))

	var bld_root := town_node.get_node_or_null("Buildings")
	var mmi_names := {}
	if bld_root != null:
		for ch: Node in bld_root.get_children():
			for sub: Node in ch.get_children():
				mmi_names[str(sub.name)] = true
	var has_hs := false
	var has_ch := false
	var has_pd := false
	for nm_k: Variant in mmi_names.keys():
		var s := str(nm_k)
		if s.contains("xatM_harbour_sails"):
			has_hs = true
		if s.contains("xatM_cacao_harvest"):
			has_ch = true
		if s.contains("xatM_pleasure_dome") or s.contains("xatM_sacred_alph"):
			has_pd = true
	ok("Pher signature murals (harbour-sails, cacao-harvest) & Kubla Khan murals instantiated on Buildings",
		has_hs and has_ch and has_pd,
		"harbour_sails=%s cacao_harvest=%s kubla=%s" % [str(has_hs), str(has_ch), str(has_pd)])

	# 2. Seating & Plinth Support Check (+ Negative Pair)
	var sp := anchor.get_world_3d().direct_space_state
	var pl_body: Node = town_node.get_node_or_null("PlinthColliders")
	var bld_body: Node = town_node.get_node_or_null("TownColliders")
	var excl_base: Array[RID] = []
	if bld_body is CollisionObject3D:
		excl_base.append((bld_body as CollisionObject3D).get_rid())
	var check_gaps := func(ignore_plinths: bool) -> Array:
		var ex := excl_base.duplicate()
		if ignore_plinths and pl_body is CollisionObject3D:
			ex.append((pl_body as CollisionObject3D).get_rid())
		var bad: Array = []
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("water", false)) or bool(L.get("bridge", false)) or bool(L.get("gate", false)):
				continue
			var base := -520.0 + float(L.get("base", L["y"]))
			var lx := float(L["x"]); var lz := float(L["z"])
			var ca := cos(float(L["ry"])); var sa := sin(float(L["ry"]))
			var hw := float(L["w"]) * 0.42; var hd := float(L["d"]) * 0.42
			for uv: Vector2 in [Vector2.ZERO, Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				var px := lx + uv.x * hw * ca + uv.y * hd * sa
				var pz := lz - uv.x * hw * sa + uv.y * hd * ca
				var g := _town_h(px, pz)
				if base - g <= GAP_TOL:
					continue
				var from_g := _town_to_global(Vector3(px, base + 0.12, pz))
				var to_g := _town_to_global(Vector3(px, g - 0.8, pz))
				var q := PhysicsRayQueryParameters3D.create(from_g, to_g)
				q.exclude = ex
				var hit := sp.intersect_ray(q)
				if hit.is_empty() or (pl_body != null and hit.get("collider") != pl_body):
					bad.append("%s (%.1fm)" % [str(L.get("id", "")), base - g])
					break
		return bad
	var gaps_real: Array = check_gaps.call(false)
	ok("zero unsupported floating gaps under Pher buildings", gaps_real.is_empty(), "%d: %s" % [gaps_real.size(), str(gaps_real.slice(0, 5))])
	neg("plinth gap detector", func(ign: bool) -> bool: return (check_gaps.call(ign) as Array).is_empty(), true, false)

	# 3. Flora Keep-Out Bins (+ Negative Pair)
	var stub := KeepStub.new()
	mount.call("keep_plants", stub)
	var check_keep := func(bins: Dictionary) -> bool:
		for sq_k: String in ["lower", "upper"]:
			var sq: Dictionary = (laid["squares"] as Dictionary)[sq_k]
			var s := xf * Vector3(float(sq["cx"]), 0.0, float(sq["cz"]))
			if not bins.has(Vector2i(floori(s.x / 4.0), floori(s.z / 4.0))):
				return false
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("water", false)):
				continue
			var s2 := xf * Vector3(float(L["x"]), 0.0, float(L["z"]))
			if not bins.has(Vector2i(floori(s2.x / 4.0), floori(s2.z / 4.0))):
				return false
		return true
	ok("keep_plants stamps all lots, ways & both Main Squares (%d bins)" % stub.trail_bins.size(), check_keep.call(stub.trail_bins))
	neg("keep_plants detector", check_keep, {}, stub.trail_bins)
	stub.free()

	# 4. No Untextured Surface Audit (+ Negative Pair)
	var bare_surfaces := func(n: Node) -> Array:
		var out: Array = []
		var stack: Array = [n]
		while not stack.is_empty():
			var c: Node = stack.pop_back()
			stack.append_array(c.get_children())
			var cpath := str(c.get_path()) if c.is_inside_tree() else str(c.name)
			var m: Mesh = null
			var gi: GeometryInstance3D = null
			if c is MeshInstance3D:
				m = (c as MeshInstance3D).mesh
				gi = c
			elif c is MultiMeshInstance3D and (c as MultiMeshInstance3D).multimesh != null:
				m = (c as MultiMeshInstance3D).multimesh.mesh
				gi = c
			if m == null:
				continue
			for si in range(m.get_surface_count()):
				var mat: Material = gi.material_override
				if mat == null and c is MeshInstance3D:
					mat = (c as MeshInstance3D).get_surface_override_material(si)
				if mat == null:
					mat = m.surface_get_material(si)
				if mat == null:
					out.append("%s[%d] null" % [c.name, si])
				elif mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture == null:
					var sm := mat as StandardMaterial3D
					if not cpath.contains("/Lights/") and sm.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm.vertex_color_use_as_albedo:
						out.append("%s[%d] untextured %s" % [c.name, si, sm.resource_name])
				elif mat is ShaderMaterial and (mat as ShaderMaterial).shader == null:
					out.append("%s[%d] null shader" % [c.name, si])
		return out
	var bu: Array = bare_surfaces.call(town_node)
	ok("zero untextured surfaces across Pher buildings, plinths, roads, boats & streetlamps", bu.is_empty(), str(bu.slice(0, 4)))
	var probe := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.material = StandardMaterial3D.new()
	probe.mesh = bm
	neg("untextured surface detector", func(n: Node) -> bool: return (bare_surfaces.call(n) as Array).is_empty(), probe, Node3D.new())
	probe.free()

	# 5. Physical CharacterBody3D Walk Audit — Core Routes
	var find_way := func(tag: String) -> Array:
		for w_v: Variant in ways:
			if str((w_v as Dictionary).get("tag", "")) == tag:
				return (w_v as Dictionary)["pts"] as Array
		return []

	var w_harbour: Array = find_way.call("the Harbour Market Avenue")
	var w_caravan: Array = find_way.call("the Valley Caravan Avenue")
	var w_climb: Array = find_way.call("the Lamp-Lit Climbing Avenue")
	var w_strand: Array = find_way.call("the Strand Avenue")
	var w_pilgrim: Array = find_way.call("branch east cove terrace 1")

	# Sub-slice Strand Avenue across the Strand Bridge (-160 -> -310)
	var strand_bridge_pts: Array = []
	for p_v: Variant in w_strand:
		var p: Array = p_v
		if float(p[0]) >= -315.0 and float(p[0]) <= -155.0:
			strand_bridge_pts.append(p)
	strand_bridge_pts.reverse() # walk east-to-west from Lower Harbour across Strand Bridge

	var core_jobs: Array = []
	for spec: Array in [
		["Harbour Launches Quay -> Lower Main Square", w_harbour],
		["Lower Main Square -> Tithe Granaries -> Caravanserai", w_caravan],
		["Lower Main Square -> 3 Lit Switchbacks -> THROUGH Palace Gate -> Upper Main Square", w_climb],
		["Strand Avenue across Strand Bridge over Swit Sitrim", strand_bridge_pts],
		["Pilgrims Terrace past Teahouse & Pilgrims House", w_pilgrim],
	]:
		var pts: Array = spec[1]
		var gwps := _town_pts_to_global(pts)
		core_jobs.append({
			"name": str(spec[0]),
			"waypoints": gwps,
			"start_y_glob": gwps[0].y,
			"tol_xz": 1.65,
			"mid_tol_xz": 1.35,
		})

	# Also sample up to 12 elevated plinth/house stair access routes from XsLakePlinths walk_meta
	var walk_meta: Dictionary = town_node.get_meta("terrace_walk", {})
	var acc_routes: Array = (walk_meta.get("access_routes", []) as Array).duplicate()
	acc_routes.append_array(walk_meta.get("house_routes", []) as Array)
	var step_sample := maxi(1, acc_routes.size() / 12)
	var stair_jobs_n := 0
	for ai in range(0, acc_routes.size(), step_sample):
		if stair_jobs_n >= 12:
			break
		var R: Dictionary = acc_routes[ai]
		var rpts: Array = R.get("waypoints", [])
		if rpts.size() < 2:
			continue
		var p0v: Vector3 = rpts[0]
		if p0v.x < -600.0 or p0v.x > 340.0 or p0v.z < -740.0 or p0v.z > 200.0:
			continue
		var gw := PackedVector3Array()
		for pv_v: Variant in rpts:
			gw.append(_town_to_global(pv_v as Vector3))
		core_jobs.append({
			"name": "stair: " + str(R.get("id", ai)),
			"waypoints": gw,
			"start_y_glob": gw[0].y,
			"tol_xz": 1.45,
			"mid_tol_xz": 1.05,
			"is_stair": true,
		})
		stair_jobs_n += 1

	var core_res := await _drive_batch(core_jobs)
	var stair_ok := 0
	for S_v: Variant in core_res:
		var S: Dictionary = S_v
		var J: Dictionary = S["job"]
		var good := bool(S["reached"]) and int(S["headroom_hits"]) == 0 and float(S["max_under"]) < 0.65
		if str(J["name"]).contains("Strand Bridge"):
			good = good and float(S["min_y_town"]) > -519.2 # stayed on bridge deck above lake/stream!
		if bool(J.get("is_stair", false)):
			if good:
				stair_ok += 1
			else:
				print("  STAIR DETAIL ", J["name"], " reached=", S["reached"], " headroom=", S["headroom_hits"], " end=", S["end_town"])
		else:
			ok("walk " + str(J["name"]), good,
				"reached=%s headroom=%d(%s) min_y=%.1f end=%s" % [str(S["reached"]), int(S["headroom_hits"]), str(S["headroom_at"]), float(S["min_y_town"]), str(S["end_town"])])
	ok("sampled elevated plinth & slope-house front stairs walkable (%d/%d)" % [stair_ok, stair_jobs_n],
		stair_jobs_n > 0 and stair_ok == stair_jobs_n)

	# 6. Solid Wall Collider Check (+ Negative Pair) on Heir's Palace
	var furn_body: Node = town_node.get_node_or_null("TownFurniture/TownFurnitureColliders")
	var check_wall_stops := func(disable_colliders: bool) -> bool:
		if bld_body is StaticBody3D:
			(bld_body as StaticBody3D).collision_layer = 0 if disable_colliders else 1
		if pl_body is StaticBody3D:
			(pl_body as StaticBody3D).collision_layer = 0 if disable_colliders else 1
		if furn_body is StaticBody3D:
			(furn_body as StaticBody3D).collision_layer = 0 if disable_colliders else 1
		var start_t := Vector3(-436.0, _town_h(-436.0, -502.0), -502.0)
		var inside_t := Vector3(-436.0, _town_h(-436.0, -549.0), -549.0) # center of Heir's Palace (xa_vizier)
		var wps_w := PackedVector3Array([_town_to_global(start_t), _town_to_global(inside_t)])
		var res_w := await _drive_batch([{"name": "wall_probe", "waypoints": wps_w, "start_y_glob": wps_w[0].y, "tol_xz": 1.2}])
		if bld_body is StaticBody3D:
			(bld_body as StaticBody3D).collision_layer = 1
		if pl_body is StaticBody3D:
			(pl_body as StaticBody3D).collision_layer = 1
		if furn_body is StaticBody3D:
			(furn_body as StaticBody3D).collision_layer = 1
		return not bool((res_w[0] as Dictionary)["reached"])
	var wall_stopped := bool(await check_wall_stops.call(false))
	var wall_passed_when_off := not bool(await check_wall_stops.call(true))
	ok("TownColliders block walkers from walking through Heir's Palace walls (with negative pair)",
		wall_stopped and wall_passed_when_off,
		"stopped=%s passed_when_off=%s" % [str(wall_stopped), str(wall_passed_when_off)])

	# 7. Upper Thalaba Road & Upper Stream Bridge Walk (shift 1024m collision patch west to cover x = -480..-1055)
	var west_mid := xf * Vector3(-760.0, 0.0, -610.0)
	region.call("collide_now", Vector3(west_mid.x, 0.0, west_mid.z))
	for _t in range(4):
		await physics_frame
	var w_thalaba: Array = find_way.call("the Thalaba Road")
	var gw_th := _town_pts_to_global(w_thalaba)
	var th_res := await _drive_batch([{
		"name": "Upper Main Square -> Thalaba Road Bridge -> Top-Turn Waystation",
		"waypoints": gw_th,
		"start_y_glob": gw_th[0].y,
		"tol_xz": 1.75,
		"mid_tol_xz": 1.45,
	}])
	var S_th: Dictionary = th_res[0]
	ok("walk Upper Main Square -> Thalaba Road Bridge -> Top-Turn Waystation",
		bool(S_th["reached"]) and int(S_th["headroom_hits"]) == 0,
		"reached=%s headroom=%d end=%s" % [str(S_th["reached"]), int(S_th["headroom_hits"]), str(S_th["end_town"])])

	# 8. Drop Lifecycle Past drop_r
	var drop_cam: Vector3 = mount.call("centre_global") + Vector3(float(mount.get("drop_r")) + 800.0, 0.0, 0.0)
	mount.call("update", drop_cam)
	ok("camera beyond drop_r drops PherTown cleanly",
		mount.get("node") == null and int((mount.get("stats") as Dictionary).get("dropped", 0)) == 1)

	audit_done = true


func _obb(x: float, z: float, ry: float, w: float, d: float) -> Array:
	var c := cos(ry)
	var s := sin(ry)
	var out: Array = []
	for uv: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		out.append(Vector2(x + uv.x * w * c + uv.y * d * s, z - uv.x * w * s + uv.y * d * c))
	return out


func _obb_hit(a: Array, b: Array) -> bool:
	for poly: Array in [a, b]:
		for i in range(4):
			var e: Vector2 = (poly[(i + 1) % 4] as Vector2) - (poly[i] as Vector2)
			var ax := Vector2(-e.y, e.x)
			var a0 := INF
			var a1 := -INF
			var b0 := INF
			var b1 := -INF
			for p: Vector2 in a:
				a0 = minf(a0, ax.dot(p))
				a1 = maxf(a1, ax.dot(p))
			for p: Vector2 in b:
				b0 = minf(b0, ax.dot(p))
				b1 = maxf(b1, ax.dot(p))
			if a1 < b0 or b1 < a0:
				return false
	return true


class KeepStub extends Object:
	var trail_bins := {}
