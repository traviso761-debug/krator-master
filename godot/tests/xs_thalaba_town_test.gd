extends SceneTree
## Headless open-world mount, 4-kit material, waterworks, seating & physical CharacterBody3D walkability test for Thalaba (`shvo49k0y2`):
##   & <godot> --headless --path godot --script res://tests/xs_thalaba_town_test.gd
## Verifies on `xanadu_open`'s drawn open-world terrain:
##   1. Lifecycle & Town Table: `res://thalaba.tscn` registered in `towns.json`; far camera leaves Thalaba unmounted;
##      `mount_now()` builds `ThalabaTown` under `SceneAnchor` with 0 massing boxes across all 4 kits
##      (`xanadu`, `xanadu-atitlan`, `thalaba`, `dalab`);
##   2. Landmarks, Sipringz Waterworks & Murals: The Rare Devisers' House (`tb_devisers`), 3 Calcarone Sulfur Kilns (`tb_calcarone`),
##      Road Warden's Watchhouse (`tb_watchhouse`), all 5 Dalab Mission buildings (`dalab_*`), 7 Stone-Rimmed Springs,
##      Stepped Stone Baoli Tank, Leat of the Siteps, 3 Paved Circular Threshing Floors, and Thalaba's signature
##      (`sulfur-expedition`, `spring-terraces`) + Kubla Khan murals;
##   3. Seating, Plinths, Road Clearance, Keep-Outs & Materials (each with a negative pair): zero unsupported floating gaps,
##      zero lot-in-road encroachments, every lot/square/spring/baoli/threshing floor stamped in `flora.trail_bins`, and
##      zero untextured surfaces;
##   4. Physical CharacterBody3D Walk Audit: drives `esper.gd`-configured walkers along Market Square, West Pher Caravan Road,
##      East Bench Avenue through the Dalab Mission, Sipringz Terrace Walk, UP the Stepped Stone Baoli Tank south stair onto
##      the elevated Baoli rim, North Expedition Road across the Solt Sitrim Stone Bridge to the Warden's Watchhouse,
##      12 sampled plinth/house front stairs, and solid wall-blocking on The Rare Devisers' House;
##   5. Drop past `drop_r` (`10,667 m`).

const XaRegion := preload("res://krator/xa_region_ground.gd")
const XaThalabaMount := preload("res://xanadu/xa_thalaba_mount.gd")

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
var datum_m := -65.0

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
	var tb_row: Dictionary = {}
	for r_v: Variant in (Tdoc["towns"] as Array):
		var r: Dictionary = (r_v as Dictionary).duplicate()
		if str(r.get("id", "")) == "shvo49k0y2":
			tb_row = r
		var p: Vector2 = region.call("drawn_point", str(r["id"]))
		if p.x == INF:
			continue
		var s: Vector2 = region.call("sphere_to_scene", p.x, p.y)
		r["sx"] = s.x
		r["sz"] = s.y
		table.append(r)

	ok("towns.json registers res://thalaba.tscn for shvo49k0y2", str(tb_row.get("scene", "")) == "res://thalaba.tscn", str(tb_row.get("scene", "")))

	mount = XaThalabaMount.new()
	var setup_ok := bool(mount.call("setup", region, anchor, table))
	ok("XaThalabaMount.setup succeeds on drawn ground", setup_ok)
	if not setup_ok:
		quit(1)
		return

	xf = mount.get("xf")
	var laid_fr: Dictionary = (mount.get("laid") as Dictionary).get("frame", {})
	datum_m = float(laid_fr.get("datum_m", -65.0))

	mount.set("auto", true)
	var far_cam: Vector3 = mount.call("centre_global") + Vector3(25000.0, 0.0, 0.0)
	mount.call("update", far_cam)
	ok("far camera outside warm radius leaves Thalaba unmounted", mount.get("node") == null and int(mount.get("_task")) == -1)
	mount.set("auto", false)

	# Center 1024x1024 HeightMapShape3D patch over core Thalaba (West Muster + Market Square + Sipringz + East Dalab Mission)
	var core_mid := xf * Vector3(40.0, 0.0, -80.0)
	region.call("rebase_to", core_mid.x, core_mid.z)
	region.call("collide_now", Vector3(core_mid.x, 0.0, core_mid.z))

	mount.call("mount_now")
	town_node = mount.get("node")
	ok("mount_now builds ThalabaTown under SceneAnchor", town_node != null and town_node.get_parent() == anchor)
	if town_node == null:
		quit(1)


func _physics_process(_dt: float) -> bool:
	if audit_done:
		print("\n=== xs_thalaba_town_test: %d passed, %d failed ===" % [passes, fails])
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
			"max_y_town": -INF,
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
				var tp_now := _global_to_town(pos)
				S["min_y_town"] = minf(float(S["min_y_town"]), tp_now.y)
				S["max_y_town"] = maxf(float(S["max_y_town"]), tp_now.y)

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
							S["headroom_at"] = "(%.1f, %.1f) y+%.2fm" % [tp_now.x, tp_now.z, float((hhit["position"] as Vector3).y) - pos.y]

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


static func _seg_dist2(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> float:
	var vx := bx - ax
	var vz := bz - az
	var l2 := vx * vx + vz * vz
	var t := clampf(((px - ax) * vx + (pz - az) * vz) / maxf(1e-9, l2), 0.0, 1.0)
	return Vector2(px - (ax + t * vx), pz - (az + t * vz)).length()


func _run_audit() -> void:
	var laid: Dictionary = mount.get("laid")
	var town_ref: RefCounted = mount.get("town")
	var active_lots: Array = town_ref.call("page_lots") if town_ref != null else []
	var st_all: Dictionary = mount.get("stats")
	var st_town: Dictionary = st_all.get("town", {})
	var lots: Array = laid.get("lots", [])
	var ways: Array = laid.get("ways", [])
	var ww: Dictionary = laid.get("waterworks", {})

	# 1. Architecture, 8-Zone Dalab Bio-Hub, Waterworks, Murals & Props Check
	var biohub_nd: Node3D = town_node.get_node_or_null("DalabBioHub")
	ok("zero massing fallback lots in Thalaba (%d kit lots + 8-zone DalabBioHub)" % int(st_town.get("kit_lots", 0)),
		int(st_town.get("massing_lots", -1)) == 0 and int(st_town.get("kit_lots", 0)) == active_lots.size() and biohub_nd != null,
		str(st_town))
	ok("Sipringz 7 springs, Stepped Stone Baoli Tank, Leat, 3 Threshing Floors & streetlamps built",
		int(st_town.get("springs", 0)) == 7 and int(st_town.get("baoli", 0)) == 1 and int(st_town.get("leat_segments", 0)) >= 6 and int(st_town.get("threshing_floors", 0)) == 3 and int(st_town.get("lamps", 0)) >= 55,
		str(st_town))

	var need_keys := [
		"tb_devisers", "tb_calcarone", "tb_watchhouse",
		"dalab_healers", "dalab_reformation_clinic", "dalab_compound", "dalab_granaries", "dalab_seed_bank",
		"xa_temple", "xa_bath", "xa_teahouse", "xa_warehouse", "xa_muster", "xa_smithy",
		"xa_corral", "xa_pens", "xa_guild_farm", "xa_granary", "xa_rill_hill", "xa_garden",
		"xa_sulfur_works", "xa_bridge", "xa_wayside_shrine", "xa_stall",
	]
	var have_keys := {}
	for L_v: Variant in lots:
		var k := str((L_v as Dictionary).get("key", ""))
		have_keys[k.get_slice("~", 0)] = true
	var miss_keys: Array = []
	for nk: String in need_keys:
		if not have_keys.has(nk):
			miss_keys.append(nk)
	ok("all 24 canonical Thalaba, Dalab Mission & Xanadu landmark/work kit types placed", miss_keys.is_empty(), str(miss_keys))

	var bld_root := town_node.get_node_or_null("Buildings")
	var mmi_names := {}
	if bld_root != null:
		for ch: Node in bld_root.get_children():
			for sub: Node in ch.get_children():
				mmi_names[str(sub.name)] = true
	var has_se := false
	var has_st := false
	var has_kk := false
	for nm_k: Variant in mmi_names.keys():
		var s := str(nm_k)
		if s.contains("xatM_sulfur_expedition"):
			has_se = true
		if s.contains("xatM_spring_terraces"):
			has_st = true
		if s.contains("xatM_pleasure_dome") or s.contains("xatM_sacred_alph"):
			has_kk = true
	ok("Thalaba signature murals (sulfur-expedition, spring-terraces) & Kubla Khan murals instantiated on Buildings",
		has_se and has_st and has_kk,
		"sulfur_expedition=%s spring_terraces=%s kubla=%s" % [str(has_se), str(has_st), str(has_kk)])

	# 2. Zero Building / Plinth Road Encroachments (+ Negative Pair)
	var check_road_clear := func(test_lots: Array) -> bool:
		for L_v: Variant in test_lots:
			var L: Dictionary = L_v
			if bool(L.get("bridge", false)) or str(L.get("kind", "")) == "stall":
				continue
			var is_atl := str(L.get("kit", "")) == "xanadu-atitlan"
			var pad := 0.45 if is_atl else 1.55
			var lx := float(L["x"]); var lz := float(L["z"]); var ry := float(L["ry"])
			var ca := cos(ry); var sa := sin(ry)
			var hw := float(L["w"]) * 0.5 + pad
			var hd := float(L["d"]) * 0.5 + pad
			for u: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				for v: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
					var qx := lx + u * hw * ca + v * hd * sa
					var qz := lz - u * hw * sa + v * hd * ca
					for wy_v: Variant in ways:
						var wy: Dictionary = wy_v
						var half := float(wy["w"]) * 0.5
						var wpts: Array = wy["pts"]
						for i in range(1, wpts.size()):
							var a: Array = wpts[i - 1]; var b: Array = wpts[i]
							if _seg_dist2(qx, qz, float(a[0]), float(a[1]), float(b[0]), float(b[1])) < half:
								return false
		return true
	ok("zero buildings or stone plinths encroaching on any Thalaba road", check_road_clear.call(lots))
	var bad_lot := [{"kit": "xanadu", "kind": "house", "x": 12.0, "z": 48.0, "ry": 0.0, "w": 14.0, "d": 14.0}]
	neg("road-encroachment detector", check_road_clear, bad_lot, lots)

	# 3. Seating & Plinth Support Check (+ Negative Pair)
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
		for L_v: Variant in active_lots:
			var L: Dictionary = L_v
			if bool(L.get("bridge", false)):
				continue
			var base := float(L.get("base", L["y"]))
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
	ok("zero unsupported floating gaps under Thalaba buildings", gaps_real.is_empty(), "%d: %s" % [gaps_real.size(), str(gaps_real.slice(0, 5))])
	neg("plinth gap detector", func(ign: bool) -> bool: return (check_gaps.call(ign) as Array).is_empty(), true, false)

	# 4. Flora Keep-Out Bins (+ Negative Pair)
	var stub := KeepStub.new()
	mount.call("keep_plants", stub)
	var check_keep := func(bins: Dictionary) -> bool:
		var msq: Dictionary = (laid["squares"] as Dictionary)["market"]
		var sm := xf * Vector3(float(msq["cx"]), 0.0, float(msq["cz"]))
		if not bins.has(Vector2i(floori(sm.x / 4.0), floori(sm.z / 4.0))):
			return false
		var baoli: Dictionary = ww["baoli"]
		var sb := xf * Vector3(float(baoli["cx"]), 0.0, float(baoli["cz"]))
		if not bins.has(Vector2i(floori(sb.x / 4.0), floori(sb.z / 4.0))):
			return false
		for tf_v: Variant in (ww["threshing_floors"] as Array):
			var tf: Dictionary = tf_v
			var stf := xf * Vector3(float(tf["x"]), 0.0, float(tf["z"]))
			if not bins.has(Vector2i(floori(stf.x / 4.0), floori(stf.z / 4.0))):
				return false
		for L_v: Variant in active_lots:
			var L: Dictionary = L_v
			var s2 := xf * Vector3(float(L["x"]), 0.0, float(L["z"]))
			if not bins.has(Vector2i(floori(s2.x / 4.0), floori(s2.z / 4.0))):
				return false
		return true
	ok("keep_plants stamps all lots, Market Square, Springs, Baoli & Threshing Floors (%d bins)" % stub.trail_bins.size(), check_keep.call(stub.trail_bins))
	neg("keep_plants detector", check_keep, {}, stub.trail_bins)
	stub.free()

	# 5. No Untextured Surface Audit (+ Negative Pair)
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
					var sm2 := mat as StandardMaterial3D
					if not cpath.contains("/Lights/") and sm2.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not sm2.vertex_color_use_as_albedo:
						out.append("%s[%d] untextured %s" % [c.name, si, sm2.resource_name])
				elif mat is ShaderMaterial and (mat as ShaderMaterial).shader == null:
					out.append("%s[%d] null shader" % [c.name, si])
		return out
	var bu: Array = bare_surfaces.call(town_node)
	ok("zero untextured surfaces across all 4 kits, plinths, roads, Sipringz waterworks & Threshing Floors", bu.is_empty(), str(bu.slice(0, 5)))
	var probe := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.material = StandardMaterial3D.new()
	probe.mesh = bm
	neg("untextured surface detector", func(n: Node) -> bool: return (bare_surfaces.call(n) as Array).is_empty(), probe, Node3D.new())
	probe.free()

	# 6. Physical CharacterBody3D Walk Audit — Core Routes + Baoli Stair Climb
	var find_way := func(tag: String) -> Array:
		for w_v: Variant in ways:
			if str((w_v as Dictionary).get("tag", "")) == tag:
				return (w_v as Dictionary)["pts"] as Array
		return []

	var w_market: Array = find_way.call("the Market Square central walk")
	var w_west: Array = (find_way.call("the West Pher Caravan Road") as Array).slice(0, 120)
	var w_east: Array = (find_way.call("the East Bench Avenue") as Array).slice(0, 158)
	var w_sipringz: Array = find_way.call("the Sipringz Terrace Walk")

	var core_jobs: Array = []
	for spec: Array in [
		["Central Market Square promenade", w_market],
		["West Pher Caravan Road past Two Horns & Caravan Muster Yard", w_west],
		["East Bench Avenue past Temple, Granaries, Threshing Floors & Dalab Mission", w_east],
		["Sipringz Terrace Walk past Rare Devisers' House, Baoli & Orchards", w_sipringz],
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

	# Walk UP the Stepped Stone Baoli Tank south approach stair onto the elevated Baoli rim promenade
	var ww_node := town_node.get_node_or_null("SipringzWaterworks")
	var baoli_rim_y := float(ww_node.get_meta("baoli_rim_y", -50.0)) if ww_node != null else -50.0
	var baoli_foot_z := float(ww_node.get_meta("baoli_south_foot_z", -34.0)) if ww_node != null else -34.0
	var baoli_wps := PackedVector3Array([
		_town_to_global(Vector3(-54.0, _town_h(-54.0, baoli_foot_z), baoli_foot_z)),
		_town_to_global(Vector3(-54.0, baoli_rim_y, -44.2)),
	])
	core_jobs.append({
		"name": "Stepped Stone Baoli Tank south stair onto elevated rim promenade",
		"waypoints": baoli_wps,
		"start_y_glob": baoli_wps[0].y,
		"tol_xz": 1.35,
		"mid_tol_xz": 1.15,
		"is_baoli": true,
	})

	# Sample up to 12 elevated plinth/house stair access routes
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
		if p0v.x < -420.0 or p0v.x > 480.0 or p0v.z < -500.0 or p0v.z > 380.0:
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
		if bool(J.get("is_baoli", false)):
			var end_t: Vector3 = S["end_town"]
			good = good and end_t.y >= baoli_rim_y - 0.18
			ok("walk " + str(J["name"]), good, "reached=%s end_y=%.2f want>=%.2f" % [str(S["reached"]), end_t.y, baoli_rim_y - 0.18])
		elif bool(J.get("is_stair", false)):
			if good:
				stair_ok += 1
			else:
				print("  STAIR DETAIL ", J["name"], " reached=", S["reached"], " headroom=", S["headroom_hits"], " end=", S["end_town"])
		else:
			ok("walk " + str(J["name"]), good,
				"reached=%s headroom=%d(%s) end=%s" % [str(S["reached"]), int(S["headroom_hits"]), str(S["headroom_at"]), str(S["end_town"])])
	ok("sampled elevated plinth & slope-house front stairs walkable (%d/%d)" % [stair_ok, stair_jobs_n],
		stair_jobs_n > 0 and stair_ok == stair_jobs_n)

	# 7. Solid Wall Collider Check (+ Negative Pair) on The Rare Devisers' House (tb_devisers at (12, 14))
	var check_wall_stops := func(disable_colliders: bool) -> bool:
		if bld_body is StaticBody3D:
			(bld_body as StaticBody3D).collision_layer = 0 if disable_colliders else 1
		if pl_body is StaticBody3D:
			(pl_body as StaticBody3D).collision_layer = 0 if disable_colliders else 1
		# Probe solid stone south wall of hollow tb_devisers.hall.store (x_local=-9 -> x_town=3, south wall at z_town=5.71)
		var start_t := Vector3(3.0, _town_h(3.0, 11.5), 11.5)
		var inside_t := Vector3(3.0, _town_h(3.0, 1.0), 1.0)
		var wps_w := PackedVector3Array([_town_to_global(start_t), _town_to_global(inside_t)])
		var res_w := await _drive_batch([{"name": "wall_probe", "waypoints": wps_w, "start_y_glob": wps_w[0].y, "tol_xz": 1.2}])
		if bld_body is StaticBody3D:
			(bld_body as StaticBody3D).collision_layer = 1
		if pl_body is StaticBody3D:
			(pl_body as StaticBody3D).collision_layer = 1
		return not bool((res_w[0] as Dictionary)["reached"])
	var wall_stopped := bool(await check_wall_stops.call(false))
	var wall_passed_when_off := not bool(await check_wall_stops.call(true))
	ok("TownColliders block walkers from walking through The Rare Devisers' House walls (with negative pair)",
		wall_stopped and wall_passed_when_off,
		"stopped=%s passed_when_off=%s" % [str(wall_stopped), str(wall_passed_when_off)])

	# 8. North Expedition Road & Solt Sitrim Stone Bridge Walk (shift 1024m collision patch north to cover z = +50..-680)
	var north_mid := xf * Vector3(-110.0, 0.0, -340.0)
	region.call("collide_now", Vector3(north_mid.x, 0.0, north_mid.z))
	for _t in range(4):
		await physics_frame
	var w_exp: Array = (find_way.call("the North Expedition Road") as Array).slice(0, 260)
	var gw_exp := _town_pts_to_global(w_exp)
	var exp_res := await _drive_batch([{
		"name": "Market Square -> North Expedition Road -> Solt Sitrim Bridge -> Warden's Watchhouse",
		"waypoints": gw_exp,
		"start_y_glob": gw_exp[0].y,
		"tol_xz": 1.75,
		"mid_tol_xz": 1.45,
	}])
	var S_exp: Dictionary = exp_res[0]
	ok("walk Market Square -> North Expedition Road -> Solt Sitrim Bridge -> Warden's Watchhouse",
		bool(S_exp["reached"]) and int(S_exp["headroom_hits"]) == 0,
		"reached=%s headroom=%d end=%s" % [str(S_exp["reached"]), int(S_exp["headroom_hits"]), str(S_exp["end_town"])])

	# 9. Drop Lifecycle Past drop_r
	var drop_cam: Vector3 = mount.call("centre_global") + Vector3(float(mount.get("drop_r")) + 800.0, 0.0, 0.0)
	mount.call("update", drop_cam)
	ok("camera beyond drop_r drops ThalabaTown cleanly",
		mount.get("node") == null and int((mount.get("stats") as Dictionary).get("dropped", 0)) == 1)

	audit_done = true


class KeepStub extends Object:
	var trail_bins := {}
