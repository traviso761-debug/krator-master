class_name KProtoFauna
extends RefCounted
## Prototype Module 5: Fauna Quality, Godot 4.7 IK Stack, VAT MultiMesh Herds & GPU Compute Boids
## (`godot/krator/proto/kproto_fauna.gd`).
## Reuses owner-authored `kits/fauna/models/*.json` PBR species (`horse.json`, `goat.json`, `goldbird.json` — zero Meshy calls)
## with orthographic 3D glossy corneal gaze eyes (`roughness = 0.04`) and provides:
##   1. `decode_species_json`: Direct runtime GDScript decoder for `kits/fauna/models/*.json` (Tripo PBR `map`/`nrm`/`mr`
##      textures, Vulkan CW-wound continuous skinned `ArrayMesh` + `Skin`, topological `Skeleton3D`, `AnimationLibrary`).
##   2. `attach_godot47_slope_ik`: Native Godot 4.7 `SkeletonModifier3D` stack (`4x TwoBoneIK3D` leg solvers + pelvis
##      slope pitch/height solver + `SpringBoneSimulator3D` physical tail dynamics + `LookAtModifier3D` head tracking).
##   3. `bake_species_vat` & `build_vat_herd`: Bakes skeletal `walk` + `graze` clips into wrapped float16 Position +
##      Normal Vertex Animation Textures (`vat_multimesh.gdshader`), drawing 180+ animated beasts in 1 `MultiMesh` draw call.
##   4. `GpuBoidsFlock`: `#version 450` Vulkan `RenderingDevice` GLSL compute-shader 3D boids flock (`goldbird.json` +
##      `gpu_boids.gdshader` articulated wing-stroke shader), with deterministic CPU twin fallback when `--headless`.

const VAT_SHADER := preload("res://shaders/proto/vat_multimesh.gdshader")
const BOIDS_SHADER := preload("res://shaders/proto/gpu_boids.gdshader")

static var _species_cache := {}


# ======================================================================================================================
# 1. RUNTIME DECODER FOR `kits/fauna/models/<species>.json` + 3D GLOSSY GAZE EYES
# ======================================================================================================================

static func decode_species_json(json_abs_path: String, target_scale := -1.0) -> Dictionary:
	var cache_key := "%s|%.3f" % [json_abs_path, target_scale]
	if _species_cache.has(cache_key):
		return _species_cache[cache_key]

	if not FileAccess.file_exists(json_abs_path):
		push_warning("KProtoFauna: missing fauna json at %s" % json_abs_path)
		return {}
	var M: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_abs_path))
	if not (M is Dictionary):
		return {}
	var doc: Dictionary = M
	var raw_nodes: Array = doc.get("nodes", [])
	var n_nodes := raw_nodes.size()
	if n_nodes == 0:
		return {}

	var sc := target_scale if target_scale > 0.0 else float(doc.get("scale", 1.0))
	var rest_d: Dictionary = doc.get("rest", {})
	var ctr_arr: Array = rest_d.get("center", [0.0, 0.0])
	var shift := Vector3(
		-float(ctr_arr[0]) * sc,
		-float(rest_d.get("ground", 0.0)) * sc,
		-float(ctr_arr[1]) * sc
	)

	# Accumulate unscaled rest world positions recursively (handles non-monotonic parent order like goldbird wingOL->wingL)
	var unscaled_pos: Array = []
	unscaled_pos.resize(n_nodes)
	for i in range(n_nodes):
		unscaled_pos[i] = null
	for i in range(n_nodes):
		_accum_unscaled_node(i, raw_nodes, unscaled_pos)

	# Topological DFS ordering so every parent bone index < child bone index in Skeleton3D
	var children_of := {}
	var roots := PackedInt32Array()
	for i in range(n_nodes):
		var pa := int((raw_nodes[i] as Dictionary).get("parent", -1))
		if pa < 0:
			roots.append(i)
		else:
			if not children_of.has(pa):
				children_of[pa] = PackedInt32Array()
			var arr_c: PackedInt32Array = children_of[pa]
			arr_c.append(i)
			children_of[pa] = arr_c

	var topo := PackedInt32Array()
	var stack: Array[int] = []
	for ri in range(roots.size() - 1, -1, -1):
		stack.append(roots[ri])
	while not stack.is_empty():
		var u: int = stack.pop_back()
		topo.append(u)
		if children_of.has(u):
			var chs: PackedInt32Array = children_of[u]
			for ci in range(chs.size() - 1, -1, -1):
				stack.append(chs[ci])

	var bone_names := PackedStringArray()
	var bone_parents := PackedInt32Array()
	var bone_world := PackedVector3Array()
	var name_to_bidx := {}

	for ti in range(topo.size()):
		var raw_i := topo[ti]
		var nd: Dictionary = raw_nodes[raw_i]
		var bname := String(nd["name"])
		name_to_bidx[bname] = ti
		bone_names.append(bname)
		var u_p: Vector3 = unscaled_pos[raw_i]
		bone_world.append(u_p * sc + shift)

	for ti in range(topo.size()):
		var raw_i := topo[ti]
		var pa_raw := int((raw_nodes[raw_i] as Dictionary).get("parent", -1))
		if pa_raw < 0:
			bone_parents.append(-1)
		else:
			var pa_name := String((raw_nodes[pa_raw] as Dictionary)["name"])
			bone_parents.append(int(name_to_bidx.get(pa_name, -1)))

	# Decode quantized part meshes into one unified skinned buffer
	var meshes_d: Dictionary = doc.get("meshes", {})
	var all_verts := PackedVector3Array()
	var all_norms := PackedVector3Array()
	var all_uvs := PackedVector2Array()
	var all_bones := PackedInt32Array()
	var all_weights := PackedFloat32Array()
	var all_indices := PackedInt32Array()
	var head_verts := PackedVector3Array()

	var min_y := INF
	var min_x := INF
	var max_x := -INF

	for ti in range(topo.size()):
		var raw_i := topo[ti]
		var bname := bone_names[ti]
		if not meshes_d.has(bname):
			continue
		var mm: Dictionary = meshes_d[bname]
		var p_bytes := Marshalls.base64_to_raw(String(mm["pos"]))
		var n_bytes := Marshalls.base64_to_raw(String(mm["nrm"]))
		var uv_bytes := Marshalls.base64_to_raw(String(mm["uv"]))
		var idx_bytes := Marshalls.base64_to_raw(String(mm["idx"]))
		var wide := bool(mm.get("wide", false))

		var min_arr: Array = mm["min"]
		var sz_arr: Array = mm["size"]
		var p_min := Vector3(float(min_arr[0]), float(min_arr[1]), float(min_arr[2]))
		var p_sz := Vector3(float(sz_arr[0]), float(sz_arr[1]), float(sz_arr[2]))
		var node_unsc: Vector3 = unscaled_pos[raw_i]

		var nv := p_bytes.size() / 6
		var v_off := all_verts.size()

		for vi in range(nv):
			var po := vi * 6
			var qx := float(p_bytes.decode_u16(po)) / 65535.0
			var qy := float(p_bytes.decode_u16(po + 2)) / 65535.0
			var qz := float(p_bytes.decode_u16(po + 4)) / 65535.0
			var p_u := p_min + Vector3(qx, qy, qz) * p_sz
			var pw := (p_u + node_unsc) * sc + shift
			min_y = minf(min_y, pw.y)
			min_x = minf(min_x, pw.x)
			max_x = maxf(max_x, pw.x)
			all_verts.append(pw)
			if bname == "head":
				head_verts.append(pw)

			var no := vi * 3
			var nx := float(n_bytes.decode_s8(no)) / 127.0
			var ny := float(n_bytes.decode_s8(no + 1)) / 127.0
			var nz := float(n_bytes.decode_s8(no + 2)) / 127.0
			var nv3 := Vector3(nx, ny, nz)
			all_norms.append(nv3.normalized() if nv3.length_squared() > 1e-8 else Vector3.UP)

			var uo := vi * 4
			var uu := float(uv_bytes.decode_u16(uo)) / 65535.0
			# Three.js flipY convention on data-URI textures: flip V so baked Tripo UV maps land identically
			var uv_y := 1.0 - (float(uv_bytes.decode_u16(uo + 2)) / 65535.0)
			all_uvs.append(Vector2(uu, uv_y))

			all_bones.append(ti); all_bones.append(0); all_bones.append(0); all_bones.append(0)
			all_weights.append(1.0); all_weights.append(0.0); all_weights.append(0.0); all_weights.append(0.0)

		var step_b := 4 if wide else 2
		var n_tris := idx_bytes.size() / (step_b * 3)
		for tri_i in range(n_tris):
			var bo := tri_i * step_b * 3
			var i0 := idx_bytes.decode_u32(bo) if wide else idx_bytes.decode_u16(bo)
			var i1 := idx_bytes.decode_u32(bo + step_b) if wide else idx_bytes.decode_u16(bo + step_b)
			var i2 := idx_bytes.decode_u32(bo + step_b * 2) if wide else idx_bytes.decode_u16(bo + step_b * 2)
			# Reverse glTF/Three CCW winding (i0, i2, i1) -> Godot 4 Vulkan CW front-face winding!
			all_indices.append(v_off + i0)
			all_indices.append(v_off + i2)
			all_indices.append(v_off + i1)

	# Ground-seat exact `min_y = 0.000 m` across all vertices and bone world positions
	if is_finite(min_y) and absf(min_y) > 1e-6:
		for i in range(all_verts.size()):
			all_verts[i] = all_verts[i] - Vector3(0.0, min_y, 0.0)
		for i in range(bone_world.size()):
			bone_world[i] = bone_world[i] - Vector3(0.0, min_y, 0.0)
		for i in range(head_verts.size()):
			head_verts[i] = head_verts[i] - Vector3(0.0, min_y, 0.0)

	# Local rest translation per bone & Skin inverse bind poses
	var bone_local := PackedVector3Array()
	bone_local.resize(bone_names.size())
	var skin := Skin.new()
	for bi in range(bone_names.size()):
		var pa := bone_parents[bi]
		bone_local[bi] = bone_world[bi] if pa < 0 else (bone_world[bi] - bone_world[pa])
		skin.add_named_bind(bone_names[bi], Transform3D(Basis.IDENTITY, -bone_world[bi]))

	# Decode baked Tripo PBR maps (`map`, `nrm`, `mr`)
	var tex_d: Dictionary = doc.get("tex", {})
	var img_map := _decode_data_uri_image(String(tex_d.get("map", "")), Color(0.55, 0.44, 0.34))
	var img_nrm := _decode_data_uri_image(String(tex_d.get("nrm", "")), Color(0.5, 0.5, 1.0))
	var img_mr := _decode_data_uri_image(String(tex_d.get("mr", "")), Color(1.0, 0.72, 0.0))
	img_map.generate_mipmaps()
	img_nrm.generate_mipmaps()
	img_mr.generate_mipmaps()

	var tex_map := ImageTexture.create_from_image(img_map)
	var tex_nrm := ImageTexture.create_from_image(img_nrm)
	var tex_mr := ImageTexture.create_from_image(img_mr)

	var pbr_mat := StandardMaterial3D.new()
	pbr_mat.albedo_texture = tex_map
	pbr_mat.normal_enabled = true
	pbr_mat.normal_texture = tex_nrm
	pbr_mat.normal_scale = 0.90
	pbr_mat.ao_enabled = true
	pbr_mat.ao_texture = tex_mr
	pbr_mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	pbr_mat.ao_light_affect = 0.35
	pbr_mat.roughness_texture = tex_mr
	pbr_mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	pbr_mat.metallic_texture = tex_mr
	pbr_mat.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = all_verts
	arrays[Mesh.ARRAY_NORMAL] = all_norms
	arrays[Mesh.ARRAY_TEX_UV] = all_uvs
	arrays[Mesh.ARRAY_BONES] = all_bones
	arrays[Mesh.ARRAY_WEIGHTS] = all_weights
	arrays[Mesh.ARRAY_INDEX] = all_indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, pbr_mat)

	# Decode keyframed animations into a shared Godot `AnimationLibrary` + raw track table (for fast VAT baking)
	var anim_lib := AnimationLibrary.new()
	var raw_clips := {}
	var anims_d: Dictionary = doc.get("anims", {})
	for clip_name: String in anims_d.keys():
		var cd: Dictionary = anims_d[clip_name]
		var dur := maxf(float(cd.get("dur", 1.0)), 0.1)
		var anim := Animation.new()
		anim.length = dur
		anim.loop_mode = Animation.LOOP_LINEAR
		var parsed_tracks := {}

		var tracks_arr: Array = cd.get("tracks", [])
		for tr_v: Variant in tracks_arr:
			var tr: Dictionary = tr_v
			var bnm := String(tr.get("node", ""))
			if not name_to_bidx.has(bnm):
				continue
			var bidx := int(name_to_bidx[bnm])
			var kind := String(tr.get("path", ""))
			var t_raw := Marshalls.base64_to_raw(String(tr.get("t", "")))
			var v_raw := Marshalls.base64_to_raw(String(tr.get("v", "")))
			var n_keys := t_raw.size() / 4
			if n_keys == 0:
				continue

			var times := PackedFloat32Array()
			times.resize(n_keys)
			for ki in range(n_keys):
				times[ki] = t_raw.decode_float(ki * 4)

			if kind == "quaternion" and v_raw.size() >= n_keys * 16:
				var tid := anim.add_track(Animation.TYPE_ROTATION_3D)
				anim.track_set_path(tid, NodePath("Skeleton3D:" + bnm))
				var quats: Array[Quaternion] = []
				for ki in range(n_keys):
					var vo := ki * 16
					var q := Quaternion(
						v_raw.decode_float(vo),
						v_raw.decode_float(vo + 4),
						v_raw.decode_float(vo + 8),
						v_raw.decode_float(vo + 12)
					).normalized()
					anim.rotation_track_insert_key(tid, times[ki], q)
					quats.append(q)
				parsed_tracks[bidx] = {"times": times, "quats": quats}
			elif kind == "position" and v_raw.size() >= n_keys * 12:
				var tid_p := anim.add_track(Animation.TYPE_POSITION_3D)
				anim.track_set_path(tid_p, NodePath("Skeleton3D:" + bnm))
				for ki in range(n_keys):
					var vo := ki * 12
					var p_k := bone_local[bidx] + Vector3(
						v_raw.decode_float(vo),
						v_raw.decode_float(vo + 4),
						v_raw.decode_float(vo + 8)
					) * sc
					anim.position_track_insert_key(tid_p, times[ki], p_k)

		anim_lib.add_animation(clip_name, anim)
		raw_clips[clip_name] = {"dur": dur, "rot_tracks": parsed_tracks}

	# Orthographic skull surface projection for 3D glossy corneal gaze eyes (`roughness = 0.04`)
	var eye_offsets: Array[Vector3] = []
	if name_to_bidx.has("head") and not head_verts.is_empty():
		var h_bidx := int(name_to_bidx["head"])
		var h_origin := bone_world[h_bidx]
		var hmin := Vector3(INF, INF, INF)
		var hmax := Vector3(-INF, -INF, -INF)
		for hp: Vector3 in head_verts:
			hmin = hmin.min(hp)
			hmax = hmax.max(hp)
		var h_sz := hmax - hmin
		var target_y := hmin.y + h_sz.y * 0.62
		var target_z := hmin.z + h_sz.z * 0.58
		var best_x := h_sz.x * 0.34
		var band_r := maxf(h_sz.length() * 0.18, 0.04)
		var max_side_x := 0.0
		for hp2: Vector3 in head_verts:
			if Vector2(hp2.y - target_y, hp2.z - target_z).length() < band_r:
				max_side_x = maxf(max_side_x, absf(hp2.x - (hmin.x + hmax.x) * 0.5))
		if max_side_x > 0.01:
			best_x = max_side_x * 0.94
		var mid_x := (hmin.x + hmax.x) * 0.5
		eye_offsets.append(Vector3(mid_x + best_x, target_y, target_z) - h_origin)
		eye_offsets.append(Vector3(mid_x - best_x, target_y, target_z) - h_origin)

	var result := {
		"mesh": mesh,
		"skin": skin,
		"material": pbr_mat,
		"albedo_tex": tex_map,
		"normal_tex": tex_nrm,
		"orm_tex": tex_mr,
		"bone_names": bone_names,
		"bone_parents": bone_parents,
		"bone_world": bone_world,
		"bone_local": bone_local,
		"name_to_bidx": name_to_bidx,
		"anim_lib": anim_lib,
		"raw_clips": raw_clips,
		"eye_offsets": eye_offsets,
		"wing_span_x": maxf(absf(min_x), absf(max_x)),
		"verts": all_verts,
		"norms": all_norms,
		"uvs": all_uvs,
		"bones": all_bones,
		"indices": all_indices,
	}
	_species_cache[cache_key] = result
	return result


static func _accum_unscaled_node(idx: int, raw_nodes: Array, out_arr: Array) -> Vector3:
	if out_arr[idx] != null:
		return out_arr[idx]
	var nd: Dictionary = raw_nodes[idx]
	var pa := int(nd.get("parent", -1))
	var t_a: Array = nd.get("t", [0.0, 0.0, 0.0])
	var loc := Vector3(float(t_a[0]), float(t_a[1]), float(t_a[2]))
	var res := loc if pa < 0 else (_accum_unscaled_node(pa, raw_nodes, out_arr) + loc)
	out_arr[idx] = res
	return res


static func _decode_data_uri_image(uri: String, fallback: Color) -> Image:
	var comma := uri.find(",")
	if comma > 0:
		var b64 := uri.substr(comma + 1)
		var bytes := Marshalls.base64_to_raw(b64)
		var img := Image.new()
		var ok := ERR_FILE_UNRECOGNIZED
		if uri.find("image/webp") >= 0:
			ok = img.load_webp_from_buffer(bytes)
		elif uri.find("image/png") >= 0:
			ok = img.load_png_from_buffer(bytes)
		else:
			ok = img.load_jpg_from_buffer(bytes)
		if ok == OK and not img.is_empty():
			return img
	var fb := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	fb.fill(fallback)
	return fb


# ======================================================================================================================
# 2. RIGGED INSTANCE SPAWNER + NATIVE GODOT 4.7 `TwoBoneIK3D` / `SpringBoneSimulator3D` / `LookAtModifier3D`
# ======================================================================================================================

static func instantiate_beast(species: Dictionary, clip := "walk") -> Dictionary:
	var root := Node3D.new()
	root.name = "RiggedBeast"

	var skel := Skeleton3D.new()
	skel.name = "Skeleton3D"
	var bnames: PackedStringArray = species["bone_names"]
	var bparents: PackedInt32Array = species["bone_parents"]
	var blocal: PackedVector3Array = species["bone_local"]
	for bi in range(bnames.size()):
		skel.add_bone(bnames[bi])
	for bi in range(bnames.size()):
		if bparents[bi] >= 0:
			skel.set_bone_parent(bi, bparents[bi])
		skel.set_bone_rest(bi, Transform3D(Basis.IDENTITY, blocal[bi]))
		skel.set_bone_pose_position(bi, blocal[bi])
		skel.set_bone_pose_rotation(bi, Quaternion.IDENTITY)
	root.add_child(skel)

	var mi := MeshInstance3D.new()
	mi.name = "BodyMesh"
	mi.mesh = species["mesh"]
	mi.skin = species["skin"]
	mi.skeleton = NodePath("../Skeleton3D")
	skel.add_child(mi)
	mi.skeleton = NodePath("..")

	# Orthographic 3D glossy corneal gaze eyes (`roughness = 0.04`)
	var eye_offs: Array = species.get("eye_offsets", [])
	var nmap: Dictionary = species["name_to_bidx"]
	if nmap.has("head") and not eye_offs.is_empty():
		var ba := BoneAttachment3D.new()
		ba.name = "HeadEyesAttachment"
		ba.bone_name = "head"
		skel.add_child(ba)
		var eye_mat := StandardMaterial3D.new()
		eye_mat.albedo_color = Color(0.035, 0.025, 0.018)
		eye_mat.roughness = 0.04
		eye_mat.metallic_specular = 0.92
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.026
		eye_mesh.height = 0.052
		eye_mesh.radial_segments = 12
		eye_mesh.rings = 8
		for ei in range(eye_offs.size()):
			var emi := MeshInstance3D.new()
			emi.name = "GazeEye_%d" % ei
			emi.mesh = eye_mesh
			emi.material_override = eye_mat
			emi.position = eye_offs[ei]
			ba.add_child(emi)

	var ap := AnimationPlayer.new()
	ap.name = "AnimationPlayer"
	ap.add_animation_library("", species["anim_lib"])
	root.add_child(ap)
	var lib: AnimationLibrary = species["anim_lib"]
	if clip != "" and lib.has_animation(clip):
		ap.play(clip)
		# Disable automatic Double-Pose trap noted in pitfalls.md §23? AnimationPlayer ticks once natively.

	return {"root": root, "skeleton": skel, "mesh_instance": mi, "anim_player": ap, "species": species}


## Attaches native Godot 4.7 `SkeletonModifier3D` stack (`4x TwoBoneIK3D`, `SpringBoneSimulator3D`, `LookAtModifier3D`)
## to a quadruped instance (`leg0L/R`, `leg1L/R`, `tail`, `head`) and plants feet onto `height_fn(world_x, world_z)`.
static func attach_godot47_slope_ik(
	beast: Dictionary,
	world_pos: Vector3,
	yaw_rad: float,
	height_fn: Callable,
	look_target_world: Vector3
) -> Dictionary:
	var root: Node3D = beast["root"]
	var skel: Skeleton3D = beast["skeleton"]
	var species: Dictionary = beast["species"]
	var nmap: Dictionary = species["name_to_bidx"]
	var bworld: PackedVector3Array = species["bone_world"]

	var legs := [
		["FL", "leg0L", "leg0Lt", "leg0Lf"],
		["FR", "leg0R", "leg0Rt", "leg0Rf"],
		["BL", "leg1L", "leg1Lt", "leg1Lf"],
		["BR", "leg1R", "leg1Rt", "leg1Rf"],
	]

	var basis_y := Basis.from_euler(Vector3(0.0, yaw_rad, 0.0))
	var foot_ground_y := PackedFloat32Array()
	var foot_world_pts: Array[Vector3] = []
	var ankle_rest_h := PackedFloat32Array()

	for lg: Array in legs:
		var end_nm: String = lg[3]
		var end_bi := int(nmap.get(end_nm, 0))
		var rest_ankle: Vector3 = bworld[end_bi]
		ankle_rest_h.append(rest_ankle.y)
		var wp_xz := world_pos + basis_y * Vector3(rest_ankle.x, 0.0, rest_ankle.z)
		var gy := float(height_fn.call(wp_xz.x, wp_xz.z))
		foot_ground_y.append(gy)
		foot_world_pts.append(Vector3(wp_xz.x, gy + rest_ankle.y, wp_xz.z))

	# Adapt body elevation & pitch/roll slightly toward the slope plane so legs stay within natural reach!
	var min_gy := minf(minf(foot_ground_y[0], foot_ground_y[1]), minf(foot_ground_y[2], foot_ground_y[3]))
	var mean_gy := (foot_ground_y[0] + foot_ground_y[1] + foot_ground_y[2] + foot_ground_y[3]) * 0.25
	# Lower pelvis toward lowest support foot + partial slope pitch so neither uphill nor downhill leg over-extends
	var fore_y := (foot_ground_y[0] + foot_ground_y[1]) * 0.5
	var hind_y := (foot_ground_y[2] + foot_ground_y[3]) * 0.5
	var left_y := (foot_ground_y[0] + foot_ground_y[2]) * 0.5
	var right_y := (foot_ground_y[1] + foot_ground_y[3]) * 0.5

	var fore_z := (float(bworld[int(nmap.get("leg0Lf", 0))].z) + float(bworld[int(nmap.get("leg0Rf", 0))].z)) * 0.5
	var hind_z := (float(bworld[int(nmap.get("leg1Lf", 0))].z) + float(bworld[int(nmap.get("leg1Rf", 0))].z)) * 0.5
	var dz_legs := maxf(absf(fore_z - hind_z), 0.4)
	var dx_legs := maxf(absf(float(bworld[int(nmap.get("leg0Lf", 0))].x) * 2.0), 0.25)

	var slope_pitch := clampf(-atan2(fore_y - hind_y, dz_legs) * 0.85, -0.42, 0.42)
	var slope_roll := clampf(atan2(right_y - left_y, dx_legs) * 0.65, -0.32, 0.32)
	# Pivot pitch/roll around torso height at the exact fore/hind midpoint `z_mid` where ground elevation equals `mean_gy`!
	var torso_bi := int(nmap.get("torso", 0))
	var pivot_loc := Vector3(0.0, bworld[torso_bi].y, (fore_z + hind_z) * 0.5)
	var tilt_basis := Basis.from_euler(Vector3(slope_pitch, 0.0, slope_roll))
	var full_basis := basis_y * tilt_basis
	var pivot_comp := basis_y * (pivot_loc - tilt_basis * pivot_loc)

	# Start slightly below mean_gy and analytically ensure every hip/shoulder sits within 97.5% of its L1+L2 bone reach!
	var body_y := mean_gy - 0.04
	for _iter in range(3):
		var cand_xf := Transform3D(full_basis, Vector3(world_pos.x, body_y, world_pos.z) + pivot_comp)
		var max_over := 0.0
		for li in range(legs.size()):
			var lg_chk: Array = legs[li]
			var ubi := int(nmap.get(String(lg_chk[1]), 0))
			var mbi := int(nmap.get(String(lg_chk[2]), 0))
			var ebi := int(nmap.get(String(lg_chk[3]), 0))
			var max_reach := (bworld[ubi].distance_to(bworld[mbi]) + bworld[mbi].distance_to(bworld[ebi])) * 0.975
			var hip_w := cand_xf * bworld[ubi]
			var dist := hip_w.distance_to(foot_world_pts[li])
			if dist > max_reach and hip_w.y > foot_world_pts[li].y:
				max_over = maxf(max_over, (dist - max_reach) * 1.15)
		if max_over <= 1e-4:
			break
		body_y -= max_over

	root.global_transform = Transform3D(
		full_basis,
		Vector3(world_pos.x, body_y, world_pos.z) + pivot_comp
	)

	# One Godot 4.7 `TwoBoneIK3D` modifier solving all 4 legs by bone index (REPORT.md: set_root_bone by index)
	var ik := TwoBoneIK3D.new()
	ik.name = "QuadrupedTwoBoneIK47"
	skel.add_child(ik)
	ik.set_setting_count(legs.size())

	var targets: Array[Marker3D] = []
	for li in range(legs.size()):
		var lg: Array = legs[li]
		var tag: String = lg[0]
		var up_bi := int(nmap.get(String(lg[1]), 0))
		var mid_bi := int(nmap.get(String(lg[2]), 0))
		var end_bi := int(nmap.get(String(lg[3]), 0))

		var tgt := Marker3D.new()
		tgt.name = "IKTarget_" + tag
		root.add_child(tgt)
		tgt.global_position = foot_world_pts[li]
		targets.append(tgt)

		var pole := Marker3D.new()
		pole.name = "IKPole_" + tag
		root.add_child(pole)
		# Equine anatomy: foreleg carpus ("front knee", li < 2) projects forward (+Z); hindleg hock (li >= 2) projects backward (-Z)
		var bend_z := 1.0 if li < 2 else -1.0
		pole.position = bworld[mid_bi] + Vector3(0.0, 0.06, bend_z * 1.15)

		ik.set_root_bone(li, up_bi)
		ik.set_middle_bone(li, mid_bi)
		ik.set_end_bone(li, end_bi)
		ik.set_pole_direction(li, SkeletonModifier3D.SECONDARY_DIRECTION_PLUS_Z if bend_z > 0.0 else SkeletonModifier3D.SECONDARY_DIRECTION_MINUS_Z)
		ik.set_target_node(li, ik.get_path_to(tgt))
		ik.set_pole_node(li, ik.get_path_to(pole))

	# Native Godot 4.7 `SpringBoneSimulator3D` for physically damped secondary tail motion
	var spring: SpringBoneSimulator3D = null
	if nmap.has("tail"):
		var tail_bi := int(nmap["tail"])
		spring = SpringBoneSimulator3D.new()
		spring.name = "TailSpringBone47"
		skel.add_child(spring)
		spring.set_setting_count(1)
		spring.set_root_bone(0, tail_bi)
		spring.set_end_bone(0, tail_bi)
		spring.set_extend_end_bone(0, true)
		spring.set_end_bone_direction(0, SkeletonModifier3D.BONE_DIRECTION_MINUS_Y)
		spring.set_end_bone_length(0, 0.45)
		spring.set_individual_config(0, false)
		spring.set_stiffness(0, 1.15)
		spring.set_drag(0, 0.45)
		spring.set_gravity(0, 0.15)
		spring.set_drag(0, 0.28)
		spring.set_gravity(0, 0.22)
		spring.external_force = Vector3(0.35, 0.0, 0.12)

	# Native Godot 4.7 `LookAtModifier3D` on `head` tracking an observer target with natural neck angle limits
	var look_mod: LookAtModifier3D = null
	var look_marker := Marker3D.new()
	look_marker.name = "HeadLookTarget"
	root.add_child(look_marker)
	look_marker.global_position = look_target_world
	if nmap.has("head"):
		look_mod = LookAtModifier3D.new()
		look_mod.name = "HeadLookAt47"
		skel.add_child(look_mod)
		look_mod.bone = int(nmap["head"])
		look_mod.forward_axis = SkeletonModifier3D.BONE_AXIS_PLUS_Z
		look_mod.primary_rotation_axis = Vector3.AXIS_Y
		look_mod.use_secondary_rotation = true
		look_mod.use_angle_limitation = true
		look_mod.symmetry_limitation = true
		look_mod.primary_limit_angle = deg_to_rad(48.0)
		look_mod.secondary_limit_angle = deg_to_rad(28.0)
		look_mod.target_node = look_mod.get_path_to(look_marker)

	# Capture live post-modifier hoof error inside `skeleton_updated` (Godot 4 restores pre-modifier poses right after
	# uploading Skin matrices, so `skeleton_updated` is the exact hook where SkeletonModifier3D results are readable!)
	beast["live_foot_err_m"] = -1.0
	skel.skeleton_updated.connect(func():
		beast["live_foot_err_m"] = _compute_current_foot_error(skel, species, height_fn)
	)

	return {
		"ik_node": ik,
		"targets": targets,
		"foot_ground_y": foot_ground_y,
		"ankle_rest_h": ankle_rest_h,
		"spring": spring,
		"look_at": look_mod,
		"look_marker": look_marker,
	}


## Evaluates maximum absolute hoof-to-ground vertical error (in metres) across all 4 feet of a beast on `height_fn`.
## Uses the live post-modifier `skeleton_updated` measurement when a `SkeletonModifier3D` stack is attached.
static func measure_foot_ground_error(beast: Dictionary, height_fn: Callable) -> float:
	if float(beast.get("live_foot_err_m", -1.0)) >= 0.0:
		return float(beast["live_foot_err_m"])
	var skel: Skeleton3D = beast["skeleton"]
	var species: Dictionary = beast["species"]
	return _compute_current_foot_error(skel, species, height_fn)


static func _compute_current_foot_error(skel: Skeleton3D, species: Dictionary, height_fn: Callable) -> float:
	var nmap: Dictionary = species["name_to_bidx"]
	var bworld: PackedVector3Array = species["bone_world"]
	var max_err := 0.0
	for fnm: String in ["leg0Lf", "leg0Rf", "leg1Lf", "leg1Rf"]:
		var bi := int(nmap.get(fnm, -1))
		if bi < 0:
			continue
		var ankle_h := bworld[bi].y
		var gp := (skel.global_transform * skel.get_bone_global_pose(bi)).origin
		var hoof_bottom_y := gp.y - ankle_h
		var ground_y := float(height_fn.call(gp.x, gp.z))
		max_err = maxf(max_err, absf(hoof_bottom_y - ground_y))
	return max_err


# ======================================================================================================================
# 3. RUNTIME VERTEX ANIMATION TEXTURE (VAT) BAKER & SINGLE-DRAW-CALL HERD
# ======================================================================================================================

static func bake_species_vat(species: Dictionary, clips_spec: Array, vat_cols := 1024) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var verts: PackedVector3Array = species["verts"]
	var norms: PackedVector3Array = species["norms"]
	var uvs: PackedVector2Array = species["uvs"]
	var bones_arr: PackedInt32Array = species["bones"]
	var indices: PackedInt32Array = species["indices"]
	var nv := verts.size()

	var cols := maxi(64, vat_cols)
	var rows_per_frame := maxi(1, int(ceil(float(nv) / float(cols))))

	var raw_clips: Dictionary = species["raw_clips"]
	var bparents: PackedInt32Array = species["bone_parents"]
	var blocal: PackedVector3Array = species["bone_local"]
	var bworld: PackedVector3Array = species["bone_world"]
	var nb := bparents.size()

	var clip_ranges := {}
	var total_frames := 0
	for cs: Array in clips_spec:
		var cname: String = cs[0]
		var fcnt: int = cs[1]
		clip_ranges[cname] = {"start": total_frames, "count": fcnt}
		total_frames += fcnt

	var tex_h := total_frames * rows_per_frame
	var pos_floats := PackedFloat32Array()
	pos_floats.resize(cols * tex_h * 4)
	var nrm_bytes := PackedByteArray()
	nrm_bytes.resize(cols * tex_h * 4)

	var frame_cursor := 0
	var global_xf: Array[Transform3D] = []
	global_xf.resize(nb)
	var skin_xf: Array[Transform3D] = []
	skin_xf.resize(nb)

	for cs2: Array in clips_spec:
		var cname: String = cs2[0]
		var fcnt: int = cs2[1]
		var cinfo: Dictionary = raw_clips.get(cname, {"dur": 1.0, "rot_tracks": {}})
		var dur := float(cinfo.get("dur", 1.0))
		var rtracks: Dictionary = cinfo.get("rot_tracks", {})

		for fi in range(fcnt):
			var sample_t := (float(fi) / float(maxi(fcnt, 1))) * dur
			# Forward kinematics in topological order (parents always precede children)
			for bi in range(nb):
				var q := Quaternion.IDENTITY
				if rtracks.has(bi):
					q = _sample_quat_track(rtracks[bi], sample_t)
				var loc_xf := Transform3D(Basis(q), blocal[bi])
				var pa := bparents[bi]
				global_xf[bi] = loc_xf if pa < 0 else (global_xf[pa] * loc_xf)
				skin_xf[bi] = global_xf[bi] * Transform3D(Basis.IDENTITY, -bworld[bi])

			var base_row := frame_cursor * rows_per_frame
			for vi in range(nv):
				var bi_v := bones_arr[vi * 4]
				var xf := skin_xf[bi_v]
				var pv := xf * verts[vi]
				var nv3 := (xf.basis * norms[vi]).normalized()
				var cx := vi % cols
				var cy := base_row + (vi / cols)
				var no := (cy * cols + cx) * 4
				pos_floats[no] = pv.x
				pos_floats[no + 1] = pv.y
				pos_floats[no + 2] = pv.z
				pos_floats[no + 3] = 1.0
				nrm_bytes[no] = clampi(int(round((nv3.x * 0.5 + 0.5) * 255.0)), 0, 255)
				nrm_bytes[no + 1] = clampi(int(round((nv3.y * 0.5 + 0.5) * 255.0)), 0, 255)
				nrm_bytes[no + 2] = clampi(int(round((nv3.z * 0.5 + 0.5) * 255.0)), 0, 255)
				nrm_bytes[no + 3] = 255
			frame_cursor += 1

	var pos_img := Image.create_from_data(cols, tex_h, false, Image.FORMAT_RGBAF, pos_floats.to_byte_array())
	var nrm_img := Image.create_from_data(cols, tex_h, false, Image.FORMAT_RGBA8, nrm_bytes)
	var pos_tex := ImageTexture.create_from_image(pos_img)
	var nrm_tex := ImageTexture.create_from_image(nrm_img)

	# Build unskinned VAT ArrayMesh with `UV2 = Vector2(col_idx, sub_row_idx)`
	var uv2s := PackedVector2Array()
	uv2s.resize(nv)
	for vi in range(nv):
		uv2s[vi] = Vector2(float(vi % cols), float(vi / cols))

	var vat_arr := []
	vat_arr.resize(Mesh.ARRAY_MAX)
	vat_arr[Mesh.ARRAY_VERTEX] = verts
	vat_arr[Mesh.ARRAY_NORMAL] = norms
	vat_arr[Mesh.ARRAY_TEX_UV] = uvs
	vat_arr[Mesh.ARRAY_TEX_UV2] = uv2s
	vat_arr[Mesh.ARRAY_INDEX] = indices

	var mat := ShaderMaterial.new()
	mat.shader = VAT_SHADER
	mat.set_shader_parameter("vat_pos_tex", pos_tex)
	mat.set_shader_parameter("vat_nrm_tex", nrm_tex)
	mat.set_shader_parameter("albedo_tex", species["albedo_tex"])
	mat.set_shader_parameter("normal_tex", species["normal_tex"])
	mat.set_shader_parameter("orm_tex", species["orm_tex"])
	mat.set_shader_parameter("vat_cols", cols)
	mat.set_shader_parameter("rows_per_frame", rows_per_frame)
	mat.set_shader_parameter("total_frames", total_frames)

	var vat_mesh := ArrayMesh.new()
	vat_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, vat_arr)
	vat_mesh.surface_set_material(0, mat)

	return {
		"mesh": vat_mesh,
		"material": mat,
		"pos_tex": pos_tex,
		"nrm_tex": nrm_tex,
		"clips": clip_ranges,
		"total_frames": total_frames,
		"vertex_count": nv,
		"bake_ms": float(Time.get_ticks_usec() - t0) / 1000.0,
	}


static func _sample_quat_track(track: Dictionary, t: float) -> Quaternion:
	var times: PackedFloat32Array = track["times"]
	var quats: Array = track["quats"]
	var n := times.size()
	if n == 0:
		return Quaternion.IDENTITY
	if n == 1 or t <= times[0]:
		return quats[0]
	if t >= times[n - 1]:
		return quats[n - 1]
	for i in range(n - 1):
		if t >= times[i] and t <= times[i + 1]:
			var dt := maxf(times[i + 1] - times[i], 1e-5)
			var u := clampf((t - times[i]) / dt, 0.0, 1.0)
			return (quats[i] as Quaternion).slerp(quats[i + 1], u)
	return quats[n - 1]


static func build_vat_herd(
	parent: Node3D,
	vat_data: Dictionary,
	center: Vector3,
	half_extents: Vector2,
	count: int,
	height_fn: Callable,
	seed_val := 77
) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = vat_data["mesh"]
	mm.instance_count = count

	var clips: Dictionary = vat_data["clips"]
	var walk_r: Dictionary = clips.get("walk", {"start": 0, "count": 16})
	var graze_r: Dictionary = clips.get("graze", walk_r)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	for i in range(count):
		var lx := rng.randf_range(-half_extents.x, half_extents.x)
		var lz := rng.randf_range(-half_extents.y, half_extents.y)
		var wx := center.x + lx
		var wz := center.z + lz
		var wy := float(height_fn.call(wx, wz))
		var yaw := rng.randf_range(0.0, TAU)
		var sc := rng.randf_range(0.86, 1.16)
		var b := Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3.ONE * sc)
		mm.set_instance_transform(i, Transform3D(b, Vector3(lx, wy - center.y, lz)))

		var coat := rng.randf_range(0.76, 1.18)
		var warm := rng.randf_range(0.90, 1.10)
		mm.set_instance_color(i, Color(coat * warm, coat, coat * (2.0 - warm), 1.0))

		var is_grazing := rng.randf() < 0.58
		var cr := graze_r if is_grazing else walk_r
		var fps := rng.randf_range(7.0, 10.5) if is_grazing else rng.randf_range(12.0, 16.5)
		var phase := rng.randf_range(0.0, float(cr["count"]))
		mm.set_instance_custom_data(i, Color(float(cr["start"]), float(cr["count"]), fps, phase))

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "VATHerdMultiMesh"
	mmi.position = center
	mmi.multimesh = mm
	mmi.material_override = vat_data["material"]
	parent.add_child(mmi)
	return mmi


# ======================================================================================================================
# 4. `#version 450` VULKAN COMPUTE-SHADER 3D BOIDS FLOCK (`RenderingDevice` + CPU Fallback Twin)
# ======================================================================================================================

class GpuBoidsFlock extends Node3D:
	const COMPUTE_GLSL := """#version 450
layout(local_size_x = 64, local_size_y = 1, local_size_z = 1) in;

struct Boid {
	vec4 pos_phase; // xyz = world position, w = wing flap phase
	vec4 vel_bank;  // xyz = velocity, w = bank roll angle
};

layout(set = 0, binding = 0, std430) restrict readonly buffer BoidsIn {
	Boid src[];
};

layout(set = 0, binding = 1, std430) restrict writeonly buffer BoidsOut {
	Boid dst[];
};

layout(push_constant, std430) uniform Params {
	vec4 anchor_rad; // xyz = flock thermal center, w = orbit radius
	vec4 dt_cnt;     // x = dt, y = count, z = min_speed, w = max_speed
	vec4 weights;    // x = sep_r, y = neighbor_r, z = floor_y, w = time
} P;

void main() {
	uint id = gl_GlobalInvocationID.x;
	uint n = uint(P.dt_cnt.y);
	if (id >= n) {
		return;
	}
	vec3 pos = src[id].pos_phase.xyz;
	float phase = src[id].pos_phase.w;
	vec3 vel = src[id].vel_bank.xyz;
	float bank = src[id].vel_bank.w;

	vec3 sep = vec3(0.0);
	vec3 ali = vec3(0.0);
	vec3 coh = vec3(0.0);
	float n_cnt = 0.0;
	float sep_r2 = P.weights.x * P.weights.x;
	float nei_r2 = P.weights.y * P.weights.y;

	for (uint j = 0u; j < n; j++) {
		if (j == id) continue;
		vec3 dp = src[j].pos_phase.xyz - pos;
		float d2 = dot(dp, dp);
		if (d2 < nei_r2 && d2 > 1e-6) {
			ali += src[j].vel_bank.xyz;
			coh += src[j].pos_phase.xyz;
			n_cnt += 1.0;
			if (d2 < sep_r2) {
				sep -= dp / max(sqrt(d2) * d2, 0.08);
			}
		}
	}

	vec3 acc = sep * 4.2;
	if (n_cnt > 0.5) {
		vec3 mean_v = ali / n_cnt;
		vec3 mean_p = coh / n_cnt;
		acc += (mean_v - vel) * 1.85;
		acc += (mean_p - pos) * 0.95;
	}

	// Thermal updraft ring attractor around anchor
	vec3 to_c = pos - P.anchor_rad.xyz;
	vec2 xz = to_c.xz;
	float r_xz = max(length(xz), 0.1);
	vec2 tang = vec2(-xz.y, xz.x) / r_xz;
	float rad_err = P.anchor_rad.w - r_xz;
	acc.xz += tang * 3.8 + (xz / r_xz) * (rad_err * 0.75);
	acc.y += (P.anchor_rad.y - pos.y) * 1.15;

	// Hard floor & ceiling Repulsion
	if (pos.y < P.weights.z + 3.0) {
		acc.y += (P.weights.z + 3.0 - pos.y) * 6.0;
	}

	float dt = clamp(P.dt_cnt.x, 0.001, 0.05);
	vec3 new_vel = vel + acc * dt;
	float spd = length(new_vel);
	float clamped_spd = clamp(spd, P.dt_cnt.z, P.dt_cnt.w);
	new_vel = spd > 1e-4 ? (new_vel / spd) * clamped_spd : vec3(0.0, 0.0, P.dt_cnt.z);

	vec3 new_pos = pos + new_vel * dt;
	// Lateral centripetal acceleration -> natural avian bank roll!
	vec3 right_v = normalize(cross(new_vel, vec3(0.0, 1.0, 0.0)) + vec3(1e-4, 0.0, 0.0));
	float target_bank = clamp(-dot(acc, right_v) * 0.065, -0.78, 0.78);
	float new_bank = mix(bank, target_bank, clamp(dt * 5.0, 0.0, 1.0));
	float climb = clamp(new_vel.y / max(clamped_spd, 1.0), -0.5, 1.0);
	float new_phase = mod(phase + dt * (8.2 + clamped_spd * 0.45 + max(climb, 0.0) * 4.0), 628.31853);

	dst[id].pos_phase = vec4(new_pos, new_phase);
	dst[id].vel_bank = vec4(new_vel, new_bank);
}
"""

	var count: int = 256
	var anchor: Vector3 = Vector3(0.0, 14.0, 0.0)
	var orbit_radius: float = 14.0
	var floor_y: float = 0.0
	var min_speed: float = 5.5
	var max_speed: float = 10.5
	var using_gpu_compute: bool = false
	var last_step_us: int = 0
	var sim_time: float = 0.0

	var mmi: MultiMeshInstance3D = null
	var mat: ShaderMaterial = null

	var _rd: RenderingDevice = null
	var _shader_rid: RID
	var _pipe_rid: RID
	var _buf_a: RID
	var _buf_b: RID
	var _uset_ab: RID
	var _uset_ba: RID
	var _ping := false

	var _cpu_pos := PackedVector3Array()
	var _cpu_vel := PackedVector3Array()
	var _cpu_phase := PackedFloat32Array()
	var _cpu_bank := PackedFloat32Array()
	var _bird_scale: float = 1.0

	func setup(bird_species: Dictionary, p_count := 256, p_anchor := Vector3(0.0, 14.0, 0.0), p_radius := 14.0, p_bird_scale := 1.15) -> void:
		count = maxi(16, (p_count / 64) * 64)
		anchor = p_anchor
		orbit_radius = p_radius
		_bird_scale = p_bird_scale

		mat = ShaderMaterial.new()
		mat.shader = BOIDS_SHADER
		mat.set_shader_parameter("albedo_tex", bird_species["albedo_tex"])
		mat.set_shader_parameter("normal_tex", bird_species["normal_tex"])
		mat.set_shader_parameter("orm_tex", bird_species["orm_tex"])
		var span := maxf(float(bird_species.get("wing_span_x", 0.55)), 0.18)
		mat.set_shader_parameter("wing_root_x", span * 0.16)
		mat.set_shader_parameter("wing_span_x", span)

		# Extract unskinned static bird mesh for MultiMesh instancing
		var src_mesh: ArrayMesh = bird_species["mesh"]
		var arr := src_mesh.surface_get_arrays(0).duplicate()
		arr[Mesh.ARRAY_BONES] = null
		arr[Mesh.ARRAY_WEIGHTS] = null
		var bird_mesh := ArrayMesh.new()
		bird_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		bird_mesh.surface_set_material(0, mat)

		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = bird_mesh
		mm.instance_count = count

		mmi = MultiMeshInstance3D.new()
		mmi.name = "GpuBoidsMultiMesh"
		mmi.multimesh = mm
		mmi.material_override = mat
		add_child(mmi)

		# Deterministic initial ring flock state
		_cpu_pos.resize(count)
		_cpu_vel.resize(count)
		_cpu_phase.resize(count)
		_cpu_bank.resize(count)
		var init_floats := PackedFloat32Array()
		init_floats.resize(count * 8)

		var rng := RandomNumberGenerator.new()
		rng.seed = 202612
		for i in range(count):
			var ang := TAU * float(i) / float(count) + rng.randf_range(-0.18, 0.18)
			var r := orbit_radius * rng.randf_range(0.55, 1.35)
			var p := anchor + Vector3(cos(ang) * r, rng.randf_range(-3.2, 3.8), sin(ang) * r)
			var tang := Vector3(-sin(ang), rng.randf_range(-0.12, 0.12), cos(ang)).normalized() * rng.randf_range(min_speed, max_speed)
			var ph := rng.randf_range(0.0, TAU)
			_cpu_pos[i] = p
			_cpu_vel[i] = tang
			_cpu_phase[i] = ph
			_cpu_bank[i] = 0.0

			var o := i * 8
			init_floats[o] = p.x; init_floats[o + 1] = p.y; init_floats[o + 2] = p.z; init_floats[o + 3] = ph
			init_floats[o + 4] = tang.x; init_floats[o + 5] = tang.y; init_floats[o + 6] = tang.z; init_floats[o + 7] = 0.0

			var feather_tint := rng.randf_range(0.84, 1.16)
			mm.set_instance_color(i, Color(feather_tint * 1.04, feather_tint, feather_tint * 0.94, 1.0))

		_init_gpu_pipeline(init_floats.to_byte_array())
		_sync_multimesh_from_cpu()

	func _init_gpu_pipeline(init_bytes: PackedByteArray) -> void:
		_rd = RenderingServer.create_local_rendering_device()
		if _rd == null:
			using_gpu_compute = false
			return
		var src := RDShaderSource.new()
		src.language = RenderingDevice.SHADER_LANGUAGE_GLSL
		src.source_compute = COMPUTE_GLSL
		var spirv := _rd.shader_compile_spirv_from_source(src)
		if spirv.compile_error_compute != "":
			push_warning("GpuBoidsFlock compute compile warning: " + spirv.compile_error_compute)
			_rd.free()
			_rd = null
			using_gpu_compute = false
			return
		_shader_rid = _rd.shader_create_from_spirv(spirv)
		_pipe_rid = _rd.compute_pipeline_create(_shader_rid)
		_buf_a = _rd.storage_buffer_create(init_bytes.size(), init_bytes)
		_buf_b = _rd.storage_buffer_create(init_bytes.size(), init_bytes)

		var u0_a := RDUniform.new()
		u0_a.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
		u0_a.binding = 0
		u0_a.add_id(_buf_a)
		var u1_b := RDUniform.new()
		u1_b.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
		u1_b.binding = 1
		u1_b.add_id(_buf_b)
		_uset_ab = _rd.uniform_set_create([u0_a, u1_b], _shader_rid, 0)

		var u0_b := RDUniform.new()
		u0_b.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
		u0_b.binding = 0
		u0_b.add_id(_buf_b)
		var u1_a := RDUniform.new()
		u1_a.uniform_type = RenderingDevice.UNIFORM_TYPE_STORAGE_BUFFER
		u1_a.binding = 1
		u1_a.add_id(_buf_a)
		_uset_ba = _rd.uniform_set_create([u0_b, u1_a], _shader_rid, 0)
		using_gpu_compute = true

	func step_flock(dt: float) -> void:
		var t0 := Time.get_ticks_usec()
		sim_time += dt
		if mat != null:
			mat.set_shader_parameter("sim_time", 0.0) # per-instance phase in INSTANCE_CUSTOM drives exact wing angle

		if using_gpu_compute and _rd != null:
			var pc := PackedFloat32Array([
				anchor.x, anchor.y, anchor.z, orbit_radius,
				dt, float(count), min_speed, max_speed,
				2.3, 6.8, floor_y, sim_time,
			])
			var pc_bytes := pc.to_byte_array()
			var cl := _rd.compute_list_begin()
			_rd.compute_list_bind_compute_pipeline(cl, _pipe_rid)
			_rd.compute_list_bind_uniform_set(cl, _uset_ba if _ping else _uset_ab, 0)
			_rd.compute_list_set_push_constant(cl, pc_bytes, pc_bytes.size())
			_rd.compute_list_dispatch(cl, maxi(1, count / 64), 1, 1)
			_rd.compute_list_end()
			_rd.submit()
			_rd.sync()
			var out_buf := _buf_a if _ping else _buf_b
			_ping = not _ping
			var out_bytes := _rd.buffer_get_data(out_buf)
			var fl := out_bytes.to_float32_array()
			var mm := mmi.multimesh
			for i in range(count):
				var o := i * 8
				var p := Vector3(fl[o], fl[o + 1], fl[o + 2])
				var ph := fl[o + 3]
				var v := Vector3(fl[o + 4], fl[o + 5], fl[o + 6])
				var bnk := fl[o + 7]
				_cpu_pos[i] = p
				_cpu_vel[i] = v
				_cpu_phase[i] = ph
				_cpu_bank[i] = bnk
				_write_bird_instance(mm, i, p, v, ph, bnk)
		else:
			_step_cpu_fallback(dt)
			_sync_multimesh_from_cpu()

		last_step_us = Time.get_ticks_usec() - t0

	func _step_cpu_fallback(dt: float) -> void:
		var cdt := clampf(dt, 0.001, 0.05)
		var next_p := PackedVector3Array()
		var next_v := PackedVector3Array()
		next_p.resize(count)
		next_v.resize(count)
		for i in range(count):
			var pos := _cpu_pos[i]
			var vel := _cpu_vel[i]
			var sep := Vector3.ZERO
			var ali := Vector3.ZERO
			var coh := Vector3.ZERO
			var n_c := 0.0
			for j in range(count):
				if j == i:
					continue
				var dp := _cpu_pos[j] - pos
				var d2 := dp.length_squared()
				if d2 < 46.24 and d2 > 1e-6:
					ali += _cpu_vel[j]
					coh += _cpu_pos[j]
					n_c += 1.0
					if d2 < 5.29:
						sep -= dp / maxf(sqrt(d2) * d2, 0.08)
			var acc := sep * 4.2
			if n_c > 0.5:
				acc += (ali / n_c - vel) * 1.85 + (coh / n_c - pos) * 0.95
			var to_c := pos - anchor
			var xz := Vector2(to_c.x, to_c.z)
			var r_xz := maxf(xz.length(), 0.1)
			var tang := Vector2(-xz.y, xz.x) / r_xz
			var acc_xz := tang * 3.8 + (xz / r_xz) * ((orbit_radius - r_xz) * 0.75)
			acc.x += acc_xz.x
			acc.z += acc_xz.y
			acc.y += (anchor.y - pos.y) * 1.15
			if pos.y < floor_y + 3.0:
				acc.y += (floor_y + 3.0 - pos.y) * 6.0

			var nv := vel + acc * cdt
			var spd := nv.length()
			var cspd := clampf(spd, min_speed, max_speed)
			nv = (nv / spd) * cspd if spd > 1e-4 else Vector3(0.0, 0.0, min_speed)
			next_v[i] = nv
			next_p[i] = pos + nv * cdt
			var right_v := (nv.cross(Vector3.UP) + Vector3(1e-4, 0.0, 0.0)).normalized()
			var t_bank := clampf(-acc.dot(right_v) * 0.065, -0.78, 0.78)
			_cpu_bank[i] = lerpf(_cpu_bank[i], t_bank, clampf(cdt * 5.0, 0.0, 1.0))
			var climb := clampf(nv.y / maxf(cspd, 1.0), -0.5, 1.0)
			_cpu_phase[i] = fmod(_cpu_phase[i] + cdt * (8.2 + cspd * 0.45 + maxf(climb, 0.0) * 4.0), TAU * 100.0)
		_cpu_pos = next_p
		_cpu_vel = next_v

	func _sync_multimesh_from_cpu() -> void:
		var mm := mmi.multimesh
		for i in range(count):
			_write_bird_instance(mm, i, _cpu_pos[i], _cpu_vel[i], _cpu_phase[i], _cpu_bank[i])

	func _write_bird_instance(mm: MultiMesh, i: int, p: Vector3, v: Vector3, ph: float, bnk: float) -> void:
		var fwd := v.normalized() if v.length_squared() > 1e-4 else Vector3.BACK
		# `goldbird.json` faces +Z in local space: build orthonormal basis with +Z along `fwd` and bank roll around +Z
		var right := Vector3.UP.cross(fwd)
		if right.length_squared() < 1e-5:
			right = Vector3.RIGHT
		else:
			right = right.normalized()
		var up := fwd.cross(right).normalized()
		var b := Basis(right, up, fwd) * Basis.from_euler(Vector3(0.0, 0.0, bnk))
		b = b.scaled(Vector3.ONE * _bird_scale)
		mm.set_instance_transform(i, Transform3D(b, p))
		var glide := clampf((-v.y / maxf(v.length(), 1.0)) * 1.8, 0.0, 0.92)
		mm.set_instance_custom_data(i, Color(ph, 0.72, 1.0, glide))

	func _exit_tree() -> void:
		if _rd != null:
			if _pipe_rid.is_valid(): _rd.free_rid(_pipe_rid)
			if _uset_ab.is_valid(): _rd.free_rid(_uset_ab)
			if _uset_ba.is_valid(): _rd.free_rid(_uset_ba)
			if _buf_a.is_valid(): _rd.free_rid(_buf_a)
			if _buf_b.is_valid(): _rd.free_rid(_buf_b)
			if _shader_rid.is_valid(): _rd.free_rid(_shader_rid)
			_rd.free()
			_rd = null
