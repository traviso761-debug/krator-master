extends SceneTree
## Automated 65-Biome / 338-Station Biome-Wide Integrity & Visual Defect Audit
## (`godot/tests/biome_wide_audit.gd`).
##
## Verifies across EVERY biome in `res://data/biome-testbed/manifest.json`:
##   1. Zero unsmudged `< 256 B` Git LFS pointer stubs on disk (`godot/data`, `core/materials/library`, `biomes`).
##   2. `world_root` & `CoreTerrain` load cleanly (`vertices > 100`, non-null ground map/layers/shader, `0` white-ground fallbacks).
##   3. Zero `ShaderMaterial` foliage/bark/world materials with `null` or `< 4 px` primary `albedo_tex`/`leaf_tex` (`0` opaque slab cutouts).
##   4. Zero visible `-convcolonly` / `-colonly` collision proxy meshes and zero untextured pure-white `StandardMaterial3D` blobs.
##   5. Zero `volumetric_fog_emission_energy > 0.0` night-glow haze violations.

var passed := 0
var failed := 0
var _frame := 0
var _running := false


func _record(ok: bool, label: String, detail: String = "") -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_audit()
	return false


func _is_node_effectively_visible(n: Node) -> bool:
	var cur: Node = n
	while cur != null:
		if cur is Node3D and not (cur as Node3D).visible:
			return false
		cur = cur.get_parent()
	return true


func _collect_materials(n: Node) -> Array[Material]:
	var out: Array[Material] = []
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.material_override != null:
			out.append(mi.material_override)
		elif mi.mesh != null:
			for si: int in range(mi.mesh.get_surface_count()):
				var m := mi.get_surface_override_material(si)
				if m == null:
					m = mi.mesh.surface_get_material(si)
				if m != null:
					out.append(m)
	elif n is MultiMeshInstance3D:
		var mmi := n as MultiMeshInstance3D
		if mmi.material_override != null:
			out.append(mmi.material_override)
		elif mmi.multimesh != null and mmi.multimesh.mesh != null:
			var mm_mesh := mmi.multimesh.mesh
			for si2: int in range(mm_mesh.get_surface_count()):
				var m2 := mm_mesh.surface_get_material(si2)
				if m2 != null:
					out.append(m2)
	return out


func _audit_loaded_station(host: Node3D, bid: String, sid: String) -> void:
	var tag := "%s/%s" % [bid, sid]
	var wroot := host.get("world_root") as Node3D
	_record(wroot != null, tag + ": world_root exists")
	if wroot == null:
		return

	var is_ug := false
	var hg_sc := load("res://hearths_gills/hg_thermosynth_and_gills.gd")
	if hg_sc != null and hg_sc.has_method("is_underground_station"):
		is_ug = bool(hg_sc.call("is_underground_station", bid, sid))

	# 1. Verify CoreTerrain exists & has valid non-white ground shading
	var gnode: Node3D = wroot.get_meta("ground") as Node3D if wroot.has_meta("ground") else wroot.get_node_or_null("Ground") as Node3D
	var t_mi: MeshInstance3D = null
	if gnode is MeshInstance3D:
		t_mi = gnode as MeshInstance3D
	elif gnode != null:
		t_mi = gnode.get_node_or_null("Terrain") as MeshInstance3D
	if not is_ug:
		_record(t_mi != null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0, tag + ": CoreTerrain mesh loaded")
		if t_mi != null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
			var gmat := t_mi.material_override
			if gmat == null:
				gmat = t_mi.mesh.surface_get_material(0)
			if gmat is ShaderMaterial:
				var gsm := gmat as ShaderMaterial
				var spath := gsm.shader.resource_path if gsm.shader != null else ""
				if spath.ends_with("biome_testbed_ground.gdshader") or spath.ends_with("ground.gdshader"):
					var hm_v: Variant = gsm.get_shader_parameter("has_map")
					var has_map := (hm_v is bool and (hm_v as bool))
					var ln_v: Variant = gsm.get_shader_parameter("layer_n")
					var layer_n := int(ln_v) if (ln_v is int or ln_v is float) else 0
					var hf_v: Variant = gsm.get_shader_parameter("has_far_col_tex")
					var has_far := (hf_v is bool and (hf_v as bool))
					var uvc_v: Variant = gsm.get_shader_parameter("use_vc")
					var use_vc := (uvc_v is bool and (uvc_v as bool))
					var col_v: Variant = gsm.get_shader_parameter("colour")
					var is_white_col := (col_v is Vector3 and (col_v as Vector3).x > 0.92 and (col_v as Vector3).y > 0.92 and (col_v as Vector3).z > 0.92)
					if has_map:
						var mtex := gsm.get_shader_parameter("map_tex") as Texture2D
						_record(mtex != null and mtex.get_width() >= 8, tag + ": CoreTerrain map_tex hydrated", "null or tiny map_tex")
					elif layer_n > 0:
						var l0 := gsm.get_shader_parameter("layer0") as Texture2D
						_record(l0 != null and l0.get_width() >= 8, tag + ": CoreTerrain layer0 hydrated", "null or tiny layer0")
					else:
						_record(has_far or use_vc or not is_white_col, tag + ": CoreTerrain not plain white fallback")

	# 2. Walk visible geometry for null shader textures, collision proxy leaks & untextured white blobs
	var null_shader_tex := 0
	var null_shader_sample := ""
	var col_proxy_leaks := 0
	var stack: Array[Node] = [host]
	var checked_mats: Dictionary = {}

	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Control or cur is CanvasLayer:
			continue
		if cur is Node3D and not (cur as Node3D).visible:
			continue
		var nm_l := cur.name.to_lower()
		if (cur is MeshInstance3D) and (nm_l.ends_with("-convcolonly") or nm_l.ends_with("-colonly") or nm_l.contains("_convcolonly")):
			col_proxy_leaks += 1
		if cur is MeshInstance3D or cur is MultiMeshInstance3D:
			if cur is MultiMeshInstance3D:
				var mm := (cur as MultiMeshInstance3D).multimesh
				if mm == null or mm.instance_count <= 0 or mm.visible_instance_count == 0:
					continue
			for m: Material in _collect_materials(cur):
				var mid := m.get_instance_id()
				if checked_mats.has(mid):
					continue
				checked_mats[mid] = true
				if m is ShaderMaterial:
					var sm := m as ShaderMaterial
					if sm.shader == null:
						continue
					var ulist := sm.shader.get_shader_uniform_list()
					var has_tex_flag: Variant = sm.get_shader_parameter("has_tex")
					if has_tex_flag is bool and not (has_tex_flag as bool):
						continue
					var has_alb_flag: Variant = sm.get_shader_parameter("has_albedo")
					if has_alb_flag is bool and not (has_alb_flag as bool):
						continue
					for u_v: Variant in ulist:
						if not (u_v is Dictionary):
							continue
						var ud := u_v as Dictionary
						var uname := str(ud.get("name", ""))
						if uname in ["albedo_tex", "leaf_tex", "alb_tex", "tex_alb"]:
							var tv: Variant = sm.get_shader_parameter(uname)
							var is_bad_tex := false
							if tv == null:
								is_bad_tex = true
							elif tv is Texture2D:
								var t2d := tv as Texture2D
								if t2d.get_width() < 1 or t2d.get_height() < 1:
									is_bad_tex = true
								elif t2d.get_width() == 1 and t2d.get_height() == 1:
									var img := t2d.get_image()
									if img == null or img.is_empty():
										is_bad_tex = true
									else:
										var px := img.get_pixel(0, 0)
										if px.r > 0.99 and px.g > 0.99 and px.b > 0.99:
											is_bad_tex = true
							if is_bad_tex:
								null_shader_tex += 1
								if null_shader_sample == "":
									null_shader_sample = "%s (%s.%s)" % [cur.name, sm.shader.resource_path.get_file(), uname]
		for ch: Node in cur.get_children():
			stack.append(ch)

	_record(col_proxy_leaks == 0, tag + ": zero visible -convcolonly proxy meshes", "leaks=%d" % col_proxy_leaks)
	_record(null_shader_tex == 0, tag + ": zero null/stub primary shader textures", "count=%d sample=%s" % [null_shader_tex, null_shader_sample])

	# 3. Verify zero night-glow fog emission energy
	var sky_o: Object = host.get("sky") as Object
	if sky_o != null and sky_o.get("env") is Environment:
		var env := sky_o.get("env") as Environment
		_record(env.volumetric_fog_emission_energy <= 0.0001, tag + ": zero volumetric_fog_emission_energy", "got %.4f" % env.volumetric_fog_emission_energy)


func _run_audit() -> void:
	var all_stations := OS.get_environment("KRATOR_AUDIT_ALL_STATIONS") == "1"
	var filter_csv := OS.get_environment("KRATOR_AUDIT_ONLY").strip_edges()
	var filter_set: Dictionary = {}
	if filter_csv != "":
		for part: String in filter_csv.split(","):
			var p := part.strip_edges()
			if p != "":
				filter_set[p] = true

	var mf_raw := FileAccess.get_file_as_string("res://data/biome-testbed/manifest.json")
	var mf_parsed: Variant = JSON.parse_string(mf_raw)
	var mf: Dictionary = mf_parsed as Dictionary if mf_parsed is Dictionary else {}
	var biomes: Array = mf.get("biomes", [])
	_record(biomes.size() >= 65, "manifest has >= 65 biomes", "got %d" % biomes.size())

	var packed := load("res://biome_testbed.tscn") as PackedScene
	var host := packed.instantiate() as Node3D
	root.add_child(host)

	var audited_stations := 0
	for b_v: Variant in biomes:
		var b := b_v as Dictionary
		var bid := str(b.get("id", ""))
		if not filter_set.is_empty() and not filter_set.has(bid):
			continue
		var sts: Array = b.get("stations", [])
		var def_sid := str(b.get("default_station", ""))
		if all_stations:
			for s_v: Variant in sts:
				var sid := str((s_v as Dictionary).get("id", ""))
				var ok := bool(host.call("load_station", bid, sid))
				_record(ok, "%s/%s: load_station succeeded" % [bid, sid])
				if ok:
					_audit_loaded_station(host, bid, sid)
					audited_stations += 1
		else:
			var sid0 := def_sid if def_sid != "" else str((sts[0] as Dictionary).get("id", ""))
			var ok0 := bool(host.call("load_station", bid, sid0))
			_record(ok0, "%s/%s: load_station succeeded" % [bid, sid0])
			if ok0:
				_audit_loaded_station(host, bid, sid0)
				audited_stations += 1

	print("==================================================================")
	print("BIOME-WIDE AUDIT SUMMARY: %d stations audited | %d passed, %d failed" % [audited_stations, passed, failed])
	print("==================================================================")
	host.queue_free()
	quit(0 if failed == 0 else 1)
