class_name KratorFaunaLod
extends RefCounted
## Phase 6 Production Fauna Tiered LOD, Vertex Animation Texture (VAT) Baker & GPU Compute Boids
## (`godot/krator/kfauna_lod.gd`).
##   1. `bake_rig_vat(rigd, clips_spec)`: Samples any `KratorFaunaAutorig.rig(proto, spec)` `AnimationLibrary`
##      into a wrapped `FORMAT_RGBAF` position + `FORMAT_RGBA8` normal Vertex Animation Texture (`vat_fauna.gdshader`),
##      supporting smooth multi-bone skinning and multi-surface meshes for single-draw-call `35..250 m` herds.
##   2. `create_herd_tier` & `update_herd_tier`: Automatic `< 35 m` pooled `Skeleton3D + TwoBoneIK3D` hero beasts
##      and `35..250 m` single-draw-call `MultiMeshInstance3D` VAT herd switcher.
##   3. `GpuBoidsFlock` & `create_boids_flock`: `#version 450` Vulkan `RenderingDevice` GLSL compute-shader 3D boids
##      flock/school (`gpu_boids.gdshader`) with deterministic CPU fallback twin when `--headless`.

const VAT_SHADER := preload("res://shaders/vat_fauna.gdshader")
const BOIDS_SHADER := preload("res://shaders/gpu_boids.gdshader")


## Bakes `clips_spec` (`[["walk", 16], ["graze", 12]]`) of a `KratorFaunaAutorig.rig(proto, spec)` dictionary
## into a single-surface VAT `ArrayMesh` + `vat_fauna.gdshader` `ShaderMaterial`.
static func bake_rig_vat(rigd: Dictionary, clips_spec: Array = [["walk", 16], ["graze", 12]], vat_cols := 512) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var src_mesh: ArrayMesh = rigd["mesh"]
	var names: PackedStringArray = rigd["names"]
	var parents: PackedInt32Array = rigd["parents"]
	var heads: PackedVector3Array = rigd["heads"]
	var lib: AnimationLibrary = rigd["library"]
	var nb := names.size()

	# Merge all surfaces of `src_mesh` into unified vertex/normal/uv/color/bone/weight/index buffers
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols_arr := PackedColorArray()
	var bones_arr := PackedInt32Array()
	var weights_arr := PackedFloat32Array()
	var indices := PackedInt32Array()

	var albedo_tex: Texture2D = null
	var normal_tex: Texture2D = null
	var orm_tex: Texture2D = null
	var tint_lin := Vector3.ONE

	for si in range(src_mesh.get_surface_count()):
		var arr := src_mesh.surface_get_arrays(si)
		var sv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var sn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var suv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var sc: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var sb: PackedInt32Array = arr[Mesh.ARRAY_BONES] if arr[Mesh.ARRAY_BONES] != null else PackedInt32Array()
		var sw: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS] if arr[Mesh.ARRAY_WEIGHTS] != null else PackedFloat32Array()
		var sidx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()

		var smat := src_mesh.surface_get_material(si)
		var surf_col := Color.WHITE
		if smat is StandardMaterial3D:
			var stm := smat as StandardMaterial3D
			surf_col = stm.albedo_color
			if albedo_tex == null and stm.albedo_texture != null:
				albedo_tex = stm.albedo_texture
				normal_tex = stm.normal_texture
				orm_tex = stm.roughness_texture
		elif smat is ShaderMaterial:
			var shm := smat as ShaderMaterial
			var cv = shm.get_shader_parameter("colour")
			if cv is Vector3:
				var c3 := cv as Vector3
				surf_col = Color(c3.x, c3.y, c3.z, 1.0).linear_to_srgb()

		var v_off := verts.size()
		var nv_s := sv.size()
		for vi in range(nv_s):
			verts.append(sv[vi])
			norms.append(sn[vi] if vi < sn.size() else Vector3.UP)
			uvs.append(suv[vi] if vi < suv.size() else Vector2.ZERO)
			var vc := sc[vi] if vi < sc.size() else Color.WHITE
			cols_arr.append(Color(vc.r * surf_col.r, vc.g * surf_col.g, vc.b * surf_col.b, 1.0))
			if vi * 4 + 3 < sb.size() and vi * 4 + 3 < sw.size():
				for k in 4:
					bones_arr.append(sb[vi * 4 + k])
					weights_arr.append(sw[vi * 4 + k])
			else:
				bones_arr.append_array(PackedInt32Array([0, 0, 0, 0]))
				weights_arr.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 0.0]))

		if not sidx.is_empty():
			for ii in sidx:
				indices.append(v_off + ii)
		else:
			for ii in range(nv_s):
				indices.append(v_off + ii)

	var nv := verts.size()
	var cols := maxi(32, mini(vat_cols, maxi(32, nv)))
	var rows_per_frame := maxi(1, int(ceil(float(nv) / float(cols))))

	var valid_clips: Array = []
	var clip_ranges := {}
	var total_frames := 0
	for cs in clips_spec:
		var cname := String(cs[0])
		var fcnt := maxi(1, int(cs[1]))
		if not lib.has_animation(cname):
			var list := lib.get_animation_list()
			if list.is_empty():
				continue
			cname = String(list[0])
		clip_ranges[String(cs[0])] = {"start": total_frames, "count": fcnt, "anim": cname}
		valid_clips.append([String(cs[0]), cname, fcnt])
		total_frames += fcnt

	if total_frames == 0:
		return {}

	var tex_h := total_frames * rows_per_frame
	var pos_floats := PackedFloat32Array()
	pos_floats.resize(cols * tex_h * 4)
	var nrm_bytes := PackedByteArray()
	nrm_bytes.resize(cols * tex_h * 4)

	var rest_rel := PackedVector3Array()
	rest_rel.resize(nb)
	for bi in range(nb):
		rest_rel[bi] = heads[bi] - (heads[parents[bi]] if parents[bi] >= 0 else Vector3.ZERO)

	var global_xf: Array[Transform3D] = []
	global_xf.resize(nb)
	var skin_xf: Array[Transform3D] = []
	skin_xf.resize(nb)
	var frame_cursor := 0

	for vc_entry in valid_clips:
		var anim_name: String = vc_entry[1]
		var fcnt: int = vc_entry[2]
		var anim := lib.get_animation(anim_name)
		var dur := maxf(anim.length, 0.05)

		# Map bone index -> rotation & position track indices in `anim`
		var rot_trk := PackedInt32Array()
		var pos_trk := PackedInt32Array()
		rot_trk.resize(nb); rot_trk.fill(-1)
		pos_trk.resize(nb); pos_trk.fill(-1)
		for ti in range(anim.get_track_count()):
			var np := anim.track_get_path(ti)
			if np.get_subname_count() == 0:
				continue
			var bnm := String(np.get_subname(0))
			var bi := int((rigd["idx"] as Dictionary).get(bnm, -1))
			if bi < 0:
				continue
			if anim.track_get_type(ti) == Animation.TYPE_ROTATION_3D:
				rot_trk[bi] = ti
			elif anim.track_get_type(ti) == Animation.TYPE_POSITION_3D:
				pos_trk[bi] = ti

		for fi in range(fcnt):
			var sample_t := (float(fi) / float(fcnt)) * dur
			for bi in range(nb):
				var q := Quaternion.IDENTITY
				if rot_trk[bi] >= 0:
					q = anim.rotation_track_interpolate(rot_trk[bi], sample_t)
				var pos := rest_rel[bi]
				if pos_trk[bi] >= 0:
					pos = anim.position_track_interpolate(pos_trk[bi], sample_t)
				var loc_xf := Transform3D(Basis(q), pos)
				var pa := parents[bi]
				global_xf[bi] = loc_xf if pa < 0 else (global_xf[pa] * loc_xf)
				skin_xf[bi] = global_xf[bi] * Transform3D(Basis.IDENTITY, -heads[bi])

			var base_row := frame_cursor * rows_per_frame
			for vi in range(nv):
				var bo := vi * 4
				var pv := Vector3.ZERO
				var nv3 := Vector3.ZERO
				var src_p := verts[vi]
				var src_n := norms[vi]
				for k in 4:
					var w := weights_arr[bo + k]
					if w <= 1e-5:
						continue
					var xf := skin_xf[bones_arr[bo + k]]
					pv += (xf * src_p) * w
					nv3 += (xf.basis * src_n) * w
				nv3 = nv3.normalized() if nv3.length_squared() > 1e-6 else Vector3.UP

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
	vat_arr[Mesh.ARRAY_COLOR] = cols_arr
	vat_arr[Mesh.ARRAY_INDEX] = indices

	var mat := ShaderMaterial.new()
	mat.shader = VAT_SHADER
	mat.set_shader_parameter("vat_pos_tex", pos_tex)
	mat.set_shader_parameter("vat_nrm_tex", nrm_tex)
	mat.set_shader_parameter("vat_cols", cols)
	mat.set_shader_parameter("rows_per_frame", rows_per_frame)
	mat.set_shader_parameter("total_frames", total_frames)
	mat.set_shader_parameter("tint_lin", tint_lin)
	var has_tex := albedo_tex != null
	mat.set_shader_parameter("has_textures", has_tex)
	if has_tex:
		mat.set_shader_parameter("albedo_tex", albedo_tex)
		if normal_tex != null:
			mat.set_shader_parameter("normal_tex", normal_tex)
		if orm_tex != null:
			mat.set_shader_parameter("orm_tex", orm_tex)

	var vat_mesh := ArrayMesh.new()
	vat_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, vat_arr)
	vat_mesh.surface_set_material(0, mat)
	vat_mesh.custom_aabb = (rigd["aabb"] as AABB).grow(0.45)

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


## Creates a dual-tier `< near_max_m` (`Skeleton3D + TwoBoneIK3D`) and `near_max_m .. vat_max_m` (`MultiMesh` VAT) herd controller.
static func create_herd_tier(parent: Node3D, rigd: Dictionary, near_max_m := 35.0, vat_max_m := 250.0, max_near_pool := 12) -> Dictionary:
	var holder := Node3D.new()
	holder.name = "FaunaHerdTier"
	parent.add_child(holder)

	var vat := bake_rig_vat(rigd)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = vat.get("mesh")
	mm.instance_count = 0

	var vat_mmi := MultiMeshInstance3D.new()
	vat_mmi.name = "FarVATHerd"
	vat_mmi.multimesh = mm
	vat_mmi.material_override = vat.get("material")
	holder.add_child(vat_mmi)

	var near_pool: Array = []
	for i in range(maxi(1, max_near_pool)):
		var inst := KratorFaunaAutorig.instance(rigd)
		inst.name = "NearIKBeast_%d" % i
		inst.visible = false
		holder.add_child(inst)
		# the near beasts bend the grass (krator/ktrample_feed.gd: a hidden pool slot is skipped)
		inst.add_to_group(TRAMPLER_GROUP)
		inst.set_meta("k_trample_r", trample_radius(rigd, 1.0))
		var ik_state := KratorFaunaAutorig.attach_slope_ik(inst, rigd)
		near_pool.append({"node": inst, "ik": ik_state})

	return {
		"holder": holder,
		"rigd": rigd,
		"vat": vat,
		"vat_mmi": vat_mmi,
		"near_pool": near_pool,
		"near_max_m": near_max_m,
		"vat_max_m": vat_max_m,
		"active_near": 0,
		"active_vat": 0,
	}


## Partitions `agents` (`[{pos: Vector3, yaw: float, clip: String, phase: float, scale: float, color: Color}]`)
## into `< 35 m` slope-planted `TwoBoneIK3D` hero rigs and `35..250 m` single-draw-call VAT instances.
static func update_herd_tier(tier: Dictionary, agents: Array, cam_pos: Vector3, terrain_h: Callable, sim_time := 0.0) -> Dictionary:
	var near_r2 := pow(float(tier["near_max_m"]), 2.0)
	var vat_r2 := pow(float(tier["vat_max_m"]), 2.0)
	var near_pool: Array = tier["near_pool"]
	var max_near := near_pool.size()
	var sole_y := float((tier["rigd"]["aabb"] as AABB).position.y)

	var near_candidates := []
	var vat_list := []

	for a_v in agents:
		var a: Dictionary = a_v
		var p: Vector3 = a.get("pos", Vector3.ZERO)
		var d2 := p.distance_squared_to(cam_pos)
		if d2 > vat_r2:
			continue
		if d2 <= near_r2:
			near_candidates.append([d2, a])
		else:
			vat_list.append(a)

	near_candidates.sort_custom(func(x, y): return float(x[0]) < float(y[0]))
	while near_candidates.size() > max_near:
		var spill: Array = near_candidates.pop_back()
		vat_list.append(spill[1])

	for pi in range(max_near):
		var slot: Dictionary = near_pool[pi]
		var node: Node3D = slot["node"]
		if pi < near_candidates.size():
			var ag: Dictionary = near_candidates[pi][1]
			var p: Vector3 = ag.get("pos", Vector3.ZERO)
			var yaw := float(ag.get("yaw", 0.0))
			var sc := float(ag.get("scale", 1.0))
			var clip := String(ag.get("clip", "walk"))
			node.visible = true
			var ap := node.get_node_or_null("AnimationPlayer") as AnimationPlayer
			if ap != null and ap.has_animation(clip) and ap.current_animation != clip:
				ap.play(clip)
			if terrain_h.is_valid() and not (slot["ik"] as Dictionary).is_empty():
				KratorFaunaAutorig.update_slope_ik(slot["ik"], Vector2(p.x, p.z), yaw, terrain_h, sc)
			else:
				node.global_transform = Transform3D(Basis.from_euler(Vector3(0.0, yaw, 0.0)).scaled(Vector3.ONE * sc), p)
		else:
			node.visible = false

	var vat_mmi: MultiMeshInstance3D = tier["vat_mmi"]
	var mm := vat_mmi.multimesh
	var vat_d: Dictionary = tier["vat"]
	var clips: Dictionary = vat_d.get("clips", {})
	var walk_c: Dictionary = clips.get("walk", {"start": 0, "count": 16})
	var n_vat := vat_list.size()
	mm.instance_count = n_vat
	vat_mmi.visible = n_vat > 0
	var vmat := vat_mmi.material_override as ShaderMaterial
	if vmat != null:
		vmat.set_shader_parameter("sim_time", sim_time)

	for vi in range(n_vat):
		var ag2: Dictionary = vat_list[vi]
		var p2: Vector3 = ag2.get("pos", Vector3.ZERO)
		var yaw2 := float(ag2.get("yaw", 0.0))
		var sc2 := float(ag2.get("scale", 1.0))
		var wy := p2.y
		if terrain_h.is_valid():
			var gh := float(terrain_h.call(p2.x, p2.z))
			if is_finite(gh):
				wy = gh - sole_y * sc2
		var b2 := Basis.from_euler(Vector3(0.0, yaw2, 0.0)).scaled(Vector3.ONE * sc2)
		mm.set_instance_transform(vi, Transform3D(b2, Vector3(p2.x, wy, p2.z)))
		mm.set_instance_color(vi, ag2.get("color", Color.WHITE))
		var cname2 := String(ag2.get("clip", "walk"))
		var cr: Dictionary = clips.get(cname2, walk_c)
		var fps := float(ag2.get("fps", 13.0 if cname2 == "walk" else 8.5))
		var phase := float(ag2.get("phase", float(vi) * 1.37))
		mm.set_instance_custom_data(vi, Color(float(cr["start"]), float(cr["count"]), fps, phase))

	tier["active_near"] = near_candidates.size()
	tier["active_vat"] = n_vat
	return {"near": near_candidates.size(), "vat": n_vat}


# ---------------------------------------------------------------------------------------------------------------------
# THE SLOPE FOOT-IK TIER FOR ANIMALS A HOST INSTANCES ONE BY ONE (docs/FEATURE-GAP-2026-12-21.md, "foot IK")
# A herd whose animals are nodes of their own (guari/gu_fauna.gd: KratorFaunaAutorig.instance, one a head) calls
# update_slope_ik_near once a frame, after it has moved them. The few nearest the camera then stand on the slope
# (KratorFaunaAutorig.attach_slope_ik on first need, update_slope_ik when the animal has moved); the rest are as before.
#   - near only: within `near_m` of the camera, at most `cap` a frame (the nearest)
#   - standing only: a walking or running animal keeps its clip's legs (the IK pins every foot under the body, which
#     would freeze a stride), and so does one scaled unevenly (the IK seats the body with one scale)
#   - off on the look's low and legacy tiers (slope_ik_on), where a frame costs what it did
# The near animals also join the group `k_trampler` (krator/ktrample_feed.gd), on every tier: the grass bends under them.
# ---------------------------------------------------------------------------------------------------------------------

const TRAMPLER_GROUP := &"k_trampler"
const SLOPE_NEAR_M := 28.0
const SLOPE_CAP := 6
const SLOPE_MOVING := ["walk", "run", "trot", "gallop", "flee", "charge"]

static var slope_ik_enabled := true     # a host's or a test's switch
static var _slope_tier := ""            # the look's tier, read once (set_slope_tier names it outright)


## the look's tier, for a host that knows it (KratorLook.apply's spec["tier"]); "" reads the command line again
static func set_slope_tier(tier_name: String) -> void:
	_slope_tier = tier_name


## whether the slope IK runs: the switch on, and the look's tier neither low nor legacy. With no tier named the command
## line's is taken (KratorLook.from_args: --look=<tier>, else the adapter's: low on an integrated one and headless)
static func slope_ik_on() -> bool:
	if not slope_ik_enabled:
		return false
	if _slope_tier == "":
		_slope_tier = String(KratorLook.from_args(OS.get_cmdline_user_args()).get("tier", "high"))
	return _slope_tier != "low" and _slope_tier != "legacy"


## a rig's footprint as a trampler's radius, metres
static func trample_radius(rigd: Dictionary, scale_f: float) -> float:
	var bb: Variant = rigd.get("aabb")
	if not (bb is AABB):
		return 0.45
	return clampf(0.35 * maxf((bb as AABB).size.x, (bb as AABB).size.z) * scale_f, 0.3, 1.6)


## The animals the tier takes this frame: indices into `animals` ([{pos: Vector3, ...}]), the nearest first, those within
## `near_m` of `cam_pos` and no more than `cap` of them. A record with `no_slope_ik` true is never taken (a bird on a perch).
static func select_slope_ik(animals: Array, cam_pos: Vector3, near_m := SLOPE_NEAR_M, cap := SLOPE_CAP) -> PackedInt32Array:
	var out := PackedInt32Array()
	if cap <= 0 or near_m <= 0.0:
		return out
	var r2 := near_m * near_m
	var cand := []
	for i in animals.size():
		var a: Variant = animals[i]
		if not (a is Dictionary) or bool((a as Dictionary).get("no_slope_ik", false)):
			continue
		var p: Variant = (a as Dictionary).get("pos")
		if not (p is Vector3):
			continue
		var d2 := (p as Vector3).distance_squared_to(cam_pos)
		if d2 <= r2:
			cand.append([d2, i])
	cand.sort_custom(func(x, y): return float(x[0]) < float(y[0]) or (float(x[0]) == float(y[0]) and int(x[1]) < int(y[1])))
	for k in mini(cand.size(), cap):
		out.append(int(cand[k][1]))
	return out


## Call once a frame after the host has moved its animals.
##   animals    [{node: Node3D, pos: Vector3 (world), yaw: float, scale: float, kind: String, state | clip: String}]; a
##              record may carry its own `rigd` (KratorFaunaAutorig.rig's), else rigs[kind] is its rig
##   terrain_h  Callable(x, z) -> the ground's height
## Returns {near: animals taken, planted: of them on the IK now, solved: IK solves this frame, released: let go}.
static func update_slope_ik_near(animals: Array, rigs: Dictionary, cam_pos: Vector3, terrain_h: Callable, near_m := SLOPE_NEAR_M, cap := SLOPE_CAP) -> Dictionary:
	var out := {"near": 0, "planted": 0, "solved": 0, "released": 0}
	var pick := select_slope_ik(animals, cam_pos, near_m, cap)
	var ik_on := slope_ik_on() and terrain_h.is_valid()
	var chosen := {}
	for i in pick:
		chosen[i] = true
	out["near"] = pick.size()
	for i in animals.size():
		if not (animals[i] is Dictionary):
			continue
		var A: Dictionary = animals[i]
		var node := A.get("node") as Node3D
		if node == null or not is_instance_valid(node) or not node.is_inside_tree():
			continue
		var take := chosen.has(i)
		# the grass under the near ones
		if take != bool(A.get("slope_near", false)):
			A["slope_near"] = take
			if take:
				node.add_to_group(TRAMPLER_GROUP)
				node.set_meta("k_trample_r", trample_radius(_rig_of(A, rigs), float(A.get("scale", 1.0))))
			else:
				node.remove_from_group(TRAMPLER_GROUP)
		var st: Dictionary = A.get("slope_ik", {})
		var moving := SLOPE_MOVING.has(String(A.get("clip", A.get("state", ""))))
		if take and ik_on and not moving and not bool(A.get("slope_ik_none", false)):
			var p: Vector3 = A.get("pos", node.global_position)
			var yaw := float(A.get("yaw", 0.0))
			if st.is_empty():
				var rigd := _rig_of(A, rigs)
				var sc3 := node.global_transform.basis.get_scale()
				var uneven := absf(sc3.x - sc3.y) > 0.02 * sc3.y or absf(sc3.z - sc3.y) > 0.02 * sc3.y
				if not rigd.is_empty() and rigd.get("aabb") is AABB and not uneven and _stands_on_ground(rigd["aabb"], p, float(A.get("scale", 1.0)), terrain_h):
					st = KratorFaunaAutorig.attach_slope_ik(node, rigd)
				if st.is_empty():
					# no rig, no legs to plant, an uneven scale, or not on the ground (a perch, a ledge): as it was
					A["slope_ik_none"] = true
					continue
				A["slope_ik"] = st
			if not bool(st.get("on", false)):
				st["rest"] = node.global_transform
				(st["ik_node"] as SkeletonModifier3D).active = true
				st["on"] = true
				st["at"] = Vector3(INF, INF, INF)
			if not (st["at"] as Vector3).is_equal_approx(p) or not is_equal_approx(float(st.get("yaw", INF)), yaw):
				KratorFaunaAutorig.update_slope_ik(st, Vector2(p.x, p.z), yaw, terrain_h, float(A.get("scale", 1.0)))
				st["at"] = p
				st["yaw"] = yaw
				out["solved"] = int(out["solved"]) + 1
			out["planted"] = int(out["planted"]) + 1
		elif not st.is_empty() and bool(st.get("on", false)):
			# let go: the modifier off, the body back where the host put it (its own scale, upright)
			(st["ik_node"] as SkeletonModifier3D).active = false
			st["on"] = false
			var rest: Transform3D = st.get("rest", node.global_transform)
			var p2: Vector3 = A.get("pos", rest.origin)
			node.global_transform = Transform3D(Basis(Vector3.UP, float(A.get("yaw", 0.0))).scaled(rest.basis.get_scale()), p2)
			out["released"] = int(out["released"]) + 1
	return out


# whether the host has the animal standing on terrain_h's ground (the IK would pull a perched bird down to it)
static func _stands_on_ground(bb: AABB, p: Vector3, scale_f: float, terrain_h: Callable) -> bool:
	var gy := float(terrain_h.call(p.x, p.z))
	if not is_finite(gy):
		return false
	return absf(p.y - (gy - bb.position.y * scale_f)) <= maxf(0.5, 0.35 * bb.size.y * scale_f)


static func _rig_of(A: Dictionary, rigs: Dictionary) -> Dictionary:
	var r: Variant = A.get("rigd")
	if r is Dictionary:
		return r
	r = rigs.get(String(A.get("kind", "")))
	return r if r is Dictionary else {}


## `#version 450` Vulkan `RenderingDevice` GLSL compute-shader 3D boids flock/school (`gpu_boids.gdshader`)
## with deterministic CPU twin fallback when `--headless`.
class GpuBoidsFlock extends Node3D:
	const COMPUTE_GLSL := """#version 450
layout(local_size_x = 64, local_size_y = 1, local_size_z = 1) in;

struct Boid {
	vec4 pos_phase;
	vec4 vel_bank;
};

layout(set = 0, binding = 0, std430) restrict readonly buffer BoidsIn {
	Boid src[];
};

layout(set = 0, binding = 1, std430) restrict writeonly buffer BoidsOut {
	Boid dst[];
};

layout(push_constant, std430) uniform Params {
	vec4 anchor_rad;
	vec4 dt_cnt;
	vec4 weights;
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
		acc += ((ali / n_cnt) - vel) * 1.85;
		acc += ((coh / n_cnt) - pos) * 0.95;
	}

	vec3 to_c = pos - P.anchor_rad.xyz;
	vec2 xz = to_c.xz;
	float r_xz = max(length(xz), 0.1);
	vec2 tang = vec2(-xz.y, xz.x) / r_xz;
	float rad_err = P.anchor_rad.w - r_xz;
	acc.xz += tang * 3.8 + (xz / r_xz) * (rad_err * 0.75);
	acc.y += (P.anchor_rad.y - pos.y) * 1.15;

	if (pos.y < P.weights.z + 3.0) {
		acc.y += (P.weights.z + 3.0 - pos.y) * 6.0;
	}

	float dt = clamp(P.dt_cnt.x, 0.001, 0.05);
	vec3 new_vel = vel + acc * dt;
	float spd = length(new_vel);
	float clamped_spd = clamp(spd, P.dt_cnt.z, P.dt_cnt.w);
	new_vel = spd > 1e-4 ? (new_vel / spd) * clamped_spd : vec3(0.0, 0.0, P.dt_cnt.z);

	vec3 new_pos = pos + new_vel * dt;
	vec3 right_v = normalize(cross(new_vel, vec3(0.0, 1.0, 0.0)) + vec3(1e-4, 0.0, 0.0));
	float target_bank = clamp(-dot(acc, right_v) * 0.065, -0.78, 0.78);
	float new_bank = mix(bank, target_bank, clamp(dt * 5.0, 0.0, 1.0));
	float climb = clamp(new_vel.y / max(clamped_spd, 1.0), -0.5, 1.0);
	float new_phase = mod(phase + dt * (8.2 + clamped_spd * 0.45 + max(climb, 0.0) * 4.0), 628.31853);

	dst[id].pos_phase = vec4(new_pos, new_phase);
	dst[id].vel_bank = vec4(new_vel, new_bank);
}
"""

	var count: int = 128
	var anchor: Vector3 = Vector3(0.0, 18.0, 0.0)
	var orbit_radius: float = 18.0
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
	var _agent_scale: float = 1.0

	func setup(p_count := 128, p_anchor := Vector3(0.0, 18.0, 0.0), p_radius := 18.0, opts := {}) -> void:
		count = maxi(64, ((p_count + 63) / 64) * 64)
		anchor = p_anchor
		orbit_radius = p_radius
		floor_y = float(opts.get("floor_y", 0.0))
		min_speed = float(opts.get("min_speed", 5.5))
		max_speed = float(opts.get("max_speed", 10.5))
		_agent_scale = float(opts.get("scale", 1.0))

		mat = ShaderMaterial.new()
		mat.shader = BOIDS_SHADER
		var span := maxf(float(opts.get("wing_span_x", 0.58)), 0.18)
		mat.set_shader_parameter("wing_root_x", span * 0.15)
		mat.set_shader_parameter("wing_span_x", span)

		var has_tex := opts.has("albedo_tex") and opts["albedo_tex"] != null
		mat.set_shader_parameter("has_textures", has_tex)
		if has_tex:
			mat.set_shader_parameter("albedo_tex", opts["albedo_tex"])
			if opts.get("normal_tex") != null:
				mat.set_shader_parameter("normal_tex", opts["normal_tex"])
			if opts.get("orm_tex") != null:
				mat.set_shader_parameter("orm_tex", opts["orm_tex"])

		var agent_mesh: ArrayMesh = null
		if opts.get("mesh") is ArrayMesh:
			var src_m := opts["mesh"] as ArrayMesh
			var arr := src_m.surface_get_arrays(0).duplicate()
			arr[Mesh.ARRAY_BONES] = null
			arr[Mesh.ARRAY_WEIGHTS] = null
			agent_mesh = ArrayMesh.new()
			agent_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			agent_mesh.surface_set_material(0, mat)
		else:
			agent_mesh = KratorFaunaLod.build_procedural_bird_mesh(mat, span)

		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = agent_mesh
		mm.instance_count = count

		mmi = MultiMeshInstance3D.new()
		mmi.name = "GpuBoidsMultiMesh"
		mmi.multimesh = mm
		mmi.material_override = mat
		add_child(mmi)

		_cpu_pos.resize(count)
		_cpu_vel.resize(count)
		_cpu_phase.resize(count)
		_cpu_bank.resize(count)
		var init_floats := PackedFloat32Array()
		init_floats.resize(count * 8)

		var base_col: Color = opts.get("color", Color(0.88, 0.78, 0.56, 1.0))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(opts.get("seed", 202612))
		for i in range(count):
			var ang := TAU * float(i) / float(count) + rng.randf_range(-0.18, 0.18)
			var r := orbit_radius * rng.randf_range(0.55, 1.35)
			var p := anchor + Vector3(cos(ang) * r, rng.randf_range(-3.0, 3.5), sin(ang) * r)
			var tang := Vector3(-sin(ang), rng.randf_range(-0.12, 0.12), cos(ang)).normalized() * rng.randf_range(min_speed, max_speed)
			var ph := rng.randf_range(0.0, TAU)
			_cpu_pos[i] = p
			_cpu_vel[i] = tang
			_cpu_phase[i] = ph
			_cpu_bank[i] = 0.0

			var o := i * 8
			init_floats[o] = p.x; init_floats[o + 1] = p.y; init_floats[o + 2] = p.z; init_floats[o + 3] = ph
			init_floats[o + 4] = tang.x; init_floats[o + 5] = tang.y; init_floats[o + 6] = tang.z; init_floats[o + 7] = 0.0

			var ft := rng.randf_range(0.82, 1.18)
			mm.set_instance_color(i, Color(base_col.r * ft, base_col.g * ft, base_col.b * ft, 1.0))

		_init_gpu_pipeline(init_floats.to_byte_array())
		_sync_multimesh_from_cpu()

	func _process(delta: float) -> void:
		step_flock(delta)

	func _init_gpu_pipeline(init_bytes: PackedByteArray) -> void:
		if DisplayServer.get_name() == "headless":
			using_gpu_compute = false
			return
		_rd = RenderingServer.create_local_rendering_device()
		if _rd == null:
			using_gpu_compute = false
			return
		var src := RDShaderSource.new()
		src.language = RenderingDevice.SHADER_LANGUAGE_GLSL
		src.source_compute = COMPUTE_GLSL
		var spirv := _rd.shader_compile_spirv_from_source(src)
		if spirv.compile_error_compute != "":
			push_warning("KratorFaunaLod.GpuBoidsFlock compute compile warning: " + spirv.compile_error_compute)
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
			mat.set_shader_parameter("sim_time", 0.0)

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
			var fl := _rd.buffer_get_data(out_buf).to_float32_array()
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
				_write_instance(mm, i, p, v, ph, bnk)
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
			_write_instance(mm, i, _cpu_pos[i], _cpu_vel[i], _cpu_phase[i], _cpu_bank[i])

	func _write_instance(mm: MultiMesh, i: int, p: Vector3, v: Vector3, ph: float, bnk: float) -> void:
		var fwd := v.normalized() if v.length_squared() > 1e-4 else Vector3.BACK
		var right := Vector3.UP.cross(fwd)
		right = Vector3.RIGHT if right.length_squared() < 1e-5 else right.normalized()
		var up := fwd.cross(right).normalized()
		var b := Basis(right, up, fwd) * Basis.from_euler(Vector3(0.0, 0.0, bnk))
		b = b.scaled(Vector3.ONE * _agent_scale)
		mm.set_instance_transform(i, Transform3D(b, p))
		var glide := clampf((-v.y / maxf(v.length(), 1.0)) * 1.8, 0.0, 0.92)
		mm.set_instance_custom_data(i, Color(ph, 0.72, 1.0, glide))

	func get_boid_position(i: int) -> Vector3:
		return _cpu_pos[i] if i >= 0 and i < _cpu_pos.size() else Vector3.ZERO

	func get_boid_bank(i: int) -> float:
		return _cpu_bank[i] if i >= 0 and i < _cpu_bank.size() else 0.0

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


static func create_boids_flock(parent: Node3D, p_count := 128, p_anchor := Vector3(0.0, 18.0, 0.0), p_radius := 18.0, opts := {}) -> GpuBoidsFlock:
	var flock := GpuBoidsFlock.new()
	flock.name = String(opts.get("name", "GpuBoidsFlock"))
	parent.add_child(flock)
	flock.setup(p_count, p_anchor, p_radius, opts)
	return flock


## Builds a sleek procedural Vulkan CW-wound 3D bird mesh (`+Z` beak, `+-X` articulated wings) when no custom mesh is passed.
static func build_procedural_bird_mesh(mat: Material, wing_span_x := 0.58) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var beak := Vector3(0.0, 0.01, 0.34)
	var breast := Vector3(0.0, -0.05, 0.08)
	var back := Vector3(0.0, 0.055, 0.04)
	var tail := Vector3(0.0, 0.02, -0.32)
	var wr := wing_span_x * 0.14
	for s in [-1.0, 1.0]:
		var sh_top := Vector3(s * wr, 0.035, 0.06)
		var sh_bot := Vector3(s * wr, -0.025, 0.02)
		var elbow := Vector3(s * wing_span_x * 0.54, 0.02, 0.02)
		var tip := Vector3(s * wing_span_x, 0.005, -0.10)
		var trail := Vector3(s * wing_span_x * 0.45, 0.005, -0.14)
		var t_fan := Vector3(s * 0.11, 0.02, -0.36)
		var tris := [
			[beak, back, sh_top, Color.WHITE],
			[sh_top, back, tail, Color.WHITE],
			[beak, sh_bot, breast, Color(0.92, 0.90, 0.86)],
			[breast, sh_bot, tail, Color(0.92, 0.90, 0.86)],
			[sh_top, elbow, trail, Color.WHITE],
			[sh_top, trail, sh_bot, Color.WHITE],
			[elbow, tip, trail, Color(0.75, 0.72, 0.68)],
			[elbow, trail, tip, Color(0.75, 0.72, 0.68)],
			[sh_bot, trail, elbow, Color(0.88, 0.86, 0.82)],
			[tail, back, t_fan, Color(0.82, 0.78, 0.72)],
			[tail, t_fan, back, Color(0.82, 0.78, 0.72)],
		]
		for t in tris:
			var a: Vector3 = t[0]; var b: Vector3 = t[1]; var c: Vector3 = t[2]; var col: Color = t[3]
			if s < 0.0:
				var tmp := b; b = c; c = tmp
			var fn := (c - a).cross(b - a).normalized()
			if fn.length_squared() < 1e-6:
				fn = Vector3.UP
			for p in [a, b, c]:
				st.set_normal(fn)
				st.set_color(col)
				st.set_uv(Vector2(p.x * 0.5 + 0.5, p.z * 0.5 + 0.5))
				st.add_vertex(p)
	return st.commit()
