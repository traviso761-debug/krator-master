extends RefCounted
class_name KCharSpringCloth
## Godot 4.7.2 `SpringBoneSimulator3D` + `SpringBoneCollisionCapsule3D` builder for flowing Krator garments
## (robes, kaftans, skirts, tabards, sashes, capes, pteruges, and Verlet tassels).
## Dynamically sizes pelvis, thigh, and shin `SpringBoneCollisionCapsule3D` nodes from the figure's live
## morphed skeleton joints + `KChar.colliders` radii so striding legs push flowing cloth outward cleanly.

const LEG_COLLIDER_SPECS := [
	{"bone": "LeftUpLeg", "child": "RightUpLeg", "r_fb": 0.076, "inflate": 0.008, "fwd_off": -0.004},
	{"bone": "LeftUpLeg", "child": "LeftLeg", "r_fb": 0.082, "inflate": 0.014, "fwd_off": 0.008},
	{"bone": "RightUpLeg", "child": "RightLeg", "r_fb": 0.082, "inflate": 0.014, "fwd_off": 0.008},
	{"bone": "LeftLeg", "child": "LeftFoot", "r_fb": 0.060, "inflate": 0.012, "fwd_off": 0.004},
	{"bone": "RightLeg", "child": "RightFoot", "r_fb": 0.060, "inflate": 0.012, "fwd_off": 0.004},
]

const FLOWING_PREFIXES := [
	"Skirt_",
	"Cape_",
	"Cloak_",
	"Tabard_",
	"Sash_",
	"Pteruges_",
	"Tassel_",
	"Hem_",
]


static func _collider_radius_for(caps: Array, bone_idx: int, fallback_r: float) -> float:
	for cp_v: Variant in caps:
		var cp: Dictionary = cp_v as Dictionary
		if int(cp.get("a", -1)) == bone_idx:
			var r_val: float = float(cp.get("r", fallback_r))
			if r_val > 0.015:
				return r_val
	return fallback_r


static func describe_colliders(fig: Node) -> Array:
	## Pure data summary of all morphed pelvis/thigh/shin SpringBone collision capsules in figure space.
	var out: Array = []
	var sk_v: Variant = fig.get("skeleton")
	if sk_v == null:
		return out
	var sk: Skeleton3D = sk_v as Skeleton3D
	var caps_v: Variant = fig.get("_caps")
	var caps: Array = caps_v as Array if caps_v is Array else []
	var fig_scale: float = float(fig.get("size")) if fig.get("size") != null else 1.0

	for spec_v: Variant in LEG_COLLIDER_SPECS:
		var spec: Dictionary = spec_v as Dictionary
		var b_name: String = String(spec["bone"])
		var c_name: String = String(spec["child"])
		var bi: int = sk.find_bone(b_name)
		var ci: int = sk.find_bone(c_name)
		if bi < 0 or ci < 0:
			continue
		var a_pos: Vector3 = sk.get_bone_global_pose(bi).origin + Vector3(0.0, 0.0, float(spec["fwd_off"]))
		var b_pos: Vector3 = sk.get_bone_global_pose(ci).origin + Vector3(0.0, 0.0, float(spec["fwd_off"]))
		var r_rad: float = _collider_radius_for(caps, bi, float(spec["r_fb"])) + float(spec["inflate"])
		var seg_h: float = maxf(a_pos.distance_to(b_pos) + 2.0 * r_rad, r_rad * 2.2)
		out.append({
			"bone": b_name,
			"child": c_name,
			"a": a_pos * fig_scale,
			"b": b_pos * fig_scale,
			"radius": r_rad * fig_scale,
			"height": seg_h * fig_scale,
		})
	return out


static func _discover_chain_pairs(sk: Skeleton3D, extra_roots: PackedStringArray) -> Array:
	## Discover `(root_bone_name, end_bone_name)` chains on `sk` matching flowing cloth prefixes.
	var pairs: Array = []
	var n_bones: int = sk.get_bone_count()
	var child_map: Dictionary = {}
	for bi: int in range(n_bones):
		var pi: int = sk.get_bone_parent(bi)
		if pi >= 0:
			if not child_map.has(pi):
				child_map[pi] = []
			(child_map[pi] as Array).append(bi)

	var prefixes: Array = FLOWING_PREFIXES.duplicate()
	for er: String in extra_roots:
		if er != "" and not prefixes.has(er):
			prefixes.append(er)

	for bi: int in range(n_bones):
		var nm: String = sk.get_bone_name(bi)
		var matched := false
		for pf_v: Variant in prefixes:
			if nm.begins_with(String(pf_v)):
				matched = true
				break
		if not matched:
			continue
		# Only start at a chain root whose parent does NOT share a flowing prefix
		var pi: int = sk.get_bone_parent(bi)
		if pi >= 0:
			var pnm: String = sk.get_bone_name(pi)
			var parent_flowing := false
			for pf_v: Variant in prefixes:
				if pnm.begins_with(String(pf_v)):
					parent_flowing = true
					break
			if parent_flowing:
				continue
		# Walk down primary linear chain to leaf bone
		var cur: int = bi
		while child_map.has(cur) and (child_map[cur] as Array).size() > 0:
			cur = int((child_map[cur] as Array)[0])
		pairs.append({"root": nm, "end": sk.get_bone_name(cur), "root_idx": bi, "end_idx": cur})
	return pairs


static func build(
	fig: Node,
	stiffness: float = 0.72,
	drag: float = 0.28,
	gravity_amount: float = 0.32,
	extra_roots: PackedStringArray = PackedStringArray()
) -> SpringBoneSimulator3D:
	## Attach or refresh `SpringBoneSimulator3D` + 5 morphed pelvis/thigh/shin `SpringBoneCollisionCapsule3D`
	## colliders onto `fig.skeleton`. Safe to call on any `KCharFigure` (even with 0 cloth bones, colliders register cleanly).
	var sk_v: Variant = fig.get("skeleton")
	if sk_v == null:
		return null
	var sk: Skeleton3D = sk_v as Skeleton3D
	for ch: Node in sk.get_children():
		if (ch is SpringBoneSimulator3D and ch.name == "KSpringClothSim") or ch.name.begins_with("KSpringCol_"):
			sk.remove_child(ch)
			ch.queue_free()

	var sim := SpringBoneSimulator3D.new()
	sim.name = "KSpringClothSim"
	sk.add_child(sim)

	var caps_v: Variant = fig.get("_caps")
	var caps: Array = caps_v as Array if caps_v is Array else []
	var col_paths: Array[NodePath] = []

	for spec_v: Variant in LEG_COLLIDER_SPECS:
		var spec: Dictionary = spec_v as Dictionary
		var b_name: String = String(spec["bone"])
		var c_name: String = String(spec["child"])
		var bi: int = sk.find_bone(b_name)
		var ci: int = sk.find_bone(c_name)
		if bi < 0 or ci < 0:
			continue
		var a_xf: Transform3D = sk.get_bone_global_rest(bi)
		var b_pos: Vector3 = sk.get_bone_global_rest(ci).origin
		var local_end: Vector3 = a_xf.affine_inverse() * b_pos
		var local_fwd: Vector3 = a_xf.basis.inverse() * Vector3(0.0, 0.0, float(spec["fwd_off"]))
		var r_rad: float = _collider_radius_for(caps, bi, float(spec["r_fb"])) + float(spec["inflate"])
		var seg_h: float = maxf(local_end.length() + 2.0 * r_rad, r_rad * 2.2)

		var att := BoneAttachment3D.new()
		att.name = "KSpringCol_" + b_name
		att.bone_name = b_name
		sk.add_child(att)

		var col := SpringBoneCollisionCapsule3D.new()
		col.name = "Capsule_" + b_name
		col.radius = r_rad
		col.height = seg_h
		col.inside = false
		col.position = local_end * 0.5 + local_fwd
		if local_end.length() > 1e-4:
			var y_axis: Vector3 = local_end.normalized()
			var ref_v: Vector3 = Vector3.FORWARD if absf(y_axis.dot(Vector3.FORWARD)) < 0.92 else Vector3.RIGHT
			var x_axis: Vector3 = ref_v.cross(y_axis).normalized()
			var z_axis: Vector3 = x_axis.cross(y_axis).normalized()
			col.basis = Basis(x_axis, y_axis, z_axis)
		att.add_child(col)
		col_paths.append(sim.get_path_to(col))

	var chains: Array = _discover_chain_pairs(sk, extra_roots)
	sim.setting_count = chains.size()
	for idx: int in range(chains.size()):
		var ch_info: Dictionary = chains[idx] as Dictionary
		sim.set_root_bone_name(idx, String(ch_info["root"]))
		sim.set_end_bone_name(idx, String(ch_info["end"]))
		sim.set_extend_end_bone(idx, true)
		sim.set_end_bone_length(idx, 0.08)
		sim.set_stiffness(idx, stiffness)
		sim.set_drag(idx, drag)
		sim.set_gravity(idx, gravity_amount)
		sim.set_gravity_direction(idx, Vector3.DOWN)
		sim.set_individual_config(idx, false)
		sim.set_collision_count(idx, col_paths.size())
		for ci_p: int in range(col_paths.size()):
			sim.set_collision_path(idx, ci_p, col_paths[ci_p])

	return sim
