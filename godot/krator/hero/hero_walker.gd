extends Node3D
# The hero under a player's hand, third person, on any land that can tell its height and slope.
#   var w := HeroWalker.new(); add_child(w); w.setup({"height": f, "normal": f, "camera": cam, "path": points, "land": true})
#                                              # "body": another build than his own (hero_char.gd)
#   w.place(178, 1.4)          # on the path, already walking
#   w.play(dt)                 # every frame, for a player: W A S D, Shift runs, mouse turns the camera, wheel nearer
#   w.stroll(dt, 1.4)          # or by himself, along the path
# He has weight: pace and facing change no faster than legs can manage, and the camera hangs behind on springs of its own.

const HeroChar := preload("res://krator/hero/hero_char.gd")
const Motion := preload("res://krator/hero/hero_motion.gd")
const WALK := 1.45
const RUN := 4.3
const STEEP := 1.05                        # metres up in a metre, over the breadth of a pace: on ground steeper than this he does not set foot,
                                           # up, down or along it, so he is never where he cannot come back from, and never over the edge
const STEP_UP := 0.44                      # metres: the highest stone or ledge he steps up on, or down from

var hero: Node3D
var camera: Camera3D
var path := PackedVector3Array()
var velocity := Vector3.ZERO
var facing := 0.0
var back := 4.2                            # metres from the camera to him
var side := 0.42                           # and how far he stands off the middle of the picture
var look := Vector2(PI, -0.12)             # the camera's yaw and pitch, radians
var dust: Node3D                           # hero_dust.gd, if there is to be any
var step_done := Callable()                # called with his feet after each step (the ground bends its grass there)
var _height := Callable()
var _normal := Callable()
var _turn := Motion.Spring.new()
var _y := Motion.Spring.new()
var _aim := Motion.Spring3.new()
var _far := Motion.Spring.new()
var _fov := Motion.Spring.new()
var _t := 0.0
var _round := 1.0                          # which side he last went round something steep
var _seen := false
var _at := 0.0                             # metres along the path
var _along := PackedFloat32Array()


func setup(o: Dictionary) -> bool:
	_height = o["height"]
	_normal = o["normal"]
	camera = o.get("camera")
	path = o.get("path", PackedVector3Array())
	var d := 0.0
	for i in path.size():
		d += path[i].distance_to(path[maxi(0, i - 1)])
		_along.append(d)
	hero = HeroChar.new()
	hero.name = "Hero"
	add_child(hero)
	if not hero.build({"land": o.get("land", true), "body": o.get("body", {})}):
		return false
	hero.stand(_height, _normal)
	return true


# the point `d` metres along the path, and the way it goes there
func _on_path(d: float) -> Array:
	var i := clampi(_along.bsearch(d), 1, path.size() - 1)
	var u := clampf((d - _along[i - 1]) / maxf(1e-4, _along[i] - _along[i - 1]), 0.0, 1.0)
	return [path[i - 1].lerp(path[i], u), (path[i] - path[i - 1]) * Vector3(1, 0, 1)]


# how far along the path he is: at the part of it nearest to him, looked for about where he last was, or all along it if he strayed
func _find() -> void:
	var here := clampi(_along.bsearch(_at), 1, path.size() - 1)
	for span: Array in [[maxi(1, here - 4), mini(path.size(), here + 5)], [1, path.size()]]:
		var best := INF
		for i in range(span[0], span[1]):
			var a := Vector2(path[i - 1].x, path[i - 1].z)
			var b := Vector2(path[i].x, path[i].z) - a
			var p := Vector2(hero.position.x, hero.position.z) - a
			var u := clampf(p.dot(b) / maxf(b.length_squared(), 1e-6), 0.0, 1.0)
			var d := p.distance_squared_to(b * u)
			if d < best:
				best = d
				_at = lerpf(_along[i - 1], _along[i], u)
		if best < 4.0:
			return


# at one of the path's points; walking already, if a pace is given (his stride is run in for a few seconds)
func place(i: int, pace := 0.0, turn_round := false) -> void:
	_at = _along[clampi(i, 1, path.size() - 2)]
	var a: Array = _on_path(_at)
	var dir: Vector3 = (a[1] as Vector3).normalized() * (-1.0 if turn_round else 1.0)
	facing = atan2(dir.x, dir.z)
	stand_at(a[0], facing, pace)


func stand_at(p: Vector3, yaw: float, pace := 0.0) -> void:
	facing = yaw
	_turn.x = yaw
	_turn.v = 0.0
	velocity = Vector3(sin(yaw), 0, cos(yaw)) * pace
	hero.position = p
	_y.x = _height.call(p.x, p.z)
	_y.v = 0.0
	hero.position.y = _y.x
	hero.motion.settle()
	look.x = yaw + PI
	_seen = false


func _h(x: float, z: float) -> float:
	return _height.call(x, z)


# how steep the ground is there: the land under him, not the side of a stone
func _slope(x: float, z: float) -> float:
	return Vector2(_h(x + 0.55, z) - _h(x - 0.55, z), _h(x, z + 0.55) - _h(x, z - 0.55)).length() / 1.1


# whether he can go that way: the next step or, running, the next few
func _open(yaw: float) -> bool:
	var d := Vector2(sin(yaw), cos(yaw))
	var far := 0.35 + velocity.length() * 0.16
	var s := 0.0
	var was := _h(hero.position.x, hero.position.z)
	while s < far:
		s += 0.35
		var h := _h(hero.position.x + d.x * s, hero.position.z + d.y * s)
		if absf(h - was) > STEP_UP or _slope(hero.position.x + d.x * s, hero.position.z + d.y * s) >= STEEP:
			return false
		was = h
	return true


# the way nearest to the one wanted that he can take: along a bank or an edge, not into it. INF: there is none
func _way(to: float) -> float:
	if _open(to):
		return to
	for a: float in [0.4, 0.8, 1.2, 1.5]:
		for s: float in [_round, -_round]:
			if _open(to + s * a):
				_round = s
				return to + s * a
	return INF


# one step of dt seconds toward the pace and direction wanted (a world vector, metres a second)
func go(dt: float, want: Vector3) -> void:
	if dt <= 0.0:
		return
	_t += dt
	var pace := velocity.length()
	var goal := want.length()
	var lost := _slope(hero.position.x, hero.position.z) >= STEEP     # put down somewhere too steep: he may scramble out any way
	# legs push off gently and brake harder; a turn on the spot comes before a step to the side
	if goal > 0.05:
		var to := atan2(want.x, want.z)
		var way := to if lost else _way(to)
		if way == INF:
			goal = 0.0
		else:
			to = way
			var up := _h(hero.position.x + sin(to), hero.position.z + cos(to)) - _h(hero.position.x, hero.position.z)
			goal *= (1.0 / (1.0 + 0.8 * up)) if up > 0.0 else clampf(1.12 + 0.55 * up, 0.5, 1.0)      # slower up a slope, and down a steep one
		var off := wrapf(to - facing, -PI, PI)
		facing += off
		goal *= clampf(1.15 - absf(wrapf(to - _turn.x, -PI, PI)) * 0.75, 0.15, 1.0)
	pace = move_toward(pace, goal, dt * ((2.6 + pace * 0.9) if goal > pace else (3.4 + pace * 1.1)))
	var was := _turn.x
	_turn.to(facing, lerpf(1.7, 1.15, clampf(pace / RUN, 0.0, 1.0)), 0.95, dt)
	_turn.v = clampf(_turn.v, -7.0, 7.0)
	var yaw := _turn.x
	velocity = Vector3(sin(yaw), 0, cos(yaw)) * pace
	var p := hero.position + velocity * dt
	if not lost and _slope(p.x, p.z) >= STEEP:                       # still turning away from it: he waits for his feet
		velocity = Vector3.ZERO
		p = hero.position
	hero.position.x = p.x
	hero.position.z = p.z
	hero.position.y = _y.to(_height.call(p.x, p.z), 5.0, 1.0, dt)      # his middle rides over stones; his feet find them
	hero.drive(dt, velocity, was + (yaw - was))
	if dust != null:
		dust.step(dt, hero)
	if step_done.is_valid():
		step_done.call(hero.position)


func stroll(dt: float, pace: float) -> void:
	_find()
	var ahead: Array = _on_path(_at + 1.0 + pace * 0.6)
	var d: Vector3 = ((ahead[0] as Vector3) - hero.position) * Vector3(1, 0, 1)
	go(dt, d.normalized() * pace if d.length() > 0.05 else Vector3.ZERO)


func play(dt: float) -> void:
	dt = minf(dt, 0.05)
	var v := Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	var want := Vector3.ZERO
	if v.length() > 0.01:
		want = Basis(Vector3.UP, look.x) * Vector3(v.x, 0, v.y).normalized() * (RUN if Input.is_key_pressed(KEY_SHIFT) else WALK)
	go(dt, want)
	hero.motion.look_at = Vector2(wrapf(look.x + PI - _turn.x, -PI, PI) * 0.6 if absf(wrapf(look.x + PI - _turn.x, -PI, PI)) < 1.5 else 0.0, look.y * 0.5)
	follow(dt)


func turn(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		look.x -= (e as InputEventMouseMotion).relative.x * 0.0024
		look.y = clampf(look.y - (e as InputEventMouseMotion).relative.y * 0.0020, -1.1, 0.45)
	elif e is InputEventMouseButton and e.pressed:
		back = clampf(back * (0.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 1.0), 1.1, 9.0)


# the camera: aimed at his shoulders, which it follows a little late, a hand's breadth of sway in it, never in the ground
func follow(dt: float) -> void:
	if camera == null:
		return
	var pace := velocity.length()
	var goal := hero.position + Vector3(0, 1.42, 0) + velocity * 0.10
	if not _seen:
		_seen = true
		_aim.x = goal
		_aim.v = velocity
		_far.x = back
		_fov.x = 44.0
	_aim.to(goal, 2.6, 0.95, dt)
	_far.to(back + pace * 0.16, 1.1, 1.0, dt)
	_fov.to(44.0 + pace * 2.2, 0.9, 1.0, dt)
	var sway := Vector3(Motion._wave(_t * 1.1, 0.0), Motion._wave(_t * 0.9, 2.0), 0.0) * (0.0035 + 0.0012 * pace)
	var b := Basis.from_euler(Vector3(look.y + sway.y, look.x + sway.x, 0.0))
	var eye: Vector3 = _aim.x + b * Vector3(side, 0.10, _far.x)
	var floor_: float = _height.call(eye.x, eye.z) + 0.35
	eye.y = maxf(eye.y, floor_)
	camera.fov = _fov.x
	camera.look_at_from_position(eye, _aim.x + b * Vector3(side, 0.10, 0.0), Vector3.UP)
