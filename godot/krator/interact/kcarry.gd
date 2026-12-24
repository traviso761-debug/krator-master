## CARRY AND THROW (2026-12-17): a loose body (a RigidBody3D: a crate, a jar, a stone) picked up in the hands, held before
## the carrier as it walks, set down or thrown. What can be lifted is KInventory's rule (lift_cap_kg: 63 kg at strength 15);
## a thing over a third of that takes both hands and cannot be thrown far. A throw puts the carrier's strength into the
## body (40 J + 6 J a point of strength) as speed along the aim, no faster than 18 m/s.
##   var C := KCarry.new(); if C.can_pick(body, inv.strength)["ok"]: C.grab(body)
##   each physics frame: C.hold(hold_point_global, dt)     then C.throw(aim) or C.drop()
## The body stays a physics body while held (it is driven toward the hold point by its velocity, not parented), so it
## knocks against walls and does not pass through them. The idea is Cogito's carryable component (MIT, (c) 2023 Phazorknight;
## THIRD_PARTY_NOTICES.md); no code of it is here.
class_name KCarry
extends RefCounted

const KInventory := preload("res://krator/items/kinventory.gd")
const THROW_J_BASE := 40.0
const THROW_J_PER := 6.0
const THROW_MAX := 18.0
const FOLLOW := 14.0          # 1/s: how hard the body is pulled to the hold point
const MAX_GAP := 2.2          # m: past this from the hold point it is let go (caught on something)

var body: RigidBody3D = null
var strength := 15.0
var _gravity := 0.0
var _damp := 0.0


## {ok, two_hands, why}: whether a carrier of this strength can pick the body up
static func can_pick(b: RigidBody3D, p_strength: float) -> Dictionary:
	if b == null:
		return {"ok": false, "two_hands": false, "why": "nothing"}
	var cap := KInventory.lift_cap_kg(p_strength)
	if b.mass > cap:
		return {"ok": false, "two_hands": true, "why": "too heavy (%.0f kg; lifts %.0f)" % [b.mass, cap]}
	return {"ok": true, "two_hands": b.mass > cap / 3.0, "why": ""}


## the speed a throw gives a body of this mass
static func throw_speed(mass_kg: float, p_strength: float) -> float:
	var e := THROW_J_BASE + THROW_J_PER * clampf(p_strength, 0.0, 100.0)
	return minf(THROW_MAX, sqrt(2.0 * e / maxf(mass_kg, 0.05)))


func grab(b: RigidBody3D, p_strength: float = 15.0) -> bool:
	if body != null or not can_pick(b, p_strength)["ok"]:
		return false
	body = b
	strength = p_strength
	_gravity = b.gravity_scale
	_damp = b.angular_damp
	b.gravity_scale = 0.0
	b.angular_damp = 8.0
	b.sleeping = false
	return true


func holding() -> bool:
	return body != null and is_instance_valid(body)


## drive the body toward the hold point; false when it was let go (caught too far behind)
func hold(at: Vector3, dt: float) -> bool:
	if not holding():
		body = null
		return false
	var gap := at - body.global_position
	if gap.length() > MAX_GAP:
		drop()
		return false
	body.linear_velocity = gap * FOLLOW
	return true


func drop() -> void:
	if holding():
		body.gravity_scale = _gravity
		body.angular_damp = _damp
	body = null


## throw along `aim` (any length); the speed the throw gave it
func throw(aim: Vector3) -> float:
	if not holding():
		return 0.0
	var b := body
	var v := throw_speed(b.mass, strength)
	drop()
	b.linear_velocity = aim.normalized() * v
	return v
