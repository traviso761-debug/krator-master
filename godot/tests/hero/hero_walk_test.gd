extends SceneTree
# The slice as it is played: hero_walk.tscn whole, with its real ground, and a player's keys pressed one after another.
#   godot --headless --path godot --script res://tests/hero/hero_walk_test.gd
# Needs data/hero (git lfs pull --include="godot/data/hero/**"). About half a minute.

const DT := 1.0 / 60.0

var bad := 0
var scene: Node3D
var w: Node3D


func ok(good: bool, what: String, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (" + more + ")" if more != "" else ""))
	if not good:
		bad += 1


func key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap(code: Key) -> void:
	key(code, true)
	key(code, false)


# so many seconds of play, a sixtieth at a time; what the camera did meanwhile is watched
func run(secs: float) -> Dictionary:
	var low := INF
	var far := 0.0
	var jump := 0.0
	var was: Vector3 = scene.cam.position
	for i in int(secs * 60.0):
		scene._process(DT)
		var c: Vector3 = scene.cam.position
		low = minf(low, c.y - float(scene.ground.height_at(c.x, c.z)))
		far = maxf(far, c.distance_to(w.hero.position))
		jump = maxf(jump, c.distance_to(was) / DT)
		was = c
	return {"low": low, "far": far, "jump": jump}


func ahead() -> Vector3:                    # the way the camera looks, along the ground
	return (-scene.cam.global_basis.z * Vector3(1, 0, 1)).normalized()


func _initialize() -> void:
	var t := Time.get_ticks_msec()
	scene = (load("res://hero_walk.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	w = scene.walker
	ok(scene.ground != null and w != null, "the ground and the man are both there", "%.1f s" % ((Time.get_ticks_msec() - t) / 1000.0))
	if w == null or scene.ground == null:
		quit(1)
		return
	run(1.0)
	var p: Vector3 = w.hero.position
	ok(absf(p.y - float(scene.ground.height_at(p.x, p.z))) < 0.05, "he stands on it")
	run(1.0)
	ok(p.distance_to(w.hero.position) < 0.01, "and with no key down he stays where he is")

	var f := ahead()
	p = w.hero.position
	key(KEY_W, true)
	var c := run(3.0)
	var d: Vector3 = (w.hero.position - p) * Vector3(1, 0, 1)
	ok(d.dot(f) > 2.5 and d.normalized().dot(f) > 0.95, "W: he walks the way the camera looks", "%.1f m in 3 s" % d.dot(f))
	ok(absf(w.velocity.length() - 1.45) < 0.1, "at a walk", "%.2f m/s" % w.velocity.length())
	ok(float(c["low"]) > 0.3 and float(c["far"]) < 7.0, "with the camera behind him, never in the ground", "%.2f m over it at the least" % c["low"])
	key(KEY_SHIFT, true)
	c = run(2.5)
	ok(w.velocity.length() > 3.2, "Shift: he runs, a little held back by the slope down", "%.2f m/s" % w.velocity.length())
	ok(float(c["jump"]) < 9.0, "and the camera keeps up without a jerk", "%.1f m/s at the fastest" % c["jump"])
	key(KEY_SHIFT, false)
	key(KEY_W, false)
	run(2.0)
	ok(w.velocity.length() < 0.02, "keys up: he stops", "%.2f m/s" % w.velocity.length())

	for side: Array in [[KEY_A, -1.0, "A: to the left of the picture"], [KEY_D, 1.0, "D: to the right"]]:
		p = w.hero.position
		var r := ahead().cross(Vector3.UP)
		key(side[0], true)
		run(2.0)
		key(side[0], false)
		d = w.hero.position - p
		ok(d.dot(r) * float(side[1]) > 1.0, side[2], "%.1f m" % absf(d.dot(r)))
		run(1.5)
	p = w.hero.position
	f = ahead()
	key(KEY_S, true)
	run(2.5)
	key(KEY_S, false)
	ok((w.hero.position - p).dot(f) < -1.0, "S: back toward the camera", "%.1f m" % -(w.hero.position - p).dot(f))
	run(1.5)

	var m := InputEventMouseMotion.new()
	m.relative = Vector2(400, 0)
	f = ahead()
	w.turn(m)
	run(1.0)
	ok(rad_to_deg(f.signed_angle_to(ahead(), Vector3.UP)) < -40.0, "the mouse turns the camera round him", "%.0f degrees" % rad_to_deg(f.signed_angle_to(ahead(), Vector3.UP)))
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	var was: float = scene.cam.position.distance_to(w.hero.position)
	for i in 8:
		w.turn(wheel)
	run(1.5)
	ok(scene.cam.position.distance_to(w.hero.position) < was - 1.0, "the wheel brings it nearer", "%.1f m, from %.1f" % [scene.cam.position.distance_to(w.hero.position), was])

	for k: Key in [KEY_2, KEY_3, KEY_T]:
		var e := InputEventKey.new()
		e.keycode = k
		e.pressed = true
		scene._unhandled_input(e)
	ok(not w.hero.sway and w.hero.wind != Vector3.ZERO and scene.auto, "2, 3 and T: the swing off, a wind, and he goes by himself")
	p = w.hero.position
	run(3.0)
	ok(p.distance_to(w.hero.position) > 2.0, "along the path", "%.1f m in 3 s" % p.distance_to(w.hero.position))

	var sky: Node = scene.light["sky"]
	var h := float(sky.hour)
	key(KEY_E, true)
	run(1.0)
	key(KEY_E, false)
	ok(absf(fposmod(sky.hour - h, 24.0) - 0.8) < 0.1, "E: the hour goes on", "%.2f to %.2f" % [h, sky.hour])
	# round the clock: one colour that is no number blacks out the whole frame, through the bloom, and shade of nearly nothing does the same
	var broken := []
	var least := INF
	var sun := Vector2(90.0, -90.0)          # how low it went and how high
	for q in 96:
		scene.set_sky(q * 0.25)
		scene._follow_sky(0.0)
		var alt := float(scene.light["look"]["hl_sun_alt"])
		sun = Vector2(minf(sun.x, alt), maxf(sun.y, alt))
		for k: String in scene.light["look"]:
			var v: Variant = scene.light["look"][k]
			if not (is_finite(v) if v is float else v.is_finite()):
				broken.append("%s at %.2f" % [k, q * 0.25])
		least = minf(least, (scene.light["look"]["hl_zen"] as Vector3).dot(Vector3(0.2126, 0.7152, 0.0722)))
	ok(sun.x < -10.0 and sun.y > 30.0, "round the clock: the light follows the sun up and down", "%.0f to %.0f degrees" % [sun.x, sun.y])
	ok(broken.is_empty(), "no hour of the day hands the surfaces a broken colour", ", ".join(broken.slice(0, 4)))
	ok(least > 0.01, "and none leaves the shade without light, the eclipse and the night included", "%.3f at the least" % least)

	print("hero_walk_test: ", "PASS" if bad == 0 else "%d FAILED" % bad)
	quit(1 if bad else 0)
