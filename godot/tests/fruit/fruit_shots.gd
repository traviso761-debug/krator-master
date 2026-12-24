extends SceneTree
## RTX BEFORE/AFTER SHOTS & FRAME-COST HARNESS FOR TREE FRUIT AND PODS (godot/tests/fruit/fruit_shots.gd, 2026-12-19).
## Always run non-headless on the RTX lane:
##   $env:KRATOR_LPLANT_FRUIT="0"; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900 --script res://tests/fruit/fruit_shots.gd '--' --drawn --out=shots/fruit/before
##   $env:KRATOR_LPLANT_FRUIT="*"; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900 --script res://tests/fruit/fruit_shots.gd '--' --drawn --out=shots/fruit/after
## Optional: KRATOR_LPLANT_TREES=0 with --tag=kit_swap_off renders the retired HTML kit's cacao & lantern tree for Section 2.C.

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

var scene: Node3D = null
var region: RefCounted = null
var out_dir := ""
var species_list := PackedStringArray(["cacao", "lanterntree", "arbutus"])
var spot := Vector2.INF
var dir := Vector2.ZERO
var phase := 0
var t0 := 0
var frames := 0
var shots: Array = []          # [{name, eye, at, hour}]
var shot_i := 0
var frame_dts: Array = []
var last_usec := 0
var noon_hour := 12.2
var dusk_hour := 17.2
var skip_wired := false
var with_kit_studio := false
var fast_studio := false
var studio_sky: Node3D = null
var studio_cam: Camera3D = null
var studio_anchor: Node3D = null
var studio_protos := {}
var studio_by_sp := {}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.get_slice("=", 1)
		elif a.begins_with("--species="):
			species_list = a.get_slice("=", 1).split(",", false)
		elif a == "--no-wired":
			skip_wired = true
		elif a == "--kit-studio":
			with_kit_studio = true
		elif a == "--fast-studio":
			fast_studio = true
			skip_wired = true
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/fruit")
	DirAccess.make_dir_recursive_absolute(out_dir)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	print("fruit shots: renderer %s / %s | KRATOR_LPLANT_TREES=%s | KRATOR_LPLANT_FRUIT=%s | fast_studio=%s" % [
		RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name(),
		OS.get_environment("KRATOR_LPLANT_TREES"), OS.get_environment("KRATOR_LPLANT_FRUIT"), str(fast_studio)])
	if fast_studio:
		scene = Node3D.new()
		scene.name = "FastFruitStudio"
		studio_sky = (load("res://krator/sky.gd") as Script).new() as Node3D
		studio_sky.set("site_px", Vector2(446, 690))
		studio_sky.set("running", false)
		scene.add_child(studio_sky)
		studio_cam = Camera3D.new()
		studio_cam.fov = 52.0
		studio_cam.far = 4000.0
		scene.add_child(studio_cam)
		studio_cam.make_current()
		studio_anchor = Node3D.new()
		studio_anchor.name = "Anchor"
		scene.add_child(studio_anchor)
		root.add_child(scene)
	else:
		scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
		root.add_child(scene)
	t0 = Time.get_ticks_msec()


func _h(x: float, z: float) -> float:
	return 0.0 if fast_studio else float(region.call("height_at", x, z))


func _find_spot() -> void:
	var er := Vector2.ZERO
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		if str(r["id"]) == "s57bkv9741":
			er = Vector2(float(r["sx"]), float(r["sz"]))
	var fl: Object = scene.get("flora")
	for r: float in [3000.0, 4500.0, 6000.0, 9000.0]:
		for k in 24:
			var a := TAU * float(k) / 24.0
			var q := er + Vector2(r * cos(a), r * sin(a))
			if (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and (fl == null or not bool(fl.call("_in_house", q.x, q.y, 300.0))):
				spot = q
				dir = Vector2(-sin(a), cos(a))
				return


func _set_hour(h: float) -> Vector3:
	var sky: Object = studio_sky if fast_studio else scene.get("sky")
	sky.set("hour", h)
	sky.call("_update")
	var sun := sky.get("sun") as DirectionalLight3D
	return sun.global_transform.basis.z.normalized() if sun != null else Vector3(0.4, 0.5, 0.4).normalized()


func _solve_dusk_hour() -> float:
	var best_h := 17.2
	var best_err := 999.0
	for i in 36:
		var h := 15.8 + float(i) * 0.1
		var sd := _set_hour(h)
		# Target low golden dusk sun ~10..12 deg above horizon (sin(11 deg) ~ 0.19)
		if sd.y > 0.08:
			var err := absf(sd.y - 0.19)
			if err < best_err:
				best_err = err
				best_h = h
	return best_h


func _look(eye: Vector3, at: Vector3) -> void:
	if fast_studio:
		studio_cam.look_at_from_position(eye, at, Vector3.UP)
		return
	var o: Vector2 = region.get("origin")
	scene.set("walk_mode", false)
	scene.call("_look_from", Vector3(eye.x - o.x, eye.y, eye.z - o.y), Vector3(at.x - o.x, at.y, at.z - o.y))


func _settled() -> bool:
	var fl: Object = scene.get("flora")
	if fl == null or not bool(fl.get("lib_ok")) or bool(fl.call("stale")):
		return false
	return bool(region.call("is_settled"))


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	frames += 1
	if Time.get_ticks_msec() - t0 > 600000:
		print("fruit shots: FAIL timeout after 600 s (phase %d)" % phase)
		quit(1)
		return true
	match phase:
		0:
			if fast_studio:
				spot = Vector2.ZERO
				dir = Vector2(0.0, 1.0)
				dusk_hour = _solve_dusk_hour()
				var dummy := BoxMesh.new()
				for sp_s: String in species_list:
					var pk_s := "0|%s|0|2" % sp_s
					var pr_x := (load("res://krator/lplant/lplant_xanadu.gd") as Script).call("preset", sp_s) as Dictionary
					var fh: Array = pr_x.get("fit_h", [5.0, 8.0])
					var H_mid := (float(fh[0]) + float(fh[1])) * 0.5
					studio_protos[pk_s] = {"H": H_mid, "crown_r": 3.2, "parts": [{"mesh": dummy, "material": null}]}
					studio_by_sp[sp_s] = {"hero": [pk_s], "mid": []}
				if OS.get_environment("KRATOR_LPLANT_TREES") != "0":
					KLPlantSwap.swap_protos(studio_protos, studio_by_sp, KLPlantSwap.keys_for(PackedStringArray(["*"])), 7)
				_prepare_all()
				phase = 3
				frames = 0
				return false
			region = scene.get("region")
			if region == null:
				return false
			_find_spot()
			dusk_hour = _solve_dusk_hour()
			var sd_noon := _set_hour(noon_hour)
			var sd_dusk := _set_hour(dusk_hour)
			_set_hour(15.0)
			print("fruit shots: spot=%s | noon=%.2fh sun=%s | dusk=%.2fh sun=%s" % [
				str(spot), noon_hour, str(sd_noon), dusk_hour, str(sd_dusk)])
			scene.set("clock_rate", 0.0)
			scene.call("jump_to", spot.x, spot.y, 1.7, false)
			_look(Vector3(spot.x, _h(spot.x, spot.y) + 1.7, spot.y), Vector3(spot.x + dir.x * 40.0, _h(spot.x, spot.y) + 1.5, spot.y + dir.y * 40.0))
			var host: Object = scene.get("host")
			if host != null:
				host.call("set_chrome", false)
			phase = 1
			frames = 0
		1:
			if (frames > 35 and _settled()) or Time.get_ticks_msec() - t0 > 420000:
				print("fruit shots: settled after %d ms" % (Time.get_ticks_msec() - t0))
				_prepare_all()
				phase = 2
				frames = 0
				frame_dts.clear()
				last_usec = Time.get_ticks_usec()
		2:
			# Measure meadow frame cost over 150 settled frames before moving to studio discs
			var now_u := Time.get_ticks_usec()
			if frames > 25:
				frame_dts.append(float(now_u - last_usec) / 1000.0)
			last_usec = now_u
			if frames >= 165:
				_report_perf()
				phase = 3
				frames = 0
		3:
			if shot_i >= shots.size():
				print("fruit shots: done (%d shots written to %s)" % [shots.size(), out_dir])
				quit(0)
				return true
			var s: Dictionary = shots[shot_i]
			if frames == 1:
				_set_hour(float(s["hour"]))
				_look(s["eye"], s["at"])
			if frames == 75:
				var p := out_dir.path_join("%s.png" % str(s["name"]))
				root.get_viewport().get_texture().get_image().save_png(p)
				print("fruit shots: wrote %s (hour=%.2f, dist=%.1f m)" % [p, float(s["hour"]), (s["eye"] as Vector3).distance_to(s["at"] as Vector3)])
				shot_i += 1
				frames = 0
	return false


func _report_perf() -> void:
	frame_dts.sort()
	var n := frame_dts.size()
	var p50 := float(frame_dts[n / 2]) if n > 0 else 0.0
	var p95 := float(frame_dts[mini(n - 1, int(n * 0.95))]) if n > 0 else 0.0
	var fps_p50 := 1000.0 / maxf(0.01, p50)
	var fl: Object = scene.get("flora")
	var live := _count_live_flora(fl)
	var lst: Dictionary = fl.get("lplant_stats") if fl.get("lplant_stats") is Dictionary else {}
	var rep := {
		"KRATOR_LPLANT_TREES": OS.get_environment("KRATOR_LPLANT_TREES"),
		"KRATOR_LPLANT_FRUIT": OS.get_environment("KRATOR_LPLANT_FRUIT"),
		"frame_ms_p50": snappedf(p50, 0.01),
		"frame_ms_p95": snappedf(p95, 0.01),
		"fps_p50": snappedf(fps_p50, 0.1),
		"lplant_stats": lst,
		"live_meadow": live,
	}
	print("FRUIT_PERF_REPORT: %s" % JSON.stringify(rep))
	var f := FileAccess.open(out_dir.path_join("perf_report.json"), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(rep, "\t"))


func _count_live_flora(fl: Object) -> Dictionary:
	var pools: Dictionary = fl.get("tile_pools")
	var protos: Dictionary = fl.get("protos")
	var tree_inst := 0
	var tree_tris := 0
	var fruit_items_hero := 0
	var fruit_items_mid := 0
	var fruit_tris_hero := 0
	var fruit_tris_mid := 0
	for tk_v: Variant in pools.keys():
		var tk := str(tk_v)
		var pk := tk.get_slice("@", 0)
		if pk.begins_with("ug|"):
			continue
		var nodes: Array = pools[tk_v]
		if nodes.is_empty():
			continue
		var mmi0 := nodes[0] as MultiMeshInstance3D
		if mmi0 == null or not mmi0.visible or mmi0.multimesh == null:
			continue
		var mm := mmi0.multimesh
		var cnt := mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
		if cnt <= 0:
			continue
		tree_inst += cnt
		var pr: Dictionary = protos.get(pk, {})
		var near_25 := 0
		var mid_95 := 0
		for ii in cnt:
			var d := Vector2(mm.get_instance_transform(ii).origin.x, mm.get_instance_transform(ii).origin.z).distance_to(spot)
			if d < 25.0:
				near_25 += 1
			elif d < 95.0:
				mid_95 += 1
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var m := pt.get("mesh") as Mesh
			if m == null:
				continue
			var tr := KLPlantSwap._tri_count(m)
			if bool(pt.get("lplant_fruit", false)):
				var fc := int(pt.get("fruit_count", 0))
				if int(pt.get("fruit_lod", 0)) == 0:
					fruit_items_hero += near_25 * fc
					fruit_tris_hero += near_25 * tr
				else:
					fruit_items_mid += mid_95 * fc
					fruit_tris_mid += mid_95 * tr
			else:
				tree_tris += cnt * tr
	return {
		"tree_instances": tree_inst,
		"tree_tris": tree_tris,
		"fruit_items_hero_25m": fruit_items_hero,
		"fruit_items_mid_95m": fruit_items_mid,
		"fruit_items_total": fruit_items_hero + fruit_items_mid,
		"fruit_tris_hero_25m": fruit_tris_hero,
		"fruit_tris_mid_95m": fruit_tris_mid,
		"fruit_tris_total": fruit_tris_hero + fruit_tris_mid,
	}


## Finds the actual 3D fruit-pivot centroid on the `side_xz` side of a prototype so the 3 m macro camera frames real fruit
## dead-center identically whether KRATOR_LPLANT_FRUIT is 0 (Before) or * (After).
static func _best_fruit_focus(sp_key: String, pkey: String, proto_h: float, side_xz: Vector2) -> Vector3:
	var vs: Array = KLPlantLib.variants("xa." + sp_key, 7, KLPlantSwap.VARIANTS, 3, false)
	if vs.is_empty():
		return Vector3(0.0, proto_h * 0.45, 0.0)
	var v: Dictionary = vs[absi(hash(pkey)) % vs.size()]
	var meshes: Array = v["meshes"]
	var bh := maxf(0.5, (meshes[0] as Mesh).get_aabb().end.y)
	var s := (proto_h if proto_h > 0.0 else bh) / bh
	var fms: Array = v.get("fruit_meshes", [])
	if fms.is_empty() or (fms[0] as ArrayMesh).get_surface_count() == 0:
		return Vector3(0.0, proto_h * 0.45, 0.0)
	var cu: PackedFloat32Array = (fms[0] as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0]
	var pivots := {}
	for i in range(cu.size() / 4):
		var pv := Vector3(cu[i * 4], cu[i * 4 + 1], cu[i * 4 + 2]) * s
		var pk := "%.3f,%.3f,%.3f" % [pv.x, pv.y, pv.z]
		pivots[pk] = pv
	var best_p := Vector3(0.0, proto_h * 0.45, 0.0)
	var best_score := -1e9
	for pv_v: Variant in pivots.values():
		var pv: Vector3 = pv_v
		# Prefer fruit facing `side_xz` near comfortable eye/lower-crown height
		var sc := Vector2(pv.x, pv.z).dot(side_xz) - absf(pv.y - proto_h * (0.42 if sp_key == "cacao" else 0.48)) * 0.35
		if sc > best_score:
			best_score = sc
			best_p = pv
	# Aim slightly below the attach pivot where the hanging pod/lantern/bunch body sits
	var drop := 0.16 if sp_key == "cacao" else (0.20 if sp_key == "lanterntree" else 0.12)
	return best_p - Vector3(0.0, drop, 0.0)


func _prepare_all() -> void:
	var fl: Object = null if fast_studio else scene.get("flora")
	var kbs: Dictionary = studio_by_sp if fast_studio else fl.get("by_species")
	var kprotos: Dictionary = studio_protos if fast_studio else fl.get("protos")
	var tanchor: Node3D = studio_anchor if fast_studio else scene.get("anchor")

	# 1. Wide meadow views (matching tests/lplant/lplant_shots.gd --mode=wired)
	if not skip_wired:
		var e7 := spot - dir * 2.0
		var a7 := spot + dir * 30.0
		shots.append({"name": "wired_eye", "eye": Vector3(e7.x, _h(e7.x, e7.y) + 1.7, e7.y), "at": Vector3(a7.x, _h(a7.x, a7.y) + 1.2, a7.y), "hour": 15.0})
		var a9 := spot + dir * 90.0
		shots.append({"name": "wired_trees", "eye": Vector3(e7.x, _h(e7.x, e7.y) + 6.0, e7.y), "at": Vector3(a9.x, _h(a9.x, a9.y) + 8.0, a9.y), "hour": 15.0})

	# 2. Studio discs 400 m above meadow for cacao, lanterntree, arbutus (placed once before shots start)
	var sd_noon := _set_hour(noon_hour)
	var sd_dusk := _set_hour(dusk_hour)
	_set_hour(15.0)
	var sun_noon_xz := Vector2(sd_noon.x, sd_noon.z).normalized() if Vector2(sd_noon.x, sd_noon.z).length() > 1e-4 else Vector2(1, 0)
	var sun_dusk_xz := Vector2(sd_dusk.x, sd_dusk.z).normalized() if Vector2(sd_dusk.x, sd_dusk.z).length() > 1e-4 else Vector2(-1, 0)

	var Y := _h(spot.x, spot.y) + 400.0
	var row_axis := Vector2(-sun_dusk_xz.y, sun_dusk_xz.x)   # space discs perpendicular to dusk sun ray so no disc shadows/occludes another!
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.28, 0.33, 0.20)
	gm.roughness = 0.96

	var spacing := 95.0
	for idx in species_list.size():
		var sp := str(species_list[idx])
		var hero_list: Array = (kbs.get(sp, {}) as Dictionary).get("hero", [])
		if hero_list.is_empty():
			print("fruit shots: warning: no hero prototype for %s" % sp)
			continue
		var pk := str(hero_list[0])
		var pr: Dictionary = kprotos[pk]
		var H := float(pr.get("H", 6.5))
		var mid := spot + row_axis * (float(idx) * spacing)
		var tree_root := Vector3(mid.x, Y, mid.y)

		var disc := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 22.0
		pm.bottom_radius = 22.0
		pm.height = 0.4
		pm.radial_segments = 48
		pm.material = gm
		disc.mesh = pm
		disc.position = Vector3(mid.x, Y - 0.22, mid.y)
		tanchor.add_child(disc)

		var holder := Node3D.new()
		holder.name = "FruitStudio_" + sp
		holder.position = Vector3(mid.x, Y - 0.04, mid.y)
		tanchor.add_child(holder)
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mi := MeshInstance3D.new()
			mi.mesh = pt["mesh"]
			if pt.get("material") != null:
				mi.material_override = pt["material"]
			holder.add_child(mi)

		# Noon (front-lit from +sun_noon_xz) and Dusk (backlit from -sun_dusk_xz looking into the low golden dusk sun!)
		var focus_noon := tree_root + _best_fruit_focus(sp, pk, H, sun_noon_xz)
		var focus_dusk := tree_root + _best_fruit_focus(sp, pk, H, -sun_dusk_xz)
		var crown_center := tree_root + Vector3(0.0, H * 0.48, 0.0)

		for pair: Array in [["noon", noon_hour, sun_noon_xz, focus_noon], ["dusk", dusk_hour, -sun_dusk_xz, focus_dusk]]:
			var tod := str(pair[0])
			var hr := float(pair[1])
			var cam_dir_xz: Vector2 = pair[2]
			var foc: Vector3 = pair[3]
			var cd3 := Vector3(cam_dir_xz.x, 0.0, cam_dir_xz.y)

			# 3 m close-up: 3.0 m from the target fruit cluster (for dusk backlit, aim slightly up so the low sun backlight shines through!)
			var eye_3m := foc + cd3 * 2.95 + Vector3(0.0, -0.22 if tod == "dusk" else 0.12, 0.0)
			shots.append({"name": "%s_3m_%s" % [sp, tod], "eye": eye_3m, "at": foc, "hour": hr})

			# 10 m mid-close view (still inside 25 m Hero fruit tier): 10.0 m from tree root
			var eye_10m := tree_root + cd3 * 10.0 + Vector3(0.0, maxf(1.65, H * (0.30 if tod == "dusk" else 0.42)), 0.0)
			shots.append({"name": "%s_10m_%s" % [sp, tod], "eye": eye_10m, "at": crown_center, "hour": hr})

			# 30 m range view (past 25 m threshold -> Mid fruit tier with normal map!): 30.5 m from tree root
			var eye_30m := tree_root + cd3 * 30.5 + Vector3(0.0, maxf(1.8, H * 0.44), 0.0)
			shots.append({"name": "%s_30m_%s" % [sp, tod], "eye": eye_30m, "at": crown_center, "hour": hr})

	if with_kit_studio:
		_prepare_kit_studio(tanchor, spot + row_axis * (float(species_list.size()) * spacing), Y, gm, sun_noon_xz, sun_dusk_xz)


## Stage 2 visual check: extracts real upgraded MultiMesh fruit items directly from KratorWorld & KratorBiome imports
## (with their exported per-instance linear colours & night bioluminescence) and hangs them on a studio bough for 1.8 m RTX inspection.
func _prepare_kit_studio(tanchor: Node3D, mid: Vector2, Y: float, gm: Material, sun_noon_xz: Vector2, sun_dusk_xz: Vector2) -> void:
	var disc := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 8.0
	pm.bottom_radius = 8.0
	pm.height = 0.35
	pm.radial_segments = 36
	pm.material = gm
	disc.mesh = pm
	disc.position = Vector3(mid.x, Y - 0.20, mid.y)
	tanchor.add_child(disc)

	var bar_axis := Vector3(-sun_dusk_xz.y, 0.0, sun_dusk_xz.x).normalized()
	var bar_y := Y + 2.05
	var bar := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.055
	bm.bottom_radius = 0.065
	bm.height = 3.4
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.24, 0.17, 0.11)
	bmat.roughness = 0.90
	bm.material = bmat
	bar.mesh = bm
	bar.transform = Transform3D(Basis(Vector3.UP.cross(bar_axis).normalized(), bar_axis, Vector3.UP), Vector3(mid.x, bar_y, mid.y))
	tanchor.add_child(bar)

	var samples: Array = []   # [{mesh, mat, col, scale}]
	for src_info: Array in [
		["world", "res://data/world-nhighlands/world.json", ["lantern", "bulb", "berry"]],
		["world", "res://data/world-crater-drylands/world.json", ["pinecone", "seed"]],
		["biome", "res://data/rift/biome.json", ["pod"]],
	]:
		var p := str(src_info[1])
		if not FileAccess.file_exists(p):
			continue
		var w: Node3D = KratorWorld.build(p) if str(src_info[0]) == "world" else KratorBiome.build(p)
		var wanted: Array = src_info[2]
		var seen_nm := {}
		for ch: Node in w.get_node("Items").get_children():
			if not ch.has_meta("krator_fruit"):
				continue
			var mmi := ch as MultiMeshInstance3D
			var nm := str((mmi.get_meta("krator", {}) as Dictionary).get("name", ""))
			if not wanted.has(nm) or seen_nm.has(nm):
				continue
			seen_nm[nm] = true
			var mm := mmi.multimesh
			var buf := mm.buffer
			var st := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
			var col := Color(buf[12], buf[13], buf[14], 1.0) if (mm.use_colors and buf.size() >= st) else Color(0.85, 0.35, 0.25, 1.0)
			var mat_u: Material = mmi.material_override if mmi.material_override != null else mm.mesh.surface_get_material(0)
			samples.append({"mesh": mm.mesh, "mat": mat_u, "col": col, "name": nm})
		w.free()

	for i in samples.size():
		var s: Dictionary = samples[i]
		var u := (float(i) - float(samples.size() - 1) * 0.5) * 0.46
		var anchor_p := Vector3(mid.x, bar_y - 0.03, mid.y) + bar_axis * u
		var m := s["mesh"] as Mesh
		var bb := m.get_aabb()
		var top_hung := (bb.end.y <= 0.18 * bb.size.y) and (bb.position.y < -0.25 * bb.size.y)
		var target_h := 0.46 if top_hung else 0.28
		var sc := target_h / maxf(bb.size.y, 0.05)
		var y_off := 0.0 if top_hung else (-bb.end.y * sc)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = m
		mm.instance_count = 1
		var xf := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sc), anchor_p + Vector3(0.0, y_off, 0.0))
		mm.set_instance_transform(0, xf)
		mm.set_instance_color(0, s["col"])
		mm.set_instance_custom_data(0, Color(0, 0, 1, 1))
		var mmi_s := MultiMeshInstance3D.new()
		mmi_s.name = "KitFruitSample_" + str(s["name"])
		mmi_s.multimesh = mm
		mmi_s.material_override = s["mat"]
		tanchor.add_child(mmi_s)

	var foc_k := Vector3(mid.x, bar_y - 0.24, mid.y)
	# Always look perpendicular to bar_axis (`sun_dusk_xz` for front-lit noon, `-sun_dusk_xz` for backlit dusk & starry night!)
	var cd_front := Vector3(sun_dusk_xz.x, 0.0, sun_dusk_xz.y)
	var cd_back := -cd_front
	shots.append({"name": "kit_import_noon", "eye": foc_k + cd_front * 2.15 + Vector3(0.0, 0.05, 0.0), "at": foc_k, "hour": noon_hour})
	shots.append({"name": "kit_import_dusk", "eye": foc_k + cd_back * 2.15 + Vector3(0.0, -0.10, 0.0), "at": foc_k, "hour": dusk_hour})
	shots.append({"name": "kit_import_night", "eye": foc_k + cd_back * 2.15 + Vector3(0.0, -0.05, 0.0), "at": foc_k, "hour": 22.5})
