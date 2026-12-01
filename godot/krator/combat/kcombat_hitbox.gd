# KCombatHitbox: Bone-attached weapon/unarmed strike hitbox & 7-zone hurtbox Area3D helper.
# Driven by KCombatBrain ACTIVE frames or AnimationPlayer method tracks via enable_window() / disable_window().
class_name KCombatHitbox
extends Area3D

enum Role { HITBOX, HURTBOX }

const ZONE_BONE_CANDIDATES := {
	"head": ["Head", "Neck"],
	"chest": ["Spine2", "Spine1", "UpperChest", "Chest"],
	"stomach": ["Spine", "Hips"],
	"left_arm": ["LeftForeArm", "LeftArm", "LeftHand"],
	"right_arm": ["RightForeArm", "RightArm", "RightHand"],
	"left_leg": ["LeftLeg", "LeftUpLeg", "LeftFoot"],
	"right_leg": ["RightLeg", "RightUpLeg", "RightFoot"],
}

const ZONE_RADII := {
	"head": Vector2(0.13, 0.24),
	"chest": Vector2(0.18, 0.34),
	"stomach": Vector2(0.16, 0.28),
	"left_arm": Vector2(0.08, 0.34),
	"right_arm": Vector2(0.08, 0.34),
	"left_leg": Vector2(0.10, 0.44),
	"right_leg": Vector2(0.10, 0.44),
}

## each zone as the joints it runs along and how thick it is, for finding what a look is on (zone_on_ray). A joint the
## skeleton lacks is left out; `up` lengthens the last joint along its own Y (the skull over the head joint)
const ZONE_LIMBS := {
	"head": {"joints": ["Neck", "Head"], "r": 0.125, "up": 0.17},
	"chest": {"joints": ["Spine1", "Spine2", "Neck"], "r": 0.185},
	"stomach": {"joints": ["Hips", "Spine", "Spine1"], "r": 0.175},
	"left_arm": {"joints": ["LeftArm", "LeftForeArm", "LeftHand"], "r": 0.075},
	"right_arm": {"joints": ["RightArm", "RightForeArm", "RightHand"], "r": 0.075},
	"left_leg": {"joints": ["LeftUpLeg", "LeftLeg", "LeftFoot"], "r": 0.105},
	"right_leg": {"joints": ["RightUpLeg", "RightLeg", "RightFoot"], "r": 0.105},
}


## the zone of a posed skeleton that a ray (world; `d` unit) is on: {zone, s (metres along the ray), miss (metres off
## the limb's axis)}, {} if it is on none. Of the limbs it passes through, the one it passes most squarely through
## (nearest its axis, for its thickness): a guard held up before the face does not take every look meant for the head.
## `slack` widens every limb (a crosshair is forgiving)
static func zone_on_ray(skeleton: Skeleton3D, o: Vector3, d: Vector3, slack: float = 0.03) -> Dictionary:
	if skeleton == null:
		return {}
	var best := {}
	var xf := skeleton.global_transform if skeleton.is_inside_tree() else skeleton.transform
	for z: String in ZONE_LIMBS:
		var spec: Dictionary = ZONE_LIMBS[z]
		var pts: Array = []
		var last := -1
		for jn: String in spec["joints"]:
			var bi := skeleton.find_bone(jn)
			if bi >= 0:
				pts.append(xf * skeleton.get_bone_global_pose(bi).origin)
				last = bi
		if spec.has("up") and last >= 0:
			pts.append(xf * (skeleton.get_bone_global_pose(last) * Vector3(0.0, float(spec["up"]), 0.0)))
		for i in range(pts.size() - 1):
			var hit := _ray_segment(o, d, pts[i] as Vector3, pts[i + 1] as Vector3)
			var off := float(hit[0]) / (float(spec["r"]) + slack)
			if off <= 1.0 and float(hit[1]) > 0.0 and (best.is_empty() or off < float(best["off"])):
				best = {"zone": z, "s": float(hit[1]), "miss": float(hit[0]), "off": off}
	return best


## the nearest approach of a ray to a segment: [distance, how far along the ray]
static func _ray_segment(o: Vector3, d: Vector3, a: Vector3, b: Vector3) -> Array:
	var v := b - a
	var w := o - a
	var vv := v.dot(v)
	var dv := d.dot(v)
	var den := vv - dv * dv
	var t := 0.0
	if vv > 1e-9:
		t = clampf((w.dot(v) - d.dot(w) * dv) / den, 0.0, 1.0) if absf(den) > 1e-9 else 0.5
	var p := a + v * t
	var s := maxf(0.0, (p - o).dot(d))
	# (the point on the segment nearest to that point of the ray, once more: the clamp moved it)
	if vv > 1e-9:
		t = clampf(((o + d * s) - a).dot(v) / vv, 0.0, 1.0)
		p = a + v * t
		s = maxf(0.0, (p - o).dot(d))
	return [((o + d * s) - p).length(), s]


signal strike_overlapped(defender_fighter: Node, hit_zone: String, hitbox: KCombatHitbox)
signal window_toggled(is_active: bool, zone_hint: String)

@export var role: Role = Role.HITBOX
@export var zone: String = "chest"
var zone_hint: String = "chest"
var active_window: bool = false
var owner_fighter: Node = null
var _already_hit: Dictionary = {}


func _init(p_role: Role = Role.HITBOX, p_zone: String = "chest", p_owner: Node = null) -> void:
	role = p_role
	zone = p_zone
	zone_hint = p_zone
	owner_fighter = p_owner
	monitorable = (role == Role.HURTBOX)
	monitoring = false
	area_entered.connect(_on_area_entered)


func ensure_capsule_shape(radius: float = 0.10, height: float = 0.36, local_offset: Vector3 = Vector3.ZERO) -> CollisionShape3D:
	for ch in get_children():
		if ch is CollisionShape3D:
			return ch
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = maxf(0.02, radius)
	cap.height = maxf(cap.radius * 2.0, height)
	cs.shape = cap
	cs.position = local_offset
	add_child(cs)
	return cs


func enable_window(p_zone_hint: String = "chest") -> void:
	if role != Role.HITBOX:
		return
	zone_hint = p_zone_hint if p_zone_hint != "" else "chest"
	_already_hit.clear()
	active_window = true
	monitoring = true
	window_toggled.emit(true, zone_hint)


func disable_window() -> void:
	if role != Role.HITBOX:
		return
	active_window = false
	monitoring = false
	_already_hit.clear()
	window_toggled.emit(false, zone_hint)


func register_manual_overlap(other_hurtbox: KCombatHitbox) -> bool:
	if not active_window or role != Role.HITBOX or other_hurtbox == null:
		return false
	return _try_emit_hit(other_hurtbox)


func _on_area_entered(other: Area3D) -> void:
	if not active_window or role != Role.HITBOX:
		return
	if other is KCombatHitbox:
		_try_emit_hit(other as KCombatHitbox)


func _try_emit_hit(hurt: KCombatHitbox) -> bool:
	if hurt.role != Role.HURTBOX:
		return false
	if hurt.owner_fighter != null and hurt.owner_fighter == owner_fighter:
		return false
	var target_key: Variant = hurt.owner_fighter if hurt.owner_fighter != null else hurt
	if _already_hit.has(target_key):
		return false
	_already_hit[target_key] = true
	var resolved_zone := hurt.zone if hurt.zone != "" else zone_hint
	strike_overlapped.emit(hurt.owner_fighter, resolved_zone, self)
	return true


static func attach_weapon_hitbox(skeleton: Skeleton3D, owner_node: Node, bone_name: String = "RightHand", radius: float = 0.11, length: float = 0.55) -> KCombatHitbox:
	var hb := KCombatHitbox.new(Role.HITBOX, "chest", owner_node)
	hb.name = "Hitbox_" + bone_name
	hb.ensure_capsule_shape(radius, length, Vector3(0.0, length * 0.35, 0.0))
	if skeleton != null:
		var b_idx := skeleton.find_bone(bone_name)
		if b_idx >= 0:
			var att := BoneAttachment3D.new()
			att.name = "HitAttach_" + bone_name
			skeleton.add_child(att)
			att.bone_idx = b_idx
			att.add_child(hb)
			return hb
		skeleton.add_child(hb)
	elif owner_node != null:
		owner_node.add_child(hb)
	return hb


static func attach_7zone_hurtboxes(skeleton: Skeleton3D, owner_node: Node) -> Dictionary:
	var zones := {}
	for z in KCombatStats.LIMBS:
		var dims: Vector2 = ZONE_RADII.get(z, Vector2(0.12, 0.30))
		var hurt := KCombatHitbox.new(Role.HURTBOX, z, owner_node)
		hurt.name = "Hurtbox_" + z
		hurt.ensure_capsule_shape(dims.x, dims.y)
		var placed := false
		if skeleton != null:
			for cand in ZONE_BONE_CANDIDATES.get(z, []):
				var b_idx := skeleton.find_bone(cand)
				if b_idx >= 0:
					var att := BoneAttachment3D.new()
					att.name = "HurtAttach_" + z
					skeleton.add_child(att)
					att.bone_idx = b_idx
					att.add_child(hurt)
					placed = true
					break
			if not placed:
				skeleton.add_child(hurt)
		elif owner_node != null:
			owner_node.add_child(hurt)
		zones[z] = hurt
	return zones
