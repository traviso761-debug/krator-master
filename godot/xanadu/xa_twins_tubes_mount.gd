extends RefCounted
## The Twins' lava tubes (Route A Dark-Tube Road, Trap L1 decoy, SE10 feeder, Trap L2 Boiling Crucible,
## and the 5 accessible master caverns) streamed into the Xanadu open world (xanadu_open.tscn --drawn).
##
## Follows the pher_mount / caves_of_ice_mount contract:
##   - setup(region, anchor): loads res://data/xanadu-sphere/tubes/twins-tubes.json, builds compact
##     portal notch cut_records (for extra_cuts before first chunks), registers skylight_holes with
##     region.set_skylight_holes(), builds flora keep_bins and appends opening circles to region.site_keeps.
##   - update(cam_global): streams each accessible leg on a WorkerThreadPool task (KCavern.parse_files,
##     zero RenderingServer calls off-thread) when the eye enters mount_r of any polyline point, and drops
##     past drop_r. At most one worker task runs at a time (is_busy() joins xanadu_open's mount chain).
##   - update_lighting(sky_node, cam): couples mounted KCavern materials to live sky daylight & headlamp.
##   - mount_now(leg_id, near_global): synchronous mount for tests, shots, and perf stops.
##   - views(): underground & skylight view records (abs_y: true) for xanadu_open's view dropdown.

const KWorkers := preload("res://krator/kworkers.gd")
const KCavernScript := preload("res://krator/kcavern.gd")
const KRayFireScript := preload("res://krator/fx/spatial_fire.gd")
const KThirdParty := preload("res://krator/kthirdparty.gd")
const TORCH_FLAME_SHADER := preload("res://krator/fx/torch_flame.gdshader")
const NETWORK_PATH := "res://data/xanadu-sphere/tubes/twins-tubes.json"
const COMPOUNDS_GLB := "res://data/catch_bowl/twins_passes_compounds.glb"
const BASALT_TEX_RES := "res://data/biome-testbed/twins/route-a-tally-hall/tex/rock.albedo.webp"
const FERN_TEX_RES := "res://data/biome-testbed/twins/route-a-tally-hall/tex/fern.albedo.webp"
const KEEP_BIN := 4.0

var region: RefCounted = null
var holder: Node3D = null
var tubes_root: Node3D = null
var legs: Array = []                   # accessible leg records from twins-tubes.json
var sealed_legs: Array = []            # sealed master tube records
var cut_records: Array = []            # portal notch records for region.set_town_cuts
var skylight_holes: Array = []         # Vector3(sx, sz, r + rim) for region.set_skylight_holes
var keep_bins: Dictionary = {}
var mounted: Dictionary = {}           # leg_id -> {node: Node3D, cavern: KCavern, leg: Dictionary, surface_y: float}
var auto := DisplayServer.get_name() != "headless"
var stats := {"legs_total": 0, "mounted": 0, "dropped": 0, "failed": 0, "portals": 0, "skylights": 0, "keep_bins": 0}

var _task := -1
var _job: Dictionary = {}
var _basalt_tex: Texture2D = null
var _fern_tex: Texture2D = null
var _compound_cache: Dictionary = {}   # compound_name -> Node3D template
var _compounds_loaded := false
var _failed_ids: Dictionary = {}
var _rocks_glb_cache: Dictionary = {}  # rock_id -> ArrayMesh (from godot-rock-pack-1/rocks.glb)
var _licensed_piece_cache: Dictionary = {} # key -> Node3D template (desert-canyon, psx-rocks, scifi-cave)
var _canyon_arch_proto: Node3D = null
var _licensed_glb_loaded := false


func setup(p_region: RefCounted, p_holder: Node3D) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(NETWORK_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(NETWORK_PATH))
	if not (doc is Dictionary):
		return false
	var all_legs: Array = (doc as Dictionary).get("legs", []) as Array
	legs.clear()
	sealed_legs.clear()
	cut_records.clear()
	skylight_holes.clear()
	keep_bins.clear()

	for lv: Variant in all_legs:
		var L: Dictionary = lv
		if str(L.get("kind", "")) == "sealed" or L.get("cavern_json") == null:
			sealed_legs.append(L)
			continue
		legs.append(L)
		for po_v: Variant in (L.get("portals", []) as Array):
			var po: Dictionary = po_v
			var cr := _build_portal_cut(po)
			if not cr.is_empty():
				cut_records.append(cr)
			# Punch a portal-mouth opening circle behind the compound doorway so es_ground discards the blocking hillside
			var p_sp: Array = po["scene_pos"]
			var p_d: Array = po["dir_xz"]
			var d_in := Vector2(float(p_d[0]), float(p_d[1])).normalized()
			var cname_p := str(po.get("compound_name", ""))
			if cname_p in ["Ancient_StairBorePortal", "Ancient_BorePortal"]:
				var mouth_c1 := Vector2(float(p_sp[0]), float(p_sp[2])) + d_in * 6.5
				var mouth_c2 := Vector2(float(p_sp[0]), float(p_sp[2])) + d_in * 15.0
				skylight_holes.append(Vector3(mouth_c1.x, mouth_c1.y, 10.2))
				skylight_holes.append(Vector3(mouth_c2.x, mouth_c2.y, 9.6))
			elif cname_p == "Twins_NorthBasaltArchMouth":
				var mouth_a1 := Vector2(float(p_sp[0]), float(p_sp[2])) + d_in * 6.5
				var mouth_a2 := Vector2(float(p_sp[0]), float(p_sp[2])) + d_in * 13.5
				skylight_holes.append(Vector3(mouth_a1.x, mouth_a1.y, 9.4))
				skylight_holes.append(Vector3(mouth_a2.x, mouth_a2.y, 9.8))
			else:
				var mouth_c := Vector2(float(p_sp[0]), float(p_sp[2])) + d_in * 11.0
				skylight_holes.append(Vector3(mouth_c.x, mouth_c.y, 6.2))
			_stamp_portal_keep(po)
			stats["portals"] = int(stats["portals"]) + 1
		for sk_v: Variant in (L.get("skylights", []) as Array):
			var sk: Dictionary = sk_v
			var sp: Array = sk["scene_pos"]
			var rad := float(sk["r"]) + float(sk.get("rim", 2.0))
			skylight_holes.append(Vector3(float(sp[0]), float(sp[2]), rad))
			_stamp_circle_keep(Vector2(float(sp[0]), float(sp[2])), rad + 6.0)
			if region.get("site_keeps") is Array:
				(region.get("site_keeps") as Array).append(Vector3(float(sp[0]), float(sp[2]), rad + 4.0))
			stats["skylights"] = int(stats["skylights"]) + 1

	stats["legs_total"] = legs.size()
	stats["keep_bins"] = keep_bins.size()
	if not skylight_holes.is_empty() and region.has_method("set_skylight_holes"):
		region.call("set_skylight_holes", skylight_holes)

	tubes_root = Node3D.new()
	tubes_root.name = "TwinsTubes"
	holder.add_child(tubes_root)
	return not legs.is_empty()


func _build_portal_cut(po: Dictionary) -> Dictionary:
	var sp: Array = po["scene_pos"]
	var px := float(sp[0])
	var pz := float(sp[2])
	var floor_y := float(po["floor_y"])
	var d_arr: Array = po["dir_xz"]
	# d_in points INTO the tube; d_out points OUT into the open trench approach
	var d_in := Vector2(float(d_arr[0]), float(d_arr[1])).normalized()
	var d_out := -d_in
	var perp := Vector2(-d_out.y, d_out.x)
	var notch_len := float(po.get("notch_len", 34.0))
	var notch_w := float(po.get("notch_w", 24.0))
	var half := 54.0
	var cell := 4.0
	var n := int(round(2.0 * half / cell)) + 1
	var grid := PackedFloat32Array()
	var mask := PackedFloat32Array()
	grid.resize(n * n)
	mask.resize(n * n)
	var any_w := false
	for j in range(n):
		var zg := -half + float(j) * cell
		for i in range(n):
			var xg := -half + float(i) * cell
			var v := Vector2(xg, zg)
			var u_out := v.dot(d_out)
			var lat := absf(v.dot(perp))
			# Full floor right at portal mouth (u in [-14, notch_len*0.55], |lat| <= notch_w*0.52), eased smoothly outwards
			var wu := 0.0
			if u_out >= -14.0 and u_out <= notch_len * 0.55:
				wu = 1.0
			elif u_out < -14.0:
				wu = smoothstep(-24.0, -14.0, u_out)
			else:
				wu = 1.0 - smoothstep(notch_len * 0.55, notch_len + 14.0, u_out)
			var wl := 1.0 - smoothstep(notch_w * 0.52, notch_w * 0.55 + 16.0, lat)
			var edge := 1.0 - smoothstep(half - 10.0, half - 2.0, maxf(absf(xg), absf(zg)))
			var w := wu * wl * edge
			mask[j * n + i] = w
			grid[j * n + i] = 0.0
			if w > 0.001:
				any_w = true
	if not any_w:
		return {}
	return {
		"key": "twins_portal:" + str(po["id"]),
		"pin": Vector2(px, pz),
		"rot": PI, # rot=PI gives xg = o.x, zg = o.y directly in XsLakeMount.cut_h
		"c0": 0.0,
		"c1": 0.0,
		"level": floor_y,
		"grid": grid,
		"gn": n,
		"gcell": cell,
		"mcell": cell,
		"ghalf": half,
		"mn": n,
		"mask": mask,
		"box": Rect2(px - half, pz - half, 2.0 * half, 2.0 * half),
	}


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _stamp_circle_keep(c: Vector2, r: float) -> void:
	var step := KEEP_BIN * 0.5
	var dx := -r
	while dx <= r + 0.01:
		var dz := -r
		while dz <= r + 0.01:
			if dx * dx + dz * dz <= r * r:
				_stamp_scene(c + Vector2(dx, dz))
			dz += step
		dx += step


func _stamp_portal_keep(po: Dictionary) -> void:
	var sp: Array = po["scene_pos"]
	var c := Vector2(float(sp[0]), float(sp[2]))
	var rad := float(po.get("notch_w", 24.0)) * 0.5 + 10.0
	_stamp_circle_keep(c, rad)
	if region != null and region.get("site_keeps") is Array:
		(region.get("site_keeps") as Array).append(Vector3(c.x, c.y, rad))


func keep_plants(flora: Object) -> void:
	if flora == null or keep_bins.is_empty():
		return
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func is_busy() -> bool:
	return _task >= 0


func _leg_distance(L: Dictionary, cam_scene: Vector2) -> float:
	var best := INF
	for p_v: Variant in (L.get("pts_scene", []) as Array):
		var p: Array = p_v
		var d := cam_scene.distance_to(Vector2(float(p[0]), float(p[2])))
		if d < best:
			best = d
	return best


func _cam_to_scene2(cam_global: Vector3) -> Vector2:
	if holder == null:
		return Vector2(cam_global.x, cam_global.z)
	var loc := holder.to_local(cam_global)
	return Vector2(loc.x, loc.z)


func update(cam_global: Vector3) -> void:
	if tubes_root == null or holder == null or not holder.is_inside_tree():
		return
	var cam_sc := _cam_to_scene2(cam_global)

	# Drop legs past drop_r (only while streaming autonomously; mount_now callers opt out via auto = false)
	if auto:
		var to_drop: Array = []
		for lid: String in mounted.keys():
			var ent: Dictionary = mounted[lid]
			var L: Dictionary = ent["leg"]
			if _leg_distance(L, cam_sc) > minf(float(L.get("drop_r", 5200.0)), 2600.0):
				to_drop.append(lid)
		for lid: String in to_drop:
			var ent: Dictionary = mounted[lid]
			var nd: Node3D = ent["node"]
			if nd != null and is_instance_valid(nd):
				nd.queue_free()
			mounted.erase(lid)
			stats["dropped"] = int(stats["dropped"]) + 1
		stats["mounted"] = mounted.size()

	# Finish active worker task if completed
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish_job()

	if not auto:
		return

	# Queue nearest unmounted leg within mount_r
	var best_L: Dictionary = {}
	var best_d := INF
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		var lid := str(L["id"])
		if mounted.has(lid) or _failed_ids.has(lid):
			continue
		var d := _leg_distance(L, cam_sc)
		if d < minf(float(L.get("mount_r", 3800.0)), 1800.0) and d < best_d:
			best_d = d
			best_L = L
	if not best_L.is_empty():
		_job = {"leg": best_L, "parsed": {}}
		_task = KWorkers.track(WorkerThreadPool.add_task(_parse_worker.bind(_job), false, "twins tube " + str(best_L["id"])), "twins tube " + str(best_L["id"]))


func _parse_worker(job: Dictionary) -> void:
	var L: Dictionary = job["leg"]
	job["parsed"] = KCavernScript.parse_files(str(L["cavern_json"]))


func _ensure_assets() -> void:
	if _basalt_tex == null and FileAccess.file_exists(BASALT_TEX_RES):
		var im := Image.load_from_file(ProjectSettings.globalize_path(BASALT_TEX_RES))
		if im != null and not im.is_empty():
			im.generate_mipmaps()
			_basalt_tex = ImageTexture.create_from_image(im)
	if _fern_tex == null and FileAccess.file_exists(FERN_TEX_RES):
		_fern_tex = KratorCook.texture_file(FERN_TEX_RES, "albedo")
	if not _compounds_loaded and FileAccess.file_exists(COMPOUNDS_GLB):
		_compounds_loaded = true
		var gd := GLTFDocument.new()
		var gs := GLTFState.new()
		var comp_abs := ProjectSettings.globalize_path(COMPOUNDS_GLB)
		preload("res://krator/glb_mips.gd").want(gs)
		if gd.append_from_file(comp_abs, gs) == OK:
			preload("res://krator/glb_tex_share.gd").share_file(gs, comp_abs)
			var sc := gd.generate_scene(gs) as Node3D
			if sc != null:
				var tmpl_holder := Node3D.new()
				tmpl_holder.name = "CompoundTemplates"
				tmpl_holder.visible = false
				tubes_root.add_child(tmpl_holder)
				for ch: Node in sc.get_children():
					if ch is Node3D:
						var dup_n := ch as Node3D
						sc.remove_child(dup_n)
						dup_n.owner = null
						tmpl_holder.add_child(dup_n)
						_compound_cache[str(dup_n.name)] = dup_n
				sc.free()


func _finish_job() -> void:
	var L: Dictionary = _job.get("leg", {})
	var parsed: Dictionary = _job.get("parsed", {})
	_job = {}
	if L.is_empty() or parsed.is_empty():
		if not L.is_empty():
			_failed_ids[str(L["id"])] = true
			stats["failed"] = int(stats["failed"]) + 1
		return
	_build_leg_node(L, parsed)


func _build_leg_node(L: Dictionary, parsed: Dictionary) -> void:
	var lid := str(L["id"])
	if mounted.has(lid):
		return
	_ensure_assets()
	var origin: Array = L.get("origin_scene", [0.0, 0.0, 0.0])
	var ox := float(origin[0])
	var oz := float(origin[2])

	var leg_node := Node3D.new()
	leg_node.name = "Tube_" + lid
	leg_node.position = Vector3(ox, 0.0, oz)
	tubes_root.add_child(leg_node)

	var opts := {
		"local_space": 1.0,
		"suppress_fog": 1.0,
		"ambient_min": 0.010,
		"lichen_twilight": 1.0,
		"cast_shadow": false,
		"visibility_range_end": 550.0,
	}
	if L.has("lava_sump"):
		var lv: Dictionary = L["lava_sump"]
		var lp: Array = lv["scene_pos"]
		opts["lava_glow"] = Vector4(float(lp[0]) - ox, float(lp[1]) + 2.5, float(lp[2]) - oz, float(lv.get("glow", 1.0)))

	var cav := KCavernScript.new()
	cav.name = "KCavern"
	leg_node.add_child(cav)
	var ok_b := cav.build_from_parsed(parsed, -10000.0, _basalt_tex, opts)
	if not ok_b:
		leg_node.queue_free()
		_failed_ids[lid] = true
		stats["failed"] = int(stats["failed"]) + 1
		return

	# Portal framing compounds (Twins_ChokeGaugeAndValePortal, Twins_NorthBasaltArchMouth, Twins_RockfallTimberGallery)
	# plus dark basalt PortalHood wing-walls + roof mantle sealing the ground cutout seam behind each doorway.
	for po_v: Variant in (L.get("portals", []) as Array):
		var po: Dictionary = po_v
		var sp: Array = po["scene_pos"]
		var d_arr: Array = po["dir_xz"]
		var d_in := Vector2(float(d_arr[0]), float(d_arr[1])).normalized()
		var yaw := atan2(-d_in.x, -d_in.y)
		var px := float(sp[0]) - ox
		var pz := float(sp[2]) - oz
		var py := float(po["floor_y"])
		var cname := str(po.get("compound_name", ""))
		if cname == "Twins_NorthBasaltArchMouth":
			var arch_wrap := Node3D.new()
			arch_wrap.name = "Portal_" + str(po["id"])
			arch_wrap.position = Vector3(px, py - 0.15, pz)
			arch_wrap.rotation.y = yaw
			if not _build_realistic_basalt_arch(arch_wrap, 24.0, 18.0, true):
				arch_wrap.free()
				if _compound_cache.has(cname):
					var inst_fb := (_compound_cache[cname] as Node3D).duplicate() as Node3D
					inst_fb.name = "Portal_" + str(po["id"])
					inst_fb.position = Vector3(px, py - 0.15, pz)
					inst_fb.rotation.y = yaw
					leg_node.add_child(inst_fb)
			else:
				leg_node.add_child(arch_wrap)
		elif cname in ["Ancient_StairBorePortal", "Ancient_BorePortal"]:
			_ensure_licensed_meshes()
			var bw := float(po.get("width_m", 16.0))
			var bh := float(po.get("height_m", 11.5))
			var ap_wrap := Node3D.new()
			ap_wrap.name = "Portal_" + str(po["id"])
			ap_wrap.position = Vector3(px, py - 0.10, pz)
			ap_wrap.rotation.y = yaw
			# Monumental weathered Ancient industrial steel-and-concrete bore portal arch
			var arch_p := _spawn_licensed_piece("Sci-Fi_Industrial_Support_Arch", ap_wrap, Vector3(0.0, -0.35, -0.5), Vector3.ZERO, Vector3(bw / 5.9, (bh + 0.8) / 3.88, 2.2), null, false)
			if arch_p == null:
				_add_box_mesh(ap_wrap, Vector3(bw + 4.0, 2.4, 5.0), Vector3(0.0, bh + 0.6, -1.0), Vector3.ZERO, _make_pbr_mat(Color(0.28, 0.27, 0.25), 0.85, false))
			# Second recessed support arch creating portal depth into the carved Ancient bore
			_spawn_licensed_piece("Sci-Fi_Industrial_Support_Arch", ap_wrap, Vector3(0.0, -0.35, -6.5), Vector3.ZERO, Vector3(bw / 5.9, (bh + 0.8) / 3.88, 1.8), null, false)
			# Weathered basalt/concrete retaining abutment & approach terrace (front apron only so descending interior tracks behind z=-1 stay clear)
			var abut_mat := _make_pbr_mat(Color(0.11, 0.10, 0.105), 0.94, true)
			_add_box_mesh(ap_wrap, Vector3(bw + 14.0, 18.0, 9.5), Vector3(0.0, -9.06, 3.75), Vector3.ZERO, abut_mat)
			# Extend defunct Ancient Line twin train tracks onto the portal apron, meeting pts[0] (z=0.0) cleanly
			var p_guide_mat := _make_pbr_mat(Color(0.22, 0.215, 0.22), 0.90, true)
			var p_tie_mat := _make_pbr_mat(Color(0.15, 0.135, 0.125), 0.88, false, 0.25)
			var p_rail_mat := _make_pbr_mat(Color(0.36, 0.27, 0.22), 0.56, false, 0.72)
			var p_slot_mat := _make_pbr_mat(Color(0.28, 0.22, 0.15), 0.65, false, 0.60)
			for tx_p: float in [-3.0, 3.0]:
				_add_box_mesh(ap_wrap, Vector3(2.6, 0.38, 7.6), Vector3(tx_p, 0.34, 3.7), Vector3.ZERO, p_guide_mat)
				_add_box_mesh(ap_wrap, Vector3(0.26, 0.10, 7.5), Vector3(tx_p, 0.57, 3.65), Vector3.ZERO, p_slot_mat)
				for rx_off: float in [-0.72, 0.72]:
					var stub_trim := 0.5 if (tx_p > 0.0 and rx_off > 0.0) else 0.0
					_add_box_mesh(ap_wrap, Vector3(0.14, 0.18, 7.6 - stub_trim), Vector3(tx_p + rx_off, 0.66, 3.7 - stub_trim * 0.5), Vector3.ZERO, p_rail_mat)
				var z_tie := 0.6
				while z_tie <= 7.2:
					_add_box_mesh(ap_wrap, Vector3(2.85, 0.10, 0.28), Vector3(tx_p, 0.54, z_tie), Vector3.ZERO, p_tie_mat)
					z_tie += 2.2
			# Compact deep-rooted cliff flanks hugging the steel arch crown with zero sky gaps or overhangs
			var cliff_m: Material = _twins_basalt_rock_mat()
			var hw := bw * 0.5
			for s_side: float in [-1.0, 1.0]:
				_add_box_mesh(ap_wrap, Vector3(6.5, 18.0, 14.0), Vector3(s_side * (hw + 4.2), -9.06, -7.0), Vector3.ZERO, abut_mat)
				var sk_a := 0.0 if s_side < 0.0 else 0.15
				_spawn_rock_mesh("cliff_g", ap_wrap, Vector3(s_side * (hw + 4.8), -2.2, -5.0), Vector3(0.0, s_side * 1.48, 0.0), Vector3(1.45, 2.05, 1.35), cliff_m, false)
				_spawn_rock_mesh("cliff_f", ap_wrap, Vector3(s_side * (hw + 4.6), -2.2, -12.0), Vector3(0.0, s_side * 1.60, 0.0), Vector3(1.45, 2.00, 1.35), cliff_m, false)
				_spawn_rock_mesh("cliff_h", ap_wrap, Vector3(s_side * (hw + 8.2), -3.8, -6.0), Vector3(0.0, s_side * 0.48, 0.0), Vector3(1.25, 1.65, 1.25), cliff_m, false)
				_spawn_rock_mesh("cliff_b", ap_wrap, Vector3(s_side * (hw * 0.72), bh - 3.6, -6.2), Vector3(0.15, s_side * 0.42, s_side * 0.22), Vector3(1.25, 1.05, 1.20), cliff_m, false)
				_spawn_rock_mesh("boulder_c" if s_side < 0.0 else "boulder_d", ap_wrap, Vector3(s_side * (hw + 2.4), -0.6, 1.8), Vector3(0.0, 0.7 + sk_a * 4.0, 0.0), Vector3(1.0, 0.9, 1.0), cliff_m, false)
				_spawn_rock_mesh("pile_a" if s_side < 0.0 else "pile_b", ap_wrap, Vector3(s_side * (hw + 2.6), -0.15, 2.8), Vector3(0.0, s_side * 0.6, 0.0), Vector3(1.35, 1.2, 1.35), cliff_m, false)
			_spawn_rock_mesh("cliff_e", ap_wrap, Vector3(0.0, bh - 0.5, -7.8), Vector3(0.14, 0.05, 0.0), Vector3(1.70, 1.35, 1.45), cliff_m, false)
			_spawn_rock_mesh("cliff_e", ap_wrap, Vector3(0.0, bh + 0.3, -13.5), Vector3(0.08, -0.10, 0.0), Vector3(1.85, 1.35, 1.50), cliff_m, false)
			leg_node.add_child(ap_wrap)
		elif _compound_cache.has(cname):
			var inst := (_compound_cache[cname] as Node3D).duplicate() as Node3D
			inst.name = "Portal_" + str(po["id"])
			inst.position = Vector3(px, py - 0.15, pz)
			inst.rotation.y = yaw
			leg_node.add_child(inst)
		# Solid retaining basalt threshold foundation matching compound width (never floats over approach cut)
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color(0.11, 0.10, 0.105)
		tmat.roughness = 0.94
		if _basalt_tex != null:
			tmat.albedo_texture = _basalt_tex
		if not (cname in ["Ancient_StairBorePortal", "Ancient_BorePortal"]):
			var slab_w := 11.0
			var slab_d := 20.0
			var slab_top_off := 0.0
			var slab_d_off := 7.0
			if cname == "Twins_NorthBasaltArchMouth":
				slab_w = 22.0
				slab_d = 26.0
				slab_top_off = -0.02
				slab_d_off = 10.0
			elif cname == "Twins_RockfallTimberGallery":
				slab_w = 13.0
			var slab_m := BoxMesh.new()
			slab_m.size = Vector3(slab_w, 6.0, slab_d)
			var slab_mi := MeshInstance3D.new()
			slab_mi.name = "PortalSlab_" + str(po["id"])
			slab_mi.mesh = slab_m
			slab_mi.material_override = tmat
			slab_mi.position = Vector3(px + d_in.x * slab_d_off, py - 3.0 + slab_top_off, pz + d_in.y * slab_d_off)
			slab_mi.rotation.y = yaw
			slab_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			leg_node.add_child(slab_mi)
		# Compact dark basalt interior liner tucked strictly behind and inside the compound's GLB silhouette.
		# For Twins_NorthBasaltArchMouth, frame the sculpted Canyon_Arch with organic godot-rock-pack-1 volcanic
		# cliffs, hexagonal basalt columns, rock brow & grounded boulders/piles (zero blocking rock; local -Z points INTO tube).
		if cname == "Twins_NorthBasaltArchMouth":
			_ensure_licensed_meshes()
			var collar := Node3D.new()
			collar.name = "PortalCliffCollar_" + str(po["id"])
			collar.position = Vector3(px, py, pz)
			collar.rotation.y = yaw
			var cliff_mat: Material = _twins_basalt_rock_mat()
			# Organic sculpted cliff wings, overhead rock brow, rear basalt ridge & talus piles (clear of |x|<8.8, y<11.2, z in [-15.8, +4.0])
			for s_side: float in [-1.0, 1.0]:
				var s_ang := 0.0 if s_side < 0.0 else 0.25
				# Inner flanking cliff walls
				_spawn_rock_mesh("cliff_g", collar, Vector3(s_side * 13.8, -0.8, -6.5), Vector3(0.0, s_side * 1.45, 0.0), Vector3(1.55, 1.85, 1.45), cliff_mat, false)
				_spawn_rock_mesh("cliff_f", collar, Vector3(s_side * 13.2, -0.8, -13.5), Vector3(0.0, s_side * 1.62, 0.0), Vector3(1.45, 1.75, 1.40), cliff_mat, false)
				# Outer stepping escarpment wings
				_spawn_rock_mesh("cliff_b", collar, Vector3(s_side * 16.8, -1.0, -3.2), Vector3(0.0, s_side * 0.55, 0.0), Vector3(1.50, 1.55, 1.35), cliff_mat, false)
				_spawn_rock_mesh("cliff_h", collar, Vector3(s_side * 22.5, -1.2, -7.5), Vector3(0.0, s_side * 0.30, 0.0), Vector3(1.40, 1.15, 1.35), cliff_mat, false)
				_spawn_rock_mesh("cliff_a", collar, Vector3(s_side * 27.5, -1.4, -10.5), Vector3(0.0, s_side * 0.15, 0.0), Vector3(1.35, 0.78, 1.35), cliff_mat, false)
				# Overhead sculpted rock brow sealing upper daylight gap
				_spawn_rock_mesh("cliff_e", collar, Vector3(s_side * 4.5, 12.6, -8.5), Vector3(0.12, s_side * 0.25, s_side * 0.08), Vector3(1.45, 1.55, 1.45), cliff_mat, false)
				# Rear basalt ridge strictly BEHIND CaveThroatShadow (front Z <= -17.3 m)
				_spawn_rock_mesh("cliff_g", collar, Vector3(s_side * 7.5, -1.0, -21.5), Vector3(0.0, s_side * 0.22, 0.0), Vector3(1.85, 2.05, 1.55), cliff_mat, false)
				# Canonical hexagonal columnar basalt pillars framing the arch piers
				_spawn_licensed_piece("ROCK_Her_Pillar_HexBasalt_A", collar, Vector3(s_side * 11.4, -0.6, -1.5), Vector3(0.04, 0.4 + s_side * 0.7, -s_side * 0.05), Vector3(1.6, 2.3, 1.6), cliff_mat, false)
				_spawn_licensed_piece("ROCK_Her_Pillar_HexBasalt_A", collar, Vector3(s_side * 12.8, -0.6, -5.2), Vector3(0.06, 1.9 + s_side * 0.8, s_side * 0.04), Vector3(1.5, 2.5, 1.5), cliff_mat, false)
				# Grounded organic boulders & rubble piles replacing sharp Canyon_Scree wedges
				_spawn_rock_mesh("boulder_c" if s_side < 0.0 else "boulder_f", collar, Vector3(s_side * 12.5, -0.4, 1.6), Vector3(0.0, 0.6 + s_ang * 3.0, 0.0), Vector3(1.05, 0.95, 1.05), cliff_mat, false)
				_spawn_rock_mesh("boulder_b" if s_side < 0.0 else "boulder_e", collar, Vector3(s_side * 15.6, -0.5, -0.6), Vector3(0.0, 1.9 - s_ang * 2.5, 0.0), Vector3(1.25, 1.05, 1.20), cliff_mat, false)
				_spawn_rock_mesh("boulder_a" if s_side < 0.0 else "boulder_d", collar, Vector3(s_side * 20.5, -0.5, -2.5), Vector3(0.0, 0.9 + s_ang * 4.0, 0.0), Vector3(1.45, 1.15, 1.35), cliff_mat, false)
				_spawn_rock_mesh("boulder_d" if s_side < 0.0 else "boulder_a", collar, Vector3(s_side * 24.5, -0.6, -5.0), Vector3(0.0, 2.4 - s_ang * 3.5, 0.0), Vector3(1.65, 1.25, 1.50), cliff_mat, false)
				_spawn_rock_mesh("pile_a" if s_side < 0.0 else "pile_b", collar, Vector3(s_side * 12.2, -0.1, 3.0), Vector3(0.0, s_side * 0.5, 0.0), Vector3(1.8, 1.6, 1.8), cliff_mat, false)
				_spawn_rock_mesh("pile_b" if s_side < 0.0 else "pile_a", collar, Vector3(s_side * 17.5, -0.1, 1.5), Vector3(0.0, -s_side * 0.8, 0.0), Vector3(1.8, 1.6, 1.8), cliff_mat, false)
				_spawn_licensed_piece("Canyon_Boulder_3" if s_side < 0.0 else "Canyon_Boulder_4", collar, Vector3(s_side * 10.6, -0.2, 1.8), Vector3(0.0, 0.8 + s_side * 1.1, 0.0), Vector3(1.1, 0.9, 1.0), cliff_mat, false)
				_spawn_licensed_piece("ROCK_Med_Basalt_Jagged_A", collar, Vector3(s_side * 10.6, -0.1, 0.9), Vector3(0.0, 0.4 + s_side * 1.2, 0.0), Vector3(1.6, 1.4, 1.5), cliff_mat, false)
				# Low dark basalt boulder masking inner pier base flare & front cutout corner seam
				_spawn_rock_mesh("boulder_f" if s_side < 0.0 else "boulder_c", collar, Vector3(s_side * 8.7, -0.45, -1.6), Vector3(0.0, 0.4 + s_side * 1.5, 0.0), Vector3(0.85, 0.70, 0.85), cliff_mat, false)
			_spawn_rock_mesh("cliff_e", collar, Vector3(0.0, 13.8, -12.5), Vector3(0.10, 0.08, 0.0), Vector3(1.90, 1.50, 1.50), cliff_mat, false)
			# Dark deep basalt shadow throat cap recessed inside the cliff escarpment (strictly inside m_off=8.5, m_rad=8.6 cutout)
			var throat_mat := StandardMaterial3D.new()
			throat_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			throat_mat.albedo_color = Color(0.015, 0.014, 0.016)
			throat_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			var th_z := -15.8
			var st_th := SurfaceTool.new()
			st_th.begin(Mesh.PRIMITIVE_TRIANGLES)
			st_th.add_vertex(Vector3(-10.5, -2.6, th_z))
			st_th.add_vertex(Vector3(10.5, -2.6, th_z))
			st_th.add_vertex(Vector3(10.5, 13.8, th_z))
			st_th.add_vertex(Vector3(-10.5, -2.6, th_z))
			st_th.add_vertex(Vector3(10.5, 13.8, th_z))
			st_th.add_vertex(Vector3(-10.5, 13.8, th_z))
			var th_mi := MeshInstance3D.new()
			th_mi.name = "CaveThroatShadow"
			th_mi.mesh = st_th.commit()
			th_mi.material_override = throat_mat
			th_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			collar.add_child(th_mi)
			leg_node.add_child(collar)
		elif cname in ["Ancient_StairBorePortal", "Ancient_BorePortal"]:
			pass # Ancient bores open straight into the real carved KCAVERN tunnel dressed with scifi-cave ribs
		else:
			var lw := 12.0
			var lh := 4.4
			var lstart := 3.4
			var llen := 14.0
			if cname == "Twins_ChokeGaugeAndValePortal":
				lw = 10.2
				lh = 4.8
				lstart = 3.8
			var wall_t := 1.4
			var hood := Node3D.new()
			hood.name = "PortalHood_" + str(po["id"])
			hood.position = Vector3(px + d_in.x * (lstart + llen * 0.5), py, pz + d_in.y * (lstart + llen * 0.5))
			hood.rotation.y = yaw
			for side: float in [-1.0, 1.0]:
				var wm := BoxMesh.new()
				wm.size = Vector3(wall_t, lh, llen)
				var wmi := MeshInstance3D.new()
				wmi.mesh = wm
				wmi.material_override = tmat
				wmi.position = Vector3(side * (lw * 0.5 + wall_t * 0.35), lh * 0.5 - 0.2, 0.0)
				wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				hood.add_child(wmi)
			var rm := BoxMesh.new()
			rm.size = Vector3(lw + wall_t * 1.4, 1.4, llen)
			var rmi := MeshInstance3D.new()
			rmi.mesh = rm
			rmi.material_override = tmat
			rmi.position = Vector3(0.0, lh + 0.1, 0.0)
			rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			hood.add_child(rmi)
			leg_node.add_child(hood)

	# Grounded floor-standing wrought-iron torch cressets & animated billboard fire shader (skipping halls, portals, and skylights)
	var pts: Array = L.get("pts_scene", []) as Array
	var tw_leg := float(L.get("width_m", 16.0))
	var valid_torches: Array = []
	for tp_v: Variant in (L.get("torches", []) as Array):
		var tp: Array = tp_v
		var tx := float(tp[0])
		var tz := float(tp[2])
		var skip_t := false
		for h_v: Variant in (L.get("halls", []) as Array):
			var hd: Dictionary = h_v
			var hp: Array = hd["scene_pos"]
			if absf(tx - float(hp[0])) <= float(hd.get("rx", 24.0)) + 4.0 and absf(tz - float(hp[2])) <= float(hd.get("rz", 24.0)) + 4.0:
				skip_t = true
				break
		if not skip_t:
			for po_v: Variant in (L.get("portals", []) as Array):
				var pp: Array = (po_v as Dictionary)["scene_pos"]
				if Vector2(tx - float(pp[0]), tz - float(pp[2])).length() < 18.0:
					skip_t = true
					break
		if not skip_t:
			for sk_v: Variant in (L.get("skylights", []) as Array):
				var skd: Dictionary = sk_v
				var ssp: Array = skd["scene_pos"]
				if Vector2(tx - float(ssp[0]), tz - float(ssp[2])).length() < float(skd["r"]) + 4.0:
					skip_t = true
					break
		if skip_t:
			continue
		var rx := tx
		var rz := tz
		var floor_y := float(tp[1]) - 2.35
		if pts.size() >= 2:
			var best_d2 := INF
			var best_cx := tx
			var best_cz := tz
			var best_fy := floor_y
			var best_perp := Vector2(1.0, 0.0)
			var p2 := Vector2(tx, tz)
			for si in range(1, pts.size()):
				var pa: Array = pts[si - 1]
				var pb: Array = pts[si]
				var a2 := Vector2(float(pa[0]), float(pa[2]))
				var b2 := Vector2(float(pb[0]), float(pb[2]))
				var ab := b2 - a2
				var l2 := ab.length_squared()
				if l2 < 1e-4:
					continue
				var t_seg := clampf((p2 - a2).dot(ab) / l2, 0.0, 1.0)
				var cp2 := a2 + ab * t_seg
				var d2 := p2.distance_squared_to(cp2)
				if d2 < best_d2:
					best_d2 = d2
					best_cx = cp2.x
					best_cz = cp2.y
					best_fy = lerpf(float(pa[1]), float(pb[1]), t_seg)
					var tang := ab.normalized()
					best_perp = Vector2(-tang.y, tang.x)
			var lat := Vector2(tx - best_cx, tz - best_cz)
			if lat.length() < 0.2:
				var side_t := -1.0 if (valid_torches.size() % 2 == 0) else 1.0
				lat = best_perp * (side_t * tw_leg * 0.32)
			elif lat.length() > tw_leg * 0.34:
				lat = lat.normalized() * (tw_leg * 0.34)
			rx = best_cx + lat.x
			rz = best_cz + lat.y
			floor_y = best_fy
		var cup_y := floor_y + 2.35
		valid_torches.append([rx, cup_y, rz, floor_y])
	if not valid_torches.is_empty():
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.14, 0.12, 0.11)
		bmat.roughness = 0.62
		bmat.metallic = 0.72
		if _basalt_tex != null:
			bmat.albedo_texture = _basalt_tex

		# Flanged octagonal wrought-iron pedestal bases embedded firmly into the cave floor shoulder
		var base_m := CylinderMesh.new()
		base_m.top_radius = 0.14
		base_m.bottom_radius = 0.30
		base_m.height = 0.65
		base_m.radial_segments = 8
		var bmm := MultiMesh.new()
		bmm.transform_format = MultiMesh.TRANSFORM_3D
		bmm.mesh = base_m
		bmm.instance_count = valid_torches.size()
		for i in valid_torches.size():
			var tp: Array = valid_torches[i]
			bmm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(float(tp[0]) - ox, float(tp[3]) - 0.025, float(tp[2]) - oz)))
		var bmmi := MultiMeshInstance3D.new()
		bmmi.name = "TorchBases"
		bmmi.multimesh = bmm
		bmmi.material_override = bmat
		bmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bmmi.visibility_range_end = 180.0
		leg_node.add_child(bmmi)

		# Tall tapered wrought-iron cresset shafts running cleanly from pedestal base to brazier cup
		var shaft_m := CylinderMesh.new()
		shaft_m.top_radius = 0.065
		shaft_m.bottom_radius = 0.085
		shaft_m.height = 2.25
		shaft_m.radial_segments = 6
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = shaft_m
		mm.instance_count = valid_torches.size()
		for i in valid_torches.size():
			var tp: Array = valid_torches[i]
			mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(float(tp[0]) - ox, float(tp[3]) + 1.225, float(tp[2]) - oz)))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "TorchBrackets"
		mmi.multimesh = mm
		mmi.material_override = bmat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = 180.0
		leg_node.add_child(mmi)

		# Flared iron brazier cups at cresset tops
		var cup_m := CylinderMesh.new()
		cup_m.top_radius = 0.21
		cup_m.bottom_radius = 0.08
		cup_m.height = 0.24
		cup_m.radial_segments = 8
		var cmm := MultiMesh.new()
		cmm.transform_format = MultiMesh.TRANSFORM_3D
		cmm.mesh = cup_m
		cmm.instance_count = valid_torches.size()
		for i in valid_torches.size():
			var tp: Array = valid_torches[i]
			cmm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(float(tp[0]) - ox, float(tp[1]), float(tp[2]) - oz)))
		var cmmi := MultiMeshInstance3D.new()
		cmmi.name = "TorchCups"
		cmmi.multimesh = cmm
		cmmi.material_override = bmat
		cmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cmmi.visibility_range_end = 180.0
		leg_node.add_child(cmmi)

		# Animated procedural billboard flames (torch_flame.gdshader — integer-hash FBM, per-instance phase, AgX HDR, zero fog)
		var fm := QuadMesh.new()
		fm.size = Vector2(0.60, 0.98)
		var fmat := ShaderMaterial.new()
		fmat.shader = TORCH_FLAME_SHADER
		var fmm := MultiMesh.new()
		fmm.transform_format = MultiMesh.TRANSFORM_3D
		fmm.mesh = fm
		fmm.instance_count = valid_torches.size()
		for i in valid_torches.size():
			var tp: Array = valid_torches[i]
			fmm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(float(tp[0]) - ox, float(tp[1]) + 0.46, float(tp[2]) - oz)))
		var fmmi := MultiMeshInstance3D.new()
		fmmi.name = "TorchFlames"
		fmmi.multimesh = fmm
		fmmi.material_override = fmat
		fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fmmi.visibility_range_end = 180.0
		fmmi.set_meta("torch_positions", valid_torches)
		leg_node.add_child(fmmi)

	# Lavacicles along tube crown (MultiMeshInstance3D, dark glazed basalt)
	if pts.size() >= 2:
		var drips: Array = []
		var tw := float(L.get("width_m", 16.0))
		var th := float(L.get("height_m", 12.0))
		var ds_step := float((L.get("drips_spec", {}) as Dictionary).get("spacing_m", 6.5))
		var cap := int((L.get("drips_spec", {}) as Dictionary).get("count_max", 100))
		var acc := 0.0
		var next_s := 10.0
		var hseed := lid.hash()
		for i in range(1, pts.size()):
			var a: Array = pts[i - 1]
			var b: Array = pts[i]
			var dx := float(b[0]) - float(a[0])
			var dz := float(b[2]) - float(a[2])
			var seg_l := sqrt(dx * dx + dz * dz)
			if seg_l < 0.1:
				continue
			var nx := -dz / seg_l
			var nz := dx / seg_l
			while next_s <= acc + seg_l and drips.size() < cap:
				var u := (next_s - acc) / seg_l
				var r_hash := absf(fposmod(sin(float(hseed + drips.size() * 37)) * 43758.5453, 1.0))
				var lat := (r_hash - 0.5) * tw * 0.45
				var len_d := 0.45 + fposmod(r_hash * 7.3, 1.0) * 0.95
				var dx_l := float(a[0]) + dx * u + nx * lat
				var dz_l := float(a[2]) + dz * u + nz * lat
				var near_open := false
				for po_v2: Variant in (L.get("portals", []) as Array):
					var psp: Array = (po_v2 as Dictionary)["scene_pos"]
					if Vector2(dx_l - float(psp[0]), dz_l - float(psp[2])).length() < 55.0:
						near_open = true
						break
				if not near_open:
					for sk_v2: Variant in (L.get("skylights", []) as Array):
						var skd: Dictionary = sk_v2
						var ssp: Array = skd["scene_pos"]
						if Vector2(dx_l - float(ssp[0]), dz_l - float(ssp[2])).length() < float(skd["r"]) + 6.0:
							near_open = true
							break
				if not near_open:
					drips.append(Vector4(
						dx_l - ox,
						lerpf(float(a[1]), float(b[1]), u) + th - len_d * 0.5 - 0.2,
						dz_l - oz,
						len_d
					))
				next_s += ds_step
			acc += seg_l
		if not drips.is_empty():
			var dm := CylinderMesh.new()
			dm.top_radius = 0.09
			dm.bottom_radius = 0.012
			dm.height = 1.0
			dm.radial_segments = 5
			var dmat := StandardMaterial3D.new()
			dmat.albedo_color = Color(0.24, 0.16, 0.12)
			dmat.roughness = 0.48
			if _basalt_tex != null:
				dmat.albedo_texture = _basalt_tex
			var dmm := MultiMesh.new()
			dmm.transform_format = MultiMesh.TRANSFORM_3D
			dmm.mesh = dm
			dmm.instance_count = drips.size()
			for i in drips.size():
				var dv: Vector4 = drips[i]
				dmm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, dv.w, 1.0)), Vector3(dv.x, dv.y, dv.z)))
			var dmmi := MultiMeshInstance3D.new()
			dmmi.name = "Lavacicles"
			dmmi.multimesh = dmm
			dmmi.material_override = dmat
			dmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			leg_node.add_child(dmmi)

	# Skylight rim fumarole-ferns (PBR textured cards around rim) & sculpted basalt breakdown boulders
	for sk_v: Variant in (L.get("skylights", []) as Array):
		var sk: Dictionary = sk_v
		var sp: Array = sk["scene_pos"]
		var sr := float(sk["r"])
		var gy := float(sk["ground_y"])
		# Natural ring of sculpted basalt rim boulders sealing the cutout lip into the hillside
		var rock_ids := ["boulder_a", "boulder_b", "boulder_c", "boulder_d", "boulder_e", "boulder_f"]
		var has_lic_b := KThirdParty.set_present("godot-rock-pack-1")
		var rim_grp := Node3D.new()
		rim_grp.name = "SkylightRimRocks_" + str(sk["id"])
		var b_fallback_mat := _make_pbr_mat(Color(0.20, 0.19, 0.20), 0.88, true)
		var b_cnt := 14
		for bi in b_cnt:
			var ang_b := TAU * float(bi) / float(b_cnt) + sin(float(bi * 7 + lid.hash())) * 0.16
			var rr_b := sr + 1.55 + fposmod(absf(sin(float(bi * 13 + lid.hash())) * 17.3), 1.9)
			var bx_w := float(sp[0]) + cos(ang_b) * rr_b
			var bz_w := float(sp[2]) + sin(ang_b) * rr_b
			var gy_b := float(region.call("height_at", bx_w, bz_w)) if region != null else gy
			var sc_b := 0.38 + fposmod(absf(sin(float(bi * 29 + lid.hash())) * 9.1), 0.42)
			var rk: Node3D = _make_basalt_boulder(rock_ids[bi % rock_ids.size()]) if has_lic_b else null
			if rk != null:
				rk.position = Vector3(bx_w - ox, gy_b - 0.55 * sc_b, bz_w - oz)
				rk.rotation = Vector3(sin(float(bi * 3.1)) * 0.14, ang_b * 1.7, cos(float(bi * 2.3)) * 0.14)
				rk.scale = Vector3(sc_b * 1.15, sc_b * 0.78, sc_b * 1.05)
				rim_grp.add_child(rk)
			else:
				_add_box_mesh(rim_grp, Vector3(2.8 * sc_b, 1.5 * sc_b, 2.4 * sc_b), Vector3(bx_w - ox, gy_b - 0.25 * sc_b, bz_w - oz), Vector3(0.18, ang_b, -0.14), b_fallback_mat)
		leg_node.add_child(rim_grp)
		if _fern_tex != null:
			var fcm := QuadMesh.new()
			fcm.size = Vector2(1.4, 1.1)
			var fcm_mat := StandardMaterial3D.new()
			fcm_mat.albedo_texture = _fern_tex
			fcm_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			fcm_mat.alpha_scissor_threshold = 0.4
			fcm_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			fcm_mat.roughness = 0.85
			var fcnt := 14
			var rmm := MultiMesh.new()
			rmm.transform_format = MultiMesh.TRANSFORM_3D
			rmm.mesh = fcm
			rmm.instance_count = fcnt
			for k in fcnt:
				var ang := TAU * float(k) / float(fcnt)
				var rr := sr + 1.2 + fposmod(sin(float(k * 19 + lid.hash())) * 13.7, 1.8)
				var pos := Vector3(float(sp[0]) + cos(ang) * rr - ox, gy + 0.35, float(sp[2]) + sin(ang) * rr - oz)
				rmm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, ang + 0.6), pos))
			var rmmi := MultiMeshInstance3D.new()
			rmmi.name = "SkylightFerns_" + str(sk["id"])
			rmmi.multimesh = rmm
			rmmi.material_override = fcm_mat
			rmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			leg_node.add_child(rmmi)

	# Drawn lava sump/lake visual surface for Trap L1 (Red Cistern decoy) and Trap L2 (Boiling Crucible)
	if L.has("lava_sump"):
		var lv: Dictionary = L["lava_sump"]
		var lp: Array = lv["scene_pos"]
		var lr := float(lv.get("radius", 22.0))
		var lmesh := CylinderMesh.new()
		lmesh.top_radius = lr
		lmesh.bottom_radius = lr
		lmesh.height = 0.6
		lmesh.radial_segments = 24
		var lsh := Shader.new()
		lsh.code = """shader_type spatial;
render_mode unshaded, cull_back;
varying vec3 v_loc;
void vertex() { v_loc = VERTEX; }
float lh(vec2 p) {
	uint h = uint(int(p.x) * 73856093) ^ uint(int(p.y) * 19349663);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}
float ln(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(lh(i), lh(i + vec2(1.0, 0.0)), f.x), mix(lh(i + vec2(0.0, 1.0)), lh(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 p = v_loc.xz * 0.32 + vec2(TIME * 0.03, -TIME * 0.02);
	float n1 = ln(p);
	float n2 = ln(p * 2.7 + vec2(4.2, 1.9));
	float ridge = abs(n1 * 2.0 - 1.0) * 0.65 + abs(n2 * 2.0 - 1.0) * 0.35;
	float crack = 1.0 - smoothstep(0.06, 0.28, ridge);
	vec3 crust = vec3(0.055, 0.038, 0.032) + vec3(0.06, 0.02, 0.01) * n2;
	vec3 magma = mix(vec3(0.95, 0.16, 0.02), vec3(1.55, 0.72, 0.14), smoothstep(0.45, 0.95, crack));
	ALBEDO = mix(crust, magma, crack);
}
"""
		var lmat := ShaderMaterial.new()
		lmat.shader = lsh
		var lmi := MeshInstance3D.new()
		lmi.name = "LavaSumpVisual"
		lmi.mesh = lmesh
		lmi.material_override = lmat
		lmi.position = Vector3(float(lp[0]) - ox, float(lp[1]), float(lp[2]) - oz)
		lmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		leg_node.add_child(lmi)

	# Dress ruined Ancient bores (Stair arcology tunnels) with scifi-cave ribs, utility panels & Cataclysm rockfall seal
	if str(L.get("style", "")) == "ancient_ruined":
		_dress_ancient_bore(leg_node, L, ox, oz)

	var surf_y := 700.0
	if not pts.is_empty():
		var mp: Array = pts[pts.size() / 2]
		surf_y = float(region.call("height_at", float(mp[0]), float(mp[2])))
	mounted[lid] = {"node": leg_node, "cavern": cav, "leg": L, "surface_y": surf_y}
	stats["mounted"] = mounted.size()


func update_lighting(sky_node: Node, cam: Camera3D) -> void:
	if mounted.is_empty() or cam == null:
		return
	var cam_surf_y := 700.0
	if holder != null and region != null:
		var loc := holder.to_local(cam.global_position)
		cam_surf_y = holder.to_global(Vector3(loc.x, float(region.call("height_at", loc.x, loc.z)), loc.z)).y
	for lid: String in mounted.keys():
		var ent: Dictionary = mounted[lid]
		var cav := ent["cavern"] as Node
		if cav != null and is_instance_valid(cav):
			var surf_y := cam_surf_y if (holder != null and region != null) else float(ent["surface_y"])
			cav.call("update_lighting", sky_node, cam, surf_y)


func mount_now(leg_id: String = "", near_global: Vector3 = Vector3(INF, 0.0, 0.0)) -> void:
	if tubes_root == null:
		return
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish_job()
	var cam_sc := _cam_to_scene2(near_global) if near_global.x < 1e18 else Vector2(INF, INF)
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		var lid := str(L["id"])
		if mounted.has(lid):
			continue
		var want := false
		if leg_id == "all":
			want = true
		elif leg_id != "":
			want = (lid == leg_id)
		elif cam_sc.x < 1e18:
			want = _leg_distance(L, cam_sc) < minf(float(L.get("mount_r", 3800.0)), 1800.0)
		if want:
			var parsed := KCavernScript.parse_files(str(L["cavern_json"]))
			if not parsed.is_empty():
				_build_leg_node(L, parsed)


func _find_leg(lid: String) -> Dictionary:
	for L_v: Variant in legs:
		if str((L_v as Dictionary)["id"]) == lid:
			return L_v as Dictionary
	return {}


## Returns true when global_pos lies inside (or immediately below the portal/skylight mouth of) any accessible leg.
## Used by xanadu_open._under_ground_ok() so fly/walk cameras are not clamped up onto the surface inside tubes.
func contains_point(global_pos: Vector3) -> bool:
	if holder == null:
		return false
	var p := holder.to_local(global_pos)
	var pxz := Vector2(p.x, p.z)
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		for h_v: Variant in (L.get("halls", []) as Array):
			var hd: Dictionary = h_v
			var hp: Array = hd["scene_pos"]
			var rx := float(hd.get("rx", 24.0)) + 12.0
			var rz := float(hd.get("rz", 24.0)) + 12.0
			if absf(p.x - float(hp[0])) <= rx and absf(p.z - float(hp[2])) <= rz and p.y >= float(hd.get("floor_y", -1e9)) - 3.5:
				return true
		for sk_v: Variant in (L.get("skylights", []) as Array):
			var skd: Dictionary = sk_v
			var sp: Array = skd["scene_pos"]
			if pxz.distance_to(Vector2(float(sp[0]), float(sp[2]))) <= float(skd["r"]) + 8.0 and p.y >= float(skd.get("floor_y", -1e9)) - 3.5:
				return true
		var pts: Array = L.get("pts_scene", []) as Array
		for i in range(1, pts.size()):
			var a: Array = pts[i - 1]
			var b: Array = pts[i]
			var a2 := Vector2(float(a[0]), float(a[2]))
			var b2 := Vector2(float(b[0]), float(b[2]))
			var ab := b2 - a2
			var l2 := maxf(ab.length_squared(), 1e-5)
			var t := clampf((pxz - a2).dot(ab) / l2, 0.0, 1.0)
			if pxz.distance_to(a2 + ab * t) <= 55.0:
				var fy := lerpf(float(a[1]), float(b[1]), t)
				if p.y >= fy - 3.5:
					return true
	return false


## True only when camera is deeply inside a closed tube (>10 m below ground, >75 m from any skylight or portal).
## Used to skip drawing surface flora_root while underground.
func is_deep_underground(global_pos: Vector3) -> bool:
	if holder == null or region == null:
		return false
	if not contains_point(global_pos):
		return false
	var p := holder.to_local(global_pos)
	var gy := float(region.call("height_at", p.x, p.z))
	if p.y >= gy - 10.0:
		return false
	var pxz := Vector2(p.x, p.z)
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		for sk_v: Variant in (L.get("skylights", []) as Array):
			var sp: Array = (sk_v as Dictionary)["scene_pos"]
			if pxz.distance_to(Vector2(float(sp[0]), float(sp[2]))) <= 75.0:
				return false
		for po_v: Variant in (L.get("portals", []) as Array):
			var pp: Array = (po_v as Dictionary)["scene_pos"]
			if pxz.distance_to(Vector2(float(pp[0]), float(pp[2]))) <= 75.0:
				return false
	return true


## Register all skylight holes, portal mouths, and open approach aprons with XaSampler so live grass & bushes
## stay completely clear of every carved opening (MeadowSward / NearBushes read XaSampler.pave_bins).
func register_grass_keeps(smp: RefCounted) -> void:
	if smp == null:
		return
	for h_v: Variant in skylight_holes:
		var h: Vector3 = h_v
		smp.call("_stamp_disk_pave", Vector2(h.x, h.y), h.z + 2.5)
	for L_v: Variant in legs:
		var L: Dictionary = L_v
		for po_v: Variant in (L.get("portals", []) as Array):
			var po: Dictionary = po_v
			var sp: Array = po["scene_pos"]
			var d_arr: Array = po["dir_xz"]
			var d_out := -Vector2(float(d_arr[0]), float(d_arr[1])).normalized()
			var pr := float(po.get("notch_w", 24.0)) * 0.42
			var base := Vector2(float(sp[0]), float(sp[2]))
			for u: float in [0.0, 10.0, 20.0]:
				smp.call("_stamp_disk_pave", base + d_out * u, pr)


func _clear_children(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.mesh = null
		mi.material_override = null
	for ch: Node in n.get_children():
		n.remove_child(ch)
		ch.queue_free()


func _make_pbr_mat(col: Color, rough: float, use_basalt: bool = true, metallic: float = 0.0, emit: Color = Color.BLACK, emit_e: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metallic
	if use_basalt and _basalt_tex != null:
		m.albedo_texture = _basalt_tex
	if emit_e > 0.0:
		m.emission_enabled = true
		m.emission = emit
		m.emission_energy_multiplier = emit_e
	return m


func _add_box_mesh(parent: Node3D, sz: Vector3, pos: Vector3, rot: Vector3, mat: Material, col_body: StaticBody3D = null) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	if col_body != null:
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = sz
		cs.shape = bx
		cs.position = pos
		cs.rotation = rot
		col_body.add_child(cs)
	return mi


func _add_brazier(parent: Node3D, pos: Vector3, iron_mat: Material, coal_mat: Material, add_light: bool = false) -> void:
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.42
	bowl.bottom_radius = 0.24
	bowl.height = 0.26
	bowl.radial_segments = 8
	var bmi := MeshInstance3D.new()
	bmi.mesh = bowl
	bmi.material_override = iron_mat
	bmi.position = pos + Vector3(0.0, 0.92, 0.0)
	bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(bmi)
	for k in 3:
		var a := TAU * float(k) / 3.0
		_add_box_mesh(parent, Vector3(0.06, 1.05, 0.06), pos + Vector3(cos(a) * 0.24, 0.45, sin(a) * 0.24), Vector3(sin(a) * 0.12, 0.0, -cos(a) * 0.12), iron_mat)
	var em := CylinderMesh.new()
	em.top_radius = 0.34
	em.bottom_radius = 0.30
	em.height = 0.10
	em.radial_segments = 8
	var emi := MeshInstance3D.new()
	emi.mesh = em
	emi.material_override = coal_mat
	emi.position = pos + Vector3(0.0, 1.02, 0.0)
	emi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(emi)
	var rf := KRayFireScript.make(parent, pos + Vector3(0.0, 1.00, 0.0))
	rf.name = "BrazierFire"
	rf.preset("brazier")
	rf.light_energy = 2.4 if add_light else 0.0
	rf.light.omni_range = 16.0
	rf.light.light_energy = rf.light_energy
	rf.light.visible = add_light
	rf.quad.visibility_range_end = 120.0


func _strip_concave_bodies(root: Node) -> void:
	var bodies: Array = []
	for ch: Node in root.find_children("*", "StaticBody3D", true, false):
		bodies.append(ch)
	if root is StaticBody3D:
		bodies.append(root)
	for b_v: Variant in bodies:
		var b := b_v as Node
		var p := b.get_parent()
		if p != null:
			p.remove_child(b)
		b.free()


func _load_glb_direct(res_path: String) -> Node3D:
	var abs_p := ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p):
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	preload("res://krator/glb_mips.gd").want(st)
	if doc.append_from_file(abs_p, st) == OK:
		preload("res://krator/glb_tex_share.gd").share_file(st, abs_p)
		return doc.generate_scene(st) as Node3D
	return null


func _ensure_licensed_meshes() -> void:
	if _licensed_glb_loaded:
		return
	_licensed_glb_loaded = true
	if KThirdParty.set_present("canyon"):
		var arch_path := "res://assets/third-party/licensed/desert-canyon/pieces/Canyon_Arch.glb"
		if FileAccess.file_exists(ProjectSettings.globalize_path(arch_path) + ".import"):
			_canyon_arch_proto = KThirdParty.piece("canyon", "Canyon_Arch", false)
		else:
			_canyon_arch_proto = _load_glb_direct(arch_path)
		if _canyon_arch_proto != null:
			_strip_concave_bodies(_canyon_arch_proto)
	if KThirdParty.set_present("godot-rock-pack-1"):
		var rocks_path := "res://assets/third-party/licensed/rocks/godot-rock-pack-1/rocks.glb"
		var root_r: Node3D = null
		if FileAccess.file_exists(ProjectSettings.globalize_path(rocks_path) + ".import"):
			var ps := load(rocks_path) as PackedScene
			if ps != null:
				root_r = ps.instantiate() as Node3D
		else:
			root_r = _load_glb_direct(rocks_path)
		if root_r != null:
			for rid: String in ["boulder_a", "boulder_b", "boulder_c", "boulder_d", "boulder_e", "boulder_f", "cliff_a", "cliff_b", "cliff_c", "cliff_d", "cliff_e", "cliff_f", "cliff_g", "cliff_h", "pile_a", "pile_b"]:
				var h := root_r.find_child(rid, true, false)
				if h == null:
					continue
				var mis := h.find_children("*", "MeshInstance3D", true, false)
				if h is MeshInstance3D:
					mis.push_front(h)
				if not mis.is_empty():
					var m := (mis[0] as MeshInstance3D).mesh
					if m != null:
						_rocks_glb_cache[rid] = m
			root_r.free()
	var extra_pieces: Dictionary = {
		"Canyon_Boulder_3": "res://assets/third-party/licensed/desert-canyon/pieces/Canyon_Boulder_3.glb",
		"Canyon_Boulder_4": "res://assets/third-party/licensed/desert-canyon/pieces/Canyon_Boulder_4.glb",
		"ROCK_Clf_Overhang_Granite_B": "res://assets/third-party/licensed/rocks/psx-rocks/ROCK_Clf_Overhang_Granite_B.glb",
		"ROCK_Her_Pillar_HexBasalt_A": "res://assets/third-party/licensed/rocks/psx-rocks/ROCK_Her_Pillar_HexBasalt_A.glb",
		"ROCK_Med_Basalt_Jagged_A": "res://assets/third-party/licensed/rocks/psx-rocks/ROCK_Med_Basalt_Jagged_A.glb",
		"Sci-Fi_Industrial_Support_Arch": "res://assets/third-party/licensed/scifi-cave/pieces/Sci-Fi_Industrial_Support_Arch.gltf",
		"Sci-Fi_Cave_Wall_Segment": "res://assets/third-party/licensed/scifi-cave/pieces/Sci-Fi_Cave_Wall_Segment.gltf",
		"Sci-Fi_Cave_Ceiling_Vent": "res://assets/third-party/licensed/scifi-cave/pieces/Sci-Fi_Cave_Ceiling_Vent.gltf",
		"The_Control_Cable_Junction_Wall": "res://assets/third-party/licensed/scifi-cave/pieces/The_Control_Cable_Junction_Wall.gltf",
		"The_Pipe_Junction_Wall": "res://assets/third-party/licensed/scifi-cave/pieces/The_Pipe_Junction_Wall.gltf",
		"The_Heavy_Support_Bracket_Wall": "res://assets/third-party/licensed/scifi-cave/pieces/The_Heavy_Support_Bracket_Wall.gltf",
		"Rock_Vertical_Metal_Pillar": "res://assets/third-party/licensed/scifi-cave/pieces/Rock_Vertical_Metal_Pillar.gltf",
		"Rock_Horizontal_Metal_Pillar": "res://assets/third-party/licensed/scifi-cave/pieces/Rock_Horizontal_Metal_Pillar.gltf",
	}
	for pk: String in extra_pieces.keys():
		var rp: String = str(extra_pieces[pk])
		if FileAccess.file_exists(ProjectSettings.globalize_path(rp)):
			var nd := _load_glb_direct(rp)
			if nd != null:
				_strip_concave_bodies(nd)
				_licensed_piece_cache[pk] = nd


func _spawn_licensed_piece(key: String, parent: Node3D, pos: Vector3, rot: Vector3, scl: Vector3, mat_override: Material = null, shadow: bool = false) -> Node3D:
	_ensure_licensed_meshes()
	if not _licensed_piece_cache.has(key):
		return null
	var dup := (_licensed_piece_cache[key] as Node3D).duplicate() as Node3D
	if dup == null:
		return null
	dup.owner = null
	_strip_concave_bodies(dup)
	dup.position = pos
	dup.rotation = rot
	dup.scale = scl
	var sh_mode := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mis := dup.find_children("*", "MeshInstance3D", true, false)
	if dup is MeshInstance3D:
		mis.push_front(dup)
	for mi_v: Node in mis:
		var mi := mi_v as MeshInstance3D
		if mat_override != null:
			mi.material_override = mat_override
		mi.cast_shadow = sh_mode
		mi.visibility_range_end = 260.0 if key.begins_with("Canyon_Butte") else 220.0
	parent.add_child(dup)
	return dup


func _dress_ancient_bore(leg_node: Node3D, L: Dictionary, ox: float, oz: float) -> void:
	_ensure_licensed_meshes()
	var pts: Array = L.get("pts_scene", []) as Array
	if pts.size() < 2:
		return
	var tw := float(L.get("width_m", 16.0))
	var th := float(L.get("height_m", 11.5))
	var grp := Node3D.new()
	grp.name = "AncientBoreProps"
	leg_node.add_child(grp)

	var hseed := str(L["id"]).hash()
	var wall_keys := ["The_Pipe_Junction_Wall", "The_Control_Cable_Junction_Wall", "The_Heavy_Support_Bracket_Wall"]
	var cliff_mat: Material = _twins_basalt_rock_mat()
	var deck_mat := _make_pbr_mat(Color(0.14, 0.135, 0.14), 0.92, true)
	var curb_mat := _make_pbr_mat(Color(0.18, 0.20, 0.22), 0.65, false, 0.55)
	var guide_mat := _make_pbr_mat(Color(0.22, 0.215, 0.22), 0.90, true)
	var tie_mat := _make_pbr_mat(Color(0.15, 0.135, 0.125), 0.88, false, 0.25)
	var rail_mat := _make_pbr_mat(Color(0.36, 0.27, 0.22), 0.56, false, 0.72)
	var slot_mat := _make_pbr_mat(Color(0.28, 0.22, 0.15), 0.65, false, 0.60)
	var buf_mat := _make_pbr_mat(Color(0.46, 0.24, 0.11), 0.78, false, 0.35)
	var guide_xforms: Array[Transform3D] = []
	var rail_xforms: Array[Transform3D] = []
	var slot_xforms: Array[Transform3D] = []
	var tie_xforms: Array[Transform3D] = []
	var track_offsets := [-3.0, 3.0]
	var acc := 0.0
	var next_arch := 20.0
	var arch_idx := 0
	for i in range(1, pts.size()):
		var a: Array = pts[i - 1]
		var b: Array = pts[i]
		var pa := Vector3(float(a[0]), float(a[1]), float(a[2]))
		var pb := Vector3(float(b[0]), float(b[1]), float(b[2]))
		var dx := pb.x - pa.x
		var dy := pb.y - pa.y
		var dz := pb.z - pa.z
		var seg_l := sqrt(dx * dx + dz * dz)
		if seg_l < 0.1:
			continue
		var seg3 := (pb - pa).length()
		var fwd := (pb - pa) / seg3
		var right := fwd.cross(Vector3.UP)
		if right.length_squared() < 1e-6:
			right = Vector3.RIGHT
		else:
			right = right.normalized()
		var up := right.cross(fwd).normalized()
		var seg_basis := Basis(right, up, -fwd)
		var yaw := atan2(-dx, -dz)
		var pitch := atan2(dy, seg_l)
		var perp := Vector2(-dz / seg_l, dx / seg_l)
		# Continuous weathered Ancient concrete/steel roadway deck & twin outer service curbs (skipping halls)
		var mx := 0.5 * (pa.x + pb.x)
		var my := 0.5 * (pa.y + pb.y)
		var mz := 0.5 * (pa.z + pb.z)
		var mid_loc := Vector3(mx - ox, my, mz - oz)
		var seg_in_hall := false
		for h_v0: Variant in (L.get("halls", []) as Array):
			var hd0: Dictionary = h_v0
			var hp0: Array = hd0["scene_pos"]
			if absf(mx - float(hp0[0])) <= float(hd0.get("rx", 22.0)) and absf(mz - float(hp0[2])) <= float(hd0.get("rz", 16.0)):
				seg_in_hall = true
				break
		if not seg_in_hall:
			var d_mi := _add_box_mesh(grp, Vector3(tw * 0.88, 0.80, seg3 + 1.2), Vector3(mx - ox, my - 0.35, mz - oz), Vector3(pitch, yaw, 0.0), deck_mat)
			d_mi.visibility_range_end = 260.0
			for side_c: float in [-1.0, 1.0]:
				var c_mi := _add_box_mesh(grp, Vector3(0.55, 0.42, seg3 + 0.8), Vector3(mx + perp.x * (side_c * tw * 0.42) - ox, my + 0.14, mz + perp.y * (side_c * tw * 0.42) - oz), Vector3(pitch, yaw, 0.0), curb_mat)
				c_mi.visibility_range_end = 260.0
		# Defunct Ancient Line twin train tracks (6 m centers, 1.44 m rail gauge, unlit power slot; stop before rockfall seal)
		var is_sealed_tail := bool(L.get("seal_end", false)) and i == pts.size() - 1
		if not is_sealed_tail:
			var g_len := seg3 + 0.35
			var r_len := seg3 + 0.25
			var s_len := seg3 + 0.20
			for ti_idx in track_offsets.size():
				var tx: float = float(track_offsets[ti_idx])
				var t_ctr := mid_loc + right * tx
				guide_xforms.append(Transform3D(seg_basis.scaled_local(Vector3(1.0, 1.0, g_len)), t_ctr + up * 0.24))
				slot_xforms.append(Transform3D(seg_basis.scaled_local(Vector3(1.0, 1.0, s_len)), t_ctr + up * 0.47))
				var r_dmg := fposmod(absf(sin(float(hseed + i * 73 + ti_idx * 19)) * 43758.5453), 1.0)
				var damaged := (i > 2) and (r_dmg < 0.18)
				var drop_side := 0 if (r_dmg < 0.09) else 1
				for side_i in 2:
					var rx_off: float = -0.72 if side_i == 0 else 0.72
					if damaged and side_i == drop_side:
						# Buckled / displaced defunct rail stub resting skewed off the guideway
						var b_basis := (seg_basis * Basis(Vector3.UP, 0.18 if side_i == 0 else -0.18) * Basis(Vector3.FORWARD, 0.25 if side_i == 0 else -0.25)).scaled_local(Vector3(1.0, 1.0, 8.0))
						rail_xforms.append(Transform3D(b_basis, t_ctr + right * (rx_off + (0.65 if side_i == 1 else -0.65)) + up * 0.49))
					else:
						rail_xforms.append(Transform3D(seg_basis.scaled_local(Vector3(1.0, 1.0, r_len)), t_ctr + right * rx_off + up * 0.56))
				var tie_step := 2.2
				var n_ties := maxi(1, int(floor(seg3 / tie_step)))
				for k_t in n_ties:
					if damaged and (k_t % 5 == 2 or k_t % 5 == 3):
						continue
					var u_t := (float(k_t) + 0.5) / float(n_ties)
					var tp_l := pa.lerp(pb, u_t) - Vector3(ox, 0.0, oz) + right * tx + up * 0.44
					tie_xforms.append(Transform3D(seg_basis, tp_l))
		while next_arch <= acc + seg_l:
			var u := (next_arch - acc) / seg_l
			var cx := lerpf(float(a[0]), float(b[0]), u)
			var cy := lerpf(float(a[1]), float(b[1]), u)
			var cz := lerpf(float(a[2]), float(b[2]), u)
			var skip_p := false
			for po_v: Variant in (L.get("portals", []) as Array):
				var psp: Array = (po_v as Dictionary)["scene_pos"]
				if Vector2(cx - float(psp[0]), cz - float(psp[2])).length() < 20.0:
					skip_p = true
					break
			if not skip_p:
				for h_v: Variant in (L.get("halls", []) as Array):
					var hd: Dictionary = h_v
					var hp: Array = hd["scene_pos"]
					if absf(cx - float(hp[0])) <= float(hd.get("rx", 22.0)) and absf(cz - float(hp[2])) <= float(hd.get("rz", 16.0)):
						skip_p = true
						break
			if not skip_p:
				# Subtle deterministic Cataclysm quake tilt on ~30% of steel arches
				var r_q := fposmod(absf(sin(float(hseed + arch_idx * 41)) * 43758.5453), 1.0)
				var tilt_z := (r_q - 0.5) * 0.10 if r_q < 0.30 else 0.0
				_spawn_licensed_piece(
					"Sci-Fi_Industrial_Support_Arch", grp,
					Vector3(cx - ox, cy - 0.95, cz - oz),
					Vector3(0.0, yaw, tilt_z),
					Vector3(tw / 5.75, (th + 1.55) / 3.88, 1.65),
					null, false
				)
				# Alternating industrial utility junction walls embedded firmly into lower bore walls
				for side: float in [-1.0, 1.0]:
					var wk: String = wall_keys[(arch_idx + (0 if side < 0.0 else 1)) % wall_keys.size()]
					var wx := cx + perp.x * (side * (tw * 0.50 + 0.3))
					var wz := cz + perp.y * (side * (tw * 0.50 + 0.3))
					var wyaw := yaw + (PI * 0.5 if side < 0.0 else -PI * 0.5)
					_spawn_licensed_piece(wk, grp, Vector3(wx - ox, cy - 0.85, wz - oz), Vector3(0.0, wyaw, 0.0), Vector3(1.85, 1.95, 1.35), null, false)
				# Overhead ceiling vents every second arch (40 m)
				if arch_idx % 2 == 0:
					_spawn_licensed_piece("Sci-Fi_Cave_Ceiling_Vent", grp, Vector3(cx - ox, cy + th - 2.3, cz - oz), Vector3(0.0, yaw, 0.0), Vector3(1.4, 1.0, 1.4), null, false)
				# Occasional collapsed girder & basalt rubble on outer shoulder (keeping central 6.6 m lane clear)
				if arch_idx % 3 == 1:
					var sd := -1.0 if (arch_idx % 2 == 0) else 1.0
					var gx := cx + perp.x * (sd * tw * 0.30)
					var gz := cz + perp.y * (sd * tw * 0.30)
					_spawn_licensed_piece("ROCK_Med_Basalt_Jagged_A", grp, Vector3(gx - ox, cy - 0.15, gz - oz), Vector3(0.0, yaw + r_q * 2.0, 0.0), Vector3(1.8, 1.25, 1.6), cliff_mat, false)
					_spawn_licensed_piece("Rock_Horizontal_Metal_Pillar", grp, Vector3(gx - ox, cy + 0.1, gz - oz), Vector3(0.08, yaw + 0.45 * sd, 0.22 * sd), Vector3(0.95, 0.90, 0.95), null, false)
				arch_idx += 1
			next_arch += 20.0
		acc += seg_l

	# Batch Ancient Line twin train tracks into 4 MultiMeshInstance3D draw calls (zero physics bodies)
	var track_batches: Array = [
		["AncientTrackGuideways", Vector3(2.6, 0.38, 1.0), guide_mat, guide_xforms],
		["AncientTrackRails", Vector3(0.14, 0.18, 1.0), rail_mat, rail_xforms],
		["AncientTrackSlots", Vector3(0.26, 0.10, 1.0), slot_mat, slot_xforms],
		["AncientTrackTies", Vector3(2.85, 0.10, 0.28), tie_mat, tie_xforms],
	]
	for tb: Array in track_batches:
		var xfs: Array = tb[3] as Array
		if xfs.is_empty():
			continue
		var tbm := BoxMesh.new()
		tbm.size = tb[1] as Vector3
		var tmm := MultiMesh.new()
		tmm.transform_format = MultiMesh.TRANSFORM_3D
		tmm.mesh = tbm
		tmm.instance_count = xfs.size()
		for xi in xfs.size():
			tmm.set_instance_transform(xi, xfs[xi] as Transform3D)
		var tmmi := MultiMeshInstance3D.new()
		tmmi.name = str(tb[0])
		tmmi.multimesh = tmm
		tmmi.material_override = tb[2] as Material
		tmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tmmi.visibility_range_end = 550.0
		grp.add_child(tmmi)

	# Cataclysm megabreccia rockfall seal at the collapsed far end of the ruined bore
	if bool(L.get("seal_end", false)):
		var e_pt: Array = pts[-1]
		var e_prev: Array = pts[-2]
		var edx := float(e_pt[0]) - float(e_prev[0])
		var edy := float(e_pt[1]) - float(e_prev[1])
		var edz := float(e_pt[2]) - float(e_prev[2])
		var eyaw := atan2(-edx, -edz)
		var elen := maxf(sqrt(edx * edx + edz * edz), 0.1)
		var b_back := Vector3(edx / elen, edy / elen, edz / elen)
		# Weathered Line buffer stops across both tracks ~14 m ahead of the rockfall seal
		var buf_grp := Node3D.new()
		buf_grp.name = "AncientTrackBufferStops"
		buf_grp.position = Vector3(float(e_pt[0]) - ox, float(e_pt[1]), float(e_pt[2]) - oz) - b_back * 14.0
		buf_grp.rotation.y = eyaw
		for tx_b: float in track_offsets:
			_add_box_mesh(buf_grp, Vector3(2.4, 1.1, 0.75), Vector3(tx_b, 0.65, 0.0), Vector3.ZERO, buf_mat)
			_add_box_mesh(buf_grp, Vector3(2.6, 0.22, 0.22), Vector3(tx_b, 1.02, 0.42), Vector3.ZERO, rail_mat)
		grp.add_child(buf_grp)
		var seal_grp := Node3D.new()
		seal_grp.name = "CataclysmMegabrecciaSeal"
		seal_grp.position = Vector3(float(e_pt[0]) - ox, float(e_pt[1]), float(e_pt[2]) - oz)
		seal_grp.rotation.y = eyaw
		_spawn_rock_mesh("cliff_f", seal_grp, Vector3(-2.8, -0.8, 2.2), Vector3(0.08, 0.25, 0.0), Vector3(1.45, 1.55, 1.35), cliff_mat, false)
		_spawn_rock_mesh("cliff_f", seal_grp, Vector3(3.0, -0.8, 2.6), Vector3(0.06, -0.35, 0.0), Vector3(1.45, 1.55, 1.35), cliff_mat, false)
		_spawn_licensed_piece("Canyon_Boulder_3", seal_grp, Vector3(-4.2, -0.2, 5.5), Vector3(0.2, 0.8, -0.1), Vector3(2.8, 2.4, 2.6), cliff_mat, false)
		_spawn_licensed_piece("Canyon_Boulder_4", seal_grp, Vector3(4.5, -0.1, 5.8), Vector3(-0.15, -0.6, 0.2), Vector3(2.9, 2.5, 2.7), cliff_mat, false)
		_spawn_licensed_piece("Canyon_Boulder_3", seal_grp, Vector3(0.2, 3.2, 4.2), Vector3(0.3, 1.7, 0.15), Vector3(2.6, 2.2, 2.5), cliff_mat, false)
		_spawn_licensed_piece("Rock_Vertical_Metal_Pillar", seal_grp, Vector3(-3.0, -0.2, 7.6), Vector3(0.28, 0.4, -0.35), Vector3(1.8, 2.2, 1.6), null, false)
		_spawn_licensed_piece("Rock_Horizontal_Metal_Pillar", seal_grp, Vector3(2.2, 1.6, 7.2), Vector3(-0.18, 0.55, 0.42), Vector3(1.7, 1.5, 1.5), null, false)
		grp.add_child(seal_grp)


func _twins_basalt_rock_mat() -> Material:
	var bmat: Material = KThirdParty.rock_material_def(
		"canyon",
		"twins_basalt_dark",
		{"primary": "rock.basalt.vesicular"},
		{"primary_albedo_color": Color(0.32, 0.30, 0.32, 1.0), "albedo_curvature_lightening": 0.08}
	)
	if bmat == null:
		bmat = _make_pbr_mat(Color(0.20, 0.19, 0.20), 0.90, true)
	return bmat


func _make_basalt_boulder(rock_id: String) -> MeshInstance3D:
	_ensure_licensed_meshes()
	if not _rocks_glb_cache.has(rock_id):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = _rocks_glb_cache[rock_id] as Mesh
	mi.material_override = _twins_basalt_rock_mat()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return mi


func _spawn_rock_mesh(rock_id: String, parent: Node3D, pos: Vector3, rot: Vector3, scl: Vector3, mat_override: Material = null, shadow: bool = false) -> MeshInstance3D:
	_ensure_licensed_meshes()
	if not _rocks_glb_cache.has(rock_id):
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = _rocks_glb_cache[rock_id] as Mesh
	mi.material_override = mat_override if mat_override != null else _twins_basalt_rock_mat()
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 260.0
	parent.add_child(mi)
	return mi


## Build a realistic sculpted vesicular-basalt arch using the third-party Canyon_Arch mesh (retextured with
## rock.basalt.vesicular triplanar PBR shader, zero trimesh under TwinsTubes) plus flanking basalt boulders.
func _build_realistic_basalt_arch(parent: Node3D, span_w: float, arch_h: float, add_collider_body: bool = false) -> bool:
	_ensure_licensed_meshes()
	if _canyon_arch_proto == null:
		return false
	var arch := _canyon_arch_proto.duplicate() as Node3D
	if arch == null:
		return false
	arch.owner = null
	_strip_concave_bodies(arch)
	# Native Canyon_Arch.glb size ~ [66.78, 47.88, 20.01], min.y = -3.0, max.y = 44.88
	var sx := span_w / 66.78
	var sy := arch_h / 44.88
	var sz := 0.55
	arch.scale = Vector3(sx, sy, sz)
	arch.position = Vector3(0.0, -0.6, 0.0)
	var bmat: Material = _twins_basalt_rock_mat()
	for mi_v: Node in arch.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		mi.material_override = bmat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(arch)
	# Flank arch pillar feet with sculpted basalt boulders so the base blends naturally into the ground
	if not _rocks_glb_cache.is_empty():
		var b_specs: Array = [
			["boulder_a", Vector3(-span_w * 0.42, -0.5, 2.2), 0.85, 0.4],
			["boulder_c", Vector3(span_w * 0.42, -0.6, 2.4), 0.92, 1.8],
			["boulder_b", Vector3(-span_w * 0.46, -0.5, -2.5), 0.78, 2.9],
			["boulder_e", Vector3(span_w * 0.46, -0.5, -2.3), 0.80, 4.1],
		]
		for bs: Array in b_specs:
			var rk := _make_basalt_boulder(str(bs[0]))
			if rk != null:
				rk.position = bs[1] as Vector3
				rk.rotation.y = float(bs[3])
				rk.scale = Vector3.ONE * float(bs[2])
				parent.add_child(rk)
	if add_collider_body:
		var sb := StaticBody3D.new()
		sb.name = "ArchPillarCol"
		for side: float in [-1.0, 1.0]:
			var cs := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			bx.size = Vector3(span_w * 0.24, arch_h * 0.78, 10.0)
			cs.shape = bx
			cs.position = Vector3(side * span_w * 0.36, arch_h * 0.36, 0.0)
			sb.add_child(cs)
		parent.add_child(sb)
	return true


## Replace legacy floating miniature-diorama GLBs inside Tally Hall and First Breath with real cave-fitted,
## floor-seated interiors and a continuous full-height skylight ladder reaching the real surface rim,
## and upgrade the North Basalt Arch to the sculpted third-party Canyon_Arch in vesicular basalt.
## Preserves the Setpiece_* container nodes so twins_sites.elements() and xanadu_twins_test.gd stay 100% green.
func dress_enclosed_stations(twins_sites: Node) -> void:
	if twins_sites == null:
		return
	# a deferred station (xa_twins_sites.gd defer) is dressed when its build runs; the built ones now
	if not twins_sites.is_connected("station_built", dress_station):
		twins_sites.connect("station_built", dress_station)
	var SiteGate: GDScript = preload("res://xanadu/xa_site_gate.gd")
	var looks: Dictionary = twins_sites.get("looks")
	for sid: String in looks.keys():
		if not SiteGate.deferred(looks[sid] as Node3D):
			dress_station(sid, looks[sid] as Node3D)


## one built station's dressing from the tubes (the Tally Hall, the First Breath ladder, the North Arch, the Stair's bore portal)
func dress_station(sid: String, look: Node3D) -> void:
	_ensure_assets()
	if sid == "route-a-tally-hall":
		_dress_tally_hall(look)
	elif sid == "route-a-first-breath":
		_dress_first_breath_ladder(look)
	elif sid == "route-a-north-arch":
		_dress_north_arch(look)
	elif sid == "stair" and not _find_leg("stair_theodiga_e").is_empty():
		var slook := look
		var sroot := slook.get_node_or_null("CatchOasesAndCaravansPass") as Node3D
		if sroot != null:
			var bp := sroot.get_node_or_null("Setpiece_Catch_StairTheodigaBorePortal") as Node3D
			if bp != null:
				_clear_children(bp)


func _dress_north_arch(look: Node3D) -> void:
	if look == null or not KThirdParty.set_present("canyon"):
		return
	var root := look.get_node_or_null("TwinsTwoHornsGuidePathsPass") as Node3D
	if root == null:
		return
	var arch_sp := root.get_node_or_null("Setpiece_Twins_NorthBasaltArchMouth") as Node3D
	if arch_sp == null:
		return
	_clear_children(arch_sp)
	_build_realistic_basalt_arch(arch_sp, 26.0, 19.0, true)


func _dress_tally_hall(look: Node3D) -> void:
	if look == null:
		return
	var root := look.get_node_or_null("TwinsTwoHornsGuidePathsPass") as Node3D
	if root == null:
		return
	var a1e := _find_leg("a1_e")
	if a1e.is_empty() or (a1e.get("halls", []) as Array).is_empty():
		return
	var h0: Dictionary = (a1e["halls"] as Array)[0]
	var hall_y := float(h0.get("floor_y", 692.0))
	var floor_loc := hall_y - look.position.y

	var basalt_mat := _make_pbr_mat(Color(0.24, 0.23, 0.24), 0.86, true)
	var basalt_dark := _make_pbr_mat(Color(0.14, 0.13, 0.14), 0.82, true)
	var timber_mat := _make_pbr_mat(Color(0.32, 0.21, 0.12), 0.88, false)
	var iron_mat := _make_pbr_mat(Color(0.16, 0.14, 0.13), 0.62, false, 0.72)
	var coal_mat := _make_pbr_mat(Color(0.14, 0.04, 0.01), 0.92, true, 0.0, Color(0.85, 0.18, 0.03), 0.9)
	var rug_red := _make_pbr_mat(Color(0.42, 0.12, 0.09), 0.94, false)
	var rug_ochre := _make_pbr_mat(Color(0.56, 0.36, 0.12), 0.94, false)
	var water_mat := _make_pbr_mat(Color(0.06, 0.14, 0.18), 0.08, false, 0.25)

	for ch: Node in root.get_children():
		var nm := str(ch.name)
		# Hide fake white cave_sun_shaft cone inside closed basalt hall (keep alive so ctb_caravans_and_fauna._plumes never dereferences a freed node)
		if "Plume" in nm or "SunShaft" in nm or "Steam" in nm or "Shaft" in nm:
			if ch is Node3D:
				(ch as Node3D).visible = false
			continue
		if ch is OmniLight3D:
			(ch as OmniLight3D).position.y = floor_loc + 3.2
			continue
		if not (ch is Node3D):
			continue
		var n3 := ch as Node3D
		if nm == "Setpiece_Twins_HallOfTallyMarksCistern":
			_clear_children(n3)
			n3.position.y = floor_loc
			var col := StaticBody3D.new()
			col.name = "CisternCol"
			n3.add_child(col)
			# Open-topped octagonal carved basalt drip-cistern seated flush into the real cave floor
			var r_c := 4.4
			for k in 8:
				var ang := TAU * float(k) / 8.0
				_add_box_mesh(n3, Vector3(3.8, 1.5, 0.85), Vector3(cos(ang) * r_c, 0.25, sin(ang) * r_c), Vector3(0.0, -ang + PI * 0.5, 0.0), basalt_mat, col)
			var wm := CylinderMesh.new()
			wm.top_radius = r_c - 0.35
			wm.bottom_radius = r_c - 0.35
			wm.height = 0.25
			wm.radial_segments = 16
			var wmi := MeshInstance3D.new()
			wmi.mesh = wm
			wmi.material_override = water_mat
			wmi.position = Vector3(0.0, 0.38, 0.0)
			wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n3.add_child(wmi)
			_add_box_mesh(n3, Vector3(1.6, 0.4, 2.2), Vector3(0.0, 0.05, r_c + 1.0), Vector3.ZERO, basalt_dark, col)
			_add_box_mesh(n3, Vector3(0.18, 2.2, 0.18), Vector3(1.8, 1.1, r_c + 0.6), Vector3.ZERO, timber_mat)
		elif nm == "Setpiece_Twins_HallOfTallyMarksVault":
			_clear_children(n3)
			n3.position.y = floor_loc
			var col2 := StaticBody3D.new()
			col2.name = "HallFurnCol"
			n3.add_child(col2)
			# Open-vault tally-ledger stele monolith & timber ledger frame (zero fake roof, zero floating plinth)
			_add_box_mesh(n3, Vector3(5.6, 4.6, 0.9), Vector3(0.0, 1.85, -5.2), Vector3.ZERO, basalt_dark, col2)
			_add_box_mesh(n3, Vector3(6.2, 0.38, 0.42), Vector3(0.0, 4.25, -5.2), Vector3.ZERO, timber_mat)
			_add_box_mesh(n3, Vector3(0.32, 4.9, 0.32), Vector3(-3.0, 2.0, -5.2), Vector3.ZERO, timber_mat)
			_add_box_mesh(n3, Vector3(0.32, 4.9, 0.32), Vector3(3.0, 2.0, -5.2), Vector3.ZERO, timber_mat)
			# Carved pale chalk/ochre tally-mark score bundles (4 vertical strokes + 1 diagonal slash, 4 historic rows x 6 bundles)
			var chalk_mat := _make_pbr_mat(Color(0.74, 0.66, 0.50), 0.92, false)
			var stroke_m := BoxMesh.new()
			stroke_m.size = Vector3(0.036, 0.28, 0.024)
			var t_xforms: Array[Transform3D] = []
			for row_i in 4:
				var ry := 3.35 - float(row_i) * 0.60
				for bun_i in 6:
					var bx := -1.95 + float(bun_i) * 0.78
					for st_i in 4:
						var sx := bx - 0.12 + float(st_i) * 0.08
						var tilt := sin(float(row_i * 17 + bun_i * 7 + st_i * 3)) * 0.05
						t_xforms.append(Transform3D(Basis(Vector3.BACK, tilt), Vector3(sx, ry, -4.742)))
					# Diagonal fifth-tally slash across the 4 vertical grooves
					var slash_b := Basis(Vector3.BACK, 0.72).scaled(Vector3(1.0, 1.48, 1.15))
					t_xforms.append(Transform3D(slash_b, Vector3(bx, ry, -4.736)))
			var tmm := MultiMesh.new()
			tmm.transform_format = MultiMesh.TRANSFORM_3D
			tmm.mesh = stroke_m
			tmm.instance_count = t_xforms.size()
			for ti in t_xforms.size():
				tmm.set_instance_transform(ti, t_xforms[ti])
			var tmmi := MultiMeshInstance3D.new()
			tmmi.name = "TallyMarks"
			tmmi.multimesh = tmm
			tmmi.material_override = chalk_mat
			tmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n3.add_child(tmmi)
			# Flanking iron tripod braziers with raymarched KRayFire lighting the tally monolith
			_add_brazier(n3, Vector3(-3.9, 0.0, -3.5), iron_mat, coal_mat, true)
			_add_brazier(n3, Vector3(3.9, 0.0, -3.5), iron_mat, coal_mat, true)
			# Flanking wrought-iron frame torches mounted on the tally-ledger timber posts (zero extra lights)
			for side_t: float in [-1.0, 1.0]:
				var tpos := Vector3(side_t * 3.0, 2.75, -4.85)
				_add_box_mesh(n3, Vector3(0.08, 0.56, 0.08), tpos + Vector3(0.0, -0.22, 0.0), Vector3.ZERO, iron_mat)
				_add_box_mesh(n3, Vector3(0.12, 0.08, 0.24), tpos + Vector3(0.0, -0.10, -0.14), Vector3.ZERO, iron_mat)
				var tf := KRayFireScript.make(n3, tpos + Vector3(0.0, 0.04, 0.0))
				tf.name = "FrameTorchFire_" + ("L" if side_t < 0.0 else "R")
				tf.preset("torch")
				tf.size(0.36, 0.78)
				tf.light_energy = 0.0
				tf.light.light_energy = 0.0
				tf.light.visible = false
				tf.quad.visibility_range_end = 90.0
			# Low dressed-basalt sleeping/pack benches & caravan rugs lying flush on the real floor
			for side: float in [-1.0, 1.0]:
				_add_box_mesh(n3, Vector3(2.2, 0.72, 6.4), Vector3(side * 6.4, 0.16, 0.4), Vector3.ZERO, basalt_mat, col2)
				_add_box_mesh(n3, Vector3(2.0, 0.07, 5.2), Vector3(side * 4.0, 0.035, 0.4), Vector3.ZERO, rug_red if side < 0.0 else rug_ochre)
			# Central sunken bivouac hearth ring with dark coal bed & raymarched KRayFire campfire
			for k2 in 8:
				var a2 := TAU * float(k2) / 8.0
				_add_box_mesh(n3, Vector3(0.9, 0.42, 0.45), Vector3(cos(a2) * 1.15, 0.12, 0.6 + sin(a2) * 1.15), Vector3(0.0, -a2 + PI * 0.5, 0.0), basalt_dark)
			var h_em := CylinderMesh.new()
			h_em.top_radius = 0.85
			h_em.bottom_radius = 0.85
			h_em.height = 0.10
			h_em.radial_segments = 12
			var h_emi := MeshInstance3D.new()
			h_emi.mesh = h_em
			h_emi.material_override = coal_mat
			h_emi.position = Vector3(0.0, 0.10, 0.6)
			h_emi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n3.add_child(h_emi)
			var h_fire := KRayFireScript.make(n3, Vector3(0.0, 0.14, 0.6))
			h_fire.name = "HearthFire"
			h_fire.preset("camp")
			h_fire.light_energy = 2.8
			h_fire.light.omni_range = 20.0
			h_fire.light.light_energy = 2.8
			h_fire.light.visible = true
			h_fire.quad.visibility_range_end = 120.0
			# Stacked timber tea-chests seated at y=0
			for bp: Vector3 in [Vector3(-5.0, 0.38, -2.6), Vector3(-4.2, 0.38, -2.2), Vector3(-4.7, 1.12, -2.4), Vector3(4.9, 0.38, -2.4)]:
				_add_box_mesh(n3, Vector3(0.85, 0.76, 0.62), bp, Vector3(0.0, bp.x * 0.3, 0.0), timber_mat)
		elif nm == "Setpiece_Twins_RockfallTimberGallery":
			_clear_children(n3)
			n3.position.y = floor_loc
			var col3 := StaticBody3D.new()
			col3.name = "ShoringCol"
			n3.add_child(col3)
			# 5 pairs of grounded heavy timber shoring bents bracing the real cave neck (zero floating slab)
			for i in 5:
				var zz := -6.4 + float(i) * 3.2
				for side: float in [-1.0, 1.0]:
					_add_box_mesh(n3, Vector3(0.38, 8.2, 0.38), Vector3(side * 4.4, 3.5, zz), Vector3.ZERO, timber_mat, col3)
					_add_box_mesh(n3, Vector3(0.26, 2.2, 0.26), Vector3(side * 3.7, 6.2, zz), Vector3(0.0, 0.0, side * 0.72), timber_mat)
				_add_box_mesh(n3, Vector3(9.4, 0.42, 0.42), Vector3(0.0, 7.6, zz), Vector3.ZERO, timber_mat)
			# Longitudinal wall lagging stringers
			for side: float in [-1.0, 1.0]:
				_add_box_mesh(n3, Vector3(0.22, 0.32, 13.4), Vector3(side * 4.65, 4.2, 0.0), Vector3.ZERO, timber_mat)
				_add_box_mesh(n3, Vector3(0.22, 0.32, 13.4), Vector3(side * 4.65, 6.4, 0.0), Vector3.ZERO, timber_mat)
		elif nm.begins_with("TradeCargoStage") or "Guide" in nm or "Drover" in nm or "Factor" in nm:
			n3.position.y = floor_loc
		elif "Convoy" in nm or "Caravan" in nm:
			# Shift walking caravan rigs down to the real cave floor height
			if absf(n3.position.y) < 100.0:
				for sub: Node in n3.get_children():
					if sub is Node3D and (sub as Node3D).position.y > 4000.0 and (sub as Node3D).position.y < 4289.0:
						(sub as Node3D).position.y = floor_loc
			elif n3.position.y > 4000.0 and n3.position.y < 4289.0:
				n3.position.y = floor_loc
	# (no nodes freed here)


func _dress_first_breath_ladder(look: Node3D) -> void:
	if look == null or region == null:
		return
	var root := look.get_node_or_null("TwinsTwoHornsGuidePathsPass") as Node3D
	if root == null:
		return
	var lad := root.get_node_or_null("Setpiece_Twins_SkylightBreakdownLadder") as Node3D
	if lad == null:
		return
	var a1e := _find_leg("a1_e")
	if a1e.is_empty() or (a1e.get("skylights", []) as Array).is_empty():
		return
	var sk: Dictionary = (a1e["skylights"] as Array)[0]
	var sp: Array = sk["scene_pos"]
	var sk_x := float(sp[0])
	var sk_z := float(sp[2])
	var floor_y := float(sk.get("floor_y", 683.0))
	var rim_y := float(region.call("height_at", sk_x, sk_z))
	if not is_finite(rim_y) or rim_y < floor_y + 10.0:
		rim_y = float(sk.get("ground_y", 711.4))
	var shaft_h := rim_y - floor_y

	_clear_children(lad)
	lad.position = Vector3(sk_x - look.position.x, floor_y - look.position.y, sk_z - look.position.z)
	lad.rotation = Vector3.ZERO

	var basalt_mat := _make_pbr_mat(Color(0.20, 0.19, 0.20), 0.88, true)
	var timber_mat := _make_pbr_mat(Color(0.36, 0.23, 0.12), 0.86, false)
	var rope_mat := _make_pbr_mat(Color(0.58, 0.46, 0.28), 0.96, false)
	var iron_mat := _make_pbr_mat(Color(0.16, 0.14, 0.13), 0.58, false, 0.72)

	var col := StaticBody3D.new()
	col.name = "SkylightLadderCol"
	lad.add_child(col)

	# Grounded natural basalt breakdown scree mound sloping off the east side (no square plinth)
	var scree_specs: Array = [
		[Vector3(2.8, 0.7, 0.2), Vector3(3.4, 2.2, 3.0), Vector3(0.12, 0.4, -0.22)],
		[Vector3(4.1, 1.3, -1.4), Vector3(2.8, 3.0, 2.6), Vector3(-0.18, 0.8, 0.14)],
		[Vector3(3.8, 1.1, 2.1), Vector3(3.0, 2.6, 2.8), Vector3(0.16, -0.5, -0.18)],
		[Vector3(1.6, 0.2, 1.4), Vector3(2.2, 1.2, 2.0), Vector3(-0.08, 0.9, 0.12)],
		[Vector3(1.4, 0.2, -1.8), Vector3(2.0, 1.3, 2.1), Vector3(0.10, -0.6, -0.10)],
		[Vector3(5.0, 2.1, 0.0), Vector3(2.6, 4.4, 3.6), Vector3(0.05, 0.2, -0.28)],
		[Vector3(0.2, -0.05, -3.1), Vector3(2.4, 0.9, 1.8), Vector3(0.06, 0.15, -0.06)],
		[Vector3(-1.4, -0.1, -4.0), Vector3(2.0, 0.8, 1.8), Vector3(-0.08, 0.5, 0.04)],
		[Vector3(2.2, 0.45, -3.5), Vector3(2.1, 1.6, 2.2), Vector3(0.14, 0.7, -0.10)],
		[Vector3(-2.6, 0.15, 2.6), Vector3(1.9, 1.0, 1.7), Vector3(-0.12, 1.1, 0.16)],
		[Vector3(0.5, -0.15, 3.8), Vector3(2.3, 0.9, 1.9), Vector3(0.08, -0.4, 0.06)],
		[Vector3(4.6, 1.7, 2.6), Vector3(2.2, 3.4, 2.4), Vector3(0.18, 0.4, -0.16)],
		[Vector3(4.6, 1.8, -2.8), Vector3(2.4, 3.6, 2.5), Vector3(-0.16, -0.3, -0.18)],
		[Vector3(-0.6, -0.1, -1.2), Vector3(1.6, 0.6, 1.4), Vector3(0.04, 0.9, 0.08)],
		[Vector3(3.1, 0.9, 3.4), Vector3(2.0, 2.0, 2.0), Vector3(-0.10, 0.6, 0.14)],
		[Vector3(1.8, 0.5, -4.7), Vector3(1.8, 1.5, 1.8), Vector3(0.12, -0.2, 0.10)],
	]
	for sc: Array in scree_specs:
		_add_box_mesh(lad, sc[1] as Vector3, sc[0] as Vector3, sc[2] as Vector3, basalt_mat, col)

	# Full-height continuous expedition ladder anchored along the shaft wall (y = 0 -> rim_y + 1.1 m)
	var lad_h := shaft_h + 1.1
	var z_bot := -5.4
	var z_top := -6.2
	var lean_x := atan2(z_top - z_bot, lad_h)
	var rail_len := sqrt(lad_h * lad_h + (z_top - z_bot) * (z_top - z_bot))
	var z_mid := 0.5 * (z_bot + z_top)
	var lad_w := 1.15
	for side: float in [-1.0, 1.0]:
		_add_box_mesh(lad, Vector3(0.14, rail_len, 0.14), Vector3(side * (lad_w * 0.5), lad_h * 0.5, z_mid), Vector3(lean_x, 0.0, 0.0), timber_mat)

	# All rungs (~68) in ONE MultiMeshInstance3D (single draw call)
	var rung_step := 0.42
	var n_rungs := maxi(1, int(floor((lad_h - 0.5) / rung_step)))
	var rm := BoxMesh.new()
	rm.size = Vector3(lad_w + 0.08, 0.08, 0.09)
	var rmm := MultiMesh.new()
	rmm.transform_format = MultiMesh.TRANSFORM_3D
	rmm.mesh = rm
	rmm.instance_count = n_rungs
	for ri in n_rungs:
		var ry := 0.45 + float(ri) * rung_step
		var rz := lerpf(z_bot, z_top, ry / lad_h)
		rmm.set_instance_transform(ri, Transform3D(Basis.IDENTITY, Vector3(0.0, ry, rz)))
	var rmmi := MultiMeshInstance3D.new()
	rmmi.name = "LadderRungs"
	rmmi.multimesh = rmm
	rmmi.material_override = timber_mat
	rmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lad.add_child(rmmi)

	# Two braced timber rest/hoist landing platforms inside the shaft (y = 11.5 m & 20.5 m)
	for py_l: float in [11.5, 20.5]:
		if py_l >= shaft_h - 3.0:
			continue
		var pz_l := lerpf(z_bot, z_top, py_l / lad_h)
		_add_box_mesh(lad, Vector3(3.2, 0.24, 1.8), Vector3(0.0, py_l, pz_l + 0.75), Vector3.ZERO, timber_mat, col)
		for side: float in [-1.0, 1.0]:
			_add_box_mesh(lad, Vector3(0.18, 2.2, 0.18), Vector3(side * 1.4, py_l - 1.05, pz_l + 0.35), Vector3(0.45, 0.0, 0.0), timber_mat)
			_add_box_mesh(lad, Vector3(0.11, 1.05, 0.11), Vector3(side * 1.5, py_l + 0.58, pz_l + 1.55), Vector3.ZERO, timber_mat)
		_add_box_mesh(lad, Vector3(3.1, 0.09, 0.09), Vector3(0.0, py_l + 1.08, pz_l + 1.55), Vector3.ZERO, timber_mat)

	# Surface-rim timber collar beam, tie-off bollard & continuous haul rope emerging onto the real ground rim
	_add_box_mesh(lad, Vector3(4.2, 0.32, 0.42), Vector3(0.0, shaft_h + 0.12, z_top - 0.15), Vector3.ZERO, timber_mat, col)
	_add_box_mesh(lad, Vector3(0.32, 1.45, 0.32), Vector3(1.55, shaft_h + 0.55, z_top - 0.45), Vector3.ZERO, timber_mat)
	_add_box_mesh(lad, Vector3(0.06, shaft_h + 0.8, 0.06), Vector3(1.25, shaft_h * 0.5 + 0.3, z_top + 0.35), Vector3.ZERO, rope_mat)

	# Two warm iron-cage guide lanterns along the climb with raymarched KRayFire flames
	for ly: float in [3.2, 12.8]:
		var lz := lerpf(z_bot, z_top, ly / lad_h) + 0.48
		_add_box_mesh(lad, Vector3(0.38, 0.07, 0.38), Vector3(0.95, ly - 0.18, lz), Vector3.ZERO, iron_mat)
		_add_box_mesh(lad, Vector3(0.40, 0.08, 0.40), Vector3(0.95, ly + 0.28, lz), Vector3.ZERO, iron_mat)
		for cx_s: float in [-1.0, 1.0]:
			for cz_s: float in [-1.0, 1.0]:
				_add_box_mesh(lad, Vector3(0.03, 0.44, 0.03), Vector3(0.95 + cx_s * 0.17, ly + 0.05, lz + cz_s * 0.17), Vector3.ZERO, iron_mat)
		var l_fire := KRayFireScript.make(lad, Vector3(0.95, ly - 0.14, lz), 0.22, 0.38)
		l_fire.name = "LadderLanternFire"
		l_fire.light_energy = 2.0
		l_fire.light.omni_range = 14.0
		l_fire.light.light_energy = 2.0
		l_fire.light.visible = true
		l_fire.quad.visibility_range_end = 90.0


## Underground & skylight views for xanadu_open's drop-down (abs_y: true bypasses surface clamping)
func views() -> Array:
	var out: Array = []
	var a1e := _find_leg("a1_e")
	if not a1e.is_empty():
		var h0: Dictionary = (a1e["halls"] as Array)[0]
		var hp: Array = h0["scene_pos"]
		out.append({"label": "Twins Tube · Hall of the Tally-Marks (A1)", "abs_y": true,
			"scene_eye": Vector3(float(hp[0]) - 14.0, float(hp[1]) + 4.5, float(hp[2]) + 12.0),
			"scene_at": Vector3(float(hp[0]) + 4.0, float(hp[1]) + 3.0, float(hp[2]) - 4.0)})
		var sk0: Array = a1e["skylights"]
		if not sk0.is_empty():
			var sk: Dictionary = sk0[0]
			var sp: Array = sk["scene_pos"]
			out.append({"label": "Twins Tube · First Breath Skylight (A1)", "abs_y": true,
				"scene_eye": Vector3(float(sp[0]) - 18.0, float(sk["ground_y"]) + 18.0, float(sp[2]) + 14.0),
				"scene_at": Vector3(float(sp[0]), float(sk["floor_y"]) + 4.0, float(sp[2]))})
	for pair: Array in [
		["a1_w", "Twins Tube · Vale Headgate Bore (A1 West)"],
		["a2_w", "Twins Tube · Horn-Underpass (A2)"],
		["a3_main", "Twins Tube · Saddle Siphon (A3)"],
		["a4_e", "Twins Tube · Stair Conduit Arch (A4)"],
		["stair_theodiga_e", "Stair Arcology · Theodiga Bore (Ruined Ancient)"],
		["stair_parabola_s", "Stair Arcology · Parabola Bore (Ruined Ancient)"],
		["stair_theodiga_w", "Theodiga–Stair Bore · West Flank (Ruined Ancient)"],
	]:
		var L := _find_leg(str(pair[0]))
		if L.is_empty():
			continue
		var pts: Array = L["pts_scene"]
		if pts.size() >= 3:
			var p0: Array = pts[pts.size() / 2]
			var p1: Array = pts[mini(pts.size() - 1, pts.size() / 2 + 2)]
			out.append({"label": str(pair[1]), "abs_y": true,
				"scene_eye": Vector3(float(p0[0]), float(p0[1]) + 3.2, float(p0[2])),
				"scene_at": Vector3(float(p1[0]), float(p1[1]) + 2.8, float(p1[2]))})
	return out
