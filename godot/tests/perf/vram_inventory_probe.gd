extends SceneTree
## VRAM Inventory Probe for Xanadu Open World (`res://xanadu_open.tscn --drawn`).
## Measures RenderingServer / RenderingDevice video memory at load stages and walks the
## scene tree + KratorKmat shared texture cache to break down textures (format, resolution,
## mipmaps, estimated MB, category/owner), meshes, MultiMeshes, SubViewports, and shadows.
##
## Run on the RTX GPU lane (priority only if perf/shot; normal otherwise):
##   python tools/harness.py lock --desc "gemini gemini/open-world-perf: VRAM inventory probe" --lane rtx --stall 400 -- \
##     <godot> --path godot --script res://tests/perf/vram_inventory_probe.gd '--' --drawn --no-erehwon-sim --out=<path>

var scene: Node3D = null
var region: RefCounted = null
var out_path := ""
var stop_name := "city_block"
var phase := 0
var frames := 0
var t0 := 0
var wait_t0 := 0
var stages: Array = []


func _initialize() -> void:
	t0 = Time.get_ticks_msec()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_path = a.get_slice("=", 1)
		elif a.begins_with("--stop="):
			stop_name = a.get_slice("=", 1)
	print("vram-probe: renderer = %s / %s (stop=%s)" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name(), stop_name])
	_record_stage("0_before_scene")
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	_record_stage("1_after_ready")


func _mem_snap() -> Dictionary:
	var vid := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
	var tex := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED))
	var buf := float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED))
	var s := {
		"t_s": snappedf((Time.get_ticks_msec() - t0) / 1000.0, 0.1),
		"rs_video_mb": snappedf(vid / 1048576.0, 1.0),
		"rs_tex_mb": snappedf(tex / 1048576.0, 1.0),
		"rs_buf_mb": snappedf(buf / 1048576.0, 1.0),
		"rs_other_mb": snappedf((vid - tex - buf) / 1048576.0, 1.0),
		"draws": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),
		"prims": int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)),
		"ram_mb": snappedf(float(OS.get_static_memory_usage()) / 1048576.0, 1.0),
	}
	var rd := RenderingServer.get_rendering_device()
	if rd != null:
		s["rd_total_mb"] = snappedf(float(rd.get_memory_usage(RenderingDevice.MEMORY_TOTAL)) / 1048576.0, 1.0)
		s["rd_tex_mb"] = snappedf(float(rd.get_memory_usage(RenderingDevice.MEMORY_TEXTURES)) / 1048576.0, 1.0)
		s["rd_buf_mb"] = snappedf(float(rd.get_memory_usage(RenderingDevice.MEMORY_BUFFERS)) / 1048576.0, 1.0)
	var nv_out: Array = []
	if OS.execute("nvidia-smi", ["--query-gpu=memory.used,memory.total", "--format=csv,noheader,nounits"], nv_out) == 0 and not nv_out.is_empty():
		var parts := str(nv_out[0]).strip_edges().split(",")
		if parts.size() >= 2:
			s["nv_used_mb"] = float(parts[0].strip_edges())
			s["nv_total_mb"] = float(parts[1].strip_edges())
	return s


func _record_stage(label: String) -> void:
	var s := _mem_snap()
	s["stage"] = label
	stages.append(s)
	print("vram-stage %-22s nv=%5.0f/%4.0fMB rs_vid=%6.0fMB (tex=%5.0f buf=%4.0f) rd=%6.0fMB (tex=%5.0f buf=%4.0f) ram=%5.0fMB draws=%d" % [
		label, float(s.get("nv_used_mb", -1.0)), float(s.get("nv_total_mb", -1.0)),
		float(s["rs_video_mb"]), float(s["rs_tex_mb"]), float(s["rs_buf_mb"]),
		float(s.get("rd_total_mb", -1.0)), float(s.get("rd_tex_mb", -1.0)), float(s.get("rd_buf_mb", -1.0)),
		float(s["ram_mb"]), int(s["draws"])
	])


func _h(x: float, z: float) -> float:
	return float(region.call("height_at", x, z))


func _towns_pending() -> int:
	var cam_v: Variant = scene.get("cam")
	if not (cam_v is Camera3D):
		return 0
	var cg: Vector3 = (cam_v as Camera3D).global_position
	var n := 0
	var lt: Variant = scene.get("lake_towns")
	if lt != null:
		if bool((lt as Object).call("is_busy")):
			n += 1
		for T_v: Variant in ((lt as Object).get("towns") as Array):
			var T: Dictionary = T_v
			if T["node"] == null and not bool(T.get("failed", false)) \
					and float((lt as Object).call("_centre_global", T).distance_to(cg)) < float(T["mount_r"]):
				n += 1
	for k: String in ["pher_mount", "thalaba_mount", "erehwon_mount", "caves_of_ice_mount", "qiblai_mount", "gihon_mount", "lightwall_mount"]:
		var m: Variant = scene.get(k)
		if m == null:
			continue
		if (m as Object).has_method("is_busy") and bool((m as Object).call("is_busy")):
			n += 1
		elif (m as Object).get("node") == null and not bool((m as Object).get("_failed")) \
				and float((m as Object).call("distance_to", cg)) < float((m as Object).get("mount_r")):
			n += 1
		if k == "erehwon_mount" and bool((m as Object).get("with_sim")) and (m as Object).get("node") != null:
			if (m as Object).get("sim") == null:
				n += 1
	return n


func _life_settled() -> bool:
	var fl: Object = scene.get("flora")
	if fl != null and bool(fl.call("stale")):
		return false
	var gr: Object = scene.get("grass")
	if gr != null and (int(gr.get("_task_id")) >= 0 or not (gr.get("_staged_res") as Dictionary).is_empty()):
		return false
	return true


func _stop_coords() -> Array:
	var tw := {}
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		tw[str(r["id"])] = Vector2(float(r["sx"]), float(r["sz"]))
	if stop_name == "qiblai":
		var q_org: Vector2 = region.call("sphere_to_scene", -228240.0, -54940.0)
		return [Vector3(q_org.x + 560.0, _h(q_org.x + 560.0, q_org.y + 620.0) + 52.0, q_org.y + 620.0),
			Vector3(q_org.x - 40.0, _h(q_org.x - 40.0, q_org.y - 60.0) + 22.0, q_org.y - 60.0)]
	if stop_name == "laitwal":
		var lw_p: Vector2 = tw.get("slaitwal0001", Vector2.ZERO)
		var lw_s := Vector2(lw_p.x, lw_p.y + 160.0)
		return [Vector3(lw_s.x + 420.0, 195.0, lw_s.y + 920.0), Vector3(lw_s.x, -90.0, lw_s.y)]
	if stop_name == "gihon":
		var g_org: Vector2 = region.call("sphere_to_scene", -224045.0, -55291.8)
		var gxf := Transform3D(Basis(Vector3.UP, 0.1745329252), Vector3(g_org.x, 0.0, g_org.y))
		var ge0 := gxf * Vector3(240.0, 0.0, -410.0)
		var gt0 := gxf * Vector3(-10.0, 0.0, 480.0)
		return [Vector3(ge0.x, maxf(_h(ge0.x, ge0.z), -780.48) + 48.0, ge0.z),
			Vector3(gt0.x, maxf(_h(gt0.x, gt0.z), -780.48) + 22.0, gt0.z)]
	var er: Vector2 = tw.get("s57bkv9741", Vector2.ZERO)
	return [Vector3(er.x, _h(er.x, er.y + 320.0) + 38.0, er.y + 320.0),
		Vector3(er.x, _h(er.x, er.y - 200.0) + 15.0, er.y - 200.0)]


func _process(_dt: float) -> bool:
	frames += 1
	if region == null:
		region = scene.get("region")
		if region == null:
			return false
		scene.set("clock_rate", 0.0)
		var sky: Object = scene.get("sky")
		if sky != null:
			sky.set("hour", 12.0)
			sky.call("_update")
	if phase == 0:
		if frames >= 6:
			_record_stage("2_start_before_jump")
			var st := _stop_coords()
			var eye: Vector3 = st[0]
			var at: Vector3 = st[1]
			scene.call("jump_to", eye.x, eye.z, eye.y - _h(eye.x, eye.z), false)
			var o: Vector2 = region.get("origin")
			scene.set("walk_mode", false)
			scene.call("_look_from", Vector3(eye.x - o.x, eye.y, eye.z - o.y), Vector3(at.x - o.x, at.y, at.z - o.y))
			phase = 1
			wait_t0 = Time.get_ticks_msec()
	elif phase == 1:
		var settled := bool(region.call("is_settled")) and _life_settled() and _towns_pending() == 0
		if (settled and Time.get_ticks_msec() - wait_t0 > 3000) or Time.get_ticks_msec() - wait_t0 > 240000:
			_record_stage("3_stop_mounted")
			phase = 2
			wait_t0 = frames
	elif phase == 2:
		if frames - wait_t0 >= 30:
			_record_stage("4_stop_30frames")
			_run_inventory()
			quit(0)
			return true
	return false


func _rd_bpp(fmt: int) -> float:
	# Bits per pixel for common RenderingDevice.DataFormat values
	match fmt:
		RenderingDevice.DATA_FORMAT_R8_UNORM, RenderingDevice.DATA_FORMAT_R8_SNORM, RenderingDevice.DATA_FORMAT_R8_UINT, RenderingDevice.DATA_FORMAT_R8_SRGB:
			return 8.0
		RenderingDevice.DATA_FORMAT_R8G8_UNORM, RenderingDevice.DATA_FORMAT_R8G8_SNORM, RenderingDevice.DATA_FORMAT_R16_SFLOAT, RenderingDevice.DATA_FORMAT_R16_UNORM:
			return 16.0
		RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM, RenderingDevice.DATA_FORMAT_R8G8B8A8_SRGB, RenderingDevice.DATA_FORMAT_B8G8R8A8_UNORM, RenderingDevice.DATA_FORMAT_B8G8R8A8_SRGB, RenderingDevice.DATA_FORMAT_R16G16_SFLOAT, RenderingDevice.DATA_FORMAT_R32_SFLOAT, RenderingDevice.DATA_FORMAT_A2B10G10R10_UNORM_PACK32, RenderingDevice.DATA_FORMAT_B10G11R11_UFLOAT_PACK32:
			return 32.0
		RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT, RenderingDevice.DATA_FORMAT_R16G16B16A16_UNORM, RenderingDevice.DATA_FORMAT_R32G32_SFLOAT:
			return 64.0
		RenderingDevice.DATA_FORMAT_R32G32B32A32_SFLOAT:
			return 128.0
		RenderingDevice.DATA_FORMAT_BC1_RGB_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC1_RGB_SRGB_BLOCK, RenderingDevice.DATA_FORMAT_BC1_RGBA_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC1_RGBA_SRGB_BLOCK, RenderingDevice.DATA_FORMAT_BC4_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC4_SNORM_BLOCK:
			return 4.0
		RenderingDevice.DATA_FORMAT_BC2_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC2_SRGB_BLOCK, RenderingDevice.DATA_FORMAT_BC3_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC3_SRGB_BLOCK, RenderingDevice.DATA_FORMAT_BC5_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC5_SNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC6H_UFLOAT_BLOCK, RenderingDevice.DATA_FORMAT_BC6H_SFLOAT_BLOCK, RenderingDevice.DATA_FORMAT_BC7_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC7_SRGB_BLOCK:
			return 8.0
		RenderingDevice.DATA_FORMAT_D16_UNORM:
			return 16.0
		RenderingDevice.DATA_FORMAT_D24_UNORM_S8_UINT, RenderingDevice.DATA_FORMAT_D32_SFLOAT:
			return 32.0
		RenderingDevice.DATA_FORMAT_D32_SFLOAT_S8_UINT:
			return 40.0
	return 32.0


func _rd_fmt_name(fmt: int) -> String:
	match fmt:
		RenderingDevice.DATA_FORMAT_R8_UNORM: return "R8"
		RenderingDevice.DATA_FORMAT_R8G8_UNORM: return "RG8"
		RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM: return "RGBA8"
		RenderingDevice.DATA_FORMAT_R8G8B8A8_SRGB: return "RGBA8_SRGB"
		RenderingDevice.DATA_FORMAT_R16_SFLOAT: return "R16F"
		RenderingDevice.DATA_FORMAT_R16G16_SFLOAT: return "RG16F"
		RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT: return "RGBA16F"
		RenderingDevice.DATA_FORMAT_R32_SFLOAT: return "R32F"
		RenderingDevice.DATA_FORMAT_R32G32B32A32_SFLOAT: return "RGBA32F"
		RenderingDevice.DATA_FORMAT_BC1_RGB_UNORM_BLOCK, RenderingDevice.DATA_FORMAT_BC1_RGBA_UNORM_BLOCK: return "BC1"
		RenderingDevice.DATA_FORMAT_BC1_RGB_SRGB_BLOCK, RenderingDevice.DATA_FORMAT_BC1_RGBA_SRGB_BLOCK: return "BC1_SRGB"
		RenderingDevice.DATA_FORMAT_BC3_UNORM_BLOCK: return "BC3"
		RenderingDevice.DATA_FORMAT_BC3_SRGB_BLOCK: return "BC3_SRGB"
		RenderingDevice.DATA_FORMAT_BC4_UNORM_BLOCK: return "BC4"
		RenderingDevice.DATA_FORMAT_BC5_UNORM_BLOCK: return "BC5"
		RenderingDevice.DATA_FORMAT_BC7_UNORM_BLOCK: return "BC7"
		RenderingDevice.DATA_FORMAT_BC7_SRGB_BLOCK: return "BC7_SRGB"
		RenderingDevice.DATA_FORMAT_B10G11R11_UFLOAT_PACK32: return "R11G11B10F"
	return "FMT_%d" % fmt


func _tex_info(tex: Texture, rd: RenderingDevice, owner: String, cat: String) -> Dictionary:
	var rid := tex.get_rid()
	var bytes := 0.0
	var fmt_name := tex.get_class()
	var w := 0
	var h := 0
	var layers := 1
	var mips := 1
	var samples := 1
	if rd != null and rid.is_valid():
		var rd_rid := RenderingServer.texture_get_rd_texture(rid)
		if rd_rid.is_valid():
			var tf: RDTextureFormat = rd.texture_get_format(rd_rid)
			if tf != null:
				w = tf.width
				h = tf.height
				layers = maxi(1, tf.array_layers) * maxi(1, tf.depth)
				mips = maxi(1, tf.mipmaps)
				fmt_name = _rd_fmt_name(tf.format)
				var bpp := _rd_bpp(tf.format)
				var mip_k := 1.333333 if mips > 1 else 1.0
				bytes = float(w) * float(h) * float(layers) * (bpp / 8.0) * mip_k
	if bytes <= 0.0 and tex is Texture2D:
		var t2 := tex as Texture2D
		w = t2.get_width()
		h = t2.get_height()
		bytes = float(w) * float(h) * 4.0 * 1.333
	return {
		"rid": rid.get_id(),
		"bytes": bytes,
		"mb": bytes / 1048576.0,
		"w": w, "h": h, "layers": layers, "mips": mips,
		"fmt": fmt_name,
		"cls": tex.get_class(),
		"path": tex.resource_path if tex.resource_path != "" else tex.resource_name,
		"owner": owner,
		"cat": cat,
		"refs": 1,
	}


func _cat_of_path(npath: String) -> String:
	if npath.contains("ErehwonPeople") or npath.contains("SimCrowd") or npath.contains("kchar"):
		return "characters"
	if npath.contains("ErehwonCity"):
		return "erehwon_city"
	if npath.contains("TerrainRoot") or npath.contains("WaterRoot"):
		return "terrain_water"
	if npath.contains("Flora") or npath.contains("Grass") or npath.contains("Bush") or npath.contains("Rocks"):
		return "flora_grass_rocks"
	if npath.contains("Sky") or npath.contains("Env") or npath.contains("Cloud") or npath.contains("WorldEnvironment"):
		return "sky_env"
	if npath.contains("TownLods") or npath.contains("Lod"):
		return "town_lods"
	if npath.contains("LakeTown") or npath.contains("Qiblai") or npath.contains("Gihon") or npath.contains("Laitwal"):
		return "other_towns"
	return "other"


func _collect_mat_tex(mat: Material, seen_tex: Dictionary, seen_mat: Dictionary, rd: RenderingDevice, owner: String, cat: String) -> void:
	if mat == null:
		return
	var mid := mat.get_instance_id()
	if seen_mat.has(mid):
		return
	seen_mat[mid] = true
	if mat is StandardMaterial3D:
		var sm := mat as StandardMaterial3D
		for prop: String in ["albedo_texture", "normal_texture", "roughness_texture", "metallic_texture", "ao_texture", "emission_texture", "heightmap_texture", "detail_albedo", "detail_normal"]:
			var tv: Variant = sm.get(prop)
			if tv is Texture:
				_add_tex(tv as Texture, seen_tex, rd, owner + "." + prop, cat)
	elif mat is ShaderMaterial:
		var shm := mat as ShaderMaterial
		if shm.shader != null:
			for u_v: Variant in shm.shader.get_shader_uniform_list():
				var u: Dictionary = u_v
				var uname := str(u.get("name", ""))
				var tv: Variant = shm.get_shader_parameter(uname)
				if tv is Texture:
					_add_tex(tv as Texture, seen_tex, rd, owner + "." + uname, cat)
	if mat.next_pass != null:
		_collect_mat_tex(mat.next_pass, seen_tex, seen_mat, rd, owner + ".next_pass", cat)


func _add_tex(tex: Texture, seen_tex: Dictionary, rd: RenderingDevice, owner: String, cat: String) -> void:
	if tex == null:
		return
	var id := tex.get_rid().get_id()
	if id == 0:
		id = tex.get_instance_id()
	if seen_tex.has(id):
		seen_tex[id]["refs"] = int(seen_tex[id]["refs"]) + 1
		return
	seen_tex[id] = _tex_info(tex, rd, owner, cat)


func _mesh_bytes(mesh: Mesh) -> float:
	if mesh == null:
		return 0.0
	var rid := mesh.get_rid()
	if not rid.is_valid():
		return 0.0
	var tot := 0.0
	for si in range(mesh.get_surface_count()):
		var sd: Dictionary = RenderingServer.mesh_get_surface(rid, si)
		if sd.is_empty():
			continue
		for k: String in ["vertex_data", "attribute_data", "skin_data", "index_data"]:
			var bv: Variant = sd.get(k)
			if bv is PackedByteArray:
				tot += float((bv as PackedByteArray).size())
		var lods_v: Variant = sd.get("lods")
		if lods_v is Array:
			for lv: Variant in (lods_v as Array):
				if lv is Dictionary and (lv as Dictionary).get("index_data") is PackedByteArray:
					tot += float(((lv as Dictionary)["index_data"] as PackedByteArray).size())
	return tot


func _run_inventory() -> void:
	var rd := RenderingServer.get_rendering_device()
	var seen_tex := {}
	var seen_mat := {}
	var seen_mesh := {}
	var seen_mm := {}
	var subviewports: Array = []
	var lights: Array = []

	# 1. KratorKmat._tex_shared cache
	KratorKmat._tex_mx.lock()
	var kmat_keys: Array = KratorKmat._tex_shared.keys()
	var kmat_vals: Array = KratorKmat._tex_shared.values()
	KratorKmat._tex_mx.unlock()
	for i in range(kmat_keys.size()):
		if kmat_vals[i] is Texture:
			_add_tex(kmat_vals[i] as Texture, seen_tex, rd, "kmat:" + str(kmat_keys[i]), "kmat_shared")

	# 2. Walk scene tree
	var stack: Array[Node] = [root]
	var n_nodes := 0
	var n_mi := 0
	var n_mmi := 0
	var mm_inst_bytes := 0.0
	var mesh_by_cat := {}
	var mesh_top: Array = []

	while not stack.is_empty():
		var n: Node = stack.pop_back()
		n_nodes += 1
		var np := str(n.get_path())
		var cat := _cat_of_path(np)
		if n is SubViewport:
			var sv := n as SubViewport
			subviewports.append({"path": np, "size": [sv.size.x, sv.size.y], "msaa": sv.msaa_3d, "hdr": sv.use_hdr_2d})
			var svt := sv.get_texture()
			if svt != null:
				_add_tex(svt, seen_tex, rd, "SubViewport:" + np, "subviewport")
		elif n is WorldEnvironment:
			var we := n as WorldEnvironment
			if we.environment != null and we.environment.sky != null and we.environment.sky.sky_material != null:
				_collect_mat_tex(we.environment.sky.sky_material, seen_tex, seen_mat, rd, "SkyMat:" + np, "sky_env")
		elif n is DirectionalLight3D:
			var dl := n as DirectionalLight3D
			lights.append({"path": np, "shadow": dl.shadow_enabled, "mode": dl.directional_shadow_mode, "max_dist": dl.directional_shadow_max_distance})
		elif n is MeshInstance3D:
			n_mi += 1
			var mi := n as MeshInstance3D
			if mi.material_override != null:
				_collect_mat_tex(mi.material_override, seen_tex, seen_mat, rd, np, cat)
			if mi.mesh != null:
				var m := mi.mesh
				var mid := m.get_rid().get_id()
				if not seen_mesh.has(mid):
					var mb := _mesh_bytes(m)
					seen_mesh[mid] = {"bytes": mb, "owner": np, "cat": cat, "surfs": m.get_surface_count(), "refs": 1}
					mesh_by_cat[cat] = float(mesh_by_cat.get(cat, 0.0)) + mb
				else:
					seen_mesh[mid]["refs"] = int(seen_mesh[mid]["refs"]) + 1
				for si in range(m.get_surface_count()):
					var ov := mi.get_surface_override_material(si)
					_collect_mat_tex(ov if ov != null else m.surface_get_material(si), seen_tex, seen_mat, rd, np + "#s%d" % si, cat)
		elif n is MultiMeshInstance3D:
			n_mmi += 1
			var mmi := n as MultiMeshInstance3D
			if mmi.material_override != null:
				_collect_mat_tex(mmi.material_override, seen_tex, seen_mat, rd, np, cat)
			if mmi.multimesh != null:
				var mm := mmi.multimesh
				var mmid := mm.get_rid().get_id()
				if not seen_mm.has(mmid):
					var stride := (12 if mm.transform_format == MultiMesh.TRANSFORM_3D else 8) + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
					var ib := float(mm.instance_count * stride * 4)
					seen_mm[mmid] = ib
					mm_inst_bytes += ib
					mesh_by_cat[cat + "_mm_inst"] = float(mesh_by_cat.get(cat + "_mm_inst", 0.0)) + ib
				if mm.mesh != null:
					var m2 := mm.mesh
					var mid2 := m2.get_rid().get_id()
					if not seen_mesh.has(mid2):
						var mb2 := _mesh_bytes(m2)
						seen_mesh[mid2] = {"bytes": mb2, "owner": np, "cat": cat, "surfs": m2.get_surface_count(), "refs": 1}
						mesh_by_cat[cat] = float(mesh_by_cat.get(cat, 0.0)) + mb2
					else:
						seen_mesh[mid2]["refs"] = int(seen_mesh[mid2]["refs"]) + 1
					for si2 in range(m2.get_surface_count()):
						_collect_mat_tex(m2.surface_get_material(si2), seen_tex, seen_mat, rd, np + "#s%d" % si2, cat)
		for c: Node in n.get_children():
			stack.append(c)

	# Aggregate textures by format and by category
	var tex_by_fmt := {}
	var tex_by_cat := {}
	var tex_list: Array = seen_tex.values()
	var tex_total_mb := 0.0
	var uncomp_mb := 0.0
	var uncomp_cnt := 0
	for t_v: Variant in tex_list:
		var t: Dictionary = t_v
		var mb := float(t["mb"])
		tex_total_mb += mb
		var fm := str(t["fmt"])
		var ct := str(t["cat"])
		tex_by_fmt[fm] = [float((tex_by_fmt.get(fm, [0.0, 0]) as Array)[0]) + mb, int((tex_by_fmt.get(fm, [0.0, 0]) as Array)[1]) + 1]
		tex_by_cat[ct] = [float((tex_by_cat.get(ct, [0.0, 0]) as Array)[0]) + mb, int((tex_by_cat.get(ct, [0.0, 0]) as Array)[1]) + 1]
		if not fm.begins_with("BC") and mb >= 0.25:
			uncomp_mb += mb
			uncomp_cnt += 1
	tex_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["bytes"]) > float(b["bytes"]))

	var mesh_list: Array = seen_mesh.values()
	var mesh_total_mb := 0.0
	for m_v: Variant in mesh_list:
		mesh_total_mb += float((m_v as Dictionary)["bytes"]) / 1048576.0
	mesh_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["bytes"]) > float(b["bytes"]))

	# Project & live viewport/environment rendering settings relevant to VRAM
	var vp := root.get_viewport()
	var env: Environment = null
	var sky_obj: Variant = scene.get("sky")
	if sky_obj != null and (sky_obj as Object).get("env") is Environment:
		env = (sky_obj as Object).get("env") as Environment
	elif vp.world_3d != null:
		env = vp.world_3d.environment
	var proj := {
		"vp_size": [vp.size.x, vp.size.y],
		"vp_scale": vp.scaling_3d_scale,
		"vp_msaa_3d": vp.msaa_3d,
		"vp_taa": vp.use_taa,
		"vp_pos_shadow": vp.positional_shadow_atlas_size,
		"dir_shadow_size": ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/size"),
		"dir_shadow_16bit": ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/16_bit"),
		"pos_shadow_atlas": ProjectSettings.get_setting("rendering/lights_and_shadows/positional_shadow/atlas_size"),
		"msaa_3d": ProjectSettings.get_setting("rendering/anti_aliasing/quality/msaa_3d"),
		"taa": ProjectSettings.get_setting("rendering/anti_aliasing/quality/use_taa"),
		"fsr": ProjectSettings.get_setting("rendering/scaling_3d/mode"),
		"vram_mode": KratorKmat.vram_mode(),
	}
	if env != null:
		proj["sdfgi"] = env.sdfgi_enabled
		proj["sdfgi_cascades"] = env.sdfgi_cascades
		proj["vol_fog"] = env.volumetric_fog_enabled
		proj["ssao"] = env.ssao_enabled
		proj["ssil"] = env.ssil_enabled
		proj["ssr"] = env.ssr_enabled
		proj["glow"] = env.glow_enabled

	print("\n=== VRAM INVENTORY SUMMARY ===")
	print("Project settings: ", JSON.stringify(proj))
	print("Scene: nodes=%d MI=%d MMI=%d unique_tex=%d unique_mesh=%d unique_mm=%d" % [n_nodes, n_mi, n_mmi, seen_tex.size(), seen_mesh.size(), seen_mm.size()])
	print("Accounted textures: %.1f MB (uncompressed >=0.25MB: %.1f MB across %d textures)" % [tex_total_mb, uncomp_mb, uncomp_cnt])
	print("Accounted meshes:   %.1f MB + MultiMesh instance buffers: %.1f MB" % [mesh_total_mb, mm_inst_bytes / 1048576.0])
	print("\n-- Textures by GPU format --")
	for fm: String in tex_by_fmt.keys():
		var r: Array = tex_by_fmt[fm]
		print("  %-14s %7.1f MB  (%d textures)" % [fm, float(r[0]), int(r[1])])
	print("\n-- Textures by category --")
	for ct: String in tex_by_cat.keys():
		var r2: Array = tex_by_cat[ct]
		print("  %-18s %7.1f MB  (%d textures)" % [ct, float(r2[0]), int(r2[1])])
	print("\n-- Meshes & MM buffers by category --")
	for mc: String in mesh_by_cat.keys():
		print("  %-26s %7.1f MB" % [mc, float(mesh_by_cat[mc]) / 1048576.0])
	print("\n-- Top 40 textures by VRAM MB --")
	for i in range(mini(40, tex_list.size())):
		var t: Dictionary = tex_list[i]
		print("  %2d. %6.1f MB  %4dx%-4d x%d mips=%-2d %-11s refs=%-3d [%s] %s" % [
			i + 1, float(t["mb"]), int(t["w"]), int(t["h"]), int(t["layers"]), int(t["mips"]),
			str(t["fmt"]), int(t["refs"]), str(t["cat"]), str(t["owner"]).substr(0, 95)
		])
	print("\n-- Top 20 meshes by VRAM MB --")
	for i in range(mini(20, mesh_list.size())):
		var m: Dictionary = mesh_list[i]
		print("  %2d. %6.1f MB  surfs=%-2d refs=%-3d [%s] %s" % [
			i + 1, float(m["bytes"]) / 1048576.0, int(m["surfs"]), int(m["refs"]),
			str(m["cat"]), str(m["owner"]).substr(0, 95)
		])
	print("\n-- SubViewports (%d) & DirectionalLights (%d) --" % [subviewports.size(), lights.size()])
	for sv: Dictionary in subviewports:
		print("  SV ", JSON.stringify(sv))
	for lt: Dictionary in lights:
		print("  DL ", JSON.stringify(lt))

	if out_path != "":
		var report := {
			"stages": stages,
			"project": proj,
			"tex_total_mb": snappedf(tex_total_mb, 0.1),
			"mesh_total_mb": snappedf(mesh_total_mb, 0.1),
			"mm_inst_mb": snappedf(mm_inst_bytes / 1048576.0, 0.1),
			"tex_by_fmt": tex_by_fmt,
			"tex_by_cat": tex_by_cat,
			"mesh_by_cat_mb": {},
			"top_textures": tex_list.slice(0, 60),
			"top_meshes": mesh_list.slice(0, 30),
			"subviewports": subviewports,
			"lights": lights,
		}
		for mc2: String in mesh_by_cat.keys():
			report["mesh_by_cat_mb"][mc2] = snappedf(float(mesh_by_cat[mc2]) / 1048576.0, 0.2)
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(report, "  "))
			f.close()
			print("vram-probe: wrote ", out_path)
