extends CharacterBody3D
## A person on foot in Darling or anywhere in the debris (kf_sites.gd, key F or --kf-walk): W A S D, Shift to run, Space to jump, E to search the wreckage, I for what is carried, the mouse to look, Esc to let it go, F5 to save, H to splint a broken leg.
## The shared walker (krator/world_walk.gd) needs a streamed region under it; this scene is one place with no stream. The step-up is that file's.

const STEP := 0.6
const EYE := 1.65

const Scavenge := preload("res://kyrene_fall/kf_scavenge.gd")
const Hurt := preload("res://kyrene_fall/kf_hurt.gd")

var h: Node3D
var scavenge: CanvasLayer                   # what E does with the wreckage in reach
var hurt: CanvasLayer                       # what a fall does to them
var yaw := 0.0
var pitch := 0.0
var go := PackedVector2Array()              # a test's route (world x, z): walked a point at a time instead of the keys
var stood := Vector3.ZERO                   # where the feet last had a floor under them
var began := Vector3.ZERO                   # and where this walk set out
var stuck := 0                              # physics frames the route has made no way
var _t := 0.0


func _init() -> void:
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.35
	s.height = 1.8
	c.shape = s
	c.position.y = 0.9
	add_child(c)
	floor_snap_length = 0.5
	floor_max_angle = deg_to_rad(50.0)


func start(host: Node3D, at: Vector2, look: Vector2) -> void:
	h = host
	if scavenge == null:
		scavenge = Scavenge.new()
		scavenge.h = h
		scavenge.foot = self
		hurt = Hurt.new()
		hurt.foot = self
		add_child(hurt)
		h.save.restore(scavenge.salvage, hurt)
		add_child(scavenge)
	scavenge.visible = true
	scavenge.hud.visible = true
	hurt.visible = true
	position = Vector3(at.x, h.height(at.x, at.y) + 0.1, at.y)
	yaw = atan2(-look.x, -look.y)
	velocity = Vector3.ZERO
	stood = position
	began = position


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.0024
		pitch = clampf(pitch - e.relative.y * 0.0024, -1.45, 1.45)
	elif e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _physics_process(dt: float) -> void:
	_t -= dt
	if _t <= 0.0:
		_t = 0.1
		if h._darling != null:
			h._darling.collide.near(position)
		h.field.stand(Vector2(position.x, position.z))
	var d := Vector3.ZERO
	var pace := 2.2
	if not go.is_empty():
		pace = 5.0
		var to := Vector3(go[0].x - position.x, 0, go[0].y - position.z)
		if to.length() < 0.6:
			go.remove_at(0)
			stuck = 0
		d = to.normalized()
	else:
		var k := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
		d = Basis(Vector3.UP, yaw) * Vector3(k.x, 0, k.y).normalized()
		if Input.is_physical_key_pressed(KEY_SHIFT):
			pace = 6.0
	if not hurt.up():
		d = Vector3.ZERO
	pace *= hurt.pace()
	pace *= scavenge.salvage.inv.speed()                                        # what is carried past one's strength slows
	var was := position
	velocity.x = d.x * pace
	velocity.z = d.z * pace
	velocity.y -= 7.4 * dt                                                      # Krator's pull
	if is_on_floor() and go.is_empty() and Input.is_physical_key_pressed(KEY_SPACE) and hurt.up() and hurt.pace() == 1.0:
		velocity.y = 4.0
	_step_up(Vector3(velocity.x, 0, velocity.z) * dt)
	var came := velocity
	move_and_slide()
	var met := 0.0                                                              # how hard anything underfoot was met
	for i in get_slide_collision_count():
		var n := get_slide_collision(i).get_normal()
		if n.y > 0.1:
			met = maxf(met, -came.dot(n))
	var low: float = h.height(position.x, position.z)
	if position.y < low - 1.0:                                                  # through the ground: put back on it
		position.y = low + 0.1
		velocity.y = 0.0
		met = maxf(met, -came.y)
	hurt.land(met, stood.y - position.y)
	if is_on_floor() and hurt.up() and _under():
		stood = position
	if not go.is_empty():
		stuck = stuck + 1 if Vector2(position.x - was.x, position.z - was.z).length() < pace * dt * 0.2 else 0
	hurt.step(dt)
	if hurt.up():
		scavenge.step(dt)
		h.save.step(dt)
	h._cam.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch), position + Vector3(0, EYE, 0))


## is there floor under the middle of the feet, not only under their edge
func _under() -> bool:
	var a := position + Vector3(0, 0.3, 0)
	return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a, a - Vector3(0, 0.9, 0), 0xffffffff, [get_rid()])).is_empty()


func _step_up(m: Vector3) -> void:
	if m.length_squared() < 1e-6 or not is_on_floor():
		return
	m = m.normalized() * maxf(m.length(), 0.06)
	var on := m.normalized() * 0.2                                              # the tread itself, past the rounded foot's touch on its edge
	var hit := KinematicCollision3D.new()
	if not test_move(global_transform, m, hit) or hit.get_normal().y > cos(floor_max_angle):
		return
	for aside: float in [0.0, 0.1, -0.1]:                                       # a step in a narrow doorway: a shoulder on the jamb shifts over
		var by := m.normalized().cross(Vector3.UP) * aside
		if test_move(global_transform, by):
			continue
		for k in 4:                                                             # the whole step, or as much of it as a lintel leaves
			var up := Vector3(0, STEP * (1.0 - 0.25 * k), 0)
			var t := global_transform.translated(by + up + on)
			if test_move(global_transform.translated(by), up) or test_move(global_transform.translated(by + up), on):
				continue
			var down := KinematicCollision3D.new()                              # only as high as the step is
			var y := t.origin.y + (down.get_travel().y if test_move(t, -up, down) else -up.y) + 0.01
			if y > global_position.y + 0.012:
				global_position = Vector3(global_position.x + by.x, y, global_position.z + by.z)
				return
