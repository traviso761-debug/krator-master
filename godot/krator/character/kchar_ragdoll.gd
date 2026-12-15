extends RefCounted
class_name KCharRagdoll
## Clean-room morphed `PhysicalBoneSimulator3D` + `PhysicalBone3D` ragdoll & combat hit-capsule builder for `KCharFigure`.
## Sizes every `CapsuleShape3D` and joint offset directly from the figure's live morphed `skeleton.json` joints and
## `KChar.colliders` limb radii so short, tall, heavy, muscular, and Giant characters receive build-accurate physics capsules.

const LIMB_SPECS := [
	{"bone": "Hips", "child": "Spine1", "kind": "cone", "swing": 18.0, "twist": 14.0, "mass": 14.0, "r_fb": 0.125, "fwd_off": 0.018},
	{"bone": "Spine1", "child": "Neck", "kind": "cone", "swing": 22.0, "twist": 18.0, "mass": 16.0, "r_fb": 0.132, "fwd_off": 0.018},
	{"bone": "Head", "child": "", "kind": "cone", "swing": 28.0, "twist": 32.0, "mass": 4.8, "r_fb": 0.096, "len_fb": 0.21, "fwd_off": 0.041},
	{"bone": "LeftArm", "child": "LeftForeArm", "kind": "cone", "swing": 78.0, "twist": 42.0, "mass": 3.2, "r_fb": 0.052},
	{"bone": "RightArm", "child": "RightForeArm", "kind": "cone", "swing": 78.0, "twist": 42.0, "mass": 3.2, "r_fb": 0.052},
	{"bone": "LeftForeArm", "child": "LeftHand", "kind": "hinge", "lo": 5.0, "hi": 138.0, "mass": 2.1, "r_fb": 0.042},
	{"bone": "RightForeArm", "child": "RightHand", "kind": "hinge", "lo": 5.0, "hi": 138.0, "mass": 2.1, "r_fb": 0.042},
	{"bone": "LeftHand", "child": "LeftHandMiddle1", "kind": "cone", "swing": 38.0, "twist": 28.0, "mass": 0.8, "r_fb": 0.036, "len_fb": 0.11},
	{"bone": "RightHand", "child": "RightHandMiddle1", "kind": "cone", "swing": 38.0, "twist": 28.0, "mass": 0.8, "r_fb": 0.036, "len_fb": 0.11},
	{"bone": "LeftUpLeg", "child": "LeftLeg", "kind": "cone", "swing": 52.0, "twist": 28.0, "mass": 8.5, "r_fb": 0.076},
	{"bone": "RightUpLeg", "child": "RightLeg", "kind": "cone", "swing": 52.0, "twist": 28.0, "mass": 8.5, "r_fb": 0.076},
	{"bone": "LeftLeg", "child": "LeftFoot", "kind": "hinge", "lo": 4.0, "hi": 132.0, "mass": 5.2, "r_fb": 0.056},
	{"bone": "RightLeg", "child": "RightFoot", "kind": "hinge", "lo": 4.0, "hi": 132.0, "mass": 5.2, "r_fb": 0.056},
	{"bone": "LeftFoot", "child": "LeftToeBase", "kind": "cone", "swing": 24.0, "twist": 16.0, "mass": 1.4, "r_fb": 0.044, "len_fb": 0.15},
	{"bone": "RightFoot", "child": "RightToeBase", "kind": "cone", "swing": 24.0, "twist": 16.0, "mass": 1.4, "r_fb": 0.044, "len_fb": 0.15},
]


static func _collider_radius_for(caps: Array, sk: Skeleton3D, bone_idx: int, fallback_r: float) -> float:
	for cp_v: Variant in caps:
		var cp: Dictionary = cp_v as Dictionary
		if int(cp.get("a", -1)) == bone_idx:
			var r_val: float = float(cp.get("r", fallback_r))
			if r_val > 0.015:
				return r_val
	return fallback_r


static func describe_capsules(fig: Node) -> Array:
	## Pure data summary of all morphed limb capsules in skeleton space (used by tests & debug visualizers).
	var out: Array = []
	var sk_v: Variant = fig.get("skeleton")
	if sk_v == null:
		return out
	var sk: Skeleton3D = sk_v as Skeleton3D
	var caps_v: Variant = fig.get("_caps")
	var caps: Array = caps_v as Array if caps_v is Array else []
	var fig_scale: float = float(fig.get("size")) if fig.get("size") != null else 1.0

	for spec_v: Variant in LIMB_SPECS:
		var spec: Dictionary = spec_v as Dictionary
		var b_name: String = String(spec["bone"])
		var bi: int = sk.find_bone(b_name)
		if bi < 0:
			continue
		var a_xf: Transform3D = sk.get_bone_global_pose(bi)
		var fwd_off: float = float(spec.get("fwd_off", 0.0))
		var v_fwd: Vector3 = Vector3(0.0, 0.0, fwd_off)
		var p_a: Vector3 = a_xf.origin + v_fwd
		var c_name: String = String(spec["child"])
		var ci: int = sk.find_bone(c_name) if c_name != "" else -1
		var p_b: Vector3
		if ci >= 0:
			p_b = sk.get_bone_global_pose(ci).origin + v_fwd
		else:
			var len_fb: float = float(spec.get("len_fb", 0.16))
			p_b = p_a + (a_xf.basis * Vector3(0.0, len_fb, 0.0))
		var r_rad: float = _collider_radius_for(caps, sk, bi, float(spec["r_fb"]))
		var seg_len: float = maxf(p_a.distance_to(p_b), r_rad * 2.05)
		out.append({
			"bone": b_name,
			"bone_idx": bi,
			"a": p_a * fig_scale,
			"b": p_b * fig_scale,
			"radius": r_rad * fig_scale,
			"height": seg_len * fig_scale,
			"kind": String(spec["kind"]),
			"mass": float(spec["mass"]) * (fig_scale * fig_scale * fig_scale),
		})
	return out


static func build(fig: Node, collision_layer: int = 1, collision_mask: int = 1) -> PhysicalBoneSimulator3D:
	## Build or replace a `PhysicalBoneSimulator3D` child on `fig.skeleton` fitted to the figure's active morphs.
	var sk_v: Variant = fig.get("skeleton")
	if sk_v == null:
		return null
	var sk: Skeleton3D = sk_v as Skeleton3D
	for ch: Node in sk.get_children():
		if ch is PhysicalBoneSimulator3D and ch.name == "KRagdollSim":
			sk.remove_child(ch)
			ch.queue_free()

	var sim := PhysicalBoneSimulator3D.new()
	sim.name = "KRagdollSim"
	sk.add_child(sim)

	var caps_v: Variant = fig.get("_caps")
	var caps: Array = caps_v as Array if caps_v is Array else []

	for spec_v: Variant in LIMB_SPECS:
		var spec: Dictionary = spec_v as Dictionary
		var b_name: String = String(spec["bone"])
		var bi: int = sk.find_bone(b_name)
		if bi < 0:
			continue
		var a_xf: Transform3D = sk.get_bone_global_rest(bi)
		var fwd_off: float = float(spec.get("fwd_off", 0.0))
		var c_name: String = String(spec["child"])
		var ci: int = sk.find_bone(c_name) if c_name != "" else -1
		var p_b: Vector3 = sk.get_bone_global_rest(ci).origin if ci >= 0 else (a_xf.origin + a_xf.basis * Vector3(0.0, float(spec.get("len_fb", 0.16)), 0.0))
		var inv_xf: Transform3D = a_xf.affine_inverse()
		var local_end: Vector3 = inv_xf * p_b
		var local_fwd: Vector3 = a_xf.basis.inverse() * Vector3(0.0, 0.0, fwd_off)
		var r_rad: float = _collider_radius_for(caps, sk, bi, float(spec["r_fb"]))
		var seg_len: float = maxf(local_end.length(), r_rad * 2.05)

		var pb := PhysicalBone3D.new()
		pb.name = "PB_" + b_name
		pb.bone_name = b_name
		pb.mass = float(spec["mass"])
		pb.collision_layer = collision_layer
		pb.collision_mask = collision_mask
		pb.linear_damp = 0.45
		pb.angular_damp = 1.25

		var dir_local: Vector3 = local_end.normalized() if local_end.length() > 1e-5 else Vector3.UP
		var rot_q := Quaternion(Vector3.UP, dir_local)
		var body_off := Transform3D(Basis(rot_q), local_end * 0.5 + local_fwd)
		pb.body_offset = body_off

		var col := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = r_rad
		shape.height = seg_len
		col.shape = shape
		pb.add_child(col)

		var j_kind: String = String(spec["kind"])
		if j_kind == "hinge":
			pb.joint_type = PhysicalBone3D.JOINT_TYPE_HINGE
			pb.set("joint_constraints/angular_limit_enabled", true)
			pb.set("joint_constraints/angular_limit_lower", float(spec.get("lo", 5.0)))
			pb.set("joint_constraints/angular_limit_upper", float(spec.get("hi", 135.0)))
		else:
			pb.joint_type = PhysicalBone3D.JOINT_TYPE_CONE
			pb.set("joint_constraints/swing_span", float(spec.get("swing", 35.0)))
			pb.set("joint_constraints/twist_span", float(spec.get("twist", 25.0)))

		sim.add_child(pb)
	return sim
