# KAudioRoomZone: a room for the ear. An Area3D whose shapes mark a hall, a vault, a cave or a street; while the
# listener stands inside, KAudioHost routes sfx and voice through that kind's reverb bus (KAudioBuses.set_room).
# The host finds zones by their group ("kaudio_room_zone") and tests the listener's position against the shapes itself
# (a camera is not a physics body, so the area's own overlap signals would never fire for it). Where zones nest, the
# higher `priority` wins, then the smaller one.
#   var z := KAudioRoomZone.make("vault", Vector3(12, 6, 20))      a box zone; add it where the room is
# The interiors already know their rooms (kit_lighting's indoor split): a builder adds one zone per room it makes.
extends Area3D

const GROUP := &"kaudio_room_zone"
const KINDS := ["hall", "vault", "cave", "street"]

@export var kind := "hall"
@export var zone_priority := 0


func _init() -> void:
	monitoring = false
	monitorable = false
	collision_layer = 0
	collision_mask = 0


func _enter_tree() -> void:
	add_to_group(GROUP)


static func make(p_kind: String, size: Vector3, p_priority: int = 0) -> Area3D:
	var z: Area3D = load("res://krator/audio/kaudio_room_zone.gd").new()
	z.set("kind", p_kind)
	z.set("zone_priority", p_priority)
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	cs.shape = box
	z.add_child(cs)
	return z


## whether a world point is inside any of the zone's shapes (box, sphere, cylinder, capsule; others by their AABB)
func contains(world: Vector3) -> bool:
	for c: Node in get_children():
		var cs := c as CollisionShape3D
		if cs == null or cs.shape == null or cs.disabled:
			continue
		var xf := (global_transform * cs.transform) if is_inside_tree() else (transform * cs.transform)
		var p := xf.affine_inverse() * world
		var sh := cs.shape
		if sh is BoxShape3D:
			var h := (sh as BoxShape3D).size * 0.5
			if absf(p.x) <= h.x and absf(p.y) <= h.y and absf(p.z) <= h.z:
				return true
		elif sh is SphereShape3D:
			if p.length() <= (sh as SphereShape3D).radius:
				return true
		elif sh is CylinderShape3D:
			var cy := sh as CylinderShape3D
			if absf(p.y) <= cy.height * 0.5 and Vector2(p.x, p.z).length() <= cy.radius:
				return true
		elif sh is CapsuleShape3D:
			var ca := sh as CapsuleShape3D
			var hh := maxf(0.0, ca.height * 0.5 - ca.radius)
			if (p - Vector3(0.0, clampf(p.y, -hh, hh), 0.0)).length() <= ca.radius:
				return true
		else:
			var dbg := sh.get_debug_mesh()
			if dbg != null and dbg.get_aabb().has_point(p):
				return true
	return false


## a rough size, to break ties between nested zones
func volume() -> float:
	var v := 0.0
	for c: Node in get_children():
		var cs := c as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		var sh := cs.shape
		if sh is BoxShape3D:
			var s := (sh as BoxShape3D).size
			v += s.x * s.y * s.z
		elif sh is SphereShape3D:
			v += 4.19 * pow((sh as SphereShape3D).radius, 3.0)
		elif sh is CylinderShape3D:
			v += PI * pow((sh as CylinderShape3D).radius, 2.0) * (sh as CylinderShape3D).height
		else:
			v += 1000.0
	return v
