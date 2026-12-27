## CAMERA FEEL (2026-12-22): one trauma-based shake and a velocity look-ahead for the play cameras. Trauma (0..1) is added
## by events and decays; the shake is trauma squared, driven by smooth noise, as a small rotation and a smaller offset.
## The maths is pure static functions (tests/feel/feel_gap_test.gd); the state is one static trauma any system can feed
## without knowing the camera.
##   KCamFeel.add_trauma(0.6, blast_pos, 40.0)        # a blast, a collapse, thunder, a giant's footfall (global position)
##   KCamFeel.add_trauma(0.3)                         # no place: felt in full wherever the camera is
## a camera owner, each frame after it has placed its camera:
##   cam.position -= _shake_off                       # (first, before its own follow code: take last frame's offset out)
##   _shake_off = KCamFeel.apply(cam, dt)             # decays the trauma, rotates and offsets the camera, returns the offset
## and for a chase camera's target:
##   _lead = KCamFeel.lead_step(_lead, velocity, dt)  # pivot + _lead: the camera looks a little ahead of the motion
## KCamFeel.shake_scale (the player's setting, KInput "shake_scale") scales it all; 0 is no shake at all.
class_name KCamFeel
extends RefCounted

const KEase := preload("res://krator/feel/kease.gd")

const DECAY := 1.3              # trauma lost a second
const MAX_YAW := 0.030          # radians at trauma 1
const MAX_PITCH := 0.030
const MAX_ROLL := 0.045
const MAX_OFFSET := 0.10        # metres at trauma 1 (each axis)
const FREQ := 17.0              # noise samples a second
const LEAD_GAIN := 0.14         # seconds of velocity the chase target leads by
const LEAD_MAX := 1.2           # metres, at most
const LEAD_RATE := 5.0          # how fast the lead follows a change (1/s)

static var shake_scale := 1.0   # accessibility: 0 = off
static var trauma := 0.0
static var _listener := Vector3.ZERO
static var _has_listener := false
static var _clock := 0.0


# ---- the pure maths ----

static func _hash(n: float) -> float:
	var s := sin(n * 127.1 + 311.7) * 43758.5453
	return s - floorf(s)


## smooth value noise in -1..1 (C1: smoothstep between hashed lattice values); the channel picks an independent stream
static func noise(t: float, channel: int) -> float:
	var x := t + float(channel) * 57.31
	var i := floorf(x)
	var f := x - i
	var u := f * f * (3.0 - 2.0 * f)
	return lerpf(_hash(i), _hash(i + 1.0), u) * 2.0 - 1.0


static func decay(tr: float, dt: float) -> float:
	return clampf(tr - DECAY * maxf(dt, 0.0), 0.0, 1.0)


## how much of an event at `dist` metres with reach `radius` the camera feels: 1 at the centre, 0 at the radius and beyond
## (a radius of 0 or less: felt in full everywhere)
static func falloff(dist: float, radius: float) -> float:
	if radius <= 0.0:
		return 1.0
	var k := clampf(1.0 - dist / radius, 0.0, 1.0)
	return k * k


## the shake at this trauma and time: {"rot": Vector3(pitch, yaw, roll) radians, "off": Vector3 metres (camera space)}.
## Zero at trauma 0 or scale 0; never beyond the MAX_ constants times the scale.
static func shake(tr: float, t: float, scale: float = 1.0) -> Dictionary:
	var k := clampf(tr, 0.0, 1.0)
	var s := k * k * maxf(scale, 0.0)
	if s <= 0.0:
		return {"rot": Vector3.ZERO, "off": Vector3.ZERO}
	var p := t * FREQ
	return {
		"rot": Vector3(MAX_PITCH * noise(p, 0), MAX_YAW * noise(p, 1), MAX_ROLL * noise(p, 2)) * s,
		"off": Vector3(MAX_OFFSET * noise(p, 3), MAX_OFFSET * noise(p, 4), 0.0) * s,
	}


## where a chase camera's target should lead to: the horizontal velocity times the gain, never longer than max_m
static func look_ahead(vel: Vector3, gain: float = LEAD_GAIN, max_m: float = LEAD_MAX) -> Vector3:
	var h := Vector3(vel.x, 0.0, vel.z) * gain
	var l := h.length()
	if l > max_m and l > 0.0:
		h = h / l * max_m
	return h


## the lead eased toward look_ahead(vel) (frame-rate independent); bounded by LEAD_MAX like its target
static func lead_step(lead: Vector3, vel: Vector3, dt: float) -> Vector3:
	return KEase.damp_v3(lead, look_ahead(vel), LEAD_RATE, dt)


# ---- the shared trauma ----

## where the play camera is (global); apply() sets it, so add_trauma can weigh an event by its distance
static func set_listener(world_pos: Vector3) -> void:
	_listener = world_pos
	_has_listener = true


## an event shakes the camera: amount 0..1 at its centre, falling to nothing `radius` metres from world_pos (global).
## With no world_pos, no radius or no camera known yet, it is felt in full. Returns the trauma added.
static func add_trauma(amount: float, world_pos: Variant = null, radius: float = 0.0) -> float:
	var a := maxf(amount, 0.0)
	if world_pos is Vector3 and radius > 0.0 and _has_listener:
		a *= falloff((world_pos as Vector3).distance_to(_listener), radius)
	var was := trauma
	trauma = clampf(trauma + a, 0.0, 1.0)
	return trauma - was


static func clear() -> void:
	trauma = 0.0


## one frame for a camera owner: the trauma decays, the camera (already placed and aimed this frame) is rotated and
## offset by the shake. Returns the offset added to cam.position (parent space): subtract it before next frame's follow.
static func apply(cam: Camera3D, dt: float) -> Vector3:
	if cam == null:
		return Vector3.ZERO
	if cam.is_inside_tree():
		set_listener(cam.global_position)
	_clock += dt
	if trauma <= 0.0 or shake_scale <= 0.0:
		trauma = decay(trauma, dt)
		return Vector3.ZERO
	var s := shake(trauma, _clock, shake_scale)
	trauma = decay(trauma, dt)
	var r: Vector3 = s["rot"]
	var b := cam.basis
	cam.basis = b * Basis.from_euler(Vector3(r.x, r.y, r.z))
	var off: Vector3 = b * (s["off"] as Vector3)
	cam.position += off
	return off
