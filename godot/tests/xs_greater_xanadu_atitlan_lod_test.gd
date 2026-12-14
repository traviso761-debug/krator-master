extends SceneTree
## End-to-end headless verification for Greater Xanadu (`res://tests/xs_greater_xanadu_atitlan_lod_test.gd`):
##   1. Gallery & Home links ("Greater Xanadu", zero retired `xanadu_sphere.tscn` cards, working aliases);
##   2. Atitlan houses (`282/282` hollow in `XaRooms`, `+cellar` front doors unlocked, furnished rooms via `XaFurnish`,
##      `[E]` `toggle_nearest_door` swinging open & clearing `DoorBody`, `CharacterBody3D` walking through front door
##      into furnished room AND climbing the timber back-porch switchback stair up to the roof deck, 0 trimeshes);
##   3. Town green-area 3D grass (`kept_out == true` on roads/buildings, `kept_out == false` + live blades in town green areas);
##   4. Baked horizon town LODs (`32/32` single-surface shells under `SceneAnchor`, zero-pop dithered crossfade with `LOD0`).

const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")

var passed := 0
var failed := 0
var _started := false
var _quit_now := false


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passed += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		failed += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _count_trimesh(nd: Node) -> int:
	var n := 0
	if nd is CollisionShape3D and (nd as CollisionShape3D).shape is ConcavePolygonShape3D:
		n += 1
	for ch: Node in nd.get_children():
		n += _count_trimesh(ch)
	return n


func _step_walker(w: CharacterBody3D, target: Vector3, steps: int, stop_close: bool = false) -> void:
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	for _i in range(steps):
		var to_t := Vector3(target.x - w.global_position.x, 0.0, target.z - w.global_position.z)
		var d := to_t.length()
		if stop_close and d < 0.12 and w.is_on_floor():
			break
		var dir := to_t / d if d > 0.02 else Vector3.ZERO
		var spd := minf(4.2, d / dt)
		var horiz := dir * spd * dt
		if w.is_on_floor() and horiz.length_squared() > 1e-6:
			var kc := w.move_and_collide(horiz, true)
			if kc != null and kc.get_normal().y < 0.58:
				var up_xf := w.global_transform.translated(Vector3(0.0, 0.55, 0.0))
				if not w.test_move(up_xf, horiz):
					w.global_position.y += 0.38
		var vy := -0.6 if w.is_on_floor() else -9.0
		w.velocity = Vector3(dir.x * spd, vy, dir.z * spd)
		w.move_and_slide()
		await physics_frame


func _process(_dt: float) -> bool:
	return _quit_now


func _physics_process(_dt: float) -> bool:
	if _started:
		return _quit_now
	_started = true
	_run_suite()
	return false


func _run_suite() -> void:
	print("=== Greater Xanadu, Atitlan Interiors/Porches/Doors, Town Grass & 32-Town LOD Test ===")

	# 1. Gallery & Home audit
	var entries := KratorGalleryNav.discover_entries()
	var gx := KratorGalleryNav.find_entry("native:greater-xanadu", entries)
	var alias_old := KratorGalleryNav.find_entry("native:xanadu-sphere", entries)
	var alias_01 := KratorGalleryNav.find_entry("native:xanadu-sphere-01", entries)
	var has_alpha := false
	for e_v: Variant in entries:
		var e: Dictionary = e_v
		if str(e.get("scene", "")) == "res://xanadu_sphere.tscn" or str(e.get("name", "")).begins_with("Xanadu Sphere"):
			has_alpha = true
	ok("Gallery lists Greater Xanadu (xanadu_open.tscn --drawn)",
		not gx.is_empty() and str(gx.get("name", "")).begins_with("Greater Xanadu") and str(gx.get("scene", "")) == "res://xanadu_open.tscn",
		str(gx.get("name", "")))
	ok("Gallery removes retired alpha Xanadu Sphere & aliases old IDs",
		not has_alpha and str(alias_old.get("id", "")) == "native:greater-xanadu" and str(alias_01.get("id", "")) == "native:greater-xanadu")
	var home_txt := FileAccess.get_file_as_string("res://data/home/home.json")
	ok("Home screen links to native:greater-xanadu (no native:xanadu-sphere)",
		home_txt.contains("\"native:greater-xanadu\"") and not home_txt.contains("\"native:xanadu-sphere\""))

	# 2. XaRooms + Atitlan hollow & +cellar front-door audit
	XaRooms.reload()
	var items := XaRooms.items()
	var atl_total := 0
	var atl_hollow := 0
	var cellar_total := 0
	var cellar_front_doors := 0
	var atl_meta_v: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-lake/kits/xanadu-atitlan.glb.json"))
	var atl_protos: Dictionary = (atl_meta_v as Dictionary).get("prototypes", {}) if atl_meta_v is Dictionary else {}
	for k: String in items.keys():
		if k.begins_with("xa_atl_"):
			atl_total += 1
			var bk := k.get_slice("#", 0)
			var bv := int(k.get_slice("#", 1))
			if XaRooms.walkable(bk, bv):
				atl_hollow += 1
			if k.contains("cellar"):
				cellar_total += 1
				var pm: Dictionary = atl_protos.get(k, {})
				var portals: Array = ((pm.get("lighting", {}) as Dictionary).get("portals", []) as Array)
				for p_v: Variant in portals:
					var pd: Dictionary = p_v
					if str(pd.get("kind", "")) == "door" and not bool(pd.get("locked", false)) and absf(float(pd.get("yaw", 1.0))) < 0.2:
						cellar_front_doors += 1
						break
	ok("All 282 Atitlan prototypes in XaRooms are 100% hollow & walkable",
		atl_total >= 270 and atl_hollow == atl_total, "%d/%d" % [atl_hollow, atl_total])
	ok("Every +cellar Atitlan variant has an unlocked street-facing front door",
		cellar_total >= 18 and cellar_front_doors == cellar_total, "%d/%d" % [cellar_front_doors, cellar_total])

	# 3. Boot Greater Xanadu (`xanadu_open.tscn` drawn mode, centered at Weaver via --start=weaver)
	var scene := (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	scene.set("drawn", true)
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	var fl0: Node = scene.get("flora")
	while fl0 != null and bool(fl0.call("stale")):
		await process_frame
	await physics_frame

	# 4. Baked 32-Town LODs & Zero-Pop Crossfade Audit
	var lods: RefCounted = scene.get("town_lods")
	ok("All 32 baked settlement LOD shells loaded under SceneAnchor",
		lods != null and int((lods.get("stats") as Dictionary).get("count", 0)) == 32,
		str(lods.get("stats") if lods != null else {}))

	var lt: RefCounted = scene.get("lake_towns")
	var weaver_T: Dictionary = lt.call("town_of", "weaver")
	var weaver_lod: Dictionary = {}
	for E_v: Variant in (lods.get("entries") as Array):
		var E: Dictionary = E_v
		if str(E["slug"]) == "lake_weaver":
			weaver_lod = E
			break
	var lod_mi := weaver_lod.get("mi") as MeshInstance3D
	ok("Unmounted Weaver shows opaque baked LOD shell (visible=true, transparency=0)",
		lod_mi != null and lod_mi.visible and lod_mi.transparency < 0.01)

	# Settle background flora worker before synchronous main-thread kit loading (headless DummyMesh RID_PtrOwner is non-thread-safe)
	if scene.get("flora") != null:
		(scene.get("flora") as Node).call("settle")

	# Mount Weaver & verify smooth crossfade (no zero-visibility gap frame!)
	lt.call("mount_now", "weaver")
	var weaver_nd: Node3D = lt.call("node_of", "weaver")
	ok("Weaver LOD0 mounts cleanly with zero trimesh colliders",
		weaver_nd != null and _count_trimesh(weaver_nd) == 0)

	lods.call("update", Vector3.ZERO, 0.12, false)
	var mid_alpha_ok := lod_mi.visible and weaver_nd.visible and lod_mi.transparency > 0.1 and lod_mi.transparency < 0.9
	lods.call("update", Vector3.ZERO, 1.0, true)
	var done_fade_ok := (not lod_mi.visible) and weaver_nd.visible
	ok("Zero-pop dithered crossfade between baked LOD and LOD0 (overlap during fade, culled when done)",
		mid_alpha_ok and done_fade_ok, "mid_ok=%s done_ok=%s" % [str(mid_alpha_ok), str(done_fade_ok)])

	# 5. Furnishing Audit inside mounted Weaver
	var furn_nd := weaver_nd.get_node_or_null("TownFurniture") as Node3D
	var furn_mmis := furn_nd.find_children("*", "MultiMeshInstance3D", true, false).size() if furn_nd != null else 0
	ok("Mounted town houses & shops are furnished with catalog MultiMeshes",
		furn_nd != null and furn_mmis >= 15, "mmis=%d" % furn_mmis)

	# 6. Town Green-Area Grass Audit
	var smp: RefCounted = scene.get("sampler")
	var region: RefCounted = scene.get("region")
	var grass: Node3D = scene.get("grass")
	var w_lots := XsLakeTownBuild.page_lots(weaver_T["town"])
	var w_xf: Transform3D = weaver_T["xf"]
	var sample_lot: Dictionary = w_lots[0]
	var lot_sc := w_xf * Vector3(float(sample_lot["x"]), 0.0, float(sample_lot["z"]))
	var green_pts := 0
	var first_green := Vector2.INF
	for r_chk: float in [35.0, 55.0, 75.0, 95.0, 120.0]:
		for ang_i: int in range(16):
			var a := TAU * float(ang_i) / 16.0
			var gx_p := float(weaver_T["pin"].x) + cos(a) * r_chk
			var gz_p := float(weaver_T["pin"].y) + sin(a) * r_chk
			var L_lk: Dictionary = region.call("lake_at", gx_p, gz_p)
			if L_lk.is_empty() and not bool(smp.call("kept_out", gx_p, gz_p)) and float(smp.call("slope", gx_p, gz_p)) < 0.36:
				green_pts += 1
				if first_green == Vector2.INF:
					first_green = Vector2(gx_p, gz_p)
	var town_blades := 0
	if grass != null and first_green != Vector2.INF:
		var gy_g := float(region.call("height_at", first_green.x, first_green.y))
		grass.call("rebuild_now", Vector3(first_green.x, gy_g + 1.7, first_green.y))
		var lc: Dictionary = grass.get("last_counts")
		town_blades = int(lc.get("near", 0)) + int(lc.get("mid", 0))
	ok("Building footprints kept bare while green areas inside town grow 3D grass",
		bool(smp.call("kept_out", lot_sc.x, lot_sc.z)) and green_pts >= 8 and town_blades >= 50,
		"green_pts=%d blades=%d" % [green_pts, town_blades])

	# 7. Physical CharacterBody3D Walk Test: [E] Front Door -> Furnished Interior -> Timber Back Porch Climb to Roof!
	var bldgs_nd := weaver_nd.get_node_or_null("Buildings") as Node3D
	var rig: Dictionary = bldgs_nd.get_meta("door_rig") if (bldgs_nd != null and bldgs_nd.has_meta("door_rig")) else {}
	var walker: CharacterBody3D = scene.get("walker")
	var cam: Camera3D = scene.get("cam")
	scene.set("walk_mode", true)

	# Pick a flat/gentle Atitlan house in Weaver with a roof stair (walked roof)
	var target_lot: Dictionary = {}
	var target_it: Dictionary = {}
	for L_v: Variant in w_lots:
		var Lc: Dictionary = L_v
		var lk := str(Lc.get("key", ""))
		if not lk.begins_with("xa_atl_") or lk.contains("+"):
			continue
		var it := XaRooms.item(lk, int(Lc.get("v", 0)))
		var strips: Array = ((it.get("walk", {}) as Dictionary).get("strips", []) as Array)
		var rooms: Array = it.get("rooms", [])
		var has_tienda := false
		var pm_c: Dictionary = atl_protos.get("%s#%d" % [lk, int(Lc.get("v", 0))], {})
		var has_front_portal := false
		for pv: Variant in (((pm_c.get("lighting", {}) as Dictionary).get("portals", [])) as Array):
			var pdc: Dictionary = pv
			if str(pdc.get("kind", "")) == "door" and not bool(pdc.get("locked", false)) and absf(float(pdc.get("yaw", 1.0))) < 0.2:
				has_front_portal = true
				break
		if strips.size() >= 4 and not rooms.is_empty() and has_front_portal and not has_tienda:
			target_lot = Lc
			target_it = it
			break

	ok("Selected hollow Atitlan house with front door, furnished room & back-porch roof stair",
		not target_lot.is_empty(), str(target_lot.get("key", "")))

	if not target_lot.is_empty():
		var local_lot_xf := Transform3D(Basis(Vector3.UP, float(target_lot["ry"])), Vector3(float(target_lot["x"]), float(target_lot["y"]), float(target_lot["z"])))
		var house_sc := w_xf * local_lot_xf.origin
		region.call("collide_now", house_sc)
		await physics_frame
		var lot_xf := weaver_nd.global_transform * local_lot_xf
		var pm_t: Dictionary = atl_protos.get("%s#%d" % [str(target_lot["key"]), int(target_lot["v"])], {})
		var f_pos := Vector3.ZERO
		for pv2: Variant in (((pm_t.get("lighting", {}) as Dictionary).get("portals", [])) as Array):
			var pd2: Dictionary = pv2
			if str(pd2.get("kind", "")) == "door" and absf(float(pd2.get("yaw", 1.0))) < 0.2:
				var pa: Array = pd2["pos"]
				f_pos = Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
				break

		# Dedicated test capsule (collision_layer = 0 so it never collides with scene.walker!)
		var tw := CharacterBody3D.new()
		tw.collision_layer = 0
		tw.collision_mask = 1
		var tcs := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.28
		cap.height = 1.65
		tcs.shape = cap
		tcs.position = Vector3(0.0, 0.825, 0.0)
		tw.add_child(tcs)
		tw.floor_max_angle = deg_to_rad(54.0)
		tw.floor_snap_length = 0.50
		tw.floor_constant_speed = true
		root.add_child(tw)

		var outside_p := lot_xf * (f_pos + Vector3(0.0, 0.12, 0.78))
		var inside_p := lot_xf * (f_pos + Vector3(0.0, 0.12, -0.85))

		# the open world's door rig is lazy (perf pass 2026-12-11): stream its leaves and colliders round the door first, as
		# esper.gd's 4 Hz lighting tick does in play
		KratorMultikitCity.update_lighting(bldgs_nd, outside_p, 0.6)
		await physics_frame

		# Stand on front stoop outside shut front door & settle onto floor
		tw.global_position = outside_p
		tw.velocity = Vector3.ZERO
		await _step_walker(tw, outside_p, 10)

		# Try walking through BEFORE pressing [E] -> must be stopped by closed DoorBody
		await _step_walker(tw, inside_p, 28)
		var dist_closed := Vector2(tw.global_position.x - inside_p.x, tw.global_position.z - inside_p.z).length()
		ok("Shut front door physically blocks walker before [E]", dist_closed > 0.80, "dist_to_inside=%.2fm" % dist_closed)

		# Aim camera at front door (keep scene.walker out of tw's capsule!) & trigger [E] (`toggle_nearest_door`)
		tw.global_position = outside_p
		await _step_walker(tw, outside_p, 6)
		walker.global_position = outside_p + Vector3(0.0, 8.0, 0.0)
		scene.set("walk_mode", false)
		cam.global_position = outside_p + Vector3(0.0, 1.4, 0.35)
		cam.look_at(lot_xf * (f_pos + Vector3(0.0, 1.0, 0.0)), Vector3.UP)
		var toggled: Dictionary = scene.call("toggle_nearest_door", 4.8)
		KratorKitDoors.tick(rig, 0.95)
		await physics_frame
		ok("[E] toggle_nearest_door opens Atitlan front door to 1.0",
			not toggled.is_empty() and float(toggled.get("open", 0.0)) > 0.95,
			str(toggled.get("id", "")))

		# Now walk straight through the opened front doorway into the furnished room!
		await _step_walker(tw, inside_p, 42)
		var dist_open := Vector2(tw.global_position.x - inside_p.x, tw.global_position.z - inside_p.z).length()
		var fp_plan := XaFurnish.plan_lot(target_lot)
		ok("Walker walks through opened front door into furnished interior room",
			dist_open < 0.45 and (fp_plan["records"] as Array).size() >= 3,
			"dist=%.2fm pieces=%d" % [dist_open, (fp_plan["records"] as Array).size()])

		# Walk & climb the timber back-porch switchback stair all the way to the roof terrace!
		var strips: Array = (target_it["walk"] as Dictionary)["strips"]
		var porch_strips: Array = []
		for s_v: Variant in strips:
			var sd: Dictionary = s_v
			var a: Array = sd["a"]
			var b: Array = sd["b"]
			# Back-porch switchback flights run along X (`|bx - ax| > 1.2`) in the negative-Z light well (`az < -1.0`)
			if absf(float(b[0]) - float(a[0])) > 1.2 and float(a[1]) < -1.0:
				porch_strips.append(sd)
		porch_strips.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return float((p["a"] as Array)[2]) < float((q["a"] as Array)[2]))

		var y_start := -999.0
		var y_end := -999.0
		if not porch_strips.is_empty():
			var s0: Dictionary = porch_strips[0]
			var a0: Array = s0["a"]
			var sg0 := signf(float((s0["b"] as Array)[0]) - float(a0[0]))
			var start_local := Vector3(float(a0[0]) - 0.55 * sg0, float(a0[2]) + 0.18, float(a0[1]))
			tw.global_position = lot_xf * start_local
			tw.velocity = Vector3.ZERO
			await _step_walker(tw, lot_xf * start_local, 12)
			y_start = tw.global_position.y
			for fi: int in range(porch_strips.size()):
				var ps: Dictionary = porch_strips[fi]
				var pa2: Array = ps["a"]
				var pb2: Array = ps["b"]
				var sg := signf(float(pb2[0]) - float(pa2[0]))
				var x_land := float(pb2[0]) + sg * (0.44 if sg > 0.0 else 0.52)
				# Climb across full 3.7 m flight onto landing center (up to 110 ticks, stopping once reached), then U-turn across landing!
				await _step_walker(tw, lot_xf * Vector3(float(pa2[0]), float(pa2[2]) + 0.1, float(pa2[1])), 50, true)
				await _step_walker(tw, lot_xf * Vector3(x_land, float(pb2[2]) + 0.1, float(pb2[1])), 110, true)
				if fi + 1 < porch_strips.size():
					var nxt_a: Array = (porch_strips[fi + 1] as Dictionary)["a"]
					await _step_walker(tw, lot_xf * Vector3(x_land, float(pb2[2]) + 0.1, float(nxt_a[1])), 45, true)
			# Step from top west landing (`x_land ~ -0.77`) straight onto the roof deck (`z + 2.2` through the west parapet gap!) and settle
			var last_b: Array = (porch_strips[porch_strips.size() - 1] as Dictionary)["b"]
			var roof_pt := lot_xf * Vector3(float(last_b[0]) - 0.70, float(last_b[2]) + 0.1, float(last_b[1]) + 2.2)
			await _step_walker(tw, roof_pt, 65, true)
			await _step_walker(tw, roof_pt, 8, false)
			y_end = tw.global_position.y

		ok("Walker physically climbs timber back-porch switchback stairs onto the roof terrace",
			porch_strips.size() >= 4 and (y_end - y_start) >= 8.5 and tw.is_on_floor(),
			"flights=%d climb=%.2fm on_floor=%s" % [porch_strips.size(), y_end - y_start, str(tw.is_on_floor())])
		tw.free()

	print("=== xs_greater_xanadu_atitlan_lod_test: %d passed, %d failed ===" % [passed, failed])
	quit(0 if failed == 0 else 1)
	_quit_now = true
